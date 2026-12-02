;;; better-jdtls-actions.el --- jdtls source actions (override/toString/equals/constructors) for Eglot -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'eglot)
(require 'seq)
(require 'subr-x)

;;;; Let jdtls delegate to us when its actions are used from the code-action menu

(defvar my/jdtls-extra-client-capabilities
  '(:overrideMethodsPromptSupport t
                                  :hashCodeEqualsPromptSupport t
                                  :generateToStringPromptSupport t
                                  :generateConstructorsPromptSupport t))

(cl-defmethod eglot-initialization-options :around ((server eglot-lsp-server))
  (let ((opts (cl-call-next-method)))
    (if (cl-intersection '(java-mode java-ts-mode) (eglot--major-modes server))
        (plist-put (copy-sequence opts) :extendedClientCapabilities
                   (append my/jdtls-extra-client-capabilities
                           (plist-get opts :extendedClientCapabilities)))
      opts)))

;;;; Helpers

(defun my/jdtls--pick (prompt items label-fn)
  "Interactively pick any number of ITEMS; return them in pick order.
LABEL-FN maps an item to its display string."
  (let ((table (mapcar (lambda (it) (cons (funcall label-fn it) it))
                       (append items nil)))
        picked choice)
    (while (and table
                (not (member (setq choice (completing-read
                                           (format "%s (%d picked) " prompt (length picked))
                                           (append '("✔ Done" "★ All") (mapcar #'car table))
                                           nil t))
                             '("" "✔ Done"))))
      (let ((entries (if (equal choice "★ All") table (list (assoc choice table)))))
        (setq picked (append picked (mapcar #'cdr entries))
              table (seq-remove (lambda (e) (memq e entries)) table))))
    picked))

(defun my/jdtls--field-label (f)
  (format "%s: %s" (plist-get f :name) (plist-get f :type)))

(defun my/jdtls--method-label (m)
  (concat (format "%s(%s)" (plist-get m :name)
                  (mapconcat #'identity (plist-get m :parameters) ", "))
          (when-let* ((c (plist-get m :declaringClass))) (concat "  ← " c))))

(defun my/jdtls--params ()
  "CodeActionParams for point, in the shape jdtls' generators expect."
  (let ((pos (eglot--pos-to-lsp-position)))
    (list :textDocument (eglot--TextDocumentIdentifier)
          :range (list :start pos :end pos)
          :context (list :diagnostics []))))

(defun my/jdtls--generate (server method params &rest args)
  "Call jdtls METHOD with context PARAMS plus ARGS, then apply the returned edit.
The edit is applied through the public `eglot-execute', so we don't depend on
the signature of Eglot's internal edit-applying functions."
  (when-let* ((edit (jsonrpc-request server method `(:context ,params ,@args))))
    (eglot-execute server (list :title "jdtls generate" :edit edit))))

(defun my/jdtls--confirm-replace (what)
  (unless (y-or-n-p (format "%s already exist(s). Replace? " what))
    (user-error "Cancelled")))

;;;; Handlers: (SERVER CODE-ACTION-PARAMS)

(defun my/jdtls-override-methods (server params)
  (let ((res (jsonrpc-request server :java/listOverridableMethods params)))
    (when-let* ((picked (my/jdtls--pick (format "Override in %s:" (plist-get res :type))
                                        (plist-get res :methods)
                                        #'my/jdtls--method-label)))
      (my/jdtls--generate server :java/addOverridableMethods params
                          :overridableMethods (vconcat picked)))))

(defun my/jdtls-to-string (server params)
  (let ((st (jsonrpc-request server :java/checkToStringStatus params)))
    ;; :exists is t or :json-false -- and :json-false is truthy in Elisp!
    (when (eq (plist-get st :exists) t)
      (my/jdtls--confirm-replace "toString()"))
    (when-let* ((picked (my/jdtls--pick "toString fields:" (plist-get st :fields)
                                        #'my/jdtls--field-label)))
      (my/jdtls--generate server :java/generateToString params
                          :fields (vconcat picked)))))

(defun my/jdtls-hash-code-equals (server params)
  (let* ((st (jsonrpc-request server :java/checkHashCodeEqualsStatus params))
         (regenerate (not (seq-empty-p (plist-get st :existingMethods)))))
    (when regenerate
      (my/jdtls--confirm-replace "equals()/hashCode()"))
    (when-let* ((picked (my/jdtls--pick "equals/hashCode fields:" (plist-get st :fields)
                                        #'my/jdtls--field-label)))
      (my/jdtls--generate server :java/generateHashCodeEquals params
                          :fields (vconcat picked)
                          :regenerate (if regenerate t :json-false)))))

(defun my/jdtls-constructors (server params)
  (let* ((st (jsonrpc-request server :java/checkConstructorsStatus params))
         (ctors (append (plist-get st :constructors) nil)))
    (when (cdr ctors)
      (setq ctors (my/jdtls--pick "Super constructors:" ctors #'my/jdtls--method-label)))
    (unless ctors (user-error "No super constructor selected"))
    (my/jdtls--generate
     server :java/generateConstructors params
     :constructors (vconcat ctors)
     :fields (vconcat (my/jdtls--pick "Fields to initialize:" (plist-get st :fields)
                                      #'my/jdtls--field-label)))))

;;;; Menu path: route jdtls client-side commands to the handlers above

(defvar my/jdtls-client-commands
  '(("java.action.overrideMethodsPrompt"      . my/jdtls-override-methods)
    ("java.action.generateToStringPrompt"     . my/jdtls-to-string)
    ("java.action.hashCodeEqualsPrompt"       . my/jdtls-hash-code-equals)
    ("java.action.generateConstructorsPrompt" . my/jdtls-constructors)))

(cl-defmethod eglot-execute :around (server action)
  (if-let* ((handler (alist-get (plist-get action :command)
                                my/jdtls-client-commands nil nil #'equal)))
      (funcall handler server (elt (plist-get action :arguments) 0))
    (cl-call-next-method)))

;;;; Direct commands (skip the code-action menu entirely)

(defmacro my/java-define-action (name handler)
  "Define interactive command NAME that runs HANDLER for the Java code at point."
  `(defun ,name ()
     ,(format "Run `%s' at point." handler)
     (interactive)
     (,handler (eglot--current-server-or-lose) (my/jdtls--params))))

(my/java-define-action my/java-override-methods         my/jdtls-override-methods)
(my/java-define-action my/java-generate-to-string       my/jdtls-to-string)
(my/java-define-action my/java-generate-equals-hashcode my/jdtls-hash-code-equals)
(my/java-define-action my/java-generate-constructors    my/jdtls-constructors)

(provide 'better-jdtls-actions)
;;; better-jdtls-actions.el ends here

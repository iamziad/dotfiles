;;; better-jdtls-eglot-code-actions.el --- jdtls source actions for Eglot -*- lexical-binding: t; -*-

;; Package-Requires: ((emacs "30.1"))
;; Keywords: java, eglot, tools

;;; Commentary:

;; Brings jdtls' "source actions" (override methods, toString,
;; equals/hashCode, constructors) to Eglot.  They work both from the
;; regular code-action menu (`eglot-code-actions') and as direct commands:
;;
;;   `my/java-override-methods'
;;   `my/java-generate-to-string'
;;   `my/java-generate-equals-hashcode'
;;   `my/java-generate-constructors'
;;
;; Setup:
;;
;;   (with-eval-after-load 'eglot
;;     (require 'better-jdtls-eglot-code-actions))
;;
;; The client capabilities are sent during the LSP handshake, so after
;; loading this file run `eglot-reconnect' on any already-running jdtls.

;;; Code:

(require 'cl-lib)
(require 'eglot)
(require 'seq)
(require 'subr-x)

(unless (fboundp 'eglot-execute)
  (error "better-jdtls-eglot-code-actions needs an Eglot with `eglot-execute' (Emacs 30+)"))

(defgroup my/jdtls nil
  "jdtls source actions for Eglot."
  :group 'eglot)

(defcustom my/jdtls-request-timeout 30
  "Seconds to wait for jdtls to answer a source-action request.
jdtls can be slow right after startup, so this is more generous than
`jsonrpc-default-request-timeout'."
  :type 'number)

;;;; Let jdtls delegate to us when its actions are used from the code-action menu

(defconst my/jdtls-extra-client-capabilities
  (list :overrideMethodsPromptSupport t
        :hashCodeEqualsPromptSupport t
        :generateToStringPromptSupport t
        :generateConstructorsPromptSupport t)
  "Extra `extendedClientCapabilities' that make jdtls emit client-side prompts.")

(cl-defmethod eglot-initialization-options :around ((server eglot-lsp-server))
  (let ((opts (cl-call-next-method)))
    (if (cl-intersection '(java-mode java-ts-mode) (eglot--major-modes server))
        (plist-put (copy-sequence opts) :extendedClientCapabilities
                   (append my/jdtls-extra-client-capabilities
                           (plist-get opts :extendedClientCapabilities)))
      opts)))

;;;; Helpers

(defconst my/jdtls--done "✔ Done")
(defconst my/jdtls--all "★ All")

(defun my/jdtls--ordered-table (candidates)
  "Completion table over CANDIDATES that keeps their order.
Without this, completion UIs re-sort the list and \"Done\" / \"All\"
stop being at the top, and fields stop being in declaration order."
  (lambda (string pred action)
    (if (eq action 'metadata)
        '(metadata (display-sort-function . identity)
                   (cycle-sort-function . identity))
      (complete-with-action action candidates string pred))))

(defun my/jdtls--pick (prompt items label-fn)
  "Interactively pick any number of ITEMS; return them in pick order.
LABEL-FN maps an item to its display string.  RET on an empty input
finishes.  `C-g' aborts the whole action."
  (let ((table (mapcar (lambda (it) (cons (funcall label-fn it) it))
                       (append items nil)))
        picked choice)
    (while (and table
                (not (member (setq choice
                                   (completing-read
                                    (format "%s (%d picked) " prompt (length picked))
                                    (my/jdtls--ordered-table
                                     (append (list my/jdtls--done my/jdtls--all)
                                             (mapcar #'car table)))
                                    nil t nil nil my/jdtls--done))
                             (list "" my/jdtls--done))))
      (let ((entries (if (equal choice my/jdtls--all)
                         table
                       (list (assoc choice table)))))
        (setq picked (append picked (mapcar #'cdr entries))
              table (seq-remove (lambda (e) (memq e entries)) table))))
    picked))

(defun my/jdtls--pick-required (prompt items label-fn)
  "Like `my/jdtls--pick', but signal a `user-error' if nothing was picked."
  (or (my/jdtls--pick prompt items label-fn)
      (user-error "Nothing selected")))

(defun my/jdtls--field-label (f)
  (format "%s: %s" (plist-get f :name) (plist-get f :type)))

(defun my/jdtls--method-label (m)
  (concat
   ;; :unimplemented is t or :json-false -- and :json-false is truthy in Elisp!
   (when (eq (plist-get m :unimplemented) t) "● ")
   (format "%s(%s)" (plist-get m :name)
           (mapconcat #'identity (plist-get m :parameters) ", "))
   (when-let* ((c (plist-get m :declaringClass))) (concat "  ← " c))))

(defun my/jdtls--server ()
  (or (eglot-current-server)
      (user-error "No Eglot server managing this buffer")))

(defun my/jdtls--params ()
  "CodeActionParams for point, in the shape jdtls' generators expect."
  (let ((pos (eglot--pos-to-lsp-position)))
    (list :textDocument (eglot--TextDocumentIdentifier)
          :range (list :start pos :end pos)
          :context (list :diagnostics []))))

(defun my/jdtls--request (server method params)
  "Send METHOD/PARAMS to SERVER and wait for the answer.
Pending buffer changes are flushed first, as Eglot does for its own
requests; otherwise jdtls could compute positions and edits against text
that is a few keystrokes old."
  (eglot--signal-textDocument/didChange)
  (jsonrpc-request server method params :timeout my/jdtls-request-timeout))

(defun my/jdtls--generate (server method params &rest args)
  "Call jdtls METHOD with context PARAMS plus ARGS, then apply the returned edit.
The edit is applied through the public `eglot-execute', so we don't depend on
the signature of Eglot's internal edit-applying functions."
  (if-let* ((edit (my/jdtls--request server method `(:context ,params ,@args))))
      (eglot-execute server (list :title "jdtls generate" :edit edit))
    (message "jdtls returned no changes")))

(defun my/jdtls--confirm-replace (what)
  (unless (y-or-n-p (format "%s already exist(s). Replace? " what))
    (user-error "Cancelled")))

;;;; Handlers: (SERVER CODE-ACTION-PARAMS)

(defun my/jdtls-override-methods (server params)
  (let* ((res (my/jdtls--request server :java/listOverridableMethods params))
         (picked (my/jdtls--pick-required
                  (format "Override in %s:" (plist-get res :type))
                  (plist-get res :methods)
                  #'my/jdtls--method-label)))
    (my/jdtls--generate server :java/addOverridableMethods params
                        :overridableMethods (vconcat picked))))

(defun my/jdtls-to-string (server params)
  (let ((st (my/jdtls--request server :java/checkToStringStatus params)))
    ;; :exists is t or :json-false -- and :json-false is truthy in Elisp!
    (when (eq (plist-get st :exists) t)
      (my/jdtls--confirm-replace "toString()"))
    (let ((fields (my/jdtls--pick-required "toString fields:" (plist-get st :fields)
                                           #'my/jdtls--field-label)))
      (my/jdtls--generate server :java/generateToString params
                          :fields (vconcat fields)))))

(defun my/jdtls-hash-code-equals (server params)
  (let* ((st (my/jdtls--request server :java/checkHashCodeEqualsStatus params))
         (regenerate (not (seq-empty-p (plist-get st :existingMethods)))))
    (when regenerate
      (my/jdtls--confirm-replace "equals()/hashCode()"))
    (let ((fields (my/jdtls--pick-required "equals/hashCode fields:" (plist-get st :fields)
                                           #'my/jdtls--field-label)))
      (my/jdtls--generate server :java/generateHashCodeEquals params
                          :fields (vconcat fields)
                          :regenerate (if regenerate t :json-false)))))

(defun my/jdtls-constructors (server params)
  (let* ((st (my/jdtls--request server :java/checkConstructorsStatus params))
         (ctors (append (plist-get st :constructors) nil)))
    (unless ctors (user-error "No super constructor available"))
    ;; With a single super constructor there is nothing to choose.
    (when (cdr ctors)
      (setq ctors (my/jdtls--pick-required "Super constructors:" ctors
                                           #'my/jdtls--method-label)))
    ;; Picking no fields is valid: it yields a constructor with no fields.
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
    ("java.action.generateConstructorsPrompt" . my/jdtls-constructors))
  "Alist of jdtls client-side command names and the handlers that run them.")

;; jdtls returns CodeActions whose `:command' is a Command *object*; Eglot's
;; default method then calls `eglot-execute' again with that Command, where
;; `:command' is the command-name string.  That second call is what we catch.
(cl-defmethod eglot-execute :around (server action)
  (let* ((command (plist-get action :command))
         (handler (and (stringp command)
                       (cdr (assoc command my/jdtls-client-commands)))))
    (if handler
        (funcall handler server (seq-first (plist-get action :arguments)))
      (cl-call-next-method))))

;;;; Direct commands (skip the code-action menu entirely)

(defmacro my/java-define-action (name handler)
  "Define interactive command NAME that runs HANDLER for the Java code at point."
  `(defun ,name ()
     ,(format "Run `%s' for the Java code at point." handler)
     (interactive)
     (,handler (my/jdtls--server) (my/jdtls--params))))

(my/java-define-action my/java-override-methods         my/jdtls-override-methods)
(my/java-define-action my/java-generate-to-string       my/jdtls-to-string)
(my/java-define-action my/java-generate-equals-hashcode my/jdtls-hash-code-equals)
(my/java-define-action my/java-generate-constructors    my/jdtls-constructors)

(provide 'better-jdtls-eglot-code-actions)
;;; better-jdtls-eglot-code-actions.el ends here

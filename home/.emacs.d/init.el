;; -*- lexical-binding: t; -*-


;;; Macros

(defmacro after (feature &rest forms)
  "Run FORMS after FEATURE is loaded."
  (declare (indent 1) (debug t))
  `(,(if (or (not (bound-and-true-p byte-compile-current-file))
             (if (symbolp feature)
                 (require feature nil :no-error)
               (load feature :no-message :no-error)))
         #'progn
       #'with-no-warnings)
    (with-eval-after-load ',feature ,@forms)))

(defmacro use-feature (name &rest args)
  "Like `use-package', but for built-in or local features."
  (declare (indent 1))
  `(use-package ,name
     :ensure nil
     ,@args))


;;; Packages

(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/"))
      package-archive-priorities
      '(("gnu" . 10) ("nongnu" . 5) ("melpa" . 0)))

(package-initialize)

(require 'use-package)
(setq use-package-always-ensure t)

(use-package no-littering
  :demand t
  :config
  (setq custom-file (no-littering-expand-etc-file-name "custom.el"))
  (load custom-file t t))


;;; Core

(use-feature emacs
  :custom
  ;; Startup
  (initial-major-mode 'fundamental-mode)
  (initial-scratch-message nil)
  (inhibit-startup-message t)
  ;; UI
  (use-short-answers t)
  (use-dialog-box nil)
  (custom-safe-themes t)
  (cursor-in-non-selected-windows nil)
  (switch-to-buffer-obey-display-actions t)
  ;; Mode Line
  (mode-line-collapse-minor-modes
   '(not flymake-mode eglot--managed-mode hs-minor-mode
         text-scale-mode defining-kbd-macro))
  ;; Scrolling
  (scroll-margin 5)
  (scroll-conservatively 101)
  ;; Editing
  (indent-tabs-mode nil)
  (tab-width 4)
  (tab-always-indent t)
  (sentence-end-double-space nil)
  (shift-select-mode nil)
  (save-interprogram-paste-before-kill t)
  (duplicate-line-final-position 1)
  (duplicate-region-final-position 1)
  (default-input-method "arabic")
  :config
  (dolist (mode '(delete-selection-mode
                  electric-pair-mode
                  column-number-mode
                  global-visual-line-mode
                  global-so-long-mode
                  context-menu-mode
                  repeat-mode
                  winner-mode
                  ;; history
                  save-place-mode
                  savehist-mode
                  recentf-mode))
    (funcall mode 1))
  :bind
  (("M-;"   . comment-line)
   ("C-M-=" . mark-sexp)
   ("C-c r" . point-to-register)
   ("C-c j" . jump-to-register)
   ("C-c f" . find-file-at-point)
   ("C-c b" . view-buffer-other-window)
   ("C-c ;" . kmacro-start-macro-or-insert-counter)
   ("C-c '"  . kmacro-end-or-call-macro))
  :bind*
  (("C-,"     . duplicate-dwim)
   ("C-c C-f" . find-file-other-window)
   ("C-c k"   . kill-buffer-and-window)
   ("C-<tab>" . mode-line-other-buffer)))

(defun my/keyboard-quit-dwim ()
  "Do the right thing on \\`C-g'."
  (interactive)
  (cond
   ((region-active-p) (keyboard-quit))
   ((derived-mode-p 'completion-list-mode) (delete-completion-window))
   ((> (minibuffer-depth) 0) (abort-recursive-edit))
   (t (keyboard-quit))))

(define-key global-map (kbd "C-g") #'my/keyboard-quit-dwim)

(use-feature which-key
  :hook (after-init-hook . which-key-mode)
  :custom
  (which-key-separator " ")
  (which-key-prefix-prefix "… ")
  (which-key-max-display-columns 3)
  (which-key-idle-delay 0.5)
  (which-key-idle-secondary-delay 0.25)
  (which-key-add-column-padding 1)
  (which-key-max-description-length 40)
  :config
  (which-key-add-key-based-replacements
    "C-c" "mode-and-user"
    "C-x p" "projects"
    "C-x v" "version-control"
    "C-x t" "tab-bar"
    "M-s" "search-map"))


;;; Fonts

(defun my/setup-fonts ()
  (when (display-graphic-p)
    (let ((mono-spaced-font "Iosevka")
          (proportionately-spaced-font "Noto Sans Display"))
      (set-face-attribute 'default nil :family mono-spaced-font :height 135)
      (set-face-attribute 'fixed-pitch nil :family mono-spaced-font :height 1.0)
      (set-face-attribute 'variable-pitch nil :family proportionately-spaced-font :height 1.0)
      (set-face-attribute 'tooltip nil :family mono-spaced-font :height 1.2))
    (set-fontset-font t 'arabic (font-spec :family "Noto Sans Arabic") nil 'prepend)))

(if (daemonp)
    (add-hook 'server-after-make-frame-hook #'my/setup-fonts)
  (add-hook 'emacs-startup-hook #'my/setup-fonts))


;;; Appearance

(use-feature display-line-numbers
  :hook ((prog-mode text-mode conf-mode) . display-line-numbers-mode)
  :custom
  (display-line-numbers-width 3)
  (display-line-numbers-type 'relative))

(use-package vi-tilde-fringe
  :ensure t
  :init (global-vi-tilde-fringe-mode 1))

(defun my/apply-theme (dark)
  (let ((theme (if dark 'doom-gruvbox 'modus-operandi)))
    (unless (eq theme (car custom-enabled-themes))
      (mapc #'disable-theme (copy-sequence custom-enabled-themes))
      (load-theme theme t))))

(defun my/portal-dark-p (value)
  (eql 1 (car (last (flatten-tree value)))))

(when (require 'dbus nil t)
  (add-hook
   'emacs-startup-hook
   (lambda ()
     (when (getenv "DBUS_SESSION_BUS_ADDRESS")
       (condition-case err
           (progn
             (dbus-register-signal
              :session "org.freedesktop.portal.Desktop"
              "/org/freedesktop/portal/desktop"
              "org.freedesktop.portal.Settings" "SettingChanged"
              (lambda (ns key value)
                (when (and (equal ns "org.freedesktop.appearance")
                           (equal key "color-scheme"))
                  (my/apply-theme (my/portal-dark-p value)))))
             (my/apply-theme
              (my/portal-dark-p
               (dbus-call-method
                :session "org.freedesktop.portal.Desktop"
                "/org/freedesktop/portal/desktop"
                "org.freedesktop.portal.Settings" "Read"
                "org.freedesktop.appearance" "color-scheme"))))
         (error (message "System theme sync unavailable: %s"
                         (error-message-string err))))))))

(defun my/switch-theme ()
  "Interactively switch themes in a loop until `C-g'."
  (interactive)
  (let ((themes (mapcar #'symbol-name (custom-available-themes))))
    (while t
      (let ((theme (intern (completing-read "Theme (C-g to quit): " themes nil t))))
        (mapc #'disable-theme custom-enabled-themes)
        (load-theme theme t)))))

(use-feature emacs-solo-olivetti
  :load-path "lisp")


;;; Files

(use-feature files
  :custom
  (backup-directory-alist
   `(("." . ,(expand-file-name "backups/" user-emacs-directory))))
  (create-lockfiles nil)
  (require-final-newline t)
  (delete-by-moving-to-trash t)
  :config
  (setq auto-mode-alist
        (append '(("\\.env\\'"          . conf-mode)
                  ("\\.gitignore\\'"    . conf-mode)
                  ("\\.clang-format\\'" . conf-mode)
                  ("\\.vimrc\\'"        . conf-mode)
                  ("\\.project\\'"      . nxml-mode)
                  ("\\.classpath\\'"    . nxml-mode))
                auto-mode-alist)))

(use-feature autorevert
  :hook (emacs-startup-hook . global-auto-revert-mode)
  :custom
  (auto-revert-remote-files nil)
  (auto-revert-verbose t)
  (auto-revert-avoid-polling nil)
  (auto-revert-interval 1.5)
  (auto-revert-stop-on-user-input t)
  (global-auto-revert-non-file-buffers t))

(define-advice revert-buffer (:around (fn &rest args) goto-change)
  (let* ((old (buffer-substring-no-properties (point-min) (point-max)))
         (result (apply fn args))
         (m (compare-strings old nil nil
                             (buffer-substring-no-properties (point-min) (point-max))
                             nil nil)))
    (when (integerp m)
      (let ((pos (+ (point-min) (1- (abs m)))))
        (goto-char pos)
        (dolist (win (get-buffer-window-list nil nil t))
          (set-window-point win pos))))
    result))


;;; Completion

(use-package vertico
  :demand t
  :custom
  (vertico-flat-max-lines 2)
  (vertico-count 10)
  (vertico-multiform-commands
   '((execute-extended-command unobtrusive (face-remapping-alist . nil))))
  :config
  (vertico-mode 1)
  (vertico-multiform-mode 1))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(use-package yasnippet
  :ensure t
  :demand t
  :custom (yas-snippet-dirs (list (expand-file-name "snippets/" user-emacs-directory)))
  :bind (("C-c y" . yas-insert-snippet))
  :config (yas-global-mode 1))

(use-package company
  :ensure t
  :if (package-installed-p 'company)
  :demand t
  :custom
  (company-idle-delay 0.2)
  (company-minimum-prefix-length 2)
  (company-selection-wrap-around t)
  (company-global-minibuffer nil)
  (company-frontends '(company-preview-frontend))
  (company-backends
   '((company-capf :with company-dabbrev-code company-yasnippet :separate)
     (company-files :with company-yasnippet)
     (company-dabbrev :with company-yasnippet :separate)))
  (company-transformers '(company-sort-by-backend-importance
                          company-sort-prefer-same-case-prefix
                          company-sort-by-occurrence))
  :bind (:map company-active-map
              ("TAB"     . company-complete-selection)
              ("<tab>"   . company-complete-selection)
              ("M-<tab>" . my/company-popup)
              ("M-TAB"   . my/company-popup)
              ("M-/"     . my/company-popup))
  :config
  (add-hook 'company-after-completion-hook #'my/company-restore-inline-frontends)
  (global-company-mode 1)
  :preface
  (defun my/company-restore-inline-frontends (&rest _)
    "Drop the local popup frontends, falling back to the inline-only default."
    (kill-local-variable 'company-frontends))

  (defun my/company-popup ()
    "Show Company's popup for the current completion, starting one if needed."
    (interactive)
    (unless (fboundp 'company-mode)
      (user-error "Company is not installed"))
    (unless (bound-and-true-p company-mode)
      (company-mode 1))
    (setq-local company-frontends
                '(company-pseudo-tooltip-frontend company-preview-frontend))
    (if company-candidates
        (company-call-frontends 'show)
      (company-manual-begin))
    (if company-candidates
        (company-call-frontends 'post-command)
      (my/company-restore-inline-frontends))))

(use-package company-posframe
  :ensure t
  :after company
  :config
  (company-posframe-mode 1))


;;; Editing

(use-package syntax-subword
  :ensure t
  :custom
  (syntax-subword-skip-spaces t)
  :bind (("M-F" . syntax-subword-forward)
         ("M-B" . syntax-subword-backward)
         ("M-d" . syntax-subword-kill)
         ("C-<backspace>" . syntax-subword-backward-kill)
         ("M-c" . syntax-subword-capitalize)
         ("M-u" . syntax-subword-upcase)
         ("M-l" . syntax-subword-downcase)))

(use-feature hideshow
  :bind (:map hs-minor-mode-map
              ("C-c @" . nil))
  :config
  (defvar-keymap my/hs-map
    :doc "Custom prefix map for hs-minor-mode"
    :repeat t
    "h" #'hs-hide-block
    "s" #'hs-show-block
    "a" #'hs-hide-all
    "A" #'hs-show-all
    "l" #'hs-hide-level
    "t" #'hs-toggle-hiding)
  (keymap-set hs-minor-mode-map "C-c h" my/hs-map))

(defun my/yank-indent-advice (&rest _args)
  "Indent yanked text if in a programming mode and not too large."
  (when (and (not (member major-mode '(conf-mode haml-mode python-mode
                                                 slim-mode yaml-mode
                                                 yaml-ts-mode)))
             (derived-mode-p 'prog-mode)
             (<= (- (region-end) (region-beginning)) 1000))
    (let ((transient-mark-mode nil))
      (indent-region (region-beginning) (region-end) nil))))

(advice-add 'yank :after #'my/yank-indent-advice)
(advice-add 'yank-pop :after #'my/yank-indent-advice)

(use-feature whitespace
  :hook (prog-mode . whitespace-mode)
  :custom
  (whitespace-style
   '(face tabs spaces trailing space-before-tab newline indentation empty space-after-tab tab-mark space-mark))
  :config
  (add-hook 'before-save-hook #'delete-trailing-whitespace))

(use-package smart-hungry-delete
  :ensure t
  :bind (([remap backward-delete-char-untabify] . smart-hungry-delete-backward-char)
         ([remap delete-backward-char]          . smart-hungry-delete-backward-char)
         ([remap delete-char]                   . smart-hungry-delete-forward-char))
  :init (smart-hungry-delete-add-default-hooks))

(use-package multiple-cursors
  :ensure t
  :bind (("C->" . mc/mark-next-like-this)
         ("C-<" . mc/mark-previous-like-this)
         ("C-c m s n" . mc/skip-to-next-like-this)
         ("C-c m s p" . mc/skip-to-previous-like-this)
         ("C-c m e b" . mc/edit-beginnings-of-lines)
         ("C-c m e e" . mc/edit-ends-of-lines)
         ("C-c m a" . mc/mark-all-like-this)
         ("C-c m d" . mc/mark-all-dwim))
  :config (setq mc/always-run-for-all t))

(use-package move-text
  :ensure t
  :bind (("M-[" . move-text-up)
         ("M-]" . move-text-down))
  :config
  (defun indent-region-advice (&rest ignored)
    (let ((deactivate deactivate-mark))
      (if (region-active-p)
          (indent-region (region-beginning) (region-end))
        (indent-region (line-beginning-position) (line-end-position)))
      (setq deactivate-mark deactivate)))

  (advice-add 'move-text-up :after 'indent-region-advice)
  (advice-add 'move-text-down :after 'indent-region-advice))

(use-package jinx
  :ensure t
  :hook ((git-commit-mode . jinx-mode)
         (message-mode . jinx-mode))
  :bind ("M-$" . jinx-correct)
  :custom
  (jinx-languages "en_US ar"))

(use-package nocomments-mode
  :ensure t
  :defer t)

(use-package try-code
  :vc (:url "https://github.com/lewang/try-code")
  :bind ("C-?" . try-code))

(defun my/move-beginning-of-line ()
  "Go to indentation; if already there, go to the real beginning of line."
  (interactive)
  (let ((orig (point)))
    (back-to-indentation)
    (when (= orig (point))
      (move-beginning-of-line 1))))
(keymap-global-set "C-a" #'my/move-beginning-of-line)

(defun my/goto-line ()
  "Like `goto-line' but always with absolute line numbers."
  (interactive)
  (let ((display-line-numbers 'absolute))
    (call-interactively #'goto-line)))
(keymap-global-set "M-g M-g" #'my/goto-line)

(defun my/remove-comments-in-region (beg end)
  "Remove all comments between BEG and END, using the current mode's syntax.
Lines that contain only a comment are deleted entirely; indentation of
other lines is left untouched."
  (interactive "r")
  (save-excursion
    (let ((end-marker (copy-marker end)))
      (goto-char beg)
      (while (and (< (point) end-marker)
                  (comment-search-forward end-marker t))
        (let ((cbeg (or (nth 8 (syntax-ppss)) (point))))
          (goto-char cbeg)
          (forward-comment 1)
          (when (and (> (point) cbeg) (eq (char-before) ?\n))
            (backward-char))
          (delete-region cbeg (point))
          (goto-char cbeg)
          (if (save-excursion
                (beginning-of-line)
                (looking-at-p "[ \t]*$"))
              (delete-region (line-beginning-position)
                             (min (point-max) (1+ (line-end-position))))
            (delete-horizontal-space t))))
      (set-marker end-marker nil))))

(defun my/insert-timestamp ()
  "Insert the current date and time at point."
  (interactive)
  (insert (format-time-string "%Y-%m-%d %H:%M:%S")))

(defun my/replace-word-at-point (new-word)
  "Replace every occurrence of the symbol at point with NEW-WORD in the whole buffer."
  (interactive
   (let ((old (thing-at-point 'symbol t)))
     (unless old (user-error "No word at point"))
     (list (read-string (format "Replace '%s' with: " old)))))
  (let* ((old (thing-at-point 'symbol t))
         (regexp (concat "\\_<" (regexp-quote old) "\\_>"))
         (case-fold-search nil)
         (count 0))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward regexp nil t)
        (replace-match new-word t t)
        (setq count (1+ count))))
    (message "Replaced %d occurrence(s) of '%s'" count old)))
(keymap-global-set "M-s r" #'my/replace-word-at-point)


;;; Windows

(use-feature window
  :custom
  (display-buffer-alist
   '(("\\`\\*\\(Warnings\\|Compile-Log\\)\\*\\'"
      (display-buffer-no-window)
      (allow-no-window . t))
     ("\\*\\(Backtrace\\|Messages\\|Bookmark List\\|Occur\\|eldoc\\)\\*"
      (display-buffer-in-side-window)
      (window-height . 0.35)
      (side . bottom)
      (slot . 0))
     ("\\*Ibuffer\\*"
      (display-buffer-in-side-window)
      (window-width . 100)
      (side . right)
      (slot . 1)))))

(use-feature windmove
  :config
  (defvar-keymap my/window-map
    :repeat t
    "h" #'windmove-left
    "j" #'windmove-down
    "k" #'windmove-up
    "l" #'windmove-right
    "r" #'window-layout-rotate-clockwise
    "R" #'window-layout-rotate-anticlockwise
    "0" #'delete-window
    "1" #'delete-other-windows)
  (keymap-global-set "C-c w" my/window-map))


;;; Files

(use-feature dired
  :hook (dired-mode . dired-hide-details-mode)
  :custom
  (dired-listing-switches "-ahlv --group-directories-first")
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-mouse-drag-files t))

(use-package dired-subtree
  :after dired
  :custom (dired-subtree-use-backgrounds nil)
  :bind (:map dired-mode-map ("TAB" . dired-subtree-toggle)))

(use-package trashed
  :ensure t
  :commands (trashed)
  :config
  (setq trashed-action-confirmer 'y-or-n-p)
  (setq trashed-use-header-line t)
  (setq trashed-sort-key '("Date deleted" . t))
  (setq trashed-date-format "%Y-%m-%d %H:%M:%S"))

(defun my/sudo-edit ()
  "Reopen current file with sudo via TRAMP."
  (interactive)
  (if buffer-file-name
      (find-alternate-file (concat "/sudo::" buffer-file-name))
    (user-error "Buffer is not visiting a file")))


;;; Search

(use-feature isearch
  :hook (isearch-mode . deactivate-mark)
  :custom
  (isearch-lazy-count t)
  (lazy-count-prefix-format "(%s/%s) ")
  (lazy-count-suffix-format nil)
  (isearch-allow-motion t)
  (isearch-allow-scroll t)
  (isearch-repeat-on-direction-change t)
  (isearch-wrap-pause 'no-ding))

(use-feature xref
  :custom
  (xref-search-program (if (executable-find "rg") 'ripgrep 'grep)))


;;; Project & Build

(use-feature project
  :custom
  (project-vc-extra-root-markers '(".project" "Makefile" "package.json"))
  (project-compilation-buffer-name-function
   (lambda (_)
     (if-let* ((proj (project-current)))
         (format "*compilation: %s*" (project-name proj))
       "*compilation*")))
  (project-switch-commands
   '((project-find-file "Find file" ?f)
     (magit-project-status "Magit" ?v)
     (project-dired "Dired" ?d)
     (project-compile "Compile" ?c)
     (project-eshell "Eshell" ?e)
     (project-kill-buffers "Kill buffers" ?k))))

(use-feature compile
  :custom
  (compilation-scroll-output 'first-error)
  (compilation-ask-about-save nil)
  (compilation-always-kill t)
  :config
  (setq compilation-buffer-name-function
        (lambda (mode)
          (format "*%s: %s*"
                  (downcase mode)
                  (abbreviate-file-name default-directory))))
  (setq compilation-environment '("TERM=xterm-256color" "FORCE_COLOR=1"))
  (add-hook 'compilation-filter-hook #'ansi-color-compilation-filter))


;;; Version Control

(use-feature diff
  :custom (diff-font-lock-syntax nil))

(use-feature ediff
  :custom
  (ediff-split-window-function 'split-window-horizontally)
  (ediff-window-setup-function 'ediff-setup-windows-plain))

(use-feature vc
  :defer t
  :custom
  (vc-follow-symlinks t)
  (vc-git-print-log-follow t))

(use-package magit
  :ensure t
  :defer t
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  (magit-save-repository-buffers 'dontask)
  :bind (("C-c g s" . my/magit-save-buffer-show-status)
         ("C-c g S" . magit-status))
  :config
  (keymap-set magit-mode-map "." #'magit-diff-toggle-refine-hunk)

  (defun my/magit-status ()
    "Open `magit-status' and jump to current file if visiting one in a Git repo."
    (interactive)
    (let* ((root (and buffer-file-name
                      (locate-dominating-file buffer-file-name ".git")))
           (buffer-file-path (and root (file-relative-name buffer-file-name root))))
      (if (not buffer-file-path)
          (call-interactively #'magit-status)
        (let ((section-ident `((file . ,buffer-file-path) (unstaged) (status))))
          (call-interactively #'magit-status)
          (delete-other-windows)
          (goto-char (point-min))
          (cl-loop until (when (equal section-ident (magit-section-ident (magit-current-section)))
                           (magit-section-show (magit-current-section))
                           (recenter)
                           t)
                   do (condition-case nil
                          (magit-section-forward)
                        (error (cl-return (magit-status-goto-initial-section-1)))))))))

  (defun my/magit-save-buffer-show-status ()
    "Save buffer and show its changes in `magit-status'."
    (interactive)
    (save-buffer)
    (my/magit-status)))

(use-feature emacs-solo-dired-gutter
  :load-path "lisp")

(defun my/open-git-remote ()
  "Open the origin remote of the current repo in the browser."
  (interactive)
  (unless (locate-dominating-file default-directory ".git")
    (user-error "Not in a git repo"))
  (let* ((url (condition-case nil
                  (car (process-lines "git" "remote" "get-url" "origin"))
                (error (user-error "No origin remote"))))
         (url (replace-regexp-in-string
               "\\`\\(?:ssh://\\)?git@\\([^:/]+\\)[:/]" "https://\\1/" url))
         (url (replace-regexp-in-string "\\.git/?\\'" "" url)))
    (browse-url url)))


;;; Terminal

(use-package fish-mode
  :ensure t)

(use-package ghostel
  :ensure t
  :hook ((after-init . ghostel-status-indicator-mode)
         (after-init . ghostel-compile-global-mode)
         (after-init . ghostel-comint-global-mode)
         (after-init . ghostel-shell-command-global-mode)
         (eshell-load . ghostel-eshell-visual-command-mode))
  :config
  (add-to-list 'ghostel-eval-cmds
               '("magit-status-setup-buffer" magit-status-setup-buffer)))

(use-feature ghostel-project
  :bind (:map project-prefix-map
              ("m" . ghostel-project)
              ("M" . ghostel-project-list-buffers))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t)
  (add-to-list 'project-switch-commands '(ghostel-project-list-buffers "Ghostel buffers") t)
  (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))


;;; Org

(use-feature org
  :hook ((org-mode . visual-line-mode)
         (org-mode . org-indent-mode)
         (org-mode . (lambda () (company-mode -1)))
         (org-mode . (lambda () (electric-pair-local-mode -1))))
  :custom
  (org-directory "~/Documents/org/")
  (org-agenda-files '("~/Documents/org/"))
  (org-default-notes-file "~/Documents/org/inbox.org")
  (org-startup-folded 'content)
  (org-hide-emphasis-markers t)
  (org-return-follows-link t)
  (org-log-done 'time)
  (org-todo-keywords
   '((sequence "TODO(t)" "WAIT(w!)" "|" "CANCEL(c!)" "DONE(d!)")))
  (org-capture-templates
   '(("a" "Anki Card" entry
      (file+headline "/tmp/anki.org" "Anki flashcards for today")
      "* \n:PROPERTIES:\n:ANKI_DECK:\n:ANKI_NOTE_TYPE: Basic\n:END:\n\n** Front\n\n** Back\n")
     ("t" "Task" entry (file+headline "tasks.org" "Tasks")
      "* TODO %?\n  %U\n")
     ("p" "Side Project Idea" entry
      (file+headline "projects.org" "Side Project Ideas")
      "* %?\n  %U\n\n** Description\n\n** Features\n\n** Technologies\n\n** Notes\n\n** References")
     ("n" "Note" entry (file+headline "notes.org" "Notes")
      "* %?\n  %U\n")))
  :config
  (make-directory org-directory t)
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (C . t)
     (shell . t)
     (java . t)
     (js . t)
     (sql . t)
     (sqlite . t)))
  (require 'org-tempo))

(use-package anki-editor
  :ensure t
  :after org)

(defun my/org-paste-image ()
  "Save the clipboard image to <root>/images and insert an org link."
  (interactive)
  (let* ((root (or (locate-dominating-file default-directory ".git")
                   default-directory))
         (dir  (expand-file-name "images" root))
         (file (expand-file-name (format-time-string "%Y%m%d-%H%M%S.png") dir))
         (cmd  (if (getenv "WAYLAND_DISPLAY")
                   "wl-paste --type image/png"
                 "xclip -selection clipboard -t image/png -o")))
    (make-directory dir t)
    (if (zerop (call-process-shell-command
                (format "%s > %s" cmd (shell-quote-argument file))))
        (progn
          (insert (format "[[file:%s]]" (file-relative-name file)))
          (org-display-inline-images))
      (when (file-exists-p file) (delete-file file))
      (user-error "No images in clipboard"))))

(defvar-keymap my/org-map
  :doc "Org map (C-c o)."
  :repeat t
  "a" #'org-agenda
  "c" #'org-capture
  "t" #'org-todo
  "T" #'org-babel-tangle
  "i" #'my/org-paste-image
  "<" #'org-promote-subtree
  ">" #'org-demote-subtree)

(keymap-global-set "C-c o" my/org-map)


;;; Note Taking

(use-package denote
  :ensure t
  :hook (dired-mode . denote-dired-mode)
  :bind
  (("C-c n n" . denote)
   ("C-c n f" . denote-open-or-create)
   ("C-c n r" . denote-rename-file)
   ("C-c n l" . denote-link)
   ("C-c n b" . denote-backlinks)
   ("C-c n d" . denote-dired)
   ("C-c n g" . denote-grep))
  :custom
  (denote-prompts '(subdirectory title keywords))
  (denote-directory (expand-file-name "~/Documents/notes/"))
  :config
  (denote-rename-buffer-mode 1))


;;; Development

(use-feature prog-mode
  :preface
  (defun my/highlight-todos ()
    (font-lock-add-keywords
     nil '(("\\<\\(TODO\\|FIXME\\|HACK\\|XXX\\)\\>" 1 'warning prepend))))
  :hook (prog-mode . my/highlight-todos))

(use-feature eldoc
  :custom
  (eldoc-help-at-pt t)
  (eldoc-echo-area-prefer-doc-buffer t)
  (eldoc-echo-area-use-multiline-p t)
  (eldoc-documentation-strategy 'eldoc-documentation-compose)
  :init (global-eldoc-mode 1))

(use-feature emacs-solo-eldoc-box
  :load-path "lisp")

(defun my/flymake-toggle-eol ()
  "Toggle Flymake diagnostics at end of line."
  (interactive)
  (setq-local flymake-show-diagnostics-at-end-of-line
              (not flymake-show-diagnostics-at-end-of-line))
  (flymake-mode -1)
  (flymake-mode 1)
  (message "Flymake EOL diagnostics %s"
           (if flymake-show-diagnostics-at-end-of-line "enabled" "disabled")))

(use-feature flymake
  :hook ((prog-mode . flymake-mode)
         (flymake-mode . (lambda ()
                           (remove-hook 'eldoc-documentation-functions
                                        #'flymake-eldoc-function t))))
  :custom
  (flymake-show-diagnostics-at-end-of-line nil)
  :config
  (defvar-keymap my/flymake-map
    :doc "Prefix and repeat map for flymake commands"
    :repeat t
    "n" #'flymake-goto-next-error
    "p" #'flymake-goto-prev-error
    "l" #'flymake-show-buffer-diagnostics
    "L" #'flymake-show-project-diagnostics
    "e" #'my/flymake-toggle-eol)
  (keymap-set flymake-mode-map "C-c 1" my/flymake-map))

(use-feature eglot
  :bind (("C-c l" . eglot)
         (:map eglot-mode-map
               ("C-c l r" . eglot-rename)
               ("C-c l a" . eglot-code-actions)
               ("C-c l f" . eglot-format)
               ("C-c l d" . eldoc)
               ("C-c l h" . eglot-inlay-hints-mode)))
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-events-buffer-config '(:size 0 :format full))
  (eglot-extend-to-xref t)
  :config
  (setq read-process-output-max (* 1024 1024))
  (add-to-list 'eglot-stay-out-of 'company)

  (dolist (face '(eglot-semantic-declaration
                  eglot-semantic-modifier
                  eglot-semantic-namespace
                  eglot-semantic-static
                  eglot-semantic-readonly))
    (set-face-attribute face nil
                        :inherit 'unspecified
                        :foreground 'unspecified
                        :background 'unspecified)))

(use-package breadcrumb
  :vc (:url "https://github.com/joaotavora/breadcrumb.git" :rev :newest)
  :config
  (setq-default frame-title-format
                '(:eval (when (fboundp 'bc--header-line)
                          (bc--header-line)))))

(use-package dape
  :ensure t
  :init (setq dape-key-prefix "\C-cd")
  :custom
  (dape-buffer-window-arrangement 'right)
  (window-sides-vertical t))

(use-package markdown-mode
  :mode ("\\.md\\'" . gfm-mode)
  :hook (markdown-mode . outline-minor-mode)
  :custom-face (markdown-code-face ((t (:inherit default)))))

(use-package format-all
  :bind
  ("C-c =" . format-all-region-or-buffer))


;;; HTTP

(use-package verb
  :ensure t
  :after org
  :custom (verb-json-use-mode 'json-ts-mode)
  :config
  (setq org-use-property-inheritance t)
  (keymap-set org-mode-map "C-c C-r" verb-command-map)
  (keymap-set verb-response-body-mode-map "q"
              (lambda () (interactive) (quit-window t))))

(use-package know-your-http-well
  :ensure t)


;;; Emacs Lisp

(defun my/elisp-imenu-setup ()
  "Config navigation"
  (add-to-list 'imenu-generic-expression
               '("Sections" "^;;;+\\s-*\\(.+\\)$" 1))
  (add-to-list 'imenu-generic-expression
               '("Packages" "^\\s-*(use-\\(?:package\\|feature\\)\\s-+\\(\\(?:\\sw\\|\\s_\\)+\\)" 1)))

(add-hook 'emacs-lisp-mode-hook #'my/elisp-imenu-setup)


;;; CC

(defun my/mark-cc-function-body ()
  "Mark the body of the function at point."
  (interactive)
  (beginning-of-defun)
  (if (not (search-forward "{" nil t))
      (user-error "No function body found")
    (let ((start (point)))
      (backward-char)
      (forward-sexp)
      (backward-char)
      (push-mark start nil t)
      (setq deactivate-mark nil))))

(use-feature cc-mode
  :custom
  (c-default-style '((java-mode . "java")
                     (awk-mode . "awk")
                     (other . "k&r")))
  :bind (:map c-mode-base-map ("C-c m b" . my/mark-cc-function-body)))

(defun my/enable-tabs ()
  (setq-local indent-tabs-mode t))

(add-hook 'makefile-mode-hook #'my/enable-tabs)


;;; Java

(use-feature better-jdtls-eglot-code-actions
  :load-path "lisp")

(use-package java-kit
  :vc (:url "https://github.com/LuciusChen/java-kit" :rev :newest)
  :config
  (setopt java-kit-jdtls-jvm-arguments '("-Xmx4G" "-XX:+UseStringDeduplication"))
  (let* ((pattern (expand-file-name
                   "var/dape/adapters/java-debug/com.microsoft.java.debug.plugin/target/com.microsoft.java.debug.plugin-*.jar"
                   user-emacs-directory))
         (jars (file-expand-wildcards pattern)))
    (when jars
      (setopt java-kit-jdtls-bundles (last jars)))))

(use-package jarchive
  :ensure t
  :hook (after-init . jarchive-setup))


;;; Web

(let ((node-bin (expand-file-name "~/.local/share/fnm/aliases/default/bin")))
  (when (file-directory-p node-bin)
    (setenv "PATH" (concat node-bin path-separator (getenv "PATH")))
    (add-to-list 'exec-path node-bin)))

(setq-default js-indent-level 2
              typescript-ts-mode-indent-offset 2
              css-indent-offset 2)

(add-to-list 'auto-mode-alist '("\\.jsx?\\'\\|\\.[mc]js\\'" . js-ts-mode))
(add-to-list 'auto-mode-alist '("\\.ts\\'"  . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist '("\\.json\\'" . json-ts-mode))

(use-package web-mode
  :mode "\\.html?\\'"
  :bind (:map web-mode-map ("M-n" . web-mode-element-next)
              ("M-p" . web-mode-element-previous))
  :config
  (setq web-mode-enable-current-element-highlight t)
  :custom
  (web-mode-markup-indent-offset 2)
  (web-mode-css-indent-offset 2)
  (web-mode-code-indent-offset 2))

(use-package emmet-mode
  :hook ((html-ts-mode sgml-mode css-ts-mode css-mode
                       js-jsx-mode js-ts-mode tsx-ts-mode web-mode)
         . emmet-mode)
  :hook (emmet-mode . emmet-preview-mode)
  :bind (:map emmet-mode-keymap ("C-." . emmet-expand-line))
  :custom (emmet-move-cursor-between-quotes t)
  :config
  (add-to-list 'emmet-css-major-modes 'css-ts-mode)
  (dolist (mode '(js-ts-mode tsx-ts-mode))
    (add-to-list 'emmet-jsx-major-modes mode)))

(use-feature sgml-mode
  :hook ((sgml-mode web-mode js-ts-mode tsx-ts-mode nxml-mode) . sgml-electric-tag-pair-mode))

(use-package rainbow-mode
  :hook ((css-mode css-ts-mode scss-mode web-mode html-ts-mode) . rainbow-mode))

;; tsls + eslint + tailwindcss
(use-package eglot-typescript-preset
  :after eglot
  :custom
  (eglot-typescript-preset-lsp-server 'rass)
  (eglot-typescript-preset-rass-tools
   '(typescript-language-server eslint tailwindcss-language-server))
  (eglot-typescript-preset-css-lsp-server 'rass))

;; html + tailwindcss
(after eglot
  (put 'web-mode 'eglot-language-id "html")
  (put 'mhtml-mode 'eglot-language-id "html")
  (add-to-list 'eglot-server-programs
               '((mhtml-mode html-mode web-mode html-ts-mode sgml-mode)
                 "rass" "--" "vscode-html-language-server" "--stdio"
                 "--" "tailwindcss-language-server" "--stdio")))


;;; XML

(use-feature nxml-mode
  :custom
  (nxml-slash-auto-complete-flag t)
  (nxml-auto-insert-xml-declaration-flag t))


;;; SQL

(use-package sqlup-mode
  :ensure t
  :hook (sql-mode . sqlup-mode)
  :bind (:map sql-mode-map
              ("C-c q u" . sqlup-capitalize-keywords-in-region)))

;; -*- lexical-binding: t; -*-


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
  (setq custom-file
        (no-littering-expand-etc-file-name "custom.el"))
  (load custom-file t t))


;;; Core

(use-package emacs
  :ensure nil
  :demand t
  :init
  (defun my/keyboard-quit-dwim ()
    "Better C-g."
    (interactive)
    (cond
     ((region-active-p) (keyboard-quit))
     ((derived-mode-p 'completion-list-mode) (delete-completion-window))
     ((> (minibuffer-depth) 0) (abort-recursive-edit))
     (t (keyboard-quit))))

  (dolist (mode '(menu-bar-mode
                  tool-bar-mode
                  scroll-bar-mode))
    (funcall mode -1))
  :bind
  (("C-g"   . my/keyboard-quit-dwim)
   ("M-;"   . comment-line)
   ("C-M-="   . mark-sexp)
   ("C-c r" . point-to-register)
   ("C-c j" . jump-to-register)
   ("C-c f" . find-file-at-point)
   ("C-c b" . view-buffer-other-window)
   ("C-c e" . eshell)
   ("M-F"   . forward-to-word)
   ("M-B"   . backward-to-word))
  :bind*
  (("C-,"     . duplicate-dwim)
   ("C-c C-f" . find-file-other-window)
   ("C-c k"   . kill-buffer-and-window)
   ("C-<tab>" . mode-line-other-buffer))
  :custom
  (mode-line-collapse-minor-modes
   '(not flymake-mode eglot--managed-mode hs-minor-mode text-scale-mode defining-kbd-macro))

  (create-lockfiles nil)
  (make-backup-files t)
  (shift-select-mode nil)
  (delete-by-moving-to-trash t)
  (require-final-newline t)
  (use-short-answers t)
  (use-dialog-box nil)
  (x-gtk-use-system-tooltips nil)
  (initial-major-mode 'fundamental-mode)
  (inhibit-startup-message t)
  (initial-scratch-message nil)
  (custom-safe-themes t)
  (ring-bell-function #'ignore)
  (scroll-margin 5)
  (scroll-conservatively 101)
  (scroll-preserve-screen-position 1)
  (save-interprogram-paste-before-kill t)
  (switch-to-buffer-obey-display-actions t)
  (completion-ignore-case t)
  (tab-always-indent 'complete)
  :config
  (setq backup-directory-alist
        `(("." . ,(expand-file-name "backups/" user-emacs-directory))))

  (setq-default indent-tabs-mode nil
                tab-width 4
                sentence-end-double-space nil
                cursor-in-non-selected-windows nil
                default-input-method "arabic"
                duplicate-line-final-position 1
                duplicate-region-final-position 1)

  (dolist (mode '(delete-selection-mode
                  column-number-mode
                  electric-pair-mode
                  show-paren-mode
                  global-so-long-mode
                  save-place-mode
                  savehist-mode
                  recentf-mode
                  winner-mode
                  repeat-mode
                  global-visual-line-mode
                  context-menu-mode))
    (funcall mode 1)))

(use-package autorevert
  :ensure nil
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

(use-package which-key
  :ensure nil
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

(setq auto-mode-alist
      (append '(("\\.env\\'"          . conf-mode)
                ("\\.gitignore\\'"    . conf-mode)
                ("\\.clang-format\\'" . conf-mode)
                ("\\.vimrc\\'"        . conf-mode)
                ("\\.project\\'"      . nxml-mode)
                ("\\.classpath\\'"    . nxml-mode))
              auto-mode-alist))


;;; Appearance

(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode text-mode conf-mode) . display-line-numbers-mode)
  :custom
  (display-line-numbers-width 3)
  (display-line-numbers-type 'relative))

(use-package vi-tilde-fringe
  :ensure t
  :init (global-vi-tilde-fringe-mode 1))

(advice-add 'load-theme :before
            (lambda (&rest _) (mapc #'disable-theme custom-enabled-themes)))

(defun my/apply-theme (dark)
  (let ((theme (if dark 'doom-gruvbox 'modus-operandi)))
    (unless (custom-theme-enabled-p theme)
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

(use-package emacs-solo-olivetti
  :ensure nil
  :load-path "lisp")


;;; Completion

(use-package icomplete
  :ensure nil
  :bind (:map icomplete-minibuffer-map
              ("SPC" . self-insert-command)
              ("TAB" . icomplete-force-complete)
              ("C-n" . icomplete-forward-completions)
              ("C-p" . icomplete-backward-completions)
              ("RET" . icomplete-force-complete-and-exit)
              ("C-j" . exit-minibuffer))
  :hook (after-init . icomplete-mode)
  :custom
  (icomplete-delay-completions-threshold 0)
  (icomplete-compute-delay 0)
  (icomplete-show-matches-on-no-input t)
  (icomplete-hide-common-prefix nil)
  (icomplete-prospects-height 1)
  (icomplete-separator " | ")
  (icomplete-with-completion-tables t)
  (icomplete-in-buffer t)
  (icomplete-max-delay-chars 0)
  (icomplete-scroll t)
  (icomplete-vertical-in-buffer-adjust-list t)
  (icomplete-vertical-render-prefix-indicator t)
  (icomplete-vertical-mode 'toggle)
  :config
  (set-face-attribute 'icomplete-selected-match nil
                      :background "#504945"
                      :weight 'bold
                      :inherit nil))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t)
  ;; (orderless-matching-styles '(orderless-literal orderless-regexp orderless-flex))
  )

(use-package yasnippet
  :ensure t
  :demand t
  :custom (yas-snippet-dirs (list (expand-file-name "snippets/" user-emacs-directory)))
  :bind (("C-c y" . yas-insert-snippet))
  :config (yas-global-mode 1))

(use-package company-statistics
  :ensure t
  :after company
  :config (company-statistics-mode 1))

(use-package company
  :ensure t
  :hook ((prog-mode text-mode) . company-mode)
  :bind (:map company-mode-map
              ("M-<tab>" . company-complete-selection)
              ("<tab>"   . company-indent-or-complete-common)
              ("TAB"     . company-indent-or-complete-common)
              :map company-active-map
              ("<tab>"   . company-complete-selection)
              ("TAB"     . company-complete-selection))
  :custom
  (company-idle-delay nil)
  (company-tooltip-align-annotations t)
  (company-selection-wrap-around t)
  (company-dabbrev-downcase nil)
  (company-dabbrev-ignore-case nil)
  (company-dabbrev-other-buffers t)
  (company-dabbrev-code-everywhere t)
  (company-transformers '(company-sort-by-statistics
                          company-sort-prefer-same-case-prefix))

  (company-frontends '(company-pseudo-tooltip-frontend
                       company-preview-if-just-one-frontend))
  (company-backends '((company-capf :with company-dabbrev-code company-yasnippet :separate)
                      (company-files :with company-yasnippet)
                      (company-dabbrev :with company-yasnippet :separate)))
  :config
  (define-advice company-show-doc-buffer (:around (&rest args) prot)
    (let ((help-window-select nil)
          (display-buffer-alist nil)
          (display-buffer-overriding-action
           '((display-buffer-reuse-mode-window display-buffer-below-selected)
             (window-height . 0.4)
             (post-command-select-window . nil))))
      (apply args))))

(use-package company-posframe
  :ensure t
  :after company
  :config
  (company-posframe-mode 1))


;;; Editing

(use-package prog-mode
  :ensure nil
  :config
  (font-lock-add-keywords
   nil '(("\\<\\(TODO\\|FIXME\\|HACK\\|XXX\\)\\>" 1 'warning prepend))))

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

(use-package hideshow
  :ensure nil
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

(use-package whitespace
  :ensure nil
  :hook (prog-mode . whitespace-mode)
  :custom
  (whitespace-style
   '(face tabs trailing space-before-tab newline indentation empty space-after-tab tab-mark))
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
  :hook (emacs-startup . global-jinx-mode)
  :bind ("M-$" . jinx-correct)
  :custom (jinx-languages "en_US ar"))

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


;;; Windows

(use-package window
  :ensure nil
  :custom
  (display-buffer-alist
   '(((or . ((derived-mode . occur-mode)
             (derived-mode . grep-mode)
             (derived-mode . Buffer-menu-mode)
             (derived-mode . log-view-mode)
             (derived-mode . xref--xref-buffer-mode)))
      (display-buffer-reuse-mode-window display-buffer-below-selected)
      (window-height . 0.45)
      (body-function . select-window))

     ("\\*\\(Backtrace\\|Warnings\\|Compile-Log\\|Messages\\|Bookmark List\\|Occur\\|eldoc\\)\\*"
      (display-buffer-in-side-window)
      (window-height . 0.35)
      (side . bottom)
      (slot . 0))

     ("\\*\\(Ibuffer\\)\\*"
      (display-buffer-in-side-window)
      (window-width . 100)
      (side . right)
      (slot . 1)))))

(use-package windmove
  :ensure nil
  :config
  (windmove-default-keybindings)
  (with-eval-after-load 'org
    (add-hook 'org-shiftup-final-hook #'windmove-up)
    (add-hook 'org-shiftdown-final-hook #'windmove-down)
    (add-hook 'org-shiftleft-final-hook #'windmove-left)
    (add-hook 'org-shiftright-final-hook #'windmove-right))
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

(use-package dired
  :ensure nil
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

(use-package isearch
  :ensure nil
  :hook (isearch-mode . deactivate-mark)
  :custom
  (isearch-lazy-count t)
  (lazy-count-prefix-format "(%s/%s) ")
  (lazy-count-suffix-format nil)
  (isearch-allow-motion t)
  (isearch-allow-scroll t)
  (isearch-repeat-on-direction-change t)
  (isearch-wrap-pause 'no-ding))

(use-package xref
  :ensure nil
  :custom
  (xref-search-program (if (executable-find "rg") 'ripgrep 'grep)))


;;; Project & Build

(use-package project
  :ensure nil
  :custom
  (project-vc-extra-root-markers '(".project" "Makefile" "package.json"))
  (project-compilation-buffer-name-function
   (lambda (_) (format "*compilation: %s*" (project-name (project-current)))))
  (project-switch-commands
   '((project-find-file "Find file" ?f)
     (magit-project-status "Magit" ?v)
     (project-dired "Dired" ?d)
     (project-compile "Compile" ?c)
     (project-eshell "Eshell" ?e)
     (project-kill-buffers "Kill buffers" ?k))))

(use-package compile
  :ensure nil
  :bind (("C-c c" . compile)
         ("C-c C" . recompile))
  :custom
  (compilation-scroll-output 'first-error)
  (compilation-ask-about-save nil)
  (compilation-always-kill t)
  :config
  (setq compilation-environment '("TERM=xterm-256color" "FORCE_COLOR=1"))
  (add-hook 'compilation-filter-hook #'ansi-color-compilation-filter))


;;; Version Control

(use-package diff
  :ensure nil
  :custom (diff-font-lock-syntax nil))

(use-package ediff
  :ensure nil
  :custom
  (ediff-split-window-function 'split-window-horizontally)
  (ediff-window-setup-function 'ediff-setup-windows-plain))

(use-package vc
  :ensure nil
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

  (defun git ()
    (interactive)
    (call-interactively 'magit-git-command-topdir))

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

(use-package emacs-solo-dired-gutter
  :ensure nil
  :load-path "lisp")


;;; Terminal

(use-package ghostel
  :ensure t
  :hook ((after-init . ghostel-status-indicator-mode)
         (after-init . ghostel-compile-global-mode)
         (after-init . ghostel-comint-global-mode)
         (after-init . ghostel-shell-command-global-mode)
         (eshell-load . ghostel-eshell-visual-command-mode))
  :bind ("C-x m" . ghostel)
  :config
  (require 'ghostel-eshell)
  (require 'ghostel-compile)
  (require 'ghostel-comint)
  (add-to-list 'ghostel-eval-cmds
               '("magit-status-setup-buffer" magit-status-setup-buffer))
  (add-to-list 'display-buffer-alist
               '((lambda (buf _)
                   (with-current-buffer buf
                     (or (derived-mode-p 'compilation-mode)
                         (bound-and-true-p ghostel-compile-toggle-mode))))
                 (display-buffer-at-bottom)
                 (window-height . 0.45)))
  (add-to-list 'display-buffer-alist
               '((lambda (buf _)
                   (and (or (derived-mode-p 'compilation-mode)
                            (bound-and-true-p ghostel-compile-toggle-mode))
                        (buffer-local-value 'buffer-file-name (get-buffer buf))))
                 (display-buffer-reuse-window
                  display-buffer-use-some-window)
                 (inhibit-same-window . t))))


(use-package ghostel
  :ensure t
  :hook ((after-init . ghostel-status-indicator-mode)
         (after-init . ghostel-compile-global-mode)
         (after-init . ghostel-comint-global-mode)
         (after-init . ghostel-shell-command-global-mode)
         (eshell-load . ghostel-eshell-visual-command-mode))
  :bind ("C-x m" . ghostel)
  :config
  (require 'ghostel-eshell)
  (require 'ghostel-compile)
  (require 'ghostel-comint)
  (add-to-list 'ghostel-eval-cmds
               '("magit-status-setup-buffer" magit-status-setup-buffer))
  (add-to-list 'display-buffer-alist
               '((lambda (buf _)
                   (with-current-buffer buf
                     (or (derived-mode-p 'compilation-mode)
                         (bound-and-true-p ghostel-compile-toggle-mode))))
                 (display-buffer-at-bottom)
                 (window-height . 0.45))))

(use-package ghostel-project
  :ensure nil
  :bind (:map project-prefix-map
              ("m" . ghostel-project)
              ("M" . ghostel-project-list-buffers))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t)
  (add-to-list 'project-switch-commands '(ghostel-project-list-buffers "Ghostel buffers") t)
  (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))


;;; Org

(use-package org
  :ensure nil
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

(use-package verb
  :ensure t
  :after org
  :custom (verb-json-use-mode 'json-ts-mode)
  :config
  (setq org-use-property-inheritance t)
  (keymap-set org-mode-map "C-c C-r" verb-command-map)
  (keymap-set verb-response-body-mode-map "q"
              (lambda () (interactive) (quit-window t))))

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


;;; Development

(use-package eldoc
  :ensure nil
  :custom
  (eldoc-help-at-pt t)
  (eldoc-echo-area-prefer-doc-buffer t)
  (eldoc-echo-area-use-multiline-p t)
  (eldoc-documentation-strategy 'eldoc-documentation-compose)
  :init (global-eldoc-mode 1))

(use-package emacs-solo-eldoc-box
  :ensure nil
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

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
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

(use-package eglot
  :ensure nil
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
  :hook ((java-mode java-ts-mode) . breadcrumb-local-mode)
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


;;; Emacs Lisp

(defun my/elisp-imenu-setup ()
  "Config navigation"
  (add-to-list 'imenu-generic-expression
               '("Sections" "^;;;+\\s-*\\(.+\\)$" 1))
  (add-to-list 'imenu-generic-expression
               '("Packages" "^\\s-*(use-package\\s-+\\(\\(?:\\sw\\|\\s_\\)+\\)" 1)))

(add-hook 'emacs-lisp-mode-hook #'my/elisp-imenu-setup)


;;; CC

(defun my/mark-function-body ()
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

(use-package cc-mode
  :ensure nil
  :custom
  (c-default-style '((java-mode . "java")
                     (awk-mode . "awk")
                     (other . "k&r")))
  :bind (:map c-mode-base-map ("C-c m b" . my/mark-function-body)))

(add-hook 'makefile-mode-hook (lambda () (setq-local indent-tabs-mode t)))

;; Formatting
(defun my/clang-format-buffer ()
  (interactive)
  (let ((bin (executable-find "clang-format")))
    (unless bin
      (user-error "Can't find `%s' in PATH" "clang-format"))
    (let ((src (current-buffer))
          (out (generate-new-buffer " *clang-format-output*"))
          (err-file (make-temp-file "clang-format-err"))
          (file (or buffer-file-name (buffer-name))))
      (unwind-protect
          (let ((status (call-process-region
                         (point-min) (point-max) bin
                         nil (list out err-file) nil
                         "--assume-filename" file)))
            (if (zerop status)
                (with-current-buffer src
                  (replace-buffer-contents out))
              (user-error "clang-format failed: %s"
                          (with-temp-buffer
                            (insert-file-contents err-file)
                            (string-trim (buffer-string))))))
        (kill-buffer out)
        (delete-file err-file)))))

(with-eval-after-load 'cc-mode
  (define-key c-mode-map (kbd "C-c =") #'my/clang-format-buffer))


;;; Java

(use-package better-jdtls-actions
  :ensure nil
  :load-path "lisp")

(use-package java-kit
  :vc (:url "https://github.com/LuciusChen/java-kit" :rev :newest)
  :commands (java-kit-mode)
  :hook ((java-mode java-ts-mode) .
         (lambda ()
           (local-set-key (kbd "C-c l") #'java-kit-mode)))
  :bind (:map java-kit-mode-map
              ("C-c t t" . java-kit-test)
              ("C-c t u" . java-kit-run-test)
              ("C-c t d" . java-kit-debug-test))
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

;; Formatting
(defun my/java-format-buffer ()
  (interactive)
  (let ((bin (executable-find "google-java-format")))
    (unless bin
      (user-error "Can't find `%s' in PATH" "google-java-format"))
    (let ((src (current-buffer))
          (out (generate-new-buffer " *gjf-output*"))
          (err-file (make-temp-file "gjf-err")))
      (unwind-protect
          (let ((status (call-process-region
                         (point-min) (point-max) bin
                         nil (list out err-file) nil
                         "--aosp" "-")))
            (if (zerop status)
                (with-current-buffer src
                  (replace-buffer-contents out))
              (user-error "google-java-format failed: %s"
                          (with-temp-buffer
                            (insert-file-contents err-file)
                            (string-trim (buffer-string))))))
        (kill-buffer out)
        (delete-file err-file)))))

(with-eval-after-load 'cc-mode
  (define-key java-mode-map (kbd "C-c =") #'my/java-format-buffer))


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
  :custom
  (web-mode-markup-indent-offset 2)
  (web-mode-css-indent-offset 2)
  (web-mode-code-indent-offset 2))

(use-package eslint-fix
  :ensure t
  :commands (eslint-fix))

(use-package emmet-mode
  :hook ((html-ts-mode sgml-mode css-ts-mode css-mode
                       js-jsx-mode js-ts-mode tsx-ts-mode web-mode)
         . emmet-mode)
  :bind (:map emmet-mode-keymap ("C-." . emmet-expand-line))
  :custom (emmet-move-cursor-between-quotes t)
  :config
  (add-to-list 'emmet-css-major-modes 'css-ts-mode)
  (dolist (mode '(js-ts-mode tsx-ts-mode))
    (add-to-list 'emmet-jsx-major-modes mode)))

(use-package sgml-mode
  :ensure nil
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
(with-eval-after-load 'eglot
  (put 'web-mode 'eglot-language-id "html")
  (put 'mhtml-mode 'eglot-language-id "html")
  (add-to-list 'eglot-server-programs
               '((mhtml-mode html-mode web-mode html-ts-mode sgml-mode)
                 "rass" "--" "vscode-html-language-server" "--stdio"
                 "--" "tailwindcss-language-server" "--stdio")))

;; Formatting
(defun my/prettier-format-buffer ()
  (interactive)
  (let ((bin (executable-find "prettier")))
    (unless bin
      (user-error "Can't find `%s' in PATH" "prettier"))
    (let ((src (current-buffer))
          (out (generate-new-buffer " *prettier-output*"))
          (err-file (make-temp-file "prettier-err"))
          (file (or buffer-file-name (buffer-name))))
      (unwind-protect
          (let ((status (call-process-region
                         (point-min) (point-max) bin
                         nil (list out err-file) nil
                         "--stdin-filepath" file)))
            (if (zerop status)
                (with-current-buffer src
                  (replace-buffer-contents out))
              (user-error "prettier failed: %s"
                          (with-temp-buffer
                            (insert-file-contents err-file)
                            (string-trim (buffer-string))))))
        (kill-buffer out)
        (delete-file err-file)))))

(dolist (hook '(js-mode-hook js-ts-mode-hook
                             typescript-ts-mode-hook tsx-ts-mode-hook
                             css-mode-hook css-ts-mode-hook
                             json-ts-mode-hook
                             html-mode-hook mhtml-mode-hook web-mode-hook))
  (add-hook hook (lambda () (local-set-key (kbd "C-c =") #'my/prettier-format-buffer))))

(use-package know-your-http-well
  :ensure t)


;;; XML

(use-package nxml-mode
  :ensure nil
  :custom
  (nxml-slash-auto-complete-flag t)
  (nxml-auto-insert-xml-declaration-flag t))


;;; SQL

(use-package sqlup-mode
  :ensure t
  :hook (sql-mode . sqlup-mode)
  :bind (:map sql-mode-map
              ("C-c q u" . sqlup-capitalize-keywords-in-region)))

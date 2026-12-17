;; -*- lexical-binding: t; -*-

(let ((dir (expand-file-name "themes" user-emacs-directory)))
  (add-to-list 'load-path dir)
  (add-to-list 'custom-theme-load-path dir))

(load-theme 'doom-gruvbox t)

(let ((mono-spaced-font "Iosevka")
      (proportionately-spaced-font "Sans"))
  (set-face-attribute 'default nil :family mono-spaced-font :height 130)
  (set-face-attribute 'fixed-pitch nil :family mono-spaced-font :height 1.0)
  (set-face-attribute 'variable-pitch nil :family proportionately-spaced-font :height 1.0))

(defun my/setup-arabic-font ()
  (when (display-graphic-p)
    (set-fontset-font t 'arabic (font-spec :family "Noto Sans Arabic") nil 'prepend)))

(if (daemonp)
    (add-hook 'server-after-make-frame-hook #'my/setup-arabic-font)
  (add-hook 'emacs-startup-hook #'my/setup-arabic-font))

(setq package-enable-at-startup nil
      frame-inhibit-implied-resize t
      inhibit-startup-screen t)

(dolist (setting '((menu-bar-lines . 0)
                   (tool-bar-lines . 0)
                   (vertical-scroll-bars . nil)
                   (left-fringe . 8)
                   (right-fringe . 0)))
  (add-to-list 'default-frame-alist setting))

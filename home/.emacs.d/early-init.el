;; -*- lexical-binding: t; -*-

;;; UI defaults
(setq package-enable-at-startup nil
      frame-inhibit-implied-resize t
      inhibit-startup-screen t)

(dolist (setting '((menu-bar-lines . 0)
                   (tool-bar-lines . 0)
                   (vertical-scroll-bars . nil)
                   (left-fringe . 8)
                   (right-fringe . 0)))
  (add-to-list 'default-frame-alist setting))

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

;;; Themes
(add-to-list 'custom-theme-load-path
             (expand-file-name "~/.dotfiles/home/.emacs.d/themes/"))

(let ((doom-dir (expand-file-name
                 "~/.dotfiles/home/.emacs.d/themes/doom-themes/")))
  (add-to-list 'load-path doom-dir)
  (add-to-list 'custom-theme-load-path doom-dir))
(load-theme 'doom-gruvbox t)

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

;;; Themes
(let ((theme-dir (expand-file-name "themes/" user-emacs-directory))
      (doom-dir (expand-file-name "themes/doom-themes/" user-emacs-directory)))
  (add-to-list 'custom-theme-load-path theme-dir)
  (add-to-list 'load-path doom-dir)
  (add-to-list 'custom-theme-load-path doom-dir))
(load-theme 'doom-gruvbox t)

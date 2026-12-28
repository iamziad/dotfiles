;;; freshcut-theme.el --- FreshCut colors, Gruber Darker style -*- lexical-binding: t; -*-

;; Face design based on gruber-darker-theme (MIT License):
;;   Copyright (C) 2013-2016 Alexey Kutepov a.k.a rexim
;;   Copyright (C) 2009-2010 Jason R. Blevins
;;   http://github.com/rexim/gruber-darker-theme
;; Colors from FreshCut by Dayle Rees (MIT License):
;;   https://github.com/daylerees/colour-schemes

;; Permission is hereby granted, free of charge, to any person
;; obtaining a copy of this software and associated documentation
;; files (the "Software"), to deal in the Software without
;; restriction, including without limitation the rights to use, copy,
;; modify, merge, publish, distribute, sublicense, and/or sell copies
;; of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:

;; The above copyright notice and this permission notice shall be
;; included in all copies or substantial portions of the Software.

;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
;; EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
;; MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
;; NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
;; BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
;; ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
;; CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;; SOFTWARE.

;;; Code:

(deftheme freshcut "FreshCut colors in the Gruber Darker style.")

(let ((fg      "#F8F8F2")
      (white   "#FFFFFF")
      (black   "#000000")
      (bg-1    "#101010")
      (bg      "#181818")
      (bg+1    "#282828")
      (bg+2    "#453D41")
      (bg+4    "#52494E")
      (comment "#737B84")
      (punct   "#939DA8")
      (yellow  "#E9EE00")
      (green   "#8FBE00")
      (lime    "#AEE239")
      (blue    "#00A8C6")
      (teal    "#4ECDC4")
      (orange  "#F7B83D")
      (red     "#E61F44")
      (search  "#3A4A55"))

  (custom-theme-set-faces
   'freshcut

   ;; Basics
   `(default ((t (:foreground ,fg :background ,bg))))
   `(cursor ((t (:background ,orange))))
   `(fringe ((t (:background unspecified :foreground ,bg+2))))
   `(vertical-border ((t (:foreground ,bg+2))))
   `(link ((t (:foreground ,teal :underline t))))
   `(link-visited ((t (:foreground ,blue :underline t))))
   `(match ((t (:background ,bg+4))))
   `(shadow ((t (:foreground ,comment))))
   `(minibuffer-prompt ((t (:foreground ,teal))))
   `(region ((t (:background ,bg+2 :extend t))))
   `(secondary-selection ((t (:background ,bg+2 :extend t))))
   `(highlight ((t (:background ,bg+1))))
   `(hl-line ((t (:background ,bg+1 :extend t))))
   `(trailing-whitespace ((t (:foreground ,black :background ,red))))
   `(tooltip ((t (:background ,bg+4 :foreground ,white))))
   `(line-number ((t (:inherit default :foreground ,bg+4))))
   `(line-number-current-line ((t (:inherit line-number :foreground ,yellow))))

   ;; Font lock
   `(font-lock-keyword-face ((t (:foreground ,blue :weight bold))))
   `(font-lock-builtin-face ((t (:foreground ,blue))))
   `(font-lock-comment-face ((t (:foreground ,comment))))
   `(font-lock-comment-delimiter-face ((t (:foreground ,comment))))
   `(font-lock-doc-face ((t (:foreground ,green))))
   `(font-lock-string-face ((t (:foreground ,yellow))))
   `(font-lock-number-face ((t (:foreground ,green))))
   `(font-lock-constant-face ((t (:foreground ,punct))))
   `(font-lock-type-face ((t (:foreground ,punct))))
   `(font-lock-preprocessor-face ((t (:foreground ,blue))))
   `(font-lock-function-name-face ((t (:foreground ,lime))))
   `(font-lock-variable-name-face ((t (:foreground ,fg))))
   `(font-lock-warning-face ((t (:foreground ,red))))

   ;; Search and parens
   `(isearch ((t (:foreground ,black :background ,fg))))
   `(isearch-fail ((t (:foreground ,black :background ,red))))
   `(lazy-highlight ((t (:foreground ,fg :background ,search))))
   `(show-paren-match ((t (:background ,bg+4))))
   `(show-paren-mismatch ((t (:background ,red))))

   ;; Mode line and tab bar
   `(mode-line ((t (:background ,bg+1 :foreground ,white))))
   `(mode-line-inactive ((t (:background ,bg+1 :foreground ,comment))))
   `(mode-line-buffer-id ((t (:weight normal))))
   `(tab-bar ((t (:background ,bg+1 :foreground ,bg+4))))
   `(tab-bar-tab ((t (:foreground ,yellow :weight bold))))
   `(tab-bar-tab-inactive ((t (:foreground ,comment))))

   ;; Completion
   `(completions-annotations ((t (:inherit shadow))))
   `(completions-common-part ((t (:foreground ,teal))))
   `(icomplete-selected-match ((t (:background ,bg+2))))
   `(vertico-current ((t (:background ,bg+1 :extend t))))
   `(orderless-match-face-0 ((t (:foreground ,teal))))
   `(orderless-match-face-1 ((t (:foreground ,yellow))))
   `(orderless-match-face-2 ((t (:foreground ,lime))))
   `(orderless-match-face-3 ((t (:foreground ,blue))))
   `(corfu-default ((t (:foreground ,fg :background ,bg+1))))
   `(corfu-current ((t (:foreground ,fg :background ,bg-1))))
   `(corfu-border ((t (:background ,bg+2))))
   `(corfu-bar ((t (:background ,bg+4))))
   `(company-tooltip ((t (:foreground ,fg :background ,bg+1))))
   `(company-tooltip-selection ((t (:foreground ,fg :background ,bg-1))))
   `(company-tooltip-common ((t (:foreground ,teal))))
   `(company-tooltip-annotation ((t (:foreground ,punct))))
   `(company-preview ((t (:foreground ,comment))))
   `(company-preview-common ((t (:foreground ,comment))))

   ;; Diagnostics and LSP
   `(flymake-error ((t (:underline (:style wave :color ,red)))))
   `(flymake-warning ((t (:underline (:style wave :color ,orange)))))
   `(flymake-note ((t (:underline (:style wave :color ,green)))))
   `(flycheck-error ((t (:underline (:style wave :color ,red)))))
   `(flycheck-warning ((t (:underline (:style wave :color ,orange)))))
   `(flycheck-info ((t (:underline (:style wave :color ,green)))))
   `(lsp-face-highlight-textual ((t (:background ,bg+2))))
   `(lsp-face-highlight-read ((t (:background ,bg+2))))
   `(lsp-face-highlight-write ((t (:background ,bg+2))))
   `(eglot-highlight-symbol-face ((t (:background ,bg+2))))

   ;; Compilation
   `(compilation-info ((t (:foreground ,green))))
   `(compilation-warning ((t (:foreground ,orange :weight bold))))
   `(compilation-error ((t (:foreground ,red))))
   `(compilation-mode-line-exit ((t (:foreground ,green :weight bold))))
   `(compilation-mode-line-fail ((t (:foreground ,red :weight bold))))

   ;; Diff and Magit: foreground only, like Gruber Darker
   `(diff-added ((t (:foreground ,green))))
   `(diff-removed ((t (:foreground ,red))))
   `(diff-hl-insert ((t (:foreground ,green :background ,green))))
   `(diff-hl-delete ((t (:foreground ,red :background ,red))))
   `(diff-hl-change ((t (:foreground ,orange :background ,orange))))
   `(magit-diff-added ((t (:foreground ,green))))
   `(magit-diff-added-highlight ((t (:foreground ,green :background ,bg+1))))
   `(magit-diff-removed ((t (:foreground ,red))))
   `(magit-diff-removed-highlight ((t (:foreground ,red :background ,bg+1))))
   `(magit-section-heading ((t (:foreground ,yellow :weight bold))))
   `(magit-section-highlight ((t (:background ,bg+1))))
   `(magit-branch-local ((t (:foreground ,teal))))
   `(magit-branch-remote ((t (:foreground ,green))))

   ;; Dired and Eshell
   `(dired-directory ((t (:foreground ,blue :weight bold))))
   `(dired-ignored ((t (:foreground ,comment))))
   `(eshell-ls-directory ((t (:foreground ,blue))))
   `(eshell-ls-executable ((t (:foreground ,green))))
   `(eshell-ls-symlink ((t (:foreground ,yellow))))

   ;; Org
   `(org-agenda-structure ((t (:foreground ,blue))))
   `(org-column ((t (:background ,bg-1))))
   `(org-column-title ((t (:background ,bg-1 :underline t :weight bold))))
   `(org-done ((t (:foreground ,green))))
   `(org-todo ((t (:foreground ,red))))
   `(org-upcoming-deadline ((t (:foreground ,yellow))))

   ;; Whitespace
   `(whitespace-space ((t (:foreground ,bg+1))))
   `(whitespace-tab ((t (:foreground ,bg+1))))
   `(whitespace-newline ((t (:foreground ,bg+2))))
   `(whitespace-trailing ((t (:background ,red :foreground ,red))))
   `(whitespace-line ((t (:background ,bg+2 :foreground ,red))))

   ;; Terminal colors
   `(ansi-color-black ((t (:foreground ,bg+2 :background ,bg+4))))
   `(ansi-color-red ((t (:foreground ,red :background ,red))))
   `(ansi-color-green ((t (:foreground ,green :background ,green))))
   `(ansi-color-yellow ((t (:foreground ,yellow :background ,yellow))))
   `(ansi-color-blue ((t (:foreground ,blue :background ,blue))))
   `(ansi-color-magenta ((t (:foreground ,punct :background ,punct))))
   `(ansi-color-cyan ((t (:foreground ,teal :background ,teal))))
   `(ansi-color-white ((t (:foreground ,fg :background ,white))))))

;;;###autoload
(when load-file-name
  (add-to-list 'custom-theme-load-path
               (file-name-as-directory (file-name-directory load-file-name))))

(provide-theme 'freshcut)

;;; freshcut-theme.el ends here

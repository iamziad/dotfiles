;;; fresh-cut-theme.el --- FreshCut colors for Emacs -*- lexical-binding: t; -*-

;; Original palette: FreshCut by Dayle Rees.
;; Copyright (c) 2014 Dayle Rees.
;; The original Sublime Text / TextMate theme was released under the MIT License.
;; This Emacs adaptation preserves its palette and translates its syntax roles
;; into Emacs faces.  It is distributed under the same terms.
;;
;; Permission is hereby granted, free of charge, to any person obtaining a copy
;; of this software and associated documentation files (the "Software"), to deal
;; in the Software without restriction, including without limitation the rights
;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;; copies of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:
;;
;; The above copyright notice and this permission notice shall be included in
;; all copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
;; THE SOFTWARE.

;;; Commentary:
;; A dark theme based on Dayle Rees' FreshCut color scheme.
;;
;; To use:
;;   (add-to-list 'custom-theme-load-path "~/.config/emacs/themes/")
;;   (load-theme 'fresh-cut t)
;;
;; Copy this file into the directory above (or another directory on
;; `custom-theme-load-path').

;;; Code:

(deftheme fresh-cut
  "A dark Emacs theme based on Dayle Rees' FreshCut color scheme.")

(let* (;; Base editor colors.
       (bg "#181818")
       (fg "#F8F8F2")
       (cursor-fg "#F8F8F0")
       (surface "#383939")
       (deep-bg "#282828")
       (border-muted "#565858")
       (muted "#737B84")
       (soft-fg "#939DA8")
       (bright "#FFFFFF")
       (black "#000000")

       ;; Selection and search.
       (selection "#304447")
       (selection-alt "#006A7D")
       (search-bg "#FFE792")

       ;; Syntax colors.
       (teal "#4ECDC4")
       (cyan "#00A8C6")
       (green "#AEE239")
       (lime "#8FBE00")
       (yellow "#E9EE00")
       (orange "#F7B83D")
       (red "#E61F44")
       (pale-blue "#C8D7E8")
       (comment-delimiter "#565E66")

       ;; Diff and version-control colors.
       (diff-header "#75715E")
       (diff-green "#A6E22E")
       (diff-green-bg "#303A2B")
       (diff-red-bg "#29383A")
       (diff-yellow "#E6DB74")
       (diff-yellow-bg "#3D3A2D")
       (diff-refine-added-bg "#49652F")
       (diff-refine-changed-bg "#665C2D")
       (git-added "#A7DA1E")
       (diff-added-highlight-bg "#384A30")
       (diff-removed-highlight-bg "#304447"))
  (custom-theme-set-faces
 'fresh-cut

 ;; Core palette and editor chrome.
 `(default ((t (:foreground ,fg :background ,bg))))
 `(cursor ((t (:foreground ,bg :background ,cursor-fg))))
 `(fixed-pitch ((t (:inherit default))))
 `(variable-pitch ((t (:inherit default))))
 `(fringe ((t (:foreground ,muted :background ,bg))))
 `(vertical-border ((t (:foreground ,border-muted :background ,bg))))
 `(border ((t (:foreground ,deep-bg))))
 `(shadow ((t (:foreground ,muted))))
 `(highlight ((t (:foreground ,fg :background ,surface))))
 `(hl-line ((t (:background ,surface))))
 `(region ((t (:foreground ,bright :background ,selection))))
 `(secondary-selection ((t (:foreground ,bright :background ,selection-alt))))
 `(minibuffer-prompt ((t (:foreground ,teal :weight bold))))
 `(escape-glyph ((t (:foreground ,orange))))
 `(trailing-whitespace ((t (:background ,red))))
 `(whitespace-space ((t (:foreground ,surface))))
 `(whitespace-tab ((t (:foreground ,border-muted))))
 `(whitespace-newline ((t (:foreground ,border-muted))))
 `(whitespace-trailing ((t (:foreground ,fg :background ,red))))

 ;; Search, matching, and parens.
 `(isearch ((t (:foreground ,black :background ,search-bg :weight bold))))
 `(isearch-fail ((t (:foreground ,fg :background ,red))))
 `(lazy-highlight ((t (:foreground ,bright :background ,selection))))
 `(match ((t (:foreground ,bg :background ,teal :weight bold))))
 `(show-paren-match ((t (:foreground ,bg :background ,teal :weight bold))))
 `(show-paren-mismatch ((t (:foreground ,bright :background ,red :weight bold))))

 ;; Line numbers and mode/header lines.
 `(line-number ((t (:foreground ,muted :background ,bg))))
 `(line-number-current-line ((t (:foreground ,teal :background ,bg :weight normal))))
 `(mode-line ((t (:foreground ,fg :background ,deep-bg :box (:line-width 1 :color ,deep-bg)))))
 `(mode-line-inactive ((t (:foreground ,soft-fg :background ,surface :box (:line-width 1 :color ,surface)))))
 `(mode-line-buffer-id ((t (:foreground ,fg :weight normal))))
 `(mode-line-emphasis ((t (:foreground ,green :weight bold))))
 `(header-line ((t (:foreground ,fg :background ,surface :box (:line-width 1 :color ,surface)))))
 `(tab-bar ((t (:foreground ,soft-fg :background ,deep-bg))))
 `(tab-bar-tab ((t (:foreground ,fg :background ,surface :weight bold))))
 `(tab-bar-tab-inactive ((t (:foreground ,soft-fg :background ,deep-bg))))
 `(tab-line ((t (:foreground ,soft-fg :background ,deep-bg))))
 `(tab-line-tab ((t (:foreground ,fg :background ,surface))))
 `(tab-line-tab-current ((t (:foreground ,fg :background ,surface :weight bold))))
 `(tab-line-tab-inactive ((t (:foreground ,soft-fg :background ,deep-bg))))

 ;; Font lock: translated from the original TextMate scopes.
 `(font-lock-comment-face ((t (:foreground ,muted :slant italic))))
 `(font-lock-comment-delimiter-face ((t (:foreground ,comment-delimiter :slant italic))))
 `(font-lock-doc-face ((t (:foreground ,soft-fg :slant italic))))
 `(font-lock-string-face ((t (:foreground ,yellow))))
 `(font-lock-doc-markup-face ((t (:foreground ,teal :weight bold))))
 `(font-lock-keyword-face ((t (:foreground ,pale-blue))))
 `(font-lock-builtin-face ((t (:foreground ,teal))))
 `(font-lock-function-name-face ((t (:foreground ,green))))
 `(font-lock-variable-name-face ((t (:foreground ,fg))))
 `(font-lock-type-face ((t (:foreground ,teal))))
 `(font-lock-constant-face ((t (:foreground ,cyan))))
 `(font-lock-warning-face ((t (:foreground ,orange :weight bold))))
 `(font-lock-negation-char-face ((t (:foreground ,red :weight bold))))
 `(font-lock-preprocessor-face ((t (:foreground ,cyan))))
 `(font-lock-regexp-grouping-backslash ((t (:foreground ,teal :weight bold))))
 `(font-lock-regexp-grouping-construct ((t (:foreground ,green :weight bold))))

 ;; Common semantic faces used by language modes and LSP clients.
 `(c-annotation-face ((t (:foreground ,teal))))
 `(elisp-shorthand-font-lock-face ((t (:foreground ,teal))))
 `(eldoc-highlight-function-argument ((t (:foreground ,yellow :weight bold))))
 `(eglot-highlight-symbol-face ((t (:background ,surface :weight bold))))
 `(lsp-face-highlight-textual ((t (:background ,surface))))
 `(lsp-face-highlight-read ((t (:background ,surface :underline t))))
 `(lsp-face-highlight-write ((t (:background ,surface :weight bold :underline t))))
 `(flymake-error ((t (:underline (:style wave :color ,red)))))
 `(flymake-warning ((t (:underline (:style wave :color ,orange)))))
 `(flymake-note ((t (:underline (:style wave :color ,teal)))))
 `(flycheck-error ((t (:underline (:style wave :color ,red)))))
 `(flycheck-warning ((t (:underline (:style wave :color ,orange)))))
 `(flycheck-info ((t (:underline (:style wave :color ,teal)))))

 ;; Completion interfaces: Vertico, Corfu, and Company.
 `(completions-common-part ((t (:foreground ,teal :weight bold))))
 `(completions-first-difference ((t (:foreground ,green :weight bold))))
 `(vertico-current ((t (:foreground ,fg :background ,surface))))
 `(corfu-default ((t (:foreground ,fg :background ,surface))))
 `(corfu-current ((t (:foreground ,bright :background ,selection))))
 `(corfu-border ((t (:background ,border-muted))))
 `(corfu-bar ((t (:background ,teal))))
 `(corfu-annotations ((t (:foreground ,soft-fg :slant italic))))
 `(company-tooltip ((t (:foreground ,fg :background ,surface))))
 `(company-tooltip-selection ((t (:foreground ,bright :background ,selection))))
 `(company-tooltip-common ((t (:foreground ,teal :weight bold))))
 `(company-tooltip-common-selection ((t (:foreground ,bright :weight bold))))
 `(company-tooltip-annotation ((t (:foreground ,soft-fg :slant italic))))
 `(company-tooltip-annotation-selection ((t (:foreground ,fg :slant italic))))
 `(company-scrollbar-bg ((t (:background ,bg))))
 `(company-scrollbar-fg ((t (:background ,muted))))
 `(company-preview ((t (:foreground ,soft-fg :background ,bg))))
 `(company-preview-common ((t (:foreground ,teal :background ,bg))))

 ;; Diff and version-control faces.
 `(diff-header ((t (:foreground ,diff-header :background ,surface))))
 `(diff-file-header ((t (:foreground ,pale-blue :background ,surface :weight bold))))
 `(diff-hunk-header ((t (:foreground ,soft-fg :background ,surface))))
 `(diff-added ((t (:foreground ,diff-green :background ,diff-green-bg))))
 `(diff-removed ((t (:foreground ,cyan :background ,diff-red-bg))))
 `(diff-changed ((t (:foreground ,diff-yellow :background ,diff-yellow-bg))))
 `(diff-refine-added ((t (:foreground ,fg :background ,diff-refine-added-bg))))
 `(diff-refine-removed ((t (:foreground ,fg :background ,selection-alt))))
 `(diff-refine-changed ((t (:foreground ,fg :background ,diff-refine-changed-bg))))
 `(git-gutter:deleted ((t (:foreground ,red))))
 `(git-gutter:modified ((t (:foreground ,orange))))
 `(git-gutter:added ((t (:foreground ,git-added))))
 `(git-gutter+-deleted ((t (:foreground ,red))))
 `(git-gutter+-modified ((t (:foreground ,orange))))
 `(git-gutter+-added ((t (:foreground ,git-added))))
 `(magit-section-heading ((t (:foreground ,teal :weight bold))))
 `(magit-branch-local ((t (:foreground ,green))))
 `(magit-branch-remote ((t (:foreground ,lime))))
 `(magit-tag ((t (:foreground ,diff-yellow))))
 `(magit-hash ((t (:foreground ,soft-fg))))
 `(magit-diff-added ((t (:foreground ,diff-green :background ,diff-green-bg))))
 `(magit-diff-added-highlight ((t (:foreground ,diff-green :background ,diff-added-highlight-bg))))
 `(magit-diff-removed ((t (:foreground ,cyan :background ,diff-red-bg))))
 `(magit-diff-removed-highlight ((t (:foreground ,cyan :background ,diff-removed-highlight-bg))))
 `(magit-diff-context ((t (:foreground ,soft-fg :background ,bg))))
 `(magit-diff-context-highlight ((t (:foreground ,fg :background ,surface))))
 `(magit-diff-hunk-heading ((t (:foreground ,soft-fg :background ,surface))))
 `(magit-diff-hunk-heading-highlight ((t (:foreground ,fg :background ,border-muted))))
 `(magit-diff-file-heading ((t (:foreground ,pale-blue :weight bold))))
 `(magit-diff-file-heading-highlight ((t (:foreground ,teal :background ,surface :weight bold))))
 `(magit-status-heading ((t (:foreground ,teal :weight bold))))
 `(magit-log-author ((t (:foreground ,green))))
 `(magit-log-date ((t (:foreground ,soft-fg))))
 `(magit-sequence-head ((t (:foreground ,green :weight bold))))
 `(magit-sequence-drop ((t (:foreground ,red))))
 `(magit-sequence-pick ((t (:foreground ,teal))))

 ;; Dired and file-name presentation.
 `(dired-directory ((t (:foreground ,teal :weight bold))))
 `(dired-flagged ((t (:foreground ,red :weight bold))))
 `(dired-header ((t (:foreground ,pale-blue :weight bold))))
 `(dired-ignored ((t (:foreground ,muted))))
 `(dired-marked ((t (:foreground ,orange :weight bold))))
 `(dired-symlink ((t (:foreground ,cyan))))
 `(dired-warning ((t (:foreground ,orange))))

 ;; Org mode.
 `(org-level-1 ((t (:foreground ,cyan :weight bold))))
 `(org-level-2 ((t (:foreground ,teal :weight bold))))
 `(org-level-3 ((t (:foreground ,green :weight bold))))
 `(org-level-4 ((t (:foreground ,pale-blue :weight bold))))
 `(org-level-5 ((t (:foreground ,diff-yellow :weight bold))))
 `(org-level-6 ((t (:foreground ,lime :weight bold))))
 `(org-level-7 ((t (:foreground ,soft-fg :weight bold))))
 `(org-level-8 ((t (:foreground ,fg :weight bold))))
 `(org-link ((t (:foreground ,teal :underline t))))
 `(org-code ((t (:foreground ,yellow))))
 `(org-verbatim ((t (:foreground ,lime))))
 `(org-block ((t (:foreground ,fg :background ,surface))))
 `(org-block-begin-line ((t (:foreground ,muted :background ,surface))))
 `(org-block-end-line ((t (:foreground ,muted :background ,surface))))
 `(org-meta-line ((t (:foreground ,soft-fg :slant italic))))
 `(org-document-title ((t (:foreground ,teal :weight bold :height 1.3))))
 `(org-document-info ((t (:foreground ,green))))
 `(org-document-info-keyword ((t (:foreground ,soft-fg))))
 `(org-todo ((t (:foreground ,orange :weight bold))))
 `(org-done ((t (:foreground ,lime :weight bold))))
 `(org-warning ((t (:foreground ,red :weight bold))))
 `(org-date ((t (:foreground ,teal :underline t))))
 `(org-agenda-date ((t (:foreground ,teal :weight bold))))
 `(org-agenda-date-today ((t (:foreground ,green :weight bold :underline t))))
 `(org-agenda-structure ((t (:foreground ,cyan :weight bold))))
 `(org-checkbox ((t (:foreground ,teal :weight bold))))
 `(org-table ((t (:foreground ,pale-blue))))
 `(org-special-keyword ((t (:foreground ,soft-fg))))
 `(org-tag ((t (:foreground ,lime :weight normal))))
 `(org-quote ((t (:foreground ,soft-fg :slant italic :background ,surface))))
 `(org-ellipsis ((t (:foreground ,muted :underline nil))))

 ;; Compilation, diagnostics, and help buffers.
 `(compilation-error ((t (:foreground ,red :weight bold))))
 `(compilation-warning ((t (:foreground ,orange :weight bold))))
 `(compilation-info ((t (:foreground ,teal))))
 `(compilation-line-number ((t (:foreground ,lime))))
 `(compilation-column-number ((t (:foreground ,lime))))
 `(error ((t (:foreground ,red :weight bold))))
 `(warning ((t (:foreground ,orange :weight bold))))
 `(success ((t (:foreground ,green :weight bold))))
 `(help-key-binding ((t (:foreground ,yellow :weight bold))))
 `(info-title-1 ((t (:foreground ,teal :weight bold :height 1.3))))
 `(info-title-2 ((t (:foreground ,cyan :weight bold :height 1.2))))
 `(info-title-3 ((t (:foreground ,green :weight bold))))
 `(info-title-4 ((t (:foreground ,pale-blue :weight bold))))
 `(widget-field ((t (:foreground ,fg :background ,surface))))
 `(widget-button ((t (:foreground ,teal :weight bold))))
 `(widget-button-pressed ((t (:foreground ,green :weight bold))))

 ;; Rainbow Delimiters.
 `(rainbow-delimiters-depth-1-face ((t (:foreground ,teal))))
 `(rainbow-delimiters-depth-2-face ((t (:foreground ,green))))
 `(rainbow-delimiters-depth-3-face ((t (:foreground ,diff-yellow))))
 `(rainbow-delimiters-depth-4-face ((t (:foreground ,cyan))))
 `(rainbow-delimiters-depth-5-face ((t (:foreground ,lime))))
 `(rainbow-delimiters-depth-6-face ((t (:foreground ,pale-blue))))
 `(rainbow-delimiters-depth-7-face ((t (:foreground ,orange))))
 `(rainbow-delimiters-depth-8-face ((t (:foreground ,soft-fg))))
 `(rainbow-delimiters-depth-9-face ((t (:foreground ,yellow))))
 `(rainbow-delimiters-unmatched-face ((t (:foreground ,bright :background ,red :weight bold))))

 ;; Links and buttons.
 `(link ((t (:foreground ,teal :underline t))))
 `(link-visited ((t (:foreground ,cyan :underline t))))
 `(button ((t (:foreground ,teal :underline t))))
 `(isearch-lazy-highlight-face ((t (:foreground ,bright :background ,selection))))

 ;; Orderless
 `(orderless-match-face-0 ((t (:foreground ,teal :weight bold))))
 `(orderless-match-face-1 ((t (:foreground ,green :weight bold))))
 `(orderless-match-face-2 ((t (:foreground ,orange :weight bold))))
 `(orderless-match-face-3 ((t (:foreground ,cyan :weight bold))))
 ))

(provide-theme 'fresh-cut)

;;; fresh-cut-theme.el ends here

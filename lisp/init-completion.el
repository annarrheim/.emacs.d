;;; init-completion.el --- Minibuffer and in-buffer completion -*- lexical-binding: t; -*-

;;; Commentary:
;; The "small, composable" stack built on Emacs' own completion API:
;;   vertico    vertical minibuffer UI
;;   orderless  match space-separated pieces in any order
;;   marginalia annotations in the minibuffer
;;   consult    search/navigation commands
;;   embark     act on the thing at point or the current candidate
;;   corfu+cape in-buffer completion popup

;;; Code:

(use-package vertico
  :demand t
  :custom
  (vertico-cycle t)
  (vertico-count 15)
  (vertico-resize nil)
  :config
  (vertico-mode 1))

;; Delete a whole path component with DEL in file prompts.
(use-package vertico-directory
  :ensure nil                           ; part of vertico
  :after vertico
  :bind (:map vertico-map
              ("RET"   . vertico-directory-enter)
              ("DEL"   . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-ignore-case t)
  (read-file-name-completion-ignore-case t)
  (read-buffer-completion-ignore-case t))

(use-package marginalia
  :demand t
  :bind (:map minibuffer-local-map ("M-A" . marginalia-cycle))
  :config
  (marginalia-mode 1))

(use-package consult
  :bind (("C-x b"   . consult-buffer)
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x p b" . consult-project-buffer)
         ("C-x r b" . consult-bookmark)
         ("M-y"     . consult-yank-pop)
         ("M-g g"   . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g i"   . consult-imenu)
         ("M-o"     . consult-imenu)    ; like VS Code's "Go to symbol"
         ("M-g I"   . consult-imenu-multi)
         ("M-g e"   . consult-compile-error)
         ("M-g f"   . consult-flymake)
         ("M-g o"   . consult-outline)
         ("M-g m"   . consult-mark)
         ("M-s l"   . consult-line)
         ("M-s L"   . consult-line-multi)
         ("M-s r"   . consult-ripgrep)
         ("M-s g"   . consult-git-grep)
         ("M-s f"   . consult-fd)
         ("C-c h"   . consult-history)         :map isearch-mode-map
         ("M-s l"   . consult-line)
         :map minibuffer-local-map
         ("M-r"     . consult-history))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref)
  (consult-narrow-key "<")
  (consult-preview-key '(:debounce 0.2 any)))

;; --- Ctrl+Tab: recent buffers ------------------------------------------------
;; Works like an editor tab switcher: C-<tab> opens the buffer list with the
;; previous buffer already selected (with preview).  Keep tapping C-<tab> /
;; C-S-<tab> to move through the list, RET to switch, C-g to cancel.
;; C-<tab> RET toggles between the two most recent buffers.
;; Bound with bind-key* so modes like Magit and Org don't shadow it.
(defun my/recent-buffer-next ()
  "Open the recent-buffer switcher, or select the next entry if it's open."
  (interactive)
  (if (minibufferp)
      (vertico-next)
    (consult-buffer)))

(defun my/recent-buffer-previous ()
  "Select the previous entry in the recent-buffer switcher."
  (interactive)
  (if (minibufferp)
      (vertico-previous)
    (consult-buffer)))

(bind-key* "C-<tab>" #'my/recent-buffer-next)
(bind-key* "C-S-<tab>" #'my/recent-buffer-previous)
(bind-key* "C-S-<iso-lefttab>" #'my/recent-buffer-previous) ; what X/GTK sends

(use-package embark
  :bind (("C-."   . embark-act)
         ("C-;"   . embark-dwim)
         ("C-h B" . embark-bindings))
  :custom
  (prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; --- In-buffer completion ---------------------------------------------------
(use-package corfu
  :hook (after-init . global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  (corfu-quit-no-match 'separator)
  (corfu-popupinfo-delay '(0.5 . 0.2))
  (tab-always-indent 'complete)
  (text-mode-ispell-word-completion nil)
  :config
  (corfu-popupinfo-mode 1)
  (corfu-history-mode 1)
  (add-to-list 'savehist-additional-variables 'corfu-history))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file))

;;; init-completion.el ends here

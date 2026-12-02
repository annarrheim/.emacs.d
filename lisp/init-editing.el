;;; init-editing.el --- Editing helpers -*- lexical-binding: t; -*-

;;; Code:

;; --- Built-in ---------------------------------------------------------------
(delete-selection-mode 1)               ; typing replaces the region
(electric-pair-mode 1)                  ; auto-close brackets and quotes
(repeat-mode 1)                         ; e.g. C-x o o o to cycle windows
(add-hook 'prog-mode-hook #'subword-mode)

;; Trim trailing whitespace only on lines you edited.
(use-package ws-butler
  :hook (prog-mode . ws-butler-mode))

;; Respect .editorconfig files (built in since Emacs 30).
(editorconfig-mode 1)

;; --- Packages ---------------------------------------------------------------
;; Visual undo tree: C-x u
(use-package vundo
  :bind ("C-x u" . vundo)
  :custom (vundo-glyph-alist vundo-unicode-symbols))

;; --- Jump anywhere (avy) ----------------------------------------------------
;; Press M-j (or C-'), type a few characters of where you want to go, pause,
;; then type the label that appears there.  Works across all visible windows.
;;
;; Before typing the label you can press an action key to do something other
;; than jump (press ? to list them):
;;   x kill & move  X kill & stay  n copy  y paste here  t teleport here
;;   m mark  z zap to target  i ispell  . embark-act
(use-package avy
  :init
  (bind-key* "M-j" #'avy-goto-char-timer) ; replaces indent-new-comment-line
  (bind-key* "C-'" #'avy-goto-char-timer) ; Org binds C-' too; ours wins
  :bind (("M-g w" . avy-goto-word-1)
         ("M-g l" . avy-goto-line)
         ("M-g c" . avy-goto-char-2)
         ("M-g r" . avy-resume)
         :map isearch-mode-map
         ("M-j"   . avy-isearch))       ; jump to any isearch match
  :custom
  (avy-all-windows t)
  (avy-timeout-seconds 0.35)
  (avy-style 'at-full)
  (avy-background t)                    ; dim text so labels stand out
  (avy-single-candidate-jump t)
  (avy-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l)) ; home row
  :config
  (defun my/avy-action-embark (pt)
    "Run `embark-act' on the thing at PT, then return."
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window (cdr (ring-ref avy-ring 0))))
    t)
  ;; Action keys must not clash with the label keys above.
  (setf (alist-get ?. avy-dispatch-alist) #'my/avy-action-embark))

;; Expand the region by semantic units (uses tree-sitter when available).
(use-package expreg
  :bind (("C-=" . expreg-expand)
         ("C--" . expreg-contract)))

;; Edit a grep/ripgrep result buffer and write the changes back: in a consult
;; result, press C-. E to export, then C-c C-p to start editing.
(use-package wgrep
  :custom (wgrep-auto-save-buffer t))

;; Window switching by number: s-o (M-o is imenu, see init-completion.el)
(use-package ace-window
  :bind ("s-o" . ace-window)
  :custom (aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l)))

;;; init-editing.el ends here

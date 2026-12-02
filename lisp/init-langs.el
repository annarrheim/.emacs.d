;;; init-langs.el --- Per-language setup -*- lexical-binding: t; -*-

;;; Commentary:
;; Most languages get their major mode from treesit-auto (init-dev.el).
;; This file adds the bits that differ per language: LSP and formatting.

;;; Code:

;; Start Eglot automatically in these modes (when the server is installed).
(dolist (hook '(rust-ts-mode-hook
                python-ts-mode-hook
                go-ts-mode-hook
                typescript-ts-mode-hook
                tsx-ts-mode-hook
                js-ts-mode-hook
                c-ts-mode-hook
                c++-ts-mode-hook))
  (add-hook hook #'eglot-ensure))

;; --- Rust -------------------------------------------------------------------
;; Needs: rustup component add rust-analyzer
(with-eval-after-load 'eglot
  (setf (alist-get '(rust-ts-mode rust-mode) eglot-server-programs nil nil #'equal)
        '("rust-analyzer" :initializationOptions
          (:check (:command "clippy")))))

(defun my/rust-format-on-save ()
  "Format Rust buffers with rust-analyzer (rustfmt) on save."
  (add-hook 'before-save-hook #'eglot-format-buffer nil t))
(add-hook 'rust-ts-mode-hook #'my/rust-format-on-save)

;; --- Elisp ------------------------------------------------------------------
;; C-c C-c re-evaluates the buffer: handy when editing this config.
(keymap-set emacs-lisp-mode-map "C-c C-c" #'eval-buffer)

;; --- Data / docs ------------------------------------------------------------
(use-package markdown-mode
  :mode ("README\\.md\\'" . gfm-mode)
  :custom (markdown-fontify-code-blocks-natively t))

;; GTK .ui / XML files.
(add-to-list 'auto-mode-alist '("\\.ui\\'" . nxml-mode))

;;; init-langs.el ends here

;;; quick.el --- Minimal settings for `em' (emacs -nw -Q) -*- lexical-binding: t; -*-

;;; Commentary:
;; Loaded by bin/em after -Q, never by init.el.  Built-in settings only:
;; no packages, no `require' of anything slow, so startup stays instant.

;;; Code:

(setq inhibit-startup-screen t
      initial-scratch-message nil
      ring-bell-function #'ignore
      use-short-answers t
      require-final-newline t
      create-lockfiles nil
      vc-follow-symlinks t)

;; Keep backups and auto-saves out of the edited directory, in the same
;; var/ the full config uses.
(let ((var (expand-file-name "var/" (file-name-directory
                                     (directory-file-name
                                      (file-name-directory load-file-name))))))
  (setq backup-directory-alist `(("." . ,(expand-file-name "backups/" var)))
        auto-save-file-name-transforms
        `((".*" ,(expand-file-name "auto-save/" var) t))
        auto-save-list-file-prefix nil
        backup-by-copying t))

(setq-default indent-tabs-mode nil
              tab-width 2
              fill-column 72           ; good for commit messages
              left-margin-width 2      ; horizontal padding
              right-margin-width 2)
;; No fringe in a terminal, so `indicate-empty-lines' would do nothing here.

(setq standard-indent 2
      smie-indent-basic 2
      sh-basic-offset 2
      c-basic-offset 2
      js-indent-level 2
      css-indent-offset 2)

(menu-bar-mode -1)
(xterm-mouse-mode 1)
(column-number-mode 1)
(show-paren-mode 1)
(delete-selection-mode 1)

;; Wrap prose (commit messages, markdown) at fill-column.
(add-hook 'text-mode-hook #'auto-fill-mode)

;;; quick.el ends here

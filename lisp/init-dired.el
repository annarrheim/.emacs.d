;;; init-dired.el --- Enhanced built-in Dired -*- lexical-binding: t; -*-

;;; Commentary:
;; Built-in Dired with modern settings, plus:
;;   diredfl          Dired+ colours (the font-lock part of Dired+, on MELPA)
;;   nerd-icons-dired file icons (only when the Nerd font is installed)
;;
;; Useful keys: C-x C-j jump to the current file's dir, ( toggle details,
;; C-x C-q edit names inline (wdired, C-c C-c to save), ^ go up.

;;; Code:

(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
              ("<backspace>" . dired-up-directory))
  :hook (dired-mode . hl-line-mode)
  :custom
  (dired-listing-switches "-alh --group-directories-first -v")
  (dired-kill-when-opening-new-dired-buffer t) ; one Dired buffer, not dozens
  (dired-dwim-target t)                 ; copy/move to the other Dired window
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'top)
  (dired-create-destination-dirs 'ask)
  (dired-auto-revert-buffer #'dired-directory-changed-p)
  (dired-vc-rename-file t)              ; renames go through git mv
  (dired-free-space 'separate)
  (dired-mouse-drag-files t)            ; drag files out to other apps
  (delete-by-moving-to-trash t))

(use-package wdired
  :ensure nil
  :custom
  (wdired-allow-to-change-permissions t)
  (wdired-create-parent-directories t))

(use-package diredfl
  :hook (dired-mode . diredfl-mode))

(use-package nerd-icons-dired
  :hook (dired-mode . my/dired-icons))

(defun my/dired-icons ()
  "Show icons in Dired when the Nerd font is installed."
  (when (and (fboundp 'my/icons-available-p) (my/icons-available-p))
    (nerd-icons-dired-mode 1)))

;;; init-dired.el ends here

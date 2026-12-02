;;; init-defaults.el --- Built-in behaviour and performance -*- lexical-binding: t; -*-

;;; Commentary:
;; Only built-in settings here, so this module works even offline.

;;; Code:

;; --- Performance ------------------------------------------------------------
(setq read-process-output-max (* 4 1024 1024) ; faster LSP/subprocess I/O
      process-adaptive-read-buffering nil
      inhibit-compacting-font-caches t
      fast-but-imprecise-scrolling t
      redisplay-skip-fontification-on-input t
      idle-update-delay 1.0)

;; Long lines: right-to-left text support is costly and we rarely need it.
(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)
(global-so-long-mode 1)

;; --- Files ------------------------------------------------------------------
(setq backup-directory-alist `(("." . ,(expand-file-name "backups/" my/var-dir)))
      auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-save/" my/var-dir) t))
      auto-save-list-file-prefix (expand-file-name "auto-save/.saves-" my/var-dir)
      backup-by-copying t
      version-control t
      delete-old-versions t
      create-lockfiles nil
      require-final-newline t
      vc-follow-symlinks t
      find-file-visit-truename t)
(make-directory (expand-file-name "auto-save/" my/var-dir) t)

;; Reload files changed on disk (e.g. by git).
(setq auto-revert-avoid-polling t
      auto-revert-check-vc-info t
      global-auto-revert-non-file-buffers t)
(global-auto-revert-mode 1)

;; --- History ----------------------------------------------------------------
(setq savehist-file (expand-file-name "history" my/var-dir)
      history-length 1000
      history-delete-duplicates t
      savehist-additional-variables '(search-ring regexp-search-ring kill-ring))
(savehist-mode 1)

(setq save-place-file (expand-file-name "places" my/var-dir))
(save-place-mode 1)

(setq recentf-save-file (expand-file-name "recentf" my/var-dir)
      recentf-max-saved-items 300
      recentf-auto-cleanup 'never)          ; cleanup on startup is slow over TRAMP
(add-hook 'after-init-hook #'recentf-mode)

(setq bookmark-default-file (expand-file-name "bookmarks" my/var-dir)
      project-list-file (expand-file-name "projects" my/var-dir)
      transient-history-file (expand-file-name "transient/history.el" my/var-dir)
      tramp-persistency-file-name (expand-file-name "tramp" my/var-dir))

;; --- General behaviour ------------------------------------------------------
(setq use-short-answers t
      confirm-kill-processes nil
      ring-bell-function #'ignore
      kill-do-not-save-duplicates t
      save-interprogram-paste-before-kill t
      sentence-end-double-space nil
      enable-recursive-minibuffers t
      help-window-select t
      switch-to-buffer-obey-display-actions t)

(setq-default indent-tabs-mode nil
              tab-width 2
              fill-column 80)

;; Two-space indentation.  These variables belong to modes that load later;
;; setting them first is fine, `defcustom' keeps an existing value.
;; Python, Rust and Go keep their own conventions (PEP 8, rustfmt, gofmt), and
;; a project's .editorconfig overrides all of this.
(setq standard-indent 2
      smie-indent-basic 2
      sh-basic-offset 2
      c-basic-offset 2
      c-ts-mode-indent-offset 2
      js-indent-level 2
      typescript-ts-mode-indent-offset 2
      css-indent-offset 2
      json-ts-mode-indent-offset 2)

;; UTF-8 everywhere.
(set-default-coding-systems 'utf-8)
(prefer-coding-system 'utf-8)

;; Remove the "C-z suspends the frame" trap in GUI Emacs.
(keymap-global-unset "C-z")

;; s-x works like M-x.
(keymap-global-set "s-x" #'execute-extended-command)

;;; init-defaults.el ends here

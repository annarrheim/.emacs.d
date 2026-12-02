;;; init-dev.el --- Programming: LSP, tree-sitter, git -*- lexical-binding: t; -*-

;;; Code:

;; --- Tree-sitter ------------------------------------------------------------
;; treesit-auto maps classic modes to their *-ts-mode and offers to install
;; missing grammars the first time you open a file in that language.
(use-package treesit-auto
  :demand t
  :custom
  (treesit-auto-install 'prompt)
  (treesit-font-lock-level 4)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode 1))

;; --- LSP (Eglot is built in) ------------------------------------------------
;; Eglot starts automatically in languages listed in init-langs.el.
;; Start it manually anywhere with M-x eglot.
(use-package eglot
  :ensure nil
  :bind (:map eglot-mode-map
              ("C-c l a" . eglot-code-actions)
              ("C-c l r" . eglot-rename)
              ("C-c l f" . eglot-format-buffer)
              ("C-c l o" . eglot-code-action-organize-imports)
              ("C-c l h" . eldoc-doc-buffer)
              ("C-c l R" . eglot-reconnect))
  :custom
  (eglot-autoshutdown t)                ; stop server when last buffer closes
  (eglot-events-buffer-config '(:size 0 :format full)) ; logging is slow
  (eglot-sync-connect nil)
  (eglot-extend-to-xref t))

;; Faster Eglot: translate JSON in a separate process.  Needs the
;; `emacs-lsp-booster' binary on PATH; does nothing if it's missing.
(use-package eglot-booster
  :vc (:url "https://github.com/jdtsmith/eglot-booster" :rev :newest)
  :after eglot
  :if (executable-find "emacs-lsp-booster")
  :config (eglot-booster-mode 1))

;; --- Diagnostics ------------------------------------------------------------
(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error))
  :custom
  (flymake-show-diagnostics-at-end-of-line 'short)) ; new in Emacs 30

;; --- Compilation ------------------------------------------------------------
(setq compilation-scroll-output 'first-error
      compilation-ask-about-save nil)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

;; --- Git --------------------------------------------------------------------
(use-package magit
  :bind (("C-x g"   . magit-status)
         ("C-c g b" . magit-blame-addition)
         ("C-c g l" . magit-log-buffer-file))
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  (magit-diff-refine-hunk t))

;; --- Projects ---------------------------------------------------------------
;; C-c p is the Projectile prefix (C-c p p switches project).  Git projects
;; under ~/src are discovered the first time Projectile loads; run
;; M-x projectile-discover-projects-in-search-path to rescan.
(defun my/projectile-open-project ()
  "Open the project being switched to in Magit if it uses Git, else Dired."
  (if (eq (projectile-project-vcs) 'git)
      (magit-status-setup-buffer default-directory)
    (dired default-directory)))

(use-package projectile
  :bind-keymap ("C-c p" . projectile-command-map)
  :custom
  (projectile-project-search-path '(("~/src" . 1)))
  (projectile-switch-project-action #'my/projectile-open-project)
  (projectile-known-projects-file (expand-file-name "projectile-bookmarks.eld" my/var-dir))
  (projectile-frecency-file (expand-file-name "projectile-frecency.eld" my/var-dir))
  ;; No file cache: Git projects are listed with `git ls-files', which is
  ;; fast and never stale.  (`projectile-cache-file' is per project, relative
  ;; to its root; an absolute path would make all projects share one cache.)
  (projectile-enable-caching nil)
  (projectile-completion-system 'default) ; use vertico/orderless
  :config
  (projectile-mode 1)
  ;; On reload, drop any cache built by an older version of this config.
  (clrhash projectile-projects-cache))

;; Changed lines in the fringe.
(use-package diff-hl
  :hook ((prog-mode . diff-hl-mode)
         (dired-mode . diff-hl-dired-mode)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :custom (diff-hl-update-async t))

;; --- Environment ------------------------------------------------------------
;; GUI Emacs launched from the desktop doesn't see your shell's PATH
;; (cargo, rustup, nvm...).  Copy it once, asynchronously-cheaply.
(use-package exec-path-from-shell
  :if (and (display-graphic-p) (memq window-system '(x pgtk)))
  :demand t
  :custom
  (exec-path-from-shell-arguments '("-l"))   ; login, not interactive: faster
  (exec-path-from-shell-variables '("PATH" "MANPATH" "CARGO_HOME" "RUSTUP_HOME"))
  :config
  (exec-path-from-shell-initialize))

;; Per-directory .envrc support (direnv), if installed.
(use-package envrc
  :if (executable-find "direnv")
  :hook (after-init . envrc-global-mode))

;;; init-dev.el ends here

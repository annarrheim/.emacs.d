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

;; --- TypeScript / JavaScript -------------------------------------------------
;; TypeScript 7 (the native Go port) ships its own language server,
;; `tsc --lsp', and drops the JavaScript API (typescript.js) that
;; typescript-language-server loads.  So in a project on TypeScript 7, Eglot
;; runs the project's tsc; elsewhere it keeps its default.  Astro buffers
;; join the same entry, so one tsc serves a project's .astro, .ts, .tsx and
;; .js files (see the Astro section).
(defun my/ts7-modules ()
  "Return the project's node_modules if its TypeScript is version 7 or later."
  (when-let* ((root (locate-dominating-file default-directory
                                            "node_modules/.bin/tsc"))
              (modules (expand-file-name "node_modules" root))
              ((file-exists-p
                (expand-file-name "typescript/package.json" modules)))
              ((not (file-exists-p
                     (expand-file-name "typescript/lib/typescript.js" modules)))))
    modules))

(defun my/ts7-contact ()
  "Eglot contact for the project's TypeScript 7 server, or nil.
With @astrojs/ts-content-mapper installed, tsc may run it
\(runExternalCode) so .astro files and imports of them are understood."
  (when-let* ((modules (my/ts7-modules)))
    `(,(expand-file-name ".bin/tsc" modules) "--lsp" "--stdio"
      ,@(when (file-exists-p
               (expand-file-name "@astrojs/ts-content-mapper/package.json"
                                 modules))
          '(:initializationOptions (:runExternalCode t))))))

(with-eval-after-load 'eglot
  (let* ((entry (seq-find (lambda (e)
                            (and (listp (car e))
                                 (assq 'typescript-ts-mode (car e))))
                          eglot-server-programs))
         (default (cdr entry)))
    ;; Wrap Eglot's own contact once, even when this file is reloaded.
    (unless (get 'my/ts-server-contact 'default)
      (put 'my/ts-server-contact 'default default))
    (setcdr entry #'my/ts-server-contact)
    (unless (assq 'astro-ts-mode (car entry))
      (setcar entry (append (car entry)
                            '((astro-ts-mode :language-id "astro")))))))

(defun my/ts-server-contact (&rest args)
  "Eglot contact for TypeScript/JavaScript: TypeScript 7's, else the default."
  (or (my/ts7-contact)
      (let ((default (get 'my/ts-server-contact 'default)))
        (if (functionp default) (apply default args) default))))

;; --- Astro ------------------------------------------------------------------
;; astro-ts-mode errors out if a grammar is missing (even loading its file
;; does), before treesit-auto can offer to install it.  So .astro files go
;; through `my/astro-ts-mode', which first offers to install the astro, css,
;; typescript and html grammars (Emacs 31's `treesit-ensure-installed',
;; asking per `treesit-auto-install-grammar').
;; Language server: see `my/astro-eglot-ensure' below.
(defun my/astro-ensure-grammars ()
  "Install the grammars `astro-ts-mode' needs that are missing.
Also called by scripts/setup."
  ;; These register the css, typescript and html grammar sources.
  (mapc #'require '(css-mode typescript-ts-mode html-ts-mode))
  (unless (assq 'astro treesit-language-source-alist)
    (push '(astro "https://github.com/virchau13/tree-sitter-astro")
          treesit-language-source-alist))
  (dolist (lang '(astro css typescript html))
    (treesit-ensure-installed lang)))

(defun my/astro-ts-mode ()
  "Install any missing grammar, then turn on `astro-ts-mode'."
  (interactive)
  (my/astro-ensure-grammars)
  (astro-ts-mode))
(add-to-list 'auto-mode-alist '("\\.astro\\'" . my/astro-ts-mode))

(use-package astro-ts-mode
  :hook (astro-ts-mode . my/astro-eglot-ensure))

;; Language server: TypeScript 7.1+'s own, through the TypeScript/JavaScript
;; entry above.  It understands .astro files only in projects that install
;; @astrojs/ts-content-mapper (and list it under contentMappers in
;; tsconfig.json).  Elsewhere Eglot isn't started: the default TypeScript
;; server can't read Astro.
(defun my/astro-eglot-ensure ()
  "Start Eglot if the project's TypeScript can check Astro files."
  (if-let* ((modules (my/ts7-modules))
            ((file-exists-p (expand-file-name
                             "@astrojs/ts-content-mapper/package.json"
                             modules))))
      (eglot-ensure)
    (message "No Astro language server: the project needs TypeScript 7.1+ \
and @astrojs/ts-content-mapper")))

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

;;; init.el --- Entry point: package setup and module loader -*- lexical-binding: t; -*-

;;; Commentary:
;; The real configuration lives in lisp/init-*.el.  Each module is loaded
;; inside its own error handler, so one broken module never stops the rest
;; from loading.  Errors are collected and shown in *Warnings*.
;;
;; Recovery keys (all under C-c e):
;;   C-c e r   reload the whole configuration
;;   C-c e m   reload a single module
;;   C-c e h   open the README (also: C-x r j e)
;;   C-c e e   open a config file
;;   C-c e w   show load errors
;;   C-c e d   toggle debug-on-error
;;   C-c e R   restart Emacs (only if a reload isn't enough)

;;; Code:

;; --- Paths ------------------------------------------------------------------
(defconst my/lisp-dir (expand-file-name "lisp" user-emacs-directory)
  "Directory holding the configuration modules.")

(defconst my/var-dir (expand-file-name "var" user-emacs-directory)
  "Directory for state files (history, recentf, backups...).")
(make-directory my/var-dir t)

;; Keep `customize' from writing into init.el.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; --- Restore GC after startup -----------------------------------------------
(defun my/after-startup ()
  "Restore normal GC settings and report startup time."
  (setq gc-cons-threshold (* 64 1024 1024)
        gc-cons-percentage 0.1)
  (message "Emacs ready in %.2fs with %d GCs%s"
           (float-time (time-subtract after-init-time before-init-time))
           gcs-done
           (if my/module-errors
               (format " — %d module(s) failed, see C-c e w"
                       (length my/module-errors))
             "")))
(add-hook 'emacs-startup-hook #'my/after-startup)

;; --- Package archives -------------------------------------------------------
(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/"))
      package-archive-priorities
      '(("gnu" . 30) ("nongnu" . 20) ("melpa" . 10)))

;; use-package is built in since Emacs 29.
(require 'use-package)
(setq use-package-always-ensure t        ; install missing packages
      use-package-always-defer t         ; lazy by default; opt in with :demand
      use-package-expand-minimally t
      use-package-enable-imenu-support t)

;; Set this to t and run `use-package-report' to see what's slow.
(setq use-package-compute-statistics nil)

;; --- Module loader ----------------------------------------------------------
(defvar my/modules
  '(init-defaults
    init-ui
    init-completion
    init-editing
    init-dired
    init-dev
    init-langs)
  "Modules in lisp/ to load, in order.")

(defvar my/module-errors nil
  "Alist of (MODULE . ERROR) for modules that failed to load.")

(defun my/module-file (module)
  "Return the source file for MODULE."
  (expand-file-name (format "%s.el" module) my/lisp-dir))

(defun my/load-module (module)
  "Load MODULE, catching and recording any error.
Uses `load' rather than `require' so reloading re-evaluates the file."
  (setq my/module-errors (assq-delete-all module my/module-errors))
  (condition-case-unless-debug err
      (load (my/module-file module) nil 'nomessage 'nosuffix)
    (error
     (push (cons module err) my/module-errors)
     (display-warning 'init
                      (format "Module `%s' failed: %s\n  Fix it, then C-c e m to reload it."
                              module (error-message-string err))
                      :error)
     nil)))

(defun my/load-modules ()
  "Load every module in `my/modules'."
  (setq my/module-errors nil)
  (mapc #'my/load-module my/modules))

;; --- Recovery commands ------------------------------------------------------
(defun my/reload-config ()
  "Reload init.el and all modules without restarting.
early-init.el is deliberately not reloaded: it only holds startup-time
settings (frame parameters, GC, file handlers).  Use C-c e R for those."
  (interactive)
  (let ((gc-cons-threshold most-positive-fixnum))
    (load user-init-file nil 'nomessage))
  (if my/module-errors
      (message "Config reloaded with errors in: %s (C-c e w)"
               (mapconcat (lambda (e) (symbol-name (car e))) my/module-errors ", "))
    (message "Config reloaded cleanly")))

(defun my/reload-module (module)
  "Reload a single MODULE.  Defaults to the module visited in this buffer."
  (interactive
   (let* ((names (mapcar #'symbol-name my/modules))
          (here (and buffer-file-name
                     (file-name-base buffer-file-name)))
          (default (car (member here names))))
     (list (intern (completing-read
                    (format-prompt "Reload module" default)
                    names nil t nil nil default)))))
  (when (and buffer-file-name (buffer-modified-p)
             (file-equal-p buffer-file-name (my/module-file module)))
    (save-buffer))
  (if (my/load-module module)
      (message "Reloaded %s" module)
    (message "Reloading %s failed (C-c e w)" module)))

(defun my/show-errors ()
  "Show modules that failed to load."
  (interactive)
  (if (null my/module-errors)
      (message "No module errors")
    (with-current-buffer (get-buffer-create "*Config Errors*")
      (let ((inhibit-read-only t))
        (erase-buffer)
        (dolist (e (reverse my/module-errors))
          (insert (format "%-20s %s\n" (car e) (error-message-string (cdr e)))))
        (insert "\nOpen the module with C-c e e, fix it, then C-c e m.\n"
                "For a backtrace: C-c e d (debug-on-error), then reload.\n"))
      (special-mode)
      (pop-to-buffer (current-buffer)))))

(defun my/find-config-file ()
  "Open one of the configuration files."
  (interactive)
  (let ((default-directory user-emacs-directory))
    (find-file
     (completing-read "Config file: "
                      (append '("early-init.el" "init.el")
                              (mapcar (lambda (m) (format "lisp/%s.el" m))
                                      my/modules))
                      nil t))))

(defconst my/readme-file (expand-file-name "README.md" user-emacs-directory)
  "The configuration's README.")

(defun my/open-readme ()
  "Open the configuration README."
  (interactive)
  (find-file my/readme-file))

;; Register jump: C-x r j e
(set-register ?e (cons 'file my/readme-file))

(defvar-keymap my/config-map
  :doc "Configuration management."
  "h" #'my/open-readme
  "r" #'my/reload-config
  "m" #'my/reload-module
  "e" #'my/find-config-file
  "w" #'my/show-errors
  "d" #'toggle-debug-on-error
  "R" #'restart-emacs)
(keymap-global-set "C-c e" my/config-map)

;; --- Go ---------------------------------------------------------------------
(my/load-modules)

(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;;; init.el ends here

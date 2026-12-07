;;; early-init.el --- Runs before the frame and package system -*- lexical-binding: t; -*-

;;; Commentary:
;; Keep this file tiny.  It only holds settings that must be in place before
;; the first frame is drawn or before package.el starts.

;;; Code:

;; --- Garbage collection -----------------------------------------------------
;; Don't collect garbage during startup.  init.el restores a sane value in
;; `emacs-startup-hook'.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; --- File handlers ----------------------------------------------------------
;; Every `load'/`require' checks `file-name-handler-alist'.  Emptying it during
;; startup saves time; we merge it back afterwards so nothing added by
;; packages in the meantime is lost.
(defvar my/file-name-handler-alist-backup file-name-handler-alist)
(unless (or (daemonp) noninteractive)
  (setq file-name-handler-alist nil)
  (add-hook 'emacs-startup-hook
            (lambda ()
              (setq file-name-handler-alist
                    (delete-dups (append file-name-handler-alist
                                         my/file-name-handler-alist-backup))))
            101))

;; --- Loading ----------------------------------------------------------------
;; Never load a stale .elc when the .el is newer.
(setq load-prefer-newer t)

;; --- Native compilation -----------------------------------------------------
(when (featurep 'native-compile)
  (setq native-comp-async-report-warnings-errors 'silent
        native-comp-jit-compilation t))

;; --- Packages ---------------------------------------------------------------
;; package-quickstart concatenates every package's autoloads into one file,
;; which makes `package-initialize' much faster.  It is refreshed
;; automatically whenever a package is installed or removed.
(setq package-quickstart t)
;; Some autoloads call treesit functions directly (astro-ts-mode checks
;; `treesit-ready-p'), and treesit isn't preloaded, which would abort loading
;; the whole quickstart file.
(require 'treesit)

;; --- UI: set before the first frame so it never flashes -----------------------
(setq default-frame-alist
      (append '((menu-bar-lines . 0)
                (tool-bar-lines . 0)
                (vertical-scroll-bars . nil)
                (horizontal-scroll-bars . nil)
                (internal-border-width . 8)
                (width . 120)
                (height . 40))
              default-frame-alist))
(setq menu-bar-mode nil
      tool-bar-mode nil
      scroll-bar-mode nil)

;; Don't resize the frame when fonts/UI elements change; it's slow.
(setq frame-inhibit-implied-resize t
      frame-resize-pixelwise t)

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name
      initial-scratch-message nil
      initial-major-mode 'fundamental-mode)

;;; early-init.el ends here

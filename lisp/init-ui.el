;;; init-ui.el --- Theme, fonts, UI touches -*- lexical-binding: t; -*-

;;; Code:

(defgroup my-ui nil
  "Personal UI settings."
  :group 'faces)

;; --- Theme ------------------------------------------------------------------
;; The theme follows the system light/dark setting (GNOME Settings ›
;; Appearance), read from the desktop portal over D-Bus, and switches live
;; when the system setting changes.
;;
;;   C-c t  pick a theme with live preview.  The pick becomes your preferred
;;          theme for the current mode (light or dark) and is saved.
;;   F5     temporarily show the other variant (until the system mode changes)
;;
;; Your preferences are `my/theme-light' and `my/theme-dark' (saved in
;; custom.el; also editable with M-x customize-group RET my-ui).
(setq modus-themes-italic-constructs t
      modus-themes-bold-constructs t
      modus-themes-mixed-fonts t)

(defvar my/theme-mode nil
  "The variant currently shown: `light' or `dark'.")

(defun my/system-theme-mode ()
  "Return `dark' or `light' according to the system setting.
Falls back to `light' if the desktop portal can't be reached."
  (let ((value
         (and (require 'dbus nil t)
              (condition-case nil
                  (dbus-call-method
                   :session "org.freedesktop.portal.Desktop"
                   "/org/freedesktop/portal/desktop"
                   "org.freedesktop.portal.Settings"
                   "ReadOne" "org.freedesktop.appearance" "color-scheme")
                (error nil)))))
    ;; The value arrives wrapped in a variant, i.e. as (1).
    (while (consp value) (setq value (car value)))
    (if (eql value 1) 'dark 'light)))   ; 1 = prefer dark, 0/2 = light

(defun my/load-theme (theme)
  "Make THEME the only enabled theme."
  (unless (equal custom-enabled-themes (list theme))
    (mapc #'disable-theme custom-enabled-themes)
    (load-theme theme t)))

(defun my/apply-theme (&optional mode)
  "Show the preferred theme for MODE (`light' or `dark').
MODE defaults to the system setting."
  (setq my/theme-mode (or mode (my/system-theme-mode)))
  (my/load-theme (if (eq my/theme-mode 'dark) my/theme-dark my/theme-light)))

(defun my/theme-custom-set (symbol value)
  "Set SYMBOL to VALUE and refresh the theme once Emacs is up.
Only acts on a real change: enabling any theme re-applies every saved
setting, and refreshing then would undo the theme being enabled."
  (unless (equal (default-toplevel-value symbol) value)
    (set-default-toplevel-value symbol value)
    (when (and after-init-time my/theme-mode)
      (my/apply-theme my/theme-mode))))

(defcustom my/theme-light 'modus-operandi-tinted
  "Theme used when the system is in light mode."
  :type 'symbol
  :set #'my/theme-custom-set
  :initialize #'custom-initialize-default
  :group 'my-ui)

(defcustom my/theme-dark 'modus-vivendi-tinted
  "Theme used when the system is in dark mode."
  :type 'symbol
  :set #'my/theme-custom-set
  :initialize #'custom-initialize-default
  :group 'my-ui)

(defun my/choose-theme ()
  "Pick a theme with live preview and save it for the current mode."
  (interactive)
  (let ((before (car custom-enabled-themes)))
    (call-interactively #'consult-theme)
    (let ((theme (car custom-enabled-themes))
          (var (if (eq my/theme-mode 'dark) 'my/theme-dark 'my/theme-light)))
      (when (and theme (not (eq theme before)))
        (my/load-theme theme)           ; keep only the chosen theme enabled
        (customize-save-variable var theme)
        (message "%s is now your %s theme" theme my/theme-mode)))))

(defun my/toggle-theme-mode ()
  "Show the other variant until the system mode changes."
  (interactive)
  (my/apply-theme (if (eq my/theme-mode 'dark) 'light 'dark)))

;; Follow system changes live.
(defvar my/theme-dbus-signal nil
  "D-Bus registration for system theme changes.")

(defun my/on-system-setting-changed (namespace key _value)
  "Re-apply the theme when the system color scheme changes."
  (when (and (equal namespace "org.freedesktop.appearance")
             (equal key "color-scheme"))
    (my/apply-theme)))

(when (and (not noninteractive) (require 'dbus nil t))
  (when my/theme-dbus-signal              ; don't register twice on reload
    (dbus-unregister-object my/theme-dbus-signal))
  (setq my/theme-dbus-signal
        (ignore-errors
          (dbus-register-signal
           :session "org.freedesktop.portal.Desktop"
           "/org/freedesktop/portal/desktop"
           "org.freedesktop.portal.Settings" "SettingChanged"
           #'my/on-system-setting-changed))))

;; Apply after custom.el (with your saved preferences) has loaded, so only
;; one theme loads at startup.  On a reload, apply right away.
(if after-init-time
    (my/apply-theme)
  (add-hook 'after-init-hook #'my/apply-theme))

;; remember-last-theme was replaced by this setup.  If it's still loaded
;; (config reloaded), stop it from saving the theme on exit.
(remove-hook 'kill-emacs-hook 'remember-last-theme-save)

(keymap-global-set "<f5>" #'my/toggle-theme-mode)
(keymap-global-set "C-c t" #'my/choose-theme)

;; --- Font -------------------------------------------------------------------
;; Set your font with M-x customize-group RET my-ui (saved to custom.el).
;; The first installed font in `my/font-families' wins; if none of them is
;; installed, `my/fallback-fonts' are tried, so the config works on any machine.
(defconst my/fallback-fonts
  '("JetBrains Mono" "Iosevka" "Fira Code" "Cascadia Code"
    "Ubuntu Mono" "DejaVu Sans Mono")
  "Fonts tried after `my/font-families', in order.")

(defun my/font-installed-p (family)
  "Non-nil if font FAMILY is installed."
  (find-font (font-spec :family family)))

(defun my/set-font ()
  "Use the first installed font from `my/font-families', then the fallbacks."
  (when (display-graphic-p)
    (let* ((wanted (bound-and-true-p my/font-families))
           (font (seq-find #'my/font-installed-p
                           (append wanted my/fallback-fonts))))
      (when (and wanted (not (member font wanted)))
        (message "None of %s is installed; using %s"
                 (string-join wanted ", ") (or font "Emacs' default font")))
      (when font
        (set-face-attribute 'default nil :family font
                            :height (bound-and-true-p my/font-height))
        (set-face-attribute 'fixed-pitch nil :family font)))))

(defun my/font-custom-set (symbol value)
  "Set SYMBOL to VALUE and re-apply the font, if VALUE changed.
Enabling a theme re-applies every saved setting; skip those no-op calls."
  (unless (equal (default-toplevel-value symbol) value)
    (set-default-toplevel-value symbol value)
    (my/set-font)))

(defcustom my/font-families nil
  "Preferred font families, most preferred first.
The first one installed on this machine is used.  If none is,
`my/fallback-fonts' are tried.  Use the family name from
`fc-list : family', e.g. \"MonoLisa\"."
  :type '(repeat (string :tag "Font family"))
  :set #'my/font-custom-set
  :initialize #'custom-initialize-default
  :group 'my-ui)

(defcustom my/font-height 110
  "Font size in 1/10 pt (110 = 11 pt)."
  :type 'integer
  :set #'my/font-custom-set
  :initialize #'custom-initialize-default
  :group 'my-ui)

(if (daemonp)
    (add-hook 'server-after-make-frame-hook #'my/set-font)
  (my/set-font))

;; --- Small UI touches -------------------------------------------------------
(setq-default cursor-type 'box
              cursor-in-non-selected-windows nil)
(blink-cursor-mode -1)
(setq use-dialog-box nil
      x-underline-at-descent-line t
      scroll-margin 2
      scroll-conservatively 101
      scroll-preserve-screen-position t
      mouse-wheel-scroll-amount '(2 ((shift) . hscroll))
      mouse-wheel-progressive-speed nil
      show-paren-delay 0
      show-paren-context-when-offscreen 'overlay)

;; No line numbers (M-x display-line-numbers-mode shows them in one buffer).
;; The remove-hook undoes an older setting when the config is reloaded.
(remove-hook 'prog-mode-hook #'display-line-numbers-mode)

(pixel-scroll-precision-mode 1)
(column-number-mode 1)
(add-hook 'prog-mode-hook #'hl-line-mode)
(add-hook 'text-mode-hook #'visual-line-mode)

;; Built-in in Emacs 30: pops up available keys after a prefix.
(setq which-key-idle-delay 0.4)
(which-key-mode 1)

;; Window history: C-c <left>/<right> undo/redo layout changes.
(winner-mode 1)

;; --- Padding and empty-line marks ------------------------------------------
;; Blank columns on both sides of the text, outside the fringes.  Lines past
;; the end of the buffer are marked in the left fringe.
(defconst my/side-padding 2
  "Columns of blank margin on each side of a window's text.")

(setq-default left-margin-width my/side-padding
              right-margin-width my/side-padding
              indicate-empty-lines t)

;; Buffers that exist before this module loads (*scratch*, *Messages*) keep
;; their old values, so set them there too and refresh the windows.
(dolist (buf (buffer-list))
  (unless (minibufferp buf)
    (with-current-buffer buf
      (setq left-margin-width my/side-padding
            right-margin-width my/side-padding
            indicate-empty-lines t))))
(walk-windows (lambda (w) (set-window-buffer w (window-buffer w) t)) nil t)

;; --- Packages ---------------------------------------------------------------
;; Icons (used by Dired).  Run M-x nerd-icons-install-fonts once per machine.
(use-package nerd-icons)

(defun my/icons-available-p ()
  "Non-nil if the frame is graphical and the Nerd icons font is installed.
Without the font, icons render as empty boxes."
  (and (display-graphic-p)
       (find-font (font-spec :name "Symbols Nerd Font Mono"))))

;; The mode line is Emacs' default.  This turns off doom-modeline, which an
;; older version of this config used, when the config is reloaded.
(when (bound-and-true-p doom-modeline-mode)
  (doom-modeline-mode -1))

(use-package helpful
  :bind (([remap describe-function] . helpful-callable)
         ([remap describe-variable] . helpful-variable)
         ([remap describe-key]      . helpful-key)
         ([remap describe-command]  . helpful-command)
         ("C-h ."                   . helpful-at-point)))

(use-package birds-of-paradise-plus-theme)

;;; init-ui.el ends here

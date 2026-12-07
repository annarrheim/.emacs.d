# Emacs configuration

A modular Emacs 31 configuration. It starts in about 0.2 s once packages are
installed, and you can recover from a broken edit without restarting Emacs.

## Setup

Run `~/.emacs.d/scripts/setup` on a new machine, after upgrading Emacs, and
after adding a language. It is safe to re-run: it checks Emacs is 31 or later,
installs missing packages and tree-sitter grammars, recompiles packages when
the Emacs version changed, and lists missing language servers and optional
tools.
Steps that need `sudo` are printed for you to run instead.

## Layout

| File | Contents |
|---|---|
| `early-init.el` | GC, UI and package settings that must run before the first frame |
| `init.el` | Package setup, module loader, recovery commands |
| `lisp/init-defaults.el` | Built-in behaviour only, so it works offline |
| `lisp/init-ui.el` | Light/dark theme that follows the system, font, helpful. The mode line is Emacs' default |
| `lisp/init-completion.el` | vertico, orderless, marginalia, consult, embark, corfu, cape |
| `lisp/init-editing.el` | vundo, avy, expreg, wgrep, ace-window, ws-butler |
| `lisp/init-dired.el` | Enhanced built-in Dired, diredfl (Dired+ colours), nerd-icons-dired |
| `lisp/init-dev.el` | tree-sitter (treesit-auto), eglot, flymake, magit, projectile, diff-hl, PATH import, direnv |
| `lisp/init-langs.el` | LSP per language. Rust uses rust-analyzer with clippy and formats on save. Astro via astro-ts-mode |
| `lisp/quick.el` | Minimal settings for `bin/em`. Not loaded by `init.el` |
| `bin/em`, `bin/install` | Fast terminal Emacs wrapper and its installer |
| `scripts/setup` | Installs or checks what the config needs outside its own files: Emacs 31+, grammars, package recompile, language servers |

Generated files:

- `var/` holds state such as history, backups, auto-saves, recentf and bookmarks.
- `custom.el` holds settings made through `M-x customize`.
- `elpa/` holds installed packages.
- `package-quickstart.el` combines the autoloads of all packages.

To add a module, create `lisp/init-foo.el` and add `init-foo` to `my/modules`
in `init.el`.

## Why it starts fast

- Garbage collection is turned off during startup and restored afterwards
  (`my/after-startup`).
- `file-name-handler-alist` is emptied during startup and restored afterwards.
- `package-quickstart` combines all package autoloads into one file.
- The menu bar, tool bar and scroll bars are disabled in `early-init.el`, so
  the UI never flickers.
- `use-package-always-defer` is on. Packages load on first use through
  `:bind`, `:hook` and `:mode`, and opt into loading at startup with `:demand`.

The startup time is printed in the echo area. To find slow packages, set
`use-package-compute-statistics` to `t` in `init.el`, restart, and run
`M-x use-package-report`.

## Quick terminal edits (`em`)

`bin/em` runs `emacs -nw -Q -l lisp/quick.el`. It skips this whole config and
starts in about 50 ms, which suits git commit messages and one-off edits.
`lisp/quick.el` holds only built-in settings: no startup screen, no menu bar,
mouse support, spaces instead of tabs, auto-fill at 72 columns in text modes,
and backups in `var/`. `init.el` never loads it.

Install it into `~/.local/bin` (run this again after editing `bin/em`):

```sh
~/.emacs.d/bin/install
```

Then make it your editor in `~/.zshrc`:

```sh
export EDITOR=em VISUAL=em
```

Set `EMACS_QUICK_EL` to point `em` at a different file. If the file is
missing, `em` runs plain `emacs -nw -Q`.

## When something breaks

Each module loads inside its own error handler. If one module fails, the
others still load, and the startup message tells you how many failed.

| Key | Command | What it does |
|---|---|---|
| `C-c e h` | `my/open-readme` | Open this README. The register jump `C-x r j e` does the same |
| `C-c e w` | `my/show-errors` | Show which modules failed and why |
| `C-c e e` | `my/find-config-file` | Open a config file |
| `C-c e m` | `my/reload-module` | Reload one module (defaults to the file you're editing) |
| `C-c e r` | `my/reload-config` | Reload `init.el` and all modules |
| `C-c e d` | `toggle-debug-on-error` | Turn on backtraces, then reload to see the full error |
| `C-c e R` | `restart-emacs` | Restart Emacs |

To fix a broken module:

1. Press `C-c e w` to see which module failed.
2. Press `C-c e e` to open that module and fix it.
3. Press `C-c e m` to reload it. In Elisp buffers, `C-c C-c` re-evaluates the
   whole buffer.

`early-init.el` is never reloaded, because it only holds startup settings. Run
`C-c e R` after changing it.

If Emacs won't start at all, launch it with `emacs --debug-init` to get a
backtrace. Running `emacs -Q` starts it with no configuration.

## Key bindings

Super and Meta are swapped on the keyboard itself, not in Emacs. The key next
to the space bar where Super usually is sends Alt (`M-`), and the other one
sends Super (`s-`).

### Completion and navigation

| Key | Command |
|---|---|
| `C-x b` | `consult-buffer` |
| `C-<tab>` | Recent buffer switcher. Keep tapping `C-<tab>` / `C-S-<tab>` to move through it, then `RET`. `C-<tab> RET` toggles between the last two buffers |
| `M-s l` | Search lines in the buffer (`consult-line`) |
| `M-s r` / `M-s g` | ripgrep / git grep |
| `M-s f` | Find files (needs `fd`) |
| `M-g i` / `M-o` | imenu: jump to a symbol in the buffer |
| `s-x` | Same as `M-x` |
| `M-g f` | Flymake diagnostics |
| `M-y` | Kill-ring browser |
| `C-.` / `C-;` | `embark-act` / `embark-dwim` |
| `C-h B` | `embark-bindings` |

To edit grep results in place, run `C-.` then `E` on a consult search. This
exports the results to a buffer. Press `C-c C-p` there to edit them.

### Editing

| Key | Command |
|---|---|
| `C-x u` | Visual undo tree (`vundo`) |
| `M-j` / `C-'` | Jump anywhere: type a few characters, pause, then type the label (`avy-goto-char-timer`) |
| `M-g l` / `M-g w` / `M-g c` | Jump to a line / word / pair of characters |
| `M-g r` | Repeat the last jump |
| `M-j` in isearch | Jump to any search match |
| `C-=` / `C--` | Expand / contract the region |
| `s-o` | Switch window (`ace-window`) |
| `C-c <left>` / `C-c <right>` | Undo / redo window layout changes (`winner-mode`) |

#### Jump actions

Jumps work across all visible windows. After the labels appear, you can press
an action key and then the label to do something other than jump. Press `?` to
list the action keys.

| Key | Action |
|---|---|
| `x` | Kill the word at the target and move there |
| `X` | Kill the word at the target and stay where you are |
| `n` | Copy the word at the target |
| `y` | Paste the word at the target at the cursor |
| `t` | Teleport: move the word at the target to the cursor |
| `m` | Mark the word at the target |
| `z` | Kill from the cursor up to the target (zap) |
| `i` | Spell-check the word at the target |
| `.` | Run `embark-act` on the target |

### Dired

This setup uses built-in Dired with modern settings instead of Dired+. Dired+
is only published on EmacsWiki and doesn't get updates through package.el. Its
colours come from `diredfl`.

- Directories are listed first and sizes are human-readable.
- Only one Dired buffer stays open.
- Deleted files go to the trash.
- Renames go through `git mv` in Git repos.

| Key | Command |
|---|---|
| `C-x C-j` | Open Dired at the current file |
| `^` / `<backspace>` | Go to the parent directory |
| `(` | Show / hide details |
| `C-x C-q` | Edit file names (and permissions) inline. `C-c C-c` saves, `C-c C-k` cancels |
| `C` / `R` | Copy / move. With two Dired windows open, the other window is the default target |
| `m` / `u` / `U` | Mark / unmark / unmark all |
| `% m` | Mark files matching a regexp |
| `!` / `&` | Run a shell command on the marked files (`&` runs it asynchronously) |
| `Z` | Compress / decompress |
| `+` | Create a directory |

### Development

| Key | Command |
|---|---|
| `C-x g` | `magit-status` |
| `C-c g b` / `C-c g l` | Magit blame / log of the current file |
| `M-n` / `M-p` | Next / previous diagnostic |
| `C-c l a` | Code actions |
| `C-c l r` | Rename |
| `C-c l f` | Format buffer |
| `C-c l o` | Organize imports |
| `C-c l h` | Documentation buffer |
| `C-c l R` | Reconnect the LSP server |

### Projects (Projectile)

`C-c p` is the Projectile prefix. Press it and wait to see every command.

| Key | Command |
|---|---|
| `C-c p p` | Switch project |
| `C-c p f` | Find a file in the project |
| `C-c p s r` | Search the project with ripgrep |
| `C-c p b` | Switch to a project buffer |
| `C-c p c` | Compile the project |
| `C-c p k` | Kill all project buffers |

- Projects are discovered under `~/src`, one level deep. To change this, edit
  `projectile-project-search-path` in `lisp/init-dev.el`.
- Discovery runs the first time you use `C-c p p` in each session. To rescan,
  run `M-x projectile-discover-projects-in-search-path`.
- When you switch to a project, it opens in Magit if it's a Git repository and
  in Dired otherwise (`my/projectile-open-project`).
- A folder that isn't a Git repo becomes a project when you add an empty
  `.projectile` file to it.
- Known projects and recently used files are stored in `var/`. There's no
  file cache: Git projects are listed with `git ls-files`, so the list is
  always current.

### Help

`C-h f`, `C-h v`, `C-h k` and `C-h x` use helpful. `C-h .` describes the thing
at point.

## Language servers

Eglot starts automatically in Rust, Python, Go, TypeScript/TSX, JavaScript,
C, C++ and Astro buffers, as long as the language server is installed. In any other
buffer, run `M-x eglot`.

- Rust: `rustup component add rust-analyzer` (it already comes from asdf here)
- TypeScript/JavaScript: in a project on TypeScript 7 (the Go port), its own
  `tsc --lsp`, with `runExternalCode` when `@astrojs/ts-content-mapper` is
  installed so imports of `.astro` files resolve. Elsewhere Eglot's default,
  `typescript-language-server` (not installed by `scripts/setup`).
- Astro: the same `tsc --lsp` as the project's `.ts` files (one server for
  both), in projects on TypeScript 7.1+ with `@astrojs/ts-content-mapper`
  installed and listed under `contentMappers` in `tsconfig.json`. It runs the
  mapper from `node_modules` (`runExternalCode`). Other Astro projects get no
  language server, only highlighting and indentation.

  The first `.astro` file offers to install the astro, css, typescript and
  html grammars.

## Theme

The theme follows the system light/dark setting in GNOME Settings ›
Appearance. It switches as soon as the system setting changes, with no restart
needed. Emacs reads the setting from the desktop portal over D-Bus. If the
portal can't be reached, Emacs uses the light theme.

| Key | What it does |
|---|---|
| `C-c t` | Pick a theme with live preview. `RET` makes it your theme for the current mode and saves it. `C-g` cancels |
| `F5` | Show the other variant for now. Stays until the system mode changes or you reload |

You have one preferred theme for each mode, saved in `custom.el`. You can also
change them with `M-x customize-group RET my-ui`.

| Option | Default |
|---|---|
| `my/theme-light` | `modus-operandi-tinted` |
| `my/theme-dark` | `modus-vivendi-tinted` |

Picking a theme with `C-c t` while the system is dark sets your dark theme. In
light mode it sets your light theme. Pressing `F5` first lets you set the
other mode's theme without changing the system setting.

## Font

The font is set through Customize and saved in `custom.el`:

```
M-x customize-group RET my-ui
```

| Option | What it does |
|---|---|
| `my/font-families` | Your fonts, most preferred first. Currently `"MonoLisa Variable"`, then `"MonoLisa"` |
| `my/font-height` | Font size in 1/10 pt. `110` is 11 pt |

Changes apply as soon as you press *Apply* or *Apply and Save*.

The first installed font in the list is used. If none of them is installed,
for example on a new machine, `my/fallback-fonts` in `lisp/init-ui.el` is
tried next: JetBrains Mono, Iosevka, Fira Code, Cascadia Code, Ubuntu Mono,
then DejaVu Sans Mono. A message in the echo area tells you when this happens.

Use the family name that `fc-list : family` prints. On this machine, MonoLisa
is installed as `MonoLisa`, which is why both names are in the list. If
`custom.el` isn't copied to another machine, Emacs just uses the fallback fonts.

## Optional extras

- Dired file icons need the "Symbols Nerd Font Mono" font. Install it with
  `M-x nerd-icons-install-fonts`, which puts it in `~/.local/share/fonts`.
  Without it, Dired shows no icons rather than empty boxes.
- Tree-sitter grammars are offered for download the first time you open a file
  in that language. Building them needs a C compiler.
- Install `fd` to get `M-s f`.
- Install `emacs-lsp-booster` to make Eglot faster. It's picked up
  automatically.
- Install `direnv` to get `.envrc` support. It's picked up automatically.

## Updating packages

Run `M-x package-upgrade-all`. If an upgrade breaks a module, `C-c e w` shows
which one failed.

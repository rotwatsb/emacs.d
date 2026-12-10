# Agent Instructions

## Architecture

This is a personal Emacs configuration using a **single-file literate config** paradigm. The entire configuration lives in `configuration.org` (Org-mode with embedded elisp code blocks). On startup, `init.el` calls `(org-babel-load-file "~/.emacs.d/configuration.org")`, which tangles the code blocks into `configuration.el` and loads it. **`configuration.el` is auto-generated — never edit it directly.**

```
init.el              → bootstraps straight.el, calls load-config
early-init.el        → disables package.el before startup
configuration.org    → THE entire config (edit this)
configuration.el     → auto-tangled output (do not edit)
custom-settings.el   → Emacs Custom system writes here
straight/versions/   → default.el pins every package to a commit (lockfile)
elisp/               → reserved for future custom elisp (empty, git-ignored)
language-servers/    → bundled LSP binaries (ElixirLS v0.30.0)
```

## Applying Changes

Run `M-x load-config` inside Emacs to re-tangle and reload `configuration.org` without restarting. The `load-config` function is defined in `init.el`.

## Package Management

Uses **`straight.el` v7** (bootstrapped from GitHub). `package.el` is disabled. There is **no `use-package`** — all package declarations and configuration use raw elisp.

Packages are registered in a single `my-packages` defvar list, then installed in a loop:
```elisp
(defvar my-packages '(magit corfu ...))
(dolist (p my-packages) (straight-use-package p))
```

GitHub-hosted packages use the extended form:
```elisp
(straight-use-package '(package-name :type git :host github :repo "user/repo"))
```

Built-in packages are pinned explicitly:
```elisp
(straight-use-package '(org :type built-in))
```

After adding or removing a package, re-pin the lockfile with `M-x straight-freeze-versions` and commit `straight/versions/default.el`. The freeze stops if a repo in `straight/repos` has local modifications or a detached HEAD that is ahead of its branch. Fix that rather than working around it, or use the force argument (`C-u M-x straight-freeze-versions`) to skip the "all packages pushed" check. Never edit files in `straight/repos` for lasting changes, since a rebuild or pull can overwrite them; use advice in `configuration.org` instead (see `my-persp-format-name`).

## Key Conventions

- **All new config goes in `configuration.org`** as a new `*` heading with an `#+begin_src emacs-lisp` block. New packages must also be added to the `my-packages` list.
- **Deferred loading** uses `(with-eval-after-load 'package ...)`, not `:config` blocks.
- **Hooks** use plain `add-hook` — no abstraction macros.
- **Behavior modifications** use `advice-add` (prominently: vterm naming, projectile-persp, compilation buffer names).
- **Keybindings** use `(global-set-key (kbd "...") 'cmd)` or `(define-key map (kbd "...") 'cmd)`.
- **Custom system** writes to `custom-settings.el` — never to `init.el` or `configuration.org`.

## Language Server Setup

- **Elixir**: ElixirLS bundled at `language-servers/elixir/language_server.sh`, configured explicitly in `eglot-server-programs`. Pinned to the `v0.30.0` tag via straight; `language-servers/elixir/VERSION` should match.
- **Python**: `zubanls`, configured explicitly in `eglot-server-programs`.
- **JS/TS, Ruby**: Eglot auto-discovers servers from `PATH` (`typescript-language-server`, `solargraph`/`ruby-lsp`).
- **Tree-sitter grammars** are in `tree-sitter/` (CSS, JS, JSON, Python, Ruby, TSX, TypeScript, YAML, HEEx, Elixir).

## Notable Integrations

- **`agent-shell`** is the AI coding interface, bound to `C-x C-a`. It uses Anthropic login auth, cycles buffers with `C-c C-n`/`C-c C-p`, and exposes the `docker-toolkit` MCP server via `agent-shell-mcp-servers`.
- **`org-roam`** stores notes in `~/notes/` as `.org.gpg` (GPG-encrypted).
- **`perspective`** workspaces use `C-z` prefix. Each project gets its own perspective via `my-projectile-persp-switch-project`, which replaces the unmaintained `persp-projectile` package.
- **`envrc`** (direnv) is enabled globally for per-project environment variables.

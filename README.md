[![CI](https://github.com/nierdz/dotfiles/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/nierdz/dotfiles/actions/workflows/ci.yml)

# dotfiles

Bootstrap and configure my workstations with Ansible, from a single local playbook:

- **macOS** (Apple Silicon, Homebrew)
- **Debian testing/unstable** (amd64, GNOME)

Both machines are meant to feel the same: same shell, editor, terminal, CLI tools
and versions, and macOS-like keyboard shortcuts on Debian.

## Quick start

```sh
git clone https://github.com/nierdz/dotfiles.git ~/git/dotfiles
cd ~/git/dotfiles
make install
```

Requirements:

- macOS: nothing, `make bootstrap` installs Homebrew.
- Debian: install `sudo` and add your user to the `sudo` group.

`make bootstrap` configures **passwordless sudo** for the current user
(`/etc/sudoers.d/$USER`), so the playbook never asks for a password.

Dotfiles are **symlinked** into `$HOME`, not copied: editing `~/.bashrc` edits the
repository. Do not move the repository after running the playbook (or run it again).

Then follow the [manual steps](#manual-steps-after-the-first-run) and set up the
[Proton Drive sync](#proton-drive-sync).

## Usage

```sh
make help             # list the targets
make run              # apply the playbook
make run TAGS=home    # apply a subset only
make lint             # run all linters
```

| Target | What it does |
| --- | --- |
| `install` | `bootstrap` + `hooks` + `run` |
| `bootstrap` | `sudoers` + `homebrew`, then uv (and curl, git, python3-apt on Debian) |
| `sudoers` | passwordless sudo for the current user (asks the password once) |
| `homebrew` | install Homebrew (macOS only) |
| `venv` | create or update the uv virtualenv (`.venv/`) |
| `hooks` | install the pre-commit and commit-msg git hooks |
| `run` | apply the playbook, `TAGS=...` to limit it |
| `lint` | run every pre-commit hook on the repository |

Tags:

| Role | Tags |
| --- | --- |
| `debian` | `apt`, `packages`, `dns`, `system`, `xremap`, `protondrive`, `desktop` |
| `macos` | `macos` (the whole role) |
| `home` | `legacy`, `dotfiles`, `mise`, `composer` / `php` |

## How it is organised

| Path | Purpose |
| --- | --- |
| `playbook.yml`, `inventory.yml` | a single play on `localhost` |
| `group_vars/all.yml` | versions shared by both OS (PHP, Composer) |
| `roles/debian/` | apt sources and pinning, packages, unbound, GNOME, xremap (Debian only) |
| `roles/macos/` | `Brewfile`, login shell, macOS defaults, LaunchAgent (macOS only) |
| `roles/home/` | dotfiles symlinked into `$HOME`, tools installed with [mise](https://mise.jdx.dev) (both OS) |
| `pyproject.toml`, `uv.lock` | Ansible and linters, managed with [uv](https://docs.astral.sh/uv/) |
| `AGENTS.md` | rules for AI coding agents working in this repository |

Where tools come from:

| Kind | macOS | Debian |
| --- | --- | --- |
| System, desktop | — | apt |
| GUI apps | Homebrew casks | apt (+ Mozilla, Docker, Spotify, Chrome repos) |
| Common CLI tools | Homebrew | apt |
| Versioned dev tools (node, kubectl, terraform…) | mise | mise |
| PHP | `shivammathur/php` tap | packages.sury.org |

## What gets installed

### Both OS

- **Shell**: bash with `~/.bashrc.d/` snippets (each one guarded, so a missing tool
  never breaks the shell), starship prompt, fzf, direnv, bat, ripgrep, fd, jq,
  tig, git-delta, gh, uv, virtualenv, pyenv (not initialised in the shell: no
  shims in `PATH`, repositories that need it call it from their direnv `.envrc`).
- **Dev tools** with mise (`roles/home/files/mise/config.toml`): node, kubectl,
  helm, kustomize, stern, terraform, tflint, packer, hadolint, dive, mkcert, mc,
  ruff, shellcheck, shfmt, starship, qwen-code.
- **Editor**: neovim with lazy.nvim (tinted-vim base16-material, which-key,
  indent-blankline, ALE, vim-jinja, supertab, fzf.vim). `vi`, `vim` and `vimdiff`
  are aliases to neovim.
- **Terminal**: kitty, Base16 Material theme, Hack font, splits and tabs.
- **PHP**: the same pinned version on both OS (`group_vars/all.yml`), Composer
  (official phar, checksum verified) in `~/.local/bin`, php-cs-fixer and
  PHP_CodeSniffer with `composer global`.
- **Claude Code**: Homebrew cask on macOS, native installer on Debian.
- **Proton Drive sync**: rclone, see [below](#proton-drive-sync).

Symlinked dotfiles: `.bashrc`, `.bash_profile`, `.bashrc.d/`, git
(`~/.config/git/{config,ignore,commit-template}`), kitty, mise, neovim, starship,
yamllint, `~/.ssh/config` and `~/.local/bin/protondrive-sync`.

The starship prompt uses Nerd Font icons (kitty ships the symbols, Hack stays
unpatched), shows the OS icon instead of the hostname (hostname over SSH
only), the exit code with the signal name, git line counts and the
nesting level, sends a desktop notification when a command takes more than 30 s,
and shows Kubernetes contexts whose name contains `prod` in red.

### macOS

- Everything listed in `roles/macos/files/Brewfile`; Homebrew bash is the login shell.
- GNU userland (coreutils, findutils, gawk, gnu-sed, gnu-tar, grep, make) first in
  `PATH`, so shell tools behave like on Debian.
- Finder shows file extensions and the path bar and hides hidden files
  (Cmd+Shift+. toggles them); the Dock hides itself and shows no recent apps;
  screenshots go to `~/Pictures/Screenshots`.
- PC keyboard (French AZERTY): macOS stays vanilla, the Windows key is Cmd.
  In kitty, left Option is Alt and right Option is AltGr.
- `zscaler-start` / `zscaler-kill` shell functions start or stop the Zscaler
  launchd daemons and agents until the next reboot or login (adapted from
  [kill-zscaler](https://github.com/bkahlert/kill-zscaler), only defined when the
  Zscaler app is installed).

### Debian

- apt in deb822 format: testing (priority 900) and unstable (800), `experimental`
  available with priority 1 (`apt install -t experimental <pkg>`).
- Firefox from Mozilla's APT repository; Google Chrome, Spotify and Docker CE
  (with the buildx and compose plugins) from their vendor repositories.
- Local DNS resolver: **unbound**; NetworkManager no longer writes `/etc/resolv.conf`.
- Desktop: `gnome-core`, Papirus icons, Hack font, recent files and event sounds
  disabled, ibus emoji shortcut moved to ctrl+shift+j. Empty default home
  directories (Desktop, Documents…) are removed, non-empty ones are kept.
- Only on Debian: vlc, libreoffice, evince, ccze, xmlstarlet, network tools
  (iptraf-ng, nethogs, siege, ipcalc…).

### Left unmanaged on purpose (macOS)

Installed by hand, work-specific: Docker Desktop, eslint, grype, ghostscript,
openjdk.

## Keyboard shortcuts

### Windows (both OS)

| Action | macOS | Debian |
| --- | --- | --- |
| Tile left / right half | ctrl+cmd+left / right | ctrl+super+left / right |
| Fill the screen | ctrl+cmd+up | ctrl+super+up |
| Previous size | ctrl+cmd+down | ctrl+super+down |

On macOS the Mission Control shortcuts on ctrl(+shift)+arrows are disabled, so that
kitty gets them.

### Debian: macOS-like keys

[xremap](https://github.com/xremap/xremap) (pinned release, GNOME build, user
service) makes the Windows key act like Cmd everywhere but in kitty:

- super+letter → ctrl+letter (super+h and super+m minimize the window);
- super+arrows → line / document start and end, alt+arrows → word jumps;
- super+shift+3/4/5 → screenshots;
- GNOME: super+space opens the overview search, super+tab switches apps,
  ctrl+super+q locks the screen.

### kitty

| Keys | Action |
| --- | --- |
| ctrl+shift+o / ctrl+shift+e | horizontal / vertical split in the current directory |
| alt+arrows | move between splits |
| shift+arrows | move the current split |
| ctrl+shift+arrows | resize the split (ctrl+shift+home resets) |
| ctrl+page_up / page_down | previous / next tab |
| ctrl+arrows | jump words in the shell |

On Debian, super+c/v/t/w/n/enter/q/k/l/f do what cmd+… does in kitty on macOS.

### neovim

The leader is space; which-key lists the shortcuts.

| Keys | Action |
| --- | --- |
| `<space>f` / `<space>b` | find a file / an open buffer (fzf) |
| `<space>g` | search the project with ripgrep (visual mode: search the selection) |
| `<space>e` | file explorer |
| `<space>n` / `<space>p` | next / previous lint error |
| `<space>a` / `<space>A` | toggle ALE for this file / everywhere |
| `<space>y` (visual) | copy to the system clipboard |

### Shell helpers

- `gitfixup`: create a fixup commit for HEAD.
- `gitbranchdel`: pick local branches with fzf and delete them.
- `gitstash`: browse stashes with fzf (enter shows, ctrl-d diffs, ctrl-p pops).

## Manual steps after the first run

### macOS: first run

- Select the **French – PC** input source (System Settings → Keyboard → Input Sources).
- Log out and back in if ctrl+arrows still trigger Mission Control.
- Quit and reopen applications so they pick up the ctrl+cmd+arrows window
  shortcuts.

### Debian: first run

- Install and enable the **xremap** GNOME Shell extension
  (<https://extensions.gnome.org/extension/5060/xremap/>): xremap needs it to
  know the focused application (kitty is excluded from the remapping).
- Log out and back in (or reboot): the `input` group and the xremap user
  service take effect with the next session.

## Proton Drive sync

`~/protondrive` is synced both ways with the whole Proton Drive by
`protondrive-sync` (rclone bisync), every 5 minutes from login (LaunchAgent on
macOS, systemd user timer on Debian). Files are compared by size and SHA1, since
Proton Drive does not keep modification times, and a run aborts above 50%
deletions. To keep runs fast, local files are not hashed on every run: SHA1 is
only computed for the files compared before a transfer, so a local edit that
keeps the file size is not synced until the next `protondrive-sync --resync`.
The rclone Proton Drive backend is still in beta.

Credentials stay out of this repository: they live in
`~/.config/rclone/rclone.conf` (not encrypted for now), created once per machine
by hand. The service does nothing until the first sync below was done.

1. `rclone config`: `n` (new remote), name `protondrive`, storage `protondrive`,
   then your Proton username, password and 2FA code (the Proton Drive keys must
   exist, i.e. you logged in once in a browser).
2. Create the safety files checked by every run (`--check-access`):
   `touch ~/protondrive/RCLONE_TEST && rclone touch protondrive:RCLONE_TEST`
3. `protondrive-sync --resync --dry-run`: check what the first sync would do.
4. `protondrive-sync --resync`: first real sync, the service takes over.

Logs: `~/.local/state/protondrive-sync/sync.log`. A notification shows up when a
sync fails (once per failure streak) and when it works again. After editing
`roles/home/files/rclone/protondrive-filters.txt` or the `--compare` options of
`protondrive-sync`, run `protondrive-sync --resync`.

## Development

- Every change must work on both OS: OS-specific things go to the `debian` or
  `macos` role, shared things to `home`.
- `make hooks` installs the git hooks; `make lint` runs them all: ansible-lint
  (production profile), yamllint, shellcheck, shfmt, markdownlint-cli2, actionlint,
  zizmor, gitleaks and file hygiene checks. CI runs the same hooks.
- pre-commit only sees files known to git; to lint new files too:
  `git ls-files -co --exclude-standard -z | xargs -0 .venv/bin/pre-commit run --files`
- Commit messages follow [Conventional Commits](docs/git_commit_template.md),
  checked by the commit-msg hook.
- Keep this README up to date when adding or removing something.

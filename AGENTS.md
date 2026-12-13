# AGENTS.md

Guidance for AI coding agents (Claude Code, Codex, etc.) working in this repository.

## Project overview

Personal dotfiles and workstation bootstrap, driven by Ansible, for:

- **macOS** (Apple Silicon, Homebrew)
- **Debian testing/unstable** (amd64, GNOME)

Layout:

- `Makefile`: entry point (`bootstrap`, `run`, `lint`...).
- `pyproject.toml` / `uv.lock`: Ansible and linters, managed with uv.
- `playbook.yml` + `inventory.yml`: single local play targeting `localhost`.
- `roles/debian/`: Debian-only system configuration (apt, packages, DNS, GNOME).
- `roles/macos/`: macOS-only configuration (`files/Brewfile`, login shell).
- `roles/home/`: cross-platform user configuration. Dotfiles live in
  `roles/home/files/` and are **symlinked** into `$HOME`; versioned CLI tools are
  declared in `roles/home/files/mise/config.toml`.
- `README.md`: what is installed and why; update it with every change.

## Hard rules (non-negotiable)

1. **Never read secrets.** Do not open, print, grep or otherwise read passwords, tokens,
   private keys, password-manager databases (KeePassXC), keychains, `~/.ssh/` private material,
   `.env` files, credential helpers, or `~/.config/gh/hosts.yml`.
   Git remote URLs and git config can embed tokens: do not print them (`git remote -v`,
   `git config --list`, `cat .git/config`).
   **If a secret is ever displayed by mistake, treat it as compromised: stop, tell the user
   immediately which secret and where it was found, never repeat its value, and recommend
   revoking/rotating it.**
2. **Never run Ansible against a machine.** No `ansible`, `ansible-playbook` (including
   `--check` and `--diff`), `make install`, `make run`, or anything that applies the
   playbook. The user runs it themselves.
3. **Never run SSH.** No `ssh`, `scp`, `sftp`, `rsync` over SSH, `ssh-keygen`, `ssh-add`,
   or anything that opens an SSH connection or touches SSH keys/agent.
4. **Read-only on the host.** Commands executed on this machine must be read-only.
   Writing is allowed only to:
   - files inside this repository (to change code), and
   - a temporary/scratch directory.
   This means: no `sudo` (sudo is passwordless on these machines, so it would run
   silently: never call it, even indirectly through a Makefile target), no package
   installation or upgrade (`brew`, `apt`, `pip`, `npm`, `uv`, `mise`...), no `make`
   targets other than `make lint` and `make help`, no changes to `$HOME` dotfiles,
   `/etc`, system settings (`defaults write`, `gsettings set`, `dconf`, `systemctl`...),
   no starting/stopping services.

## Allowed and expected

- Reading any non-secret file in this repo; inspecting the host in read-only mode
  (e.g. `uname`, `sw_vers`, `brew list`, `dpkg -l`, `command -v`, `--version`) to verify
  assumptions.
- Static linting that does not apply anything: `yamllint`, `shellcheck`, `pre-commit run`,
  `ansible-lint` (it only performs a syntax check).
- Fetching upstream documentation / release pages to check versions.

## Language

- **Everything in this repository is written in English**: code, comments, variable
  and task names, documentation, commit messages, PR titles and descriptions.
  This applies even when the conversation with the user is in another language.

## Git workflow

- **The user manages git.** Never run git commands that change the repository state
  (commit, push, pull, fetch, branch, checkout/switch, merge, rebase, stash, reset,
  restore, tag, cherry-pick, `add`/`rm`/`mv`, opening PRs...) unless the user explicitly
  asks for it. Read-only commands (`git status`, `git diff`, `git log`, `git show`)
  are fine.
- When the user asks for commits: **no `Co-Authored-By` trailer** and no other AI
  attribution (no "Generated with" lines) in commit messages or PR descriptions.
- Commit messages follow Conventional Commits, see `docs/git_commit_template.md`
  (`<type>: <subject>`, imperative, lowercase, no trailing period).
- Keep changes small and focused; one topic per commit.
- On a branch other than `main`/`master`, do not add a commit when it is not needed:
  fold follow-up fixes into the commit they belong to (fixup + autosquash, or
  `--amend` for HEAD) instead of stacking small "fix" commits.

## Conventions for changes

- **Every change must work on both macOS and Debian**: OS-specific things go to the
  `debian` or `macos` role, shared things to `home`. When a tool/config is only relevant to one OS, say so in the
  task name or a comment. Think about both CPU architectures (`arm64` on macOS,
  `amd64` on Debian) when adding downloads.
- Use fully qualified module names (`ansible.builtin.*`, `community.general.*`).
- Tasks must be idempotent: prefer real modules over `command`/`shell`; when `command`/`shell`
  is unavoidable, set accurate `changed_when` / `failed_when`.
- Quote file modes as strings (`mode: "0644"`); dotfiles are not executable.
- Prefer static files (symlinked or copied) over Jinja templates; shell snippets in
  `bashrc.d/` must guard on `command -v` so a missing tool never breaks the shell.
- Prefix role variables with the role name (`debian_`, `macos_`, `home_`).
- Pin versions of downloaded tools in `defaults/main.yml`; never use `latest` URLs.
- Never put secrets in the repo (no vault files, tokens, private hosts) unless the user
  explicitly sets up a dedicated mechanism for it.
- Shell code (bashrc, aliases, functions) must pass `shellcheck` and be compatible with both
  GNU and BSD userlands (macOS `xargs`, `sed`, `grep`, `ls` differ from GNU ones).
- Keep `README.md` in sync when changing bootstrap steps or Makefile targets.

## Linting (mandatory after every change)

After **every** modification, run the linters and fix what they report before
moving on or handing work back. Use the tools from the repository virtualenv
(`.venv/`, created with `uv sync`):

```sh
.venv/bin/ansible-lint           # production profile, must pass
.venv/bin/yamllint .
shellcheck -s bash roles/home/files/bash/bashrc roles/home/files/bash/bash_profile \
  roles/home/files/bash/bashrc.d/*.sh roles/home/files/bin/*
```

`make lint` (pre-commit, all hooks) runs the same checks plus file hygiene hooks,
gitleaks, shfmt, actionlint, zizmor and markdownlint-cli2. pre-commit only sees
files known to git: to include new, untracked files, run

```sh
git ls-files -co --exclude-standard -z | xargs -0 .venv/bin/pre-commit run --files
```

shfmt rewrites files in place (options from `.editorconfig`): report the changes
it makes. On untracked files pre-commit cannot notice these rewrites and
still prints "Passed", so check the files yourself. gitleaks only scans staged changes.

Report the results honestly; never claim a lint pass that did not happen. Warnings
coming from Ansible itself (e.g. `DSA is deprecated`, deprecated `oneline`/`tree`
callbacks) are not caused by this repository and can be ignored.

## Announce every behaviour change

Tell the user about **every** change that alters how something behaves, however
minor it looks (a socket path, a history format, a default option, a renamed file...).
Never change an existing setting silently, even to "improve" it: propose it first,
or at least list it explicitly in the summary of the work.

## Before handing work back

- Make sure the linters above pass, and report their output.
- Summarize what changed, on which OS it has an effect, and what the user should verify
  when they run the playbook themselves.

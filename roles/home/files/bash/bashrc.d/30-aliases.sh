# shellcheck shell=bash
# Colors and aliases working with both GNU and BSD userlands
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
if ls --color=auto -d . >/dev/null 2>&1; then
  alias ls='ls -l --color=auto'
else
  alias ls='ls -lG'
fi
alias grep='grep --color=auto'

# vim muscle memory opens neovim
if command -v nvim >/dev/null 2>&1; then
  alias vi='nvim'
  alias vim='nvim'
  alias vimdiff='nvim -d'
fi

# make less more friendly for non-text input files (Debian)
if [ -x /usr/bin/lesspipe ]; then
  eval "$(SHELL=/bin/sh lesspipe)"
fi

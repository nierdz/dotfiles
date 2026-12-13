# shellcheck shell=bash
# Prompt (keep last: it wraps PROMPT_COMMAND)
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"

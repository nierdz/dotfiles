# shellcheck shell=bash
# mise: versioned dev tools (kubectl, terraform, node, starship...)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
  # put mise tools in PATH right now, so the next files can find them
  eval "$(mise hook-env -s bash)"
fi

# shellcheck shell=bash
# Homebrew environment (macOS)
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [ -x "$brew" ]; then
    eval "$("$brew" shellenv)"
    break
  fi
done
unset brew

# GNU userland first, so ls/sed/grep/tar/find/make behave like on Debian
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
  for gnubin in "$HOMEBREW_PREFIX"/opt/{coreutils,findutils,gnu-sed,gnu-tar,grep,make}/libexec/gnubin; do
    [ -d "$gnubin" ] && PATH="$gnubin:$PATH"
  done
  unset gnubin
  export PATH
fi

# shellcheck shell=bash
# Extra binary directories, added only when they exist. The last one ends up first.
#   openjdk: keg-only Homebrew formula (macOS)
for dir in \
  "${HOMEBREW_PREFIX:-/nonexistent}/opt/openjdk/bin" \
  "$HOME/.config/composer/vendor/bin" \
  "$HOME/.composer/vendor/bin" \
  "$HOME/.local/bin"; do
  case ":$PATH:" in
    *":$dir:"*) ;;
    *) [ -d "$dir" ] && PATH="$dir:$PATH" ;;
  esac
done
unset dir
export PATH

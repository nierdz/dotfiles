# shellcheck shell=bash
# Zscaler client (macOS only, work laptop): stop it when it gets in the way, start it again.
# Adapted from https://github.com/bkahlert/kill-zscaler: launchctl bootout/bootstrap
# with explicit domains (system for the daemons, gui/<uid> for the agents) instead
# of the legacy load/unload. Nothing is disabled or uninstalled: a reboot or a new
# login brings Zscaler back.
if [[ $OSTYPE == darwin* && -d /Applications/Zscaler/Zscaler.app ]]; then
  # _zscaler_launchd start|stop <domain> <plist directory>
  _zscaler_launchd() {
    local action=$1 domain=$2 dir=$3 plist label
    for plist in "$dir"/*zscaler*.plist; do
      [[ -f $plist ]] || continue
      label=$(plutil -extract Label raw -o - "$plist") || return
      if sudo launchctl print "$domain/$label" >/dev/null 2>&1; then
        [[ $action == stop ]] || continue
        sudo launchctl bootout "$domain/$label" || return
        echo "Stopped $domain/$label"
      else
        [[ $action == start ]] || continue
        sudo launchctl bootstrap "$domain" "$plist" || return
        echo "Started $domain/$label"
      fi
    done
  }

  # Daemons first: they watch the agents and must be up before their clients
  zscaler-start() {
    _zscaler_launchd start system /Library/LaunchDaemons &&
      _zscaler_launchd start "gui/$UID" /Library/LaunchAgents &&
      open -a /Applications/Zscaler/Zscaler.app --hide
  }

  # Daemons first, otherwise they restart the agents
  zscaler-kill() {
    _zscaler_launchd stop system /Library/LaunchDaemons &&
      _zscaler_launchd stop "gui/$UID" /Library/LaunchAgents
  }
fi

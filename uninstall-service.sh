#!/bin/sh
# Removes the systemd user service installed by install-service.sh.
# Lingering is left enabled, other user services may rely on it:
#     loginctl disable-linger "$(id -un)"
set -eu

UNIT="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/siginfra.service"

systemctl --user disable --now siginfra.service 2>/dev/null || true
rm -f "$UNIT"
systemctl --user daemon-reload
systemctl --user reset-failed siginfra.service 2>/dev/null || true

echo "Uninstalled. Data in ./data is untouched."

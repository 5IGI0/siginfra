#!/bin/sh
# Installs a systemd *user* service that keeps the stack running,
# including at boot without an open session (via lingering).
set -eu

DIR=$(cd "$(dirname "$0")" && pwd)
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
mkdir -p "$UNIT_DIR"

cat > "$UNIT_DIR/siginfra.service" <<UNIT
[Unit]
Description=siginfra (podman-compose stack)
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
WorkingDirectory=$DIR
ExecStart=$DIR/start.sh
ExecStop=$DIR/stop.sh
Restart=on-failure
RestartSec=10
TimeoutStopSec=120

[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now siginfra.service
# Start the user manager at boot, without needing a login.
if [ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" != "yes" ]; then
    loginctl enable-linger "$(id -un)" 2>/dev/null || {
        echo "Warning: could not enable lingering, the service won't start at boot." >&2
        echo "Run as root: loginctl enable-linger $(id -un)" >&2
    }
fi

echo "Installed. Logs: journalctl --user -u siginfra -f"

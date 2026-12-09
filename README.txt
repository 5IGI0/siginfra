[WIP] rootless podman-based self-hosted development infrastructure (git, actions, ...)

Run as a service (starts at boot, restarts on failure):
    ./install-service.sh
    journalctl --user -u siginfra -f       # logs
    systemctl --user stop siginfra         # stop
    ./uninstall-service.sh                 # uninstall

#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/share/bitbuddy-forwarder"
DAEMON_PATH="$INSTALL_DIR/bitbuddy_forwarder.py"
SERVICE_NAME="bitbuddy-forwarder.service"
SERVICE_PATH="$HOME/.config/systemd/user/$SERVICE_NAME"
LOG_PATH="$HOME/.local/share/bitbuddy-forwarder.log"

usage() {
    echo "Usage: $0 [toggle|enable|disable]"
}

installed() {
    [[ -e "$DAEMON_PATH" || -e "$SERVICE_PATH" || -e "$LOG_PATH" ]] ||
        systemctl --user is-enabled --quiet "$SERVICE_NAME" 2>/dev/null
}

enable() {
    exec "$SCRIPT_DIR/install.sh"
}

disable() {
    echo "This stops and disables the Bit Buddy input forwarder and removes its installed files."
    echo "OS packages and input group membership are left unchanged."
    read -rp "Continue? [y/N] " reply
    case "$reply" in
        [yY]|[yY][eE][sS]) ;;
        *) echo "Aborted."; exit 1 ;;
    esac

    if systemctl --user is-active --quiet "$SERVICE_NAME" 2>/dev/null ||
        systemctl --user is-enabled --quiet "$SERVICE_NAME" 2>/dev/null; then
        systemctl --user disable --now "$SERVICE_NAME"
    fi
    rm -f -- "$SERVICE_PATH" "$DAEMON_PATH" "$LOG_PATH"
    rmdir "$INSTALL_DIR" 2>/dev/null || true
    systemctl --user daemon-reload

    echo "Disabled. OS packages and input group membership were not changed."
}

case "${1:-toggle}" in
    toggle)
        if installed; then
            disable
        else
            enable
        fi
        ;;
    enable)
        enable
        ;;
    disable)
        disable
        ;;
    *)
        usage
        exit 2
        ;;
esac

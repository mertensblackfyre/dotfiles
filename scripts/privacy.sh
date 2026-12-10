#!/bin/sh
set -e
CAM=/etc/modprobe.d/block-camera.conf
MIC=/etc/udev/rules.d/72-block-mic.rules

[ "$(id -u)" -eq 0 ] || { echo "Run with sudo"; exit 1; }

case "$1" in
  block)
    printf 'blacklist uvcvideo\ninstall uvcvideo /bin/false\n' > "$CAM"
    echo 'SUBSYSTEM=="sound", KERNEL=="pcmC*D*c", TAG-="uaccess", MODE="0000"' > "$MIC"
    ;;
  unblock)
    rm -f "$MIC"
    ;;
  *)
    echo "Usage: $0 block|unblock (unblock = mic only)"; exit 1
    ;;
esac
echo "Done. Reboot to apply."

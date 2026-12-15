#!/bin/bash
# One-time installer for the BC-250 VRM driver on Bazzite. Run with sudo.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
U=${SUDO_USER:?run with sudo}; H=$(getent passwd "$U" | cut -d: -f6)
REPO=$H/src/bc250-vrm-dkms
K=$(uname -r)

install -d /usr/local/src/bc250-vrm
cp -a "$REPO"/{Makefile,bc250_vrm_core.c,nct6687_smbus.c,nct6687_smbus.h,dkms.conf,LICENSE,README.md} /usr/local/src/bc250-vrm/
install -Dm755 "$HERE/bc250-vrm-load" /usr/local/sbin/bc250-vrm-load
install -Dm644 "$HERE/bc250-vrm.service" /etc/systemd/system/bc250-vrm.service
install -Dm644 "$REPO/bc250_vrm.ko" "/usr/local/lib/bc250-vrm/$K/bc250_vrm.ko"

systemctl daemon-reload
systemctl enable --now bc250-vrm.service
echo
systemctl --no-pager --lines=5 status bc250-vrm.service || true
echo
dmesg | grep -iE 'bc250_vrm|nct6687_smbus' | tail -5 || true
echo
sensors 'bc250_vrm-*' 2>/dev/null || ls /sys/class/hwmon/*/name | xargs grep -l bc250 || true

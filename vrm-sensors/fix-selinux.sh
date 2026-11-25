#!/bin/bash
# Let SELinux allow loading the bc250_vrm module from /usr/local. Run with sudo.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)

semanage fcontext -a -t modules_object_t '/usr/local/lib/bc250-vrm(/.*)?' 2>/dev/null \
  || semanage fcontext -m -t modules_object_t '/usr/local/lib/bc250-vrm(/.*)?'
restorecon -Rv /usr/local/lib/bc250-vrm
install -Dm755 "$HERE/bc250-vrm-load" /usr/local/sbin/bc250-vrm-load

systemctl reset-failed bc250-vrm.service || true
systemctl restart bc250-vrm.service
echo
systemctl --no-pager --lines=5 status bc250-vrm.service || true
echo
echo "== I/O ports in use (nct6687 vs bc250_vrm) =="
grep -iE '0a2[0-7]' /proc/ioports || true
echo
dmesg | grep -iE 'bc250_vrm|nct6687_smbus' | tail -5 || true
echo
sensors 'bc250_vrm-*' 2>/dev/null || true

#!/bin/bash
# Keep the USB Bluetooth controller from autosuspending (prevents controller lag/dropouts).
# Persistent: btusb module option. Immediate: set the device's runtime PM to "on".
set -e
echo 'options btusb enable_autosuspend=0' > /etc/modprobe.d/btusb-no-autosuspend.conf
for d in /sys/bus/usb/drivers/btusb/*-*:*; do
  p=$(dirname "$(readlink -f "$d")")/power/control
  [ -w "$p" ] && echo on > "$p"
done
echo "btusb autosuspend: $(cat /sys/module/btusb/parameters/enable_autosuspend) (module param, N after next boot)"
for d in /sys/bus/usb/drivers/btusb/*-*:*; do echo "$d power: $(cat "$(dirname "$(readlink -f "$d")")/power/control")"; done
echo DONE

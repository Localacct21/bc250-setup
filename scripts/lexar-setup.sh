#!/bin/bash
# Format the Lexar 2TB SSD as ext4 and mount it at /var/mnt/lexar for a Steam library.
# ERASES the Lexar. Its old data was copied to /var/mnt/ai_drive/Lexar_backup first.
set -euo pipefail

SERIAL=2325Q30314800642   # Lexar 2TB SSD serial, so we never touch the wrong disk
DEV=$(lsblk -dno NAME,SERIAL | awk -v s="$SERIAL" '$2==s {print "/dev/"$1}')
[ -b "${DEV:-}" ] || { echo "Lexar (serial $SERIAL) not found"; exit 1; }
echo "Lexar is $DEV:"; lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "$DEV"
read -rp "Type ERASE to wipe $DEV and format it ext4: " ok
[ "$ok" = ERASE ] || { echo "Cancelled"; exit 1; }

# unmount anything on it
for p in $(lsblk -lno NAME "$DEV" | tail -n +2); do umount "/dev/$p" 2>/dev/null || true; done
rmdir /var/mnt/lexar-check 2>/dev/null || true

wipefs -a "$DEV"
parted -s "$DEV" mklabel gpt mkpart lexar ext4 1MiB 100%
udevadm settle
PART=$(lsblk -lno NAME "$DEV" | sed -n 2p); PART=/dev/$PART
mkfs.ext4 -F -L Lexar -m 0 "$PART"
udevadm settle
UUID=$(blkid -s UUID -o value "$PART")

mkdir -p /var/mnt/lexar
sed -i '\#/var/mnt/lexar #d' /etc/fstab
echo "UUID=$UUID  /var/mnt/lexar  ext4  defaults,noatime,nofail,x-systemd.device-timeout=10s  0 2" >> /etc/fstab
systemctl daemon-reload
mount /var/mnt/lexar
chown 1000:1000 /var/mnt/lexar
df -h /var/mnt/lexar
echo "Done. Lexar is ext4 at /var/mnt/lexar and mounts at every boot."

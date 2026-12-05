#!/usr/bin/env bash
# Settings for this machine that are not files. Run by `dot apply`; safe to
# run again.
set -euo pipefail

layer=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
reboot=0

# Data disks.
fstab_changed=0
while read -r line; do
  [[ -z $line || $line == \#* ]] && continue
  uuid=${line%%[[:space:]]*}
  if ! grep -q "^${uuid}[[:space:]]" /etc/fstab; then
    echo "fstab: adding $uuid"
    printf '%s\n' "$line" | sudo tee -a /etc/fstab >/dev/null
    fstab_changed=1
  fi
done <"$layer/fstab.append"
if ((fstab_changed)); then
  sudo systemctl daemon-reload
  reboot=1
fi

# Kernel parameter from system/etc/limine-entry-tool.d: it only reaches the
# next boot once the boot images are rebuilt.
if ! grep -q 'amdgpu.ppfeaturemask=0xfff7ffff' /proc/cmdline; then
  echo "boot: rebuilding images for the amdgpu kernel parameter"
  sudo omarchy-boot-rebuild
  reboot=1
fi

# The fan driver is loaded at boot (system/etc/modules-load.d).
[[ -d /sys/module/nct6687 ]] || reboot=1

for unit in coolercontrold.service smartd.service rgb-redbull.service; do
  if ! systemctl is-enabled -q "$unit"; then
    sudo systemctl enable "$unit"
    reboot=1
  fi
done

if ((reboot)); then
  echo "Reboot to finish (the disk passphrase has to be typed at the machine)."
fi

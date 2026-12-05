#!/usr/bin/env bash
# Settings that are not files. Run by `dot apply`; safe to run again.
set -euo pipefail

# Theme. `dot apply` puts this one back, so change the name here when you
# switch themes for good.
theme=ristretto
if [[ $(cat ~/.local/state/omarchy/current/theme.name 2>/dev/null) != "$theme" ]]; then
  omarchy-theme-set "$theme"
fi

if [[ $(omarchy-default-browser 2>/dev/null) != chrome ]]; then
  omarchy-default-browser chrome
fi

if [[ $(omarchy-default-dictation 2>/dev/null) != superwhisper ]]; then
  omarchy-install-dictation-superwhisper --background
fi

# Joining the tailnet (`sudo tailscale up`) is a manual step: it needs a login.
if ! systemctl is-enabled -q tailscaled.service; then
  sudo systemctl enable --now tailscaled.service
fi

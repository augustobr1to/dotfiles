#!/usr/bin/env bash
# Settings that are not files. Run by `dot apply`; safe to run again.
set -euo pipefail

layer=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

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

# Git identities for work and client projects live in a local file that is
# created once and then left alone (see home/.config/git/config.local.example).
git_local=~/.config/git/config.local
if [[ ! -e $git_local ]]; then
  install -m 600 "$layer/home/.config/git/config.local.example" "$git_local"
fi
git_email=$(git config --global --includes user.email || true)
if [[ $git_email != *@users.noreply.github.com ]]; then
  echo "warning: global Git email is '${git_email:-unset}', not the GitHub noreply address" >&2
fi

# Joining the tailnet (`sudo tailscale up`) is a manual step: it needs a login.
if ! systemctl is-enabled -q tailscaled.service; then
  sudo systemctl enable --now tailscaled.service
fi

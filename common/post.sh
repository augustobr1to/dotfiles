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

# Claude Code plugins enabled in home/.claude/settings.json: add the
# marketplaces they come from, then install the ones missing. Accounts added
# with `omarchy agent account add claude` share ~/.claude's settings and plugins.
if command -v claude >/dev/null && [[ -r ~/.claude/settings.json ]]; then
  known=~/.claude/plugins/known_marketplaces.json
  while IFS=$'\t' read -r name repo; do
    if [[ ! -f $known ]] || ! jq -e --arg n "$name" 'has($n)' "$known" >/dev/null; then
      echo "claude: adding plugin marketplace $name"
      claude plugin marketplace add "$repo" >/dev/null
    fi
  done < <(jq -r '.extraKnownMarketplaces // {} | to_entries[]
    | select(.value.source.source == "github") | [.key, .value.source.repo] | @tsv' ~/.claude/settings.json)

  installed=$(claude plugin list 2>/dev/null || true)
  while read -r plugin; do
    if ! grep -qF "❯ $plugin" <<<"$installed"; then
      echo "claude: installing plugin $plugin"
      claude plugin install "$plugin" >/dev/null || echo "claude: could not install $plugin" >&2
    fi
  done < <(jq -r '.enabledPlugins // {} | to_entries[] | select(.value)
    | .key | select(endswith("@builtin") | not)' ~/.claude/settings.json)
fi

# Joining the tailnet (`sudo tailscale up`) is a manual step: it needs a login.
if ! systemctl is-enabled -q tailscaled.service; then
  sudo systemctl enable --now tailscaled.service
fi

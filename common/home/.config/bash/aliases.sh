# Aliases on top of Omarchy's (ls, cd, g, d, n and the rest come from Omarchy).

# Files
alias l='ls -CF'
alias la='ls -A'
alias ll='ls -alF'
alias grep='grep --color=auto'
alias fc='find . -mindepth 1 -type d | wc -l'                # every subfolder, recursively
alias fct='find . -mindepth 1 -maxdepth 1 -type d | wc -l'   # top-level subfolders only

# System
alias listen='sudo ss -tulpn | grep LISTEN'
alias stail='journalctl -f'

# Docker
alias dcls='docker container ls'
alias dclsa='docker container ls -a'
alias dvls='docker volume ls'
alias dnls='docker network ls'
alias dils='docker image ls'
alias dilsa='docker image ls -a'
alias dsp='docker system prune -a'
alias dvp='docker volume prune -a'
alias de='docker exec -it'
alias dl='docker logs'
alias dck='docker stop $(docker ps -a -q) && docker rm $(docker ps -a -q)'

# Git: sync and inspect
alias gsync='git fetch origin --prune && git branch -vv'
alias gst='git status -sb'
alias glog='git log --oneline --graph --decorate --all'
alias gbr='git branch -vv'

# Git: delete local branches whose remote branch is gone
alias gclean='git branch -vv | grep ": gone]" | awk "{print \$1}" | xargs git branch -D'

# Git: worktrees
alias wtl='git worktree list'
alias wtp='git worktree prune'

# Wrangler: several Cloudflare logins and accounts (native auth profiles,
# wrangler >= 4.152). One alias per account: _wrangler_as <profile> <account_id>
#   profile    = which login (default = the main login)
#   account_id = which account inside that login; a project's own account_id still wins
# `login` and `whoami` reject --profile, so they go through `auth create` and a
# private directory bound to the profile.
_wrangler_as() {
  local profile=$1 account=$2 dir=$HOME/.config/wrangler-profiles/$1
  shift 2
  case ${1:-} in
  login)
    shift
    mkdir -p "$dir" || return
    if [[ $profile == default ]]; then
      command wrangler login "$@"
    else
      command wrangler auth create "$profile" "$@" &&
        command wrangler auth activate "$profile" "$dir"
    fi
    ;;
  whoami)
    shift
    if [[ ! -d $dir ]]; then
      echo "wrangler profile \"$profile\" is not set up yet; run the login subcommand of this alias first." >&2
      return 1
    fi
    command wrangler --cwd "$dir" whoami "$@"
    ;;
  *)
    CLOUDFLARE_ACCOUNT_ID=$account command wrangler --profile "$profile" "$@"
    ;;
  esac
}

# One row per account: <alias> <profile (login)> <account_id> <label>
_wrangler_accounts=(
  'wranglercoody     default    51a60f4777316c6bfd6b773b58a494e8 coody.app › coody'
  'wranglervila      default    9119b7496767fec497f6627c5ca56f32 coody.app › vilanoeldobem'
  'wrangleraugusto   default    a9bdfd05d7fde688e1e9b869d6cd0396 coody.app › augustobr1to'
  'wranglersp        solarprime c5b5588e03c4e41c12e5d98225841cbf solarprime › solarprime'
  'wranglersplife    solarprime c2311617344d99952cdba0705c62318a solarprime › life-core'
  'wranglerspaugusto solarprime e67f7da78849db28c71b689da2f5c7d3 solarprime › personal account of the login'
  'wranglersc        spaceclass 0b8449394d72e4d2dc4925507118e19c spaceclass › spaceclass'
)
for _row in "${_wrangler_accounts[@]}"; do
  read -r _name _profile _account _ <<<"$_row"
  alias "$_name=_wrangler_as $_profile $_account"
done
unset _row _name _profile _account _

# Bare `wrangler` in a terminal: pick the account, then type the command.
# With arguments (or without a terminal) it is the untouched wrangler binary.
wrangler() {
  if (($#)) || [[ ! -t 0 || ! -t 1 ]]; then
    command wrangler "$@"
    return
  fi
  local name profile account label cmd row i=1 choice
  echo 'Which Cloudflare account?'
  for row in "${_wrangler_accounts[@]}"; do
    read -r name profile account label <<<"$row"
    printf '%2d) %-18s %s\n' "$i" "$name" "$label"
    ((i++))
  done
  read -rp 'Account (number): ' choice || return
  if [[ ! $choice =~ ^[0-9]+$ ]] || ((choice < 1 || choice > ${#_wrangler_accounts[@]})); then
    return 1
  fi
  read -r name profile account label <<<"${_wrangler_accounts[choice - 1]}"
  echo 'Wrangler command (empty = list of commands):'
  read -erp "$name › " cmd || return
  history -s -- "$name $cmd" # ↑ recalls the direct form
  # The command is split like a shell line, quotes included, as typed.
  eval "_wrangler_as \"\$profile\" \"\$account\" $cmd"
}

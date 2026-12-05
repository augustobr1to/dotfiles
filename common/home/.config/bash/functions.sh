# Functions on top of Omarchy's.

# Dev ports checked by portsls and freed by portskill
DEV_PORTS=(5180 2567 4984 8080 8787 5172 5173 5174 5175 5178 5177 5176 5179 3333 3000)

portsls() {
  printf '🔍 Scanning dev ports...\n\n'
  local port
  for port in "${DEV_PORTS[@]}"; do
    if lsof -t -i :"$port" -sTCP:LISTEN >/dev/null 2>&1; then
      echo "⚡ PORT $port — IN USE"
      lsof -i :"$port" -sTCP:LISTEN | awk 'NR > 1 {printf "   %-8s PID:%-6s %s\n", $1, $2, $9}'
    else
      echo "✅ PORT $port — free"
    fi
  done
}

portskill() {
  printf '💀 Killing dev ports...\n\n'
  local port pids
  for port in "${DEV_PORTS[@]}"; do
    pids=$(lsof -t -i :"$port" -sTCP:LISTEN 2>/dev/null)
    if [[ -n $pids ]]; then
      echo "$pids" | xargs kill -9
      echo "🔥 Killed port $port (PID: $(echo $pids))"
    else
      echo "✅ Port $port already free"
    fi
  done
}

# Remove a worktree, prune, and delete its branch.
# Usage: wtrm <worktree-path> <branch-name>
wtrm() {
  if [[ -z ${1:-} || -z ${2:-} ]]; then
    echo "Usage: wtrm <worktree-path> <branch-name>"
    return 1
  fi
  git worktree remove --force "$1" &&
    git worktree prune &&
    git branch -D "$2" &&
    echo "✅ Worktree and branch '$2' removed."
}

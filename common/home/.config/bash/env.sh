# Paths for tools installed outside pacman. Each one is added only when the
# tool is there, so a fresh install without it gets no dead PATH entries.

for dir in "$HOME/.bun/bin" "$HOME/go/bin" "$HOME/.resend/bin"; do
  if [[ -d $dir && ":$PATH:" != *":$dir:"* ]]; then
    PATH="$dir:$PATH"
  fi
done
unset dir
export PATH

if [[ -d $HOME/.bun ]]; then
  export BUN_INSTALL="$HOME/.bun"
fi

# Vite+: bundling and build tooling only. Its shims are deliberately not put on
# PATH: mise owns Node.
if [[ -r $HOME/.vite-plus/env ]]; then
  . "$HOME/.vite-plus/env"
fi

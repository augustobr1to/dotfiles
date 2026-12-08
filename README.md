# dotfiles

My [Omarchy](https://omarchy.org) environment: everything I changed on top of a
stock install, kept here so a new disk or a new machine can be brought back to
the same state.

It holds only what differs from Omarchy's defaults. Omarchy owns the rest and
keeps it up to date.

## Layout

```
dot                 apply | status | add
common/             applies to any of my Omarchy machines
hosts/<hostname>/   applies to one machine (its hardware)
```

Both kinds of layer have the same shape, and every part is optional:

| Path | What it is | How it is applied |
|---|---|---|
| `packages.txt`, `aur.txt` | Package names, one per line | `omarchy-pkg-add`, `omarchy-pkg-aur-add` |
| `optional.txt` | Packages with a description, `aur:` prefix for the AUR | Offered one by one; answers kept per machine |
| `home/` | Mirror of `$HOME` | Symlinked file by file |
| `system/` | Mirror of `/` | Copied as root, never symlinked |
| `post.sh` | Idempotent commands for what is not a file | Run last |

`dot apply` goes through `common/` and then `hosts/$(uname -n)/`.

## Restore on a fresh install

1. Install Omarchy. Give the machine the same hostname as its layer in `hosts/`
   (`omarchy` for the desktop), or pass `DOT_HOST=<name>` to `dot` below.
2. Clone and apply:

   ```sh
   git clone https://github.com/augustobr1to/dotfiles.git ~/Work/augusto/git/dotfiles
   cd ~/Work/augusto/git/dotfiles
   ./dot apply --dry-run   # shows what would change
   ./dot apply             # asks for the sudo password
   ```

   Files that `apply` replaces are kept in `~/dotfiles_backup_<timestamp>/`.
   `apply` also asks about each optional package (`common/optional.txt`);
   the answers are kept in `~/.local/state/dot/optional`, and
   `./dot optional` asks again.
3. Reboot when `apply` says so (kernel parameter, fan driver, data disks).
4. Do the manual steps below.

### Manual steps

Secrets are not in this repository, so these have to be redone by hand:

- **SSH key**: `ssh-keygen -t ed25519`, then add the public key to GitHub.
- **Remote login**: `omarchy-setup-security-sshd --gh-keys <github-user>` (or
  `--key="<public key>"`) installs the server, opens the firewall and
  authorizes the key.
- **GitHub CLI**: `gh auth login`.
- **Claude accounts**: the first `claude` login is the main account. Add the
  others with `omarchy agent account add claude <label>` and switch with
  `omarchy agent account use <label>`; they share `~/.claude/settings.json`,
  the instructions and the plugins.
- **Tailscale**: `sudo tailscale up`.
- **Sign in again**: Chrome, Claude Code and Claude Desktop, Codex,
  Antigravity, opencode, Superwhisper, Steam.
- **CoolerControl**: open `http://localhost:11987` and set a password; a fresh
  install comes with the default one.

## Shell

Bash, as Omarchy ships it. `~/.bashrc` is Omarchy's own plus three files in
`~/.config/bash/`: `env.sh` (tool paths, only for tools that are installed),
`aliases.sh` and `functions.sh`. Omarchy's aliases and functions stay; these
add to them.

## Coding agents

- `~/.agents/AGENTS.md` holds the instructions for every agent; Omarchy links
  it into each one (`~/.claude/CLAUDE.md` points at it).
- `~/.claude/settings.json`: model and effort, permissions, the `rtk` hook,
  status line and plugins. `post.sh` installs the enabled plugins.
- Claude Code may rewrite `settings.json` when you change a setting inside it.
  `./dot status` then shows it as `differs`; `./dot add ~/.claude/settings.json`
  keeps the new version.

## Git identity

`~/.config/git/config` sets the default identity on every machine: my GitHub
noreply address, so commits link to my account without exposing a mailbox.
`useConfigOnly` stops Git from making up an identity from `user@hostname`.

Work and client addresses are never written in this repository. They go in
`~/.config/git/config.local`, which `dot apply` creates once from
`config.local.example` and then leaves alone:

```ini
# ~/.config/git/config.local
[includeIf "gitdir:~/Work/acme/"]
	path = ~/.config/git/identity-acme

# ~/.config/git/identity-acme
[user]
	email = you@acme.example
```

Every repository below `~/Work/acme/` then commits with that address. For a
single repository, run `git config user.email you@acme.example` inside it.
`git config --show-origin user.email` shows which identity a repository will
use and which file it comes from.

The Git files are plain Git configuration and work the same on macOS and
Linux. `dot` itself only runs on Omarchy.

On GitHub, *Settings > Emails > Keep my email addresses private* and *Block
command line pushes that expose my email* make the server refuse a push that
carries another address of mine.

## Day to day

```sh
./dot status                        # what is missing or has drifted
./dot add ~/.config/foo/bar.conf    # start tracking a file (common layer)
./dot add --host ~/.config/foo/baz  # same, for this machine only
```

- **New package**: add its name to a `packages.txt` (or `aur.txt`).
- **`status` says `unlinked` or `differs` for a home file**: a program replaced
  the symlink with a regular file. `./dot add <file>` takes the new content
  into the repository; `./dot apply --only home` puts the repository's version
  back instead.
- **`status` says `differs` for a system file**: if the machine is right, copy
  the file into `hosts/<hostname>/system/`; if the repository is right, run
  `./dot apply --only system`.
- **Theme**: `common/post.sh` names the theme that `apply` restores.
- **Moving this clone**: the links in `$HOME` point into it, so run
  `./dot apply --only home` from the new location right after moving it.

## Not covered

- Browser profiles and application state.
- `~/.config/mimeapps.list`: Omarchy's default plus the browser chosen in
  `common/post.sh`.
- Omarchy's preinstalled apps that I removed come back on a fresh install.
- A full restore onto an empty disk has not been rehearsed. What was tested:
  linking `home/` into a home directory freshly populated from `/etc/skel`,
  that every listed package resolves, and that `status` is clean on the
  machine the files were captured from.

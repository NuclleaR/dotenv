# dotenv

Personal dotfiles and machine-provisioning scripts — plain bash setup scripts per distribution, plus the zsh config they wire up. No dependencies, no build step: clone the repo and run a script.

Covered: openSUSE, Arch, Ubuntu/Pop!\_OS, Fedora, macOS.

## Layout

| Path | What it is |
| --- | --- |
| `common/` | Distribution-independent **setup** functions: `logger.sh`, `utils.sh` (`command_exists`, `setup_zshrc`, `install_cargo_app`), `git_conf.sh`, `rust.sh`, `ssh.sh`, `gpg.sh`, `herdr.sh`, plus the `backup-ssh.sh` / `restore-ssh.sh` helpers |
| `shared/` | The **runtime** zsh config, sourced from `~/.zshrc`: `zsh.sh` (entry point), `aliases.sh`, `skim.sh`, `starship.toml` |
| `openSUSE/` | zypper installs and zypper aliases |
| `arch/`, `arch.sh` | Arch bootstrap with per-topic modules (drivers, zram, packages, cli tools) |
| `ubuntu/` | Ubuntu/Pop!\_OS bootstrap with `modules/` |
| `fedora/` | `shell.sh` and `postinstall.sh` follow the current pattern; `bootstrap.sh` is an older self-contained script |
| `macos/` | Older self-contained bootstrap script |
| `git/` | Global gitignore, symlinked by `common/git_conf.sh` |
| `herdr/` | Herdr app mods and patches. `common/herdr.sh` symlinks the mods into `~/.config/herdr-app/mods` and rebuilds the `my-tabs` / `my-layout` clones; run it after every Herdr update |
| `kde/`, `kde_shell.sh` | KDE keyboard remapping and config backup |
| `keyd/` | keyd keymap (`default.conf`) |
| `vscode/` | Recommended extensions and settings |

Setup and config are deliberately separate: setup differs per distribution, config does not.

## Quick start (openSUSE)

```bash
git clone https://github.com/NuclleaR/dotenv.git ~/.shell/dotenv
~/.shell/dotenv/openSUSE/shell.sh
```

That script:

1. installs `zsh`, `git` and `curl` via zypper;
2. installs [starship](https://starship.rs) with its official install script and symlinks `shared/starship.toml` to `~/.config/starship.toml`;
3. clones `zsh-autosuggestions` and `zsh-syntax-highlighting` into `~/.zsh/` (they are not packaged for openSUSE);
4. backs up any existing `~/.zshrc` to `.zshrc.backup.<timestamp>` and generates a new one that sources `shared/zsh.sh`;
5. appends the zypper aliases from `openSUSE/aliases.sh`;
6. prints how to make zsh the default shell — it never runs `chsh` for you.

Rust is separate:

```bash
~/.shell/dotenv/common/rust.sh
```

It installs rustup with `--no-modify-path`; `cargo` lands on `PATH` through `shared/zsh.sh`, which sources `~/.cargo/env`.

## SSH, GPG and the remote box

```bash
./common/ssh.sh                          # ed25519 key, keychain, ~/.ssh/config, GitHub
./common/ssh.sh -n id_ed25519_work -H github-work
./common/gpg.sh                          # signing key + git commit.gpgsign
./fedora/postinstall.sh                  # firewalld, fail2ban, fstrim, journal cap
./fedora/storage.sh -s 120G              # VDO-backed ~/projects volume + package stores
./fedora/shell.sh                        # zsh, starship, ~/.zshrc
./fedora/apps.sh -a                      # podman, cli tools, rust, starship, mise, fonts
```

### Without cloning

All four Fedora scripts run straight off the internet, no clone needed. On a
fresh system run them **in this order**:

```bash
RAW=https://raw.githubusercontent.com/NuclleaR/dotenv/main
curl -fsSL $RAW/fedora/postinstall.sh | bash          # 1. harden it first
curl -fsSL $RAW/fedora/storage.sh     | bash          # 2. carve the projects volume, if wanted
curl -fsSL $RAW/fedora/shell.sh       | bash          # 3. zsh and its config
curl -fsSL $RAW/fedora/apps.sh        | bash -s -- -a # 4. everything else
```

**`postinstall.sh` goes first, always.** The name means *after installing the
operating system*, not after installing software. It is what closes the box:
firewall up, fail2ban watching sshd. Everything after it pulls packages and opens
ports, so running it later leaves a freshly installed machine exposed for the
whole length of the setup. It depends on nothing the other scripts provide and
installs what it needs itself.

Anything that has to happen *after* `apps.sh` goes at the end of the sequence as
its own step — never folded back into `postinstall.sh`.

`storage.sh` comes next, when this machine wants the projects volume at all, so
that it exists before anything starts filling the disk — the package manager
stores live inside it, and `apps.sh` would otherwise fill the old location.

`shell.sh` then goes before `apps.sh`: the rest of the setup is nicer to drive
from a shell that is already zsh with its config, and nothing in `apps.sh` is
needed to get there.

`bash`, not `sh` — they use arrays and `mapfile`.

`postinstall.sh` and `apps.sh` only touch system packages and system config, so
they need nothing else. `shell.sh` does need the runtime config, and gets it into
`~/.shell` one of two ways:

- **piped** — downloads `shared/{zsh,aliases,skim}.sh`, `shared/starship.toml`
  and `fedora/aliases.sh` into `~/.shell/`. That directory is then *managed*: a
  re-run overwrites it, so keep local changes in the repo.
- **from a clone** — symlinks `~/.shell/shared` and `~/.shell/fedora` at the
  repo instead, so editing a file in the repo still applies to every new shell
  with nothing to re-run.

Either way `~/.zshrc` sources `~/.shell/shared/zsh.sh` and
`~/.config/starship.toml` links to `~/.shell/shared/starship.toml`.

`common/ssh.sh` and `common/gpg.sh` still want the repo on disk — clone it as
above.

`common/ssh.sh` asks for the key passphrase interactively and never overwrites an
existing key. It owns a marked block in `~/.ssh/config`, so hand-written host
entries around it survive. `keychain` (installed by `fedora/shell.sh`) keeps one
ssh-agent per host, so on a machine you reach from many terminals the passphrase
is asked by the first session after a boot and by none of the ones after it.

`fedora/postinstall.sh` is written for a headless box reached over SSH: it
detects the port sshd actually listens on and allows it in firewalld's default
zone *before* the old ufw setup is removed, and puts the local networks in
fail2ban's `ignoreip` so a ban can never lock you out of your own LAN. firewalld is stopped, disabled and masked; the
package is only removed when nothing else depends on it.

### The projects volume

`fedora/storage.sh` carves a logical volume out of the free space in the volume
group, puts XFS on it and mounts it at `~/projects`. It never wipes a disk — the
space comes from what is unallocated in an existing VG.

By default the volume is VDO backed (block level dedup + compression), because
`npm` *copies* packages into every `node_modules`: twenty worktrees of one repo
are twenty physical copies of the same tree. `pnpm` and `bun` solve that
themselves by hardlinking out of a shared store, so `--no-vdo` is the right call
if nothing you build uses npm or yarn classic.

The package manager stores live **inside** the volume, at `~/projects/.stores`,
and `shared/zsh.sh` exports the cache variables when that directory exists. This
is not cosmetic: a hardlink cannot cross a filesystem boundary, so a pnpm or bun
store left on `/` while the projects live on their own volume silently degrades
to copying every package.

Two things to keep an eye on with VDO:

- it is **thin provisioned**. `df` shows the virtual size; the number that
  matters is `sudo vdostats --human-readable`. When physical use nears 100%,
  writes fail regardless of what `df` says.
- physical space is reclaimed **only** through discard, so the script overrides
  `fstrim.timer` from weekly to daily.

## Other machines

```bash
./arch.sh -h                # Arch: -i <name>, -u, -a, -v
./ubuntu/bootstrap.sh -h    # Ubuntu/Pop!_OS: -i <name|group>, -a, -v
./fedora/bootstrap.sh
./macos/bootstrap.sh
```

Standalone helpers: `./common/ssh.sh`, `./common/gpg.sh`, `./arch/drivers.sh`, `./arch/zram.sh <setup|disable|stats>`, `./kde/keyboard.sh`, `./kde_shell.sh` (backs up KDE config to `~/.kde_backups`).

> The older scripts (`arch.sh`, `ubuntu/bootstrap.sh`, `arch/zram.sh`, `kde/keyboard.sh`) still hardcode `$HOME/dev/dotenv` as the repo location; the newer ones resolve their own path and work from anywhere.

## Shell config

`~/.zshrc` is generated and contains nothing but a `source` of `shared/zsh.sh`, which sets up completion, history, key bindings, then sources its siblings and initialises the tools:

- `aliases.sh` — eza, zoxide and tailscale aliases, each guarded by `command -v`, so a missing tool never breaks `ls`, `tree` or `cd`; `v` (bat) and `e` (micro) are checked on every start and skipped with a warning when the name is already taken by an alias, function, builtin or command, or the tool is missing;
- `skim.sh` — skim key bindings plus the `skf`, `gco` and `skrg` fuzzy finders;
- starship prompt, zoxide, `~/.cargo/env`;
- the zsh plugins from `~/.zsh/`, with `zsh-syntax-highlighting` last (it hooks into ZLE and must register after everything else).

Edit the files in this repo — `~/.config/starship.toml` is a symlink and `~/.zshrc` only points here, so changes apply without re-running any setup.

## Herdr

```bash
./common/herdr.sh
herdr-app do layout.switch --name my-layout
```

Run it after cloning and after every Herdr update. It symlinks the mods in
`herdr/mods` into `~/.config/herdr-app/mods`, creates
`~/.config/herdr-app/my-links.json` from the example the first time, and rebuilds
the `my-tabs` / `my-layout` clones from what the installed Herdr ships plus
`herdr/patches/`. Restart Herdr after it when a mod got a new file.

The tab bar gets side panels for MRs/PRs, Worktrees, Just and Docker. The sliders
button at its end turns those and VS Code on or off per space, over a default.

### Opening work links in another browser

Ctrl+click on a link in a terminal, and the ↗ button in the MR panel, open the
link in the system's default browser — unless `~/.config/herdr-app/my-links.json`
names another browser for its host:

```json
{
  "rules": [
    { "hosts": ["gitlab.example.com", "*.atlassian.net"], "open": ["brave"] }
  ]
}
```

- `hosts` — exact host names, or `*.example.com` for every subdomain of
  `example.com` (not `example.com` itself).
- `open` — the browser command and its arguments; the URL is added last, e.g.
  `["brave", "--profile-directory=Profile 1"]`.
- Rules are tried in order and the first match wins; no match means the default
  browser. A browser that is not installed falls back to the default one too.
- The file is read on every click, so an edit applies at once. A broken rule is
  skipped, the rest still work, and a notification says which one.

Setup on a new machine:

1. `./common/herdr.sh` — copies `herdr/my-links.example.json` to
   `~/.config/herdr-app/my-links.json` if it is not there yet; it never
   overwrites it.
2. Put your hosts and browser into `~/.config/herdr-app/my-links.json`.
3. Restart Herdr once, so the link handler and the layout load.

The file is per machine on purpose: this repo is public, and the work hosts stay
out of it. Only the example is committed.

## Conventions

Every installer is idempotent: it checks whether the tool is already there and says so instead of reinstalling, and anything that writes to a config file looks for its own marker first. Existing user files are backed up, never silently overwritten. All output goes through the `log_info` / `log_success` / `log_warning` / `log_error` helpers in `common/logger.sh`.

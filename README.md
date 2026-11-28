# dotfiles

Config for a Fedora dev laptop (also run headless over SSH/Tailscale) and a
Mac. Everything is symlinked into `$HOME` by `install.sh`.

## New machine

```sh
git clone https://github.com/AbuDubu/dotfiles ~/dotfiles && cd ~/dotfiles
./install.sh                    # symlink configs (backs up anything in the way)
sudo ./packages/fedora.sh       # system packages (dnf)
./packages/toolchains.sh        # rustup, opam, ghcup, uv, cargo tools, podman user services
sudo ./packages/headless.sh     # lid/suspend, tailscale, keys-only ssh
gh auth login && gh auth setup-git
```

`install.sh --dry-run` shows what it would do. `toolchains.sh` takes step names
to run only some: `rust cargo-tools ocaml haskell python containers`. All
scripts are safe to re-run. `sudo` scripts need a real terminal (they prompt
for a password).

## Layout

| Path | What |
|---|---|
| `install.sh` | Symlinks everything below into `$HOME` (`LINKS` array). |
| `packages/fedora.sh` | dnf packages; enables sshd; opens mosh's UDP ports. |
| `packages/toolchains.sh` | Per-user language toolchains + Podman user services. No sudo. |
| `packages/headless.sh` | Lid/suspend behaviour, GDM suspend, Tailscale, keys-only SSH. |
| `fish/` | Fish shell (login shell). → `~/.config/fish` |
| `zsh/` | Zsh + Oh My Zsh (kept for the Mac / fallback). |
| `nvim/` | Neovim, see [`nvim/README.md`](nvim/README.md). → `~/.config/nvim` |
| `helix/` | Helix editor. → `~/.config/helix` |
| `tmux/` | tmux + TPM plugins. → `~/.config/tmux` |
| `ghostty/` | Ghostty terminal; `linux.conf` is linked as `local.conf` on Linux. |
| `git/` | `~/.gitconfig` |
| `btop/`, `lazygit/` | Their configs. |
| `clang-format/`, `clang-tidy/` | Default C/C++ style and lints in `$HOME`. |
| `containers/quadlet/` | Example Quadlet (container as a systemd service). Not linked. |

## Theme: the terminal is the only colour source

Every tool uses only the terminal's 16 ANSI palette colours, never hex, so
**changing `theme =` in `ghostty/config` recolours everything**, and it all
still works on the bare Linux console when headless. The palette is currently
Alabaster Dark (`ghostty/themes/alabaster_dark`).

| Tool | How |
|---|---|
| nvim | `termguicolors = false` + `nvim/colors/ansi.lua` (own scheme, every group mapped to a palette slot); lualine `16color` |
| helix | built-in `base16_terminal` theme |
| tmux | colour names only (`blue`, `brightblack`, `default`...). Status bar shows session, windows, `PREFIX`, date/time and hostname |
| bat, delta | `ansi` syntax theme (`BAT_THEME`, `delta.syntax-theme`) |
| fzf | `--color 16` |
| btop | `TTY` theme |
| ls / eza | `LS_COLORS` from `dircolors`' built-in 16-colour defaults |
| man pages | `LESS_TERMCAP_*` with ANSI codes |
| fish | `fish_frozen_theme.fish` uses colour names |
| lazygit, yazi | default themes already use ANSI names |

When adding a tool, pick its `ansi`/`base16`/`16color`/`TTY` theme.

## Fish

- `config.fish`: abbreviations (`e` nvim, `g` git, `cmc`/`cb`/`ct` CMake
  configure/build/test, `pr` open a PR from the last commit...), `d` (cd to
  repo root), greeting with OS/uptime/disk/network and `~/todo`.
- `conf.d/paths.fish`: PATH for `~/.local/bin`, `~/.cargo/bin`, `~/.ghcup/bin`,
  `~/.cabal/bin`, `~/go/bin`, the opam switch; `EDITOR=nvim`. Installers are
  told not to edit rc files; this replaces their snippets.
- `conf.d/tools.fish` (interactive shells only, each block skipped if the tool
  is missing):

| Key / command | Does |
|---|---|
| `Ctrl-T` | fzf: pick files (bat preview), inserted into the command line |
| `Alt-C` | fzf: cd into a directory (tree preview) |
| `Ctrl-R` | atuin: search full shell history (Up arrow stays fish's own) |
| `z foo` / `zi` | zoxide: jump to the most-used dir matching `foo` / pick with fzf |
| `ls` `ll` `la` `lt` | eza: plain / long with git status / + hidden / tree |
| `lg` `y` `b` | lazygit, yazi, bat |
| `.envrc` | direnv loads/unloads per-project env vars on `cd` |
| `$DOCKER_HOST` | points Docker-API tools at podman's socket |

`fish_variables` (universal vars) and generated completions are gitignored.

## Git

- `delta` as pager: syntax-highlighted diffs with line numbers; `n`/`N` jump
  between files. `lazygit` uses it too.
- `diff.algorithm=histogram`, `colorMoved` (moved lines shown differently).
- `merge.conflictStyle=zdiff3`: conflict markers include the base version.
- `rerere`: remembers conflict resolutions and replays them.
- `push.autoSetupRemote`, `fetch.prune`, `pull.rebase`.
- Credentials come from `gh` (`!gh auth git-credential`, found on PATH so it
  works on Linux and macOS).

## CLI tools

| Tool | For |
|---|---|
| `fzf` | fuzzy finder for anything piped into it |
| `fd` | fast, simple `find` |
| `rg` (ripgrep) | fast recursive code search |
| `bat` | `cat` with highlighting and git markers |
| `eza` | `ls` with git status and trees |
| `zoxide` | frecency-based `cd` |
| `atuin` | searchable shell history (SQLite) |
| `direnv` | per-directory environment |
| `delta`, `difftastic` | better diffs (`difft a b` is syntax-aware) |
| `lazygit`, `tig` | git TUI / history browser |
| `git-absorb` | fold staged fixes into the right earlier commits |
| `yazi` | terminal file manager with previews |
| `jq`, `yq` | query JSON / YAML |
| `sd` | simple find/replace (`sd old new file`) |
| `hexyl` | hex viewer |
| `glow` | render Markdown |
| `tokei` | lines of code per language |
| `hyperfine` | benchmark commands |
| `entr`, `watchexec` | re-run a command when files change |
| `just` | project command runner |
| `tldr` (tealdeer) | example-first man pages, offline |
| `btop`, `gdu`, `dust`, `duf`, `ncdu` | processes; disk usage; free space |
| `trash` (trash-cli) | delete to trash; `trash-restore` to undo |
| `fastfetch` (`ff`) | system info |
| `mosh` | SSH that survives roaming and sleep |

## Languages

| Language | Toolchain | Extras |
|---|---|---|
| C / C++ | gcc, clang, lld, ccache (dnf) | clangd, clang-tidy, cmake, meson, ninja, bear (`compile_commands.json` for Make), cppcheck |
| Debug / profile | gdb, lldb, valgrind, rr, perf, strace, ltrace | ASan/UBSan/LSan/TSan runtimes |
| Systems / kernel | nasm, kernel-devel, elfutils | bpftrace, bpftool, bcc-tools, qemu |
| Rust | rustup (stable) | rust-analyzer, clippy, rustfmt, cargo-nextest, cargo-expand, bacon |
| Python | uv (manages CPython) | ruff, basedpyright, ipython (`uv tool`) |
| OCaml | opam (`~/.local/bin`), switch `default` | dune, utop, merlin, ocaml-lsp-server, ocamlformat, odoc |
| Haskell | ghcup | ghc, cabal, stack, haskell-language-server |
| Go, Zig | dnf | |

Note: `toolchains.sh` pins `stdune<3.25` because ocaml-lsp-server 1.26.1's
vendored lev-fiber calls `Pid.of_int`, which stdune 3.25 removed. Drop the
pin once a newer ocaml-lsp-server builds without it.

## Containers (Podman)

Rootless Podman: containers run as your user, no root daemon. Same images and
CLI as Docker; `podman-docker` provides a `docker` command, and the API socket
(`podman.socket`, exported as `$DOCKER_HOST`) serves tools that speak Docker's
API (testcontainers, lazydocker, IDEs).

| | |
|---|---|
| `podman run/build/ps/...` | same as `docker ...` |
| `podman compose` | runs `compose.yaml` files (podman-compose) |
| `podman pod` | group containers sharing a network, like a Kubernetes pod |
| Quadlet | `.container` files in `~/.config/containers/systemd/` become systemd user services: start at boot (linger is on), restart on failure, log to the journal. See `containers/quadlet/whoami.container`. |
| `podman-auto-update.timer` | daily pull + restart for containers with `AutoUpdate=registry` |
| `distrobox`, `toolbox` | a mutable Ubuntu/Arch/Fedora container sharing your `$HOME`, for software packaged only elsewhere |

## Headless

`packages/headless.sh`:

- **Lid**: closed on AC or docked keeps running; closed on battery suspends.
  (`/etc/systemd/logind.conf.d/10-headless.conf`)
- **Idle suspend**: off on AC at the GDM login screen (so it stays up after a
  reboot). For your own session it's a per-user setting, run once:
  `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type nothing`.
  On battery GNOME still suspends when idle.
- **Tailscale**: `tailscaled` enabled, your user is operator (no sudo for
  `tailscale`). Reach the laptop as `ssh abu@kalhan` from the tailnet.
- **SSH**: keys only, no root login (`/etc/ssh/sshd_config.d/10-keys-only.conf`).
  Skipped automatically until `~/.ssh/authorized_keys` exists, so it can't
  lock you out. Add a key first with `ssh-copy-id`.

#!/usr/bin/env bash
# Per-user language toolchains, installed with each language's own version
# manager into $HOME. No sudo. Safe to re-run: each step skips what's there.
#
#   ./packages/toolchains.sh            everything
#   ./packages/toolchains.sh rust ocaml only the named ones
#
# Steps: rust, cargo-tools, ocaml, haskell, python, containers. Run ./fedora.sh first
# (it installs the C libraries these build against). Shell PATH setup lives
# in fish/conf.d/paths.fish, so nothing here edits your rc files.
set -euo pipefail

have() { command -v "$1" > /dev/null 2>&1; }
step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

export PATH="$HOME/.cargo/bin:$HOME/.ghcup/bin:$HOME/.local/bin:$PATH"

rust() {
    step "Rust (rustup)"
    if ! have rustup; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
            | sh -s -- -y --no-modify-path --profile default
    fi
    rustup toolchain install stable --component rust-analyzer,rust-src,clippy,rustfmt
    rustup default stable
}

cargo_tools() {
    step "CLI tools not packaged by Fedora (via cargo-binstall)"
    have cargo-binstall || cargo install --locked cargo-binstall
    # binstall grabs prebuilt release binaries when they exist, else builds.
    cargo binstall -y --locked \
        yazi-fm yazi-cli sd tealdeer watchexec-cli \
        bacon cargo-nextest cargo-expand cargo-edit
    tldr --update || true
}

ocaml() {
    step "OCaml (opam)"
    if ! have opam; then
        # Official static binary into ~/.local/bin (no sudo, newer than dnf's).
        local tmp
        tmp="$(mktemp -d)"
        (cd "$tmp" && sh <(curl -fsSL https://opam.ocaml.org/install.sh) --download-only)
        mkdir -p "$HOME/.local/bin"
        install -m 755 "$tmp"/opam-* "$HOME/.local/bin/opam"
        rm -rf "$tmp"
    fi
    [ -d "$HOME/.opam" ] || opam init -y --bare --no-setup
    opam switch list --short | grep -qx default \
        || opam switch create -y default ocaml-base-compiler
    # stdune<3.25: ocaml-lsp-server 1.26.1 vendors lev-fiber, which calls
    # Pid.of_int, removed in stdune 3.25. Drop the pin once a newer
    # ocaml-lsp-server builds without it.
    opam install -y --switch=default \
        dune utop ocaml-lsp-server ocamlformat odoc merlin 'stdune<3.25'
}

haskell() {
    step "Haskell (ghcup)"
    if ! have ghcup; then
        curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org \
            | BOOTSTRAP_HASKELL_NONINTERACTIVE=1 \
                BOOTSTRAP_HASKELL_ADJUST_BASHRC=0 \
                BOOTSTRAP_HASKELL_INSTALL_HLS=1 \
                sh
    fi
    ghcup install ghc recommended --set
    ghcup install cabal recommended --set
    ghcup install hls recommended --set
    ghcup install stack recommended --set
}

python() {
    step "Python (uv)"
    have uv || curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
    uv python install
    uv tool install --upgrade ruff
    uv tool install --upgrade basedpyright
    uv tool install --upgrade ipython
}

containers() {
    step "Podman (rootless, user services)"
    have podman || { echo "podman missing - run fedora.sh first" >&2; return 1; }
    # Docker-compatible API socket at $XDG_RUNTIME_DIR/podman/podman.sock, for
    # tools that talk to Docker's API (testcontainers, lazydocker, IDEs...).
    systemctl --user enable --now podman.socket
    # Daily pull of newer images for containers marked AutoUpdate=registry.
    systemctl --user enable --now podman-auto-update.timer
    # Lets user services (quadlets) start at boot without anyone logged in.
    loginctl show-user "$USER" -p Linger | grep -q yes || loginctl enable-linger "$USER"
}

ALL=(rust cargo_tools ocaml haskell python containers)
if [ $# -eq 0 ]; then set -- "${ALL[@]}"; fi
for s in "$@"; do "${s//-/_}"; done

step "done - open a new shell to pick up PATH changes"

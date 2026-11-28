#!/usr/bin/env bash
# System packages for a Fedora dev box. Needs sudo. Safe to re-run.
#
#   sudo ./packages/fedora.sh
#
# Language toolchains that have their own version managers (rustup, opam,
# ghcup, uv) are NOT installed here - see ./toolchains.sh, which runs as your
# user. This only pulls what those managers need to build things.
set -euo pipefail

PKGS=(
    # ── shell & terminal ────────────────────────────────────────────────
    fish tmux neovim
    fzf fd-find ripgrep bat eza zoxide atuin direnv
    git-delta difftastic lazygit tig git-absorb gh
    jq yq hexyl glow tokei hyperfine entr just
    btop gdu du-dust duf ncdu trash-cli fastfetch
    wl-clipboard

    # ── C / C++ / systems ───────────────────────────────────────────────
    gcc gcc-c++ clang clang-tools-extra lld llvm ccache
    make cmake meson ninja-build pkgconf autoconf automake libtool bear
    gdb lldb valgrind rr strace ltrace perf cppcheck
    libasan libubsan liblsan libtsan
    nasm elfutils-devel kernel-devel bpftrace bpftool bcc-tools
    qemu-system-x86

    # ── build deps for rustup / opam / ghcup ────────────────────────────
    gmp-devel ncurses-devel libffi-devel zlib-ng-compat-devel
    bubblewrap m4 patch unzip openssl-devel

    # ── containers (rootless podman; podman-docker adds a `docker` shim) ─
    podman podman-compose podman-docker buildah skopeo distrobox toolbox

    # ── extra languages straight from Fedora ───────────────────────────
    golang zig

    # ── remote / headless access ───────────────────────────────────────
    openssh-server mosh tailscale
)

dnf install -y "${PKGS[@]}"

systemctl enable --now sshd
# mosh uses UDP 60000-61000; open it in the active firewalld zone.
if systemctl is-active -q firewalld; then
    firewall-cmd --permanent --add-service=mosh >/dev/null 2>&1 \
        || firewall-cmd --permanent --add-port=60000-61000/udp
    firewall-cmd --reload
fi

# Silence podman-docker's "Emulate Docker CLI using podman" notice.
touch /etc/containers/nodocker

echo
echo "done. Next: ./packages/toolchains.sh (no sudo)."

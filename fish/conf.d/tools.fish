# Shell integration for the CLI tools in packages/fedora.sh. Each block is
# skipped if its tool isn't installed, so this works on a fresh machine too.
status is-interactive; or return

# ── Colours: terminal palette only ──────────────────────────────────────────
# Everything uses the 16 ANSI slots, so changing the terminal theme
# (ghostty/config) recolours every tool. Also works on the Linux console.
set -gx BAT_THEME ansi
set -gx LS_COLORS (dircolors -b | string match -rg "LS_COLORS='(.*)'")

# ── fzf: Ctrl-T files, Alt-C cd into dir (Ctrl-R is atuin, below) ───────────
if command -q fzf
    set -gx FZF_DEFAULT_COMMAND 'fd --type file --follow --hidden --exclude .git'
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND 'fd --type dir --follow --hidden --exclude .git'
    set -gx FZF_DEFAULT_OPTS '--height 40% --layout reverse --border --color 16'
    set -gx FZF_CTRL_T_OPTS "--preview 'bat --color always --style numbers --line-range :200 {}'"
    set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level 2 --color always {}'"
    fzf --fish | source
end

# ── zoxide: `z foo` jumps to the best match, `zi` picks with fzf ────────────
command -q zoxide; and zoxide init fish | source

# ── atuin: searchable shell history on Ctrl-R (Up arrow left as fish's) ─────
command -q atuin; and atuin init fish --disable-up-arrow | source

# ── direnv: per-project env from .envrc ─────────────────────────────────────
command -q direnv; and direnv hook fish | source

# ── podman: let Docker-API tools find podman's socket ───────────────────────
if command -q podman; and set -q XDG_RUNTIME_DIR; and test -S $XDG_RUNTIME_DIR/podman/podman.sock
    set -gx DOCKER_HOST unix://$XDG_RUNTIME_DIR/podman/podman.sock
end

# ── eza as ls ───────────────────────────────────────────────────────────────
if command -q eza
    alias ls 'eza --group-directories-first'
    alias ll 'eza -l --group-directories-first --git --time-style relative'
    alias la 'eza -la --group-directories-first --git --time-style relative'
    alias lt 'eza --tree --level 2 --group-directories-first'
end

# ── short names ─────────────────────────────────────────────────────────────
abbr -a lg lazygit
abbr -a y yazi
abbr -a b bat

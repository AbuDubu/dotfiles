# PATH for per-user toolchains (see packages/toolchains.sh). Replaces the
# snippets rustup/uv/opam/ghcup installers would otherwise append to rc files.
# fish_add_path skips directories that don't exist, so this is safe on a
# machine where some of them aren't installed.
fish_add_path -g ~/.local/bin ~/.cargo/bin ~/.ghcup/bin ~/.cabal/bin ~/go/bin

# OCaml: put the default opam switch's bin/man dirs on PATH.
if test -d ~/.opam; and command -q opam
    opam env --shell=fish --switch=default 2>/dev/null | source
end

set -gx EDITOR nvim
set -gx VISUAL nvim

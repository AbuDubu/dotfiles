# ~/.config/fish/config.fish

# --- Abbreviations -------------------------------------------------------
abbr -a e nvim
abbr -a m make
abbr -a g git
abbr -a gc 'git checkout'
abbr -a ga 'git add -p'
abbr -a vimdiff 'nvim -d'
# stash, pull --rebase, then restore your changes
abbr -a gah 'git stash; and git pull --rebase; and git stash pop'
# open a GitHub PR titled/described from the last commit (needs gh)
abbr -a pr 'gh pr create -t (git show -s --format=%s HEAD) -b (git show -s --format=%B HEAD | tail -n+3)'

# CMake: configure, build, test
abbr -a cmc 'cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON'
abbr -a cmr 'cmake -S . -B build-release -DCMAKE_BUILD_TYPE=Release'
abbr -a cb 'cmake --build build -j'
abbr -a cbr 'cmake --build build-release -j'
abbr -a ct 'ctest --test-dir build --output-on-failure'

# --- Functions -----------------------------------------------------------
# d: jump up to the top folder of the current git repo
function d
    while test $PWD != /
        if test -d .git
            break
        end
        cd ..
    end
end

# --- Colored man pages ---------------------------------------------------
set -gx LESS_TERMCAP_mb \e'[01;31m' # begin blinking
set -gx LESS_TERMCAP_md \e'[01;34m' # begin bold (blue)
set -gx LESS_TERMCAP_me \e'[0m' # end mode
set -gx LESS_TERMCAP_se \e'[0m' # end standout-mode
set -gx LESS_TERMCAP_so \e'[30;43m' # begin standout-mode - info box (black on yellow)
set -gx LESS_TERMCAP_ue \e'[0m' # end underline
set -gx LESS_TERMCAP_us \e'[04;36m' # begin underline (cyan)

# fzf, zoxide, atuin, eza etc. are set up in conf.d/tools.fish; PATH in
# conf.d/paths.fish.

# --- Greeting ------------------------------------------------------------
function fish_greeting
    echo
    echo -e (uname -ro | awk '{print " \\\\e[1mOS: \\\\e[0;32m"$0"\\\\e[0m"}')
    echo -e (uptime | sed 's/^.*up  *\([^,]*\),.*/\1/' | awk '{print " \\\\e[1mUptime: \\\\e[0;32m"$0"\\\\e[0m"}')
    echo -e (uname -n | awk '{print " \\\\e[1mHostname: \\\\e[0;32m"$0"\\\\e[0m"}')
    echo -e " \\e[1mDisk usage:\\e[0m"
    echo
    # red at 85%+, yellow at 75-84%
    echo -ne (\
		df -l -h | grep -E 'dev/(xvda|sd|mapper|nvme|disk|dm)' | \
		awk '{printf "\\\\t%s\\\\t%4s / %4s  %s\\\\n\n", $6, $3, $2, $5}' | \
		sed -e 's/^\(.*\([8][5-9]\|[9][0-9]\)%.*\)$/\\\\e[0;31m\1\\\\e[0m/' -e 's/^\(.*\([7][5-9]\|[8][0-4]\)%.*\)$/\\\\e[0;33m\1\\\\e[0m/' | \
		paste -sd ''\
	)
    echo

    if command -q ip
        echo -e " \\e[1mNetwork:\\e[0m"
        echo
        echo -ne (\
			ip addr show up scope global | \
				grep -E ': <|inet' | \
				sed \
					-e 's/^[[:digit:]]\+: //' \
					-e 's/: <.*//' \
					-e 's/.*inet[[:digit:]]* //' \
					-e 's/\/.*//'| \
				awk 'BEGIN {i=""} /\.|:/ {print i" "$0"\\\n"; next} // {i = $0}' | \
				sort | \
				column -t -R1 | \
				# public addresses are underlined for visibility \
				sed 's/ \([^ ]\+\)$/ \\\e[4m\1/' | \
				# private addresses are not \
				sed 's/m\(\(10\.\|172\.\(1[6-9]\|2[0-9]\|3[01]\)\|192\.168\.\).*\)/m\\\e[24m\1/' | \
				# unknown interfaces are cyan \
				sed 's/^\( *[^ ]\+\)/\\\e[36m\1/' | \
				# ethernet interfaces are normal \
				sed 's/\(\(en\|em\|eth\)[^ ]* .*\)/\\\e[39m\1/' | \
				# wireless interfaces are purple \
				sed 's/\(wl[^ ]* .*\)/\\\e[35m\1/' | \
				# wwan interfaces are yellow \
				sed 's/\(ww[^ ]* .*\).*/\\\e[33m\1/' | \
				sed 's/$/\\\e[0m/' | \
				sed 's/^/\t/' \
			)
        echo
    end

    # TODOs: put one per line in ~/todo and they show up here
    if test -s ~/todo
        echo -e " \e[1mTODOs\e[0m"
        echo
        set_color magenta
        sed 's/^/  /' ~/todo
        echo
    end

    set_color normal
end

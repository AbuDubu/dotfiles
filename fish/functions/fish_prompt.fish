# Git prompt settings (the prompt below relies on these)
set -g __fish_git_prompt_showuntrackedfiles yes
set -g __fish_git_prompt_showdirtystate yes
set -g __fish_git_prompt_showstashstate ''
set -g __fish_git_prompt_showupstream none

function fish_prompt
	set_color brblack
	echo -n "["(date "+%H:%M")"] "
	set_color blue
	echo -n (command -q hostname; and hostname; or hostnamectl hostname)
	if [ $PWD != $HOME ]
		set_color brblack
		echo -n ':'
		set_color yellow
		echo -n (basename $PWD)
	end
	set_color green
	printf '%s ' (__fish_git_prompt)
	set_color red
	echo -n '| '
	set_color normal
end


if status is-interactive
    # Commands to run in interactive sessions can go here
end

set PATH ~/.cargo/bin/ $PATH
set PATH /opt/linphone/bin $PATH
set PATH ~/.scripts/bash $PATH
set PATH ~/.scripts/python/ $PATH
set PATH ~/.scripts $PATH

#set -g fish_key_bindings fish_vi_key_bindings

export EDITOR=nvim
export VISUAL=nvim



alias packets-cache='sudo pacman -Sc'
alias packets-orphans='sudo pacman -Rns (pacman -Qtdq)'

# Сохранить только ОФИЦИАЛЬНЫЕ пакеты
alias packets-official-save='pacman -Qqen > official_pkgs.txt'
alias packets-official-recover='sudo pacman -S --needed - < official_pkgs.txt'

# Сохранить только AUR пакеты
alias packets-aur-save='pacman -Qqem > aur_pkgs.txt'
alias packets-aur-recover='paru -S --needed - < aur_pkgs.txt'

alias add_user_to_wireshark='sudo usermod -aG wireshark $USER'
alias add_user_to_docker='sudo usermod -aG docker $USER'


function yy
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	yazi $argv --cwd-file="$tmp"
	if set cwd (cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
		cd -- "$cwd"
	end
	rm -f -- "$tmp"
end

function cf
    cd ~ && cd (fd -t d | fzf)
end


if not contains "$HOME/.local/bin" $PATH
    set -gx PATH "$HOME/.local/bin" $PATH
end

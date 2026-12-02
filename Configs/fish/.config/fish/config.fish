###################
### Environment ###
###################
# Runs for every fish (interactive, scripts, scp...). Keep it side-effect free.
set -gx GOPATH $HOME/go
set -gx CARGO_HOME $HOME/.cargo
set -gx SHELL_CONFIG_DIR $HOME/.config
set -gx STARSHIP_CONFIG $HOME/.config/starship/starship.toml

# fish_add_path skips missing dirs and never adds duplicates.
fish_add_path -g $HOME/.local/bin $CARGO_HOME/bin $GOPATH/bin \
    $HOME/Applications/depot_tools /opt/node/bin

# Man pages through bat (fall back to the default pager if bat is missing)
if command -q bat
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

test -f $HOME/.fish_profile; and source $HOME/.fish_profile

# Everything below is only for interactive shells.
status is-interactive; or return

##############
### Prompt ###
##############
set -g fish_greeting
set -g fish_key_bindings fish_vi_key_bindings

# Always block cursor (no vi mode indicator)
function fish_mode_prompt
end

command -q starship; and starship init fish | source

#################
### Greeting  ###
#################
# Image logo only where the kitty graphics protocol works; text logo elsewhere
# (TTY, ssh, alacritty, ...). The image size is set in cells in fastfetch's
# config, so it looks the same on every monitor and scale.
function __greeting
    command -q fastfetch; or return
    if set -q SSH_TTY; or not contains -- "$TERM" xterm-kitty xterm-ghostty wezterm
        fastfetch --logo-type builtin --logo CachyOS_small
    else
        fastfetch
    end
end
__greeting

####################
### Key Bindings ###
####################
# !! and !$ support
function __history_previous_command
    switch (commandline -t)
        case "!"
            commandline -t $history[1]
            commandline -f repaint
        case "*"
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case "!"
            commandline -t ""
            commandline -f history-token-search-backward
        case "*"
            commandline -i '$'
    end
end

bind -M insert ! __history_previous_command
bind -M insert '$' __history_previous_command_arguments

# Ctrl+T: new kitty tab in the current directory (needs allow_remote_control in kitty.conf)
function __kitty_new_tab
    commandline -f repaint
    kitty @ launch --type=tab --cwd=current >/dev/null 2>&1
end

bind -M insert \ct __kitty_new_tab
bind \ct __kitty_new_tab

#################
### Functions ###
#################
function history
    builtin history --show-time='%F %T ' $argv
end

function backup --argument filename
    cp $filename $filename.bak
end

# copy DIR1 DIR2 copies the directory itself, not just its contents
function copy
    if test (count $argv) -eq 2; and test -d "$argv[1]"
        command cp -r (string trim -r -c / -- $argv[1]) $argv[2]
    else
        command cp $argv
    end
end

function mkcd
    mkdir -p $argv[1]; and cd $argv[1]
end

function extract
    set file $argv[1]
    if not test -f "$file"
        echo "'$file' is not a valid file"
        return 1
    end
    switch $file
        case '*.tar.bz2' '*.tbz2'
            tar xjf $file
        case '*.tar.gz' '*.tgz'
            tar xzf $file
        case '*.tar.xz' '*.tar.zst' '*.tar'
            tar xf $file
        case '*.bz2'
            bunzip2 $file
        case '*.gz'
            gunzip $file
        case '*.rar'
            unrar x $file
        case '*.zip'
            unzip $file
        case '*.Z'
            uncompress $file
        case '*.7z'
            7z x $file
        case '*'
            echo "'$file' cannot be extracted via extract"
            return 1
    end
end

###############
### Aliases ###
###############
# ls -> eza
alias ls='eza -al --color=always --group-directories-first --icons=auto'
alias la='eza -a --color=always --group-directories-first --icons=auto'
alias ll='eza -l --color=always --group-directories-first --icons=auto'
alias lt='eza -aT --color=always --group-directories-first --icons=auto'
alias l.='eza -a | grep -e "^\."'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# System
alias grubup='sudo grub-mkconfig -o /boot/grub/grub.cfg'
alias fixpacman='sudo rm /var/lib/pacman/db.lck'
alias mirror='sudo cachyos-rate-mirrors'
alias jctl='journalctl -p 3 -xb'
alias psmem='ps auxf | sort -nr -k 4'
alias psmem10='ps auxf | sort -nr -k 4 | head -10'
alias shutdown='systemctl poweroff'
alias wifi='nmtui'
alias du='dust'
alias wget='wget -c'
alias tarnow='tar -acf'
alias untar='tar -xvf'

# Packages (paru)
alias install='paru -S'
alias update='paru -Syu'
alias search='paru -Ss'
alias lsearch='paru -Qs'
alias remove='paru -Rns'
alias cleanup='sudo pacman -Rns (pacman -Qtdq)'
alias gitpkg='pacman -Q | grep -ic "\-git"'
alias apt='man pacman'
alias apt-get='man pacman'

# Shortcuts
alias please='sudo'
alias ff='fastfetch'
alias q='exit'
alias h='history'
alias c='clear'

# Git
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gcl='git clone'
alias gl='git log --oneline'
alias gd='git diff'
alias gpush='git push'
alias gpull='git pull'

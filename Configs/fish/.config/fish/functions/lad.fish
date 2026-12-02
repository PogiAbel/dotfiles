function lad --description 'Quick one-shot Claude question (Haiku) with my setup as context'
    # History log: every question + answer, newest at the bottom
    set -l log ~/.local/share/lad/history.md
    switch "$argv[1]"
        case --history -H
            # lad --history        -> whole log in bat (newest at the bottom: press G)
            # lad --history <word> -> only entries containing <word>
            test -f $log; or begin; echo "no history yet"; return; end
            if set -q argv[2]
                awk -v RS='\n---\n' -v q="$argv[2..]" 'tolower($0) ~ tolower(q) { print $0 "\n---" }' $log | bat -l md -p
            else
                bat -l md --pager 'less -R +G' $log
            end
            return
    end

    # Setup guide loaded as context: ~/.config/fish/lad/setup.md
    set -l guide (path dirname (status filename))/../lad/setup.md

    # Read / search: anywhere, plus read-only shell commands
    set -l read_tools Read Grep Glob \
        'Bash(ls:*)' 'Bash(cat:*)' 'Bash(head:*)' 'Bash(tail:*)' 'Bash(wc:*)' \
        'Bash(file:*)' 'Bash(stat:*)' 'Bash(which:*)' 'Bash(readlink:*)' 'Bash(tree:*)' \
        'Bash(pgrep:*)' 'Bash(ps:*)' 'Bash(uname:*)' 'Bash(lsblk:*)' 'Bash(free:*)' \
        'Bash(pacman -Q:*)' 'Bash(pacman -Si:*)' 'Bash(pacman -Ss:*)' 'Bash(paru -Ss:*)' \
        'Bash(systemctl status:*)' 'Bash(systemctl --user status:*)' 'Bash(journalctl:*)' \
        'Bash(niri validate:*)' 'Bash(niri msg outputs)' 'Bash(niri msg windows)' \
        'Bash(niri msg workspaces)' 'Bash(niri msg focused-window)' \
        'Bash(noctalia msg --help)' 'Bash(noctalia config validate:*)' 'Bash(noctalia msg config-get:*)' \
        'Bash(man:*)' 'Bash(git status:*)' 'Bash(git diff:*)' 'Bash(git log:*)'

    # Write: config files only (Edit rules cover all file-editing tools)
    set -l write_tools 'Edit(~/.config/**)'

    # Never read secrets
    set -l deny 'Read(~/.ssh/**)' 'Read(~/.gnupg/**)' 'Read(~/.local/share/keyrings/**)'

    mkdir -p (path dirname $log)
    printf '## %s  (%s)\n**Q:** %s\n\n' (date '+%F %T') $PWD "$argv" >>$log

    claude -p "$argv" --model haiku \
        --append-system-prompt-file $guide \
        --add-dir ~/.config \
        --allowedTools $read_tools $write_tools \
        --disallowedTools $deny | tee -a $log

    printf '\n---\n' >>$log
end

function wifi-show --wraps='nmcli device wifi list' --description 'alias wifi-show nmcli device wifi list'
    nmcli device wifi list $argv
end

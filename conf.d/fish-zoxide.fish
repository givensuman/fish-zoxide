function _fish_zoxide_uninstall --on-event fish-zoxide_uninstall
    # Restart the shell afterwards to get fish's own cd function back
    functions --erase rcd cd cdi __zoxide_cd_internal
end

# Only change the behavior of interactive shells
status is-interactive; or return
test "$TERM" = dumb; and return

if not command -q zoxide
    echo "fish-zoxide: zoxide is not installed" >&2
    return
end

# The builtin changes the shell's directory; an external `cd` program cannot
function rcd --description "cd without zoxide"
    builtin cd $argv
end

# zoxide v0.9.8 copies fish's cd function from
# $__fish_data_dir/functions/cd.fish, but newer fish builds may only embed
# that file in the binary.
if not functions --query __zoxide_cd_internal
    and status list-files functions/cd.fish &>/dev/null
    status get-file functions/cd.fish |
        string replace --regex -- '^function cd\s' 'function __zoxide_cd_internal ' |
        source
end

# Initialize zoxide with generated shell integration
zoxide init --cmd cd fish | source

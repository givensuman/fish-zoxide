set -g root (path resolve (status dirname)/..)
set -g tmp (mktemp -d)
set -gx TERM xterm
mkdir -p $tmp/bin $tmp/home $tmp/work

set -gx PATH $tmp/bin $PATH

# Run a script in a fresh interactive shell that has loaded the plugin
function run
    env HOME=$tmp/home root=$root tmp=$tmp fish --no-config --interactive -c "
        set -p fish_function_path \$root/functions
        cd \$tmp/work
        source \$root/conf.d/fish-zoxide.fish
        $argv" 2>&1
end

printf '#!/bin/sh\necho "function cd; echo zoxide; end"\n' >$tmp/bin/zoxide
chmod +x $tmp/bin/zoxide


@test "an update event leaves the plugin loaded" "$(run 'emit fish-zoxide_update; functions -q rcd; and echo yes')" = yes
@test "cd is provided by zoxide" "$(run 'cd')" = zoxide
@test "rcd changes the shell's directory" "$(run 'mkdir -p dest; rcd dest; path basename $PWD')" = dest

@test "uninstall removes what the plugin defined" "$(run 'emit fish-zoxide_uninstall; for f in rcd cd cdi; functions -q $f; and echo $f; end' | string join ' ')" = ""

@test "non-interactive shells keep the real rcd" "$(env HOME=$tmp/home fish --no-config -c "source $root/conf.d/fish-zoxide.fish; functions rcd | string match -q '*_fish_zoxide_*'; or echo untouched")" = untouched

command rm -rf -- $tmp

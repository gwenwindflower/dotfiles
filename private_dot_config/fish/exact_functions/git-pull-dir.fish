function git-pull-dir -d "Fast-forward main in each immediate child repository"
    argparse --max-args=0 h/help -- $argv
    or return
    if set -q _flag_help
        echo "Pull main from its configured remote (default origin) in each immediate child repository."
        echo "Skip other branches and detached checkouts. Only fast-forward, without autostashing."
        logirl help_usage git-pull-dir
        return 0
    end

    set -l failed 0
    for dir in */ .*/
        test -e "$dir.git"; or continue
        set -l name (path basename -- "$dir")
        set -l branch (command git -C "$dir" branch --show-current 2>&1)
        if test $status -ne 0
            logirl error -- "$name — $branch"
            set failed 1
            continue
        end
        if test "$branch" != main
            test -n "$branch"; or set branch "detached HEAD"
            logirl warning -- "$name — skipped ($branch)"
            continue
        end

        set -l remote (command git -C "$dir" config --get branch.main.remote)
        or set remote origin
        set -l before (command git -C "$dir" rev-parse --verify --quiet HEAD)
        set -l output (LC_ALL=C command git -C "$dir" pull --quiet --ff-only --no-autostash --no-recurse-submodules -- "$remote" main 2>&1)
        if test $status -ne 0
            set -l reason (string match -rv '^(hint:|Aborting$|Please commit|Please move|$)' -- $output |
                string trim | string join ' ' | string replace -r ' fatal: Could not read from remote repository\..*' '' |
                string shorten -m 160)
            set -q reason[1]; or set reason "git pull $remote main failed"
            logirl error -- "$name — $reason"
            set failed 1
        else if test "$before" = (command git -C "$dir" rev-parse HEAD)
            logirl info -- "$name — up to date"
        else
            logirl success -- "$name — updated main"
        end
    end
    return $failed
end

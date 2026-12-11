function git-delete-branches -d "Preview and delete local branches matching a ripgrep pattern"
    argparse h/help x/execute f/force -- $argv
    or return

    if set -q _flag_help
        echo "Preview matching local branches and confirm before deleting."
        printf "\nUsage: git delete-branches [OPTIONS] [--] PATTERN\n\n"
        printf '  %-16s %s\n' '-x, --execute' 'Delete the listed branches without prompting' \
            '-f, --force' 'Allow deletion of unmerged branches (git branch -D)' \
            '-h, --help' 'Show usage'
        printf "\n  git delete-branches -f '^(autopilot/|backup/stack-b)'\n"
        return 0
    end
    if test (count $argv) -ne 1; or test -z "$argv[1]"
        echo "Expected one nonempty ripgrep pattern. See git delete-branches -h." >&2
        return 2
    end

    set -l branches (command git for-each-ref --sort=refname --format='%(refname:lstrip=2)' refs/heads/)
    or return
    set -l matches (string join \n -- $branches | command rg --no-config --color=never -- "$argv[1]")
    switch $status
        case 1
            echo "No matching local branches."
            return 0
        case 0
        case '*'
            return $status
    end

    set -l delete_flag -d
    set -q _flag_force; and set delete_flag -D
    isatty stdout; and set_color --bold cyan
    printf 'Matching local branches: %d (git branch %s)\n' (count $matches) $delete_flag
    isatty stdout; and set_color normal
    printf '  • %s\n' $matches

    if not set -q _flag_execute
        if not isatty stdin; or not isatty stdout
            echo "Preview only. Use --execute to delete."
            return 0
        end
        read -l -P "Delete the listed branches? [y/N] " answer
        or return 0
        contains -- (string lower -- "$answer") y yes
        or return 0
    end

    command git branch $delete_flag -- $matches
end

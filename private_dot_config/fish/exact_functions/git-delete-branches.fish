function git-delete-branches -d "Preview and delete local branches matching a ripgrep pattern"
    argparse h/help c/common x/execute f/force -- $argv
    or return

    set -l common_prefixes autopilot/ backup/ checkpoint/ claude/ codex/ copilot/ safety/
    if set -q _flag_help
        echo "Preview local branches matching any supplied ripgrep pattern and confirm before deleting."
        printf "\nUsage: git delete-branches [OPTIONS] [--] [PATTERN ...]\n\n"
        printf '  %-16s %s\n' '-c, --common' "Include branches beginning with "(string join ', ' $common_prefixes) \
            '-x, --execute' 'Delete the listed branches without prompting' \
            '-f, --force' 'Allow deletion of unmerged branches (git branch -D)' \
            '-h, --help' 'Show usage'
        printf "\n  git delete-branches --common '^scratch/' '^experiment/'\n"
        return 0
    end
    if not set -q _flag_common; and not set -q argv[1]
        echo "A pattern must be supplied unless --common is used. See git delete-branches -h." >&2
        return 2
    end
    set -l patterns
    if set -q _flag_common
        set -a patterns -e '^('(string join '|' $common_prefixes)')'
    end
    for pattern in $argv
        if test -z "$pattern"
            echo "Ripgrep patterns must be nonempty." >&2
            return 2
        end
        set -a patterns -e "$pattern"
    end

    set -l branches (command git for-each-ref --sort=refname --format='%(refname:lstrip=2)' refs/heads/)
    or return
    set -l matches (string join \n -- $branches | command rg --no-config --color=never $patterns)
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

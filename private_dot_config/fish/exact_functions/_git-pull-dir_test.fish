function _git-pull-dir_test
    set -l root (mktemp -d)
    or return 1
    set -l start "$PWD"
    git init -q -b main "$root/projects"
    or return 1
    git init -q --bare -b main "$root/upstream"
    or return 1
    cd "$root/projects"
    or return 1
    git init -q -b feature feature
    or return 1
    git init -q -b main missing
    or return 1

    set -l parent
    for content in first second
        printf '%s\n' 'commit refs/heads/main' 'committer Test <test@example.org> 1234567890 +0000' \
            'data 1' x $parent 'M 100644 inline sample' "data "(string length $content) $content '' |
            git -C ../upstream fast-import --quiet
        or return 1
        if test $content = first
            set parent "from refs/heads/main^0"
            for repo in dirty 'clean repo' topic nested/child .hidden
                git clone -q ../upstream "$repo"
                or return 1
            end
            git -C topic switch -q --detach
            or return 1
            echo local >dirty/sample
        end
    end

    set -l output (git-pull-dir 2>&1)
    set -l result $status
    set -l failures 0
    test $result -eq 1; or set failures 1
    test (count $output) -eq 6; or set failures 1
    string match -rq 'feature.*skipped.*feature' -- $output; or set failures 1
    string match -rq 'missing.*origin.*does not appear.*repository' -- $output; or set failures 1
    string match -rq 'Please make sure' -- $output; and set failures 1
    string match -rq 'dirty.*overwritten.*sample' -- $output; or set failures 1
    string match -rq 'topic.*detached' -- $output; or set failures 1
    test (cat dirty/sample) = local; or set failures 1
    test (cat 'clean repo/sample') = second; or set failures 1
    test (cat .hidden/sample) = second; or set failures 1
    test (cat topic/sample) = first; or set failures 1
    test (cat nested/child/sample) = first; or set failures 1
    cd "$start"
    or return 1
    if test $failures -ne 0
        printf '%s\n' $output "Failed in $root" >&2
        return 1
    end
    command rm -r "$root"
end

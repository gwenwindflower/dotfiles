function release-watch -d "Read unseen release notes for tracked tools"
    if not type -q bun
        logirl error "bun not found in PATH"
        return 127
    end
    if not type -q chezmoi
        logirl error "chezmoi not found in PATH"
        return 127
    end
    set -l source_dir (chezmoi source-path)
    or return
    set -l script "$source_dir/.utils/release-watch.ts"
    if not test -f "$script"
        logirl error "Release Watch source not found: $script"
        return 1
    end
    command bun "$script" $argv
end

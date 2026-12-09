function rexaf -d "Find Rex client actions and copy their names"
    argparse h/help -- $argv
    or return

    if set -q _flag_help
        echo "Find actions on a local Rex app."
        logirl help_usage "rexaf [query]"
        printf '%s\n' 'Enter copies the name, Ctrl+Y copies a Lua binding, and Ctrl+O prints the name.'
        return 0
    end

    set -l rex_cli rex
    if not type -q rex
        set rex_cli "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
        if not test -x "$rex_cli"
            logirl error "rexaf needs the Rex CLI"
            return 127
        end
    end
    for dependency in jq fzf
        if not type -q $dependency
            logirl error "rexaf needs $dependency"
            return 127
        end
    end

    set -l clients ($rex_cli client ls --json | string collect)
    test $pipestatus[1] -eq 0; or return 1
    set -l local_clients (printf '%s\n' "$clients" | jq -r '
        .clients[]
        | select(.info.kind == "app" and .principal.transport == "unix" and .connection_state != "lost")
        | [.client_id, (.info.label // .info.name // .client_id), (.info.platform // "")]
        | @tsv
    ')
    or return

    if not set -q local_clients[1]
        logirl error "No local Rex app connected. Open Rex and try again."
        return 1
    end

    set -l client_id
    if set -q local_clients[2]
        set client_id (printf '%s\n' $local_clients | _fzf_wrapper \
            --prompt='Rex client> ' --no-multi --preview='' --delimiter=\t --with-nth=2.. --accept-nth=1 \
            --bind='enter:accept,ctrl-y:ignore')
        or return
    else
        set client_id (string split -m 1 \t -- "$local_clients[1]")[1]
    end

    set -l actions ($rex_cli -C "$client_id" actions --json | string collect)
    test $pipestatus[1] -eq 0; or return 1
    set -l rows (printf '%s\n' "$actions" | jq -r '
        .actions[]
        | (.args.required // []) as $required
        | ((.args.properties // {}) | keys | map(
            . as $key | if $required | index($key) then $key else $key + "?" end
        ) | join(", ")) as $args
        | ([.name, (.title // ""), (.category // ""), $args] | @tsv) + "\t" + (. | tojson)
    ')
    or return
    if not set -q rows[1]
        logirl error "The local Rex app did not report any actions"
        return 1
    end

    set -l selection (printf '%s\n' $rows | _fzf_wrapper \
        --prompt='Rex action> ' --query=(string join ' ' -- $argv | string collect --allow-empty) \
        --header='Enter copy name · Ctrl+Y copy Lua binding · Ctrl+O print name' \
        --no-multi --delimiter=\t --with-nth=1..4 --accept-nth=1 \
        --preview='printf "%s\n" {5} | jq -C .' --preview-window='right:50%:wrap' \
        --bind='enter:print(copy)+accept,ctrl-y:print(bind)+accept,ctrl-o:print(print)+accept')
    or return

    set -l action "$selection[2]"
    switch "$selection[1]"
        case copy
            printf '%s' "$action" | fish_clipboard_copy
        case bind
            set -l binding (jq -nr --arg action "$action" '"rex.bind(\"KEY\", \($action | @json))"')
            or return
            printf '%s' "$binding" | fish_clipboard_copy
        case print
            printf '%s\n' "$action"
    end
end

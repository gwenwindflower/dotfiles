# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_mq_global_optspecs
    string join \n q/quiet A/aggregate I/input-format= csv-delimiter= no-header no-frontmatter L/directory= M/module-names= m/import-module-names= allow-http-import= allowed-domain= refresh-modules clear-cache no-lockfile frozen lockfile= N/allow-net= R/allow-read= W/allow-write= allow-run= E/allow-env= a/allow-all sandbox= f/from-file arg= argjson= rawfile= slurpfile= stream section= eval-all F/output-format= shell-prefix= U/update diff= i/in-place backup= unbuffered list-style= link-title-style= link-url-style= no-table-padding S/separator= o/output= atomic-output= no-clobber append C/color= B/before-context= after-context= context= e/exit-status count skip= limit= no-position c/compact indent= tab T/format= P/parallel-threshold= args= timeout= max-decompressed-size= stack-trace error-format= h/help V/version
end

function __fish_mq_needs_command
    # Figure out if the current invocation already has a command.
    set -l cmd (commandline -opc)
    set -e cmd[1]
    argparse -s (__fish_mq_global_optspecs) -- $cmd 2>/dev/null
    or return
    if set -q argv[1]
        # Also print the command, so this can be used to figure out what it is.
        echo $argv[1]
        return 1
    end
    return 0
end

function __fish_mq_using_subcommand
    set -l cmd (__fish_mq_needs_command)
    test -z "$cmd"
    and return 1
    contains -- $cmd[1] $argv
end

complete -c mq -n "__fish_mq_needs_command" -s I -l input-format -d 'Set input format' -r -f -a "markdown\t''
mdx\t''
html\t''
text\t''
null\t''
raw\t''
bytes\t''
cbor\t''
csv\t''
gron\t''
json\t''
jsonl\t''
psv\t''
toml\t''
toon\t''
tsv\t''
xml\t''
yaml\t''"
complete -c mq -n "__fish_mq_needs_command" -l csv-delimiter -d 'Custom delimiter for `-I csv` input (a single ASCII character). Has no effect on `-I tsv`/`-I psv`, which use a fixed tab/pipe delimiter by design; pass `-I csv` with this flag instead if you need a different delimiter (e.g. `;`)' -r
complete -c mq -n "__fish_mq_needs_command" -s L -l directory -d 'Search modules from the directory' -r -F
complete -c mq -n "__fish_mq_needs_command" -s M -l module-names -d 'Load additional modules by name' -r
complete -c mq -n "__fish_mq_needs_command" -s m -l import-module-names -d 'Import modules by name, making them available as `name::fn()` in queries' -r
complete -c mq -n "__fish_mq_needs_command" -l allow-http-import -d 'Allow `import`/`include` to fetch modules over HTTP(S). Disabled by default. `--allow-http-import=DOMAIN` (repeat the flag, or comma-separate) also allows those domains beyond the default. Use `github.com/{user}/{repo}` for one repository (expanded automatically), or a plain domain like `example.com` for any path under that host. The `=` is required so a bare domain isn\'t taken as a query/file positional' -r
complete -c mq -n "__fish_mq_needs_command" -l allowed-domain -d 'Same as `--allow-http-import=DOMAIN`, except it does not enable HTTP imports by itself' -r
complete -c mq -n "__fish_mq_needs_command" -l lockfile -d 'Path to the mq.lock file used for HTTP import integrity checks. Defaults to ./mq.lock (relative to the current directory)' -r -F
complete -c mq -n "__fish_mq_needs_command" -s N -l allow-net -d 'Allow the `http` function to make outbound HTTPS requests. Disabled by default; requests are HTTPS-only and blocked from reaching loopback/private/link-local addresses regardless of this flag. Pass with no value to allow any domain, or `--allow-net=DOMAIN` (repeat the flag, or comma-separate, to add more) to restrict requests to just those domains (and any path under them). The `=` is required so a bare domain after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_needs_command" -s R -l allow-read -d 'Allow the `read_file`/`read_file_bytes`/`open_file`/`collection`/`walk_files`/`file_exists`/`file_info`/`embed_images` functions to read from the filesystem. Disabled by default. Pass with no value to allow reading anywhere, or `--allow-read=PATH` (files or directories; repeat the flag, or comma-separate, to add more) to restrict reads to just those paths and their descendants. The `=` is required so a bare path after the flag isn\'t swallowed as a query/file positional instead' -r -F
complete -c mq -n "__fish_mq_needs_command" -s W -l allow-write -d 'Allow the `write_file`/`mkdir`/`extract_images` functions to write to the filesystem. Under `--sandbox`, this also gates `-o`/`--output` (and `--append`, `--no-clobber`, `--atomic-output`), which are rejected unless the target is allowed. Without `--sandbox`, `-o` is not restricted. Disabled by default. Pass with no value to allow writing anywhere, or `--allow-write=PATH` (files or directories; repeat the flag, or comma-separate, to add more) to restrict writes to just those paths and their descendants. The `=` is required so a bare path after the flag isn\'t swallowed as a query/file positional instead' -r -F
complete -c mq -n "__fish_mq_needs_command" -l allow-run -d 'Allow the `system` function to execute external commands. Disabled by default. Commands run directly (never through a shell), so shell metacharacters in arguments are never interpreted. Pass with no value to allow any command, or `--allow-run=COMMAND` (repeat the flag, or comma-separate, to add more) to restrict execution to just those commands. The `=` is required so a bare command after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_needs_command" -s E -l allow-env -d 'Allow `$VAR`/`${$VAR}` interpolation and debugger logpoints to read environment variables. Disabled by default. Pass with no value to allow reading any variable, or `--allow-env=NAME` (repeat the flag, or comma-separate, to add more) to restrict access to just those names. The `=` is required so a bare name after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_needs_command" -l sandbox -d 'Named preset of sandboxed capabilities. Cannot be combined with --allow-* flags, except --allow-write, which adds write access (including `-o`/`--output`) on top of the preset. Under a preset, `-o`/`--output` is denied unless write access is granted' -r -f -a "strict\t'Deny everything (same as no flags)'
read-only\t'Unrestricted filesystem reads only'
networked\t'Unrestricted network access (`http()` and HTTP imports) only'
unsafe\t'Everything, equivalent to `--allow-all`'"
complete -c mq -n "__fish_mq_needs_command" -l arg -d 'Sets a named string argument. NAME is accessible directly in queries, and also via ARGS."named" when --arg or --args is given' -r
complete -c mq -n "__fish_mq_needs_command" -l argjson -d 'Sets a named JSON argument. NAME is accessible directly in queries' -r
complete -c mq -n "__fish_mq_needs_command" -l rawfile -d 'Sets file contents that can be referenced at runtime' -r
complete -c mq -n "__fish_mq_needs_command" -l slurpfile -d 'Sets a named argument from a JSON file. NAME is bound to an array of every JSON value found in FILE (jq --slurpfile compatible), so a file containing a single JSON value becomes a one-element array' -r
complete -c mq -n "__fish_mq_needs_command" -l section -d 'Runs the query only on the sections whose heading contains TITLE, subsections included, like `section::section(self, TITLE, true)`. Prefix `#`s (e.g. "## Install") to match one level. With -U it must match exactly one section, and the rest of the document is written unchanged' -r
complete -c mq -n "__fish_mq_needs_command" -s F -l output-format -d 'Set output format. When omitted, inferred from the `-o`/`--output` file extension if given (e.g. `.json` -> json, `.csv` -> csv), else defaults to markdown' -r -f -a "markdown\t''
html\t''
text\t''
json\t''
table\t''
grep\t''
gron\t''
raw\t''
csv\t''
tsv\t''
jsonl\t''
toml\t''
toon\t''
xml\t''
yaml\t''
shell\t''
none\t''"
complete -c mq -n "__fish_mq_needs_command" -l shell-prefix -d 'Prefix for variable names in `-F shell` output (must be non-empty) [default: MQ_]' -r
complete -c mq -n "__fish_mq_needs_command" -l diff -d 'With --update, print a diff instead of the transformed content; nothing is written. `--diff` is a unified (line) diff; `--diff=structural` lists the inserted, deleted, updated and moved headings, paragraphs, list items and table rows, with the heading path. Multiple files are diffed one at a time with their path in the headers; stdin is labeled `<stdin>`. Exits 1 if anything would change' -r -f -a "unified\t''
structural\t''"
complete -c mq -n "__fish_mq_needs_command" -l backup -d 'With --in-place, copy each changed file to `<file>SUFFIX` before rewriting it' -r
complete -c mq -n "__fish_mq_needs_command" -l list-style -d 'Set the list style for markdown output (default: keep the original)' -r -f -a "dash\t''
plus\t''
star\t''"
complete -c mq -n "__fish_mq_needs_command" -l link-title-style -d 'Set the link title surround style for markdown output' -r -f -a "double\t''
single\t''
paren\t''"
complete -c mq -n "__fish_mq_needs_command" -l link-url-style -d 'Set the link URL surround style for markdown links' -r -f -a "none\t''
angle\t''"
complete -c mq -n "__fish_mq_needs_command" -s S -l separator -d 'Specify a query to insert between files as a separator' -r
complete -c mq -n "__fish_mq_needs_command" -s o -l output -d 'Output to the specified file. With several inputs, results are written one after another' -r -F
complete -c mq -n "__fish_mq_needs_command" -l atomic-output -d 'Write `-o`/`--output` atomically via a same-directory temp file + fsync + rename, so a crash or full disk mid-write can\'t truncate the target' -r -f -a "auto\t'Atomic for a missing or regular-file target; direct write for pipes/devices. Later inputs of the same run append directly'
always\t'Always write atomically, even over pipes/devices'
never\t'Always write directly to the target path, truncating it up front'"
complete -c mq -n "__fish_mq_needs_command" -s C -l color -l color-output -d 'When to colorize output. `-C` alone means `always`' -r -f -a "auto\t'Colorize only when stdout is a terminal (default)'
always\t'Always colorize, unless `NO_COLOR` is set'
never\t'Never colorize'"
complete -c mq -n "__fish_mq_needs_command" -s B -l before-context -d 'Show NUM nodes before each match. Only effective with -F grep' -r
complete -c mq -n "__fish_mq_needs_command" -l after-context -d 'Show NUM nodes after each match. Only effective with -F grep' -r
complete -c mq -n "__fish_mq_needs_command" -l context -d 'Show NUM nodes before and after each match. Only effective with -F grep' -r
complete -c mq -n "__fish_mq_needs_command" -l skip -d 'Skip the first N matching results before outputting' -r
complete -c mq -n "__fish_mq_needs_command" -l limit -d 'Limit output to at most N results' -r
complete -c mq -n "__fish_mq_needs_command" -l indent -d 'Number of spaces per indent level in pretty-printed output (0-7), jq\'s `--indent`. Only valid with -F json or -F xml; default is 2' -r
complete -c mq -n "__fish_mq_needs_command" -s T -l format -d 'Set both input and output format at once (shorthand for `-I FORMAT -F FORMAT`). An explicit `-I`/`-F` overrides this for that side. Only accepts formats valid on both sides; e.g. `-I mdx` or `-F table` still require the dedicated flag' -r -f -a "markdown\t''
html\t''
text\t''
json\t''
jsonl\t''
gron\t''
raw\t''
csv\t''
tsv\t''
toml\t''
toon\t''
xml\t''
yaml\t''"
complete -c mq -n "__fish_mq_needs_command" -s P -l parallel-threshold -d 'Number of files to process before switching to parallel processing' -r
complete -c mq -n "__fish_mq_needs_command" -l args -d 'Positional string arguments, available as ARGS."positional" in queries' -r
complete -c mq -n "__fish_mq_needs_command" -l timeout -d 'Maximum time in seconds allowed for query evaluation before aborting (e.g. 0.5, 5). Must be a finite positive number. No timeout by default' -r
complete -c mq -n "__fish_mq_needs_command" -l max-decompressed-size -d 'Maximum decompressed size in bytes of a `.gz` input' -r
complete -c mq -n "__fish_mq_needs_command" -l error-format -d 'Format for the final uncaught error. Combines with `--stack-trace`' -r -f -a "human\t'Colored, human-readable diagnostic (default)'
json\t'Single-line JSON object via `miette::JSONReportHandler`, for CI/tooling'"
complete -c mq -n "__fish_mq_needs_command" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_needs_command" -s A -l aggregate -d 'Collect each input\'s nodes into a single array before the query runs. Combine with `--eval-all` to get one array across all files'
complete -c mq -n "__fish_mq_needs_command" -l no-header -d 'Treat csv/tsv/psv input as headerless: each row becomes an array of values instead of a dict keyed by header names. Applies to `-I csv`, `-I tsv`, and `-I psv`'
complete -c mq -n "__fish_mq_needs_command" -l no-frontmatter -d 'Do not read frontmatter at the start of Markdown or MDX input: the lines between `---` or `+++` are then text, a heading or a rule. Applies to `-I markdown` and `-I mdx`, and to `.md` and `.mdx` files'
complete -c mq -n "__fish_mq_needs_command" -l refresh-modules -d 'Force re-fetch of mutable-ref (HEAD/branch) HTTP-imported modules, ignoring the local cache. Versioned (tagged) modules are never re-fetched regardless of this flag'
complete -c mq -n "__fish_mq_needs_command" -l clear-cache -d 'Remove all HTTP module cache including versioned (tagged) modules and lock files. Use this to fully reset the cache when something goes wrong'
complete -c mq -n "__fish_mq_needs_command" -l no-lockfile -d 'Disable the mq.lock integrity check for HTTP imports. By default a fetched URL\'s content is checked against mq.lock, and a mismatch is rejected unless --refresh-modules is also passed'
complete -c mq -n "__fish_mq_needs_command" -l frozen -d 'Fail instead of recording a new mq.lock entry. Use in CI so a new module\'s content is only trusted during a reviewable local run whose mq.lock diff gets committed'
complete -c mq -n "__fish_mq_needs_command" -s a -l allow-all -d 'Grant every sandboxed permission at once (read/write/net/run/env), and also enable HTTP module imports as if --allow-http-import were passed. Disabled by default. Cannot be combined with the individual --allow-* flags above'
complete -c mq -n "__fish_mq_needs_command" -s f -l from-file -d 'load filter from the file'
complete -c mq -n "__fish_mq_needs_command" -l stream -d 'Enable streaming mode for processing large files line by line'
complete -c mq -n "__fish_mq_needs_command" -l eval-all -d 'Merge all input files into one input and run the query once (like yq\'s `eval-all`), instead of once per file'
complete -c mq -n "__fish_mq_needs_command" -s U -l update -d 'Update matching Markdown nodes and write the result to stdout'
complete -c mq -n "__fish_mq_needs_command" -s i -l in-place -d 'With --update, rewrite each input file with the result instead of printing it. Writes atomically and keeps the file mode; symlinks are followed and files whose content would not change are left untouched. Combined with --diff, only previews'
complete -c mq -n "__fish_mq_needs_command" -l unbuffered -d 'Unbuffered output'
complete -c mq -n "__fish_mq_needs_command" -l no-table-padding -d 'Do not pad table cells to a common column width'
complete -c mq -n "__fish_mq_needs_command" -l no-clobber -d 'Fail instead of overwriting `-o`/`--output` if the target already exists'
complete -c mq -n "__fish_mq_needs_command" -l append -d 'Add to `-o`/`--output` instead of replacing it, creating it if missing. Use `--atomic-output never` for concurrent-safe appends across processes'
complete -c mq -n "__fish_mq_needs_command" -s e -l exit-status -d 'Exit with 4 if every result is empty (None, "", [] or an unmatched select), otherwise 0'
complete -c mq -n "__fish_mq_needs_command" -l count -d 'Output only the count of matching (non-None) results. With multiple files, prints "filename: N" per file and "total: N" at the end'
complete -c mq -n "__fish_mq_needs_command" -l no-position -d 'Omit Markdown node position information from structured output (json, table, gron, csv, tsv, toml, toon, xml, yaml). Reduces output size when source line/column spans aren\'t needed'
complete -c mq -n "__fish_mq_needs_command" -s c -l compact -d 'Print JSON on a single line, without pretty-printing. Only valid with -F json'
complete -c mq -n "__fish_mq_needs_command" -l tab -d 'Indent pretty-printed output with tabs instead of spaces, jq\'s `--tab`. Only valid with -F json or -F xml'
complete -c mq -n "__fish_mq_needs_command" -l stack-trace -d 'Include VM frames in uncaught runtime errors'
complete -c mq -n "__fish_mq_needs_command" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c mq -n "__fish_mq_needs_command" -s V -l version -d 'Print version'
complete -c mq -n "__fish_mq_needs_command" -a "repl" -d 'Start a REPL session for interactive query execution. Optional FILES are combined as the initial input (same file/format handling as `mq QUERY FILES...`)'
complete -c mq -n "__fish_mq_needs_command" -a "commands" -d 'List built-in and external subcommands'
complete -c mq -n "__fish_mq_needs_command" -a "completion" -d 'Generate a shell completion script and print it to stdout'
complete -c mq -n "__fish_mq_needs_command" -a "help" -d 'Show documentation for a builtin function, selector, standard module, standard-module function, or the `examples` topic'
complete -c mq -n "__fish_mq_needs_command" -a "module" -d 'Manage HTTP modules saved to disk, pinned in `mq.lock`'
complete -c mq -n "__fish_mq_needs_command" -a "compile" -d 'Compile a query to experimental `.mqc` bytecode'
complete -c mq -n "__fish_mq_using_subcommand repl" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand repl" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand commands" -l json -d 'Print machine-readable JSON instead of formatted text'
complete -c mq -n "__fish_mq_using_subcommand commands" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand commands" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand completion" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand completion" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand help" -s s -l search -d 'List entries matching WORD in name or description, best match first' -r
complete -c mq -n "__fish_mq_using_subcommand help" -l json -d 'Print machine-readable JSON instead of formatted text'
complete -c mq -n "__fish_mq_using_subcommand help" -l markdown -d 'Print Markdown instead of formatted text, e.g. queryable with mq itself: `mq help section --markdown | mq \'select(.code.lang == "mq")\'`'
complete -c mq -n "__fish_mq_using_subcommand help" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand help" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -f -a "add" -d 'Download modules into `./vendor` (or `~/.config/mq` with --global) and pin them in `mq.lock`'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -f -a "install" -d 'Download every module pinned in `mq.lock` again, e.g. after a fresh clone'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -f -a "check" -d 'Verify saved modules against `mq.lock` without fetching'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -f -a "update" -d 'Move modules pinned to a version tag to their latest tag (modules tracking a branch are skipped)'
complete -c mq -n "__fish_mq_using_subcommand module; and not __fish_seen_subcommand_from add install check update search" -f -a "search" -d 'Search the published module index (https://mqlang.org/modules.json)'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from add" -l allow-domain -d 'Also allow modules from DOMAIN (repeatable)' -r
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from add" -l global -d 'Use `~/.config/mq` and its `mq.lock` instead of the project'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from add" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from install" -l allow-domain -d 'Also allow modules from DOMAIN (repeatable)' -r
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from install" -l global -d 'Use `~/.config/mq` and its `mq.lock` instead of the project'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from install" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from install" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from check" -l global -d 'Use `~/.config/mq` and its `mq.lock` instead of the project'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from check" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from check" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from update" -l allow-domain -d 'Also allow modules from DOMAIN (repeatable)' -r
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from update" -l global -d 'Use `~/.config/mq` and its `mq.lock` instead of the project'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from update" -l dry-run -d 'Print the available updates without changing anything'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from update" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from update" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from search" -l category -d 'Only modules in this category, e.g. `format-parsers`' -r
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from search" -l json -d 'Print machine-readable JSON instead of formatted text'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from search" -l refresh -d 'Fetch the index again instead of using the 24 hour cache'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from search" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand module; and __fish_seen_subcommand_from search" -s h -l help -d 'Print help'
complete -c mq -n "__fish_mq_using_subcommand compile" -s o -l output -d 'Output file [default: the query file with a `.mqc` extension; required for a query string]' -r -F
complete -c mq -n "__fish_mq_using_subcommand compile" -s I -l input-format -d 'Set input format' -r -f -a "markdown\t''
mdx\t''
html\t''
text\t''
null\t''
raw\t''
bytes\t''
cbor\t''
csv\t''
gron\t''
json\t''
jsonl\t''
psv\t''
toml\t''
toon\t''
tsv\t''
xml\t''
yaml\t''"
complete -c mq -n "__fish_mq_using_subcommand compile" -l csv-delimiter -d 'Custom delimiter for `-I csv` input (a single ASCII character). Has no effect on `-I tsv`/`-I psv`, which use a fixed tab/pipe delimiter by design; pass `-I csv` with this flag instead if you need a different delimiter (e.g. `;`)' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -s L -l directory -d 'Search modules from the directory' -r -F
complete -c mq -n "__fish_mq_using_subcommand compile" -s M -l module-names -d 'Load additional modules by name' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -s m -l import-module-names -d 'Import modules by name, making them available as `name::fn()` in queries' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -l allow-http-import -d 'Allow `import`/`include` to fetch modules over HTTP(S). Disabled by default. `--allow-http-import=DOMAIN` (repeat the flag, or comma-separate) also allows those domains beyond the default. Use `github.com/{user}/{repo}` for one repository (expanded automatically), or a plain domain like `example.com` for any path under that host. The `=` is required so a bare domain isn\'t taken as a query/file positional' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -l allowed-domain -d 'Same as `--allow-http-import=DOMAIN`, except it does not enable HTTP imports by itself' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -l lockfile -d 'Path to the mq.lock file used for HTTP import integrity checks. Defaults to ./mq.lock (relative to the current directory)' -r -F
complete -c mq -n "__fish_mq_using_subcommand compile" -s N -l allow-net -d 'Allow the `http` function to make outbound HTTPS requests. Disabled by default; requests are HTTPS-only and blocked from reaching loopback/private/link-local addresses regardless of this flag. Pass with no value to allow any domain, or `--allow-net=DOMAIN` (repeat the flag, or comma-separate, to add more) to restrict requests to just those domains (and any path under them). The `=` is required so a bare domain after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -s R -l allow-read -d 'Allow the `read_file`/`read_file_bytes`/`open_file`/`collection`/`walk_files`/`file_exists`/`file_info`/`embed_images` functions to read from the filesystem. Disabled by default. Pass with no value to allow reading anywhere, or `--allow-read=PATH` (files or directories; repeat the flag, or comma-separate, to add more) to restrict reads to just those paths and their descendants. The `=` is required so a bare path after the flag isn\'t swallowed as a query/file positional instead' -r -F
complete -c mq -n "__fish_mq_using_subcommand compile" -s W -l allow-write -d 'Allow the `write_file`/`mkdir`/`extract_images` functions to write to the filesystem. Under `--sandbox`, this also gates `-o`/`--output` (and `--append`, `--no-clobber`, `--atomic-output`), which are rejected unless the target is allowed. Without `--sandbox`, `-o` is not restricted. Disabled by default. Pass with no value to allow writing anywhere, or `--allow-write=PATH` (files or directories; repeat the flag, or comma-separate, to add more) to restrict writes to just those paths and their descendants. The `=` is required so a bare path after the flag isn\'t swallowed as a query/file positional instead' -r -F
complete -c mq -n "__fish_mq_using_subcommand compile" -l allow-run -d 'Allow the `system` function to execute external commands. Disabled by default. Commands run directly (never through a shell), so shell metacharacters in arguments are never interpreted. Pass with no value to allow any command, or `--allow-run=COMMAND` (repeat the flag, or comma-separate, to add more) to restrict execution to just those commands. The `=` is required so a bare command after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -s E -l allow-env -d 'Allow `$VAR`/`${$VAR}` interpolation and debugger logpoints to read environment variables. Disabled by default. Pass with no value to allow reading any variable, or `--allow-env=NAME` (repeat the flag, or comma-separate, to add more) to restrict access to just those names. The `=` is required so a bare name after the flag isn\'t swallowed as a query/file positional instead' -r
complete -c mq -n "__fish_mq_using_subcommand compile" -l sandbox -d 'Named preset of sandboxed capabilities. Cannot be combined with --allow-* flags, except --allow-write, which adds write access (including `-o`/`--output`) on top of the preset. Under a preset, `-o`/`--output` is denied unless write access is granted' -r -f -a "strict\t'Deny everything (same as no flags)'
read-only\t'Unrestricted filesystem reads only'
networked\t'Unrestricted network access (`http()` and HTTP imports) only'
unsafe\t'Everything, equivalent to `--allow-all`'"
complete -c mq -n "__fish_mq_using_subcommand compile" -s f -l from-file -d 'Load the query from the file'
complete -c mq -n "__fish_mq_using_subcommand compile" -s A -l aggregate -d 'Collect each input\'s nodes into a single array before the query runs. Combine with `--eval-all` to get one array across all files'
complete -c mq -n "__fish_mq_using_subcommand compile" -l no-header -d 'Treat csv/tsv/psv input as headerless: each row becomes an array of values instead of a dict keyed by header names. Applies to `-I csv`, `-I tsv`, and `-I psv`'
complete -c mq -n "__fish_mq_using_subcommand compile" -l no-frontmatter -d 'Do not read frontmatter at the start of Markdown or MDX input: the lines between `---` or `+++` are then text, a heading or a rule. Applies to `-I markdown` and `-I mdx`, and to `.md` and `.mdx` files'
complete -c mq -n "__fish_mq_using_subcommand compile" -l refresh-modules -d 'Force re-fetch of mutable-ref (HEAD/branch) HTTP-imported modules, ignoring the local cache. Versioned (tagged) modules are never re-fetched regardless of this flag'
complete -c mq -n "__fish_mq_using_subcommand compile" -l clear-cache -d 'Remove all HTTP module cache including versioned (tagged) modules and lock files. Use this to fully reset the cache when something goes wrong'
complete -c mq -n "__fish_mq_using_subcommand compile" -l no-lockfile -d 'Disable the mq.lock integrity check for HTTP imports. By default a fetched URL\'s content is checked against mq.lock, and a mismatch is rejected unless --refresh-modules is also passed'
complete -c mq -n "__fish_mq_using_subcommand compile" -l frozen -d 'Fail instead of recording a new mq.lock entry. Use in CI so a new module\'s content is only trusted during a reviewable local run whose mq.lock diff gets committed'
complete -c mq -n "__fish_mq_using_subcommand compile" -s a -l allow-all -d 'Grant every sandboxed permission at once (read/write/net/run/env), and also enable HTTP module imports as if --allow-http-import were passed. Disabled by default. Cannot be combined with the individual --allow-* flags above'
complete -c mq -n "__fish_mq_using_subcommand compile" -s q -l quiet -d 'Suppress normal query output while preserving diagnostics, exit status, and query side effects'
complete -c mq -n "__fish_mq_using_subcommand compile" -s h -l help -d 'Print help (see more with \'--help\')'

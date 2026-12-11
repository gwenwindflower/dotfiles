# =============================================================================
# 22 — Abbreviations
# =============================================================================
#
# edit this file
abbr --add cmefa nvim ~/.local/share/chezmoi/.chezmoitemplates/fish/22-abbreviations.fish
# work with the rest of the dotfiles repo
abbr --add cmg z ~/.local/share/chezmoi
abbr --add cmge ee -e ~/.local/share/chezmoi
#
# print, copy, paste
abbr --add p echo
abbr --add pp bat
abbr --add pcp fish_clipboard_copy
abbr --add ppp fish_clipboard_paste
abbr --add jmin "fish_clipboard_paste | jq -c | fish_clipboard_copy"
abbr --add tails tspin
abbr --add tsp tspin
# shell
abbr --add r fresh -r
abbr --add rr fresh
abbr --add rrh fresh -g
abbr --add fun functions
abbr --add cmd command
abbr --add wa which -a
abbr --add hist history
## snippets
abbr --add --position anywhere -- --help '--help | bat -plhelp'
abbr --add --position anywhere -- -h '-h | bat -plhelp'
abbr --add --position anywhere -- -hr '--help | bat -plhelp | rg'
abbr --add --position anywhere -- qq '>/dev/null'
abbr --add --position anywhere -- qqq '>/dev/null 2>&1'
abbr --add --position anywhere -- qqf '&>/dev/null'
# processes
## built-ins
abbr --add pg pgrep
abbr --add pk pkill
## procs
abbr --add pps procs
abbr --add ppk ppkill
abbr --add ppsm procs --sortd usagemem
abbr --add ppsc procs --sortd usagecpu
# dir and file management
abbr --add cp. "pwd | fish_clipboard_copy"
abbr --add cpwd "pwd | fish_clipboard_copy"
abbr --add mkd mkdir -p
abbr --add rmd rmdir
abbr --add mkt mktemp
abbr --add rm! rm -rf
abbr --add rmm rip
abbr --add mac macchina
abbr --add chmx chmod +x
abbr --add chme chmod 700
abbr --add s z
# file search/view/explore
abbr --add f fzf
abbr --add fw "fzf --preview= --preview-window=hidden --bind 'enter:accept'"
abbr --add fzfopts "echo \$FZF_DEFAULT_OPTS | sed 's/^--//; s/ --/\n/g' | bat"
# listing
abbr --add l lsd -lAg
abbr --add ls lsd --classic
abbr --add ll lsd -l
abbr --add la lsd -lA
abbr --add lg lsd -lg
abbr --add lt lsd --tree
# editor
abbr --add v nvim
abbr --add vi nvim
abbr --add eee ee -e
# kitty
abbr --add kiki kitty --detach --session ~/.config/kitty/sessions/herdr.kitty-session
# network
abbr --add ipext "curl https://api64.ipify.org | fish_clipboard_copy"
abbr --add mulv mullvad
abbr --add tsl tailscale
## ssh (kitten ssh — macOS only, kitty terminal)
abbr --add sshk kitten ssh -A
abbr --add ssha ssh -A
# cloud
## gcp
abbr --add gcld gcloud
abbr --add gcauth "gcloud auth application-default login"
abbr --add gccf gcloud config
abbr --add gccfs gcloud config set
abbr --add gccfg gcloud config get
abbr --add gccfcf gcloud config configurations
abbr --add gccfcfa gcloud config configurations activate
abbr --add gccfcfls gcloud config configurations list
## cloudflare
abbr --add wr wrangler
## sandboxes
### sprites
abbr --add sp sprite
abbr --add spls sprite list
abbr --add sps sprite sessions
abbr --add spnew sprite create
### exe.dev
abbr --add exe ssh exe.dev
# multiplexers
## herdr
abbr --add hrd herdr
abbr --add hrdld herdr --session lightdash
abbr --add hrdsv herdr server
abbr --add hrdsvs herdr server stop
abbr --add hrdstop herdr server stop
abbr --add hrdrs "herdr server stop; and herdr"
abbr --add hrdii herdr integration install
abbr --add hrds herdr session
abbr --add hrdsa herdr session attach
abbr --add hrdsrm herdr session delete
abbr --add hrdsls herdr session list
abbr --add hrdss herdr session stop
abbr --add hrdssld herdr session stop lightdash
abbr --add hrdsrs "herdr session stop; and herdr"
abbr --add hrdsrsld "herdr session stop lightdash; and herdr --session lightdash"
abbr --add hrdp herdr plugin
abbr --add hrdpi herdr plugin install
abbr --add hrdpls herdr plugin list
abbr --add hrdprm herdr plugin uninstall
abbr --add hrdpu herdr plugin update
## tmux
abbr --add tm tmux
abbr --add tmst tstat
abbr --add tmls tmux list-sessions
abbr --add tmn tmux new-session
abbr --add tma tmux attach-session
abbr --add tmd tmux detach-client
abbr --add tmrm tmux kill-server
abbr --add tmw twin (basename "$PWD") --cmd
abbr --add tmh tmux_hint
## rex
abbr --add rexcfr rex config reload
# dotfiles
abbr --add cm chezmoi
abbr --add cmcd chezmoi cd
abbr --add cme chezmoi edit
abbr --add cma chezmoi add
abbr --add cmaa chezmoi re-add
abbr --add cmra chezmoi re-add
abbr --add cmaf chezmoi add --follow
abbr --add cmahp chezmoi re-add ~/.config/herdr/plugins.json
abbr --add cmahi "chezmoi re-add ~/.config/opencode/plugins/herdr-agent-state.js ~/.config/opencode/herdr-tui-session.js ~/.config/opencode/tui.jsonc ~/.claude/hooks/herdr-agent-state.sh ~/.codex/herdr-agent-state.sh ~/.codex/hooks.json"
abbr --add cmahx "chezmoi re-add ~/Library/Application\ Support/hex/settings.json"
abbr --add cmarx "chezmoi re-add ~/.config/rex/init.lua"
abbr --add cmarxpl "chezmoi re-add ~/.config/rex/plugins/leaf/init.lua"
abbr --add cmacxh "chezmoi re-add ~/.codex/hooks.json"
abbr --add cmx chezmoi apply
abbr --add cmxx chezmoi apply ~/.config/
abbr --add cmxf chezmoi apply ~/.config/fish/
abbr --add cmxv chezmoi apply ~/.config/nvim/
abbr --add cmxa chezmoi apply ~/.agents/
abbr --add cmxc chezmoi apply ~/.claude/
abbr --add cmc chezmoi cat
abbr --add cmd chezmoi diff
abbr --add cmdr chezmoi diff -r
abbr --add cmm chezmoi merge
# runners
abbr --add tk task
abbr --add mk make
# linear cli
abbr --add lin linear-cli
abbr --add linear linear-cli
abbr --add lini linear-cli issues
abbr --add linils linear-cli issues list
abbr --add linilsm 'linear-cli issues list --assignee "Gwyneth Windflower"'
# brew
abbr --add brx brewdo
abbr --add bri "brew update; brew install"
abbr --add brrm brew uninstall
abbr --add brup brew upgrade
abbr --add brcup "brew update; brew upgrade --no-ask; brew cleanup"
abbr --add brs brew search
abbr --add brc brew cleanup
abbr --add brcl brew cleanup
abbr --add brls brew list
abbr --add brlsi brew list --installed-on-request
abbr --add brlsc brew list --cask
abbr --add brlsf "brew list --installed-on-request | fzf --multi --prompt='Filter brew packages: ' --preview='brew info {1}'"
abbr --add brin brew info
abbr --add brd brew deps
abbr --add brdt brew deps --tree
abbr --add bruse brew uses --installed
abbr --add bruise brew uses --installed
abbr --add brbg brew services
abbr --add brsrv brew services
abbr --add brsrvls brew services list
abbr --add brt brew trust
# packy
abbr --add pky packy
abbr --add pkya packy add
abbr --add pkyrm packy remove
abbr --add pkyls packy list
abbr --add pkyup packy upgrade
abbr --add pkys packy sync
abbr --add pkyd packy diff
# containers
abbr --add dck docker
abbr --add dckc docker compose
abbr --add dckcu docker compose up
abbr --add ldr lazydocker
# agents
## codex
abbr --add cx codex
abbr --add cxcf "ee $HOME/.codex"
abbr --add cxr codex resume
abbr --add cxc codex resume --last
abbr --add cxa codex agents
## opencode
abbr --add oc opencode
abbr --add occf "ee $HOME/.config/opencode"
abbr --add ocsv opencode service
abbr --add ocsvs opencode service start
abbr --add ocsvq opencode service stop
abbr --add ocsvst opencode service status
## claude
abbr --add cl claude
abbr --add clr claude --resume
abbr --add clc claude -c
abbr --add cl! claude --allow-dangerously-skip-permissions
abbr --add clc! claude -c --allow-dangerously-skip-permissions
abbr --add clmcp "claude --settings '{\"env\": {\"ENABLE_CLAUDEAI_MCP_SERVERS\": \"true\"}}'"
abbr --add clld env ENABLE_CLAUDEAI_MCP_SERVERS=true claude
abbr --add clmd ln -s AGENTS.md CLAUDE.md
abbr --add clcf "ee $HOME/.claude"
## skills
abbr --add ski aubx skills@latest
abbr --add skils aubx skills@latest list -g
abbr --add skirm aubx skills@latest remove
abbr --add skis aubx skills@latest search
abbr --add skiup aubx skills@latest update
## agent tools
### usage
abbr --add ccu bunx ccusage@latest
### zvec-grep
abbr --add zgq zg query
abbr --add zgi zg index
abbr --add zgs zg status
abbr --add zgsv zg server
### agent-browser
abbr --add abr agent-browser
### terminal-browser
abbr --add tbr terminal-browser
### agentsview
abbr --add agv agentsview
# obsiidian and notes
abbr --add girlos "ee ~/Library/Mobile\ Documents/iCloud~md~obsidian/Documents/girlos"
abbr --add ob notesmd-cli
abbr --add obf "fd . --color always --hidden --ignore --extension md | fzf --preview '_fzf_preview_file {}'"
abbr --add obs notesmd-cli search
abbr --add obse notesmd-cli search -e
abbr --add obg notesmd-cli search-content
abbr --add obge notesmd-cli search-content -e
abbr --add oba notesmd-cli create
abbr --add obrm notesmd-cli delete
abbr --add obday notesmd-cli daily
abbr --add obfm notesmd-cli frontmatter
abbr --add obh notesmd-cli help
abbr --add obls notesmd-cli list
abbr --add oblsv notesmd-cli list-vaults
abbr --add obmv notesmd-cli move
abbr --add obo notesmd-cli open
abbr --add obp notesmd-cli print
abbr --add obdv notesmd-cli print-default
abbr --add obfmp "fd . --color always --hidden --ignore --extension md | fzf --preview '_fzf_preview_file {}' --bind 'enter:execute(notesmd-cli frontmatter {} --print)+abort'"
# markdown tools
abbr --add mdl rumdl
# security and network
abbr --add opg "op run --env-file=$OP_ENV_DIR/global.env --no-masking -- "
abbr --add opi "op run --no-masking -- "
abbr --add opr "op run -- "
abbr --add openv ee $OP_ENV_DIR
abbr --add keys security
abbr -a prxst prx status
abbr -a mp mitmproxy
# data
abbr --add dbx databricks
abbr --add ddb duckdb
abbr --add pgc pgcli
abbr --add sqlite sqlite3
abbr --add sqlt sqlite3
if set -q PG_LATEST
    abbr --add psql psql-$PG_LATEST
    abbr --add postgres postgres-$PG_LATEST
end
## lightdash
abbr --add ld lightdash
abbr --add ldc lightdash compile
abbr --add ldcf lightdash config
abbr --add ldp lightdash preview
abbr --add ldv lightdash validate
abbr --add ldg lightdash generate
abbr --add ldup lightdash upload
abbr --add lddl lightdash download
abbr --add ldd lightdash deploy
abbr --add ldl lightdash login
abbr --add ldlaunch "lightdash deploy; and lightdash upload"
abbr --add lddb lightdash dbt
abbr --add lddbbs lightdash dbt build -s
abbr --add lddbba lightdash dbt build
abbr --add lddbts lightdash dbt test -s
abbr --add lddbta lightdash dbt test
abbr --add lddbrs lightdash dbt run -s
abbr --add lddbra lightdash dbt run
## dbt
### dbt core
abbr --add dbbs uv run dbt build -s
abbr --add dbba uv run dbt build
abbr --add dbts uv run dbt test -s
abbr --add dbta uv run dbt test
abbr --add dbrs uv run dbt run -s
abbr --add dbra uv run dbt run
### dbt Fusion
abbr --add dbfbs dbtf build -s
abbr --add dbfba dbtf build
abbr --add dbfts dbtf test -s
abbr --add dbfta dbtf test
abbr --add dbfrs dbtf run -s
abbr --add dbfra dbtf run
abbr --add dbtpe nvim ~/.dbt/profiles.yml
abbr --add dbtpp bat ~/.dbt/profiles.yml
alias wizard dbt-wizard
abbr --add wiz wizard
# languages
## python
abbr --add py python
abbr --add pym python main.py
abbr --add ip ipython
abbr --add pyt pytest
abbr --add uvpy uv python
abbr --add uvpyh "cd (uv python dir)"
abbr --add uvpyi uv python install
abbr --add uvpyls uv python list
abbr --add uvpyup uv python upgrade
abbr --add uvt uv tool
abbr --add uvti uv tool install
abbr --add uvtid uv tool install . --reinstall
abbr --add uvti. uv tool install . --reinstall
abbr --add uvtu uv tool upgrade
abbr --add uvr uv run
abbr --add uvrt uv run pytest
abbr --add uvp uv pip
abbr --add uvpi uv pip install
abbr --add uvpir "uv pip install -r requirements.txt"
abbr --add uva uv add
abbr --add uvs uv sync
abbr --add uvup uv lock --upgrade-package
abbr --add uvupg uv lock --upgrade-group
abbr --add uvupa uv lock --upgrade
abbr --add uvi uv init
abbr --add uvb uv build
abbr --add va source .venv/bin/activate.fish
abbr --add da deactivate
## go
abbr --add gor go run main.go
abbr --add gord go run .
abbr --add got go test
abbr --add gotv go test -v
abbr --add gob go build
## rust
abbr --add cg cargo
### cargo script, still unstable on nightly
abbr --add cgx cargo +nightly -Zscript
abbr --add cgn cargo init
abbr --add cgi cargo install
abbr --add cgii cargo bininstall
abbr --add cgls cargo install --list
abbr --add cgiup cargo install-update
abbr --add cgiupa cargo install-update -a
abbr --add cga cargo add
abbr --add cgrm cargo remove
abbr --add cgr cargo run
abbr --add cgc cargo check
abbr --add cgfmt cargo fmt
abbr --add cgfix cargo fix
abbr --add rst rustc
abbr --add rsup rustup
abbr --add rsupup rustup up
## typescript
### mise
abbr --add m mise
abbr --add maa "mise activate fish | source"
abbr --add mda mise deactivate
abbr --add mu mise use
abbr --add mi mise install
abbr --add mip "ff $HOME/.local/share/mise/installs"
abbr --add mup mise upgrade
abbr --add mr mise run
abbr --add mc mise config
abbr --add mcs mise config set
abbr --add mcg mise config get
abbr --add mtu mise trust
abbr --add mx mise x
### aube
abbr --add au aube
abbr --add aux aubx
abbr --add aui aube install
abbr --add aua aube add
abbr --add aurm aube remove
abbr --add auu aube update
abbr --add aud aubr dev
abbr --add aub aubr build
abbr --add auls aube ls
abbr --add aulsg aube ls -g
### node
abbr --add np npm
abbr --add npi npm install
abbr --add npu npm update
abbr --add npd npm run dev
abbr --add npb npm run build
### pnpm
abbr --add pn pnpm
abbr --add pnx pnpm dlx
abbr --add pni pnpm install
abbr --add pna pnpm add
abbr --add pnrm pnpm remove
abbr --add pnu pnpm update
abbr --add pnd pnpm dev
abbr --add pnb pnpm build
abbr --add pnl pnpm lint
abbr --add pnf pnpm fix
abbr --add pnls pnpm ls
abbr --add pnlsg pnpm ls -g
abbr --add pnsu pnpm self-update
### bun
abbr --add bni bun install
abbr --add bna bun add
abbr --add bnag bun add -g
abbr --add bnrm bun remove
abbr --add bnrmg bun remove -g
abbr --add bnup bun upgrade
abbr --add bnupg bun upgrade -g
abbr --add bns bun start
abbr --add bnt bun test
abbr --add bnr bun run
abbr --add bnc bun create
abbr --add bnpm bun pm
abbr --add bnlsg bun pm ls -g
abbr --add bunset "bun pm pkg set packageManager=bun@\$(semtrim \$(bun --version))"
### deno
abbr --add dn deno
abbr --add dncli deno install -grAf --root $DENO_HOME
abbr --add dnt deno task
abbr --add dntt deno task test
abbr --add dnti deno task install
abbr --add dnf deno fmt
abbr --add dnc deno check
abbr --add dni deno install
abbr --add dna deno add
abbr --add dnu deno remove
abbr --add dnq deno info
abbr --add dnsh deno repl
abbr --add dnru deno run
# git
abbr --add lgt lazygit
## github
abbr --add ghro gh repo view -w
abbr --add ghrc gh repo create
abbr --add ghrcd gh repo create --push --private --source .
abbr --add ghrcl gh repo clone
abbr --add ghpr gh pr
abbr --add ghprc gh pr create
abbr --add ghprd gh pr diff
abbr --add ghpro gh pr view -w
abbr --add ghpru gh pr update-branch --rebase
abbr --add ghprco gh pr checkout
abbr --add ghd gh dash
abbr --add ghdo opo gh dash
abbr --add ghs gh search
abbr --add ghsc gh search code
abbr --add ghscld "gh search code --repo lightdash/lightdash -- "
abbr --add ghscldw "gh search code --web --repo lightdash/lightdash -- "
abbr --add ghski gh skill
abbr --add ghskii gh skill install --agent universal --scope user
abbr --add ghskils gh skill list --agent universal --scope user
abbr --add ghskis gh skill search
abbr --add ghskiup gh skill update
abbr --add ghst gh stack
## shortening my git aliases
abbr --add gmain git main
abbr --add glast git last-touch
## adding git aliases
abbr --add gstam git stash -m
abbr --add gstau git stash -u
abbr --add gstaum git stash -u -m
abbr --add grhh! "git reset --hard; and git clean -fd"
abbr --add gbmv git branch -m
abbr --add gmff git merge --ff-only
## gbcp branch and worktree clipboard function
abbr --add gbcpwt gbcp worktree
abbr --add gbcpwtb gbcp worktree.branch
## hunk
abbr --add gdpp hunk diff
abbr --add hud hunk diff
abbr --add huds hunk diff --staged
abbr --add hus hunk show
abbr --add huss hunk stash show
## degit
abbr --add degit aubx degit
## interactive tools
abbr --add gui lazygit
abbr --add gcmm meteor
### forgit
abbr --add gfgii "git forgit ignore >> .gitignore"
abbr --add gfg git forgit
abbr --add gfga git forgit add
abbr --add gfglo git forgit log
abbr --add gfgd git forgit diff
abbr --add gfgi git forgit ignore
abbr --add gfgbl git forgit blame
abbr --add gfgrb git forgit rebase
abbr --add gfgbd git forgit branch_delete
abbr --add gfgb git forgit checkout_branch
abbr --add gfgct git forgit checkout_tag
abbr --add gfgcf git forgit checkout_file
abbr --add gfgcc git forgit checkout_commit
abbr --add gfgrc git forgit revert_commit
abbr --add gfgcl git forgit clean
abbr --add gfgrh git forgit reset_head
abbr --add gfgss git forgit stash_show
abbr --add gfgsp git forgit stash_push
abbr --add gfgcp git forgit cherry_pick
abbr --add gfgcpb git forgit cherry_pick_from_branch
## difftastic
abbr --add gdd git diffd
abbr --add gshd git showd
abbr --add glod git logd
## worktrunk
abbr --add wts wt switch
abbr --add wtsc wt switch -c
abbr --add wtspr wt switch --prs
abbr --add wtsm wt switch main
abbr --add wtm wt merge
abbr --add wtms wt merge --squash
abbr --add wtt wt step
abbr --add wtrb wt step rebase
abbr --add wtrbm wt step rebase main
abbr --add wtd wt step diff
abbr --add wtp wt step push
abbr --add wtpru wt step prune
abbr --add wtls wt list
abbr --add wtcf wt config
abbr --add wtcfa wt config approvals
abbr --add wtcfaa wt config approvals add
abbr --add wtrm wt remove
abbr --add wtrm! wt remove --force
abbr --add wtrmd wt remove -D
abbr --add wtrmd! wt remove --force -D
abbr --add wtrmr wt remove --reap
abbr --add wtrmrd wt remove -D --reap
abbr --add wtrmrd! wt remove -D --reap --force
#  media
abbr --add spotify spotify_player
abbr --add spt spotify_player
abbr --add ytdl yt-dlp
abbr --add gdl gallery-dl
# amoxide
abbr --add ama am add
abbr --add amrm am remove
abbr --add amls am ls
abbr --add amla am la
## this shadows an admin-level system testing command just fyi
abbr --add amt am trust
abbr --add amut am untrust
abbr --add amx am tui
abbr --add amu am use
abbr --add amp am profile
# mintlify
abbr --add mintd mint dev
abbr --add mintbl mint broken-links
abbr --add mintl mint login

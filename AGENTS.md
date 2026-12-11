# chezmoi Dotfiles Agent Guidance

Cross-platform dotfiles managed with chezmoi. Fish shell and Neovim running on Kitty terminal, with Catppuccin Frappe theming throughout.

OSes supported:

- **macOS:** Full interactive workstation — GUI apps, fonts, terminal emulators, all tools
- **Linux:** Dev-focused CLI toolkit for VMs (exe.dev, Fly.io Sprites) and containers

> [!IMPORTANT]
> Changes propagate to the system only through `chezmoi apply`, which the user runs. Agents verify with `chezmoi --dry-run --no-pager apply` and `chezmoi diff --no-pager`, then say what to apply. A real apply goes to each harness's automatic reviewer, which approves it only when the user's message explicitly asked to apply after the changes; `chezmoi apply -n` is reviewed the same way because the dry-run pattern keys on the flags-first form.

## Repo Structure

```text
.chezmoidata/packages.yaml        # Packages: darwin (homebrew + uv), linux (apt). JS/TS globals live in symsources/mise/config-<arch>.toml.
.chezmoidata/macos.yaml           # Default app per file extension (bundle id -> extensions) and `defaults` keys per domain
.chezmoiscripts/                  # Lifecycle scripts (bootstrap, taps, packages, global tools, mise install, shell, yazi plugins, bat cache, ephemeral symlink materialization)
.chezmoiignore                    # Excludes dev files + OS-conditional dirs
.chezmoitemplates/fish/           # Fish config fragment templates (assembled into config.fish)
.chezmoitemplates/agents/         # Shared agent prompt/rule fragments (assembled into platform guidance files)
.chezmoitemplates/*.sh, *.py      # Fragments embedded into scripts (logging helpers, brew preamble, Launch Services handler reconciler)

docs/                             # Repo-level reference docs (chezmoi-ignored); agent-config.md + capabilities/
wip/                              # Scratch space (git- and chezmoi-ignored); plans, reviews, references
skills/                           # Own agent skills (chezmoi-ignored); a `gh skill` source installed into ~/.agents/skills from gwenwindflower/dotfiles
.claude-plugin/marketplace.json   # `supermodel` plugin marketplace (chezmoi-ignored): supermodel-skills (skills/ for Cowork) + conditional LSP plugins
plugins/                          # LSP router plugins and Claude Code mods (chezmoi-ignored); marketplace commands are absolute paths into this dir

private_dot_config/               # → ~/.config/
  fish/                           #   config.fish.tmpl + exact_functions/ + exact_completions/ + exact_conf.d/
  nvim/                           #   LazyVim: lua/, snippets/; lockfile + spellfile symlinks back to symsources/nvim/
  kitty/                          #   Darwin-only (excluded on linux via .chezmoiignore)
  karabiner/                      #   Darwin-only
  tmux/                           #   tmux.conf + statusline + pane-icon script
  starship.toml                   #   Cross-platform prompt
  bat/, fzf/, ripgrep/, tlrc/     #   CLI tool configs
  yazi/                           #   File manager (package.toml symlinked, rest copied)
  mise/, uv/                      #   Language version managers (mise config.toml symlinked)
  delta/, gh/, gh-dash/, meteor/  #   Git ecosystem
  git/                            #   symlink_config.tmpl (→ symsources/git/gitconfig) + fragments it includes (os.gitconfig.tmpl, aliases.gitconfig, pretty.gitconfig); agent identity fragments (agent.gitconfig.tmpl, claude.gitconfig, codex.gitconfig) + secretive-sign wrapper, included per harness through GIT_CONFIG_* env
  opencode/                       #   OpenCode config (opencode.jsonc + tui.jsonc + exact_agents/)
  bottom/, cmus/, freeze/, glow/  #   System monitor, music player, code snapshots, markdown viewer
  k9s/, lazydocker/, lazygit/     #   Container/cluster/git TUI tools
  lsd/, macchina/                 #   ls replacement, system info
  marimo/, spotify-player/        #   Python notebooks, Spotify TUI
  herdr/                          #   Herdr config (symlinked), plugins are not included in chezmoi as they can be installed idempotently via herdr
  herdr-app/                      #   Darwin-only Herdr desktop app: keys.json, themes/, layouts/, mods/ copied (ours only), settings.json symlinked
  worktrunk/                      #   Worktrunk config

dot_claude/                       # → ~/.claude/
  keybindings.json, statusline.toml  # Copied normally
  exact_hooks/, exact_agents/     # Pruned-on-apply collections
  symlink_settings.json.tmpl      #   → symsources/claude/settings.json
  symlink_skills.tmpl             #   → ~/.agents/skills (post-apply target)

dot_agents/                       # → ~/.agents/ (shared agent hub)
  AGENTS.md.tmpl                  #   → ~/.agents/AGENTS.md, assembled from .chezmoitemplates/agents/
  exact_rules/                    #   → ~/.agents/rules/ generated from .chezmoitemplates/agents/rules/
  symlink_.skill-lock.json.tmpl   #   → symsources/agents/skill-lock.json (gh skill manifest; ~/.agents/skills itself is gh-owned, not deployed)

private_dot_config/git/global_ignore  # → ~/.config/git/global_ignore (git core.excludesfile)
dot_bashrc, dot_zshrc             # Minimal configs (worktrunk init, starship, zoxide)
dot_profile.tmpl, dot_zprofile.tmpl  # Login shells (SHELL export, darwin SSH agent)
private_dot_ssh/                  # → ~/.ssh/ (allowed_signers: user key + Secretive agent signing key)

# Symlink sources (ignored as `symsources/`, not deployed as ~/symsources)
symsources/nvim/                  # lazy-lock.json, lazyvim.json, spell/en.utf-8.add{,.spl}
symsources/claude/                # settings.json
symsources/codex/                 # config.toml
symsources/yazi/                  # package.toml
symsources/mise/                  # config-arm64.toml (aube), config-amd64.toml (pnpm) — symlink picks by .chezmoi.arch
symsources/uv/                    # .python-version
symsources/aube/                  # config.toml
symsources/amoxide/               # config.toml, profiles.toml
symsources/herdr/                 # config.toml
symsources/herdr-app/             # settings.json
symsources/worktrunk/             # config.toml
symsources/git/                   # gitconfig (root config; [include]s pull fragments from ~/.config/git/)
symsources/agents/                # skill-lock.json (gh skill install manifest)
```

## Key Patterns

### Repo docs

`docs/` holds repo-level reference docs — chezmoi-ignored, so they stay in the repo and never deploy to `~`. One file per domain, loaded on demand: durable explanation belongs there rather than in this file. Docs scoped to a subtree live with it, like `.utils/docs/` for the Deno utilities.

### Scratch space

`wip/` is the home for anything transient — plans, review notes, research, references, generated output. Its contents are ignored by both git and chezmoi (only `.gitkeep` is tracked), so nothing there leaks into a commit or deploys to `~`. Put scratch work there instead of at the repo root; root-level files need their own ignore entries and are easy to commit by accident.

### Branching

Targeted changes land directly on `main` in this repo, overriding the global worktree-first default. Create a worktree with `wt switch -c` only when:

- The work is experimental, a refactor, or otherwise risky to leave half-done on `main`.
- The user says multiple agents are working in the repo at the same time.

### OS conditionals

Two mechanisms, use whichever fits:

- **In `.tmpl` files:** `{{ if eq .chezmoi.os "darwin" }}...{{ end }}`
- **In `.chezmoiignore`:** Exclude entire dirs on non-darwin (kitty, karabiner)

> [!TIP]
> When a `.tmpl` file's entire body is OS-gated, the wrong-OS render evaluates to empty — and chezmoi removes empty files by default (only `empty_`-prefixed sources stay). `private_dot_config/git/os.gitconfig.tmpl` uses this: darwin gets a real `~/.config/git/os.gitconfig`, linux gets nothing on disk. Combined with git's tolerance for missing `[include]` paths, that's a clean OS split with no `if`-wrapped consumer.

### Symlinks: only for externally-modified files

chezmoi copies by default, which is the right call for almost everything — it enables templating, permissions control, and clean state management. **Only symlink files that external tools edit themselves:**

| Symlinked file | Why | Source dir |
| --- | --- | --- |
| `~/.config/nvim/lazy-lock.json` | `:Lazy sync` updates it | `symsources/nvim/` |
| `~/.config/nvim/lazyvim.json` | LazyVim framework updates it | `symsources/nvim/` |
| `~/.config/nvim/spell/en.utf-8.add` | nvim writes new words via `zg` | `symsources/nvim/` |
| `~/.config/nvim/spell/en.utf-8.add.spl` | nvim regenerates the compiled spellfile | `symsources/nvim/` |
| `~/.claude/settings.json` | Claude Code edits its own settings | `symsources/claude/` |
| `~/.codex/config.toml` | Codex writes trust, hooks, plugins, and skill state | `symsources/codex/` |
| `~/.config/yazi/package.toml` | `ya pkg add` edits it | `symsources/yazi/` |
| `~/.config/mise/config.toml` | `mise use` edits it | `symsources/mise/config-{arm64,amd64}.toml` |
| `~/.config/uv/.python-version` | `uv python pin --global` writes it | `symsources/uv/` |
| `~/.config/aube/config.toml` | `aube config` edits it | `symsources/aube/` |
| `~/.config/amoxide/config.toml` | `amoxide` CLI edits aliases | `symsources/amoxide/` |
| `~/.config/amoxide/profiles.toml` | `amoxide` CLI edits profiles | `symsources/amoxide/` |
| `~/.config/herdr/config.toml` | `herdr` writes its own config | `symsources/herdr/` |
| `~/.config/herdr-app/settings.json` | The Herdr app rewrites it from Settings and zoom keys | `symsources/herdr-app/` |
| `~/.config/worktrunk/config.toml` | `wt` CLI edits its own config | `symsources/worktrunk/` |
| `~/.config/git/config` | `git config --global` writes through to source | `symsources/git/` |
| `~/.agents/.skill-lock.json` | `gh skill install` and `gh skill update` write it | `symsources/agents/` |

Source files live in `symsources/<tool>/`, excluded by `.chezmoiignore` so chezmoi won't deploy them as `~/symsources`. Each symlink is a `symlink_*.tmpl` file containing `{{ .chezmoi.sourceDir }}/symsources/<tool>/path/to/source`.

> [!NOTE]
> `symsources/` is a **repo-local naming convention**, not a chezmoi feature. It keeps externally-written symlink targets out of the root tree while `symlink_*` files stay at their managed target paths.

**When in doubt, copy.** Symlinks add complexity — they bypass template processing, require ignore entries, and create a second thing to reason about. Only reach for them when you'd otherwise lose data (tool writes to the file and chezmoi would overwrite it on next apply).

#### `--one-shot` and ephemeral installs

`chezmoi init --one-shot` purges the source dir after applying, which would dangle every symlink into `symsources/`. Bootstrappers for ephemeral targets (Fly Sprites, exe.dev VMs, Docker images) **must** export `CHEZMOI_ONESHOT=1` before invoking init. The `run_after_99-materialize-symsource-symlinks.sh.tmpl` script picks up the flag and replaces each symlink with a copy of its target before purge fires. Drift back to source is moot in ephemeral envs, so copies are the right shape.

The env var is the only knob — no config-file flag, no template detection. Set it on the parent process; it propagates to chezmoi and to the apply-phase scripts.

#### Agent Config Templates

Shared agent rules live in `.chezmoitemplates/agents/rules/`. The platform root files (`~/.agents/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, and `~/.config/opencode/AGENTS.md`) render `.chezmoitemplates/agents/AGENTS.md`, which includes those fragments with native `{{ template }}` calls.

The template holds only the `##` groups (Foundations, Work, Output). Each fragment owns its `###` headings and everything below, so it reads correctly when loaded alone. One fragment covers one domain: `communication`, `workflow`, `exploration`, `tools`, `git`, `config`, `output`, plus the encrypted `user`. A rule that fits an existing domain goes in that fragment as a section; a fragment is added only for a domain none of them cover, with a matching wrapper.

`user.md` is plaintext in the working tree and encrypted only in git, by transcrypt through `.gitattributes`. Edit and include it like any other fragment. A fresh clone shows ciphertext until `transcrypt -c aes-256-cbc -p <password>` runs in it, so configure transcrypt before the first `chezmoi apply`. Its pre-commit hook rejects a plaintext commit of any file matching the crypt pattern. Keep attribute entries for historical encrypted paths so their diffs still decrypt. Renaming, adding, or removing encrypted files does not change the repository's transcrypt password.

`dot_agents/exact_rules/*.md.tmpl` are generated wrappers for tools and skill docs that still read `~/.agents/rules/*.md` directly. Edit the `.chezmoitemplates/agents/rules/` fragments, not the wrappers.

#### Skills

`gh skill` owns `~/.agents/skills` end to end; chezmoi never deploys into it. `~/.claude/skills` is a symlink to it, so every install uses `--agent universal --scope user` and never `--agent claude-code`. Third-party skills come from their upstream repos. Our own skills live in the chezmoi-ignored `skills/` tree at the repo root, which follows the `skills/<name>/SKILL.md` convention so `gwenwindflower/dotfiles` is itself a `gh skill` source: `gh skill install gwenwindflower/dotfiles <name> --agent universal --scope user`. Every installed skill therefore carries GitHub metadata and `gh skill update --all` covers the whole corpus with no warnings. Never use the `skills` npm CLI or `rei`. Claude Desktop (Cowork) gets the same tree as the `supermodel-skills` plugin from the `supermodel` marketplace in `.claude-plugin/marketplace.json`; it picks up pushes to `main` when the marketplace is updated in Desktop. Claude Code leaves that plugin disabled since it already loads `~/.claude/skills`.

Editing an own skill: work on the deployed copy in `~/.agents/skills/<name>`, run `skillet save <name>` to copy it back into `skills/<name>` with gh's injected metadata keys stripped, commit, push, then `gh skill update <name>` so the deployed copy's metadata matches `main`. The repo has no tags, and must stay that way: gh resolves an untagged repo to the default branch, but a tag would pin every install to it.

External skills are source material, never shipped, apart from the exceptions named in `skills/upstream.toml`'s header: a spine holds only our own docs and exactly one `SKILL.md`, since harnesses such as Codex hoist any nested `SKILL.md` into a top-level skill. `skills/upstream.toml` groups upstream skills by spine (`[[<spine>.upstream]]`), names the spine-relative `files` each folds into (one entry and one baseline per upstream skill), and records the upstream commit last distilled as its `baseline`. `skillet` (`.utils/skillet.ts`, docs in `.utils/docs/skillet.md`) fetches upstream versions through `gh skill install --dir` into temp dirs, diffs baseline against current, and records new baselines; an agent distills each diff following `context-engineering`'s `upstream-fold.md`. gh resolves a repo with release tags to its latest tag and an untagged repo to its default branch.

gh writes every installed file as 0644, so a skill that ships scripts runs them through `bash`, never by path. `gh skill` records its manifest in the symlinked `~/.agents/.skill-lock.json`; `run_onchange_19-install-agent-skills.sh.tmpl` reconciles `~/.agents/skills` against that manifest: it installs missing skills by exact path and runs `gh skill update <names> --all` only for skills whose installed tree SHA differs from the manifest, so an up-to-date machine makes no network calls. It re-runs when a skill's source, path, or tree SHA changes, never on the timestamps gh bumps. `gh skill` never prunes a removed skill from the manifest, so delete its entry by hand after removing the skill, or the script will keep trying to install it.

#### Mods

Claude Code mods (plugins of function hooks) live in `plugins/<name>/` beside the LSP routers and are listed in the `supermodel` marketplace for others. Locally, `enabledPlugins` disables the marketplace copy and `CLAUDE_CODE_PLUGIN_DIRS` (a `--path` list in `.chezmoitemplates/fish/02-cloud.fish`, one entry per mod folder) loads the repo copies, which every session launched from fish watches and hot-reloads.

A new mod starts where the `plugin-authoring` skill writes it, `~/.claude/dev-mods/<session>/<name>/`, since only that folder hot-reloads within the session that creates it. Once it works, it graduates: copy it to `plugins/<name>/` without `.claude-plugin/types/` (engine-generated per build and gitignored), add the folder to `CLAUDE_CODE_PLUGIN_DIRS` and to the marketplace with its local disable, delete the dev-mods copy so it never loads twice, and run `claude plugin test` and `claude plugin validate` on the new path. A session already working in the repo edits a graduated mod in place. `.utils/itch.ts` builds a scratch repo for trying mods end to end.

### `exact_` dirs: full reconciliation for churn-prone collections

By default chezmoi only adds and updates target files — it never deletes a target file just because the corresponding source file is gone. That's the right default for tool-config dirs that hold a single config file, since other tools may also write into the same target dir. But for our own collections of independently-named *functionality* files (functions, completions, hooks, skills, rules, etc.), it means renamed or deleted source files leave stale ghosts in the target.

The `exact_` directory prefix opts a dir into full reconciliation: on `chezmoi apply`, anything in the target that doesn't exist in source gets deleted. Currently used on:

| Source dir | Target |
| --- | --- |
| `private_dot_config/fish/exact_functions/` | `~/.config/fish/functions/` |
| `private_dot_config/fish/exact_completions/` | `~/.config/fish/completions/` |
| `private_dot_config/fish/exact_conf.d/` | `~/.config/fish/conf.d/` |
| `dot_agents/exact_rules/` | `~/.agents/rules/` generated from `.chezmoitemplates/agents/rules/` |
| `dot_claude/exact_hooks/` | `~/.claude/hooks/` |
| `dot_claude/exact_agents/` | `~/.claude/agents/` |
| `private_dot_config/opencode/exact_agents/` | `~/.config/opencode/agents/` |

**When to add `exact_`:** the dir is a collection of independently-named functionality files (not a single tool's mixed config), source-of-truth lives entirely in this repo, and renames/deletions are routine. **When to skip:** the dir holds a single config file, or an external tool also writes into the target (e.g. `~/.config/yazi/plugins/` is populated by `ya pkg install`, so `exact_` would delete those plugins on every apply).

The prefix is stripped on deploy, so `dot_claude/exact_hooks/` still produces `~/.claude/hooks/` — no other refs need to change when adding it.

`exact_` does not recurse: each directory level reconciles only its own immediate entries, so a subdirectory needs its own `exact_` prefix to have its stale files cleaned up too. A nested collection needs the prefix on each level (`exact_hooks/exact_lib/`) for drifted or renamed files at every depth to be cleaned up.

### Nerd Font icons

Several files contain Nerd Font glyphs (starship.toml, yazi theme.toml, tmux statusline.conf, pane-icon.sh, nvim dashboard-art.lua, kitty.conf, the fish fragments, herdr's heraldr plugin icon conf).

- **Glyphs in the BMP private-use range (U+E000–U+F8FF) are stripped from any text an agent writes.** They can't appear in Edit's old or new text or in Write content, so an Edit touching a line that holds one fails to match or drops the glyph.
- **Edit is safe around them.** When neither side of the replacement contains a BMP glyph, the rest of the file keeps its bytes. Glyphs at U+F0000 and above (the newer `nf-md` icons) survive in agent-written text.
- **To change a line that holds a BMP glyph,** move the existing bytes with a script (`sd`, `sed`) without typing the glyph, or give the user a snippet to apply. Never rewrite these files whole with Write.
- Heraldr's `icons.conf` manifest is hand-edited only. In code such as heraldr's Rust tests, spell glyphs as escapes (`\u{e62b}`), never literals.

### Fish config assembly

`config.fish` is built from numbered fragment templates at apply time:

- **Assembler:** `private_dot_config/fish/config.fish.tmpl` — `{{ template }}` includes each fragment
- **Fragments:** `.chezmoitemplates/fish/*.fish` — 15 numbered files (`00-core-env` through `24-tools`)
- **Dynamic command capture:** `{{ output "command" "args" }}` runs commands during `chezmoi apply` and bakes their output directly into the rendered config.fish, so shell startup pays zero cost for `brew shellenv`, `starship init`, `zoxide init`, `vivid generate`, etc.

Fragment ordering: `00–14` are environment setup (PATH, XDG, editor, git, AI, language toolchains), `20–24` are interactive-only (theme, abbreviations, keybindings, tool config) wrapped in `if status is-interactive`.

### Fish plugins (tackle)

Third-party fish plugins (functions, conf.d, completions, themes from upstream repos) are managed by [`tackle`](https://github.com/gwenwindflower/tackle), a personal, modern fish plugin manager. The manifest at is, by default, co-located with the fish configs at `private_dot_config/fish/tacklebox.yaml`. This manifest lists plugins (managed via `tackle add` and `tackle remove`) as a `repo + pinned SHA + files` object; `tackle sync` reconciles plugin files against the latest HEAD of each repo. Then `chezmoi add` (or `re-add`) to pull the updates into chezmoi.

We initially rolled our own instead of Fisher because Fisher assumes it owns the install dir, but chezmoi is already tracking the content Fisher wants to install or update for existing plugins — even on a new machine — so `fisher update` failed every plugin and then "helpfully" cleared the manifest of any failed installs. To address this tackle is stateless beyond the manifest and idempotent, if HEAD on main has moved for the plugin, it will sync new versions of the files (and add or remove if needed). Users are responsible for tracking these changes wherever they'd prefer. After solving the initial problem it became clear having a more modern, testable tool was useful here, so `tackle` is evolving from there.

Plugin file extraction matches Fisher's: top-level files in `functions/`, `completions/`, `conf.d/` (extension `.fish`) and `themes/` (extension `.theme`). Subdirectories under those are intentionally skipped for the time being.

## Scripts

```text
.chezmoiscripts/
  run_once_before_00-bootstrap.sh.tmpl           # darwin: install Homebrew
  run_once_05-add-taps.sh.tmpl                   # darwin: add Homebrew taps (retry + verify)
  run_once_07-install-mise.sh.tmpl               # linux: install mise via `mise.run` (not in standard apt repos; darwin gets it from brew)
  run_once_09-add-fish-ppa.sh.tmpl                # linux: add the official Fish 4 Ubuntu PPA and install Fish
  run_once_10-install-homebrew-packages.sh.tmpl  # darwin: brew bundle (formulae + casks)
  run_once_10-install-apt-packages.sh.tmpl       # linux: apt install (dpkg-s presence check + upgrade)
  run_once_15-install-global-tools.sh.tmpl       # uv tools (darwin-only)
  run_once_16-install-rust.sh.tmpl                # install stable Rust via rustup
  run_onchange_17-install-cargo-tools.sh.tmpl     # install OS/profile Cargo tools with cargo-binstall
  run_onchange_18-mise-install.sh.tmpl            # `mise install` to materialize node + npm-backend package manager + CLI globals; re-runs on active arch's mise config change
  run_onchange_19-sync-gh-extensions.sh.tmpl      # install/update GitHub CLI extensions (gh-dash); monthly refresh stamp
  run_onchange_19-install-agent-skills.sh.tmpl    # reconcile ~/.agents/skills with the gh skill manifest; re-runs when a skill's source, path, or tree SHA changes
  run_onchange_19-sync-luarocks-tools.sh.tmpl     # darwin: install/update LuaRocks tools (busted, luacheck); monthly refresh stamp
  run_once_20-configure-shell.sh.tmpl            # Fish → /etc/shells, chsh
  run_once_30-yazi-plugins.sh.tmpl               # ya pkg install (yazi plugin sync)
  run_once_31-bat-cache.sh.tmpl                  # Build bat theme cache (after themes deployed)
  run_onchange_40-set-macos-defaults.sh.tmpl     # darwin: default apps per extension + `defaults` prefs from .chezmoidata/macos.yaml; re-runs when that data changes
  run_after_99-materialize-symsource-symlinks.sh.tmpl  # One-shot ephemeral support (gated on CHEZMOI_ONESHOT=1)
```

Scripts are a surface to minimize. Each is an imperative action that can fail. If something can be a file, make it a file. `run_once_` runs once per content hash — on a fresh machine all fire on first apply. `run_onchange_` re-runs when rendered content changes (also fires on first apply since no previous hash → new hash = change).

**Cargo packages:** Every package under the active OS's `cargo` section is installed with `cargo binstall`. Core packages are combined with the active profile's packages. Packy manages Cargo packages on macOS and Linux; `packy upgrade -m cargo` upgrades every installed Cargo package through `cargo-update`.

**macOS defaults:** `.chezmoidata/macos.yaml` maps bundle ids to file extensions and lists `defaults` keys per domain. The script writes extension handlers straight into the Launch Services preferences plist through cfprefsd (`defaults export`/`import`) and restarts `lsd`; that path never shows the per-type consent dialog that `duti` and the `NSWorkspace` API trigger on current macOS, and it handles extensions with only a dynamic UTI (`rs`, `toml`, `go`), which `duti` cannot set at all. Inspect a mapping with `duti -x <ext>`.

**Linux package philosophy:** Linuxbrew is intentionally not used — too heavy for the small-VM Linux use case. System packages are manually curated in `packages.yaml` under `linux.apt.packages`; Fish comes from its official Ubuntu PPA so every supported Linux target runs Fish 4. Mise and direct binary installers cover tools outside apt and Cargo. The apt install script checks `dpkg -s` for each package and only fetches what's missing — fast on Sprites/exe machines with preloaded packages. `packy` does **not** manage apt — apt entries are hand-edited in `packages.yaml`.

**JS/TS tooling (mise + arch-specific npm backend):** Node and the four global npm CLIs (`@agentclientprotocol/claude-agent-acp`, `@aredotna/cli`, `@readwise/cli`, `mintlify`) are installed and pinned by mise. The mise config is split by arch — `~/.config/mise/config.toml` is a symlink whose template picks `symsources/mise/config-{{ .chezmoi.arch }}.toml`.

- **arm64 (Apple Silicon):** `aube` is the npm backend ([jdx/aube](https://github.com/jdx/aube)). Installed and pinned via mise, which routes npm-backend tool installs through aube by default. Aube reads/writes `pnpm-lock.yaml` in place, so projects with a pnpm lockfile (including ones that pin pnpm via `packageManager`) keep working without pnpm on PATH. The two low-traffic CLIs (`@aredotna/cli`, `@readwise/cli`) are exempted from aube's low-download supply-chain gate in `symsources/aube/config.toml` via `allowedUnpopularPackages`.
- **amd64 (Intel):** Aube doesn't ship a darwin-amd64 binary yet, so this config drops `aube` and uses `npm.package_manager = "pnpm"`. pnpm comes from Homebrew (already in `packages.yaml`).

Both configs are materialized on a fresh machine by `run_onchange_18-mise-install.sh.tmpl`, which hashes the arch-specific file and re-runs when it changes. Bun and Deno are unchanged — still Homebrew, still owning their own dirs.

## chezmoi Naming Reference

| Prefix/Suffix | Effect |
| --- | --- |
| `dot_` | Adds leading `.` to target |
| `private_` | Sets 0600/0700 permissions |
| `executable_` | Sets +x permission |
| `exact_` | Dirs only — target is reconciled to match source exactly (deletes anything not in source) |
| `symlink_` | Creates symlink (content = target path) |
| `.tmpl` | Process as Go template before deploying |

These compose freely: `private_dot_config/tmux/executable_pane-icon.sh` → `~/.config/tmux/pane-icon.sh` with 0700 dir + executable file. There are a lot more prefixes, if you need to control some attribute of the target file, there's a good chance there's a prefix to handle it - [you can find them here](https://www.chezmoi.io/reference/source-state-attributes/).

## chezmoi Gotchas

- **`chezmoi add` vs editing source directly:** If you create a new config, either `chezmoi add` it or manually place it in the source tree with correct prefixes. Forgetting `dot_` (or permissions prefixes like `private_`) are the most common mistakes.
- **Template whitespace:** Use `{{-` and `-}}` (with hyphens) to trim surrounding whitespace in templates. Without this, OS-conditional blocks leave blank lines.
- **`.chezmoiignore` is itself a template:** It supports `{{ if }}` blocks for OS-conditional excludes. Syntax errors here silently break everything.
- **Script re-runs:** `run_once_` scripts are tracked by filename + content hash. Renaming a script makes it run again. `run_onchange_` scripts re-run when the content (including template output) changes. Like the file attribute prefixes, these compose freely and there are many more.
- **Symlink targets must be absolute:** Symlink template content should use `{{ .chezmoi.sourceDir }}/...` to produce absolute paths.
- **Order of operations:** Before-scripts → file/symlink updates → after-scripts. Numeric prefixes control ordering within each phase.
- **Never use `.tmpl` as a literal suffix in this tree:** chezmoi renders any `.tmpl` file as a Go template and strips the suffix on deploy. For template-style assets that aren't chezmoi templates (skill scaffolds, workflow stubs, etc.), use `.template`. If you need real templating for those assets, pick a non-Go format like Handlebars or Jinja so it can't collide with chezmoi.

## Commands

### Common tasks

```text
chezmoi diff                    # Preview all pending changes (allowed)
chezmoi apply                   # Apply changes (reviewed; approved only on request)
chezmoi --dry-run --no-pager apply   # Dry run (allowed; flags before the subcommand)
chezmoi cat <template>          # Render a template e.g. config.fish (allowed)
chezmoi data                    # Show all template variables (allowed)
chezmoi managed                 # List all managed files (allowed)
chezmoi manage/unmanage         # Bring an existing file under chezmoi or remove it (user runs)
chezmoi doctor                  # Diagnose setup issues (allowed)
```

### Troubleshooting

```text
chezmoi state delete-bucket --bucket=scriptState   # Reset run_once tracking (user runs)
chezmoi --dry-run --no-pager --verbose apply       # Dry run with detailed output (allowed)
```

## Related Docs

- `docs/agent-config.md` — Semantic contract for Claude Code, Codex, and OpenCode configuration: sandbox access, approval policy, and agent guidance as three separate controls, plus the config surface map per platform and the permission-change loop that ends in `agency` (`.utils/docs/agency.md`). Read before changing any agent's settings
- `docs/capabilities/` — One file per capability domain (workspace, network, development, git, delegation, context, integrations, session, interaction), each with expected behavior, safety boundary, per-platform implementation, and verification. Indexed by `docs/agent-config.md`
- `docs/herdr-app.md` — Herdr desktop app config and modding: what chezmoi tracks, the mod workflow from `~/dev/herdr/mods/`, keys, layouts, themes, and `hc` basics. Read before configuring or modding the app
- `docs/agent-commits.md` — Commit types and the `agents/<sub-scope>` and `<agent name>` scope convention for agent-facing changes
- `.utils/AGENTS.md` — Internal Deno tooling sandbox, with a reference doc per tool under `.utils/docs/`
- `~/.agents/skills/chezmoi/` (source: `skills/chezmoi/`) — Full chezmoi skill with deep reference docs on attributes, templates, scripts, hooks
- [chezmoi documentation](https://www.chezmoi.io) — Official docs, comprehensive reference for all features

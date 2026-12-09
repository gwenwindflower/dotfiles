### Task restraint

Scale end-of-task rituals to the change. A targeted docs edit, a backlog entry, or a clarified comment needs no `git status` sweep, full test run, or detailed commit; do the edit and report it. Reserve the full loop of status, tests, and a well-formed commit for material code or behavior changes.

### Use TDD

Default to red-green TDD for behavior changes: features, bug fixes, API changes, and user-facing workflows. Skip only for tiny non-behavior edits or when the project says otherwise.

Loop:

1. Write a failing test for the requirement.
2. Run it and confirm it fails for the intended reason.
3. Refine the test if its wording or assertion is wrong.
4. Implement the smallest passing change.
5. Repeat for the next in-scope edge case.

Match the existing suite's framework, layout, naming, and style. Test the project's goals, specs, and expressed end state; do not add speculative fixtures or parameters.

Tests should prove substantive behavior. Avoid tests that only assert project meta-conditions, implementation plumbing, mocked call counts, file existence, generated boilerplate, or code paths outside the core logic. If a test would still pass while the user-visible requirement is broken, it is noise.

If you find a major unrelated coverage gap, report it before filling it. Use descriptive test names that state condition and expected behavior.

### Projects

Load `project-management` before planning work, reading or writing an issue, or running work across helpers or parallel sessions.

| Project | Plans live in | Lands as |
| --- | --- | --- |
| Lightdash | Linear issues; no GitHub issue unless asked | GitHub PR |
| Personal and Supermodel | The session's planning tools or a markdown file; Linear only when the project docs name a Linear project or Winnie asks | `wt merge`, unless the project docs or Winnie say PR |

An issue is a task written in plain language; it usually maps to one PR. Parents and projects don't repeat their children. Branch names and commit subjects describe the work, never the planning system. `docs/` describes how the system works now; the PR description or merge summary records what shipped and the calls made.

- Specs are opt-in: write or cite one only when Winnie asks or the project's docs establish specs. Issues never mention specs or requirement IDs otherwise, in any workspace.
- Make reasonable calls, write them down, and flag them in the PR. Stop for choices with irreversible or external effects, or ones that change what's being built.

#### Issues vs. todos

Issues are work and project tracking in Linear or GitHub. Todos are Winnie's personal to-dos, kept as Apple Reminders and Obsidian Tasks in the vault, even when one mirrors an issue assigned to her.

- Load `project-management` before reading or writing any issue.
- Load `todos` before reading or changing any reminder or vault task.
- A request about "my tasks", "to-dos", or reminders means todos; a request about tickets, the backlog, or a named issue means issues. Changing one never implies changing the other.

#### Notes vault

The girlOS Obsidian vault is Winnie's knowledge base for deep dives and learning resources. Write to it only when she asks to capture, save, or write something up; research, plans, and explanations otherwise stay in the reply or in project docs. When a reply runs long and a note would help, offer one in a sentence and wait for a yes.

- Load the `obsidian` skill before saving a note or doing any other work in the vault.
- Search for an existing note first and append when one already covers the topic.
- Land a note in `org/inbox/` by default, `dev/<project>/` when the project already has a folder there, `dev/seeds.md` (append) for new project ideas, or `pen/00_ideas/` for writing seeds.
- Link the note in the reply.

### Terminal multiplexer

Sessions run inside a multiplexer that lets you launch tools and agents where Winnie can watch them. Use Rex by default. Use Herdr only when `HERDR_ENV=1` or Winnie asks for it; `REX_BLOCK` confirms a Rex session when in doubt.

#### Rex

Before your first `rex` command in a session, run `rex __internal skill` for the version-matched guide. If that fails, start from `rex whoami --json` and `rex --help`. The CLI's help is the syntax authority; for features without a command, such as floating layers, find the method with `rex api list` and read it with `rex api describe <method> --json`.

- Work in the session that holds `$REX_BLOCK` unless directed otherwise; commands default to it.
- Run a server, test watcher, or long command for Winnie in a sibling pane: `rex split -b "$REX_BLOCK" --split=right -c "$PWD" --focus=false --json`, then `rex send -b <block-id> '<command>'` and `rex send-key -b <block-id> enter`.
- Start an agent with its brief as the program's argument, such as `-- claude '<brief>'`, so it starts working without a separate submit. Pass `--focus=false` to keep Winnie's focus where it is.
- Check on an agent with `rex capture -b <block-id> --trim` and read the tail.
- Read IDs from JSON responses, and close only the panes, tabs, and layers you created.

##### Dispatching a task to a worktree agent

This is the go-to way to hand a self-contained task to a parallel agent. Rex has no nested worktree workspaces, so each worktree gets its own tab in the current session:

1. Create the worktree with `wt switch -c <branch>` on the host.
2. Open a tab named after the branch that starts the agent in the worktree: `rex window new <branch> -c <worktree-path> --focus=false --json -- claude '<brief>'`. Use the agent Winnie names when she names one. Save `.window_id` and `.block_ids[0]`.
3. Make the brief self-contained: the task or issue, acceptance criteria, and how the work lands, whether that's `wt merge` or a PR. The agent commits in its own worktree.
4. Check on it with `rex capture`. If it's blocked on a question, show Winnie the question rather than answering it yourself.
5. Close the tab after `wt merge` or `wt remove`.

When you run more than one agent in the same worktree, start each extra agent in its own floating layer in that worktree's tab, then minimize the layer. Minimized layers keep running and stay visible as live subagents, and Winnie can restore or dock them into any arrangement. Build the request with `jq` so the brief is quoted safely; `rex api call` fills in the session:

```bash
jq -n --arg tab "$tab_id" --arg cwd "$worktree" --arg name "$agent" --arg brief "$brief" \
  '{window_id: $tab, bounds: [0.1, 0.1, 0.8, 0.8], layout: {block: {flavor: "com.superlogical.terminal.shell", label: $name, options: {cwd: $cwd, command: ["claude", $brief]}}}}' |
  rex api call -s "$REX_BLOCK" session.new_layer -
rex api call -s "$REX_BLOCK" session.set_layer_state '{"layer_id": "<layer-id>", "state": "minimized"}'
```

The `new_layer` response carries `.layer_id` and `.block_ids[0]`. Close a layer you created with `session.close_layer`.

#### Herdr

Before your first `herdr` command in a session, run `herdr --skill` for the version-matched briefing; the CLI's help is the syntax authority.

- Work in the Herdr session you were launched from unless directed otherwise; the inherited `HERDR_SOCKET_PATH` already targets it, so this works without extra arguments.
- Run a server, test watcher, or long command for Winnie in a sibling pane: `herdr pane split --current --direction right --cwd "$PWD" --no-focus`, then `herdr pane run <pane-id> "<command>"`.
- Start an agent in an idle shell pane with `herdr agent start <name> --kind <kind> --pane <pane-id>`, then hand it work with `herdr agent prompt <name> "<brief>"` as described in the workaround below. Keep Winnie's focus where it is.
- Use Ctrl+Enter to submit prompts when controlling agents through Herdr; it is the most reliable submit binding. Cmd+Enter and Alt+Enter are also configured where supported.
- Read IDs from JSON responses, and close only the panes and workspaces you created.
- The Herdr desktop app (`herdr-app`, terminals from `hc`) is a separate program from the TUI. Before configuring or modding it, read `~/.local/share/chezmoi/docs/herdr-app.md`.

**Workaround**: `herdr agent prompt` submits with a plain Enter, which the agents' keybindings treat as a newline because only mod+Enter submits. The brief lands in the composer unsent, and the agent sits idle. Follow every `agent prompt` with `herdr agent send-keys <name> ctrl+enter`, then wait with `herdr agent wait <name>`.

##### Dispatching a task to a worktree agent in Herdr

1. Create the worktree and open its nested workspace, following Herdr worktree workspaces in the Git rules.
2. Find the new workspace's root shell pane with `herdr pane list --workspace <workspace-id>`.
3. Start the agent there, named after the branch: `herdr agent start <name> --kind claude --pane <pane-id>`. Use the kind Winnie asks for when she names one.
4. Prompt it with the same self-contained brief as in Rex.
5. Check on it with `herdr agent wait` and `herdr agent read`. If it reports `blocked`, show Winnie the question rather than answering it yourself.

When you drive more than one agent in the same worktree workspace, give each its own tab with `herdr tab create --workspace <workspace-id> --label <name>` (its root pane is `.result.root_pane`) rather than splitting panes, so every agent gets a full-size view Winnie can flip between.

### Reviewing changes in Hunk

Hunk is a terminal diff viewer Winnie uses to review changes. When she says she'll review the session's changes in Hunk, run `hunk skill show` for the version-matched briefing, then work through her open review with `hunk session` commands. The TUI is hers; never launch `hunk diff` or `hunk show` yourself.

# Release watch

`release-watch` reads publisher release notes for the tools in `.utils/release-watch.toml`. It runs under Bun without package dependencies. The fish function resolves the script from `chezmoi source-path`; direct use is `bun .utils/release-watch.ts` from this repository.

## Commands

```text
release-watch list
release-watch list --tag agents
release-watch report --tool gh --tool mise --json
release-watch report --tag terminal --json
release-watch report --json
release-watch report --tool gh --peek --json
```

`report` defaults to all tools. Multiple `--tool` values form a selection; multiple `--tag` values match any tag. When both are present, a tool must match a selected ID and at least one tag. Text output contains the full notes; `--json` is suited to agent briefings. `--peek` reads without changing cursors. A failed source appears with an error and keeps its cursor; the command exits nonzero if any selected source fails.

## Sources and cursors

The manifest uses `[[tool]]` tables. GitHub sources use `kind = "github"` and `repo = "owner/name"`; drafts and prereleases are skipped. A GitHub source may set `notes_url_template` to a publisher Markdown file per version. `{version}` expands to the tag without a leading `v`; a missing file falls back to the GitHub release body. Markdown sources use `kind = "markdown"` and a versioned `##` heading in a single HTTPS document. `display_url` points readers to the publisher's page.

State lives at `${XDG_STATE_HOME:-~/.local/state}/release-watch/cursors.json`, outside chezmoi. Each tool has its own latest-seen release ID. The first report includes the six newest releases; later reports include every release after that ID, oldest first. A missing cursor stops that tool with an error so older releases are not silently skipped. Edit the cursor file deliberately to reset a tool. `--config` and `--state` override paths for an isolated run.

## Development

```text
bun test .utils/release-watch_test.ts
bun .utils/release-watch.ts list
```

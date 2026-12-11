# .utils — Internal Tooling Sandbox

Prototyping ground for small utilities that support dotfiles maintenance. Tools
here are chezmoi-ignored — they never deploy to the home directory. Anything
that matures into a proper project graduates to its own repo.

## Stack

- **Runtime:** Bun for new tools, using native APIs and built-in parsers where they fit. Existing Deno tools keep their current runtime until migrated deliberately.
- **CLI framework:** Start with a standalone script and direct argument parsing. Add a framework when the command surface warrants it.
- **Tests:** Colocate as `<tool>_test.ts`. Run Bun suites with `bun test <tool>_test.ts`; existing Deno suites use `deno task test:<tool>`.
- **Tasks:** Register repeated Bun commands only when direct invocation becomes cumbersome. Existing Deno tasks remain in `deno.json`.

## Conventions

- One file per tool unless complexity demands splitting
- Bun shebangs use `#!/usr/bin/env bun`; Deno tools retain their minimal-permission shebangs.
- Glob inputs should work (tools process multiple files by default)
- Three output modes when applicable: **fix** (write in-place), **check** (lint,
  exit 1 on issues), **dry-run** (stdout preview)
- Helpful errors: show the file path, line number, and what went wrong
- **Export pure functions, guard `main()`** with `if (import.meta.main) { main(); }` so the tool is importable from tests.

## Testing

Existing Deno tests live alongside each tool as `<tool>_test.ts`. Their pattern:

1. Each tool exports its pure functions (parsing, transforming, validation)
2. The test file imports those functions and asserts behavior with `Deno.test` +
   `@std/assert`
3. A per-tool task in `deno.json` (`test:<tool>`) runs that suite with the right
   permissions
4. The top-level `test` task runs `scripts/test.ts`, a custom runner that
   auto-discovers every `test:*` task and reports across all suites with a
   compact / verbose / plain output mode

```text
deno task test              # all suites, compact (spinner + progress bar)
deno task test -v           # full deno test output per suite
deno task test tables       # filter to suites with "tables" in label
deno task test:tables       # run a single suite directly
```

For a Deno tool, create `<tool>_test.ts` and add a `test:<tool>` task to `deno.json` with the minimum permissions it needs. The runner picks it up automatically. For a Bun tool, use `bun:test` in `<tool>_test.ts` and run the suite directly.

`scripts/test.ts` is the canonical copy of the runner the `deno` skill ships as
`skills/deno/assets/test.ts`. Improve it here, then copy it over the skill
asset.

## Current Tools

One reference doc per tool in `.utils/docs/` — load only what's relevant to the task:

- `agency.md` — probe the Codex sandbox profile and execution rules declared in `agency.toml`
- `fix-md-tables.md` — markdown table spacing fixer
- `generate-logo.md` — text-to-SVG with per-glyph `<path>` for animation
- `git-wash.md` — back up, classify, and delete SHA-verified remote branch targets
- `herdr-agent-picker.md` — Gum-based agent/model launcher and local plugin evolution boundary
- `itch.md` — throwaway git repo with a bare origin and sibling worktrees, for testing mods and git tooling
- `lscolors-to-toml.md` — `$LS_COLORS` → yazi TOML rules
- `packy.md` — declaratively manage `.chezmoidata/packages.yaml` (formula/cask/tap/cargo/uv)
- `provision-repo.md` — reconcile GitHub labels + Discussion categories for a Supermodel Labs repo
- `scrape-github-stars.md` — scrape curated GitHub star lists via agent-browser
- `skillet.md` — diff upstream skills against distilled baselines, save deployed skill edits
- `sprite-bootstrap.md` — bootstrap a fresh Fly.io Sprite from the dotfiles repo
- `termshot.md` — styled termframe SVG/PNG capture with configurable backgrounds
- `release-watch.md` — tracked release notes and per-tool cursors

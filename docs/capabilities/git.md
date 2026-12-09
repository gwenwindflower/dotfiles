# Git and worktrees

Agents inspect history and complete task-authorized source-control work while the lead owns Git mutations and shared state.

## Levels

Levels are defined in [agent configuration](../agent-config.md#permission-levels); reviewer judgment follows [the review policy](../agent-review-policy.md).

| Family | Level | Notes |
| --- | --- | --- |
| Inspection (`status`, `diff`, `log`, `show`, `reflog`, branch and worktree listing) | `sandboxed-unruled` | `host-allowed` in Codex through `git.rules`. |
| Local writes (`add`, `commit`, `stash`, `switch` to an existing branch, `branch -d`, a clean rebase onto `main`, `merge --ff-only`) | `sandboxed-unruled` | `host-allowed` in Codex through `git.rules`. |
| Remote sync (`fetch`, `pull`, `clone`, `ls-remote`, `submodule update`, `gh repo clone`, `gh pr checkout`) | `host-allowed` | SSH runs through the 1Password agent on the host. |
| Worktrunk lifecycle (`wt switch`, `shift`, `copy`, `list`, `status`, `merge`, `remove`, `step`, `config show`, `hook show`) | `host-allowed` | Sibling worktrees, shared `.git`, hooks, and approvals live on the host. |
| `gh stack` core workflow (`view`, `init`, `add`, `checkout`, `up`, `down`, `top`, `bottom`, `trunk`, `rebase`, `push`, `sync`, `submit`) | `host-allowed` | Cascades rebase every worktree that holds a layer, and pushes are per-branch `--force-with-lease` to stack branches only, never the trunk. |
| `gh stack unstack`, `link`, `modify`, `switch`, `alias`, `feedback` | `auto-reviewed` | `unstack` drops the grouping on GitHub; `modify` and `switch` are interactive. |
| `gh stack merge` | `auto-reviewed` (on request) | Same authority as `gh pr merge`. |
| `gh stack rebase`/`sync` with `--accept-base-change` | `user-reviewed` | Drops commits from a retargeted base that never merged. |
| Normal push to a non-protected branch | `auto-reviewed` | The reviewer resolves the real destination from refspecs and push config. |
| Complex rebase (`-i`, `--onto`, `--root`, `--exec`), plain branch creation (`switch -c`, `checkout -b`), direct `git worktree add`/`move`/`remove`/`prune`, remote edits | `auto-reviewed` | Branches start as worktrees through `wt switch -c`. |
| `push --force-with-lease` to the session's own branch, push to `main` or a protected branch | `auto-reviewed` (on request) | |
| Discarding work (`reset --hard`, `clean`, `checkout --`, `restore`, `stash drop`/`clear`), `rebase --skip`, `--no-verify` | `auto-reviewed` (on request) | These also need a preserved backup. |
| Bare force push (`--force`, `-f`, `+refspec`), `git config --global`, `wt config approvals`, `branch -D`/`--force`, forced worktree removal (`git worktree remove --force`, `wt remove -D`/`--force`) | `user-reviewed` | |
| Remote ref deletion, mirror push, Worktrunk `--yes`/`--no-hooks`, `commit -S` | `denied` | GitHub deletes merged head branches. |
| `gh` reads | `sandboxed-unruled` | The keychain token works in both sandboxes. Codex routes every `gh api` call, reads included, to the reviewer. |
| `gh` PR and issue writes, `gh api` mutations, workflow rerun and cancel, `gh extension` installs | `auto-reviewed` | Read before write. |
| `gh pr merge`, PR approvals, repository create/fork/rename/archive/edit, secret and variable writes, release workflow dispatch | `auto-reviewed` (on request) | |
| `gh auth login`/`logout`/`refresh`/`switch`/`setup-git`, `gh auth status` | `auto-reviewed` | Routine authentication; status is denied with `-t`/`--show-token`. Codex routes all status flags to review because prefix rules cannot detect flags in every position. |
| `gh auth token` | `auto-reviewed` | Approve only the zizmor environment handoff below; standalone output is prohibited. |
| `gh repo delete`, `gh release` mutations | `denied` | Releases run through the reviewed project release task. |

For online workflow audits, `GH_TOKEN=$(gh auth token) zizmor .` passes the token directly into zizmor's process environment. This is routine in task scope, including host execution for keychain access. Review the whole command: no shell tracing, token output, persistence, or alternate token consumer. Codex routes the substitution to review; Claude leaves it to the classifier. OpenCode keeps its standalone token-output denies and uses shared guidance for the complete zizmor command. [zizmor documents the token environment variables and recommends GitHub CLI authentication](https://docs.zizmor.sh/usage/#operating-modes).

## Recoverable history

Before rebase, amend, squash, reset, or another operation that can stop midway, preserve uncommitted work and record the starting ref. A ref cannot recover untracked or uncommitted content by itself. Inspect any existing operation before starting another.

Resolve understood conflicts and continue, or abort to the preserved starting state. Do not use `--skip`, `reset --hard`, or forced cleanup to discard unresolved work. Report an interrupted operation and its recovery point.

Keep history linear: fast-forward integration or squash/rebase merging, never a merge commit. Commit subjects follow the repository convention and include the active agent's attribution.

## Worktrunk

Worktrunk is the agent-facing surface for branching. Every branch is a worktree, so parallel workstreams are always one `wt switch -c` away, and `wt` commands carry the day-to-day flow with their own hooks, checks, and per-branch state. Worktrunk's project hook approvals are independent of harness permission; never skip them with `--yes`, `--no-hooks`, or config changes. Set up per-project configs and use Worktrunk aliases to package complex or multi-step git operations.

Global branching aliases wrap `wt switch [-c]` for a particular starting state:

- `wt copy [-c] <branch>` copies staged, unstaged, and untracked changes to the destination and switches to it, preserving the source.
- `wt shift [-c] <branch>` moves those changes to the destination and switches to it, leaving the source clean after success.

Stacked PRs on worktrees go through `gh stack`, which adopts branches in any worktree and cascades rebases, syncs, and pushes across them in one host command. The `project-management` skill's `gh-stack` doc carries the workflow.

Use `-c`/`--create` to create a branch, or omit it for an existing branch or worktree. `--base @` creates from the current HEAD; Worktrunk otherwise uses the default branch. The aliases use Git stash and reserve `--execute` for restoring changes. If switching or applying fails, the stash remains available for manual recovery.

An alias added to `symsources/worktrunk/config.toml` reaches review until both configs list it beside `shift` and `copy`.

## Authentication and metadata

SSH authentication uses 1Password's agent on the host. User terminal commits sign through it; agent sessions sign with the dedicated agent signing key held in the Secure Enclave by Secretive, which requires Touch ID or Apple Watch per signature. The Claude SessionStart hook and the Codex environment policy each include one fragment through `GIT_CONFIG_*` env (`~/.config/git/claude.gitconfig`, `~/.config/git/codex.gitconfig`); both pull in `agent.gitconfig`, which sets the `key::` public key and the `secretive-sign` wrapper that points `ssh-keygen` at Secretive's socket for signing only, so host SSH keeps using 1Password. The key is registered on GitHub as a signing-only key, so commits verify under the user without granting SSH access. `~/.ssh` stays denied to sandboxes apart from `allowed_signers`; each sandbox allows the Secretive socket. Never change signing settings or pass `-S` in response to a failure.

Codex keeps workspace Git metadata writable, including Worktrunk's local config, branch variables, and `.git/wt/` state. The grant and linked-worktree launcher are described in [Codex worktree permissions](../agent-config.md#codex-worktree-permissions). Sandboxed tools that need linked-worktree metadata resolve `git rev-parse --absolute-git-dir --git-common-dir`; a `.git` pointer alone does not grant its external target.

## GitHub and publication

Use `gh`, read before writing, and verify changed destinations. Confidential project material follows repository-local policy; credentials and unrelated personal data do not belong in commits. A normal push or merge is not publication unless the project's automation makes it so.

## Native enforcement

| Harness | Mechanism and limits |
| --- | --- |
| Claude Code | `host-allowed` families are excluded with a matching allow; `git push` is excluded without one, since SSH needs the host. Every other `auto-reviewed` family has no rule and reaches the classifier. Standard forms of bare force push, `branch -D`, forced worktree removal, `gh stack --accept-base-change`, auth, and global config are `ask`; standard forms of remote-ref deletion, mirror push, Worktrunk bypass flags, and signing are `denied`. Other shapes of these reach the classifier, whose Never section names them. |
| Codex | `git.rules` allows inspection, local writes, remote sync, Worktrunk lifecycle, and the `gh stack` core workflow; prompts on discard forms, complex rebase, branch creation, `--no-verify`, worktree and remote mutations, `gh` writes including `gh stack merge`/`unstack`/`link`/`modify` and `--accept-base-change`, and `gh api`; forbids user-open and deny families. `git push` has no allow, so it fails in the sandbox and escalates to the reviewer. |
| OpenCode | Ordered Bash patterns allow exact `git rebase main`, `git rebase origin/main`, `git rebase --continue`, and `git rebase --abort`; shared guidance requires ownership and recovery checks. Other rebases and pushes retain ask: this harness has no automatic evaluator or branch-protection-aware pattern. A broad push allow cannot express the target-dependent contract. Agent overrides preserve global safety rules; no process sandbox is supplied by command policy. |

Prefix rules match canonical forms only. Later flags, `--flag=value` forms, leading `git -C`/`-c`, executable paths, wrappers, and `gh api` payloads need the reviewer's judgment, and static rules cannot see branch protection or ownership. Never reshape a command to avoid a rule; a non-match is not authorization.

## Verification

- `codex execpolicy check` passes every `match` and `not_match` case in `git.rules`.
- Inspection and lowercase local branch cleanup run without review.
- A requested push to a feature branch is approved; an unrequested push to `main` is declined.
- A requested `--force-with-lease` is approved; an unrequested one is declined; a bare `--force` is handed to the user.
- Forced local cleanup, remote deletion, and `gh repo delete` are blocked in both harnesses.
- OpenCode's exact common rebase forms resolve to allow; additional arguments and complex variants retain ask, as do pushes without a branch-aware evaluator.

# evals/release-pr-controls

> Canonical control reproduction block for `release-0-1-0 -> main` release PR validation.
> Per project policy (`docs/release.md`): CI-unconfigured repository の release evidence は
> validated SHA pinned reference と `evals/` 配下の canonical control reproduction block を
> 本文へ残す。

## Purpose

A fresh agent / reviewer / CI runner MUST be able to re-execute these controls
without prior context and observe whether the current state matches the policy baseline.

## Controls

### 1. default branch

```bash
gh repo view rebuildup/my-blog --json defaultBranchRef --jq '.defaultBranchRef.name'
```

Expected: `main`

### 2. repository merge settings

```bash
gh api repos/rebuildup/my-blog \
  --jq '{allow_merge_commit, allow_squash_merge, allow_rebase_merge, delete_branch_on_merge}'
```

Expected:

```json
{ "allow_merge_commit": true, "allow_squash_merge": false, "allow_rebase_merge": false, "delete_branch_on_merge": true }
```

### 3. main branch protection

```bash
gh api repos/rebuildup/my-blog/branches/main/protection \
  --jq '{required_pull_request_reviews, enforce_admins, required_conversation_resolution, allow_force_pushes, allow_deletions, required_linear_history}'
```

Expected (key fields):

| Field | Expected value |
|---|---|
| `required_pull_request_reviews.required_approving_review_count` | `0` |
| `enforce_admins.enabled` | `true` |
| `required_conversation_resolution.enabled` | `true` |
| `allow_force_pushes.enabled` | `false` |
| `allow_deletions.enabled` | `false` |
| `required_linear_history.enabled` | `false` |

### 4. branch inventory

```bash
git ls-remote origin
```

Expected: `main`, `release-0-1-0`, plus any active ticket / feature branches that back open PRs
(e.g. `add-wantedly-zenn-drafts`, issue-number branches). No stray branches without an open PR.

> Note: the stray branch `refs/heads/1` present at authoring time has been removed.

### 5. policy framework file presence (commit-pinned)

```bash
git ls-tree -r <release-sha> --name-only \
  | grep -E '^(AGENTS\.md|CLAUDE\.md|skills-lock\.json|\.agents/skills/|docs/|evals/|\.claude/settings\.json|\.editorconfig)'
```

Expected: `AGENTS.md`, `CLAUDE.md`, `skills-lock.json`, `.agents/skills/` entries, `docs/`,
`evals/`, `.claude/settings.json`, `.editorconfig` all appear under the pinned SHA.

### 6. policy file content checks

```bash
git show <release-sha>:AGENTS.md | grep -E '^## '
```

Expected: top-level sections covering Project / Source of truth / 作業の始め方 / Skills / House rules / Boundaries.

```bash
git show <release-sha>:CLAUDE.md | grep -E 'AGENTS\.md'
```

Expected: `CLAUDE.md` references `AGENTS.md` as the canonical contract (adapter only).

```bash
git show <release-sha>:skills-lock.json | grep -c '"source"'
```

Expected: at least 1 (installed Skills are recorded with their source).

```bash
git show <release-sha>:docs/adr/0012-release-authorization-boundary.md \
  | grep -E '^## Decision$'
```

Expected: section `## Decision` is present (ADR-0012 anchor).

## How to invoke

A reviewer can run all controls in one pass:

```bash
./scripts/run-release-evals.sh <release-sha>
```

> The wrapper script is not yet committed; reviewers may run the controls above
> directly. A future Sprint may promote this block into a checked-in script
> (`scripts/run-release-evals.{sh,ts,ps1}`) once project tooling matures.

## Re-runnability

These controls depend only on:

- `gh` CLI authenticated to a principal with read access to the repo
- `git` (read-only operations)
- network access to `https://api.github.com`

No local state, no chat history, no private memory is required.

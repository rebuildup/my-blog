# Development

> branch / commit / agent rules for local development.

## Default branch & merge policy

- default branch: **`main`**
- PR merge method: **`merge`** (merge commit のみ)
  - `allow_merge_commit=true` / `allow_squash_merge=false` / `allow_rebase_merge=false` / `delete_branch_on_merge=true`
- direct push to `main`: 禁止
- direct web edit on `main`: 禁止

## Branch model

```
main                          (protected, no direct push)
└── release-<major>-<minor>-<patch>     (active release line)
    └── <issue-number>                  (ticket branch)
```

- `release-x-y-z` が **active release line**。
- ticket branch名は **Issue番号だけ**（例: `6`）。`release-x-y-z` から分岐し、PRのbaseも `release-x-y-z`。
- 依存のあるticketはimmediate predecessorのticket branchをbaseにstackできる。stack維持にmerge commit semanticsを保証できない場合はpredecessor merge後の通常ticket workflowへ縮退する（詳細は `.agents/skills/github-delivery/SKILL.md`）。

## Commit / publication rules

- commit は **小さく・意味単位で・頻繁に**。
- commit messageは `<work-prefix>: <ごく短いtitle>`（house rule、`AGENTS.md` 参照）。
- 最初のmeaningful commit後はすぐremoteへpushし、remote head SHA一致を確認した直後にPRを作成する。
- remote publication / PR mutationの権限がない実行環境では、first meaningful commit後ただちに権限を持つactorへhandoffし、publish + Draft PR作成完了まで追加実装を進めない。

## Agent運用

- 通常は単独agentで作業する。複数worker / Supervisorへの委譲は現時点で未導入（必要になった時点で `.agents/skills/skill-selection/SKILL.md` に従い orchestration 系Skillを評価・導入する）。
- 委譲を行う場合の分解・immutable snapshot / result・並列化の規約は、導入したSkill側を正本とする。
- 中断からの復旧は会話履歴ではなく Issue / PR / branch / checkpoint から行う（`.agents/skills/agent-recovery/SKILL.md`、`docs/troubleshooting.md`）。

## AI agent config: project-local

project-local AI agent設定を **原則** とし、host-level installを **禁止**:

- 禁止するhost-level installスコープ:
  - `~/.claude/` 配下へのproject固有設定の複製
  - `.agents/skills/` のSkillを `~/.claude/skills/` 等へ置く運用
- Skills導入: `bunx skills add <source> --skill <name> --copy`（Bun不在時 `npx skills`）。`--global` は使わない。
- 導入したSkillのfileとroot `skills-lock.json`を両方commitする。

## Skills

導入済み一覧と担当は `AGENTS.md` の能力表が正本。追加・更新・採否は `.agents/skills/skill-selection/SKILL.md` に従う。

## Tooling

- JS/TS package managerは **Bun**（`bunx` 優先）。Node.js fallbackは `npx`。
- 自動化 / migration / validation scriptは **TS / JS / shell / PowerShell** のみ。**新しい `.py` scriptを追加しない**。
- このrepoにはbuild / test / lintのentry pointと `scripts/` は現時点で存在しない。記事変更の確認は `README.md` のschemaとの整合、release evidenceは `evals/` のcontrol blockで行う。

## Conventions

- ファイル名・ディレクトリ: kebab-case（記事ディレクトリは `YYYY-MM-DD-<slug>` 形式、`README.md` 参照）
- `article.md`: frontmatterを持たない純粋なMarkdown。メタデータは `meta.yaml`
- Markdown文書: `.editorconfig` の規約に従う

## Recovery from agent / session loss

- canonical recovery pathは **fresh agentがdurable repo stateからreconstruct**。
- native session resumeは **高速経路** でありcanonicalではない。
- recovery時のminimum verification:
  - current branchとremote head SHAの一致
  - `release-x-y-z` branch tipの整合
  - `gh pr list --state all` でactive PR確認
  - Issue dependency graphとopen PRの対応

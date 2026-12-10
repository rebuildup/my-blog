# AGENTS.md

> このrepositoryのAI agent / 開発者向け **root contract（dispatcher）**。
> 毎回読まれる前提で短く保ち、詳細ruleの正本は `.agents/skills/` のSkillと `docs/` に置く。
> このfileを他の文書へ全文コピーしない。

## Project

- `my-blog`: Qiita / Zenn / note.com 等複数プラットフォームへ同時公開する記事を一元管理するrepository。
- 成果物: `articles/YYYY-MM-DD-<slug>/{article.md, meta.yaml, images/}`。1記事 = 1ディレクトリ。schemaと命名規則は `README.md` が正本。
- 個人サイト（TanStack Start / Astro 等）がsubmodule等で取り込むconsumer。各投稿プラットフォームもconsumerであり、`articles/` がcanonical source。
- 現時点でコード・build・test・CI・secretは存在しない。主成果物は記事（Markdown + YAML）とdocs。

## Source of truth（GitHub-only）

- released source state: `main`（branch protection有効、直接push禁止）
- active release line: `release-x-y-z`（現在 `release-0-1-0`）
- durable work / acceptance / dependency: **GitHub Issues**（native dependency metadata）
- review / validation evidence: **GitHub PRs** と `evals/` のcontrol reproduction block
- release planning / health: GitHub Milestones / Issues / committed records
- **外部control plane・mirror・二重正本を使わない**（Linear等の外部planning systemはnon-canonical。過去の言及は履歴としてのみ扱う）
- secret value: 現状このrepoはsecretを使わない。必要になった場合のSoTはInfisical（`docs/security.md`）

## 作業の始め方

1. GitHub Issueでscopeとacceptanceを確認する（top-level durable workはIssue）
2. `release-x-y-z` から **Issue番号だけのbranch** を切る（例: `git switch -c 6 origin/release-0-1-0`）
3. 最初のmeaningful commit後すぐpushし、base=`release-x-y-z` のPRを作成する
4. readiness / quality gateを満たしたらReady for reviewへ遷移し、landing・Issue close・安全なbranch削除まで進める
5. `release-x-y-z -> main` のrelease PR mergeだけは **userの明示承認** が必要。agentはready-to-mergeで停止する

詳細は `.agents/skills/github-delivery/SKILL.md`、`docs/development.md`、`docs/release.md`、`docs/adr/0012-release-authorization-boundary.md`。

## Validation

- build / test / lintのentry pointは存在しない（コードを持たないrepo）。
- 記事追加・変更時は `README.md` のschemaと `meta.yaml` の整合を確認する。
- release PRのevidenceは `evals/release-pr-controls.md` のcontrol blockをvalidated SHAに対して再実行して確認する。
- docs変更時はREADME / AGENTS.md / docs / evals間の矛盾がないか確認する。

## Skills（能力ごとの担当）

導入済みSkillは `.agents/skills/<name>/SKILL.md`、採用証跡は `skills-lock.json`。
source: `rebuildup/aude-skills` v0.17.0、`rebuildup/writing-skills` main@15b4c08。更新・追加は `.agents/skills/skill-selection/SKILL.md` に従い、project-localへ `--copy` で導入してfileとlockを両方commitする。

| 能力 | 担当Skill | 使う場面 |
|---|---|---|
| delivery | `.agents/skills/github-delivery/SKILL.md` | Issue / branch / PR / release lifecycle |
| recovery | `.agents/skills/agent-recovery/SKILL.md` | 中断からの復旧。会話履歴ではなくIssue / PR / branch / checkpointから再開する |
| decisions | `.agents/skills/engineering-decisions/SKILL.md` | 実装判断の優先順位、userへ返す判断の境界 |
| interaction | `.agents/skills/interaction-discipline/SKILL.md` | userとのやりとり、質問の絞り方、blockerの見せ方 |
| onboarding docs | `.agents/skills/onboarding/SKILL.md` | contributor向けdocsの初期化・更新（配置契約は同Skill §2） |
| skill選定 | `.agents/skills/skill-selection/SKILL.md` | Skillの追加・更新・採否の判定とlock記録 |
| 全体品質 | `.agents/skills/system-quality/SKILL.md` | 成果物の要求保存・全体整合・改善比較 |
| code命名 | `.agents/skills/code-naming/SKILL.md` | コード・scriptを追加・変更する場合の責務・命名（現状コードなし。system-qualityの依存として導入） |
| prose | `.agents/skills/writing-discipline/SKILL.md` | README / docs / ADR / Issue / PR / commit / 記事本文など残る文章を書く前に必ず読む |
| 日本語文体 | `.agents/skills/natural-japanese/SKILL.md` | 日本語の文章（記事・docs）の推敲。writing-disciplineの上に重ねる |

外部packのrouter Skillは導入しない。見送った候補の理由は本fileではなく決定記録（Issue / ADR）に残す。

## House rules

- 言語: source code（identifier・comment・logを含む）とcommit messageは英語。internal documentation・Issue・PR・review discussionは日本語。localization resourceと記事本文は公開先の言語に従う。
- commit messageの形式: `<work-prefix>: <ごく短いtitle>`
- JavaScript / TypeScriptのpackage managerはBun。具体的な非互換がある場合だけ別のものを使う。
- text searchは `rg` / `rg --files`
- 新しいscriptを `.py` で追加しない。projectの言語かshellを使う。
- 新しいcontainer definitionは `Containerfile`
- project固有のruleを、global設定・home directory・agentの私的memoryにだけ置かない。repositoryに残す。
- 一時的な調査・検証artifactは `.tmp/` 以下に限定する（gitignore済み）。

## Docs map

- `README.md` — 記事schema・命名規則・公開workflowの正本
- `docs/architecture.md` — 全体構成・data flow・権限境界
- `docs/development.md` — branch / commit / agent運用の詳細
- `docs/release.md` — release PR workflow / version bump / merge authorization
- `docs/security.md` — secret・security方針
- `docs/troubleshooting.md` — 障害と復旧
- `docs/adr/` — 長期的な設計判断（ADR-0012: release authorization boundary）
- `evals/` — CI未構成repo向けのvalidation control reproduction

## Boundaries

- `main` への直接push・直接web edit・force push・削除は禁止。`release-* -> main` 以外の経路で `main` を更新しない。
- PR merge methodはmerge commitのみ（squash / rebase merge禁止）。
- 外部control plane・secret値・認証情報をrepository・Issue・PR・checkpointへ書かない。
- GUI・実機を伴う作業はこのrepoには存在しない。将来GUIを持つ変更を行う場合は、実行経路の選定と承認境界を別途定義してから行う。

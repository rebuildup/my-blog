# Architecture

> durable architectural overview. data flow / non-negotiable boundaries.
> agent運用の詳細は `AGENTS.md` と `docs/development.md` を参照。

## High-level shape

```
+------------------------------+
|  my-blog repository (main)   |
+------------------------------+
              |
              |  git submodule (将来)
              v
+------------------------------+
|  Personal site (TanStack     |
|  Start / Astro / etc.)       |
+------------------------------+
              |
              | 同期 publish (manual / CI 将来)
              v
+------------------------------+      +-----------+      +-----------+
| Qiita                       |      | Zenn      |      | note.com  |
+------------------------------+      +-----------+      +-----------+
```

source of truth は **repository の `articles/`**。
各プラットフォームは **consumer** で canonical ではない。

## Repo layout

```
my-blog/
├── README.md                # 記事 schema / 運用規約 (既存)
├── AGENTS.md                # AI agent / 開発者向け root contract (dispatcher)
├── CLAUDE.md                # AGENTS.md へのadapter
├── skills-lock.json         # 導入済みSkillの採用証跡
├── .gitignore
├── articles/                # 記事の canonical home
│   └── YYYY-MM-DD-<slug>/
│       ├── article.md       # 純粋な Markdown 本文
│       ├── meta.yaml        # 記事 metadata + platform publish state
│       └── images/          # 記事で使う画像
├── docs/                    # durable reader-facing docs
│   ├── architecture.md
│   ├── development.md
│   ├── release.md
│   ├── security.md
│   ├── troubleshooting.md
│   └── adr/
├── .agents/skills/          # project-local Agent Skills (--copy導入、lockと対でcommit)
├── .claude/                 # project-local AI agent config (harness adapter)
│   └── settings.json
└── evals/                   # validation control reproduction
```

`scripts/` やbuild成果物のdirectoryは現時点で存在しない。必要になった時点で所有機能の隣またはnative位置へ置く（配置契約: `.agents/skills/onboarding/SKILL.md` §2）。

## Multi-agent runtime (optional・現時点で未導入)

以下は複数agentへ作業を委譲する場合に適用するmodel。現時点ではorchestration系Skillを導入しておらず、通常は単独agentで作業する。委譲を導入する場合は `.agents/skills/skill-selection/SKILL.md` でSkillを評価・導入したうえで本節を有効化する。

### Roles

- **Root Coordinator**
  - durable branch remote publication / Draft PR lifecycle coordination
  - logs / status / preview routing
  - durable branch identity / expected Draft PR identity 管理
- **Worker**
  - implementation / refactor / test / migration / generation / runtime verification
  - **独立 mutable environment** 必須 (自分の worktree / branch / container)

### Handoff rule

remote publication / PR mutation 権限がない Worker は:

1. first meaningful commit を打つ。
2. **ただちに** Coordinator へ handoff (追加 implementation は Coordinator が publish + remote head SHA 確認 + Draft PR 作成を完了するまで停止)。
3. Coordinator は publish 完了 + SHA 確認 + Draft PR 作成後に Worker へ resume 信号を送る。

### Authority boundaries

| Decision | Authority |
|---|---|
| `release-x-y-z -> main` PR merge | **user only** (ADR-0012) |
| non-release branch force push / reset | Worker (own branch のみ) |
| Issue close / status transition | Worker (assignee) または Coordinator |
| label / reviewer / CODEOWNERS 編集 | Coordinator / user |
| branch protection / repo settings | user only |
| secret rotation / Infisical project 変更 | user only |

### Execution environment isolation

Worker は少なくとも以下を **独立 mutable 環境** で扱う:

- working tree (branch / worktree)
- dependency install (`node_modules` 等)
- local port (preview / dev server)
- `.env` / secret injection

同一 environment を Worker 間で共有しない。

## Data flow

```
article.md  ──►  meta.yaml  ──►  publish.<platform>.{published,url,published_at}
                                ──►  status: draft | published | archived
```

- `article.md` は純粋 Markdown で platform 固有 syntax を持たない。
- `meta.yaml` の `publish.<platform>` セクションが platform 別の canonical 公開状態。
- frontmatter / SSG 固有の形式変換は **取り込み側** (個人サイト) で行う。

## Versioning

- 通常 sprint = minor bump。
- 1 sprint = 1 target semantic version (`release-<major>-<minor>-<patch>` branch)。
- production cut は major bump。
- patch bump は hotfix / typo / 微調整のみ。

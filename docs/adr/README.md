# Architecture Decision Records

長期的な設計判断とその理由を記録する場所。通常の実装判断は Issue / PR に残し、ここには後から「なぜこうなっているか」を辿る必要がある決定だけを置く。

## 規約

- ファイル名: `NNNN-<slug>.md`（例: `0012-release-authorization-boundary.md`）
- 番号は連番。既存ADRの番号は変更しない
- 各ADRは `Status` / `Date` / `Context` / `Decision` / `Consequences` の構成を基本とする（`0012-release-authorization-boundary.md` を雛形として参照）
- 決定を覆す場合は旧ADRを削除せず、新しいADRでsupersedeを記録する

## 現在のADR

- `0012-release-authorization-boundary.md` — `release-x-y-z -> main` PR mergeの明示承認境界

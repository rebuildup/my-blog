# 第4記事の移管記録

- 原稿: 2026-12-09のチャット「統合原稿・最終調整版」（本人承認済み）。本文を再執筆せず、採用した2点のMarkdown画像参照のみ追加。
- カバー: 2026-12-10に本人が選択・添付した story4-cover.webp（以前のv10 PNGではない）。
- 第2章: 承認済み第8版（wantedly-story4-tone/02-externalization-layer.png）。guardの検証に関する考察直後。
- 第3章: 承認済みトーン調整版（wantedly-story4-tone/03-tastile-responsibility.png）。「利用者が表現するべきものは、それらの情報を用いて何を実現したいのかという意思になります。」の直後。
- Aulymo、MultiSlicer、ASTの仕組みを示す図は本人判断により不採用。旧カバー候補も掲載しない。
- 公開状態はdraft。各プラットフォームへの投稿およびmy-web同期は本移管の対象外。

## 原ファイルの照合

| 格納先 | SHA-256 | Git blob SHA |
| --- | --- | --- |
| images/cover.webp | 05d654992c1d76125dd4fca70ccdbd9870dd3dab43e8695076c5095f7d3a7369 | a4088df9a6d043ee5d6050af24484edc1125f6f9 |
| images/externalization-layer.png | 1be7d01790788f8ac73b996a9e721ff19083e88e0765b424e2dad68f6fa4eca4 | 8b2e13bbb0a7ee623dd17653b44022743a972aa5 |
| images/tastile-responsibility.png | 5c1435e68c0d3ee4da0faa9e03e7852d3a39f71288341e295a18f2a342245075 | f046beff3489dc7665ec75cb49fab71fb4822049 |

3点とも元ファイルから生成したGit blob SHAと転送後のblob SHAが一致。本文はチャットに表示された確定版から転記し、画像参照2行以外の改稿なし。チャット原稿自体の機械可読な原本ファイルは存在しないため、独立した原稿SHA比較は未実施。

## 図版の編集・再描画

採用した第2・第3章のSVG正本と、テキストをアウトライン化したSVGを `images/source/` に収録する。掲載用PNGは元ファイルのまま維持し、再描画は同ディレクトリの `render.sh` で実施できる。カバーは本人選定のWebPをそのまま収録し、旧SVG候補で代用しない。

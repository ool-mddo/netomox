# gem の作成とリリース

netomox と topolint は、同じ workflow と手順で gem を作ってリリースする。
**手順や workflow を変えるときは、[topolint](https://github.com/ool-mddo/topolint) にも同じ変更を入れる。**

## 版と公開

`.github/workflows/packages.yaml` は、ブランチへの push に `lib/netomox/version.rb` の変更が含まれると動く。
テストと lint が通ると、次のとおり GitHub Packages (`ool-mddo`) に gem を登録する。

| 段階 | ブランチ | 版 | 公開 |
|---|---|---|---|
| 開発と動作確認 | `vX.Y.Z-dev` (名前にスラッシュを使わない) | `X.Y.Z.pre1`、`X.Y.Z.pre2` … | push するたびに公開 |
| 開発ブランチで正式版にする | 同上 | `X.Y.Z` | 公開しない |
| リリース | `main` へのマージ | `X.Y.Z` | 公開 |

- **公開した版は上書きできない。** 直すときは版を上げる。
- プレリリース版は、版を明示した利用側だけに入る (`>=` の指定では選ばれない)。
- `version.rb` を変えない push (workflow や文書だけの変更) と、タグの push では公開しない。

## 手順

1. `vX.Y.Z-dev` ブランチで開発し、`version.rb` を `X.Y.Z.pre1` にして push する。
2. 利用側で版を明示して動作を確認する (例: `gem 'netomox', 'X.Y.Z.pre1'`)。直すたびに `pre2`、`pre3` と上げる。
3. 確認できたら、`version.rb` を `X.Y.Z` にして Pull Request (`Release vX.Y.Z`) を `main` にマージする。マージで公開される。
4. `main` の先頭にタグ `vX.Y.Z` を付け、GitHub のリリースを作る。
5. 利用側の版の指定を `X.Y.Z` に更新する。

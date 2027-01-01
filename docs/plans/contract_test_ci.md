# Plan: CI に topolint の契約テストを追加する

(状態: 承認済み (2027-01-01)。D1〜D3 はすべて推奨案。実施済み、8章)

参照: topolint の [schema_followups](https://github.com/ool-mddo/topolint/blob/main/docs/todo/schema_followups.md) T1。

## 1. 目的

netomox が読み書きする属性と、topolint の YANG (`mddo-topology`) のずれを、netomox の CI で検出する。
現状は topolint 側の CI でしか検出できず、netomox に属性を追加しても netomox の CI は通る。

## 2. 方針

netomox の CI で topolint を checkout し、topolint の `contract/` を、その commit の netomox に対して実行する。

- 契約テストは topolint に置いたままにする (YANG と一緒に管理する)。netomox には複製しない。
- netomox の `Gemfile` / gemspec に topolint を追加しない。
- 両リポジトリは public で、netomox は path 参照なので、GitHub Packages の認証は使わない。

## 3. 確認済みの事項 (2027-01-01、手元の Ruby 3.4.12 で実行)

| 確認 | 結果 |
|---|---|
| topolint `v0.2.0-dev` の契約テスト × netomox `v0.16-dev` | 24 件成功 |
| topolint `main` の契約テスト × netomox `v0.16-dev` | 1 件失敗 (`bgp_spec.rb` のキーの一致) |
| netomox のコピーの `MddoL3StaticRoute` にダミーのキーを追加 | 3 件失敗 |

この表の実行時点では CI 上での実行は未確認 (8章で確認)。

## 4. 変更内容

### 4.1 CI の job

netomox の既存の job は Ruby 3.0 で、topolint は 3.4 以上が必要なので、別の job にする (既存の test / lint は変えない)。

```yaml
  contract:
    runs-on: ubuntu-latest
    # same base image as topolint and netomox-exp
    container: ruby:3.4.12-slim
    permissions:
      contents: read
    steps:
      # git: needed before checkout, and by gemspec of netomox (`git ls-files`)
      - name: Install packages
        run: |
          apt-get update
          apt-get install -y --no-install-recommends build-essential git libyang3-tools

      - name: checkout
        uses: actions/checkout@v4
        with:
          path: netomox

      # NOTE: update `ref` together with the schema of topolint
      - name: checkout topolint
        uses: actions/checkout@v4
        with:
          repository: ool-mddo/topolint
          ref: v0.2.0-dev
          path: topolint

      - name: Run contract tests
        working-directory: topolint
        run: |
          git config --global --add safe.directory "$GITHUB_WORKSPACE/netomox"
          bundle install
          bundle exec rspec contract
```

`netomox/` と `topolint/` を並べるので、topolint の `NETOMOX_PATH` の既定値 (`../netomox`) がそのまま使える。
置くファイルは D2 で決まる。

### 4.2 属性を追加・変更するときの流れ

1. netomox の開発ブランチに push する (契約テストは失敗する)。
2. topolint の開発ブランチで YANG と契約テストを更新し、topolint の CI の netomox の `ref` を netomox の開発ブランチにする。
3. netomox の `contract` job の `ref` を topolint の開発ブランチにして、成功を確認する。

### 4.3 文書

| 文書 | 内容 |
|---|---|
| netomox `CLAUDE.md` | 属性を追加するときは topolint も更新する (4.2) |
| netomox、topolint の `docs/release.md` (共通の手順) | 相手の `ref` の更新時期、正式版のマージ前の確認 (D1、D2) |
| topolint `docs/todo/schema_followups.md` | T1 を完了にする (手動実行の注記を消す) |

### 4.4 検出できないもの

契約テストが見るのは、主にキーの一致と、用意したデータの往復。値の変換の不具合 (`"+10"` が 10 になる、など) と、
netomox が生の Hash で保持する `firewall.pair` の中のキーのずれは検出できない。

## 5. 決定事項 (すべて案 A)

### D1: topolint の `ref`

| 案 | 長所 | 短所 |
|---|---|---|
| **A (推奨): 開発中は開発ブランチ、リリース後はタグ** | topolint の netomox の `ref` と同じ運用。何を使ったかが commit に残る | 切り替えの作業が要る |
| B: 常に `main` | 切り替えが不要 | 属性の追加中は、topolint がマージされるまで失敗する。今は `main` で失敗する (3章) |

相互に参照するので順序に注意する。[topolint#3](https://github.com/ool-mddo/topolint/pull/3) はマージ前に netomox の
`v0.16.1` タグを参照するため、netomox が先にリリースされる。その時点では topolint の `v0.2.0` タグがないので、
netomox は `ref: v0.2.0-dev` のままマージする。topolint の開発ブランチはマージ後に自動削除され、その後の checkout は
失敗するので、**topolint のリリース後、netomox の次の開発ブランチの最初に `ref` を `v0.2.0` にする**。

### D2: 契約テストの失敗で gem の公開を止めるか

`packages.yaml` は `test.yaml` を呼び、成功した場合だけ公開する。

| 案 | 長所 | 短所 |
|---|---|---|
| **A (推奨): 別ファイル `contract.yaml` (止めない)** | 属性の追加中も prerelease を公開できる。`packages.yaml` と公開の手順を変えない | ずれたまま正式版を公開できる。`docs/release.md` に「マージ前に `contract` の成功を確認する」を入れて補う |
| B: `test.yaml` に job を足す (止める) | ずれた状態では公開されない | 4.2 の順序では、topolint が追いつくまで公開できない。`packages.yaml` は `version.rb` の変更でしか起動しないので、`ref` を直しただけでは再実行されない |

### D3: 入れる時期

| 案 | 内容 |
|---|---|
| **A (推奨): 現在の `v0.16-dev` ([netomox#20](https://github.com/ool-mddo/netomox/pull/20))** | `version.rb` を変えなければ gem は公開されない。0.16.1 のマージ前から検出できる |
| B: 0.16.1 のリリース後 | PR の内容を増やさない |

## 6. 手順 (D1〜D3 が推奨案の場合)

1. netomox `v0.16-dev` に `.github/workflows/contract.yaml` (`on: push`) を追加する。
2. push して `contract` job の成功を確認する。
3. 一時ブランチでダミーのキーを追加して push し、`contract` job の失敗を確認する (確認後に削除する。`version.rb` は変えない)。
4. 文書を更新する (4.3)。topolint の変更は `v0.2.0-dev` に入れる。

## 7. 完了条件

- netomox の CI で契約テストが成功する。
- ダミーのキーの追加で失敗する。
- 既存の test / lint / 公開の動作が変わらない。

## 8. 実施結果 (2027-01-01)

- `contract.yaml` を `v0.16-dev` に追加して push した (`0a79cd5`)。`contract` job と既存の test / lint は成功。
- 一時ブランチ `contract-ci-check` でダミーのキーを追加して push し、`contract` job が 3 件失敗することを確認した。
  gem の公開は起動していない。確認後にブランチを削除した。
- 文書を更新した (4.3)。topolint の変更は `v0.2.0-dev`。

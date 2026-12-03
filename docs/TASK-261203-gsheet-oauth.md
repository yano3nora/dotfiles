261203 `gsheet` を OAuth のログイン方式で復活させる
===

## asis

- `gsheet` は TASK-261019 で廃止した。理由は「Google Sheets connector で読み書きできる」だった
- connector は、書き込むセルの値を Agent が本文に書き起こす。ファイルを渡す口が無い
- 何百行もの値を写す作業では、token が量に比例して増え、書き写しの誤りも混ざる
    - 例: Excel から 1,500 行の台本を spreadsheet へ写す作業で、connector では現実的でなかった
- 旧 `gsheet` はサービスアカウントの鍵で認可していた。spreadsheet ごとに共有が要り、運用が面倒だった
- 旧 `gsheet` は body を curl の引数で渡していた。大きな values は引数の長さ上限を超える

## tobe

- `gsheet` を、ファイルで値を渡す CLI として復活させる
    - 大きな書き込みは `gsheet set <id> <range> @<file>`。数セルの手編集と読むだけの作業は connector
- 認可は本人の OAuth にする。`gsheet login` でログインし、token は自動で更新する
    - spreadsheet ごとの共有が要らない。編集履歴は本人の名前で残る
    - ブラウザで許可した後、アドレスバーの URL を端末に貼る方式にする
    - 理由: Google のデバイスコード方式は Sheets のスコープを許可しない。Windows の git bash には受け口を立てる nc が無い
- 設定と token の置き場、エラーの案内は `m365xl` に合わせる
- body は stdin で curl に渡す

## todo

- [x] submodule: 削除の commit `fdb0aac` を revert して `skills/gsheet/` を戻す
- [x] submodule: `scripts/gsheet` の認可を OAuth のログイン方式へ書き換える
- [x] submodule: body を stdin で渡す。Authorization header と token endpoint の値は 600 の一時ファイルで渡す
- [x] submodule: SKILL.md の description と使い分けを、ファイルで渡す用途が先に読まれる形にする
- [x] submodule: README.md を OAuth のセットアップ手順で書き直す
- [x] dotfiles: `ai/README.md`, `bin/README.md`, `windows/README.md` に gsheet の記述を戻す
- [x] `dots link` で symlink を張る
- [x] `@<file>` の中身を bash の変数で処理しない。m365xl も同じく直す
    - 理由: bash 3.2 の `${var//...}` は、日本語を含む数百 KB の文字列で終わらなかった
- [x] 人間: GCP で OAuth クライアントを作り、`~/.config/gsheet/config.json` を書く。手順は submodule の `skills/gsheet/README.md`
- [x] 人間: `gsheet login` でログインする
- [ ] 人間: `~/.claude/settings.json` の `excludedCommands` に `"gsheet *"` を足す
- [ ] 人間: GCP 側でサービスアカウント `claude` と鍵が残っていれば消す
- [ ] 人間: submodule を commit / push し、dotfiles 側も commit する

## testcases

- [x] `/bin/bash -n` で構文が通る
- [x] 設定が無いとき、置き場と手順を案内して止まる
- [x] 未ログインのとき、`gsheet login` を案内して止まる
- [x] 貼られた URL から code と state を取り出せる。`%2F` を戻せる。error を拾える
- [x] PKCE の verifier が 64 字、challenge が 43 字になる
- [x] token endpoint へ送る一時ファイルが、`$(...)` の中で作っても残らない
- [x] 改行を含む値を、curl の設定ファイルに書かずに弾く
- [x] Codex のレビューを受けた。一時ファイルの後始末と、値の検証を直した。並列実行の競合は既知の制限として README に書いた
- [x] `gsheet login` から `gsheet meta` まで通る
- [x] `@<file>` で 1,524 行 × 16 列、約 500KB を書き込める。読み直して全セルが一致した

## notes

- Brewfile の `gcloud-cli` は戻さない。理由: OAuth クライアントは Google Cloud のコンソールの画面で作れる
- OAuth 同意画面は、GCP の組織が無いので「外部」で作り、審査に出さずに本番へ公開する
    - 理由: テスト中のままだと、refresh token が 7 日で失効する
    - ログイン時に「確認されていないアプリ」の警告が出る。自分のアプリなので進めてよい
- Desktop アプリの client secret は、Google の扱いでは秘密ではない。それでも公開 repo には書かない

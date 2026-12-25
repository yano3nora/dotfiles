# ai

## Overview

AI coding agent 向けの個人用グローバル設定を管理する。

Managed files:

- `AGENTS.md` -> `~/.claude/CLAUDE.md` (Claude Code) / `~/.codex/AGENTS.md` (Codex) / `~/.gemini/AGENTS.md` (Antigravity CLI)
- `GEMINI.md` -> `~/.gemini/GEMINI.md` (Antigravity CLI)
- `hunk` 同梱の `hunk-review` skill -> `~/.claude/skills/hunk-review` / `~/.codex/skills/hunk-review`。`hunk skill path` を mise の `latest` 経由で張る
- `~/git/yano3nora/skills/skills/*/` -> `~/.claude/skills/*` / `~/.codex/skills/*`。別 repo [yano3nora/skills](https://github.com/yano3nora/skills) の clone
    - `~/git/yano3nora/skills/skills/*/scripts/*` -> `~/.local/bin/*`

## skills (clone)

skills は別 repo の [yano3nora/skills](https://github.com/yano3nora/skills) に置く。
`~/git/yano3nora/skills` に clone し、`dots link` がその clone から symlink を張る。
張る元の一覧は `bin/dots` の `SKILLS_REPOS`。

- submodule にしない。理由: 版を固定すると、skill を直すたびに dotfiles の commit が要る
- clone が無いと、`dots link` と `dots project` が clone のコマンドを案内する
- 取り込める repo は `skills/<name>/SKILL.md` の layout に限る。違う layout の repo は fork して合わせる
- 同名の skill と同名の script は `SKILLS_REPOS` の順で先勝ち。後のものは `dots link` が警告して skip する
- 他人の repo を `SKILLS_REPOS` に足すことは、その repo の SKILL.md と scripts を信頼する行為。`git pull` の前に diff を見る
- 汎用で公開できる skill は `yano3nora/skills` に置く。社内文脈を含む skill は社内 repo に置き、`yano3nora/skills` を参照する
- 配布先は `git clone` → `./install.sh` → skill ごとの README。自分の環境は `dots link` の symlink で clone に追従する
- 更新: clone で `git pull`。skill を足したときと消したときは `dots link` も実行する。消えた skill の link は `dots link` が片づける
- chrome-connect も `skills` に置く。CLI の起動は `mise exec node@24 npm:chrome-devtools-mcp@latest` で揃え、`bin/chrome-devtools` と同じ Node 固定にする

project 固有の `AGENTS.md` / `CLAUDE.md` は `project/` テンプレートの管轄で、ここでは扱わない。

## Getting Started

```sh
dots link
```

## Setup / Basic Usage

個人の口調・アドバイザーとしての姿勢・成果物出力ルールなど、ツール横断で効かせたい指示をここに書く。
Agent 固有の設定形式や機能差はそれぞれのファイルに閉じる。

## Antigravity CLI (`agy`)

人間との対話、進行、文書作成を `agy` に任せる。開発は Claude、レビューは Codex に任せる。

- `agy` は `~/.gemini/AGENTS.md` と `~/.gemini/GEMINI.md` を両方読む。`GEMINI.md` に `AGENTS.md` の内容を写さない
- 分担は `GEMINI.md` だけに書く。理由: `AGENTS.md` は Claude と Codex も読むので、互いに依頼し合うおそれがある
- 依頼は `claude-tab` と `codex-tab` で行う。人間は、同じ Rex session のタブで経緯を読み、直接話せる
    - 人間が入力している間に `agy` が送ると、文が混ざる。直接話すときは、送らないよう `agy` に先に伝える
    - Codex は read-only で動く
    - 人間が Codex のタブで直接話したときは、Codex が答え終わるまで `agy` に送らせない。理由: `codex-tab` は人間の入力を検知できない
- model は `/model` で Gemini Neon を選ぶ
- `~/.gemini/antigravity-cli/settings.json` は repo 管理しない
- skill は link しない。工程の skill は Claude が使う

## Codex CLI

`~/.codex/config.toml` は repo 管理しない。理由: project の trust、TUI 状態、MCP 登録を Codex 自身が書き戻す。
model は TUI で選ぶ。次の 4 キーだけ手動で維持する:

```toml
sandbox_mode = "workspace-write"
approval_policy = "on-request"
approvals_reviewer = "auto_review"
personality = "none"
```

- `approval_policy = "on-request"`: 承認を減らす。既定の `untrusted` は信頼済み以外のコマンドで毎回聞いてくる
- `approvals_reviewer = "auto_review"`: 残った承認を先に自動レビューへ回す
- 分割管理は見送り。Codex に include は無く、system 層 `/etc/codex/config.toml` か profile v2 (`-p`) しか手が無い。4 キーなら手書きで足りる

## Claude Code Plugins

導入済み plugin の記録。settings 自体 (`~/.claude/settings.json`) は機微情報が乗りやすいため symlink 管理せず、ここに導入手順と使い方を残して別環境で再現する。

### chrome-devtools-mcp (試用中)

Chrome を DevTools protocol 経由で Claude Code から操作・デバッグする MCP server + skills (a11y-debugging, memory-leak-debugging, debug-optimize-lcp など)。ブラウザ実機での動作確認・性能調査を Agent に任せられるのが嬉しさ。

構成: **plugin は使わない**。MCP server は user scope、CLI は `bin/chrome-devtools`、skills は local clone からの symlink で入れる。

- MCP server も CLI も `mise exec node@24 npm:chrome-devtools-mcp@latest --` で起動し、Node を project に委ねない。理由: plugin 内蔵の server 定義 (`npx chrome-devtools-mcp`) と mise の npm shim は PATH の node で動くため、`.node-version` が 18 以下の project では SyntaxError で即死する (1.9.0 は Node 20.19+ 必須)。plugin は server 定義を差し替えられない ([#1232](https://github.com/ChromeDevTools/chrome-devtools-mcp/issues/1232)) ので plugin ごとやめた
- 本体 `npm:chrome-devtools-mcp` は初回の `mise exec` が自動 install する。更新は自動ではない
- 本体も `chrome-devtools` という同名コマンドを持つ。mise は installed な tool に shim を作り、`mise activate` は shims を PATH に残す。そのまま同名 shim があると `bin/chrome-devtools` より先に拾われる
- 対策は `mise/mac.toml` の `shims.exclude = ["chrome-devtools"]`。この名前だけ shim を作らせない。設定を変えたら `mise reshim` で既存 shim が消える。確認は `which -a chrome-devtools` が `~/.local/bin` だけになること
- 本体を mise の config (global / project) で active にもしない。理由: active な tool の実 bin dir は `~/.local/bin` より前に出るので、exclude しても `bin/chrome-devtools` が負ける
- skills は upstream の clone (`~/git/ChromeDevTools/chrome-devtools-mcp/skills/*`) を `dots link` で `~/.claude/skills` に張る。clone 側の skill 増減に追従する。`chrome-devtools-cli` skill が叩く `chrome-devtools` は `bin/chrome-devtools` に解決される
- clone は `--depth 1` で submodule なし (~16MB)。upstream が `devtools-frontend` を submodule 化しており、marketplace 経由の clone は 120s で timeout する ([#2829](https://github.com/ChromeDevTools/chrome-devtools-mcp/issues/2829))
    - #2829 は closed だが未解決。修正 PR [#2835](https://github.com/ChromeDevTools/chrome-devtools-mcp/pull/2835) は `npm run prepare` の sparse checkout 化と `.gitmodules` の `fetchRecurseSubmodules = false` のみ
    - Claude Code の marketplace clone は `git clone --depth 1 --recurse-submodules --shallow-submodules`。`fetchRecurseSubmodules` は fetch 用の設定で、この経路には効かない。nested submodule (chromium.googlesource.com) まで落ちる
    - 実測 (2026-09-29, Claude Code 2.1.284): 222s / 2.9GB。GitHub source への切り替えは upstream が submodule なし branch などを用意するまで見送る

```sh
git clone --depth 1 https://github.com/ChromeDevTools/chrome-devtools-mcp.git ~/git/ChromeDevTools/chrome-devtools-mcp
dots link
claude mcp add --scope user chrome-devtools -- mise exec node@24 npm:chrome-devtools-mcp@latest -- chrome-devtools-mcp
```

- 更新: `mise install npm:chrome-devtools-mcp@latest && git -C ~/git/ChromeDevTools/chrome-devtools-mcp pull && dots link` (server / CLI / skills の 3 つ)
- 旧構成 (plugin + mise global) からの移行: `claude plugin disable chrome-devtools-mcp@chrome-devtools-plugins` してから上記を実行する。marketplace `chrome-devtools-plugins` は不要になるので remove してよい
- リスク: MCP server は接続中の Chrome の cookie・ログイン済みセッション・ページ内容へアクセスできる。下記 autoConnect で実ブラウザへ繋ぐ場合はこれを許容していることを自覚して使う
- `dots mcp on/off` の対象外。理由: あれは会社リソースへの経路 (http) を一括で開閉する仕組みで、この server はローカル完結

運用方針: user scope の server は autoConnect なし = 毎回独立した Chrome インスタンスを起動する構成にし、実ブラウザ接続 (autoConnect) は project 単位で opt-in する。ログイン済み実ブラウザへの接続を全 project へ開放しないための opt-in でもある。

autoConnect の設定手順 (Chrome 144+ が必要):

1. Chrome で `chrome://inspect/#remote-debugging` を開き、リモートデバッグを有効にする
2. project 直下の `.mcp.json` に `--autoConnect` 付きで server を定義する (Node の固定も同様に必要)

```json
{
  "mcpServers": {
    "chrome-devtools": {
      "command": "mise",
      "args": ["exec", "node@24", "npm:chrome-devtools-mcp@latest", "--", "chrome-devtools-mcp", "--autoConnect"]
    }
  }
}
```

この repo では user scope の server (autoConnect なし) と同名の二重定義になる (`/mcp` で確認できる)。project scope が優先されるので実害はない。

## MCP Servers / claude.ai Connectors (`dots mcp`)

Slack / Notion / Google Drive (claude.ai connectors) や Figma (remote MCP) など会社リソースへ届く経路は、普段は全部 off にしておき、調査フェーズだけ一括で on にする。理由は 2 つ:

- セキュリティ: 開発中に外部リソースへ届く経路を常設しない
- `@` 補完はファイル名の列挙に限定したい。常設すると remote リソースが同じ補完に並んでノイズになる

```sh
dots mcp        # 状態表示
dots mcp on     # claude.ai connectors を有効化 + ai/mcp.json の server を claude (user scope) / codex (global) に登録
dots mcp off    # 全部 off
```

- 定義は `mcp.json` (Claude の `.mcp.json` 形式、http のみ)。増やしたいときはここに足す
- connectors は `~/.claude/settings.json` の `disableClaudeAiConnectors` で一括 off (個別制御はできない)
- **off は Claude Code のセッションを全部閉じてから実行すること**。起動中のセッションが `~/.claude.json` へ自身の設定状態を書き戻すため、起動したまま remove しても即復活する。on / off どちらも反映には Claude Code の再起動が要る
- OAuth: codex は `codex mcp add` の時点でブラウザが開く。claude はセッション内の `/mcp` か `claude mcp login <name>` で行う
- chrome-devtools plugin はローカル開発用なので対象外

## Claude Code Sandbox 除外 (`excludedCommands`)

`codex` は Claude Code の sandbox 内では起動に失敗する。
`codex-tab` は sandbox の外の Rex server に接続する。
`m365xl` は sandbox 内では Microsoft への通信を拒否される。
`gsheet` は sandbox 内では `googleapis.com` への通信を拒否される。
`~/.claude/settings.json` は repo 管理しないので、次を手動で維持する:

```json
{
  "sandbox": {
    "excludedCommands": ["codex *", "codex-tab *", "m365xl *", "gsheet *"]
  }
}
```

- 一致はコマンド文字列全体が `codex …` や `m365xl …`、`gsheet …` のときだけ。`cd` / パイプ / `&&` / リダイレクトで包むと sandbox 内で起動して失敗する
- `dangerouslyDisableSandbox` は採らない。理由: auto mode の classifier に止められる

## Claude Code 待ち状態の通知音 (`hooks`)

Claude が入力待ちになったら macOS のシステム音を鳴らす。対象は応答完了 (`Stop`) と権限・質問待ち (`Notification`)。
`~/.claude/settings.json` は repo 管理しないので、次を手動で維持する:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "afplay /System/Library/Sounds/Purr.aiff &"
          }
        ]
      }
    ],
    "Notification": [
      {
        "matcher": "permission_prompt|elicitation_dialog",
        "hooks": [
          {
            "type": "command",
            "command": "afplay /System/Library/Sounds/Purr.aiff &"
          }
        ]
      }
    ]
  }
}
```

- Ghostty の bell は使わない。理由: bell は他コマンドでも鳴り、Claude の待ち状態だけを狙えない
- 末尾の `&` で afplay を待たない。hook は同期実行なので、無いと次の処理が音の分だけ遅れる
- `Notification` の matcher で `idle_prompt` は外す。理由: `Stop` の 60 秒後に二重で鳴る
- 音は `/System/Library/Sounds/*.aiff` から選ぶ。確認は `afplay /System/Library/Sounds/Glass.aiff`
- 反映には Claude Code の再起動が要る

## Trouble Shooting

反映されない場合は symlink を確認する:

```sh
readlink ~/.codex/AGENTS.md
readlink ~/.claude/CLAUDE.md
readlink ~/.gemini/AGENTS.md
readlink ~/.gemini/GEMINI.md
```

## My Recommendation

企業名・製品名・機密情報を書かないこと。個人のグローバル指示は公開 repo に載る前提で書く。

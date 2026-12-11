dotfiles
===
> https://github.com/topics/dotfiles

macOS 用の個人 dotfiles。

# Structure
```txt
.
├ ai/                  … AI coding agent 向けの個人用グローバル設定
├ bin/                 … 個人用コマンド / dotfiles 管理コマンド
├ Brewfile             … Homebrew の入口 (GUI アプリ / フォント / build 依存の重い CLI)
├ coda/                … Coda 設定
├ gistan/              … gistan 設定
├ git/                 … Git global config
├ gh/                  … GitHub CLI 設定と拡張一覧
├ ghostty/             … Ghostty 設定
├ lazygit/             … LazyGit 設定
├ leaf/                … leaf 設定
├ macos/               … macOS 側の設定メモ (defaults / launchctl / ショートカット)
├ mise/                … global mise 設定
├ project/             … 新規 project 用テンプレート
├ rex/                 … Rex 設定
├ vscode/              … VSCode 設定
├ windows/             … Windows サブ機の設定 (コピー script / gitconfig / mise / レジストリメモ)
└ zsh/                 … zsh 設定
```

# Depends
- macOS (Intel / Apple Silicon)
- zsh
- Homebrew
- mise 2026+

# Development
## Getting Started
```sh
# zsh plugin (p10k など) と ai/skills/yano3nora は git submodule なので --recurse-submodules 必須
git clone --recurse-submodules git@github.com:yano3nora/dotfiles.git ~/git/yano3nora/dotfiles
cd ~/git/yano3nora/dotfiles

# GUI apps / fonts / brew-managed CLIs
brew bundle

# setup symlinks with backup
./bin/dots link

# setup tools
mise install
dots doctor

# reload shell
reload

# macOS 側の設定は macos/README.md を上から流す
```

`dots link` が作る主なリンク:

- `~/.config/dotfiles` -> this repository
- `git/gitconfig` -> `~/.gitconfig`
- `git/gitignore_global` -> `~/.gitignore_global`
- `git/hooks/pre-commit` -> この repo の `.git/hooks/pre-commit` (gitleaks)
- `~/.zshrc` -> `zsh/zshrc`
- `~/.p10k.zsh` -> `zsh/p10k.zsh`
- `~/.config/mise/config.toml` -> `mise/mac.toml`
- `~/.config/coda/config.toml` -> `coda/config.toml`
- `~/.config/coda/bindings.json` -> `coda/bindings.json`
- `~/.config/coda/generated/vscode-bindings.json` -> `coda/generated/vscode-bindings.json`
- `~/.local/bin/*` -> `bin/*`
- VSCode / Ghostty / Rex / LazyGit / leaf / gistan / gh 設定
- `~/.codex/AGENTS.md` -> `ai/AGENTS.md`
- `~/.claude/CLAUDE.md` -> `ai/AGENTS.md`
- `~/.claude/skills/*`, `~/.codex/skills/*` -> `ai/skills/yano3nora/skills/*` (submodule)

## Commands
```sh
dots link           # 管理対象の symlink を作る
dots doctor         # 必要なコマンドと macOS 設定を確認する
dots addbin <name>  # bin/<name> を実行可能な雛形つきで作る
dots project [--typescript] [--react] [dir]
                    # 新規 project 用テンプレートをコピーする
dots mcp [on|off]   # MCP server / claude.ai connectors を claude + codex で一括 on / off する
```

## Workflows
### 個人用コマンドを追加する
```sh
dots addbin my-command
dots link
```

### 新規 project を初期化する
```sh
mkdir my-project
cd my-project

dots project
dots project --typescript
dots project --typescript --react
# tsc --init や Vite / Next.js など、project 固有の初期化に続く
# package.json の依存・バージョンの最適化は手動で行う
```

既存ファイルは上書きせず skip する。
コピー後は `AGENTS.md`, `SPEC.md`, `README.md` の TODO を project 固有の内容に書き換える。

### 管理対象ファイルを増やす
1. repo に設定ファイルを置く
2. `bin/dots` の `link_all` に symlink を追加する
3. `dots link` を実行する

### submodule (ai/skills/yano3nora) を変更する
順番は「submodule を commit → dotfiles を commit → push」。
`git push` は submodule を先に push する。理由: `git/gitconfig` の `push.recurseSubmodules = on-demand` で、dotfiles が参照する submodule の commit を先に送る。

```sh
# 事前確認: main であること。空なら detached HEAD なので git -C ai/skills/yano3nora switch main
git -C ai/skills/yano3nora branch --show-current

# submodule commit → dotfiles commit → 両方 push
git -C ai/skills/yano3nora add -A && git -C ai/skills/yano3nora commit -m "fix: ..."
git add ai/skills/yano3nora && git commit -m "fix: skills submodule を更新 (...)"
git push
```

他の端末で取り込むときは `git pull && git submodule update --init`。
submodule 側だけ最新にしたいときは `git submodule update --remote ai/skills/yano3nora` の後に dotfiles 側を commit / push する。

# MacBook Tuning
symlink やコマンドで管理できない macOS 側の設定 (defaults / ショートカット / Spotlight 停止 / 症状が出たら入れる対処) は [`macos/README.md`](macos/README.md) にまとめる。
新しい Mac に移るときはそこを上から順に適用する。

# Windows Tuning
Windows はサブ機として必要最低限だけ用意する。`dots` は使わず、手順と設定は [`windows/README.md`](windows/README.md) にまとめる。
新しい PC に移るときはそこを上から順に適用する。

# Deployment
release 運用はしない。
push / publish は人間が判断して実行する。

# Resources
- [`ai/README.md`](ai/README.md)
- [`bin/README.md`](bin/README.md)
- [`coda/README.md`](coda/README.md)
- [`git/README.md`](git/README.md)
- [`zsh/README.md`](zsh/README.md)
- [`project/README.md`](project/README.md)
- [`vscode/README.md`](vscode/README.md)
- [`gh/README.md`](gh/README.md)
- [`ghostty/README.md`](ghostty/README.md)
- [`rex/README.md`](rex/README.md)
- [`lazygit/README.md`](lazygit/README.md)
- [`leaf/README.md`](leaf/README.md)
- [`gistan/README.md`](gistan/README.md)
- [`macos/README.md`](macos/README.md)
- [`mise/README.md`](mise/README.md)
- [`windows/README.md`](windows/README.md)

# AGENTS - Development Guide
> https://github.com/topics/dotfiles

## Overview
- この repo は macOS 用の個人 dotfiles を管理する。
- 主な管理対象は `zsh/`, `bin/`, `git/`, `gh/`, `mise/`, `Brewfile`, `macos/`, `vscode/`, `ghostty/`, `rex/`, `lazygit/`, `project/`。
- `bin/dots` が symlink 管理の入口。
- global CLI tool は `mise/mac.toml` で入口を揃える。ただし `jq` などの日常CLIは `latest` 許容、Node や deploy 系など project 影響が大きいものだけ version 管理を重視する。
- 新規 project 用テンプレートは `project/` に置く。他 repo の具体文脈を root docs に混ぜない。

### 🎯 Role & Objective
あなたはエキスパートソフトウェアエンジニアとして、既存環境を壊さず、設定管理・CLI 管理・新規 project 用テンプレートを整理すること。

### 🚨 CRITICAL: Architecture
- **`dots link` が唯一の適用入口**: 新しい管理対象ファイルを増やす場合は、repo に設定ファイルを置き、`bin/dots` の `link_all` に symlink を追加する。
- **既存ファイルを黙って上書きしない**: `dots link` は既存ファイルを `.bak.YYYYMMDDHHMMSS` に退避する設計を維持する。
- **曖昧なコマンドを増やさない**: `install` のように責務が広い名前は禁止。`link` / `doctor` / `addbin` のように役割を分ける。
- **global CLI tool は性質で扱いを分ける**: `jq` / `ripgrep` / `hunk` などの日常CLIは `latest` を許容する。Node や deploy 系 CLI（例: Copilot / Firebase など）、互換性が成果物や運用に影響するものは explicit version を検討する。
- **例外を無理に mise 化しない**: ffmpeg のようにビルドや OS 依存が重いものは Homebrew 管理を許容し、`Brewfile` に書く。GUI アプリとフォントも `Brewfile` (cask) に集約する。
- **Homebrew の prefix を zsh 設定に書かない**: Intel (`/usr/local`) と Apple Silicon (`/opt/homebrew`) を同じ dotfiles で使うため、`$HOMEBREW_PREFIX/opt/...` のような path 依存を `zsh/` に持ち込まない。brew 由来のコマンドは PATH 経由で呼ぶ。
- **macOS 側の設定は script ではなくメモ**: `macos/README.md` に「目的 / コマンド / 戻し方 / 適用日」で書き、コピペで流せる粒度に保つ。完全復元 script は作らない。
- **root README は短い入口に保つ**: 詳細は各ディレクトリの `README.md` に逃がす。

### 📂 Code Organization Constraints
- **`bin/`**: 個人用コマンド。新規追加は `dots addbin <name>` を使う。手作業で追加した場合は `chmod +x` を忘れない。
- **`git/`**: Git global config。`git/gitconfig` と `git/gitignore_global` を HOME 配下に symlink する。
- **`zsh/`**: zsh 設定。`zsh/zshrc` が `zsh/zshrc.d/*.zsh` をファイル名順に読む。plugin (p10k など) は `zsh/plugins/` の git submodule、p10k の設定は `zsh/p10k.zsh`。
- **`mise/`**: global mise config。mac は `mise/mac.toml` を、Windows は `mise/win.toml` を `~/.config/mise/config.toml` に置く。`config.toml` という名前を repo に置かない。理由: mise が repo 内で project config として読む。
- **`vscode/`, `ghostty/`, `rex/`, `lazygit/`, `gh/`**: 各ツール設定。link 対象を増やす場合は `bin/dots` を更新する。VSCode 拡張は `vscode/extensions.txt`。
- **`macos/`**: macOS 側の設定メモとショートカットの plist。
- **`windows/`**: Windows サブ機の設定。`dots` は使わず `windows/copy-configs.sh` (git bash) でコピーする。mac の設定を Windows 用に変えたい場合は `windows/` に別ファイルを置き、`git/gitconfig` などを直接変えない。mise だけは例外で `mise/win.toml` に置く。OS 設定は `macos/` と同じく「目的 / コマンド / 戻し方 / 適用日」で書く。
- **`project/`**: 新規 project 用テンプレート。他 repo にコピーして書き換える前提。Agent 向けの雛形 (`AGENTS.md`, `SPEC.md`, `.github/` の template) は `harness-on` skill の `templates/` が正本で、`dots project` はそこからコピーする。
- **root `AGENTS.md` / `CLAUDE.md`**: この dotfiles repo 自身の Agentic Coding docs。

### 🛠️ Workflow & Development Rules
- **Secrets**: 企業名・製品名・機密情報などがあった場合、コード上に残らないように汎用・一般名称に差し替えること。
- **Commit**: `git commit` は基本的には人間判断で行うため、指示されたとき以外はコミットせず人間に判断を委ねること。
- **Push / Publish**: main への push や `npm publish` など、外部へ公開・配布する操作は Agent が実行しない。人間が判断して実行する。PR を作るための branch の push と PR 作成は、指示されたら行ってよい。
- **Testing**: 変更内容に応じて以下を実行する。実行しなかった検証は、理由を付けて未検証と報告する。
    - `zsh -n bin/dots`
    - `zsh -n zsh/zshrc`
    - `for f in zsh/zshrc.d/*.zsh; do zsh -n "$f" || break; done`
    - `dots doctor`
- **Documentation**:
    - root `README.md` は短い入口にする。
    - 詳細は `bin/README.md`, `zsh/README.md`, `mise/README.md` などに書く。
    - 新規 project 用テンプレートを変えたら `project/README.md` も確認する。
    - 正本は、設定ファイル、`bin/dots`、最小のコメントとする。
    - 移行・整理タスクの計画と設計の決定は GitHub issue に書く (`.github/ISSUE_TEMPLATE/task.md`)。決定を含む issue には `ADR` label を付ける。
    - 作業の結果は PR 本文に書く (`.github/pull_request_template.md`)。PR を作らない作業の結果は issue のコメントに書く。
    - `docs/` に TASK・ADR・BACKLOG の文書を作らない。
    - 公開 repo なので、issue と PR に社名・製品名・機密情報を書かない。
    - `SPEC.md` は置かない。理由: 設定の集まりで、アプリケーションのドメインが無い。用語は下の Domains に書く。
- **Safety**:
    - 実 HOME に影響する `dots link`, `mise install`, `brew uninstall` は影響範囲を確認してから行う。
    - 一時 HOME で検証できる場合は先に `HOME=/private/tmp/... ./bin/dots link` で確認する。
- **Versioning / Release**:
    - 個人 dotfiles なので release 運用はしない。変更単位が大きくなったら commit 前に `git diff --stat` と主要差分を確認する。

## Domains
- `link`
    - repo 内の管理対象ファイルを実 HOME 配下へ symlink する処理。既存ファイルは backup する。
- `doctor`
    - 必要コマンドの存在確認。mise 管理ツールは `mise which` で確認する。
- `addbin`
    - `bin/<name>` に executable なコマンド雛形を作る補助コマンド。
- `project`
    - 新規 project 用テンプレートを既存ファイル非破壊でコピーする補助コマンド。
- `mise`
    - global CLI tool / runtime の入口管理。日常CLIは最新版追従を許容し、project 影響が大きい runtime / deploy CLI は version 管理する。project local version は各 project に任せる。
- `zshrc.d`
    - zsh 設定の分割単位。`00-initial`, `10-tool`, `20-zsh`, `30-alias`, `40-func-*` の順序を維持する。
- `macos`
    - `defaults` / `launchctl` などコマンドで流せる macOS 設定のメモ。新 Mac ではここを上から適用する。
- `project templates`
    - 他 repo にコピーして書き換える新規 project 用テンプレート。

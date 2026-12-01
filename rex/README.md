# Rex

## Overview

Rex terminal の設定。

Managed file:

- `init.lua` - キー設定

`dots link` で `~/.config/rex/init.lua` へ symlink する。
フォントなどアプリの設定は `init.lua` に書けない。
理由: 今の Rex の `rex.set` は再開ルール専用で、アプリの設定に効かない。
アプリの設定は下記 App Settings のコマンドで流す。

## Getting Started

```sh
dots link
rex config reload
```

Rex は config の変更を監視しない。`init.lua` を変えたら `rex config reload` を流す。

## App Settings

`rex do` でアプリの設定を変えるには、Rex の Settings > General で Remote Control を on にする。
GUI の場合は Settings > Terminal > Typography で同じ値を設定する。

```sh
# フォントサイズ: 13pt (適用日: 2026-12-01)
rex do client.setting.terminal.typography.size value=13
# 戻し方: 既定値に戻す
rex do client.setting.terminal.typography.size reset=true
```

## Important Commands

```sh
rex config check   # init.lua の誤りを確認する
rex config reload  # init.lua を読み直す
rex actions        # 設定できる action の一覧
```

## Trouble Shooting

symlink を確認する。

```sh
readlink "$HOME/.config/rex/init.lua"
```

# Rex

## Overview

Rex terminal の設定。

Managed file:

- `init.lua` - shortcut と、閉じる前の確認

`cmd+w` は tab を、`cmd+q` は Rex を、確認を出してから閉じる。
メニューやボタンで閉じた場合は確認が出ない。
理由: Rex に確認の設定がなく、init.lua はキー入力だけを差し替える。

`dots link` で `~/.config/rex/init.lua` へ symlink する。

shortcut は `init.lua` だけで設定する。GUI の Settings > Shortcuts では設定しない。
理由: Rex は保存時に symlink を実ファイルで置き換えるので、GUI の設定は git で管理できない。
使わない既定の shortcut は `rex.unbind` で外す。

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
# フォントサイズ: 14pt (適用日: 2026-12-01)
rex do client.setting.terminal.typography.size value=14
# 戻し方: 既定値に戻す
rex do client.setting.terminal.typography.size reset=true

# focus のない pane と window を薄くしない (適用日: 2026-12-02)
rex do client.setting.interface.active_panes.fade value=off
rex do client.setting.interface.active_panes.inactive_window value=false
# 戻し方: 薄くする設定に戻す。fade は surface / content / both から選ぶ
rex do client.setting.interface.active_panes.fade value=both
rex do client.setting.interface.active_panes.inactive_window value=true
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

shortcut が `init.lua` のとおりに効かないときは、GUI の設定が残っていないか確認する。
GUI の設定は次のファイルに保存される。ファイルがあれば中身を `init.lua` に移してから消す。

```sh
cat "$HOME/Library/Application Support/com.superlogical.rex/Shortcuts/shortcuts.json"
```

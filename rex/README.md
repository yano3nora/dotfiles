# Rex

## Overview

Rex terminal の設定。

Managed file:

- `init.lua` - shortcut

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
フォントサイズは Settings > Terminal > Typography でも設定できる。

```sh
# フォントサイズ: 14pt (適用日: 2026-12-01)
rex do client.setting.terminal.typography.size value=14
# 戻し方: 既定値に戻す
rex do client.setting.terminal.typography.size reset=true

# 外観: Dark + Glass、テーマ色で塗らない (適用日: 2026-12-03)
rex do client.setting.interface.appearance.scheme value=dark
rex do client.setting.interface.appearance.style value=glass
rex do client.setting.interface.appearance.tint value=false
# 戻し方: Auto にし、テーマ色で塗る
rex do client.setting.interface.appearance.scheme value=auto
rex do client.setting.interface.appearance.tint value=true

# toolbar: 上に常に出す (適用日: 2026-12-03)
rex do client.setting.interface.toolbar.layout value=above
rex do client.setting.interface.toolbar.auto_hide_toolbar value=always_show

# タブのアイコン: 1 個だけ、常に色付きで出す (適用日: 2026-12-03)
rex do client.setting.interface.tabs.count value=1
rex do client.setting.interface.tabs.color value=always
rex do client.setting.interface.tabs.shell_icon_theme value=default

# pane: header を常に出し、余白を広めにする (適用日: 2026-12-03)
rex do client.setting.interface.panes.density value=comfortable
rex do client.setting.interface.panes.headers value=always_show
# 戻し方: compact と hidden にする
rex do client.setting.interface.panes.density value=compact
rex do client.setting.interface.panes.headers value=hidden

# focus のある pane: 縁を赤で強調する (適用日: 2026-12-03)
rex do client.setting.interface.active_panes.active_border value=true
rex do client.setting.interface.active_panes.active_border_color value=red
rex do client.setting.interface.active_panes.active_border_opacity value=70
rex do client.setting.interface.active_panes.active_border_animation value=off
# 戻し方: 強調をやめる
rex do client.setting.interface.active_panes.active_border value=false

# focus のない pane: 文字だけ薄くし、背景は薄くしない (適用日: 2026-12-03)
# 値は % で渡す。理由: 1 を渡すと最小値の 10% になる
rex do client.setting.interface.inactive_panes.content_opacity value=75
rex do client.setting.interface.inactive_panes.surface_opacity value=100
# 戻し方: 既定値に戻す
rex do client.setting.interface.inactive_panes.content_opacity reset=true
rex do client.setting.interface.inactive_panes.surface_opacity reset=true
```

次の設定は `rex do` に無いので GUI で設定する。

| 場所 | 項目 | 値 |
| --- | --- | --- |
| Settings > Interface > Quick Terminal Window | Toolbar | Always show |

### ウインドウの透過

先に [macOS の透過設定](../macos/README.md#ウインドウの透過)を適用する。

1. Settings > Interface > Appearance を開く。
2. Advanced customization を開く。
3. Enable advanced customization をオンにする。
4. Override Window Appearance で次の値を設定する。

| 項目 | 値 |
| --- | --- |
| Window transparency | 20% |
| Background blur | 0% |
| Background saturation | 100% |
| Background brightness | 0% |
| Use system appearance when inactive | オフ |

Advanced customization が表示されない場合:

1. Settings > Developer で Developer Mode をオンにする。
2. Experimental Features で Advanced appearance をオンにする。

戻し方: Enable advanced customization をオフにする。

適用日: 2026-12-03

[Rex の設定リファレンス](https://www.superlogical.com/rex/docs/reference/mac-settings#override-window-appearance)

### Quick Terminal

global shortcut は GUI でだけ設定できる。
理由: `init.lua` と `rex do` にこの設定が無い。

1. Settings > Interface > Quick Terminal を開く。
2. Shortcut に `ctrl+@` を記録する。

Ghostty のクイックターミナルは使わない。
理由: クイックターミナルを 1 つに揃える。

適用日: 2026-12-03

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

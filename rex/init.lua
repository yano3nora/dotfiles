-- キー設定は Ghostty (ghostty/config.ghostty) と揃える。

-- Pane split
rex.bind("cmd+t", "pane.split", { direction = "down" })
rex.bind("shift+cmd+t", "pane.split", { direction = "right" })

-- Pane focus
rex.bind("ctrl+[", "pane.focus_previous")
rex.bind("ctrl+]", "pane.focus_next")

-- Tab
rex.bind("ctrl+t", "client.tab.new")
rex.bind("ctrl+shift+[", "client.tab.next")
rex.bind("ctrl+shift+]", "client.tab.previous")

-- 使わない既定の shortcut を外す。
-- GUI の Settings > Shortcuts では設定しない。
-- 理由: Rex が保存時に symlink を実ファイルで置き換え、git 管理できない。
for _, key in ipairs({
  "alt+cmd+w", "shift+cmd+w", "ctrl+cmd+f",
  "shift+cmd+,", "shift+cmd+u", "alt+shift+cmd+u", "shift+cmd+.",
  "alt+cmd+n", "cmd+r",
  "shift+cmd+]", "shift+cmd+[", "ctrl+tab", "ctrl+shift+tab",
  "ctrl+shift+up", "ctrl+shift+down", "alt+cmd+u",
  "shift+cmd+left", "shift+cmd+right", "shift+cmd+up", "shift+cmd+down",
  "cmd+d", "shift+cmd+d", "cmd+enter",
  "alt+cmd+left", "alt+cmd+right", "alt+cmd+up", "alt+cmd+down",
  "cmd+]", "cmd+[", "alt+cmd+[", "alt+cmd+]",
  "alt+shift+cmd+left", "alt+shift+cmd+right", "alt+shift+cmd+up", "alt+shift+cmd+down",
  "alt+cmd+enter", "alt+cmd+m", "alt+shift+cmd+enter", "shift+cmd+enter",
  "shift+cmd+g", "ctrl+cmd+i", "shift+cmd+c",
  "cmd+pageup", "cmd+pagedown", "cmd+home", "cmd+end",
  "cmd+y", "cmd+=", "alt+cmd+f", "shift+cmd+s", "alt+cmd+t", "alt+shift+cmd+t",
}) do
  rex.unbind(key)
end

-- cmd+a を terminal 内の app (coda など) へ届かせる。
-- 代償: Rex の terminal 全選択を失う。
-- 関数が false を返すと、Rex は key を focus のある terminal へ送る。
-- pane.send_key で同じ key を送る書き方は効かない。
rex.bind("cmd+a", function()
  return false
end)

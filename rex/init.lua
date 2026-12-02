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

-- 閉じる前の確認
-- Rex に確認の設定がないので、キー入力を確認付き action に差し替える。
-- メニューやボタンで閉じた場合は確認が出ない。
-- 確認は macOS のダイアログで出す。
-- 理由: 今の Rex では rex.ui.pick が確認を表示せず、すぐ nil を返す。
local function confirmed(message, label)
  local script = string.format(
    'display dialog "%s" buttons {"キャンセル", "%s"} default button "キャンセル" cancel button "キャンセル" with icon caution',
    message, label)
  -- キャンセルすると osascript は 0 以外で終わる。
  local result = rex.exec({ "osascript", "-e", script })
  return result.code == 0
end

rex.action({
  name = "confirm_close",
  title = "Close Tab (confirm)",
  run = function()
    if confirmed("Tab を閉じますか?", "閉じる") then
      rex.invoke("client.tab.close")
    end
  end,
})

rex.action({
  name = "confirm_quit",
  title = "Quit Rex (confirm)",
  run = function()
    if confirmed("Rex を終了しますか?", "終了する") then
      -- Rex に quit action がないので macOS から終了させる。
      rex.exec({ "osascript", "-e", 'quit app id "com.superlogical.rex"' })
    end
  end,
})

rex.bind("cmd+w", "confirm_close")
rex.bind("cmd+q", "confirm_quit")

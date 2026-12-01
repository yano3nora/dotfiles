-- キー設定は Ghostty (ghostty/config.ghostty) と揃える。

-- Pane split
rex.bind("cmd+t", "pane.split", { direction = "down" })
rex.bind("shift+cmd+t", "pane.split", { direction = "right" })

-- Pane focus
rex.bind("ctrl+[", "pane.focus_previous")
rex.bind("ctrl+]", "pane.focus_next")

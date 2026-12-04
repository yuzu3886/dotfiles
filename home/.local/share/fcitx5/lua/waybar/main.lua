local fcitx = require("fcitx")

fcitx.watchEvent(fcitx.EventType.FocusIn, "handler")
fcitx.watchEvent(fcitx.EventType.FocusOut, "handler")
fcitx.watchEvent(fcitx.EventType.SwitchInputMethod, "handler")

function handler(sym, state, release)
  os.execute("pkill -RTMIN+1 waybar &")
end

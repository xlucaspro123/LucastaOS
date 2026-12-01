-- Genesis experimental session; validate against pinned Hyprland before release.
hl.config({
    general = { gaps_in = 5, gaps_out = 10, border_size = 1 },
    decoration = {
        rounding = 12,
        blur = { enabled = true, size = 8, passes = 2 }
    }
})
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/libexec/lucasta/start-macshell")
end)
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + Space", hl.dsp.exec_cmd("qs -c MacShell ipc call spotlight toggle"))
hl.bind("ALT + TAB", hl.dsp.exec_cmd("qs -c MacShell ipc call switcher next"))
hl.layer_rule({ name = "macdock", match = { namespace = "macdock" }, blur = true, ignore_alpha = 0.2, no_anim = true })
hl.layer_rule({ name = "macspot", match = { namespace = "macspot" }, blur = true, ignore_alpha = 0.05, no_anim = true })
hl.layer_rule({ name = "macbarbg", match = { namespace = "macbarbg" }, blur = true, ignore_alpha = 0.05, no_anim = true })

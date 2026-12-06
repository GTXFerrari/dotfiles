--[[
 █████╗ ██╗   ██╗████████╗ ██████╗ ███████╗████████╗ █████╗ ██████╗ ████████╗
██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗██╔════╝╚══██╔══╝██╔══██╗██╔══██╗╚══██╔══╝
███████║██║   ██║   ██║   ██║   ██║███████╗   ██║   ███████║██████╔╝   ██║   
██╔══██║██║   ██║   ██║   ██║   ██║╚════██║   ██║   ██╔══██║██╔══██╗   ██║   
██║  ██║╚██████╔╝   ██║   ╚██████╔╝███████║   ██║   ██║  ██║██║  ██║   ██║   
╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   
                                                                             
--]]

hl.on("hyprland.start", function()
	hl.exec_cmd("hyprpm reload")
	hl.exec_cmd("uwsm app -- " .. os.getenv("HOME") .. "/.config/hypr/scripts/wvkbd.sh start")
	hl.exec_cmd("uwsm app -- noctalia")
	hl.exec_cmd("uwsm app -- firefox", {
		workspace = "2 silent",
	})
	hl.exec_cmd("uwsm app -- " .. os.getenv("HOME") .. "/.local/bin/Applications/T3-Code-x86_64.AppImage", {
		workspace = "5 silent",
	})
	hl.exec_cmd("uwsm app -- Telegram -startintray")
	hl.exec_cmd("uwsm app -- obsidian", {
		workspace = "7 silent",
	})
	hl.exec_cmd("uwsm app -- discord --start-minimized", {
		workspace = "8 silent",
	})
	local steam_workspace = hl.get_workspace("special:game")
	local steam_monitor = (steam_workspace and steam_workspace.monitor) or hl.get_active_monitor()
	local steam_scale = steam_monitor and steam_monitor.name == "HDMI-A-1" and "2.0" or "1.0"
	hl.exec_cmd("uwsm app -- steam -forcedesktopscaling " .. steam_scale, {
		workspace = "special:game silent",
	})
	hl.exec_cmd("uwsm app -- easyeffects")
	hl.exec_cmd("uwsm app -- /opt/piavpn/bin/pia-client --quiet")
end)

extends SceneTree
## Advisor strips check: every task panel that shows a council seat (economy, trade, court, army, wars, navy,
## diplomacy, province build/army) must fit inside the side panel. Prints ADV_OK / ADV_BAD per panel.
## xvfb-run godot --path . -s res://tools/advisor_shot.gd -- [--scale 1.4] [--width 1560] [--big] [--shots DIR] [--fail]

var scale := 1.0
var width := 1280
var big := false
var shots := ""
var bad := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		match args[i]:
			"--scale":
				scale = float(args[i + 1])
			"--width":
				width = int(args[i + 1])
			"--big":
				big = true
			"--shots":
				shots = args[i + 1]
	_run("--fail" in args)


func _run(fail: bool) -> void:
	var path := "user://settings.json"
	var old := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"big_ui": big, "tips": false, "ui_scale": scale, "sound": false, "music": 0.0}))
	f.close()
	DisplayServer.window_set_size(Vector2i(int(width * scale), int(720 * scale)))
	root.size = Vector2i(int(width * scale), int(720 * scale))
	await process_frame
	var m = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	await create_timer(0.3).timeout
	m._start_game("FRA")
	m.settings.tips = false
	m._close_modal()
	var g = m.game
	g.pending_events.clear()
	var n = g.nations.FRA
	n.gold = 5000.0
	# fill some seats, leave others empty so both card kinds show
	for id in ["construction", "coin", "army", "navy", "education"]:
		g.Council.hire(g, "FRA", id, 0)
	m._close_modal()
	var army: Array = g.armies_of("FRA") if g.has_method("armies_of") else []
	var cases := [["economy", null, "overview"], ["economy", null, "trade"], ["government", null, "hof"], ["navy", null, ""], ["diplomacy", null, ""], ["wars", null, ""],
			["province", n.capital, "build"], ["province", n.capital, "army"]]
	if not army.is_empty():
		cases.append(["army", army[0].id, ""])
	for c in cases:
		if c[0] == "economy":
			m.econ_tab = c[2]
		elif c[0] == "government":
			m.gov_screen.tab = c[2]
		elif c[0] == "province":
			m.prov_tab = c[2]
		m._open_panel(c[0], c[1])
		await _check(m, "%s_%s" % [c[0], c[2]])
	print("ADV_TOTAL bad %d (scale %.2f width %d big %s)" % [bad, scale, width, big])
	if old != "":
		var w := FileAccess.open(path, FileAccess.WRITE)
		w.store_string(old)
		w.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1 if fail and bad > 0 else 0)


func _check(m, where: String) -> void:
	for i in 4:
		await process_frame
	if shots != "":
		root.get_texture().get_image().save_png("%s/adv_%s_%d_%d.png" % [shots, where, int(scale * 100), width])
	var sp: Rect2 = m.side_panel.get_global_rect()
	var strips := 0
	var msgs := []
	for ctl in _all(m.side_box):
		if ctl is PanelContainer and ctl.tooltip_text.contains("🤖"):
			strips += 1
			var r: Rect2 = ctl.get_global_rect()
			if r.end.x > sp.end.x + 1.0 or r.position.x < sp.position.x - 1.0:
				msgs.append("strip outside panel %s vs %s" % [r, sp])
	if strips == 0 and where != "government_hof":
		msgs.append("no advisor strip")
	print("%s %s: %d strips %s" % ["ADV_BAD" if not msgs.is_empty() else "ADV_OK", where, strips, ", ".join(msgs)])
	bad += msgs.size()


func _all(node: Node) -> Array:
	var out := []
	for c in node.get_children():
		out.append(c)
		out.append_array(_all(c))
	return out

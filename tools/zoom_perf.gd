extends SceneTree
## Pinch-zoom cost probe: zooms the map in small steps, one per frame, like a two-finger pinch on a
## phone, and reports the CPU time of the zoom call itself (map bookkeeping), of the whole frame and how
## many world-layer pieces were redrawn. Run under xvfb with a real renderer:
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 -s res://tools/zoom_perf.gd -- [--years 10]
## Local tool, not part of CI (llvmpipe frame times are CPU-bound, compare before/after only).

func _init() -> void:
	_run()


func _run() -> void:
	var years := 10
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1):
		if args[i] == "--years":
			years = int(args[i + 1])
	await process_frame
	var m = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	await create_timer(0.3).timeout
	m.settings.tips = false
	m._start_game("FRA")
	m._close_modal()
	var g = m.game
	var map = m.map
	for i in years * 12:
		g.tick()
		while not g.pending_events.is_empty():
			g.choose_event_option(g.player, g.pending_events[0], 0)
		while not g.pending_peace.is_empty():
			g.answer_player_peace(g.pending_peace[0], true)
	map.refresh()
	for i in 10:
		await process_frame
	var total := {}
	for phase in [["in", 1.03, 80], ["out", 1.0 / 1.03, 80]]:
		var call_us := 0.0
		var call_max := 0.0
		var frame_us := 0.0
		var frame_max := 0.0
		var redraws := 0
		map.set("prof_t", {})
		for i in int(phase[2]):
			map.world_redraws = 0
			var t0 := Time.get_ticks_usec()
			map.zoom_by(float(phase[1]))
			var t1 := Time.get_ticks_usec()
			redraws += map.world_redraws
			await process_frame
			var t2 := Time.get_ticks_usec()
			call_us += t1 - t0
			call_max = maxf(call_max, t1 - t0)
			frame_us += t2 - t0
			frame_max = maxf(frame_max, t2 - t0)
		var n := float(phase[2])
		print("zoom %s (to %.2f): zoom call %.2f ms avg / %.1f max, frame %.1f ms avg / %.1f max, %d piece redraws" % [
				phase[0], map.zoom, call_us / n / 1000.0, call_max / 1000.0, frame_us / n / 1000.0, frame_max / 1000.0, redraws])
		var pt = map.get("prof_t")
		if pt != null:
			var ks: Array = pt.keys()
			ks.sort_custom(func(a, b): return pt[a] > pt[b])
			for k in ks:
				print("   %-12s %.2f ms/frame" % [k, pt[k] / n / 1000.0])
	# settle: the frames right after the pinch ends
	var idle := 0.0
	for i in 30:
		var t0 := Time.get_ticks_usec()
		await process_frame
		idle += Time.get_ticks_usec() - t0
	print("idle frame avg %.1f ms" % (idle / 30000.0))
	var st := 0.0
	for i in 30:
		var t0 := Time.get_ticks_usec()
		await process_frame
		st = maxf(st, Time.get_ticks_usec() - t0)
	print("after pinch: worst frame of 30 %.1f ms" % (st / 1000.0))
	quit()

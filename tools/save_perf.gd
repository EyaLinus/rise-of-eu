extends SceneTree
## Main-thread cost of the yearly autosave: the old one-piece snapshot (to_dict + deep copy) against the
## sliced save job (save_begin/save_step), and a check that both give the same save. Phones are ~3-5x slower.
##   godot --headless --path . -s res://tools/save_perf.gd -- [--years 30] [--seed 7]

const Data = preload("res://scripts/core/data.gd")
const Game = preload("res://scripts/core/game.gd")


func _arg(args: PackedStringArray, key: String, def: String) -> String:
	var i := args.find(key)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else def


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var years := int(_arg(args, "--years", "30"))
	var g = Game.new()
	g.setup(Data.load_all(), int(_arg(args, "--seed", "7")), "FRA")
	for m in years * 12:
		g.tick()
	var ok := true
	for rep in 3:
		var a := Time.get_ticks_usec()
		var d: Dictionary = g.to_dict()
		var c = d.duplicate(true)
		var b := Time.get_ticks_usec()
		var job: Dictionary = g.save_begin()
		var worst := 0
		var total := 0
		var more := true
		while more:
			var s0 := Time.get_ticks_usec()
			more = g.save_step(job)
			var sd := Time.get_ticks_usec() - s0
			worst = maxi(worst, sd)
			total += sd
		var same := JSON.stringify(job.d) == JSON.stringify(c)
		ok = ok and same
		print("one piece %.1f ms | sliced: %d parts, total %.1f ms, longest part %.1f ms | same save %s" % [(b - a) / 1000.0,
				job.parts.size(), total / 1000.0, worst / 1000.0, same])
	print("SAVE_PERF %s" % ("OK" if ok else "MISMATCH"))
	quit(0 if ok else 1)

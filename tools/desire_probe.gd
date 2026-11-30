extends SceneTree
## How far do the historical expanders get? For every realm in data/desired_land.json:
## provinces owned and desired provinces taken (all goals, whatever their start year).
## godot --headless --path . -s res://tools/desire_probe.gd -- --runs 3 --years 100 --seed 1000
## Prints one RUN json line per game and an AGG table averaged over the runs.

const Game = preload("res://scripts/core/game.gd")
const Data = preload("res://scripts/core/data.gd")


func _init() -> void:
	var args := {}
	var a := OS.get_cmdline_user_args()
	for i in range(0, a.size() - 1, 2):
		args[a[i].trim_prefix("--")] = a[i + 1]
	var runs := int(args.get("runs", "3"))
	var years := int(args.get("years", "100"))
	var seed0 := int(args.get("seed", "1000"))
	var data := Data.load_all()
	var desire: Dictionary = Data.load_json("res://data/desired_land.json")
	var sums := {}
	var glob := {}
	var t0 := Time.get_ticks_msec()
	for r in runs:
		var g = Game.new()
		g.setup(data, seed0 + r, "")
		var goal := {}  # tag -> {pid: true}, resolved on the start map
		for tag in desire:
			if tag.begins_with("_") or not g.nations.has(tag):
				continue
			goal[tag] = {}
			for e in desire[tag]:
				for t in e.get("tags", []):
					for pid in g.provinces_of(t):
						goal[tag][pid] = true
				for k in e.get("provinces", []):
					if g.key_to_pid.has(k):
						goal[tag][g.key_to_pid[k]] = true
		var start := {}
		for tag in goal:
			start[tag] = g.provinces_of(tag).size()
		for m in years * 12:
			g.tick()
			if g.game_over:
				break
		var out := {}
		for tag in goal:
			var taken := 0
			for pid in goal[tag]:
				if g.provinces[pid].owner == tag:
					taken += 1
			var row := {"alive": 1 if g.nations[tag].alive else 0, "prov0": start[tag], "prov": g.provinces_of(tag).size(),
					"goal": goal[tag].size(), "taken": taken, "dev": g.nations[tag].dev_total}
			out[tag] = row
			if not sums.has(tag):
				sums[tag] = {}
			for k in row:
				sums[tag][k] = sums[tag].get(k, 0.0) + float(row[k])
		for k in g.stats:
			glob[k] = glob.get(k, 0.0) + float(g.stats[k])
		print("RUN " + JSON.stringify({"seed": seed0 + r, "year": g.year(), "stats": g.stats, "nations": out}))
	print("AGG runs=%d years=%d seed=%d (%.0f s)" % [runs, years, seed0, (Time.get_ticks_msec() - t0) / 1000.0])
	print("%-4s %5s %6s %6s %6s %6s %6s" % ["tag", "alive", "prov0", "prov", "goal", "taken", "dev"])
	var tot := 0.0
	for tag in sums:
		var s: Dictionary = sums[tag]
		tot += s.taken / runs
		print("%-4s %5.2f %6.1f %6.1f %6.1f %6.1f %6.0f" % [tag, s.alive / runs, s.prov0 / runs, s.prov / runs, s.goal / runs, s.taken / runs, s.dev / runs])
	print("goal provinces taken (sum): %.1f" % tot)
	var gl := {}
	for k in glob:
		gl[k] = snappedf(glob[k] / runs, 0.1)
	print("STATS " + JSON.stringify(gl))
	quit()

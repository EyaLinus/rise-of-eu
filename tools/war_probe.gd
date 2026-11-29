extends SceneTree
## Short headless war diagnostic: how do battles go, and do realms fight with concentrated armies?
## godot --headless -s res://tools/war_probe.gd -- --runs 2 --years 40 --seed 1000 [--player FRA]
## --player TAG plays TAG with every army on auto (attack stance) and the council's army automation.
## Prints one PROBE json line: battles, how often the smaller side attacked, losses of loser/winner,
## stacks per realm at war and the share of armies too weak to fight the biggest enemy stack.

const Game = preload("res://scripts/core/game.gd")
const Data = preload("res://scripts/core/data.gd")


func _init() -> void:
	var args := {}
	var argv := OS.get_cmdline_user_args()
	for i in range(0, argv.size() - 1, 2):
		args[argv[i].trim_prefix("--")] = argv[i + 1]
	var runs := int(args.get("runs", "2"))
	var years := int(args.get("years", "40"))
	var seed0 := int(args.get("seed", "1000"))
	var ptag: String = args.get("player", "")
	var data := Data.load_all()
	var st := {"battles": 0, "outnumbered_att": 0, "outnumbered_att_lost": 0, "loser_loss_frac": 0.0,
			"winner_loss_frac": 0.0, "wiped": 0, "stack_samples": 0, "stacks": 0.0, "weak_stacks": 0.0,
			"wars": 0, "provinces_changed": 0, "player_won": 0, "player_lost": 0, "player_dev0": 0, "player_dev": 0, "bp": [0.0, 0.0, 0.0, 0.0], "wiped_stat": 0}
	var t0 := Time.get_ticks_msec()
	for run in runs:
		var g = Game.new()
		g.setup(data, seed0 + run, ptag)
		g.set_meta("battle_probe", [0.0, 0.0, 0.0, 0.0])
		if ptag != "":
			g.nations[ptag].army_stance = "attack"
			for a in g.armies_of(ptag):
				a.auto = true
			st.player_dev0 += g.nation_dev(ptag)
		var seen := {}  # battle -> [att regs, def regs]
		for m in years * 12:
			if ptag != "":
				ptag_ai(g, ptag)
			g.tick()
			var now := {}
			for b in g.battles:
				now[b] = true
				if not seen.has(b):
					seen[b] = [b.att.reduce(func(s, a): return s + a.regs, 0.0) + b.lost_att,
							b.def.reduce(func(s, a): return s + a.regs, 0.0) + b.lost_def]
			for b in seen.keys():
				if now.has(b):
					continue
				var r0: Array = seen[b]
				seen.erase(b)
				if r0[0] <= 0.0 or r0[1] <= 0.0 or b.round == 0:
					continue
				var att_won: bool = b.morale_att >= b.morale_def
				st.battles += 1
				var la: float = r0[0] - b.att.filter(func(a): return g.armies.has(a)).reduce(func(s, a): return s + a.regs, 0.0)
				var ld: float = r0[1] - b.def.filter(func(a): return g.armies.has(a)).reduce(func(s, a): return s + a.regs, 0.0)
				var lw: float = (la / r0[0]) if att_won else (ld / r0[1])
				var ll: float = (ld / r0[1]) if att_won else (la / r0[0])
				st.loser_loss_frac += ll
				st.winner_loss_frac += lw
				if ll >= 0.99:
					st.wiped += 1
				if r0[0] < 0.8 * r0[1]:
					st.outnumbered_att += 1
					if not att_won:
						st.outnumbered_att_lost += 1
			if m % 6 == 0:
				for tag in g.order:
					if not g.nations[tag].alive or not g.is_at_war(tag):
						continue
					var mine: Array = g.armies_of(tag)
					if mine.is_empty():
						continue
					var biggest := 0.0
					for e in g.armies:
						if g.at_war(tag, e.owner):
							biggest = maxf(biggest, e.regs)
					st.stack_samples += 1
					st.stacks += mine.size()
					for a in mine:
						if a.regs < 0.5 * biggest:
							st.weak_stacks += 1
		var pr: Array = g.get_meta("battle_probe")
		for i in 4:
			st.bp[i] += pr[i]
		st.wiped_stat += int(g.stats.get("armies_wiped", 0))
		st.wars += int(g.stats.get("wars", 0))
		st.provinces_changed += int(g.stats.get("provinces_changed", 0))
		if ptag != "":
			st.player_won += int(g.stats.get("player_battles_won", 0))
			st.player_lost += int(g.stats.get("player_battles_lost", 0))
			st.player_dev += g.nation_dev(ptag)
	var nb := float(maxi(st.battles, 1))
	var ns := float(maxi(st.stack_samples, 1))
	var out := {"runs": runs, "years": years, "battles": st.battles / runs,
			"outnumbered_attack_share": snappedf(st.outnumbered_att / nb, 0.001),
			"outnumbered_attack_lost": st.outnumbered_att_lost / runs,
			"loser_loss": snappedf(st.loser_loss_frac / nb, 0.001), "winner_loss": snappedf(st.winner_loss_frac / nb, 0.001),
			"wiped_share": snappedf(st.wiped / nb, 0.001), "stacks_per_realm_at_war": snappedf(st.stacks / ns, 0.01),
			"weak_stacks_per_realm": snappedf(st.weak_stacks / ns, 0.01), "wars": st.wars / runs,
			"loser_loss_exact": snappedf(st.bp[1] / maxf(st.bp[0], 1.0), 0.001),
			"winner_loss_exact": snappedf(st.bp[3] / maxf(st.bp[2], 1.0), 0.001), "wiped": st.wiped_stat / runs,
			"provinces_changed": st.provinces_changed / runs, "ms": Time.get_ticks_msec() - t0}
	if ptag != "":
		out.merge({"player_won": st.player_won, "player_lost": st.player_lost, "player_dev0": st.player_dev0 / runs,
				"player_dev": st.player_dev / runs})
	print("PROBE " + JSON.stringify(out))
	quit()


## Stand-in for a player who only uses the automations: the AI runs economy/diplomacy/recruiting,
## armies stay with the player's auto control (control_armies in the player step).
func ptag_ai(g, tag: String) -> void:
	var n = g.nations[tag]
	if not n.alive:
		return
	for a in g.armies_of(tag):
		a.auto = true
	g.ai._spend_gold(g, n)
	g.ai._spend_power(g, n)
	if g.month % 6 == 3 and not g.is_at_war(tag):
		g.ai._consider_war(g, n)
	if g.month % 3 == 0:
		g.ai._consider_peace(g, n)

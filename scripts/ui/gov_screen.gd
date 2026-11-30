extends RefCounted
## Government screen in the side panel (inspired by the Hearts of Iron politics view):
## ruler and form of government on top, then four sub-tabs (budget, court = advisors and companies,
## law = laws and state reforms, estates) so no tab needs much scrolling; 📈 shows the summed effects.
## Picking a new advisor, company or law opens a list popup with costs and buff/nerf effects.
## `m` is the main UI (scripts/ui/main.gd).

const Tech = preload("res://scripts/core/tech.gd")
const TechScreen = preload("res://scripts/ui/tech_screen.gd")
const Icons = preload("res://scripts/ui/icons.gd")
const CouncilScreen = preload("res://scripts/ui/council_screen.gd")

const POWER_NAMES := {"adm": "Verwaltung", "dip": "Diplomatie", "mil": "Militär"}
## Sub-tabs, so no section needs a long scroll: [id, button text].
const TABS := [["haushalt", "💰 Haushalt"], ["rat", "👥 Rat"], ["hof", "🎓 Hof"], ["recht", "📜 Recht"], ["staende", "👥 Stände"]]

var m
var tab := "haushalt"
var council = null  # CouncilScreen, created on first use


func _init(main) -> void:
	m = main


## True when a free advisor or company slot can be filled right now (tab badge).
func can_act(g, tag: String) -> bool:
	var gv = g.govt
	var n = g.nations[tag]
	if gv.budget_free(n) > 0:
		return true
	if n.gov.advisors.size() < gv.advisor_slots(g, n):
		for a in gv.advisor_pool(g, tag):
			if gv.advisor_block(g, tag, a.id) == "":
				return true
	for tier in gv.open_reform_tiers(g, n):
		if n.adm >= gv.reform_cost(g, n, tier):
			return true
	if n.gov.companies.size() < gv.company_slots(g, n):
		for c in gv.company_pool(g, tag):
			if gv.company_block(g, tag, c.id) == "":
				return true
	return false


func build() -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	m.side_title.text = "⚖️ Regierung"
	var ruler: String = n.ruler_name if n.ruler_name != "" else "Herrscher"
	var head: Label = m._lbl("%s · %s\n👑 %s  📜%d 🕊️%d ⚔️%d · noch ca. %d Jahre" % [m.nname(me), gv.form_name(me), ruler,
			n.ruler.adm, n.ruler.dip, n.ruler.mil, n.ruler.years], 16)
	var rt: String = n.gov.get("ruler_trait", "")
	if rt != "":
		head.text += " · " + gv.trait_name(rt)
	var tips := []
	if rt != "":
		tips.append("Eigenschaft %s: %s" % [gv.trait_name(rt), Tech.effects_text(gv.trait_effects(rt))])
	if gv.regency_until(n) > 0:
		head.text += " · 🛡 Regentschaft bis %d" % gv.regency_until(n)
		tips.append("Regentschaftsrat (der Herrscher ist minderjährig): %s" % Tech.effects_text(gv.cfg.get("regency_effects", {})))
	if n.idea != "":
		tips.append("Nationalgeist: " + n.idea)
	if not tips.is_empty():
		head.tooltip_text = "\n".join(tips)
		head.mouse_filter = Control.MOUSE_FILTER_STOP
	var sum: Button = m._btn("📈 Gesamt", _overview, "Gesamtwirkung von Regierung, Haushalt, Ständen und Reich")
	sum.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.side_box.add_child(m._row([head, sum]))
	sum.size_flags_horizontal = Control.SIZE_SHRINK_END
	sum.clip_text = false
	sum.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	sum.add_theme_font_size_override("font_size", 15)
	var fe: Dictionary = gv.form_effects(me)
	if not fe.is_empty():
		var fl: Control = TechScreen.effects_rich(fe, 14)
		fl.tooltip_text = "Wirkung der Staatsform %s (dauerhaft)" % gv.form_name(me)
		fl.mouse_filter = Control.MOUSE_FILTER_STOP
		m.side_box.add_child(fl)
	var tabs := []
	for t in TABS:
		var b: Button = m._btn(t[1], _select.bind(t[0]))
		b.clip_text = false
		b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		b.add_theme_font_size_override("font_size", 14)
		if t[0] == tab:
			b.add_theme_stylebox_override("normal", UiTheme.box("button_pressed", 10))
		if _tab_has_action(g, n, t[0]):
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		tabs.append(b)
	m.side_box.add_child(m._row(tabs))
	match tab:
		"haushalt":
			_build_budget(g, gv, n)
		"hof":
			_build_court(g, gv, me, n)
		"recht":
			_build_law(g, gv, n)
		"rat":
			if council == null:
				council = CouncilScreen.new(m)
			council.build(g, n)
		_:
			_build_estates(gv)


func _select(t: String) -> void:
	tab = t
	m._refresh()


## Gold text on a tab: something there can be done now (free slot, open reform) or needs care (angry estate).
func _tab_has_action(g, n, t: String) -> bool:
	var gv = g.govt
	match t:
		"haushalt":
			return gv.budget_free(n) > 0
		"rat":
			return CouncilScreen.can_act(g, n)
		"hof":
			if n.gov.advisors.size() < gv.advisor_slots(g, n):
				for a in gv.advisor_pool(g, n.tag):
					if gv.advisor_block(g, n.tag, a.id) == "":
						return true
			if n.gov.companies.size() < gv.company_slots(g, n):
				for c in gv.company_pool(g, n.tag):
					if gv.company_block(g, n.tag, c.id) == "":
						return true
		"recht":
			for tier in gv.open_reform_tiers(g, n):
				if n.adm >= gv.reform_cost(g, n, tier):
					return true
		"staende":
			for e in gv.estates:
				if gv.estate_tier(n, e.id) == "angry":
					return true
	return false


func _section(text: String, tip: String = "") -> void:
	var l: Label = m._lbl(text, 20)
	if tip != "":
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_STOP
	m.side_box.add_child(l)


## State budget: the pool of budget points (from taxes, rank and administration), the tax step, then one card
## per post with its points (pips) and -/+ buttons. Every press rebuilds the tab, so pool and costs stay live.
func _build_budget(g, gv, n) -> void:
	var pp: Array = gv.budget_points_parts(n)
	var tot: int = int(pp[0])
	var used: int = gv.budget_used(n)
	var lines := []
	for e in pp[1]:
		if int(e[1]) != 0:
			lines.append("%s\t%+d" % [e[0], int(e[1])])
	var head: Label = m._lbl("🎯 Budgetpunkte: %d von %d verteilt%s" % [used, tot, (" · %d frei" % (tot - used)) if tot > used else ""], 18,
			Color(0.6, 0.9, 0.6) if tot > used else Color(0.95, 0.85, 0.55))
	head.tooltip_text = "🎯 Budgetpunkte %d\n%s\nHöhere Steuern, ein höherer Rang und Verwaltungs-Technologie bringen mehr Punkte, zwei weitere lassen sich kaufen." % [tot, "\n".join(lines)]
	head.mouse_filter = Control.MOUSE_FILTER_STOP
	m.side_box.add_child(head)
	m.side_box.add_child(m._lbl("Steuern füllen den Topf, die Posten teilen ihn sich. Der erste Punkt eines Postens wirkt voll, jeder weitere weniger (100 / 80 / 60 / 40 %). Breit verteilen lohnt sich, Spezialisieren kostet.", 14, Color(0.65, 0.68, 0.75)))
	m.side_box.add_child(_buy_card(g, gv, n))
	m.side_box.add_child(_tax_card(gv.budget_by_id["steuern"]))
	for b in gv.posts():
		m.side_box.add_child(_post_card(b))
	var c: float = gv.budget_cost(g, n)
	m.side_box.add_child(m._lbl("Haushalt gesamt (mit Rat): %s %+.2f Gold pro Monat" % [Icons.emoji("gold"), -c], 15,
			Color(0.95, 0.6, 0.55) if c > 0.0 else Color(0.6, 0.9, 0.6)))


## Buy permanent extra points with administrative power and gold (limited, every one costs more).
func _buy_card(g, gv, n) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card(""))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	pc.add_child(v)
	var have: int = gv.budget_bought(n)
	var mx: int = gv.budget_buy_max()
	v.add_child(m._lbl("🎯 Zusatzpunkte kaufen: %d von %d" % [have, mx], 17))
	if have >= mx:
		v.add_child(m._lbl("Alle Zusatzpunkte gekauft. Mehr Punkte kommen mit Rang, Verwaltungs-Technologie und Boni.", 14, Color(0.65, 0.68, 0.75)))
		return pc
	var c: Array = gv.budget_buy_cost(g, n)
	var why: String = gv.budget_buy_block(g, g.player)
	var bt: Button = m._btn("+1 🎯 für %d %s und %d %s" % [c[0], Icons.emoji("adm"), c[1], Icons.emoji("gold")], func():
		gv.budget_buy(g, g.player)
		m._refresh(), "Dauerhaft ein Budgetpunkt mehr. Der nächste kostet mehr." + (("\n❌ " + why) if why != "" else ""), why != "")
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(bt)
	return pc


func _set_budget(id: String, step: int) -> void:
	var g = m.game
	g.govt.set_budget(g, g.player, id, step)
	m._refresh()


## Taxes: five step buttons; the chosen one is highlighted, each shows the budget points it gives.
func _tax_card(b: Dictionary) -> Control:
	var g = m.game
	var gv = g.govt
	var n = g.nations[g.player]
	var cur: int = gv.budget_step(n, b.id)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card("gold"))
	pc.tooltip_text = b.get("text", "")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	pc.add_child(v)
	var d: int = cur - gv.budget_default()
	v.add_child(m._lbl("%s %s: %s%s" % [b.get("icon", "💰"), b.name, b.steps[cur], (" (%+d 🎯)" % d) if d != 0 else ""], 17))
	var row := []
	for i in b.steps.size():
		var dd: int = i - gv.budget_default()
		var cut: int = gv.budget_used(n) - (gv.budget_points(n) + i - cur)
		var bt: Button = m._btn("%s\n%s" % [b.steps[i], ("%+d 🎯" % dd) if dd != 0 else "±0"], _set_budget.bind(b.id, i),
				"%s: %s\n%s" % [b.name, b.steps[i], _eff_text(gv.budget_effects(b.id, i))] + (("\n⚠ Kürzt deine Posten um %d Punkt%s." % [cut, "e" if cut > 1 else ""]) if cut > 0 else ""))
		bt.add_theme_font_size_override("font_size", 12)
		bt.custom_minimum_size.x = 0
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if i == cur:
			bt.add_theme_stylebox_override("normal", UiTheme.box("button_pressed", 6))
			bt.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		row.append(bt)
	v.add_child(m._row(row))
	var eff: Dictionary = gv.budget_effects(b.id, cur)
	if not eff.is_empty():
		v.add_child(TechScreen.effects_rich(eff, 15))
	return pc


## One post: icon, name, level, pips (filled = points), - and + buttons, live effects and gold per month.
func _post_card(b: Dictionary) -> Control:
	var g = m.game
	var gv = g.govt
	var n = g.nations[g.player]
	var pts: int = gv.budget_step(n, b.id)
	var mx: int = gv.budget_max(b.id)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card("good" if pts >= 3 else ""))
	pc.tooltip_text = "%s\nVolle Förderung (%d Punkte): %s" % [b.get("text", ""), mx, _eff_text(gv.budget_effects(b.id, mx))]
	pc.mouse_filter = Control.MOUSE_FILTER_PASS
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	pc.add_child(v)
	# one row: name and level, then - pips +; effects and gold below
	var title: Label = m._lbl("%s %s\n%s" % [b.get("icon", ""), b.name, b.steps[pts]], 16)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var minus: Button = m._btn("−", _set_budget.bind(b.id, pts - 1), "Einen Punkt abziehen", pts <= 0)
	var why: String = gv.budget_block(n, b.id, pts + 1) if pts < mx else "Höchststufe."
	var nxt: Dictionary = gv.budget_effects(b.id, pts + 1) if pts < mx else {}
	var plus: Button = m._btn("+", _set_budget.bind(b.id, pts + 1), ("Nächster Punkt: %s\n%s\n%+.2f Gold/Monat" % [b.steps[mini(pts + 1, mx)], _eff_text(nxt),
			-gv.budget_slider_cost(n, b.id, pts + 1)] if pts < mx else "") + (("\n❌ " + why) if why != "" else ""), why != "")
	for bt in [minus, plus]:
		bt.custom_minimum_size = Vector2(60, 60) if m._big() else Vector2(46, 46)
		bt.add_theme_font_size_override("font_size", 22)
	# pips: one small square per point, gold when spent
	var pl := HBoxContainer.new()
	pl.add_theme_constant_override("separation", 4)
	pl.alignment = BoxContainer.ALIGNMENT_CENTER
	pl.custom_minimum_size.x = 84
	for i in mx:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(16, 16)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.color = Color(0.95, 0.78, 0.3) if i < pts else Color(0.3, 0.27, 0.23)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pl.add_child(pip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(title)
	row.add_child(minus)
	row.add_child(pl)
	row.add_child(plus)
	v.add_child(row)
	var cost: float = gv.budget_slider_cost(n, b.id, pts)
	if absf(cost) >= 0.01:
		v.add_child(m._lbl("%s %+.2f Gold pro Monat" % [Icons.emoji("gold"), -cost], 13, Color(0.95, 0.6, 0.55)))
	var eff: Dictionary = gv.budget_effects(b.id, pts)
	if not eff.is_empty():
		v.add_child(TechScreen.effects_rich(eff, 15))
	elif not nxt.is_empty():
		v.add_child(m._lbl("Erster Punkt: " + _eff_text(nxt), 13, Color(0.65, 0.68, 0.75)))
	return pc


## Effects as one short line ("Technologiekosten −5 %, ...").
func _eff_text(eff: Dictionary) -> String:
	var parts := []
	for k in eff:
		var l: Array = Tech.LABELS.get(k, [k, false, true])
		var val: float = float(eff[k])
		parts.append("%s %s" % [l[0], ("%+.0f %%" % (val * 100.0)) if l[1] else ("%+.2f" % val).trim_suffix("0").trim_suffix(".0")])
	return ", ".join(parts) if not parts.is_empty() else "keine Wirkung"


func _build_court(g, gv, me: String, n) -> void:
	var h: Dictionary = n.gov.get("heir", {})
	if not h.is_empty():
		var title: String = gv.heir_title(me)
		_section("👑 %s" % title, "Übernimmt die Herrschaft, wenn die Zeit des Herrschers endet. Seine Fähigkeiten bestimmen dann die Punkte pro Monat. " + _regency_tip(gv))
		var sub := "📜%d 🕊️%d ⚔️%d · übernimmt in ca. %d Jahren" % [int(h.adm), int(h.dip), int(h.mil), n.ruler.years]
		sub += _age_note(g, gv, n)
		var ht: String = str(h.get("trait", ""))
		var hname: String = str(h.name) if str(h.name) != "" else title
		if ht != "":
			hname += " · " + gv.trait_name(ht)
		var card := _card(hname, sub, gv.trait_effects(ht), false, "Erziehen", _heir, true, "tab_nation", gv.trait_text(ht))
		if g.POWERS.any(func(k): return gv.educate_block(g, me, k) == ""):
			card.get_child(0).get_child(1).add_theme_color_override("font_color", UiTheme.GOLD)
		m.side_box.add_child(card)
	m.side_box.add_child(CouncilScreen.strip(m, g, n, ["education"]))
	_section("🎓 Berater (%d/%d)" % [n.gov.advisors.size(), gv.advisor_slots(g, n)],
			"Kosten %d Punkte der jeweiligen Art. Historische Persönlichkeiten dienen nur zu ihren Lebzeiten." % gv.advisor_cost(g, n, ""))
	for id in n.gov.advisors:
		var a: Dictionary = gv.adv_by_id[id]
		var lvl: int = gv.advisor_skill(n, id)
		var sub: String = "%s Stufe %d · %s" % [Icons.emoji(a.type), lvl, "historisch, bis %d" % int(a.to) if a.has("to") else "seit %d Jahren" % gv.service_years(g, n, id)]
		var card := _card(a.name, sub, gv.advisor_effects(id, lvl), a.has("tag"), "Fördern", _advisor.bind(id), false, a.type, a.get("text", ""))
		if gv.promote_block(g, me, id) == "":
			card.get_child(0).get_child(1).add_theme_color_override("font_color", UiTheme.GOLD)
		m.side_box.add_child(card)
	var free: int = gv.advisor_slots(g, n) - n.gov.advisors.size()
	if free > 0:
		m.side_box.add_child(m._btn("➕ Berater ernennen (%d frei, %d Punkte)" % [free, gv.advisor_cost(g, n, "")], _pick_advisor))
	_section("🏦 Kompanien (%d/%d)" % [n.gov.companies.size(), gv.company_slots(g, n)],
			"Mit Gold gegründet, danach bis Stufe %d ausbaubar. Ein dritter Platz kommt mit der Technologie Aktiengesellschaften." % gv.max_invest())
	for id in n.gov.companies:
		var c: Dictionary = gv.comp_by_id[id]
		var lvl: int = gv.invest_level(n, id)
		m.side_box.add_child(_card(c.name, "Stufe %d von %d" % [lvl, gv.max_invest()], gv.company_effects(id, lvl),
				c.has("tag"), "Investieren", _invest.bind(id), false, "company", c.get("text", "")))
	var cfree: int = gv.company_slots(g, n) - n.gov.companies.size()
	if cfree > 0:
		m.side_box.add_child(m._btn("➕ Kompanie gründen (%d frei, %d %s)" % [cfree, gv.company_cost(g, n, ""), Icons.emoji("gold")], _pick_company))


func _build_law(g, gv, n) -> void:
	_section("📜 Gesetze", "Ein Wechsel kostet Punkte und ist danach %d Jahre gesperrt." % int(gv.cfg.get("law_cooldown_years", 10)))
	for l in gv.laws:
		var o: Dictionary = gv.law_option(l.id, n.gov.laws[l.id])
		var cd: int = gv.law_cooldown_left(g, n, l.id)
		var sub: String = l.name + (" · änderbar in " + _wait(cd) if cd > 0 else _alternatives(l.options.filter(
				func(x): return x.id != o.id and gv.law_block(g, n.tag, l.id, x.id) == "").size()))
		m.side_box.add_child(_card(o.name, sub, o.effects, false, "Ändern", _pick_law.bind(l.id), true, "law_" + l.id,
				"%s: %s\n%s: %s" % [l.name, l.get("text", ""), o.name, o.get("text", "")]))
	_section("🏛️ Staatsreformen", "Dauerhafte Reformen in vier Stufen, jede ab einem bestimmten Jahr. Pro Stufe gilt eine Reform, bezahlt mit Verwaltungspunkten. Ein späterer Wechsel kostet erneut und ist nur alle %d Jahre möglich." % int(gv.cfg.get("reform_change_years", 25)))
	var locked := []
	for t in gv.reforms:
		if n.gov.reforms.has(t.id):
			var o: Dictionary = gv.reform_option(t.id, n.gov.reforms[t.id])
			var cd: int = gv.reform_cooldown_left(g, n, t.id)
			var sub: String = t.name + (" · änderbar in " + _wait(cd) if cd > 0 else "")
			m.side_box.add_child(_card(o.name, sub, o.effects, false, "Ändern", _pick_reform.bind(t.id), true, "reform_" + t.id,
					"%s: %s\n%s: %s" % [t.name, t.get("text", ""), o.name, o.get("text", "")]))
		elif g.year() >= int(t.year):
			var rb: Button = m._btn("➕ %s: Reform wählen (%d %s)" % [t.name, gv.reform_cost(g, n, t.id), Icons.emoji("adm")], _pick_reform.bind(t.id), t.get("text", ""))
			rb.add_theme_color_override("font_color", UiTheme.GOLD)
			m.side_box.add_child(rb)
		else:
			locked.append("%s ab %d" % [t.name, int(t.year)])
	if not locked.is_empty():
		m.side_box.add_child(m._lbl("🔒 " + ", ".join(locked), 14, Color(0.65, 0.68, 0.75)))
	_section("🏛 Staatsform", "Ein Wechsel der Staatsform kostet %d Verwaltungspunkte und %d Prestige, ist nur im Frieden möglich und danach %d Jahre gesperrt. Gewechselt wird nur innerhalb der Familie (Monarchie, Republik, Kirche, Stämme)." % [
			int(gv.cfg.get("form_change_cost", 250)), int(gv.cfg.get("form_change_prestige", 20)), int(gv.cfg.get("form_change_years", 40))])
	var fcd: int = gv.form_cooldown_left(g, n)
	var fopts: Array = gv.form_change_options(n.tag)
	var fopen: int = fopts.filter(func(c): return gv.form_change_block(g, n.tag, c.form) == "").size()
	var fsub: String = "Staatsform"
	if fcd > 0:
		fsub += " · änderbar in " + _wait(fcd)
	elif fopen > 0:
		fsub += _alternatives(fopen)
	elif not fopts.is_empty():
		# say why nothing is possible right now (first reason, e.g. war, points, prestige or year)
		fsub += " · " + gv.form_change_block(g, n.tag, fopts[0].form).trim_suffix(".")
	else:
		fsub += " · kein Wechsel möglich"
	m.side_box.add_child(_card(gv.form_name(n.tag), fsub, gv.form_effects(n.tag), false, "Ändern", _pick_form, true, "tab_nation"))


func _pick_form() -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	m._open_modal()
	m.modal_box.add_child(m._lbl("🏛 Staatsform ändern", 26))
	m.modal_box.add_child(m._lbl("Jetzt: %s. Kosten %d %s und %d Prestige." % [gv.form_name(me), gv.form_change_cost(g, g.nations[me]),
			Icons.emoji("adm"), int(gv.cfg.get("form_change_prestige", 20))], 16))
	var opts: Array = gv.form_change_options(me)
	if opts.is_empty():
		m.modal_box.add_child(m._lbl("Von dieser Staatsform aus ist kein Wechsel möglich.", 16, Color(0.65, 0.68, 0.75)))
	for c in opts:
		var eff: Dictionary = gv.cfg.get("form_effects", {}).get(c.form, {})
		m.modal_box.add_child(_choice(c.form, c.text, eff, false, "Wechseln", gv.form_change_block(g, me, c.form), func():
			var err: String = gv.change_form(g, me, c.form)
			m._close_modal()
			m._act(err, "🏛 Neue Staatsform: %s" % c.form)))
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _build_estates(gv) -> void:
	var est_tip := "Die Zufriedenheit wandert langsam zum Zielwert (50 plus Wirkung von Gesetzen, Beratern, Kompanien und Technologien). Ab %d ist ein Stand treu und gibt Boni, unter %d ist er zornig und schadet, unter %d drohen Forderungen." % [
			int(gv.cfg.get("estate_loyal", 60)), int(gv.cfg.get("estate_angry", 30)), int(gv.cfg.get("estate_crisis", 25))]
	m.side_box.add_child(m._lbl("Gesetze, Berater und Kompanien verschieben den Zielwert. Langes Drücken erklärt mehr.", 14, Color(0.65, 0.68, 0.75)))
	for e in gv.estates:
		m.side_box.add_child(_estate_card(e, est_tip))


## Popup with everything the government side adds up to, split by source.
func _overview() -> void:
	var g = m.game
	var n = g.nations[g.player]
	m._open_modal()
	m.modal_box.add_child(m._lbl("📈 Gesamtwirkung", 26))
	var srcs: Array = g.govt.gov_sources(n).filter(func(s): return not s[1].is_empty())
	for src in [["budget", "💰 Haushalt"], ["estates", "👥 Stände"], ["empire", "👑 Reichsreformen"]]:
		if not n.bonus.get(src[0], {}).is_empty():
			srcs.append([src[1], n.bonus[src[0]]])
	if srcs.is_empty():
		m.modal_box.add_child(m._lbl("Noch keine Boni.", 16, Color(0.65, 0.68, 0.75)))
	for src in srcs:
		m.modal_box.add_child(m._lbl(src[0], 18))
		m.modal_box.add_child(TechScreen.effects_rich(src[1], 16))
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _regency_tip(gv) -> String:
	return "Ist er beim Thronwechsel jünger als %d, regiert bis zur Volljährigkeit ein Regentschaftsrat: %s. Wahlmonarchien und Republiken kennen keine Regentschaft." % [
			gv.regency_age(), Tech.effects_text(gv.cfg.get("regency_effects", {}))]


## " · 12 Jahre alt", plus a regency warning when the heir would still be a child at the expected succession.
func _age_note(g, gv, n) -> String:
	var age: int = gv.heir_age(g, n)
	if age >= 99:
		return ""
	var t := " · %d Jahre alt" % age
	if age + int(n.ruler.years) < gv.regency_age() and not gv.cfg.get("elective_forms", []).has(gv.form_name(n.tag)):
		t += " · droht Regentschaft"
	return t


## Cooldown as "8 Monaten" or, from two years on, "10 Jahren".
func _wait(months: int) -> String:
	return "%d Jahren" % ceili(months / 12.0) if months >= 24 else "%d Monaten" % months


## " · n weitere möglich" for a law card, so open choices show without opening the popup.
func _alternatives(k: int) -> String:
	return " · %d weitere möglich" % k if k > 0 else ""


## `compact`: smaller title and button, for the long law and reform lists.
## icon: key of a pixel icon (assets/art/icons) shown before the title; tip: flavour text on hover / long press.
func _card(title: String, sub: String, eff: Dictionary, national: bool, action: String, cb: Callable, compact: bool = false, icon: String = "", tip: String = "") -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card("gold" if national else ""))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	pc.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	var tl: Label = m._lbl(("⭐ " if national else "") + title, 16 if compact else 18)
	var tex: Texture2D = Icons.texture(icon) if icon != "" else null
	if tex != null:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 6)
		th.add_child(m._icon_rect(tex, 28 if compact else 32))
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		th.add_child(tl)
		v.add_child(th)
	else:
		v.add_child(tl)
	if tip != "":
		pc.tooltip_text = tip
		pc.mouse_filter = Control.MOUSE_FILTER_STOP
	if sub != "":
		v.add_child(m._lbl(sub, 13 if compact else 14, Color(0.72, 0.75, 0.82)))
	# a default option without effects needs no "keine Wirkung" line
	if not eff.is_empty():
		v.add_child(TechScreen.effects_rich(eff, 15))
	var b: Button = m._btn(action, cb)
	b.clip_text = false
	b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 15)
	if compact:
		b.custom_minimum_size.y = 40
	h.add_child(b)
	return pc


## replaced: effects that go away when this is chosen (the law option or reform in force now).
func _choice(title: String, sub: String, eff: Dictionary, national: bool, label: String, err: String, cb: Callable, replaced = null, icon: String = "") -> Control:
	var card := _card(title, sub, eff, national, label, cb, false, icon)
	var b: Button = card.get_child(0).get_child(1)
	b.disabled = err != ""
	if replaced != null:
		var note := estate_note(eff, replaced)
		if note != "":
			card.get_child(0).get_child(0).add_child(m._lbl(note, 13, Color(0.95, 0.72, 0.5)))
	if err != "":
		card.get_child(0).get_child(0).add_child(m._lbl(err, 14, Color(0.95, 0.6, 0.55)))
	return card


## For every estate this choice makes less content: where its satisfaction target would end up.
## "⚖️ Würde setzen: Adel Ziel 55 → 45 (jetzt 52, zornig)". Empty when no estate loses.
func estate_note(eff: Dictionary, replaced: Dictionary = {}) -> String:
	var g = m.game
	var gv = g.govt
	var n = g.nations[g.player]
	var parts := []
	for e in gv.estates:
		var k: String = "estate_" + e.id
		var d: float = float(eff.get(k, 0.0)) - float(replaced.get(k, 0.0))
		if d > -0.5:
			continue
		var t: float = gv.estate_target(g, n, e.id)
		var to: float = clampf(t + d, 0.0, 100.0)
		var angry: bool = to < float(gv.cfg.get("estate_angry", 30))
		parts.append("%s Ziel %d → %d (jetzt %d%s)" % [e.name, roundi(t), roundi(to), roundi(n.gov.estates.get(e.id, 50.0)), ", wird zornig" if angry else ""])
	return "" if parts.is_empty() else "⚖️ Würde setzen: " + " · ".join(parts)


## Heir popup: skills next to the ruler's, one education per year in the chosen field.
func _heir() -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var h: Dictionary = n.gov.heir
	var title: String = gv.heir_title(me)
	m._open_modal()
	var box: VBoxContainer = m.modal_box
	box.add_child(m._lbl("👑 %s: %s" % [title, str(h.name) if str(h.name) != "" else "unbenannt"], 26))
	box.add_child(m._lbl("Übernimmt in ca. %d Jahren. Einmal im Jahr kannst du ihn in einem Fach unterrichten lassen: +1 auf diese Fähigkeit (höchstens %d). Jede Stufe macht den nächsten Unterricht teurer." % [
			n.ruler.years, int(g.bal.ruler_max)], 15, Color(0.72, 0.75, 0.82)))
	var note := _age_note(g, gv, n)
	if note != "":
		box.add_child(m._lbl(note.trim_prefix(" · "), 15, UiTheme.GOLD if note.contains("Regentschaft") else Color(0.72, 0.75, 0.82)))
		if note.contains("Regentschaft"):
			box.add_child(m._lbl(_regency_tip(gv), 14, Color(0.72, 0.75, 0.82)))
	var ht: String = str(h.get("trait", ""))
	if ht != "":
		box.add_child(m._lbl("Eigenschaft: " + gv.trait_name(ht), 18))
		box.add_child(TechScreen.effects_rich(gv.trait_effects(ht), 16))
	var names := {"adm": "Verwaltung", "dip": "Diplomatie", "mil": "Militär"}
	for k in g.POWERS:
		var v: int = int(h[k])
		var err: String = gv.educate_block(g, me, k)
		var line := "%s%s: %d (Herrscher %d)" % [Icons.prefix(k), names[k], v, int(n.ruler[k])]
		var l: Label = m._lbl(line, 17)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var label: String = "Voll" if v >= int(g.bal.ruler_max) else "+1 für %d %s" % [gv.educate_cost(g, n, k), Icons.emoji(k)]
		var b: Button = m._btn(label, func():
			var e: String = gv.educate(g, me, k)
			m._act(e, "🎓 %s lernt %s" % [title, names[k]])
			if e == "":
				_heir(), err if err != "" else "Ein Jahr Unterricht in %s" % names[k], err != "")
		box.add_child(m._row([l, b]))
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		b.clip_text = false
		b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	if int(h.get("edu", 0)) == g.year():
		box.add_child(m._lbl("Dieses Jahr schon unterrichtet, wieder ab %d." % (g.year() + 1), 15, Color(1.0, 0.75, 0.45)))
	var derr: String = gv.disinherit_block(g, me)
	var dis: Button = m._btn("Enterben (−%d Prestige)" % int(gv.cfg.get("heir_disinherit_prestige", 25)), func():
		var e: String = gv.disinherit(g, me)
		m._act(e, "👑 Neuer %s: %s" % [title, str(n.gov.heir.get("name", ""))])
		if e == "":
			_heir(), derr if derr != "" else "Ein anderer %s wird benannt (zufällige Fähigkeiten). Höchstens alle %d Jahre." % [title, int(gv.cfg.get("heir_disinherit_years", 10))], derr != "")
	box.add_child(m._row([dis, m._btn("Schließen", m._close_modal)]))


## Advisor popup: current and next skill level, promote and dismiss.
func _advisor(id: String) -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var a: Dictionary = gv.adv_by_id[id]
	var lvl: int = gv.advisor_skill(n, id)
	m._open_modal()
	var box: VBoxContainer = m.modal_box
	box.add_child(m._lbl("🎓 " + a.name, 26))
	var life: String = "Historische Persönlichkeit, dient bis %d." % int(a.to) if a.has("to") else \
			"Dient seit %d Jahren. Ab %d Dienstjahren kann er in den Ruhestand gehen; ein Schüler übernimmt dann eine Stufe tiefer." % [gv.service_years(g, n, id), int(gv.cfg.get("advisor_retire_years", 20))]
	box.add_child(m._lbl(life, 15, Color(0.72, 0.75, 0.82)))
	box.add_child(m._lbl("Stufe %d von %d" % [lvl, gv.max_skill()], 20))
	box.add_child(TechScreen.effects_rich(gv.advisor_effects(id, lvl), 18))
	var go: Button
	var err := ""
	if lvl < gv.max_skill():
		var bad: String = "Nachteile entfallen" if lvl + 1 >= gv.max_skill() else "Nachteile bleiben (entfallen auf Stufe %d)" % gv.max_skill()
		box.add_child(m._lbl("Stufe %d für %d %s: Vorteile +%d %%, %s" % [lvl + 1, gv.promote_cost(g, n, id), Icons.emoji(a.type), roundi(float(gv.cfg.get("advisor_skill_step", 0.5)) * 100.0), bad], 20))
		box.add_child(TechScreen.effects_rich(gv.advisor_effects(id, lvl + 1), 18))
		err = gv.promote_block(g, me, id)
		go = m._btn("⭐ Fördern", func():
			var e: String = gv.promote(g, me, id)
			m._close_modal()
			m._act(e, "⭐ %s auf Stufe %d gefördert" % [a.name, lvl + 1]))
		go.disabled = err != ""
		m._primary(go)
	if err != "":
		box.add_child(m._lbl(err, 14, Color(0.95, 0.6, 0.55)))
	var row := [m._btn("Entlassen", func():
		gv.dismiss(g, me, id)
		m._close_modal()
		m._act("", "🎓 %s entlassen" % a.name)), m._btn("Schließen", m._close_modal)]
	if go != null:
		row.push_front(go)
	box.add_child(m._row(row))


## Advisor picker, filtered by power type ("" = all) so the list of ~50 stays short.
func _pick_advisor(kind: String = "") -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	m._open_modal()
	m.modal_box.add_child(m._lbl("🎓 Berater ernennen", 26))
	m.modal_box.add_child(m._lbl("Kosten: %d Punkte der jeweiligen Art. Historische Persönlichkeiten dienen nur zu ihren Lebzeiten." % gv.advisor_cost(g, n, ""), 16))
	var pool: Array = gv.advisor_pool(g, me).filter(func(a): return not n.gov.advisors.has(a.id))
	var tabs := []
	for k in ["", "adm", "dip", "mil"]:
		var cnt: int = pool.filter(func(a): return k == "" or a.type == k).size()
		var b: Button = m._btn("Alle %d" % cnt if k == "" else "%s %d" % [Icons.emoji(k), cnt], _pick_advisor.bind(k),
				"Alle Berater" if k == "" else POWER_NAMES[k])
		if k == kind:
			b.add_theme_color_override("font_color", UiTheme.GOLD)
		tabs.append(b)
	m.modal_box.add_child(m._row(tabs))
	pool = pool.filter(func(a): return kind == "" or a.type == kind)
	# Historical figures first, then what you can afford right now.
	pool.sort_custom(func(x, y):
		if x.has("tag") != y.has("tag"):
			return x.has("tag")
		return gv.advisor_block(g, me, x.id) == "" and gv.advisor_block(g, me, y.id) != "")
	for a in pool:
		var sub: String = "%s %d %s" % [Icons.emoji(a.type), gv.advisor_cost(g, n, a.id), POWER_NAMES[a.type]] + (" · lebt bis %d" % int(a.to) if a.has("to") else "")
		if a.has("text"):
			sub += "\n" + a.text
		m.modal_box.add_child(_choice(a.name, sub, a.effects, a.has("tag"), "Ernennen", gv.advisor_block(g, me, a.id), func():
			var err: String = gv.hire(g, me, a.id)
			m._close_modal()
			m._act(err, "🎓 %s tritt in den Rat ein" % a.name), {}, a.type))
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _pick_company() -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	m._open_modal()
	m.modal_box.add_child(m._lbl("🏦 Kompanie gründen", 26))
	m.modal_box.add_child(m._lbl("Kosten: %d %s (steigt langsam mit den Jahren und ein wenig mit dem Einkommen). Kompanien bleiben, bis du sie auflöst." % [
			gv.company_cost(g, n, ""), Icons.emoji("gold")], 16))
	var pool: Array = gv.company_pool(g, me).duplicate()
	pool.sort_custom(func(x, y): return x.has("tag") and not y.has("tag"))
	for c in pool:
		if n.gov.companies.has(c.id):
			continue
		m.modal_box.add_child(_choice(c.name, c.get("text", ""), c.effects, c.has("tag"), "Gründen", gv.company_block(g, me, c.id), func():
			var err: String = gv.found_company(g, me, c.id)
			m._close_modal()
			m._act(err, "🏦 %s gegründet" % c.name), {}, "company"))
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _pick_law(law_id: String) -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var l: Dictionary = gv.law_by_id[law_id]
	m._open_modal()
	m.modal_box.add_child(_modal_head("law_" + law_id, l.name, l.get("text", "")))
	m.modal_box.add_child(m._lbl("Ein Wechsel kostet %d %s und ist danach %d Jahre gesperrt." % [
			gv.law_cost(g, n, law_id), Icons.emoji(l.power), int(gv.cfg.get("law_cooldown_years", 10))], 16))
	for o in l.options:
		var current: bool = n.gov.laws[law_id] == o.id
		var sub: String = o.get("text", "")
		if o.has("req"):
			sub += " (benötigt %s)" % g.tree.by_id[o.req].name
		var err: String = "" if current else gv.law_block(g, me, law_id, o.id)
		var card := _choice(o.name, sub, o.effects, false, "In Kraft" if current else "Einführen", err, func():
			var e: String = gv.set_law(g, me, law_id, o.id)
			m._close_modal()
			m._act(e, "📜 %s: %s" % [l.name, o.name]), {} if current else _option_effects(l, n.gov.laws[law_id]))
		if current:
			card.get_child(0).get_child(1).disabled = true
		m.modal_box.add_child(card)
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _pick_reform(tier: String) -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var t: Dictionary = gv.reform_by_id[tier]
	m._open_modal()
	m.modal_box.add_child(_modal_head("reform_" + tier, t.name, t.get("text", "")))
	m.modal_box.add_child(m._lbl("Kostet %d %s. Ein späterer Wechsel kostet erneut und ist nur alle %d Jahre möglich." % [
			gv.reform_cost(g, n, tier), Icons.emoji("adm"), int(gv.cfg.get("reform_change_years", 25))], 16))
	for o in t.options:
		var current: bool = n.gov.reforms.get(tier, "") == o.id
		var err: String = "" if current else gv.reform_block(g, me, tier, o.id)
		var card := _choice(o.name, o.get("text", ""), o.effects, false, "Eingeführt" if current else "Einführen", err, func():
			var e: String = gv.enact_reform(g, me, tier, o.id)
			m._close_modal()
			m._act(e, "🏛️ %s: %s" % [t.name, o.name]), {} if current else _option_effects(t, n.gov.reforms.get(tier, "")))
		if current:
			card.get_child(0).get_child(1).disabled = true
		m.modal_box.add_child(card)
	m.modal_box.add_child(m._btn("Schließen", m._close_modal))


func _option_effects(group: Dictionary, opt_id: String) -> Dictionary:
	for o in group.get("options", []):
		if o.id == opt_id:
			return o.get("effects", {})
	return {}


## Popup title with a pixel icon and a one-line flavour text.
func _modal_head(icon: String, title: String, text: String) -> Control:
	var v := VBoxContainer.new()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var tex: Texture2D = Icons.texture(icon)
	if tex != null:
		h.add_child(m._icon_rect(tex, 44))
	var l: Label = m._lbl(title, 26)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	v.add_child(h)
	if text != "":
		v.add_child(m._lbl(text, 16, Color(0.85, 0.82, 0.68)))
	return v


## Investment popup: a slider picks the target level, the preview shows effects and price live.
func _invest(id: String) -> void:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var c: Dictionary = gv.comp_by_id[id]
	var cur: int = gv.invest_level(n, id)
	m._open_modal()
	var box: VBoxContainer = m.modal_box
	box.add_child(m._lbl("🏦 " + c.name, 26))
	box.add_child(m._lbl(c.get("text", ""), 16, Color(0.85, 0.85, 0.75)))
	box.add_child(m._lbl("Jede Stufe steigert die Vorteile um %d %%, die Nachteile bleiben gleich. Auf der höchsten Stufe (%d) entfallen die Nachteile. Auflösen gibt kein Gold zurück." % [roundi(float(gv.cfg.get("invest_step", 0.5)) * 100.0), gv.max_invest()], 15, Color(0.72, 0.75, 0.82)))
	var preview := VBoxContainer.new()
	var go: Button
	if cur < gv.max_invest():
		var slider := HSlider.new()
		slider.min_value = cur
		slider.max_value = gv.max_invest()
		slider.step = 1
		slider.value = cur + 1
		slider.tick_count = gv.max_invest() - cur + 1
		slider.ticks_on_borders = true
		slider.custom_minimum_size = Vector2(0, 56 if m._big() else 44)
		slider.focus_mode = Control.FOCUS_NONE
		slider.scrollable = false  # the mouse wheel scrolls the panel, it never moves a slider
		box.add_child(slider)
		box.add_child(preview)
		go = m._btn("", func():
			var err: String = gv.invest(g, me, id, int(slider.value))
			m._close_modal()
			m._act(err, "🏦 %s auf Stufe %d ausgebaut" % [c.name, int(slider.value)]))
		go.set_meta("confirm", true)
		var upd := func(v: float) -> void:
			_invest_preview(preview, go, id, cur, int(v))
		slider.value_changed.connect(upd)
		upd.call(slider.value)
	else:
		box.add_child(m._lbl("Höchste Stufe erreicht.", 18, Color(0.7, 0.95, 0.7)))
		box.add_child(TechScreen.effects_rich(gv.company_effects(id, cur), 18))
	var dissolve: Button = m._btn("Auflösen", func():
		gv.dissolve_company(g, me, id)
		m._close_modal()
		m._act("", "🏦 %s aufgelöst" % c.name))
	var row := [dissolve, m._btn("Schließen", m._close_modal)]
	if go != null:
		row.push_front(go)
	box.add_child(m._row(row))


func _invest_preview(preview: VBoxContainer, go: Button, id: String, cur: int, to: int) -> void:
	var g = m.game
	var gv = g.govt
	var n = g.nations[g.player]
	m._clear(preview)
	preview.add_child(m._lbl("Stufe %d → %d" % [cur, to], 20))
	preview.add_child(TechScreen.effects_rich(gv.company_effects(id, to), 18))
	var err: String = gv.invest_block(g, g.player, id, to)
	var cost: float = gv.invest_cost(g, n, id, to)
	go.text = "Investieren (%d %s)" % [cost, Icons.emoji("gold")]
	go.disabled = err != ""
	if err != "":
		preview.add_child(m._lbl(err, 15, Color(0.95, 0.6, 0.55)))


func _estate_card(e: Dictionary, tip: String) -> Control:
	var g = m.game
	var gv = g.govt
	var me: String = g.player
	var n = g.nations[me]
	var v: float = n.gov.estates[e.id]
	var target: float = gv.estate_target(g, n, e.id)
	var tier: String = gv.estate_tier(n, e.id)
	var tier_name: String = {"loyal": "treu", "neutral": "ruhig", "angry": "zornig"}[tier]
	var col: Color = {"loyal": Color(0.55, 0.85, 0.55), "neutral": Color(0.85, 0.8, 0.55), "angry": Color(0.95, 0.5, 0.45)}[tier]
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card({"loyal": "good", "angry": "bad"}.get(tier, "")))
	pc.tooltip_text = "%s: %s\n%s" % [e.name, e.text, tip]
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	pc.add_child(vb)
	var trend: String = "steigt auf" if target > v + 1.0 else ("sinkt auf" if target < v - 1.0 else "bleibt bei")
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	var etex: Texture2D = Icons.texture("estate_" + e.id)
	if etex != null:
		head.add_child(m._icon_rect(etex, 32))
	var hl: Label = m._lbl("%s · %s" % [e.name, tier_name], 18, col)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hl)
	vb.add_child(head)
	vb.add_child(m._lbl(e.text, 13, Color(0.8, 0.78, 0.66)))
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = v
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(col))
	vb.add_child(bar)
	vb.add_child(m._lbl("Zufriedenheit %d, %s %d" % [roundi(v), trend, roundi(target)], 14, Color(0.75, 0.78, 0.85)))
	var cur: Dictionary = e.get(tier, {}) if tier != "neutral" else {}
	if not cur.is_empty():
		vb.add_child(TechScreen.effects_rich(cur, 14))
	else:
		vb.add_child(m._lbl("Treu: %s\nZornig: %s" % [Tech.effects_text(e.loyal), Tech.effects_text(e.angry)], 13, Color(0.65, 0.68, 0.75)))
	var err: String = gv.concession_block(g, me, e.id)
	var b: Button = m._btn("Zugeständnis: +%d (%d %s)" % [int(gv.cfg.get("concession_amount", 20)), gv.concession_cost(g, n), Icons.emoji("gold")],
			func(): m._act(gv.grant_concession(g, me, e.id), "⚖️ Der Stand %s ist besänftigt" % e.name), err, err != "")
	b.add_theme_font_size_override("font_size", 15)
	vb.add_child(b)
	return pc

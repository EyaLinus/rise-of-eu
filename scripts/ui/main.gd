extends Control
## Root of the game UI. Builds all controls in code (no hand-written scenes),
## drives the monthly tick and shows panels/popups.

const Game = preload("res://scripts/core/game.gd")
const Data = preload("res://scripts/core/data.gd")
const MapView = preload("res://scripts/ui/map_view.gd")
const Icons = preload("res://scripts/ui/icons.gd")
const TechScreen = preload("res://scripts/ui/tech_screen.gd")
const Tech = preload("res://scripts/core/tech.gd")
const Faith = preload("res://scripts/core/religion.gd")
const Colonial = preload("res://scripts/core/colonial.gd")
const Tribes = preload("res://scripts/core/tribes.gd")
const Monuments = preload("res://scripts/core/monuments.gd")
const Landmarks = preload("res://scripts/core/landmarks.gd")
const Ages = preload("res://scripts/core/ages.gd")
const Formables = preload("res://scripts/core/formables.gd")
const Subjects = preload("res://scripts/core/subjects.gd")
const Warfare = preload("res://scripts/core/warfare.gd")
const Naval = preload("res://scripts/core/naval.gd")
const FirstSteps = preload("res://scripts/core/first_steps.gd")
const GovScreen = preload("res://scripts/ui/gov_screen.gd")
const CouncilScreen = preload("res://scripts/ui/council_screen.gd")
const DebugScreen = preload("res://scripts/ui/debug_screen.gd")
const Ledger = preload("res://scripts/core/ledger.gd")
const PixelEmoji = preload("res://scripts/ui/pixel_emoji.gd")
const Tooltips = preload("res://scripts/ui/tooltips.gd")
const QuickMenu = preload("res://scripts/ui/quick_menu.gd")
const AlertBar = preload("res://scripts/ui/alert_bar.gd")
const SAVE_PATH := "user://save.json"  # the autosave, also what "Weiterspielen" loads
const SAVE_META_PATH := "user://saves.json"  # nation, date and score per slot, so the slot list needs no full parse
const SAVE_SLOTS := ["auto", "1", "2", "3"]
const SETTINGS_PATH := "user://settings.json"
const UI_SCALES := [0.85, 1.0, 1.2, 1.4]
const SPEEDS := [0.0, 2.4, 1.2, 0.6]  # pause, half, normal, fast (faster speeds were dropped: smooth months first)
const NORMAL_SPEED := 2
const HUD_TIPS := {
	"nation": "Deine Nation (antippen für Details)", "gold": "Gold (Monatsbilanz inkl. Tribut)",
	"adm": "Verwaltung: Technologie, Entwickeln, Reformen", "dip": "Diplomatie: Bündnisse, Ansprüche, Integration, Entwickeln",
	"mil": "Militär: Technologie, Generäle, Unruhe unterdrücken, Entwickeln", "manpower": "Mannschaften für neue Regimenter",
	"army": "Regimenter / Truppenlimit", "ae": "Aggressive Expansion: ab der Koalitionsgrenze drohen Koalitionen",
	"stability": "Stabilität: −100 % bis +100 %",
}
const MAJORS := ["FRA", "ENG", "SPA", "BOH", "HAB", "RUS", "NAP"]
const EXTRA_PLAYABLE := ["TUR", "POL", "BUR", "NED", "POR", "VEN", "HUN", "MAM", "QAR", "ETH", "MNG", "ASH", "LIT", "MGL", "INC", "AZT", "MLC", "MAL"]  # playable too, listed after the majors (same amount of content since v0.9.5)

var data: Dictionary
var game
var speed := 0
var acc := 0.0
# At high speed a month passes every frame. Rebuilding the open side panel and writing the autosave that
# often cost a phone more than the tick itself, so both are spaced out in real time.
const PANEL_REFRESH_MS := 300
const AUTOSAVE_MS := 30000
var _last_refresh_ms := 0
var _refresh_pending := false
var _last_autosave_ms := 0
var panel_mode := ""
var panel_arg = null
var econ_tab := "overview"  # sub-tab of the economy panel
var rank_key := "score"  # ranking panel: measure the realms are sorted by (Ledger.KEYS)
var prov_tab := "info"  # sub-tab of an own province: info, build, army
var section_open := {}  # collapsible panel sections the player opened or closed (key -> bool)
var selected_army := -1
var sea_order := false  # the next province tap ships the selected army there (Naval.transport)
var peace_selection := {}
var last_log_count := 0
var known_wars := {}
var known_coalition := 0
var last_speed := NORMAL_SPEED
var tab_badges := {}
var mode_strip: HBoxContainer  # map mode buttons at the bottom (one per MapView.MODE_NAMES entry)
## Short icon per map mode for the bottom strip; modes without one show their first letters.
const MODE_ICONS := ["🏰", "🤝", "📈", "😠", "⚔️", "🌾", "🪙", "🏗️", "⛪", "👑"]
## Panel shortcuts (PC): key -> panel. Pressing it again closes the panel.
const PANEL_KEYS := {KEY_N: "nation", KEY_E: "economy", KEY_T: "tech", KEY_G: "government", KEY_D: "diplomacy",
	KEY_K: "wars", KEY_F: "navy", KEY_M: "missions", KEY_L: "log", KEY_R: "advice", KEY_V: "mapmodes"}
## Rebindable keys (PC): [id, label, default key]. Settings > Tasten belegen stores overrides in settings.keys.
## Fixed: Esc, F11, F12, the number keys (speed), arrows, Strg+F.
const KEY_ACTIONS := [
	["pause", "Pause / weiter", KEY_SPACE], ["faster", "Schneller", KEY_EQUAL], ["slower", "Langsamer", KEY_MINUS],
	["mapmode", "Nächster Kartenmodus", KEY_TAB],
	["panel_nation", "Nation", KEY_N], ["panel_economy", "Wirtschaft", KEY_E], ["panel_tech", "Technologie", KEY_T],
	["panel_government", "Regierung", KEY_G], ["panel_diplomacy", "Diplomatie", KEY_D], ["panel_wars", "Kriege", KEY_K],
	["panel_navy", "Flotte / Marine", KEY_F], ["panel_missions", "Missionen", KEY_M], ["panel_log", "Chronik", KEY_L],
	["panel_advice", "Ratgeber", KEY_R], ["panel_mapmodes", "Kartenmodi + Legende", KEY_V],
	["zoom_in", "Karte vergrößern", KEY_PAGEUP], ["zoom_out", "Karte verkleinern", KEY_PAGEDOWN],
	["quick", "Schnellaktionen (Provinz unter der Maus)", KEY_Q], ["build", "Bauen (offene Provinz)", KEY_B], ["info", "Infos (offene Provinz)", KEY_I],
	["confirm", "Bestätigen (Erforschen, Vormerken, Einstellen, Annehmen …)", KEY_C],
	["army", "Nächste Armee", KEY_A], ["search", "Suchen", KEY_S], ["quicksave", "Schnellspeichern", KEY_F5], ["help", "Tastenkürzel", KEY_F1],
]
const RESERVED_KEYS := [KEY_ESCAPE, KEY_F11, KEY_F12, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0,
	KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_ENTER, KEY_KP_ENTER]
var _keymap := {}  # keycode -> action id (defaults + settings.keys)
var _rebinding := ""  # action waiting for its new key (settings > Tasten belegen)
const WINDOW_MODES := ["window", "maximized", "borderless"]
const WINDOW_NAMES := {"window": "Fenster", "maximized": "Maximiert", "borderless": "Randlos (Vollbild)"}

var map: MapView
var top_labels := {}
var top_bar: PanelContainer  # its carved beam and pennant fringe hang below; tabs and side panel follow its height
var top_slots := {}
var _plaque_pad := 8  # side padding of the top bar plaques, shrinks with the space (_fit_top)  # top bar: icon + value + gain of one resource, carries its tooltip
var speed_label: Label
var side_panel: PanelContainer
var top_incs := {}  # small monthly-gain labels next to the adm/dip/mil points
var top_stab_icon: TextureRect  # stability plaque: the icon changes with the level (Stability.LEVELS)
var side_title: Label
var side_back: Button
var panel_history: Array = []
var side_box: VBoxContainer
var side_scroll: ScrollContainer
var modal: Control
var modal_box: VBoxContainer
var toast: Label
var toast_time := 0.0
var hud: Control
var left_tabs: GridContainer  # the tab column on the left
var settings := {"ui_scale": 1.0, "tips": true, "tips_seen": [], "sound": true, "music": 0.5, "difficulty": "normal"}
var sfx_players: Array = []
# touch layer: drag-to-scroll over buttons and long-press tooltips (see _input)
const DRAG_START := 14.0
const LONG_PRESS := 0.5
var _scrolls: Array = []
var _press_pos := Vector2.ZERO
var _press_time := -1.0
var _press_scroll: ScrollContainer = null
var _press_scroll_start := 0
var _press_range: Range = null  # slider pressed: no long-press tip, no panel rebuild under the finger
var _press_range_value := 0.0
var _dragging := false
var _suppress_click := false
var tips: Tooltips  # rich tooltips: hover (mouse) and long press (touch), see tooltips.gd
var quick: QuickMenu  # quick actions on a province (right click / long press on the map)
var _touch_input := false  # the last pointer input came from a finger (tips by long press, not hover)
var sfx_streams := {}
var music := Music.new()
const MUSIC_STEPS := [0.0, 0.25, 0.5, 0.75, 1.0]
var last_battles := 0
var tech_screen := TechScreen.new(self)
var gov_screen := GovScreen.new(self)
var debug_screen := DebugScreen.new(self)  # debug mode, performance overlay, crash watch
var alert_bar := AlertBar.new(self)  # pinned alert icons under the top bar (scripts/ui/alert_bar.gd)


func _ready() -> void:
	_load_settings()
	debug_screen.start_session()
	_setup_theme()
	for k in ["click", "event", "war", "peace", "battle", "success"]:
		var path := "res://assets/sfx/%s.wav" % k
		if ResourceLoader.exists(path):
			sfx_streams[k] = load(path)
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	add_child(music)
	music.disabled = Array(settings.get("music_off", []))
	music.lock_mood = str(settings.get("music_mood", ""))
	music.set_volume(float(settings.get("music", 0.5)))
	music.started.connect(func(id: String):
		if settings.get("music_toast", true) and game != null:
			_toast("🎵 " + Music.TITLES.get(id, id)))
	data = Data.load_all()
	PixelEmoji.add_nations(data.nations.keys() + data.formables.keys())  # formable flags too (Formables)
	map = MapView.new()
	map.set_anchors_preset(Control.PRESET_FULL_RECT)
	map.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(map)
	map.province_tapped.connect(_on_province_tapped)
	map.army_tapped.connect(_on_army_tapped)
	map.province_long_pressed.connect(_on_province_info)
	map.province_context.connect(_on_province_context)
	map.sea_tapped.connect(_on_sea_tapped)
	map.label_scale = 1.2 if _big() else 1.0
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	_build_hud()
	debug_screen.build_overlay(hud)
	_build_modal()
	tips = Tooltips.new(self)
	add_child(tips)
	quick = QuickMenu.new(self)
	add_child(quick)
	hud.visible = false
	get_tree().set_auto_accept_quit(false)
	var preview = Game.new()
	preview.setup(data, 1, "")
	map.setup(preview, data.map)
	await get_tree().process_frame
	map.focus(preview.provinces[preview.key_to_pid.get("paris", 0)].center + Vector2(350, 30), maxf(size.y / map.world_size.y, 0.4))  # Europe
	_show_start_menu()
	if not debug_screen.last_crash.is_empty():
		debug_screen.show_crash_dialog(_show_start_menu)  # crash reporter: the last session did not end cleanly


## The game was called "EU5 Lite" until v0.7.3. On desktop the user folder follows the project name, so copy
## save and settings over once from the old folder (Android keeps its package id and folder).
func _migrate_old_user_dir() -> void:
	var cur := OS.get_user_data_dir()
	var old := cur.get_base_dir().path_join("EU5 Lite")
	if old == cur or not DirAccess.dir_exists_absolute(old):
		return
	for f in ["save.json", "settings.json"]:
		var src := old.path_join(f)
		var dst := cur.path_join(f)
		if FileAccess.file_exists(src) and not FileAccess.file_exists(dst):
			DirAccess.copy_absolute(src, dst)


func _load_settings() -> void:
	_migrate_old_user_dir()
	settings.ui_scale = 1.2 if OS.get_name() == "Android" else 1.0
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for k in d:
				settings[k] = d[k]
	_rebuild_keymap()
	_apply_settings()


## Key of an action: the player's choice, else the default.
func key_of(id: String) -> int:
	var custom: Dictionary = settings.get("keys", {})
	if custom.has(id):
		return int(custom[id])
	for a in KEY_ACTIONS:
		if a[0] == id:
			return a[2]
	return KEY_NONE


func _rebuild_keymap() -> void:
	_keymap.clear()
	for a in KEY_ACTIONS:
		var k := key_of(a[0])
		if k != KEY_NONE:
			_keymap[k] = a[0]


## Panel shortcuts as {key: panel} (the defaults are PANEL_KEYS).
func panel_keys() -> Dictionary:
	var out := {}
	for a in KEY_ACTIONS:
		if String(a[0]).begins_with("panel_"):
			out[key_of(a[0])] = String(a[0]).substr(6)
	return out


func _apply_settings() -> void:
	get_window().content_scale_factor = float(settings.ui_scale)
	_apply_window_mode()


## Desktop only: normal window, maximized window, or borderless fullscreen (no window frame; F11 toggles).
func _apply_window_mode() -> void:
	if not _is_desktop():
		return
	var want := DisplayServer.WINDOW_MODE_WINDOWED
	match str(settings.get("window", "window")):
		"maximized":
			want = DisplayServer.WINDOW_MODE_MAXIMIZED
		"borderless":
			want = DisplayServer.WINDOW_MODE_FULLSCREEN  # Godot 4: borderless window over the whole screen, not exclusive
	if DisplayServer.window_get_mode() != want:
		DisplayServer.window_set_mode(want)


func _is_desktop() -> bool:
	return OS.has_feature("pc") and OS.get_name() != "Web" and DisplayServer.get_name() != "headless"


func _cycle_window_mode(step: int = 1) -> void:
	var i := WINDOW_MODES.find(str(settings.get("window", "window")))
	settings.window = WINDOW_MODES[(maxi(i, 0) + step) % WINDOW_MODES.size()]
	_apply_window_mode()
	_save_settings()


## F11: borderless fullscreen on/off (back to the last framed mode).
func _toggle_fullscreen() -> void:
	if str(settings.get("window", "window")) == "borderless":
		settings.window = str(settings.get("window_framed", "maximized"))
	else:
		settings.window_framed = str(settings.get("window", "window"))
		settings.window = "borderless"
	_apply_window_mode()
	_save_settings()
	_toast("🖥 " + WINDOW_NAMES[settings.window])


func _save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))


## Difficulty for new games (start menu); saved in the settings, each save keeps its own.
func _cycle_ui_scale() -> void:
	var i := UI_SCALES.find(float(settings.ui_scale))
	settings.ui_scale = UI_SCALES[(i + 1) % UI_SCALES.size()]
	_apply_settings()
	_fit_left_tabs()
	_save_settings()
	_show_settings()


func _setup_theme() -> void:
	var t := Theme.new()
	t.default_font_size = 20
	PixelEmoji.install()  # all emoji in UI strings are drawn as pixel glyphs
	UiTheme.build(t)  # pixel-art panels and buttons (assets/art/ui, tools/art/ui_kit.py)
	theme = t


# ---------------------------------------------------------------- HUD construction

func _build_hud() -> void:
	hud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # crisp pixel frames
	var top := PanelContainer.new()
	top_bar = top
	top.resized.connect(_place_below_top)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 64
	top.add_theme_stylebox_override("panel", UiTheme.topbar())
	hud.add_child(top)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top.add_child(hb)
	# resources sit in a clipping strip (swipe to see the rest), so with a large UI size on a narrow
	# screen the date, speed and menu buttons on the right stay on screen
	var strip := ScrollContainer.new()
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	strip.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	strip.resized.connect(func(): if game != null: _fit_top())  # window / UI size changed
	hb.add_child(strip)
	var res := HBoxContainer.new()
	res.add_theme_constant_override("separation", 14)
	res.size_flags_vertical = Control.SIZE_EXPAND_FILL
	strip.add_child(res)
	for k in ["nation", "gold", "adm", "dip", "mil", "stability", "manpower", "army", "settlers", "ae"]:
		# icon, value and monthly gain form one hover / long-press area (not only the number)
		# each resource sits on its own recessed plaque, gold-rimmed while hovered
		var plate := PanelContainer.new()
		plate.add_theme_stylebox_override("panel", UiTheme.plaque())
		plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plate.mouse_filter = Control.MOUSE_FILTER_PASS  # tooltip, and a drag still reaches the strip
		plate.tooltip_text = HUD_TIPS.get(k, "")
		plate.mouse_entered.connect(func(): plate.add_theme_stylebox_override("panel", UiTheme.plaque(true, _plaque_pad)))
		plate.mouse_exited.connect(func(): plate.add_theme_stylebox_override("panel", UiTheme.plaque(false, _plaque_pad)))
		top_slots[k] = plate
		res.add_child(plate)
		var slot := HBoxContainer.new()
		slot.add_theme_constant_override("separation", 4)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(slot)
		var tex := Icons.texture("stab_2" if k == "stability" else k)
		if tex != null:
			var ir := _icon_rect(tex, 32)
			ir.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(ir)
			if k == "stability":
				top_stab_icon = ir
		var l := Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_labels[k] = l
		slot.add_child(l)
		if k in ["adm", "dip", "mil", "manpower", "ae"]:  # small "+3" monthly gain right after the points
			var inc := Label.new()
			inc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			inc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			inc.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
			slot.add_child(inc)
			top_incs[k] = inc
	for k in ["nation", "settlers", "stability"]:
		top_slots[k].gui_input.connect(func(e): if _is_click(e): _open_panel("nation"))
	top_slots.gold.gui_input.connect(func(e): if _is_click(e): _open_panel("economy"))
	top_labels["date"] = Label.new()
	hb.add_child(top_labels.date)
	hb.add_child(_btn("⏸", func(): _set_speed(0), "Pause"))
	hb.add_child(_btn("➖", func(): _set_speed(maxi(1, speed - 1)), "Langsamer"))
	speed_label = Label.new()
	hb.add_child(speed_label)
	hb.add_child(_btn("➕", func(): _set_speed(_faster()), "Schneller"))
	hb.add_child(_btn("☰", func(): _show_menu(), "Menü"))
	# the top bar has a fixed height: keep its buttons compact even with large touch targets
	for c in hb.get_children():
		if c is Button:
			c.custom_minimum_size = Vector2(60, 56) if _big() else Vector2(52, 52)
	if _big():
		hb.add_theme_constant_override("separation", 10)
		res.add_theme_constant_override("separation", 10)

	# 8 tabs: one column on desktop, two columns with large touch targets so they fit 720 px height
	var left := GridContainer.new()
	left.columns = 2  # 11 tabs: two columns, three on short windows (_fit_left_tabs)
	left_tabs = left
	left.position = Vector2(8, 72)
	left.add_theme_constant_override("v_separation", 8)
	left.add_theme_constant_override("h_separation", 8)
	hud.add_child(left)
	for e in [["nation", "Nation"], ["economy", "Wirtschaft"], ["tech", "Technologie"], ["government", "Regierung"], ["diplomacy", "Diplomatie"], ["wars", "Kriege"], ["navy", "Marine"],
			["missions", "Missionen"], ["log", "Chronik"], ["mapmode", "Kartenmodus"], ["advice", "Ratgeber: was jetzt zu tun ist"]]:
		var cb: Callable = _open_panel.bind("mapmodes") if e[0] == "mapmode" else _open_panel.bind(e[0])
		var tip: String = e[1]
		var tb := _tab_button("tab_" + e[0], cb, tip)
		tb.set_meta("tip_base", tip)
		tb.set_meta("panel", "mapmodes" if e[0] == "mapmode" else e[0])
		var badge := Label.new()
		badge.text = "●"
		badge.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
		badge.add_theme_font_size_override("font_size", 18)
		badge.position = Vector2(42, -6)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.visible = false
		tb.add_child(badge)
		tab_badges[e[0]] = badge
		left.add_child(tb)
		if e[0] == "advice":
			badge.position = Vector2(36, -8)  # the advisor's badge counts the open to-dos
	_refresh_tab_tips()
	get_viewport().size_changed.connect(_fit_left_tabs)
	_place_below_top.call_deferred()

	var zoom := HBoxContainer.new()
	zoom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	zoom.add_theme_constant_override("separation", 8)
	hud.add_child(zoom)
	for e in [["🔍+", 1.3], ["🔍-", 1.0 / 1.3]]:
		var b := _btn(e[0], func(): map.zoom_by(e[1]))
		b.custom_minimum_size = Vector2(60, 56)
		zoom.add_child(b)
	zoom.offset_left = 8
	zoom.offset_top = -64

	# map modes one click away (also Tab / Shift+Tab); the tab button keeps the legend
	mode_strip = HBoxContainer.new()
	mode_strip.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	mode_strip.add_theme_constant_override("separation", 4)
	mode_strip.offset_left = 8 + 2 * 60 + 8 + 16
	mode_strip.offset_top = -60 if _big() else -56
	hud.add_child(mode_strip)
	for i in map.MODE_NAMES.size():
		var icon: String = MODE_ICONS[i] if i < MODE_ICONS.size() else map.MODE_NAMES[i].left(2)
		var key := "Tab" if i == 0 else ""
		var mb := _btn(icon, _set_map_mode.bind(i, false), "Kartenmodus %s\n%s%s" % [map.MODE_NAMES[i], MODE_LEGENDS[i] if i < MODE_LEGENDS.size() else "",
				"\nTab / Umschalt+Tab: nächster / voriger Modus" if i == 0 else ""])
		mb.custom_minimum_size = Vector2(52, 52) if _big() else Vector2(46, 46)
		mb.clip_text = false
		mode_strip.add_child(mb)
	_update_mode_strip()

	side_panel = PanelContainer.new()
	side_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	side_panel.offset_left = -500 if _big() else -440
	side_panel.offset_top = 68
	side_panel.offset_right = -6
	side_panel.offset_bottom = -6
	# content wider than the panel widens it toward the map (left), never past the right screen edge
	side_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hud.add_child(side_panel)
	var vb := VBoxContainer.new()
	side_panel.add_child(vb)
	var head_box := PanelContainer.new()
	head_box.add_theme_stylebox_override("panel", UiTheme.header())
	vb.add_child(head_box)
	var head := HBoxContainer.new()
	head_box.add_child(head)
	side_back = _btn("◀", _panel_back, "Zurück")
	side_back.visible = false
	head.add_child(side_back)
	side_title = Label.new()
	side_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_title.add_theme_font_size_override("font_size", 24)
	side_title.clip_text = true
	side_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_child(side_title)
	head.add_child(_btn("✖", _close_panel))
	side_scroll = ScrollContainer.new()
	side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(side_scroll)
	register_scroll(side_scroll)
	side_box = VBoxContainer.new()
	side_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_box.add_theme_constant_override("separation", 8)
	side_scroll.add_child(side_box)
	side_panel.visible = false

	# latest log line: small, bottom left above the zoom buttons, out of the way of the map centre
	toast = Label.new()
	toast.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	toast.offset_top = -110
	toast.offset_bottom = -72
	toast.offset_left = 152
	toast.offset_right = 572
	toast.add_theme_font_size_override("font_size", 17 if _big() else 15)
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.add_theme_color_override("font_outline_color", Color.BLACK)
	toast.add_theme_constant_override("outline_size", 6)
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tsb := UiTheme.box("tooltip", 4)
	tsb.content_margin_left = 10
	tsb.content_margin_right = 10
	toast.add_theme_stylebox_override("normal", tsb)
	toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	toast.visible = false
	hud.add_child(toast)
	alert_bar.build(hud)


func _build_modal() -> void:
	modal = Control.new()
	modal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(center)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(640, 0)
	center.add_child(pc)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(620, 0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pc.add_child(sc)
	register_scroll(sc)
	modal_box = VBoxContainer.new()
	modal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_box.add_theme_constant_override("separation", 10)
	sc.add_child(modal_box)
	modal.visible = false
	modal_box.resized.connect(_fit_modal.call_deferred)
	# a window resize or UI-size change while a popup is open must shrink it too, or its end (and the
	# close button) sits below the screen edge where no scrolling reaches it
	get_viewport().size_changed.connect(_fit_modal.call_deferred)


## Popup height: its content, at most the screen minus a margin (then it scrolls). Always deferred, never
## during a container sort: changing sizes mid-sort left the popup unsorted (squeezed, overlapping text).
## The width stays fixed (640); only the height follows content and screen.
func _fit_modal() -> void:
	if modal_box == null or not modal.visible:
		return
	var cap: float = get_viewport_rect().size.y - 60.0
	if cap < 120.0:
		return  # minimised or not yet sized: keep the last good height
	var sc := modal_box.get_parent() as ScrollContainer
	var need: float = modal_box.get_combined_minimum_size().y
	var h: float = minf(need, cap)
	if absf(sc.custom_minimum_size.y - h) > 0.5:
		sc.custom_minimum_size.y = h
	# the scroll bar switches on once per popup and never back: an AUTO bar at the height limit toggled
	# endlessly (bar on -> narrower -> other wrap -> bar off ...), flooded the message queue and froze the game
	if need > cap + 1.0 and sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_SHOW_ALWAYS:
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS


# ---------------------------------------------------------------- helpers

func _btn(text: String, cb: Callable, tip: String = "", disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.disabled = disabled
	b.custom_minimum_size = Vector2(64, 66) if _big() else Vector2(52, 52)
	b.focus_mode = Control.FOCUS_NONE
	# long labels wrap onto a second line instead of being cut off or widening the side panel past
	# the screen edge (callers that need a one-line button set clip_text again)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tree_entered.connect(_word_floor.bind(b), CONNECT_ONE_SHOT)
	# a press that turned into a scroll or a long-press tooltip is not a click
	b.pressed.connect(func():
		if _suppress_click:
			return
		_sfx("click", -14.0)
		cb.call())
	return b


## Marks `b` as the answer of the "Bestätigen" key (default C): the first enabled marked button of the
## open popup (else of the open side panel) is pressed. Used for the one obvious action of a popup;
## choices between several options (events, reforms) stay manual. The key shows on desktop.
func _primary(b: Button) -> Button:
	b.set_meta("confirm", true)
	if _is_desktop() and b.text != "" and not b.has_meta("confirm_hint"):
		b.set_meta("confirm_hint", true)
		b.text += "  [%s]" % OS.get_keycode_string(key_of("confirm"))
	return b


## Presses the first enabled confirm button; false when there is none.
func _confirm() -> bool:
	var root: Node = modal_box if modal.visible else (side_box if side_panel.visible else null)
	var b: Button = _find_confirm(root) if root != null else null
	if b == null:
		return false
	b.pressed.emit()
	return true


func _find_confirm(node: Node) -> Button:
	if node is Button and node.has_meta("confirm") and not node.disabled and node.is_visible_in_tree():
		return node
	for c in node.get_children():
		var r := _find_confirm(c)
		if r != null:
			return r
	return null


## A wrapping button may shrink, but never below its longest word ("Ändern" must not become "Änd/ern").
static func _word_floor(b: Button) -> void:
	if b.autowrap_mode == TextServer.AUTOWRAP_OFF or b.clip_text or b.text == "":
		return
	var font: Font = b.get_theme_font("font")
	var fs: int = b.get_theme_font_size("font_size")
	var w := 0.0
	var words: Array = Array(b.text.split(" ", false))
	if words.size() > 1 and words[0].length() <= 2:  # keep a leading emoji with its word
		words[1] = words[0] + " " + words[1]
	for word in words:
		w = maxf(w, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var sb: StyleBox = b.get_theme_stylebox("normal")
	if sb != null:
		w += sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
	if b.icon != null and not b.expand_icon:
		w += b.icon.get_width() + b.get_theme_constant("h_separation")
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, ceilf(w) + 2.0)


## Button with a title line and a BBCode line below (event options: green buffs, red nerfs).
## A PanelContainer stacks the button (background, clicks) and the text on the same rect, so the
## button gets the height of its wrapped text, which a plain Button cannot do with child controls.
func _rich_btn(title: String, bb: String, cb: Callable, fs: int = 18) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var b := _btn("", cb)
	pc.add_child(b)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	var mc := MarginContainer.new()
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + side, 12)
	mc.add_child(v)
	pc.add_child(mc)
	v.add_child(_lbl(title, fs))
	if bb != "":
		var r := RichTextLabel.new()
		r.bbcode_enabled = true
		r.fit_content = true
		r.scroll_active = false
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.add_theme_font_size_override("normal_font_size", fs - 2)
		r.text = bb
		v.add_child(r)
	for c in v.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pc


func _icon_rect(tex: Texture2D, px: int) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.custom_minimum_size = Vector2(px, px)
	return r


## Tab tooltips end with their shortcut "[N]" (PC), also after the player rebinds keys.
func _refresh_tab_tips() -> void:
	if left_tabs == null:
		return
	var keys := panel_keys()
	for tb in left_tabs.get_children():
		if not tb.has_meta("panel"):
			continue
		var t: String = tb.get_meta("tip_base")
		for key in keys:
			if keys[key] == tb.get_meta("panel") and _has_keyboard():
				t += "  [%s]" % OS.get_keycode_string(key)
		tb.tooltip_text = t


func _tab_button(key: String, cb: Callable, tip: String) -> Button:
	var tex := Icons.texture(key)
	var b := _btn("" if tex != null else Icons.emoji(key), cb, tip)
	if tex != null:
		b.icon = tex
		b.expand_icon = true
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.custom_minimum_size = Vector2(76, 76) if _big() else Vector2(60, 60)
	b.add_theme_font_size_override("font_size", 28)
	return b


func _lbl(text: String, fs: int = 0, color: Color = Color(0.92, 0.92, 0.95)) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 100
	if fs > 0:
		l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	return l


## Wrapping BBCode label (coloured buffs / nerfs) that sizes to its text.
func _bb(text: String, fs: int = 16) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size.x = 100
	r.add_theme_font_size_override("normal_font_size", fs)
	r.text = text
	return r


func _is_click(e: InputEvent) -> bool:
	return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT


func _clear(box: Container) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _row(children: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	for c in children:
		if c is Button or c is Label:
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
	return h


## Grid of equal cells (compact panels: stats, actions, buildings).
func _grid(children: Array, cols: int = 2) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	for c in children:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(c)
	return g


## Header of a collapsible section; returns whether its content should be shown.
func _section(key: String, title: String, default_open: bool = true, tip: String = "") -> bool:
	var open: bool = section_open.get(key, default_open)
	var b := _btn(("▼ " if open else "▶ ") + title, func(): section_open[key] = not open; _refresh(), tip)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))
	side_box.add_child(b)
	return open


## One fact in a small framed cell; the explanation shows on hover / long press.
## kind: "" plain, "good", "bad", "gold" (card frame colours of the UI kit).
func _chip(text: String, tip: String = "", kind: String = "") -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.card(kind, 6))
	var l := _lbl(text, 15)
	l.custom_minimum_size.x = 60  # wraps when the row is narrow instead of cutting the text
	pc.add_child(l)
	if tip != "":
		pc.tooltip_text = tip
		pc.mouse_filter = Control.MOUSE_FILTER_STOP
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pc


func _toast(text: String) -> void:
	toast.text = text
	toast.visible = text != ""
	_place_toast()
	toast_time = 4.0


## Plays a short procedural sound (assets/sfx, generated by tools/gen_sfx.py) unless sound is off.
func _sfx(key: String, db: float = -6.0) -> void:
	if not settings.get("sound", true) or not sfx_streams.has(key):
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = sfx_streams[key]
			p.volume_db = db
			p.play()
			return


func _act(err: String, ok_text: String = "") -> void:
	if err != "":
		_toast("❌ " + err)
	elif ok_text != "":
		_toast(ok_text)
		_sfx("success")
	map.check_dev_changes()
	_refresh()


func nname(tag: String) -> String:
	var n = game.nations[tag]
	return "%s %s" % [PixelEmoji.nation(tag, n.emoji), n.name]


## Button for a nation: pixel flag as icon when available, emoji otherwise.
func _nation_btn(tag: String, extra: String, cb: Callable, pre: String = "") -> Button:
	var flag := Icons.flag(tag)
	var b := _btn(pre + (game.nations[tag].name if flag != null else nname(tag)) + extra, cb)
	if flag != null:
		b.icon = flag
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_fit_one_line(b)
	return b


## Flag + name on one line: a wrapped label put the flag above the text and both spilled out of the
## button ("Osmanisches Reich", "Qara Qoyunlu"). Long names shrink their font to fit instead (down to
## 65 %), and only then end in "…".
func _fit_one_line(b: Button) -> void:
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.custom_minimum_size.x = 0.0
	var fit := func() -> void:
		if not b.is_inside_tree() or b.size.x < 1.0:
			return
		if not b.has_meta("fit_fs"):  # lambdas capture locals by value: keep the base size on the button
			b.set_meta("fit_fs", b.get_theme_font_size("font_size"))
		var base: int = b.get_meta("fit_fs")
		var font: Font = b.get_theme_font("font")
		var avail: float = b.size.x
		var sb: StyleBox = b.get_theme_stylebox("normal")
		if sb != null:
			avail -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
		if b.icon != null and not b.expand_icon:
			avail -= b.icon.get_width() + b.get_theme_constant("h_separation")
		var need: float = font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x
		var fs: int = base
		if need > avail and need > 0.0:
			fs = maxi(int(base * 0.65), int(floor(base * avail / need)))
		if fs != b.get_theme_font_size("font_size"):
			b.add_theme_font_size_override("font_size", fs)
	b.resized.connect(fit)
	b.tree_entered.connect(func(): fit.call_deferred(), CONNECT_ONE_SHOT)


# ---------------------------------------------------------------- game flow

var start_pick := ""  # nation chosen in the start menu, started with its "Los" button


const DIFFICULTY_TIPS := {
	"easy": "Für den Einstieg: +25 % Einkommen, +25 % Mannschaften, +10 % Kampfkraft, −10 % Technologiekosten, weniger Unruhe. Die KI greift dich seltener an.",
	"normal": "Leichte Hilfe: +10 % Einkommen, +5 % Kampfkraft, etwas weniger Unruhe. Die KI greift dich etwas seltener an.",
	"hard": "Keine Hilfen: gleiche Regeln für dich und die KI.",
	"very_hard": "Die KI hat +15 % Einkommen und Mannschaften, +10 % Kampfkraft und greift dich öfter an.",
}


func _show_start_menu() -> void:
	hud.visible = false
	_open_modal()
	var head := HBoxContainer.new()
	var title := _lbl("🌍 Rise of EU", 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var ver := _lbl(DebugScreen.version(), 15, Color(0.7, 0.7, 0.75))
	ver.custom_minimum_size.x = 0
	ver.autowrap_mode = TextServer.AUTOWRAP_OFF
	ver.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(ver)
	modal_box.add_child(head)
	modal_box.add_child(_lbl("1444 – 1644 · Ziel: am Ende die höchste Punktzahl (Entwicklung + Prestige + Technologie).", 16, Color(0.8, 0.8, 0.8)))
	var top := []
	if FileAccess.file_exists(SAVE_PATH):
		top.append(_btn("💾 Weiterspielen", _load_game.bind("auto")))
	if _has_manual_save():
		top.append(_btn("📂 Laden", _show_slots.bind(false)))
	if FileAccess.file_exists(HallOfFame.PATH):
		top.append(_btn("🏆 Ruhmeshalle", _show_hall))
	top.append(_btn("⚙️ Einstellungen", _show_settings, "UI-Größe, Ton, Musik, Tipps, Fenster"))
	if top.size() % 2 == 1:
		top.append(Control.new())
	modal_box.add_child(_grid(top))
	# difficulty: four buttons, the chosen one framed in gold
	modal_box.add_child(_lbl("⚔️ Schwierigkeit", 18, Color(0.7, 0.8, 0.9)))
	var diffs := []
	for d in Game.DIFFICULTIES:
		var db := _btn(Game.DIFFICULTY_NAMES[d], func():
			settings.difficulty = d
			_save_settings()
			_show_start_menu(), DIFFICULTY_TIPS.get(d, ""))
		if d == String(settings.difficulty):
			db.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
			db.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
		diffs.append(db)
	modal_box.add_child(_grid(diffs, 4))
	# the chosen nation with its idea and the start button
	if start_pick != "" and data.nations.has(start_pick):
		var nd: Dictionary = data.nations[start_pick]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiTheme.card("gold", 10))
		var v := VBoxContainer.new()
		v.add_child(_lbl("%s %s" % [PixelEmoji.nation(start_pick, nd.emoji), nd.name], 24))
		v.add_child(_bb(_idea_bb(nd.get("idea", ""), nd.get("bonus", {})), 16))
		if nd.has("player_bonus"):
			v.add_child(_bb(_idea_bb(nd.get("player_idea", "Spielerbonus"), nd.player_bonus), 16))
		v.add_child(_btn("▶ Los geht's als %s (%s)" % [nd.name, Game.DIFFICULTY_NAMES.get(settings.difficulty, "Normal")], _start_game.bind(start_pick)))
		card.add_child(v)
		modal_box.add_child(card)
	else:
		modal_box.add_child(_lbl("👆 Wähle deine Nation:", 18, Color(1, 0.9, 0.6)))
	var picks := []
	for tag in MAJORS + EXTRA_PLAYABLE:
		var nd: Dictionary = data.nations[tag]
		var nb := _btn("%s %s" % [PixelEmoji.nation(tag, nd.emoji), nd.name], func():
			start_pick = tag
			_show_start_menu()
			var sc := modal_box.get_parent() as ScrollContainer
			if sc != null:
				sc.set_deferred("scroll_vertical", 0), nd.get("idea", ""))
		if tag == start_pick:
			nb.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
		_fit_one_line(nb)
		picks.append(nb)
	while picks.size() % 3 != 0:
		picks.append(Control.new())
	modal_box.add_child(_grid(picks, 3))


## National idea as "Name: buffs" with the buffs green (data/nations.json "idea" text before the colon + "bonus").
func _idea_bb(idea: String, bonus: Dictionary) -> String:
	var title := idea.get_slice(":", 0).strip_edges()
	var mods := UiTheme.mods_bb(bonus)
	if mods == "":
		return "[color=#%s]%s[/color]" % [UiTheme.MUTED.to_html(false), idea]
	return "[color=#%s]%s[/color]   %s" % [UiTheme.GOLD.to_html(false), title, mods]


var start_seed := -1  # >= 0: fixed game seed (screenshot tools compare identical games)


func _start_game(tag: String) -> void:
	game = Game.new()
	game.setup(data, start_seed if start_seed >= 0 else int(Time.get_unix_time_from_system()) % 100000, tag)
	game.set_difficulty(String(settings.difficulty))
	_after_game_loaded()
	_show_intro()


func _slot_path(slot: String) -> String:
	return SAVE_PATH if slot == "auto" else "user://slot%s.json" % slot


func _save_meta() -> Dictionary:
	_wait_save()
	var f := FileAccess.open(SAVE_META_PATH, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			return d
	return {}


func _has_manual_save() -> bool:
	for s in SAVE_SLOTS:
		if s != "auto" and FileAccess.file_exists(_slot_path(s)):
			return true
	return false


func _load_game(slot: String = "auto") -> void:
	var path := _slot_path(slot)
	var d = _read_save(path)
	if d == null and FileAccess.file_exists(path + ".bak"):
		d = _read_save(path + ".bak")  # the save before the last one (crash while saving)
		if d != null:
			_toast("⚠️ Spielstand beschädigt: der vorherige wurde geladen.")
	if d == null:
		_toast("❌ Spielstand beschädigt." if FileAccess.file_exists(path) else "❌ Kein Spielstand gefunden.")
		return
	game = Game.new()
	game.setup(data, 1, d.player)
	game.from_dict(d)
	_after_game_loaded()
	_close_modal()


## Parsed save file, or null when it is missing or broken.
func _read_save(path: String):
	_wait_save()
	if not FileAccess.file_exists(path):
		return null
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary and d.has("player") else null


## Writes the running game into a slot ("auto" = the yearly autosave) and notes what is in it.
## `background`: the state snapshot is cut into parts of a few ms that run over the next frames (the sim
## waits meanwhile), then JSON text and file writing run on a worker thread. On a phone the snapshot alone
## was a visible hitch once a year. The return value then means "started".
func _save_game(slot: String = "auto", background := false) -> bool:
	if game == null or game.game_over:
		return false
	game.finish_tick()  # never save half a month
	_flush_save_job()
	var entry := {"name": game.nations[game.player].name, "date": game.date_string(), "score": game.score(game.player),
			"difficulty": game.difficulty}
	if background and not OS.has_feature("web"):
		_save_job = {"slot": slot, "entry": entry, "game": game, "job": game.save_begin()}
		return true
	_wait_save()  # one writer at a time (and the meta file read below must be the finished one)
	var meta := _save_meta()
	meta[slot] = entry
	return _write_save(_slot_path(slot), game.to_dict(), meta)


var _save_thread: Thread = null
var _save_job = null  # a background save still taking its snapshot: {slot, entry, game, job}


## Runs parts of the background save snapshot for about STEP_BUDGET_US; hands it to the writer thread
## once it is complete.
func _step_save_job() -> void:
	var t0 := Time.get_ticks_usec()
	while _save_job != null and Time.get_ticks_usec() - t0 < STEP_BUDGET_US:
		if not _save_job.game.save_step(_save_job.job):
			_start_save_write()


## Finishes a background save snapshot right now (before another save, loading or quitting).
func _flush_save_job() -> void:
	if _save_job == null:
		return
	while _save_job.game.save_step(_save_job.job):
		pass
	_start_save_write()


func _start_save_write() -> void:
	var sj: Dictionary = _save_job
	_save_job = null
	_wait_save()
	var meta := _save_meta()
	meta[sj.slot] = sj.entry
	var path := _slot_path(sj.slot)
	var t := Thread.new()
	# every snapshot part is already a deep copy: the thread owns its data
	if t.start(_write_save.bind(path, sj.job.d, meta)) == OK:
		_save_thread = t
	else:
		_write_save(path, sj.job.d, meta)


## Waits for a background save still running (before the next save, loading or quitting).
func _wait_save() -> void:
	_flush_save_job()
	if _save_thread != null:
		_save_thread.wait_to_finish()
		_save_thread = null


## Crash-safe write: a temp file first, the last good save stays as .bak, then the new one is swapped in,
## so a crash or a full disk while saving never leaves only a broken save behind. Runs on any thread
## (touches only its arguments and files).
func _write_save(path: String, d: Dictionary, meta: Dictionary) -> bool:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	if f.get_error() != OK:
		return false
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	if DirAccess.rename_absolute(path + ".tmp", path) != OK:
		return false
	var mf := FileAccess.open(SAVE_META_PATH, FileAccess.WRITE)
	if mf:
		mf.store_string(JSON.stringify(meta))
	return true


## Slot list for saving (three manual slots) or loading (autosave and the three slots).
func _show_slots(saving: bool) -> void:
	_open_modal()
	modal_box.add_child(_lbl("💾 Speichern" if saving else "📂 Laden", 30))
	var meta := _save_meta()
	for slot in SAVE_SLOTS:
		if saving and slot == "auto":
			continue
		var exists := FileAccess.file_exists(_slot_path(slot))
		var m: Dictionary = meta.get(slot, {})
		var info := "leer"
		var tip := ""
		if exists:
			info = "%s · %s" % [m.get("name", "?"), m.get("date", "?")] if not m.is_empty() else "belegt"
			if not m.is_empty():
				tip = "%d Punkte · %s" % [int(m.get("score", 0)), Game.DIFFICULTY_NAMES.get(m.get("difficulty", "normal"), "Normal")]
		if slot == "auto":
			tip += ("\n" if tip != "" else "") + "Wird beim Verlassen und während des Spiels regelmäßig (spätestens jedes Spieljahr, höchstens alle 30 Sekunden) überschrieben."
		var text := "%s: %s" % ["💾 Autosave" if slot == "auto" else "💾 Platz " + slot, info]
		if saving:
			modal_box.add_child(_btn(text, func():
				_toast(("💾 Gespeichert in Platz %s." % slot) if _save_game(slot) else "❌ Speichern fehlgeschlagen.")
				_close_modal(), tip + ("\nWird überschrieben." if exists else "")))
		else:
			modal_box.add_child(_btn(text, _load_game.bind(slot), tip, not exists))
	modal_box.add_child(_btn("◀ Zurück", _show_menu if game != null else _show_start_menu))


func _after_game_loaded() -> void:
	game.fog_of_war = settings.get("fog", true)
	map.setup(game, data.map)
	map.reset_dev_seen()
	map.check_dev_changes()
	hud.visible = true
	speed = 0  # every game (new or loaded) starts paused; Space and ➕ resume at normal speed
	last_speed = NORMAL_SPEED
	selected_army = -1
	map.selected_army = -1
	map.selected_pid = -1
	last_log_count = game.log_lines.size()
	known_wars = {}
	for w in game.wars_of(game.player):
		known_wars[w.id] = true
	known_coalition = game.nations[game.player].coalition.size()
	map.focus(game.provinces[game.nations[game.player].capital].center, 1.3)
	_close_panel()
	_update_top()


func _show_intro() -> void:
	var n = game.nations[game.player]
	_open_modal()
	modal_box.add_child(_lbl("%s, %s" % [nname(game.player), game.date_string()], 30))
	modal_box.add_child(_lbl(n.idea, 18, Color(0.8, 0.85, 0.7)))
	modal_box.add_child(_lbl("So spielst du:\n• Zeit läuft mit ▶/➕ oben rechts, ⏸ pausiert.\n• Tippe auf eine Provinz für Infos und Aktionen (Entwickeln, Rekrutieren, Krieg).\n• Tippe auf eine Armee (Kreis mit Zahl) und dann auf ein Ziel, um sie zu bewegen. 🤖 lässt sie automatisch kämpfen.\n• 📜 Admin, 🕊️ Diplomatie und ⚔️ Militär sammeln sich monatlich: für Technologie, Entwicklung, Bündnisse und Kriegsgründe.\n• 😠 Aggressive Expansion steigt bei Eroberungen. Ab %d bilden Nachbarn Koalitionen gegen dich.\n• ✊ Frisch eroberte Provinzen sind unruhig, Kriegsmüdigkeit verstärkt das. Garnisonen und Unterdrückung helfen.\n• Am PC: Leertaste = Pause, 1–3 = Tempo (½, normal, schnell), Esc = Panel schließen." % int(game.coalition_threshold(game.player)), 17))
	modal_box.add_child(_primary(_btn("Los geht's ▶", func(): _close_modal())))


## ScrollContainers that scroll by dragging anywhere on them, also when the finger starts on a button.
func register_scroll(sc: ScrollContainer) -> void:
	_scrolls.append(sc)


func _scroll_at(pos: Vector2) -> ScrollContainer:
	for i in range(_scrolls.size() - 1, -1, -1):
		var sc: ScrollContainer = _scrolls[i]
		if is_instance_valid(sc) and sc.is_visible_in_tree() and sc.get_global_rect().has_point(pos):
			return sc
	return null


## Deepest visible Range control (slider, scroll bar) under `pos`, or null.
func _range_node_at(node: Node, pos: Vector2) -> Range:
	if node is CanvasItem and not node.visible:
		return null
	for i in range(node.get_child_count() - 1, -1, -1):
		var hit := _range_node_at(node.get_child(i), pos)
		if hit != null:
			return hit
	if node is Range and node.get_global_rect().has_point(pos):
		return node
	return null


## True if a visible Range control (slider, scroll bar, spin box) lies under `pos`.
func _range_at(node: Node, pos: Vector2) -> bool:
	if node is CanvasItem and not node.visible:
		return false
	if node is Range and node.get_global_rect().has_point(pos):
		return true
	for c in node.get_children():
		if _range_at(c, pos):
			return true
	return false


## Deepest visible control under `pos` that carries a tooltip.
func _tooltip_at(node: Node, pos: Vector2) -> Control:
	if node is CanvasItem and not node.visible:
		return null
	for i in range(node.get_child_count() - 1, -1, -1):
		var hit := _tooltip_at(node.get_child(i), pos)
		if hit != null:
			return hit
	if node is Control and node.tooltip_text != "" and node.mouse_filter != Control.MOUSE_FILTER_IGNORE \
			and node.get_global_rect().has_point(pos):
		return node
	return null


## Touch input decides how tips open: by long press (finger) or by hovering (mouse, also on touch laptops).
func touch_mode() -> bool:
	return _touch_input


func _input(event: InputEvent) -> void:
	if _rebinding != "" and event is InputEventKey and event.pressed and not event.echo:
		_capture_key(event.keycode)
		get_viewport().set_input_as_handled()
		return
	var down := false
	var up := false
	var moved := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_touch_input = true
	elif event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION:
		_touch_input = false
	if event is InputEventScreenTouch:
		if event.index != 0:
			return
		down = event.pressed
		up = not event.pressed
		pos = event.position
	elif event is InputEventScreenDrag:
		if event.index != 0:
			return
		moved = true
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.is_echo():
		if DisplayServer.is_touchscreen_available():
			return  # emulated from touch: the screen events above already handled it
		down = event.pressed
		up = not event.pressed
		pos = event.position
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if DisplayServer.is_touchscreen_available():
			return
		moved = true
		pos = event.position
	else:
		return
	if down:
		if tips.owns_point(pos):
			return  # a tap on a locked tip: its links (terms, "▶ open") take it
		tips.close_all()
		if quick.visible and not quick.get_global_rect().has_point(pos):
			quick.close()
		_suppress_click = false
		_dragging = false
		_press_pos = pos
		_press_time = Time.get_ticks_msec() / 1000.0
		# sliders keep their own sideways drag; a mostly vertical swipe that starts on a slider still
		# scrolls the panel and puts the slider back (see below). Scroll bars keep their own drag.
		_press_range = _range_node_at(self, pos)
		_press_range_value = _press_range.value if _press_range != null else 0.0
		_press_scroll = null if _press_range is ScrollBar else _scroll_at(pos)
		_press_scroll_start = _press_scroll.scroll_vertical if _press_scroll != null else 0
	elif moved and _press_time >= 0.0:
		if not _dragging and _press_scroll != null and pos.distance_to(_press_pos) > DRAG_START:
			var d := pos - _press_pos
			if _press_range != null and absf(d.y) < absf(d.x) * 1.5:
				_press_scroll = null  # a sideways drag belongs to the slider
			else:
				_dragging = true
				_suppress_click = true
				if _press_range != null and is_instance_valid(_press_range):
					_press_range.value = _press_range_value
					_press_range = null
		if _dragging:
			_press_scroll.scroll_vertical = _press_scroll_start - int(pos.y - _press_pos.y)
			get_viewport().set_input_as_handled()
	elif up:
		_press_time = -1.0
		_press_scroll = null
		_press_range = null


func _check_long_press() -> void:
	if _press_time < 0.0 or _dragging or _suppress_click or _press_range != null:
		return
	if Time.get_ticks_msec() / 1000.0 - _press_time < LONG_PRESS:
		return
	if not touch_mode():
		return  # mouse: tips open by hovering (tooltips.gd)
	var c := _tooltip_at(self, _press_pos)
	if c != null:
		_suppress_click = true
		Input.vibrate_handheld(20)
		tips.show_for(c, _press_pos, true)
		_sfx("click", -18.0)


## Box hugs the text (max 420 px, wraps beyond), bottom left above the map mode strip, never under an open side panel.
## Two tab columns, more when the window is too short to fit them above the zoom buttons (140 % UI, 720 px).
## The tab column and the side panel start under the top bar, which grows with the UI size and has a
## pennant fringe (UiTheme.topbar expand margin) hanging below it.
func _place_below_top() -> void:
	if top_bar == null or left_tabs == null or side_panel == null:
		return
	var bottom: float = top_bar.size.y
	left_tabs.position.y = bottom + 12.0
	side_panel.offset_top = bottom + 4.0
	_fit_left_tabs()


func _fit_left_tabs() -> void:
	if left_tabs == null or left_tabs.get_child_count() == 0:
		return
	var step: float = (left_tabs.get_child(0) as Control).custom_minimum_size.y + 8.0
	var room: float = get_viewport_rect().size.y - left_tabs.position.y - step - 24.0  # zoom buttons below
	var n := left_tabs.get_child_count()
	var cols := 2
	while cols < 4 and ceilf(float(n) / cols) * step > room:
		cols += 1
	left_tabs.columns = cols


func _place_toast() -> void:
	var f: Font = toast.get_theme_font("font")
	var panel_w: float = side_panel.size.x if side_panel.visible else 0.0
	var room: float = get_viewport_rect().size.x - panel_w - 24.0
	var w: float = minf(minf(420.0, room), f.get_string_size(toast.text, HORIZONTAL_ALIGNMENT_LEFT, -1, toast.get_theme_font_size("font_size")).x + 24.0)
	# right of the tab column, above the map mode strip (keeps clear of the tabs at 140 % UI size)
	var left: float = 8.0 + (left_tabs.size.x if left_tabs != null else 128.0) + 16
	toast.offset_left = left
	toast.offset_right = left + minf(w, room - left)


func _process(delta: float) -> void:
	_check_long_press()
	if _badges_due:
		_badges_due = false
		if game != null and game.nations.has(game.player):
			_update_badges()
	debug_screen.process()
	if toast_time > 0.0:
		_place_toast()
		toast_time -= delta
		if toast_time <= 0.0:
			toast.text = ""
			toast.visible = false
	# a month skipped by the refresh spacing still shows, also once the game is paused
	if _refresh_pending and _press_range == null and Time.get_ticks_msec() - _last_refresh_ms >= PANEL_REFRESH_MS:
		_refresh_pending = false
		_last_refresh_ms = Time.get_ticks_msec()
		if game != null and side_panel.visible and panel_mode != "peace" and not debug_screen.typing():
			_refresh()
	if _save_job != null:
		_step_save_job()  # the sim waits until the autosave snapshot is complete (a few frames)
		return
	if game == null or game.game_over:
		return
	var spm := _month_secs()
	var running: bool = not modal.visible and speed != 0
	if running:
		# never try to catch up: a slow device simply runs fewer months per second
		acc = minf(acc + delta, spm * 2.0)
	# a started month always runs to its end, a few steps per frame, also when paused or behind a modal
	if game.ticking():
		_run_month(acc >= spm)
		return
	if running and acc >= spm:
		acc -= spm
		if game.tick_begin():
			_month_us = 0
			_month_frames = 0
			_run_month(false)


const STEP_BUDGET_US := 5000  # simulation time per frame (a month is spread over as many frames as it needs)
var _month_us := 0  # simulation time of the running month so far
var _month_frames := 0  # frames it has run over


## Seconds per month at the current speed (slow battles: never faster than normal speed).
func _month_secs() -> float:
	var spm: float = SPEEDS[maxi(speed, 1)]
	if _battle_slowdown():
		spm = maxf(spm, SPEEDS[NORMAL_SPEED])
	return spm


## Runs steps of the running month for about STEP_BUDGET_US (twice that when the next month is already
## due), then hands the finished month to the UI. Each step is one realm or one world system.
func _run_month(behind: bool) -> void:
	var t0 := Time.get_ticks_usec()
	var budget: int = STEP_BUDGET_US * (2 if behind else 1)
	var more := true
	while more and Time.get_ticks_usec() - t0 < budget:
		more = game.tick_step()
	_month_us += Time.get_ticks_usec() - t0
	_month_frames += 1
	if more:
		return
	debug_screen.note_tick(_month_us, _month_frames)
	if game.month % 12 == 0 and Time.get_ticks_msec() - _last_autosave_ms >= AUTOSAVE_MS:
		_save_game("auto", true)
		_last_autosave_ms = Time.get_ticks_msec()
	_after_tick()


## True while one of the player's armies fights and the "slow battles" setting is on.
func _battle_slowdown() -> bool:
	if not settings.get("slow_battles", true) or game == null or game.player == "":
		return false
	for b in game.battles:
		for a in b.att + b.def:
			if a.owner == game.player:
				return true
	return false


func _after_tick() -> void:
	_update_top()
	map.check_dev_changes()
	var battles: int = game.stats.get("player_battles_won", 0) + game.stats.get("player_battles_lost", 0)
	if battles > last_battles:
		_sfx("battle", -10.0)
	last_battles = battles
	map.refresh_after_tick()
	music.set_mood("war" if game.is_at_war(game.player) else "peace")
	if game.log_lines.size() != last_log_count:
		if not game.log_lines.is_empty():
			_toast(game.log_lines[-1])
		last_log_count = game.log_lines.size()
	if game.game_over:
		_show_game_over()
		return
	if _check_alerts():
		return
	if not game.pending_events.is_empty():
		_show_event(game.pending_events[0])
		return
	if not game.pending_peace.is_empty():
		_show_peace_offer(game.pending_peace[0])
		return
	if side_panel.visible and panel_mode != "peace" and not debug_screen.typing():
		# rebuilt at the start of the next frame (_process), not in this one: the month's last simulation
		# steps already used this frame, and a panel rebuild costs 10-35 ms. Never under a dragged slider.
		_refresh_pending = true


const MODE_LEGENDS := [
	"Jede Nation in ihrer Farbe.",
	"Deine Beziehungen zu allen Nationen.",
	"Dunkel = arm, gelb = reich.",
	"Eigene Provinzen: grün = ruhig, rot = Aufstand droht.",
	"Deine Kriege auf einen Blick. Streifen = besetzt.",
	"Welches Gut jede Provinz herstellt (eigene Provinzen hell).",
	"Einzugsgebiete der Märkte, das Zentrum leuchtet hell (eigene Provinzen hell).",
	"Gebäudestufen je Provinz: dunkel = nichts gebaut, gold = gut ausgebaut, bläulich = Baustelle. Fremde Provinzen dunkler.",
	"Glaube der Bevölkerung. Gestreift: anderer Glaube als der Herrscher (+Unruhe).",
	"Heiliges Römisches Reich: Kaiser, Kurfürsten und Mitglieder. Deine Provinzen etwas heller.",
]
## Color keys per map mode: [color, text]
const MODE_KEYS := {
	1: [["3a9d4a", "du"], ["7fc98a", "deine Vasallen"], ["4a7fd0", "Verbündete"], ["c0392b", "Feinde"],
		["e0a030", "Ansprüche"], ["8e3a8e", "Koalition gegen dich"], ["d9742b", "Rivalen"], ["3fae9e", "Garantie"],
		["c08ab8", "verheiratet"], ["b09a62", "Durchmarschrecht"], ["9aa7b0", "Waffenstillstand"]],
	2: [["1e3a2a", "Land, wenig entwickelt"], ["d8d35e", "Land, hoch entwickelt"], ["4a1e1e", "Stadt, klein"], ["f08a4a", "Stadt, groß"]],
	4: [["3a9d4a", "du"], ["4a7fd0", "Mitkämpfer"], ["c0392b", "Feinde"], ["5a5a52", "unbeteiligt"]],
	9: [["f0c040", "Kaiser"], ["c87a2a", "Kurfürsten"], ["7a5a9a", "Reichsmitglieder"], ["3b3a40", "außerhalb des Reichs"]],
	8: [["e8d27a", "katholisch"], ["9a5ac8", "protestantisch"], ["6a9ae0", "orthodox"], ["3fa860", "sunnitisch"], ["2f7f6a", "schiitisch"], ["c46a9a", "koptisch"]],
}


func _cycle_map_mode(step: int = 1) -> void:
	var n: int = map.MODE_NAMES.size()
	_set_map_mode((map.map_mode + step + n) % n)


## Gold frame on the active map mode button.
func _update_mode_strip() -> void:
	if mode_strip == null:
		return
	for i in mode_strip.get_child_count():
		var b: Button = mode_strip.get_child(i)
		if i == map.map_mode:
			b.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
		else:
			b.remove_theme_stylebox_override("normal")


func _set_map_mode(i: int, toast_it: bool = true) -> void:
	map.map_mode = i
	map.refresh()
	_update_mode_strip()
	if toast_it:
		_toast("🗺️ Kartenmodus: " + map.MODE_NAMES[i])
	if panel_mode == "mapmodes" or panel_mode == "hre":
		_refresh()


## Pops up things that directly affect the player. Returns true if a popup was shown.
func _check_alerts() -> bool:
	var me: String = game.player
	for w in game.wars_of(me):
		if known_wars.has(w.id):
			continue
		known_wars[w.id] = true
		if game.is_attacker(w, me) and w.attackers[0] == me:
			continue
		var att: bool = game.is_attacker(w, me)
		var them := []
		for t in game.side_tags(w, not att):
			them.append(nname(t))
		_set_speed(0)
		_open_modal()
		if att:
			modal_box.add_child(_lbl("📯 Ruf zu den Waffen", 28))
			modal_box.add_child(_lbl("Unser Verbündeter %s zieht in den Krieg (%s). Wir kämpfen an seiner Seite gegen: %s" % [nname(w.attackers[0]), w.name, ", ".join(them)]))
		else:
			_sfx("war")
			modal_box.add_child(_lbl("🔥 Krieg!", 28))
			modal_box.add_child(_lbl("%s hat uns den Krieg erklärt (%s).\nGegner: %s" % [nname(w.attackers[0]), w.name, ", ".join(them)]))
		modal_box.add_child(_primary(_btn("⚔️ Zu den Waffen", func(): _close_modal(); _open_panel("wars"))))
		return true
	var co: int = game.nations[me].coalition.size()
	if co > known_coalition and co >= 2:
		known_coalition = co
		_set_speed(0)
		_open_modal()
		modal_box.add_child(_lbl("⚠️ Koalition gegen uns!", 28))
		modal_box.add_child(_lbl("%d Nationen haben sich wegen unserer aggressiven Expansion (😠 %d) gegen uns verbündet. Senke die AE (Zeit, Diplomatie-Technologie), sonst greifen sie an." % [co, int(game.nations[me].ae)]))
		modal_box.add_child(_primary(_btn("Verstanden", _close_modal)))
		return true
	known_coalition = mini(known_coalition, co)
	return _check_tips()


const TIPS := {
	"war": ["⚔️ Krieg", "Armeen ziehen per Antippen: Armee wählen, dann Zielprovinz. Mit 🤖 kämpft eine Armee selbst. Besetze feindliche Provinzen, um Kriegspunkte zu sammeln, und verhandle unter ⚔️ Kriege den Frieden."],
	"occupied": ["🏳️ Besetzt", "Du hältst feindliche Provinzen. Unter ⚔️ Kriege → Friedensverhandlung kannst du sie fordern oder den Gegner zum Vasallen machen. Ein orangefarbener Punkt am Tab zeigt, wann sich Frieden lohnt."],
	"unrest": ["✊ Unruhe", "Frisch erobertes Land ist unruhig, Kriegsmüdigkeit macht es schlimmer. Ab 5 droht ein Aufstand, und die Provinz kann zum alten Besitzer zurückfallen. Hilfe: Armee in der Provinz lassen oder ✊ Unruhe unterdrücken. Der Kartenmodus 'Unruhe' zeigt die Lage."],
	"ae": ["😠 Aggressive Expansion", "Deine Eroberungen machen die Nachbarn nervös. Ab %d bilden sie Koalitionen und greifen gemeinsam an. Mach Pausen, vasallisiere statt zu annektieren und nutze Ansprüche (weniger AE)."],
	"tech": ["🔬 Technologie", "Du kannst eine Technologie erforschen (🔬 Technologie). Der Punkt am Tab zeigt das an. Jede Kategorie hat drei Zweige, die du in beliebiger Reihenfolge ausbaust, dazu kommen nationale Spezial-Technologien. Unter ⚖️ Regierung ernennst du Berater, gründest Kompanien und wählst Gesetze."],
	"mission": ["🎯 Mission erfüllt", "Eine Mission ist erfüllt. Hole dir die Belohnung unter 🎯 Missionen."],
	"debt": ["💸 Schulden", "Deine Kasse ist leer. Unter −20 Gold desertieren Truppen. Nimm unter 💰 Wirtschaft einen Kredit auf, entlasse Regimenter oder schließe Frieden: Im Frieden kosten Armeen weniger."],
	"build": ["🏗️ Gebäude", "Gold investierst du in Gebäude: Provinz antippen → Gebäude. Jede fertige Stufe bringt +1 Entwicklung (außer Straßen). Unter 💰 Wirtschaft kannst du den Autobau einschalten und eine Mindestkasse festlegen."],
	"manpower": ["👥 Keine Mannschaften", "Dir gehen die Mannschaften aus. Söldner (Provinzfenster) kosten mehr Gold, brauchen aber keine Mannschaften. Gutshöfe und Kasernen erhöhen das Maximum."],
	"trade": ["🏬 Handel", "Unter 💰 Wirtschaft → Handel schickst du Händler in reiche Märkte. Handelsabkommen mit befreundeten Reichen (Länderfenster) bringen je +6 % Handelseinnahmen."],
}


## One-time beginner hints, shown when they become relevant. Returns true if one was shown.
func _check_tips() -> bool:
	if not settings.get("tips", true):
		return false
	var me: String = game.player
	var n = game.nations[me]
	var seen: Array = settings.tips_seen
	var cand := []
	if game.is_at_war(me):
		cand.append("war")
		for w in game.wars_of(me):
			if not game.demandable(w, game.is_attacker(w, me)).is_empty():
				cand.append("occupied")
				break
	for pid in game.provinces_of(me):
		if game.unrest(pid) >= 3.0:
			cand.append("unrest")
			break
	if n.ae >= float(game.coalition_threshold(game.player)) * 0.5:
		cand.append("ae")
	if game.month >= 6 and tab_badges.tech.visible:
		cand.append("tech")
	if tab_badges.missions.visible:
		cand.append("mission")
	if n.gold < 0.0:
		cand.append("debt")
	if game.is_at_war(me) and n.manpower < 1.0:
		cand.append("manpower")
	if game.month >= 12 and n.gold >= 120.0 and not n.autobuild:
		cand.append("build")
	if game.month >= 48:
		cand.append("trade")
	var due := ""
	for c in cand:
		if not seen.has(c):
			due = c
			break
	if due == "":
		return false
	seen.append(due)
	_save_settings()
	_set_speed(0)
	_open_modal()
	var tip: Array = TIPS[due]
	var body: String = tip[1] % int(game.coalition_threshold(game.player)) if due == "ae" else tip[1]
	modal_box.add_child(_lbl("💡 " + tip[0], 26))
	modal_box.add_child(_lbl(body, 18))
	modal_box.add_child(_row([_btn("Verstanden", _close_modal), _btn("Keine Tipps mehr", func():
		settings.tips = false
		_save_settings()
		_close_modal())]))
	return true


## ➕ / Plus key: from pause straight to normal speed, otherwise one step faster.
func _faster() -> int:
	return NORMAL_SPEED if speed == 0 else mini(SPEEDS.size() - 1, speed + 1)


func _set_speed(s: int) -> void:
	speed = s
	acc = 0.0
	_update_top()


func _update_top() -> void:
	if game == null:
		return
	_sync_flags()
	var n = game.nations[game.player]
	var net: float = n.income - n.expenses + game.tribute_income(game.player)
	top_labels.nation.text = nname(game.player)
	top_labels.gold.text = Icons.prefix("gold") + "%s (%s%s)" % [short_num(n.gold), "+" if net >= 0 else "", short_num(net) if absf(net) >= 100.0 else "%.1f" % net]
	top_labels.adm.text = Icons.prefix("adm") + "%d" % n.adm
	top_labels.dip.text = Icons.prefix("dip") + "%d" % n.dip
	top_labels.mil.text = Icons.prefix("mil") + "%d" % n.mil
	top_labels.manpower.text = Icons.prefix("manpower") + short_num(n.manpower)
	top_labels.army.text = Icons.prefix("army") + "%d/%d" % [game.regs_counted(game.player), game.force_cap(game.player)]
	top_labels.ae.text = Icons.prefix("ae") + "%d" % n.ae
	_update_stability_top(n)
	# settlers once the realm can colonize (any Old World realm with the exploration tech, not only Atlantic ones)
	var colon: bool = Colonial.can_settle(game, game.player)
	top_slots.settlers.visible = colon
	if colon:
		var used: int = Colonial.running_colonies(game, game.player).size()
		var tot: int = Colonial.colonists(game, n)
		top_labels.settlers.text = Icons.prefix("settlers") + "%d/%d" % [used, tot]
		top_labels.settlers.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if used < tot else Color.WHITE)
		top_slots.settlers.tooltip_text = "🏕 Siedler\nBeschäftigt\t%d\nVerfügbar\t%d\nFrei\t%d\nJede Gruppe lässt eine Kolonie wachsen.\nKlick: Neue Welt und Siedler anwerben" % [used, tot, maxi(0, tot - used)]
	top_labels.ae.add_theme_color_override("font_color", Color.TOMATO if n.ae >= game.coalition_threshold(game.player) * 0.7 else Color.WHITE)
	top_labels.gold.add_theme_color_override("font_color", Color.TOMATO if n.gold < 0 else Color.WHITE)
	top_labels.date.text = Icons.prefix("date") + game.date_string()
	# live tooltips (long press on mobile)
	var trib: float = game.tribute_income(game.player)
	# tooltips: headline, then "label<TAB>value" rows (a table in the tip), then one or two short lines
	top_slots.nation.tooltip_text = "%s\nKlick: Nation, Ränge und Boni" % nname(game.player)
	top_slots.gold.tooltip_text = "💰 Gold %d\nBilanz\t%+.2f / Monat\nSteuern\t%+.2f\nGüter\t%+.2f\nHandel\t%+.2f%s\nAusgaben\t%+.2f\nKlick auf Gold: Wirtschaft öffnen" % [
			n.gold, net, n.tax_income, n.prod_income, n.trade_income, ("\nTribut\t%+.2f" % trib) if trib != 0.0 else "", -n.expenses]
	var cap := int(game.bal.power_cap)
	var pow_use := {"adm": "Technologie, Reformen, Entwickeln", "dip": "Bündnisse, Ansprüche, Integration", "mil": "Militärtechnik, Generäle, Unruhe unterdrücken"}
	for k in ["adm", "dip", "mil"]:
		var gain: float = game.monthly_power(n, k)
		top_slots[k].tooltip_text = "%s %s %d\nPro Monat\t%+.1f\nObergrenze\t%d\nFür %s" % [Icons.emoji(k), {"adm": "Verwaltung", "dip": "Diplomatie", "mil": "Militär"}[k], int(n.get(k)), gain, cap, pow_use[k]]
		var inc: Label = top_incs[k]
		inc.text = "%+.0f" % gain if absf(gain - roundf(gain)) < 0.05 else "%+.1f" % gain
		inc.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if gain >= 0.0 else Color.TOMATO)
	var mp_gain: float = minf(game.manpower_gain(n), maxf(0.0, n.max_manpower - n.manpower))
	var ae_gain: float = minf(game.ae_decay_monthly(n), n.ae)
	top_incs.manpower.text = "%+d" % roundi(mp_gain) if mp_gain >= 0.5 else "±0"
	top_incs.manpower.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if mp_gain >= 0.5 else Color(0.7, 0.7, 0.75))
	top_incs.ae.text = "−%.1f" % ae_gain if ae_gain >= 0.05 else "±0"  # AE shrinking is good news: green
	top_incs.ae.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if ae_gain >= 0.05 else Color(0.7, 0.7, 0.75))
	top_slots.manpower.tooltip_text = "👥 Mannschaften\nJetzt\t%.0f\nMaximum\t%.0f\nPro Monat\t%+.0f (%.1f %% des Maximums)\nFüllen sich jeden Monat auf.\nGutshöfe und Kasernen erhöhen das Maximum." % [n.manpower, n.max_manpower, mp_gain, 100.0 * game.manpower_gain(n) / maxf(1.0, n.max_manpower)]
	top_slots.army.tooltip_text = "🛡️ Regimenter\nAufgestellt\t%d\nTruppenlimit\t%d\nÜber dem Limit kannst du nicht ausheben.\nKasernen, Technik und Ränge erhöhen es." % [game.regs_counted(game.player), game.force_cap(game.player)]
	top_slots.ae.tooltip_text = "😠 Aggressive Expansion\nJetzt\t%d\nPro Monat\t−%.2f\nPro Jahr\t−%.1f\nKoalitionsgrenze\t%d\nSinkt langsam, schneller mit Diplomatie-Technik.\nHohe Werte machen Nachbarn feindlich." % [n.ae, game.ae_decay_monthly(n), game.ae_decay_monthly(n) * 12.0, int(game.coalition_threshold(game.player))]
	speed_label.text = "⏸" if speed == 0 else ("½▶" if speed == 1 else ("⚔️▶" if speed > NORMAL_SPEED and _battle_slowdown() else "▶".repeat(speed - 1)))
	_fit_top()
	# tab badges and the alert bar (~7 ms, mostly the advice checks) follow in the next frame, so they don't
	# pile onto the month's last frame
	_badges_due = true


var _badges_due := false


## Stability plaque: value, level icon (4 variants) and a tooltip that explains where it is heading.
func _update_stability_top(n) -> void:
	var St = game.Stability
	var v: float = n.stability
	var lv: int = St.level(v)
	top_labels.stability.text = ("" if top_stab_icon != null else "⚖️ ") + "%+d%%" % roundi(v)
	top_labels.stability.add_theme_color_override("font_color", [Color.TOMATO, Color(1.0, 0.7, 0.45), Color.WHITE, Color(0.6, 0.9, 0.6)][lv])
	if top_stab_icon != null:
		var t: Texture2D = Icons.texture(St.LEVELS[lv].icon)
		if t != null and top_stab_icon.texture != t:
			top_stab_icon.texture = t
	top_slots.stability.tooltip_text = _stability_tip(n)


func _stability_tip(n) -> String:
	var St = game.Stability
	var tp: Dictionary = St.target_parts(game, n)
	var names := {"base": "Grundwert", "policy": "Gesetze, Rang, Berater", "war": "Kriegsmüdigkeit", "debt": "Schulden und Kredite",
			"uncored": "Nicht eingegliederte Provinzen", "ae": "Aggressive Expansion", "diplo": "Zu viele Bündnisse"}
	var rows := ""
	for k in names:
		if absf(float(tp.get(k, 0.0))) >= 0.5:
			rows += "\n%s\t%+d" % [names[k], roundi(tp[k])]
	var fx := []
	for r in UiTheme.mod_rows(St.effects(game, n.stability)):
		fx.append("%s %s" % [r[0], r[1]])
	return "⚖️ Stabilität %+d %% · %s\nZielwert\t%+d%s\nSie wandert langsam zum Zielwert. Thronwechsel, verlorene Kriege, Kriege ohne Grund und Aufstände kosten Stabilität, ein Rangaufstieg und Siege bringen welche.\nWirkung: %s\nKlick: Stabilität stärken (📜) im Nationsfenster" % [
			roundi(n.stability), St.level_name(n.stability), roundi(tp.total), rows, ", ".join(fx) if not fx.is_empty() else "keine"]


## Keep every resource of the top bar visible (AE sits last and got pushed out by big gold numbers):
## first tighter spacing, then the nation name collapses to the flag, then a smaller font.
func _fit_top() -> void:
	var res: HBoxContainer = top_slots.gold.get_parent()
	var strip: Control = res.get_parent()
	var avail: float = strip.size.x
	if avail <= 0.0:
		return
	var base_sep := 10 if _big() else 14
	# [separation, full nation name, font, icon size, plaque padding, monthly gains shown]
	var steps := [[base_sep, true, 20, 32, 8, true], [6, true, 20, 32, 6, true], [6, false, 20, 32, 6, true], [4, false, 18, 28, 4, true],
			[3, false, 16, 24, 3, true], [2, false, 15, 20, 2, true], [2, false, 15, 20, 1, false], [1, false, 14, 18, 1, false],
			[0, false, 13, 16, 0, false], [0, false, 12, 14, 0, false]]
	for st in steps:
		res.add_theme_constant_override("separation", st[0])
		for c in res.find_children("*", "TextureRect", true, false):
			c.custom_minimum_size = Vector2(st[3], st[3])
		# tight: the nation collapses to its flag (the plaque stays as a click / tooltip target)
		top_labels.nation.text = nname(game.player) if st[1] else PixelEmoji.nation(game.player)
		for k in top_labels:
			if k != "date" and top_labels[k] is Label:
				top_labels[k].add_theme_font_size_override("font_size", st[2])
		for k in top_incs:
			top_incs[k].add_theme_font_size_override("font_size", maxi(11, roundi(st[2] * 0.65)))
			top_incs[k].visible = st[5]
		_plaque_pad = st[4]
		for slot in res.get_children():  # nested boxes: make sure no stale cached minimum size is read
			slot.add_theme_stylebox_override("panel", UiTheme.plaque(false, _plaque_pad))
			slot.get_child(0).update_minimum_size()
			slot.update_minimum_size()
		res.update_minimum_size()
		if res.get_combined_minimum_size().x <= avail:
			return


## Small dots on the left tabs when something can be done there.
func _update_badges() -> void:
	if tab_badges.is_empty():
		return
	var me: String = game.player
	var n = game.nations[me]
	tab_badges.tech.visible = tech_screen.can_research(game, me)
	tab_badges.government.visible = gov_screen.can_act(game, me)
	var unrest := false
	for pid in game.provinces_of(me):
		if game.unrest(pid) >= float(game.bal.revolt_threshold) and game.provinces[pid].suppress_months == 0:
			unrest = true
			break
	tab_badges.nation.visible = unrest or game.Progression.can_upgrade(game, me)
	var mission := false
	for m in game.available_missions(me):
		if game.mission_ready(me, m):
			mission = true
	tab_badges.missions.visible = mission
	var annex := false
	for v in game.vassals_of(me):
		if game.annex_months_left(v) == 0:
			annex = true
	tab_badges.diplomacy.visible = annex
	var peace := false
	for w in game.wars_of(me):
		var att: bool = game.is_attacker(w, me)
		if game.side_tags(w, att)[0] == me and game.warscore(w) * (1.0 if att else -1.0) >= 25.0:
			peace = true
	tab_badges.wars.visible = peace
	# economy: something to do with the money
	var Eco = game.Economy
	var why := ""
	if n.gold < 0.0:
		why = "Die Kasse ist im Minus: Kredit aufnehmen oder Armeen verkleinern."
	elif n.income - n.expenses < 0.0:
		why = "Die Monatsbilanz ist negativ."
	elif not n.merchant_auto and n.merchants.size() < Eco.merchant_count(game, n):
		why = "Ein Händler ist frei."
	elif not n.loans.is_empty() and n.gold >= float(n.loans[n.loans.size() - 1]) + 100.0 and not game.is_at_war(me):
		why = "Ein Kredit kann getilgt werden."
	elif not n.autobuild and not game.is_at_war(me):
		var best: Array = Eco.best_building(game, n, false)
		if not best.is_empty() and n.gold >= Eco.building_cost(game, me, best[0], best[1]) + 50.0:
			why = "Genug Gold für ein neues Gebäude (oder Autobau einschalten)."
	tab_badges.economy.visible = why != ""
	var adv: Array = _advice()
	alert_bar.update(adv)
	var c: int = adv.size() + FirstSteps.claimable(game, me)
	tab_badges.advice.text = str(c)
	tab_badges.advice.visible = c > 0
	tab_badges.economy.get_parent().tooltip_text = "Wirtschaft" + (("\n● " + why) if why != "" else "")


## Desktop shortcuts: Space pauses/resumes, 1-3 set the speed (half, normal, fast), Esc closes panels.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F11 and _is_desktop():
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if game == null:
		return
	var k: int = event.keycode
	var act: String = _keymap.get(k, "")
	if act == "" and (k == KEY_PLUS or k == KEY_KP_ADD):
		act = "faster"
	elif act == "" and k == KEY_KP_SUBTRACT:
		act = "slower"
	elif act == "" and k == KEY_H:
		act = "help"
	elif act == "" and (k == KEY_ENTER or k == KEY_KP_ENTER):
		act = "confirm"  # Enter works like the confirm key
	if act == "confirm":
		if not _confirm():
			return
	elif act == "pause" and not modal.visible:
		if speed == 0:
			_set_speed(last_speed)
		else:
			last_speed = speed
			_set_speed(0)
	elif k >= KEY_1 and k <= KEY_0 + SPEEDS.size() - 1 and not modal.visible:
		_set_speed(k - KEY_0)
	elif act == "faster" and not modal.visible:
		_set_speed(_faster())
	elif act == "slower" and not modal.visible:
		_set_speed(maxi(1, speed - 1))
	elif act == "mapmode" and not modal.visible:
		_cycle_map_mode(-1 if event.shift_pressed else 1)
	elif act.begins_with("panel_") and not modal.visible and not event.ctrl_pressed and not event.alt_pressed:
		var pm: String = act.substr(6)
		if side_panel.visible and panel_mode == pm:
			_close_panel()
		else:
			_open_panel(pm)
	elif (act == "zoom_in" or act == "zoom_out") and not modal.visible:
		map.zoom_by(1.3 if act == "zoom_in" else 1.0 / 1.3)
	elif k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and not modal.visible:
		var d := {KEY_LEFT: Vector2(1, 0), KEY_RIGHT: Vector2(-1, 0), KEY_UP: Vector2(0, 1), KEY_DOWN: Vector2(0, -1)}[k] as Vector2
		map.pan_by(d * 160.0)
	elif act == "quick" and not modal.visible and map.hover_pid >= 0 and map.known(map.hover_pid):
		quick.open(map.hover_pid, get_local_mouse_position())
	elif (act == "build" or act == "info") and not modal.visible and panel_mode == "province" and side_panel.visible:
		prov_tab = "build" if act == "build" else "info"
		_refresh()
	elif act == "army" and not modal.visible and not event.ctrl_pressed:
		_next_army()
	elif (act == "search" or (k == KEY_F and event.ctrl_pressed)) and not modal.visible:
		_show_search()
	elif k == KEY_F12 and debug_screen.enabled():
		if side_panel.visible and panel_mode == "debug":
			_close_panel()
		else:
			debug_screen.open()
	elif act == "quicksave":
		_act("" if _save_game() else "Speichern fehlgeschlagen", "💾 Gespeichert")
	elif act == "help" and not modal.visible:
		_show_shortcuts()
	elif k == KEY_ESCAPE:
		if quick.visible:
			quick.close()
		elif modal.visible:
			# Esc closes a popup that is only information; events and peace offers need an answer
			if not game.pending_events.is_empty() or not game.pending_peace.is_empty():
				return
			_close_modal()
		elif side_panel.visible:
			_close_panel()
		else:
			_show_menu()
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
		get_tree().quit()
	elif what == NOTIFICATION_EXIT_TREE:
		_wait_save()
		debug_screen.end_session()  # clean quit (window closed, menu "Beenden")
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		debug_screen.resume_session()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if what == NOTIFICATION_APPLICATION_PAUSED:
			debug_screen.end_session(true)  # Android may kill a paused app: that is no crash
		_save_game()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if modal.visible and game != null and game.pending_events.is_empty() and game.pending_peace.is_empty():
			_close_modal()
		elif side_panel.visible:
			_panel_back()
		else:
			_show_menu()


# ---------------------------------------------------------------- modal popups

func _open_modal() -> void:
	_clear(modal_box)
	var sc := modal_box.get_parent() as ScrollContainer
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER  # _fit_modal shows it if needed
	sc.scroll_vertical = 0
	modal.visible = true
	_fit_modal.call_deferred()  # same-height content fires no resized signal


func _close_modal() -> void:
	modal.visible = false
	_refresh()


func _show_menu() -> void:
	if game == null:
		return
	_set_speed(0)
	_open_modal()
	modal_box.add_child(_lbl("☰ Menü", 30))
	modal_box.add_child(_primary(_btn("▶ Weiter", _close_modal)))
	var acts := [
		_btn("💾 Speichern", _show_slots.bind(true), "Drei Speicherplätze; dazu speichert das Spiel jedes Jahr automatisch. Schnellspeichern: F5"),
		_btn("📂 Laden", _show_slots.bind(false)),
		_btn("⚙️ Einstellungen", _show_settings, "UI-Größe, Ton, Musik, Tipps, Fenster"),
		_btn("🔍 Suchen", _show_search, "Provinz oder Nation finden und auf der Karte zeigen (am PC: S)"),
	]
	if _has_keyboard():
		acts.append(_btn("⌨️ Tastenkürzel", _show_shortcuts, "Alle Tasten auf einen Blick (F1)"))
	if debug_screen.enabled():
		acts.append(_btn("🐞 Debug", func(): _close_modal(); debug_screen.open(), "Leistung, Spielzustand, Absturzinfo, Cheats (am PC: F12)"))
	acts.append(_btn("🏠 Hauptmenü", func(): _save_game(); game = null; _show_start_menu(), "Speichert und kehrt zum Startmenü zurück."))
	if OS.get_name() != "Android" and OS.get_name() != "Web":
		acts.append(_btn("🚪 Beenden", func(): _save_game(); get_tree().quit(), "Speichert und beendet das Spiel."))
	if acts.size() % 2 == 1:
		acts.append(Control.new())
	modal_box.add_child(_grid(acts))
	modal_box.add_child(_lbl("⚔️ Schwierigkeit: %s · Rise of EU %s" % [Game.DIFFICULTY_NAMES.get(game.difficulty, "Normal"),
			DebugScreen.version()], 15, Color(0.75, 0.75, 0.75)))


## Find a province or nation by name and jump there. Unexplored land (terra incognita) stays hidden.
func _show_search() -> void:
	if game == null:
		return
	_set_speed(0)
	_open_modal()
	modal_box.add_child(_lbl("🔍 Suchen", 30))
	var edit := LineEdit.new()
	edit.placeholder_text = "Name einer Provinz oder Nation"
	edit.custom_minimum_size = Vector2(0, 52)
	edit.add_theme_font_size_override("font_size", 20)
	edit.clear_button_enabled = true
	modal_box.add_child(edit)
	var results := VBoxContainer.new()
	modal_box.add_child(results)
	modal_box.add_child(_btn("◀ Zurück", _close_modal))
	edit.text_changed.connect(func(t: String): _search_fill(results, t))
	edit.text_submitted.connect(func(_t: String):
		if results.get_child_count() > 0 and results.get_child(0) is Button:
			results.get_child(0).pressed.emit())
	_search_fill(results, "")
	(func(): if is_instance_valid(edit) and edit.is_inside_tree(): edit.grab_focus()).call_deferred()


const SEARCH_MAX := 12


## Own armies in a fixed order, idle ones (no march, no battle, manual) first; for cycling with A.
func army_cycle() -> Array:
	var idle := []
	var busy := []
	for a in game.armies_of(game.player):
		var is_idle: bool = a.target < 0 and a.path.is_empty() and not a.auto
		(idle if is_idle else busy).append(a.id)
	idle.sort()
	busy.sort()
	return idle + busy


## Select the army after the current one in army_cycle(), centre the map on it.
func _next_army() -> void:
	if game == null:
		return
	var ids := army_cycle()
	if ids.is_empty():
		_toast("Du hast keine Armee.")
		return
	var cur: int = panel_arg if panel_mode == "army" and side_panel.visible and panel_arg is int else -1
	var i := ids.find(cur)
	var id: int = ids[(i + 1) % ids.size()]
	var a = game.army_by_id(id)
	map.focus(game.provinces[a.pid].center, maxf(map.zoom, 1.2))
	_on_army_tapped(id)


## Matches for `text`: nations first, then provinces; names that start with the text come first.
func search_hits(text: String) -> Array:
	var q := text.strip_edges().to_lower()
	var out := []
	if q.length() < 2:
		return out
	var later := []
	for t in game.order:
		var n = game.nations[t]
		var nm: String = n.name.to_lower()
		if n.alive and nm.contains(q):
			(out if nm.begins_with(q) else later).append(["nation", t])
	for p in game.provinces:
		var pn: String = p.name.to_lower()
		if pn.contains(q) and Colonial.knows(game, game.player, p.id):
			(out if pn.begins_with(q) else later).append(["province", p.id])
	out.append_array(later)
	return out.slice(0, SEARCH_MAX)


func _search_fill(box: VBoxContainer, text: String) -> void:
	_clear(box)
	var hits := search_hits(text)
	if hits.is_empty():
		box.add_child(_lbl("Mindestens zwei Buchstaben eingeben." if text.strip_edges().length() < 2 else "Nichts gefunden.", 15, Color(0.75, 0.75, 0.8)))
		return
	for h in hits:
		if h[0] == "nation":
			var t: String = h[1]
			box.add_child(_btn("%s · %d Prov." % [nname(t), game.provinces_of(t).size()], _search_go.bind(h)))
		else:
			var p = game.provinces[h[1]]
			var owner: String = (" · " + nname(p.owner)) if game.nations.has(p.owner) and game.nations[p.owner].alive else ""
			box.add_child(_btn("📍 %s%s" % [p.name, owner], _search_go.bind(h)))


func _search_go(hit: Array) -> void:
	_close_modal()
	var pid: int = game.nations[hit[1]].capital if hit[0] == "nation" else int(hit[1])
	if pid >= 0:
		map.focus(game.provinces[pid].center, maxf(map.zoom, 1.2))
	if hit[0] == "nation":
		_open_panel("nation" if hit[1] == game.player else "other", hit[1] if hit[1] != game.player else null)
	else:
		_open_panel("province", pid)
		map.selected_pid = pid
	map.refresh()


func _has_keyboard() -> bool:
	return not OS.has_feature("mobile")


## Settings on their own page (from the in-game menu or the start menu).
func _show_settings() -> void:
	_open_modal()
	modal_box.add_child(_lbl("⚙️ Einstellungen", 30))
	# sliders: UI size applies when released (the whole layout rebuilds), the others at once
	var sliders := []
	sliders.append(_slider_row("🔠 UI-Größe", 0.8, 2.0, 0.05, float(settings.ui_scale), func(v): return "%d %%" % roundi(v * 100.0),
			func(v): pass,
			func(v):
				settings.ui_scale = snappedf(v, 0.05)
				_apply_settings()
				_fit_left_tabs()
				_save_settings()
				_show_settings(),
			"Größe der gesamten Oberfläche. Wird beim Loslassen übernommen."))
	sliders.append(_slider_row("🎵 Musik", 0.0, 1.0, 0.05, float(settings.get("music", 0.5)), func(v): return "aus" if v <= 0.0 else "%d %%" % roundi(v * 100.0),
			func(v):
				settings.music = v
				music.set_volume(v),
			func(v): _save_settings(),
			"Lautstärke der Hintergrundmusik. Im Krieg spielt kriegerische Musik."))
	sliders.append(_slider_row("📃 Tooltip erscheint nach", 0.0, 1500.0, 50.0, tips.delay() * 1000.0, func(v): return "%d ms" % roundi(v),
			func(v): settings.tip_show_ms = v,
			func(v): _save_settings(),
			"Wie lange die Maus über einem Element still liegt, bis der Tooltip erscheint."))
	sliders.append(_slider_row("📃 Tooltip rastet ein nach", 100.0, 3000.0, 100.0, tips.lock_s() * 1000.0, func(v): return "%d ms" % roundi(v),
			func(v): settings.tip_lock_ms = v,
			func(v): _save_settings(),
			"Wie lange der Tooltip offen bleibt, bis er einrastet (goldener Rahmen). Dann kannst du die Maus hineinbewegen und Begriffe überfahren: Erklärungen öffnen sich beliebig tief."))
	modal_box.add_child(_grid(sliders))
	var opts := [
		_btn("🔊 Ton: %s" % ("an" if settings.get("sound", true) else "aus"), func():
			settings.sound = not settings.get("sound", true)
			_save_settings()
			_show_settings()),
		_btn("💡 Tipps: %s" % ("an" if settings.tips else "aus"), func():
			settings.tips = not settings.tips
			if settings.tips:
				settings.tips_seen = []
			_save_settings()
			_show_settings(), "Einmalige Hinweise, wenn etwas Neues passiert. Einschalten zeigt alle wieder."),
		_btn("📋 Hinweisleiste: %s" % ("an" if settings.get("alerts", true) else "aus"), func():
			settings.alerts = not settings.get("alerts", true)
			_save_settings()
			alert_bar.dismissed.clear()
			_update_top()
			_show_settings(), "Kleine Symbole unter der oberen Leiste: was gerade zu tun ist und warum. Antippen öffnet das passende Fenster, Rechtsklick blendet einen Hinweis aus."),
	]
	if OS.has_feature("pc") and OS.get_name() != "Web":
		opts.append(_btn("🖥 Fenster: %s" % WINDOW_NAMES.get(str(settings.get("window", "window")), "Fenster"), func():
			_cycle_window_mode()
			_show_settings(), "Fenster, maximiertes Fenster oder randlos über den ganzen Bildschirm. F11 schaltet randlos an und aus."))
	if not OS.has_feature("mobile"):
		opts.append(_btn("👆 Große Knöpfe: %s" % ("an" if settings.get("big_ui", false) else "aus"), func():
			settings.big_ui = not settings.get("big_ui", false)
			_save_settings()
			_show_settings(), "Größere Bedienelemente für Touchscreens. Die Leisten ändern sich nach einem Neustart."))
	opts.append(_btn("🎵 Musik-Manager", _show_music_manager, "Aktuelles Stück, Weiter, Pause, Stücke ein- und ausschalten, Frieden oder Krieg festlegen."))
	if _has_keyboard():
		opts.append(_btn("⌨️ Tasten belegen", _show_key_bindings, "Tastenkürzel selbst festlegen."))
	opts.append(_btn("🐞 Debug-Modus: %s" % ("an" if settings.get("debug", false) else "aus"), func():
		settings.debug = not settings.get("debug", false)
		_save_settings()
		_show_settings(), "Leistungsanzeige über der Karte, Debug-Fenster (F12 oder im Menü) mit Speicher, Spielzustand, Absturzinfo und Test-Cheats."))
	opts.append(_btn("🌫 Nebel des Krieges: %s" % ("an" if settings.get("fog", true) else "aus"), func():
		settings.fog = not settings.get("fog", true)
		_save_settings()
		if game != null:
			game.fog_of_war = settings.fog
			map.refresh()
		_show_settings(), "Fremde Armeen, Schlachten und Truppentransporte siehst du nur in der Nähe deines Landes, deiner Verbündeten, deiner Armeen und Flotten. Alles andere liegt im Nebel (dunkler Schleier). Grenzen und Besitzer bleiben bekannt."))
	opts.append(_btn("⚔️ Schlachten langsam: %s" % ("an" if settings.get("slow_battles", true) else "aus"), func():
		settings.slow_battles = not settings.get("slow_battles", true)
		_save_settings()
		_show_settings(), "Solange eine eigene Schlacht läuft, läuft das Spiel höchstens im normalen Tempo, damit du jede Runde verfolgen kannst."))
	if opts.size() % 2 == 1:
		opts.append(Control.new())
	modal_box.add_child(_grid(opts))
	modal_box.add_child(_btn("◀ Zurück", _show_menu if game != null else _show_start_menu))


## "Label  value" above a slider. `fmt` turns the value into text, `live` runs while dragging,
## `done` once when released (or clicked). Mouse wheel never moves it (it scrolls the panel).
func _slider_row(text: String, lo: float, hi: float, step: float, value: float, fmt: Callable, live: Callable, done: Callable, tip: String = "") -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var l := _lbl("%s: %s" % [text, fmt.call(value)], 18)
	box.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = step
	sl.set_value_no_signal(clampf(value, lo, hi))
	sl.custom_minimum_size = Vector2(0, 52 if _big() else 36)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.focus_mode = Control.FOCUS_NONE
	sl.scrollable = false
	sl.value_changed.connect(func(v: float):
		l.text = "%s: %s" % [text, fmt.call(v)]
		live.call(v))
	sl.drag_ended.connect(func(changed: bool):
		if changed:
			done.call(sl.value))
	box.add_child(sl)
	if tip != "":
		box.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
	return box


# ---------------------------------------------------------------- key bindings

func _show_key_bindings() -> void:
	_open_modal()
	modal_box.add_child(_lbl("⌨️ Tasten belegen", 30))
	modal_box.add_child(_lbl("Auf eine Taste klicken, dann die neue Taste drücken. Esc bricht ab. Wird sie schon benutzt, tauschen beide. Fest: Esc, F11, F12, Zahlen 1–3 (Tempo), Pfeiltasten.", 15, Color(0.72, 0.75, 0.82)))
	var opts := []
	for a in KEY_ACTIONS:
		var id: String = a[0]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var l := _lbl(a[1], 16)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var waiting := _rebinding == id
		var b := _btn("…" if waiting else OS.get_keycode_string(key_of(id)), func():
			_rebinding = id
			_show_key_bindings()
			_toast("⌨️ Taste für „%s“ drücken (Esc: abbrechen)" % _action_label(id)))
		b.custom_minimum_size.x = 130
		row.add_child(b)
		opts.append(row)
	modal_box.add_child(_grid(opts))
	modal_box.add_child(_btn("↺ Alle auf Standard", func():
		settings.erase("keys")
		_rebuild_keymap()
		_refresh_tab_tips()
		_save_settings()
		_show_key_bindings()))
	modal_box.add_child(_btn("◀ Zurück", func():
		_rebinding = ""
		_show_settings()))


func _action_label(id: String) -> String:
	for a in KEY_ACTIONS:
		if a[0] == id:
			return a[1]
	return id


## The next key press while `_rebinding` is set (called from _input).
func _capture_key(k: int) -> void:
	var id := _rebinding
	_rebinding = ""
	if k == KEY_ESCAPE:
		_show_key_bindings()
		return
	if RESERVED_KEYS.has(k):
		_toast("⌨️ %s ist fest belegt" % OS.get_keycode_string(k))
		_show_key_bindings()
		return
	set_key(id, k)
	_show_key_bindings()


## Binds `k` to the action; an action that held `k` gets the key this one had (swap).
func set_key(id: String, k: int) -> void:
	var old := key_of(id)
	var keys: Dictionary = settings.get("keys", {})
	for a in KEY_ACTIONS:
		if a[0] != id and key_of(a[0]) == k:
			keys[a[0]] = old
	keys[id] = k
	settings.keys = keys
	_rebuild_keymap()
	_refresh_tab_tips()
	_save_settings()


# ---------------------------------------------------------------- music manager

func _show_music_manager() -> void:
	_open_modal()
	modal_box.add_child(_lbl("🎵 Musik-Manager", 30))
	var now := _lbl("", 20, Color(0.97, 0.85, 0.45))
	modal_box.add_child(now)
	var upd := func() -> void:
		if music.current == "":
			now.text = "Stille" if music.volume > 0.0 else "Musik ist aus"
		else:
			var total := music.track_length()
			now.text = "🎵 %s (%s)   %d:%02d / %d:%02d%s" % [Music.TITLES.get(music.current, music.current),
					"Krieg" if Music.TRACKS[music.current] == "war" else "Frieden", int(music.track_position()) / 60, int(music.track_position()) % 60,
					int(total) / 60, int(total) % 60, "   ⏸" if music.paused else ""]
	upd.call()
	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.timeout.connect(func(): if is_instance_valid(now): upd.call())
	now.add_child(timer)
	modal_box.add_child(_slider_row("🔊 Lautstärke", 0.0, 1.0, 0.05, float(settings.get("music", 0.5)), func(v): return "aus" if v <= 0.0 else "%d %%" % roundi(v * 100.0),
			func(v):
				settings.music = v
				music.set_volume(v),
			func(v): _save_settings()))
	var mood_names := {"": "Automatisch (Krieg / Frieden)", "peace": "Immer Frieden", "war": "Immer Krieg"}
	modal_box.add_child(_grid([
		_btn("⏸ Pause / Weiter", func():
			music.set_paused(not music.paused)
			upd.call(), "Hält das aktuelle Stück an oder setzt es fort."),
		_btn("▶ Nächstes Stück", func():
			music.skip()
			await get_tree().create_timer(0.3).timeout
			if is_instance_valid(now):
				upd.call()),
		_btn("🕊️ Stimmung: %s" % mood_names[music.lock_mood], func():
			var order := ["", "peace", "war"]
			music.set_lock(order[(order.find(music.lock_mood) + 1) % 3])
			settings.music_mood = music.lock_mood
			_save_settings()
			_show_music_manager(), "Automatisch: Kriegsmusik, solange du im Krieg bist. Sonst nur Friedens- oder nur Kriegsstücke."),
		_btn("📋 Titel-Hinweis: %s" % ("an" if settings.get("music_toast", true) else "aus"), func():
			settings.music_toast = not settings.get("music_toast", true)
			_save_settings()
			_show_music_manager(), "Zeigt den Namen eines neuen Stücks kurz im Spiel."),
	]))
	modal_box.add_child(_lbl("Stücke", 20))
	var rows := []
	for id in Music.TRACKS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var cb := CheckBox.new()
		cb.text = ""
		cb.button_pressed = not music.disabled.has(id)
		cb.focus_mode = Control.FOCUS_NONE
		cb.tooltip_text = "Im Wechsel spielen"
		cb.toggled.connect(func(on: bool):
			music.set_enabled(id, on)
			settings.music_off = music.disabled.duplicate()
			_save_settings())
		row.add_child(cb)
		var b := _btn("▶ %s %s" % ["⚔️" if Music.TRACKS[id] == "war" else "🕊️", Music.TITLES.get(id, id)], func():
			music.play_track(id)
			upd.call(), "Jetzt abspielen")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
		rows.append(row)
	modal_box.add_child(_grid(rows))
	modal_box.add_child(_btn("◀ Zurück", _show_settings))


## Fixed shortcuts; the rebindable ones are listed from KEY_ACTIONS.
const SHORTCUTS := [
	["1 – 3", "Tempo ½ / normal / schnell"], ["Pfeile", "Karte verschieben"], ["Mausrad", "Zoom"], ["Strg+F", "Provinz oder Nation suchen"],
	["F11", "Randloses Vollbild"], ["Esc", "schließen / Menü"], ["F12", "Debug-Fenster (Debug-Modus)"],
	["Rechtsklick", "Schnellaktionen auf einer Provinz (mit gewählter Armee: dorthin marschieren)"],
	["Tooltip", "kurz stillhalten: rastet ein, Begriffe überfahren erklärt sie, anklicken öffnet ihr Fenster"],
]


func _show_shortcuts() -> void:
	_set_speed(0)
	_open_modal()
	modal_box.add_child(_lbl("⌨️ Tastenkürzel", 30))
	modal_box.add_child(_lbl("Ein Panel-Kürzel ein zweites Mal gedrückt schließt das Panel wieder. Umschalt+Tab: voriger Kartenmodus.", 15, Color(0.72, 0.75, 0.82)))
	# one "key  action" cell per shortcut, two columns where there is room
	var g := GridContainer.new()
	g.columns = 2 if get_viewport_rect().size.x >= 1000 else 1
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 0)
	var rows: Array = SHORTCUTS.duplicate()
	for a in KEY_ACTIONS:  # the player's own keys
		rows.append([OS.get_keycode_string(key_of(a[0])), a[1]])
	for e in rows:
		var c := _bb("[color=#ffd873]%s[/color]   %s" % e, 16)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(c)
	modal_box.add_child(g)
	modal_box.add_child(_btn("◀ Zurück", _show_menu if game != null else _close_modal))


func _show_event(event_id: String) -> void:
	var e: Dictionary = game.event_by_id[event_id]
	_sfx("event")
	_open_modal()
	var pic := _event_picture(e)
	if pic != null:
		modal_box.add_child(pic)
	var kind: Array = event_kind(e)
	if kind.is_empty():
		modal_box.add_child(_lbl("📯 " + e.title, 28))
	else:
		modal_box.add_child(_lbl("%s %s" % [kind[0], e.title], 28))
		var band := PanelContainer.new()
		band.add_theme_stylebox_override("panel", UiTheme.card("", 6))
		var bl := _lbl("%s  %s\n%s" % [kind[0], kind[1], kind[2]], 15, kind[3])
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		band.add_child(bl)
		modal_box.add_child(band)
	modal_box.add_child(_lbl(e.text, 18))
	for i in e.options.size():
		var o: Dictionary = e.options[i]
		var ob := _rich_btn(o.text, effects_bb(o.get("effects", {})), _choose_event.bind(event_id, i))
		if e.options.size() == 1:  # one way out: the confirm key takes it (several options are a decision)
			ob.get_child(0).set_meta("confirm", true)
		modal_box.add_child(ob)


## Event categories with their own icon and explanation line: [icon, name, what it means, colour], [] = plain event.
## "kind" in events.json, age decisions (age_q_*) by id.
func event_kind(e: Dictionary) -> Array:
	var k: String = str(e.get("kind", ""))
	if k == "" and str(e.get("id", "")).begins_with("age_q_"):
		k = "decision"
	match k:
		"decision":
			var q: Dictionary = game.age_q.get(str(e.id).substr(6), {})
			var age := ""
			for a in game.age_cfg.get("ages", []):
				if a.id == q.get("age", ""):
					age = "Zeitalter: %s · " % a.name
			return ["⚖️", "Historische Entscheidung", "%sDie Antwort gilt für den Rest des Spiels und lässt sich unter Technologie ⚖ zweimal vertiefen." % age, UiTheme.GOLD]
		"alliance":
			return ["🤝", "Bündniswahl", "Einmalig zu Spielbeginn. Historische Partner sind markiert, jeder Nachbar ist möglich. Verbündete treten deinen Kriegen bei.", Color(0.7, 0.85, 1.0)]
		"poison":
			return ["☠️", "Wahl zwischen Übeln", "Jede Antwort kostet etwas. Wähle das kleinere Übel für dein Reich.", Color(0.95, 0.6, 0.55)]
		"warning":
			return ["⚠️", "Drohende Katastrophe", "Noch lässt sie sich abwenden. Wer jetzt spart, riskiert, dass sie in den nächsten Jahren ausbricht.", Color(1.0, 0.8, 0.4)]
		"disaster":
			return ["🔥", "Katastrophe", "Die Warnung kam zu spät oder wurde überhört. Jetzt geht es darum, den Schaden zu begrenzen.", Color(1.0, 0.5, 0.4)]
	return []


var _event_motifs = null


## Framed pixel-art scene for an event: its "image" field, else assets/art/events/event_motifs.json
## (tools/art/event_motifs.py), else the court scene. Several events share one motif.
func _event_picture(e: Dictionary) -> TextureRect:
	if _event_motifs == null:
		var f := FileAccess.open("res://assets/art/events/event_motifs.json", FileAccess.READ)
		_event_motifs = JSON.parse_string(f.get_as_text()) if f != null else {}
	var motif: String = e.get("image", _event_motifs.get(e.id, "court"))
	var path := "res://assets/art/events/%s.png" % motif
	if not ResourceLoader.exists(path):
		return null
	var r := TextureRect.new()
	r.texture = load(path)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.custom_minimum_size = Vector2(0, 200)
	return r


func _choose_event(event_id: String, idx: int) -> void:
	game.choose_event_option(game.player, event_id, idx)
	_close_modal()
	_update_top()
	map.refresh()
	if not game.pending_events.is_empty():
		_show_event(game.pending_events[0])


func _show_peace_offer(offer: Dictionary) -> void:
	var w = game.war_by_id(int(offer.war))
	if w == null:
		game.pending_peace.erase(offer)
		return
	_open_modal()
	modal_box.add_child(_lbl("🕊️ Friedensangebot", 28))
	var names := []
	for pid in offer.pids:
		names.append("%s (%d)" % [game.provinces[pid].name, game.provinces[pid].dev])
	var ws: float = game.warscore(w) * (1.0 if game.is_attacker(w, game.player) else -1.0)
	var who: String = nname(offer.from)
	var txt := ""
	if offer.pids.is_empty():
		txt = "%s bietet einen weißen Frieden an (keine Gebietsänderungen)." % who
	elif offer.get("from_receives", true):
		txt = "%s fordert: %s" % [who, ", ".join(names)]
	else:
		txt = "%s bietet uns an: %s" % [who, ", ".join(names)]
	modal_box.add_child(_lbl(txt + "\nKriegspunktestand (unsere Sicht): %+d" % int(ws), 18))
	modal_box.add_child(_primary(_btn("✅ Annehmen", func(): game.answer_player_peace(offer, true); _close_modal(); map.refresh(); _update_top())))
	modal_box.add_child(_btn("❌ Ablehnen", func(): game.answer_player_peace(offer, false); _close_modal()))


func _show_game_over() -> void:
	_set_speed(0)
	_open_modal()
	var alive: bool = game.nations[game.player].alive
	modal_box.add_child(_lbl("🏁 Spielende" if alive else "☠️ Deine Nation wurde vernichtet", 32))
	var ranking := []
	for tag in game.order:
		if game.nations[tag].alive:
			ranking.append([game.score(tag), tag])
	ranking.sort_custom(func(a, b): return a[0] > b[0])
	var text := ""
	for i in mini(10, ranking.size()):
		var tag: String = ranking[i][1]
		var mark := "  ⬅️" if tag == game.player else ""
		text += "%d. %s – %d Punkte%s\n" % [i + 1, nname(tag), int(ranking[i][0]), mark]
	for i in ranking.size():
		if ranking[i][1] == game.player and i >= 10:
			text += "…\n%d. %s – %d Punkte\n" % [i + 1, nname(game.player), int(ranking[i][0])]
	modal_box.add_child(_lbl(text, 18))
	if not game.stats.has("hall_place"):
		game.stats.hall_place = HallOfFame.add(HallOfFame.entry_for(game))
	var place: int = int(game.stats.hall_place)
	modal_box.add_child(_lbl(("🏆 Neuer Rekord: Platz 1 in deiner Ruhmeshalle!" if place == 1 else "🏆 Platz %d in deiner Ruhmeshalle" % place), 18, Color(1, 0.9, 0.6)))
	modal_box.add_child(_lbl(_summary_text(), 16, Color(0.85, 0.85, 0.75)))
	if game.history.size() >= 2:
		modal_box.add_child(_history_chart(260))
	if game.score_history.size() >= 2:
		modal_box.add_child(_lbl("📈 Verlauf der Großmächte", 18))
		modal_box.add_child(_score_chart(260))
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	var row := [_btn("🏆 Ruhmeshalle", _show_hall), _btn("🌍 Weltgeschichte", _show_chronicle), _btn("🏠 Hauptmenü", func(): game = null; _show_start_menu())]
	if game.can_play_on():
		row.insert(0, _btn("▶️ Weiterspielen", _play_on, "Ohne Enddatum weiterspielen. Wertung und Ruhmeshalle bleiben wie sie sind."))
	modal_box.add_child(_grid(row))


func _play_on() -> void:
	if game.play_on():
		_close_modal()
		_set_speed(NORMAL_SPEED)


## The world history of this game (Game.chronicle), oldest first, one heading per year.
func _show_chronicle() -> void:
	_open_modal()
	modal_box.add_child(_lbl("🌍 Weltgeschichte %d–%d" % [int(game.bal.start_year), game.year()], 32))
	_chronicle_rows(modal_box, false)
	modal_box.add_child(_btn("◀ Zurück", _show_game_over))


## Chronicle lines grouped by year into `box`; newest first when `newest_first`.
func _chronicle_rows(box: Control, newest_first: bool, limit: int = -1) -> void:
	var c: Array = game.chronicle
	if c.is_empty():
		box.add_child(_lbl("Noch ist nichts Weltbewegendes geschehen.", 15, Color(0.8, 0.8, 0.8)))
		return
	var idx: Array = range(c.size())
	if newest_first:
		idx.reverse()
	var last_y := -1
	var k := 0
	for i in idx:
		if limit >= 0 and k >= limit:
			break
		var y: int = int(game.bal.start_year) + (int(game.bal.start_month) - 1 + int(c[i][0])) / 12
		if y != last_y:
			box.add_child(_lbl(str(y), 15, Color(0.7, 0.8, 0.9)))
			last_y = y
		var l := _lbl(str(c[i][1]), 15)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
		k += 1


## All finished games, best first: nation, difficulty, points, final rank, year, date.
func _show_hall() -> void:
	var had_game: bool = game != null and not game.game_over
	_open_modal()
	modal_box.add_child(_lbl("🏆 Ruhmeshalle", 32))
	var entries := HallOfFame.load_entries()
	if entries.is_empty():
		modal_box.add_child(_lbl("Noch keine beendete Partie. Spiele bis 1644 (oder bis zum Untergang), dann steht dein Ergebnis hier.", 16, Color(0.8, 0.8, 0.8)))
	else:
		modal_box.add_child(_lbl("Deine beendeten Partien, beste zuerst.", 16, Color(0.8, 0.8, 0.8)))
		var i := 0
		for e in entries:
			i += 1
			var nd: Dictionary = data.nations.get(str(e.tag), {})
			var name: String = "%s %s" % [PixelEmoji.nation(str(e.tag), nd.get("emoji", "")), nd.get("name", str(e.tag))]
			var fate: String = ("Rang %d" % int(e.rank)) if bool(e.get("alive", true)) else "☠️ vernichtet"
			var row := _lbl("%d. %s · %d Punkte · %s · %s · %d 🏘️ · %d Prov. · %s" % [
					i, name, int(e.score), Game.DIFFICULTY_NAMES.get(str(e.difficulty), str(e.difficulty)), fate, int(e.get("dev", 0)), int(e.get("provinces", 0)), str(e.get("date", ""))], 16,
					Color(1, 0.9, 0.6) if i == 1 else Color(0.92, 0.92, 0.95))
			row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			modal_box.add_child(row)
	modal_box.add_child(_btn("◀ Zurück", func():
		if had_game:
			_close_modal()
		elif game != null and game.game_over:
			_show_game_over()
		else:
			_show_start_menu()))


# ---------------------------------------------------------------- side panel

func _summary_text() -> String:
	var s: Dictionary = game.stats
	var h: Array = game.history
	var t := "Deine Bilanz:\n"
	if not h.is_empty():
		var best := 999
		var peak := 0
		for e in h:
			best = mini(best, e[2])
			peak = maxi(peak, e[1])
		t += "🏘️ Entwicklung %d → %d (Höchststand %d) · Bester Rang: %d\n" % [h[0][1], h[-1][1], peak, best]
	t += "⚔️ Schlachten %d gewonnen / %d verloren · 🕊️ Kriege %d gewonnen / %d verloren\n" % [
			s.get("player_battles_won", 0), s.get("player_battles_lost", 0), s.get("player_wins", 0), s.get("player_losses", 0)]
	t += "🎯 Missionen erfüllt: %d" % game.nations[game.player].missions_done.size()
	return t


## Line chart of the player's development (gold) and rank (blue, top = 1st) over the years.
func _history_chart(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(300, height)
	var h: Array = game.history
	c.draw.connect(func():
		var sz: Vector2 = c.size
		c.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.1, 0.11, 0.14))
		if h.size() < 2:
			return
		var max_dev := 1.0
		var min_dev := 1e9
		for e in h:
			max_dev = maxf(max_dev, e[1])
			min_dev = minf(min_dev, e[1])
		# show the change, not the absolute size: axis from just below the minimum to just above the maximum
		var lo: float = maxf(0.0, min_dev - maxf(5.0, (max_dev - min_dev) * 0.15))
		var hi: float = max_dev + maxf(5.0, (max_dev - min_dev) * 0.15)
		var dev_pts := PackedVector2Array()
		var rank_pts := PackedVector2Array()
		var n: int = game.order.size()
		for i in h.size():
			var x: float = 8.0 + (sz.x - 16.0) * i / (h.size() - 1)
			dev_pts.append(Vector2(x, sz.y - 24.0 - (sz.y - 72.0) * (h[i][1] - lo) / (hi - lo)))
			rank_pts.append(Vector2(x, 48.0 + (sz.y - 72.0) * (h[i][2] - 1) / maxf(1.0, n - 1)))
		c.draw_polyline(rank_pts, Color(0.35, 0.6, 1.0, 0.8), 2.0)
		c.draw_polyline(dev_pts, Color(1.0, 0.8, 0.3), 3.0)
		var font := c.get_theme_default_font()
		c.draw_string(font, Vector2(10, 22), "🏘️ Entwicklung %d–%d" % [int(min_dev), int(max_dev)], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.8, 0.3))
		c.draw_string(font, Vector2(10, 42), "🏆 Rang (oben = 1.)", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.35, 0.6, 1.0))
		c.draw_string(font, Vector2(10, sz.y - 12), str(h[0][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7))
		c.draw_string(font, Vector2(sz.x - 50, sz.y - 12), str(h[-1][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7)))
	return c


## Score lines of today's five best realms and the player over the years (game.score_history), in their
## map colours, each line ending in its flag. A realm outside the top 8 in a year leaves a gap.
func _score_chart(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(300, height)
	var h: Array = game.score_history
	var now: Dictionary = h[-1][1]
	var tags: Array = now.keys()
	tags.sort_custom(func(a, b): return now[a] > now[b])
	tags = tags.slice(0, 5)
	if not tags.has(game.player) and now.has(game.player):
		tags.append(game.player)
	c.tooltip_text = "\n".join(tags.map(func(t): return "%s: %d Punkte" % [game.nations[t].name, now[t]]))
	c.draw.connect(func():
		var sz: Vector2 = c.size
		c.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.1, 0.11, 0.14))
		var hi := 1.0
		for e in h:
			for t in tags:
				hi = maxf(hi, e[1].get(t, 0))
		hi *= 1.08
		var font := c.get_theme_default_font()
		var left := 8.0
		var right := sz.x - 40.0  # room for the flags at the line ends
		var top := 10.0
		var bottom := sz.y - 26.0
		for frac in [0.5, 1.0]:  # two guide lines with their score
			var y: float = bottom - (bottom - top) * frac / 1.08
			c.draw_line(Vector2(left, y), Vector2(right, y), Color(1, 1, 1, 0.08), 1.0)
			c.draw_string(font, Vector2(left + 2, y - 3), str(int(hi / 1.08 * frac)), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.6, 0.6, 0.6))
		var ends := []  # [y, tag] of every line that reaches today, for the flags
		for t in tags:
			var col: Color = game.nations[t].color.lightened(0.25)
			var w := 4.0 if t == game.player else 2.0
			var seg := PackedVector2Array()
			var last := Vector2.ZERO
			for i in h.size():
				if not h[i][1].has(t):
					if seg.size() >= 2:
						c.draw_polyline(seg, col, w)
					seg = PackedVector2Array()
					continue
				var p := Vector2(left + (right - left) * i / (h.size() - 1), bottom - (bottom - top) * h[i][1][t] / hi)
				seg.append(p)
				last = p
			if seg.size() >= 2:
				c.draw_polyline(seg, col, w)
			if h[-1][1].has(t):
				ends.append([last.y, t])
		ends.sort_custom(func(a, b): return a[0] < b[0])
		var y_min := top + 8.0
		for e in ends:  # stack the flags so close lines do not hide each other's flag
			var y: float = maxf(e[0], y_min)
			c.draw_string(font, Vector2(right + 4, y + 8), PixelEmoji.nation(e[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
			y_min = y + 22.0
		c.draw_string(font, Vector2(left, sz.y - 6), str(h[0][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7))
		c.draw_string(font, Vector2(right - 40, sz.y - 6), str(h[-1][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7)))
	return c


## Large touch targets: always on phones, optional on desktop (menu).
func _big() -> bool:
	return OS.has_feature("mobile") or settings.get("big_ui", false)


func _open_panel(mode: String, arg = null, remember: bool = true) -> void:
	if game == null:
		return
	if remember and side_panel.visible and panel_mode != "" and (panel_mode != mode or panel_arg != arg):
		panel_history.append([panel_mode, panel_arg])
		if panel_history.size() > 12:
			panel_history.pop_front()
	side_back.visible = not panel_history.is_empty()
	panel_mode = mode
	panel_arg = arg
	side_panel.visible = true
	if mode != "army":
		selected_army = -1
		map.selected_army = -1
	if mode != "province":
		map.selected_pid = -1
	map.select_sea(str(arg) if mode == "sea" else "")
	if mode == "peace":
		peace_selection = {}
	_refresh()
	side_scroll.scroll_vertical = 0
	map.refresh()


func _panel_back() -> void:
	if panel_history.is_empty():
		_close_panel()
		return
	var prev: Array = panel_history.pop_back()
	if prev[0] == "army":
		_on_army_tapped(prev[1])
		side_back.visible = not panel_history.is_empty()
		return
	_open_panel(prev[0], prev[1], false)


func _close_panel() -> void:
	side_panel.visible = false
	panel_history.clear()
	side_back.visible = false
	panel_mode = ""
	selected_army = -1
	map.selected_army = -1
	map.selected_pid = -1
	map.select_sea("")
	map.refresh()


func _refresh() -> void:
	_update_top()
	if not side_panel.visible or game == null:
		return
	var scroll := side_scroll.scroll_vertical
	_clear(side_box)
	match panel_mode:
		"province":
			_panel_province(panel_arg)
		"army":
			_panel_army(panel_arg)
		"nation":
			_panel_nation()
		"diplomacy":
			_panel_diplomacy()
		"other":
			_panel_other(panel_arg)
		"wars":
			_panel_wars()
		"navy":
			_panel_navy()
		"sea":
			_panel_sea(panel_arg)
		"peace":
			_panel_peace(panel_arg)
		"missions":
			_panel_missions()
		"log":
			_panel_log()
		"ranking":
			_panel_ranking()
		"hre":
			_panel_hre()
		"economy":
			_panel_economy()
		"mapmodes":
			_panel_mapmodes()
		"tech":
			tech_screen.build()
		"government":
			gov_screen.build()
		"modifiers":
			_panel_modifiers()
		"advice":
			_panel_advice()
		"debug":
			debug_screen.build()
	side_scroll.set_deferred("scroll_vertical", scroll)
	_fit_title.call_deferred()


## Long panel titles (nation names, "Heiliges Römisches Reich") get a smaller font instead of "…".
func _fit_title() -> void:
	var font: Font = side_title.get_theme_font("font")
	var avail: float = side_title.size.x
	var fs := 24
	while fs > 15 and font.get_string_size(side_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > avail:
		fs -= 1
	side_title.add_theme_font_size_override("font_size", fs)
	side_title.tooltip_text = side_title.text
	side_title.mouse_filter = Control.MOUSE_FILTER_PASS


## Short number for tight spots: 950, 12.3k, 123k, 1.2M (the exact value goes into the tooltip).
static func short_num(v: float) -> String:
	var a := absf(v)
	var sgn := "-" if v < 0 else ""
	if a < 10000.0:
		return "%d" % int(v)
	if a < 100000.0:
		return sgn + ("%.1fk" % (a / 1000.0)).replace(".0k", "k")
	if a < 1000000.0:
		return sgn + "%dk" % int(a / 1000.0)
	return sgn + ("%.1fM" % (a / 1000000.0)).replace(".0M", "M")


func _on_province_tapped(pid: int) -> void:
	if selected_army >= 0:
		var a = game.army_by_id(selected_army)
		if a != null and a.owner == game.player:
			a.auto = false
			var err: String
			var ok_msg := "🚶 Marschbefehl nach %s" % game.provinces[pid].name
			if sea_order:
				err = Naval.transport(game, a, pid)
				ok_msg = "⛵ Die Armee sticht in See nach %s" % game.provinces[pid].name
			else:
				err = game.move_army(a, pid)
				# no way by land: by ship, if the army stands in a port and the target has a coast
				if err != "" and game.province_seas.has(pid):
					var sea_why: String = Naval.transport_block_reason(game, a, pid)
					if sea_why == "":
						err = Naval.transport(game, a, pid)
						ok_msg = "⛵ Kein Landweg: die Armee sticht in See nach %s" % game.provinces[pid].name
					elif game.province_seas.has(a.pid):
						err += "\n⛵ Seeweg: " + sea_why
			if err == "":
				# one order per selection: the next tap on the map looks around instead of moving again
				selected_army = -1
				map.selected_army = -1
				sea_order = false
			_act(err, ok_msg if err == "" else "")
			map.refresh()
			return
	map.selected_pid = pid
	_open_panel("province", pid)
	map.selected_pid = pid


## Long press (phone): quick actions next to the finger, no march order. Their "📍 Infos" opens the panel.
func _on_province_info(pid: int) -> void:
	if game == null:
		return
	quick.open(pid, _press_pos if _touch_input else map.get_local_mouse_position())


## Right click (PC): with an own army selected it marches there (like a left click), else quick actions.
func _on_province_context(pid: int, at: Vector2) -> void:
	if game == null:
		return
	if selected_army >= 0:
		_on_province_tapped(pid)
		return
	quick.open(pid, at)


## Province panel without a march order.
func _open_province_info(pid: int) -> void:
	selected_army = -1
	map.selected_army = -1
	map.selected_pid = pid
	_open_panel("province", pid)
	map.selected_pid = pid


func _on_army_tapped(id: int) -> void:
	if selected_army == id:
		_close_panel()
		return
	# with an own army selected, tapping a foreign army means: march there (attack)
	var tapped = game.army_by_id(id)
	if selected_army >= 0 and tapped != null and tapped.owner != game.player:
		var mine = game.army_by_id(selected_army)
		if mine != null and mine.owner == game.player:
			_on_province_tapped(tapped.pid)
			return
	if side_panel.visible and panel_mode != "" and panel_mode != "army":
		panel_history.append([panel_mode, panel_arg])
	side_back.visible = not panel_history.is_empty()
	selected_army = id
	sea_order = false
	map.selected_army = id
	map.selected_pid = -1
	panel_mode = "army"
	panel_arg = id
	side_panel.visible = true
	_refresh()
	map.refresh()


func _panel_province(pid: int) -> void:
	var p = game.provinces[pid]
	var me: String = game.player
	var n = game.nations[me]
	var Eco = game.Economy
	side_title.text = "📍 " + p.name
	if p.owner == Colonial.NATIVE:
		_panel_native_land(p)
		return
	var own: bool = p.owner == me
	if not own:
		side_box.add_child(_nation_btn(p.owner, "", _open_panel.bind("other", p.owner), "Besitzer: "))
	var tab: String = prov_tab if own else "info"
	if own:
		var tabs := []
		for e in [["info", "📍 Provinz"], ["build", "🏗️ Bauen"], ["army", "⚔️ Militär"]]:
			var key: String = e[0]
			var b := _btn(e[1], func(): prov_tab = key; _refresh())
			if tab == key:
				b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
				b.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.4))
			tabs.append(b)
		side_box.add_child(_row(tabs))
	if tab == "build":
		_province_buildings(p)
		return
	if tab == "army":
		_province_army(p)
		return
	var fight_here = Warfare.battle_at(game, pid)
	if fight_here != null:
		_battle_report(fight_here)
	var gd: Dictionary = game.goods_def[p.good]
	var price: float = game.prices[p.good]
	# facts as a two-column grid of small cells, each with its explanation (hover / long press)
	var chips: Array = []
	chips.append(_chip("🏘️ Entwicklung %d" % p.dev,
			"Entwicklung erhöht Steuern, Güterproduktion, Handelsmacht und Mannschaften. Alle %d Stufen gibt es einen Bauplatz mehr (höchstens %d)." % [int(game.bal.dev_per_building_slot), int(game.bal.building_slots_max)]))
	chips.append(_chip("🏗️ Bauplätze %d / %d" % [p.buildings.size(), Eco.slots(game, p)], "Belegte und mögliche Gebäudeplätze. Mehr Entwicklung bringt mehr Plätze, eine Stadt einen zusätzlichen."))
	var Urb = game.Urban
	var city_good: bool = Urb.is_city_good(game, p.good)
	var fit: bool = city_good == p.urban
	var tier: int = Urb.tier(game, p)
	var nxt: int = Urb.next_dev(game, p)
	var bar := ""
	var pr: float = Urb.progress(game, p)
	for i in 5:
		bar += "●" if float(i) < pr * 5.0 - 0.001 else "·"
	var step_txt: String = ("%s %d%% (noch %d Entwicklung)" % [bar, int(pr * 100.0), nxt]) if nxt > 0 else "höchste Stufe"
	var tier_icon: String = ["🌾", "🏙️", "🏛️", "👑"][tier]
	var city_info := "Stadt: +%d %% Steuern, +%d %% Handelsmacht, ein Bauplatz mehr, aber %d %% weniger Mannschaften und +%.1f Unruhe. Stadtgüter (Tuch, Wein, Salz, Metalle) werden hier +%d %% besser hergestellt%s." % [
			int(float(game.bal.urban_local.tax) * 100), int(float(game.bal.urban_local.trade_power) * 100), int(-float(game.bal.urban_local.manpower) * 100), float(game.bal.urban_local.unrest), int(float(game.bal.goods_fit_production) * 100),
			(" – passt zu %s" % gd.name) if fit else (" – %s ist ein Landgut und passt nicht" % gd.name)]
	if tier >= 2:
		var te: Dictionary = game.bal.urban_tier_local[str(tier)]
		city_info += "\n%s: zusätzlich +%d %% Steuern, +%d %% Handelsmacht, +%d Bauplätze, +%.1f Unruhe." % [Urb.tier_name(tier), int(float(te.tax) * 100), int(float(te.trade_power) * 100), int(game.bal.urban_tier_slots[tier - 2]), float(te.unrest)]
	var next_info := ""
	if tier == 0:
		next_info = "\nFortschritt zur Stadt: Ab Entwicklung %d wächst Land von selbst zur Stadt (oder gründe sie früher selbst, ab Entwicklung %d)." % [int(game.bal.urban_auto_dev), int(game.bal.urban_min_dev)]
	elif tier == 1:
		next_info = "\nFortschritt zur Großstadt: ab Entwicklung %d, zur Metropole ab %d." % [int(game.bal.urban_big_dev), int(game.bal.urban_metro_dev)]
	elif tier == 2:
		next_info = "\nFortschritt zur Metropole: ab Entwicklung %d." % int(game.bal.urban_metro_dev)
	chips.append(_chip("%s %s%s" % [tier_icon, Urb.tier_name(tier), (" · Umbau %d Mon." % p.urban_months) if p.urban_months > 0 else ""],
			(city_info if p.urban else
			("Land: +%d %% Mannschaften und %.1f Unruhe. Landgüter (Getreide, Vieh, Wolle, Fisch, Holz, Pelze) werden hier +%d %% besser hergestellt%s." % [
				int(float(game.bal.rural_local.manpower) * 100), float(game.bal.rural_local.unrest), int(float(game.bal.goods_fit_production) * 100),
				(" – passt zu %s" % gd.name) if fit else (" – %s ist ein Stadtgut und passt nicht" % gd.name)])) + next_info,
			"" if fit else "bad"))
	chips.append(_chip(step_txt, "Entwicklungsfortschritt zur nächsten Siedlungsstufe: Land → Stadt → Großstadt (Entwicklung %d) → Metropole (%d)." % [int(game.bal.urban_big_dev), int(game.bal.urban_metro_dev)]))
	chips.append(_chip("%s %s %.2f 💰" % [gd.emoji, gd.name, Eco.production_value(game, p)],
			"%s: %.1f Einheiten × Marktpreis %.2f = %.2f Gold im Monat. Die Menge wächst mit Entwicklung, Werkstatt, Manufaktur und Hafen; der Preis ändert sich jährlich mit Angebot und Nachfrage. Marktführer bei %s erhält: %s." % [
			gd.name, Eco.units(game, p), price, Eco.production_value(game, p), gd.name, gd.bonus_text]))
	chips.append(_chip("💰 Steuer %.2f" % Eco.tax(game, p), "Steuern im Monat. Sie steigen mit Entwicklung und Marktplatz, Gesetze und Techs geben weitere Prozente."))
	chips.append(_chip("🏬 Handel %.0f" % Eco.province_trade_power(game, p),
			"Handelsmacht im Markt %s. Dein Anteil an allen Handelsmächten dort ergibt deinen Anteil am Marktwert. Marktplatz und Hafen steigern sie, Händler im Markt noch mehr." % game.provinces[p.market].name))
	var foreign_faith: bool = p.religion != game.nations[p.owner].religion
	chips.append(_chip("⛪ " + Faith.faith_name(p.religion) + (" · %d Mon." % p.convert_months if p.convert_months > 0 else ""),
			"Glaube der Bevölkerung%s. Provinzen mit anderem Glauben als ihr Herrscher haben +%.0f Unruhe und nehmen den Glauben des Herrschers langsam von selbst an (etwa %d %% pro Jahr), ein Missionar schafft es in %d Monaten.%s" % [
			(" (fremd für %s)" % game.nations[p.owner].name) if foreign_faith else "", float(game.bal.religion_unrest), int(float(game.bal.religion_drift) * 100), int(game.bal.convert_months),
			("\nMissionar: noch %d Monate." % p.convert_months) if p.convert_months > 0 else ""], "bad" if foreign_faith else ""))
	if Eco.fort_level(game, p) > 0:
		chips.append(_chip("🏰 Festung %d" % Eco.fort_level(game, p), "Belagerungen dauern deutlich länger."))
	var ter: Dictionary = Warfare.terrain(game, pid)
	chips.append(_chip(Warfare.terrain_name(game, pid),
			"Gelände: Marschzeit hierher ×%.2f, wer die Provinz hält, kämpft hier mit +%d %% Kampfkraft." % [float(ter.move), int(round(float(ter.defense) * 100))]))
	if Naval.is_blockaded(game, pid):
		chips.append(_chip("⚓ Blockiert", "Eine feindliche Flotte beherrscht das Meer vor dieser Küste: weniger Einkommen für den Besitzer, Belagerungen hier gehen schneller.", "bad"))
	elif p.coastal:
		var seas_p := []
		for sid in game.province_seas.get(pid, []):
			seas_p.append(Naval.sea_name(game, sid))
		chips.append(_chip("⚓ Küste", "Küstenprovinz am Meer: %s. Hier kann ein Hafen gebaut werden, Küstenentwicklung und Häfen erhöhen das Flottenlimit." % ", ".join(seas_p)))
	if own:
		var u: Dictionary = game.unrest_parts(pid)
		var why := []
		if u.uncored > 0:
			why.append("nicht integriert +%.0f" % u.uncored)
		if u.war > 0.05:
			why.append("Kriegsmüdigkeit +%.1f" % u.war)
		if u.garrison < 0:
			why.append("Garnison %.0f" % u.garrison)
		if u.suppressed < 0:
			why.append("unterdrückt %.0f (%d Mon.)" % [u.suppressed, p.suppress_months])
		if u.buildings < 0:
			why.append("Gebäude %.1f" % u.buildings)
		if absf(u.policy) >= 0.05:
			why.append("Regierung & Technik %+.1f" % u.policy)
		if absf(u.estates) >= 0.05:
			why.append("Stände %+.1f" % u.estates)
		if absf(u.stability) >= 0.05:
			why.append("Stabilität %+.1f" % u.stability)
		if u.religion > 0:
			why.append("fremder Glaube +%.0f" % u.religion)
		var thr := float(game.bal.revolt_threshold)
		chips.append(_chip("✊ Unruhe %.1f / %d" % [u.total, int(thr)],
				"%sAb %d Unruhe drohen Aufstände. Senken: Truppen in der Provinz, Unterdrücken, Gerichtshof, Festung, Gesetze, zufriedene Stände." % [
				("Ursachen: " + ", ".join(why) + ".\n") if not why.is_empty() else "", int(thr)],
				"bad" if u.total >= thr else ("" if u.total > 0.0 else "good")))
	if chips.size() % 2 == 1:
		chips.append(Control.new())
	side_box.add_child(_grid(chips))
	# conditions that need attention stay full-width lines
	var notes: Array = []
	if p.core_months > 0:
		notes.append(["🔨 Wird integriert: noch %d Monate (%d %% Einkommen)" % [p.core_months, int(Eco.uncored_mult(game, p) * 100)],
				"Frisch erobertes Land bringt weniger Einkommen und mehr Unruhe, bis es integriert ist. Ein Gerichtshof hilft.", Color(0.95, 0.8, 0.4)])
	if p.controller != p.owner:
		notes.append(["🔥 Besetzt von " + game.nations[p.controller].name, "Besetzte Provinzen bringen ihrem Besitzer nichts ein.", Color(1.0, 0.6, 0.5)])
	if p.siege > 0:
		notes.append(["🔥 Belagerung: %d%%" % int(p.siege), "Bei 100 % fällt die Provinz an den Belagerer (bis zum Frieden).", Color(1.0, 0.6, 0.5)])
	if n.claims.has(pid):
		notes.append(["🎯 Du hast einen Anspruch", "Ein Anspruch ist ein Kriegsgrund und macht die Provinz im Frieden billiger.", Color(0.95, 0.8, 0.4)])
	if own and p.prev_owner != "" and p.core_months > 0 and game.nations[p.prev_owner].alive:
		notes.append(["⚠️ Bei einem Aufstand fällt die Provinz an %s zurück." % game.nations[p.prev_owner].name, "", Color(1.0, 0.6, 0.5)])
	if own and not p.constructing.is_empty():
		var cd: Dictionary = game.buildings_def[p.constructing.id]
		notes.append(["🏗️ Im Bau: %s %s, noch %d Monate" % [cd.emoji, cd.name, p.constructing.months], "", Color(0.95, 0.8, 0.4)])
	for r in notes:
		var l := _lbl(r[0], 15, r[2])
		if r[1] != "":
			l.tooltip_text = r[1]
			l.mouse_filter = Control.MOUSE_FILTER_STOP
		side_box.add_child(l)
	_province_landmarks(p)
	if own:
		var acts: Array = []
		var devs: Array = []  # the three develop buttons share one row
		var dc: int = int(game.develop_cost(pid))
		for k in [["adm", "📜", "Verwaltung"], ["dip", "🕊️", "Diplomatie"], ["mil", "⚔️", "Militär"]]:
			devs.append(_btn("🏘️ %d %s" % [dc, k[1]], func(): _act(game.develop(me, pid, k[0]), "🏘️ Entwicklung erhöht"),
					"Entwickeln mit %s: kostet %d. +1 Entwicklung: mehr Steuer, Güter, Handelsmacht und Mannschaften. Alle %d Stufen ein Bauplatz mehr."
					% [k[2], dc, int(game.bal.dev_per_building_slot)]))
		if game.unrest(pid) > 0.0 and p.suppress_months == 0:
			acts.append(_btn("✊ Beruhigen %d ⚔️" % int(game.suppress_cost(pid)), func(): _act(game.suppress_unrest(me, pid), "✊ Ruhe wiederhergestellt"),
					"Unruhe unterdrücken: Militär-Macht einsetzen, die Unruhe sinkt für 2 Jahre."))
		if p.core_months > 0:
			acts.append(_btn("🤝 Integrieren %d 🕊️" % int(game.bal.integrate_cost), func(): _act(game.integrate(me, pid), "🤝 Die Provinz rückt näher"),
					"Diplo-Macht einsetzen: −%d Monate bis zum Kernland (volles Einkommen, weniger Unruhe)." % int(game.bal.integrate_months)))
		if foreign_faith and p.convert_months == 0:
			var cv: String = Faith.convert_block_reason(game, me, pid)
			acts.append(_btn("⛪ Missionar %d 💰" % int(Faith.convert_cost(game, p)), func(): _act(Faith.send_missionary(game, me, pid), "⛪ Der Missionar ist unterwegs"),
					"In %d Monaten nimmt die Provinz deinen Glauben (%s) an: −%.0f Unruhe. Höchstens %d Missionare gleichzeitig.%s" % [
					int(game.bal.convert_months), Faith.faith_name(game.nations[me].religion), float(game.bal.religion_unrest), int(game.bal.max_missionaries), ("\n❌ " + cv) if cv != "" else ""], cv != ""))
		if p.urban_months == 0 and not p.urban:
			var to_city: bool = true
			var ub: String = Urb.block_reason(game, me, pid, to_city)
			var uc: int = int(Urb.change_cost(game, p, to_city))
			acts.append(_btn(("🏙️ Stadt gründen %d 💰" % uc) if to_city else ("🌾 Zum Land %d 💰" % uc),
					func(): _act(Urb.change(game, me, pid, to_city), "🏙️ Die Stadt wächst" if to_city else "🌾 Die Stadt wird aufgelöst"),
					(("Baut die Provinz in %d Monaten zur Stadt aus (je mehr Entwicklung, desto schneller): mehr Steuern, Handel und ein Bauplatz, weniger Mannschaften, etwas Unruhe. Lohnt sich bei Stadtgütern und am Markt. Ab Entwicklung %d wird Land von selbst zur Stadt, 🤖 Autobau gründet Städte automatisch." % [Urb.change_months(game, true, p), int(game.bal.urban_auto_dev)]) if to_city
					else ("Macht die Stadt in %d Monaten wieder zu Land: mehr Mannschaften und Ruhe, weniger Steuern und Handel." % int(game.bal.rural_months)))
					+ (("\n❌ " + ub) if ub != "" else ""), ub != ""))
		if pid != n.capital and game.provinces_of(me).size() >= 2:
			var rr: String = Subjects.release_block_reason(game, me, pid)
			var plan: Dictionary = Subjects.release_plan(game, me, pid)
			var lands: Array = plan.get("lands", [pid])
			acts.append(_btn("⛓️ Als Vasall freilassen", func(): _act(Subjects.release_province(game, me, pid), "⛓️ %s ist jetzt dein Vasall" % str(plan.name)); map.refresh(),
					("%s kehrt als dein Vasall zurück (das alte Reich von 1444) und bekommt %s." % [str(plan.name), ", ".join(lands.map(func(q): return game.provinces[q].name))] if plan.get("historical", false)
					else "Gründet aus %s das neue Fürstentum %s mit eigener Farbe und Flagge." % [p.name, str(plan.name)])
					+ " Du verlierst das Land, bekommst +%d Prestige und einen treuen Vasallen. %s%s" % [
					int(float(game.bal.sub_release_prestige) * (2.0 if plan.get("historical", false) else 1.0)), _subject_help(""), ("\n❌ " + rr) if rr != "" else ""], rr != ""))
		if Subjects.allows(game, me, "appanage") and pid != n.capital and p.core_months == 0 and game.provinces_of(me).size() >= int(game.bal.sub_appanage_min_provinces):
			var apr: String = Subjects.appanage_block_reason(game, me, pid)
			acts.append(_btn("🏰 Apanage %d⭐" % int(game.bal.sub_appanage_prestige), func(): _act(Subjects.create_appanage(game, me, pid), "🏰 Eine Nebenlinie deines Hauses herrscht nun in %s" % p.name); map.refresh(),
					"Gibt %s und bis zu %d Nachbarprovinzen (%s) an eine Nebenlinie deines Hauses. +%d Stabilität. %s%s" % [
					p.name, int(game.bal.sub_appanage_provinces) - 1, ", ".join(Subjects.appanage_lands(game, me, pid).map(func(q): return game.provinces[q].name)), int(game.bal.sub_appanage_stability), _subject_help("appanage"), ("\n❌ " + apr) if apr != "" else ""], apr != ""))
		side_box.add_child(_grid(devs, 3))
		# pairs side by side, an odd last button gets the full width (no clipped price)
		var last_act = acts.pop_back() if acts.size() % 2 == 1 else null
		if not acts.is_empty():
			side_box.add_child(_grid(acts))
		if last_act != null:
			side_box.add_child(last_act)
	else:
		if not p.buildings.is_empty():
			var bl := []
			for b in p.buildings:
				bl.append("%s %d" % [game.buildings_def[b].emoji, p.buildings[b]])
			side_box.add_child(_lbl("Gebäude: " + "  ".join(bl), 15, Color(0.75, 0.8, 0.85)))
		var borders := false
		for a in p.adj:
			if game.provinces[a].owner == me:
				borders = true
		var acts: Array = []
		if borders and not n.claims.has(pid):
			acts.append(_btn("🎯 Anspruch %d 🕊️" % int(game.bal.claim_cost), func(): _act(game.fabricate_claim(me, pid), "🎯 Anspruch erhoben"),
					"Anspruch fabrizieren: ein Kriegsgrund gegen %s, die Provinz wird im Frieden billiger." % game.nations[p.owner].name))
		if not game.at_war(me, p.owner):
			acts.append(_btn("🔥 Krieg…", _confirm_war.bind(p.owner), "Krieg gegen %s erklären" % game.nations[p.owner].name))
		if not acts.is_empty():
			side_box.add_child(_grid(acts))
	_province_armies(pid)


## Military tab of an own province: recruiting, mercenaries and the armies here.
func _province_army(p) -> void:
	var me: String = game.player
	var pid: int = p.id
	var n = game.nations[me]
	side_box.add_child(CouncilScreen.strip(self, game, n, ["army", "war"]))
	var Un = game.Units
	var tm: Dictionary = Un.template_mix(game, me, n.recruit_tmpl)
	var c := int(game.regiment_cost(me) * Un.cost_mult(game, me, tm))
	side_box.add_child(_lbl("👥 Mannschaften %.0f · 🛡️ %d / %d Regimenter" % [n.manpower, game.regs_counted(me), game.force_cap(me)], 16, Color(0.75, 0.8, 0.85)))
	side_box.add_child(_row([
		_btn("📜 %s · %s" % [Un.template_name(game, me, n.recruit_tmpl), Un.mix_text(game, Un.template_mix(game, me, n.recruit_tmpl) if n.recruit_tmpl >= 0 else Un.standard_mix(game, me))],
			func(): n.recruit_tmpl = (n.recruit_tmpl + 2) % (n.templates.size() + 1) - 1; _refresh(),
			"Vorlage für neue Regimenter (tippen wechselt). Standard folgt deiner Militärtechnik. Teurere Mischungen kosten mehr Gold und Unterhalt."),
		_btn("⚙️ Vorlagen", _show_templates, "Eigene Armeevorlagen anlegen und bearbeiten.")]))
	var many: int = clampi(game.force_room(me), 2, 5)  # "+5" shrinks to what still fits under the limit
	side_box.add_child(_row([
		_btn("⚔️ +1 Reg. (%d💰)" % c, func(): _act(game.recruit(me, pid, 1), "⚔️ Rekrutiert")),
		_btn("⚔️ +%d (%d💰)" % [many, c * many], func(): _act(game.recruit(me, pid, many), "⚔️ Rekrutiert"))]))
	var wait: int = game.merc_ready_in(me)
	side_box.add_child(_btn("💰 Söldner: %d Reg. (%d💰)%s" % [int(game.bal.merc_regs), int(game.merc_cost(me)), (" · in %d Mon." % wait) if wait > 0 else ""],
			func(): _act(game.hire_mercs(me, pid), "💰 Söldner angeworben"),
			"Sofort %d Regimenter ohne Mannschaften, kostet aber das %d-fache Gold. Einmal alle %d Monate." % [int(game.bal.merc_regs), int(game.bal.merc_cost_mult), int(game.bal.merc_cooldown)], wait > 0))
	_province_armies(pid)


func _command_tip(a) -> String:
	return "So viele Regimenter führt die Armee ohne Abzug: ohne General %d, ein General auf Stufe 1/2/3 %d/%d/%d (Boni durch Technologie und Kriegsakademie: %+d %%). Jedes Regiment darüber kämpft nur mit %d %% Kraft. Mehr Kommando: General befördern (Militär-Macht) oder die Armee teilen." % [
			int(game.bal.general_command[0]), int(game.bal.general_command[1]), int(game.bal.general_command[2]), int(game.bal.general_command[3]),
			int(round(game.mod(game.nations[a.owner], "command") * 100)), int(float(game.bal.general_overflow) * 100)]


func _province_armies(pid: int) -> void:
	var me: String = game.player
	if not game.armies_of(me).is_empty():
		side_box.add_child(_btn("🏁 Alle meine Armeen hierher", _all_armies_to.bind(pid), "Schickt jede eigene Armee in diese Provinz (danach manuell)."))
	var here: Array = game.armies_in(pid)
	if not map.sees(pid):
		here = here.filter(func(a): return a.owner == me)
		side_box.add_child(_lbl("🌫 Nebel des Krieges: fremde Truppen hier sind nicht zu sehen.", 14, Color(0.7, 0.72, 0.78)))
	if not here.is_empty():
		side_box.add_child(_lbl("Armeen hier:", 18, Color(0.7, 0.8, 0.9)))
		for a in here:
			side_box.add_child(_nation_btn(a.owner, "  %.1f Reg." % a.regs, _on_army_tapped.bind(a.id)))


## Building list of an own province: a two-column grid, one card per building with level, cost and gain.
func _province_buildings(p) -> void:
	var me: String = game.player
	var Eco = game.Economy
	side_box.add_child(CouncilScreen.strip(self, game, game.nations[me], ["construction", "coin"]))
	var head := "🏗️ Gebäude: %d / %d Plätze" % [p.buildings.size(), Eco.slots(game, p)]
	if not p.constructing.is_empty():
		var cd: Dictionary = game.buildings_def[p.constructing.id]
		head += " · im Bau: %s %d Mon." % [cd.emoji, p.constructing.months]
	var hl := _lbl(head, 16, Color(0.95, 0.8, 0.4) if not p.constructing.is_empty() else Color(0.92, 0.92, 0.95))
	hl.tooltip_text = "Jede fertige Stufe: +1 Entwicklung (außer Straßen). „≈ +X“ = mehr Steuer und Produktion hier im Monat, ohne Handel."
	hl.mouse_filter = Control.MOUSE_FILTER_STOP
	_province_landmarks(p)
	side_box.add_child(hl)
	var cards: Array = []
	var reasons := {}
	var locked: Array = []  # "Marktplatz 2: Kaufmannsgilden" for cards waiting on a technology
	for bid in game.buildings_def:
		var d: Dictionary = game.buildings_def[bid]
		var lvl: int = Eco.level(p, bid)
		var maxl: int = Eco.max_level(game, bid)
		var reason: String = Eco.build_block_reason(game, me, p.id, bid)
		# hide what cannot matter right now: unbuilt buildings without a free slot
		if lvl == 0 and (reason.begins_with("Keine freien") or (d.get("coastal", false) and not p.coastal)):
			continue
		var line2: String
		if lvl >= maxl:
			line2 = "max."
		else:
			line2 = "%d 💰" % int(Eco.building_cost(game, me, p.id, bid))
			if reason.begins_with("Braucht Technologie"):
				line2 = "🔒 " + line2
				locked.append("%s %s %d: %s" % [d.emoji, d.name, lvl + 1, game.tree.by_id[Eco.level_tech(game, bid, lvl + 1)].name])
			var gain: float = Eco.building_gain(game, p, bid)
			if gain >= 0.05:
				line2 += "  ≈ +%.1f" % gain
		var b := _btn("%s %s %d/%d\n%s" % [d.emoji, d.name, lvl, maxl, line2], func(): _act(game.construct(me, p.id, bid), "🏗️ Bau begonnen: " + d.name),
				d.text + (("\n❌ " + reason) if reason != "" else ""), reason != "")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 15)
		cards.append(b)
		if reason != "" and lvl < maxl and not reason.begins_with("Braucht Technologie"):
			reasons[reason] = reasons.get(reason, 0) + 1
	if cards.size() % 2 == 1:
		cards.append(Control.new())
	side_box.add_child(_grid(cards))
	# one shared hint instead of a line under every card
	var top := ""
	for r in reasons:
		if top == "" or reasons[r] > reasons[top]:
			top = r
	if top != "" and not top.begins_with("Hier wird") and not top.begins_with("Höchste"):
		side_box.add_child(_lbl("❌ " + top, 14, Color(0.75, 0.6, 0.5)))
	# which technology unlocks the 🔒 cards: readable on phones too, where there is no hover tooltip
	if not locked.is_empty():
		side_box.add_child(_lbl("🔒 Braucht Technologie:\n" + "\n".join(locked), 14, Color(0.65, 0.68, 0.75)))


func _panel_economy() -> void:
	var me: String = game.player
	var n = game.nations[me]
	var Eco = game.Economy
	side_title.text = "💰 Wirtschaft"
	var tabs := []
	for e in [["overview", "💰 Kasse"], ["trade", "🏬 Handel"], ["goods", "🏭 Güter"]]:
		var key: String = e[0]
		var b := _btn(e[1], func(): econ_tab = key; _refresh())
		if econ_tab == key:
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
			b.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.4))
		tabs.append(b)
	side_box.add_child(_row(tabs))
	match econ_tab:
		"trade":
			_economy_trade()
		"goods":
			_economy_goods()
		_:
			_economy_overview()


func _economy_overview() -> void:
	var me: String = game.player
	var n = game.nations[me]
	var Eco = game.Economy
	side_box.add_child(CouncilScreen.strip(self, game, n, ["construction", "coin"]))
	var trib: float = game.tribute_income(me)
	var intr: float = Eco.interest(game, n)
	var budget: float = game.govt.budget_cost(game, n)
	var realm: float = Eco.realm_cost(game, n)
	var army_cost: float = n.expenses - Eco.upkeep(game, me) - intr - budget - realm
	# income and expenses side by side instead of one long list
	var bal: float = n.income - n.expenses
	side_box.add_child(_lbl("Bilanz %+.2f 💰/Monat · Kasse %d 💰" % [bal, int(n.gold)], 19, Color(0.6, 0.9, 0.6) if bal >= 0.0 else Color(0.95, 0.6, 0.55)))
	var inc := ["💰 Steuern %.2f" % n.tax_income, "🏭 Güter %.2f" % n.prod_income, "🏬 Handel %.2f" % n.trade_income]
	if trib != 0.0:
		inc.append("⛓️ Tribut %+.2f" % trib)
	var outs := ["🛡️ Armee %.2f" % army_cost, "🏰 Gebäude %.2f" % Eco.upkeep(game, me)]
	if intr > 0.0:
		outs.append("🏦 Zinsen %.2f" % intr)
	if absf(budget) >= 0.01:
		outs.append("⚖️ Haushalt %+.2f" % budget)
	if realm > 0.0:
		outs.append("🏛️ Verwaltung %.2f" % realm)
	var cols := []
	for e in [["Einnahmen %.2f" % n.income, inc, "good", "Alle Einnahmen pro Monat."],
			["Ausgaben %.2f" % n.expenses, outs, "bad", "Alle Ausgaben pro Monat.%s" % (
				("\nVerwaltung des Reichs: %d %% der Einnahmen, steigt mit der Größe des Reichs." % int(round(Eco.realm_cost_share(game, n) * 100))) if realm > 0.0 else "")]]:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UiTheme.card(e[2], 6))
		pc.tooltip_text = e[3]
		pc.mouse_filter = Control.MOUSE_FILTER_STOP
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.add_child(_lbl(e[0], 16, Color(1.0, 0.9, 0.6)))
		for t in e[1]:
			var l := _lbl(t, 15)
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
			l.clip_text = true
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(l)
		for c in v.get_children():
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(v)
		cols.append(pc)
	side_box.add_child(_grid(cols))
	# budget and loans in one row
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 6)
	lrow.add_child(_btn("⚖️ Haushalt", func(): _open_panel("government"),
		"Staatshaushalt im Regierungs-Screen: Steuerdruck füllt die Budgetpunkte, acht Posten (Hof, Forschung, Heer, Flotte, Bau, Verwaltung, Kirche, Gesandte) teilen sie sich."))
	var lsize: float = Eco.loan_size(game, n)
	lrow.add_child(_btn("🏦 Kredit +%d" % int(lsize), func():
		_act(Eco.take_loan(game, me), "🏦 Kredit aufgenommen"),
		"Kredit: sofort %d Gold. Zinsen %.1f%% pro Jahr, jeder weitere Kredit wird teurer. Höchstens %d Kredite." % [int(lsize), Eco.loan_rate(game, n) * 100, int(game.bal.max_loans)],
		n.loans.size() >= int(game.bal.max_loans)))
	if not n.loans.is_empty():
		var last: float = n.loans[n.loans.size() - 1]
		lrow.add_child(_btn("↩ Tilgen %d" % int(last), func(): _act(Eco.repay_loan(game, me), "🏦 Kredit getilgt"),
				"Zahlt den teuersten Kredit zurück.", n.gold < last))
	for c in lrow.get_children():
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_box.add_child(lrow)
	if not n.loans.is_empty():
		side_box.add_child(_lbl("🏦 %d Kredite · Schulden %d💰 · Zinsen %.2f/Monat" % [n.loans.size(), int(Eco.debt(n)), intr], 15, Color(0.95, 0.75, 0.5)))
	var best: Array = Eco.best_building(game, n, game.is_at_war(me))
	if not best.is_empty():
		var bd: Dictionary = game.buildings_def[best[1]]
		var bp = game.provinces[best[0]]
		side_box.add_child(_btn("✨ Bauvorschlag: %s %s in %s (%d💰)" % [bd.emoji, bd.name, bp.name, int(Eco.building_cost(game, me, best[0], best[1]))],
				func(): _act(game.construct(me, best[0], best[1]), "🏗️ Bau begonnen: " + bd.name), "Das Gebäude mit dem besten Ertrag pro Gold."))
	# autobuild and its reserve in one row
	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 6)
	var ab := _btn("🤖 Autobau: " + ("AN" if n.autobuild else "AUS"), func():
		game.Council.set_autobuild(game, n, not n.autobuild)
		_refresh(), "Baut automatisch das lohnendste Gebäude, solange die Kasse danach nicht unter die Mindestkasse fällt.")
	ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arow.add_child(ab)
	if n.autobuild:
		for step in [-50, 50]:
			var st: int = step
			arow.add_child(_btn("−" if st < 0 else "+", func():
				game.Council.set_reserve(n, n.autobuild_reserve + st)
				_refresh(), "Mindestkasse um %d ändern: Autobau gibt nur Gold darüber aus." % absi(st)))
		var rl := _lbl("Rest ≥ %d💰" % int(n.autobuild_reserve), 15)
		rl.autowrap_mode = TextServer.AUTOWRAP_OFF
		rl.custom_minimum_size.x = 0
		rl.tooltip_text = "Mindestkasse: Autobau gibt nur Gold darüber aus."
		rl.mouse_filter = Control.MOUSE_FILTER_STOP
		arow.add_child(rl)
		arow.move_child(rl, 1)
	side_box.add_child(arow)
	var building := 0
	for pid in game.provinces_of(me):
		if not game.provinces[pid].constructing.is_empty():
			building += 1
	if building > 0:
		side_box.add_child(_lbl("🏗️ %d Bauprojekte laufen." % building, 16, Color(0.95, 0.8, 0.4)))


func _economy_trade() -> void:
	var me: String = game.player
	var n = game.nations[me]
	var Eco = game.Economy
	side_box.add_child(CouncilScreen.strip(self, game, n, ["trade"]))
	side_box.add_child(_lbl("🏬 Handel · Händler %d / %d" % [n.merchants.size(), Eco.merchant_count(game, n)], 22))
	side_box.add_child(_btn("🤖 Händler automatisch: " + ("AN" if n.merchant_auto else "AUS"), func():
		n.merchant_auto = not n.merchant_auto
		if n.merchant_auto:
			Eco.auto_merchants(game, n)
			Eco.update_markets(game)
		_refresh(), "Automatisch schickt die Händler jedes Jahr in die lohnendsten Märkte."))
	var rows: Array = []
	for m in game.markets:
		rows.append([m, Eco.trade_share(game, me, m), game.market_cache[m].value])
	rows.sort_custom(func(a, b): return a[1] * a[2] > b[1] * b[2] or (a[1] * a[2] == b[1] * b[2] and a[2] > b[2]))
	# markets with your merchants and the best few first, the rest folded away
	var top: Array = []
	var rest: Array = []
	for r in rows:
		if n.merchants.has(r[0]) or top.size() < 6:
			top.append(r)
		else:
			rest.append(r)
	var shown: Array = top.duplicate()
	if not rest.is_empty():
		var more_open: bool = section_open.get("trade_more", false)
		if more_open:
			shown.append_array(rest)
	for r in shown:
		var m: int = r[0]
		var has: bool = n.merchants.has(m)
		var lord: String = game.Trade.dominant(game, m)
		var crown := " 👑" if lord == me else ""
		var txt := "%s %s%s  %.1f💰 · Anteil %d%%" % ["🛒" if has else "🏬", game.provinces[m].name, crown, r[2], int(r[1] * 100)]
		var gain: float = Eco.merchant_gain(game, me, m)
		var tip := "Marktwert %.2f/Monat. Ein Händler hier brächte etwa +%.2f/Monat." % [r[2], gain]
		if lord != "":
			tip += "\n👑 Marktherr: %s (mind. %d %% der Handelsmacht): +%d %% Einnahmen aus diesem Markt und etwas Prestige." % [
					nname(lord), int(float(game.bal.dom_share) * 100), int(float(game.bal.dom_bonus) * 100)]
		if game.Trade.is_overseas_market(game, m):
			tip += "\n⛵ Übersee-Markt: Kolonialwaren zählen hier doppelt."
		if game.levant.has(m) and game.Trade.market_mult(game, m) < 1.0:
			tip += "\n📉 Der Seeweg nach Indien umgeht die Levante: −%d %% Marktwert." % int((1.0 - game.Trade.market_mult(game, m)) * 100)
		var far: String = game.Trade.market_block_reason(game, me, m)
		var b: Button
		if has:
			b = _btn(txt + "  ↩", func(): Eco.recall_merchant(game, me, m); _refresh(), tip + " Antippen: Händler zurückrufen.")
		elif far != "":
			b = _btn(txt + "  🔒", func(): _act(far), tip + "\n❌ " + far)
		else:
			b = _btn(txt + "  +%.2f" % gain, func(): _act(Eco.send_merchant(game, me, m), "🛒 Händler entsandt"), tip + " Antippen: Händler schicken.")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# compact rows: more markets fit without scrolling
		b.custom_minimum_size.y = 48 if _big() else 38
		b.add_theme_font_size_override("font_size", 16)
		side_box.add_child(b)
	if not rest.is_empty():
		_section("trade_more", "Weitere Märkte (%d)" % rest.size(), false)
	_economy_far_trade()


## Spice route around Africa: Cape voyage, Indiamen, factories (scripts/core/trade.gd).
func _economy_far_trade() -> void:
	var me: String = game.player
	var n = game.nations[me]
	var T = game.Trade
	var b: Dictionary = game.bal
	if not _section("far_trade", "🧭 Fernhandel: Seeweg nach Indien", true,
			"Gewürze, Seide und Porzellan: der reichste Handel der Zeit. Wer das Kap der Guten Hoffnung umsegelt, öffnet den Seeweg. Danach teilen sich alle Reiche, die ihn kennen, den Wert nach Ostindienfahrern und Faktoreien."):
		return
	var dom: Array = T.dominated_by(game, me)
	if not dom.is_empty():
		var names := []
		for m in dom:
			names.append(game.provinces[m].name)
		side_box.add_child(_lbl("👑 Marktherr in: %s" % ", ".join(names), 15, UiTheme.GOOD))
	if not T.is_open(game) or not T.knows(game, me):
		var why: String = T.voyage_block_reason(game, me)
		var status := "Der Seeweg ist noch unbekannt." if not T.is_open(game) else "%s hat den Seeweg %s gefunden. Wert jetzt %.1f 💰 im Monat." % [nname(game.east.cape), game.date_string(int(game.east.cape_month)), T.route_value(game)]
		if game.east.voyage.has(me):
			status = "⛵ Eure Flotte ist unterwegs: noch %d Monate." % int(game.east.voyage[me])
		side_box.add_child(_lbl(status, 15, Color(0.8, 0.85, 0.9)))
		if not game.east.voyage.has(me):
			side_box.add_child(_btn("🧭 Kap-Expedition  %d💰 %d🕊️" % [int(T.voyage_cost(game, me)), int(b.cape_dip)], func(): _act(T.start_voyage(game, me), "⛵ Die Flotte sticht in See"),
					"Eine Flotte segelt um Afrika (%d Monate). Die erste Fahrt gelingt mit %d %% Wahrscheinlichkeit und bringt %d Prestige. Wer zuerst ankommt, hütet die Seekarten %d Jahre lang; danach geht es für andere schneller und billiger.%s" % [
						int(b.cape_months), int(float(b.cape_success) * 100), int(b.cape_prestige), int(b.cape_monopoly_years), ("\n❌ " + why) if why != "" else ""], why != ""))
		return
	var raw: float = T.east_income(game, me)
	var mult: float = maxf(0.0, 1.0 + game.mod(n, "trade") + game.Economy.income_bonus(game, n))
	side_box.add_child(_grid([
		_chip("💰 %.1f / Monat" % (raw * mult), "Dein Anteil am Gewürzhandel (inkl. Handelsboni). Gesamtwert des Seewegs: %.1f 💰 im Monat, er wächst jedes Jahr." % T.route_value(game), "gold"),
		_chip("📈 Anteil %d %%" % int(T.share(game, me) * 100), "Deine Macht auf dem Seeweg: %.0f von %.0f. Jeder Ostindienfahrer zählt %d, jede Faktorei mehr." % [T.power(game, me), T.total_power(game), int(b.east_ship_power)]),
		_chip("⛵ %d / %d Schiffe" % [T.ships(game, me), T.ship_cap(game, me)], "Ostindienfahrer: je %.2f 💰 Unterhalt im Monat. Stürme und Piraten kosten jedes Jahr ab und zu ein Schiff, Feinde auf der Route noch mehr." % float(b.east_ship_upkeep)),
		_chip("🏪 %d / %d Faktoreien" % [T.factories_of(game, me).size(), T.max_factories(game, me)], "Faktoreien sind Handelsposten in Afrika und Asien. Jede gibt Macht auf dem Seeweg und erlaubt mehr Schiffe."),
	]))
	var sw: String = T.ship_block_reason(game, me)
	side_box.add_child(_row([
		_btn("⛵ Schiff %d💰" % int(b.east_ship_cost), func(): _act(T.buy_ship(game, me), "⛵ Ein Ostindienfahrer läuft aus"), "Mehr Schiffe, mehr Anteil am Gewürzhandel." + (("\n❌ " + sw) if sw != "" else ""), sw != ""),
		_btn("↩ Schiff abziehen", func(): T.sell_ship(game, me); _refresh(), "Ein Schiff zurückholen: spart Unterhalt, kostet Anteil.", T.ships(game, me) == 0),
	]))
	side_box.add_child(_lbl("🏪 Faktorei gründen: %d 💰 · fremde nur im Krieg erobern" % int(T.factory_cost(game, me)), 14, Color(0.8, 0.85, 0.9)))
	var cells := []
	for f in T.FACTORIES:
		var holder: String = game.east.factories.get(f.id, "")
		var why: String = T.factory_block_reason(game, me, f.id)
		var label: String
		if holder == me:
			label = "%s %s ✅" % [f.emoji, f.name]
		elif holder != "":
			label = "%s %s · %s" % [f.emoji, f.name, holder]
		else:
			label = "%s %s" % [f.emoji, f.name]
		var tip: String = "%s Macht +%d auf dem Seeweg. Gründen kostet %d 💰." % [f.desc, int(f.power), int(T.factory_cost(game, me))]
		if holder != "" and holder != me:
			tip += " Gehört %s; im Krieg mit mehr Schiffen zu erobern." % nname(holder)
		if why != "" and holder != me:
			tip += "\n❌ " + why
		var fid: String = f.id
		cells.append(_btn(label, func(): _act(T.take_factory(game, me, fid), "🏪 Faktorei gesichert"), tip, why != "" or holder == me))
	side_box.add_child(_grid(cells))


func _economy_goods() -> void:
	var me: String = game.player
	var n = game.nations[me]
	var Eco = game.Economy
	side_box.add_child(_lbl("🏭 Güter und Preise · 👑 = Marktführer", 18))
	var out: Dictionary = Eco.goods_output(game, me)
	var world: Dictionary = Eco.supply(game)
	var cells: Array = []
	for k in game.goods_def:
		var gd: Dictionary = game.goods_def[k]
		var pr: float = game.prices[k]
		var trend := "📈" if pr > game.prev_prices.get(k, pr) + 0.0005 else ("📉" if pr < game.prev_prices.get(k, pr) - 0.0005 else "")
		var share: float = out.get(k, 0.0) / maxf(0.01, world[k])
		var leader: String = game.goods_leader.get(k, "")
		var txt := "%s %s %.2f%s" % [gd.emoji, gd.name, pr, trend]
		if game.shocks.has(k):
			txt += "⚠️"
		var why := "%s %s: Preis %.2f 💰, dein Anteil an der Weltproduktion %d %%.\nMarktführer: %s (meiste Produktion, mind. %d %% der Welt) erhält %s." % [
				gd.emoji, gd.name, pr, int(share * 100), game.nations[leader].name if leader != "" else "niemand", int(float(game.bal.goods_leader_share) * 100), gd.bonus_text]
		if game.shocks.has(k):
			var sh: Dictionary = game.shocks[k]
			why += "\n%s noch %d Jahre: Preis ×%.1f." % ["Knappheit" if float(sh.mult) > 1.0 else "Überangebot", int(sh.years), float(sh.mult)]
		cells.append(_chip(("👑 " if leader == me else "") + txt, why, "good" if leader == me else ""))
	if cells.size() % 2 == 1:
		cells.append(Control.new())
	side_box.add_child(_grid(cells))
	side_box.add_child(_lbl("Gedrückt halten oder darüberfahren zeigt Anteil und Marktführer-Bonus. Preise ändern sich jährlich mit Angebot und Nachfrage.", 14, Color(0.7, 0.75, 0.8)))


func _panel_mapmodes() -> void:
	side_title.text = "🗺️ Kartenmodus"
	var modes := []
	for i in map.MODE_NAMES.size():
		var b := _btn(map.MODE_NAMES[i], _set_map_mode.bind(i), MODE_LEGENDS[i])
		if map.map_mode == i:
			b.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
			b.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
		modes.append(b)
	if modes.size() % 2 == 1:
		modes.append(Control.new())
	side_box.add_child(_grid(modes))
	side_box.add_child(_lbl(MODE_LEGENDS[map.map_mode], 16, Color(0.8, 0.85, 0.7)))
	for k in MODE_KEYS.get(map.map_mode, []):
		side_box.add_child(_lbl("● " + k[1], 16, Color(k[0])))
	if map.map_mode == map.MODE_GOODS:
		for k in game.goods_def:
			var gd: Dictionary = game.goods_def[k]
			var l := _lbl("● %s %s" % [gd.emoji, gd.name], 16, Color(gd.color))
			side_box.add_child(l)


func _panel_army(id: int) -> void:
	var a = game.army_by_id(id)
	if a == null:
		_close_panel()
		return
	side_title.text = "🛡️ Armee von " + game.nations[a.owner].name
	if a.owner == game.player:
		side_box.add_child(CouncilScreen.strip(self, game, game.nations[a.owner], ["war", "army"]))
	var pm: float = game.power_max(a.owner)
	var chips := [
		_chip("🛡️ %.1f / %.1f Reg." % [a.regs, a.full], "Stärke: aktuelle / volle Regimenter."),
		_chip("📍 " + game.provinces[a.pid].name, "Standort der Armee."),
		_chip("🔥 Moral %d %%" % int(round(a.power * 100)),
				"Moral (max. %d %%, +%.1f %%/Monat) bestimmt, wie gut die Armee kämpft (bei 0 %% nur noch mit %d %% Kraft). Sie steigt jeden Monat, im eigenen und verbündeten Land schneller, mit Straßen noch schneller. Eine gewonnene Schlacht kostet %d %%, eine verlorene %d %%. Der Balken unter der Armee auf der Karte zeigt sie." % [
				int(round(pm * 100)), game.power_regen(a) * 100, int(float(game.bal.army_power_floor) * 100), int(float(game.bal.army_power_loss_win) * 100), int(float(game.bal.army_power_loss_lose) * 100)],
				"good" if a.power >= pm * 0.7 else ("" if a.power >= pm * 0.35 else "bad")),
		_chip(("⭐ General Stufe %d" % a.general) if a.general > 0 else "⭐ Kein General",
				("Stufe %d von 3: +%d %% Kampfkraft und mehr Kommando. Höhere Stufen kosten Militär-Macht." % [a.general, int(a.general * float(game.bal.general_bonus) * 100)]) if a.general > 0 else "Ohne General kämpft die Armee ohne Bonus und führt nur wenige Regimenter ohne Abzug.", "gold" if a.general > 0 else ""),
		_chip("👥 Kommando %d / %d" % [int(round(a.regs)), int(game.command_limit(a))], _command_tip(a),
				"bad" if a.regs > game.command_limit(a) + 0.01 else ""),
	]
	chips.append(_unit_chip(a))
	var fight = Warfare.battle_of(game, a)
	if fight != null:
		var mine_att: bool = fight.att.has(a)
		chips.append(_chip("⚔️ Schlacht · %s" % Warfare.phase(fight),
				"Runde %d bei %s (%s). Kampfmoral: wir %d %%, Feind %d %%. Wessen Kampfmoral zuerst bricht, verliert und wird verfolgt. Eine Runde pro Monat; eigene Armeen, die herankommen, greifen mit ein. Aus einer laufenden Schlacht kann man nicht abmarschieren." % [
				fight.round + 1, game.provinces[fight.pid].name, Warfare.terrain_name(game, fight.pid),
				int(maxf(0.0, fight.morale_att if mine_att else fight.morale_def) * 100), int(maxf(0.0, fight.morale_def if mine_att else fight.morale_att) * 100)], "bad"))
	if a.target >= 0:
		chips.append(_chip("🎯 %s · %d Mon." % [game.provinces[a.target].name, Warfare.eta(game, a)],
				"Marschziel und Dauer. Jeder Schritt kostet Zeit nach Entfernung und Gelände (Gebirge, Wald, Sumpf sind langsam), eine Überfahrt übers Meer %.0f Monat extra. Eigene Straßen machen schneller. Bis ein Schritt fertig ist, steht die Armee noch in der alten Provinz; wer sie dort erreicht, stellt sie. Ein neues Ziel in andere Richtung fängt den Schritt von vorn an." % float(game.bal.strait_months)))
		chips.append(_chip("Modus: " + _stance_name(a), "Wer die Armee führt."))
	else:
		chips.append(_chip("Modus: " + _stance_name(a), "Wer die Armee führt."))
		chips.append(Control.new())
	side_box.add_child(_grid(chips))
	if fight != null:
		_battle_report(fight)
	if a.owner != game.player:
		return
	if selected_army == a.id and sea_order:
		side_box.add_child(_lbl("⛵ Tippe auf eine Küstenprovinz: die Armee fährt mit der Flotte dorthin. %s" % _transport_info(a), 16, Color(0.6, 0.85, 1.0)))
	elif selected_army == a.id:
		side_box.add_child(_lbl("👉 Tippe auf eine Provinz, um die Armee dorthin zu schicken. Lange drücken zeigt nur Infos.", 16, Color(0.8, 0.85, 0.6)))
	side_box.add_child(_grid([
		_btn("⚔️ Angriff", func(): _set_stance(a, "attack"), "KI führt die Armee: sammelt sich mit anderen Auto-Armeen zum Hauptheer, greift nur mit klarer Übermacht an, belagert und weicht stärkeren Heeren aus."),
		_btn("🛡️ Abwehr", func(): _set_stance(a, "defend"), "KI führt die Armee nur im eigenen und verbündeten Land."),
		_btn("✋ Manuell", func(): _set_stance(a, ""), "Du gibst die Befehle.")], 3))
	var orders := []
	var ai = game.ai
	for o in [["🎯 Belagern", ai.nearest_siege(game, a), "Nächste feindliche Provinz belagern"],
			["⚔️ Angreifen", ai.nearest_enemy_army(game, a), "Nächste schlagbare feindliche Armee angreifen"],
			["🏳️ Befreien", ai.nearest_lost_province(game, a), "Nächste eigene besetzte Provinz befreien"]]:
		if o[1] >= 0:
			var target: int = o[1]
			orders.append(_btn(o[0], func(): _quick_order(a, target), "%s: %s" % [o[2], game.provinces[target].name]))
	if not orders.is_empty():
		side_box.add_child(_grid(orders, 3))
	var acts := []
	if selected_army != a.id:
		acts.append(_btn("🎯 Neues Ziel", func(): selected_army = a.id; map.selected_army = a.id; _refresh(); map.refresh(), "Danach auf eine Provinz tippen."))
	if Naval.is_port(game, a.owner, a.pid):
		acts.append(_btn("⛵ Seeweg" if not (sea_order and selected_army == a.id) else "⛵ Seeweg ✓", func(): selected_army = a.id; map.selected_army = a.id; sea_order = not sea_order; _refresh(); map.refresh(),
				"Mit der Flotte übers Meer: danach auf eine bekannte Küste tippen (eigenes Land, Verbündete, Kriegsgegner oder mit Durchmarschrecht). %s Ein Marschbefehl ohne Landweg nimmt automatisch das Schiff." % _transport_info(a)))
	if a.pid != game.nations[a.owner].capital:
		acts.append(_btn("🏰 Hauptstadt", func(): _quick_order(a, game.nations[a.owner].capital), "Zur Hauptstadt marschieren."))
	if a.general == 0:
		var lvl: int = game.general_start_level(a.owner)
		acts.append(_btn("⭐ General %d⚔️" % int(game.bal.general_cost), func(): _act(game.hire_general(a.owner, a.id), "⭐ Ein General übernimmt das Kommando"),
				"Militär-Macht einsetzen: ein General auf Stufe %d (Kriegsakademie und die Technologie Generalstab heben die Startstufe je um 1). Jede Stufe +%d %% Kampfkraft und mehr Kommando (%d Regimenter auf dieser Stufe). Generäle können in Schlachten fallen, nach Niederlagen eher." % [
				lvl, int(float(game.bal.general_bonus) * 100), int(float(game.bal.general_command[lvl]) * maxf(0.2, 1.0 + game.mod(game.nations[a.owner], "command")))]))
	elif game.promote_cost(a) > 0.0:
		acts.append(_btn("⭐ Stufe %d · %d⚔️" % [a.general + 1, int(game.promote_cost(a))], func(): _act(game.promote_general(a.owner, a.id), "⭐ Der General steigt auf Stufe %d" % (a.general + 1)),
				"Militär-Macht einsetzen: der General steigt auf Stufe %d von 3. +%d %% Kampfkraft und Kommando über %d Regimenter (bisher %d)." % [
				a.general + 1, int(float(game.bal.general_bonus) * 100), int(float(game.bal.general_command[a.general + 1]) * maxf(0.2, 1.0 + game.mod(game.nations[a.owner], "command"))), int(game.command_limit(a))]))
	_refit_buttons(a)
	if a.power < pm - 0.001:
		acts.append(_btn("🔥 Drill %d⚔️" % int(game.drill_cost(a)), func(): _act(game.drill_army(a.owner, a.id), "🔥 Die Truppen sind gedrillt"),
				"Militär-Macht einsetzen: die Moral der Armee sofort auf %d %% bringen. Nur auf eigenem oder verbündetem Gebiet." % int(round(pm * 100))))
	acts.append(_btn("✂️ Teilen", func(): var b = game.split_army(a); _act("" if b != null else "Zu klein zum Teilen."), "Die Armee in zwei Hälften teilen."))
	acts.append(_btn("🔗 Vereinen", func(): game.merge_armies(a.owner, a.pid); _act(""); map.refresh(), "Alle eigenen Armeen in dieser Provinz vereinen."))
	acts.append(_btn("🛑 Halt", func(): a.target = -1; a.path = []; _act(""), "Den Marsch abbrechen."))
	acts.append(_btn("➖ 1 Reg.", func(): game.disband(a, 1.0); _act(""); map.refresh(), "Ein Regiment entlassen (spart Unterhalt)."))
	if a.owner == game.player and game.armies_of(a.owner).size() > 1:
		acts.append(_btn("👉 Nächste Armee", _next_army, "Zur nächsten eigenen Armee springen, untätige zuerst (am PC: A)."))
	if acts.size() % 2 == 1:
		acts.append(Control.new())
	side_box.add_child(_grid(acts))


## Unit mix of an army as a chip; the tooltip explains the types and the nation's unique unit.
func _unit_chip(a) -> PanelContainer:
	var Un = game.Units
	var m: Dictionary = Un.mix_of(game, a)
	var lines := []
	for t in Un.TYPES:
		var d: Dictionary = Un.type_def(game, t)
		lines.append("%s: Feuer %.1f · Nahkampf %.1f · Verfolgung %.1f · Kosten ×%.1f" % [Un.type_name(game, t),
				Un.stat(game, a.owner, t, "fire"), Un.stat(game, a.owner, t, "shock"), Un.stat(game, a.owner, t, "pursuit"), float(d.get("cost", 1.0))])
	var u: Dictionary = Un.unique(game, a.owner)
	var head: String = Un.mix_text(game, m)
	if not u.is_empty():
		head += " ⭐"
		lines.append("⭐ %s (%s): %s" % [u.name, Un.type_def(game, u.type).get("name", u.type), u.text])
	lines.append("Die ersten %d Runden einer Schlacht sind Feuergefecht, danach Nahkampf. Kavallerie verliert in Wald, Hügeln, Gebirge und Sumpf an Wucht. Artillerie beschleunigt Belagerungen und braucht Militärtechnik %d." % [Un.FIRE_ROUNDS, int(game.units_def.get("art_tech", 3))])
	lines.append("Vorlage: " + Un.template_name(game, a.owner, a.tmpl) + ("" if not a.mix.is_empty() else " (folgt der Militärtechnik)"))
	return _chip(head, "\n".join(lines), "gold" if not u.is_empty() else "")


## Refit buttons: one per template the army does not already use (player armies only).
func _refit_buttons(a) -> void:
	var Un = game.Units
	var n = game.nations[a.owner]
	if n.templates.is_empty():
		return
	var bs := []
	for i in range(-1, n.templates.size()):
		if i == a.tmpl:
			continue
		var idx: int = i
		var why: String = Un.refit_block_reason(game, a, idx)
		bs.append(_btn("🔨 %s %d💰" % [Un.template_name(game, a.owner, idx), int(ceil(Un.refit_cost(game, a, idx)))],
				func(): _act(Un.refit(game, a, idx), "🔨 Die Armee ist umgerüstet"),
				"Umrüsten auf %s (%s). Kostet Gold und %d %% Moral, nur auf eigenem oder verbündetem Gebiet.%s" % [Un.template_name(game, a.owner, idx),
				Un.mix_text(game, Un.template_mix(game, a.owner, idx) if idx >= 0 else Un.standard_mix(game, a.owner)), int(float(game.bal.refit_power_loss) * 100), ("\n" + why) if why != "" else ""],
				why != ""))
	side_box.add_child(_grid(bs, 3))


## Army template editor: presets to add, per template cavalry and artillery shares in 10 % steps.
func _show_templates() -> void:
	_set_speed(0)
	_open_modal()
	var me: String = game.player
	var n = game.nations[me]
	var Un = game.Units
	modal_box.add_child(_lbl("📜 Armeevorlagen", 30))
	modal_box.add_child(_lbl("Lege fest, wie deine Armeen gemischt sind. Infanterie füllt den Rest. Standard folgt deiner Militärtechnik (jetzt %s). Neue Regimenter nutzen die im Militär-Reiter gewählte Vorlage, bestehende Armeen lassen sich umrüsten." % Un.mix_text(game, Un.standard_mix(game, me)), 15, Color(0.75, 0.78, 0.85)))
	var u: Dictionary = Un.unique(game, me)
	if not u.is_empty():
		modal_box.add_child(_lbl("⭐ Eigene Einheit: %s (%s) – %s" % [u.name, Un.type_name(game, u.type), u.text], 16, Color(1.0, 0.85, 0.45)))
	for i in n.templates.size():
		var idx: int = i
		var t: Dictionary = n.templates[i]
		modal_box.add_child(_lbl("%s · %s · Kosten ×%.2f" % [t.name, Un.mix_text(game, Un.template_mix(game, me, idx)), Un.cost_mult(game, me, Un.template_mix(game, me, idx))], 18, Color(0.95, 0.9, 0.7)))
		var row := []
		for ty in ["cav", "art"]:
			var tt: String = ty
			var em: String = Un.type_def(game, ty).get("emoji", ty)
			row.append(_btn(em + " ➖", func(): Un.adjust_template(game, me, idx, tt, -0.1); _show_templates()))
			row.append(_btn(em + " ➕", func(): Un.adjust_template(game, me, idx, tt, 0.1); _show_templates(),
					"" if ty != "art" or Un.art_ok(game, me) else "Artillerie braucht Militärtechnik %d." % int(game.units_def.get("art_tech", 3)), ty == "art" and not Un.art_ok(game, me)))
		row.append(_btn("✖", func(): Un.remove_template(game, me, idx); _show_templates(), "Vorlage löschen"))
		modal_box.add_child(_grid(row, 5))
	if n.templates.size() < Un.MAX_TEMPLATES:
		var adds := []
		for pr in Un.PRESETS:
			var nm: String = pr[0]
			var mx: Dictionary = pr[1]
			adds.append(_btn("➕ " + nm, func(): _act(Un.add_template(game, me, nm, mx)); _show_templates(), Un.mix_text(game, Un.clean(game, me, mx))))
		modal_box.add_child(_grid(adds, 2))
	modal_box.add_child(_btn("◀ Zurück", _close_modal))


## Running battle: both sides with flag, regiments and battle morale, then every round so far.
func _battle_report(b) -> void:
	side_box.add_child(_lbl("⚔️ Schlacht bei %s · Runde %d · %s" % [game.provinces[b.pid].name, b.round + 1, Warfare.phase(b)], 18, Color(1.0, 0.75, 0.5)))
	for i in 2:
		var arms: Array = b.att if i == 0 else b.def
		if arms.is_empty():
			continue
		var tag: String = arms[0].owner
		var mor: float = clampf(b.morale_att if i == 0 else b.morale_def, 0.0, 1.0)
		var lost: float = b.lost_att if i == 0 else b.lost_def
		var hold: String = " · 🏰 hält das Gelände" if Warfare.holds(game, arms, b.pid) else ""
		side_box.add_child(_lbl("%s %s: %.1f Reg. · Kampfmoral %d %% · verloren %.1f%s" % [PixelEmoji.nation(tag, game.nations[tag].emoji),
				game.nations[tag].name + (" + %d" % (arms.size() - 1) if arms.size() > 1 else ""), Warfare.side_regs(arms), int(mor * 100), lost, hold],
				15, game.nations[tag].color.lightened(0.35)))
	var lines: Array = []
	for e in b.log:
		lines.append("R%d %s: -%.1f / -%.1f · Moral %d %% / %d %%" % [int(e[0]) + 1, Warfare.phase_of(game, int(e[0])),
				float(e[1]), float(e[2]), int(float(e[3]) * 100), int(float(e[4]) * 100)])
	if lines.is_empty():
		lines.append("Die Heere stellen sich auf – die erste Runde folgt im nächsten Monat.")
	side_box.add_child(_lbl("\n".join(lines.slice(maxi(0, lines.size() - 8))), 14, Color(0.8, 0.82, 0.86)))


## Uncolonized native land: what it holds and the colony buttons.
func _panel_native_land(p) -> void:
	var me: String = game.player
	var pid: int = p.id
	var gd: Dictionary = game.goods_def[p.good]
	side_box.add_child(_lbl("🪶 Land der Ureinwohner: noch keinem Reich unterworfen.", 15, Color(0.85, 0.8, 0.65)))
	var chips := [
		_chip("🪶 Ureinwohner %d" % int(p.natives), "Stärke der Ureinwohner: jede Stufe verlängert die Siedlung um %d %% und macht Überfälle auf die Kolonie wahrscheinlicher. Ein Abkommen halbiert sie." % int(float(game.bal.natives_slow) * 100), "bad" if p.natives >= 4.0 else ""),
		_chip("%s %s %.2f" % [gd.emoji, gd.name, game.prices[p.good]], "Gut dieser Provinz und sein Preis. Kolonialwaren: %s" % gd.get("bonus_text", "")),
		_chip("🏘️ Entwicklung %d" % p.dev, "Als Kolonie startet die Provinz mit mindestens %d Entwicklung." % int(game.bal.colony_dev)),
		_chip("%s" % game.Warfare.terrain_name(game, pid), "Gelände"),
	]
	side_box.add_child(_grid(chips))
	if p.colonist != "":
		var prog: float = Colonial.progress(game, pid)
		var left: int = maxi(0, Colonial.colony_months(game, p) - p.colony_months)
		side_box.add_child(_lbl("🏕 Kolonie von %s: %d %% (noch etwa %d Monate)" % [game.nations[p.colonist].name, int(prog * 100), left], 16, Color(0.95, 0.85, 0.5)))
		if p.colonist == me:
			var tr: String = Colonial.treaty_block_reason(game, me, pid)
			side_box.add_child(_grid([
				_btn("🪶 Abkommen %d 🕊️" % int(game.bal.treaty_dip), func(): _act(Colonial.native_treaty(game, me, pid), "🪶 Abkommen geschlossen"),
						"Mit den Ureinwohnern verhandeln: ihre Stärke halbiert sich, die Siedlung wächst schneller und wird seltener überfallen." + (("\n❌ " + tr) if tr != "" else ""), tr != ""),
				_btn("✖ Aufgeben", func(): Colonial.abandon_colony(game, me, pid); _refresh(); map.refresh(), "Die Siedler ziehen ab, das Gold ist verloren."),
			]))
		return
	if Tribes.is_native_realm(game, me):
		var tw: String = Tribes.block_reason(game, me, pid)
		side_box.add_child(_btn("🪶 Stämme eingliedern %d 🕊️ %d 💰" % [int(ceil(Tribes.dip_cost(game, pid))), int(ceil(Tribes.gold_cost(game, pid)))],
				func(): _act(Tribes.integrate(game, me, pid), "🪶 Die Stämme schließen sich uns an"); map.refresh(),
				"Reiche der Ureinwohner gründen keine Kolonien: sie gewinnen die freien Stämme an ihrer Grenze mit Geschenken und Verhandlungen. Die Provinz gehört sofort zum Reich (noch ohne Kernanspruch). Größere und stärkere Stämme kosten mehr Diplomatie." + (("\n❌ " + tw) if tw != "" else ""), tw != ""))
		return
	var why: String = Colonial.colony_block_reason(game, me, pid)
	var cost: int = int(Colonial.colony_cost(game, me, pid))
	var used: int = Colonial.running_colonies(game, me).size()
	side_box.add_child(_btn("🏕 Kolonie gründen %d 💰" % cost, func(): _act(Colonial.start_colony(game, me, pid), "🏕 Die Siedler sind unterwegs"),
			"Siedler gründen hier eine Kolonie: sie kostet %d Gold und %.1f Gold im Monat, wächst etwa %d Monate (Ureinwohner verlangsamen und überfallen sie) und wird dann ein fester Teil deines Reiches. Siedler: %d/%d beschäftigt." % [
			cost, Colonial.upkeep(game, game.nations[me]), Colonial.colony_months(game, p, me), used, Colonial.colonists(game, game.nations[me])]
			+ (("\n😩 Koloniale Erschöpfung %d: +%d %% Dauer, +%d %% Kosten." % [int(game.nations[me].col_exhaust), int(game.nations[me].col_exhaust * float(game.bal.col_exhaust_slow)),
			int(game.nations[me].col_exhaust * float(game.bal.col_exhaust_cost))]) if game.nations[me].col_exhaust >= 1.0 else "")
			+ (("\n❌ " + why) if why != "" else ""), why != ""))


## Exploration and colonies of the player (nation panel): expeditions to the next unknown seas,
## running colonies with their progress.
func _new_world_section() -> void:
	var me: String = game.player
	var n = game.nations[me]
	if Colonial.is_native_realm(game, me):
		return
	var explorer: bool = Colonial.has_coast(game, me)
	var need: int = Colonial.explore_tech_need(game, me)
	if not _section("nat_newworld", "🧭 Neue Welt, Afrika und Ozeanien", true,
			"Entdeckungsfahrten decken die Meere und Küsten Amerikas, Afrikas und Ozeaniens auf (Golf von Guinea, Südatlantik, Kap, Indischer Ozean, dann Ostindischer Ozean und die Meere um Australien), Siedler gründen dort Kolonien. Ab Diplomatie-Technologie %d." % int(game.bal.explore_dip_tech)):
		return
	var running: Array = Colonial.running_colonies(game, me)
	var chips := [
		_chip("🕊️ Technik %d/%d" % [n.tech.dip, need], "Siedler brauchen Diplomatie-Technologie %d, Entdeckungsfahrten %d.%s" % [int(game.bal.explore_dip_tech), need,
				"" if game.atlantic_tags.has(me) else "\nDie Atlantikmächte (Küste am Atlantik, Ärmelkanal oder an der Nordsee) segeln %d Technologien früher los." % int(game.bal.explore_tech_late)],
				"good" if Colonial.can_send_expedition(game, n) else ("" if Colonial.can_explore_tech(game, n) else "bad")),
		_chip("🏕 Siedler %d/%d" % [running.size(), Colonial.colonists(game, n)], "So viele Kolonien können gleichzeitig wachsen.\n• 1 Grundstock\n• +1 je %d Diplomatie-Technologien (jetzt +%d)\n• +1 je %d fertige Kolonien, höchstens +2 (jetzt +%d)\n• +1 je angeworbene Siedlergruppe (jetzt +%d von %d)" % [
				int(game.bal.dip_tech_per_colonist), int(n.tech.dip / int(game.bal.dip_tech_per_colonist)), int(game.bal.colonies_per_colonist), Colonial.colony_settlers(game, n),
				Colonial.recruited(n), int(game.bal.recruit_colonist_max)]),
		_chip("🌍 %d Kolonien" % Colonial.colonies_owned(game, me), "Fertige Kolonien in Amerika, Afrika und Ozeanien."),
		_chip("😩 Erschöpfung %d" % int(n.col_exhaust), "Koloniale Erschöpfung (%s): jede fertige Kolonie ermüdet das Mutterland, umso mehr, je mehr Kolonien es schon hat (nächste +%.0f).\n• Kolonien wachsen %d %% langsamer\n• Gründung und Unterhalt kosten %d %% mehr\n• sinkt um etwa %.1f im Jahr (schneller mit Verwaltungs-Technologie)" % [
				Colonial.exhaust_level(n), Colonial.exhaust_gain(game, me), int(n.col_exhaust * float(game.bal.col_exhaust_slow)), int(n.col_exhaust * float(game.bal.col_exhaust_cost)),
				Colonial.exhaust_decay(game, n) * 12.0], "bad" if n.col_exhaust >= 60.0 else ("" if n.col_exhaust >= 30.0 else "good")),
		_chip("🗺️ Nach Amerika", "Karte nach Amerika schwenken."),
		_chip("🌍 Nach Afrika", "Karte nach Afrika schwenken."),
		_chip("⛵ Nach Ozeanien", "Karte nach Australien und Ozeanien schwenken."),
	]
	chips[4].gui_input.connect(func(e): if _is_click(e): map.focus(game.provinces[game.nw_first].center, 0.6); map.refresh())
	chips[5].gui_input.connect(func(e): if _is_click(e): map.focus(game.provinces[game.key_to_pid.get("kongo", mini(game.wa_first, game.provinces.size() - 1))].center, 0.5); map.refresh())
	chips[6].gui_input.connect(func(e): if _is_click(e): map.focus(game.provinces[game.key_to_pid.get("arrernte", game.nw_first)].center, 0.5); map.refresh())
	chips.append(Control.new())
	side_box.add_child(_grid(chips))
	var rw: String = Colonial.recruit_block_reason(game, me)
	side_box.add_child(_btn("🏕 Siedler anwerben · %d 🕊️" % int(Colonial.recruit_cost(game, n)), func(): _act(Colonial.recruit_colonist(game, me), "🏕 Neue Siedler stehen bereit"),
			"Diplomatie einsetzen: eine Siedlergruppe mehr, für immer (höchstens %d, jede weitere teurer)." % int(game.bal.recruit_colonist_max) + (("\n❌ " + rw) if rw != "" else ""), rw != ""))
	if not explorer:
		side_box.add_child(_lbl("⛵ Entdeckungsfahrten brauchen eine eigene Küste. Siedler gründen trotzdem Kolonien im Nachbarland der Ureinwohner.", 14, Color(0.8, 0.82, 0.86)))
	elif not n.expedition.is_empty():
		side_box.add_child(_lbl("⛵ Expedition nach %s: noch %d Monate" % [game.Naval.sea_name(game, n.expedition.sea), int(n.expedition.months)], 15, Color(0.95, 0.85, 0.5)))
	else:
		var acts := []
		for sea in Colonial.explore_targets(game, me):
			var why: String = Colonial.explore_block_reason(game, me, sea)
			acts.append(_btn("⛵ %s" % game.Naval.sea_name(game, sea), func(): _act(Colonial.explore(game, me, sea), "⛵ Die Expedition sticht in See"),
					"Expedition nach %s: %d Gold, %d 🕊️, %d Monate, Erfolg etwa %d %%. Deckt das Meer und alle Küsten daran auf." % [
					game.Naval.sea_name(game, sea), int(Colonial.explore_cost(game, n)), int(game.bal.explore_dip), int(game.bal.explore_months), int(float(game.bal.explore_success) * 100)]
					+ (("\n❌ " + why) if why != "" else ""), why != ""))
		if not acts.is_empty():
			side_box.add_child(_grid(acts))
	for pid in running:
		var cp = game.provinces[pid]
		side_box.add_child(_btn("🏕 %s: %d %%" % [cp.name, int(Colonial.progress(game, pid) * 100)], _open_panel.bind("province", pid), "Kolonie öffnen"))


func _panel_nation() -> void:
	var me: String = game.player
	var n = game.nations[me]
	side_title.text = nname(me)
	side_box.add_child(_bb(_idea_bb(n.idea, data.nations[me].get("bonus", {})), 15))
	var thr: float = game.coalition_threshold(game.player)
	var co := []
	for t in n.coalition:
		co.append(game.nations[t].name)
	var chips := [
		_chip("%s %s" % [game.Progression.RANKS[n.rank].icon, game.Progression.rank_name(game, me)], "Rang deines Reiches: %s.\nAufsteigen unter „Rang des Reiches“ weiter unten." % game.Progression.bonus_text(game.Progression.RANKS[n.rank].bonus), "gold"),
		_chip("⚖️ Stabilität %+d %%" % roundi(n.stability), _stability_tip(n), ["bad", "bad", "", "good"][game.Stability.level(n.stability)]),
		_chip("👑 %s %d/%d/%d" % [n.ruler_name if n.ruler_name != "" else "Herrscher", n.ruler.adm, n.ruler.dip, n.ruler.mil], "Fähigkeiten des Herrschers: 📜 Verwaltung, 🕊️ Diplomatie, ⚔️ Militär."),
		_chip("📜+%.0f 🕊️+%.0f ⚔️+%.0f" % [game.monthly_power(n, "adm"), game.monthly_power(n, "dip"), game.monthly_power(n, "mil")], "Macht pro Monat."),
		_chip("💰 %+.1f / Monat" % (n.income - n.expenses), "Einnahmen %.1f, Ausgaben %.1f." % [n.income, n.expenses], "good" if n.income >= n.expenses else "bad"),
		_chip("🏘️ %d · %d Prov." % [n.dev_total, game.provinces_of(me).size()], "Gesamtentwicklung und Zahl der Provinzen."),
		_chip("🛡️ %d · 👥 %s/%s" % [game.force_cap(me), short_num(n.manpower), short_num(n.max_manpower)], "Truppenlimit und Mannschaften (aktuell / maximal)."),
		_chip("⭐ %d · 🏆 %d" % [n.prestige, game.score(me)], "Prestige und Punkte (Rangliste)."),
		_chip("😩 Müdigkeit %.1f" % n.we, "Kriegsmüdigkeit (höchstens %d): erhöht Unruhe, Gegner nehmen Frieden leichter an." % int(game.bal.we_max), "bad" if n.we >= 5.0 else ""),
		_chip("😠 AE %d / %d" % [n.ae, thr], "Aggressive Expansion; ab %d drohen Koalitionen.\nKoalition gegen dich: %s" % [int(thr), ", ".join(co) if not co.is_empty() else "keine"], "bad" if not co.is_empty() or n.ae >= thr else ""),
		_chip("⛪ %s %d %%" % [Faith.faith_name(n.religion), int(Faith.share(game, me, n.religion) * 100)], "Staatsglaube und Anteil deines Landes, der ihn teilt."),
		_chip("🎯 Rivalen %d/%d · %.0f" % [n.rivals.size(), int(game.bal.max_rivals), n.power_proj], _rival_tip(n), "good" if n.power_proj >= 25.0 else ""),
	]
	side_box.add_child(_grid(chips))
	var nav := [_btn("🔬 Technik", _open_panel.bind("tech"), "Technologie: 📜%d 🕊️%d ⚔️%d" % [n.tech.adm, n.tech.dip, n.tech.mil]),
			_btn("⚖️ Staat", _open_panel.bind("government"), "Regierung: " + game.govt.form_name(me)),
			_btn("📈 Boni", _open_panel.bind("modifiers"), "Jeder Modifikator mit Gesamtwert und woher er kommt")]
	side_box.add_child(_grid(nav, 3))
	_nation_rank(me)
	_new_world_section()
	if _section("nat_power", "👑 Macht einsetzen", true,
			"Außerdem: 🏘️ Entwickeln (mit 📜, 🕊️ oder ⚔️), 🏙️ Stadt gründen (💰), ✊ Unruhe unterdrücken (⚔️) und 🤝 Integrieren (🕊️) im Provinzfenster, 🔥 Drill (⚔️) im Armeefenster, ❤️ Beziehungen, Bündnisse, Ansprüche und Handelsabkommen (🕊️) bei anderen Nationen, Technologie mit allen drei."):
		var cr: int = game.conscript_ready_in(me)
		var sr: String = game.Stability.raise_block_reason(game, me)
		var acts := [
			_btn("⚖️ +%d · %d📜" % [int(game.bal.stab_raise), int(game.Stability.raise_cost(game, me))], func(): _act(game.Stability.raise(game, me), "⚖️ Die Ordnung im Reich festigt sich"),
					"Stabilität stärken: +%d sofort (jetzt %+d). Je höher sie schon ist, desto teurer.%s" % [int(game.bal.stab_raise), roundi(n.stability), ("\n❌ " + sr) if sr != "" else ""], sr != ""),
			_btn("😩 −2 · %d🕊️" % int(game.bal.we_reduce_cost), func(): _act(game.reduce_we(me), "🕊️ Das Volk ist beruhigt"),
					"Volk beruhigen: senkt die Kriegsmüdigkeit, die Unruhe in allen Provinzen erzeugt."),
			_btn("😠 −%d · %d🕊️" % [int(game.bal.reputation_ae), int(game.bal.reputation_cost)], func(): _act(game.restore_reputation(me), "😠 Dein Ruf bessert sich"),
					"Ruf verbessern: Gesandte beruhigen die Nachbarn, Koalitionen werden unwahrscheinlicher."),
			_btn(("👥 +%d · %d⚔️" % [maxi(0, int(game.conscript_gain(me))), int(game.bal.conscript_cost)]) if cr == 0 else ("👥 in %d Mon." % cr), func(): _act(game.conscript(me), "👥 Neue Rekruten ausgehoben"),
					"Rekrutierung: füllt sofort bis zu %d %% deiner maximalen Mannschaften auf. Danach %d Monate Pause." % [int(float(game.bal.conscript_share) * 100), int(game.bal.conscript_cooldown)]),
		]
		for r in Faith.FAITHS:
			if r != n.religion and Faith.share(game, me, r) > 0.0:
				var fr: String = Faith.change_block_reason(game, me, r)
				acts.append(_btn("⛪ %s %d⭐" % [Faith.faith_name(r), int(game.bal.religion_change_prestige)], func(): _act(Faith.change_religion(game, me, r), "⛪ Neuer Staatsglaube: " + Faith.faith_name(r)),
						"Glauben wechseln: ab %d %% Anteil (jetzt %d %%). Provinzen dieses Glaubens werden ruhig, die übrigen unruhig. +%d Beziehung zu Ländern dieses Glaubens, −%d zu denen deines alten.%s" % [
						int(float(game.bal.religion_change_share) * 100), int(Faith.share(game, me, r) * 100), int(game.bal.religion_change_rel), int(game.bal.religion_change_rel), ("\n❌ " + fr) if fr != "" else ""], fr != ""))
		if acts.size() % 2 == 1:
			acts.append(Control.new())
		side_box.add_child(_grid(acts))
	if Naval.limit(game, me) > 0.0:
		side_box.add_child(_btn("⚓ Marine: %d / %d Schiffe · %s" % [int(round(game.nations[me].ships)), int(Naval.limit(game, me)), Naval.MISSIONS[Naval.mission(game, me)].name],
				_open_panel.bind("navy"), "Flotte bauen, Auftrag und Station wählen, Seekrieg und Blockaden."))
	_nation_monuments(me)
	_nation_formables(me)
	var vs: Array = game.vassals_of(me)
	if not vs.is_empty() and _section("nat_vassals", Icons.prefix("vassal") + "Vasallen: %d (Tribut %+.1f 💰)" % [vs.size(), game.tribute_income(me)]):
		for v in vs:
			side_box.add_child(_nation_btn(v, "  %s🏘️%d" % [Subjects.icon(game, v), game.nations[v].dev_total], _open_panel.bind("other", v)))
	if game.history.size() >= 2 and _section("nat_history", "📈 Verlauf (Platz %d)" % game.rank_of(me), false):
		side_box.add_child(_history_chart(180))


const MOD_SOURCES := {"": "Nationalgeist & Ereignisse", "goods": "Handelsgüter", "buildings": "Gebäude", "rank": "Rang",
		"tech": "Technologie", "gov": "Regierung", "estates": "Stände", "pacts": "Handelspakte", "monuments": "Großprojekte", "landmarks": "Historische Bauwerke", "rivals": "Rivalen", "embargo": "Embargos", "blockade": "Blockaden", "escort": "Handelsschutz", "formed": "Reichsgründung", "ages": "Weichen der Zeitalter", "stability": "Stabilität", "tmods": "Befristete Folgen von Ereignissen"}
const MOD_GROUPS := [
	["💰 Wirtschaft", ["income", "tax", "production", "trade", "merchants", "build_cost", "develop_cost"]],
	["⚔️ Militär", ["combat", "army_power", "army_power_regen", "manpower", "force_limit", "maintenance", "siege", "naval"]],
	["📜 Staat", ["adm", "dip", "mil", "tech_cost", "coring", "unrest", "stability", "diplo_cap", "ae_gen", "ae_decay", "prestige", "advisor_slots", "company_slots"]],
	["⚖️ Stände", ["estate_adel", "estate_klerus", "estate_buerger"]],
]


## Realm rank ladder: current rank, the next one with conditions, cost and bonuses, and the upgrade button.
func _nation_rank(me: String) -> void:
	var Prog = game.Progression
	var n = game.nations[me]
	var r: int = n.rank
	var nxt: int = r + 1
	var ready: bool = Prog.can_upgrade(game, me)
	var title := "%s Rang des Reiches: %s" % [Prog.RANKS[r].icon, Prog.RANKS[r].name]
	if ready:
		title += " · 📈 Aufstieg möglich"
	if not _section("nat_rank", title, ready):
		return
	for i in Prog.RANKS.size():
		var rk: Dictionary = Prog.RANKS[i]
		var col := Color(0.6, 0.9, 0.6) if i <= r else (Color(1, 0.85, 0.5) if i == nxt else Color(0.7, 0.7, 0.75))
		var l := _lbl("%s %s %s" % ["✓" if i <= r else ("▶" if i == nxt else "·"), rk.icon, rk.name], 16, col)
		l.tooltip_text = "%s\nBedingungen: %s\nKosten: %s\nBoni: %s" % [rk.name, Prog.need_text(rk.need), Prog.cost_text(rk.cost), Prog.bonus_text(rk.bonus, rk.new)]
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		side_box.add_child(l)
		if i == r and r > 0:
			var fl: Array = Prog.demote_floor(game, n)
			var low: int = int(n.flags.get("rank_low", 0))
			side_box.add_child(_lbl("   Hält, solange das Reich mindestens %d Provinzen und %d Entwicklung hat.%s" % [ceili(fl[0]), ceili(fl[1]),
					("\n   ⚠️ Darunter seit %d Jahr(en): Abstieg nach %d Jahren." % [low, int(game.bal.rank_demote_years)]) if low > 0 else ""], 14, Color.TOMATO if low > 0 else Color(0.75, 0.75, 0.7)))
		if i == nxt:
			side_box.add_child(_lbl("   Bedingungen: %s\n   Kosten: %s\n   Boni: %s" % [Prog.need_text(rk.need), Prog.cost_text(rk.cost), Prog.bonus_text(rk.bonus, rk.new)], 14, Color(0.85, 0.85, 0.8)))
			var why: String = Prog.upgrade_block_reason(game, me)
			side_box.add_child(_btn("📈 Zum %s aufsteigen" % rk.name, func(): _act(Prog.upgrade(game, me), "%s %s!" % [rk.icon, rk.name]),
					("Neu: ✨ " + Prog.BONUS_NAMES.get(rk.new, [rk.new])[0] + ". Außerdem +%d Stabilität." % int(game.bal.stab_rank_up)) + (("\n❌ " + why) if why != "" else ""), why != ""))


func _rival_tip(n) -> String:
	var names := []
	for t in n.rivals:
		names.append(game.nations[t].name)
	var by := []
	for t in game.rivaled_by(n.tag):
		by.append(game.nations[t].name)
	var f: float = n.power_proj / float(game.bal.pp_max)
	return "Deine Rivalen: %s\nSehen dich als Rivalen: %s\n🎯 Machtprojektion %.0f/%d: +%.2f ⚔️ im Monat, %+.2f ⭐ im Jahr, AE-Abbau +%d %%. Sie steigt durch Siege über Rivalen und zerfällt um %d im Jahr." % [
			", ".join(names) if not names.is_empty() else "keine", ", ".join(by) if not by.is_empty() else "niemand",
			n.power_proj, int(game.bal.pp_max), f * float(game.bal.pp_mil), f * float(game.bal.pp_prestige), int(f * float(game.bal.pp_ae_decay) * 100), int(game.bal.pp_decay_per_year)]


## Gold sinks for rich realms: a court feast and one great work at a time in the capital.
func _nation_monuments(me: String) -> void:
	var n = game.nations[me]
	var title := "🏛️ Prunk und Großprojekte"
	if not n.monument_build.is_empty():
		title += " · 🔨 %d Mon." % int(n.monument_build.months)
	if not _section("nat_monuments", title, false):
		return
	var fr: int = game.feast_ready_in(me)
	side_box.add_child(_btn(("👑 Hoffest ausrichten (%d 💰)" % int(game.feast_cost(me))) if fr == 0 else ("👑 Hoffest (wieder in %d Monaten)" % fr),
			func(): _act(game.hold_feast(me), "👑 Ein prächtiges Fest!"),
			"+%d ⭐ Prestige, −%d Kriegsmüdigkeit. Kostet %.1f Monatseinnahmen (je höher dein Prestige-Rang in der Welt, desto prächtiger und teurer, bis %d), höchstens alle %d Jahre." % [
			int(game.bal.feast_prestige), int(game.bal.feast_we), float(game.bal.feast_income_months) * game.prestige_rank_mult(me), int(game.bal.feast_income_months), int(game.bal.feast_cooldown) / 12]))
	if not n.monument_build.is_empty():
		var bm: Dictionary = game.monument_defs[n.monument_build.id]
		side_box.add_child(_lbl("🔨 %s %s: noch %d Monate" % [bm.emoji, bm.name, int(n.monument_build.months)], 16, Color(0.6, 0.8, 1.0)))
	for id in game.monument_defs:
		var m: Dictionary = game.monument_defs[id]
		var parts := []
		for r in UiTheme.mod_rows(m.bonus):
			parts.append("%s %s" % [r[0], r[1]])
		var tip: String = "%s\n%s" % [m.text, ", ".join(parts)]
		if n.monuments.has(id):
			var l := _lbl("✓ %s %s" % [m.emoji, m.name], 16, Color(0.6, 0.9, 0.6))
			l.tooltip_text = tip
			l.mouse_filter = Control.MOUSE_FILTER_STOP
			side_box.add_child(l)
			continue
		if n.monument_build.get("id", "") == id:
			continue
		var br: String = Monuments.block_reason(game, me, id)
		side_box.add_child(_btn("%s %s bauen (%d 💰, %d Mon.)" % [m.emoji, m.name, int(Monuments.cost(game, me, id)), int(m.months)],
				func(): _start_monument(id),
				tip + ("\n❌ " + br if br != "" else ""), br != ""))
	_nation_landmarks(me)


## Historical landmarks in the realm's provinces: level, effects and the next investment.
func _nation_landmarks(me: String) -> void:
	var ids: Array = Landmarks.of(game, me)
	if ids.is_empty():
		return
	var built := 0
	for id in ids:
		if Landmarks.level(game, id) > 0:
			built += 1
	side_box.add_child(_lbl("🏛️ Historische Bauwerke: %d von %d errichtet, %d Stufen" % [built, ids.size(), Landmarks.count_levels(game, me)], 16, UiTheme.GOLD))
	for id in ids:
		side_box.add_child(_landmark_card(id, true))


## The landmarks of province `p` as cards (own: with the investment, foreign: information only).
func _province_landmarks(p) -> void:
	var ids: Array = Landmarks.at(game, p.id)
	if ids.is_empty():
		return
	for id in ids:
		side_box.add_child(_landmark_card(id, false))


const LM_LOCAL := {"tax": ["Steuern hier", true, true], "trade_power": ["Handelsmacht hier", true, true], "trade_flat": ["Handelswert hier", false, true],
		"production": ["Produktion hier", true, true], "manpower": ["Mannschaften hier", true, true], "unrest": ["Unruhe hier", false, false]}


## Explanation of a landmark: story, effects per level (realm and province), what the next level needs.
func _landmark_tip(id: String) -> String:
	var d: Dictionary = game.lm_defs[id]
	var lvl: int = Landmarks.level(game, id)
	var me: String = game.player
	var own: String = Landmarks.owner(game, id)
	var lines := ["%s %s (%s, %s) · Stufe %d/%d" % [d.emoji, d.name, Landmarks.KIND_NAMES.get(d.kind, d.kind), game.provinces[d.pid].name, lvl, Landmarks.MAX_LEVEL], d.text]
	var parts := []
	for r in UiTheme.mod_rows(d.get("nation", {})):
		parts.append("%s %s" % [r[1], r[0]])
	var loc: Dictionary = d.get("local", {})
	for k in loc:
		var lab: Array = LM_LOCAL.get(k, [k, false, true])
		var v: float = float(loc[k])
		parts.append(("%+d %%" % roundi(v * 100.0) if lab[1] else "%+.1f" % v).replace("-", "−") + " " + lab[0])
	lines.append("Je Stufe: " + ", ".join(parts) + ", +%d Entwicklung beim Ausbau." % int(game.bal.landmark_dev))
	if lvl > 0 and game.nations.has(own):
		var now: Array = []
		for r in UiTheme.mod_rows(Landmarks.nation_effects(game, id, own)):
			now.append("%s %s" % [r[1], r[0]])
		lines.append("Jetzt für %s: %s" % [game.nations[own].name, ", ".join(now)])
	if d.has("bound"):
		var bn: String = game.nations[d.bound].name if game.nations.has(d.bound) else d.bound
		lines.append("📜 Gehört zur Geschichte von %s: nur %s kann es errichten und ausbauen, andere Besitzer erhalten nur %d %% des Landesbonus." % [bn, bn, int(float(game.bal.landmark_foreign_mult) * 100)])
	if Landmarks.building(game, id):
		lines.append("🔨 Stufe %d im Bau: noch %d Monate." % [lvl + 1, int(game.landmarks[id].months)])
	elif lvl < Landmarks.MAX_LEVEL:
		var req: Array = Landmarks.tech_req(game, id)
		lines.append("Nächste Stufe: %d 💰, %d Monate, %s-Technologie %d." % [int(Landmarks.cost(game, own if game.nations.has(own) else me, id)), Landmarks.months(game, id),
				{"adm": "Verwaltungs", "dip": "Diplomatie", "mil": "Militär"}[req[0]], int(req[1])])
	return "\n".join(lines)


func _landmark_card(id: String, with_province: bool) -> Button:
	var d: Dictionary = game.lm_defs[id]
	var me: String = game.player
	var lvl: int = Landmarks.level(game, id)
	var stars: String = "%d/%d" % [lvl, Landmarks.MAX_LEVEL]
	var line2: String
	var reason := ""
	var mine: bool = Landmarks.owner(game, id) == me
	if Landmarks.building(game, id):
		line2 = "🔨 Stufe %d: %d Mon." % [lvl + 1, int(game.landmarks[id].months)]
	elif lvl >= Landmarks.MAX_LEVEL:
		line2 = "Höchste Stufe"
	elif mine:
		reason = Landmarks.block_reason(game, me, id)
		line2 = ("%s %d 💰" % ["Errichten" if lvl == 0 else "Ausbauen", int(Landmarks.cost(game, me, id))])
	else:
		line2 = ("im Besitz von " + game.nations[Landmarks.owner(game, id)].name) if game.nations.has(Landmarks.owner(game, id)) else "unerschlossen"
	if with_province:
		line2 = game.provinces[d.pid].name + " · " + line2
	var tip: String = _landmark_tip(id) + (("\n❌ " + reason) if reason != "" else "")
	var can: bool = mine and reason == "" and not Landmarks.building(game, id) and lvl < Landmarks.MAX_LEVEL
	var b := _btn("%s %s · %s\n%s" % [d.emoji, d.name, stars, line2],
			func(): _act(Landmarks.invest(game, me, id), "%s %s: Ausbau begonnen" % [d.emoji, d.name]), tip, not can)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 15)
	if lvl > 0:
		b.add_theme_color_override("font_disabled_color", Color(0.85, 0.78, 0.55))
	return b


## Formed realms fly their new flag on the map and in every list.
func _sync_flags() -> void:
	var a := {}
	for t in game.order:
		if game.nations[t].formed != "":
			a[t] = game.nations[t].formed
	# colonial nations and appanages (pool nations) fly the flag of the realm that founded them,
	# released principalities a generated one (Subjects.release_flag)
	for t in game.order:
		var gen: String = str(game.nations[t].flags.get("gen_flag", ""))
		if gen != "" and game.nations[t].alive:
			a[t] = gen
			continue
		var lord: String = str(game.nations[t].flags.get("flag_of", ""))
		if lord != "" and game.nations[t].alive and game.nations.has(lord):
			a[t] = ("app:" if Subjects.is_pool(game, t) and game.subject_pool.appanage.has(t) else "col:") + str(a.get(lord, lord)).trim_prefix("col:").trim_prefix("app:")
	if a != Icons.flag_alias:
		Icons.flag_alias = a
		for t in a:
			PixelEmoji.nation(t)  # register new flag glyphs now, not while text is drawn
		map.refresh()


## Realms this nation may proclaim (Formables), EU5-style: every requirement as a checklist in the tooltip, the
## first open one on the button, and a 🔍 button that shows the nearest missing province on the map.
func _nation_formables(me: String) -> void:
	var ids: Array = Formables.options(game, me)
	var ready := ids.any(func(id): return Formables.block_reason(game, me, id) == "")
	if ids.is_empty() or not _section("nat_formables", "👑 Reich gründen" + (" ✨" if ready else ""), ready, "Erfüllt deine Nation die Bedingungen, ruft sie ein größeres Reich aus: neuer Name, Flagge und Farbe, Prestige, Stabilität, oft ein höherer Rang, ein dauerhafter Bonus und Ansprüche auf die fehlenden Provinzen. Große Imperien (Stufe 2) lassen sich auch nach einer ersten Gründung noch ausrufen."):
		return
	for id in ids:
		var f: Dictionary = game.formable_defs[id]
		var pr: Array = Formables.progress(game, me, id)
		var parts := []
		for r in UiTheme.mod_rows(f.bonus):
			parts.append("%s %s" % [r[0], r[1]])
		var checks := []
		for rq in Formables.requirements(game, me, id):
			checks.append(("✅ " if rq[0] else "❌ ") + str(rq[1]))
		var miss: Array = Formables.missing(game, me, id)
		var names := []
		for pid in miss.slice(0, 8):
			names.append(game.provinces[pid].name)
		var reward := "+%d ⭐, +%d Stabilität" % [int(Formables.prestige_gain(game, id)), int(game.bal.get("form_stability", 0.0))]
		if int(f.get("rank_to", -1)) > int(game.nations[me].rank):
			reward += ", Rang %s" % game.Progression.RANKS[int(f.rank_to)].name
		var tip: String = "%s%s\n\nBedingungen:\n%s\n\nBelohnung: %s\nBonus: %s%s" % [f.text,
				"\n🏛️ Großes Imperium (auch nach einer ersten Reichsgründung)" if Formables.tier(game, id) >= 2 else "",
				"\n".join(checks), reward, ", ".join(parts),
				("\nEs fehlen u. a.: " + ", ".join(names)) if not names.is_empty() else ""]
		var br: String = Formables.block_reason(game, me, id)
		var b := _btn("👑 %s ausrufen\n%s" % [f.name, ("%d/%d Provinzen · %d 📜" % [pr[0], pr[1], int(Formables.cost(game, id))]) if br == "" else "❌ " + br],
				func(): _form_realm(id), tip, br != "")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if miss.is_empty():
			side_box.add_child(b)
			continue
		var target: int = miss[0]
		var cap: int = game.nations[me].capital
		if cap >= 0:
			var best := INF
			for pid in miss:
				var d: float = game.provinces[pid].center.distance_squared_to(game.provinces[cap].center)
				if d < best:
					best = d
					target = pid
		var look := _btn("🔍", func(): map.focus(game.provinces[target].center, maxf(map.zoom, 1.2)), "Nächste fehlende Provinz zeigen: " + game.provinces[target].name)
		var row := _row([b, look])
		look.size_flags_horizontal = Control.SIZE_SHRINK_END
		side_box.add_child(row)


func _form_realm(id: String) -> void:
	_act(Formables.form(game, game.player, id), "👑 %s ausgerufen!" % game.formable_defs[id].name)
	if not game.pending_events.is_empty():
		_show_event(game.pending_events[0])  # the formation event, without waiting for the next month


func _start_monument(id: String) -> void:
	_act(Monuments.start(game, game.player, id), "🔨 Bau begonnen: " + game.monument_defs[id].name)
	if not game.pending_events.is_empty():
		_show_event(game.pending_events[0])  # the work's start event, without waiting for the next month


## Every modifier of the player: total (green buff / red nerf) and the sources it is summed from (Game.mod).
func _panel_modifiers() -> void:
	var n = game.nations[game.player]
	side_title.text = "📈 Boni und Mali"
	var srcs := {"": n.mods}
	for k in n.bonus:
		srcs[k] = n.bonus[k]
	var keys := {}
	for k in srcs:
		for key in srcs[k]:
			if absf(float(srcs[k][key])) > 0.0005:
				keys[key] = true
	var groups: Array = MOD_GROUPS.duplicate(true)
	var known := []
	for gr in groups:
		known.append_array(gr[1])
	var other := []
	for key in keys:
		if not key in known:
			other.append(key)
	if not other.is_empty():
		groups.append(["✨ Sonstiges", other])
	var good := 0
	var bad := 0
	for key in keys:
		var row: Array = UiTheme.mod_rows({key: game.mod(n, key)})
		if not row.is_empty():
			if row[0][2]:
				good += 1
			else:
				bad += 1
	var head := RichTextLabel.new()
	head.bbcode_enabled = true
	head.fit_content = true
	head.scroll_active = false
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.text = "%s     %s" % [UiTheme.tone_bb("%d Boni" % good, 1, 16), UiTheme.tone_bb("%d Mali" % bad, -1, 16)]
	side_box.add_child(head)
	if keys.is_empty():
		side_box.add_child(_lbl("Noch keine Modifikatoren.", 16, UiTheme.MUTED))
	for gr in groups:
		var present: Array = gr[1].filter(func(k): return keys.has(k))
		if present.is_empty():
			continue
		side_box.add_child(_lbl(gr[0], 20, UiTheme.GOLD))
		for key in present:
			var total: Array = UiTheme.mod_rows({key: game.mod(n, key)})
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiTheme.card("" if total.is_empty() else ("good" if total[0][2] else "bad"), 8))
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 0)
			card.add_child(v)
			if total.is_empty():  # sources cancel out
				v.add_child(_lbl("%s: ±0" % UiTheme.label(key)[0], 17, UiTheme.NEUTRAL))
			else:
				v.add_child(UiTheme.mod_row(total[0][0], total[0][1], total[0][2], 18))
			if Tech.DESCS.has(key):
				v.add_child(_lbl(Tech.DESCS[key], 13, UiTheme.MUTED))
			for src in srcs:
				var part: Array = UiTheme.mod_rows({key: srcs[src].get(key, 0.0)})
				if part.is_empty():
					continue
				var l := _lbl("   %s  %s" % [part[0][1], MOD_SOURCES.get(src, src)], 14, UiTheme.GOOD.darkened(0.15) if part[0][2] else UiTheme.BAD.darkened(0.15))
				v.add_child(l)
			side_box.add_child(card)


func _panel_diplomacy() -> void:
	var me: String = game.player
	side_title.text = "🤝 Diplomatie"
	side_box.add_child(CouncilScreen.strip(self, game, game.nations[me], ["diplo"]))
	side_box.add_child(_row([_btn("🏆 Rangliste", _open_panel.bind("ranking")), _btn("👑 Reich", _open_panel.bind("hre"))]))
	var used: int = game.diplo_used(me)
	var dcap: int = game.diplo_cap(me)
	side_box.add_child(_grid([
		_chip("🕊️ Diplomatie %d / %d" % [used, dcap],
			"Diplomatische Kapazität: jedes Bündnis und jeder Vasall belegt einen Platz. Mehr Plätze mit Diplomatie-Technologie. Über dem Limit kostet jeder Platz zu viel %.1f 🕊️ und %.2f Prestige im Monat, und neue Bündnisse sind nicht möglich." % [float(game.bal.diplo_over_dip), float(game.bal.diplo_over_prestige)],
			"bad" if used > dcap else ("gold" if used == dcap else "good")),
		_chip("🤝 Bündnis %d🕊️" % int(game.alliance_cost(me)),
			"Ein neues Bündnis kostet %d 🕊️. Je größer dein Reich (Entwicklung über %d), desto teurer werden Bündnisse." % [int(game.alliance_cost(me)), int(game.bal.alliance_cost_free_dev)]),
	]))
	var groups := [["Vasallen", []], ["Verbündete", []], ["Feinde", []], ["Rivalen", []], ["Nachbarn", []], ["Andere", []]]
	var nbs: Array = game.neighbors_of(me)
	var mn = game.nations[me]
	for tag in game.order:
		if tag == me or not game.nations[tag].alive:
			continue
		if game.nations[tag].overlord == me:
			groups[0][1].append(tag)
		elif game.is_allied(me, tag):
			groups[1][1].append(tag)
		elif game.at_war(me, tag):
			groups[2][1].append(tag)
		elif mn.rivals.has(tag) or game.nations[tag].rivals.has(me):
			groups[3][1].append(tag)
		elif nbs.has(tag):
			groups[4][1].append(tag)
		else:
			groups[5][1].append(tag)
	for g in groups:
		if g[1].is_empty():
			continue
		# long groups and the far-away realms start closed
		if not _section("dip_" + g[0], "%s (%d)" % [g[0], g[1].size()], g[0] != "Andere" and g[1].size() <= 6):
			continue
		for tag in g[1]:
			var o = game.nations[tag]
			var txt := "  ❤️%d  🏘️%d" % [int(game.get_rel(me, tag)), o.dev_total]
			if o.ae >= float(game.bal.ae_coalition_threshold):
				txt += "  😠"
			if o.overlord != "" and o.overlord != me:
				txt += "  ⛓️"
			if game.nations[me].trade_pacts.has(tag):
				txt += "  🔗"
			if game.nations[me].marriages.has(tag):
				txt += "  👑"
			if game.nations[me].access.has(tag):
				txt += "  🚶"
			if game.nations[me].guarantees.has(tag) or o.guarantees.has(me):
				txt += "  🛡️"
			if game.nations[me].rivals.has(tag) or o.rivals.has(me):
				txt += "  🎯"
			side_box.add_child(_nation_btn(tag, txt, _open_panel.bind("other", tag)))


## Rules of a subject kind in one sentence block (tooltips of the diplomacy panel and province actions).
func _subject_help(kind: String) -> String:
	var b: Dictionary = game.bal
	match kind:
		"colony":
			return "Entsteht von selbst aus mindestens %d zusammenhängenden Überseeprovinzen. Besiedelt selbst weiter, zahlt %d %% Kolonialzoll und bringt dir +%d %% Handel. Belegt keinen diplomatischen Platz, kann nicht annektiert werden und strebt mit den Jahrzehnten nach Unabhängigkeit." % [
					int(b.sub_colony_min), int(float(b.sub_colony_tribute) * 100), int(float(b.sub_colony_lord_trade) * 100)]
		"dominion":
			return "Selbstverwaltete Kolonie oder Übersee-Vasall ab %d Entwicklung: zahlt nur %d %% Tribut, ist sehr treu, hat selbst +%d %% Einkommen und Mannschaften und gibt dir +%d %% Mannschaften. Belegt einen diplomatischen Platz, kann nicht annektiert werden. Nur für England / Großbritannien." % [
					int(b.sub_dominion_min_dev), int(float(b.sub_dominion_tribute) * 100), int(float(b.sub_dominion_income) * 100), int(float(b.sub_dominion_lord_manpower) * 100)]
		"appanage":
			return "Land für eine Nebenlinie deines Hauses: zahlt %d %% Tribut, ist treu, senkt die Unruhe in deinem Reich und belegt keinen diplomatischen Platz. Kehrt nach %d Jahren zum halben Preis an die Krone zurück. Höchstens %d Apanagen. Nur für Frankreich." % [
					int(float(b.sub_appanage_tribute) * 100), int(b.sub_appanage_annex_years), int(b.sub_appanage_max) + 2]
	return "Zahlt %d %% Tribut, kämpft in deinen Kriegen, belegt einen diplomatischen Platz und kann nach %d Jahren annektiert werden." % [int(float(b.vassal_tribute) * 100), int(b.vassal_annex_years)]


func _subject_text(tag: String) -> String:
	return _subject_help(Subjects.kind(game, tag))


func _panel_other(tag: String) -> void:
	var me: String = game.player
	var o = game.nations[tag]
	var mn = game.nations[me]
	side_title.text = nname(tag)
	var allies := []
	for t in o.allies:
		allies.append(game.nations[t].name)
	var rel: int = int(game.get_rel(me, tag))
	var chips := [
		_chip("❤️ Beziehung %d" % rel, "Beziehung zu dir (−100 bis 100). Sie bestimmt, ob Bündnisse, Ehen, Abkommen und Durchmarsch angenommen werden.", "good" if rel >= 50 else ("bad" if rel < 0 else "")),
		_chip("🏘️ %d · %d Prov." % [o.dev_total, game.provinces_of(tag).size()], "Gesamtentwicklung und Zahl der Provinzen."),
		_chip("🛡️ %.0f Reg. · ⚔️ %.0f" % [game.army_regs(tag), game.strength(tag)], "Regimenter und militärische Stärke (mit Technik und Boni)."),
		_chip("🤝 %d Verbündete" % allies.size(), "Verbündete: %s" % (", ".join(allies) if not allies.is_empty() else "keine")),
		_chip("😠 AE %d" % o.ae, "Aggressive Expansion dieses Landes. Ab %d können andere Koalitionen gegen es bilden." % int(game.bal.ae_coalition_threshold), "bad" if o.ae >= float(game.bal.ae_coalition_threshold) else ""),
		_chip("⛪ " + Faith.faith_name(o.religion), "Staatsglaube.", "" if o.religion == mn.religion else "bad"),
	]
	if game.has_truce(me, tag):
		chips.append(_chip("🕊️ bis %s" % game.date_string(o.truces.get(me, 0)), "Waffenstillstand: bis dahin kein Krieg möglich."))
	if game.has_claim_on(me, tag):
		chips.append(_chip("🎯 Anspruch", "Du hast Ansprüche auf sein Land: ein Kriegsgrund.", "gold"))
	elif Colonial.colonial_cb(game, me, tag):
		chips.append(_chip("🏕 Kolonialkrieg", "Eure Kolonien grenzen aneinander oder liegen am selben Meer: ein Kriegsgrund. Im Kolonialkrieg zählen besetzte Kolonien mehr und kosten im Frieden weniger.", "gold"))
	if o.overlord != "":
		chips.append(_chip("%s %s" % [Subjects.icon(game, tag), Subjects.type_name(game, tag)], "%s von %s. %s" % [Subjects.type_name(game, tag), game.nations[o.overlord].name, _subject_text(tag)]))
	var ovs := []
	for v in game.vassals_of(tag):
		ovs.append(game.nations[v].name)
	if not ovs.is_empty():
		chips.append(_chip("⛓️ %d Vasallen" % ovs.size(), ", ".join(ovs)))
	if o.guarantees.has(me):
		chips.append(_chip("🛡️ schützt dich", "Garantiert deine Unabhängigkeit: greift dich jemand an, kämpft es mit.", "good"))
	if mn.marriages.has(tag):
		chips.append(_chip("👑 verheiratet", "Eure Häuser sind verheiratet: die Beziehung bleibt mindestens bei %d." % int(game.bal.marriage_rel_floor), "gold"))
	if mn.access.has(tag):
		chips.append(_chip("🚶 Durchmarsch", "Deine Armeen dürfen durch %s ziehen." % o.name, "good"))
	if mn.rivals.has(tag):
		chips.append(_chip("🎯 dein Rivale", "Kriege gegen %s brauchen keinen Anspruch. Siege, eroberte Provinzen und seine Unterwerfung bringen Machtprojektion." % o.name, "gold"))
	if o.embargoes.has(me):
		chips.append(_chip("🚫 Embargo gegen dich", "%s sperrt deine Händler: −%d %% Handelseinkommen." % [o.name, int(float(game.bal.embargo_trade) * 100)], "bad"))
	if o.rivals.has(me):
		chips.append(_chip("🎯 sieht dich als Rivalen", "%s hat dich zum Rivalen erklärt: es greift dich eher an und tritt Koalitionen gegen dich bei." % o.name, "bad"))
	if chips.size() % 2 == 1:
		chips.append(Control.new())
	side_box.add_child(_grid(chips))
	if not o.alive:
		side_box.add_child(_btn("🗺️ Auf Karte zeigen", func(): map.focus(game.provinces[o.capital].center)))
		return
	var b: Dictionary = game.bal
	var acts: Array = []
	acts.append(_btn("❤️ Beziehung %d🕊️" % int(b.improve_relation_cost), func(): _act(game.improve_relations(me, tag), "❤️ Beziehungen verbessert"),
			"Beziehungen verbessern: +%d Beziehung." % int(b.improve_relation_amount)))
	if not mn.marriages.has(tag):
		var mr: String = game.marriage_block_reason(me, tag)
		acts.append(_btn("👑 Heirat %d🕊️" % int(b.marriage_cost), func(): _act(game.marry(me, tag), "👑 Hochzeit gefeiert!"),
				"Königliche Heirat: +%d Beziehung, die nie unter %d fällt. Ist %s klein (höchstens %d Provinzen) und du viel stärker, kann es beim Thronwechsel per Personalunion dein Vasall werden. Ein Krieg gegen den Partner beendet die Ehe.%s" % [
				int(b.marriage_rel), int(b.marriage_rel_floor), o.name, int(b.marriage_union_max_provinces), ("\n❌ " + mr) if mr != "" else ""], mr != ""))
	if mn.access.has(tag):
		acts.append(_btn("🚶 Durchmarsch aufgeben", func(): game.revoke_access(me, tag); _act("", "🚶 Durchmarschrecht aufgegeben"),
				"Deine Armeen dürfen dann nicht mehr durch %s ziehen." % o.name))
	elif not game.is_allied(me, tag) and o.overlord != me:
		var ar: String = game.access_block_reason(me, tag)
		acts.append(_btn("🚶 Durchzug %d🕊️" % int(b.access_cost), func(): _act(game.request_access(me, tag), "🚶 Durchmarschrecht erhalten"),
				"Durchmarschrecht erbitten: deine Armeen dürfen durch das Land von %s ziehen, etwa um einen Feind dahinter zu erreichen. Braucht Beziehung ab %d; wer mit deinem Kriegsgegner verbündet ist, lehnt ab. Fällt die Beziehung unter %d, wird das Recht entzogen und deine Truppen dort kehren heim.%s" % [
				o.name, int(b.access_min_rel), int(b.access_lost_rel), ("\n❌ " + ar) if ar != "" else ""], ar != ""))
	if mn.guarantees.has(tag):
		acts.append(_btn("🛡️ Garantie beenden", func(): game.end_guarantee(me, tag); _act("", "🛡️ Garantie zurückgezogen"),
				"Du musst %s dann nicht mehr verteidigen. Kostet %d Beziehung." % [o.name, int(b.guarantee_rel)]))
	elif o.overlord == "":
		var gr: String = game.guarantee_block_reason(me, tag)
		acts.append(_btn("🛡️ Garantie %d🕊️" % int(b.guarantee_cost), func(): _act(game.guarantee(me, tag), "🛡️ Garantie ausgesprochen"),
				"Unabhängigkeit garantieren: +%d Beziehung. Wer %s den Krieg erklärt, hat dich automatisch als Gegner. So schützt du kleine Nachbarn vor deinen Rivalen. Höchstens %d Garantien.%s" % [
				int(b.guarantee_rel), o.name, int(b.max_guarantees), ("\n❌ " + gr) if gr != "" else ""], gr != ""))
	if mn.rivals.has(tag):
		acts.append(_btn("🎯 Rivalität beenden", func(): game.end_rival(me, tag); _act("", "🎯 Rivalität beendet"),
				"Kostet %d ⭐ Prestige. %s kann danach %d Jahre lang nicht wieder Rivale werden." % [int(b.rival_end_prestige), o.name, int(b.rival_cooldown_months) / 12]))
		if mn.embargoes.has(tag):
			acts.append(_btn("🚫 Embargo aufheben", func(): game.end_embargo(me, tag); _act("", "🚫 Embargo aufgehoben"),
					"Die Händler von %s dürfen wieder in deine Märkte." % o.name))
		else:
			var er: String = game.embargo_block_reason(me, tag)
			acts.append(_btn("🚫 Embargo %d🕊️" % int(b.embargo_cost), func(): _act(game.set_embargo(me, tag), "🚫 Embargo verhängt"),
					"Handelsembargo gegen den Rivalen: %s verliert %d %% Handelseinkommen, du selbst %d %%. −%d Beziehung. Endet mit der Rivalität.%s" % [
					o.name, int(float(b.embargo_trade) * 100), int(float(b.embargo_own) * 100), int(b.embargo_rel), ("\n❌ " + er) if er != "" else ""], er != ""))
	elif o.overlord == "" and not game.is_allied(me, tag):
		var rr: String = game.rival_block_reason(me, tag)
		acts.append(_btn("🎯 Rivale erklären", func(): _act(game.set_rival(me, tag), "🎯 %s ist jetzt dein Rivale" % o.name),
				"Rivalen (höchstens %d, ähnlich stark, in der Nähe): −%d Beziehung. Kriege gegen Rivalen brauchen keinen Anspruch und kosten keine Extra-AE. Gewonnene Schlachten (+%d), eroberte Provinzen (+%d) und seine Unterwerfung (+%d) bringen Machtprojektion: bis +%.1f ⚔️ im Monat, Prestige und schnelleren AE-Abbau. Sie zerfällt um %d im Jahr.%s" % [
				int(b.max_rivals), int(b.rival_rel), int(b.pp_battle), int(b.pp_province), int(b.pp_humbled), float(b.pp_mil), int(b.pp_decay_per_year), ("\n❌ " + rr) if rr != "" else ""], rr != ""))
	if o.overlord == me:
		if Subjects.can_annex(game, tag):
			var left: int = game.annex_months_left(tag)
			acts.append(_btn("📜 Annektieren %d🕊️ %d📜" % [int(game.annex_cost(tag)), int(game.annex_adm_cost(tag))], func(): _act(game.annex_vassal(me, tag), "📜 %s annektiert!" % o.name),
					("Möglich ab %s. " % game.date_string(game.month + left) if left > 0 else "") + _subject_text(tag), left > 0))
		for to in ["dominion", "appanage"]:
			if Subjects.kind(game, tag) == to or (to == "appanage" and Subjects.kind(game, tag) != "") or not Subjects.allows(game, me, to):
				continue
			var cr: String = Subjects.convert_block_reason(game, me, tag, to)
			var tt: Dictionary = Subjects.TYPES[to]
			acts.append(_btn("%s %s %d🕊️" % [tt.icon, tt.name, int(Subjects.convert_cost(game, me, to))], func(): _act(Subjects.convert_subject(game, me, tag, to), "%s %s ist jetzt %s" % [tt.icon, o.name, tt.name]),
					"Zum %s machen: %s%s" % [tt.name, _subject_help(to), ("\n❌ " + cr) if cr != "" else ""], cr != ""))
	else:
		if game.is_allied(me, tag):
			acts.append(_btn("💔 Bündnis lösen", func(): game.break_alliance(me, tag); _act("", "💔 Bündnis aufgelöst"), "Bündnis auflösen: −30 Beziehung."))
		else:
			var full: bool = game.diplo_used(me) >= game.diplo_cap(me)
			acts.append(_btn("🤝 Bündnis %d🕊️%s" % [int(game.alliance_cost(me)), " ❌" if full else ""], func(): _act(game.propose_alliance(me, tag), "🤝 Bündnis geschlossen!"),
					"Bündnis anbieten: Verbündete kämpfen in Verteidigungskriegen mit und lassen deine Armeen durch. Kosten steigen mit der Größe deines Reichs. Diplomatische Plätze: %d / %d (Bündnisse + Vasallen).%s" % [
						game.diplo_used(me), game.diplo_cap(me), "\n❌ Kapazität erschöpft: erst ein Bündnis lösen oder einen Vasallen annektieren." if full else ""], full))
		var Eco = game.Economy
		if mn.trade_pacts.has(tag):
			acts.append(_btn("✂️ Abkommen kündigen", func(): Eco.cancel_pact(game, me, tag); _act("", "✂️ Handelsabkommen gekündigt"),
					"Handelsabkommen kündigen: beide verlieren +%d %% Handelseinnahmen." % int(float(b.trade_pact_bonus) * 100)))
		else:
			var why: String = Eco.pact_block_reason(game, me, tag)
			var acc: bool = Eco.accepts_pact(game, tag, me)
			acts.append(_btn("🔗 Handel %d🕊️%s" % [int(b.trade_pact_cost), "" if acc else " ❌"], func(): _act(Eco.offer_pact(game, me, tag), "🔗 Handelsabkommen geschlossen!"),
					"Handelsabkommen: beide Reiche erhalten +%d %% Handelseinnahmen, höchstens %d Abkommen. Nimmt an ab Beziehung %d oder als Verbündeter, ohne gegenseitige Ansprüche. Krieg beendet es.%s" % [
						int(float(b.trade_pact_bonus) * 100), int(b.max_trade_pacts), int(b.trade_pact_min_rel), ("\n❌ " + why) if why != "" else ("" if acc else "\n❌ Würde derzeit ablehnen.")],
					why != ""))
		if not game.at_war(me, tag):
			acts.append(_btn("🔥 Krieg…", _confirm_war.bind(tag), "Krieg erklären"))
		if o.ae >= float(b.ae_coalition_threshold) and not o.coalition.has(me):
			acts.append(_btn("⚠️ Koalition", func(): _act(game.join_coalition(me, tag), "⚠️ Koalition beigetreten"), "Der Koalition gegen %s beitreten." % o.name))
	acts.append(_btn("🗺️ Zeigen", func(): map.focus(game.provinces[o.capital].center), "Auf der Karte zeigen"))
	if acts.size() % 2 == 1:
		acts.append(Control.new())
	side_box.add_child(_grid(acts))


func _confirm_war(tag: String) -> void:
	var me: String = game.player
	var o = game.nations[tag]
	_open_modal()
	modal_box.add_child(_lbl("🔥 Krieg gegen %s?" % nname(tag), 28))
	var joins := [o.name]
	var their_str: float = game.strength(tag)
	for t in game.defenders_for(me, tag):
		joins.append(game.nations[t].name)
		their_str += game.strength(t)
	var cb: String = game.cb_name(me, tag)
	var text := "Gegner: %s\nDeren Stärke: %.0f · Deine Stärke: %.0f" % [", ".join(joins), their_str, game.strength(me)]
	if cb == "Kolonialkrieg":
		text += "\n✅ Kriegsgrund: Kolonialkrieg. Besetzte Kolonien zählen %d-fach für den Kriegswert, kosten im Frieden %d %% weniger und bringen halbe AE. Wachsende Kolonien der Besiegten neben deinem Land gehen an dich." % [
				int(game.bal.colonial_war_weight), int(round((1.0 - float(game.bal.colonial_war_peace)) * 100.0))]
	elif cb != "":
		text += "\n✅ Kriegsgrund vorhanden (%s)." % cb
	else:
		text += "\n⚠️ Kein Kriegsgrund: kostet %d 🕊️ und +%d 😠 AE." % [int(game.bal.nocb_war_dip), int(game.bal.ae_no_cb)]
	modal_box.add_child(_lbl(text))
	modal_box.add_child(_btn("🔥 Krieg erklären", func():
		var err: String = game.declare_war(me, tag)
		_close_modal()
		_act(err, "🔥 Der Krieg hat begonnen!")
		map.refresh()))
	modal_box.add_child(_btn("Abbrechen", _close_modal))


## Sea control per sea in one war, from the player's side: our ships : theirs, green = we rule it.
func _sea_war_chips(w, att: bool) -> void:
	var sea_chips := []
	for s in game.seas:
		var sea_us: float = Naval.side_power(game, game.side_tags(w, att), s.id)
		var sea_them: float = Naval.side_power(game, game.side_tags(w, not att), s.id)
		if sea_us <= 0.0 and sea_them <= 0.0:
			continue
		var c: String = Naval.control(game, w, s.id)
		var ours: bool = c == ("att" if att else "def")
		var kind := "good" if ours else ("bad" if c != "" else "")
		sea_chips.append(_chip("⚓ %s %s:%s" % [s.name, Naval.fmt(sea_us), Naval.fmt(sea_them)],
				("Wir beherrschen %s: feindliche Überfahrten gesperrt, feindliche Küsten blockiert." if ours else ("Der Feind beherrscht %s: unsere Überfahrten sind gesperrt, unsere Küsten blockiert." if c != "" else "%s ist umkämpft: niemand hat %.1f-fache Überzahl, Überfahrten bleiben offen.")) % ([s.name] if c != "" else [s.name, float(game.bal.sea_control_ratio)]), kind))
	if not sea_chips.is_empty():
		if sea_chips.size() % 2 == 1:
			sea_chips.append(Control.new())
		side_box.add_child(_grid(sea_chips))


## Navy: fleet, mission, station, the sea war and blockades at a glance (rules in Naval).
func _panel_navy() -> void:
	var me: String = game.player
	var n = game.nations[me]
	side_title.text = "⚓ Marine"
	var lim: float = Naval.limit(game, me)
	if lim <= 0.0:
		side_box.add_child(_lbl("Dein Reich hat keine Küste: keine Flotte möglich.", 16))
		return
	side_box.add_child(CouncilScreen.strip(self, game, n, ["navy"]))
	side_box.add_child(_lbl("Schiffe beherrschen im Krieg die Meere an deinen Küsten. Mit %.1f-facher Überzahl sperrst du dem Feind die Überfahrten und blockierst seine Küsten (weniger Einkommen, schnellere Belagerungen)." % float(game.bal.sea_control_ratio), 15, Color(0.75, 0.8, 0.88)))
	var where := []
	var pres: Dictionary = Naval.presence(game, me)
	for sid in pres:
		where.append("%s %.0f" % [Naval.sea_name(game, sid), pres[sid]])
	side_box.add_child(_grid([
		_chip("⚓ %d / %d" % [int(round(n.ships)), int(lim)], "Schiffe / Flottenlimit. Das Limit wächst mit der Entwicklung deiner Küstenprovinzen und mit Häfen."),
		_chip("💰 %.1f / Mon." % Naval.upkeep(game, n), "Unterhalt der Flotte (im Frieden weniger)."),
		_chip("⚔️ Kampfwert ×%.2f" % Naval.power_mult(game, me), "Kampfkraft je Schiff: Technologie, Boni und Auftrag."),
		_chip("📍 " + ("überall" if n.fleet_sea == "" else Naval.sea_name(game, n.fleet_sea)), "Wo die Flotte kreuzt: " + (", ".join(where) if not where.is_empty() else "nirgends")),
	]))
	var c := int(Naval.ship_cost(game, me))
	var mil := int(game.bal.ship_mil)
	var r1: String = Naval.build_block_reason(game, me, 1)
	var r5: String = Naval.build_block_reason(game, me, 5)
	var acts := [
		_btn("⚓ +1 · %d💰 %d⚔️" % [c, mil], func(): _act(Naval.build_ships(game, me, 1), "⚓ Ein Schiff läuft vom Stapel"), r1 if r1 != "" else "Ein Schiff bauen.", r1 != ""),
		_btn("⚓ +5 · %d💰 %d⚔️" % [c * 5, mil * 5], func(): _act(Naval.build_ships(game, me, 5), "⚓ Fünf Schiffe laufen vom Stapel"), r5 if r5 != "" else "Fünf Schiffe bauen.", r5 != ""),
	]
	if n.ships >= 1.0:
		acts.append(_btn("➖ 1 Schiff", func(): Naval.scrap_ships(game, me, 1); _act(""), "Ein Schiff abwracken (spart Unterhalt)."))
	if acts.size() % 2 == 1:
		acts.append(Control.new())
	side_box.add_child(_grid(acts))
	# mission
	side_box.add_child(_lbl("🎯 Auftrag", 16, Color(0.7, 0.8, 0.9)))
	var ms := []
	for k in Naval.MISSIONS:
		var on: bool = Naval.mission(game, me) == k
		var mk: String = k
		var b := _btn(Naval.MISSIONS[k].name, func(): _act(Naval.set_mission(game, me, mk), ""), Naval.MISSIONS[k].tip)
		if on:
			b.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
		ms.append(b)
	if ms.size() % 2 == 1:
		ms.append(Control.new())
	side_box.add_child(_grid(ms))
	# station
	var seas_here: Array = Naval.coast_weights(game, me).keys()
	if seas_here.size() > 1:
		side_box.add_child(_lbl("📍 Station", 16, Color(0.7, 0.8, 0.9)))
		var st := []
		for sid in [""] + seas_here:
			var on: bool = n.fleet_sea == sid
			var s_id: String = sid
			var label: String = "Überall" if sid == "" else Naval.sea_name(game, sid)
			var b := _btn(label, func(): _act(Naval.station(game, me, s_id), ""),
					"Alle Schiffe auf deine Küstenmeere verteilen." if sid == "" else "Alle Schiffe in %s bündeln: dort stark, anderswo fehlen sie." % label)
			if on:
				b.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
			st.append(b)
		if st.size() % 2 == 1:
			st.append(Control.new())
		side_box.add_child(_grid(st))
	# the sea war
	for w in game.wars_of(me):
		side_box.add_child(_lbl("🔥 " + w.name, 16, Color(1, 0.8, 0.6)))
		_sea_war_chips(w, game.is_attacker(w, me))
	# blockades both ways
	var ours := []
	var theirs := []
	for pid in game.blockaded:
		var o: String = game.provinces[pid].owner
		if o == me:
			ours.append(game.provinces[pid].name)
		elif game.at_war(me, o):
			theirs.append(game.provinces[pid].name)
	if not ours.is_empty() or not theirs.is_empty():
		side_box.add_child(_grid([
			_chip("⚓ Wir blockieren %d" % theirs.size(), ", ".join(theirs) if not theirs.is_empty() else "Keine feindliche Küste blockiert.", "good" if not theirs.is_empty() else ""),
			_chip("⚓ Blockiert: %d" % ours.size(), ", ".join(ours) if not ours.is_empty() else "Keine eigene Küste blockiert.", "bad" if not ours.is_empty() else ""),
		]))
	if game.wars_of(me).is_empty():
		side_box.add_child(_lbl("Im Frieden: Handelsschutz bringt etwas Handelseinkommen, sobald ein Viertel des Flottenlimits auf See ist.", 15, Color(0.75, 0.8, 0.88)))


## A tap on open water: the sea region's panel (an own army selected for a sea order keeps waiting for a coast).
func _on_sea_tapped(sea: String) -> void:
	if game == null or not game.sea_by_id.has(sea):
		return
	if selected_army >= 0:
		return
	_open_panel("sea", sea)


## Sea region: who sails and rules here, its coasts and straits, neighbouring seas, station the fleet.
func _panel_sea(sea: String) -> void:
	var s = game.sea_by_id[sea]
	var me: String = game.player
	var n = game.nations[me]
	side_title.text = "⚓ " + str(s.name)
	var kind: String = ["Randmeer", "Meer", "Ozean"][map._sea_tier(sea)]
	side_box.add_child(_lbl("%s · %d Küstenprovinzen · %d Nachbarmeere" % [kind, s.provinces.size(), s.adj.size()], 15, Color(0.75, 0.8, 0.88)))
	# fleets in this sea
	var fleets := []
	for tag in game._fleet:
		var ships: float = float(game._fleet[tag].get(sea, 0.0))
		if ships >= 0.5 and game.nations[tag].alive:
			fleets.append([ships, tag])
	fleets.sort_custom(func(a, b): return a[0] > b[0])
	if _section("sea_fleets", "⛵ Flotten hier (%d)" % fleets.size(), true, "Schiffe kreuzen auf den Meeren an den Küsten ihres Reiches, verteilt nach Küstenentwicklung, oder gebündelt, wenn das Reich sie hier stationiert."):
		if fleets.is_empty():
			side_box.add_child(_lbl("Keine Kriegsflotte kreuzt hier.", 15, Color(0.7, 0.72, 0.76)))
		var chips := []
		for f in fleets.slice(0, 8):
			var t: String = f[1]
			var k := "good" if t == me else ("bad" if game.at_war(me, t) else "")
			chips.append(_chip("%s %d" % [nname(t), int(round(f[0]))], "%s: %d Schiffe in %s (Kampfwert ×%.2f)." % [game.nations[t].name, int(round(f[0])), s.name, Naval.power_mult(game, t)], k))
		if chips.size() % 2 == 1:
			chips.append(Control.new())
		if not chips.is_empty():
			side_box.add_child(_grid(chips))
	# the sea war
	for w in game.wars_of(me):
		var att: bool = game.is_attacker(w, me)
		var us := Naval.side_power(game, game.side_tags(w, att), sea)
		var them := Naval.side_power(game, game.side_tags(w, not att), sea)
		var c := Naval.control(game, w, sea)
		var ours: bool = c == ("att" if att else "def")
		var txt := "beherrscht von uns" if ours else ("beherrscht vom Feind" if c != "" else "umkämpft / frei")
		side_box.add_child(_chip("🔥 %s: %s (%s : %s)" % [w.name, txt, Naval.fmt(us), Naval.fmt(them)],
				"Mit %.1f-facher Überzahl beherrscht eine Seite das Meer: Überfahrten sperren, Küsten blockieren." % float(game.bal.sea_control_ratio),
				"good" if ours else ("bad" if c != "" else "")))
	# station the own fleet here
	var mine: bool = Naval.coast_weights(game, me).has(sea)
	if Naval.limit(game, me) > 0.0:
		var acts := []
		if mine and n.fleet_sea != sea:
			acts.append(_btn("📍 Flotte hier bündeln", func(): _act(Naval.station(game, me, sea), "📍 Die Flotte kreuzt jetzt in %s" % s.name),
					"Alle Schiffe in %s zusammenziehen: hier stark, an deinen anderen Küsten fehlen sie." % s.name))
		elif mine:
			acts.append(_btn("📍 Flotte verteilen", func(): _act(Naval.station(game, me, ""), "📍 Die Flotte verteilt sich auf alle Küstenmeere"),
					"Die Schiffe wieder über alle deine Küstenmeere verteilen."))
		else:
			acts.append(_btn("📍 Flotte hier bündeln", func(): pass, "", true))
			acts[-1].tooltip_text = "Keine eigene Küste an %s: deine Flotte kann hier nicht stationiert werden." % s.name
		acts.append(_btn("⚓ Marine", func(): _open_panel("navy"), "Flotte bauen, Auftrag und Station wählen."))
		side_box.add_child(_grid(acts))
	# coasts
	var coast := []
	for pid in s.provinces:
		if map.known(pid):
			coast.append(pid)
	coast.sort_custom(func(a, b): return game.provinces[a].dev > game.provinces[b].dev)
	if not coast.is_empty() and _section("sea_coast", "🏰 Küsten (%d)" % coast.size(), coast.size() <= 10, "Provinzen an diesem Meer, nach Entwicklung. Antippen öffnet die Provinz."):
		var bs := []
		for pid in coast.slice(0, 16):
			var p = game.provinces[pid]
			var mark := " ⚓" if Naval.is_blockaded(game, pid) else ""
			var pp: int = pid
			var b := _btn("%s %s%s" % [PixelEmoji.nation(p.owner, game.nations[p.owner].emoji), p.name, mark], func(): _open_province_info(pp),
					"%s (%s), Entwicklung %d%s" % [p.name, game.nations[p.owner].name, p.dev, ", blockiert" if mark != "" else ""])
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			bs.append(b)
		if bs.size() % 2 == 1:
			bs.append(Control.new())
		side_box.add_child(_grid(bs))
		if coast.size() > 16:
			side_box.add_child(_lbl("… und %d weitere" % (coast.size() - 16), 14, Color(0.7, 0.72, 0.76)))
	# straits (army crossings) in this sea
	var straits := []
	for k in game.strait_sea:
		if game.strait_sea[k] == sea:
			var ka: int = int(k) / 10000
			var kb: int = int(k) % 10000
			if map.known(ka) and map.known(kb):
				straits.append("%s ↔ %s" % [game.provinces[ka].name, game.provinces[kb].name])
	if not straits.is_empty():
		side_box.add_child(_lbl("⛵ Überfahrten: " + ", ".join(straits), 14, Color(0.75, 0.8, 0.88)))
	# neighbouring seas
	var adj := []
	for o in s.adj:
		if game.sea_by_id.has(o) and map.knows_sea(o):
			var oid: String = o
			adj.append(_btn(str(game.sea_by_id[o].name), func(): _open_panel("sea", oid), "Zum Nachbarmeer."))
	if not adj.is_empty():
		side_box.add_child(_lbl("🌍 Nachbarmeere", 16, Color(0.7, 0.8, 0.9)))
		if adj.size() % 2 == 1:
			adj.append(Control.new())
		side_box.add_child(_grid(adj))


func _panel_wars() -> void:
	var me: String = game.player
	side_title.text = "⚔️ Kriege"
	side_box.add_child(CouncilScreen.strip(self, game, game.nations[me], ["war", "army"]))
	var ws_list: Array = game.wars_of(me)
	if ws_list.is_empty():
		side_box.add_child(_lbl("Du bist im Frieden. 🕊️"))
	var st: String = game.nations[me].army_stance
	side_box.add_child(_lbl("🛡️ Armeeführung (gilt auch für neue Armeen): " + {"attack": "⚔️ Angriff", "defend": "🛡️ Abwehr", "": "✋ Manuell"}[st], 16))
	side_box.add_child(_grid([
		_btn("⚔️ Angriff", func(): _set_all_stance("attack"), "Alle Armeen kämpfen selbstständig: sie sammeln sich zum Hauptheer, greifen nur mit klarer Übermacht an und belagern."),
		_btn("🛡️ Abwehr", func(): _set_all_stance("defend"), "Alle Armeen schützen selbstständig dein und verbündetes Land."),
		_btn("✋ Manuell", func(): _set_all_stance(""), "Du gibst alle Befehle selbst.")], 3))
	var arms: Array = game.armies_of(me)
	for v in game.voyages:
		if v.army.owner == me:
			side_box.add_child(_lbl("⛵ Auf See: %.1f Reg. von %s nach %s, Landung in %d Mon." % [v.army.regs, game.provinces[v.from].name, game.provinces[v.to].name, int(v.left)], 16, Color(0.6, 0.85, 1.0)))
	if not arms.is_empty() and _section("wars_armies", "%sDeine Armeen (%d)" % [Icons.prefix("army"), arms.size()], arms.size() <= 4, "Antippen wählt die Armee aus."):
		for a in arms:
			var where: String = game.provinces[a.pid].name
			if a.target >= 0:
				where += " → " + game.provinces[a.target].name
			var b := _btn("%s %.1f Reg. · %s · %s" % [Icons.prefix("army"), a.regs, where, _stance_name(a)], _select_army.bind(a.id))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			side_box.add_child(b)
	for w in ws_list:
		var att: bool = game.is_attacker(w, me)
		var ws: float = game.warscore(w) * (1.0 if att else -1.0)
		var us := []
		var them := []
		for t in game.side_tags(w, att):
			us.append(nname(t))
		for t in game.side_tags(w, not att):
			them.append(nname(t))
		side_box.add_child(_lbl("🔥 " + w.name, 18, Color(1, 0.8, 0.6)))
		var pw := [0.0, 0.0]
		for a in game.armies:
			var side := 0 if game.side_tags(w, att).has(a.owner) else (1 if game.side_tags(w, not att).has(a.owner) else -1)
			if side >= 0:
				pw[side] += a.regs * game.combat_mult(a.owner) * game.power_factor(a)
		side_box.add_child(_grid([
			_chip("🤝 Wir: %d" % us.size(), ", ".join(us)),
			_chip("🔥 Gegner: %d" % them.size(), ", ".join(them)),
			_chip("🏆 Punkte %+d" % int(ws), "Kriegspunkte: aus Schlachten und besetzten Provinzen.", "good" if ws > 0 else ("bad" if ws < 0 else "")),
			_chip("Dauer %d Mon." % (game.month - w.start), "Kriegsdauer."),
			_chip("⚔️ %d : %d" % [int(round(pw[0])), int(round(pw[1]))],
					"Kampfkraft der Armeen, wir : Gegner. Regimenter × Kampfwert × Moral aller Armeen beider Seiten (ohne Heimvorteil, Generäle und Zufall).",
					"good" if pw[0] >= pw[1] else "bad"),
			_chip("👑 " + game.nations[game.side_tags(w, att)[0]].tag, "Kriegsführer unserer Seite: %s. Nur er verhandelt den Frieden." % game.nations[game.side_tags(w, att)[0]].name),
		]))
		_sea_war_chips(w, att)
		if game.side_tags(w, att)[0] == me:
			side_box.add_child(_btn("🕊️ Friedensverhandlung", _open_panel.bind("peace", w.id)))
		else:
			var why: String = game.leave_war_block_reason(me, w)
			var wid: int = w.id
			side_box.add_child(_btn("🏳️ Separatfrieden", func(): _act(game.leave_war(me, game.war_by_id(wid)), "🏳️ Du hast den Krieg verlassen"),
					"Du steigst aus dem Krieg aus: Waffenstillstand mit allen Gegnern, besetzte Provinzen gehen an ihre Besitzer zurück. Der Kriegsführer %s ist verärgert (−%d Beziehung).%s" % [
					game.nations[game.side_tags(w, att)[0]].name, int(game.bal.separate_peace_rel), ("\n❌ " + why) if why != "" else ""], why != ""))
	var n = game.nations[me]
	if not n.claims.is_empty() and _section("wars_claims", "🎯 Deine Ansprüche (%d)" % n.claims.size(), false):
		var names := []
		for pid in n.claims:
			names.append("%s (%s)" % [game.provinces[pid].name, game.nations[game.provinces[pid].owner].name])
		side_box.add_child(_lbl(", ".join(names), 15))


func _panel_peace(war_id: int) -> void:
	var me: String = game.player
	var w = game.war_by_id(war_id)
	if w == null:
		_open_panel("wars")
		return
	var att: bool = game.is_attacker(w, me)
	var ws: float = game.warscore(w) * (1.0 if att else -1.0)
	side_title.text = "🕊️ Frieden: " + w.name
	var cost: float = game.peace_cost(peace_selection.keys(), w)
	var dev_sel := 0
	for pid in peace_selection:
		dev_sel += game.provinces[pid].dev
	var core_cost: int = int(dev_sel * float(game.bal.core_cost_per_dev))
	var press: float = Warfare.pressure(game, w, not att)
	var gave_up: bool = Warfare.capitulated(game, w, not att)
	var budget: float = ws + press
	var foe: String = game.side_tags(w, not att)[0]
	if gave_up:
		side_box.add_child(_bb("[color=#7cd67c]🏳️ %s kapituliert: jede Forderung auf besetzte Provinzen wird angenommen.[/color]" % nname(foe), 16))
	side_box.add_child(_grid([
		_chip("🏆 Punkte %+d" % int(ws), "Kriegspunkte: aus Schlachten und besetzten Provinzen.", "good" if ws > 0 else ("bad" if ws < 0 else "")),
		_chip("🔥 Druck +%d" % int(press), "Militärischer Druck auf %s: Kriegsmüdigkeit %.1f und %d %% seines Landes besetzt. Zählt zu deinen Kriegspunkten dazu. Ab %d %% Besetzung (oder %d Punkten bei Kriegsmüdigkeit %d) kapituliert der Gegner." % [
				nname(foe), game.nations[foe].we, int(Warfare.occupied_share(game, w, not att) * 100.0), int(float(game.bal.surrender_occupied) * 100.0),
				int(game.bal.surrender_ws), int(game.bal.surrender_we)], "good" if gave_up else ""),
		_chip("📜 Forderung %d" % int(cost), "Was die ausgewählten Provinzen an Kriegspunkten kosten (verfügbar: %d)." % int(budget), "bad" if cost > budget and not gave_up else ""),
		_chip("📜 Integration %d / %d" % [core_cost, int(game.nations[me].adm)], "Die Integration der Forderung kostet so viel Verwaltungsmacht (du hast %d)." % int(game.nations[me].adm),
				"bad" if core_cost > game.nations[me].adm else ""),
		_chip("🏘️ %d Prov. · %d Entw." % [peace_selection.size(), dev_sel], "Ausgewählte Provinzen und ihre Entwicklung."),
	]))
	var cands: Array = game.demandable(w, att)
	if cands.is_empty():
		side_box.add_child(_lbl("Keine besetzten Feindprovinzen. Besetze Provinzen, um sie fordern zu können.", 16))
	# occupied provinces as toggle tiles, grouped by owner; picked ones are framed in gold
	var by_owner := {}
	for pid in cands:
		var o: String = game.provinces[pid].owner
		if not by_owner.has(o):
			by_owner[o] = []
		by_owner[o].append(pid)
	for o in by_owner:
		side_box.add_child(_lbl(nname(o), 15, Color(0.7, 0.8, 0.9)))
		var tiles := []
		for pid in by_owner[o]:
			var p = game.provinces[pid]
			var on: bool = peace_selection.has(pid)
			var tb := _btn(("✅ " if on else "") + "%s %d" % [p.name, int(game.peace_cost([pid], w))], _toggle_peace.bind(not on, pid),
					"%s: Entwicklung %d, kostet %d Kriegspunkte." % [p.name, p.dev, int(game.peace_cost([pid], w))])
			if on:
				tb.add_theme_stylebox_override("normal", UiTheme.card("gold", 6))
			tiles.append(tb)
		if tiles.size() % 2 == 1:
			tiles.append(Control.new())
		side_box.add_child(_grid(tiles))
	var acts := []
	if not cands.is_empty() and budget > 0:
		acts.append(_btn("✨ Beste Auswahl", func():
			peace_selection = {}
			for pid in game.ai.pick_demands(game, w, att, Warfare.peace_budget(game, w, att)):
				peace_selection[pid] = true
			_refresh(), "Wählt die wertvollsten Provinzen, die deine Kriegspunkte samt Druck hergeben." if not gave_up else "Wählt alle besetzten Provinzen (der Gegner kapituliert)."))
	acts.append(_btn("📜 Fordern", func():
		var ok: bool = game.offer_peace(me, w, peace_selection.keys(), true)
		_after_peace(ok), "Frieden mit den ausgewählten Provinzen anbieten. Der Gegner nimmt an, wenn die Kriegspunkte reichen."))
	var target: String = game.side_tags(w, not att)[0]
	var why: String = game.vassal_block_reason(w, att)
	if why == "" or target != me:
		acts.append(_btn("⛓️ Vasall %d" % int(game.vassal_cost(w, att)) if why == "" else "⛓️ Vasall", func():
			var ok: bool = game.offer_peace(me, w, [], true, true)
			_after_peace(ok), ("Den Gegner zum Vasallen machen (%d Kriegspunkte). Er zahlt Tribut und kämpft an deiner Seite." % int(game.vassal_cost(w, att))) if why == "" else ("❌ " + why), why != ""))
	acts.append(_btn("🏳️ Weißer Frieden", func():
		var ok: bool = game.offer_peace(me, w, [], true)
		_after_peace(ok), "Frieden ohne Forderungen: alle besetzten Provinzen gehen zurück."))
	if ws < 0:
		acts.append(_btn("🙇 Kapitulieren", func():
			var give: Array = game.ai.pick_demands(game, w, not att, -ws * 0.9)
			var ok: bool = game.offer_peace(me, w, give, false)
			if not ok:
				ok = game.offer_peace(me, w, [], true)
			_after_peace(ok), "Provinzen abtreten, um den verlorenen Krieg zu beenden."))
	if acts.size() % 2 == 1:
		acts.append(Control.new())
	side_box.add_child(_grid(acts))


func _set_all_auto(on: bool) -> void:
	_set_all_stance("attack" if on else "")


func _stance_name(a) -> String:
	if not a.auto:
		return "✋ Manuell"
	return "🛡️ Verteidigen (KI)" if a.stance == "defend" else "⚔️ Angriff (KI)"


func _set_stance(a, stance: String) -> void:
	a.auto = stance != ""
	if stance != "":
		a.stance = stance
	_refresh()


## Every army of the player, and new armies from now on.
func _set_all_stance(stance: String) -> void:
	game.nations[game.player].army_stance = stance
	for a in game.armies_of(game.player):
		a.auto = stance != ""
		if stance != "":
			a.stance = stance
	_toast({"attack": "⚔️ Alle Armeen greifen selbstständig an.", "defend": "🛡️ Alle Armeen verteidigen selbstständig.",
			"": "✋ Du führst alle Armeen selbst."}[stance])
	_refresh()


## Ships, cost and landing malus of a sea transport for army `a` (army panel tips).
func _transport_info(a) -> String:
	return "Braucht %d freie Schiffe (1 je %d Regimenter, frei: %s) und %d Gold; etwa %d Feld je Monat auf See. Bei der Landung kämpft die Armee schlechter, %d %% Moral gehen auf der Fahrt verloren. Meere, die eine feindliche Flotte beherrscht, sind gesperrt." % [
			Naval.ships_needed(game, a.regs), int(game.bal.transport_regs_per_ship), Naval.fmt(maxf(0.0, Naval.free_ships(game, a.owner))),
			int(Naval.transport_cost(game, a)), int(game.bal.transport_px_per_month / 48.0), int(float(game.bal.transport_power_loss) * 100)]


func _quick_order(a, pid: int) -> void:
	a.auto = false
	var err: String = game.move_army(a, pid)
	_act(err, "🚶 Marschbefehl nach %s" % game.provinces[pid].name if err == "" else "")
	map.refresh()


## Province panel: send every own army here (they switch to manual).
func _all_armies_to(pid: int) -> void:
	var sent := 0
	for a in game.armies_of(game.player):
		if a.pid != pid:
			a.auto = false
			if game.move_army(a, pid) == "":
				sent += 1
	_toast("🏁 %d Armeen marschieren nach %s." % [sent, game.provinces[pid].name] if sent > 0 else "Keine Armee kann dorthin.")
	map.refresh()


## Select an army from a list and center the map on it.
func _select_army(id: int) -> void:
	var a = game.army_by_id(id)
	if a == null:
		return
	map.focus(game.provinces[a.pid].center)
	_on_army_tapped(id)


func _toggle_peace(on: bool, pid: int) -> void:
	if on:
		peace_selection[pid] = true
	else:
		peace_selection.erase(pid)
	_refresh()


func _after_peace(ok: bool) -> void:
	if ok:
		_sfx("peace")
		_toast("🕊️ Frieden geschlossen!")
		_open_panel("wars")
		map.refresh()
	else:
		_toast("❌ Der Gegner lehnt ab.")
		_refresh()


func _panel_missions() -> void:
	var me: String = game.player
	side_title.text = "🎯 Missionen"
	var Prog = game.Progression
	var r: int = Prog.rank(game, me)
	var rk: String = "%s Rang: %s" % [Prog.RANKS[r].icon, Prog.RANKS[r].name]
	if r + 1 < Prog.RANKS.size():
		rk += " · nächster Rang %s: %s" % [Prog.RANKS[r + 1].name, Prog.need_text(Prog.RANKS[r + 1].need)]
	side_box.add_child(_lbl(rk, 18, Color(1, 0.85, 0.5)))
	var ms_done := 0
	for m in Prog.MILESTONES:
		if Prog.done(game, me, m.id):
			ms_done += 1
	var avail: Array = game.available_missions(me)
	var done: int = game.nations[me].missions_done.size()
	if _section("missions_open", "🎯 Missionen (%d offen, %d erfüllt)" % [avail.size(), done]):
		if avail.is_empty():
			side_box.add_child(_lbl("Keine offenen Missionen."))
		# ready missions first
		avail.sort_custom(func(a, b): return game.mission_ready(me, a) and not game.mission_ready(me, b))
		var all_open: bool = section_open.get("missions_all", false)
		for mi in avail.size():
			var m: Dictionary = avail[mi]
			var ready: bool = game.mission_ready(me, m)
			if mi >= 5 and not ready and not all_open:
				_section("missions_all", "… %d weitere Missionen" % (avail.size() - mi), false)
				break
			var pc := PanelContainer.new()
			pc.add_theme_stylebox_override("panel", UiTheme.card("good" if ready else "", 8))
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 2)
			pc.add_child(v)
			# open missions: title + conditions, the reward on hover; ready ones spell the reward out
			var t := _lbl(("✅ " if ready else "🎯 ") + m.title, 17, Color(1, 0.9, 0.6))
			t.tooltip_text = m.get("desc", "") + "\nBelohnung: " + effects_text(m.get("reward", {}))
			t.mouse_filter = Control.MOUSE_FILTER_STOP
			v.add_child(t)
			if ready:
				v.add_child(_lbl("Belohnung: " + effects_text(m.get("reward", {})), 14, Color(0.7, 0.9, 0.7)))
			else:
				v.add_child(_lbl(conditions_text(m.get("require", {})), 14, Color(0.8, 0.8, 0.85)))
			if ready:
				v.add_child(_btn("🎯 Abschließen", func(): _act(game.complete_mission(me, m.id), "🎯 Mission erfüllt!")))
			side_box.add_child(pc)
	if _section("milestones", "🏆 Meilensteine %d / %d" % [ms_done, Prog.MILESTONES.size()], false):
		for m in Prog.MILESTONES:
			var ok: bool = Prog.done(game, me, m.id)
			var l := _lbl("%s %s: %s → %s" % ["✅" if ok else "🎯", m.title, m.text, effects_text(m.reward)], 14,
					Color(0.6, 0.9, 0.6) if ok else Color(0.85, 0.85, 0.88))
			side_box.add_child(l)


func _panel_hre() -> void:
	var me: String = game.player
	side_title.text = "👑 Heiliges Römisches Reich"
	var emp: String = game.emperor
	if emp == "":
		side_box.add_child(_lbl("Der Kaiserthron ist leer."))
	else:
		var eb := _nation_btn(emp, "", _open_panel.bind("other", emp) if emp != me else _open_panel.bind("nation"), "Kaiser: ")
		eb.tooltip_text = "Der Kaiser erhält +%d 🕊️/Monat und verteidigt Reichsmitglieder gegen Angreifer von außen. Gewählt wird, wenn der Herrscher des Kaisers stirbt." % int(game.bal.emperor_dip)
		side_box.add_child(eb)
	var votes: Dictionary = game.election_votes()
	var count := {}
	for e in votes:
		count[votes[e]] = count.get(votes[e], 0) + 1
	side_box.add_child(_lbl("Kurfürsten (Flagge) → ihre Stimme jetzt:", 16, Color(0.7, 0.8, 0.9)))
	var els := []
	for e in game.current_electors():
		var v: String = votes.get(e, "")
		var b := _nation_btn(e, "", _open_panel.bind("other", e) if e != me else _open_panel.bind("nation"))
		b.tooltip_text = "%s würde %s wählen.%s" % [game.nations[e].name, game.nations[v].name if v != "" else "niemanden",
				("\nBeziehung zu dir: %d" % int(game.get_rel(me, e))) if e != me else ""]
		# elector flag (icon) → candidate flag; tags like "HAB" read as code. Names in the tooltip
		b.text = "→%s" % (PixelEmoji.nation(v) if v != "" else "–")
		b.add_theme_constant_override("icon_max_width", 36)  # room for the candidate's flag in three columns
		els.append(b)
	side_box.add_child(_grid(els, 3))
	if map.map_mode != map.MODE_HRE:
		side_box.add_child(_btn("🗺️ Reich auf der Karte zeigen", _set_map_mode.bind(map.MODE_HRE), "Kartenmodus „Reich“: Kaiser, Kurfürsten und Mitglieder."))
	var tip_votes := "Bessere Beziehungen, Bündnisse und Prestige bringen Stimmen."
	var chips := [_chip("👥 %d Mitglieder" % game.hre_members().size(), "Reichsmitglieder")]
	if game.hre.has(me):
		chips.append(_chip("👑 Du: %d / %d" % [count.get(me, 0), votes.size()], "So viele Kurfürsten würden dich jetzt wählen. " + tip_votes, "gold"))
	else:
		chips.append(_chip("👑 Kein Mitglied", "Du bist kein Reichsmitglied und kannst nicht gewählt werden."))
	_hre_reforms_box(me, chips)


## Imperial authority and the reform ladder; the player as emperor passes the next reform here.
## `chips` are the panel's status chips; the reform chips join them in one grid.
func _hre_reforms_box(me: String, chips: Array) -> void:
	var gv = game.govt
	if gv.empire_reforms().is_empty():
		side_box.add_child(_grid(chips))
		return
	var gain: float = gv.authority_gain(game)
	var nxt: Dictionary = gv.next_empire_reform(game)
	var s0: Array = gv.reform_support(game) if not nxt.is_empty() else [0, 0]
	chips.append(_chip("📜 Autorität %d (%s%.1f/J.)" % [int(game.hre_authority), "+" if gain >= 0.0 else "", gain],
			"Kaiserliche Autorität wächst mit der Zahl der Mitglieder und sinkt durch Kriege zwischen ihnen und beim Wechsel des Kaiserhauses.", "gold"))
	if not nxt.is_empty():
		chips.append(_chip("👑 Kurfürsten %d/%d" % [s0[0], s0[1]], "Kurfürsten hinter dem Kaiser. Mehr als die Hälfte ist für eine Reform nötig.", "good" if s0[0] * 2 > s0[1] else "bad"))
	# passed and locked reforms collapse into one line each (details on hover); only the next one is spelled out
	var done_tip := []
	var later_tip := []
	for r in gv.empire_reforms():
		var line := "%s: %s" % [r.name, effects_text({"mods": r.members})]
		if game.hre_reforms.has(r.id):
			done_tip.append("✅ " + line)
		elif r.id != nxt.get("id", ""):
			later_tip.append("🔒 %s (ab %d, %d Autorität)" % [line, int(r.year), int(r.cost)])
	if not done_tip.is_empty():
		chips.append(_chip("✅ %d beschlossen" % done_tip.size(), "\n".join(done_tip), "good"))
	if not later_tip.is_empty():
		chips.append(_chip("🔒 %d später" % later_tip.size(), "\n".join(later_tip)))
	if chips.size() % 2 == 1:
		chips.append(Control.new())
	side_box.add_child(_grid(chips))
	if not nxt.is_empty():
		var r: Dictionary = nxt
		var hl := _lbl("👉 %s  (ab %d, %d Autorität)" % [r.name, int(r.year), int(r.cost)], 16, Color(1, 0.9, 0.6))
		hl.tooltip_text = r.text
		hl.mouse_filter = Control.MOUSE_FILTER_STOP
		side_box.add_child(hl)
		side_box.add_child(_grid([_lbl("Alle Mitglieder:", 14, Color(0.75, 0.75, 0.75)), _lbl("Kaiser zusätzlich:", 14, Color(0.75, 0.75, 0.75)),
				TechScreen.effects_rich(r.members, 14), TechScreen.effects_rich(r.emperor, 14)]))
	if nxt.is_empty():
		return
	if me == game.emperor:
		var err: String = gv.empire_reform_block(game, me)
		side_box.add_child(_btn("👑 %s verabschieden" % nxt.name, func():
			var e2: String = gv.pass_empire_reform(game, me)
			if e2 != "":
				_toast(e2)
			_open_panel("hre", null, false), err, err != ""))
		if err != "":
			side_box.add_child(_lbl(err, 14, Color(1, 0.6, 0.5)))


func _panel_ranking() -> void:
	side_title.text = "🏆 Rangliste"
	# sort by any measure (ledger): score, development, income, army, ...
	var keys := []
	for k in Ledger.KEYS:
		var kb := _btn(Ledger.KEYS[k][0], func(): rank_key = k; _refresh(), "Sortieren nach: " + Ledger.KEYS[k][1])
		kb.add_theme_font_size_override("font_size", 14)
		kb.clip_text = true
		kb.custom_minimum_size.x = 40
		if k == rank_key:
			kb.modulate = Color(1.0, 0.9, 0.55)
		keys.append(kb)
	side_box.add_child(_grid(keys, 4))
	var tags := []
	var vals := {}
	for r in Ledger.rows(game, rank_key):
		tags.append(r[0])
		vals[r[0]] = r[1]
	var more: bool = section_open.get("rank_more", false)
	var rows := []
	for i in mini(20 if more else 10, tags.size()):
		var t: String = tags[i]
		var o = game.nations[t]
		var rival: bool = t != game.player and (game.nations[game.player].rivals.has(t) or o.rivals.has(game.player))
		var b := _nation_btn(t, " · %s%s" % [Ledger.fmt(rank_key, vals[t]), " 🎯" if rival else ""], _open_panel.bind("other", t) if t != game.player else _open_panel.bind("nation"), "%d. " % (i + 1))
		b.tooltip_text = "%s: %d Punkte · 🏘️ %d Entwicklung · 🛡️ %.0f Regimenter%s%s" % [o.name, game.score(t), o.dev_total, game.army_regs(t), " · ⛓️ Vasall" if o.overlord != "" else "", " · 🎯 Rivale" if rival else ""]
		b.clip_text = true
		if t == game.player:
			b.modulate = Color(1.0, 0.95, 0.6)
		rows.append(b)
	for b in rows:  # one per line: in two columns long names ("Osmanisches Reich") hid the score
		side_box.add_child(b)
	if tags.size() > 10:
		_section("rank_more", "Plätze 11 bis 20" if not more else "Nur die ersten 10", false)
	var mine: int = tags.find(game.player)
	if mine >= (20 if more else 10):
		side_box.add_child(_lbl("Du: Platz %d" % (mine + 1), 16))
	if game.score_history.size() >= 2 and _section("rank_chart", "📈 Verlauf der Großmächte", true,
			"Punkte der heute fünf besten Reiche und deine, Jahr für Jahr. Lücken: das Reich war in dem Jahr nicht unter den Top 8."):
		side_box.add_child(_score_chart(240))


## The advisor: everything that wants the player's attention right now, most urgent first, each with a jump
## to the place where it is handled. Kind "bad" = trouble, "good" = a reward or chance waiting, "" = a hint.
## Every entry has a stable "id" (the alert bar remembers dismissed ones by it), "why" (what is going on)
## and "todo" (what to do about it); "tip" joins both for the advisor list. "tab" = province sub-tab to open.
func _advice() -> Array:
	var me: String = game.player
	var n = game.nations[me]
	var out := []
	var add := func(id: String, text: String, why: String, todo: String, kind: String, mode: String, arg = null, tab: String = "") -> void:
		out.append({"id": id, "text": text, "why": why, "todo": todo, "tip": why + "\nWas tun: " + todo, "kind": kind, "mode": mode, "arg": arg, "tab": tab})
	# trouble
	var net: float = n.income - n.expenses + game.tribute_income(me)
	if n.gold < 0.0:
		add.call("debt", "💸 Kasse im Minus", "Unter −20 Gold ist das Reich bankrott: jeden Monat desertiert ein Regiment.",
				"Kredit aufnehmen (💰 Wirtschaft), Regimenter entlassen oder Frieden schließen.", "bad", "economy")
	elif net < 0.0:
		var left: int = int((n.gold + 20.0) / -net)
		if left <= 24:
			add.call("bankrupt", "💀 Bankrott in ca. %d Monaten" % left, "Die Bilanz ist %+.1f pro Monat. Bei −20 Gold beginnen die Truppen zu desertieren." % net,
					"Haushalt unter ⚖️ Regierung kürzen, Armee verkleinern, Kredit aufnehmen oder Handel ausbauen.", "bad", "economy")
		else:
			add.call("deficit", "📉 Monatsbilanz negativ (%+.1f)" % net, "Du gibst mehr aus, als du einnimmst. Noch reicht die Kasse für gut %d Monate." % left,
					"Haushalt unter ⚖️ Regierung prüfen oder die Armee verkleinern.", "bad", "economy")
	var worst := -1
	var worst_u := 0.0
	var restless := 0
	for pid in game.provinces_of(me):
		var u: float = game.unrest(pid)
		if u >= float(game.bal.revolt_threshold) and game.provinces[pid].suppress_months == 0:
			restless += 1
			if u > worst_u:
				worst_u = u
				worst = pid
	if worst >= 0:
		add.call("revolt", "✊ Aufstand droht: %s%s" % [game.provinces[worst].name, (" (+%d weitere)" % (restless - 1)) if restless > 1 else ""],
				"Unruhe %.1f: Rebellen können sich erheben und Provinzen besetzen." % worst_u,
				"Unterdrücken (⚔️), eine Armee hinschicken oder die Ursachen beseitigen (Tooltip der Unruhe-Kachel).", "bad", "province", worst)
	# own provinces under siege (the one closest to falling first) and provinces held by the enemy
	var sieged := -1
	var sieged_n := 0
	var occupied := []
	for pid in game.provinces_of(me):
		var sp = game.provinces[pid]
		if sp.controller != me:
			occupied.append(pid)
		elif sp.siege > 0.0:
			sieged_n += 1
			if sieged < 0 or sp.siege > game.provinces[sieged].siege:
				sieged = pid
	if sieged >= 0:
		add.call("siege", "🏰 Belagert: %s (%d %%)%s" % [game.provinces[sieged].name, int(game.provinces[sieged].siege), (" (+%d weitere)" % (sieged_n - 1)) if sieged_n > 1 else ""],
				"Feindliche Truppen belagern deine Provinz. Bei 100 % fällt sie.", "Eine Armee hinschicken bricht die Belagerung ab.", "bad", "province", sieged)
	if not occupied.is_empty():
		add.call("occupied", "🏳️ Vom Feind besetzt: %s%s" % [game.provinces[occupied[0]].name, (" (+%d weitere)" % (occupied.size() - 1)) if occupied.size() > 1 else ""],
				"Besetzte Provinzen zahlen dir nichts und zählen für den Gegner beim Kriegsziel.", "Zurückerobern, indem du sie selbst belagerst.", "bad", "province", occupied[0])
	if not n.coalition.is_empty():
		add.call("coalition", "⚠️ Koalition gegen dich (%d)" % n.coalition.size(), "Mehrere Reiche haben sich wegen deiner aggressiven Expansion verbündet und können gemeinsam angreifen.",
				"Aggressive Expansion senken: abwarten, 😠 Ruf verbessern im Nationsfenster, Diplomatie-Technologie.", "bad", "nation")
	if game.is_at_war(me) and n.manpower < 1.0:
		add.call("manpower", "👥 Keine Mannschaften", "Ohne Mannschaften füllen sich deine Regimenter nicht mehr auf.",
				"Söldner im Provinzfenster kosten Gold statt Mannschaften. 👥 Rekrutierung im Nationsfenster füllt sofort auf.", "bad", "nation")
	if game.diplo_over(me) > 0:
		add.call("diplo_cap", "🕊️ Zu viele Bündnisse", "Du hast %d Bündnisse und Vasallen bei %d Plätzen. Jeder Platz zu viel kostet Diplomatie und Prestige." % [game.diplo_used(me), game.diplo_cap(me)],
				"Ein Bündnis lösen oder mit Diplomatie-Technologie mehr Plätze schaffen.", "bad", "diplomacy")
	if n.stability < 0.0:
		add.call("stability", "⚖️ Stabilität %+d %%" % roundi(n.stability), "Negative Stabilität senkt Steuern und Mannschaften, verteuert Technik und schürt Unruhe. Zielwert: %+d." % roundi(game.Stability.target(game, n)),
				"Im Nationsfenster „⚖️ Stabilität stärken“ (📜), Kriege beenden, Schulden abbauen, Provinzen eingliedern.", "bad", "nation")
	if int(n.flags.get("rank_low", 0)) > 0:
		add.call("rank_low", "📉 Rang %s in Gefahr" % game.Progression.rank_name(game, me), "Dein Reich ist weit unter die Größe seines Rangs geschrumpft. Bleibt das so, steigt es ab (−%d Stabilität)." % int(game.bal.stab_rank_down),
				"Provinzen zurückgewinnen oder entwickeln (Grenzen im Nationsfenster unter „Rang des Reiches“).", "bad", "nation")
	# rewards waiting
	if game.Progression.can_upgrade(game, me):
		var nr: Dictionary = game.Progression.RANKS[n.rank + 1]
		add.call("rank", "%s Aufstieg zum %s möglich" % [nr.icon, nr.name], "Dein Reich erfüllt alle Bedingungen für den nächsten Rang: bessere Boni und neu %s." % game.Progression.BONUS_NAMES.get(nr.new, [nr.new])[0],
				"Im Nationsfenster unter „Rang des Reiches“ aufsteigen (%s)." % game.Progression.cost_text(nr.cost), "good", "nation")
	for m in game.available_missions(me):
		if game.mission_ready(me, m):
			add.call("mission", "🎯 Mission erfüllt", "Die Bedingungen einer Mission sind erfüllt.", "Hole dir die Belohnung ab.", "good", "missions")
			break
	for id in Formables.options(game, me):
		if Formables.block_reason(game, me, id) == "":
			add.call("formable", "👑 %s kann ausgerufen werden" % game.formable_defs[id].name, "Du erfüllst alle Bedingungen für ein neues Reich: neuer Name, Flagge, Prestige und ein dauerhafter Bonus.",
					"Im Reichsfenster unter „Reich gründen“ ausrufen.", "good", "nation")
			break
	for w in game.wars_of(me):
		var att: bool = game.is_attacker(w, me)
		if game.side_tags(w, att)[0] == me and game.warscore(w) * (1.0 if att else -1.0) >= 25.0:
			add.call("peace_" + str(w.id), "🕊️ Frieden lohnt sich: %s" % w.name, "Du hast genug Kriegspunkte, um Provinzen zu fordern. Jeder weitere Kriegsmonat erhöht die Müdigkeit.",
					"Frieden anbieten und Provinzen fordern.", "good", "peace", w.id)
	for v in game.vassals_of(me):
		if game.annex_months_left(v) == 0:
			add.call("annex_" + v, "🤝 %s kann annektiert werden" % game.nations[v].name, "Der Vasall ist lange genug treu, um eingegliedert zu werden.",
					"Im Fenster des Vasallen: Annektieren.", "good", "other", v)
	if tech_screen.can_research(game, me):
		add.call("tech", "🔬 Technologie bereit", "Du hast genug Macht für eine neue Technologie. Wer hinterherhinkt, verliert Schlachten und Einnahmen.",
				"Im 🔬 Technologiefenster erforschen.", "good", "tech")
	var gv = game.govt
	var free_adv := false
	if n.gov.advisors.size() < gv.advisor_slots(game, n):
		for a in gv.advisor_pool(game, me):
			if gv.advisor_block(game, me, a.id) == "":
				free_adv = true
				break
	if free_adv:
		add.call("advisor", "🎓 Beraterplatz frei", "Ein leerer Beraterplatz verschenkt jeden Monat Macht oder Boni.",
				"Unter ⚖️ Regierung → 🎓 Hof einen Berater einstellen.", "good", "government", null, "hof")
	elif gov_screen.can_act(game, me):
		add.call("government", "⚖️ Regierung: etwas zu tun", "Eine Reform oder eine Handelskompanie ist jetzt bezahlbar.",
				"Unter ⚖️ Regierung umsetzen.", "good", "government")
	# hints: idle resources
	var room: int = int(floor(game.force_limit(me) - game.army_regs(me) + 0.001))
	var rc: float = game.regiment_cost(me)
	if room >= 2 and n.manpower >= 2.0 and n.gold >= rc * 2.0 + 20.0 and not game.provinces_of(me).is_empty() \
			and (game.is_at_war(me) or game.army_regs(me) < game.force_limit(me) * 0.5):
		add.call("recruit", "⚔️ Truppen ausheben (%d frei)" % room,
				("Du führst Krieg und hast %d freie Plätze im Truppenlimit." if game.is_at_war(me) else "Deine Armee nutzt weniger als die Hälfte des Truppenlimits (%d Plätze frei); Nachbarn greifen schwache Reiche eher an.") % room,
				"Im Provinzfenster unter ⚔️ Armee Regimenter ausheben (%d 💰 pro Regiment)." % int(rc), "", "province", n.capital, "army")
	var Eco = game.Economy
	if not n.merchant_auto and n.merchants.size() < Eco.merchant_count(game, n):
		add.call("merchant", "🏬 Händler frei", "Ein Händler ohne Markt bringt nichts ein.", "Unter 💰 Wirtschaft → Handel in einen reichen Markt schicken.", "", "economy")
	if game.Trade.voyage_block_reason(game, me) == "":
		add.call("voyage", "🧭 Seeweg nach Indien", "Du kannst den Gewürzhandel mit Asien öffnen.", "Kap-Expedition starten: 💰 Wirtschaft → Handel → Fernhandel.", "", "economy")
	elif game.Trade.knows(game, me) and game.Trade.ship_block_reason(game, me) == "" and game.Trade.ships(game, me) < int(game.bal.east_factory_ships):
		add.call("east_ships", "⛵ Ostindienfahrer", "Mehr Schiffe im Fernhandel bringen mehr Gewürzgewinn.", "Schiffe ausrüsten und Faktoreien gründen: 💰 Wirtschaft → Handel → Fernhandel.", "", "economy")
	for k in ["adm", "dip", "mil"]:
		if float(n.get(k)) >= float(game.bal.power_cap) * 0.8:
			add.call("power_" + k, "%s Macht staut sich (%d)" % [{"adm": "📜", "dip": "🕊️", "mil": "⚔️"}[k], int(n.get(k))],
					"Ab %d fließt der Überschuss automatisch in die billigste Entwicklung, statt gezielt zu wirken." % int(game.bal.power_cap),
					"Selbst entwickeln, forschen, Berater oder die Aktionen im Nationsfenster nutzen.", "", "nation")
	var bfree: int = game.govt.budget_free(n)
	if bfree > 0:
		add.call("budget_free", "🎯 %d Budgetpunkt%s frei" % [bfree, "e" if bfree > 1 else ""], "Ungenutzte Budgetpunkte bringen nichts.",
				"Regierung → 💰 Haushalt: Punkte auf Hof, Forschung, Heer, Flotte, Bau, Verwaltung, Kirche oder Gesandte verteilen.", "", "government")
	if Colonial.can_settle(game, me):
		if Colonial.can_send_expedition(game, n) and Colonial.has_coast(game, me) and n.expedition.is_empty() and not Colonial.explore_targets(game, me).is_empty() and n.gold >= Colonial.explore_cost(game, n):
			add.call("explore", "⛵ Entdeckungsfahrt möglich", "Jenseits der bekannten Meere liegen unbekannte Länder.", "Nationsfenster → 🧭 Neue Welt: Expedition ausschicken.", "", "nation")
		if Colonial.running_colonies(game, me).size() < Colonial.colonists(game, n):
			var col := -1
			var col_v := -1e9
			for kp in n.known_nw:
				var q = game.provinces[kp]
				if q.owner != Colonial.NATIVE or q.colonist != "" or not Colonial.reachable(game, me, kp):
					continue
				var v: float = q.dev * 2.0 - q.natives
				if v > col_v:
					col_v = v
					col = kp
			if col >= 0:
				add.call("settler", "🏕 Siedler frei: %s" % game.provinces[col].name, "Ein Siedler wartet auf Arbeit.",
						"Im Provinzfenster eine Kolonie gründen (%d Gold)." % int(Colonial.colony_cost(game, me, col)), "", "province", col)
	var city_cand := -1
	var city_v := 0.0
	for pid in game.provinces_of(me):
		var cp = game.provinces[pid]
		if cp.urban or cp.urban_months > 0 or game.Urban.block_reason(game, me, pid, true) != "":
			continue
		var v: float = cp.dev + (4.0 if game.Urban.is_city_good(game, cp.good) else 0.0)
		if v > city_v:
			city_v = v
			city_cand = pid
	if city_cand >= 0 and n.gold >= game.Urban.change_cost(game, game.provinces[city_cand], true) * 2.0:
		add.call("city", "🏙️ %s könnte eine Stadt werden" % game.provinces[city_cand].name,
				"Entwickelte Provinzen mit Stadtgütern (Tuch, Wein, Salz, Metalle) bringen als Stadt mehr Steuern, Handel und einen Bauplatz.",
				"Im Provinzfenster: Stadt gründen.", "", "province", city_cand)
	if n.rivals.is_empty() and n.overlord == "" and game.year() >= int(game.bal.start_year) + 2:
		var cand := ""
		for t in game.nations_in_range(me, int(game.bal.rival_range)):
			if game.rival_block_reason(me, t) == "" and (cand == "" or game.nations[t].dev_total > game.nations[cand].dev_total):
				cand = t
		if cand != "":
			add.call("rival", "🎯 Kein Rivale gewählt", "Kriege gegen Rivalen brauchen keinen Anspruch, Siege über sie bringen Machtprojektion.",
					"Einen ähnlich starken Nachbarn zum Rivalen erklären (etwa %s)." % game.nations[cand].name, "", "other", cand)
	if not n.autobuild and not game.is_at_war(me):
		var best: Array = Eco.best_building(game, n, false)
		if not best.is_empty() and n.gold >= Eco.building_cost(game, me, best[0], best[1]) + 50.0:
			add.call("build", "🏗️ Gold für ein Gebäude", "Gold in der Kasse arbeitet nicht; Gebäude zahlen sich über Jahre aus.",
					"Bestes Angebot: %s. Oder den Autobau unter 💰 Wirtschaft einschalten." % game.provinces[best[0]].name, "", "province", best[0], "build")
	if Faith.missionaries(game, me) < int(game.bal.max_missionaries) and n.gold >= 80.0:
		for pid in game.provinces_of(me):
			if Faith.convert_block_reason(game, me, pid) == "":
				add.call("missionary", "⛪ Missionar frei: %s" % game.provinces[pid].name, "Andersgläubige Provinzen sind unruhig und zahlen weniger.",
						"Im Provinzfenster einen Missionar schicken.", "", "province", pid)
				break
	if n.we >= 4.0 and game.feast_ready_in(me) == 0 and n.gold >= game.feast_cost(me):
		add.call("feast", "👑 Hoffest möglich", "Die Kriegsmüdigkeit ist hoch (%.1f)." % n.we, "Ein Hoffest senkt sie und bringt Prestige (Nationsfenster → Großprojekte).", "", "nation")
	return out


## Beginner goals (scripts/core/first_steps.gd) on top of the advisor until every reward is claimed.
func _first_steps_box() -> void:
	var me: String = game.player
	if FirstSteps.all_claimed(game, me):
		return
	var st: Array = FirstSteps.steps(game, me)
	var got := 0
	for it in st:
		got += 1 if it.claimed else 0
	if not _section("first_steps", "🎓 Erste Schritte %d/%d" % [got, st.size()], true,
			"Kleine Ziele für den Einstieg. Jedes bringt +%d 💰 und +%d ⭐." % [int(FirstSteps.REWARD_GOLD), FirstSteps.REWARD_PRESTIGE]):
		return
	var tiles := []
	for it in st:
		if it.claimed:
			continue
		var b: Button
		if it.done:
			b = _btn("✅ " + it.text.substr(it.text.find(" ") + 1), func():
				_act(FirstSteps.claim(game, me, it.id), "🎓 +%d 💰, +%d ⭐" % [int(FirstSteps.REWARD_GOLD), FirstSteps.REWARD_PRESTIGE]),
				"Erledigt! Antippen holt die Belohnung ab (+%d 💰, +%d ⭐)." % [int(FirstSteps.REWARD_GOLD), FirstSteps.REWARD_PRESTIGE])
			b.add_theme_color_override("font_color", Color(0.6, 1.0, 0.55))
		else:
			b = _btn(it.text, _first_step_go.bind(it.id, it.mode), it.tip)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tiles.append(b)
	if tiles.size() % 2 == 1:
		tiles.append(Control.new())
	side_box.add_child(_grid(tiles))


func _first_step_go(id: String, mode: String) -> void:
	if mode == "province":
		prov_tab = {"build": "build", "army": "army"}.get(id, "info")
		_open_panel(mode, game.nations[game.player].capital)
	else:
		_open_panel(mode)


## Open the place where an advisor entry is handled (also used by the alert bar).
func advice_go(it: Dictionary) -> void:
	if it.get("tab", "") != "":
		if it.mode == "province":
			prov_tab = it.tab
		elif it.mode == "government":
			gov_screen.tab = it.tab
	_open_panel(it.mode, it.arg)


func _panel_advice() -> void:
	side_title.text = "💡 Ratgeber"
	_first_steps_box()
	var items: Array = _advice()
	if items.is_empty():
		side_box.add_child(_lbl("Alles im Griff. Nichts Dringendes zu tun. ✅", 17))
		return
	side_box.add_child(_lbl("Antippen führt dorthin, wo du es erledigst.", 14, Color(0.75, 0.75, 0.75)))
	for it in items:
		var b := _btn(it.text, advice_go.bind(it), it.tip)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if it.kind == "bad":
			b.add_theme_color_override("font_color", Color(1.0, 0.6, 0.5))
		elif it.kind == "good":
			b.add_theme_color_override("font_color", Color(0.6, 1.0, 0.55))
		side_box.add_child(b)


func _panel_log() -> void:
	side_title.text = "📜 Chronik"
	if _section("world_chronicle", "🌍 Weltgeschichte (%d)" % game.chronicle.size(), false, "Die großen Ereignisse dieser Partie: Untergänge, neue Reiche, Kaiserwahlen, Großmachtkriege, Glaubenswechsel."):
		_chronicle_rows(side_box, true, 30)
	# newest first with a small year heading; only the latest 10 entries are shown, the rest folds away
	var shown := 10
	var more: bool = section_open.get("log_more", false)
	var last_y := ""
	var k := 0
	for i in range(game.log_lines.size() - 1, -1, -1):
		if k == shown and not more:
			_section("log_more", "Ältere Einträge (%d)" % (game.log_lines.size() - shown), false)
			break
		var l: String = game.log_lines[i]
		var cut := l.find(": ")
		var date := l.substr(0, cut) if cut > 0 else ""
		var y := date.get_slice(" ", 1) if date.contains(" ") else ""
		if y != last_y:
			side_box.add_child(_lbl(y, 15, Color(0.7, 0.8, 0.9)))
			last_y = y
		side_box.add_child(_lbl("%s · %s" % [date.get_slice(" ", 0).left(3), l.substr(cut + 2) if cut > 0 else l], 15))
		k += 1
	if more:
		_section("log_more", "Nur die neuesten %d" % shown, false)


# ---------------------------------------------------------------- texts

func effects_text(e: Dictionary) -> String:
	var parts := []
	for p in effect_parts(e):
		parts.append(p[0])
	return ", ".join(parts)


## An age decision as effect parts: lasting modifiers, the one-time payment and the synergy with an earlier choice.
func _age_pick_parts(qid: String, oid: String) -> Array:
	var parts := []
	if not game.age_opt.has(oid):
		return parts
	var n = game.nations[game.player]
	var o: Dictionary = game.age_opt[oid][1]
	if n.age_picks.has(qid):  # an event changes an earlier choice
		parts.append(["⚖ Neue Weiche: %s" % o.name, 0])
	for r in UiTheme.mod_rows(Ages.option_effects(o, maxi(1, Ages.level(n, qid)), false)):
		parts.append(["%s %s" % [r[1], r[0]], 1 if r[2] else -1])
	if o.has("once") and not n.age_picks.has(qid):
		for p in effect_parts(o.once):
			parts.append([p[0] + " (einmalig)", p[1]])
	if o.has("synergy"):
		var on: bool = Ages.synergy_on(game, n, o)
		for r in UiTheme.mod_rows(o.synergy.effects):
			parts.append(["🔗 %s %s (mit „%s“%s)" % [r[1], r[0], game.age_opt[o.synergy["with"]][1].name, "" if on else ", nicht gewählt"],
					(1 if r[2] else -1) if on else 0])
	return parts


## Election option (Regime): the candidate's skills, trait and his faction's programme for the reign.
func _elect_parts(idx: int) -> Array:
	var Regime = game.Regime
	var n = game.nations[game.player]
	var opts: Array = Regime.options(n)
	if idx < 0 or idx >= opts.size():
		return []
	var c: Dictionary = opts[idx]
	var parts := []
	if c.get("incumbent", false):
		parts.append(["📜%d 🕊️%d ⚔️%d" % [n.ruler.adm, n.ruler.dip, n.ruler.mil], 0])
		parts.append(["🏛 Tradition %+d" % int(Regime.cfg(game).get("tradition_reelect", -15)), -1])
		for r in UiTheme.mod_rows(Regime.agenda_effects(game, n)):
			parts.append(["Programm bleibt: %s %s" % [r[1], r[0]], 1 if r[2] else -1])
		return parts
	parts.append(["📜%d 🕊️%d ⚔️%d" % [int(c.adm), int(c.dip), int(c.mil)], 0])
	var tr: String = str(c.get("trait", ""))
	if tr != "":
		var te: Dictionary = game.govt.trait_effects(tr)
		parts.append(["👑 " + game.govt.trait_name(tr), 1 if Tech.effect_value(te) >= 0.0 else -1])
	var first := true
	for r in UiTheme.mod_rows(Regime.faction(game, n, str(c.faction)).get("agenda", {})):
		parts.append(["%s%s %s" % ["Programm: " if first else "", r[1], r[0]], 1 if r[2] else -1])
		first = false
	return parts


## Effects as BBCode: buffs green with an up arrow, nerfs red with a down arrow, neutral grey.
func effects_bb(e: Dictionary, sep: String = "   ") -> String:
	var parts := []
	for p in effect_parts(e):
		parts.append(UiTheme.tone_bb(p[0], p[1]))
	return sep.join(parts)


## [text, tone] per effect; tone 1 = good for the player, -1 = bad, 0 = neutral.
func effect_parts(e: Dictionary) -> Array:
	var parts := []
	var icons := {"gold": "💰", "adm": "📜", "dip": "🕊️", "mil": "⚔️", "ae": "😠 AE", "prestige": "⭐", "manpower": "👥", "regs": "🛡️ Reg."}
	var sgn := func(v: float, good_if_up: bool = true) -> int:
		return 0 if is_zero_approx(v) else (1 if (v > 0) == good_if_up else -1)
	for k in e:
		var v = e[k]
		if icons.has(k):
			parts.append(["%s %+d" % [icons[k], int(v)], sgn.call(float(v), k != "ae")])
		elif k == "dev_capital":
			parts.append(["🏘️ Hauptstadt %+d" % int(v), sgn.call(float(v))])
		elif k == "dev_random":
			parts.append(["🏘️ %+d zufällige Entw." % int(v), sgn.call(float(v))])
		elif k == "relations":
			for t in v:
				if game.nations.has(t):
					parts.append(["❤️ %s %+d" % [game.nations[t].name, int(v[t])], sgn.call(float(v[t]))])
		elif k == "claim":
			var names := []
			for key in v:
				names.append(game.provinces[game.key_to_pid[key]].name)
			parts.append(["🎯 Anspruch: " + ", ".join(names), 1])
		elif k == "mods":
			for m in v:
				var lab: Array = UiTheme.label(m)
				if m in ["adm", "dip", "mil"]:
					parts.append(["%s %+d" % [lab[0], int(v[m])], sgn.call(float(v[m]))])
				else:
					parts.append(["%s %+d%%" % [lab[0], int(round(float(v[m]) * 100))], sgn.call(float(v[m]), lab[2])])
		elif k == "ruler":
			parts.append(["👑 Herrscherwerte verändert", 0])
		elif k == "estate":
			for es in v:
				var line := "⚖️ %s %+d" % [game.govt.estate_name(es), int(v[es])]
				var now = game.nations[game.player].gov.estates.get(es)
				if float(v[es]) < 0.0 and now != null:  # a loss also says where the estate ends up
					line += " (%d → %d%s)" % [roundi(now), roundi(clampf(now + float(v[es]), 0.0, 100.0)),
							", zornig" if now + float(v[es]) < float(game.govt.cfg.get("estate_angry", 30)) else ""]
				parts.append([line, sgn.call(float(v[es]))])
		elif k == "alliance":
			parts.append(["🤝 Bündnis mit " + game.nations[v].name, 1])
		elif k == "inherit":
			parts.append(["👑 Erbe: " + game.nations[v].name, 1])
		elif k == "we":
			parts.append(["😩 Kriegsmüdigkeit %+.0f" % float(v), sgn.call(float(v), false)])
		elif k == "vassal":
			parts.append(["⛓️ Vasall: " + game.nations[v].name, 1])
		elif k == "province":
			parts.append(["🏘️ Erhalte " + game.provinces[game.key_to_pid[v]].name, 1])
		elif k == "colony_grant":
			var cpid: int = Colonial.free_target(game, v if v is Array else [v])
			parts.append(["🏕 Kolonie " + (game.provinces[cpid].name if cpid >= 0 else "(Gebiet schon vergeben)") + " + Region entdeckt", 1])
		elif k == "discover":
			parts.append(["🧭 Neue Küsten werden entdeckt", 1])
		elif k == "col_exhaust":
			parts.append(["😩 Koloniale Erschöpfung %+d" % int(v), sgn.call(float(v), false)])
		elif k == "isolate":
			parts.append(["💔 %s verliert alle Verbündeten" % game.nations[v].name, 1])
		elif k == "war":
			parts.append(["🔥 Krieg gegen " + game.nations[v].name, 0])
		elif k == "build":
			var bd: Dictionary = game.buildings_def[v]
			parts.append(["%s %s +1 Stufe (gratis)" % [bd.emoji, bd.name], 1])
		elif k == "army_power":
			parts.append(["🔥 Moral der Armeen %+d%%" % int(round(float(v) * 100)), sgn.call(float(v))])
		elif k == "loan":
			parts.append(["🏦 Neuer Kredit (%d)" % int(v), 0])
		elif k == "loan_forgiven":
			parts.append(["🏦 Kredit erlassen", 1])
		elif k == "merc_ready":
			parts.append(["⚔️ Söldner sofort verfügbar", 1])
		elif k == "monument_progress":
			parts.append(["🏗️ Großprojekt %d Monate schneller" % int(v), 1])
		elif k == "feast_ready":
			parts.append(["🍷 Nächstes Hoffest sofort möglich", 1])
		elif k == "ships":
			parts.append(["⚓ Schiffe %+d" % int(v), sgn.call(float(v))])
		elif k == "age_pick":
			parts.append_array(_age_pick_parts(str(v[0]), str(v[1])))
		elif k == "elect":
			parts.append_array(_elect_parts(int(v)))
		elif k == "power_proj":
			parts.append(["🎯 Machtprojektion %+d" % int(v), sgn.call(float(v))])
		elif k == "stability":
			parts.append(["⚖️ Stabilität %+d" % int(v), sgn.call(float(v))])
		elif k == "rival_rel":
			parts.append(["❤️ Beziehungen zu Rivalen %+d" % int(v), sgn.call(float(v))])
		elif k == "spouse_rel":
			parts.append(["❤️ Verschwägerte %+d" % int(v), sgn.call(float(v))])
		elif k == "convert_random":
			parts.append(["⛪ %d Provinzen nehmen deinen Glauben an" % int(v), 1])
		elif k == "heir":
			for sk in v:
				parts.append(["👑 Erbe %s %+d" % [icons[sk], int(v[sk])], sgn.call(float(v[sk]))])
		elif k == "end_regency":
			parts.append(["🛡 Regentschaft endet", 1])
		elif k == "heir_trait" or k == "ruler_trait":
			var who := "Erbe" if k == "heir_trait" else "Herrscher"
			if str(v) == "":
				parts.append(["👑 %s verliert seine Eigenschaft" % who, 0])
			elif str(v) == "random":
				parts.append(["👑 %s: neue Eigenschaft" % who, 0])
			else:
				var val: float = game.tree.effect_value(game.govt.trait_effects(str(v)))
				parts.append(["👑 %s wird %s" % [who, game.govt.trait_name(str(v))], 1 if val > 0.0 else -1])
		elif k == "tmods":
			var yrs: int = maxi(1, roundi(int(v.get("months", 60)) / 12.0))
			for r in UiTheme.mod_rows(v.get("mods", {})):
				parts.append(["%s %s (%d J.)" % [r[1], r[0], yrs], 1 if r[2] else -1])
	return parts


func conditions_text(c: Dictionary) -> String:
	var me: String = game.player
	var lines := []
	for k in c:
		var v = c[k]
		var ok: bool = game.check_conditions(me, {k: v})
		var mark := "✅ " if ok else "❌ "
		match k:
			"owns":
				var names := []
				for key in v:
					var p = game.provinces[game.key_to_pid[key]]
					names.append(("" if p.owner == me else "✗") + p.name)
				lines.append(mark + "Besitze: " + ", ".join(names))
			"owns_any":
				var names := []
				for key in v:
					names.append(game.provinces[game.key_to_pid[key]].name)
				lines.append(mark + "Besitze eine von: " + ", ".join(names))
			"min_dev":
				lines.append(mark + "Gesamtentwicklung ≥ %d (jetzt %d)" % [int(v), game.nations[me].dev_total])
			"tech":
				for t in v:
					lines.append(mark + "%s-Technologie ≥ %d" % [{"adm": "Verwaltungs", "dip": "Diplomatie", "mil": "Militär"}[t], int(v[t])])
			"has_tech":
				lines.append(mark + "Technologie: " + game.tree.by_id[v].name)
			"estate_min":
				for e in v:
					lines.append(mark + "Zufriedenheit %s ≥ %d" % [game.govt.estate_name(e), int(v[e])])
			"estate_max":
				for e in v:
					lines.append(mark + "Zufriedenheit %s ≤ %d" % [game.govt.estate_name(e), int(v[e])])
			"law":
				for l in v:
					lines.append(mark + "%s: %s" % [game.govt.law_by_id[l].name, game.govt.law_option(l, v[l]).name])
			"allies":
				lines.append(mark + "Mindestens %d Verbündete" % int(v))
			"allied":
				lines.append(mark + "Verbündet mit " + game.nations[v].name)
			"regs":
				lines.append(mark + "Armee ≥ %d Regimenter" % int(v))
			"not_alive":
				lines.append(mark + "%s existiert nicht mehr" % game.nations[v].name)
			"at_peace":
				lines.append(mark + "Im Frieden")
			"gold_min":
				lines.append(mark + "Gold ≥ %d" % int(v))
			"year_min":
				lines.append(mark + "Ab dem Jahr %d" % int(v))
			"we_min":
				lines.append(mark + "Kriegsmüdigkeit ≥ %d" % int(v))
			"hre":
				lines.append(mark + ("Mitglied des Reiches" if v else "Nicht im Reich"))
			"emperor":
				lines.append(mark + ("Ist Kaiser" if v else "Ist nicht Kaiser"))
			"is_vassal":
				lines.append(mark + ("Ist ein Vasall" if v else "Ist unabhängig"))
			"has_vassal":
				lines.append(mark + ("Hat Vasallen" if v else "Hat keine Vasallen"))
			"unrest_min":
				lines.append(mark + "Unruhe in einer Provinz ≥ %d" % int(v))
			"building":
				for bid in v:
					var bd: Dictionary = game.buildings_def[bid]
					lines.append(mark + "%s %s: %d Stufen (jetzt %d)" % [bd.emoji, bd.name, int(v[bid]), game.Economy.building_total(game, me, bid)])
			"no_building":
				lines.append(mark + "Noch kein %s" % game.buildings_def[v].name)
			"coastal":
				lines.append(mark + ("Besitzt eine Küstenprovinz" if v else "Keine Küste"))
			"nation_flag":
				for t in v:
					lines.append(mark + "Ereignis bei %s eingetreten" % (game.nations[t].name if game.nations.has(t) else t))
			"colony_free":
				lines.append(mark + "Das Siedlungsgebiet ist noch frei")
			"colonies_min":
				lines.append(mark + "Mindestens %d Kolonien (jetzt %d)" % [int(v), Colonial.colonies_owned(game, me)])
			"region_colonies":
				for r in v:
					lines.append(mark + "Mindestens %d Kolonien in %s" % [int(v[r]), {"america": "Amerika", "africa": "Afrika", "oceania": "Ozeanien"}.get(r, r)])
			"col_exhaust_min":
				lines.append(mark + "Koloniale Erschöpfung mindestens %d" % int(v))
			"col_exhaust_max":
				lines.append(mark + "Koloniale Erschöpfung höchstens %d" % int(v))
			"knows_sea":
				lines.append(mark + "Kennt den Seeweg: " + ", ".join((v if v is Array else [v]).map(func(sea): return game.Naval.sea_name(game, sea))))
			"produces":
				lines.append(mark + "Stellt %s %s her" % [game.goods_def[v].emoji, game.goods_def[v].name])
			"goods_leader":
				lines.append(mark + ("Marktführer bei einer Ware" if v is bool else "Marktführer bei %s" % game.goods_def[v].name))
			"loans_min":
				lines.append(mark + "Mindestens %d offene Kredite" % int(v))
			"loans_max":
				lines.append(mark + "Höchstens %d offene Kredite" % int(v))
			"trade_pacts_min":
				lines.append(mark + "Mindestens %d Handelsabkommen" % int(v))
			"budget_min":
				for id in v:
					lines.append(mark + "%s mindestens „%s“" % [game.govt.budget_by_id[id].name, game.govt.budget_by_id[id].steps[int(v[id])]])
			"budget_max":
				for id in v:
					lines.append(mark + "%s höchstens „%s“" % [game.govt.budget_by_id[id].name, game.govt.budget_by_id[id].steps[int(v[id])]])
			"faith_share_max":
				lines.append(mark + "Höchstens %d%% des Landes teilen deinen Glauben" % int(float(v) * 100))
			"religion":
				lines.append(mark + "Staatsglaube: " + game.Religion.faith_name(v))
			"monument":
				lines.append(mark + "Großprojekt vollendet: " + game.monument_defs[v].name)
			"monuments_min":
				lines.append(mark + "Mindestens %d Großprojekte vollendet" % int(v))
			"monument_building":
				lines.append(mark + ("Ein Großprojekt wird gebaut" if v else "Kein Großprojekt im Bau"))
			"ships_min":
				lines.append(mark + "Flotte mindestens %d Schiffe" % int(v))
			"blockaded":
				lines.append(mark + ("Eine Provinz ist blockiert" if v else "Keine Provinz blockiert"))
			"married":
				lines.append(mark + ("Königliche Heirat besteht" if v else "Keine königliche Heirat"))
			"province_faith":
				lines.append(mark + "Eine deiner Provinzen ist %s" % game.Religion.faith_name(v).to_lower())
			"rivals_min":
				lines.append(mark + "Mindestens %d Rivalen erklärt (jetzt %d)" % [int(v), game.nations[me].rivals.size()])
			"rivaled":
				lines.append(mark + ("Jemand sieht dich als Rivalen" if v else "Niemand sieht dich als Rivalen"))
			"power_proj_min":
				lines.append(mark + "Machtprojektion ≥ %d (jetzt %d)" % [int(v), int(game.nations[me].power_proj)])
			"stability_min":
				lines.append(mark + "Stabilität mindestens %+d (jetzt %+d)" % [int(v), roundi(game.nations[me].stability)])
			"stability_max":
				lines.append(mark + "Stabilität höchstens %+d (jetzt %+d)" % [int(v), roundi(game.nations[me].stability)])
			"rank_min":
				lines.append(mark + "Rang mindestens %s" % game.Progression.RANKS[clampi(int(v), 0, 5)].name)
			"rank_max":
				lines.append(mark + "Rang höchstens %s" % game.Progression.RANKS[clampi(int(v), 0, 5)].name)
			"rival_at_war":
				lines.append(mark + ("Im Krieg mit einem Rivalen" if v else "Kein Krieg mit einem Rivalen"))
			_:
				lines.append(mark + k)
	return "\n".join(lines)

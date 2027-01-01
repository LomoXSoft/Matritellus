extends CanvasLayer
## Autoload. Controls for a touch screen (phones and tablets), as the user asked for them on 13 November 2026:
##   - a stick that appears wherever a finger lands on the left half of the screen, and follows it;
##   - the camera turned by dragging a finger that starts on the right half (not on a button);
##   - action buttons with words, not a pad's letters, and only those that do something now: "Hablar" / "Subir" /
##     whatever the prompt on screen says, "Saltar" and "Golpe" on foot; "Acelerar", "Freno" (which says "Atrás" once
##     the car has stopped: reverse), "Claxon", "Turbo" in a car, where the stick only steers;
##     "Seguir" in a conversation; "Aceptar" / "Volver" in a menu... plus "Mapa" and pause along the top.
## Each button is the engine's own TouchScreenButton (the most dependable thing on a phone) pressing the action a pad
## would press (controls.gd), so the game itself does not know the difference. It shows on a touch screen (or with
## --touch, to try it on the PC) and hides while a real pad's buttons are in use.

const STICK_R := 95.0             # how far the stick's knob travels
const DEAD := 0.18
const MENU_REPEAT := 0.32         # holding the stick over a menu moves along it at this pace
const LOOK_PER_PX := 0.0055       # radians the camera turns per pixel dragged (game.gd)
const DPAD_ARM := 62.0            # virtual D-pad button offset from centre (menus, creator, wardrobe)
const DPAD_BTN_R := 34.0
const DPAD_HIT_R := 128.0
const DPAD_REPEAT := 0.18
const DPAD_INSET := Vector2(142,142)
const FOOT_INSET := Vector2(150,160)
const JUMP_OFFSET := Vector2(-185,30)
const MAIN_R := 80.0
const SECONDARY_R := 58.0
const BLOCK_SCALE := 1.15
const BACK_CLEARANCE := FOOT_INSET - JUMP_OFFSET + Vector2.ONE * SECONDARY_R * BLOCK_SCALE
const MENU_CLEARANCES: Array[Vector2] = [
	DPAD_INSET + Vector2.ONE * DPAD_HIT_R,
	FOOT_INSET + Vector2.ONE * MAIN_R * BLOCK_SCALE,
	BACK_CLEARANCE,
]

var on := false
var _pad := preload("res://scripts/botones_tactiles.gd").new()
var _stick_id := -1               # which finger holds the stick, where it went down, and how far it is pushed
var _stick_at := Vector2.ZERO
var _stick := Vector2.ZERO
var _menu_dir := ""
var _menu_t := 0.0
var _dpad_id := -1                # fixed D-pad on the bottom-left for menus and the character creator
var _dpad_dir := ""
var _dpad_t := 0.0
var _stick_fb := false            # the stick is holding forward or back (on foot): let go of when you take the wheel
var _look_id := -1
var _look_last := Vector2.ZERO
var look_drag := Vector2.ZERO     # pixels dragged since the game last took them
var look := Vector2.ZERO          # (Controls.look_stick adds this: always zero now, the drag is taken by take_look)
var _buttons: Array = []          # {node: TouchScreenButton, label, action, held_action, centre, r, big, small}
var _context := ""
var _ctx_t := 0.0
var _nav := false
var _gas_id := -1                 # slide-to-lock accelerator while driving: drag up to the padlock and release
var _gas_pos := Vector2.ZERO
var _gas_lock := false
var _gas_arm := false
var _gas_tapped_locked := false

func _ready() -> void:
	layer = 90
	on = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touch")
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	add_child(_pad)
	for i in range(10):                      # up to ten buttons at once; what each one is changes with the moment
		var b := TouchScreenButton.new()
		b.shape = CircleShape2D.new()
		b.shape_centered = true
		b.passby_press = false
		b.pressed.connect(_pressed.bind(i))
		b.released.connect(_released.bind(i))
		add_child(b)
		_buttons.append({"node": b, "label": "", "action": "", "held_action": "", "centre": Vector2.ZERO, "r": 0.0, "big": false, "small": false})
	_show(on)

func _size() -> Vector2:
	return _pad.get_viewport_rect().size

func _game():
	return get_tree().current_scene

# ---------------- what there is to do now ----------------
## [label, action, kind] for each button there should be: kind "big" (the main one), "" (round it) or "top" (small,
## along the top edge)
func _active_menu(g):
	if g == null:
		return null
	if (g.get("coop_ui") != null and g.coop_ui.active) or (g.get("coop_lobby") != null and g.coop_lobby.active):
		return null
	var bm = g.get("_boot_menu")
	if bm != null and is_instance_valid(bm) and bm.visible:
		return bm
	var m = g.get("menu")
	if m != null and is_instance_valid(m) and m.visible:
		return m
	return null

func blocks_tap(p: Vector2) -> bool:
	return _on_button(p) or (_dpad_mode() and p.distance_to(_dpad_centre()) <= DPAD_HIT_R)

func overlaps_button(rect: Rect2) -> bool:
	for b in _buttons:
		if b.node.visible and b.centre.distance_to(b.centre.clamp(rect.position,rect.end)) < b.r * BLOCK_SCALE:
			return true
	return false

func _navigation(g) -> bool:
	if g == null or (g.get("diario") != null and g.diario.front != null):
		return false
	if _active_menu(g) != null:
		return true
	return g.get("_booted") == true and (g.get("map_open") == true or g.get("phase") in ["armario", "compra", "garaje_casa"] or
		(g.get("inventario") != null and g.inventario.open))

func _actions() -> Array:
	return [[Loc.t("tch_ok"), "m_accept", "big"], [Loc.t("tch_back"), "m_back", ""]]

func _scooter_race(g) -> bool:
	return g!=null and g.get("phase")=="paseitos" and g.maximiliano.panel.stage in ["count","run"]

# These full-screen activities take taps directly, including the first finger.
func _activity_owns_touch(g) -> bool:
	if g != null and g.get("phase") == "padel":
		return g.tenis.viuda.panel.in_menu()
	if g != null and g.get("phase") == "tenis":
		return g.tenis.panel.in_menu()
	return g != null and (g.get("phase") in ["mazo","petanca","perdices","recreo","pleita","sintrom","archivo","coartadas","rosco","descansemos","olivas","recuerdos","concierto","roscon"] or (g.get("phase")=="paseitos" and not _scooter_race(g)) or (g.get("gacha") != null and g.gacha.busy())
		or (g.get("phase") == "boxing" and g.get("boxing") != null and g.boxing.get("state") == "offer"))

func refresh_activity() -> void:
	if on:
		_cancel_contacts()
		_context_tick()

func _direct_menu(menu) -> bool:
	return (menu.get("page") == "lang_pick" or menu.get("handset") != null or menu.get("libreta") != null or menu.get("book") != null
		or menu.get("preferencias") != null or menu.get("minigames") != null
		or (menu.get("board") != null and menu.board.visible))

# A panel can take direct taps and swipes and still share the menu controls.
func _menu_buttons(menu) -> bool:
	return menu.get("handset") == null \
		and (menu.get("book") == null or not menu.book.loading)

# Keep the panel at its native scale. Only move a tap target if Back
# would intercept it. All menu panels work in local design coordinates.
func before_back(panel: Control, rect: Rect2) -> Rect2:
	if on:
		var limit := panel.get_global_transform().affine_inverse() * (_size() - BACK_CLEARANCE - Vector2.ONE * 8.0)
		if rect.end.y > limit.y and rect.position.x < limit.x:
			rect.end = Vector2(minf(rect.end.x, limit.x), rect.end.y)
	return rect

func _wanted() -> Array:
	var g = _game()
	if g == null or g.get("phase") == null:
		return []
	if g.get("inventario") != null and g.inventario.open:
		return []  # The bag handles taps and swipes directly.
	if g.get("diario") != null and g.diario.front != null:
		return []
	if (g.get("coop_ui") != null and g.coop_ui.active) or (g.get("coop_lobby") != null and g.coop_lobby.active):
		return []
	var menu = _active_menu(g)
	if menu != null:
		if menu.page == "lang_pick":
			var lang: String = g.PICK_LANGUAGES.keys()[maxi(0,menu.sel)]
			return [[Loc.raw_for("tch_ok",lang), "m_accept", "big"]]
		return _actions() if _menu_buttons(menu) else []
	if not g.get("_booted"):
		return []                                 # the loading screen: nothing to press yet
	if g.get("map_open"):
		return [[Loc.t("tch_select"), "m_accept", "big"],
			[Loc.t("tch_back" if g.get("map_marking") else "tch_close"), "m_back", ""]]
	if _activity_owns_touch(g):
		return []
	var phase: String = g.phase
	# (the epilogue: no walking buttons between its lines nor over the last picture, which goes by itself; 27 Dec 2026)
	if g.get("epilogo") != null and g.epilogo.on and g.get("dlg") == null:
		return []
	if g.get("rescate") != null and g.rescate.on and g.rescate.stage == "dial":
		return [["II","pause","top"]]
	var dr = g.get("dron")
	if dr != null and dr.on:
		return dr.touch_buttons()                 # (the drone up: Subir, Bajar, Rápido, Volver: dron.gd)
	var ia = g.get("inaug")
	if ia != null and ia.busy():
		return ia.touch_buttons()                 # (a place's opening: Cortar while the ribbon waits, nothing else)
	match phase:
		"intro", "title_in", "press", "title_out", "title":
			# the studio's logo and the title gliding in: no buttons until the main menu (the user, 13 November 2026;
			# a tap anywhere still skips the logo: intro.gd)
			return []
		"ending":
			return [[Loc.t("tch_go_on"), "m_accept", "big"]]
		"compra":
			if g.get("mostrador") != null and g.mostrador.till != null:
				return g.mostrador.till.touch_buttons()
			return []
		"garaje_casa":
			return g.garaje_casa.panel.touch_buttons()
		"creator", "armario", "muebles", "sobremesa", "taller":
			# The creator and fitting room take presses on their own controls.
			return []
		"prologue":
			return []                         # the envelope and the sheets take the taps themselves
		"flyover", "cutscene", "failed", "end":
			return [[Loc.t("tch_go_on"), "interact", "big"]]
		"paseitos":
			return [[Loc.t("tch_accel"),"forward","big"],[Loc.t("tch_brake"),"back",""],[Loc.t("handbrake_race"),"handbrake",""],["II","pause","top"]]
		"rally":
			return g.rally.touch_buttons()
		"padel":
			return g.tenis.viuda.panel.touch_buttons()
		"tenis":
			return g.tenis.panel.touch_buttons()
		"boxing":
			return [[Loc.t("box_right_hand"), "punch", "big"], [Loc.t("box_left_hand"), "box_punch_other", ""],
				[Loc.t("box_cover"), "box_guard", ""], [Loc.t("box_body" if g.boxing.touch_low else "box_high") + " ↕", "box_low_toggle", ""]]
		"tokken":
			# the arcade fighting game (tokken.gd) says its own buttons: Fuerte, Rápido, Poder, II; Elegir on the roster
			var tk = g.get("tokken")
			return tk.touch_buttons() if tk != null and tk.has_method("touch_buttons") else []
		"ladrillazo":
			# LADRILLAZO at the Recress (ladrillazo.gd): Girar, Soltar, ↺ and II; the stick on the left moves the piece
			var lz = g.get("ladrillazo")
			return lz.touch_buttons() if lz != null else []
		"canaston":
			# CANASTÓN at the Recress (canaston.gd): Tirar (held and let go), II; Jugar/Otra and Dejar la máquina
			var cn = g.get("canaston")
			return cn.touch_buttons() if cn != null else []
		"perchos":
			# a game of perchos with Felipe (perchos.gd): Tirar (or Otra), and Atrás
			var pc = g.get("perchos")
			return pc.touch_buttons() if pc != null else []
		"ajedrez":
			# (ajedrez) chess on the square: a finger picks the squares on the board itself; these are Vista, Soltar, II
			var aj = g.get("ajedrez")
			return aj.touch_buttons() if aj != null and aj.has_method("touch_buttons") else []
	var bus = g.get_node_or_null("BusEscena")
	if bus != null and bus.on:                    # (a bus scene, bus_escena.gd: Saltar once it has been seen, nothing the first time)
		return [[Loc.t("tch_bus_saltar"), "interact", "big"]] if bus.can_skip else []
	if g.get("hud_hidden") == true and menu == null and not g.get("map_open"):
		return []
	if g.get("_ask") != null or (g.get("cartas") != null and g.cartas.writing) or (g.get("padron") != null and g.padron.active):
		return []                                 # answering somebody: a finger takes an answer in the bubble itself (game.gd ask)
	if g.get("apuestas") != null and g.apuestas.futbol != null and g.apuestas.futbol.film:
		return [[Loc.t("tch_skip"), "interact", "big"]]      # (a match being filmed: straight to the result)
	if g.get("dlg") != null:
		if g.hud != null and g.hud.has_method("phone_talking") and g.hud.phone_talking() and g.hud.phone_panel.is_visible_in_tree():
			return []                      # tap the call bubble or the phone itself
		return [[Loc.t("tch_go_on"), "interact", "big"]]
	var out: Array = []
	if g.get("pool_visit")!=null and g.pool_visit.gym!=null and g.pool_visit.gym.active():
		return [[Loc.t("gym_touch_"+g.pool_visit.gym.mode),"interact","big"],[Loc.t("gym_out"),"handbrake",""],["II","pause","top"]]
	var prompt: String = _prompt_words(g)
	if _cycling(g):
		var motor: bool = g.recadera.riding.motor
		return [[Loc.t("tch_accel" if motor else "bici_pedal"), "forward", "big"], [Loc.t("tch_brake"), "back", ""],
			[Loc.t("tch_get_out"), "interact", ""], [Loc.t("bici_timbre" if g.recadera.riding.uses_bell() else "tch_horn"), "horn", ""],
			[Loc.t("tch_camera"), "cam_mode", "top"], [Loc.t("tch_map"), "map", "top"], ["II", "pause", "top"]]
	if g.get("in_car") != null:
		# At the wheel (the user, 14 November 2026): a pedal to go, the big one; the other a brake that, once the car has
		# stopped, is reverse (the game's own "back" does just that: it says which it is now); and the stick only steers.
		var c = g.in_car
		out.append([Loc.t("tch_accel"), "forward", "big"])
		var moving_on: bool = c.forward_speed() > 0.8
		out.append([(Loc.t("tch_brake")) if moving_on else (Loc.t("tch_reverse")), "back", ""])
		out.append([prompt if prompt != "" else (Loc.t("tch_get_out")), "interact", ""])
		out.append([Loc.t("tch_horn"), "horn", ""])
		if c.spec.has("turbo"):
			out.append([Loc.t("tch_turbo"), "run", ""])
		elif g.has_method("_has_autopilot") and g._has_autopilot(c):
			out.append([Loc.t("tch_pilot"), "run", ""])
		# The camera stays in its walking slot. The radio replaces the bag.
		out.append([Loc.t("tch_radio"), "radio", "top"])
		out.append([Loc.t("tch_camera"), "cam_mode", "top"])
	else:
		var cmr = g.get("camara")
		if cmr != null and cmr.on:
			return [[Loc.t("tch_aguantar"),"box_low","big"], [Loc.t("tch_jump"),"handbrake",""],
				[prompt,"interact",""] if prompt != "" else [Loc.t("motin_hit"),"punch",""],
				["Zoom +","visor_in","lens"], ["Zoom −","visor_out","lens"],
				[Loc.t("tch_close"),"cam_mode","top"], [Loc.t("visor_night"),"radio","top","night_on" if cmr.night_shot else "night_off"],
				[Loc.t("tch_bag"),"inventory","top"], [Loc.t("tch_map"),"map","top"], ["II","pause","top"]]
		if prompt != "":
			out.append([prompt, "interact", "big"])
		out.append([Loc.t("tch_jump"), "handbrake", ""])
		out.append([Loc.t("motin_hit"), "punch", ""])
		out.append([Loc.t("tch_bag"), "inventory", "top"])
		out.append([Loc.t("tch_camera"), "cam_mode", "top"])       # (behind you, or through your own eyes)
	out.append([Loc.t("tch_map"), "map", "top"])
	out.append(["II", "pause", "top"])
	return out

## what the prompt on screen offers to do, without the button's name ("(A) Hablar" -> "Hablar")
func _prompt_words(g) -> String:
	var hud = g.get("hud")
	if hud == null or hud.get("prompt_slot") == null or not hud.prompt_slot.visible:
		return ""
	var t: String = hud.prompt.get_parsed_text()
	t = t.replace("()", "").replace("( )", "").strip_edges()
	if t.begins_with("—") or t.begins_with("-"):
		t = t.substr(1).strip_edges()
	return t.replace("  ", " ")

func _cycling(g) -> bool:
	return g.get("recadera") != null and g.recadera.riding != null

func _context_tick() -> void:
	var g0 = _game()
	if _stick_fb and g0 != null and (g0.get("in_car") != null or _cycling(g0)):
		Input.action_release("forward")           # (got in with the stick pushed: it does not drive the car on its own)
		Input.action_release("back")
		_stick_fb = false
	var want := _wanted()
	var nav := _navigation(g0)
	var key := str([want, _size(), nav])
	if key == _context:
		return
	if _nav != nav:
		_cancel_contacts()
	_nav = nav
	_context = key
	var s := _size()
	var g = _game()
	# Accept and Back use the very same slots as Interact and Jump, even
	# when opening the menu in a car or while the map is up.
	var in_car: bool = not nav and g != null and g.get("in_car") != null
	var pedals := in_car or (not nav and g != null and (_cycling(g) or _scooter_race(g)))
	var main := s - (Vector2(135,320) if pedals else FOOT_INSET)
	# When driving, clear the vertical lane directly above Acelerar for the slide-to-lock padlock target.
	var arc: Array = (
		[main + JUMP_OFFSET, main + Vector2(-185, -130), main + Vector2(0, -235), main + Vector2(-185, 179)]
		if pedals else
		[main + JUMP_OFFSET, main + Vector2(-140, -135), main + Vector2(10, -200), main + Vector2(-290, -90)]
	)
	if g != null and g.get("phase")=="padel":
		# Keep both secondary shots clear of the near right corner.
		arc[0] = main+Vector2(-134,-109)
		arc[1] = main+Vector2(18,-182)
	var n_arc := 0
	var n_top := 0
	for i in range(_buttons.size()):
		var b: Dictionary = _buttons[i]
		var tsb: TouchScreenButton = b["node"]
		var next_action: String = want[i][1] if i < want.size() else ""
		if b["action"] != next_action:
			_release_button(i)
			# Reset the native finger index before moving the button to its new action.
			tsb.visible = false
		if i < want.size():
			var kind: String = want[i][2]
			b["label"] = want[i][0]
			b["icon"] = want[i][3] if want[i].size() > 3 else next_action
			b["action"] = want[i][1]
			b["big"] = kind == "big"
			b["small"] = kind in ["top","lens"]
			if kind == "big":
				b["centre"] = main
				b["r"] = MAIN_R
			elif kind == "lens":
				var radius := clampf((s.y - 340.0) / 5.0, 34.0, 50.0)
				b["centre"] = Vector2(s.x-72, 104 + radius * (1 if next_action == "visor_in" else 3.4))
				b["r"] = radius
			elif kind == "top":
				b["centre"] = Vector2(s.x - 50.0 - n_top * 82.0, 48.0)
				b["r"] = 34.0
				n_top += 1
			else:
				b["centre"] = arc[mini(n_arc, arc.size() - 1)]
				b["r"] = SECONDARY_R
				n_arc += 1
			var gas_touch: bool = in_car and b["action"] == "forward"
			(tsb.shape as CircleShape2D).radius = 0.01 if gas_touch else b["r"] * 1.12
			tsb.position = b["centre"]
			tsb.visible = on
		else:
			b["action"] = ""
			tsb.visible = false
	if _gas_idx() < 0 or (in_car and g.in_car.broken()):
		_cancel_gas()
	_pad.queue_redraw()

func _dpad_mode() -> bool:
	if not on:
		return false
	var g = _game()
	if g == null or (g.get("diario") != null and g.diario.front != null):
		return false
	if (g.get("coop_ui") != null and g.coop_ui.active) or (g.get("coop_lobby") != null and g.coop_lobby.active):
		return false
	var menu = _active_menu(g)
	if menu != null:
		return _menu_buttons(menu)
	if not g.get("_booted"):
		return false
	if g.get("padron") != null and g.padron.active:
		return false
	if g.get("cartas") != null and g.cartas.writing:
		return false
	return g.get("map_open") == true or g.get("phase") in ["creator", "compra", "garaje_casa"]

func map_cross() -> Vector2:
	if on and _dpad_id >= 0:
		match _dpad_dir:
			"m_up": return Vector2.UP
			"m_down": return Vector2.DOWN
			"m_left": return Vector2.LEFT
			"m_right": return Vector2.RIGHT
	return Vector2.ZERO

func _dpad_centre() -> Vector2:
	return Vector2(DPAD_INSET.x, _size().y - DPAD_INSET.y)

func _dpad_dir_at(p: Vector2) -> String:
	var d := p - _dpad_centre()
	if d.length() < 14.0 or d.length() > DPAD_HIT_R:
		return ""
	if absf(d.x) > absf(d.y):
		return "m_right" if d.x > 0.0 else "m_left"
	return "m_down" if d.y > 0.0 else "m_up"

func _dpad_set(dir: String) -> void:
	if dir == _dpad_dir:
		return
	if _dpad_dir != "":
		_send(_dpad_dir, false)
	_dpad_dir = dir
	if dir != "":
		_send(dir, true)
		_dpad_t = DPAD_REPEAT * 1.9

func _gas_idx() -> int:
	var g = _game()
	if not on or g == null or g.get("in_car") == null:
		return -1
	for i in range(_buttons.size()):
		var b: Dictionary = _buttons[i]
		if (b["node"] as TouchScreenButton).visible and b["action"] == "forward":
			return i
	return -1

func _gas_lock_pos() -> Vector2:
	var gi := _gas_idx()
	if gi < 0:
		return Vector2.ZERO
	return (_buttons[gi]["centre"] as Vector2) + Vector2(0.0, -124.0)

func unlock_gas() -> void:
	if not _gas_lock and _gas_id < 0:
		return
	var was_locked := _gas_lock
	_gas_lock = false
	_gas_arm = false
	if was_locked and _gas_id < 0:
		_send("forward", false)
	_pad.queue_redraw()

func is_gas_locked() -> bool:
	return _gas_lock

func _cancel_gas() -> void:
	if _gas_lock or _gas_id >= 0:
		_gas_lock = false
		_gas_id = -1
		_gas_arm = false
		_gas_tapped_locked = false
		_send("forward", false)

# ---------------- pressing ----------------
## Android's Back (the gesture, or the key) no longer quits the game (project.godot quit_on_go_back=false; the user,
## 1 Dec 2026: «Que Atrás abra la pausa en vez de cerrar el juego»): it is an Escape, as on the PC, which opens the
## pause in town, closes the map and goes back a step in a menu. (The Escape counts as a keyboard: the pad's names
## come back right after it, as a finger on the screen is named as a pad.)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
	elif on and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_cancel_contacts()

func go_back() -> void:
	for down in [true, false]:
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.physical_keycode = KEY_ESCAPE
		k.pressed = down
		Input.parse_input_event(k)
	await get_tree().process_frame
	if on and not Controls.pad:
		Controls.pad = true
		Controls.device_changed.emit()

func _send(action: String, down: bool) -> void:
	if action == "":
		return
	if action == "#tab":                    # the creator changes tab on a pad's shoulder button
		if down:
			for d in [true, false]:
				var j := InputEventJoypadButton.new()
				j.button_index = JOY_BUTTON_RIGHT_SHOULDER
				j.pressed = d
				j.device = -2
				Input.parse_input_event(j)
		return
	var e := InputEventAction.new()
	if down and _dpad_id >= 0 and action == _dpad_dir:
		e.set_meta("touch_dpad", true)  # Distinguish a tap from a stick step even after a quick release.
	e.action = action
	e.pressed = down
	e.strength = 1.0 if down else 0.0
	Input.parse_input_event(e)
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _pressed(i: int) -> void:
	Controls.pad = true
	var action: String = _buttons[i]["action"]
	if action == "forward" and _gas_idx() == i:
		_pad.queue_redraw()
		return
	if action == "back" and _gas_lock:
		unlock_gas()
	_buttons[i]["held_action"] = action
	_send(_buttons[i]["held_action"], true)
	_pad.queue_redraw()

func _release_button(i: int) -> void:
	var action: String = _buttons[i]["held_action"]
	_buttons[i]["held_action"] = ""
	if action == "forward" and _gas_lock:
		return
	_send(action, false)

func _released(i: int) -> void:
	if _buttons[i]["action"] == "forward" and (_gas_id >= 0 or _gas_lock):
		_pad.queue_redraw()
		return
	_release_button(i)
	_pad.queue_redraw()

func _on_button(p: Vector2) -> bool:
	for b in _buttons:
		if (b["node"] as TouchScreenButton).visible and p.distance_to(b["centre"]) < float(b["r"]) * BLOCK_SCALE:
			return true
	return false

func _input(e: InputEvent) -> void:
	if e is InputEventScreenDrag or (e is InputEventScreenTouch and e.pressed):
		var scene = _game()
		if scene != null and scene.get("padron") != null and scene.padron.active:
			return
		if scene != null and (scene.get("phase") in ["muebles","sobremesa","taller"] or _activity_owns_touch(scene)) and _active_menu(scene) == null:
			return
	if e is InputEventJoypadButton and e.pressed and e.device >= 0:
		if on:
			_show(false)                 # a real pad has been picked up
		return
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag):
		return
	if not on:
		if not (e is InputEventScreenTouch and e.pressed and not e.canceled):
			return                      # a late release must not switch back from a physical pad
		_show(true)
	if e is InputEventScreenTouch:
		if e.pressed and not e.canceled:
			if not _nav and _game() != null and _game().get("phase") == "prologue":
				return
			var gi := _gas_idx()
			if gi >= 0 and _gas_id < 0 and e.position.distance_to(_buttons[gi]["centre"]) <= float(_buttons[gi]["r"]) * 1.15:
				Controls.pad = true
				_gas_id = e.index
				_gas_pos = e.position
				_gas_arm = false
				if _gas_lock:
					_gas_tapped_locked = true
					_gas_lock = false
					_send("forward", false)
				else:
					_gas_tapped_locked = false
					_send("forward", true)
				_pad.queue_redraw()
				return
			if _on_button(e.position):
				if _nav:
					get_viewport().set_input_as_handled()
				return                   # (that one is the button's)
			if _dpad_mode() and e.position.distance_to(_dpad_centre()) <= DPAD_HIT_R:
				get_viewport().set_input_as_handled()
				if _dpad_id >= 0:
					return
				Controls.pad = true
				_dpad_id = e.index
				_dpad_set(_dpad_dir_at(e.position))
				_pad.queue_redraw()
				return
			var am = _active_menu(_game())
			if am != null and _direct_menu(am):
				return  # a tap or drag on the paper must not create a second stick
			if am == null:
				var ui = _game().get("hud") if _game() != null else null
				if ui != null and _game().get("map_open"):
					var mm = ui.bigmap
					if mm.control_at(e.position) != "" or mm.tab_at(e.position) >= 0 or mm.row_at(e.position) >= 0:
						return  # A press on paper must not also start a stick or a zoom gesture.
				if ui != null and ui.has_method("phone_hit") and ui.phone_hit(e.position):
					return
			if am != null and am.has_method("_row_at") and am._row_at(e.position) >= 0:
				return
			var spot := _creator_spot(e.position)
			if spot == "panel":
				return                   # (the creator's own buttons)
			if spot == "turn" and _look_id < 0:
				_look_id = e.index       # a finger on the character in the creator turns it round (game.gd)
				_look_last = e.position
			elif e.position.x < _size().x * 0.5 and _stick_id < 0:
				if _dpad_mode():
					var g = _game()
					if g != null and (g.get("phase") in ["creator", "armario"]):
						return
				_stick_id = e.index
				_stick_at = e.position
				_move_stick(e.position)
			elif e.position.x >= _size().x * 0.5 and _look_id < 0:
				_look_id = e.index
				_look_last = e.position
		else:
			if e.index == _gas_id:
				if not e.canceled and _gas_arm and not _gas_tapped_locked and _gas_idx() >= 0:
					_gas_lock = true
					_gas_id = -1
					_gas_arm = false
					_send("forward", true)
				else:
					_cancel_gas()
				_pad.queue_redraw()
				return
			if e.index == _dpad_id:
				_dpad_id = -1
				_dpad_set("")
			if e.index == _stick_id:
				_stick_id = -1
				_move_stick(_stick_at)
			if e.index == _look_id:
				_look_id = -1
				if e.canceled:
					look_drag = Vector2.ZERO
		_pad.queue_redraw()
	else:
		if e.index == _gas_id:
			_gas_pos = e.position
			if not _gas_tapped_locked:
				var gi := _gas_idx()
				var lp := _gas_lock_pos()
				_gas_arm = gi >= 0 and (_gas_pos.y <= (_buttons[gi]["centre"] as Vector2).y - 86.0 or _gas_pos.distance_to(lp) <= 52.0)
			_pad.queue_redraw()
		elif e.index == _dpad_id:
			_dpad_set(_dpad_dir_at(e.position))
			_pad.queue_redraw()
		elif e.index == _stick_id:
			_move_stick(e.position)
			_pad.queue_redraw()
		elif e.index == _look_id:
			look_drag += e.position - _look_last
			_look_last = e.position

## in the character creator (and the wardrobe, its same panel), what a finger put down here is for (hud.gd
## creator_spot): "panel", "turn" or ""
func _creator_spot(p: Vector2) -> String:
	var g = _game()
	if g != null and (g.get("phase") in ["compra","garaje_casa"] or (g.get("inventario") != null and g.inventario.open)):
		return "panel"
	if g != null and ((g.get("coop_ui") != null and g.coop_ui.active) or (g.get("coop_lobby") != null and g.coop_lobby.active)):
		return "panel"
	if g != null and g.get("cartas") != null and (g.cartas.writing or (g.get("padron") != null and g.padron.active and g.phase != "creator")):
		return "panel"                            # (a letter being written at Correa: the whole screen is its sheet, cartas.gd)
	if g != null and g.get("_ask") != null and g.get("hud") != null and g.hud.answers_spot(p):
		return "panel"                            # (the answers bubble in a talk: game.gd ask)
	if g == null or not (g.get("phase") in ["creator", "armario"]) or g.get("hud") == null:
		return ""
	return g.hud.creator_spot(p)

## the pixels dragged since last asked (game.gd turns the camera by them, once a frame; in the creator, the character)
func take_look() -> Vector2:
	var d := look_drag
	look_drag = Vector2.ZERO
	return d

## Home or a system overlay may take the fingers away without sending their releases.
## Keep the current device and button layout. A repeated pause after focus loss is harmless.
func _cancel_contacts() -> void:
	for i in range(_buttons.size()):
		var tsb: TouchScreenButton = _buttons[i]["node"]
		_release_button(i)
		if tsb.visible and tsb.is_pressed():
			tsb.visible = false          # forget the native finger as on a change of action
			tsb.visible = true
	if _stick_id >= 0:
		_stick_id = -1
		_move_stick(_stick_at)
	_dpad_id = -1
	_dpad_set("")
	_cancel_gas()
	_look_id = -1
	look_drag = Vector2.ZERO
	_pad.queue_redraw()

func _show(v: bool) -> void:
	on = v
	_pad.visible = v
	for b in _buttons:
		(b["node"] as TouchScreenButton).visible = v and b["action"] != ""
	if not v:
		_cancel_contacts()
	else:
		Controls.pad = true
		_context = ""
		_context_tick()
	Controls.device_changed.emit()

## the stick drives the four directions as a pad's left stick does, by how far it is pushed
func _move_stick(p: Vector2) -> void:
	var v := (p - _stick_at) / STICK_R
	if v.length() > 1.0 and _stick_id >= 0:      # (the stick's centre follows a finger that goes further)
		_stick_at = p - v.normalized() * STICK_R
		v = v.normalized()
	_stick = v if _stick_id >= 0 else Vector2.ZERO
	var radial := _stick if _stick.length() > DEAD else Vector2.ZERO
	var x := radial.x
	var y := radial.y
	var g = _game()
	var wheel_only: bool = g != null and not g.get("map_open") and (g.get("in_car") != null or _cycling(g) or g.phase in ["rally","paseitos"]) and _active_menu(g) == null
	for pair in [["right", maxf(x, 0.0)], ["left", maxf(-x, 0.0)], ["back", maxf(y, 0.0)], ["forward", maxf(-y, 0.0)]]:
		if wheel_only and (pair[0] == "back" or pair[0] == "forward"):
			continue                              # (at the wheel the stick only steers: the pedals are buttons, and hold those two)
		if pair[1] > 0.0:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])
	_stick_fb = not wheel_only and y != 0.0
	var dir := ""                                 # ...and steps through menus and the creator while it is held
	if _stick.length() > 0.55:
		if absf(_stick.x) > absf(_stick.y):
			dir = "m_right" if _stick.x > 0.0 else "m_left"
		else:
			dir = "m_down" if _stick.y > 0.0 else "m_up"
	if dir != _menu_dir:
		if _menu_dir != "":
			_send(_menu_dir, false)
		_menu_dir = dir
		if dir != "":
			_send(dir, true)
			_menu_t = MENU_REPEAT * 1.6

func _process(dt: float) -> void:
	if not on:
		return
	if _navigation(_game()) != _nav:
		_context_tick()
	if _dpad_dir != "":
		if not _dpad_mode():
			_dpad_id = -1
			_dpad_set("")
		else:
			_dpad_t -= dt
			if _dpad_t <= 0.0:
				_dpad_t = DPAD_REPEAT
				_send(_dpad_dir, true)
	if _dpad_mode() and _stick_id >= 0:
		var g = _game()
		if g != null and (g.get("phase") in ["creator", "armario"]):
			_stick_id = -1
			_move_stick(_stick_at)
	if _gas_lock:
		if _gas_idx() < 0:
			unlock_gas()
		elif not Input.is_action_pressed("forward"):
			Input.action_press("forward")
	if _menu_dir != "":
		_menu_t -= dt
		if _menu_t <= 0.0:
			_menu_t = MENU_REPEAT
			_send(_menu_dir, true)
	_ctx_t -= dt
	if _ctx_t <= 0.0:
		_ctx_t = 0.12
		_context_tick()
	# (Optimización, 10 Dec 2026: drawn again only when something it shows has changed -- redrawn every frame, its
	# smoothed circles and outlined words halved the frames of a phone's processor on foot)
	var sig := _pad_state().hash()
	if sig != _pad_sig or PAD_ALWAYS:
		_pad_sig = sig
		_pad.queue_redraw()

var _pad_sig := 0
static var PAD_ALWAYS: bool = OS.get_cmdline_user_args().has("--pad-siempre")      # (as before: every frame)

func _pilot_on() -> bool:
	var g = _game()
	return g != null and g.get("in_car") != null and g.get("autopilot") != null

## everything _draw_pad shows, as one array: when it changes, the pad is drawn again
func _pad_state() -> Array:
	var s: Array = [on, _stick_id, _stick_at, _stick, _dpad_mode(), _dpad_dir, _gas_idx(), _gas_lock, _gas_id, _gas_arm,
		_gas_tapped_locked, _pad.size, _pilot_on()]
	if s[4]:
		s.append(_dpad_centre())
	if _gas_id >= 0:
		s.append(_gas_lock_pos())
	for b in _buttons:
		var tsb: TouchScreenButton = b["node"]
		if tsb.visible:
			s.append_array([b["centre"], b["r"], b["label"], b.get("icon"), b["big"], b["small"], tsb.is_pressed()])
		else:
			s.append(false)
	return s

func _draw_lock(c: Vector2, closed: bool, ink: Color) -> void:
	var shackle := Vector2(c.x, c.y - 3.5)
	if closed:
		_pad.draw_arc(shackle, 5.5, PI, TAU, 16, ink, 2.2, true)
		_pad.draw_line(shackle + Vector2(-5.5, 0.0), shackle + Vector2(-5.5, 3.5), ink, 2.2, true)
		_pad.draw_line(shackle + Vector2(5.5, 0.0), shackle + Vector2(5.5, 3.5), ink, 2.2, true)
	else:
		_pad.draw_arc(shackle + Vector2(-1.5, -1.5), 5.5, PI * 0.9, PI * 1.9, 16, ink, 2.2, true)
		_pad.draw_line(shackle + Vector2(-7.0, -1.5), shackle + Vector2(-7.0, 3.5), ink, 2.2, true)
	_pad.draw_rect(Rect2(c.x - 7.5, c.y - 0.5, 15.0, 11.5), ink, true)

func _draw_pad() -> void:
	if not on:
		return
	if _stick_id >= 0:                            # the stick, only while a finger holds it
		_pad.disc(_stick_at, STICK_R + 22.0, Color(_pad.DEEP, 0.18), Color(_pad.CREAM, 0.66))
		_pad.disc(_stick_at + _stick * STICK_R, 44.0, Color(_pad.CREAM, 0.80), _pad.DEEP)
	if _dpad_mode():
		var dc := _dpad_centre()
		_pad.disc(dc, 108.0, Color(_pad.DEEP, 0.18), Color(_pad.CREAM, 0.66))
		for entry in [
			["m_up", Vector2.UP, [Vector2(0, -10), Vector2(-9, 7), Vector2(9, 7)]],
			["m_down", Vector2.DOWN, [Vector2(0, 10), Vector2(-9, -7), Vector2(9, -7)]],
			["m_left", Vector2.LEFT, [Vector2(-10, 0), Vector2(7, -9), Vector2(7, 9)]],
			["m_right", Vector2.RIGHT, [Vector2(10, 0), Vector2(-7, -9), Vector2(-7, 9)]],
		]:
			var bc := dc + (entry[1] as Vector2) * DPAD_ARM
			var hit := _dpad_dir == String(entry[0])
			var tri_col := _pad.DEEP if hit else _pad.CREAM
			_pad.disc(bc, DPAD_BTN_R, _pad.CREAM if hit else Color(_pad.DEEP, 0.82), Color(_pad.CREAM, 0.88))
			var pts := PackedVector2Array()
			for v in (entry[2] as Array):
				pts.append(bc + (v as Vector2))
			_pad.draw_colored_polygon(pts, tri_col)
	var gi := _gas_idx()
	for i in range(_buttons.size()):
		var b: Dictionary = _buttons[i]
		var tsb: TouchScreenButton = b["node"]
		if not tsb.visible:
			continue
		var c: Vector2 = b["centre"]
		var r: float = b["r"]
		var is_gas := i == gi
		var held := tsb.is_pressed() or (is_gas and (_gas_id >= 0 or _gas_lock))
		var latched: bool = (is_gas and _gas_lock) or (b.action == "run" and _pilot_on())
		_pad.button(b.get("icon",b.action), b.label, c, r, b.big, b.small, held, latched)
		if is_gas and _gas_lock:
			_draw_lock(c + Vector2(0.0, -r * 0.52), true, _pad.DEEP)
	if gi >= 0 and _gas_id >= 0 and not _gas_tapped_locked:
		var gc: Vector2 = _buttons[gi]["centre"]
		var lp := _gas_lock_pos()
		var lr := 34.0 if _gas_arm else 28.0
		_pad.draw_line(gc + Vector2(0.0, -float(_buttons[gi]["r"]) - 4.0), lp + Vector2(0.0, lr + 4.0), Color(1, 1, 1, 0.65), 2.5, true)
		_pad.disc(lp, lr, Color("d8edc1") if _gas_arm else _pad.CREAM, _pad.DEEP)
		_draw_lock(lp + Vector2(0.0, 2.0), _gas_arm, _pad.DEEP)

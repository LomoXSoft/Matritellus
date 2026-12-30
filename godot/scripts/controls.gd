extends Node
## Autoload. Every input in the game goes through named actions defined here, so keys can be reassigned
## and a gamepad works everywhere. Keyboard bindings are stored by Settings.

## the actions the player can reassign, in the order the settings screen lists them
const REBINDABLE := ["forward", "back", "left", "right", "interact", "run", "handbrake", "horn", "radio", "cam_mode", "map", "inventory", "pause", "box_punch_other", "box_low"]
const DEFAULT_KEYS := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D, "interact": KEY_E, "run": KEY_SHIFT,
	"handbrake": KEY_SPACE, "horn": KEY_H, "radio": KEY_R, "cam_mode": KEY_V, "map": KEY_M, "inventory": KEY_I, "pause": KEY_P, "box_punch_other": KEY_F, "box_low": KEY_CTRL}

var keys: Dictionary = DEFAULT_KEYS.duplicate()

## Which device was touched last. Everything on screen that names a button asks glyph() what to call it, and
## device_changed tells whoever is showing such text to write it again.
signal device_changed
var pad := false
# Plain labels use the same physical button ids as the illustrated prompts.
const XB_LABELS := {"a":"A", "b":"B", "x":"X", "y":"Y", "lb":"LB", "rb":"RB", "lt":"LT", "rt":"RT", "start":"Start", "back":"Back", "rs":"RS"}
const PS_LABELS := {"a":"×", "b":"○", "x":"□", "y":"△", "lb":"L1", "rb":"R1", "lt":"L2", "rt":"R2", "start":"Options", "back":"Share", "rs":"R ↔"}
var _last_pad := 0
var _token: RegEx

## The left stick in menus, boards and lists, as steps: one when it is pushed, then, held, one after STICK_FIRST and
## every STICK_EVERY after that, like a key held down. (The user, 17 Nov 2026, with a Steam Controller: "no puede mover
## el joystick un poco, en menús y en ajedrez se mueve a toda velocidad sin parar" -- every movement of the stick was
## taken for another press.) It comes as the actions m_* and ui_* (the stick is bound to neither); walking and driving
## read the stick as it is, as before.
const STICK_ON := 0.55          # pushed this far it is a step...
const STICK_OFF := 0.35         # ...and it is let go below this
const STICK_FIRST := 0.4
const STICK_EVERY := 0.13
var _stick_dir := ""
var _stick_t := 0.0
var _stick_dev := 0
var menu_stick_on := true

func _stick(e: InputEventJoypadMotion) -> void:
	if split_mode and not menu_stick_on:
		if _stick_dir != "":
			_send(_stick_dir, false)
			_stick_dir = ""
		return
	if e.axis != JOY_AXIS_LEFT_X and e.axis != JOY_AXIS_LEFT_Y:
		return
	var v := Vector2(Input.get_joy_axis(e.device, JOY_AXIS_LEFT_X), Input.get_joy_axis(e.device, JOY_AXIS_LEFT_Y))
	if e.axis == JOY_AXIS_LEFT_X:
		v.x = e.axis_value
	else:
		v.y = e.axis_value
	if _stick_dir != "" and e.device != _stick_dev and v.length() < STICK_ON:
		return
	_stick_dev = e.device
	var dir := _stick_dir
	if v.length() < STICK_OFF:
		dir = ""
	elif v.length() > STICK_ON or _stick_dir == "":
		if v.length() > STICK_ON:
			dir = ("right" if v.x > 0.0 else "left") if absf(v.x) > absf(v.y) else ("down" if v.y > 0.0 else "up")
	if dir == _stick_dir:
		return
	if _stick_dir != "":
		_send(_stick_dir, false)
	_stick_dir = dir
	if dir != "":
		_send(dir, true)
		_stick_t = STICK_FIRST

func _send(dir: String, on: bool) -> void:
	for prefix in ["m_", "ui_"]:
		var a := InputEventAction.new()
		a.action = prefix + dir
		a.pressed = on
		a.strength = 1.0 if on else 0.0
		a.device = _stick_dev
		Input.parse_input_event(a)

func _process(delta: float) -> void:
	if _stick_dir == "":
		return
	_stick_t -= delta
	if _stick_t <= 0.0:
		_stick_t = STICK_EVERY
		_send(_stick_dir, true)                  # (another step, as a key held down repeats)

var last_input_dev := 99   # 99 = keyboard+mouse, >= 0 = joypad device index

func _input(e: InputEvent) -> void:
	if e is InputEventJoypadMotion:
		_stick(e)
	var is_pad_btn: bool = e is InputEventJoypadButton and e.pressed
	var is_pad_axis: bool = e is InputEventJoypadMotion and absf(e.axis_value) > 0.5
	var previous_pad := active_pad()
	var is_kb_mouse: bool = (e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed)
	if is_kb_mouse:
		last_input_dev = 99
	elif is_pad_btn or is_pad_axis:
		last_input_dev = e.device
		_last_pad = e.device
	var now := pad
	if split_mode:
		if split_p1_pad == 99:
			if is_kb_mouse:
				now = false
			elif e is InputEventScreenTouch:
				now = true
		elif split_p1_pad >= 0 and split_p1_pad < 90:
			now = true
	else:
		if is_pad_btn or is_pad_axis or e is InputEventScreenTouch or e is InputEventAction:
			now = true                          # (the buttons drawn on a touch screen are named as a pad's)
		elif is_kb_mouse:
			now = false
	if now != pad or (now and previous_pad != active_pad()):
		pad = now
		device_changed.emit()

func _kb_glyph(action: String) -> String:
	match action:
		"ok":
			return Loc.t("key_enter")
		"esc":
			return "ESC"
		"punch":
			return Loc.t("key_click")
		"drag":
			return Loc.t("key_drag")
		"tab_prev", "tab_next":
			return "Tab"
		"m_up": return "↑"
		"m_down": return "↓"
		"m_left": return "←"
		"m_right": return "→"
	return key_name(action) if keys.has(action) else action

func _split_kb_glyph(action: String) -> String:
	match action:
		"interact", "ok":
			return Loc.t("key_enter")
		"punch":
			return "K"
		"handbrake":
			return "L"
		"run":
			return "U"
		"horn":
			return "J"
		"forward":
			return "↑"
		"back":
			return "↓"
		"left":
			return "←"
		"right":
			return "→"
	return _kb_glyph(action)

func glyph_for(action: String, dev: int) -> String:
	if dev >= 0 and dev < 90:
		return _pad_glyph(action, dev)
	if dev == -1:
		return _split_kb_glyph(action)
	return _kb_glyph(action)

## what the button for this action is called on whatever is in the player's hands
func glyph(action: String) -> String:
	if Touch.on:                            # (on a touch screen the button itself says what it does: no pad letters)
		return ""
	if pad:
		return _pad_glyph(action, active_pad())
	return _kb_glyph(action)

## The pictures of the buttons (tools/make_botones.py): a key of the keyboard, the mouse, or a pad's button, whichever
## is in the player's hands (the user, 13 November 2026: icons, not the names written out). A PlayStation pad gets its
## own shapes; any other pad (the Steam Machine's, a Steam Deck, an Xbox one) the A B X Y kind.
const ICONS := "res://assets/botones/"
const PAD_ICONS := {"interact": "a", "punch": "x", "box_punch_other": "y", "box_low": "lb", "run": "rb", "handbrake": "b", "horn": "y", "inventory": "y", "radio": "dpad_right", "cam_mode": "dpad_left",
	"map": "back", "pause": "start", "ok": "a", "esc": "b", "forward": "ls", "back": "ls", "left": "ls", "right": "ls",
	"tab_prev": "lb", "tab_next": "rb", "turn_left": "lt", "turn_right": "rt", "col_prev": "lt", "col_next": "rt", "accel": "rt", "brake": "lt", "look": "rs",
	"random": "y", "m_up": "dpad_up", "m_down": "dpad_down", "m_left": "dpad_left", "m_right": "dpad_right"}
const PS_ICONS := {"a": "cross", "b": "circle", "x": "square", "y": "triangle", "lb": "l1", "rb": "r1", "lt": "l2", "rt": "r2",
	"back": "share", "start": "options"}
const ICON_H := 26                       # how tall they are drawn in a line of text of the usual size (18)

func playstation_dev(dev := 0) -> bool:
	if dev < 0 or dev >= 90:
		return false
	var name := Input.get_joy_name(dev).to_lower()
	if name.contains("playstation") or name.contains("dualsense") or name.contains("dualshock") or name.contains("ps4") or name.contains("ps5") or name.contains("sony"):
		return true
	# Some Sony devices only report “Wireless Controller”. Only query a live device.
	return name.contains("wireless controller") and dev in Input.get_connected_joypads() and Input.get_joy_guid(dev).substr(8, 4).to_lower() == "4c05"

func active_pad() -> int:
	if split_mode and split_p1_pad >= 0 and split_p1_pad < 90:
		return split_p1_pad
	return _last_pad

func playstation() -> bool:
	return playstation_dev(active_pad())

func pad_label(button: String) -> String:
	return (PS_LABELS if playstation() else XB_LABELS).get(button, button)

## Plain text with fixed pad shortcuts, including the settings page on keyboard.
func pad_text(value: String, dev := -1) -> String:
	return value.format(PS_LABELS if playstation_dev(active_pad() if dev == -1 else dev) else XB_LABELS)

func _pad_glyph(action: String, dev: int) -> String:
	match action:
		"forward": return Loc.t("key_stick") + " ↑"
		"back": return Loc.t("key_stick") + " ↓"
		"left": return Loc.t("key_stick") + " ←"
		"right": return Loc.t("key_stick") + " →"
		"radio": return Loc.t("key_dpad") + " →"
		"cam_mode": return Loc.t("key_dpad") + " ←"
	var button: String = PAD_ICONS.get(action, action)
	if playstation_dev(dev):
		return PS_LABELS.get(button, button)
	var label: String = XB_LABELS.get(button, button)
	return "(" + label + ")" if button in ["a", "b", "x", "y"] else label

func movement_keys() -> String:
	var names := PackedStringArray()
	for action in ["forward", "left", "back", "right"]:
		names.append(_kb_glyph(action))
	return " ".join(names)

func device_label(dev: int) -> String:
	if dev == 99:
		return Loc.t("coop_lobby_dev_kb")
	if dev == -1:
		return Loc.t("coop_lobby_dev_kb2")
	var jn := Input.get_joy_name(dev).strip_edges()
	if jn != "":
		if jn.length() > 22:
			jn = jn.substr(0, 21) + "…"
		return "%s (%s)" % [Loc.t("coop_lobby_dev_pad") % (dev + 1), jn]
	return Loc.t("coop_lobby_dev_pad") % (dev + 1)

func _kb_icon_path(key: String) -> String:
	if key == "":
		return ""
	var stem := ICONS + "kb_" + key
	for path in [stem + ".png", stem + "_" + Loc.lang + ".png", stem + "_" + Loc.base() + ".png"]:
		if ResourceLoader.exists(path):
			return path
	return ""

func _pad_icon_path(action: String, dev := 0) -> String:
	var b: String = PAD_ICONS.get(action, "")
	if b == "":
		return ""
	if playstation_dev(dev) and PS_ICONS.has(b):
		return ICONS + "ps_" + PS_ICONS[b] + ".png"
	return ICONS + "xb_" + b + ".png"

func icon_for(action: String, dev: int) -> String:
	if dev >= 0 and dev < 90:
		return _pad_icon_path(action, dev)
	if dev == -1:
		var skey := ""
		match action:
			"interact", "ok":
				skey = "Enter"
			"punch":
				skey = "K"
			"handbrake":
				skey = "L"
			"run":
				skey = "U"
			"horn":
				skey = "J"
			"forward":
				skey = "Up"
			"back":
				skey = "Down"
			"left":
				skey = "Left"
			"right":
				skey = "Right"
		if skey != "":
			return _kb_icon_path(skey)
	var key := ""
	match action:
		"ok":
			key = "Enter"
		"esc":
			key = "Escape"
		"punch":
			return ICONS + "mouse_left.png"
		"box_punch_other":
			if keys[action] == DEFAULT_KEYS[action]:
				return ICONS + "mouse_right.png"
			key = OS.get_keycode_string(keys[action])
		"drag":
			return ICONS + "mouse_drag.png"
		"tab_prev", "tab_next":
			key = "Tab"
		"random":
			key = "R"
		"col_prev":
			key = "Z"
		"col_next":
			key = "X"
		"turn_left":
			key = "Q"
		"turn_right":
			key = "E"
		"m_up":
			key = "Up"
		"m_down":
			key = "Down"
		"m_left":
			key = "Left"
		"m_right":
			key = "Right"
		_:
			if keys.has(action):
				key = OS.get_keycode_string(keys[action])
	return _kb_icon_path(key)

## the picture of the button for an action, on whatever is in the player's hands ("" if there is none: the name is
## written out then, as before)
func icon(action: String) -> String:
	if Touch.on:
		return ""
	if pad:
		return _pad_icon_path(action, active_pad())
	return icon_for(action, 99)

func icon_bb_for(action: String, dev: int, h := ICON_H) -> String:
	var path := icon_for(action, dev)
	return "[img height=%d]%s[/img]" % [h, path] if path != "" else glyph_for(action, dev)

## the button as a picture in a line of rich text, `h` pixels tall (or its name, if there is no picture)
func icon_bb(action: String, h := ICON_H) -> String:
	var path := icon(action)
	return "[img height=%d]%s[/img]" % [h, path] if path != "" else glyph(action)

func fill_for(text: String, dev: int, plain := false, h := ICON_H) -> String:
	if not text.contains("<"):
		return text
	if _token == null:
		_token = RegEx.create_from_string("<([a-z_]+)>")
	var out := text
	for m in _token.search_all(text):
		var a := m.get_string(1)
		out = out.replace(m.get_string(0), glyph_for(a, dev) if plain else icon_bb_for(a, dev, h))
	return out

## writes the buttons into a text: "<interact> Hablar" becomes the picture of E, or of (A), then "Hablar". For rich
## text (RichTextLabel with bbcode on); `plain` writes the names out instead, for a plain Label.
func fill(text: String, plain := false) -> String:
	if not text.contains("<"):
		return text
	if _token == null:
		_token = RegEx.create_from_string("<([a-z_]+)>")
	var out := text
	for m in _token.search_all(text):
		var a := m.get_string(1)
		out = out.replace(m.get_string(0), glyph(a) if plain else icon_bb(a))
	if Touch.on:
		out = out.replace("() ", "").replace("()", "").replace("  ", " ").strip_edges()
	return out

var split_mode := false
var split_count := 2
var split_p1_pad := -1   # -1 = any pad (normal); 0..N = specific pad for P1; 99 = keyboard+mouse only for P1
var split_p2_pad := -1   # -1 = keyboard arrows for P2; 0..N = specific pad for P2; 99 = full WASD kb; -2 = unassigned
var split_extra_pads: Array = []   # [slot2_dev, slot3_dev, slot4_dev]
var split_assigned_devs: Array = []

func _sync_split_pad_flag() -> void:
	if not split_mode:
		return
	var want_pad := split_p1_pad >= 0 and split_p1_pad < 90
	if pad != want_pad:
		pad = want_pad
		device_changed.emit()

func refresh_split_devices() -> void:
	if not split_mode:
		split_p1_pad = -1
		split_p2_pad = -1
		split_extra_pads = []
		return
	if not split_assigned_devs.is_empty():
		split_count = clampi(split_assigned_devs.size(), 2, 4)
		split_p1_pad = int(split_assigned_devs[0])
		split_extra_pads = []
		for i in range(1, split_count):
			split_extra_pads.append(int(split_assigned_devs[i]))
		split_p2_pad = int(split_extra_pads[0]) if not split_extra_pads.is_empty() else -1
		_sync_split_pad_flag()
		return
	var pads := Input.get_connected_joypads()
	var extra_n := maxi(1, split_count - 1)
	split_extra_pads = []
	if pads.size() >= split_count:
		split_p1_pad = int(pads[0])
		for i in range(extra_n):
			split_extra_pads.append(int(pads[i + 1]))
	elif pads.size() > 0:
		split_p1_pad = 99
		for i in range(extra_n):
			split_extra_pads.append(int(pads[i]) if i < pads.size() else -2)
	else:
		split_p1_pad = 99
		split_extra_pads.append(-1)
		for _i in range(1, extra_n):
			split_extra_pads.append(-2)
	split_p2_pad = int(split_extra_pads[0]) if not split_extra_pads.is_empty() else -1
	_sync_split_pad_flag()

func set_split_mode(on: bool, count := 2, assigned_devs: Array = []) -> void:
	split_mode = on
	if on:
		split_assigned_devs = assigned_devs.duplicate()
		split_count = clampi(assigned_devs.size() if not assigned_devs.is_empty() else count, 2, 4)
	else:
		split_assigned_devs = []
		split_count = 2
		menu_stick_on = true
	refresh_split_devices()
	build()

func _ready() -> void:
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		_last_pad = pads[0]
	Input.joy_connection_changed.connect(_joy_changed)
	build()

func _joy_changed(id: int, connected: bool) -> void:
	var previous := active_pad()
	var pads := Input.get_connected_joypads()
	if connected and pads.size() == 1:
		_last_pad = id
	elif not connected and id == _last_pad:
		_last_pad = 0 if pads.is_empty() else pads[0]
	if split_mode and split_assigned_devs.is_empty():
		refresh_split_devices()
		build()
	if not split_mode and not connected and pads.is_empty() and not Touch.on:
		pad = false
	if previous != active_pad() or id == active_pad():
		device_changed.emit()

func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

func _pad(button: int, dev := -1) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.device = dev
	return e

func _axis(axis: int, dir: float, dev := -1) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = dir
	e.device = dev
	return e

func _bind(action: String, events: Array) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action, 0.3)
	for e in events:
		InputMap.action_add_event(action, e)

func _split_events(kb_events: Array, pad_events: Array, p1_pad_only: bool, p1_kb_only: bool) -> Array:
	if p1_pad_only:
		return pad_events
	if p1_kb_only:
		return kb_events
	var out: Array = kb_events.duplicate()
	out.append_array(pad_events)
	return out

## (re)creates every action from the current key bindings
func build() -> void:
	var p1d := split_p1_pad if split_mode else -1
	var p1_pad_only: bool = split_mode and p1d >= 0 and p1d < 90
	var p1_kb_only: bool = split_mode and p1d == 99
	# --- in the world ---
	if split_mode:
		_bind("forward", _split_events([_key(keys["forward"])], [_axis(JOY_AXIS_LEFT_Y, -1.0, p1d)], p1_pad_only, p1_kb_only))
		_bind("back", _split_events([_key(keys["back"])], [_axis(JOY_AXIS_LEFT_Y, 1.0, p1d)], p1_pad_only, p1_kb_only))
		_bind("cam_left", [])
		_bind("cam_right", [])
	else:
		_bind("forward", [_key(keys["forward"]), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0, p1d)])
		_bind("back", [_key(keys["back"]), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0, p1d)])
		_bind("cam_left", [_key(KEY_LEFT)])
		_bind("cam_right", [_key(KEY_RIGHT)])
	_bind("left", _split_events([_key(keys["left"])], [_axis(JOY_AXIS_LEFT_X, -1.0, p1d)], p1_pad_only, p1_kb_only))
	_bind("right", _split_events([_key(keys["right"])], [_axis(JOY_AXIS_LEFT_X, 1.0, p1d)], p1_pad_only, p1_kb_only))
	_bind("accel", _split_events([], [_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0, p1d)], p1_pad_only, p1_kb_only))               # triggers drive the car
	_bind("brake", _split_events([], [_axis(JOY_AXIS_TRIGGER_LEFT, 1.0, p1d)], p1_pad_only, p1_kb_only))
	_bind("interact", _split_events([_key(keys["interact"])], [_pad(JOY_BUTTON_A, p1d)], p1_pad_only, p1_kb_only))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	_bind("punch", _split_events([click], [_pad(JOY_BUTTON_X, p1d)], p1_pad_only, p1_kb_only))
	var other_click := InputEventMouseButton.new()
	other_click.button_index = MOUSE_BUTTON_RIGHT
	_bind("box_punch_other", _split_events([other_click, _key(keys["box_punch_other"])], [_pad(JOY_BUTTON_Y, p1d)], p1_pad_only, p1_kb_only))
	_bind("box_low", _split_events([_key(keys["box_low"])], [_pad(JOY_BUTTON_LEFT_SHOULDER, p1d)], p1_pad_only, p1_kb_only))
	_bind("box_low_toggle", [])               # finger switches height, keyboard/pad hold their modifier
	_bind("box_guard", [])                    # independent of the back action released by the touch stick
	_bind("run", _split_events([_key(keys["run"])], [_pad(JOY_BUTTON_RIGHT_SHOULDER, p1d)], p1_pad_only, p1_kb_only))
	_bind("handbrake", _split_events([_key(keys["handbrake"])], [_pad(JOY_BUTTON_B, p1d)], p1_pad_only, p1_kb_only))
	_bind("horn", _split_events([_key(keys["horn"])], [_pad(JOY_BUTTON_Y, p1d)], p1_pad_only, p1_kb_only))
	_bind("visor_in", _split_events([_key(KEY_KP_ADD)], [_pad(JOY_BUTTON_DPAD_UP, p1d)], p1_pad_only, p1_kb_only))
	_bind("visor_out", _split_events([_key(KEY_KP_SUBTRACT)], [_pad(JOY_BUTTON_DPAD_DOWN, p1d)], p1_pad_only, p1_kb_only))
	_bind("radio", _split_events([_key(keys["radio"])], [_pad(JOY_BUTTON_DPAD_RIGHT, p1d)], p1_pad_only, p1_kb_only))
	_bind("cam_mode", _split_events([_key(keys["cam_mode"])], [_pad(JOY_BUTTON_DPAD_LEFT, p1d), _pad(JOY_BUTTON_RIGHT_STICK, p1d)], p1_pad_only, p1_kb_only))
	_bind("map", _split_events([_key(keys["map"]), _key(KEY_TAB)], [_pad(JOY_BUTTON_BACK, p1d)], p1_pad_only, p1_kb_only))
	_bind("inventory", _split_events([_key(keys["inventory"])], [_pad(JOY_BUTTON_Y, p1d)], p1_pad_only, p1_kb_only))
	_bind("pause", [_key(KEY_ESCAPE), _pad(JOY_BUTTON_START, p1d)] if p1_pad_only else _split_events([_key(keys["pause"]), _key(KEY_ESCAPE)], [_pad(JOY_BUTTON_START, p1d)], false, p1_kb_only))
	# --- in menus (fixed) ---
	# (the stick is not bound to these: it comes as steps, see _stick below)
	_bind("m_up", [_key(KEY_UP), _key(KEY_W), _pad(JOY_BUTTON_DPAD_UP)])
	_bind("m_down", [_key(KEY_DOWN), _key(KEY_S), _pad(JOY_BUTTON_DPAD_DOWN)])
	_bind("m_left", [_key(KEY_LEFT), _pad(JOY_BUTTON_DPAD_LEFT)])
	_bind("m_right", [_key(KEY_RIGHT), _pad(JOY_BUTTON_DPAD_RIGHT)])
	for ui in ["ui_up", "ui_down", "ui_left", "ui_right"]:       # (nor to Godot's own, which move the focus of buttons)
		if InputMap.has_action(ui):
			for ev in InputMap.action_get_events(ui):
				if ev is InputEventJoypadMotion:
					InputMap.action_erase_event(ui, ev)
	_bind("m_accept", [_key(KEY_ENTER), _key(KEY_KP_ENTER), _key(KEY_SPACE), _pad(JOY_BUTTON_A)])
	_bind("m_back", [_key(KEY_ESCAPE), _key(KEY_BACKSPACE), _pad(JOY_BUTTON_B)])

# Translate labels, never the physical binding or the resource filename.
const KEY_NAMES := {
	KEY_SPACE: "vg_space", KEY_ENTER: "key_enter", KEY_KP_ENTER: "key_enter",
	KEY_SHIFT: "key_shift", KEY_BACKSPACE: "key_backspace", KEY_DELETE: "key_delete",
	KEY_CAPSLOCK: "key_caps", KEY_HOME: "key_home", KEY_END: "key_end",
	KEY_PAGEUP: "key_pgup", KEY_PAGEDOWN: "key_pgdown", KEY_INSERT: "key_insert",
	KEY_PRINT: "key_print", KEY_PAUSE: "key_pause", KEY_NUMLOCK: "key_numlock",
	KEY_SCROLLLOCK: "key_scrolllock"
}

func key_name(action: String) -> String:
	var code: int = keys[action]
	if KEY_NAMES.has(code):
		return Loc.t(KEY_NAMES[code])
	match code:
		KEY_UP: return "↑"
		KEY_DOWN: return "↓"
		KEY_LEFT: return "←"
		KEY_RIGHT: return "→"
		KEY_ESCAPE: return "Esc"
	return OS.get_keycode_string(code)

func rebind(action: String, keycode: int) -> void:
	for other in keys:                      # a key can only do one thing: whoever had it swaps with us
		if other != action and keys[other] == keycode:
			keys[other] = keys[action]
	keys[action] = keycode
	build()
	device_changed.emit()

func reset() -> void:
	keys = DEFAULT_KEYS.duplicate()
	build()
	device_changed.emit()

func load_keys(saved) -> void:
	if saved is Dictionary:
		for a in REBINDABLE:
			if saved.has(a):
				var code := int(saved[a])
				var previous = keys.find_key(code)
				if previous != null:
					keys[previous] = keys[a]      # older settings may already use F or Ctrl
				keys[a] = code
	build()

func look_stick_dev(dev: int) -> Vector2:
	if dev < 0 or dev >= 90:
		return Vector2.ZERO
	var v := Vector2(Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X), Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y))
	return v if v.length() > 0.2 else Vector2.ZERO

## the right stick, for looking around (x = right, y = down), with a dead zone
func look_stick() -> Vector2:
	var v := look_stick_dev(split_p1_pad) if split_mode else Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	v += Touch.look                         # (a finger dragged on the right of a touch screen: touch.gd)
	return v if v.length() > 0.2 else Vector2.ZERO

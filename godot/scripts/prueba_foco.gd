extends RefCounted
## --selftest --foco. Real touches in viewport coordinates, including a finger
## Android cancels and the releases that may never arrive after going Home.

class Logo extends "res://scripts/intro.gd":
	# Keep the full-screen Control and real input/fade paths without playing the movie.
	func _ready() -> void:
		layer = 40
		var bg := ColorRect.new()
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)

var vp: Viewport

func _tap(id: int, p: Vector2, down: bool, cancel := false) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.index = id
	e.pressed = down
	e.canceled = cancel
	vp.push_input(e, true)
	Input.flush_buffered_events()

func _drag(id: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = p
	vp.push_input(e, true)
	Input.flush_buffered_events()

func run(t) -> void:
	var g = t.g
	vp = g.get_viewport()
	var was := Touch.on
	Touch._show(true)
	await t._frames(2)
	var down := Touch._dpad_centre() + Vector2.DOWN * Touch.DPAD_ARM
	_tap(1, down, true)
	var held := Touch._dpad_dir == "m_down" and Input.is_action_pressed("m_down")
	Touch.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await t._frames(2)
	t._check(held and Touch.on and Touch._dpad_id < 0 and Touch._dpad_dir.is_empty() and not Input.is_action_pressed("m_down"),
		"focus loss releases the menu direction without hiding the touch pad")
	g.menu.close()
	g.phase = "intro"
	Touch._context_tick()
	var logo := Logo.new()
	g.add_child(logo)
	var left := Vector2(220, 280)
	# The expanded viewport can put x=720 on the walking half of an ultrawide screen.
	var right := Vector2(vp.get_visible_rect().size.x * 0.65, 260)
	_tap(1, left, true)
	t._check(not logo._done and Touch._stick_id < 0, "an early tap on the logo neither skips it nor starts the stick")
	_tap(1, left, false)
	logo._t = 0.3
	_tap(2, right, false, true)
	t._check(not logo._done, "a cancelled touch does not skip the logo")
	_tap(2, right, true)
	t._check(logo._done and Touch._look_id < 0 and not g.menu.visible,
		"a fresh tap after 250 ms skips the logo without turning the camera or opening a menu")
	_tap(2, right, false)
	logo.queue_free()
	await t._frames(2)
	g.phase = "free"
	g.set_time(11.0)
	g.set_rain(false, 1e9)
	g.hud.play_ui.visible = true
	Touch._context_tick()
	_tap(1, left, true)
	_drag(1, left + Vector2(0, -85))
	_tap(2, right, true)
	_drag(2, right + Vector2(36, 0))
	held = Input.is_action_pressed("forward") and Touch.look_drag.x > 0.0
	Touch.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	t._check(held and Touch._stick_id < 0 and Touch._stick == Vector2.ZERO and Touch._look_id < 0 and Touch.take_look() == Vector2.ZERO
		and not Input.is_action_pressed("forward") and Touch._menu_dir.is_empty(),
		"losing the window clears walking, stick repeat and unconsumed camera drag together")
	g._enter_car(g.paca_car)
	await t._frames(3)
	Touch._context_tick()
	var gi := Touch._gas_idx()
	var brake := Vector2.ZERO
	for b in Touch._buttons:
		if b["action"] == "back" and b["node"].visible:
			brake = b["centre"]
	t._check(gi >= 0 and brake != Vector2.ZERO, "the two pedals are available")
	if gi >= 0 and brake != Vector2.ZERO:
		var gas: Vector2 = Touch._buttons[gi]["centre"]
		var lock_at := Touch._gas_lock_pos()
		_tap(1, left, true)
		_drag(1, left + Vector2(80, 0))
		_tap(2, gas, true)
		_drag(2, lock_at)
		held = Touch._gas_arm and Input.is_action_pressed("forward")
		_tap(2, lock_at, false, true)
		t._check(held and not Touch.is_gas_locked() and not Input.is_action_pressed("forward") and Input.is_action_pressed("right"),
			"cancelling an armed accelerator cannot engage its lock and leaves the other finger steering")
		_tap(1, left, false)
		_tap(2, gas, true)
		_drag(2, lock_at)
		_tap(2, lock_at, false)
		held = Touch.is_gas_locked() and Input.is_action_pressed("forward")
		Touch.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		Touch.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		await t._frames(3)
		t._check(held and not Touch.is_gas_locked() and not Input.is_action_pressed("forward") and Touch.on,
			"Home clears a locked accelerator even if no finger is down and focus loss follows")
		_tap(3, brake, true)
		held = Input.is_action_pressed("back")
		Touch.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		var released := not Input.is_action_pressed("back")
		_tap(4, brake, true)
		t._check(held and released and Input.is_action_pressed("back"),
			"the brake accepts a new finger after focus loss without waiting for the old finger")
		_tap(4, brake, false)
		_tap(2, gas, true)
		_drag(2, lock_at)
		Touch.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		_tap(2, lock_at, false)
		t._check(Touch._gas_id < 0 and not Touch._gas_arm and not Touch.is_gas_locked() and not Input.is_action_pressed("forward"),
			"a late release of the interrupted slide cannot restart the accelerator")
	g._exit_car()
	Touch._show(was)

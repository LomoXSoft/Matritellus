extends CanvasLayer
## The drone: a key item to fly the camera free over the map, to find from the air what is wrong at street level.
## The user, 12 Dec 2026: «Me gustaría tener un modo Dron para poder ver el mapa desde el aire y encontrar problemas que
## no veo a pie de calle. Se podría poner un NPC por aquí más o menos que te dé el objeto clave dron y que al activarlo
## desde el inventario puedas usar la cámara para volar libre por el mapa? Al pulsar B o el equivalente se devolvería la
## vista al jugador. De momento no quiero señalarlo en el juego para los jugadores, solo para mí. Pero si lo encuentran
## pues bienvenido sea».
##
## The giver: «El del dron», a placeholder (name and look are mine, not approved), standing at the garage of the corner
## house of the Calle de Zaragoza with its Travesía (zaragoza_60, the user's picture: «5 Tr.ª Zaragoza»). Nothing points
## to him: no mark, no arrow, not on the Vecinos map (mapa_vistas NOT_NEIGHBOURS), not in the Agenda (not in
## GachaS.FIGURES), no mission. The first talk gives the drone (stats "dron"); after that he chats.
##
## Flying (the drone up: `on`): the player stands still where they were (game.gd frozen), the HUD hides, and the camera
## goes where you fly it -- through walls too, to look inside what is wrong.
##   - move: the stick / WASD, along where you look; look: the mouse / the right stick / a finger;
##   - up: interact (E, A) or the right trigger; down: box_low (Ctrl, LB) or the left trigger;
##   - quicker: run (Shift, RB); the wheel sets the speed;
##   - back to the player: handbrake (B, Space) -- or m_back (Backspace) --; a phone has its own buttons (touch_buttons).
## Over the picture: the height, where you are, and the street and point under the cross in the middle (to report it:
## F12 still writes a bug report).

const ComunidadS = preload("res://scripts/comunidad.gd")

const GIVER_SPOT := Vector2(-36.25, -281.9)    # before the garage of zaragoza_60, by the corner with the Travesía
const GIVER_H := -2.0                          # (facing the street)
const LOOK := {
	"top": 3, "shirt": 0x4a5563, "skin": 0xe2b48c, "hair": 0x3a2a1e, "hair_style": 15, "brows": 1, "face": 0,
	"hat": "cap", "hat_color": 0x1b1b1f, "emblem": 0xd8d8d8, "shoe_type": 0, "shoes": 0x2a2a2a, "build": 1.0,
}
const SPEED := 14.0                            # m/s, flat
const CLIMB := 9.0                             # m/s, up and down
const FAST := 3.5                              # how much quicker with run
const TOP := 450.0                             # no higher than this over the ground
const EDGE := 4000.0                           # nor further out than this
const FAR := 1600.0                            # the camera's far plane while flying
const HINT_SECS := 6.0

var G
var n                                          # El del dron (npc.gd), null in another town
var on := false
var pos := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var vel := Vector3.ZERO
var speed_k := 1.0                             # the wheel: 0.25 .. 4
var t := 0.0
var aim_p := Vector3.ZERO                      # where the cross in the middle meets something
var aim_hit := false
var _chat_i := 0
var _was := {}
var _view: Control
var _aim_t := 0.0
var _aim_street := ""
var _here_street := ""

func setup(game) -> void:
	G = game
	layer = 87
	visible = false
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	add_child(_view)
	game.add_child(self)
	if MapData.town == "":                      # (Matritellus only: the corner is there)
		n = G._make_npc("dronero", LOOK.duplicate(), "adult_m", GIVER_SPOT)
		n.still = true
		n.h = GIVER_H
		n.sync()

func has() -> bool:
	return bool(G.stats.get("dron", false))

## the key item's row in the bag (inventario.gd key_items)
func bag_row() -> Dictionary:
	return {"id": "dron", "icon": "dron", "name": Loc.t("inv_n_dron"), "desc": Loc.t("inv_d_dron"), "qty": 1, "key": true, "usable": true}

func talk(who) -> bool:
	if who == null or who.id != "dronero":
		return false
	if not has():
		G.say(who.shown_name(), Loc.t("dron_hola"), who.voice, func():
			G.stats["dron"] = true
			G.hud.toast(Loc.t("t_dron"), 4.0)
			Sfx.jingle([523, 659, 784], 0.07))
		return true
	var pool: Array = Loc.t("dron_chat")
	G.say(who.shown_name(), pool[_chat_i % pool.size()], who.voice)
	_chat_i += 1
	return true

## can it go up now: on foot, outside, nothing in the way
func can() -> bool:
	return has() and G.in_car == null and not G.indoors and G.player != null and G.phone_call == null and G.dlg == null \
		and not G.coop and (G.phase == "play" or G.phase == "free") and not (G.camara != null and G.camara.on)

func toggle() -> bool:
	if on:
		set_on(false)
		return true
	if not can():
		Sfx.beep(196.0, 0.1, 1, -14.0)
		return false
	set_on(true)
	return true

func set_on(v: bool) -> void:
	if v == on:
		return
	on = v
	visible = v
	if v:
		_was = {"hud": bool(G.hud_hidden), "foot_cam": int(G.foot_cam), "far": G.cam.far, "near": G.cam.near}
		G.set_hud_hidden(true)
		if G.foot_cam != 0:                     # (seen from the air: the body drawn, not only its shadow)
			G.set_foot_cam(0)
		var b: Basis = G.cam.global_transform.basis
		var f: Vector3 = -b.z
		pos = G.cam.global_position + Vector3.UP * 1.5
		yaw = atan2(f.x, f.z)
		pitch = clampf(asin(clampf(f.y, -1.0, 1.0)), -1.45, 1.3)
		vel = Vector3.ZERO
		t = 0.0
		_aim_t = 0.0
		G.cam.far = maxf(G.cam.far, FAR)
		G.cam.near = 0.1
		Sfx.beep(880.0, 0.05, 1, -16.0)
		Sfx.beep(1320.0, 0.06, 1, -16.0)
	else:
		G.cam.far = float(_was.get("far", G.cam.far))
		G.cam.near = float(_was.get("near", 0.3))
		if G.foot_cam != int(_was.get("foot_cam", 0)):
			G.set_foot_cam(int(_was.get("foot_cam", 0)))
		G.set_hud_hidden(bool(_was.get("hud", false)))
		G.cam_pos = G.cam.global_position      # (the usual camera glides back from here)
		Sfx.beep(660.0, 0.05, 1, -16.0)
	if Touch.on:
		Touch._context_tick()

## the keys while it is up (game.gd _unhandled_input hands them all here, but the pause and F12)
func input(e: InputEvent) -> void:
	if e.is_action_pressed("handbrake") or e.is_action_pressed("m_back"):
		set_on(false)
		G.get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(Vector2(e.relative.x * 0.0035, e.relative.y * 0.003))
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			speed_k = minf(4.0, speed_k * 1.25)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			speed_k = maxf(0.25, speed_k / 1.25)

## turn by this much (x: to the right, y: down), in radians
func look(d: Vector2) -> void:
	yaw -= d.x
	pitch = clampf(pitch - d.y, -1.45, 1.3)

## the phone's buttons while it is up (touch.gd _wanted)
func touch_buttons() -> Array:
	return [[Loc.t("dron_subir"), "interact", "big"], [Loc.t("dron_bajar"), "box_low", ""], [Loc.t("dron_rapido"), "run", ""],
		[Loc.t("dron_volver"), "handbrake", ""]]

func tick(dt: float) -> void:
	if not on:
		return
	if G.in_car != null or G.indoors or not (G.phase == "play" or G.phase == "free" or G.phase == "talking") or G.phone_call != null:
		set_on(false)                           # (a call, a scene, the end of a mission: back to the player)
		return
	if bool(G.get("paused")) or G.menu.visible or G.map_open:
		return
	t += dt
	var st := Controls.look_stick()
	if st != Vector2.ZERO:
		look(Vector2(st.x * 2.2 * dt, st.y * 1.5 * dt))
	var ix := Input.get_axis("left", "right")
	var iy := Input.get_axis("back", "forward")
	var up: float = (1.0 if Input.is_action_pressed("interact") else 0.0) + Input.get_action_strength("accel") \
		- (1.0 if Input.is_action_pressed("box_low") else 0.0) - Input.get_action_strength("brake")
	var k: float = speed_k * (FAST if Input.is_action_pressed("run") else 1.0)
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(-fwd.z, 0.0, fwd.x)
	var want: Vector3 = (fwd * iy + right * ix).limit_length(1.0) * SPEED * k + Vector3.UP * clampf(up, -1.0, 1.0) * CLIMB * k
	vel = vel.lerp(want, 1.0 - exp(-(5.0 if want != Vector3.ZERO else 3.0) * dt))      # (a drone's glide: it starts and stops softly)
	pos += vel * dt
	pos.x = clampf(pos.x, -EDGE, EDGE)
	pos.z = clampf(pos.z, -EDGE, EDGE)
	var floor_y: float = MapData.height(Vector2(pos.x, pos.z))
	pos.y = clampf(pos.y, floor_y + 0.4, floor_y + TOP)
	_aim_t -= dt
	if _aim_t <= 0.0:                          # (a few times a second: the street under you and under the cross)
		_aim_t = 0.2
		_aim()
	_view.queue_redraw()

## the camera while it is up (game.gd _update_camera)
func camera(_dt: float) -> void:
	var b := (Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, pitch)).orthonormalized()
	G.cam.global_transform = Transform3D(b, pos)
	G.cam_look = pos - b.z * 8.0

func _aim() -> void:
	var from: Vector3 = G.cam.global_position
	var dir: Vector3 = -G.cam.global_transform.basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 800.0, 1)
	var hit: Dictionary = G.get_world_3d().direct_space_state.intersect_ray(q)
	aim_hit = not hit.is_empty()
	if aim_hit:
		aim_p = hit["position"]
	elif dir.y < -0.01:                         # (nothing solid: where the line meets the ground, roughly)
		var d: float = (from.y - MapData.height(Vector2(from.x, from.z))) / -dir.y
		aim_p = from + dir * d
		aim_hit = d < 3000.0
	_aim_street = ComunidadS.street_at(Vector2(aim_p.x, aim_p.z)) if aim_hit else ""
	_here_street = ComunidadS.street_at(Vector2(pos.x, pos.z), 30.0)


func _draw_view() -> void:
	var s: Vector2 = _view.size
	var u: float = s.y / 720.0
	var white := Color(1, 1, 1, 0.9)
	var shade := Color(0, 0, 0, 0.5)
	var font: Font = ThemeDB.fallback_font
	var m := 28.0 * u
	var l := 34.0 * u
	var w := 2.0 * u
	for c in [[Vector2(m, m), Vector2(1, 1)], [Vector2(s.x - m, m), Vector2(-1, 1)], [Vector2(m, s.y - m), Vector2(1, -1)], [Vector2(s.x - m, s.y - m), Vector2(-1, -1)]]:
		var p: Vector2 = c[0]
		var d: Vector2 = c[1]
		_view.draw_line(p, p + Vector2(d.x * l, 0), white, w)
		_view.draw_line(p, p + Vector2(0, d.y * l), white, w)
	var mid := s / 2.0
	_view.draw_line(mid - Vector2(12 * u, 0), mid + Vector2(12 * u, 0), white, 1.5 * u)
	_view.draw_line(mid - Vector2(0, 12 * u), mid + Vector2(0, 12 * u), white, 1.5 * u)
	var fs := int(18 * u)
	var lines: Array = [
		"DRON  ·  " + Loc.t("dron_altura") % int(round(pos.y - MapData.height(Vector2(pos.x, pos.z)))) + "  ·  x" + str(snappedf(speed_k, 0.01)),
		"%.1f, %.1f%s" % [pos.x, pos.z, ("  ·  " + _here_street) if _here_street != "" else ""],
	]
	if aim_hit:
		lines.append("+ %.1f, %.1f, %.1f%s" % [aim_p.x, aim_p.z, aim_p.y, ("  ·  " + _aim_street) if _aim_street != "" else ""])
	var y := m + 26 * u
	for ln in lines:
		var tw: float = font.get_string_size(String(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_view.draw_rect(Rect2(Vector2(m + 44 * u, y - 19 * u), Vector2(tw + 16 * u, 26 * u)), shade)
		_view.draw_string(font, Vector2(m + 52 * u, y), String(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, white)
		y += 30 * u
	if t < HINT_SECS and not Touch.on:
		var a: float = clampf((HINT_SECS - t) / 1.0, 0.0, 1.0)
		var hint: String = Loc.t("dron_salir") % Controls.glyph("handbrake")
		var hw: float = font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * u)).x
		var hp := Vector2(s.x / 2.0 - hw / 2.0, s.y - m - 24 * u)
		_view.draw_rect(Rect2(hp - Vector2(12 * u, 25 * u), Vector2(hw + 24 * u, 34 * u)), Color(0, 0, 0, 0.5 * a))
		_view.draw_string(font, hp, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * u), Color(1, 1, 1, 0.95 * a))

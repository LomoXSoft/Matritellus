extends RefCounted
## The slides of the parks can be used (a tester, 26 Dec 2026: «Que el tobogán se puede usar»): stand by one and press
## the action button; you walk to its steps, climb them, sit and slide down. La Empanada's, the two of the Calle de las
## Viñas, the square's and the Parque de los Patos's. Not those of the nursery schools: those yards are the children's.
## The places may come out of the cache without being built (sitios_cache.gd), so the measures are written here, taken
## from each place's own script; prueba_tobogan.gd slides down every one.
const Empanada := preload("res://scripts/empanada.gd")
const Vinas := preload("res://scripts/vinas_parque.gd")
const Plaza := preload("res://scripts/plaza.gd")
const REACH := 1.5              # how far from the steps or from the foot of the chute the button works
const WALK := 4.2
const CLIMB := 1.7
const PULL := 4.4               # how the chute speeds you up (m/s2)
const TOP_SPEED := 4.5
# three of the towers have a roof made for children, 1,1 to 1,5 m over the deck, and your head came out through it (the
# user, 27 Dec 2026): there you go in bent double, start down the chute like that and sit up once clear of the eaves
const BENT := 1.4               # how far over you lean (rad)
const CLEAR := 1.15             # how far down the chute the eaves are behind you
var G
var _sites: Array = []
var _on := {}                   # the ride: {"legs": [[points, kind]...], "leg", "s", "v", "fig"}

func _init(game) -> void:
	G = game

func riding() -> bool:
	return not _on.is_empty()

## one slide: `o` the middle of its tower on the map, `x` and `z` its axes there (z: the way you go down). Points are
## Vector3(x, height over the ground under them, z); `up` from the foot of the steps to the platform, `down` the chute;
## heights after `flat_from` in the chute are over their own ground, those before over the tower's
func _add(id: String, o: Vector2, x: Vector2, z: Vector2, lift: float, up: Array, down: Array, flat_from: int, roof := 0.0) -> void:
	var g := MapData.height(o) + lift
	var ups := PackedVector3Array()
	for i in up.size():
		var q: Vector3 = up[i]
		var at := o + x * q.x + z * q.z
		ups.append(Vector3(at.x, MapData.foot(at) if i == 0 else g + q.y, at.y))
	var downs := PackedVector3Array()
	for i in down.size():
		var q: Vector3 = down[i]
		var at := o + x * q.x + z * q.z
		downs.append(Vector3(at.x, (MapData.height(at) + lift if i >= flat_from else g) + q.y, at.y))
	_sites.append({"id": id, "o": o, "z": z, "up": ups, "down": downs, "roof": g + roof if roof > 0.0 else 0.0})      # (roof: the eaves' underside, 0 without one)

func sites() -> Array:
	if not _sites.is_empty():
		return _sites
	var w = G.world
	var u: Vector2 = Empanada.ACROSS.normalized()
	var v := Vector2(-u.y, u.x)
	_add("empanada", Empanada.CENTRE + u * 2.65 - v * 1.3, u, v, Vinas.L_RUBBER,
		[Vector3(0, 0, -1.75), Vector3(0, 1.1, -0.8), Vector3(0, 1.21, 0)],
		[Vector3(0, 1.225, 0.6), Vector3(0, 0.255, 3.0), Vector3(0, 0.255, 3.45)], 1, 2.46)
	u = Vinas.U.normalized()
	v = Vector2(-u.y, u.x)
	var t: Vector2 = Vinas.TOWER
	_add("vinas_este", Vinas.O + u * t.x + v * t.y, u, v, Vinas.L_RUBBER,
		[Vector3(2.35, 0, 0), Vector3(0.7, 1.0, 0), Vector3(0.41, 1.0, 0)],
		[Vector3(0.41, 1.0, 0.7), Vector3(0.41, 0.28, 2.7), Vector3(0.41, 0.25, 3.1)], 1)
	u = Vinas.W_DIR2.normalized()
	v = Vector2(-u.y, u.x)
	_add("vinas_oeste", Vinas.W_BIG - u * 1.6, u, v, Vinas.L_RUBBER,
		[Vector3(-2.35, 0, 0), Vector3(-0.67, 1.2, 0), Vector3(0, 1.2, 0)],
		[Vector3(0, 1.2, 0.65), Vector3(0, 0.28, 2.85), Vector3(0, 0.25, 3.25)], 1)
	if w != null and w.plaza != null:             # (the square hangs from its own frame and its own level, not from the ground)
		var fr := Transform3D(Basis(Vector3.UP, atan2(0.94, 0.34)), Vector3(Plaza.PLAY.x - 2.6, 0.045, Plaza.PLAY.y - 4.4))
		fr = w.plaza.global_transform * fr
		var ups := PackedVector3Array()
		var downs := PackedVector3Array()
		for q in [Vector3(-1.75, 0, 0), Vector3(-0.68, 1.69, 0), Vector3(0, 1.69, 0)]:
			ups.append(fr * q)
		for q in [Vector3(0, 1.52, 0.6), Vector3(0, 1.4, 1.0), Vector3(0, 0.78, 1.4), Vector3(0, 0.39, 1.8), Vector3(0, 0.2, 2.2), Vector3(0, 0.12, 2.4)]:
			downs.append(fr * q)
		_sites.append({"id": "plaza", "o": Vector2(fr.origin.x, fr.origin.z), "z": Vector2(fr.basis.z.x, fr.basis.z.z).normalized(), "up": ups, "down": downs, "roof": (fr * Vector3(0, 2.8, 0)).y})
	v = Vector2(sin(0.9), cos(0.9))
	u = Vector2(v.y, -v.x)
	_add("patos", Vector2(-120, -1547), u, v, 0.0,
		[Vector3(0, 0, -1.8), Vector3(0, 1.1, -0.8), Vector3(0, 1.36, 0)],
		[Vector3(0, 1.36, 0.6), Vector3(0, 0.185, 3.28), Vector3(0, 0.185, 3.85)], 9, 2.84)
	return _sites

static func _flat(q: Vector3) -> Vector2:
	return Vector2(q.x, q.z)

## the slide you stand by, or {}
func near(p: Vector2) -> Dictionary:
	for s in sites():
		if (s.o as Vector2).distance_squared_to(p) > 36.0:
			continue
		if _flat(s.up[0]).distance_to(p) < REACH:
			return s
		if Geometry2D.get_closest_point_to_segment(p, _flat(s.down[0]), _flat(s.down[-1])).distance_to(p) < REACH:
			return s
	return {}

func can() -> bool:
	return not riding() and G.in_car == null and not G.indoors and G.phase in ["play", "free"] and G.dlg == null and G._ask == null \
		and G.phone_call == null and G.sitting.is_empty() and not G.cine_lock and G.near_npc == null and G.near_car == null \
		and not G.recadera.riding and not G.player.is_knocked() and G.comida.faint == null and not near(G.player.p).is_empty()

func start() -> void:
	var s := near(G.player.p)
	if s.is_empty() or riding():
		return
	var p: Vector2 = G.player.p
	var foot := _flat(s.up[0])
	var walk := PackedVector3Array([Vector3(p.x, 0, p.y)])
	# round the tower, never through it: by its corners on your side
	var z: Vector2 = s.z
	var x := Vector2(z.y, -z.x)
	var side: float = signf((p - s.o).dot(x)) if absf((p - s.o).dot(x)) > 0.05 else 1.0
	var around := [s.o + x * side * 1.75 + z * 1.6, s.o + x * side * 1.75 - z * 1.75]
	var hits := func(a: Vector2, b: Vector2) -> bool: return Geometry2D.get_closest_point_to_segment(s.o, a, b).distance_to(s.o) < 1.25
	if hits.call(p, foot):
		for q: Vector2 in around:
			walk.append(Vector3(q.x, 0, q.y))
			if not hits.call(q, foot):
				break
	walk.append(Vector3(foot.x, 0, foot.y))
	_on = {"site": s, "legs": [[walk, "walk"], [s.up + PackedVector3Array([s.down[0]]), "up"], [s.down, "down"]], "leg": 0, "s": 0.0, "v": 0.0, "fig": null, "bent": 0.0}
	G.seat_here = {}

## given up half way (knocked down, taken somewhere else): on your feet by its foot
func stop() -> void:
	if not riding():
		return
	var s: Dictionary = _on.site
	_drop_figure()
	_on = {}
	var pl = G.player
	pl.p = _flat(s.down[-1]) + (s.z as Vector2) * 0.75
	pl.global_position.y = MapData.foot(pl.p)
	pl.sync()

func _drop_figure() -> void:
	if _on.get("fig") != null and is_instance_valid(_on.fig):
		_on.fig.queue_free()
	_on["fig"] = null
	G.player.vis.visible = true

## the figure sat, in place of the one that walks (as on a bench: game.gd sit_down)
func _sit() -> void:
	var who = G.player.get_script().new()
	var hold := Node3D.new()
	hold.name = "tobogan"
	hold.add_child(who.sit(G.player.look, false))
	who.free()
	G.player.add_child(hold)
	G.player.vis.visible = false
	_on["fig"] = hold
	Sfx.noise(0.5, -24.0)

## from game.gd, on foot, in place of your own legs
func lead(dt: float) -> void:
	var pl = G.player
	var leg: Array = _on.legs[int(_on.leg)]
	var pts: PackedVector3Array = leg[0]
	var kind: String = leg[1]
	if kind == "down":
		_on.v = minf(TOP_SPEED, float(_on.v) + PULL * dt)
	else:
		_on.v = WALK if kind == "walk" else CLIMB
	_on.s = float(_on.s) + float(_on.v) * dt
	var left: float = _on.s
	var at := pts[-1]
	var way := Vector3.ZERO
	var over := true
	var low: bool = float(_on.site.roof) > 0.0
	var inside := false
	for i in range(1, pts.size()):
		var n := pts[i - 1].distance_to(pts[i])
		if n > 0.001:
			way = (pts[i] - pts[i - 1]) / n
		if left < n:
			at = pts[i - 1] + way * left
			inside = i > 1
			over = false
			break
		left -= n
	pl._hop = 0.0
	pl.p = _flat(at)
	var turn := Vector2(way.x, way.z)
	if turn.length() > 0.05:
		if low and kind == "up" and inside:       # (bent double on the deck: your head goes out over the chute, not through the rail in front)
			turn = _on.site.z
		var h := atan2(turn.x, turn.y)
		pl.h = h if kind == "down" else lerp_angle(pl.h, h, 1.0 - exp(-12.0 * dt))
	pl.sync()
	pl.global_position.y = MapData.foot(pl.p) if kind == "walk" else at.y
	pl.anim(kind != "down", dt, WALK if kind == "walk" else 2.6)
	if low and kind == "up":                      # (anim puts the figure straight every frame: bent after it)
		_on.bent = move_toward(float(_on.bent), 1.0, dt * 2.2)
		pl.vis.rotation.x = BENT * smoothstep(0.0, 1.0, float(_on.bent))
		pl.vis.position.y += 0.3 * float(_on.bent)
	elif low and kind == "down" and float(_on.s) > CLEAR:
		_on.bent = move_toward(float(_on.bent), 0.0, dt * 4.0)
	if kind == "down" and _on.fig != null:
		var tilt := asin(clampf(-way.y, -1.0, 1.0))
		var bent := smoothstep(0.0, 1.0, float(_on.bent))
		_on.lean = lerpf(float(_on.get("lean", 0.0)), tilt, 1.0 - exp(-16.0 * dt))
		_on.fig.rotation.x = lerpf(float(_on.lean), BENT, bent)
		_on.fig.position.y = lerpf(-0.3, 0.3, bent)
	if not over:
		return
	_on.leg = int(_on.leg) + 1
	_on.s = 0.0
	_on.v = 0.6
	if int(_on.leg) == 2:
		_sit()
	elif int(_on.leg) > 2:
		stop()

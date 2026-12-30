extends Node3D
## Shortcuts ("atajos"): a way through a block that is shut by one thing always the same, so that the player learns to
## know it -- a rusted sheet-metal gate, cracked -- and that a car pushes open; behind it, a yard full of
## garden things and washing on the line that fly off as you go through, with no weight to them (the user, 12 Dec
## 2026: «Un camino bloqueado por barreras rompibles que permiten atajar una calle», «Podríamos poner mesas/sillas de
## jardín y cuerdas de tender con ropa, que no afecten a la velocidad ni tengan físicas, solo que salgan atropelladas
## al impactar, así no afecta a la carreras y da un efecto visual de falso caos muy chulo», «Necesitamos algo
## característico que sea siempre igual, para que los jugadores sepan que pueden romperse. Creo que el portón oxidado
## resquebrajado puede ser buena idea. El juego podría tener un contador de atajos descubiertos. Que haga +1 cada vez
## que pasas por primera vez»).
##
## The kit: a place (atajo_clavel.gd...) makes one of these, gives it its gates (gate(a, b): the gap's two ends on the
## map) and its things (silla, mesa, cubo, maceta, piscina, tendedero), and leaves the rest to it:
##   - a gate stops pedestrians, but never applies a collision impulse to a car. Contact with the
##     actual bodywork knocks down the leaves, gently at parking speed;
##   - the things have no body at all: a car that comes over one sends it flying along an arc, spinning, and it lies
##     where it lands; a shirt off the line rides on the car's bonnet a moment before it slides off;
##   - the next day, when nobody is looking, all of it is back as it was (as the street's furniture, props.gd mend);
##   - the player going in by one gate and out by another the first time: +1 in stats["atajos"] (a list of the
##     shortcuts' ids, saved with the game), a toast with how many of how many (found_total). Not in the Modo
##     Golismeo, as the hidden saffron is not.
## It stands in the town's own frame (top_level): the place that holds it may be turned any way.
##
## Besides the gate, a place may shut its shortcut with anything else that breaks (breach(): a shop's front, a wall):
## its solid goes when a car comes at it faster than that thing's own speed (one from outside, one from inside), what is
## whole of it is hidden, what it leaves behind is shown, its bits fly, and the place is told. Only the mouths count for
## the counter: a wall half way along is not a way in. The fifth shortcut, Sopiss's (atajo_sopiss.gd), is the first
## (the user, 13 Dec 2026: «si alguien baja la calle Santa Ana y se estampa contra seguros Sopiss se active un atajo que
## "rompa" la entrada y salga por detrás»).

const Parts = preload("res://scripts/parts.gd")
const SMASH := 6.0                  # m/s (about 22 km/h): hard hit for cars; minimum to break a gate on a motorbike
const GATE_H := 2.1                 # how tall the leaves are
const NEAR := 150.0                 # nothing is looked at with the player further than this
const MOUTH := 3.2                  # how close to a gate's middle counts as going through it
const PASS_TIME := 30.0             # in by one and out by another within this many seconds
const HEAT := 3.0                   # what bursting a gate costs you with the police (a builder's fence's, props.gd)
var _debris: Array[Node3D] = []     # the bits a breach throws about (gone at the mend)
var floors: Array = []              # [PackedVector2Array, height]: floors of a place's own over the ground (what flies comes down on them)
var _flights: Array[Tween] = []     # the tweens of whatever is in the air (mend() stops them)

# the gate's colours: the same at every shortcut
const RUST := 0x7b3b1f
const RUST_HI := 0x9c5a2a
const RUST_LO := 0x5c2a16
const ROT := 0x3e1e10
const FRAME := 0x3a2418
const HOLE := 0x120a06

var id := ""
var game
var W
var gates: Array = []       # {root: Node3D, leaves: [Node3D], homes: [Transform3D], shape: CollisionShape3D, mid, along, n, half, broken}
var things: Array = []      # {node: Node3D, home: Transform3D, p: Vector2, r: float, gone: bool, cling: bool, line: int}
var lines: Array = []       # {cable: Node3D, cut: bool}
var centre := Vector2.ZERO
var broken_day := -1        # the day something of it was broken (-1: all whole)
var smashes := 0            # (the self-test: gates burst, things sent flying, shortcuts found by passing)
var flung := 0
var found_runs := 0
var _body: StaticBody3D
var _gates_body: StaticBody3D
var _last_mouth := -1
var _last_t := -100.0
var _clock := 0.0
var _mend_t := 0.0

## a shortcut called `id_` (its key in stats["atajos"]), in the world
static func make(world, id_: String) -> Node3D:
	var a = load("res://scripts/atajo.gd").new()
	a.id = id_
	a.W = world
	a.game = world.get_parent()
	a.name = "atajo_" + id_
	a.top_level = true
	a.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF     # (what flies is moved by hand each frame)
	world.add_child(a)
	a.add_to_group("atajos")
	a._body = StaticBody3D.new()
	a._body.collision_layer = 1
	a._body.collision_mask = 0
	a.add_child(a._body)
	# Same layers as street furniture. Keep the Sopiss ramp and solid
	# shopfront on the world body, separate from the sheet-metal gates.
	a._gates_body = StaticBody3D.new()
	a._gates_body.collision_layer = 16
	a._gates_body.collision_mask = 0
	a.add_child(a._gates_body)
	return a

## [found, all]: the shortcuts the player has found by going through, of all the town's
static func found_total(g) -> Array:
	var ids: Array = []
	for a in g.get_tree().get_nodes_in_group("atajos"):
		ids.append(String(a.id))
	var got: Array = g.stats.get("atajos", []) if g.get("stats") != null else []
	return [ids.filter(func(i): return i in got).size(), ids.size()]

func _ground(p: Vector2) -> float:
	for f: Array in floors:                        # (a floor of a place's own, over the ground: Sopiss's office)
		if Geometry2D.is_point_in_polygon(p, f[0]):
			return float(f[1])
	return MapData.height(p)

# ================= the gate =================
## The rusted gate across the gap from `a` to `b` (the map's x, z): two leaves of corrugated sheet, hung from the gap's
## two sides and padlocked in the middle, the rust eaten through at their feet and a crack running down each. `into`:
## which way is in (a unit vector across the gap); the leaves are the same either way.
func gate(a: Vector2, b: Vector2, into: Vector2, galvanized := false) -> Dictionary:
	var along := (b - a).normalized()
	var width := a.distance_to(b)
	var mid := (a + b) / 2.0
	var n := into.normalized()
	var foot := minf(_ground(a), _ground(b))
	var root := Node3D.new()
	var x_ax := Vector3(along.x, 0, along.y)
	var z_ax := Vector3(n.x, 0, n.y)
	root.transform = Transform3D(Basis(x_ax, Vector3.UP, z_ax), Vector3(mid.x, foot, mid.y))
	add_child(root)
	var lw := width / 2.0 - 0.05
	var leaves: Array = []
	var homes: Array = []
	for side: float in [-1.0, 1.0]:
		var hinge := Node3D.new()                      # (at the leaf's outer edge; the leaf runs from it to the middle)
		hinge.position = Vector3(side * (width / 2.0 - 0.03), 0.0, 0.0)
		root.add_child(hinge)
		_leaf(hinge, lw, -side, galvanized)
		Parts.merge_under(hinge)
		leaves.append(hinge)
		homes.append(hinge.transform)
	# the posts it hangs from (angle iron against the walls) and the chain and padlock in the middle
	var posts := Node3D.new()
	root.add_child(posts)
	for side: float in [-1.0, 1.0]:
		posts.add_child(Parts.part("box", FRAME, Vector3(side * (width / 2.0 - 0.015), GATE_H / 2.0 + 0.05, 0.0), Vector3(0.03, GATE_H + 0.1, 0.07)))
	Parts.merge_under(posts)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(width, GATE_H, 0.10)
	cs.shape = bs
	# The road need not meet the gate at right angles.
	cs.transform = Transform3D(Basis(Vector3.UP, -along.angle()), root.transform.origin + Vector3.UP * (GATE_H / 2.0))
	_gates_body.add_child(cs)
	var g := {"root": root, "leaves": leaves, "homes": homes, "shape": cs, "mid": mid, "along": along, "n": n, "half": width / 2.0, "broken": false,
		"kind": "gate", "mouth": true, "in_speed": SMASH, "out_speed": SMASH}
	gates.append(g)
	_recentre()
	return g

## one leaf, `lw` wide from its hinge towards `dir` (+1: along x)
func _leaf(h: Node3D, lw: float, dir: float, galvanized: bool) -> void:
	var mx := dir * lw / 2.0
	var H := GATE_H
	# the sheet and its corrugations, front and back
	h.add_child(Parts.part("box", 0x929595 if galvanized else RUST, Vector3(mx, H / 2.0 + 0.06, 0), Vector3(lw, H, 0.02)))
	var k := 0
	var x := 0.08
	while x < lw - 0.05:
		var c := RUST_HI if k % 3 == 0 else (RUST_LO if k % 3 == 1 else RUST)
		if galvanized:
			c = 0xb9bcb9 if k%3 else 0xa2a5a2
		for zs: float in [-1.0, 1.0]:
			h.add_child(Parts.part("box", c, Vector3(dir * x, H / 2.0 + 0.06, zs * 0.018), Vector3(0.05, H - 0.08, 0.016)))
		x += 0.15
		k += 1
	# its frame of square tube, and the cross brace
	for y: float in [0.08, H / 2.0 + 0.06, H + 0.04]:
		h.add_child(Parts.part("box", FRAME, Vector3(mx, y, 0), Vector3(lw, 0.05, 0.06)))
	for e: float in [0.02, lw - 0.02]:
		h.add_child(Parts.part("box", FRAME, Vector3(dir * e, H / 2.0 + 0.06, 0), Vector3(0.05, H, 0.06)))
	# the rust eaten through at its foot: a ragged dark hole, the torn sheet bent out round it
	h.add_child(Parts.part("box", HOLE, Vector3(dir * lw * 0.42, 0.32, 0), Vector3(lw * 0.34, 0.3, 0.05)))
	h.add_child(Parts.part("box", HOLE, Vector3(dir * lw * 0.5, 0.5, 0), Vector3(lw * 0.16, 0.14, 0.05)))
	var flap := Parts.part("box", RUST_HI, Vector3(dir * lw * 0.3, 0.42, 0.06), Vector3(lw * 0.18, 0.2, 0.012))
	flap.rotation = Vector3(0.6, 0, dir * 0.3)
	h.add_child(flap)
	# streaks of rot down from the top rail and along the bottom
	for f: float in [0.22, 0.55, 0.8]:
		h.add_child(Parts.part("box", ROT, Vector3(dir * lw * f, H * 0.72, 0), Vector3(0.07, H * 0.45, 0.046)))
	h.add_child(Parts.part("box", ROT, Vector3(mx, 0.16, 0), Vector3(lw - 0.04, 0.12, 0.047)))
	# the crack: a black zigzag down from the top towards the middle, the sheet split along it (always the same)
	var zig: Array = [[0.62, 1.0], [0.55, 0.86], [0.66, 0.72], [0.52, 0.58], [0.6, 0.44], [0.5, 0.32]]
	for i in range(zig.size() - 1):
		var p0 := Vector2(dir * lw * float(zig[i][0]), H * float(zig[i][1]))
		var p1 := Vector2(dir * lw * float(zig[i + 1][0]), H * float(zig[i + 1][1]))
		var m := (p0 + p1) / 2.0
		var piece := Parts.part("box", HOLE, Vector3(m.x, m.y + 0.06, 0), Vector3(0.035, p0.distance_to(p1) + 0.03, 0.048))
		piece.rotation.z = atan2(p1.x - p0.x, p0.y - p1.y)
		h.add_child(piece)
	# the chain and padlock where the two leaves meet
	h.add_child(Parts.part("box", 0x9a9a92, Vector3(dir * (lw - 0.03), 1.05, 0.05), Vector3(0.05, 0.22, 0.03)))
	h.add_child(Parts.part("box", 0xb8a040, Vector3(dir * (lw - 0.02), 0.9, 0.06), Vector3(0.06, 0.08, 0.03)))

# ================= the things in the yard =================
## a thing of the yard (built by the helpers below), standing at `p` with heading `yaw`: a car `r` + its half width
## from it sends it flying
func thing(node: Node3D, p: Vector2, yaw: float, r: float, line := -1) -> Dictionary:
	node.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _ground(p), p.y))
	add_child(node)
	Parts.merge_under(node)
	var t := {"node": node, "home": node.transform, "p": p, "r": r, "gone": false, "cling": false, "line": line}
	things.append(t)
	_recentre()
	return t

## a white plastic garden chair (or green)
func silla(p: Vector2, yaw: float, green := false) -> Dictionary:
	var c := 0x3f7a4a if green else 0xecebe6
	var n := Node3D.new()
	n.add_child(Parts.part("box", c, Vector3(0, 0.44, 0), Vector3(0.46, 0.04, 0.44)))
	n.add_child(Parts.part("box", c, Vector3(0, 0.72, -0.21), Vector3(0.46, 0.52, 0.035)))
	for sx: float in [-0.2, 0.2]:
		for sz: float in [-0.19, 0.19]:
			n.add_child(Parts.part("box", c, Vector3(sx, 0.21, sz), Vector3(0.04, 0.44, 0.04)))
		n.add_child(Parts.part("box", c, Vector3(sx * 1.08, 0.62, 0.0), Vector3(0.035, 0.03, 0.42)))
	return thing(n, p, yaw, 0.35)

## a round white plastic table
func mesa(p: Vector2, yaw: float) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Parts.part("cyl", 0xefeee9, Vector3(0, 0.72, 0), Vector3(0.9, 0.035, 0.9)))
	for i in range(4):
		var a := TAU * i / 4.0 + 0.4
		var leg := Parts.part("box", 0xe2e1dc, Vector3(cos(a) * 0.3, 0.35, sin(a) * 0.3), Vector3(0.045, 0.72, 0.045))
		leg.rotation = Vector3(sin(a) * 0.1, 0, -cos(a) * 0.1)
		n.add_child(leg)
	return thing(n, p, yaw, 0.5)

## a builder's bucket of black rubber, or a blue plastic one
func cubo(p: Vector2, blue := false) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Parts.part("cyl", 0x2a5fa8 if blue else 0x262624, Vector3(0, 0.15, 0), Vector3(0.32, 0.3, 0.32)))
	n.add_child(Parts.part("cyl", 0x1a1a19 if not blue else 0x1e4a85, Vector3(0, 0.295, 0), Vector3(0.34, 0.02, 0.34)))
	return thing(n, p, 0.0, 0.25)

## a clay flowerpot with a geranium
func maceta(p: Vector2) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Parts.part("cyl", 0xb5603a, Vector3(0, 0.14, 0), Vector3(0.3, 0.28, 0.3)))
	n.add_child(Parts.part("ball", 0x3f7a3a, Vector3(0, 0.36, 0), Vector3(0.36, 0.22, 0.36)))
	for i in range(3):
		n.add_child(Parts.part("ball", 0xd23a3a, Vector3(cos(i * 2.1) * 0.1, 0.46, sin(i * 2.1) * 0.1), Vector3(0.08, 0.06, 0.08)))
	return thing(n, p, 0.0, 0.22)

## a child's paddling pool, blue, a hand of water in it
func piscina(p: Vector2) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Parts.part("cyl", 0x3a8fd6, Vector3(0, 0.13, 0), Vector3(1.5, 0.26, 1.5)))
	n.add_child(Parts.part("cyl", 0xe8e4d8, Vector3(0, 0.27, 0), Vector3(1.52, 0.03, 1.52)))
	n.add_child(Parts.part("cyl", 0x7cc4e6, Vector3(0, 0.2, 0), Vector3(1.32, 0.02, 1.32)))
	return thing(n, p, 0.0, 0.75)

## A line of washing from `a` to `b` (hooks on the walls at each end, no posts), `y` over the ground: the cable and,
## hung from it, shirts, trousers and towels in the colours of a house's wash. Each garment flies on its own; the first
## one a car takes rides on it a moment.
func tendedero(a: Vector2, b: Vector2, y: float) -> void:
	var li := lines.size()
	var ya := _ground(a) + y
	var yb := _ground(b) + y
	var cable := Node3D.new()
	cable.top_level = false
	add_child(cable)
	var A := Vector3(a.x, ya, a.y)
	var B := Vector3(b.x, yb, b.y)
	var mid := (A + B) / 2.0 + Vector3(0, -0.08, 0)
	for seg: Array in [[A, mid], [mid, B]]:
		var p0: Vector3 = seg[0]
		var p1: Vector3 = seg[1]
		var piece := Parts.part("box", 0xd8d6cf, (p0 + p1) / 2.0, Vector3.ONE)
		piece.transform = Transform3D(Basis.looking_at(p1 - p0, Vector3.UP) * Basis.from_scale(Vector3(0.012, 0.012, p0.distance_to(p1))), (p0 + p1) / 2.0)
		cable.add_child(piece)
	for e: Vector3 in [A, B]:                          # (the hooks in the walls)
		cable.add_child(Parts.part("box", 0x3a3a38, e, Vector3(0.04, 0.04, 0.04)))
	Parts.merge_under(cable)
	lines.append({"cable": cable, "cut": false})
	var cols: Array = [0xf2f2ee, 0x2f5f9e, 0xd94a3a, 0xe8c43a, 0x4a8a5a, 0xf0a8c0, 0x6a6a72, 0xffffff, 0x8a3a6a]
	var kinds: Array = ["camisa", "toalla", "pantalon", "camisa", "sabana", "toalla", "camisa", "pantalon"]
	var L := a.distance_to(b)
	var count := int(clampf(L / 0.85, 2.0, 9.0))
	var dir := (b - a).normalized()
	var yaw := atan2(dir.x, dir.y) + PI / 2.0
	for i in range(count):
		var f := (i + 0.5) / count
		var q := a.lerp(b, f)
		var top := lerpf(ya, yb, f) - 0.08 * (1.0 - absf(f - 0.5) * 2.0) - _ground(q)
		var kind: String = kinds[(i * 5 + li * 3) % kinds.size()]
		var col: int = cols[(i * 7 + li * 2) % cols.size()]
		var n := Node3D.new()
		var w := 0.55
		var hgt := 0.62
		match kind:
			"toalla":
				w = 0.5
				hgt = 0.85
			"pantalon":
				w = 0.42
				hgt = 0.95
			"sabana":
				w = 0.8
				hgt = 1.15
		if kind == "pantalon":
			for sx: float in [-0.11, 0.11]:
				n.add_child(Parts.part("box", col, Vector3(sx, top - hgt / 2.0 - 0.12, 0), Vector3(0.19, hgt - 0.24, 0.02)))
			n.add_child(Parts.part("box", col, Vector3(0, top - 0.12, 0), Vector3(w, 0.24, 0.02)))
		elif kind == "camisa":
			n.add_child(Parts.part("box", col, Vector3(0, top - hgt / 2.0, 0), Vector3(w * 0.7, hgt, 0.02)))
			for sx: float in [-1.0, 1.0]:
				var sl := Parts.part("box", col, Vector3(sx * w * 0.42, top - 0.16, 0), Vector3(w * 0.3, 0.14, 0.02))
				sl.rotation.z = sx * -0.5
				n.add_child(sl)
		else:
			n.add_child(Parts.part("box", col, Vector3(0, top - hgt / 2.0, 0), Vector3(w, hgt, 0.02)))
		for sx: float in [-w * 0.3, w * 0.3]:                 # (the pegs)
			n.add_child(Parts.part("box", 0xc8a060 if i % 2 == 0 else 0x5aa0d0, Vector3(sx, top + 0.02, 0), Vector3(0.025, 0.07, 0.03)))
		thing(n, q, yaw, 0.3, li)

func _recentre() -> void:
	var sum := Vector2.ZERO
	var k := 0
	for g in gates:
		sum += g["mid"]
		k += 1
	for t in things:
		sum += t["p"]
		k += 1
	centre = sum / maxf(1.0, k)

# ================= what happens =================
# Test the finite panel against the car's own collision shapes, including
# the height of the bumper. No radius or speed-dependent reach for gates.
func _touches(g: Dictionary, c) -> bool:
	var panel: CollisionShape3D = g.shape
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = panel.shape
	probe.transform = panel.global_transform
	probe.collision_mask = 2
	for contact in get_world_3d().direct_space_state.intersect_shape(probe):
		if contact.collider == c:
			return true
	return false

func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game) or game.get("player") == null:
		return
	_clock += dt
	var me := _player_p()
	if me.distance_squared_to(centre) > NEAR * NEAR:
		return
	for c in game.cars:
		if c == null or not is_instance_valid(c) or not c.is_inside_tree():
			continue
		var cp: Vector2 = c.p
		if cp.distance_squared_to(centre) > 2500.0:
			continue
		var v3: Vector3 = c.linear_velocity
		var v := Vector2(v3.x, v3.z)
		var speed := v.length()
		if speed < 0.05:
			continue
		for g in gates:
			if g["broken"]:
				continue
			var rel: Vector2 = cp - (g["mid"] as Vector2)
			if rel.length_squared() > pow(float(g.half) + 7.0, 2):
				continue
			if g.kind == "gate":
				var normal: Vector2 = g.along.orthogonal()
				if rel.dot(normal)*v.dot(normal) < 0.0 and _touches(g,c):
					smash(g,c)
				continue
			# Keep the shop's lead time for the ramp, breakable walls and alarm.
			var dn: float = rel.dot(g.n)
			if dn*v.dot(g.n) >= 0.0 or absf(rel.dot(g.along)) > g.half + 0.9:
				continue
			var need: float = g.in_speed if dn<0.0 else g.out_speed
			if speed > need and absf(dn) < 2.6 + speed * 0.1:
				smash(g,c)
			elif speed > 1.5 and absf(dn) < 2.7 and g.has("bump") and _clock - float(g.get("bumped",-10.0)) > 2.0:
				g.bumped = _clock
				(g.bump as Callable).call(c,speed)
		if speed < 1.2:
			continue
		var fwd := Vector2(sin(float(c.h)), cos(float(c.h)))
		var front := cp + fwd * 1.6
		var back := cp - fwd * 1.6
		for i in range(things.size()):
			var t: Dictionary = things[i]
			if t["gone"]:
				continue
			var q: Vector2 = t["p"]
			var near_p := Geometry2D.get_closest_point_to_segment(q, back, front)
			if near_p.distance_to(q) < float(t["r"]) + 0.95:
				fling(i, c)
	var bike = game.get("recadera")
	if bike != null and bike.on_motorbike() and not bike.jump.active() and bike.speed > 1.2:
		_motorbike(bike, me, dt)
	_count_pass(me)

# Anticipate the front wheel by one physics step: on the following tick
# Recadera tests the road ahead before moving. Leave a gate intact if the
# rider is skimming along the wall or actually flying over it.
func _motorbike(bike, at: Vector2, dt: float) -> void:
	var f := Vector2(sin(bike.pilot.h), cos(bike.pilot.h))
	var axle: float = bike.riding.wheelbase * 0.5
	var ahead := axle + 0.62 + float(bike.speed) * dt * 2.0
	for g in gates:
		if g.broken:
			continue
		var rel: Vector2 = at - g.mid
		var normal_speed: float = f.dot(g.n)
		var dn: float = rel.dot(g.n)
		if dn * normal_speed >= 0.0 or absf(normal_speed) < 0.25:
			continue
		var reach := -dn / normal_speed
		if reach > ahead or absf((rel + f * reach).dot(g.along)) > g.half:
			continue
		var need: float = g.in_speed if dn < 0.0 else g.out_speed
		if bike.speed > need:
			smash(g, bike)
	for i in things.size():
		var t: Dictionary = things[i]
		if not t.gone and Geometry2D.get_closest_point_to_segment(t.p, at - f * axle, at + f * axle).distance_to(t.p) < t.r + 0.39:
			fling(i, bike)

func _process(dt: float) -> void:
	if broken_day < 0 or game == null or not is_instance_valid(game):
		return
	_mend_t -= dt
	if _mend_t > 0.0:
		return
	_mend_t = 2.0
	if int(game.day_n) > broken_day and not game.sees(centre):
		mend()

func _player_p() -> Vector2:
	if game.in_car != null and is_instance_valid(game.in_car):
		return game.in_car.p
	return game.player.p

## Only the animation, sound and shake depend on how hard the car hit.
func smash(g: Dictionary, c) -> void:
	if String(g.get("kind", "gate")) != "gate":
		_burst_breach(g, c)
		return
	var v3: Vector3 = c.linear_velocity
	g["broken"] = true
	(g["shape"] as CollisionShape3D).set_deferred("disabled", true)
	smashes += 1
	_broke()
	var flat := Vector3(v3.x, 0, v3.z)
	var spd := flat.length()
	var gentle := spd <= SMASH
	var fwd := flat / maxf(spd, 0.01)
	var side := fwd.cross(Vector3.UP)
	var k := 0
	for leaf: Node3D in g["leaves"]:
		var start := leaf.global_transform
		leaf.get_parent().remove_child(leaf)
		add_child(leaf)
		leaf.global_transform = start
		var sgn := -1.0 if k == 0 else 1.0
		var go := fwd * clampf(spd * 0.55, 4.0, 11.0) + side * sgn * randf_range(0.8, 2.2) * (1.0 if (g["along"] as Vector2).dot(Vector2(side.x, side.z)) >= 0.0 else -1.0)
		if gentle:
			go = fwd * (0.55 + spd * 0.16)
		var land := _land(start.origin + Vector3(0, 0.3, 0), go)
		# lying flat, its face up, turned as it fell
		var rest := Basis(Vector3.UP, randf_range(-0.6, 0.6) + atan2(fwd.x, fwd.z)) * Basis(Vector3.RIGHT, -PI / 2.0)
		_fly(leaf, start, Transform3D(rest, land + Vector3(0, 0.05 + k * 0.06, 0)), 0.06 if gentle else randf_range(1.2, 2.0), 0.75, 0.0 if gentle else 1.5)
		k += 1
	# the police mind it as they mind a builder's fence knocked over (the user, 12 Dec 2026, through Sistemas: «sube el
	# heat level igual que golpear una valla por ejemplo»; props.gd gives a fence 3): once a gate, your car's only
	if (c == game.in_car or c == game.get("recadera")) and game.get("police") != null and game.police.has_method("add_heat"):
		game.police.add_heat(HEAT)
	if gentle:
		Sfx.noise(0.26, -9.0)
		return
	Sfx.noise(0.5, -1.0)
	Sfx.beep(62.0, 0.35, 1, -4.0, -25.0)
	if c == game.in_car or c == game.get("recadera"):
		game.shake = maxf(float(game.shake), 0.35)

## a car over a thing: it flies along an arc ahead of the car and to the side, spinning, and lies where it lands
func fling(i: int, c) -> void:
	var t: Dictionary = things[i]
	t["gone"] = true
	flung += 1
	_broke()
	var node: Node3D = t["node"]
	var v3: Vector3 = c.linear_velocity
	var flat := Vector3(v3.x, 0, v3.z)
	var spd := flat.length()
	var fwd := flat / maxf(spd, 0.01)
	var away := Vector3(t["p"].x - c.p.x, 0, t["p"].y - c.p.y)
	var side := fwd.cross(Vector3.UP)
	side = side if side.dot(away) >= 0.0 else -side
	var line: int = t["line"]
	if line >= 0 and not lines[line]["cut"]:
		lines[line]["cut"] = true
		(lines[line]["cable"] as Node3D).visible = false
		if c == game.in_car:                           # (the first of a line's garments rides on your bonnet a moment)
			t["cling"] = true
			var start := node.global_transform
			remove_child(node)
			c.add_child(node)
			node.global_transform = start
			node.position = Vector3(randf_range(-0.3, 0.3), 1.05, 1.1)
			node.rotation = Vector3(-1.2, randf_range(-0.4, 0.4), 0)
			get_tree().create_timer(1.3).timeout.connect(_unclinch.bind(i))
			return
	var go := fwd * clampf(spd * 0.45, 2.5, 8.0) + side * randf_range(0.6, 2.5)
	var start := node.global_transform
	var land := _land(start.origin + Vector3(0, 0.4, 0), go)
	var tumble := Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, PI / 2.0 if randf() < 0.6 else PI)
	_fly(node, start, Transform3D(tumble, land + Vector3(0, 0.06, 0)), randf_range(1.0, 2.6), randf_range(0.55, 0.9))
	if randf() < 0.5:
		Sfx.beep(randf_range(220, 420), 0.06, 2, -16.0)

## the garment on the bonnet slides off behind the car
func _unclinch(i: int) -> void:
	var t: Dictionary = things[i]
	var node: Node3D = t["node"]
	if not is_instance_valid(node) or not t["cling"]:
		return
	t["cling"] = false
	var start := node.global_transform
	node.get_parent().remove_child(node)
	add_child(node)
	node.global_transform = start
	var back := -start.basis.z
	back.y = 0.0
	var land := _land(start.origin, back.normalized() * 1.5 + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)))
	_fly(node, start, Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, PI / 2.0), land + Vector3(0, 0.02, 0)), 0.4, 0.5)

## where something thrown from `from` by `go` (flat) comes down: short of any wall on its way, on the ground
func _land(from: Vector3, go: Vector3) -> Vector3:
	var to := from + go
	var space := get_world_3d().direct_space_state if is_inside_tree() else null
	if space != null:
		var q := PhysicsRayQueryParameters3D.create(from + Vector3(0, 0.6, 0), to + Vector3(0, 0.6, 0), 1)
		q.exclude = [_body.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			var pos: Vector3 = hit["position"]
			to = from + go.normalized() * maxf(0.0, from.distance_to(Vector3(pos.x, from.y, pos.z)) - 0.5)
	return Vector3(to.x, _ground(Vector2(to.x, to.z)), to.z)

## along an arc from `a` to `b`, `apex` metres up at its middle, `turns` times round on the way, in `dur` seconds
func _fly(node: Node3D, a: Transform3D, b: Transform3D, apex: float, dur: float, turns := 1.5) -> void:
	var qa := a.basis.get_rotation_quaternion()
	var qb := b.basis.get_rotation_quaternion()
	var axis := Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)).normalized()
	var step := func(f: float) -> void:
		if not is_instance_valid(node):
			return
		var spin := Quaternion(axis, TAU * turns * f * (1.0 - f) * 2.0)
		var at := a.origin.lerp(b.origin, f) + Vector3(0, apex * 4.0 * f * (1.0 - f), 0)
		node.global_transform = Transform3D(Basis(spin * qa.slerp(qb, f)), at)
	var tw := create_tween()
	tw.tween_method(step, 0.0, 1.0, dur).set_ease(Tween.EASE_IN_OUT)
	_flights.append(tw)

func _broke() -> void:
	if broken_day < 0:
		broken_day = int(game.day_n) if game != null else 0

## all of it as it was: the gates shut, the things in their places, the lines hung again
func mend() -> void:
	for tw: Tween in _flights:                     # (anything still in the air comes down where it belongs)
		if tw.is_valid():
			tw.kill()
	_flights.clear()
	for d in _debris:
		if is_instance_valid(d):
			d.queue_free()
	_debris.clear()
	for g in gates:
		if String(g.get("kind", "gate")) != "gate":
			_mend_breach(g)
			continue
		var root: Node3D = g["root"]
		var i := 0
		for leaf: Node3D in g["leaves"]:
			if leaf.get_parent() != root:
				leaf.get_parent().remove_child(leaf)
				root.add_child(leaf)
			leaf.transform = g["homes"][i]
			i += 1
		(g["shape"] as CollisionShape3D).set_deferred("disabled", false)
		g["broken"] = false
	for t in things:
		var node: Node3D = t["node"]
		if node.get_parent() != self:
			node.get_parent().remove_child(node)
			add_child(node)
		node.transform = t["home"]
		t["gone"] = false
		t["cling"] = false
	for l in lines:
		(l["cable"] as Node3D).visible = true
		l["cut"] = false
	broken_day = -1

# ================= the counter =================
## in by one gate, out by another (on foot or in a car): the first time, the shortcut is found
func _count_pass(me: Vector2) -> void:
	for i in range(gates.size()):
		if not bool(gates[i].get("mouth", true)):
			continue
		if me.distance_to(gates[i]["mid"]) < MOUTH:
			if _last_mouth >= 0 and _last_mouth != i and _clock - _last_t < PASS_TIME:
				_found()
			_last_mouth = i
			_last_t = _clock
			return

func _found() -> void:
	_last_mouth = -1
	if bool(game.get("chavisca")):
		return
	var got: Array = game.stats.get("atajos", [])
	if id in got:
		return
	got.append(id)
	game.stats["atajos"] = got
	found_runs += 1
	var ft := found_total(game)
	var txt = Loc.t("t_atajo_nuevo")                # (Sistemas's, in the five loc*.gd)
	if String(txt) == "t_atajo_nuevo":
		txt = "¡Atajo descubierto! (%d/%d)"
	if game.get("hud") != null and game.hud.has_method("toast"):
		game.hud.toast(String(txt) % [ft[0], ft[1]], 3.5)
	Sfx.jingle([660, 880, 1320], 0.08)

# ================= other things that shut a shortcut =================
## Something across the lane from `a` to `b` (the map's x, z) that breaks: `into` which way is in (as the gate's). What
## it is, in `o`:
##   kind: a name of its own ("escaparate", "muro"...); mouth: whether going through it counts as going in or out;
##   in_speed / out_speed: how fast a car must come at it from outside / from inside (m/s);
##   tall, deep: its solid; whole: the nodes that are it while it stands (hidden when it breaks); left: those shown
##   when it is broken (the hole's edges, a heap of rubble); extra: shapes that only stand while it is broken (a ramp,
##   a tape across the hole for walkers);
##   bits: what flies from it ("vidrio", "ladrillo", "yeso"), heat: what it costs with the police;
##   on_break / on_mend / bump: Callables (the car; the car and its speed for bump, when it is hit too slowly).
func breach(a: Vector2, b: Vector2, into: Vector2, o: Dictionary) -> Dictionary:
	var along := (b - a).normalized()
	var width := a.distance_to(b)
	var mid := (a + b) / 2.0
	var n := into.normalized()
	var foot := minf(_ground(a), _ground(b))
	var tall := float(o.get("tall", 3.2))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(width, tall, float(o.get("deep", 0.3)))
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(mid.x, foot + tall / 2.0, mid.y))
	_body.add_child(cs)
	for e in o.get("extra", []):
		(e as CollisionShape3D).disabled = true
	for nd in o.get("left", []):
		(nd as Node3D).visible = false
	var g := {"kind": String(o.get("kind", "muro")), "mouth": bool(o.get("mouth", false)), "shape": cs, "mid": mid, "along": along,
		"n": n, "half": width / 2.0, "broken": false, "foot": foot, "tall": tall,
		"in_speed": float(o.get("in_speed", SMASH)), "out_speed": float(o.get("out_speed", SMASH)),
		"whole": o.get("whole", []), "left": o.get("left", []), "extra": o.get("extra", []),
		"bits": String(o.get("bits", "ladrillo")), "heat": float(o.get("heat", 0.0))}
	for k in ["on_break", "on_mend", "bump"]:
		if o.has(k):
			g[k] = o[k]
	gates.append(g)
	_recentre()
	return g

func _burst_breach(g: Dictionary, c) -> void:
	g["broken"] = true
	(g["shape"] as CollisionShape3D).set_deferred("disabled", true)
	for e in g["extra"]:
		(e as CollisionShape3D).set_deferred("disabled", false)
	for nd in g["whole"]:
		if is_instance_valid(nd):
			(nd as Node3D).visible = false
	for nd in g["left"]:
		if is_instance_valid(nd):
			(nd as Node3D).visible = true
	smashes += 1
	_broke()
	var v3: Vector3 = c.linear_velocity
	var fwd := Vector3(v3.x, 0, v3.z).normalized()
	var mid: Vector2 = g["mid"]
	var al: Vector2 = g["along"]
	var w: float = float(g["half"]) * 2.0
	match String(g["bits"]):
		"vidrio":
			burst(Vector3(mid.x, float(g["foot"]) + 1.4, mid.y), Vector3(al.x, 0, al.y), w, 1.4, fwd, 22, [0x9fc4cc, 0xbad4d8, 0x7fa6b0], Vector2(0.12, 0.42), 0.018, 0.6, 1.0)
			burst(Vector3(mid.x, float(g["foot"]) + 1.0, mid.y), Vector3(al.x, 0, al.y), w, 1.0, fwd, 6, [0x5a3b28, 0xe8e4dc], Vector2(0.3, 1.2), 0.05, 0.8, 0.9)
		"yeso":
			burst(Vector3(mid.x, float(g["foot"]) + 1.3, mid.y), Vector3(al.x, 0, al.y), w, 1.3, fwd, 16, [0xebe7dc, 0xd8d2c4, 0x9a8a78], Vector2(0.15, 0.4), 0.06, 0.9, 0.8)
		_:
			burst(Vector3(mid.x, float(g["foot"]) + 1.2, mid.y), Vector3(al.x, 0, al.y), w, 1.2, fwd, 18, [0xa8563a, 0x8a4a32, 0xc9b9a0, 0x9a948a], Vector2(0.18, 0.3), 0.09, 0.9, 0.8)
	if (c == game.in_car or c == game.get("recadera")) and float(g["heat"]) > 0.0 and game.get("police") != null and game.police.has_method("add_heat"):
		game.police.add_heat(float(g["heat"]))
	Sfx.noise(0.6, 2.0)
	Sfx.beep(48.0, 0.4, 1, -2.0, -25.0)
	if c == game.in_car or c == game.get("recadera"):
		game.shake = maxf(float(game.shake), 0.45)
	if g.has("on_break"):
		(g["on_break"] as Callable).call(c)

func _mend_breach(g: Dictionary) -> void:
	g["broken"] = false
	(g["shape"] as CollisionShape3D).set_deferred("disabled", false)
	for e in g["extra"]:
		(e as CollisionShape3D).set_deferred("disabled", true)
	for nd in g["whole"]:
		if is_instance_valid(nd):
			(nd as Node3D).visible = true
	for nd in g["left"]:
		if is_instance_valid(nd):
			(nd as Node3D).visible = false
	if g.has("on_mend"):
		(g["on_mend"] as Callable).call()

## `n` bits flying off a thing `w` wide along `along` and `h` high round `at`, ahead of `fwd` (flat): boxes of the colours
## `hexes`, their sides between size.x and size.y, `thick` thin; `apex` how high they go, `dur` how long, as the
## garden things (no body, they lie where they fall; gone at the mend)
func burst(at: Vector3, along: Vector3, w: float, h: float, fwd: Vector3, n: int, hexes: Array, size: Vector2, thick: float, apex: float, dur: float) -> void:
	var side := fwd.cross(Vector3.UP)
	for i in range(n):
		var a := randf_range(size.x, size.y)
		var b := randf_range(size.x, size.y)
		var bit := Parts.part("box", int(hexes[i % hexes.size()]), Vector3.ZERO, Vector3(a, thick, b))
		var holder := Node3D.new()
		holder.add_child(bit)
		add_child(holder)
		_debris.append(holder)
		var start := Transform3D(Basis(Vector3(randf(), randf(), randf()).normalized(), randf() * TAU), at + along * randf_range(-w / 2.0, w / 2.0) + Vector3(0, randf_range(-h / 2.0, h / 2.0), 0))
		holder.global_transform = start
		var go := fwd * randf_range(2.0, 7.0) + side * randf_range(-2.5, 2.5)
		var land := _land(start.origin, go)
		_fly(holder, start, Transform3D(Basis(Vector3.UP, randf() * TAU), land + Vector3(0, thick / 2.0 + 0.01, 0)), randf_range(apex * 0.5, apex * 1.5), randf_range(dur * 0.7, dur * 1.3), 2.5)

## a thing a place has built already (a desk, a counter): from now on the shortcut's, flying as its garden things do
func adopt(node: Node3D, p: Vector2, r: float) -> Dictionary:
	var start := node.global_transform
	node.get_parent().remove_child(node)
	add_child(node)
	node.global_transform = start
	var t := {"node": node, "home": node.transform, "p": p, "r": r, "gone": false, "cling": false, "line": -1}
	things.append(t)
	_recentre()
	return t

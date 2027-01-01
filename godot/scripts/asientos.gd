extends RefCounted
## Somewhere to sit (the user, 10 Dec 2026: «deberíamos dar al jugador la opción de sentarse también si tiene cerca un
## banco/silla, aunque no valga para nada, queda guay»).
##   - The street's benches are props.gd's own ("bench", the seat's top 0.49 m up, facing their +z): read as they stand,
##     so one knocked over or carried off is no seat.
##   - The benches the hand-built places make (obra.gd seat()) are put down here as they are built: the middle of the
##     seat in the world, its top, the way whoever sits on it faces, and how far it runs each way.
##   - near(): the free seat by you, and the spot on it nearest you (nobody sitting or standing on it there).

static var list: Array = []          # {"c": Vector2 the seat's middle, "y": its top, "f": the way one faces, "half": half its length}
static var _benches: Array = []      # the street's benches (props.gd), gathered again when its pieces change in number
static var _props_n := -1

static func street_benches(game) -> Array:
	if game.props.get_child_count() != _props_n:
		_props_n = game.props.get_child_count()
		_benches = game.props.get_children().filter(func(b): return b is Node3D and String(b.get_meta("kind", "")) == "bench")
	return _benches

static func add(c: Vector2, y: float, f: Vector2, half := 0.8) -> void:
	for s in list:                   # (a place built again: the same seat once)
		if (s["c"] as Vector2).distance_to(c) < 0.2 and absf(float(s["y"]) - y) < 0.2:
			return
	list.append({"c": c, "y": y, "f": f.normalized(), "half": half})

## the seat within `reach` of `p`: {"p": where on it, "y": its top, "h": the heading one sits facing}, or {}
static func near(p: Vector2, game, reach := 1.4) -> Dictionary:
	var best := {}
	var bd := reach
	var all: Array = list.duplicate()
	if game != null and game.get("props") != null and game.props != null:
		for b in street_benches(game):
			if not is_instance_valid(b) or (b is RigidBody3D and b.collision_layer==0) or (b as Node3D).global_position.distance_to(Vector3(p.x, (b as Node3D).global_position.y, p.y)) > reach + 1.0:
				continue
			var bt: Transform3D = (b as Node3D).global_transform
			if bt.basis.y.normalized().y < 0.95:      # (knocked over)
				continue
			var top: Vector3 = bt * Vector3(0.0, 0.49, 0.08)
			var fz: Vector3 = bt.basis.z
			all.append({"c": Vector2(top.x, top.z), "y": top.y, "f": Vector2(fz.x, fz.z).normalized(), "half": 0.75})
	for s in all:
		var c: Vector2 = s["c"]
		if c.distance_to(p) > bd + float(s["half"]):
			continue
		var along := Vector2(-(s["f"] as Vector2).y, (s["f"] as Vector2).x)
		var room: float = maxf(0.0, float(s["half"]) - 0.3)
		var at: Vector2 = c + along * clampf((p - c).dot(along), -room, room)
		var d := at.distance_to(p)
		if d >= bd or _taken(at, game):
			continue
		bd = d
		var f: Vector2 = s["f"]
		best = {"p": at, "y": float(s["y"]), "h": atan2(f.x, f.y)}
	return best

## somebody already there
static func _taken(at: Vector2, game, except_npc = null) -> bool:
	if game == null or game.get("npcs") == null:
		return false
	for n in game.npcs:
		if is_instance_valid(n) and n != except_npc and not n.away and n.visible:
			var d: float = n.p.distance_squared_to(at)
			if d<0.36 or (d<1.0 and n.has_meta("whole_bench")): return true
	return false

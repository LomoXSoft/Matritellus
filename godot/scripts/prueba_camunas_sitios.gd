extends RefCounted
## What is built by hand in Camuñas, checked (prueba_camunas.gd runs them): its houses, the town clock, its square,
## the church, the streets of setts and of concrete, and the Pecados y Danzantes. From Coconia's selftest.gd, where
## the town was first built (11 Dec 2026); `T` is the self-test (its _check counts), `g` the game.


var T
var g

func _init(t) -> void:
	T = t
	g = t.g

func _check(ok: bool, what: String) -> void:
	T._check(ok, what)

func _skipped(what: String) -> void:
	print("  --    not checked: " + what)

## The houses built by hand (casas.gd, from the map's `houses`): each one built, on the frame the map gives it, with walls
## and openings of its own; its front on its street's side and out of the road; and nobody walks through it. A house the
## map has and nobody has described yet (no line in camunas_casas.gd, no function of its own) is named: it has no pieces.
func _casas_checks() -> void:
	if MapData.houses.is_empty():
		_skipped("the houses built by hand: this town has none yet (the map's `houses` is empty)")
		return
	var Short = load("res://scripts/camunas_casas.gd")
	var space: PhysicsDirectSpaceState3D = T.get_tree().root.get_world_3d().direct_space_state
	var thin: Array = []
	var undescribed: Array = []
	var in_road: Array = []
	var open: Array = []
	var painted: Array = []
	var nearest := 99.0
	var not_these: Array[RID] = []          # (what the square, the clock and the church stand before a front is not the front: a bench, a tree in its box)
	for place in [g.world.get("cam_plaza"), g.world.get("reloj"), g.world.get("cam_iglesia")]:
		if place != null and place.body != null:
			not_these.append(place.body.get_rid())
	for casa in g.world.casas:
		var cid := String(casa.id)
		# no ordinary front of the bake has been left standing where it is
		var mid: Vector2 = casa.spot(casa.length / 2.0, 0.0)
		for style in range(MapData.walls.size()):
			var w: Array = MapData.walls[style]
			for o2 in range(0, w.size(), 7):
				var a := Vector2(w[o2], w[o2 + 1])
				var b := Vector2(w[o2 + 2], w[o2 + 3])
				if a.distance_to(b) > 3.0 and absf((b - a).normalized().dot(casa.u)) > 0.95 and Geometry2D.get_closest_point_to_segment(mid, a, b).distance_to(mid) < 1.0 and not painted.has(cid):
					painted.append(cid)
		if casa.boxes < 4:                      # (a blank whitewashed wall on its skirting under its tiles is 5: Calle Cristo 12)
			thin.append("%s: %d" % [cid, casa.boxes])
		if not (casa.has_method("_" + cid) or casa.SPECS.has(cid) or Short.HOUSES.has(cid)):
			undescribed.append(cid)
		var L: float = casa.length
		var before: Vector2 = casa.spot(L / 2.0, 0.3)
		var room: float = MapData.road_edge_dist(before)
		if MapData.road_hit != null:            # (to the asphalt as it is drawn, narrower than the street's nominal width where the fronts close in: the Calle Cristo is 7.5 m wide on paper and 4.4 m between fronts at its far end)
			room = MapData.seg_point(MapData.road_hit, before).distance_to(before) - MapData.fitted_hw(MapData.road_hit)
		nearest = minf(nearest, room)
		if room <= 0.0:
			in_road.append("%s: %.1f m" % [cid, room])
		for k in [0.2, 0.5, 0.8]:
			var from: Vector3 = MapData.at(casa.spot(L * k, 3.0), 1.0)
			var to: Vector3 = MapData.at(casa.spot(L * k, -4.0), 1.0)
			to.y = from.y
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, not_these))
			var reach := 3.0 - from.distance_to(hit["position"]) if not hit.is_empty() else -4.0      # how far out from the front line you are stopped (under 0: inside it)
			if reach < -2.0 or reach > 0.8:
				open.append("%s at %.1f m along: %.2f m" % [cid, L * k, reach])
	_check(g.world.casas.size() == MapData.houses.size() and thin.is_empty(),
		"%d houses built by hand, each on the frame the map gives it, each with its walls and openings (too little of %s; with no line in camunas_casas.gd nor a function of their own: %s)" % [
		g.world.casas.size(), str(thin) if not thin.is_empty() else "none", str(undescribed) if not undescribed.is_empty() else "none"])
	_check(in_road.is_empty(), "the front of each stands out of its street's asphalt as it is drawn (the nearest to it is %.1f m off; in it: %s)" % [nearest, str(in_road) if not in_road.is_empty() else "none"])
	_check(open.is_empty(), "and each front stops whoever walks into it from the street, at a fifth, a half and four fifths of its length (not so: %s)" % (str(open) if not open.is_empty() else "none"))
	_check(painted.is_empty(), "the bake has left no painted front standing where a house built by hand goes (it has at: %s)" % (str(painted) if not painted.is_empty() else "none"))
	# a house the map hands over before anybody has written its line: nothing of it is drawn (a gap in the street, its
	# block as solid as ever: the block's outline is what stops you) and nothing breaks; the first check above names it
	var blank: Dictionary = (MapData.houses[0] as Dictionary).duplicate(true)
	blank["id"] = "nobody_has_described_this_one"
	var ghost = load("res://scripts/casas.gd").new()
	ghost.build(g.world, blank)
	_check(ghost.boxes == 0 and ghost.get_child_count() == 0, "a house of the map with no line yet is built of nothing and breaks nothing: %d pieces, %d meshes (the street shows a gap there; the block stays solid)" % [ghost.boxes, ghost.get_child_count()])
	ghost.free()


## The town clock's tower (reloj.gd): built where the map says, out of every street, solid on its four sides, known to
## the map (nobody is set down or parked in it), and its two dials telling the game's time.
func _reloj_checks() -> void:
	var rl = g.world.reloj
	if rl == null:
		_skipped("the town clock's tower: this town has none (no `reloj` frame nor a place of kind \"tower\" in the map)")
		return
	_check(rl.pieces > 150 and rl.top > 14.0 and rl.top < 19.0 and absf(rl.level - MapData.height(rl.where)) < 1.0,
		"the town clock is built by hand at (%.1f, %.1f): %d pieces, %.1f m across its foot, %.1f m to the cross, on the ground there (%.2f m over its middle)" % [
		rl.where.x, rl.where.y, rl.pieces, rl.a0 * 2.0, rl.top, rl.level - MapData.height(rl.where)])
	var nearest := 99.0
	for q in rl.yard:
		nearest = minf(nearest, MapData.road_edge_dist(q))
	_check(rl.yard.size() == 4 and nearest >= 0.2, "none of its four corners stands in a street: the nearest to the asphalt is %.1f m off" % nearest)
	var space: PhysicsDirectSpaceState3D = T.get_tree().root.get_world_3d().direct_space_state
	var stops: Array = []
	for n: Vector2 in [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]:
		var from: Vector3 = MapData.at(rl.spot(n.x * (rl.a0 + 5.0), n.y * (rl.a0 + 5.0)), 1.0)
		var to: Vector3 = MapData.at(rl.where, 1.0)
		to.y = from.y
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
		stops.append(5.0 - from.distance_to(hit["position"]) if not hit.is_empty() else -9.0)
	_check(stops.all(func(s): return absf(s) < 0.2), "it stops whoever walks into it, on each of its four sides (stopped %s m from each face)" % str(stops.map(func(s): return snappedf(s, 0.01))))
	var room: float = MapData.room_at(rl.spot(0.0, rl.a0 + 1.0))
	var inside: float = MapData.room_at(rl.where)
	_check(absf(room - 1.0) < 0.15 and inside <= rl.a0 + 0.01, "and the map knows it is there: a metre out of its door the nearest wall is %.2f m off (so nobody is set down or parked in it)" % room)
	g.world.set_clock(3.0)
	var at_three: Array = []
	for pair in g.world._hands:
		at_three.append([snappedf(rad_to_deg(pair[0].rotation.z), 0.1), snappedf(rad_to_deg(pair[1].rotation.z), 0.1)])
	g.world.set_clock(9.5)
	var hour_hand: float = rad_to_deg(g.world._hands[0][0].rotation.z) if not g.world._hands.is_empty() else 0.0
	g.world.set_clock(g.clock)
	_check(at_three == [[-90.0, 0.0], [-90.0, 0.0]] and absf(wrapf(hour_hand + 285.0, -180.0, 180.0)) < 0.1, "its two dials tell the game's time: at three both hour hands point to the three and the minutes' stand upright (%s)" % str(at_three))



## The clock's square (plaza.gd): its ground is what the map leaves between the fronts and the streets, the tower
## stands on it, and all that stands on it -- benches, trees in their boxes, lamps -- is off every street and every wall,
## solid, and its lamps are lit with the town's.
func _plaza_checks() -> void:
	var pz = g.world.cam_plaza
	if pz == null:
		_skipped("the clock's square: this town has none (no clock's tower in the map to start it from)")
		return
	var rl = g.world.reloj
	var on_it: bool = pz.floor_ring.size() >= 3 and Geometry2D.is_point_in_polygon(pz._m(-9.0, 0.0), pz.floor_ring) and (rl == null or Geometry2D.is_point_in_polygon(rl.spot(0.0, rl.a0 + 1.0), pz.floor_ring))
	_check(on_it and pz.area > 450.0 and pz.area < 7000.0 and pz.pieces > 300,
		"the clock's square is laid on the ground the map leaves it: %d m2 between the fronts and the streets, %d pieces, the tower's door on it; and %d m2 more of setts in %d pieces between the map's outline of it and the fronts" % [int(pz.area), pz.pieces, int(pz.beyond_area), pz.beyond.size()])
	var lo := INF
	var hi := -INF
	for q in pz.floor_ring:
		lo = minf(lo, MapData.height(q))
		hi = maxf(hi, MapData.height(q))
	_check(pz.benches >= 4 and pz.planters >= 4 and pz.lamps >= 4 and (g.world.cam_iglesia == null or pz.cypresses >= 3) and pz.signs.size() == 2, "on it, %d benches of iron, %d trees in their white boxes (%d of them cypresses, by the church's wall), %d lamp posts and %d no-parking signs at the mouth of the street it runs on into (its ground falls %.1f m from one end to the other: the floor follows it)" % [pz.benches, pz.planters, pz.cypresses, pz.lamps, pz.signs.size(), hi - lo])
	var street := 99.0
	var wall := 99.0
	var off := 0
	for q: Vector2 in pz.yard:
		street = minf(street, MapData.road_edge_dist(q))
		wall = minf(wall, MapData.room_at(q))
		var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
		for more: PackedVector2Array in pz.more_ground:
			on = on or Geometry2D.is_point_in_polygon(q, more)
		if not on or MapData.foot(q) - MapData.height(q) > 0.04:      # (nor on the church's terrace or its steps)
			off += 1
	_check(not pz.yard.is_empty() and street >= 0.5 and wall >= 0.5 and off == 0, "nothing of it stands in a street or in a wall: the nearest to the asphalt is %.1f m off, the nearest to a front %.1f m, and %d of %d are off its own ground" % [street, wall, off, pz.yard.size()])
	var space: PhysicsDirectSpaceState3D = T.get_tree().root.get_world_3d().direct_space_state
	var stopped := 0
	for t in pz.things:
		var mid: Vector3 = MapData.at(t[1], 0.5)
		for way: Vector2 in [pz.across, -pz.across, pz.along, -pz.along]:      # (from whichever side is open: some stand against a wall)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(way.x, 0.0, way.y) * 2.2, mid, 1))
			if not hit.is_empty() and (hit["position"] as Vector3).distance_to(mid) < 0.9:
				stopped += 1
				break
	_check(stopped == pz.things.size(), "each of them stops whoever walks into it (%d of %d)" % [stopped, pz.things.size()])
	var lit := 0
	for t in pz.things:
		if t[0] != "lamp":
			continue
		for h: Vector3 in g.world.lamp_spots:
			if Vector2(h.x, h.z).distance_to(t[1]) < 0.3 and h.y > MapData.height(t[1]) + 3.0:
				lit += 1
				break
	_check(lit == pz.lamps, "and its lamps are lit at dusk with the town's (%d of %d among the lamps lights.gd switches on)" % [lit, pz.lamps])
	_setts_checks()


## The church (iglesia.gd): built over the plot the map keeps for it, its floor at the ground before its doors, solid
## on its four sides; what it stands outside its plot -- the terrace before the west front, its railing, its steps
## and its lamp -- is off every street, and whoever walks is carried up on to the terrace.
func _iglesia_checks() -> void:
	var ig = g.world.cam_iglesia
	if ig == null:
		_skipped("the church: this town's map brings none to build by hand (no `church` frame in it)")
		return
	var at_doors: Array = []
	var worst := 0.0
	for q: Vector2 in ig.doors:
		at_doors.append(snappedf(MapData.foot(q) - ig.level, 0.01))
		worst = maxf(worst, absf(MapData.foot(q) - ig.level))
	_check(ig.pieces > 400 and ig.top > 15.0 and ig.top < 23.0 and ig.bell_top > 14.0 and ig.bell_top < ig.top and ig.doors.size() == 3 and worst < 0.5,
		"the church is built by hand over its plot (%.1f x %.1f m): %d pieces, %.1f m to the cross over its crossing, %.1f m to the top of its bell tower; a metre out of its north, south and west doors whoever walks stands %s m from its floor" % [
		ig.L, ig.D, ig.pieces, ig.top, ig.bell_top, str(at_doors)])
	var streets: Array = []                 # (to the asphalt as it is drawn, as the houses' fronts are measured: the Cuesta de la Iglesia is 7.5 m wide on paper, and narrower between the church and the houses across it)
	var mid: Vector2 = ig.spot(ig.L / 2.0, ig.D / 2.0)
	for s in MapData.segs:
		if s.a.distance_to(mid) < 90.0 or s.b.distance_to(mid) < 90.0:
			streets.append(s)
	var asphalt := func(q: Vector2) -> float:
		var best := 99.0
		for s in streets:
			best = minf(best, MapData.seg_point(s, q).distance_to(q) - MapData.fitted_hw(s))
		return best
	var street := 99.0
	for q: Vector2 in ig.yard:
		street = minf(street, asphalt.call(q))
	var door_street := 99.0
	for q: Vector2 in ig.doors:
		door_street = minf(door_street, asphalt.call(q))
	_check(street >= 0.3 and door_street > 0.3, "nothing of it stands in a street: of the %d posts, steps and lamp posts it has outside its plot the nearest to the asphalt as it is drawn is %.1f m off (its terrace goes %.1f m west of the front), and the nearest of its doors %.1f m" % [
		ig.yard.size(), street if not ig.yard.is_empty() else 0.0, ig.terrace, door_street])
	var space: PhysicsDirectSpaceState3D = T.get_tree().root.get_world_3d().direct_space_state
	var stops: Array = []
	for ray: Array in [[Vector3(10.0, 2.5, -4.0), Vector3(10.0, 2.5, 10.0), 0.85 + 4.0], [Vector3(10.0, 2.5, ig.D + 4.0), Vector3(10.0, 2.5, 10.0), 4.0 + ig.s_in],
			[Vector3(ig.L + 5.0, 2.5, 3.0), Vector3(20.0, 2.5, 3.0), 5.0], [Vector3(-2.5, 2.5, 8.6), Vector3(10.0, 2.5, 8.6), 2.5],
			[Vector3(27.0, 2.5, -4.0), Vector3(27.0, 2.5, 10.0), 4.0], [Vector3(3.0, 2.5, ig.D + 3.0), Vector3(3.0, 2.5, 14.0), 3.0 + ig.D - ig.tw.end.y]]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(ig.to_global(ray[0]), ig.to_global(ray[1]), 1))
		stops.append(snappedf(ig.to_global(ray[0]).distance_to(hit["position"]) - float(ray[2]), 0.01) if not hit.is_empty() else -99.0)
	_check(stops.all(func(s): return absf(s) < 0.6), "it stops whoever walks into it: north wall, south wall, chapel, west front, north transept and bell tower (stopped %s m from each)" % str(stops))
	if ig.terrace > 0.0:
		var up: float = MapData.foot(ig.spot(-ig.terrace / 2.0, 9.0)) - ig.level
		var south: float = MapData.foot(ig.spot(10.0, ig.D + 1.0)) - ig.level
		var behind: float = ig.level - MapData.height(ig.spot(-ig.terrace - 2.4, 9.0))      # (a metre into the asphalt of the street behind)
		_check(absf(up) < 0.02 and absf(south) < 0.02 and behind > 1.0 and behind < 2.5,
			"the church stands on its terrace over the street behind it (Luis, 7 Dec 2026: a metre or two): whoever walks before the west door or along the south side stands on its floor, level with the church's (%.2f and %.2f m from it), %.2f m over the asphalt of the Cuesta de la Iglesia" % [up, south, behind])
		var head: Vector2 = ig.stair[0]
		var tail: Vector2 = ig.stair[1]
		var hs: Array = []
		var falls := true
		for k in range(9):
			hs.append(snappedf(MapData.foot(head.lerp(tail, k / 8.0)) - ig.level, 0.01))
			if k > 0 and float(hs[k]) > float(hs[k - 1]) + 0.005:
				falls = false
		var a3 := Vector3(head.x, MapData.foot(head) + 0.9, head.y)
		var b3 := Vector3(tail.x, MapData.foot(tail) + 0.9, tail.y)
		var open: bool = space.intersect_ray(PhysicsRayQueryParameters3D.create(a3, b3, 1)).is_empty() and space.intersect_ray(PhysicsRayQueryParameters3D.create(b3, a3, 1)).is_empty()
		_check(absf(float(hs[0])) < 0.03 and absf(MapData.foot(tail) - MapData.height(tail)) < 0.1 and float(hs[8]) < -0.6 and falls and open,
			"whoever walks takes its steps down to the street at the corner of the Calle Tercia: from the terrace's floor to the ground, never up on the way (%s m from the floor), with nothing in the way, %.1f m off the asphalt at their foot" % [str(hs), asphalt.call(tail)])
		var lifted := 0.0
		var spots := 0
		for s in streets:
			if s.a.distance_to(mid) > 45.0 and s.b.distance_to(mid) > 45.0:
				continue
			var along: Vector2 = (s.b - s.a).normalized()
			var t := 0.0
			while t <= s.a.distance_to(s.b):
				for side: float in [-1.0, 1.0]:
					var q: Vector2 = s.a + along * t + along.orthogonal() * side * (MapData.fitted_hw(s) + 0.9)
					lifted = maxf(lifted, MapData.foot(q) - MapData.height(q))
					spots += 1
				t += 0.5
		_check(lifted < 0.3, "and whoever strolls along the streets round it, 0.9 m off their asphalt, stays down in the street: at none of %d spots is anybody lifted on to the terrace (%.2f m over the ground at most)" % [spots, lifted])
		var lit := 0
		for q: Vector2 in ig.lamps:
			for h: Vector3 in g.world.lamp_spots:
				if Vector2(h.x, h.z).distance_to(q) < 0.3:
					lit += 1
					break
		_check(ig.lamps.size() == 2 and lit == 2, "and the terrace's %d lamp posts are lit at dusk with the town's" % ig.lamps.size())
	else:
		_skipped("the church's terrace: the streets round it leave it no room")



## The streets paved in setts (empedrado.gd): there is one by the clock's square, its bollards stand off every
## roadway and stop whoever walks into them, and nobody strolling along it walks into one.
func _setts_checks() -> void:
	var em: Dictionary = g.world.cam_empedrado
	var pz = g.world.cam_plaza
	var co: Dictionary = em.get("concrete", {})
	if int(co.get("streets", 0)) > 0:               # (streets of concrete: only their ground is other; cars use them and their pavements are still a step down)
		var by_church := 999.0
		var open := 0
		var asked := 0
		var ruled := 0
		var ch: Vector2 = Vector2(float(MapData.church["o"][0]), float(MapData.church["o"][1])) if MapData.church.has("o") else Vector2.INF
		for s in MapData.segs:
			var kind := int(s.road.get("paved", 0))
			if int(s.road["k"]) != 0 or (kind != 4 and kind != 5) or s.a.distance_to(s.b) < 0.5:
				continue
			asked += 1
			ruled += 1 if kind == 4 else 0
			by_church = minf(by_church, MapData.seg_point(s, ch).distance_to(ch))
			if MapData.drivable(s) and not g.traffic.quiet(s) and not MapData.level_paving(s.road):
				open += 1
		_check(float(co["metres"]) > 50.0 and open == asked and (ruled == 0 or (float(co["strip"]) > 40.0 and int(co["turns"]) >= 40 and float(co["kerb"]) > 40.0)),
			"the streets round the church are of concrete (%d m of %d streets, the nearest %.1f m from the church's corner), open to cars and with their kerbs (%d of %d stretches); %d of those stretches are painted: %d m of white strip down the middle in %d pieces (cut where another street meets it), a blue line along each edge and a white one outside it that turns %d times, between %d m of kerb painted blue" % [int(co["metres"]), int(co["streets"]), by_church, open, asked, ruled, int(co["strip"]), int(co["pieces"]), int(co["turns"]), int(co["kerb"])])
	if int(em.get("streets", 0)) == 0:
		_skipped("streets paved in setts: the map has none")
		return
	var posts: PackedVector2Array = em["bollards"]
	var Setts = load("res://scripts/camunas_empedrado.gd")
	var by_square := 99.0
	var marked := 0
	var paved: Array = []
	for s in MapData.segs:
		if int(s.road["k"]) == 0 and int(s.road.get("paved", 0)) == 3:
			paved.append(s)
			by_square = minf(by_square, MapData.seg_point(s, pz.origin).distance_to(pz.origin))
	_check(by_square < 12.0 and float(em["metres"]) > 50.0 and posts.size() >= 20,
		"the street by the clock is paved in setts with brick along its sides (%d m of %d streets, the nearest %.1f m from the tower), between %d bollards" % [int(em["metres"]), int(em["streets"]), by_square, posts.size()])
	var roadway := 99.0
	var wall := 99.0
	var start := 99.0
	var space: PhysicsDirectSpaceState3D = T.get_tree().root.get_world_3d().direct_space_state
	var stopped := 0
	for q in posts:
		for s in MapData.segs:
			if int(s.road["k"]) == 0 and (s.a.distance_to(q) < 60.0 or s.b.distance_to(q) < 60.0):
				roadway = minf(roadway, MapData.seg_point(s, q).distance_to(q) - (Setts.half_at(s, q) if Setts.is_paved(s.road) else MapData.fitted_hw(s)))      # (its own setts, and the asphalt of the others as it is drawn)
		wall = minf(wall, MapData.room_at(q))
		if g.world.reloj != null:
			start = minf(start, (g.world.reloj.spot(0.0, g.world.reloj.a0 + 1.4) as Vector2).distance_to(q))
		var mid: Vector3 = MapData.at(q, 0.5)
		for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(way.x, 0.0, way.y) * 0.8, mid, 1))
			if not hit.is_empty() and (hit["position"] as Vector3).distance_to(mid) < 0.3:
				stopped += 1
				break
	_check(roadway >= 0.1 and wall >= 1.0 and start > 1.2 and stopped == posts.size(),
		"its bollards stand off the setts and off the other streets' asphalt (the nearest %.2f m outside them), with pavement behind them (%.1f m at the least), none before the tower's door (%.1f m from where a game begins), and each stops whoever walks into it (%d of %d)" % [roadway, wall, start, stopped, posts.size()])
	var walked := 0.0                       # along it where the neighbours and the dogs stroll (game.gd, perros.gd): 0.9 m off the setts, or as near that as the fronts leave
	var bumped := 0
	for s in paved:
		var d: Vector2 = s.b - s.a
		var n := Vector2(-d.y, d.x).normalized()
		var steps := maxi(1, int(d.length() / 0.4))
		for k in range(steps + 1):
			var on: Vector2 = s.a + d * (float(k) / steps)
			for side: float in [-1.0, 1.0]:
				var at: Vector2 = on + n * side * clampf(MapData.fitted_hw(s) + 0.9, 0.9, maxf(0.9, minf(float(MapData.clr[s.na]), float(MapData.clr[s.nb])) - 0.55))
				for q in posts:
					if q.distance_to(at) < 0.45:
						bumped += 1
		walked += d.length() * 2.0
	_check(bumped == 0, "nobody strolling along it walks into one (%d m of both its sides walked, %d spots within 45 cm of a bollard)" % [int(walked), bumped])



## The morning of the Pecados y Danzantes (fiesta.gd): there from half past nine to half past one and at no other
## hour, where the clock says and nowhere else, and all morning long nobody in a street, in a wall, in a bench, off
## the square's ground or at the foot of the clock tower where a game starts.
func _fiesta_checks() -> void:
	var fi = g.pecados
	var pz = g.world.cam_plaza
	if fi == null or fi.pz == null or pz == null:
		_skipped("the morning of the Pecados y Danzantes: no clock's square in this town")
		return
	fi.on = true
	fi.hold = -1.0
	var away := 0
	for hour: float in [8.0, 15.0, 9.49, 13.5, 2.0]:
		fi.apply(hour, 0.0, true)
		var seen := 0
		for f in fi.figs:
			if f.visible:
				seen += 1
		var somewhere := 0
		for i in range(fi.N):
			if fi.where(i, hour) != Vector2.INF:
				somewhere += 1
		if not fi.present(hour) and seen == 0 and somewhere == 0:
			away += 1
	fi.pose_at(10.5)
	var there := 0
	var apart := 0
	var same := 0
	for i in range(fi.figs.size()):
		var f = fi.figs[i]
		if f.visible:
			there += 1
		if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0:
			apart += 1
		if (f.p as Vector2).distance_to(fi.where(i, 10.5)) < 0.01 and fi.where(i, 10.5) == fi.where(i, 10.5):
			same += 1
	_check(bool(fi.get_meta("as_played", false)) and away == 5 and fi.present(10.5) and fi.figs.size() == fi.N and there == fi.N and apart == fi.N and same == fi.N,
		"the Pecados y Danzantes are in the clock's square from 9:30 to 13:30 and at no other hour (nobody at 8:00, 15:00, 9:29, 13:30 or 2:00: %d of 5); at 10:30 all %d are there (%d), none a neighbour or in anybody's way (%d), each where the clock says (%d); with the clock going they are all made and out within 45 ticks, a few at each (%s); drawing them all takes %d pieces" % [away, fi.N, there, apart, same, fi.get_meta("as_played", false), fi.drawn()])
	# all morning long, every half second: where everybody is
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var door: Vector2 = g.world.reloj.spot(0.0, g.world.reloj.a0 + 0.8)
	var church: Vector2 = pz._m(fi.PASS[0].x, fi.PASS[0].y)       # (where they come out of the church and go back into it: in its doorway, so at its wall)
	var at_door := 99.0
	if g.world.cam_iglesia != null:
		for q: Vector2 in g.world.cam_iglesia.doors:
			at_door = minf(at_door, q.distance_to(church))
	var worst := {"street": [99.0, ""], "wall": [99.0, ""], "thing": [99.0, ""], "start": [99.0, ""], "door": [99.0, ""], "jump": [0.0, ""]}
	var off := 0
	var off_at := ""
	var steps := int((fi.TO - fi.FROM) * fi.HOUR * 2.0)
	var before := PackedVector2Array()
	before.resize(fi.N)
	before.fill(Vector2.INF)
	for k in range(steps):
		var hour: float = fi.FROM + (k * 0.5) / fi.HOUR
		for i in range(fi.N):
			var q: Vector2 = fi.where(i, hour)
			var was: Vector2 = before[i]
			before[i] = q
			if q == Vector2.INF:
				continue
			var rel := q - (pz.origin as Vector2)
			var tag := "%s at %d s (%.1f, %.1f)" % [fi.CAST[i], k / 2, rel.dot(pz.along), rel.dot(pz.across)]
			if was != Vector2.INF and q.distance_to(was) > float(worst["jump"][0]):
				worst["jump"] = [q.distance_to(was), tag]
			var d := MapData.road_edge_dist(q)
			if d < float(worst["street"][0]):
				worst["street"] = [d, tag]
			d = MapData.room_at(q)
			if d < float(worst["wall"][0]) and q.distance_to(church) > 1.6:
				worst["wall"] = [d, tag]
			for t in pz.things:
				d = (t[1] as Vector2).distance_to(q)
				if d < float(worst["thing"][0]):
					worst["thing"] = [d, tag + " by a " + String(t[0])]
			if spawn != null and (spawn as Vector2).distance_to(q) < float(worst["start"][0]):
				worst["start"] = [(spawn as Vector2).distance_to(q), tag]
			if door.distance_to(q) < float(worst["door"][0]):
				worst["door"] = [door.distance_to(q), tag]
			var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
			for more: PackedVector2Array in pz.more_ground:
				on = on or Geometry2D.is_point_in_polygon(q, more)
			if not on or MapData.foot(q) - MapData.height(q) > 0.04:
				off += 1
				if off_at == "":
					off_at = tag
	_check(float(worst["street"][0]) >= 0.5 and float(worst["wall"][0]) >= 0.5 and float(worst["thing"][0]) >= 0.8 and off == 0 and at_door < 1.3,
		"all morning long nobody is in a street, in a wall or in what stands in the square: the nearest to the asphalt %.1f m off (%s), to a front %.1f m (%s), to a bench, a lamp or a tree's box %.1f m (%s); %d times somebody is off the square's own ground%s; they come and go by a door of the church (%.1f m from where the church says it is)" % [worst["street"][0], worst["street"][1], worst["wall"][0], worst["wall"][1], worst["thing"][0], worst["thing"][1], off, (" (first: " + off_at + ")") if off > 0 else "", at_door])
	_check(float(worst["start"][0]) >= 4.0 and float(worst["door"][0]) >= 4.0 and float(worst["jump"][0]) < 5.0,
		"the foot of the clock tower stays clear, and nobody is suddenly somewhere else: the nearest to where a game starts %.1f m (%s), to the tower's door %.1f m (%s); the most anybody moves in half a second, %.1f m (%s)" % [worst["start"][0], worst["start"][1], worst["door"][0], worst["door"][1], worst["jump"][0], worst["jump"][1]])
	# the gunman: the shotgun straight up as each salva goes off, the flash and the smoke; broken open after it; and
	# not up in between
	var gun = fi.figs[fi.GUN]
	var worn: Dictionary = gun.get_meta("fiesta")
	var barrel: Node3D = worn["mano_d"]
	var ups := 0
	var flashes := 0
	for s in fi.salvas:
		fi.pose_at(fi.FROM + (float(s) + 0.05) / fi.HOUR)
		if gun.visible and barrel.global_transform.basis.y.normalized().y > 0.97:
			ups += 1
		if fi._flash != null and fi._flash.visible and fi._flash.global_position.y > gun.global_position.y + 1.8:
			flashes += 1
	fi.pose_at(fi.FROM + (float(fi.salvas[0]) + 3.2) / fi.HOUR)
	var loads: bool = (worn["escopeta"][1] as Node3D).visible and not (worn["escopeta"][0] as Node3D).visible and barrel.global_transform.basis.y.normalized().y < 0.6 and fi._smoke != null and not fi._smoke.visible
	fi.pose_at(fi.FROM + (float(fi.salvas[3]) - 4.5) / fi.HOUR)
	var rests: bool = (worn["escopeta"][0] as Node3D).visible and barrel.global_transform.basis.y.normalized().y < -0.4 and not fi._flash.visible
	_check(ups == fi.salvas.size() and flashes == fi.salvas.size() and loads and rests,
		"the gunman fires every salva straight up at the sky (%d of %d, the flash over his head at %d), then breaks the shotgun open to load it (%s), and carries it shut in between, its muzzles down at the ground (%s)" % [ups, fi.salvas.size(), flashes, loads, rests])
	fi.hold = -1.0
	fi.apply(10.5, 0.0, true)


## The Pecados y Danzantes (fiesta_trajes.gd), as the picture mode stood them: each is one of the town's figures in its
## costume, nobody the game counts as a neighbour, with a mask that lifts.
func _corpus_checks(stood: Array) -> void:
	if stood.is_empty():
		_skipped("the Pecados y Danzantes: no clock's square in this town to stand them in")
		return
	var Trajes = load("res://scripts/camunas_fiesta_trajes.gd")
	var masks := 0
	var lifts := 0
	var afoot := 0
	var apart := 0
	var most := 0
	var by_role := {}
	var shared := true
	var masked := 0
	var bare := 0
	for f in stood:
		var worn: Dictionary = f.get_meta("fiesta")
		var mask = worn["careta"]
		if String(worn["role"]) == "escopetero":
			bare += 1 if mask == null and (worn.get("escopeta", []) as Array).size() == 2 else 0
		else:
			masked += 1
		if mask != null and is_instance_valid(mask) and mask.get_parent() == f.neck and (mask as MeshInstance3D).mesh != null:
			masks += 1
			var was: bool = Trajes.is_careta_up(worn)
			Trajes.careta_up(worn, true)
			var up: bool = Trajes.is_careta_up(worn) and (mask as Node3D).rotation.x < -0.5
			Trajes.careta_up(worn, false)
			if up and not Trajes.is_careta_up(worn) and (mask as Node3D).rotation.x == 0.0:
				lifts += 1
			Trajes.careta_up(worn, was)
			if by_role.has(worn["role"]) and by_role[worn["role"]] != (mask as MeshInstance3D).mesh:
				shared = false
			by_role[worn["role"]] = (mask as MeshInstance3D).mesh
		if absf(f.global_position.y - MapData.foot(f.p)) < 0.01:
			afoot += 1
		if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0:
			apart += 1
		var drawn := 0
		var todo: Array = [f]
		while not todo.is_empty():
			var node: Node = todo.pop_back()
			if node is MeshInstance3D and (node as MeshInstance3D).visible:
				drawn += 1
			for c in node.get_children():
				todo.append(c)
		most = maxi(most, drawn)
	_check(masks == masked and lifts == masked and bare == 1, "each of the Pecados y Danzantes wears a mask on the head that lifts to the forehead and comes down again (%d of %d masks, %d lift); their gunman goes bare-faced, a shotgun in his hands that breaks open (%d)" % [masks, masked, lifts, bare])
	_check(afoot == stood.size() and apart == stood.size(), "they stand on the ground and are nobody the game counts as a neighbour or bumps into (%d and %d of %d)" % [afoot, apart, stood.size()])
	_check(shared and most <= 24, "those of one role share one mask's mesh, and none is more than 24 pieces to draw (the most: %d)" % most)

## Whoever stops to watch (fiesta_publico.gd): a dozen neighbours along both sides of the square all morning and at no
## other hour, nobody the game counts; never in a street, a wall, a bench or a lamp, at the foot of the clock tower, nor
## in the way of a Danzante or a Pecado; and their remarks: one at a time, the old ones' only from the old.
func _publico_checks() -> void:
	var fi = g.pecados
	var pz = g.world.cam_plaza
	if fi == null or fi.pz == null or pz == null or fi.publico == null:
		_skipped("the festival's onlookers: no clock's square in this town")
		return
	var pu = fi.publico
	var n: int = pu.count()
	fi.on = true
	fi.hold = -1.0
	var away := 0
	for hour: float in [8.0, 15.0, 13.5]:
		fi.apply(hour, 0.0, true)
		var seen := 0
		for f in pu.figs:
			seen += 1 if f.visible else 0
		for k in range(n):
			seen += 1 if pu.where(k, hour) != Vector2.INF else 0
		away += 1 if seen == 0 else 0
	fi.pose_at(10.5)
	var there := 0
	var apart := 0
	var sides := {-1: 0, 1: 0}
	for k in range(pu.figs.size()):
		var f = pu.figs[k]
		there += 1 if f.visible and (f.p as Vector2).distance_to(pu.where(k, 10.5)) < 0.01 else 0
		apart += 1 if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0 else 0
		sides[int(signf(pu.slots[k].y))] += 1
	_check(n >= 8 and away == 3 and pu.figs.size() == n and there >= n - 1 and apart == n and int(sides[-1]) >= 3 and int(sides[1]) >= 3,
		"%d neighbours stop to watch the dance from both sides of the square (%d to the north, %d to the south), there at 10:30 (%d) and at no hour but the morning's (nobody at 8:00, 15:00 or 13:30: %d of 3), none of them anybody the game counts or bumps into (%d)" % [n, sides[-1], sides[1], there, away, apart])
	# all morning long, every half second
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var worst := {"street": [99.0, ""], "wall": [99.0, ""], "thing": [99.0, ""], "start": [99.0, ""], "dancer": [99.0, ""], "jump": [0.0, ""]}
	var off := 0
	var least := n
	var comes := 0
	var steps := int((fi.TO - fi.FROM) * fi.HOUR * 2.0)
	var before := PackedVector2Array()
	before.resize(n)
	before.fill(Vector2.INF)
	for s in range(steps):
		var hour: float = fi.FROM + (s * 0.5) / fi.HOUR
		var theirs: Array = []
		for i in range(fi.N):
			var q: Vector2 = fi.where(i, hour)
			if q != Vector2.INF:
				theirs.append(q)
		var here := 0
		for k in range(n):
			var q: Vector2 = pu.where(k, hour)
			var was: Vector2 = before[k]
			before[k] = q
			if q == Vector2.INF:
				continue
			here += 1
			if was == Vector2.INF and s > 0:
				comes += 1
			var rel := q - (pz.origin as Vector2)
			var tag := "at %d s (%.1f, %.1f)" % [s / 2, rel.dot(pz.along), rel.dot(pz.across)]
			if was != Vector2.INF and q.distance_to(was) > float(worst["jump"][0]):
				worst["jump"] = [q.distance_to(was), tag]
			var d := MapData.road_edge_dist(q)
			if d < float(worst["street"][0]):
				worst["street"] = [d, tag]
			d = MapData.room_at(q)
			if d < float(worst["wall"][0]):
				worst["wall"] = [d, tag]
			for t in pz.things:
				d = (t[1] as Vector2).distance_to(q)
				if d < float(worst["thing"][0]):
					worst["thing"] = [d, tag + " by a " + String(t[0])]
			if spawn != null and (spawn as Vector2).distance_to(q) < float(worst["start"][0]):
				worst["start"] = [(spawn as Vector2).distance_to(q), tag]
			for o: Vector2 in theirs:
				if o.distance_to(q) < float(worst["dancer"][0]):
					worst["dancer"] = [o.distance_to(q), tag]
			var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
			for more: PackedVector2Array in pz.more_ground:
				on = on or Geometry2D.is_point_in_polygon(q, more)
			off += 0 if on else 1
		if s > 120 and s < 840:
			least = mini(least, here)
	_check(float(worst["street"][0]) >= 0.5 and float(worst["wall"][0]) >= 0.5 and float(worst["thing"][0]) >= 0.8 and float(worst["dancer"][0]) >= 0.8 and float(worst["start"][0]) >= 4.0 and off == 0 and float(worst["jump"][0]) < 1.5 and least >= n - 2 and comes > n,
		"all morning long none of them is in a street (the nearest %.1f m off, %s), in a wall (%.1f m, %s), in a bench, a lamp or a tree's box (%.1f m, %s), in a Danzante's or a Pecado's way (%.1f m, %s) or by where a game starts (%.1f m); %d times off the square's ground; nobody is suddenly somewhere else (%.1f m in half a second at the most); never fewer than %d are watching, and somebody goes and somebody comes (%d arrivals)" % [worst["street"][0], worst["street"][1], worst["wall"][0], worst["wall"][1], worst["thing"][0], worst["thing"][1], worst["dancer"][0], worst["dancer"][1], worst["start"][0], off, worst["jump"][0], least, comes])
	# what they say: three minutes of the morning as the clock goes
	pu.said.clear()
	var two := 0
	var t := 60.0
	fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
	while t < 240.0:
		t += 0.1
		fi.apply(fi.FROM + t / fi.HOUR, 0.1, true)
		var talking := 0
		for f in pu.figs:
			talking += 1 if f.is_barking() else 0
		two += 1 if talking > 1 else 0
	var lines = Loc.t(pu.KEY)
	var known: bool = lines is Array and (lines as Array).size() == 16
	var wrong := 0
	var who := {}
	var what := {}
	for e in pu.said:
		who[e[1]] = true
		what[e[2]] = true
		if pu.OLD.has(e[2]) and not String(pu.figs[e[1]].voice).begins_with("old"):
			wrong += 1
	var n_said: int = pu.said.size()
	fi.apply(fi.FROM + 300.0 / fi.HOUR, 0.1, true)                # (the clock put on a minute: nobody says anything for it)
	_check(known and n_said >= 18 and n_said <= 26 and two == 0 and wrong == 0 and who.size() >= 5 and what.size() >= 6 and pu.said.size() == n_said,
		"they say what they think of it (%d remarks in three minutes, by %d of them, %d different ones of the 16 written), never two of them at once (%d times), and the ones of somebody old only from the old (%d from anybody else); nothing is said for the clock being put on" % [n_said, who.size(), what.size(), two, wrong])
	fi.hold = -1.0
	fi.apply(10.5, 0.0, true)


## What the town puts up for the festival (fiesta_adornos.gd) and what it sounds like (fiesta_son.gd): the hanging is
## on the clock tower's face away from its door, nearly square; the strings, the cloths and the carpet are there;
## nothing hangs low enough to walk into or over where a game starts; and each sound goes off once when its moment
## comes, and not at all when the clock is put on.
func _adornos_checks() -> void:
	var fi = g.pecados
	if fi == null or fi.pz == null:
		_skipped("the festival's decorations and sounds: no clock's square in this town")
		return
	var booted: bool = fi.on and fi.adornos != null             # (put up as the game starts, the way a game has them)
	fi.decorate()
	var ad = fi.adornos
	var rl = g.world.reloj
	var face: float = ((ad.hanging as Vector2) - (rl.where as Vector2)).dot(rl.door_out)
	_check(ad.hanging != Vector2.INF and face < -float(rl.a0) * 0.8 and ad.hanging_wide > 3.2 and ad.hanging_tall > 3.0 and absf(ad.hanging_wide - ad.hanging_tall) < 0.7,
		"the hanging is on the clock tower's middle body, on the face away from its door (%.1f m behind its middle), nearly square: %.1f m across, %.1f m down" % [-face, ad.hanging_wide, ad.hanging_tall])
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var low := 99.0
	var near := 99.0
	for o in ad.over:
		low = minf(low, float(o[1]))
		if spawn != null:
			near = minf(near, (o[0] as Vector2).distance_to(spawn))
	var kinds := 0
	for kind in ad.STANDARDS:
		kinds += 1 if int(ad.standards.get(kind, 0)) > 0 else 0
	var hung := 0
	for kind in ad.standards:
		hung += int(ad.standards[kind])
	_check(booted and ad.garlands >= 6 and ad.bunches >= 2 and ad.strings >= 3 and ad.flags >= 80 and ad.crowns >= 1 and ad.cloths >= 3 and kinds == 3 and hung >= 6 and ad.chalice != Vector2.INF and ad.carpet > 20.0 and ad.petals >= 100 and low >= ad.CLEAR and near >= 5.0 and ad.tris < 40000,
		"%d garlands of flowers from front to front (a bunch of flowers hanging from %d of them) and between them %d strings of paper flags (%d flags, %d crowns of flowers); %d standards on the fronts (turquoise, black with the chalice, red: %d of 3 kinds; the black one found: %s), %d cloths on the balconies and windows; a carpet of herbs %d m long down the walk and %d petals by it; the lowest any of it hangs is %.1f m (no lower than %.1f, over the tallest tractor), none of it within %.1f m of where a game starts; %d triangles in all" % [ad.garlands, ad.bunches, ad.strings, ad.flags, ad.crowns, hung, kinds, "yes" if ad.chalice != Vector2.INF else "no", ad.cloths, int(ad.carpet), ad.petals, low, ad.CLEAR, near, ad.tris])
	var where := ""
	for s in ad.standard_at:
		var rel: Vector2 = (s[0] as Vector2) - (fi.pz.origin as Vector2)
		where += " %s(%.0f,%.0f)" % [String(s[1]).substr(0, 1), rel.dot(fi.pz.along), rel.dot(fi.pz.across)]
	print("  (standards:%s)" % where)
	var sn = fi.son
	var long := 0
	for name in ["danza", "salva", "grunido"]:
		var st: AudioStreamWAV = sn.sound(name)
		if st != null and st.get_length() > 0.9 and st.data.size() > 20000:
			long += 1
	var howl: AudioStream = sn.sound("aullido")
	var wolf: bool = howl is AudioStreamOggVorbis and howl.get_length() > 2.0 and howl.get_length() < 4.6 and not (howl as AudioStreamOggVorbis).loop
	sn.played.clear()
	var t0: float = fi.SALVAS_0[0]
	var t := t0 - 0.4
	while t < t0 + 0.9:                                       # the clock going over a salva: one bang, and the growls after it
		fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
		t += 0.05
	var once := int(sn.played.get("salva", 0)) == 1 and int(sn.played.get("grunido", 0)) == 1
	var danced: bool = sn.drum.playing
	fi.apply(fi.FROM + 200.0 / fi.HOUR, 0.05, true)             # ...and put on two minutes at once: nothing
	fi.apply(8.0, 0.05, true)
	_check(long == 3 and (sn.sound("danza") as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and once and danced and int(sn.played.get("salva", 0)) == 1 and not sn.drum.playing,
		"its sounds are made here (%d of 3: the dance's loop, the salva, the growls); as the clock goes over a salva it goes off once and the growls after it (%s), the dance sounding (%s); put on at a stroke nothing goes off, and out of hours the dance is silent (%s)" % [long, once, danced, not sn.drum.playing])
	sn.played.clear()
	var run1: float = fi.RUN_FIRST + fi.RUN_EVERY
	t = run1 + 1.6
	while t < run1 + 2.5:                                     # the clock going over the Pecado Mayor's setting off
		fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
		t += 0.05
	var howled := int(sn.played.get("aullido", 0))
	var alone: bool = howled == 1 and int(sn.played.get("coro", 0)) == 0
	fi.apply(8.0, 0.05, true)
	_check(wolf and alone,
		"the Pecado Mayor's howl is the wolf's, the recording in assets/audio/aullido.ogg (%s, %.1f s), not the one made here; it goes off once as he sets off, and alone (%d, %s)" % [wolf, howl.get_length() if howl != null else 0.0, howled, alone])
	var pack: AudioStream = sn.sound("coro")
	var wolves: bool = pack is AudioStreamOggVorbis and pack != howl and pack.get_length() > 3.0 and pack.get_length() < 5.2 and not (pack as AudioStreamOggVorbis).loop
	var times: Array = []
	for at: float in [fi.RUN_FIRST, fi.RUN_FIRST + 12.0 * fi.RUN_EVERY, fi.T_OUT, fi.RUN_FIRST + 2.0 * fi.RUN_EVERY]:
		sn.played.clear()
		t = at - 0.3
		while t < at + 2.6:                                   # the clock going over the beginning of a round of runs, their going, and any other run
			fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
			t += 0.05
		times.append(int(sn.played.get("coro", 0)) * 10 + int(sn.played.get("aullido", 0)))
		fi.apply(8.0, 0.05, true)
	_check(wolves and times == [10, 10, 10, 0] and fi.RUN_EVERY + 2.0 - fi.CHORUS_AFTER > pack.get_length() + 5.0,
		"all the Pecados howl together, the pack's recording in assets/audio/aullido_coro.ogg (%s, %.1f s): once as each of the two rounds of runs begins and once as they go, at no other run, and it is over well before the Pecado Mayor's own (%s)" % [wolves, pack.get_length() if pack != null else 0.0, str(times)])
	var loud := 0                                             # (close by, a player in the world is turned up to +3 dB whatever its volume: all of them at once, with the sliders at their top, went over full scale)
	for one: Array in [["aullido", -2.0], ["coro", -3.0], ["salva", 0.0], ["grunido", -4.0]]:
		sn.play(one[0], one[1])
	for p: AudioStreamPlayer3D in sn._one:
		p.stop()
		loud += 1 if p.max_db > minf(0.0, p.volume_db + 1.0) + 0.001 else 0
	sn.played.clear()
	_check(loud == 0 and sn._one.size() == 4 and sn.drum.max_db <= sn.drum.volume_db + 0.001,
		"however near you stand none of its sounds is turned up over 0 dB, nor more than a decibel over its own volume (%d of %d are), and the drum not at all (%.0f dB of %.0f)" % [loud, sn._one.size(), sn.drum.max_db, sn.drum.volume_db])


## Nobody is anybody else's double (the user, 7 Dec 2026: «randomiza la cara, piel (ningún marrón/negro) y color de
## pelo (ningún color chillón/no natural) de los personajes, que no sean todos iguales»): the festival's thirty-one
## each with their own face, the same every time; and of a few hundred neighbours of each kind, and of the
## municipal police, nobody with a skin that is not light or medium or with hair of a colour hair does not come in.
func _caras_checks() -> void:
	var fi = g.pecados
	var Trajes = load("res://scripts/camunas_fiesta_trajes.gd")
	var faces := {}
	var same := 0
	var fair := 0
	var bearded := 0
	for i in range(fi.N):
		var role: String = fi.CAST[i]
		var n: int = 0 if i == fi.GUN else (i if i < fi.PEC else i - fi.PEC)
		var a: Dictionary = Trajes.look(role, n)
		var b: Dictionary = Trajes.look(role, n)
		if a == b and i < fi.figs.size() and fi.figs[i].look.get("skin") == a["skin"] and fi.figs[i].look.get("eyes") == a["eyes"]:
			same += 1
		if Trajes.SKINS.has(a["skin"]) and Trajes.HAIRS.has(a["brow_color"]) and (a["hair"] == null or Trajes.HAIRS.has(a["hair"])):
			fair += 1
		if int(a["face"]) != 0:
			bearded += 1
		faces["%s|%s|%s|%s|%s|%s|%s" % [a["skin"], a["eyes"], a["eye_color"], a["nose"], a["brows"], a["brow_color"], a["face"]]] = true
	var skins := {}
	for i in range(fi.N):
		skins[fi.figs[i].look.get("skin")] = true
	_check(same == fi.N and fair == fi.N and faces.size() == fi.N and skins.size() >= 6 and bearded >= 3 and bearded <= 12 and int(Trajes.look("madama")["face"]) == 0 and Trajes.look("escopetero")["hair"] != null,
		"the festival's %d each have their own face (%d different ones; %d skins, all light or medium, %d of %d; a moustache or a beard on %d, none on the Madama), the same whenever they are made (%d), and the gunman his own hair" % [fi.N, faces.size(), skins.size(), fair, fi.N, bearded, same])

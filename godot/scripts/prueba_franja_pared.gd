extends RefCounted
## Strips of asphalt between a pavement and the wall behind it, all over the town (the user, 25 Dec 2026, of the
## Teniente Infante: «Algunas aceras tienen como una linea de asfalto encima»): python tools/run_tests.py lote=franja-pared
## (It goes by the walls you bump into: a house whose ground floor stands back under its upper floors is not seen by it.)
## Every metre of every street, to both sides: the wall at the foot of the houses, and from the kerb to it what is drawn.
const STEP := 0.05
const WIDE := 0.15

func _slab(p: Vector2) -> bool:
	for t in MapData._slab_cells.get(Vector2i(floori(p.x / MapData.SLAB_CELL), floori(p.y / MapData.SLAB_CELL)), PackedInt32Array()):
		var q: int = t * 4
		if p.x < MapData._slab_box[q] or p.y < MapData._slab_box[q + 1] or p.x > MapData._slab_box[q + 2] or p.y > MapData._slab_box[q + 3]:
			continue
		var o: int = t * 3
		if Geometry2D.point_is_inside_triangle(p, MapData._slab_v[o], MapData._slab_v[o + 1], MapData._slab_v[o + 2]):
			return true
	return false

func _asphalt(p: Vector2) -> bool:
	for s in MapData._seg_grid.get(Vector2i(MapData._cell(p.x), MapData._cell(p.y)), []):
		if int(s.road["k"]) == 0 and MapData.seg_point(s, p).distance_to(p) < s.hw:
			return true
	return false

## what is found within `near` of `mid`: [metres of strip, places, spots looked at]
func _look(t, space: PhysicsDirectSpaceState3D, mid := Vector2.ZERO, near := 1e9) -> Array:
	var found := {}
	var looked := 0
	var widest := {}
	var began := Time.get_ticks_msec()
	for s in MapData.segs:
		if int(s.road["k"]) != 0 or MapData.seg_point(s, mid).distance_to(mid) > near:
			continue
		var ln: float = s.a.distance_to(s.b)
		if ln < 0.5:
			continue
		var u: Vector2 = (s.b - s.a) / ln
		for i in range(int(ln)):
			var c: Vector2 = s.a + u * (i + 0.5)
			for sg: float in [1.0, -1.0]:
				var n := Vector2(-u.y, u.x) * sg
				var far: float = s.hw + 3.0
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(c) + Vector3.UP * 0.35, MapData.at(c + n * far) + Vector3.UP * 0.35, 1))
				if hit.is_empty() or not (hit["collider"] is StaticBody3D):
					continue
				looked += 1
				var wall: float = Vector2(hit["position"].x, hit["position"].z).distance_to(c)
				if _slab(c + n * (wall - 0.06)):          # (paved right up to the wall)
					continue
				var run := 0.0
				var most := 0.0
				var paved := false
				var d: float = maxf(1.0, s.hw - 2.5)
				while d < minf(wall - 0.03, s.hw + 0.1):
					var p: Vector2 = c + n * d
					if _slab(p):
						paved = true
						run = 0.0
					elif paved and _asphalt(p):
						run += STEP
						most = maxf(most, run)
					else:
						run = 0.0
					d += STEP
				if most >= WIDE:
					var at: Vector2 = c + n * wall
					var key := Vector2i(floori(at.x / 12.0), floori(at.y / 12.0))
					found[key] = found.get(key, []) + [at]
					widest[key] = maxf(widest.get(key, 0.0), most)
		if Time.get_ticks_msec() - began > 150000:
			t._check(false, "the look round was cut short")
			break
	var total := 0
	for key in found:
		var l: Array = found[key]
		total += l.size()
		var by := ""
		var best := 1e9
		for h in MapData.houses:
			var m := Vector2(h["o"][0], h["o"][1]) + Vector2(h["u"][0], h["u"][1]) * float(h["len"]) / 2.0
			if m.distance_to(l[0]) < best:
				best = m.distance_to(l[0])
				by = String(h["id"])
		print("FRANJA %d m, %.2f wide at (%.1f, %.1f) by %s" % [l.size(), widest[key], l[0].x, l[0].y, by])
	print("FRANJAS %d m in %d places, of %d looked at, %.1f s" % [total, found.size(), looked, (Time.get_ticks_msec() - began) / 1000.0])
	return [total, found.size(), looked]

func run(t, g) -> void:
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var all := _look(t, space)
	t._check(all[2] > 5000, "%d spots looked at: %d m of asphalt between a pavement and its wall, in %d places" % [all[2], all[0], all[1]])

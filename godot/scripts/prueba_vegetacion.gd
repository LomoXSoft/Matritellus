extends RefCounted

# Check the actual plant buffers, not scene visibility. The same test can
# be run after baking the town and again when restoring matojos.cache.
const PADS := [Vector2(-415.65,309.22),Vector2(-411.68,303.28),Vector2(-405.87,294.60),
	Vector2(-462.24,386.17),Vector2(-455.53,369.98),Vector2(-480.55,414.64),
	Vector2(-464.14,389.17),Vector2(-426.6,507.55),Vector2(-215.6,709.4),
	Vector2(328.7,-1579.6),Vector2(498.5,-1679.2)]
const TRACK := [Vector2(754.9,1040.1),Vector2(753.4,1048.1),Vector2(752.0,1055.3),
	Vector2(943.1,874.5),Vector2(-525.0,511.65)]

func run(t,g) -> void:
	var m = g.world.matojos
	var near = m.get_node("HierbaCerca")
	var pads := 0
	for p in PADS:
		if m.on_hard_surface(p):
			pads += 1
	t._check(pads==PADS.size(),"vegetation | slab, transformer and pool centres %d/%d"%[pads,PADS.size()])
	var found := {}
	for tr in g.world.tree_info:
		if tr.down:
			continue
		var p: Vector2 = tr.p
		for at in TRACK:
			if p.distance_to(at)<0.02 and MapData.road_edge_dist(p)>0.65:
				found[at] = true
	t._check(found.size()==TRACK.size(),"vegetation | trunks off dirt tracks %d/%d"%[found.size(),TRACK.size()])
	var bad := 0
	var total := 0
	for k in m._far:
		var buf: PackedFloat32Array = m._far[k][1]
		for i in range(0,buf.size(),16):
			var p := Vector2((k.x+0.5)*m.CELL+buf[i+3],(k.y+0.5)*m.CELL+buf[i+11])
			total += 1
			if m.on_hard_surface(p):
				bad += 1
	t._check(total>0 and bad==0,"vegetation | distant plants %d, on hard surfaces %d"%[total,bad])
	var blocks := {}
	for key in m._hard:
		for ring in m._hard[key]:
			var bounds := Rect2(ring[0],Vector2.ZERO)
			for p in ring:
				bounds = bounds.expand(p)
			for x in range(floori(bounds.position.x/near.BLOCK),floori(bounds.end.x/near.BLOCK)+1):
				for z in range(floori(bounds.position.y/near.BLOCK),floori(bounds.end.y/near.BLOCK)+1):
					blocks[Vector2i(x,z)] = true
	total = 0
	bad = 0
	var previous: Array = near._late_near
	near._late_near = near._late
	for k in blocks:
		var buf: PackedFloat32Array = near._work(k)
		for i in range(0,buf.size(),16):
			total += 1
			if m.on_hard_surface(Vector2(buf[i+3],buf[i+11])):
				bad += 1
	near._late_near = previous
	t._check(total>0 and bad==0,"vegetation | local grass %d in %d blocks, on hard surfaces %d"%[total,blocks.size(),bad])
	print("VEGETACION cached ",m.restored_plants)

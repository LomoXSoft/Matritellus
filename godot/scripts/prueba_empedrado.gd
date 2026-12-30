extends RefCounted

const Stone = preload("res://scripts/real_peatonal.gd")

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.player.visible = false
	g.player.p = MapData.nodes[452]
	g.player.sync()
	await t._frames(18)
	var rc = g.world.get("real_cruce")
	t._check(rc!=null,"Granite | pedestrian crossing loaded")
	if rc==null:
		return
	var stone := PackedVector2Array()
	for mesh in rc.get_children():
		if mesh is MeshInstance3D:
			for vertex: Vector3 in mesh.mesh.get_faces():
				var v: Vector3 = mesh.transform * vertex + rc.position
				var p := Vector2(v.x,v.z)
				if absf(v.y-MapData.height(p)-Stone.STONE_Y)<.001:
					stone.append(p)
	for k in [1,2,3]:
		var arm: Dictionary = rc.arms[k]
		var end: int = arm.main
		_rows(t,stone,arm.pts.slice(0,end+1),arm.half.slice(0,end+1),arm.name,false)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var mask: int = g.player.collision_mask
	# Keep the real walls and furniture, exclude passing traffic.
	g.player.collision_mask = mask & ~2
	var path := [Vector2(7.7,72.0),Vector2(10.98,77.94),Vector2(11.9,80.34),Vector2(20.3,80.62)]
	t._check(survey._walk_body(g.player,path),"Granite | outside church railings")
	var wheels := 0
	var gaps := 0
	var roads := 0
	for r in MapData.roads:
		var kind := int(r.get("paved",0))
		if kind not in [1,3] and not (kind==2 and r.p[0]==462):
			continue
		var axis := PackedVector2Array()
		var widths := []
		for id in r.p:
			axis.append(MapData.nodes[id])
			widths.append(clampf(MapData.clr[id]-1.5,1.5,2.1))
		if kind==3:
			_rows(t,stone,axis,widths,r.n,true)
			roads += 1
		for i in axis.size()-1:
			var a := axis[i]
			var b := axis[i+1]
			var u := a.direction_to(b)
			t._check(survey._walk_body(g.player,[a,b,a]),"Granite | through %s to %s"%[a,b])
			if kind!=3:
				continue
			for side in [-.84,.84]:
				for j in 64:
					var contact: Vector2 = a.lerp(b,j/63.0)+u.orthogonal()*side
					wheels += 1
					if absf(MapData.foot(contact)-MapData.height(contact))>.05:
						gaps += 1
	g.player.collision_mask = mask
	t._check(roads==2 and wheels==1664 and gaps==0,"Granite | %d gaps at %d wheel contacts"%[gaps,wheels])
	await t._real_entrada_checks()
	t._salvcervantes_checks()
	t._salvatrio_checks()
	t._santaana_checks()
	await t._rize_checks()

# Compare the two edges in the finished mesh to the actual road widths.
# Leave out the curved junctions, the terminal sills and the kiosk ramp.
func _rows(t,stone: PackedVector2Array,axis: PackedVector2Array,widths: Array,label: String,traffic: bool) -> void:
	var samples := 0
	var gaps := 0
	for i in axis.size()-1:
		var a := axis[i]
		var b := axis[i+1]
		var steps := ceili(a.distance_to(b)/.29)
		for j in steps:
			var f := j/float(steps)
			var p := a.lerp(b,f)
			if not traffic and (p.distance_to(axis[0])<5.4 or p.distance_to(axis[-1])<2.5):
				continue
			if p.distance_to(MapData.nodes[210])<4.2:
				continue
			var across := a.direction_to(b).orthogonal()*(lerpf(widths[i],widths[i+1],f)-.07)
			for q: Vector2 in [p+across,p-across]:
				samples += 1
				var found := false
				for v in stone:
					if v.distance_squared_to(q)<.38*.38:
						found = true
						break
				if not found:
					if gaps<4:
						print("Granite gap ",label," ",q)
					gaps += 1
	t._check(samples>200 and gaps==0,"Granite | %s %d gaps in %d samples"%[label,gaps,samples])

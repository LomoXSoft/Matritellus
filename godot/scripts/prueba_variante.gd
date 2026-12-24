extends RefCounted
## The south bypass and its stream (variante_sur.gd, variante_cauce.gd). `m` is prueba_manzanas.gd, which has the walkers.
const Cauce := preload("res://scripts/variante_cauce.gd")
const Obra := preload("res://scripts/variante_sur.gd")

static func _fall(space,p: Vector2) -> float:
	# (a ray that comes down exactly on a line of the relief's grid may slip between two triangles: a second one, 2 cm off)
	for q: Vector2 in [p,p+Vector2(0.02,0.013)]:
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(q,3.0),MapData.at(q,-9.0),1)
		ray.hit_back_faces = false                     # (as a car or a person falls)
		var hit: Dictionary = space.intersect_ray(ray)
		if not hit.is_empty():
			return hit.position.y
	return NAN

static func run(m,t,g,space,cast) -> void:
	# the road over the bridge is the ground it always was
	var worst := 0.0
	for s in range(-60,61,2):
		for n in [-5.0,-2.0,0.0,2.0,5.0]:
			var p := Cauce.at(s,n)
			var y := _fall(space,p)
			worst = maxf(worst,INF if is_nan(y) else absf(y-MapData.height(p)))
	t._check(worst<0.03,"variante | road over the bridge untouched (%.3f)"%worst)
	# no hole anywhere round it
	var holes := []
	for x in range(342,722,3):
		for z in range(1050,1204,3):
			var p := Vector2(x+0.37,z+0.21)
			if is_nan(_fall(space,p)):
				holes.append(p)
	t._check(holes.is_empty(),"variante | no holes in the ground %s"%str(holes.slice(0,6)))
	# the bed: sunk, and the feet where the ground is
	var off := 0.0
	var deep := 0.0
	var spots := 0
	var where := Vector2.ZERO
	for table in Cauce.tablas():
		for r in Cauce.rows(table):
			var pts: PackedVector3Array = r[0]
			for q in [pts[2].lerp(pts[5],0.35),pts[1].lerp(pts[2],0.5),pts[5].lerp(pts[6],0.5),pts[3]]:
				# (nobody stands on the walls of the bridges)
				if (q==pts[1].lerp(pts[2],0.5) and Vector2(pts[2].x-pts[1].x,pts[2].z-pts[1].z).length()<0.6) or (q==pts[5].lerp(pts[6],0.5) and Vector2(pts[6].x-pts[5].x,pts[6].z-pts[5].z).length()<0.6):
					continue
				var p := Vector2(q.x+0.11,q.z+0.07)
				var y := _fall(space,p)
				if is_nan(y) or y>MapData.height(p)-0.25:
					continue
				spots += 1
				if absf(y-MapData.foot(p))>0.15:
					print("  pie ",p," y ",y," foot ",MapData.foot(p)," pts ",pts)
				if absf(y-MapData.foot(p))>off:
					off = absf(y-MapData.foot(p))
					where = p
				deep = maxf(deep,MapData.height(p)-y)
	t._check(spots>150 and off<0.15 and deep>2.4,"variante | %d spots of the bed, feet within %.2f at %s, %.1f m deep"%[spots,off,str(where),deep])
	_rio(m,t,g,space,cast)
	# (the west side from past the tipped trailer of the oil run, aceite_saltos.gd, 72 m before the bridge)
	for way in [["bypass, west side",[Cauce.at(-58,-3),Cauce.at(28,-3)]],["bypass, east side",[Cauce.at(-120,3),Cauce.at(28,3)]],
			["track",[Vector2(461.7,1207.5),Vector2(569.6,1125.1),Vector2(576.5,1122.5),Vector2(587.4,1122.3),Vector2(696.2,1149.3),Vector2(709.5,1159.6),Vector2(719.5,1164.2)]],
			["old road",[Vector2(717.6,1184.0),Vector2(727.3,1128.8),Vector2(733.0,1096.0)]]]:
		var path: Array = m._line(way[1])
		var stop: float = m._walk(space,cast,path)
		var what := ""
		if stop>=0.0:
			var p := Vector2(path[0][0],path[0][1]).move_toward(Vector2(path[1][0],path[1][1]),stop+0.3)
			cast.transform = Transform3D(Basis(),MapData.at(p,0.84))
			cast.motion = Vector3.ZERO
			for hit in space.intersect_shape(cast,4):
				what += " %s"%str(hit.collider)
			what = " stops at %.1f %s:%s"%[stop,str(p),what]
		t._check(stop<0 and m._walk_body(g.player,path),"variante | open: "+way[0]+what)
	# out of the bed on foot, up either bank
	for way in [[Vector2(478,1089),Vector2(481.5,1079.5)],[Vector2(478,1089),Vector2(474,1098)],[Vector2(650,1127.5),Vector2(651.5,1118.5)]]:
		t._check(m._walk_body(g.player,m._line(way)),"variante | out of the bed "+str(way[1]))
	# barriers, rails and the openings under the slab
	for way in [["west barrier",[Cauce.at(-6,-4.6),Cauce.at(-6,-7.4)]],["east barrier",[Cauce.at(4,4.6),Cauce.at(4,7.6)]],
			["west rail",[Cauce.at(-60,-5.6),Cauce.at(-60,-8.2)]],["east rail",[Cauce.at(-60,5.6),Cauce.at(-60,8.2)]],
			["joint SW",[Cauce.at(-20.7,-5.2),Cauce.at(-20.7,-8.4)]],["joint NW",[Cauce.at(9.8,-5.2),Cauce.at(9.8,-8.4)]],
			["joint SE",[Cauce.at(-8.7,5.2),Cauce.at(-8.7,8.4)]],["joint NE",[Cauce.at(18.9,5.2),Cauce.at(18.9,8.4)]],["track rail",[Vector2(530,1155.3),Vector2(526.4,1150.6)]]]:
		t._check(m._walk(space,cast,m._line(way[1]))>=0.0,"variante | shut: "+way[0])
	for way in [["under it from the east",[Vector2(570,1106.5),Vector2(561,1096)]],["under it from the west",[Vector2(543,1097.5),Vector2(552,1108)]]]:
		t._check(not m._walk_body(g.player,m._line(way[1])),"variante | shut: "+way[0])
	var mine := 0
	for d in MapData.decks:
		if d.has("cauce"):
			mine += 1
	for node in g.world.find_children("Variante*","Node3D",true,false):
		var draws := 0
		for mi in node.find_children("*","GeometryInstance3D",true,false):
			draws += mi.multimesh.mesh.get_surface_count() if mi is MultiMeshInstance3D else (mi.mesh.get_surface_count() if mi is MeshInstance3D and mi.mesh!=null else 1)
		if draws>8:
			print("  variante: %s %d draws at most"%[node.name,draws])
		t._check(draws<100,"variante | %s, %d draws"%[node.name,draws])
	print("  variante: %d decks of %d"%[mine,MapData.decks.size()])
	t._check(mine<260,"variante | %d decks"%mine)
	var standing := {}
	for tree in g.world.tree_info:
		if not tree.down:
			standing[tree.p] = true
	for site in g.world.street_plots:
		if not site.has("variante"):
			continue
		var up := 0
		for row in site.get("grove",[]):
			if standing.has(Vector2(row[0],row[1])):
				up += 1
		t._check(up==site.get("grove",[]).size(),"%s | %d of %d trees standing"%[site.id,up,site.get("grove",[]).size()])
		if not site.has("boundary"):
			continue
		var ring: PackedVector2Array = site.boundary
		t._check(MapData.outlines.count(ring)==1 and MapData.sin_paso.has(ring),site.id+" | navigation")
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			var offset := a.direction_to(b).orthogonal()*0.95
			var closed := true
			var steps := ceili(a.distance_to(b)/0.65)
			for k in steps:
				var p := a.lerp(b,(k+0.5)/steps)
				if m._walk(space,cast,[m._point(p+offset),m._point(p-offset)])<0:
					closed = false
					break
			t._check(closed,"%s | edge %d shut"%[site.id,i])

static func _salida(m,t,g,row: Array) -> void:
	var mid: Vector2 = (row[0]+row[1])*0.5
	for k in 2:
		t._check(m._walk_body(g.player,m._line([mid,mid+(row[k]-mid)*1.18])),"amarguillo | out of the bed at %s, bank %d"%[str(mid),k])

## The river from one edge of the map to the other, but for the bypass's own stretch (amarguillo.gd)
static func _rio(m,t,g,space,cast) -> void:
	var holes := []
	for table in Cauce.tablas():
		if table in [Cauce.OESTE,Cauce.ESTE]:
			continue
		for r in Cauce.rows(table):
			var n := Vector2(r[0][0].x,r[0][0].z)
			var s := Vector2(r[0][7].x,r[0][7].z)
			var u := (s-n).normalized()
			var d := -4.0
			while d<n.distance_to(s)+4.0:
				var p := n+u*d+Vector2(0.13,0.09)
				if p.x>MapData.rx0+1.0 and p.x<MapData.rx0+MapData.rg*(MapData.rnx-1)-1.0 and is_nan(_fall(space,p)):
					holes.append(p)
				d += 1.1
	t._check(holes.is_empty(),"amarguillo | no holes along the river %s"%str(holes.slice(0,6)))
	for road in [["Avenida de Juan Carlos I",Vector2(-832.3,236.7),Vector2(-862.0,243.5),5.0],["Camino de las Sierras",Vector2(-527.0,495.1),Vector2(-501.4,456.9),5.0],
			["Paseo del Cristo",Vector2(285.2,1061.0),Vector2(295.7,1036.5),5.0],["Camino de Consuegra",Vector2(-846.0,176.9),Vector2(-879.0,185.2),1.8],
			["old road",Vector2(720.4,1168.8),Vector2(728.7,1120.7),5.0],["motorway south",Vector2(960.0,1280.2),Vector2(936.0,1321.6),5.0],
			["motorway north",Vector2(977.0,1284.5),Vector2(951.0,1329.5),5.0],["east track",Vector2(1717.8,1479.0),Vector2(1731.4,1506.4),1.8]]:
		var worst := 0.0
		var side: Vector2 = (road[2]-road[1] as Vector2).normalized().orthogonal()
		for k in 21:
			for off in [-road[3],-road[3]*0.6,0.0,road[3]*0.6,road[3]]:
				var p: Vector2 = road[1].lerp(road[2],k/20.0)+side*off
				var y := _fall(space,p)
				if is_nan(y):
					print("  amarguillo: nothing under ",road[0]," at ",p)
				worst = maxf(worst,INF if is_nan(y) else absf(y-MapData.height(p)))
		t._check(worst<0.06,"amarguillo | %s, road over the bridge untouched (%.3f)"%[road[0],worst])
		for off in [-road[3]*0.4,road[3]*0.4]:
			var path: Array = m._line([road[1]+side*off,road[2]+side*off])
			t._check(m._walk(space,cast,path)<0 and m._walk_body(g.player,path),"amarguillo | open: %s, side %.0f"%[road[0],off])
	# the track along the south bank, all of it
	var track := [Vector2(273.4,1066.9),Vector2(271.8,1063.5),Vector2(272.7,1056.8),Vector2(271.1,1052.5),Vector2(148.7,1002.9),Vector2(86.3,985.6),Vector2(56.8,981.0),Vector2(36.2,985.9),
		Vector2(1.2,1003.8),Vector2(-23.0,1004.4),Vector2(-45.4,995.5),Vector2(-90.6,963.0),Vector2(-109.0,938.8),Vector2(-117.9,916.4),Vector2(-131.1,851.7),Vector2(-139.4,841.7),
		Vector2(-168.6,817.5),Vector2(-183.9,796.9),Vector2(-191.7,770.8),Vector2(-194.5,746.1),Vector2(-192.2,726.9),Vector2(-197.5,650.7),Vector2(-205.5,640.3),Vector2(-249.8,619.7),
		Vector2(-312.0,606.9),Vector2(-457.1,559.1),Vector2(-483.5,548.7),Vector2(-504.7,531.3),Vector2(-524.4,505.5)]
	var stop: float = m._walk(space,cast,m._line(track))
	t._check(stop<0,"amarguillo | the track is clear (%.1f)"%stop)
	# the ford, on foot from the avenue to the fields
	var ford := [Vector2(-783.4,236.0)]
	for i in range(1,9):
		ford.append(Cauce.Trazo.CAMINO_VADO[i])
	stop = m._walk(space,cast,m._line(ford))
	t._check(stop<0 and m._walk_body(g.player,m._line(ford)),"amarguillo | the ford can be crossed (%.1f)"%stop)
	stop = m._walk(space,cast,m._line(Array(Cauce.Trazo.CAMINO_TRES).slice(1)))
	t._check(stop<0,"amarguillo | the track to the yard is clear (%.1f)"%stop)
	for spot in [[Cauce.Trazo.ALTO,[3,14,26,38,47]],[Cauce.Trazo.LEJOS,[20,50,80,110,138]],[Cauce.Trazo.TRES,[8,20,25,38]],[Cauce.Trazo.CUATRO,[10,40,70,85]],
			[Cauce.Trazo.CINCO,[10,30,50]]]:
		for i in spot[1]:
			_salida(m,t,g,spot[0][i])
	for i in [12,40,75,100,128]:
		var a: Array = Cauce.Trazo.RIO[i]
		var mid: Vector2 = (a[0]+a[1])*0.5
		for k in 2:
			t._check(m._walk_body(g.player,m._line([mid,mid+(a[k]-mid)*1.18])),"amarguillo | out of the bed at %s, bank %d"%[str(mid),k])
	# the railings, and nobody under the bridges
	var u := (Vector2(285.2,1061.0)-Vector2(295.7,1036.5)).normalized()
	var v := Vector2(-u.y,u.x)
	var o := Vector2(295.7,1036.5)
	for side in [-1.0,1.0]:
		var c := Vector2(-848.3,240.2)
		var n: Vector2 = Vector2(-0.211,-0.977)*side
		t._check(m._walk(space,cast,m._line([c+n*4.2,c+n*8.6]))>=0.0,"amarguillo | shut: railing of the avenue, side %.0f"%side)
	for way in [["rail of the motorway, west",Vector2(950.2,1297.0)-Vector2(0.865,0.501)*4.5,Vector2(950.2,1297.0)-Vector2(0.865,0.501)*10.5],
			["rail of the motorway, east",Vector2(965.0,1305.3)+Vector2(0.865,0.501)*4.5,Vector2(965.0,1305.3)+Vector2(0.865,0.501)*10.5]]:
		t._check(m._walk(space,cast,m._line([way[1],way[2]]))>=0.0,"amarguillo | shut: "+way[0])
	for way in [["west railing",o+u*11.0+v*4.3,o+u*11.0+v*7.2],["east railing",o+u*13.0-v*4.3,o+u*13.0-v*7.2]]:
		t._check(m._walk(space,cast,m._line([way[1],way[2]]))>=0.0,"amarguillo | shut: "+way[0])
	for way in [["Paseo, from the west",Vector2(279.0,1043.6),Vector2(290.0,1048.6)],["Paseo, from the east",Vector2(302.0,1054.0),Vector2(290.0,1048.6)],
			["motorway, from the west",Vector2(931.5,1289.0),Vector2(948.0,1300.0)],["motorway, from the east",Vector2(981.0,1319.0),Vector2(963.0,1312.0)],
			["Consuegra, from the north",Vector2(-869.5,163.0),Vector2(-868.0,181.0)],["old road, from the east",Vector2(745.0,1151.0),Vector2(730.0,1147.0)],
			["east track, from the west",Vector2(1706.0,1483.5),Vector2(1724.0,1492.0)],["Avenida, from the south",Vector2(-845.0,252.5),Vector2(-849.0,241.0)],["Avenida, from the north",Vector2(-853.5,225.0),Vector2(-850.0,239.0)],
			["Sierras, from the west",Vector2(-527.5,470.0),Vector2(-517.0,482.5)],["Sierras, from the east",Vector2(-508.5,488.5),Vector2(-518.0,482.0)]]:
		t._check(not m._walk_body(g.player,m._line([way[1],way[2]])),"amarguillo | shut under: "+way[0])

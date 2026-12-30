extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.player.p = Vector2(-110,-99)
	g.player.sync()
	await t._frames(25)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var street := [[-118,-83],[-110.4,-99.1],[-96.6,-140.7],[-93,-150]]
	t._check(survey._walk_body(g.player,street),"Zaragoza | La Palma to Toledo")
	t._check(survey._walk_body(g.player,[[-119,-105],[-110.4,-99.1],[-100,-89]]),"Zaragoza | La Palma crossing")
	for edge in [[[-115.05,-98.34],[-125.35,-105.62]],[[-116.65,-109.48],[-112.55,-106.76]],[[-105.73,-120.82],[-99.78,-138.84]],[[-107.59,-89.24],[-110.87,-89.38]]]:
		var p := Vector2(edge[0][0],edge[0][1])
		var q := Vector2(edge[1][0],edge[1][1])
		var dir := p.direction_to(q)
		var offset := Vector2(-dir.y,dir.x)*.54
		var route := [p+dir*.55+offset,q-dir*.55+offset]
		var supported := true
		for j in 12:
			if absf(MapData.sunk(route[0].lerp(route[1],(j+.5)/12.0))) >= .012:
				supported = false
		t._check(supported,"Zaragoza | return pavement "+str(p))
		t._check(survey._walk_body(g.player,route),"Zaragoza | turn "+str(p))
	var points := 0
	var worst := 0.0
	for h in MapData.houses:
		if h.id not in ["zaragoza_5","zaragoza_7","zaragoza_24","zaragoza_26","zaragoza_30"]:
			continue
		var u := Vector2(h.u[0],h.u[1])
		var base_point := Vector2(h.o[0],h.o[1])
		var left := base_point+Vector2(-u.y,u.x)*.58
		var right := left+u*float(h.len)
		t._check(survey._walk_body(g.player,[left+u*.48,right-u*.48,left+u*.48]),"Zaragoza | pavement "+str(h.id))
		var mid := base_point+u*float(h.len)*.5
		t._check(not survey._walk_body(g.player,[left.lerp(right,.5),mid]),"Zaragoza | wall "+str(h.id))
		for k in 20:
			var sample_pos := left.lerp(right,(k+.5)/20.0)
			var sink := absf(MapData.sunk(sample_pos))
			if sink >= .012:
				print("Zaragoza ground ",h.id," ",sample_pos," ",sink)
			worst = maxf(worst,sink)
			points += 1
	t._check(points == 100 and worst < .012,"Zaragoza | pavement support, %d samples, max sinking %.3f m"%[points,worst])
	const Curb = preload("res://scripts/zaragoza_toledo.gd")
	var edges := Curb.kerbs()
	var paint = preload("res://scripts/pasos_cebra.gd").new()
	for leg in [1719,2363]:
		var clear := false
		for z in paint.crossings:
			if not z.sources.has(Vector2i(1720,leg)):
				continue
			var idx := 0 if leg==1719 else 2
			var dir := edges[idx].direction_to(edges[idx+1])
			var normal := -dir.orthogonal()
			var gap: float = normal.dot(z.centre-edges[idx])-z.reach(normal)
			clear = gap>.055 and z.count>=3
			print("Zaragoza zebra ",leg," bars ",z.count," gap ",gap)
		t._check(clear,"Zaragoza | paint inside kerb "+str(leg))
	var turn := [edges[1].lerp(Curb.TURN,.35),Curb.TURN+(edges[1]+edges[2]-2*Curb.TURN)*.55,edges[2].lerp(Curb.TURN,.35)]
	t._check(survey._walk_body(g.player,turn) and turn.all(func(p): return absf(MapData.sunk(p))<.012),"Zaragoza | Toledo pavement join")
	# Inspect the actual pavement triangles in the loaded lots, not just
	# the walking mask. Check to within 1 cm of the inside of the kerb.
	for name in Curb.FRONTS:
		var row: Array = Curb.FRONTS[name]
		var first: Vector2 = row[0]
		var last: Vector2 = row[1]
		var axis := first.direction_to(last)
		var normal := -axis.orthogonal()
		var count := ceili(first.distance_to(last)*10)
		var gaps := 0
		var leg := 1718 if name=="zaragoza_5" else (1720 if name=="zaragoza_32" else 1719)
		var road: Vector2 = MapData.nodes[leg]
		var step: Vector2 = MapData.nodes[leg+1]-road
		for i in count:
			var frac := (i+.5)/count
			var wall := first.lerp(last,frac)
			var d := lerpf(row[2],row[3],frac)
			var sample := wall+normal*(d-Curb.LIP-.01)
			var rim := wall+normal*d
			var k := clampf((rim-road).dot(step)/step.length_squared(),0,1)
			var hw := lerpf(MapData.clr[leg]-.5,MapData.clr[leg+1]-.5,k)
			if not _on_slab(sample) or rim.distance_to(road+step*k)>hw+.005 or absf(MapData.sunk(sample))>=.012:
				gaps += 1
		t._check(gaps==0,"Zaragoza | "+name+" pavement to road (%d gaps in %d samples)"%[gaps,count])
	var east := [Vector2(-89,-152.4),Vector2(-93.49,-139.65),Vector2(-95.56,-133.82),Vector2(-101.81,-116.28)]
	t._check(survey._walk_body(g.player,east),"Zaragoza | full east pavement past both party walls")
	if t.shots:
		var views := [[-118.8,-81.4,1.8,-115.2,-96.8,2.4],[-112,-89,1.67,-119.9,-89.4,2.75],[-109,-99,1.8,-121,-100.5,2.75],[-119,-108.2,1.8,-121,-101.7,2.88],[-112.8,-99.2,1.63,-111.5,-84.7,2.3],[-119.3,-82.8,1.67,-113.5,-85.7,2.4],[-110.9,-100.2,1.7,-105,-118,2.6],[-105.6,-106.5,1.8,-109.6,-115.1,3.8],[-104.55,-119.3,1.73,-110.9,-109,2.6],[-102,-128,1.8,-106,-123.7,2.35],[-97,-139.7,1.7,-106,-115,2.5],[-106.45,-118.5,1.8,-98.6,-120.2,3],[-104.4,-121.35,1.7,-95.7,-132,2.7],[-102.6,-130,1.72,-96.7,-130.67,2.7],[-99,-137,1.72,-95.5,-124,2.62],[-95.45,-144.9,1.72,-96.6,-131.4,2.1],[-100.6,-138.7,1.78,-94.5,-136.9,2.5],[-106.2,-96.2,19,-110,-101,0],[-102.5,-120,38,-101.4,-119,0],[-108.1,-110.1,1.78,-114.5,-95.3,2.35],[-108.9,-120.9,1.75,-98.2,-126.4,3.62],[-115,-92,1.66,-111.9,-85.2,2.55],[-100.35,-133.7,1.75,-106.4,-136.8,2.65],[-107.2,-97.1,1.8,-116.6,-93.9,2.55],[-111.9,-98.6,1.66,-115,-98.3,3.8],[-109.4,-102.3,1.76,-111.1,-107,3.38],[-114.3,-94.5,1.77,-119.3,-92.1,2.38],[-110.2,-94,1.65,-109,-89,2.06],[-103.7,-121.4,1.83,-100.3,-118.5,3],[-110.6,-112.2,1.8,-100.5,-115,2.52],[-97.3,-143.2,1.7,-101.8,-139.6,2.56],[-116,-102.3,1.66,-114.3,-108.3,3.55],[-97.5,-136.9,1.7,-95.6,-135.3,2.3],[-108.66,-105.31,1.78,-110.9,-107,4.32],[-107.63,-117.8,1.8,-105.4,-121,2.75],[-100.87,-127.3,1.68,-103.25,-128.8,2.15]]
		var corners := [[-107.2,-97.1,1.8,-116.6,-93.9,2.55],[-97.3,-143.2,1.7,-101.8,-139.6,2.56],[-112,-88,10,-112,-87.9,0],[-99.2,-138.8,11,-99.2,-138.7,0],[-111.4,-92.1,1.56,-112.2,-87,0.05],[-115.7,-83.3,1.55,-111,-89,0.05],[-97.9,-141.4,1.6,-99.3,-137.8,0.02],[-101.2,-141,1.62,-99.8,-139,0.12],[-98,-135,1.7,-99.45,-139,0.16],[-110.2,-91,3.8,-111.1,-89,0],[-114.3,-83.6,10,-114.3,-83.5,0],[-110,-99,11,-110,-98.9,0],[-97,-141,15,-97,-140.9,0],[-112,-102,11,-112,-101.9,0]]
		var count := views.size()
		views.append_array(corners)
		var base := views.size()
		views.append_array([[-107.2,-97.1,1.8,-116.6,-93.9,2.55],[-99.2,-138.8,11,-99.2,-138.7,0],[-117,-91.5,15,-117.05,-91.4,0],[-114.5,-96,1.56,-118.4,-90,0.25],[-120.2,-85.7,1.47,-115.3,-96,0.25],[-114.7,-98,4,-115.2,-98.5,0],[-95,-139,10,-95,-138.95,0],[-96.5,-137.4,1.6,-93.57,-142,0.13],[-93,-143,1.66,-95,-136,0.18],[-97.8,-130.1,14,-97.8,-130,0],[-116,-97.35,1.69,-115.1,-98.5,0.25],[-110.6,-96,1.67,-116.6,-95,0.25],[-112,-104.5,1.7,-116.5,-98,0.4],[-98.6,-141.1,1.8,-93.6,-140,0.3],[-122.6,-82.1,8,-122.6,-82,0],[-90,-147,14,-90,-146.9,0],[-96,-136,20,-96,-135.9,0],[-107,-100,16,-107,-99.9,0]])
		for j in views.size():
			var v: Array = views[j]
			var a := Vector2(v[0],v[1])
			var b := Vector2(v[3],v[4])
			g.player.p = a
			g.player.sync()
			if j==0:
				await t._frames(50)
			for npc in g.npcs:
				if is_instance_valid(npc):
					npc.hide()
			var shot := "vista_zga%02d"%j if j<count else ("vista_zka%02d"%(j-count) if j<base else "vista_zfa%02d"%(j-base))
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),shot,65.0)

func _on_slab(p: Vector2) -> bool:
	var key := Vector2i((p/MapData.SLAB_CELL).floor())
	var v: PackedVector2Array = MapData._slab_v
	for i in MapData._slab_cells.get(key,[]):
		if Geometry2D.point_is_inside_triangle(p,v[i*3],v[i*3+1],v[i*3+2]):
			return true
	return false

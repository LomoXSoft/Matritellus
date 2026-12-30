extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.player.p = Vector2(-83,-177)
	g.player.sync()
	await t._frames(25)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var street := [[-96.6,-140.7],[-83.3,-177],[-77.7,-193.7],[-61.6,-231.7]]
	t._check(survey._walk_body(g.player,street),"Zaragoza | Toledo to Alameda")
	t._check(survey._walk_body(g.player,[[-90,-181.8],[-83.3,-177],[-75,-171]]),"Zaragoza | Palo")
	t._check(survey._walk_body(g.player,[[-70,-237],[-61.6,-231.7],[-53,-225]]),"Zaragoza | Alameda")
	var worst := 0.0
	for edge in [["toledo",[-97.22,-146.18],[-92.3,-159.85]],["9",[-92.3,-159.85],[-87.09,-174.38]],["palo",[-87.09,-174.38],[-92.03,-178.09]],["11",[-75.97,-207.88],[-67.8,-227.42]],["44",[-60.95,-227.11],[-69.12,-207.03]],["32",[-88.17,-152.89],[-92.95,-139.46]],["43",[-72.5,-198.48],[-78.1,-184.3]],["45",[-69.12,-207.03],[-72.5,-198.48]]]:
		var p := Vector2(edge[1][0],edge[1][1])
		var q := Vector2(edge[2][0],edge[2][1])
		var dir := p.direction_to(q)
		var offset := Vector2(-dir.y,dir.x)*.54
		var route := [p+dir*.61+offset,q-dir*.61+offset]
		for k in 24:
			var point: Vector2 = route[0].lerp(route[1],(k+.5)/24.0)
			var sink := absf(MapData.sunk(point))
			if sink >= .012:
				print("Zaragoza ground ",edge[0]," ",point," ",sink)
			worst = maxf(worst,sink)
		t._check(survey._walk_body(g.player,[route[0],route[1],route[0]]),"Zaragoza | pavement "+str(edge[0]))
		var mid := p.lerp(q,.5)
		t._check(not survey._walk_body(g.player,[mid+offset,mid+dir.orthogonal()*.18]),"Zaragoza | wall "+str(edge[0]))
	t._check(worst < .012,"Zaragoza | support at 192 points, max sinking %.3f m"%worst)
	# Follow the mesh right up to the kerb, including party walls.
	const Rd = preload("res://scripts/zaragoza_alameda.gd")
	var total := 0
	var mesh = preload("res://scripts/prueba_zaragoza_toledo.gd").new()
	for id: String in Rd.ROWS:
		var row: Array = Rd.ROWS[id]
		var first: Vector2 = row[0]
		var last: Vector2 = row[1]
		var n := Rd._normal(id)
		var count := ceili(first.distance_to(last)*10)
		var gaps := 0
		for i in count:
			var frac := (i+.5)/count
			var sample := first.lerp(last,frac)+n*(lerpf(row[2],row[3],frac)-Rd.Street.LIP-.01)
			if not mesh._on_slab(sample) or absf(MapData.sunk(sample))>=.012:
				gaps += 1
			total += 1
		t._check(gaps==0,"Zaragoza | "+id+" %d gaps among %d kerb samples"%[gaps,count])
	print("Zaragoza kerb samples ",total)
	t._check(survey._walk_body(g.player,[Rd.C+Rd._normal("real_43")*.54,Rd.D+Rd._normal("real_43")*.54,Rd.EAST+Rd._normal("real_43")*.54]),"Zaragoza | school return")
	var supported := true
	for i in 16:
		var at := Rd.TIP.lerp(Vector2(-81.42,-168.58),.16+i*.049)
		if not mesh._on_slab(at) or absf(MapData.sunk(at))>=.012:
			supported = false
	t._check(supported,"Zaragoza | pavement across shop corner")
	var paint = preload("res://scripts/pasos_cebra.gd").new()
	for leg in [Vector2i(1720,1721),Vector2i(1721,1720),Vector2i(1721,1722),Vector2i(1723,1722)]:
		var clear := false
		for z in paint.crossings:
			if not z.sources.has(leg):
				continue
			clear = z.count>=3
			for i in 15:
				for side in [-1,1]:
					var tip: Vector2 = z.centre+z.along*(z.half_length*(i/7.0-1.0))+z.along.orthogonal()*(z.span()*side)
					if mesh._on_slab(tip):
						clear = false
						print("Zaragoza paint on pavement ",leg," ",tip)
		t._check(clear,"Zaragoza | crossing "+str(leg))
	if t.shots:
		var views := [[-97,-141,1.7,-89,-164,2.6],[-92,-146.5,1.66,-96,-151.4,1.85],[-94.5,-150.7,1.65,-89,-149,2.5],[-90,-155,1.65,-95,-154,2.1],[-89,-159,1.75,-87,-172,2.5],[-86,-164,1.7,-91,-167,2.45],[-84,-171.3,1.8,-90,-168,2.75],[-81,-178,1.65,-88,-173,2.7],[-88.8,-181,1.7,-88,-175,2.75],[-83.3,-177,1.65,-89,-159,2.1],[-84,-175,1.7,-75,-197,2.5],[-81.8,-184,1.76,-75,-195,2.5],[-79.7,-192,1.7,-75,-191,2.65],[-78.7,-197,1.7,-72.4,-200,2.8],[-76,-202,1.72,-71,-201.5,2.8],[-74,-205,1.6,-84,-181,2.35],[-75,-199,1.8,-66,-222,2.65],[-71.3,-210.2,1.65,-69,-224,2],[-68,-216,1.7,-72,-217,2.12],[-72.7,-211.4,1.7,-64.7,-219.6,3.8],[-69.5,-219.5,1.66,-64,-219,3.1],[-61.7,-230,1.65,-70,-215,2.71],[-59,-234,1.65,-62,-225,2.74],[-69.5,-233,1.74,-67,-227,2.3],[-87,-167,20,-87,-166.95,0],[-82,-177,15,-82,-176.95,0],[-74,-199,20,-74,-198.95,0],[-62,-230,20,-62,-229.95,0],[-81,-178,2,-87.1,-174.4,4.4],[-98,-141,1.63,-97.5,-147.6,1.96],[-92,-155,2,-88,-144,2.1],[-80.9,-190,1.76,-73.3,-196,3.54],[-77.1,-197.5,1.76,-71,-202.5,3.6],[-71.6,-212,1.72,-63,-225,3.14],[-60.5,-232,1.76,-66.73,-227.2,2.2],[-67.1,-221,2,-63,-220,4.39],[-71.6,-212,2,-68.5,-212,3.5],[-73.2,-210,1.67,-78.3,-192,2.69],[-88.8,-162,1.7,-86.6,-174,3.6],[-79.8,-188,22,-79.8,-187.96,0],[-94,-149,18,-94,-148.95,0],[-65.3,-217,20,-65.3,-216.95,0],[-85.95,-174,1.65,-82,-167,1.2],[-82.6,-168.45,14,-82.6,-168.43,0],[-86,-163,16,-86,-162.98,0]]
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
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),"vista_zaa%02d"%j,65.0)

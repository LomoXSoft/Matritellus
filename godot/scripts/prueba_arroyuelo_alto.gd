extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.player.visible = false
	g.player.p = Vector2(-58,-326)
	g.player.sync()
	await t._frames(25)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	# Only the road survey ignores cars travelling through a sample.
	# Keep trees, posts and walls active, and use the normal mask on foot.
	var normal_mask: int = g.player.collision_mask
	g.player.collision_mask = normal_mask & ~2
	var routes := 0
	var worst := 0.0
	var sample := Vector2.ZERO
	for s in MapData.segs:
		if s.road.get("n","") != "Calle del Arroyuelo Alto":
			continue
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		t._check(survey._walk_body(g.player,[a,b,a]),"Alto | street %s to %s" % [a,b])
		if s.na == 174 and s.nb == 894:
			# Both lanes of the shared stretch must also stay clear.
			for side in [-1.0,1.0]:
				var offset := a.direction_to(b).orthogonal()*1.55*float(side)
				t._check(survey._walk_body(g.player,[a+offset,b+offset,a+offset]),"Alto | lane near Constitución %s"%offset)
		routes += 1
	g.player.collision_mask = normal_mask
	t._check(routes == 12,"Alto | complete street and fork")
	# Facade origins, direction and width from the surveyed footprints.
	for edge in [
		[Vector2(-124.61,-228.45),Vector2(.5443,-.8389),7.37],
		[Vector2(-86.25,-289.84),Vector2(.5155,-.8569),8.9],
		[Vector2(-40.61,-346.93),Vector2(-.5031,.8642),25.44],
		[Vector2(-35.47,-357.19),Vector2(-.5017,.865),10.76],
		[Vector2(-23.03,-400.37),Vector2(.4918,-.8707),8.68],
		[Vector2(-7.35,-428.15),Vector2(.4921,-.8705),8.01],
		[Vector2(12.06,-461.1),Vector2(.3639,-.9314),19.1],
		[Vector2(31.1,-486.14),Vector2(-.9999,.0124),3.23],
		[Vector2(23.33,-515.88),Vector2(-.0403,-.9992),11.65]
	]:
		var origin: Vector2 = edge[0]
		var along: Vector2 = edge[1]
		var width: float = edge[2]
		var out := -along.orthogonal()
		var start := origin+out*.56+along*.58
		var end := start+along*(width-1.16)
		t._check(survey._walk_body(g.player,[start,end,start]),"Alto | frontage %s" % origin)
		var mid := origin+along*width*.5
		t._check(not survey._walk_body(g.player,[mid+out*.56,mid-out*.22]),"Alto | closed wall %s" % origin)
		for j in 32:
			var p := start.lerp(end,(j+.5)/32.0)
			var sunk := absf(MapData.sunk(p))
			if sunk > worst:
				worst = sunk
				sample = p
	t._check(worst < .012,"Alto | pavement, 288 points, max sinking %.3f m at %s" % [worst,sample])
	_fork(t,g,survey)

func _fork(t,g,survey) -> void:
	const Fork := preload("res://scripts/isleta_alto.gd")
	var mesh = preload("res://scripts/prueba_zaragoza_toledo.gd").new()
	var marks := 0
	for post in g.world.senales_urbanas.posts:
		var p := Vector2(post.position.x,post.position.z)
		if Geometry2D.is_point_in_polygon(p,PackedVector2Array(Fork.ISLAND)):
			marks += 1
			t._check(mesh._on_slab(p) and absf(MapData.sunk(p))<.001 and absf(post.position.y-MapData.height(p)-.04)<.001,"Alto | sign on island %s"%p)
	t._check(marks==3,"Alto | direction board, twin discs and STOP")
	_real(t,g,survey,mesh)
	t._realpalo_checks()
	t._farmacia_checks()
	t._realvalla_checks()
	# The hand-built corner and fence have their own pavement meshes.
	for path in [[Vector2(-41.49,-176.33),Vector2(-45.48,-159.71)],
			[Vector2(-46.1,-175.65),Vector2(-51.11,-153.48)]]:
		var a: Vector2 = path[0]
		var b: Vector2 = path[1]
		t._check(survey._walk_body(g.player,[a,b,a]),"Palo | walk down and back from %s"%a)
		var gaps := 0
		for i in 200:
			var p := a.lerp(b,i/199.0)
			if absf(MapData.sunk(p))>.001 or absf(MapData.foot(p)-MapData.height(p))>.05:
				gaps += 1
		t._check(gaps==0,"Palo | %d ground gaps at %s"%[gaps,a])
	# Follow the real footway between the walls and the line of trees.
	var row := 0
	for tree in g.world.tree_info:
		var p: Vector2 = tree.p
		if p.y< -485 or p.y> -440 or p.distance_to(Fork.trunk(p.y))>.025:
			continue
		if tree.kind==4 and not tree.down and mesh._on_slab(p):
			row += 1
	t._check(row==Fork.TREES.size(),"Alto | %d pollards in pits"%row)
	t._check(not survey._walk_body(g.player,[[35.3,-479.1],[31.73,-478.3]]),"Alto | the avenue wall closes the old recess")
	var samples := 0
	var missing := 0
	for path in [
		[[49.98,-496.85],[54.12,-495.59]],
		[[12.69,-461.29],[19.53,-478.66],[22.46,-486.52],[23.53,-496.3],[24.34,-503.6],[24.41,-515.87],[24.03,-527.15]],
		[[6.22,-432.38],[14.68,-450.94],[18.81,-460.12],[22.56,-468.42],[27.25,-486.15],[27.96,-486.74],[31.27,-486.78],[34.51,-486.53],
			[35.3,-483.96],[37.51,-475.94],[40.15,-464.79],[42.32,-458.07],
			[46.04,-440.88],[49.61,-424.12],[51.09,-416.56],[51.98,-412.0],[51.98,-411.26]],
	]:
		for i in path.size()-1:
			var a := Vector2(path[i][0],path[i][1])
			var b := Vector2(path[i+1][0],path[i+1][1])
			var free: bool = survey._walk_body(g.player,[a,b,a])
			if not free:
				var xf: Transform3D = g.player.global_transform
				var hit := KinematicCollision3D.new()
				for step in 100:
					var here := a.lerp(b,step*.01)
					xf.origin = Vector3(here.x,MapData.foot(here)+g.player.CLEAR,here.y)
					if g.player.test_move(xf,Vector3(b.x-a.x,0,b.y-a.y)*.01,hit,.001,true):
						print("Alto obstacle ",here," ",hit.get_collider().get_path()," ",hit.get_position())
						break
			t._check(free,"Alto | continuous pavement %s to %s" % [a,b])
			var n := ceili(a.distance_to(b)/.15)
			for j in n:
				var p := a.lerp(b,float(j)/n)
				samples += 1
				# A point exactly on a shared edge fails both strict triangle tests.
				# Check both sides within a tenth of a millimetre in that case.
				var covered: bool = mesh._on_slab(p)
				if not covered:
					var delta := Vector2(.0001,.0001)
					covered = mesh._on_slab(p-delta) and mesh._on_slab(p+delta)
				if not covered or absf(MapData.sunk(p))>.001:
					if missing < 3:
						print("Alto gap ",p," covered ",covered," sunk ",MapData.sunk(p))
					missing += 1
	t._check(missing==0,"Alto | kerb walks, %d gaps in %d samples"%[missing,samples])
	# Wheel tracks on both roads and across the connector. Keep the existing
	# routing and check the relief beside the new taper, not just its centre.
	var clear := true
	var contacts := 0
	for s in MapData.segs:
		if Vector2i(s.na,s.nb) not in [Vector2i(894,895),Vector2i(174,1102),Vector2i(1102,1103),Vector2i(1103,1104),Vector2i(1104,768),Vector2i(895,1156),Vector2i(1156,1157),Vector2i(1157,1103)]:
			continue
		var axis: Vector2 = s.a.direction_to(s.b)
		for j in 64:
			var p: Vector2 = s.a.lerp(s.b,j/63.0)
			for side in [-.84,.84]:
				var contact: Vector2 = p+axis.orthogonal()*side
				contacts += 1
				clear = clear and absf(MapData.foot(contact)-MapData.height(contact))<.05 and not Geometry2D.is_point_in_polygon(contact,PackedVector2Array(Fork.ISLAND))
	t._check(clear and contacts==1024,"Alto | %d wheel contacts by the fork" % contacts)

# Both road repairs and paving register for ground contact. Probe their
# actual footprints separately to catch a corner protruding over asphalt.
func _covers(surface: MeshInstance3D,p: Vector2) -> bool:
	var v := surface.mesh.get_faces()
	for i in range(0,v.size(),3):
		if Geometry2D.point_is_inside_triangle(p,Vector2(v[i].x,v[i].z),Vector2(v[i+1].x,v[i+1].z),Vector2(v[i+2].x,v[i+2].z)):
			return true
	return false

func _real(t,g,survey,mesh) -> void:
	const R = preload("res://scripts/cruce_real.gd")
	var total := 0
	var missing := 0
	# Both directions, with the normal mask on the four pavements.
	for path in [
		[[51.98,-411.26],[51.15,-407.03],[50.78,-405.15],[50.33,-402.56],[48.95,-395.2],[45.74,-386.35],[42.05,-379.5]],
		[[59.42,-442.53],[60.61,-435.72],[61.48,-429.91],[61.68,-425.91],[61.42,-420.52],[61.5,-415.34],[61.58,-410.14],[61.69,-408.01]],
		[[60.57,-401.82],[59.61,-401.21],[59.36,-399.87],[59.71,-396.98],[60.08,-391.57],[61.68,-379.2]],
		# The four corners at Real / Madrid. Pass the scaffold on both sides.
		[[-17.04,-252.52],[-22.03,-238.8],[-27.09,-229.4],[-33.67,-214.17],[-34.11,-213.81],[-34.8,-213.98],[-46.02,-224.23]],
		[[-9.98,-250.25],[-14.16,-240.54],[-18.9,-232.84],[-21.58,-226.03],[-20.88,-225.71],[-20.70,-224.89],[-24.16,-217.02],[-27.69,-209.31],[-27.7,-209.06],[-27.56,-208.78],[-19.17,-202.61]],
		[[-46.41,-217.29],[-36.2,-209.48],[-35.9,-208.96],[-35.9,-208.47],[-39.38,-199.7],[-42.3,-193.75]],
		[[-18.96,-197.01],[-29.64,-204.04],[-29.97,-204.09],[-30.25,-203.96],[-30.46,-203.69],[-36.01,-190.05]],
		# Across the previous joins on Palo, including both sides of the crossing.
		[[-42.39,-140.25],[-37.1,-135.44],[-30.86,-129.97],[-23.89,-123.55]],
		[[-50.26,-134.22],[-49.43,-134.85],[-49.04,-134.91],[-48.26,-134.66],[-45.58,-131.74],[-42.88,-128.91],[-37.5,-123.17],[-30.62,-116.87]],
		# Down from Palo to the farmacia plot and the mouth of La Palma.
		[[-55.04,-141.67],[-57.86,-130.48],[-61.02,-117.84],[-64.70,-103.65],[-66.44,-96.89],[-67.06,-92.63],[-69.61,-82.63],[-70.15,-82.14],[-73.30,-70.48]],
		[[-50.26,-134.22],[-51.19,-133.87],[-51.75,-132.83],[-54.94,-120.06],[-59.27,-102.62],[-60.03,-98.99],[-61.02,-94.29],[-62.03,-89.38]],
		# Both sides to the existing corner house and galvanized fence.
		[[-42.30,-193.75],[-44.96,-183.32],[-46.1,-175.65]],
		[[-36.01,-190.05],[-38.69,-183.26],[-41.49,-176.33]],
		[[-45.48,-159.71],[-48.79,-146.61],[-48.81,-146.26],[-48.6,-145.92],[-42.39,-140.25]],
		# Follow each kerb round the corner, including the two bends in the studio plot.
		[[4.05,-304.28],[-5.21,-282.78],[-5.58,-281.97],[-6.32,-281.62],[-7.49,-282.39],[-13.6,-287.95]],
		[[-13.71,-278.34],[-7.68,-273.64],[-7.22,-273.18],[-7.27,-272.86],[-12.68,-262.15],[-13.05,-261.69],[-17.18,-253.32]],
		[[13.53,-303.15],[8.57,-292.68],[5.07,-284.51],[1.41,-276.02],[1.68,-275.43],[22.42,-263.35],[23.89,-261.91],[26.8,-260.82]],
		[[6.07,-263.68],[-1.61,-268.29],[-2.08,-268.19],[-2.33,-267.76],[-9.51,-250.74]],
		[[42.87,-365.61],[49.04,-378.34],[49.73,-378.71],[53.77,-378.47],[54.37,-378.1],[56.53,-369.23]]
	]:
		for i in path.size()-1:
			var a := Vector2(path[i][0],path[i][1])
			var b := Vector2(path[i+1][0],path[i+1][1])
			var free: bool = survey._walk_body(g.player,[a,b,a])
			if not free:
				var hit := KinematicCollision3D.new()
				var pose: Transform3D = g.player.global_transform
				var steps := ceili(a.distance_to(b)/.14)
				for k in steps:
					var here := a.lerp(b,float(k)/steps)
					pose.origin = Vector3(here.x,MapData.foot(here)+g.player.CLEAR,here.y)
					if g.player.test_move(pose,Vector3(b.x-a.x,0,b.y-a.y)/steps,hit,.001,true):
						var collider = hit.get_collider()
						print("Real obstruction ",hit.get_position()," ",collider.get_path()," layer ",collider.collision_layer)
						break
			t._check(free,"Real | pavement %s to %s"%[a,b])
			var n := ceili(a.distance_to(b)/.12)
			for j in n:
				var p := a.lerp(b,(j+.5)/n)
				if not mesh._on_slab(p) or absf(MapData.sunk(p))>.001:
					if missing<5:
						print("Real gap ",p)
					missing += 1
				total += 1
	t._check(missing==0,"Real | %d gaps in %d pavement samples"%[missing,total])
	var fronts := 0
	for h in MapData.houses:
		if h.id not in preload("res://scripts/real_parra.gd").FRONTS:
			continue
		var u := Vector2(h.u[0],h.u[1])
		var start := Vector2(h.o[0],h.o[1])-u.orthogonal()*(1.0 if h.id=="real_73" else .46)
		var end := start+u*float(h.len)
		var gaps := 0
		var n := ceili(float(h.len)/.12)
		for j in n:
			var p := start.lerp(end,(j+.5)/n)
			if not mesh._on_slab(p) or absf(MapData.sunk(p))>.001:
				if gaps==0:
					print("Real missing slab ",h.id," at ",p)
				gaps += 1
		t._check(gaps==0,"Real | %s pavement gaps by %s"%[gaps,h.id])
		t._check(survey._walk_body(g.player,[start+u*.48,end-u*.48,start+u*.48]),"Real | on foot by "+h.id)
		fronts += 1
	t._check(fronts==11,"Real | fronts by La Parra and Las Delicias")
	# The old corner extended a second kerb out into the lane beside the red shop.
	var overlaps := 0
	var old_kerbs := 0
	for sq in preload("res://scripts/aceras_esquinas.gd").pieces():
		var kerbs: PackedVector3Array = sq.bordillo
		for i in range(0,kerbs.size(),3):
			var p := (kerbs[i]+kerbs[i+1]+kerbs[i+2])/3.0
			if (p.z> -371.2 and p.z< -358.9 and absf(p.x-33.54+(p.z+359.3)*.51)<1.25
					or Rect2(26.5,-355.7,4.2,10.6).has_point(Vector2(p.x,p.z))
					or Rect2(36.5,-349.8,4.6,2.7).has_point(Vector2(p.x,p.z))
					or Rect2(-46,-190,6,13).has_point(Vector2(p.x,p.z))):
				old_kerbs += 1
		var tiles: PackedVector3Array = sq.piso
		for i in range(0,tiles.size(),3):
			var a := Vector2(tiles[i].x,tiles[i].z)
			if not Rect2(48,-390,17,30).has_point(a):
				continue
			var b := Vector2(tiles[i+1].x,tiles[i+1].z)
			var c := Vector2(tiles[i+2].x,tiles[i+2].z)
			for p in [Vector2(56,-379.5),Vector2(56.7,-375),Vector2(57.9,-370)]:
				if Geometry2D.point_is_inside_triangle(p,a,b,c):
					overlaps += 1
	t._check(old_kerbs==0,"Real | no double kerbs at the four corners")
	t._check(overlaps==0,"Real | no leftover corner tiles in traffic lane")
	var row := 0
	for tree in g.world.tree_info:
		if tree.kind==4 and not tree.down and R.PIT.has(tree.p) and mesh._on_slab(tree.p):
			row += 1
	t._check(row==R.PIT.size(),"Real | %d trees clear of gates"%row)
	var paint = preload("res://scripts/pasos_cebra.gd").new()
	var bars := 0
	t._check(not survey._walk_body(g.player,[Vector2(14.03,-322.89),Vector2(11.82,-324.05)]),"Real | closed grey garage")
	t._check(survey._walk_body(g.player,[Vector2(10.85,-317.73),Vector2(14.84,-325.12)]),"Real | past the garage")
	var clear_junction := true
	for z in paint.crossings:
		if z.sources.size()==1 and z.sources[0].x==773:
			clear_junction = false
		if z.centre.distance_to(MapData.nodes[770])<7.0 or z.centre.distance_to(MapData.nodes[771])<7.0:
			clear_junction = false
		if not Rect2(48,-418,18,24).has_point(z.centre):
			continue
		bars += z.count
		for side in [-1,1]:
			var end: Vector2 = z.centre+z.along.orthogonal()*z.span()*side
			t._check(not mesh._on_slab(end) and mesh._on_slab(end+z.along.orthogonal()*.96*side),"Real | zebra landing %s"%end)
	t._check(clear_junction,"Real | clear junctions at La Parra, Alemania and Madrid")
	t._check(bars==8,"Real | one crossing, %d bars"%bars)
	var mask: int = g.player.collision_mask
	g.player.collision_mask = mask & ~2
	for van in [g.traffic.primo,g.traffic.gaseosas]:
		van.addresses()
		var stop: Dictionary = van.stops.real_69 if van==g.traffic.primo else van.stops.real_63
		var accessible: bool = van._allowed(stop.a,stop.b) and mesh._on_slab(stop.door)
		t._check(accessible and survey._walk_body(g.player,[stop.p,stop.door,stop.p]),"Real | delivery by "+stop.id)
	const M = preload("res://scripts/real_madrid.gd")
	for edge in [[M.A,M.B],[M.B,M.C]]:
		var mid: Vector2 = edge[0].lerp(edge[1],.5)
		var normal: Vector2 = edge[0].direction_to(edge[1]).orthogonal()
		t._check(not survey._walk_body(g.player,[mid-normal*.65,mid+normal*.42]),"Madrid | closed scaffold %s"%mid)
	for item in [[g.traffic.primo,"real_25"],[g.traffic.brofost,"real_33"],[g.traffic.primo,"real_45"],[g.traffic.primo,"real_55"],[g.traffic.brofost,"real_59"],[g.traffic.brofost,"real_47"],[g.traffic.gaseosas,"real_53"]]:
		item[0].addresses()
		var stop: Dictionary = item[0].stops[item[1]]
		var access: bool = item[0]._allowed(stop.a,stop.b) and mesh._on_slab(stop.door)
		t._check(access and survey._walk_body(g.player,[stop.p,stop.door,stop.p]),"Real | delivery by "+stop.id)
	# The test walk alone cannot detect an old apron sticking into the road.
	var asphalt: MeshInstance3D = g.world.get_node("PaloCalzada")
	var paving: MeshInstance3D = g.world.get_node("RealColon")
	for p in [Vector2(-49.56,-136.02),Vector2(-49.43,-135.94),Vector2(-49.23,-135.87)]:
		t._check(_covers(asphalt,p) and not _covers(paving,p),"Palo | clear of the former pointed pavement %s"%p)
	var found_skip := false
	for ramp in g.world.extra_ramps:
		if ramp[0].distance_to(Vector2(-23.78,-221.67))<.15 and ramp[2]:
			found_skip = true
	t._check(found_skip,"Madrid | skip in the recess by the blue gate")
	var wheel_gaps := 0
	for pair in [[771,772],[772,773],[773,774],[774,775],[775,776],[776,777],[777,778]]:
		var start: Vector2 = MapData.nodes[pair[0]]
		var end: Vector2 = MapData.nodes[pair[1]]
		for k in 64:
			for side in [-.84,.84]:
				var contact: Vector2 = start.lerp(end,k/63.0)+start.direction_to(end).orthogonal()*side
				if absf(MapData.foot(contact)-MapData.height(contact))>.05:
					wheel_gaps += 1
	t._check(wheel_gaps==0,"Real | %d gaps at 896 wheel contacts"%wheel_gaps)
	for pair in [[772,773],[773,774],[774,775],[775,776],[776,777],[777,778],[775,2380],[1104,768],[768,769],[768,1105],[1105,1106],[1105,1239],[770,771],[771,772],[1724,771],[771,2400]]:
		var a: Vector2 = MapData.nodes[pair[0]]
		var b: Vector2 = MapData.nodes[pair[1]]
		# This stretch of Real runs between two existing skip ramps. The
		# road axis itself goes through the boards further up and down.
		if pair==[770,771]:
			a = b.move_toward(a,36.0)
		elif pair==[771,772]:
			b = a.move_toward(b,33.0)
		t._check(survey._walk_body(g.player,[a,b,a]),"Real | traffic axis %s"%str(pair))
	g.player.collision_mask = mask

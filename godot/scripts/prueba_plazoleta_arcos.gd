extends RefCounted

const Plaza = preload("res://scripts/plazoleta_arcos.gd")
const Seats = preload("res://scripts/asientos.gd")

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.player.p = Vector2(110.1,229.65)
	g.player.sync()
	await t._frames(25)
	for p in Plaza.BENCHES:
		var seat := Seats.near(p,g,0.35)
		t._check(not seat.is_empty() and absf(seat.y-MapData.foot(p)-0.49)<0.12,"Plazoleta | seat and ground at %s" % p)
	t._check(g.world.tree_info.any(func(info): return info.p.distance_to(Plaza.TREE) < 0.1 and info.shape != null),"Plazoleta | tree registered with collision")
	var clearance := INF
	for p in Plaza.POTS + Plaza.BENCHES + [Plaza.BIN, Plaza.TREE, Plaza.SIGN]:
		clearance = minf(clearance,MapData.road_edge_dist(p))
	t._check(clearance>0.3,"Plazoleta | street furniture off the carriageway (centres %.2f m)" % clearance)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	t._check(survey._walk_body(g.player,[[112.6,229.52],[110.15,229.52],[110.15,228.28],[108.4,228.32],[106.5,228.57],[104.8,228.64]]),"Plazoleta | zebra through the benches and past the north planter")
	t._check(survey._walk_body(g.player,[[110.14,229.52],[110.0,231.46],[109.57,232.42],[109.57,233.7],[109.7,234.52],[110.15,235.25]]),"Plazoleta | between the tree, seats and planters")
	if t.shots:
		var views := [[116.83,236.5,2.1,108,226.3,2.65],[105.68,237.1,2.1,115,227.5,2.5],[113.7,231.5,2.1,95.6,231,3],[109.4,229.9,1.9,121,238,3.8],[116,231,9,110,227,0],[114,241,1.7,109,225,2.3],[116,224,1.7,122,233,3.7],[112.5,231.2,1.7,102,222,2.8],[112,232,34,111,231,0],[115.7,219.1,1.7,111,227,2],[103.2,232.2,1.8,94.9,232.2,3.5],[114.3,232,1.8,120,217,3.2],[117,230,1.55,107,230,1.55],[117,245,2,122,234,3.3],[110.2,231.5,1.6,115.5,226,1.5]]
		for j in views.size():
			var v: Array = views[j]
			var a := Vector2(v[0],v[1])
			var b := Vector2(v[3],v[4])
			g.player.p = a
			g.player.sync()
			if j==0:
				await t._frames(50)
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),"vista_pla%02d"%j,65.0)
	t._check(g.world.maxiprecio!=null,"Plazoleta | adjacent shop preserved")
	await t._maxiprecio_checks()

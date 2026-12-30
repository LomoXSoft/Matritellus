extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.player.p = Vector2(-83,-69)
	g.player.sync()
	await t._frames(25)
	var shop = g.world.palma_estanco
	t._check(shop != null and shop.fits,"Palma | tobacconist still fits original surveyed corners")
	var axis: Vector2 = (shop.PE-shop.PA).normalized()
	var normal := Vector2(-axis.y,axis.x)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var start: Vector2 = shop.PA+axis*1.1+normal*.56
	var end: Vector2 = shop.PA+axis*7.0+normal*.56
	t._check(survey._walk_body(g.player,[start,end,start]),"Palma | both ways under the overhang, 56 cm from ground floor")
	var walls := 0
	for x: float in [1.5,3.05,5,6.6]:
		var wall: Vector2 = shop.PA+axis*x
		if not survey._walk_body(g.player,[wall+normal*1.1,wall-normal*.12]):
			walls += 1
	t._check(walls==4,"Palma | four wall stops (%d/4)"%walls)
	var street := [[-74,-63.5],[-95.5,-84.5],[-105.1,-93.8],[-110.4,-99.1],[-113.9,-102.2],[-162,-136],[-167.7,-139.6]]
	for i in street.size()-1:
		t._check(survey._walk_body(g.player,[street[i],street[i+1]]),"Palma | street %d"%i)
	var points := 0
	var worst := 0.0
	for h in MapData.houses:
		if h.id not in ["palma_7","palma_9","palma_10","palma_11","palma_12","palma_13","palma_14","palma_15","palma_16","palma_18"]:
			continue
		var u := Vector2(h.u[0],h.u[1])
		var base_point := Vector2(h.o[0],h.o[1])
		var left := base_point+Vector2(-u.y,u.x)*.5
		var right := left+u*float(h.len)
		t._check(survey._walk_body(g.player,[left+u*.36,right-u*.36]),"Palma | pavement "+str(h.id))
		for k in 10:
			var sample_pos := left.lerp(right,(k+.5)/10.0)
			worst = maxf(worst,absf(MapData.sunk(sample_pos)))
			points += 1
	t._check(points == 100 and worst < .012,"Palma | pavement support, %d samples, max sinking %.3f m"%[points,worst])
	if t.shots:
		var views := [[-73,-62.4,1.8,-90,-76,2.1],[-80.5,-69.8,1.65,-85.7,-69.3,1.95],[-87.6,-76.3,1.7,-96,-79.1,2.35],[-101.2,-90.2,1.75,-95,-76.7,2.46],[-83.9,-73.4,1.75,-87.5,-82.4,3.55],[-89.1,-78,1.8,-100.8,-94,2.31],[-105,-93.8,1.7,-92,-86.5,2.15],[-110.7,-99.2,1.75,-119,-105,2.4],[-120.9,-107,1.7,-131.8,-110.9,2.55],[-136.8,-118.4,1.8,-126,-106.5,2.37],[-138,-119,1.8,-148.5,-121.4,3],[-151.5,-127.6,1.75,-138,-114,4.95],[-151.1,-128.6,1.85,-160,-130.1,2.5],[-160.3,-135.3,1.7,-147.8,-129,2.8],[-146.8,-125.4,1.7,-153.3,-134,2.5],[-137.9,-119.2,1.7,-132,-119.8,2],[-121,-107.2,1.75,-131.8,-120,2.6],[-160,-134,1.7,-173,-140,2],[-124,-104,55,-119,-104,0],[-93,-75,18,-94,-84,0],[-153,-122,23,-144,-123,0],[-129,-113,1.7,-145,-123,2.5],[-105,-94,1.7,-91,-80,1.8],[-156,-129.3,1.86,-153,-133.7,2.77],[-149,-124.9,1.7,-145.4,-128.9,2.7],[-137.9,-121.35,1.68,-141.4,-117.05,4.7],[-97.4,-83.3,1.9,-93.83,-88.17,3.3],[-126.25,-115.3,1.7,-140,-116.75,3.55]]
		for j in views.size():
			var v: Array = views[j]
			var a := Vector2(v[0],v[1])
			var b := Vector2(v[3],v[4])
			g.player.p = a
			g.player.sync()
			if j==0:
				await t._frames(50)
			for npc in g.npcs:
				if is_instance_valid(npc) and npc.get("_label") != null:
					npc._label.hide()
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),"vista_pma%02d"%j,65.0)
	await t._real_palma_checks()
	await t._palma_estanco_checks()
	await t._palma_estanco_dentro_checks()

extends RefCounted

func run(t,g) -> void:
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.paseos.on = true
	g.eventos.set_paused(false)
	g.set_rain(false,1e9)
	g.player.hide()
	g.hud.play_ui.hide()
	var r = g.rondas
	var n = g.named.alcaldesa
	var folder = n._hr.get_node("Carpeta")
	t._check(not g.recress.done() and g.npcs.count(n) == 1 and n._hl.has_node("Bolso") and n._hr.has_node("Pulsera"),"Virginia is in town before the tournament")
	for row in [
		[0,10.5,"ayuntamiento"],[0,14.0,"cafe_vicky","maruja"],
		[1,10.5,"evento"],[1,17.5,"cristo"],
		[2,11.0,"maribel"],[2,17.5,"ayuntamiento"],
		[3,10.5,"salud"],[3,18.0,"santa_ana"],
		[4,11.0,"ayuntamiento"],[4,19.5,"con_fede","alcalde"],
		[5,11.0,"kroketa"],[5,18.0,"cristo"],
		[6,10.5,"evento"],[6,14.5,"aperitivo"],[6,23.5,"square"]
	]:
		g.weekday = row[0]
		g.day_n = row[0]
		g.player.p = Vector2(7000,7000)
		g.set_time(row[1])
		g.eventos.sync_hours()
		r._visit(n,n.id,"virginia","")
		var at: String = r._at.get(n.id,{}).get("kind","")
		t._check(at == row[2] and not n.away and folder.visible == (at=="ayuntamiento"),"day %d at %.1f | %s expected %s" % [row[0], row[1], at,row[2]])
		if row.size() == 4:
			var partner = g.named[row[3]]
			r._visit(partner,partner.id,r.ROUNDS[partner.id],"")
			t._check(is_equal_approx(n.home.distance_to(partner.home),1.5),"Meet "+partner.id)
		if t.shots and (row[0]==0 and at=="ayuntamiento" or at=="con_fede"):
			# Restore nearby actors after the distant-player test before freezing culling.
			n.show()
			g.named.alcalde.visible = at == "con_fede"
			g.phase = "selfshot"
			g.set_time(12.0)
			g.player.p = n.p + Vector2(4,4)
			g.player.sync()
			await t._frames(28)
			var centre: Vector3 = n.global_position + Vector3.UP*0.94
			var front := Vector3(sin(n.h),0,cos(n.h))
			if at == "con_fede":
				var axis: Vector3 = g.named.alcalde.global_position - n.global_position
				centre += axis * 0.5
				front = axis.normalized().rotated(Vector3.UP,PI/2)
			for i in [-1,0,1]:
				if at == "con_fede" and i == 0: continue
				var aim: Vector3 = front.rotated(Vector3.UP,0.36*i) if at == "ayuntamiento" else front.rotated(Vector3.UP,0.25)*i
				await t._view_at(centre+aim*(3.25 if at=="ayuntamiento" else 4.5)+Vector3.UP*0.5,centre,"virginia_"+at+str(i),42)
			g.phase = "free"

	# Exercise the cutscene handoff even without playing the full arcade tournament.
	var arcade = g.recress
	g.eventos.set_paused(true)
	g.stats.recress = {"stage":"final","posters":[]}
	arcade.st = g.stats.recress
	arcade._keep_place(g.named.alcalde)
	arcade._inside_people.alcalde = g.named.alcalde
	arcade._begin_scene()
	arcade._night()
	t._check(arcade._inside_people.alcaldesa == n and n.scene_idle and n.visible and n.state == "busy" and not folder.visible, "One Virginia in the closing shot")
	arcade._finished()
	t._check(g.named.alcaldesa == n and not n.is_queued_for_deletion() and n.state == "idle" and not n.scene_idle, "The same Virginia after closing")
	g.player.p = Vector2(7000,7000)
	g.day_n = 7
	g.weekday = 0
	g.set_time(23)
	r._visit(n,n.id,"virginia","")
	t._check(r._at.get(n.id,{}).get("kind") == "recreativos","An occasional evening outside the reopened arcade")
	g.set_time(10)
	r._visit(n,n.id,"virginia","")
	t._check(folder.visible and n.home == r.base[n.id][0],"Back to the town hall after the scene")

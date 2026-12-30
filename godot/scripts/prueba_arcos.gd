extends RefCounted

func run(t,g) -> void:
	var sf = g.world.atajo_arcos
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	await t._frames(20)
	print("Arcos span ",sf.span_on(sf.fin_a,sf.fin_b,false)," to ",sf.span_on(sf.fout_a,sf.fout_b,true)," length ",sf.runs[-1]," radius ",sf.rmin)
	t._check(sf.rmin>14.5 and sf.gate_in.half>=1.95 and sf.gate_out.half>=2.29,"Arcos | bends and mouths")
	t._check(sf.gate_in.mid.distance_to(Vector2(105.4,316.63))<0.24 and sf.gate_out.mid.distance_to(Vector2(63.72,331.4))<0.32,"Arcos | both gates on their plots")
	t._patio_sections(sf,"Arcos")
	if t.shots:
		var views := [[115.5,315,2,105,317,2],[114,304,2,103,305,2.7],[117,327,2.1,107,329,2.5],[59.7,328,1.9,64,330,1.5],[89,323,53,85,322,0],[114,334,2.1,108,311,2],[103,314.7,1.8,94,315,1.5],[86,318,2,74,327,1.6],[69,330,1.9,85,319,1.5],[119,319,10,99,317,0],[109,305,1.7,108,322,1.7],[111,322,1.7,101,319,2.5]]
		for j in views.size():
			var v: Array = views[j]
			var a := Vector2(v[0],v[1])
			var b := Vector2(v[3],v[4])
			g.player.p = a
			g.player.sync()
			if j==0:
				await t._frames(50)
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),"vista_arca%02d"%j,65.0)
	await t._patio_drives("arcos",9)

	var shortcut = sf.shortcut
	t._check(not sf.gate_in.broken and not sf.gate_out.broken,"Arcos | both gates repaired")
	var had = g.stats.get("atajos", null)
	g.stats.erase("atajos")
	var before: int = shortcut.found_runs
	for rep in 2:
		for gate in [sf.gate_in,sf.gate_out]:
			shortcut._count_pass(gate.mid)
	t._check(g.stats.get("atajos",[])==["arcos"] and shortcut.found_runs==before+1,"Arcos | counts once")
	if had==null:
		g.stats.erase("atajos")
	else:
		g.stats.atajos = had

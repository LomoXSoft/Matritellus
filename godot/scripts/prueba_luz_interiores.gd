extends RefCounted
## --selftest --luz-interiores [--window]
const Chara := preload("res://scripts/chara.gd")
const ROOM := Chara.FigureLight.ROOM

func _layer(root: Node3D, wanted: int) -> bool:
	var meshes := root.find_children("*","MeshInstance3D",true,false)
	return not meshes.is_empty() and meshes.all(func(m): return m.layers == wanted)

func run(t,g) -> void:
	g.phase = "selfshot"
	g.clock_hold = true
	g.set_time(11.0)
	g.hud.play_ui.hide()
	g.player.show()
	var sun_mask: int = g.sun.light_cull_mask
	var npc = g.spawn_neighbour(g.player.p,true,g._neighbour_look("old_f"))
	# Move the figures independently of the camera, as when a worker clocks off.
	var wrong: Array = []
	var doors: Array = g.entradas.shops(true)
	for door in doors:
		g.player.p = door.in_spawn
		npc.p = door.in_spawn + Vector2(0.5,0)
		await t.get_tree().process_frame
		var expected := 1 if door.get("al_aire")==true else ROOM
		if not _layer(npc.vis,expected) or not _layer(g.player.vis,expected):
			wrong.append([door.get_script().resource_path,door.in_spawn])
	t._check(doors.size()>30 and wrong.is_empty(),"Lighting on both figures at %d entrances, mismatches %s" % [doors.size(),wrong])
	var pool = g.world.climatizada.dentro
	g.player.p = pool.spot(62,8)
	npc.p = pool.spot(62,-8)
	await t.get_tree().process_frame
	t._check(_layer(g.player.vis,ROOM) and _layer(npc.vis,ROOM),"Indoor pool even beyond the usual door radius")
	var clinic = g.world.salud.dentro
	g._use_door(true,clinic)
	g.player.p = clinic.ORIGIN + Vector2(-0.7,7.5)
	npc.p = clinic.ORIGIN + Vector2(0.7,7.5)
	g.player.h = 0.1
	npc.h = -0.2
	g.player.sync()
	npc.sync()
	await t._frames(3)
	npc.set_look(npc.look_data.duplicate())
	g.player.set_look(g.player.look.duplicate())
	t._check(_layer(npc.vis,ROOM) and _layer(g.player.vis,ROOM) and (sun_mask & ROOM)==0,"Dressing inside stays under the lamps")
	t._check(not clinic.patients.is_empty() and _layer(clinic.patients[0],ROOM),"Seated patient in the waiting room")
	if t.shots:
		var mid: Vector3 = g.player.global_position+Vector3(0.7,1.08,0)
		await t._view_at(mid+Vector3(0,0.6,3.8),mid,"luz_hospitalillo_"+RenderingServer.get_current_rendering_method(),37)
	g._use_door(false)
	await t._frames(2)
	t._check(_layer(npc.vis,ROOM) and _layer(g.player.vis,1),"The player can leave the neighbour indoors")
	g.casa.set_state(5)
	g.casa.set_epilogo(2)
	g._use_door(true,g.casa)
	npc.p = g.casa.patio_spawn
	g.player.p = g.casa.patio_door
	await t._frames(2)
	t._check(_layer(npc.vis,1) and _layer(g.player.vis,ROOM),"Patio and house on opposite sides of the threshold")
	npc.p = g.casa.patio_door
	g.player.p = g.casa.patio_spawn
	await t._frames(2)
	t._check(_layer(npc.vis,ROOM) and _layer(g.player.vis,1),"Walk through the wicket in both directions")
	var shadows: bool = g.sun.shadow_enabled
	g.sun.shadow_enabled = false
	g.set_time(23)
	g.player.p = g.casa.in_spawn
	g.sit_down({"p":g.player.p,"h":0.0,"y":g.player.global_position.y+0.38})
	await t._frames(2)
	t._check(_layer(g.sitting.fig,ROOM) and _layer(g.player.vis,ROOM),"Seated double and standing body indoors even at night without shadows")
	g.stand_up()
	var bed := preload("res://scripts/mueble.gd").new()
	g.casa.add_child(bed)
	bed.build("oliva",false)
	g.muebles.models[9876] = bed
	g.muebles.lie_down({"uid":9876,"place":bed.places[0]})
	t._check(_layer(g.muebles.sleeper,ROOM),"The head above the quilt uses the lamps too")
	g.muebles.rise()
	g.muebles.models.erase(9876)
	bed.queue_free()
	g._use_door(false)
	g.sun.shadow_enabled = shadows
	g.set_time(12)
	for outside in [g.world.piscina_verano.dentro,g.world.camponuevo.dentro]:
		g._use_door(true,outside)
		npc.p = g.player.p+Vector2.RIGHT
		await t._frames(2)
		t._check(not g.under_roof() and _layer(npc.vis,1) and _layer(g.player.vis,1),"Open grounds after a door transition: "+outside.name)
		g._use_door(false)
	# A few steps, without ever going through a scene change.
	var k = g.kebab
	var s = g.world.sopiss
	var m = g.world.mercamona
	var x: float = m.un + 6.0
	for pair in [[k.spot(8,k.FRONT-1),k.spot(8,k.FRONT+1),"Kebab Luis"],
			[s.desk_spots[0],s.SE+Vector2(2,2),"Sopiss"],
			[m.spot(x,-35),m.spot(x,-42),"Mercamona"]]:
		g.player.p = pair[0]
		npc.p = pair[1]
		await t._frames(2)
		var good: bool = _layer(g.player.vis,ROOM) and _layer(npc.vis,1)
		g.player.p = pair[1]
		npc.p = pair[0]
		await t._frames(2)
		t._check(good and _layer(g.player.vis,1) and _layer(npc.vis,ROOM),"Walk between cover and open sky at "+pair[2])
	var ring := preload("res://scripts/toros.gd").O
	g.player.p = ring
	npc.p = ring + Vector2.RIGHT
	await t._frames(2)
	t._check(_layer(g.player.vis,1) and _layer(npc.vis,1) and g.sun.light_cull_mask==sun_mask,"The bullring stays outdoors and the sun mask is unchanged")

extends RefCounted

func _photo(t,g,group,key: String,offset: Vector3,high:=1.03) -> void:
	if not t.shots:
		return
	g.phase = "selfshot"
	var middle: Vector2 = group.mid
	var f: Vector2 = group.front
	var aim := Vector3(middle.x,group.members[0].global_position.y+high,middle.y)
	g.cam.global_position = aim+Vector3(f.x,0,f.y)*offset.z+Vector3(f.y,0,-f.x)*offset.x+Vector3.UP*offset.y
	g.cam.look_at(aim)
	g.cam.fov = 43
	g.cam.reset_physics_interpolation()
	g.lights.tick(0.55,middle)
	g.apartes.tick(1.0)
	for n in group.members:
		n.show()
	await t._shot("pandilla_"+key)

func _time(q,g,h: float,d: int) -> void:
	g.set_time(h)
	g.weekday = d
	g.ninos._street(g.ninos.street_time())
	q.sync()

func _advance(group,seconds: float) -> void:
	for i in roundi(seconds*30):
		for n in group.members:
			n.tick_bark(1.0/30)
		group.tick(1.0/30)

func run(t,g) -> void:
	var q = g.pandillas
	g.menu.close()
	g.phase = "selfshot"
	g.dev_blind = true
	g.chavisca = false
	g.paseos.on = true
	g.player.hide()
	g.hud.play_ui.hide()
	g.set_rain(false,1e9)
	g.day_n = 3
	var initial: int = g.npcs.size()
	t._check(q!=null and q.street.size()==(10 if Settings.lean() else 19),"actual young street roster")
	t._check(not q.bench.is_empty(),"real seat at the Paseo")
	for id in ["jonathan","moha"]:
		var n = g.named[id]
		t._check(g.npcs.count(n)==1 and n.age_group=="young" and not n.is_minor() and g.comunidad.in_guide(id),"unique and collectible "+id)
		t._check(g.gacha.look_of(id)==n.look_data and Loc.t(id).size()>=4 and Loc.t("n_"+id)!=id,"own name, wardrobe and dialogue "+id)
	g.player.p = Vector2(-60,-1180)
	_time(q,g,8.52,0)
	t._check(q.current and q.current.kind=="ies" and q.current.members.all(func(n):return n.is_minor()),"before school")
	if q.current:
		var group = q.current
		_advance(group,1.9)
		t._check(group.members.any(func(n):return n.is_barking()),"first line")
		_advance(group,2.1)
		t._check(group.members[1].is_barking() and not group.members[0].is_barking(),"reply in turn")
		await _photo(t,g,group,"instituto",Vector3(0,2.1,7.16))
	_time(q,g,9.25,0)
	g.ninos._street(false)
	t._check(not q.current and q.street.all(func(n):return not n.is_minor() or n.away),"nobody skips class")
	_time(q,g,14.15,1)
	t._check(q.current and q.current.kind=="salida","end of classes")
	_time(q,g,14.15,5)
	t._check(not q.current,"no school on Saturday")
	g.player.p = q.bench.c if not q.bench.is_empty() else Vector2.ZERO
	_time(q,g,17.5,2)
	t._check(not q.current,"occupied bench stays free of visitors")
	if q.bench:
		g.player.p += q.bench.f*6
	q.sync()
	if not q.current:
		t._check(false,"Paseo visit")
		return
	var group = q.current
	t._check(group.kind=="paseo" and group.members.size() in [2,3,4,5] and group.members.has(g.named.moha) and group.members.has(g.named.jonathan),"both locals visit in the afternoon")
	t._check(group.rivals == [g.named.jonathan,g.named.moha] and group.lines.size()==4,"Only the two riders trade their opening jabs")
	_advance(group,3)
	t._check(group.action=="video" and group.phone and group.phone._hr.position.z>0.7,"showing an actual phone")
	t._check(group.members.front()._fl.position.z>0.4 and not g.Asientos.near(q.bench.c,g,0.12),"real bench occupied with feet raised")
	await _photo(t,g,group,"paseo",Vector3(-0.15,2.1,5.3))
	_advance(group,10.6)
	var can = g.named.moha._handheld
	var mouth: Vector3 = g.named.moha.neck.to_global(Vector3(0.07,1.21,0.47))
	var gap: float = can.to_global(Vector3.UP*0.18).distance_to(mouth)
	t._check(can.visible and can.rotation.x< -0.65 and gap<0.06,"Roster rim position %.3f m, angle %.2f and visible %s" % [gap,can.rotation.x,can.visible])
	await _photo(t,g,group,"roster",Vector3(0.43,1.65,4.66))
	g.talk_npc = g.named.jonathan
	q.tick(0.1)
	_time(q,g,19.7,2)
	t._check(q.current==group,"wait for player conversation")
	g.talk_npc = null
	q.sync()
	t._check(not q.current and q.previous.is_empty() and q.lads.all(func(n):return n.walker and not n.still and n.state=="idle"),"return to walking")
	_time(q,g,20.72,3)
	t._check(q.current==null,"no dinner on Thursday")
	g.player.p = g.world.kebabdeluxe.spot(3,3.8)
	_time(q,g,20.72,4)
	t._check(q.current and q.current.kind=="cena" and q.table.visible,"Friday dinner")
	if q.current:
		group = q.current
		_advance(group,2)
		t._check(group.members.all(func(n):return n.has_meta("deluxe_diner") and (not n._handheld or not n._handheld.visible)),"diners have no street prompts or handhelds")
		var wrap: Node3D = q.table.get_child(0)
		t._check(wrap.to_global(Vector3.RIGHT*0.25).distance_to(group.members[0].neck.to_global(Vector3(0.057,1.19,0.48)))<0.015,"wrap reaches the intended diner")
		await _photo(t,g,group,"cena",Vector3(-3.87,0.65,2.93),1.34)
		await _photo(t,g,group,"mesa",Vector3(-3.13,0.89,-0.29),1.52)
	g.player.p = g.world.plaza.spot(5,15)
	_time(q,g,22.0,4)
	t._check(q.current and q.current.kind=="plaza" and not q.table.visible and not g.npcs.any(func(n):return n.has_meta("deluxe_diner")),"late group and no leftovers")
	if q.current:
		group = q.current
		_advance(group,2)
		t._check(group.members.all(func(n):return not n.is_minor()) and group.action=="selfie" and group.phone._hr.position.y>1.35,"night selfie with adult friends")
		await _photo(t,g,group,"plaza",Vector3(1.0,1.35,6.35))
		var unavailable = group.members[0]
		unavailable.floor_now()
		q.sync()
		t._check(unavailable.state=="down" and not q.previous.has(unavailable),"a fall takes precedence")
		unavailable.stand_up()
		unavailable.state = "idle"
	_time(q,g,1.0,5)
	t._check(q.current==null and g.npcs.size()==initial and q.previous.is_empty(),"no extra street NPCs after the day")
	var rec = g.recress
	g.set_time(18.5)
	g.stats.recress = {"stage":"hecho","posters":[]}
	rec.load_state()
	g.indoors = true
	g.inside_of = rec.sala
	rec.sala.approach(rec.sala.in_spawn,true)
	g.player.p = rec.sala.in_spawn
	q.sync()
	t._check(q.arcade and q.arcade.members.size()==2 and q.arcade.members.all(func(n):return rec._regulars.has(n) and n.age_group=="young"),"two existing arcade places")
	if q.arcade:
		group = q.arcade
		_advance(group,3.3)
		t._check(group.members[0]._hl.position.z>0.5 and group.members[1]._hr.position.z>0.5,"hands over the controls")
		t._check(rec.at_ladrillazo(rec.sala.cabinets[6][0]) and rec.at_hit_vip(rec.sala.cabinets[7][0]),"player cabinets accessible")
		await _photo(t,g,group,"galaxy",Vector3(-0.99,1.53,-5.17))
	g.indoors = false
	g.inside_of = null
	q.sync()
	t._check(not q.arcade,"arcade dialogue stops outside")
	q.reset()
	# Exercise the real physics loop with the normal street camera.
	g.phase = "free"
	g.talk_npc = null
	g.set_time(22.0)
	g.player.p = g.world.plaza.spot(5.1,14.4)
	g.player.sync()
	await t._frames(25)
	t._check(q.current and q.current.kind=="plaza" and q.current.elapsed>0,"normal gameplay starts the meeting")
	for id in ["jonathan","moha"]:
		var n = g.named[id]
		g.talk_to(n,true)
		t._check(g.dlg and g.dlg.from==n and Loc.t(id).has(g.dlg.lines),"own dialogue during gathering "+id)
		await t._skip_dialog()
	q.reset()

extends RefCounted

func run(t) -> void:
	var g = t.g
	var a = g.tiburcia
	var hall = g.world.salud.dentro
	var n = a.n
	g.save_prefix = "user://selftest_tiburcia_"
	g.dev_blind = true
	g.chavisca = false
	g.clock_hold = true
	g.paseos.on = true
	for language in Loc.LANGS:
		Loc.lang = language
		var ok := true
		for dest in [a.HALL]+a.OUTINGS:
			var chats = Loc.t("tiburcia_en_"+dest)
			ok = ok and chats is Array and chats.size()==2 and chats[1].size()==2
		for voice in a.REPLIES.values()+["sala0","sala1","sala2","sala3","adult","kid","young","old"]:
			ok = ok and Loc.TX.has("tiburcia_r_"+voice) and a._line(voice,2,0)!=a._line(voice,3,0)
		t._check(ok,"Tiburcia | conversations and replies "+language)
	Loc.lang = "es"
	g.day_n = 0
	g.set_time(7.9)
	a.tick(1.0)
	t._check(n.away and n.age_group=="old" and n.shown_name()=="Tiburcia «La Chocha»","Tiburcia | before 8")
	g.set_time(8.0)
	g.player.p = g.entradas.spot(hall,false)
	g.player.sync()
	a.tick(1.0)
	await t._frames(8)
	t._check(hall in g.entradas.shops() and g.entradas.enter_here()==hall and g.entradas.set_id_of(hall)=="set_salud","Tiburcia | main door")
	g.entradas.enter()
	await t._frames(12)
	t._check(hall.visible and hall.patients.size()==4 and n.visible and not n.away and n.p.distance_to(hall.in_spawn)<6,"Tiburcia | waiting room")
	var seen := []
	var high := false
	var answers := []
	for i in 180:
		await t._frames(3)
		if a.seat_label!=null and a.seat_label.visible and a.seat_label.text not in answers:
			answers.append(a.seat_label.text)
		if n.wave_left>0.0:
			high = high or n._hl.position.y>1.42
			if a.last_person not in seen:
				seen.append(a.last_person)
				print("Tiburcia saluda ",seen.size()," ",n.p," ",n._label.text)
		if seen.size()>=4:
			break
	t._check(seen==hall.patients and high and n._label.text.contains("entrada y salida"),"Tiburcia | consecutive waves")
	t._check(answers==Loc.t("tiburcia_primera").slice(0,3),"Tiburcia | patients answer in order")
	_repeats(t,a,hall.patients[0])

	if t.shots:
		g.hud.play_ui.hide()
		g.hud.toast("")
		await t._frames(16)
		g.phase = "selfshot"
		var centre: Vector3 = n.global_position+Vector3.UP*1.35
		await t._view_at(centre+Vector3(1.7,0.29,2.4),centre,"tiburcia_saludo",55.0)
		await t._view_at(hall.global_position+Vector3(-2.41,2.24,3.54),hall.global_position+Vector3(1.48,1.19,9.54),"tiburcia_sala",55.0)
		await t._view_at(hall.global_position+Vector3(-1.6,2.22,12.88),hall.global_position+Vector3(1.52,1.22,7.15),"tiburcia_pasillo",55.0)
		g.phase = "free"
	g.set_time(13.0)
	var walked := false
	# Allow the walk back from the last chair at the far end of the hall.
	for i in 70:
		if a.place!=a.HALL:
			break
		await t._frames(5)
		if a.place==a.HALL:
			walked = walked or (not n.away and n.home==hall.in_door)
	t._check(walked and not n.away and a.place=="plaza","Tiburcia | leaves for the square at 13")
	g.player.p = g.entradas.spot(hall,true)
	g.player.sync()
	await t._frames(10)
	g.entradas.leave()
	g.set_time(13.0)
	a.tick(1.0)
	t._check(not n.away and not hall.visible and g.player.p==g.world.salud.door,"Tiburcia | midday")
	for d in 7:
		g.day_n = d
		g.set_time(13)
		a.tick(1.0)
		var dest: String = a.place
		var ok: bool = not n.away and dest==a.OUTINGS[d%3] and n.p.distance_to(a.path[0])<0.5
		for hour in [13.5,14.0,15.0,16.0,17.0]:
			g.set_time(hour)
			a.tick(1.0)
			ok = ok and not n.away and dest==a.place
		for i in range(1,a.path.size()):
			ok = ok and g.paseos._clear(a.path[i-1],a.path[i])
		g.set_time(20.9)
		a.tick(1.0)
		t._check(ok and dest==a.place,"Tiburcia | one walk "+dest+" "+str(d))
		g.set_time(21)
		a.tick(1.0)
		t._check(n.away,"Tiburcia | home "+str(d))

	g.day_n = 0
	g.set_time(17.2)
	a.tick(1.0)
	var front: Vector2 = (g.world.plaza.spot(-8,14)-a.path[0]).normalized()
	g.player.p = a.path[0]+front*3.1
	g.player.sync()
	for i in 16:
		if n.wave_left>0.0:
			break
		await t._frames(3)
	t._check(n.wave_left>0.0 and a.last_person==g.player,"Tiburcia | greets player in square")
	if t.shots:
		await t._frames(16)
		g.phase = "selfshot"
		g.player.visible = false
		var occluding := []
		for other in g.npcs:
			if other!=n and other.visible and other.p.distance_to(n.p+front*2.7)<3.0:
				occluding.append(other)
				other.visible = false
		t._check(Vector2(sin(n.h),cos(n.h)).dot(front)>0.93 and n._hl.position.y>1.3,"Tiburcia | turns and waves to player")
		var centre: Vector3 = n.global_position+Vector3.UP*1.28
		await t._view_at(centre+Vector3(front.x*5,0.37,front.y*5),centre,"tiburcia_plaza",36.0)
		g.phase = "free"
		g.player.visible = true
		for other in occluding:
			other.visible = true
	_street(t,a)
	g.talk_to(n)
	t._check(g.dlg!=null and not n.is_barking() and n.wave_left<=0.0,"Tiburcia | direct conversation")
	for i in 12:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()
	t._check(g.comunidad.met(n.id),"Tiburcia | in guide after conversation")
	var figure = g.gacha.figure(n.id)
	t._check(figure.find_child("Bolso",true,false)!=null,"Tiburcia | handbag on figure")
	figure.free()
	g.set_time(10)
	a.tick(1.0)
	g._use_door(true,hall)
	g.faint_wake("-")
	t._check(not g.indoors and not hall.visible and g.inside_of==null and g.player.p==g.world.salud.door,"Tiburcia | old fainting point")

func _repeats(t,a,patient) -> void:
	var g = t.g
	var before: float = g.time
	var at := Vector2(patient.global_position.x,patient.global_position.z)
	var other = a.hall.patients[1]
	var count: int = a.recent[other.get_instance_id()].count
	var key: int = patient.get_instance_id()
	var ok := true
	for i in [2,3]:
		g.time += 10.0
		ok = ok and a._greet(patient,at) and not a._greet(patient,at)
		a._answer()
		ok = ok and a.seat_label.text==Loc.t("tiburcia_r_sala0")[i-2] and a.recent[key].count==i
	t._check(ok and a.recent[other.get_instance_id()].count==count,"Tiburcia | personal replies, two then three, with a cooldown")
	g.time += a.MEMORY+1.0
	t._check(a._greet(patient,at) and a.recent[key].count==1,"Tiburcia | a fresh encounter after a break")
	g.time = before
	a._reset_greetings()

func _street(t,a) -> void:
	var g = t.g
	var before: float = g.time
	var who = g.named.gachitas
	var was := [who.p,who.visible,who.away,who.state,who.phone,who.wave_left]
	who.p = g.player.p
	who.visible = true
	who.away = false
	who.phone = false
	who.state = "idle"
	who.tick_bark(30.0)
	var ok := true
	for i in 3:
		g.time += 10.0
		ok = ok and a._greet(who,who.p)
		a._answer()
		ok = ok and who.is_barking() and (who.wave_left>0 if i==0 else who._label.text==Loc.t("tiburcia_r_gachitas")[i-1])
		who.tick_bark(30.0)
	t._check(ok,"Tiburcia | Gachitas waves and then replies in character")
	who.bark("...",2.0)
	a._answer()
	t._check(who._label.text=="...","Tiburcia | does not interrupt an existing murmur")
	who.tick_bark(30.0)
	who.p = was[0]
	who.visible = was[1]
	who.away = was[2]
	who.state = was[3]
	who.phone = was[4]
	who.wave_left = was[5]
	t._check(a._greet(g.player,g.player.p) and a.conversations(Loc.t("tiburcia"))==[Loc.t("tiburcia_otra")[0]],"Tiburcia | remembers waving at the player")
	t._check(a.conversations(Loc.t("tiburcia"))[0]==Loc.t("tiburcia_en_plaza")[0],"Tiburcia | back to local conversation")
	g.time = before

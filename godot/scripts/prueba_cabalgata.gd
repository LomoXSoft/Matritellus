extends RefCounted
var date := 104

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_cabalgata_"
	g.slot = 0
	var q = g.recuerdos
	q.calendar = func():return date
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.eventos.set_paused(true)
	g.fondo_casa.ocio_quiet = true
	g.diario.clear()
	if g.in_car!=null: g._exit_car()
	g.player.p = Vector2(296,116)
	g.player.sync()
	g.set_time(17.5)
	q.refresh()
	q.tick(0)
	var c = q.parade
	t._check(c!=null and not c.active,"4 January, regular traffic")
	var day: int = g.day_n
	for start in [11.0,c.START,c.START+0.01,20.0]:
		var rec: Dictionary = {"id":"navidad","fin":day*24+start+168}
		g.day_n = day+(5 if start<=c.START else 6)
		t._check(c.scheduled(810,rec),"Sixth afternoon after purchase at "+str(start))
		g.day_n += 1
		t._check(not c.scheduled(810,rec),"Does not repeat on day seven")
		g.day_n = day
	date = 105
	q.refresh()
	g.set_time(c.START-0.01)
	q.tick(0)
	t._check(not c.active,"Not before departure")
	t._check(g.hud.bigmap.parade==c and q.parade_day==0 and c.next_stop()==0,"Route on the town map before departure")
	t._check(c.next_stop(0.5)==1,"Call allows time to walk to Santa Ana")
	var lang := Loc.lang
	for code in Loc.LANGS:
		Loc.lang = code
		t._check(Loc.t("na_route_call").size()==6 and Loc.t("na_route_hint").size()==5 and Loc.t("na_route_rumor").size()==8 and c.next_view().contains(c.view_time(0)),"Parade directions in "+code)
	Loc.lang = lang
	if g.phone_call==null:
		g.llamadas.tick(true)
		q.tick(0)
	t._check(g.phone_call!=null and g.phone_call.npc=="maruja" and g.phone_call.say[1].contains(c.view_time(1)),"Maruja suggests the next stop")
	if g.phone_call!=null and g.phone_call.npc=="maruja":
		g._answer_call()
		_skip_lines(g)
		t._check(g._ask!=null and g._ask.options.size()==3,"Three short answers")
		g._ask_pick(1)
		_skip_lines(g)
		q.tick(0)
		t._check(g.phone_call==null and g.dlg==null and g.phase in ["play","free"],"Bag joke ends the call without repeating")
	var rate: float = g.day_seconds
	var keep = g.traffic.closed
	keep[g.traffic.closed_key(76,77)] = true
	g.set_time(c.START)
	q.tick(0)
	t._check(c.active and c.wagon==null and g.traffic.is_closed(352,353),"Closure at the station, no far actors")
	var route = c.route
	if route==null: return
	var seconds: float = (c.END-c.START)*g.day_seconds/24.0
	var curb_span: float = (_hour(c,route.marks[957]+c.ROYAL_OFFSET)-_hour(c,route.marks[957]-c.LEAD))*c.SECONDS
	print("Cabalgata seconds ",seconds," Santa Ana ",curb_span)
	t._check(seconds>=900 and curb_span>55 and g.day_seconds==rate,"Longer procession under the normal clock")
	var okay := true
	for link in route.links:
		if MapData.seg_between(link[0],link[1])==null:
			print("Missing road ",link)
			okay = false
	t._check(c.camel_s>2*c.Camels.SPACING+2 and g.traffic.is_closed(1604,1414) and g.traffic.is_closed(1605,1604),"Camels inside the rolling closure")
	t._check(c.royal_s>14 and g.traffic.is_closed(1606,1605),"Three Kings have room at departure")
	var main: float = route.length-route.marks[352]
	t._check(c.bakery_s>8 and g.traffic.is_closed(1411,2598),"Room for the second trailer at departure")
	t._check(okay and main>2300 and main<2370,"Route on real street segments, %.1f m"%route.length)
	g.hud.root.hide()
	g.player.hide()
	var s: float = route.marks[957]
	g.set_time(_hour(c,s))
	q.tick(0)
	t._check(c.visible and c.dancers.size()==8 and c.wagon!=null and c.wagon.wheels.size()==6,"Eight walkers and six wheels in Santa Ana")
	if c.wagon==null: return
	_check_lights(t,c)
	t._check(g.traffic.is_closed(957,958) and not g.traffic.is_closed(352,353) and is_same(keep,g.traffic.closed),"Rolling closure leaves other events alone")
	await _curb(t,g,q,s)
	g.set_time(_hour(c,s))
	q.tick(0)
	var crowd := 0
	for group in c.public_rows.values(): crowd += group.size()
	t._check(crowd>0 and c.wagon.song.playing,"Spectators and music within earshot")
	t._check(c.star.kids.size()==8 and c.star.sticks.size()==8 and c.star.leader.visible,"One golden star, four pairs with batons")
	t._check(c.lead_s-c.distance>40 and g.traffic.is_closed(960,961),"Closure covers both groups")
	var animals = c.camels
	t._check(animals.herd.size()==3 and animals.herd.all(func(a):return a.feet.size()==4),"Three costumes, six pairs of trainers")
	var bakery = c.bakery
	t._check(bakery.bakers.size()==6 and bakery.trays.size()==4 and bakery.wheels.size()==6,"Six bakers, four trays and tractor with trailer")
	t._check(absf(c.distance-c.bakery_s-c.TRAIL)<0.01,"Room between floats in Santa Ana")
	var sources := [c.star.song,c.wagon.song,bakery.song,animals.march,c.royalty.song]
	var tunes := {}
	for sound in sources: tunes[sound.stream] = true
	t._check(tunes.size()==5 and sources.all(func(a):return a.bus=="Music" and a.max_distance==36),"Five distinct music sources with local attenuation")
	t._check(c.wagon.song.get_parent()==c.wagon.trailer and bakery.song.get_parent()==bakery.trailer and c.royalty.song.get_parent()==c.royalty.trailer,"Speakers ride the trailers")
	t._check(absf(c.star.song.stream.get_length()-64*c.Star.BEAT)<0.01 and c.star.song.stream.loop and bakery.song.stream.loop,"Opening march loops on the baton beat")
	var curb: Vector2 = g.player.p
	g.player.p = route.point(s+16.0)+route.forward(s+16.0).orthogonal()*3
	q.tick(0.016)
	t._check(c.near_player and c.star.song.playing and c.wagon.song.playing and not bakery.song.playing,"Overlap of opening march and board from the pavement")
	g.player.p = route.point(s-27.5)+route.forward(s-27.5).orthogonal()*3
	q.tick(0.016)
	t._check(c.wagon.song.playing and bakery.song.playing and not c.star.song.playing,"Board fades into the carol without a hard handover")
	g.clock_hold = true
	q.tick(0.016)
	t._check(sources.all(func(a):return not a.playing),"No music under a frozen parade")
	g.clock_hold = false
	g.player.p = curb
	q.tick(0.016)
	if t.shots:
		g.hud.root.show()
		g.hud.toast_slot.hide()
		var keep_route := MapData.route_pts
		MapData.route_pts = PackedVector2Array([g.player.p,MapData.nodes[957],MapData.nodes[958]])
		g._set_map(true)
		await t._shot("cab_mapa")
		t._check(MapData.route_pts.size()==3,"Parade ink leaves the selected GPS route alone")
		MapData.route_pts = keep_route
		g._set_map(false)
		g.hud.root.hide()
	t._check(c.next_stop(0.5)==2,"At the curb in Santa Ana, next suggestion is Matías Pérez")
	var pos: Vector3 = c.wagon.trailer.position
	g.set_time(19.2)
	q.tick(0)
	t._check(not c.near_player and c.next_stop(0.5)==3,"Late visitor gets Calle de la Plaza")
	t._check(not c.visible and not c.wagon.song.playing and c.wagon.tractor.collision_layer==0,"Out of range")
	t._check(sources.all(func(a):return not a.playing) and not bakery.engine.playing and bakery.trailer.collision_layer==0 and bakery.tractor.collision_layer==0,"Bakery out of range")
	g.set_time(_hour(c,s))
	q.tick(0)
	t._check(c.wagon.trailer.position.distance_to(pos)<0.001,"Deterministic after time jump")
	var worst := 0.0
	var max_angle := 0.0
	for k in range(10,int(route.length)-16):
		c.wagon.roll(route,k,0)
		var pin: Vector3 = c.wagon.tractor.to_global(Vector3(0,0.52,-route.HITCH))
		var eye: Vector3 = c.wagon.trailer.to_global(Vector3(0,0.52,route.DRAW))
		worst = maxf(worst,pin.distance_to(eye))
		max_angle = maxf(max_angle,absf(route.forward(k).angle_to(route.draw_direction(k))))
	t._check(worst<0.001 and max_angle<deg_to_rad(75),"Drawbar all along the route, error %.6f m, max angle %.1f°"%[worst,rad_to_deg(max_angle)])
	g.set_time(_hour(c,s))
	q.tick(0)
	await t._frames(24)
	t._check(g.day_seconds==rate and c.distance>s and g.clock>c.START,"Moves under the town clock")
	for id in [361,957,974,795,457]:
		var h := _hour(c,route.marks[id]-c.LEAD)
		print("Cabalgata ",id," ",floori(h),":","%02d"%roundi(fmod(h,1)*60))
	for i in c.stops.size():
		var h: float = c.START+(c.stops[i]+c.BRAKE+2*c.Star.BEAT)/c.SECONDS
		print("Star stop ",i," at ",h," h")
		g.set_time(h)
		g.player.p = route.point(c._advance((h-c.START)*c.SECONDS)+c.LEAD)+Vector2(2,1)
		g.player.sync()
		q.tick(0.016)
		var pin: float = c.lead_s
		var hand: Vector3 = c.star.sticks[0].to_global(Vector3.UP)
		var contacts := true
		for row in 4:
			var a: Vector3 = c.star.sticks[2*row].to_global(Vector3.UP*1.01)
			var b: Vector3 = c.star.sticks[2*row+1].to_global(Vector3.UP*1.01)
			contacts = contacts and absf(a.distance_to(b)-0.164)<0.003
		t._check(contacts,"Four baton pairs meet tip to tip at stop %d"%i)
		g.set_time(h+c.Star.BEAT/c.SECONDS)
		q.tick(0.016)
		t._check(absf(c.lead_s-pin)<0.01 and hand.distance_to(c.star.sticks[0].to_global(Vector3.UP))>0.5,"Stop %d, fan opens while the clock runs"%i)
		g.set_time(h)
		q.tick(0.016)
		t._check(hand.distance_to(c.star.sticks[0].to_global(Vector3.UP))<0.01,"Repeatable baton pose at stop %d"%i)
		if t.shots:
			await _view(t,g,c,pin,Vector3(0,2.38,6.6),Vector3(0,1.96,0),"estrella"+str(i),h)
			await _view(t,g,c,pin,Vector3(0,2.44,-0.48),Vector3(0,1.13,-5.5),"arcos"+str(i),h)
			await _view(t,g,c,pin,Vector3(-2.01,2.47,5.63),Vector3(0,1.68,-3.37),"grupo"+str(i),h+0.48/c.SECONDS)
	q.chatter = 60.0
	var royals = c.royalty
	t._check(royals.kings.size()==3 and royals.pages.size()==4 and royals.wheels.size()==6,"Three thrones on one trailer, four pages")
	# Comprobar la entrada desde Zaragoza con el ancho real del remolque.
	var box := PhysicsShapeQueryParameters3D.new()
	box.shape = BoxShape3D.new()
	box.collision_mask = 1
	for body in [royals.tractor,royals.trailer]:
		var clear := true
		var towing: bool = body==royals.tractor
		box.shape.size = Vector3(1.86,1.71,3.54) if towing else Vector3(2.5,1.62,4.4)
		var offset := Vector3(0,1,0) if towing else Vector3(0,1.04,0.22)
		for k in range(floori(route.length-10)*4,ceili((c.royal_route.length-9)*4)+1):
			royals.place(c.royal_route,k*0.25,0.0)
			box.transform = body.global_transform.translated_local(offset)
			var hits: Array = g.get_world_3d().direct_space_state.intersect_shape(box,1)
			if not hits.is_empty():
				print("Obstruction ",k*0.25," at ",box.transform.origin," ",hits[0].collider.get_path())
				clear = false
				break
		t._check(clear,("Tractor" if towing else "Trailer")+" clears the corner and the square")
	var halt: float = c.stops[0]+c.BRAKE+1.94
	var regal: float = c.royal_at(halt)
	var at_king: Vector2 = route.point(regal-5.5)
	var eye: Vector2 = route.point(regal-12.0)
	g.player.p = eye
	g.player.sync()
	g.cam.global_position = Vector3(eye.x,MapData.foot(eye)+2.4,eye.y)
	g.cam.look_at(Vector3(at_king.x,MapData.foot(at_king)+2.7,at_king.y))
	g.set_time(c.START+halt/c.SECONDS)
	q.tick(0.1)
	t._check(royals.callout.visible and royals.callout.text==Loc.t("na_royal0") and royals.song.playing,"Melchor greets Perchos")
	t._check(royals.song.volume_db< -10 and royals.song.max_db< -10,"Royal music ducks for the greeting")
	t._check(royals.sweets.any(func(a):return a.model.visible and not a.landed),"Wrapped sweets in flight")
	var candy: Dictionary = royals.sweets.filter(func(a):return a.model.visible and a.landed)[0]
	g.player.p = Vector2(candy.to.x,candy.to.z)
	g.player.sync()
	t._check(not c.sweet().is_empty(),"Can take a sweet by the kerb")
	c.pick()
	q.tick(0.016)
	t._check(candy.taken and not candy.model.visible and c.stop_index==0,"Picked sweet stays gone without disturbing the stop")
	if t.shots:
		await _view(t,g,c,regal,Vector3(0,3.56,-12.49),Vector3(0,2.83,-5.51),"perchos",c.START+halt/c.SECONDS)
		var rh := _hour(c,s+c.ROYAL_OFFSET+18)
		await _view(t,g,c,s+18,Vector3(-1.28,3.69,-11.56),Vector3(0,2.52,-5.74),"reyes",rh)
		await _view(t,g,c,s+18,Vector3(1.95,1.53,10.18),Vector3(0.45,1.29,5.67),"pajes",rh)
		var eve := 21.91
		var place: float = c.royal_at((eve-c.START)*c.SECONDS)
		await _view(t,g,c,place,Vector3(0.12,3.94,-12.64),Vector3(0,2.42,-5.38),"majestades",eve)
		await _view(t,g,c,place,Vector3(4.83,7.05,-13.7),Vector3(0,1.52,-3.22),"cortejo",eve)
		var post: Vector3 = q.scene.post.global_position
		var sight: Vector2 = c.royal_route.point(c.royal_route.length-14.5)
		print("Royal arrival, post ",post," trailer ",sight)
		var target := Vector3(sight.x,MapData.foot(sight)+1.2,sight.y)
		var high: Vector3 = g.world.plaza.to_global(Vector3(-20,10.5,2.12))
		await _view(t,g,c,c.royal_route.length-9,Vector3(9.49,8.25,-17.55),Vector3(0,2.57,-5.1),"llegada",c.ROYAL_ARRIVAL)
		g.cam_fixed = [high,target]
		g.cam_pos = high
		g.cam_look = target
		g.cam.global_position = high
		g.cam.look_at(target)
		g.cam.fov = 49
		g.clock_hold = true
		await t._shot("cab_desde_arbol")
		g.clock_hold = false
		g.cam_fixed = null
	var moment: float = c.stops[0]+c.BRAKE
	var first: float = c._advance(moment)-c.CARAVAN
	var mid: float = first-c.Camels.SPACING
	var center: Vector2 = route.point(mid)
	var normal: Vector2 = route.forward(mid).orthogonal()
	g.player.p = center+normal*3.1
	g.player.sync()
	g.cam.global_position = Vector3(g.player.p.x,MapData.foot(center)+2.4,g.player.p.y)
	g.cam.look_at(Vector3(center.x,MapData.foot(center)+2.41,center.y))
	var middle: Dictionary = animals.herd[1]
	var h_bow: float = c.START+(moment+5.4*c.Star.BEAT)/c.SECONDS
	g.set_time(c.START+(moment+0.02)/c.SECONDS)
	q.tick(0.016)
	var standing: Vector3 = middle.face.global_position
	var feet: Vector3 = middle.feet[2].global_position
	g.set_time(h_bow)
	q.tick(0.016)
	t._check(animals.march.volume_db< -10,"Percussion ducks under the camel voices")
	var bent: Vector3 = middle.face.global_position
	t._check(standing.y-bent.y>0.85 and middle.feet[2].global_position.distance_to(feet)>0.5 and middle.cloth.scale.z<0.81,"Front bows, rear walks on and gathers the cloth")
	t._check(animals.march.playing and animals.request.visible and animals.request.text==Loc.t("na_camel0"),"Bells and a complaint from inside the camel")
	g.set_time(c.START+(moment+11*c.Star.BEAT)/c.SECONDS)
	q.tick(0.016)
	t._check(middle.cloth.scale.z==1.0 and middle.feet[2].global_position.distance_to(feet)<0.01,"Both walkers ready at restart")
	g.set_time(h_bow)
	q.tick(0.016)
	t._check(middle.face.global_position.distance_to(bent)<0.001,"Repeatable bow after clock jump")
	if t.shots:
		await _view(t,g,c,mid,Vector3(4.78,2.62,2.67),Vector3(0.53,1.56,0.49),"espagat",h_bow)
		await _view(t,g,c,s,Vector3(-2.62,2.19,4.95),Vector3(-0.2,1.74,0.05),"camello",_hour(c,s+c.CARAVAN))
		await _view(t,g,c,s+36,Vector3(2.55,3.26,6.05),Vector3(0,1.56,-2.38),"caravana",_hour(c,s+36+c.CARAVAN))
		var dusk: float = route.marks[457]+14
		await _view(t,g,c,dusk,Vector3(-2.47,2.33,5.56),Vector3(-0.19,1.73,-0.23),"cascabeles",_hour(c,dusk+c.CARAVAN))
	var slip: float = 5*c.Bakery.PERIOD+3.4
	var b: float = c._advance(slip)-c.TRAIL
	var h_slip: float = c.START+slip/c.SECONDS
	g.player.p = route.point(b)
	g.player.sync()
	g.cam.global_position = Vector3(g.player.p.x,MapData.foot(g.player.p)+2.0,g.player.p.y)
	var rear: Vector2 = route.point(b-5.5)
	g.cam.look_at(Vector3(rear.x,MapData.foot(rear)+2.0,rear.y))
	g.set_time(h_slip)
	q.tick(0.016)
	t._check(bakery.request.visible and absf(bakery.loose.rotation.z)>0.7 and bakery.engine.playing and bakery.generator.playing and bakery.trailer.collision_layer==2,"Loose S, murmur, engine and solid trailer")
	t._check(bakery.song.playing and bakery.song.volume_db< -10,"Carol dips when the S comes loose")
	g.cam.global_position += Vector3.UP*22
	q.tick(0.016)
	t._check(not bakery.request.visible,"No distant caption over the rolling pin")
	g.set_time(h_slip+2.4/c.SECONDS)
	q.tick(0.016)
	t._check(not bakery.request.visible and is_zero_approx(bakery.loose.rotation.z),"Tape holds the S")
	t._check(bakery.song.playing and bakery.song.volume_db> -10,"Carol recovers after the repair")
	g.set_time(c.ARRIVAL)
	q.tick(0.016)
	t._check(absf(c.lead_s-route.length+1.0)<0.01 and c.active,"Star arrives at 21:15, tractor still on the way")
	g.set_time(c.END-0.01)
	q.tick(0.016)
	t._check(c.active and absf(c.bakery_s-route.length+60)<0.01 and c.distance-c.bakery_s>28,"Bakery parks behind the board")
	t._check(c.royal_route.point(c.royal_s).distance_to(g.world.plaza.spot(3,9))<1.6,"Reyes reach the square in front of the town hall")
	var at_square: Vector2 = g.player.p
	g.player.p = g.world.plaza.spot(4.0,12.5)
	g.player.sync()
	g.cam_fixed = null
	g.near_npc = null
	q.tick(0)
	q.street.toggle()
	if q.street.watching:
		q.street.camera()
		t._check(g.cam_pos.y>g.player.global_position.y+8,"High view over the tree towards the Kings")
		if t.shots:
			g.clock_hold = true
			await t._shot("cab_mirar_plaza")
			g.clock_hold = false
		q.street.toggle()
	else: t._check(false,"Could not watch the Kings at the square")
	g.player.p = at_square
	g.player.sync()
	q.tick(0.016)
	t._check(not c.opening.visible and not c.star.song.playing and not bakery.song.playing and c.wagon.trailer.collision_layer==0 and not animals.march.playing and absf(c.royal_s-c.royal_route.length+9)<0.02,"Street clear for the Kings at 21:55")
	if t.shots:
		await _view(t,g,c,b,Vector3(-4.18,2.53,-4.55),Vector3(-0.88,2.57,-5.08),"celo",h_slip)
		await _view(t,g,c,s,Vector3(-2.81,2.72,-11.35),Vector3(0,1.98,-5.75),"horno",_hour(c,s+c.TRAIL))
		await _view(t,g,c,s,Vector3(1.13,1.8,17.4),Vector3(0,1.2,10.6),"reposteros",_hour(c,s+c.TRAIL))
		var plaza: float = route.marks[457]+33
		await _view(t,g,c,plaza,Vector3(-3.01,2.92,-11.49),Vector3(0,2.04,-5.82),"hornada",_hour(c,plaza+c.TRAIL))
		await _view(t,g,c,s,Vector3(1.86,3.54,20.2),Vector3(0,1.26,9.3),"santa_ana")
		await _view(t,g,c,s+4,Vector3(-1.37,1.66,18.75),Vector3(0,1.2,12.95),"comparsa")
		await _view(t,g,c,s+14,Vector3(2.84,3.13,-10.65),Vector3(0,1.38,-4.95),"tablero")
		await _view(t,g,c,route.marks[361]+3.7,Vector3(4.7,7.7,7.5),Vector3(0,0.8,-1.7),"giro")
		await _view(t,g,c,route.marks[973]-14,Vector3(-3.1,2.35,21),Vector3(0,1.6,4),"calle")
		await _view(t,g,c,route.marks[795]+3,Vector3(4,8.75,6),Vector3(0,1.1,-1.6),"monjas")
		await _view(t,g,c,route.marks[457]+2,Vector3(3.9,11.3,5),Vector3(0,0.7,-2),"esquina")
		await _view(t,g,c,route.marks[457]+47,Vector3(-2.55,3.48,-12),Vector3(0,1.51,-4),"plaza")
	g.cam_fixed = null
	g.set_time(c.END)
	q.tick(0)
	t._check(not royals.song.playing and royals.tractor.collision_layer==0 and c.sweet().is_empty(),"Kings, sweets and music cleared")
	t._check(not animals.march.playing and not animals.request.visible,"Caravan silent at closing time")
	t._check(not bakery.engine.playing and not bakery.generator.playing and not bakery.request.visible,"Last float quiet after arrival")
	t._check(not c.active and not c.visible and g.traffic.parade.is_empty() and not c.wagon.song.playing,"Cleanup after procession")
	t._check(c.next_stop()==5 and c.next_view().contains("22:15"),"After the floats the map points to the balcony")
	await _saludo(t,g,q)
	g.set_time(17.5)
	q.tick(0)
	date = 106
	q.refresh()
	q.tick(0)
	t._check(not c.active and g.traffic.parade.is_empty() and g.hud.bigmap.parade==null,"6 January clear")
	await _noel(t,g,q)
	date = 105
	q.refresh()
	q.tick(0)
	q.reset()
	t._check(g.traffic.parade.is_empty() and is_same(keep,g.traffic.closed),"Reset during parade")
	t._check(g.traffic.is_closed(77,76),"Unrelated closure survives reset")
	keep.erase(g.traffic.closed_key(76,77))
	g.stats.cabalgata_test_done = true

func _noel(t,g,q) -> void:
	date = 1223
	q.refresh()
	t._check(q.parade.noel and q.parade_day==1 and not q.parade.active,"Noel announced the day before")
	date = 1224
	g.set_time(13.5)
	q.refresh()
	var c = q.parade
	c.prepare_route()
	t._check(c.noel and g.hud.bigmap.parade==c and q.parade_day==0 and not c.active,"Noel map before departure")
	var lang := Loc.lang
	for code in Loc.LANGS:
		Loc.lang = code
		t._check(Loc.t("na_noel_balcon").size()==8 and Loc.t("na_noel_deer").size()==4 and Loc.t("na_noel_rumor").size()==3 and Loc.t("na_noel_wave").size()==3,"Noel "+code)
	Loc.lang = lang
	g.llamadas.tick(true)
	q.tick(0)
	t._check(g.phone_call!=null and g.phone_call.npc=="maruja" and g.phone_call.say[0]==Loc.t("na_noel_call"),"Maruja announces Noel")
	if g.phone_call!=null and g.phone_call.npc=="maruja":
		g._answer_call()
		_skip_lines(g)
		if g._ask!=null: g._ask_pick(0)
	var s: float = c.route.marks[957]
	g.player.p = c.route.point(s)+Vector2(1,2)
	g.player.sync()
	g.set_time(_hour(c,s))
	q.tick(0.016)
	t._check(c.active and c.wagon!=null and c.royalty.noel and not g.traffic.parade.is_empty(),"Noel procession in Santa Ana")
	_check_lights(t,c)
	var tunes := {}
	for sound in [c.star.song,c.wagon.song,c.bakery.song,c.camels.march,c.royalty.song]:
		tunes[sound.stream] = true
	t._check(tunes.size()==5 and c.wagon.song.playing and absf(c.star.song.stream.get_length()-64*c.Star.BEAT)<0.01,"Noel music on the baton beat and five separate speakers")
	t._check(c.camels.herd.size()==3 and c.bakery.marchers.size()==6 and c.dancers.size()==8,"Three reindeer, six snowballs and eight parcels")
	t._check(g.stats.get("aviso_noel","")==q.invite_id and g.stats.has("aviso_reyes"),"Independent invitation flags")
	if t.shots:
		g.hud.root.show()
		g._set_map(true)
		await t._shot("cab_noel_mapa")
		g._set_map(false)
		g.hud.root.hide()
		await _view(t,g,c,s,Vector3(2,2.52,8),Vector3(0,1.85,-1),"noel_copo",_hour(c,s-c.LEAD))
		await _view(t,g,c,s,Vector3(-2.97,3.54,-11.63),Vector3(0,1.86,-4.58),"noel_regalos")
		await _view(t,g,c,s,Vector3(-1.72,2.1,18.75),Vector3(0,1.12,12.95),"noel_duendes")
		await _view(t,g,c,s,Vector3(-2.62,2.77,-11),Vector3(0,2.15,-4.5),"noel_nieve",_hour(c,s+c.TRAIL))
		await _view(t,g,c,s,Vector3(2.42,2.05,6.6),Vector3(0,1.68,0.5),"noel_renos",_hour(c,s+c.CARAVAN))
		await _view(t,g,c,s,Vector3(2.33,3.54,-12),Vector3(0,2.37,-5),"noel_trineo",_hour(c,s+c.ROYAL_OFFSET))
		s = c.royal_at((21.91-c.START)*c.SECONDS)
		await _view(t,g,c,s,Vector3(3.21,3.94,-12.64),Vector3(0,2.42,-5.38),"noel_plaza",21.91)
		await _view(t,g,c,c.royal_route.length-9,Vector3(9.49,8.25,-17.55),Vector3(0,2.57,-5.1),"noel_llegada",c.ROYAL_ARRIVAL)
		g.cam_fixed = null
	g.player.p = g.world.plaza.spot(0,8.5)
	g.player.sync()
	g.near_npc = null
	g.set_time(22.25+2.0/120)
	q.tick(0.016)
	var b = q.balcony
	t._check(not c.active and b.visible and b.stage.visible and b.cue==0 and b.murmur.text==Loc.t("na_noel_balcon")[0],"Noel greeting after arrival")
	b.toggle()
	if t.shots:
		g.clock_hold = true
		g.set_time(22.25+5.28/120)
		q.tick(0.016)
		b.camera()
		await t._shot("cab_noel_balcon")
		g.hud.root.show()
		g.clock_hold = false
	date = 1225
	q.refresh()
	q.tick(0)
	t._check(not q.parade.noel and not q.parade.active and not b.visible and g.hud.bigmap.parade==null and g.traffic.parade.is_empty(),"Noel cleared on Christmas Day")
	g.player.show()
	g.set_time(17.5)

func _curb(t,g,q,s: float) -> void:
	var c = q.parade
	var w = q.street
	var original: Vector2 = g.player.p
	var rate: float = g.day_seconds
	var home: Vector2 = q.chema.p if w.reporter.is_empty() else w.reporter[0]
	g.player.p = c.route.point(s)-c.route.forward(s).orthogonal()*3.05
	g.player.sync()
	g.set_time(c.stop_hour(0)+0.01)
	q.tick(0.01)
	g.near_npc = null
	t._check(w.can_watch() and c.stop_index==0,"Watch from the Santa Ana pavement during a stop")
	t._check(not w.reporter.is_empty() and q.chema.p.distance_to(c.route.point(s))<14,"Chema by the driving school")
	t._check(q.chema.visible and q.camera_mount.is_visible_in_tree() and q.camera_mount.get_child_count()==5,"Camera, viewfinder and lens move as one")
	var keep_clock: float = g.clock
	var pic := floorf((keep_clock-c.START)*c.SECONDS/8.4)*8.4+1.5
	g.set_time(c.START+pic/c.SECONDS)
	q.tick(0)
	t._check(q.camera_mount.position.y>0.7 and q.chema._hl.position.y>1.2,"Chema raises the camera without stopping the parade")
	g.set_time(keep_clock)
	q.tick(0)
	g.interact()
	t._check(w.watching and g.day_seconds==rate and w.group==0,"Street camera starts on the passing group")
	if w.watching:
		var times := [c.stop_hour(0)+0.01,_hour(c,s+3),_hour(c,s+c.TRAIL+3),_hour(c,s+c.CARAVAN+5),_hour(c,s+c.ROYAL_OFFSET+5)]
		for i in 5:
			g.set_time(times[i])
			q.tick(0)
			w.since_crowd = 0
			w.group = -1
			w._cut()
			t._check(w.watching and w.group==i,"Camera follows group "+str(i))
			if t.shots and w.watching:
				g.clock_hold = true
				w.camera()
				await t._shot("cab_mirar"+str(i))
				w._cut()
				w.camera()
				await t._shot("cab_detalle"+str(i))
				g.clock_hold = false
			if i==1:
				w.since_crowd = 14
				w._cut()
				w.camera()
				t._check(w.speaker!=null and w.murmur.visible,"Pavement cutaway with a readable murmur")
				if t.shots:
					g.clock_hold = true
					await t._shot("cab_acera")
					g.clock_hold = false
		g.interact()
		t._check(not w.watching and not w.murmur.visible,"Manual exit from street camera")
		g.near_npc = null
		w.toggle()
		g.player.p += Vector2.RIGHT
		q.tick(0.016)
		t._check(not w.watching,"Moving frees the street camera")
	g.set_time(20.0)
	q.tick(0)
	t._check(w.reporter.is_empty() and q.camera_mount.position==Vector3.ZERO and q.chema.p.distance_to(home)<0.02,"Chema resumes his place afterwards")
	g.player.p = original
	g.player.sync()

func _skip_lines(g) -> void:
	for i in 12:
		if g.dlg==null: break
		g.dlg.cool = 0.0
		g.dialog_advance()

func _view(t,g,c,s: float,from: Vector3,to: Vector3,id: String,hour := -1.0) -> void:
	var track = c.royal_route if s>c.route.length else c.route
	var p: Vector2 = track.point(s)
	var f: Vector2 = track.forward(s)
	var at := Transform3D(Basis(Vector3.UP,atan2(f.x,f.y)),Vector3(p.x,MapData.foot(p),p.y))
	var eye := at*from
	var focus := at*to
	g.player.p = Vector2(eye.x,eye.z)
	g.player.sync()
	g.player.hide()
	g.cam_fixed = [eye,focus]
	g.cam_pos = eye
	g.cam_look = focus
	g.cam.global_position = eye
	g.cam.look_at(focus)
	g.cam.fov = 49
	g.set_time(_hour(c,s) if hour<0 else hour)
	c.tick(0,date,{},g.recuerdos.scene.night)
	g.clock_hold = true
	await t._shot("cab_"+id)
	g.clock_hold = false

func _hour(c,s: float) -> float:
	var t: float = (c.route.progress_at(s)-c.begin)/c.pace
	for stop in c.stops:
		if t<stop: break
		t += c.DELAY
	return c.START+t/c.SECONDS

func _saludo(t,g,q) -> void:
	var b = q.balcony
	var plaza = g.world.plaza
	var home: Vector2 = q.chema.p
	var rate: float = g.day_seconds
	g.player.p = plaza.spot(0,8.5)
	g.player.sync()
	g.player.hide()
	g.near_npc = null
	g.set_time(22.17)
	q.tick(0)
	t._check(b.visible and not b.stage.visible and not b.can_watch() and b.public.size()>=18,"Square fills before the greeting")
	g.set_time(22.25+2.0/120)
	q.tick(0.016)
	_check_lights(t,b.stage)
	t._check(b.kings.size()==3 and b.stage.visible and b.cue==0 and b.can_watch(),"Three Kings on the balcony at 22:15")
	t._check(q.chema.p.distance_to(plaza.spot(-3.75,3.54))<0.05 and g.traffic.parade.is_empty(),"Photographer in square without traffic closure")
	g.interact()
	t._check(b.watching and g.day_seconds==rate and g.phase in ["play","free"],"Watch without changing the town clock")
	if t.shots:
		g.clock_hold = true
		var moments := {"plenario":1.4,"balcon":5.28,"chiquillo":8.44,"gaspar":11.44,"baltasar":17.4,"ovacion":27.74}
		for shot in moments:
			var at: float = moments[shot]
			g.set_time(22.25+at/120)
			q.tick(0.016)
			b.camera()
			await t._shot("cab_"+shot)
		g.clock_hold = false
	g.set_time(22.25+8.2/120)
	q.tick(0.016)
	t._check(b.cue==2 and b.public[0]._hl.position.y>1.0 and b.murmur.text==Loc.t("na_balcon")[2],"Child calls from the crowd")
	g.player.p = plaza.spot(0,9.3)
	q.tick(0.016)
	t._check(not b.watching and b.visible,"Walking releases camera while greeting continues")
	g.near_npc = null
	b.toggle()
	var phase: String = g.phase
	g.phase = "talking"
	q.tick(0.016)
	t._check(not b.watching and b.visible and not b.murmur.visible and not q.chema.p.is_equal_approx(home),"Conversation leaves the square and Chema in place")
	g.phase = phase
	g.set_time(22.48)
	q.tick(0.016)
	t._check(b.applause.playing and absf(b.public[0]._hl.position.x)<0.31,"Applause and visible hands")
	b.toggle()
	g.set_time(22.5)
	q.tick(0.016)
	t._check(not b.visible and not b.watching and not b.applause.playing and q.chema.p.is_equal_approx(home) and plaza.balcony_poles[1].visible,"Square, flags and Chema restored")
	date = 106
	q.refresh()
	g.set_time(22.33)
	q.tick(0)
	t._check(not b.visible,"No balcony on 6 January")
	q.today = 810
	g.stats[q.KEY] = {"id":"navidad","fin":(g.day_n-5)*24+11.0+168}
	b.tick(0)
	t._check(b.visible and b.stage.visible and b.cue==2,"Joining late on the sixth evening of the memory")
	g.stats.erase(q.KEY)
	date = 105
	q.refresh()
	q.tick(0)
	g.player.p = plaza.spot(0,80)
	q.tick(0)
	t._check(not b.visible and q.chema.p.is_equal_approx(home),"Leaving square releases greeting")

func _check_lights(t,root) -> void:
	t._check(root.find_children("*","Light3D",true,false).is_empty(),"No projected lights in the parade or balcony")
	var count := 0
	var cast := false
	for m in root.find_children("*","MeshInstance3D",true,false):
		var mat = m.material_override
		if mat is StandardMaterial3D and mat.emission_enabled:
			count += 1
			if m.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: cast = true
	t._check(count>0 and not cast,"Glowing decorations without shadow casters (%d)"%count)

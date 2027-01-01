extends RefCounted
## El calendario real y el reloj de la partida son independientes.
const Christmas = preload("res://scripts/luces_navidad.gd")
const ALBUM := {"navidad":{"start":1221,"end":107,"cost":20,"days":7,"scene":Christmas}}
const KEY := "recuerdo_activo"
const Cronista = preload("res://scripts/cronista.gd")
const LOOK := Cronista.LOOK
const CAMERA := '<path d="M37 78H77L92 52H164L179 78H219Q234 78 234 94V186Q234 202 218 202H38Q22 202 22 186V94Q22 78 37 78Z" fill="#192d4a" stroke="#fff9e9" stroke-width="12" stroke-linejoin="round"/><rect x="28" y="106" width="200" height="70" fill="#425e83"/><rect x="184" y="86" width="32" height="12" rx="4" fill="#ffcf42"/><circle cx="128" cy="135" r="52" fill="#192d4a" stroke="#fff9e9" stroke-width="9"/><circle cx="128" cy="135" r="33" fill="#568bc2"/><circle cx="128" cy="135" r="22" fill="#192d4a"/><circle cx="114" cy="121" r="10" fill="#fff9e9"/>'
var zone := preload("res://scripts/zona_actividad.gd").new()
var routine
var G
var chema
var camera_mount: Node3D
var panel
var seasonal_root := Node3D.new()
var scene
var market
var concert
var tape
var round_kids
var parade
var balcony
var street
var breakfast
var current := ""
var today := 0
var year := 0
var calendar := Callable()
var check_time := 0.0
var chatter := 0.0
var joke := 0
var notice := ""
var parade_day := -1
var invite_id := ""

func _init(game) -> void:
	G = game
	# MapData watches the world's immediate children to detect structural changes.
	# Temporary lights and stalls must not invalidate the town's baked floor.
	seasonal_root.name = "Recuerdos"
	G.world.add_child(seasonal_root)
	panel = preload("res://scripts/panel_recuerdos.gd").new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	breakfast = preload("res://scripts/roscon_reyes.gd").new()
	G.hud.root.add_child(breakfast)
	breakfast.setup(self)
	concert = preload("res://scripts/concierto_navidad.gd").new()
	G.hud.root.add_child(concert)
	concert.setup(G)
	tape = preload("res://scripts/recuerdo_edmundo.gd").new()
	G.hud.root.add_child(tape)
	tape.setup(G)
	var library = G.world.cultura
	var u: Vector2 = (library.LIB[1]-library.LIB[0]).normalized()
	chema = G._make_npc("chema",LOOK.duplicate(),"old_m",library.door_lib-u*1.65+Vector2(u.y,-u.x)*1.99)
	chema.still = true
	chema.h = atan2(u.y,-u.x)
	chema.sync()
	routine = Cronista.new(G,chema)
	camera_mount = routine.mount
	zone.setup(G,routine.library,false,CAMERA)

func reset() -> void:
	panel.close()
	breakfast.close()
	_remove()
	routine.reset()
	zone.hide()
	check_time = 0
	chatter = 0
	notice = ""

func performance():
	return tape if tape.visible else concert

func _remove() -> void:
	parade_day = -1
	G.hud.bigmap.parade = null
	if street!=null: street.quiet()
	street = null
	if balcony!=null: balcony.quiet()
	balcony = null
	if parade!=null: parade.finish()
	parade = null
	concert.close()
	tape.close()
	if round_kids!=null: round_kids.quiet()
	round_kids = null
	if is_instance_valid(scene):
		scene.hide()
		scene.queue_free()
	market = null
	scene = null
	current = ""

func _read_date() -> void:
	var date := Time.get_date_dict_from_system(false)
	year = date.year
	today = date.month*100+date.day
	if calendar.is_valid():
		var fixture: int = calendar.call()
		if fixture>1231: year = fixture/10000
		today = fixture%10000

func seasonal(id: String) -> bool:
	var a: Dictionary = ALBUM[id]
	if a.start>a.end: return today>=a.start or today<=a.end
	return today>=a.start and today<=a.end

func remaining() -> float:
	var rec: Dictionary = G.stats.get(KEY,{})
	return maxf(0,float(rec.get("fin",0))-G.llamadas.now())

func refresh() -> void:
	_read_date()
	check_time = 15
	var id := ""
	for k in ALBUM:
		if seasonal(k):
			id = k
			break
	var rec: Dictionary = G.stats.get(KEY,{})
	if not rec.is_empty():
		if not ALBUM.has(rec.get("id","")) or remaining()<=0:
			G.stats.erase(KEY)
			notice = Loc.t("na_ended")
		elif id!="":
			# Las fiestas del calendario tienen prioridad. Devolver una sola vez.
			G.stats.erase(KEY)
			var paid := int(rec.get("precio",ALBUM[rec.id].cost))
			G.pc += paid
			G._refresh_counts()
			notice = Loc.t("na_refund")%paid
			G._save(G.save_si)
		else:
			id = rec.id
	if MapData.town!="" or G.world.plaza==null: id = ""
	if id!=current:
		_remove()
		if id!="":
			current = id
			scene = ALBUM[id].scene.new()
			seasonal_root.add_child(scene)
			scene.build(G.world.plaza)
			# Si dan las doce justo dentro del cercado, dejar libre la salida.
			if id=="navidad":
				scene.real.businesses.build(G,scene.real)
				scene.magdalena.clear_entry(G.player)
				var p: Vector2 = G.world.plaza.spot(Christmas.TREE.x,Christmas.TREE.z)
				var box: Vector3 = scene.post.global_position
				if G.player.p.distance_to(p)<3.7 or G.player.p.distance_to(Vector2(box.x,box.z))<1.0:
					G.player.p = G.world.plaza.spot(Christmas.TREE.x+1.6,Christmas.TREE.z+3.9)
					G.player.sync()
				market = preload("res://scripts/mercado_navidad.gd").new()
				scene.add_child(market)
				market.setup(G,scene)
				round_kids = preload("res://scripts/ronda_navidad.gd").new()
				scene.add_child(round_kids)
				round_kids.setup(G)
	if scene!=null:
		_light_up(0.0)
		_parade_calendar()
	elif id=="" and MapData.town=="":
		G.stats.erase("carta_reyes")

const Parade = preload("res://scripts/cabalgata.gd")

# Sólo existe una comitiva. Cambiar de fecha también retira sus cámaras,
# altavoces y cortes de tráfico si se salta de día con la fiesta activa.
func _edition(noel: bool) -> void:
	if parade!=null:
		if parade.noel==noel: return
		street.quiet()
		balcony.quiet()
		parade.finish()
		for group in [street,balcony,parade]: group.queue_free()
	parade = Parade.new()
	parade.noel = noel
	scene.add_child(parade)
	parade.setup(G)
	street = preload("res://scripts/mirar_cabalgata.gd").new()
	scene.add_child(street)
	street.setup(self)
	balcony = preload("res://scripts/balcon_reyes.gd").new()
	scene.add_child(balcony)
	balcony.setup(self)

func _parade_calendar() -> void:
	var rec: Dictionary = G.stats.get(KEY,{})
	var kings := Parade.kings_in(G,today,rec)
	_edition(today>=1221 and today<=1224 if rec.is_empty() else kings>=3)
	parade_day = parade.days_until(today,rec)
	# El mismo sello desde diciembre hasta Reyes, aunque cambie el año.
	invite_id = str(year+int(today>=1221)) if rec.is_empty() else "album_"+str(roundi(float(rec.fin)*3600))
	if G.stats.get("carta_reyes",{}).get("id","")!=invite_id:
		G.stats.erase("carta_reyes")
	_update_map()

func _update_map() -> void:
	var show: bool = parade_day==0 and G.clock<balcony.END
	G.hud.bigmap.parade = parade if show else null

func _invite() -> void:
	var stamp := "aviso_noel" if parade.noel else "aviso_reyes"
	if G.clock<parade.START-1.5 or G.clock>=parade.ROYAL_ARRIVAL-0.5 or G.stats.get(stamp,"")==invite_id: return
	if G.coop or G.chavisca or G.paused or G.map_open or G.clock_frozen() or G.in_cutscene() or not G.sintrom._free(): return
	if G.llamadas.pending() or not G.llamadas._can: return
	# Si ya estás en la acera, la llamada tampoco hace falta cuando se alejen.
	if parade.near_player:
		G.stats[stamp] = invite_id
		return
	var i: int = parade.next_stop(0.5)
	var lines: Array = Loc.t("na_route_call")
	var hint: String = Loc.t("na_route_hint")[i]
	if parade.noel:
		lines = lines.duplicate()
		lines[0] = Loc.t("na_noel_call")
		if i==4: hint = Loc.t("na_noel_hint")
	hint = hint%parade.view_time(i)
	G.llamadas.ring({"npc":"maruja","say":[lines[0],hint],"plain":true,"once":true,
		"free_hands":true,"question":_bag.bind(G.phase)})
	G.stats[stamp] = invite_id

func _bag(before: String) -> void:
	var lines: Array = Loc.t("na_route_call")
	G.ask(null,G.named.maruja.shown_name(),lines[1],[
		[lines[2],_finish_call.bind(before,false)],[lines[3],_finish_call.bind(before,true)],
		[lines[4],_finish_call.bind(before,false)]])

func _finish_call(before: String,bag: bool) -> void:
	G.phase = before
	if bag:
		G.say(G.named.maruja.shown_name(),Loc.t("na_route_call")[5],G.named.maruja.voice,G._hang_up)
	else:
		G._hang_up()

func _light_up(dt: float) -> void:
	# En diciembre se encienden al caer la tarde, antes del alumbrado ordinario.
	var early := smoothstep(17.75,18.5,G.clock) if G.clock>=12 else 0.0
	scene.illuminate(maxf(early,G.lights.night))
	if market!=null: market.tick(dt)

func allowed(id: String) -> bool:
	return current=="" and not G.coop and MapData.town=="" and G.pc>=ALBUM[id].cost and not G.stats.has(KEY)

func buy(id: String) -> bool:
	refresh()
	if not allowed(id): return false
	var a: Dictionary = ALBUM[id]
	G.pc -= a.cost
	G.stats[KEY] = {"id":id,"precio":a.cost,"fin":G.llamadas.now()+a.days*24.0}
	if not G._save(G.save_si):
		G.pc += a.cost
		G.stats.erase(KEY)
		return false
	G._refresh_counts()
	refresh()
	return true

func at_post() -> bool:
	if current!="navidad" or not G.phase in ["play","free"] or G.indoors or G.in_car!=null or not G.sitting.is_empty(): return false
	var p: Vector3 = scene.post.global_position
	var dist: float = G.player.p.distance_squared_to(Vector2(p.x,p.z))
	if dist>1.85*1.85 or scene.envelope.visible: return false
	# Desde la boca del buzón se puede escribir aunque alguien pase por detrás.
	if dist>1.3*1.3 and is_instance_valid(G.near_npc) and G.player.p.distance_squared_to(G.near_npc.p)<dist: return false
	return true

func letter() -> void:
	var options := []
	var wishes: Array = Loc.t("na_wishes")
	for i in wishes.size():
		options.append([wishes[i],_post.bind(G.phase,i if i<wishes.size()-1 else -1)])
	G.ask(null,Loc.t("na_post"),Loc.t("na_kings"),options)

func _post(before: String,wish: int) -> void:
	G.phase = before
	G._input_lock = 0.3
	# La elección ya estaba abierta. Un vecino que pasa no se lleva la interacción.
	if wish<0 or current!="navidad": return
	if not G.coop and not breakfast.delivered():
		G.stats["carta_reyes"] = {"id":invite_id,"wish":wish}
		G._save(G.save_si)
	scene.send_letter()
	G.hud.toast(Loc.t("na_sent")[wish],4.0)

func _covering() -> bool:
	return (street!=null and not street.reporter.is_empty()) or (balcony!=null and not balcony.reporter.is_empty())

func _away_from_library() -> bool:
	return not G.coop and MapData.town=="" and not _covering() and chema.p.distance_squared_to(routine.library)>16.0

func can_call() -> bool:
	return _away_from_library() and not G.indoors and not G.cine_lock and G.in_car==null \
		and G.phone_call==null and not chema.away and chema.state not in ["down","fly"] and G.trabajos._free()

func use_stop() -> void:
	if not zone.contains(G.player.p) or not can_call(): return
	zone.hide()
	G.phone_call = {"npc":"chema","say":[Loc.t("chema_contesta")],"plain":true,"after":_come_over}
	G._answer_call()

func _come_over() -> void:
	if not can_call(): return
	G.escenas.hold()
	G.escenas.fade(1.0,0.22,func():
		G.escenas.end()
		G.escenas.fade(0.0,0.25)
		if not can_call() or G.phase not in ["play","free"]: return
		G.paseos.interrupt(chema)
		chema.tick_bark(INF)
		routine.reset()
		chema.far_skip = false
		chema.show()
		# The centre of the circle is his usual place by the library steps.
		if G.player.p.distance_to(chema.p)<1.1:
			G.player.p = chema.p + Vector2(cos(chema.h),-sin(chema.h))*1.5
			G.player.sync()
		G.talk_to(chema))

func meet(chat_only: bool) -> void:
	routine.lower()
	var known: bool = G.stats.has("conoce_chema")
	if known and G.folk.amistad.chat(chema,Callable() if chat_only else panel.open): return
	var lines = Loc.t("na_intro")
	if known:
		var plan: String = routine.at
		if plan=="library" or chema.walker or parade_day==0:
			lines = [Loc.t("na_again").pick_random()]
		else:
			lines = [Loc.t("chema_"+plan).pick_random()]
	G.stats["conoce_chema"] = true
	G.say(chema.shown_name(),lines,chema.voice,null if chat_only else panel.open,chema)

func tick(dt: float) -> void:
	zone.update_marker(G,G.phone_call==null and _away_from_library(),can_call())
	if not G.phase in ["play","free"]:
		if street!=null: street.quiet()
		if balcony!=null:
			if G.phase=="talking": balcony.tick(dt)
			else: balcony.quiet()
		if parade!=null and G.phase=="talking": parade.tick(dt,today,G.stats.get(KEY,{}),scene.night)
		elif parade!=null and parade.active: parade.finish()
		return
	check_time -= dt
	if check_time<=0 or (G.stats.has(KEY) and remaining()<=0):
		refresh()
	# A parade temporarily owns his position, hands and camera.
	if not _covering():
		routine.tick(dt)
	if notice!="" and G.dlg==null:
		G.hud.toast(notice,4)
		notice = ""
	if scene==null: return
	_light_up(dt)
	if parade!=null:
		if G.stats.has(KEY) and parade_day!=parade.days_until(today,G.stats[KEY]): _parade_calendar()
		_update_map()
		parade.tick(dt,today,G.stats.get(KEY,{}),scene.night)
		street.tick(0.0 if G.clock_frozen() else dt)
		if parade_day==0: _invite()
	if balcony!=null: balcony.tick(dt)
	if round_kids!=null: round_kids.tick(dt)
	if G.indoors: breakfast.notify_home()
	chatter -= dt
	if chatter>0 or G.dlg!=null or current!="navidad": return
	chatter = 2.0
	if (balcony!=null and balcony.visible) or (street!=null and street.watching): return
	var local_parade: bool = parade_day==1 or (parade_day==0 and G.clock<balcony.START)
	if not local_parade and not near_lights(G.player.p): return
	# Durante el paso, que se oiga a los dos de dentro del camello.
	if parade!=null and parade.active and (parade.royal_gap<34 or (parade.opening.visible and parade.camel_gap<32)): return
	for n in G.npcs:
		if n.visible and n.id=="" and not n.away and not n.state in ["fly","down"] and not n.is_minor() and n.p.distance_squared_to(G.player.p)<81 and not n.has_meta("protest"):
			if local_parade:
				var lines: Array = Loc.t("na_route_rumor")
				var idx: int = joke%2 if parade_day==1 else 2+parade.next_stop(0.35)
				if parade.noel and idx in [0,2,6]:
					n.bark(Loc.t("na_noel_rumor")[[0,2,6].find(idx)],4.4)
				else: n.bark(lines[idx],4.4)
				chatter = 48
				joke += 1
			else:
				n.bark(next_joke(),4.4)
			return

func near_lights(p: Vector2) -> bool:
	if current!="navidad": return false
	for span in scene.spans:
		if p.distance_squared_to(span)<225: return true
	return false

func next_joke() -> String:
	var list: Array = Loc.t("na_jokes")
	var line: String = list[joke%list.size()]
	joke += 1
	chatter = 48
	return line

extends RefCounted
## Two local regulars and the actual young walkers, never a second copy.
## All the outdoor meetings and dinner have disjoint hours. The arcade
## uses its own two players at the existing right-hand cabinets.
const Youth = preload("res://scripts/jovenes.gd")
const Seats = preload("res://scripts/asientos.gd")
const Hangout = preload("res://scripts/quedada.gd")
var G
var lads := []
var street := []
var current
var arcade
var next_check := 0.0
var table: Node3D
var bench := {}
var previous := {}
var last_key := ""
var declined := []

func setup(game) -> void:
	G = game
	for n in G.npcs:
		if n.has_meta("street_index") and n.age_group=="young":
			street.append(n)
	var j := Youth.model(4)
	j.merge({"age_years":19,"racing":"rula","shirt":0xc72d30,"hair":0x31201e,
		"bottom":1,"shoes":0xf8eee0,"case":0xffb521,"scale":0.96},true)
	var m := Youth.model(6)
	m.merge({"age_years":20,"racing":"chispas","shirt":0x155167,"eyes":2,
		"hat_color":0x1c2d40,"shoes":0xf9f6e8,"item":"roster","scale":0.91},true)
	var plaza = G.world.plaza
	for row in [["jonathan",j,plaza.spot(-8,12)],["moha",m,plaza.spot(12,9)]]:
		var n = G._make_npc(row[0],row[1],"adult_m",row[2])
		G.paseos.stroll(n,n.p,125)
		lads.append(n)
	var park = G.world.paseo
	var mark: Vector2 = park.spot(57,park.vc(57)-park.WALK_HALF-park.BAND*0.55)
	for seat in Seats.list:
		if mark.distance_to(seat.c)<0.25:
			bench = seat
			break

func schedule() -> String:
	var h: float = G.clock
	if G.weekday<5 and G.ninos.street_time():
		if h>=8.0 and h<9.0-5.0/60.0:
			return "ies"
		if h>=14 and h<15.0:
			return "salida"
	if (h>=17 and h<19.5) or (G.weekday>=5 and h>=12 and h<13.5):
		return "paseo"
	if G.weekday>=4 and h>=20 and h<21.5 and G.world.kebabdeluxe and G.world.kebabdeluxe.open_at(G.weekday,h):
		return "cena"
	if h>=21.5:
		return "plaza"
	return ""

func _talking(n) -> bool:
	return G.talk_npc==n or (G.dlg!=null and G.dlg.get("from")==n) or (G._ask!=null and G._ask.get("from")==n)

func _reserved(n) -> bool:
	if n.away or n==G.target_npc or n==G._talk_with or _talking(n) or n.phone or n.aparte!=null:
		return true
	if G.motin and G.motin.has(n):
		return true
	if n.id=="":
		return n.has_meta("protest")
	if G.paseos.corrillo_with(n) or G.paseos._wanted(n) or G.paseos.horarios.walking(n):
		return true
	return G.eventos!=null and (G.eventos.guest_at(n.id) or G.eventos.calls(n.id) or G.eventos.keeper_at(n.id))

func _lineup(kind: String) -> Array:
	var school := kind in ["ies","salida"]
	var pool := []
	for n in street:
		if n.is_minor()!=school and kind!="paseo":
			continue
		if kind=="cena" and n.look_data.youth_style==5:
			continue # A rucksack does not fit between the diner and the seat back.
		if n.is_minor() and not G.ninos.street_time():
			continue
		pool.append(n)
	# Stable on revisiting the same place. Change the company day by day.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(G.day_n)*397+kind.hash()
	for i in range(pool.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var other = pool[j]
		pool[j] = pool[i]
		pool[i] = other
	if kind=="plaza" or (kind=="paseo" and G.clock>=17):
		pool.push_front(lads[0])
		pool.push_front(lads[1])
	# Prefer different silhouettes at the same table or in the same photo.
	var styles := {}
	var first := []
	var repeats := []
	for n in pool:
		var style: int = n.look_data.youth_style
		if styles.has(style):
			repeats.append(n)
		else:
			first.append(n)
			styles[style] = true
	return first+repeats

func _layout(kind: String) -> Dictionary:
	var plaza = G.world.plaza
	var e = G.world.ies
	var k = G.world.kebabdeluxe
	var mid: Vector2
	var f: Vector2
	var positions: Array
	match kind:
		"ies","salida":
			mid = e._m(2.0,4.0)
			f = (e._m(2,5)-mid).normalized()
		"paseo":
			if bench.is_empty():
				return {}
			f = bench.f
			mid = bench.c+f*1.35
		"plaza":
			mid = plaza.spot(5.45,7.85)
			f = (plaza.spot(5.45,9)-mid).normalized()
		"cena":
			mid = k.spot(4.42,-1.30)
			f = (k.spot(4.42,-0.30)-mid).normalized()
			return {"mid":mid,"f":f,"points":[mid-f*0.58,mid+f*0.58]}
	var side := Vector2(f.y,-f.x)
	positions = [mid-f*1.35,mid+side*1.18-f*0.65,mid-side*1.18-f*0.65,
		mid+f*0.72+side*1.47,mid+f*0.72-side*1.47]
	return {"mid":mid,"f":f,"points":positions}

func _available(n) -> bool:
	return n.state in ["idle","walk"] and not n.still and not declined.has(n) and not _reserved(n) and not G.watching_spawn(n.p)

func _start(kind: String) -> void:
	var layout := _layout(kind)
	if layout.is_empty() or G.watching_spawn(layout.mid):
		return
	var count: int = 2 if kind=="cena" else 3+posmod(G.day_n+kind.hash(),3)
	if Settings.lean():
		count = mini(count,3)
	var group := []
	for n in _lineup(kind):
		if _available(n):
			group.append(n)
			if group.size()>=count:
				break
	if group.size()<2:
		return
	for i in group.size():
		var p: Vector2 = layout.points[i]
		if G.player.p.distance_to(p)<1.1 or G.watching_spawn(p):
			return
		if kind=="paseo" and i==0 and (Seats._taken(p,G) or (not G.sitting.is_empty() and G.player.p.distance_to(p)<1.75)):
			return
	for i in group.size():
		var n = group[i]
		previous[n] = {"p":n.p,"h":n.h,"home":n.home,"walker":n.walker,"beat":n.beat,
			"scene":n.scene_idle,"rot":n._handheld.rotation if n._handheld else Vector3.ZERO}
		G.paseos.settle(n)
		n.state = "busy"
		n.set_meta("pandilla",kind)
		n.scene_idle = false
		n.still = true
		n.p = layout.points[i]
		n.home = n.p
		n.h = atan2(layout.mid.x-n.p.x,layout.mid.y-n.p.y)
		n.y = 0.0
		if kind=="cena":
			n.set_meta("deluxe_diner",true)
		n.sync()
		n.reset_physics_interpolation()
	current = Hangout.new(G,kind,group,layout.mid,layout.f)
	if kind=="paseo":
		current.seat_y = bench.y
	if kind=="cena":
		var k = G.world.kebabdeluxe
		current.seat_y = k.level+k.FLOOR+0.45
		if not table:
			table = Hangout.dinner(k)
		table.show()
		current.meal = table
	current.tick(0.0)

func _release(n,restore: bool) -> void:
	var saved: Dictionary = previous[n]
	previous.erase(n)
	var diner: bool = n.has_meta("deluxe_diner")
	n.remove_meta("deluxe_diner")
	n.remove_meta("pandilla")
	n.set_blink(0)
	if n._label and n._label.has_meta("before_meet"):
		var label: Array = n._label.get_meta("before_meet")
		n._label.position = label[0]
		n._label.width = label[1]
		n._label.pixel_size = label[2]
		n._label.vertical_alignment = label[3]
		n._label.remove_meta("before_meet")
	n.scene_idle = saved.scene
	if n._handheld:
		n._handheld.rotation = saved.rot
		n._handheld.visible = not n.phone
	n._fl.rotation.x = 0
	n._fr.rotation.x = 0
	n.neck.rotation.x = 0
	n.neck.rotation.y = 0
	n.tick_bark(30)
	# A mission, call or fall that took over owns its own pose and position.
	if n.state!="busy" or n.away:
		n.still = false
		return
	n.y = 0.0
	n.state = "idle"
	n.still = false
	n.t = 0.3
	n.walker = saved.walker
	n.beat = saved.beat
	if restore or diner:
		n.p = saved.p
		n.home = saved.home
		n.h = saved.h
	else:
		if current.kind=="paseo" and current.members.front()==n:
			n.p += current.front*0.67
		n.home = n.p
		if n in lads:
			G.paseos.stroll(n,n.p,135)
	n.anim(false,0.0,0.0,false)
	n.sync()
	n.reset_physics_interpolation()

func _end(restore := false) -> void:
	for n in previous.keys():
		_release(n,restore)
	current = null
	if table:
		table.hide()

func reset() -> void:
	_end(true)
	arcade = null
	next_check = 0.0
	last_key = ""
	declined.clear()

func _hall() -> void:
	var rec = G.recress
	if not rec or not G.indoors or G.inside_of!=rec.sala or not rec.sala.open or rec.cine or rec._regulars.size()!=3:
		arcade = null
		return
	var pair := [rec._regulars[0],rec._regulars[2]]
	if not arcade or arcade.members!=pair:
		arcade = Hangout.new(G,"arcade",pair,(pair[0].p+pair[1].p)*0.5,Vector2.RIGHT)

func sync() -> void:
	next_check = 0.85
	if G.coop or not G.paseos.on or G.entreno_moto.rival != null:
		return
	_hall()
	var kind := schedule()
	var key := "%d/%s" % [G.day_n,kind]
	if current:
		if current.members.any(_talking):
			return
		if key!=last_key:
			# Never move a diner through the glass in the player's view.
			if current.kind=="cena" and G.watching_spawn(current.mid):
				return
			_end()
		else:
			for n in current.members.duplicate():
				if n.state!="busy" or _reserved(n):
					declined.append(n)
					if kind=="paseo" and n==current.members.front():
						_end()
						return
					_release(n,false)
					current.members.erase(n)
			if current.members.size()<2:
				_end()
	if key!=last_key:
		declined.clear()
		last_key = key
	if kind!="" and not current:
		_start(kind)

func tick(dt: float) -> void:
	if not G.paseos.on or G.coop or G.paused or G.phase not in ["free","play"] or G.cine_lock or G.entreno_moto.rival != null:
		return
	next_check -= dt
	if next_check<=0:
		sync()
	var group = arcade if G.indoors else current
	if group and group.mid.distance_squared_to(G.player.p)<34.0*34.0:
		group.tick(dt)

extends "res://scripts/recados.gd"
## One of the independent street slots. Lazy meshes, one rider at a time.
const Youth = preload("res://scripts/jovenes.gd")
const Npc = preload("res://scripts/npc.gd")
const Rula = preload("res://scripts/rula.gd")
const Apreta = preload("res://scripts/apreta.gd")
const MODELS := ["chispas","avispino","rula","apreta"]
const PAINT := [
	[0x553599,0xff82b5,0x523581,74,93],
	[0x152039,0x9dfa5b,0x384579,17,46],
	[0x07877f,0xffda4e,0x133347,81,35],
	[0xc63060,0xffebce,0x502741,24,68]]
var slot := 0
var chosen := -1
var driver: Npc
var mate
var said := false

static func model_index(roll: float) -> int:
	if roll < 0.45:
		return 0
	if roll < 0.60:
		return 1
	return 2 if roll < 0.85 else 3

static func machine(index: int,style: int) -> Bike:
	var b
	var colours: Array = PAINT[style]
	match index:
		0: b = Scooter.new(Scooter.Finish.GRAPE)
		1: b = Moped.new(Moped.AVISPINO)
		2: b = Rula.new(Rula.Livery.GREEN_74)
		3: b = Apreta.new(Apreta.Livery.VIOLET_93)
	b.street_decals = true
	if style!=0 or index==1:
		b.paint = colours[0]
		if index==0:
			b.accent = colours[1]
		else:
			b.stripe = colours[1]
			if index==2:
				b.panel = colours[2]
				b.number = colours[3]
			elif index==3:
				b.trim = colours[2]
				b.number = colours[4]
	return b

func setup(game) -> void:
	G = game
	driver = Npc.new()
	add_child(driver)
	driver.setup_body()
	driver.merge_ok = G.merge_npcs
	driver.set_down = true
	driver.collision_layer = 0
	driver.collision_mask = G.ON_FOOT_MASK
	driver.hide()
	_fleet.resize(MODELS.size())
	_setup_audio()
	reset()

func _bike_at(index: int) -> Bike:
	if not _fleet[index]:
		var b := machine(index,slot)
		build_ride(self,b,false)
		b.stand.hide()
		b.hide()
		_fleet[index] = b
	return _fleet[index]

func _warm_next() -> void:
	if chosen<0:
		chosen = model_index(randf())
	_bike_at(chosen)

func _choose_ride() -> void:
	_warm_next()
	bike = _bike_at(chosen)
	# Sports bikes use the four adult looks. No students during class.
	var adult: bool = chosen>=2 or not G.ninos.street_time() or randf()<0.35
	var look := Youth.outfit([3,6,10,17].pick_random(),(1 if adult else 0)+2*randi_range(0,1))
	look.item = ""
	look.hat = ""
	look.hair_style = Person.CALVO
	look.erase("youth_crop")
	look.rider_helmet = [bike.paint,bike.accent if bike.electric else bike.stripe,bike.electric]
	driver.look_data = look
	driver.voice = "adult_f" if look.youth_style in Youth.GIRLS else "adult_m"
	driver.set_age()
	driver.set_look(look)
	rider = driver
	G.recadera.register_private(bike,self)

func reset() -> void:
	if mate:
		mate.mate = null
		mate = null
	if bike:
		G.recadera.unregister_private(bike)
	super.reset()
	driver.tick_bark(99.0)
	wait = randf_range(5.0,12.0)+slot*10.0
	chosen = -1
	said = false

func take_ride() -> void:
	# Leave this exact unit with the player. The slot builds another only
	# when that model comes round again.
	var look := driver.look_data.duplicate()
	look.voice_i = G.NEIGHBOUR_VOICES.find(driver.voice)
	_fleet[chosen] = null
	_leave_owner(look,"patin_protesta" if bike.electric else "moto_protesta",true)

func _busy() -> bool:
	return G.weekday>=5 or (G.clock>=14 and G.clock<16) or (G.clock>=17 and G.clock<22)

func _hours() -> bool:
	if G.clock<8 or G.clock>=23 or (slot>0 and Settings.lean()):
		return false
	if rider and driver.is_minor() and not G.ninos.street_time():
		return false
	return slot==0 or _busy()

func _interval() -> float:
	return randf_range(9.0,24.0) if _busy() else randf_range(38.0,70.0)

func _clear_start(pp: Vector2,p: Vector2,f: Vector2) -> bool:
	# The traffic snapshot predates other spawns in the same tick.
	for other in G.recadera.youth:
		if other.rider and p.distance_squared_to(other.rider.p)<16:
			return false
	return super._clear_start(pp,p,f)

func _spawn(pp: Vector2) -> bool:
	if not super._spawn(pp):
		return false
	if slot==0 and _busy() and randf()<0.30:
		_pair(pp)
	return true

func _pair(pp: Vector2) -> bool:
	# Start in single file, on the same route. Both still brake
	# independently at crossings and keep their route if separated.
	if mate or G.recadera.youth.size()<2 or slot!=0:
		return false
	var friend = G.recadera.youth[1]
	if friend.rider or not friend._hours():
		return false
	# The map often splits the same street into very short edges.
	var remaining := 5.6
	for i in route.size()-1:
		var a: int = route[i]
		var b: int = route[i+1]
		var delta: Vector2 = MapData.nodes[b]-MapData.nodes[a]
		if delta.length()<remaining+2.0:
			remaining = maxf(0.0,remaining-delta.length())
			continue
		var f := delta.normalized()
		var ahead: Vector2 = MapData.nodes[a]+_lane(a,b)+f*remaining
		if ahead.distance_to(rider.p)>9 or not friend._clear_start(pp,ahead,f):
			return false
		friend.route = route.slice(i)
		friend._begin(a,b,ahead,f)
		mate = friend
		friend.mate = self
		return true
	return false

func _extend(back: bool) -> bool:
	if not back and mate and slot==0:
		var i: int = mate.route.find(route[-1])
		if i>=0 and i+1<mate.route.size() and _open(route[-1],mate.route[i+1]):
			route.append(mate.route[i+1])
			return true
	return super._extend(back)

func tick(dt: float,pp: Vector2) -> void:
	# A second slot may already have launched us this step.
	super.tick(dt,pp)
	if not rider:
		return
	driver.tick_bark(dt)
	if said or spill>0.0 or age<1.6 or driver.p.distance_squared_to(pp)>13*13:
		return
	if mate and slot==0 and driver.p.distance_squared_to(mate.driver.p)<100:
		driver.bark(Loc.t("moto_colegas").pick_random())
	elif stuck>1.3:
		driver.bark(Loc.t("moto_atasco").pick_random())
	else:
		return
	said = true
	driver._label.position.y = 2.82
	driver._label.pixel_size = 0.0075
	driver._label.width = 530
	driver._label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

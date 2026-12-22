extends Node3D
## Nochebuena y Reyes comparten recorrido y horario, también fuera de plano.
const Route = preload("res://scripts/recorrido_desfile.gd")
const FloatParchis = preload("res://scripts/carroza_parchis.gd")
const Camels = preload("res://scripts/camellos_cabalgata.gd")
const Royals = preload("res://scripts/carroza_reyes.gd")
const Bakery = preload("res://scripts/carroza_mantecaos.gd")
const Actor = preload("res://scripts/chara.gd")
const Parts = preload("res://scripts/parts.gd")
const START := 14.0
const Star = preload("res://scripts/estrella_cabalgata.gd")
const ARRIVAL := 21.25
const OPENING_END := ARRIVAL+8.0/60.0
const ROYAL_ARRIVAL := 21.0+55.0/60.0
const END := 22.0
const ROYAL_OFFSET := 116.0
const LEAD := 44.0
const TRAIL := 44.0
const CARAVAN := 76.0
# Segundos de coreografía al ritmo normal del juego, sin escribir nunca en el reloj.
const SECONDS := 120.0
const BRAKE := 0.8
const DELAY := Star.REST+2.0*BRAKE
const NODES := [
	1606,1605,1604,1414,1413,1412,1411,2598, # De Rosa del Azafrán a la calle del Cristo
	352,353,354,355,356,357,358,268,359,360,361, # Suspiro
	951,222,952,953,954,955,956,957,958,959,960,961,962,963,964,965,966,967,968,969,970,971,972,973,974,
	1093,1116,850,1016,1115,1114,1113, # Constitución
	2387,2386,2385,2384,2383,2382,2381,1421,1327,2380,775,1721,818, # Palo
	817,816,2353,2315,344,799,798,797,796,795, # Matías Pérez, Comisario
	2306,856,857,858,859,860,341,861,862, # Monjas, San Isidro
	2313,2981,2980,2365,2364,3019,3020,3021,1402,3022,457,420] # Oliva, Arroyuelo Medio, Plaza
# Metros que dejamos a cada lado del vértice para iniciar y terminar la curva.
# En los dos pares de esquinas seguidas el primer giro acaba antes de empezar el segundo.
const CUTS := {361:6.9,974:6.4,1093:1.55,1113:2.9,2387:0.28,795:6.9,3022:0.7,457:9.55}
const HAIR := [0x412b20,0x743c1f,0x201a1b,0xb3672b,0x54403b,0xc3ac91]
const COATS := [0x914553,0x795b43,0x1e4859,0x59385a,0xd58431,0x2d635c,0x363049,0x4686aa]
var G
var noel := false
var route
var royal_route
var wagon
var star
var bakery
var bakery_s := 0.0
var opening := Node3D.new()
var royalty
var royal_s := 0.0
var royal_gap := INF
var camels
var camel_s := 0.0
var camel_gap := INF
var stop_index := -1
var stops := []
var begin := 0.0
var pace := 0.0
var lead_s := 0.0
var rest := -1.0
var dancers := []
var tokens := []
var public_rows := {}
var pool := []
var distance := 0.0
var active := false
var near_player := false
var previous := -1.0
var last_zone := -999
var mask := PhysicsShapeQueryParameters3D.new()

func setup(game) -> void:
	G = game
	add_child(opening)
	mask.shape = SphereShape3D.new()
	mask.shape.radius = 0.48
	mask.collision_mask = 1 | 2 | 8 | 16

static func kings_in(game,today: int,rec: Dictionary) -> int:
	if rec.is_empty(): return 105-today if today<=105 else -1
	if rec.get("id","")!="navidad" or game.llamadas.now()>=float(rec.fin): return -1
	# Sexta tarde disponible. Al comprar después de la salida, cuenta desde mañana.
	var bought := float(rec.fin)-168.0
	return ceili((bought-START)/24.0)+5-game.day_n

func days_until(today: int,rec: Dictionary) -> int:
	if noel and rec.is_empty(): return 1224-today
	var days := kings_in(G,today,rec)
	return days-3 if noel else days

func scheduled(today: int,rec: Dictionary) -> bool:
	return days_until(today,rec)==0

func finish() -> void:
	near_player = false
	if active:
		G.traffic.parade.clear()
		active = false
	_out_of_range()
	previous = -1

func _out_of_range() -> void:
	if not visible or wagon==null: return
	royalty.quiet()
	royalty.enabled(false)
	_quiet_opening()
	hide()

func _quiet_opening() -> void:
	opening.hide()
	star.quiet()
	camels.quiet()
	wagon.song.stop()
	bakery.quiet()
	bakery.enabled(false)
	wagon.enabled(false)

# Tramos rectos para abrir los brazos sin invadir el interior de las curvas.
# El relevo dura doce pulsos. Se reparte la frenada entre la entrada y la salida.
func _plan() -> void:
	begin = route.progress_at(route.marks[352]+8.0)
	var goal: float = route.progress_at(route.length-LEAD-1.0)
	var places := [route.marks[957],route.marks[799]-14,route.marks[457]+55]
	pace = (goal-begin)/((ARRIVAL-START)*SECONDS-places.size()*DELAY)
	for s in places:
		var t: float = (route.progress_at(s-LEAD)-begin)/pace
		stops.append(t+stops.size()*DELAY)

func _advance(seconds: float,record := true) -> float:
	var rolling := seconds
	if record:
		rest = -1
		stop_index = -1
	for i in stops.size():
		var t: float = stops[i]
		var x: float = seconds-t
		if x<=-BRAKE: break
		if x>=DELAY+BRAKE:
			rolling -= DELAY
			continue
		if x<BRAKE:
			rolling -= (x+BRAKE)*(x+BRAKE)/(4.0*BRAKE)
		elif x>DELAY-BRAKE:
			var u := x-DELAY+BRAKE
			rolling += u*u/(4.0*BRAKE)-x
		else:
			if record:
				stop_index = i
				rest = x-BRAKE
			rolling -= x
		break
	return route.distance_at(begin+pace*rolling)

# Sólo la última carroza se demora en la calle de la Plaza. La posición de
# cada lanzamiento se puede volver a consultar sin cambiar la parada actual.
func royal_at(seconds: float,raw := -1.0) -> float:
	var start := (ARRIVAL-START)*SECONDS
	if seconds<start:
		return (_advance(seconds,false) if raw<0 else raw)-ROYAL_OFFSET
	var u := clampf((seconds-start)/((ROYAL_ARRIVAL-ARRIVAL)*SECONDS),0.0,1.0)
	var a: float = royal_route.progress_at(route.length-LEAD-1-ROYAL_OFFSET)
	var b: float = royal_route.progress_at(royal_route.length-9.0)
	return royal_route.distance_at(lerpf(a,b,u*(1.38-0.38*u)))

func sweet() -> Dictionary:
	if not active or not visible or royalty==null or royal_gap>52: return {}
	if G.in_car!=null or G.indoors or not G.sitting.is_empty() or not G.phase in ["play","free"]: return {}
	return royalty.nearest(G.player.p)

func pick() -> void:
	var c := sweet()
	if c.is_empty(): return
	c.taken = true
	c.model.hide()
	Sfx.beep(910.0,0.077,0,-15,240)
	G.hud.toast(Loc.t("na_noel_sweet" if noel else "na_sweet_got"),1.7)

func prepare_route() -> void:
	if route==null:
		route = Route.new()
		route.build(NODES,CUTS)
		royal_route = Route.new()
		# Entre la farola (14,4) y el banco (20,2), antes del alcorque.
		var plaza = G.world.plaza
		royal_route.build(NODES+[1717,1718],CUTS.merged({420:9.5,1718:6.6}),[
			plaza.spot(36.22,16.9),plaza.spot(24.3,16.9),plaza.spot(14,9.5),plaza.spot(-6,9.5)])
		_plan()

func stop_hour(i: int) -> float:
	return START+(stops[i]+BRAKE)/SECONDS

# Margen para llegar a pie en vez de mandar al jugador detrás de la última carroza.
func next_stop(margin := 0.0) -> int:
	prepare_route()
	var at: float = G.clock+margin
	if at<START: return 0
	for i in stops.size():
		if at<=stop_hour(i): return i+1
	if at<ROYAL_ARRIVAL: return 4
	return 5

func view_time(i: int) -> String:
	var hour: float
	match i:
		0: hour = START
		4: hour = ROYAL_ARRIVAL
		5: hour = G.recuerdos.balcony.START
		_: hour = stop_hour(i-1)
	var minutes := roundi(hour*60)
	return "%02d:%02d"%[minutes/60,minutes%60]

func next_view() -> String:
	var i := next_stop()
	var site: String = Loc.t("na_noel_site") if noel and i==4 else Loc.t("na_route_sites")[i]
	return "%s · %s"%[site,view_time(i)]

func tick(dt: float,today: int,rec: Dictionary,night: float) -> void:
	if G.clock<START or G.clock>=END or not scheduled(today,rec) or MapData.town!="":
		if active: finish()
		return
	prepare_route()
	active = true
	var seconds: float = (G.clock-START)*SECONDS
	# En la plaza la cabecera se detiene primero y se cierran los huecos por turnos.
	var raw := _advance(seconds)
	distance = minf(raw,route.length-31.0)
	lead_s = minf(raw+LEAD,route.length-1.0)
	bakery_s = minf(raw-TRAIL,route.length-60.0)
	camel_s = raw-CARAVAN
	royal_s = royal_at(seconds,raw)
	if previous<0 or absf(previous-royal_s)>1.0:
		royal_route.closures(G.traffic,royal_s-15,maxf(minf(lead_s+40,route.length),royal_s+35))
		previous = royal_s
	var p: Vector2 = route.point(distance)
	var gap: float = G.player.p.distance_to(p)
	var front: Vector2 = route.point(lead_s)
	var near_front: float = G.player.p.distance_to(front)
	var tail: Vector2 = route.point(bakery_s)
	var rear_gap: float = G.player.p.distance_to(tail)
	var herd: Vector2 = route.point(camel_s-Camels.SPACING)
	camel_gap = G.player.p.distance_to(herd)
	var last: Vector2 = royal_route.point(royal_s-5.0)
	royal_gap = G.player.p.distance_to(last)
	var early: bool = G.clock<OPENING_END
	var nearest := minf(royal_gap,minf(minf(camel_gap,rear_gap),minf(gap,near_front))) if early else royal_gap
	near_player = not G.indoors and nearest<36
	if G.indoors or nearest>155:
		_out_of_range()
		return
	if wagon==null: _build()
	if not visible:
		show()
		royalty.enabled(true)
	var live: bool = G.dlg==null and not G.clock_frozen()
	var step := 0.0 if G.clock_frozen() else dt
	royalty.perform(self,seconds,night,step,royal_gap,G.dlg==null)
	_crowd(step,p,front,tail,herd,last,nearest)
	if not early:
		royalty.song.follow(G.player.p,seconds,step,live,royalty.spoken>=0)
		if opening.visible: _quiet_opening()
		return
	if not opening.visible:
		opening.show()
		wagon.enabled(true)
		bakery.enabled(true)
	wagon.roll(route,distance,night)
	var pause: float = rest if G.clock<ARRIVAL else (G.clock-ARRIVAL)*SECONDS
	star.perform(route,lead_s,seconds,pause,night,step,near_front<36 and G.dlg==null and step>0)
	_march(step)
	var gesture := smoothstep(0.0,0.38,minf(rest,Star.REST-rest))
	bakery.perform(route,bakery_s,seconds,night,step,rest>=0 or bakery_s>=route.length-60,gesture,rear_gap,G.dlg==null)
	camels.perform(route,camel_s,seconds,rest,stop_index,night,step,camel_gap,G.dlg==null,raw<route.length)
	# Solape por proximidad, sin cortar una pista al entrar la siguiente.
	var speaking: bool = bakery.spoken>=0 or camels.spoken>=0 or royalty.spoken>=0
	for source in [star.song,wagon.song,bakery.song,camels.march,royalty.song]:
		source.follow(G.player.p,seconds,step,live,speaking)

func _actor(i: int,col: int,scale_k: float,hat: String,spectator := false):
	var n := Actor.new()
	n.merge_ok = true
	n.setup({"top":1,"shirt":col,"pants":0x263049,"shoes":0x422f28,
		"hat":hat,"hat_color":COATS[(i+2)%8],"hair_style":[1,5,7,13 if scale_k<0.9 or hat!="" else 10,16,2,0][i%7],
		"hair":HAIR[i%6],"skin":[0xf5b783,0xec9e73,0xca8865,0xf5caaa][i%4],"brows":i%2,"glasses":1 if i%7==5 else 0})
	n.collision_layer = 0
	n.collision_mask = 0
	if spectator: add_child(n)
	else: opening.add_child(n)
	n.vis.scale = Vector3.ONE*scale_k
	return n

func _build() -> void:
	royalty = preload("res://scripts/trineo_noel.gd").new() if noel else Royals.new()
	add_child(royalty)
	royalty.build()
	wagon = preload("res://scripts/carroza_regalos.gd").new() if noel else FloatParchis.new()
	opening.add_child(wagon)
	wagon.build()
	bakery = preload("res://scripts/carroza_nevada.gd").new() if noel else Bakery.new()
	opening.add_child(bakery)
	bakery.build(self)
	camels = preload("res://scripts/renos_noel.gd").new() if noel else Camels.new()
	opening.add_child(camels)
	camels.build()
	star = preload("res://scripts/copo_noel.gd").new() if noel else Star.new()
	opening.add_child(star)
	star.build(self)
	for i in 8:
		if noel:
			var elf = _actor(i,0x17865d if i%2 else 0xc43244,0.82+i%3*0.06,"duende")
			dancers.append(elf)
			tokens.append(wagon.parcel(elf.inner,i))
			continue
		var col: int = FloatParchis.COLORS[i%4]
		var n = _actor(i,col,[0.95,0.96,0.72,0.78,0.84,0.74,0.94,1.0][i],"")
		dancers.append(n)
		var cap := Node3D.new()
		n.neck.add_child(cap)
		cap.position = Vector3(0,2.025,0)
		cap.rotation = Vector3(-0.15,0.27*(1 if i%2 else -1),sin(i*4.3)*0.18)
		wagon.dice(cap,0.63)
		n._acc("cyl",col,Vector3(0,1.786,0),Vector3(0.437,0.126,0.437))
		n._acc("cyl",FloatParchis.CREAM,Vector3(0,0.93,0),Vector3(0.378,0.14,0.378))
		var token := Parts.part("cyl",col,Vector3.ZERO,Vector3(0.265,0.079,0.265))
		token.rotation.x = PI/2
		n.inner.add_child(token)
		tokens.append(token)

func _march(dt: float) -> void:
	for i in dancers.size():
		var n = dancers[i]
		var side := 1.0 if i%2==0 else -1.0
		var s := distance+13.5-2.85*floorf(i/2.0)
		var beat := distance*1.52-0.31*i
		var f: Vector2 = route.forward(s)
		var p: Vector2 = route.point(s)+f.orthogonal()*side*(0.92+0.19*sin(beat*0.5))
		n.position = Vector3(p.x,MapData.foot(p),p.y)
		n.rotation.y = atan2(f.x,f.y)+side*(0.22+0.19*sin(beat*0.5))
		n.anim(rest<0 and distance<route.length-31,dt,3.8)
		var hand := Vector3(side*(0.66+0.1*sin(beat)),1.02+0.34*sin(beat),0.36)
		var arm = n._hr if side>0 else n._hl
		arm.position = hand
		tokens[i].position = hand+Vector3(side*0.12,0.13,0.081)
		n.neck.rotation.y = side*0.43*sin(beat*0.5)

# Grupos fijos a ambos lados de la calzada. Se reutilizan sólo lejos de la vista.
func _row(key: int) -> void:
	var s := float(key)*15.0
	if s<12 or s>royal_route.length-6: return
	var people := []
	public_rows[key] = people
	var f: Vector2 = royal_route.forward(s)
	if absf(f.angle_to(royal_route.forward(s+4)))>0.17: return
	var center: Vector2 = royal_route.point(s)
	var seg = null
	for link in royal_route.links:
		if link[3]>=s:
			seg = MapData.seg_between(link[0],link[1])
			break
	var square := seg==null
	var offset := 4.1 if square else clampf(MapData.fitted_hw(seg)-0.25,2.95,4.05)
	var count := (5 if Settings.lean() else 10) if square else (2 if Settings.lean() else 4)
	var space := get_world_3d().direct_space_state
	for side in [-1,1]:
		for i in count:
			var along := (1.13*i-5.0) if square else (1.15*i+sin(key*1.9+side)*2)
			var p: Vector2 = center+f*along+f.orthogonal()*side*(offset+0.22*cos(i*4.1+key))
			var at := Vector3(p.x,MapData.foot(p),p.y)
			mask.transform = Transform3D(Basis.IDENTITY,at+Vector3.UP)
			if not space.intersect_shape(mask,1).is_empty(): continue
			var n
			if pool.is_empty():
				var j: int = key*7+i+side*2
				n = _actor(j,COATS[j%8],[0.93,0.77,1.0,0.98,0.87][j%5],["lana","","invierno","","beret"][j%5],true)
			else: n = pool.pop_back()
			n.position = at
			n.show()
			n.rotation.y = atan2(-f.y*side,f.x*side)
			people.append(n)

func _crowd(dt: float,focus: Vector2,front: Vector2,tail: Vector2,herd: Vector2,last: Vector2,gap: float) -> void:
	var head := lead_s if G.clock<OPENING_END else royal_s+10.0
	var zone := roundi((royal_s-5+head)/30)
	var span := ceili((head-royal_s+5)/30)+(2 if Settings.lean() else 3)
	if zone!=last_zone:
		last_zone = zone
		for k in public_rows.keys():
			if absi(k-zone)>span:
				for n in public_rows[k]:
					n.hide()
					pool.append(n)
				public_rows.erase(k)
		for k in range(zone-span,zone+span+1):
			if not public_rows.has(k): _row(k)
	if gap>90: return
	for k in public_rows:
		for n in public_rows[k]:
			var p := Vector2(n.position.x,n.position.z)
			if p.distance_squared_to(G.player.p)>40*40: continue
			var diff := front-p if front.distance_squared_to(p)<focus.distance_squared_to(p) else focus-p
			if tail.distance_squared_to(p)<diff.length_squared(): diff = tail-p
			if herd.distance_squared_to(p)<diff.length_squared(): diff = herd-p
			if G.clock>=OPENING_END or last.distance_squared_to(p)<diff.length_squared(): diff = last-p
			n.idle_tick(dt)
			n.neck.rotation.y = clampf(wrapf(atan2(diff.x,diff.y)-n.rotation.y,-PI,PI),-1.0,1.0)
			if n.vis.scale.x<0.92 and diff.length()<16:
				n._hr.position = Vector3(0.56+sin(royal_s*2+k)*0.14,1.4,0.3)
			else: n._hr.position = Vector3(0.44,0.68,0.03)

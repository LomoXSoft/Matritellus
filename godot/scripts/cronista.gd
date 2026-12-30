extends RefCounted
## El mismo fotógrafo en la biblioteca, en la calle y en las cabalgatas.
const LOOK := {"top":0,"shirt":0x4c4237,"shirt2":0x65594b,"pants":0x433d38,"shoes":0x332a24,"hair_style":40,"hair":0x736e68,"canas":3,"skin":0xe4aa85,"eyes":0,"eye_color":0x412818,"brows":1,"brow_color":0x655b54,"nose":2,"face":0,"build":0.97}
const OUT := 14.0
const BACK := 22.0
const SPEED := 1.65
const WEEK := ["plaza","paseo","plaza","paseo","plaza","paseo","plaza"]
var G
var n
var mount: Node3D
var library: Vector2
var facing: float
var at := "library"
var _next := 0.0
var _lift := -1.0
var _wait := 0.0

static func dress(chema) -> Node3D:
	var camera_mount := Node3D.new()
	# Cámara de fuelle corto, visor, correa y objetivo con aro plateado.
	for side in [-1,1]:
		chema._acc("ball",0xd89574,Vector3(side*0.486,1.34,0),Vector3(0.06,0.108,0.046))
		chema._strip(0x231e1a,side*0.32,0.59,0.96,0.036,0.04)
	# El cuerpo de la cámara se levanta con las dos manos. La correa queda al cuello.
	chema.inner.add_child(camera_mount)
	var first: int = chema.inner.get_child_count()
	chema._acc("box",0x262525,Vector3(0,0.56,0.415),Vector3(0.35,0.21,0.16))
	chema._acc("box",0xb8ada0,Vector3(0,0.675,0.415),Vector3(0.34,0.04,0.16))
	chema._acc("box",0x342e2c,Vector3(0,0.71,0.415),Vector3(0.12,0.06,0.12))
	chema._dot(0xbdb9ae,0,0.56,0.102,0.68,0.16)
	chema._dot(0x152436,0,0.56,0.083,0.62,0.19)
	while chema.inner.get_child_count()>first:
		chema.inner.get_child(first).reparent(camera_mount,false)
	return camera_mount

static func pose(who, camera: Node3D, lift: float) -> void:
	var reach := Vector3(0,0.72*lift,0.18*lift)
	camera.position = reach
	who.box_hands(Vector3(-0.2,0.59,0.46)+reach,Vector3(0.2,0.59,0.46)+reach)

func _init(game, actor) -> void:
	G = game
	n = actor
	mount = dress(n)
	library = n.p
	facing = n.h

func lower() -> void:
	if _lift<0: return
	_lift = -1.0
	mount.position = Vector3.ZERO
	n.box_hands(Vector3(-n._hx,0.68,0),Vector3(n._hx,0.68,0))
	_wait = 12.0

func reset() -> void:
	lower()
	G.paseos.horarios.clear(n.id)
	G.paseos.settle(n)
	n.still = true
	n.home = library
	n.h = facing
	G.paseos._put(n,library)
	at = "library"
	_next = 0.0

func plan() -> String:
	if G.clock<OUT or G.clock>=BACK or G.recuerdos.parade_day==0: return "library"
	return WEEK[posmod(int(G.weekday),7)]

func spot(place: String) -> Vector2:
	if place=="plaza": return G.world.plaza.spot(-4.2,14.4)
	if place=="paseo":
		var walk = G.world.paseo
		return walk.spot(30,walk.vc(30)-1.2)
	return library

func _aim() -> void:
	var target: Vector2 = G.world.plaza.spot(0,0) if at=="plaza" else G.world.paseo.spot(65,G.world.paseo.vc(65))
	n.h = atan2(target.x-n.p.x,target.y-n.p.y)

func _route() -> void:
	var h = G.paseos.horarios
	var dest := plan()
	n.wspeed = SPEED
	if dest!="library" and h.return_due(n,library,BACK): dest = "library"
	if at==dest and not n.walker and not h.trips.has(n.id): return
	lower()
	var goal := spot(dest)
	var result: int = h.trip(n,"chema_"+dest,goal,BACK,dest=="library",library)
	if result==h.WAIT: return
	G.paseos.settle(n)
	n.still = true
	n.home = goal
	if result==h.PLACE: G.paseos._put(n,goal)
	at = dest
	_wait = 1.5
	if at=="library": n.h = facing
	else: _aim()
	n.sync()

func tick(dt: float) -> void:
	if not G.paseos.on or G.clock_frozen() or n.away or n.state in ["down","fly","busy"] or G.talk_npc==n or G.paseos.corrillo_with(n):
		lower()
		return
	_next -= dt
	if _next<=0:
		_next = 0.45
		_route()
	if at=="library" or n.walker or n.p.distance_squared_to(n.home)>0.36 or n.far_skip or not n.visible or n.wave_left>0:
		lower()
		return
	if _lift<0:
		_wait -= dt
		if _wait>0: return
		_aim()
		_lift = 0.0
	var before := _lift
	_lift += dt
	if before<1.6 and _lift>=1.6 and G.player.p.distance_squared_to(n.p)<64:
		Sfx.noise(0.07,-23.0)
		Sfx.beep(2400.0,0.04,2,-23.0,-900.0)
	if _lift>=3.4:
		lower()
		_wait = randf_range(24.0,42.0)
		return
	pose(n,mount,smoothstep(0.0,0.85,_lift)*(1.0-smoothstep(2.6,3.4,_lift)))

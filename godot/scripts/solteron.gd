extends RefCounted
## El mismo vecino de la pista. Los desplazamientos y las reservas los lleva tenis.gd.
const Parts = preload("res://scripts/parts.gd")
const BAR := "bondiguilla"
const CLUB := "cavernas"
var dance := {}
var glass: Node3D
var perfume: Node3D
var next_bark := 0.0
var sprayed := false

func outing(g) -> Array:
	var hour: float = g.clock
	var day: int = g.weekday
	var hall = g.fiesta
	# El domingo de madrugada sigue siendo la noche del sábado.
	if (day==5 and hour>=21 or day==6 and hour<2.5) and hall!=null and hall.dentro!=null and hall.sala.restored:
		if (day==6 or hour>=hall.sala.OPEN_FROM) and hall.on and hall.open(true): return [CLUB,2.5]
		return []
	if day in [4,5] and hour>=21 and g.world.real_bar!=null and g.world.real_bar.open_at(day,hour):
		return [BAR,24.0]
	return []

func destination(g,kind: String) -> Vector2:
	if kind==BAR: return g.world.real_bar.spot(5.15,1.35)
	# Formar un triángulo con Marciano y Koke, a distancia de conversación de ambos.
	var hall = g.fiesta
	var anchor: Vector2 = hall._unique_all().front()
	for offset in [Vector2(0.87,-1.55),Vector2(0.87,1.55)]:
		var at: Vector2 = anchor+offset
		if not g.npcs.any(func(n): return not n.away and n.p.distance_squared_to(at)<1.69):
			return at
	return Vector2.INF

func arrive(g,n,kind: String) -> void:
	var face: Vector2 = g.world.real_bar.door_bar if kind==BAR else g.fiesta.dentro.dj_spot
	n.h = atan2(face.x-n.p.x,face.y-n.p.y)
	n.sync()
	if kind==CLUB:
		dance = {"n":n,"h":n.h,"ph":0.65,"sway":0.29,"arm":true,"jump":false,"last":0}
	next_bark = g.time+4.0
	g.stats.solteron_salida = g.day_n-(1 if g.clock<2.5 else 0)

func morning(g) -> bool:
	return g.clock>=9 and g.clock<13 and int(g.stats.get("solteron_salida",-2))==g.day_n-1

func stop_dance() -> void:
	if dance.is_empty(): return
	var n = dance.n
	if is_instance_valid(n):
		n.hand_at = null
		n.inner.rotation.z = 0
	dance = {}

func leave(g,n) -> bool:
	# La sala es un interior remoto. Nunca meter sus coordenadas en una ruta a pie.
	var out: Vector2 = g.fiesta.dentro.out_spawn
	var h = g.paseos.horarios
	if h.trip(n,"salir_cavernas",out,3.0,true,Vector2.INF,[],true)==h.WAIT: return false
	stop_dance()
	g.paseos.settle(n)
	n.home = out
	g.paseos._put(n,out)
	return true

func put_down() -> void:
	if is_instance_valid(glass): glass.queue_free()
	glass = null

func outside(g,n,kind: String) -> void:
	var free: bool = not n.away and n.still and n.state=="idle" and not n.phone and not g.eventos.keeper_at(n.id)
	if not free or kind!=BAR:
		put_down()
	elif not is_instance_valid(glass):
		# Un tubo con hielo y limón, unido a la mano como el café de la plaza.
		glass = Node3D.new()
		glass.name = "TuboSolteron"
		glass.scale = Vector3.ONE/0.12
		glass.position = Vector3(-0.02,0.07,0.14)/0.12
		n._hr.add_child(glass)
		glass.add_child(Parts.part("cyl",0xd3e7e9,Vector3.ZERO,Vector3(0.086,0.25,0.086)))
		glass.add_child(Parts.part("cyl",0x984528,Vector3.UP*0.095,Vector3(0.088,0.055,0.088)))
		glass.add_child(Parts.part("box",0xf4fcff,Vector3(0.026,0.12,0),Vector3.ONE*0.063))
		var lemon = Parts.part("cyl",0xffd24b,Vector3(0,0.145,0.073),Vector3(0.058,0.02,0.058))
		lemon.rotation.x = PI/2
		glass.add_child(lemon)
	if not free or kind not in [BAR,CLUB] or g.time<next_bark or g.dlg!=null or g._ask!=null: return
	if n.p.distance_squared_to(g.player.p)>144 or not g.paseos._street_free(n,kind==CLUB): return
	n.bark(Loc.t("solteron_oido_"+kind).pick_random(),3.4)
	next_bark = g.time+randf_range(38.0,65.0)

func clear() -> void:
	stop_dance()
	put_down()
	if is_instance_valid(perfume): perfume.queue_free()
	perfume = null
	sprayed = false

# Dos toques de colonia en la primera pausa entre puntos que vea el jugador.
# La mano derecha sigue ocupada por la raqueta. No se alarga el saque.
func freshen(n,wait: float,near: bool) -> void:
	if wait<=0:
		if is_instance_valid(perfume):
			perfume.queue_free()
			perfume = null
		return
	if not is_instance_valid(perfume):
		if sprayed or not near or wait<2.25: return
		sprayed = true
		perfume = Node3D.new()
		perfume.name = "Colonia"
		perfume.scale = Vector3.ONE/0.12
		perfume.position = Vector3(0,0.105,0.083)/0.12
		n._hl.add_child(perfume)
		perfume.add_child(Parts.part("box",0x174959,Vector3.ZERO,Vector3(0.14,0.19,0.094)))
		perfume.add_child(Parts.part("box",0xe8c06b,Vector3(0,0,0.049),Vector3(0.1,0.07,0.006)))
		perfume.add_child(Parts.part("cyl",0xe8c06b,Vector3.UP*0.12,Vector3(0.036,0.06,0.036)))
		for j in 6:
			perfume.add_child(Parts.part("ball",0xc9f0ff,Vector3.ZERO,Vector3.ONE*0.01))
	var elapsed := 2.4-wait
	var k := smoothstep(0,0.5,elapsed)*smoothstep(0,0.5,wait)
	n._hl.position = n._hl.position.lerp(Vector3(-0.58,0.84,0.43),k)
	perfume.scale = Vector3.ONE*maxf(0.01,k)/0.12
	var pulse := fposmod(elapsed-0.58,0.62)/0.44
	for j in 6:
		var drop = perfume.get_child(3+j)
		drop.visible = elapsed>=0.58 and elapsed<1.65 and pulse<1
		if drop.visible:
			drop.position = Vector3(0,0.14,0)+Vector3(0.43,0.025*(j-2.5),-0.12+0.07*(j%3))*pulse
			drop.scale = Vector3.ONE*0.018*(1.0-pulse)

extends RefCounted
## Real rival cars, driven by Xandro. Sample every 0.1 s in the full race and
## every physics step in the paired approach. No input after the rolling start.
const WINE := preload("res://scripts/salto_vendimia.gd")
const BANK := preload("res://scripts/atajo_placas.gd")
var doors: Array
var results: Array

func _init(g) -> void:
	doors = g.props.get_node("SaltoVendimia").gates + g.props.get_node("AtajoPlacas").gates
	doors.sort_custom(func(a,b): return a.p.x < b.p.x)
	for i in 7:
		results.append({"passed":0, "flights":[0.0,0.0], "rescues":-1, "up":1.0, "stopped":0.0})

func sample(x) -> void:
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		if r.wp < x._route.yard_start or r.has("fin_t"):
			continue
		var car = r.car
		var p: Vector2 = car.p
		var out: Dictionary = results[i]
		if out.rescues < 0:
			out.rescues = int(r.get("rescues",0))
		out.up = minf(out.up,car.global_basis.y.y)
		out.stopped = maxf(out.stopped,r.stuck_t)
		if out.passed < doors.size():
			var door: Dictionary = doors[out.passed]
			if p.distance_to(door.p) < 1.8 and door.slide == 1.0:
				out.passed += 1
		var j := int(p.x > 520)
		var rel := p - (WINE.LIP if j == 0 else BANK.LIP)
		if rel.x > 1 and rel.x < 22 and absf(rel.y) < 3.2:
			if car.airborne() and rel.x < 7:
				out.flights[j] = -1.0
			elif out.flights[j] < 0 and not car.airborne():
				out.flights[j] = snappedf(rel.x,0.1)

func check(t,x,label: String) -> void:
	var good := 0
	for i in results.size():
		var out: Dictionary = results[i]
		var r: Dictionary = x._rivals[i]
		if out.rescues > 0:
			print("  ..    Panda ",i," before Villacañas: ",r.resc_at.slice(0,out.rescues))
		if out.passed == 3 and out.flights[0] >= WINE.GRATE and out.flights[1] > 5 and out.up > .72 and out.stopped < 2.0 \
				and out.rescues == int(r.get("rescues",0)) and r.has("fin_t"):
			good += 1
		else:
			print("  ..    Panda ",i," ",out," ",r.get("resc_why",[])," at ",r.car.p)
	t._check(doors.size() == 3 and good == 7, "Las Avenidas %s: %d/7 through all gates and both landings without rescue, metres %s" % [
		label, good, results.map(func(o): return o.flights)])

func paired(t,g) -> void:
	var x = g.xandro
	x._begin_race(1,null,true)
	x._player_car.place(Vector2(-900,900),0.0)
	var rd: Dictionary = x._route
	var origin: float = rd.cum[rd.yard_start] - 25.0
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var s := origin - floori(i/2.0)*9.0
		var p: Vector2 = x._along_p(rd.pts,rd.cum,s)
		var u: Vector2 = p.direction_to(x._along_p(rd.pts,rd.cum,s+3.0))
		r.car.place(p+Vector2(-u.y,u.x)*r.lat,atan2(u.x,u.y))
		r.wp = rd.cum.bsearch(s)
		r.progress = s
		r.stuck_p = r.car.p
		r.resc_at = []
		r.launch = 0.0
	await t._frames(24)
	t._check(doors.all(func(d): return d.slide == 1.0), "All loading gates open with the player away")
	for r in x._rivals:
		r.car.set_speed(Vector2(sin(r.car.h),cos(r.car.h))*19.0)
	g.side.stage = "race"
	for k in range(75 * Engine.physics_ticks_per_second):
		await g.get_tree().physics_frame
		sample(x)
		if x._rivals.all(func(r): return r.has("fin_t")):
			break
	check(t,x,"paired approach")
	x.abort(true)
	await t._frames(45)
	t._check(doors.all(func(d): return d.slide == 0.0), "Loading gates close after abort")

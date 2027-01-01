extends RefCounted
## Follow each car through the roof crossing. Merely touching the horizontal
## checkpoint radius from the lane below is not evidence of a good landing.
const Site := preload("res://scripts/vuelo_aspas.gd")
const Route := preload("res://scripts/xandro_aspas.gd")
var yard
var results: Array = []

func _init(g) -> void:
	yard = g.props.get_node("VueloAspas")
	for i in 7:
		results.append({"air":false,"land":0.0,"gate":false,"exit":false,
			"up":1.0,"stop":0.0,"rescues":-1,"cp":0})

func sample(x) -> void:
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var out: Dictionary = results[i]
		if r.wp < x._route.aspas_start or out.exit or r.has("fin_t"):
			continue
		var c = r.car
		var p: Vector2 = c.p
		if out.rescues<0:
			out.rescues = int(r.get("rescues",0))
		out.stop = maxf(out.stop,r.stuck_t)
		out.up = minf(out.up,c.global_basis.y.y)
		if out.cp<Route.CONTROLS.size() and p.distance_to(Route.CONTROLS[out.cp])<=x.CP_RADIUS:
			out.cp += 1
		var rel := p-Site.LIP
		var s := rel.dot(Site.F)
		if s>2 and s<Site.LAND and absf(rel.cross(Site.F))<Site.HALF and c.airborne():
			out.air = true
		if out.air and not c.airborne() and out.land==0.0:
			out.land = snappedf(s,.1) if c.global_position.y>28.7 and s<21 else -1.0
		if p.distance_to(yard.gates[0].p)<2.0 and yard.gates[0].slide==1.0:
			out.gate = true
		if r.wp>x._route.aspas_end and p.x>Route.EXIT.x:
			out.exit = true
			out.rescues = int(r.get("rescues",0))-out.rescues

func check(t,x,label: String) -> void:
	var good := 0
	for i in results.size():
		var out: Dictionary = results[i]
		if out.land>=Site.LAND and out.gate and out.exit and out.up>.72 and out.stop<2.0 \
				and out.rescues==0 and out.cp==Route.CONTROLS.size():
			good += 1
		else:
			print("  ..    Panda ",i," ",out," ",x._rivals[i].get("resc_why",[]))
	t._check(good==7,"Aspas %s: %d/7 roof, gate and exit without rescue, landings %s"%[
		label,good,results.map(func(o):return o.land)])

func paired(t,g) -> void:
	var x = g.xandro
	var rd: Dictionary = x.get_route(3)
	t._check(Route.CONTROLS.all(func(p):return p in rd.base_cps),"Aspas four checkpoints")
	x._begin_race(3,null,true)
	x._player_car.place(Vector2(-900,900),0.0)
	var origin: float = rd.cum[rd.aspas_start]-64.0
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var s := origin-floori(i/2.0)*9.0
		var p: Vector2 = x._along_p(rd.pts,rd.cum,s)
		var u: Vector2 = p.direction_to(x._along_p(rd.pts,rd.cum,s+3.0))
		r.car.place(p+Vector2(-u.y,u.x)*r.lat,atan2(u.x,u.y))
		r.wp = rd.cum.bsearch(s)
		r.progress = s
		r.stuck_p = r.car.p
		r.resc_at = []
		r.launch = 0.0
	await t._frames(Engine.physics_ticks_per_second+3)
	t._check(yard.gates[0].slide==1.0 and yard.race_open, "Aspas open with the player away")
	for r in x._rivals:
		r.car.set_speed(Vector2(sin(r.car.h),cos(r.car.h))*18.0)
	g.side.stage = "race"
	for k in range(60*Engine.physics_ticks_per_second):
		await g.get_tree().physics_frame
		sample(x)
		if results.all(func(o):return o.exit):
			break
	check(t,x,"paired approach")
	x.abort(true)
	await t._frames(3*Engine.physics_ticks_per_second)
	t._check(not yard.race_open and yard.gates[0].slide==0.0,"Aspas closes after abort")

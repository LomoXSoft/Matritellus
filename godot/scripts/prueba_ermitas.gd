extends RefCounted
## Check the actual Panda positions, including height where both paths
## share the same plan. No steering, launch or landing assistance.
const Site := preload("res://scripts/ruta_bascula.gd")
const Route := preload("res://scripts/xandro_bascula.gd")
var yard
var results: Array = []

func _init(g) -> void:
	yard = g.props.get_node("RutaBascula")
	for i in 7:
		results.append({"gate":false,"floor":0,"flight":0.0,"scale":false,"exit":false,
			"up":1.0,"rescues":-1,"stop":0.0,"cp":0})

func sample(x) -> void:
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var out: Dictionary = results[i]
		if r.wp < x._route.silo_start or out.exit or r.has("fin_t"):
			continue
		var c = r.car
		var p: Vector2 = c.p
		if out.rescues < 0:
			out.rescues = int(r.get("rescues",0))
		out.stop = maxf(out.stop,r.stuck_t)
		out.up = minf(out.up,c.global_basis.y.y)
		if out.cp < Route.CONTROLS.size() and p.distance_to(Route.CONTROLS[out.cp]) <= x.CP_RADIUS:
			out.cp += 1
		if p.distance_to(yard.centre) < 2.8 and yard.slide >= 7.99:
			out.gate = true
		if absf(p.x-82) < 2.4 and absf(p.y+1150) < 4 and not c.airborne():
			var y: float = c.global_position.y
			if absf(y-Site.TOP) < .3:
				out.floor = 1
			elif absf(y-MapData.height(p)) < .3:
				out.floor = -1
		var rel := p-Site.LIP
		var s := rel.dot(Site.F)
		if s>0 and s<17 and absf(rel.cross(Site.F))<3:
			if c.airborne() and s<6:
				out.flight = -1.0
			elif out.flight<0 and not c.airborne():
				out.flight = snappedf(s,.1)
		if p.distance_to(Site.SCALE)<2.4:
			out.scale = true
		if r.wp>x._route.silo_end and p.y > Route.EXIT.y:
			out.exit = true
			out.rescues = int(r.get("rescues",0))-out.rescues

func check(t,x,label: String) -> void:
	var good := 0
	for i in results.size():
		var out: Dictionary = results[i]
		var r: Dictionary = x._rivals[i]
		if out.gate and out.floor == (-1 if r.takes else 1) and out.flight>6 and out.up>.72 \
				and out.scale and out.exit and out.rescues==0 and out.cp==Route.CONTROLS.size() and out.stop<2.0:
			good += 1
		else:
			print("  ..    Panda ",i," ",out," ",r.get("resc_why",[])," at ",r.car.p)
	t._check(good==7, "Ermitas %s: %d/7 silos without rescue, roof (+1) or tunnel (-1) %s, landing metres %s"%[
		label,good,results.map(func(o):return o.floor),results.map(func(o):return o.flight)])

func paired(t,g) -> void:
	var x = g.xandro
	x._begin_race(4,null,true)
	x._player_car.place(Vector2(-900,900),0.0)
	var rd: Dictionary = x._route
	# Following the avenue past the gate must miss both interior controls,
	# even along its inner kerb. Use the actual road on either side of the yard.
	var a: Vector2 = rd.pts[rd.silo_start-1]
	var b: Vector2 = rd.pts[rd.silo_end+1]
	var gap := INF
	for p in Route.CONTROLS.slice(0,2):
		gap = minf(gap,Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p))
	t._check(gap > x.CP_RADIUS + rd.hw[rd.silo_end+1],"Silos checkpoints out of reach from the avenue")
	var origin: float = rd.cum[rd.silo_start]-60.0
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
	t._check(yard.slide==8.0 and yard.race_open, "Silos open with the player away")
	for r in x._rivals:
		r.car.set_speed(Vector2(sin(r.car.h),cos(r.car.h))*19.0)
	g.side.stage = "race"
	for k in range(60*Engine.physics_ticks_per_second):
		await g.get_tree().physics_frame
		sample(x)
		if results.all(func(o):return o.exit):
			break
	check(t,x,"paired approach")
	x.abort(true)
	await t._frames(3*Engine.physics_ticks_per_second)
	t._check(not yard.race_open and yard.slide==0.0,"Silos gate closes after abort")

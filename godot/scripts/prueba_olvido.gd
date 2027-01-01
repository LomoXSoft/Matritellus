extends RefCounted
## A horizontal checkpoint alone cannot verify either the jump or the gates.
const Site := preload("res://scripts/bajada_olvido.gd")
var yard
var results: Dictionary = {}

func _init(g) -> void:
	yard = g.props.get_node("BajadaOlvido")

func sample(x) -> void:
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var c = r.car
		var p: Vector2 = c.p
		if not results.has(i):
			if r.sh == null or not r.sh.has("olvido"):
				continue
			results[i] = {"entry":false,"air":false,"land":0.0,"gate":false,
				"exit":false,"stop":0.0,"up":1.0,"rescues":int(r.get("rescues",0))}
		var out: Dictionary = results[i]
		if out.exit:
			continue
		out.stop = maxf(out.stop,r.stuck_t)
		out.up = minf(out.up,c.global_basis.y.y)
		if p.distance_to(yard.gates[0].p)<2.0 and yard.gates[0].slide==1.0:
			out.entry = true
		var rel := p-Site.LIP
		var s := rel.dot(Site.F)
		if out.entry and s>1 and s<7 and absf(rel.cross(Site.F))<Site.WIDTH*.5 and c.airborne():
			out.air = true
		if out.air and not c.airborne() and out.land==0.0:
			out.land = snappedf(s,.1)
		if p.distance_to(yard.gates[1].p)<2.1 and yard.gates[1].slide==1.0:
			out.gate = true
		if p.x<471 and p.y>493:
			out.exit = true
			out.rescues = int(r.get("rescues",0))-out.rescues

func check(t,x,label: String) -> void:
	var expected := 0
	var good := 0
	for r in x._rivals:
		if r.takes:
			expected += 1
	for i in results:
		var out: Dictionary = results[i]
		if out.land>1 and out.land<10 and out.gate and out.exit and out.up>.72 and out.stop<2 and out.rescues==0:
			good += 1
		else:
			print("  ..    Olvido ",i," ",out," ",x._rivals[i].get("resc_at",[]))
	t._check(good==expected and expected>0,"Olvido %s: %d/%d both gates and jump without rescue, landings %s"%[
		label,good,expected,results.values().map(func(o):return o.land)])

# A tightly spaced field, already in single file in the narrow approach.
func convoy(t,g) -> void:
	var x = g.xandro
	var rd: Dictionary = x.get_route(5)
	var links: Array = rd.short.filter(func(s):return s.has("olvido"))
	t._check(links.size()==1,"Olvido is an optional branch")
	if links.size()!=1:
		return
	var route: Dictionary = links.front()
	var fork: int = rd.base_cp_idx.find(route.ia)
	t._check(fork>=0 and rd.base_cp_idx[fork+1]==route.ib-1 and
		rd.base_cps[fork+1].distance_to(yard.gates[1].p)<5.0,"Olvido common fork and merge")
	x._begin_race(5,null,true)
	x._player_car.place(Vector2(-900,900),0.0)
	for i in x._rivals.size():
		var r: Dictionary = x._rivals[i]
		var s: float = rd.cum[route.ia]-23.0-i*7.0
		var p: Vector2 = x._along_p(rd.pts,rd.cum,s)
		var u: Vector2 = p.direction_to(x._along_p(rd.pts,rd.cum,s+3.0))
		r.car.place(p,atan2(u.x,u.y))
		r.lat = 0.0
		r.wp = rd.cum.bsearch(s)
		r.progress = s
		r.stuck_p = r.car.p
		r.resc_at = []
		r.launch = 0.0
	await t._frames(Engine.physics_ticks_per_second+3)
	t._check(yard.race_open and yard.gates.all(func(d):return d.slide==1.0),"Olvido open with player away")
	for r in x._rivals:
		r.car.set_speed(Vector2(sin(r.car.h),cos(r.car.h))*9.5)
	g.side.stage = "race"
	for k in range(50*Engine.physics_ticks_per_second):
		await g.get_tree().physics_frame
		sample(x)
		if x._rivals.all(func(r):return r.wp>route.ib):
			break
	check(t,x,"convoy")
	x.abort(true)
	await t._frames(3*Engine.physics_ticks_per_second)
	t._check(not yard.race_open and yard.gates.all(func(d):return d.slide==0.0),"Olvido closes after abort")

func free_drive(t,g) -> void:
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var gap := 0.0
	for i in range(-52,73):
		for j in range(-24,25):
			var q := Site.LIP+Site.F*((i+.42)*.1)+Site.F.orthogonal()*((j+.13)*.11)
			gap = maxf(gap,probe._gap(space,q))
	t._check(gap<.035,"Olvido wheel/foot mismatch %.5f m at 6125 points"%gap)
	var index: int = g.flowers.find(yard.bloom)
	t._check(index>=0 and not g._flower_there(index),"Olvido saffron only in flight")
	await _drive(t,g,"panda",3.0)
	t._check(not yard.bloom.get("gone",false),"Olvido slow descent without collecting")
	await _drive(t,g,"panda",10.0)
	t._check(yard.bloom.get("gone",false) and Site.ID in g.stats.get("saffron_hidden",[]),"Olvido airborne pickup recorded")
	await _drive(t,g,"moto",10.0)
	g.player.show()
	for gate in yard.gates:
		await preload("res://scripts/prueba_vendimia.gd").new()._parked(t,g,gate)

# Start in the street. After this point only use steering and throttle.
func _drive(t,g,kind: String,speed: float) -> void:
	var r = g.recadera
	var car
	var bike := kind=="moto"
	var goals: Array = preload("res://scripts/xandro_olvido.gd").LINE
	var start := Vector2(498.5,436)
	var yaw := -.26
	g.player.visible = bike
	if bike:
		preload("res://scripts/prueba_saltomoto.gd").new()._mount(t,g,10,start,yaw,0)
	else:
		car = load("res://scripts/car.gd").new()
		g.add_child(car)
		car.setup(kind,0xb6d4e6,start,yaw)
		g._enter_car(car)
		await t._frames(7)
	var dt := 1.0/Engine.physics_ticks_per_second
	var i := 4
	var gate := false
	var crossed := false
	var landed := 0.0
	var min_up := 1.0
	var p := start
	var delays := 0
	for k in ceili(31/dt):
		await g.get_tree().physics_frame
		if bike and not r.riding:
			break
		p = g.player.p if bike else car.p
		var heading: float = g.player.h if bike else car.h
		var vel: float = r.speed if bike else car.forward_speed()
		var flying: bool = r.jump.flying if bike else car.airborne()
		var look := clampf(vel*.43,2.95,6.6)
		while i<goals.size()-1:
			var current := Vector2(goals[i].x,goals[i].y).distance_to(p)
			if current>=look and current<=Vector2(goals[i+1].x,goals[i+1].y).distance_to(p):
				break
			i+=1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var wanted: float = speed if i>=6 and i<=9 else goals[i].z
		var throttle := clampf((wanted-vel)*1.8,-1,1)
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-heading,-PI,PI)*(1.12 if bike else 1.92),-1,1)
		if bike:
			r.tick(dt,throttle,turn,false)
		else:
			car.drive(throttle,turn,false,false,dt)
			min_up = minf(min_up,car.global_basis.y.y)
		if p.distance_to(yard.bloom.p)<1.9 and flying:
			crossed = true
		if crossed and not flying and landed==0.0:
			landed = (p-Site.LIP).dot(Site.F)
		if yard.gates[0].slide>.99 and p.distance_to(yard.gates[0].p)<2:
			gate=true
		delays = delays+1 if absf(vel)<.25 else 0
		if (dest.length()<4 and i==goals.size()-1) or delays>2/dt or dest.length()>45:
			break
	var jump := speed>5.0
	t._check(crossed==jump and (not jump or (landed>1 and landed<10)) and gate and min_up>.76 and p.distance_to(Vector2(460.4,495.9))<4.2,
		"Olvido %s at %.1f, flight %s, landing %.2f m, up %.2f, gate %s, end %s"%[kind,speed,crossed,landed,min_up,gate,p])
	if bike:
		r.dismount(false)
		r.bikes[10].global_transform = r.parking[10]
	else:
		g._drop_car()
		g.cars.erase(car)
		car.queue_free()
	await t._frames(5)


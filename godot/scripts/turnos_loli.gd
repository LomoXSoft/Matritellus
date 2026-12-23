extends RefCounted
## The co-op gate stays her post. Paseos owns the actor, Eventos the Tuesday stalls.
var activity := ""
var arrived := false
var _next_line := 0.0
var _legs := []
var _approach := []
var _bank := 6
var _pause_until := 0.0

func reset() -> void:
	activity = ""
	arrived = false
	_next_line = 0.0
	_legs.clear()
	_approach.clear()

func chat_key(g,n) -> String:
	# Leave the later scene at the scales to explain the paperwork.
	if not g.chavisca and not g.coop and not g.stats.get("loli_albaran",false) and not g.stats.has("olivas") and not g.stats.has("ol_turno"):
		if g.si > g._idx("deliver") or g.paseos.stories._known(g.stats,"aceite"):
			return "loli_indicio"
	if not g.paseos.out(n):
		return "loli_turno"
	if arrived and activity in ["patos","cafe"]:
		return "loli_"+activity
	return "loli_calle"

func _pond_path(g) -> Array:
	var route: Array = [g.world.parque_patos.GATE]
	route.append_array(g.vecinos_patos.MAIN.slice(0,5))
	route.append_array([Vector2(-131,-1509),Vector2(-153,-1507),g.vecinos_patos.CIRCUIT[6]])
	return route

func _visit(g) -> String:
	if g.weekday == 4 and g.clock >= 19.5 and g.clock < 22.5 and g.tiendas_ropa != null:
		return "cafe"
	if g.weekday == 6 and g.clock >= 9 and g.clock < 19 and g.vecinos_patos != null:
		return "patos"
	return "barrio"

# Follow the bank in short stretches, stopping to watch the water.
func _watch_ducks(g,n) -> void:
	if n.p.distance_to(n.home) > 0.6:
		return
	if g.time >= _pause_until:
		_bank = 6 if _bank == 8 else 8
		_pause_until = g.time+randf_range(42,65)
	# The middle bend keeps the walk on the path rather than cutting across it.
	var path: Array = g.vecinos_patos.CIRCUIT
	if n.p.distance_to(path[_bank]) > 12:
		n.home = path[7]
	else:
		n.home = path[_bank]
	var water: Vector2 = g.world.parque_patos.LAKE-n.p
	n.h = atan2(water.x,water.y)

# A journey has a walk to the parked bike, a legal road route, and a final
# walk. The same paths also serve in reverse after a visit.
func _walk(points: Array) -> void:
	if not points.is_empty():
		_legs.append({"ride":false,"path":points})

func _plan(p,n,bike,kind: String,home: Vector2,market) -> void:
	var g = p.G
	_legs.clear()
	var leaving := _approach.duplicate() if arrived else []
	_approach.clear()
	if not leaving.is_empty():
		leaving.reverse()
		if n.p.distance_to(leaving.front()) < 2.5:
			leaving.pop_front()
		if activity == "patos" and n.p.y > g.vecinos_patos.CIRCUIT[7].y:
			leaving.push_front(g.vecinos_patos.CIRCUIT[7])
	var goal := home
	if kind == "cafe":
		goal = g.tiendas_ropa.shifts._table("loli","terraza")
	elif kind == "patos":
		_approach = _pond_path(g)
		goal = _approach.back()
	elif kind == "mercao":
		var spots: Array = market.unique_spots()
		var stall: Dictionary = market.stall("aceitunas")
		if spots.is_empty() or stall.is_empty():
			return
		goal = p.horarios.closest(spots,stall.p)
		# Walk past both fountains on the fairground promenade.
		var fair = g.world.ferial
		for point in [Vector2(191,489),Vector2(190,496),fair._axis(91),fair._axis(75),
				fair._axis(70)-Vector2(3.2,1.1),fair._axis(65),fair._axis(55),fair._axis(20),
				market.STREETS.W[0],goal]:
			_approach.append(point)
	var start: Vector2 = n.p
	var riding: bool = bike != null and not bike.taken and not g.coop
	if riding and (kind in ["patos","cafe","mercao"] or bike.spot().distance_to(bike.depot)>3):
		var bay: Vector2 = bike.bay(kind,g)
		var road: Array = bike.road_path(g,bike.spot(),bay)
		if not road.is_empty():
			leaving.append(bike.spot())
			_walk(leaving)
			_legs.append({"ride":true,"path":road})
			leaving = []
			start = bay
	if _approach.is_empty():
		if kind == "cafe":
			_approach = p.route(start,goal) if start.distance_to(goal) > 85 else [goal]
		else:
			if not leaving.is_empty():
				leaving.append_array(p.route(leaving.back(),home))
			elif start.distance_to(home)>8:
				leaving = p.route(start,home)
			else:
				leaving = [home]
	elif start.distance_to(_approach.front())>100:
		var path: Array = p.route(start,_approach.front())
		path.pop_back()
		leaving.append_array(path)
	_walk(leaving+_approach)

# Budget the entire outing before mounting, including the walk from the kerb.
func _fits(p,n,bike,end: float) -> bool:
	var h = p.horarios
	var start: Vector2 = n.p
	var duration := 0.0
	var pace: float = 1.55 if activity == "mercao" else p.ADULT
	for leg in _legs:
		duration += h._duration(start,leg.path,bike.CRUISE if leg.ride else pace)
		start = leg.path.back()
	return duration*1.1 + h.VISIT <= h.left(end)

func _travel(p,n,bike,end: float) -> bool:
	var h = p.horarios
	while not _legs.is_empty():
		var leg: Dictionary = _legs.front()
		var goal: Vector2 = leg.path.back()
		if leg.ride:
			if bike.taken:
				reset()
				return false
			bike.depart(n)
		elif activity == "mercao" or (activity == "barrio" and _legs.size()>1):
			# Brisk walk down the promenade while the market is still open.
			n.wspeed = 1.55
		var key := "loli_"+activity+str(_legs.size())
		var result: int = h.trip(n,key,goal,end,activity in ["volver","barrio"],Vector2.INF,leg.path)
		if result == h.WAIT:
			return false
		h.cancel(n)
		p.settle(n)
		if result == h.PLACE:
			p._put(n,goal)
		n.home = n.p
		n.still = true
		if leg.ride:
			bike.park(goal)
		n.wspeed = p.ADULT
		_legs.pop_front()
	return true

func tick(p,n,post: Vector2,working: bool) -> void:
	var g = p.G
	var h = p.horarios
	if not p.on or p._in_dialogue(n) or n.state in ["down","fly"]:
		return
	var bike = g.recadera.loli
	var market = g.eventos.get_event("mercao") if g.weekday == 1 and g.eventos != null else null
	var errand: bool = market != null and market.recao.keeps_home(n.id)
	if working or errand or p._wanted(n) or p._fetch.has(n.id):
		if p.out(n):
			if bike != null and bike.rider == n:
				bike.park(n.p)
			p.interrupt(n)
			h.cancel(n)
			n.still = false
			p.fetch(n,post)
		return
	if g.phase not in ["free","play"] or n.state not in ["idle","walk"] or p.corrillo_with(n):
		return
	if not p.out(n):
		if g.indoors or not p.take(n,post,true,true) or not p.out(n):
			return
	if g.eventos != null and g.eventos.keeper_at(n.id):
		if activity != "":
			h.clear(n.id)
			reset()
		return
	var home: Vector2 = p.walk_spot(n)
	var kind := _visit(g)
	var end := 24.0
	if market != null and g.clock >= 19.5 and market.calls(n.id):
		kind = "mercao"
		end = 23.0
	elif kind == "cafe":
		end = 22.5
	elif kind == "patos":
		end = 19.0
	elif g.weekday != 6 and (g.clock < 8 or (g.weekday < 5 and g.clock < 16)):
		end = 8.0 if g.clock < 8 else 16.0
		if h.return_due(n,home,end):
			kind = "volver"
	if activity != kind:
		h.cancel(n)
		if bike != null and bike.rider == n:
			bike.park(n.p)
		_plan(p,n,bike,kind,home,market)
		if _legs.is_empty():
			return
		activity = kind
		arrived = false
		if kind in ["patos","cafe","mercao"] and h._watched(n) and not _fits(p,n,bike,end):
			_legs.clear()
			_approach.clear()
			p.stroll(n,home,70.0)
	if not arrived:
		if _legs.is_empty() or not _travel(p,n,bike,end):
			return
		arrived = true
		if kind == "barrio":
			p.stroll(n,home,95.0)
		elif kind == "patos":
			_bank = 6
			_pause_until = g.time+42
	if kind == "patos":
		_watch_ducks(g,n)
	if kind == "cafe":
		for id in ["moda_aldonza","moda_amv"]:
			var other = g.named.get(id)
			if other != null and not other.away and other.p.distance_to(n.p) < 3.0:
				var dir: Vector2 = other.p-n.p
				n.h = atan2(dir.x,dir.y)
				break
	if bike != null and bike.taken and not g.indoors and n.visible and n.p.distance_squared_to(g.player.p)<81 and not n.is_barking() and not n.has_meta("loli_robo"):
		n.set_meta("loli_robo",true)
		n.bark(Loc.t("loli_sin_moto"),3.6)
	if kind in ["patos","cafe"] and not g.indoors and n.visible and not n.is_barking() and g.time >= _next_line and n.p.distance_squared_to(g.player.p)<81:
		n.bark(Loc.t("loli_murmura_"+kind).pick_random(),3.6)
		_next_line = g.time+randf_range(35,52)

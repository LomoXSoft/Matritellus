extends RefCounted
## The seated models belong to the card games. Outside, each regular has one
## persistent neighbour, including Facundo at Arturito's Saturday breakfast.
var G
var people := {}
var arrived := {}
var at_coffee := false
var waiting := false
var yarn := {}

func setup(game) -> void:
	G = game
	waiting = false
	people.clear()
	arrived.clear()
	yarn.clear()
	at_coffee = false
	var c = G.world.centro_dia
	if c==null: return
	for id in c.dentro.TABLE_LOOKS:
		var voice := "old_f" if id in ["asuncion","lola_tute"] else "old_m"
		var n = G._make_npc(id,c.dentro.TABLE_LOOKS[id].duplicate(),voice,c.WALK.front())
		n.lines_key = id+"_calle"
		n.still = true
		n.away = true
		n.hide()
		people[id] = n

# Keep the gifts from the crochet class on the same people outside.
func _dress(n) -> void:
	if n.id=="asuncion" or G.universidad==null: return
	var d = G.world.centro_dia.dentro
	var i: int = d.TABLE_SEATS.find_key(n.id)
	var colour := int(G.stats.get(d.GIFTS[i],-1)) if G.universidad.cold() else -1
	if colour==yarn.get(n.id,-1): return
	yarn[n.id] = colour
	var look: Dictionary = d.TABLE_LOOKS[n.id].duplicate()
	if colour>=0:
		look = preload("res://scripts/lana.gd").outfit(look,colour,d.GARMENTS[i])
	n.look_data = look
	n.set_look(look)

func _hide(n) -> void:
	var p = G.paseos
	p.interrupt(n)
	p.recall(n)
	p.horarios.clear(n.id)
	arrived.erase(n.id)
	n.away = true
	n.hide()

func entering(place) -> bool:
	if people.is_empty(): return false
	if place==G.world.centro_dia.dentro:
		for n in people.values():
			if not n.away or G.paseos.out(n): _hide(n)
		at_coffee = false
		return true
	if place==G.world.reencuentro.dentro and G.petanca.venue=="facundo":
		coffee(G.petanca.n.p,true)
	return false

func coffee(at: Vector2,fade := false) -> void:
	if people.is_empty() or at_coffee or G.inside_of==G.world.centro_dia.dentro: return
	var n = people.facundo
	if not fade and not n.away and (G.sees(n.p) or _busy(n)): return
	_hide(n)
	_dress(n)
	n.away = false
	n.show()
	n.still = true
	n.home = at+Vector2(-1.6,0)
	n.h = PI*0.5
	G.paseos._put(n,n.home)
	at_coffee = true

func end_coffee() -> void:
	if not at_coffee: return
	var n = people.facundo
	if _busy(n) or G.sees(n.p): return
	_hide(n)
	at_coffee = false

func _busy(n) -> bool:
	return G.paseos._in_dialogue(n) or G.paseos.corrillo_with(n) or n.state not in ["idle","walk"] or G.paseos._wanted(n)

# When Felipe finishes his game, give the couple a chance to chat before
# he sets off. Never borrow him from a game, an event or another errand.
func _couple() -> void:
	if G.perchos==null: return
	var p = G.paseos
	var him = G.perchos.n
	if not p.out(him) or p._fetch.has(him.id) or G.eventos.keeper_at(him.id):
		waiting = false
		return
	if _busy(him): return
	var her = people.asuncion
	if arrived.get(her.id)=="perchos" and p.out(her) and G.clock>=21 and G.clock<21.75 and him.p.distance_to(her.p)<2.6:
		if p.strolling(him):
			p.settle(him)
			him.still = true
			him.home = him.p
			him.h = atan2(her.p.x-him.p.x,her.p.y-him.p.y)
			waiting = true
	elif waiting:
		waiting = false
		p.stroll(him,p.walk_spot(him),p.SHOP_R)

func sync() -> void:
	if people.is_empty() or G.phase not in ["play","free"] or G.cine_lock: return
	var c = G.world.centro_dia
	if G.inside_of==c.dentro:
		entering(c.dentro)
		return
	var seated: bool = c.regular_hours(G.weekday,G.clock)
	for n in people.values():
		if n.id=="facundo":
			if G.petanca!=null and G.petanca.venue=="facundo" and not seated:
				coffee(G.petanca.n.p)
				continue
			end_coffee()
			if at_coffee: continue
		if _busy(n): continue
		var p = G.paseos
		if not p.on or seated or p._fetch.has(n.id):
			if p.out(n):
				p.horarios.cancel(n)
				p.fetch(n,p.walk_spot(n))
			if not p.out(n) and not n.away: _hide(n)
			continue
		if not p.out(n):
			# Start on Noria, where the street graph meets the garden path.
			var index: int = people.keys().find(n.id)
			p.take(n,c.WALK.front()+Vector2((index-1.5)*1.8,0),false)
			if not p.out(n): continue
			p._put(n,p.free_spot(n,n.p))
			arrived.erase(n.id)
		if G.eventos!=null and G.eventos.keeper_at(n.id):
			arrived.erase(n.id)
			continue
		_dress(n)
		_walk(n)
	_couple()

func _plan(id: String) -> Array:
	var h: float = G.clock
	if h>=20 and h<23.5:
		match id:
			"asuncion": return ["perchos",21.75] if h<21.75 else ["parque_perchos",23.5]
			"lola_tute": return ["square",23.5]
			_: return ["hermanos",23.5]
	if (h>=13.5 and h<16) or (G.weekday>=5 and h>=9 and h<16):
		match id:
			"asuncion": return ["bar",16.0]
			"lola_tute": return ["salud" if G.weekday in [0,2,4] else "bar",16.0]
			"facundo": return ["barrio" if G.weekday==5 else "bar",16.0]
			"raimundo": return ["park",16.0]
	return ["barrio",24.0]

func _target(kind: String,id: String,home: Vector2) -> Vector2:
	if kind in ["perchos","parque_perchos"] and G.perchos.raya!=Vector2.ZERO:
		var spot: Vector2 = G._pavement(G.perchos.spot_throw())
		return spot+Vector2(1.45,0)
	var zones: Dictionary = G.rondas.zones
	if kind=="hermanos":
		var front: Vector2 = G.paseos.horarios.closest(zones.bar,G.world.centro_dia.WALK.front())
		return front + Vector2(0.75 if id=="facundo" else -0.75,0)
	return G.paseos.horarios.closest(zones.get(kind,zones.park),home)

func _walk(n) -> void:
	var p = G.paseos
	var trips = p.horarios
	var home: Vector2 = p.walk_spot(n)
	var plan := _plan(n.id)
	var kind: String = plan[0]
	var until: float = plan[1]
	var opening := 10.0 if G.weekday<5 and G.clock<10 else (16.0 if G.clock<16 else -1.0)
	if opening>0 and trips.return_due(n,home,opening):
		kind = "volver"
		until = opening
	if arrived.get(n.id)==kind: return
	var local := kind in ["barrio","volver"]
	var to: Vector2 = home if local else trips.destination(n,kind,_target.bind(n.id,home))
	var result: int = trips.trip(n,kind,to,until,local,home if opening>0 else Vector2.INF,[],false,opening)
	if result==trips.WAIT: return
	p.settle(n)
	if result==trips.PLACE: p._put(n,p.free_spot(n,to))
	n.home = n.p
	n.still = true
	arrived[n.id] = kind
	if kind=="hermanos":
		n.home = to
		n.h = -PI/2 if n.id=="facundo" else PI/2
	elif kind=="perchos":
		n.home = to
		n.h = -PI/2
	elif kind!="volver":
		p.stroll(n,to,65.0)

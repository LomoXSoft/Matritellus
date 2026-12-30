extends RefCounted
## Outside the shop each clerk keeps the same actor. Add visits here as
## their weeks are written. Row: weekday, from, until, activity.
const WEEK := {
	"aldonza": [
		[0,8.0,10.0,"amigas"], [1,8.0,10.0,"mercao"],
		[2,20.5,22.0,"escaparates"], [3,14.0,17.0,"cafe"],
		[4,20.5,22.0,"terraza"], [5,18.0,20.0,"plaza"],
		[6,10.0,14.0,"misa"], [6,14.0,15.5,"aperitivo"]
	],
	"amv": [
		[0,7.0,10.0,"amigas"], [1,14.0,17.0,"mercao"],
		[3,8.0,10.0,"puente"], [4,21.0,22.5,"terraza"],
		[5,14.0,17.0,"plaza"], [6,10.0,13.0,"vuelta"],
		[6,16.0,20.0,"campo"]
	],
	"dario": [
		[0,21.0,23.5,"barrio"], [2,21.0,23.5,"barrio"], [4,21.0,23.5,"barrio"],
		[6,8.5,14.0,"barberos"]
	],
	"tinf_barberia": [
		[1,20.5,23.0,"plaza"], [3,20.5,23.0,"plaza"], [5,18.0,20.5,"plaza"],
		[6,10.5,14.0,"barberos"]
	],
	"pelu": [
		[1,21.0,23.5,"barrio"], [3,21.0,23.5,"barrio"], [5,21.0,23.5,"barrio"],
		[6,11.0,14.0,"plaza"]
	],
	# Guests at the table, with their own shop hours taking precedence.
	"disfraces": [[0,8.0,10.0,"amigas"]],
	"koketa": [[3,14.0,17.0,"cafe"]]
}

var G
var activity := {}
var arrived := {}
const Bridge = preload("res://scripts/puente.gd")
const CYCLING := ["mercao","puente","terraza","vuelta","campo"]
var _next_line := {}
var _line := {}

func _bike(n):
	return G.recadera.ana if n.id == "moda_amv" else null

func _stall(id: String) -> Dictionary:
	return G.eventos.get_event("mercao").stall("merceria" if id == "amv" else "ropa_m")

func _murmur(id: String, n) -> void:
	if id not in ["aldonza","amv"] or G.indoors or n.p.distance_to(G.player.p) >= 10.0 or G.time < _next_line.get(id,0.0):
		return
	var words: Array = Loc.t("ana_paseo" if id == "amv" else "aldonza_paseo")
	var index: int = _line.get(id,0)
	var bike = _bike(n)
	var text: String = words[index % words.size()]
	if bike != null and bike.taken and index % 4 == 0:
		text = Loc.t("ana_sin_bici")
	n.bark(text,3.5)
	_line[id] = index+1
	_next_line[id] = G.time + randf_range(24.0,42.0)


func _visit(id: String) -> Array:
	for row in WEEK.get(id, []):
		if G.weekday == row[0] and G.clock >= row[1] and G.clock < row[2]:
			return row
	return []

func _table(id: String, kind: String) -> Vector2:
	var square := MapData.poi("Plaza del Ayuntamiento")
	var ref_pos: Vector2 = G.world.aldonza.door if kind in ["amigas","cafe"] else square
	var point := square
	var along := Vector2.RIGHT
	var best := INF
	for table in G.props.terrazas:
		if table is Dictionary and table.has("u") and not table.has("folk") and table.p.distance_squared_to(ref_pos) < best:
			best = table.p.distance_squared_to(ref_pos)
			point = table.p
			along = table.u
	# Meet on the pavement side of the same table, clear of the chairs.
	var side := Vector2(-along.y,along.x)
	if MapData.road_edge_dist(point - side * 1.85) > MapData.road_edge_dist(point + side * 1.85):
		side = -side
	var offset := 0.0
	if kind == "amigas":
		offset = {"aldonza":0.0,"amv":-1.25,"disfraces":1.25}[id]
	elif kind == "cafe":
		offset = -0.75 if id == "aldonza" else 0.75
	elif kind == "terraza":
		offset = {"amv":1.45,"loli":-1.35}.get(id,0.0)
	return point + side * 1.85 + along * offset

func _destination(id: String, kind: String) -> Vector2:
	match kind:
		"barberos":
			# Along the open side of the terrace, clear of the lamp and bin.
			return G.world.plaza.spot(-6.3,54.1 if id == "dario" else 55.6)
		"barrio":
			return G._pavement(G.world.get(id).dentro.out_spawn)
		"mercao":
			var market = G.eventos.get_event("mercao")
			var spots: Array = market.unique_spots()
			if spots.is_empty():
				return Vector2.INF
			var target := _stall(id)
			if target.is_empty():
				return spots.front()
			return G.paseos.horarios.closest(spots, target.p)
		"puente","vuelta":
			return Bridge.AT + Vector2(-Bridge.ALONG.y,Bridge.ALONG.x) * (8.0 if kind == "puente" else 15.0)
		"campo":
			return G.world.camponuevo.dentro.out_spawn
		"escaparates":
			return G.world.koketa.dentro.out_spawn
		"plaza":
			return G.rondas.zones.square.front()
		_:
			return _table(id,kind)

func _return(n, room, working: bool) -> void:
	var P = G.paseos
	if activity.has(n.id):
		activity.erase(n.id)
		arrived.erase(n.id)
		P.horarios.cancel(n)
	if P.out(n):
		# Never leave a customer alone in a shop, even across a time jump.
		if G.inside_of == room or not P.on:
			P.release(n)
		else:
			var bike = _bike(n)
			if bike != null and bike.on_trip and bike.rider == null and not bike.taken and n.p.distance_to(Vector2(bike.position.x,bike.position.z)) < 2.0:
				bike.depart(n)
			n.still = false
			P.fetch(n, room.out_spawn)
			if P.out(n):
				return
	if n.away == working:
		n.away = not working
		n.visible = working

func tick(id: String, n, room) -> void:
	var P = G.paseos
	var H = P.horarios
	var working: bool = room.open or G.inside_of == room
	var visit := _visit(id) if P.on and G.phase in ["play","free"] else []
	# Between their weekly appointments the stylists stay in the neighbourhood.
	if visit.is_empty() and not working and P.on and G.phase in ["play","free"] and id in ["dario","tinf_barberia","pelu"]:
		visit = [G.weekday,0.0,24.0,"barrio"]
	if G.phase not in ["play","free"] and P.out(n) and not working:
		return # menus, dialogue, cutscenes
	if working or visit.is_empty() or P._wanted(n) or P._fetch.has(n.id):
		_return(n,room,working)
		return
	if P.corrillo_with(n) or P._in_dialogue(n) or n.state not in ["idle","walk"]:
		return
	var kind: String = visit[3]
	var end: float = visit[2]
	var door: Vector2 = room.out_spawn
	var bike = _bike(n)
	var cycling: bool = bike != null and kind in CYCLING and not bike.taken
	if kind == "mercao":
		var market = G.eventos.get_event("mercao")
		if market == null or not market.calls(n.id):
			_return(n,room,false)
			return
	# Only the outward walk and time at the destination have to fit.
	# At opening, walk home while watched or return during the door fade.
	if not P.out(n):
		n.away = true
		n.visible = false
		if cycling and G.watching_spawn(Vector2(bike.bay.origin.x,bike.bay.origin.z)):
			return
		P.take(n,door)
		if not P.out(n):
			return
	if activity.get(n.id) != kind:
		activity[n.id] = kind
		arrived.erase(n.id)
		H.clear(n.id)
		if kind == "misa":
			return
		P.settle(n)
		if kind == "barberos":
			# Walk briskly across town to meet for coffee. P.release restores the shop pace.
			n.wspeed = 1.75
		n.home = n.p
		n.still = true
	if kind == "misa" or G.eventos.keeper_at(n.id):
		return # the congregation handles the door, pew and exit
	if not arrived.has(n.id):
		var trip: Dictionary = H.trips.get(n.id,{})
		var to: Vector2 = trip.to if trip.get("key") == kind else _destination(id,kind)
		if not to.is_finite():
			return
		if cycling:
			bike.depart(n)
		var via := []
		if cycling and kind in ["puente","vuelta"] and trip.is_empty():
			if kind == "vuelta":
				via = P.route(n.p,G.rondas.zones.square.front())
			var across := Vector2(-Bridge.ALONG.y,Bridge.ALONG.x)
			via = P.route(n.p,Bridge.AT-across*6.0,via)
			via.append_array([Bridge.AT,Bridge.AT+across*6.0,to])
		var move: int = H.trip(n,kind,to,end,kind=="barrio",Vector2.INF,via)
		if move == H.WAIT and bike != null and H.trips.get(n.id,{}).get("mode") == "skip":
			# There isn't time to walk there after losing the bike.
			H.cancel(n)
			bike.park()
			arrived[n.id] = "barrio"
			P.stroll(n,n.p,55.0)
			return
		if move == H.WAIT:
			return
		P.settle(n)
		if move == H.PLACE:
			P._put(n,to)
		if cycling:
			bike.park()
		n.home = to
		n.still = true
		arrived[n.id] = kind
		if kind in ["plaza","escaparates","barrio"]:
			P.stroll(n,to,65.0)
		if kind == "mercao":
			var stall := _stall(id)
			if not stall.is_empty():
				_face(n,stall.p)
	if kind == "barberos":
		var colleague = G.tiendas_ropa.clerks.get("tinf_barberia" if id == "dario" else "dario")
		if colleague != null and arrived.get(colleague.id) == kind and n.p.distance_to(colleague.p) < 4.0:
			_face(n,colleague.p)
			_face(colleague,n.p)
	if kind in ["amigas","cafe"]:
		var other = G.named.get("moda_aldonza" if id != "aldonza" else ("moda_koketa" if kind == "cafe" else "moda_amv"))
		if other != null and arrived.get(other.id) == kind and n.p.distance_to(other.p) < 4.0:
			_face(n,other.p)
			if kind == "cafe" or id == "amv":
				_face(other,n.p)
	if kind == "terraza" and id == "amv" and arrived.get("moda_aldonza") == kind:
		var friend = G.named.moda_aldonza
		if n.p.distance_to(friend.p) < 3.0:
			_face(n,friend.p)
			_face(friend,n.p)
	_murmur(id,n)

func _face(n, target: Vector2) -> void:
	var dir: Vector2 = target - n.p
	n.h = atan2(dir.x,dir.y)

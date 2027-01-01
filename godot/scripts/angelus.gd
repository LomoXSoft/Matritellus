## One digression on Ángelus's normal walk. The club, missions and conversations take precedence.
extends RefCounted

const Seats = preload("res://scripts/asientos.gd")
const Parts = preload("res://scripts/parts.gd")
const PLAN := [
	["patos", 12.0, 15.0], ["plaza", 15.0, 18.0], ["cementerio", 11.0, 14.0],
	["paseo", 19.0, 22.0], ["estacion", 16.0, 19.0],
	["caridad", 17.5, 20.5], ["cerro", 18.0, 21.0]
]

var G
var n
var activity := ""
var destination := Vector2.ZERO
var facing := Vector2.ZERO
var seat_height := 0.0
var _day := -1
var _arrived := false
var _aisle: Array = []
var _approach: Array = []
var _check := 0.0
var _elapsed := 0.0
var _remark := ""
var _silence := 3.0
var _invited := false
var _next := {}
var _posing := false
var _bottle: Node3D
var questions
var drinks

func _init(game, actor) -> void:
	G = game
	n = actor
	questions = preload("res://scripts/grandes_preguntas.gd").new(game,actor)
	drinks = preload("res://scripts/litrona_angelus.gd").new(game)

func _find(kind: String) -> bool:
	match kind:
		"patos":
			destination = Vector2(-178.6,-1487.2)
			facing = G.vecinos_patos.lake.center
		"plaza":
			for q in [Vector2(26.6,31),Vector2(27.2,22),Vector2(24.4,35.4)]:
				var center: Vector2 = G.world.plaza.spot(q.x,q.y)
				for s in Seats.list:
					if center.distance_to(s.c)>0.2 or not _free(s.c): continue
					destination = s.c
					facing = destination + s.f
					seat_height = s.y
					return true
			return false
		"cementerio":
			var graves: Array = G.luto.spots()
			if graves.is_empty(): return false
			destination = graves[posmod(_day,graves.size())]
			var l = G.luto
			facing = destination + l.cm.map_at(0,1) - l.cm.map_at(0,0)
			# The cemetery paths are separate from the street graph. Join them at the open arch.
			var cell: Vector2i = l._nearest(destination)
			_aisle = [l.cm.gate_in,l.cm.gate_out]
			for corner in l._route(Vector2i(0,4),cell):
				_aisle.append(l._node(corner.x,corner.y))
			_aisle.append(l.cm.map_at(l.lanes_u[cell.x],l._uv(destination).y))
		"estacion":
			var st = G.world.estacion
			# The platforms are north of the ticket office. Bay zero is empty in both states.
			destination = st.map_at(12.2,6.45)
			_aisle = [st.map_at(2.7,-5.0),st.map_at(4.0,1.0),st.map_at(5.5,5.0)]
			facing = st.map_at(12.2,0.0)
			if st.restored and not st.coaches.is_empty():
				facing = st.coaches[0].mid
			elif not st.restored and st.wreck.has("mid"):
				facing = st.wreck.mid
		"caridad":
			# From the avenue, through the gap in the south-west wall, west of the circular basin.
			var park = G.world.caridad
			destination = park.spot(-18.75,0.65)
			facing = park.spot(park.FOUNTAIN.x,park.FOUNTAIN.y)
			_aisle = [park.spot(-33.7,15.0),park.spot(-32.2,14.4),park.spot(-25.0,10.2),
				park.spot(-19.1,7.5),park.spot(-19.3,3.8)]
		"cerro":
			# Use the south-west flight to reach the raised square, clear of the benches.
			var park = G.world.sebastian
			var path := Vector2.from_angle(deg_to_rad(141.0))
			var at: Vector2 = park.SQ+Vector2.from_angle(deg_to_rad(120.0))*6.7
			destination = park.spot(at.x,at.y)
			facing = park.plaza
			for r in [14.0,11.3,9.5,7.3]:
				var q: Vector2 = park.SQ+path*r
				_aisle.append(park.spot(q.x,q.y))
		"paseo":
			var park = G.world.paseo
			destination = park.spot(65,park.vc(65)+1.4)
			facing = park.spot(72,park.vc(72))
	if not _aisle.is_empty():
		_approach = G.paseos.route(n.p,_aisle.front())+_aisle.slice(1)+[destination]
	return true

func _free(center: Vector2) -> bool:
	return (G.sitting.is_empty() or center.distance_to(G.sitting.p)>1.1) and not Seats._taken(center,G,n)

func reset() -> void:
	drinks.reset()
	questions.stop()
	_finish()
	_day = -1
	_check = 0.0
	_silence = 3.0

func _finish() -> void:
	interrupt()
	if activity!="":
		var p = G.paseos
		var h = p.horarios
		if h.trips.get(n.id,{}).get("key")=="angelus_"+activity:
			h.cancel(n)
		if p.out(n) and not n.away and not n.walker and not G.eventos.keeper_at(n.id) and n.state in ["idle","walk"]:
			if _arrived and activity=="plaza" and n.p.distance_to(destination)<0.4:
				p._put(n,destination+0.9*(facing-destination))
			n.home = n.p
			n.still = false
			if not _aisle.is_empty() and _arrived:
				var gate: Vector2 = _aisle.front()
				_aisle.reverse()
				p.walk_to(n,gate,_aisle)
				n.beat = p.beat_near(gate,2.0*p.SHOP_R)
			elif not p.stroll(n,n.p,p.SHOP_R):
				p.stroll(n,n.p,2.0*p.SHOP_R)
	if n.has_meta("whole_bench"): n.remove_meta("whole_bench")
	_aisle = []
	_approach = []
	activity = ""
	_arrived = false

func _schedule(club) -> void:
	var p = G.paseos
	# Shift the starting point each week so the same place is not tied to Sundays, etc.
	var week := floori(float(G.day_n)/PLAN.size())
	var slot: Array = PLAN[posmod(G.day_n+2*week,PLAN.size())]
	var busy: bool = p._in_dialogue(n) or p.corrillo_with(n)
	if busy: return
	if club.on or n.away or not p.on or not p.out(n) or n.state not in ["idle","walk"] or p._wanted(n) or G.eventos.keeper_at(n.id) \
			or G.clock<slot[1] or G.clock>=slot[2] or _day!=G.day_n:
		if activity!="": _finish()
		if _day!=G.day_n: _day = G.day_n
		return
	if activity=="":
		if not _find(slot[0]): return
		activity = slot[0]
	if _arrived:
		if n.p.distance_to(destination)>0.5 or n.walker:
			_finish()
		return
	if activity=="plaza" and not _free(destination):
		_finish()
		return
	var h = p.horarios
	var result: int = h.trip(n,"angelus_"+activity,destination,slot[2],false,Vector2.INF,_approach)
	if result==h.WAIT: return
	# Finish the visible approach on foot, including the last two metres beyond the street graph.
	if result==h.HERE and n.p.distance_to(destination)>0.8:
		if not n.walker or n.wpts.is_empty() or n.wpts.back()!=destination:
			n.still = false
			p.walk_to(n,destination,[destination])
		return
	p.stand_at(n,destination)
	n.still = true
	n.h = atan2(facing.x-destination.x,facing.y-destination.y)
	n.sync()
	_arrived = true
	_invited = false
	if activity=="plaza": n.set_meta("whole_bench",true)
	_elapsed = 0.0
	_silence = 1.8

func tick(dt: float, club) -> void:
	if drinks.active:
		drinks.animate(dt)
		return
	if drinks.offering():
		# Leave the seated speaker and the bottle on the clear side of the shot.
		G.hud.answers_left = G._talk_side>0.0
		_invited = true
		_elapsed += dt
		return
	_check -= dt
	if _check<=0.0:
		_check = 0.35
		_schedule(club)
	if _remark!="" and not n.is_barking(): _remark = ""
	if n.away or not n.visible or n.state not in ["idle","walk"] or G.paseos._in_dialogue(n) or G.paseos.corrillo_with(n):
		interrupt()
		return
	_elapsed += dt
	if G.dlg!=null or G.indoors!=club._down or n.p.distance_squared_to(G.player.p)>144: return
	_silence -= dt
	if n.is_barking() or n.wave_left>0 or n.phone: return
	# A passing invitation, once per stop. Never pull the player into a menu.
	if not _invited and _arrived and n.p.distance_squared_to(G.player.p)<25.0 and drinks.can_offer(activity):
		_invited = true
		_remark = next_line("lit_call",Loc.t("lit_call"))
		n.bark(_remark,3.8)
		_silence = 16.0
		return
	if _silence>0: return
	var place: String = "kueva" if club._down else (_stop() if _arrived else "calle")
	var key := "angelus_piensas_"+place
	_remark = next_line(key,Loc.t(key))
	n.bark(_remark,4.0)
	_silence = randf_range(19.0,29.0)

func _stop() -> String:
	if activity=="estacion" and not G.world.estacion.restored: return "ruina"
	return activity

func chat_key(fallback: String) -> String:
	return "angelus_charla_"+_stop() if _arrived else fallback

# Independent cycles for each place and for murmurs vs. face-to-face conversations.
# Only keep indices, so a change of language takes effect on the next line.
func next_line(key: String,lines: Array) -> Variant:
	if not _next.has(key): _next[key] = randi_range(0,lines.size()-1)
	var i: int = _next[key] % lines.size()
	_next[key] = (i+1)%lines.size()
	return lines[i]

func _litrona() -> Node3D:
	var b := Node3D.new()
	b.name = "Litrona"
	for row in [[0x64361b,0.01,0.095,0.35],[0x734220,0.22,0.045,0.16],
			[0xe9ca74,0.013,0.097,0.155],[0xbf462c,0.016,0.099,0.077],
			[0xe6b34d,0.258,0.047,0.04],[0x44291d,0.306,0.05,0.026]]:
		b.add_child(Parts.part("cyl",row[0],Vector3(0,row[1],0),Vector3(row[2],row[3],row[2])))
	b.add_child(Parts.part("ball",0x64361b,Vector3(0,0.17,0),Vector3(0.095,0.065,0.095)))
	n.inner.add_child(b)
	return b

func interrupt() -> void:
	if _remark!="":
		if n.is_barking() and n._label.text==_remark: n.tick_bark(30.0)
		_remark = ""
	if not _posing: return
	_posing = false
	if is_instance_valid(_bottle): _bottle.hide()
	n.neck.transform = Transform3D.IDENTITY
	n._fl.rotation.x = 0.0
	n._fr.rotation.x = 0.0
	if n.state in ["idle","walk","busy"]:
		n.anim(false,0.0,0.0)
		n.inner.transform = Transform3D.IDENTITY

func _look(pitch: float, turn: float) -> void:
	var basis := Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,pitch)
	var pivot := Vector3.UP*1.14
	n.neck.transform = Transform3D(basis,pivot-basis*pivot)

func sit(actor) -> void:
	# The park's earthen surface is drawn 5 cm above the terrain.
	actor.inner.position.y = -0.18-actor.vis.position.y if activity=="caridad" else -0.23
	for shoe in [actor._fl,actor._fr]:
		shoe.position = Vector3(float(shoe.get_meta("x0",shoe.position.x)),0.36,0.43)
		shoe.rotation.x = -0.62

func _seated(t: float,offer: bool) -> void:
	_posing = true
	if not is_instance_valid(_bottle): _bottle = _litrona()
	_bottle.show()
	sit(n)
	var sip := 0.0 if offer else smoothstep(0.72,0.98,sin(t*0.72))
	var drift := sin(t*0.68)
	_look(-0.16 if offer else -0.19*sip+0.055*drift,0.0 if offer else 0.3*drift*(1.0-sip))
	n._hl.position = Vector3(-0.39,0.37,0.08)
	_bottle.position = Vector3(0.38,0.67+0.025*drift,0.52) if offer else Vector3(0.41,0.48,0.34).lerp(Vector3(0.04,1.06,0.66),sip)
	_bottle.rotation = Vector3(-0.08-1.11*sip,0,0)
	n._hr.position = _bottle.position+Vector3(0.115,0,0.008)

## Applied after the normal idle and gaze, never over a conversation or a fall.
func pose(downstairs: bool) -> void:
	if drinks.active: return
	if drinks.offering():
		_seated(_elapsed,true)
		return
	if questions.thinking(self): return
	if not (_arrived or downstairs) or n.state!="idle" or n.away or n.wave_left>0 or n.phone \
			or G.paseos._in_dialogue(n) or G.paseos.corrillo_with(n):
		if _posing: interrupt()
		return
	_posing = true
	var t := _elapsed
	var drift := sin(t*0.68)
	var think := smoothstep(-0.45,0.35,sin(t*0.86))
	var dir: Vector2 = facing-destination
	var place := "kueva" if downstairs else activity
	if not downstairs:
		if place=="plaza": dir = dir.orthogonal()
		n.h = atan2(dir.x,dir.y)
	match place:
		"plaza":
			var lie := smoothstep(0.0,0.85,t)
			var tilt := Basis(Vector3.RIGHT,-1.40*lie)
			var hip := Vector3(0,0.38,0)
			n.inner.transform = Transform3D(tilt,hip+Vector3(-0.25,seat_height+0.29-n.vis.position.y-hip.y,0.54)*lie-tilt*hip)
			_look(-0.09*lie,drift*0.26)
			n._hl.position = Vector3(-0.43,1.17,-0.25)
			n._hr.position = Vector3(0.08,0.61,0.39+0.012*sin(t*2.4))
		"paseo","caridad","cerro":
			_seated(t,false)
		"patos":
			var pond = G.vecinos_patos.lake
			var turn := 0.0
			if not pond.birds.is_empty():
				var bird: Vector3 = pond.birds[0].global_position
				turn = angle_difference(n.h,atan2(bird.x-n.p.x,bird.z-n.p.y))
			_look(0.21+0.07*drift,clampf(turn,-0.85,0.85))
			n._hr.position = Vector3(0.28,0.79,0.34)
		"cementerio":
			_look(0.33+0.045*drift,0.16*sin(t*2.1))
			# Counts years on his fingers, loses track and starts again.
			n._hl.position = Vector3(-0.13,0.73,0.42)
			n._hr.position = Vector3(0.13+0.06*drift,0.82+0.076*sin(t*5.1),0.44)
		"estacion":
			_look(0.32*think,0.48*drift)
			n._hl.position = Vector3(-0.43,0.62,0).lerp(Vector3(-0.16,0.82,0.44),think)
		"kueva":
			_look(-0.11+0.08*drift,0.3*drift)
			n._hr.position = Vector3(0.39,0.64,0.11).lerp(Vector3(0.11,0.92,0.31),think)

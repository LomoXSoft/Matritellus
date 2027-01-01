extends RefCounted
## Juani's everyday superstitions. The story still owns the hunt and its camera.
const Parts = preload("res://scripts/parts.gd")
const DURATION := 4.1
const TOPICS := {"misa":"iglesia","paca":"plaza","parada":"cementerio","vuelta":"calle"}
var G
var n
var action := ""
var _time := 0.0
var _line := ""
var _beads: Node3D
var _turns := {}
var _visit := 0
var _murmur := 0
var _last_sign := ""
var _sign_until := 0.0

func setup(game,actor) -> void:
	G = game
	n = actor

func reset() -> void:
	interrupt()
	_turns.clear()
	_visit = 0
	_murmur = 0
	_last_sign = ""
	_sign_until = 0.0

func _pick(key: String) -> Variant:
	var pool: Array = Loc.t(key)
	if not _turns.has(key): _turns[key] = randi_range(0,pool.size()-1)
	var i: int = _turns[key] % pool.size()
	_turns[key] = i+1
	return pool[i]

func _place(venue: String) -> String:
	if G.paseos.horarios.walking(n) or venue=="casa": return "calle"
	return TOPICS.get(venue,venue)

func chat(key: String,venue: String) -> Array:
	# Ask her straight away about the thing she just heard or saw.
	if _last_sign!="" and G.time<_sign_until:
		var index: int = _turns["ju_mira_"+_last_sign]-1
		var sign_key := "ju_cuenta_"+_last_sign
		_last_sign = ""
		_turns[sign_key] = index
		return _pick(sign_key)
	var topic := _place(venue)
	var turn := _visit % 6
	_visit += 1
	if turn==1 and G.stats.has("ju_cree") and G.juani.done():
		return _pick("ju_cuenta_cree" if G.stats.ju_cree else "ju_cuenta_cuentos")
	if turn==3 and G.folk.amistad.level(n.id)>0:
		return _pick("ju_cuenta_ramon" if G.folk.amistad.level(n.id)>=3 else "ju_cuenta_amiga")
	# The original pre-mission conversation is set among the graves.
	if turn==4 and (key=="juani_despues" or topic=="cementerio"):
		return _pick(key)
	if turn==0 or turn==3:
		return _pick("ju_cuenta_"+topic)
	if G.juani.night() and turn!=2:
		return _pick("ju_cuenta_noche")
	return _pick("ju_cuenta_pueblo")

func ready() -> bool:
	if not is_instance_valid(n) or G.player==null or n.away or not n.is_visible_in_tree() or n.state not in ["idle","walk"]: return false
	if n.p.distance_squared_to(G.player.p)>11*11 or n.phone or n.guard or n.wave_left>0 or n.hand_at!=null: return false
	if G.phase not in ["play","free"] or G.escenas.on or G.cine_lock or G.dlg!=null or G._ask!=null: return false
	if G.phone_call!=null and G.phone_call.get("on",false): return false
	if G.juani.hunting() or G.paseos._in_dialogue(n) or G.paseos.corrillo_with(n) or G.paseos.horarios.walking(n): return false
	if G.eventos.keeper_at(n.id) or G.juani.checkout.turn!=0: return false
	return not n.still or n.p.distance_squared_to(n.home)<=0.36

func mutter(venue: String,free: bool,night: bool) -> void:
	var place := _place(venue)
	var topic := place
	var gesture := "escucha"
	var line := ""
	_murmur += 1
	if free and G.camara!=null and G.camara.on:
		topic = "camara"
		gesture = "susto"
	elif night and _murmur%2==1:
		topic = "noche"
		gesture = "susto"
	elif place in ["iglesia","cementerio"]:
		if _murmur%3==0:
			line = _pick("juani_rezo")
			gesture = "rezo"
		elif _murmur%3==1:
			gesture = "cruz"
	elif place=="caridad":
		gesture = "cruz" if _murmur%2==0 else "escucha"
	elif place=="plaza" and _murmur%3==0:
		gesture = "susto"
	if line=="": line = _pick("ju_mira_"+topic)
	# Only sights with a matching anecdote invite a follow-up.
	_last_sign = topic if topic in ["camara","noche","caridad","plaza"] else ""
	_sign_until = G.time+11.0
	_time = 0.0
	_line = line
	n.bark(line,DURATION)
	# During a stroll only the voice is borrowed. Never stop a route or a service.
	if n.still and not n.walker and not G.indoors:
		action = gesture

func interrupt() -> void:
	if _line!="" and is_instance_valid(n) and n.is_barking() and n._label!=null and n._label.text==_line:
		n.tick_bark(30.0)
	_line = ""
	if action=="": return
	action = ""
	if is_instance_valid(_beads): _beads.hide()
	if is_instance_valid(n) and is_instance_valid(n.neck):
		n.neck.transform = Transform3D.IDENTITY
		if n.state in ["idle","walk","busy"] and n.hand_at==null and not n.guard and not n.phone:
			n.anim(false,0.0,0.0)

func tick(dt: float) -> void:
	if _line=="": return
	_time += dt
	if _time>=DURATION or not ready() or not n.is_barking() or n._label.text!=_line:
		interrupt()

# Built only when a nearby player sees a rosary. The cross and beads swing together.
func _rosary() -> Node3D:
	if is_instance_valid(_beads): return _beads
	_beads = Node3D.new()
	_beads.name = "rosario"
	n.inner.add_child(_beads)
	for i in 13:
		var a := PI*i/12.0
		var point := Vector3(-0.109*cos(a),-0.207*sin(a),0)
		_beads.add_child(Parts.part("ball",0x964527 if i%3 else 0xffc463,point,Vector3.ONE*0.026))
	_beads.add_child(Parts.part("box",0xf4ddaf,Vector3(0,-0.296,0),Vector3(0.037,0.16,0.03)))
	_beads.add_child(Parts.part("box",0xf4ddaf,Vector3(0,-0.265,0),Vector3(0.12,0.037,0.03)))
	Parts.merge_under(_beads)
	return _beads

# Called after the normal animation and head tracking. Local +Z faces the street.
func pose() -> void:
	if action=="": return
	if n.state not in ["idle","walk"] or n.phone or n.hand_at!=null or n.wave_left>0:
		interrupt()
		return
	var t := _time
	var ease := smoothstep(0.0,0.42,t)*smoothstep(0.0,0.54,DURATION-t)
	var left := Vector3(-0.31,0.75,0.51)
	var right := Vector3(0.31,0.75,0.51)
	var pitch := 0.0
	var turn := 0.0
	match action:
		"rezo":
			var bob := 0.018*sin(t*5.2)
			left = Vector3(-0.12,0.93+bob,0.56)
			right = Vector3(0.12,0.93+bob,0.56)
			var beads := _rosary()
			beads.visible = ease>0.76
			beads.position = (left+right)*0.5+Vector3.BACK*0.078
			beads.rotation.z = 0.10*sin(t*4.4)
			pitch = 0.22+0.07*sin(t*3.0)
		"cruz":
			# Forehead, chest, then both shoulders, clear of the cat-eye glasses.
			left = Vector3(-0.10,1.94,0.78)
			left = left.lerp(Vector3(0,0.77,0.64),smoothstep(0.57,1.06,t))
			left = left.lerp(Vector3(0.29,1.03,0.60),smoothstep(1.34,1.75,t))
			left = left.lerp(Vector3(-0.36,1.03,0.60),smoothstep(2.06,2.50,t))
			left = left.lerp(Vector3(-0.11,0.94,0.56),smoothstep(2.87,3.35,t))
			pitch = 0.17*sin(t*2.7)
		"escucha":
			turn = -0.57+0.99*smoothstep(1.6,2.15,t)
			right = Vector3(0.635,1.35,0.10).rotated(Vector3.UP,turn*ease)
			pitch = -0.07
		"susto":
			var jump := sin(PI*smoothstep(0.24,1.03,t))
			pitch = -0.13-0.28*jump
			turn = sin(t*5.0)*0.24
			left = Vector3(-0.53,1.10+0.34*jump,0.50)
			right = Vector3(0.13,0.88,0.54)
	n._hl.position = n._hl.position.lerp(left,ease)
	n._hr.position = n._hr.position.lerp(right,ease)
	var head := Basis(Vector3.UP,turn*ease)*Basis(Vector3.RIGHT,pitch*ease)
	var pivot := Vector3.UP*1.14
	n.neck.transform = Transform3D(head,pivot-head*pivot)

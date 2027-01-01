extends RefCounted
## A shared bottle on Ángelus's actual afternoon stop. The short film uses
## the dialogue advances as cuts, so reading slowly never costs more time.
const HOURS := 3
const SITES := ["paseo","caridad","cerro"]

var G
var active := false
var _before := ""
var _clock_held := false
var _ui := false
var _shown := false
var _guest
var _front: Vector2
var _side: Vector2
var _place := ""
var _topic := 0
var _time := 0.0
var _pass := 0.0
var _sip := 0.0
var _sip_time := 0.0

func _init(game):
	G = game

func offering() -> bool:
	return G._ask!=null and G._ask.get("litrona",false)

func can_offer(place: String) -> bool:
	if active or place not in SITES or G.phase not in ["free","play"] or G.indoors or G.cine_lock: return false
	if G.coop or G.in_car!=null or G.recadera.riding or G.dlg!=null or G._ask!=null: return false
	var a = G.fiesta.pensador
	if not a._arrived or a.activity!=place or a.n.away or a.n.state!="idle" or a.n.phone: return false
	return G.side==null and not G.in_mission() and G.phone_call==null and G.comida.faint==null \
		and not G.police.chasing and G.police.heat<=0 and G.firmas==null

func start(previous: String,place: String) -> void:
	var a = G.fiesta.pensador
	# The club can open while the player is still reading the choices.
	if not a._arrived or a.activity!=place or a.n.away:
		a.questions._leave(previous)
		return
	_before = previous
	_place = place
	_clock_held = G.clock_hold
	_ui = G.hud.play_ui.visible
	_shown = G.player.visible
	active = true
	_time = 0.0
	_pass = 0.0
	_sip = 0.0
	_sip_time = 0.0
	G.clock_hold = true
	G.escenas.hold()
	G.hud.set_prompt("")
	G.hud.play_ui.hide()
	G.escenas.fade(1.0,0.27,_join)

func _join() -> void:
	if not active: return
	var a = G.fiesta.pensador
	var n = a.n
	G.player.hide()
	_front = (a.facing-a.destination).normalized()
	_side = Vector2(_front.y,-_front.x)
	n.h = atan2(_front.x,_front.y)+0.34
	n.state = "busy"
	n.scene_idle = true
	n.tick_bark(30.0)
	n.sync()
	a._seated(0.0,true)
	# A seated double leaves the player's collision body at the approach
	# point and keeps their clothes, proportions and headgear.
	_guest = G.escenas.extra(G.player.look,"adult_m",n.p+_side*1.38,n.h-0.8)
	_guest.state = "busy"
	_guest.scene_idle = true
	_guest.prepare_appearance()
	animate(0.0)
	var pool: Array = Loc.t("lit_talk_"+_place)
	_topic = int(G.stats.get("angelus_litronas",{}).get(_place,0))%pool.size()
	var shots := [
		_shot(-0.74,4.35,1.67,0.69,0.72,0.24),
		_shot(2.45,2.52,1.44,0.38,0.77,-0.20),
		_shot(-0.65,2.60,1.22,1.24,0.84,0.16),
		_shot(0.45,1.94,1.15,0.08,1.01,0.14),
		_shot(0.35,-3.85,1.70,0.69,1.30,0.38)]
	G.escenas.talk(n.shown_name(),pool[_topic],n.voice,shots,_leave)
	G.escenas.fade(0.0,0.40)

func _point(x: float,z: float,y: float) -> Vector3:
	var root: Vector3 = G.fiesta.angelus.global_position
	var d := _side*x+_front*z
	return root+Vector3(d.x,y,d.y)

func _shot(x: float,z: float,y: float,aim: float,height: float,slide: float) -> Array:
	var focus := _point(aim,0.1,height)
	var eye := _point(x,z,y)
	var last := _point(x+slide,z*0.94,y-0.035)
	return [eye,last,focus,focus,4.4]

func animate(dt: float) -> void:
	if not is_instance_valid(_guest): return
	var a = G.fiesta.pensador
	var n = a.n
	_time += dt
	var i: int = G.dlg.i if G.dlg!=null else (4 if G.escenas.on else 0)
	var share := i==1 or i==2
	_pass = move_toward(_pass,1.0 if share else 0.0,dt*1.17)
	# One sip only, even when the player lingers on this line.
	if i==2 and _pass>0.95: _sip_time += dt
	_sip = move_toward(_sip,1.0 if i==2 and _sip_time>0.0 and _sip_time<1.38 else 0.0,dt*2.7)
	var handoff := smoothstep(0,1,_pass)
	var together := sin(PI*handoff)
	var sip := smoothstep(0,1,_sip)
	var nod := sin(_time*2.5)
	a.sit(n)
	a.sit(_guest)
	a._look(0.035*nod-0.12*float(i==4),0.58 if i<4 else -0.22)
	var head := Basis(Vector3.UP,-0.42+0.12*sip)*Basis(Vector3.RIGHT,0.05*nod-0.22*sip)
	var pivot := Vector3.UP*1.14
	_guest.neck.transform = Transform3D(head,pivot-head*pivot)
	# Move the same bottle between the two inner hands, with a short lift at the exchange.
	var from := Vector3(0.41,0.49,0.36)
	var to := Vector3(-0.41,0.49,0.36).lerp(Vector3(-0.14,1.04,0.68),sip)
	var pos: Vector3 = n.inner.to_global(from).lerp(_guest.inner.to_global(to),handoff)+Vector3.UP*0.14*together
	var bottle: Node3D = a._bottle
	bottle.global_position = pos
	bottle.rotation = Vector3(-0.08-1.10*sip,-0.80*handoff,0.0)
	n._hr.position = (bottle.position+Vector3(0.11,0,0)).lerp(Vector3(0.38,0.48,0.14),smoothstep(0.46,0.72,handoff))
	n._hl.position = Vector3(-0.41,0.46,0.11).lerp(Vector3(-0.47,0.85,0.38),0.48+0.45*nod)
	_guest._hl.position = Vector3(-0.39,0.46,0.13).lerp(_guest.inner.to_local(pos)-Vector3(0.11,0,0),smoothstep(0.28,0.54,handoff))
	_guest._hr.position = Vector3(0.40,0.42,0.09)

func _leave() -> void:
	if active: G.escenas.fade(1.0,0.85,_later)

func _later() -> void:
	if not active: return
	var history: Dictionary = G.stats.get("angelus_litronas",{})
	history[_place] = (_topic+1)%Loc.t("lit_talk_"+_place).size()
	G.stats.angelus_litronas = history
	var a = G.fiesta.pensador
	G.escenas.end()
	G.escenas.hold()
	G.talk_npc = null
	G.comunidad.talk_over()
	_release()
	a._finish()
	# The normal clock owns the midnight rollover, day counter and autosave.
	G.clock_hold = false
	G._advance_clock(HOURS*G.day_seconds/24.0)
	G.clock_hold = true
	G._apply_sky()
	G.hud.obj_tag.text = G._tag()
	# Give storefronts a process frame at the new hour before moving the staff.
	G.escenas.fade(1.0,0.20,_refresh)

func _refresh() -> void:
	G.phase = _before
	G.refresh_after_rest()
	G.phase = "talking"
	G.escenas.fade(0.0,0.72,_back)

func _back() -> void:
	G.escenas.end()
	G.phase = _before
	G.clock_hold = _clock_held
	G.hud.play_ui.visible = _ui
	G.hud.show_day(4.0)
	G.hud.toast(Loc.t("lit_later")%G.clock_text(),3.4)

func _release() -> void:
	active = false
	_guest = null
	var n = G.fiesta.angelus
	n.scene_idle = false
	if n.state=="busy": n.state = "idle"
	G.player.visible = _shown

func reset() -> void:
	# escenas.reset() cancels pending fades when a different save is loaded.
	if not active: return
	_release()
	G.hud.play_ui.visible = _ui

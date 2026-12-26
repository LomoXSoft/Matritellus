extends "res://scripts/cinta.gd"
## The square's screen (chapter 21, descansemos.gd). Two things are seen on it, each with the look the 20 gave it:
##   - what the town remembers (r1 … r5): in sepia, the camera tilted, on the two sets there are (the Eufrasia's room
##     and the Koke's taxi). When somebody is corrected the film runs back and the same shot begins again, changed;
##   - the Eufrasia's tape (c0, c1, c2): her camera's viewfinder, as in the 20, but here it runs by itself: the
##     counter goes with what is told, and nobody winds.
## Nothing can be left half way: every card is passed with accept, and at the last one the square comes back.
## NEVER RUN: written before this session's turn with the game.
const Cab = preload("res://scripts/recuerdo_taxi_plaza.gd")
const WHO := {
	"qp_r1":["","josefa","","paca","","josefa"], "qp_r2":["","eusebio","","koke","","eusebio"],
	"qp_r3":["","paca","","asuncion","","ecoletas","","anselmo","koke","","maruja","","koke"],
	"qp_r4":["","asuncion","","felipe","","maruja"], "qp_r5":["","maruja","paca","eusebio","anselmo","josefa","maruja"],
	"qp_c0":["tele",""], "qp_c1":["","paca","paca","paca",""], "qp_c2":["","","","","","","","","","","",""]}
## the tape's counter at each card, in seconds (mision_21.md, 7)
const AT := {"qp_c0":[760,760], "qp_c1":[4000,4000,4010,4020,4030],
	"qp_c2":[4140,4740,4800,4830,4860,4890,4920,4950,4980,5010,5040,5100]}
const REWINDS := {"qp_r1":[4],"qp_r2":[4],"qp_r3":[11],"qp_r4":[2,4]}
const TRIPS := [[["josefa","paca"],"21:08"],[["felipe","asuncion"],"21:21"],[["alcalde","ecoletas"],"21:34"],[["anselmo"],"21:46"]]
const OUT := Vector3(-0.05,0,0.12)          # the street door, from inside
const MID := Vector3(0.45,0,1.3)
var then := Callable()
var banner: Label
var rewind := 0.0
var jump := 0.0
var dark_t := 0.0

func setup(service) -> void:
	super.setup(service)
	phase_name = "descansemos"
	can_close = false
	banner = Label.new()
	banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_theme_font_size_override("font_size",58)
	banner.add_theme_color_override("font_color",Color("fff3d4"))
	banner.add_theme_color_override("font_outline_color",Color(0,0,0,0.85))
	banner.add_theme_constant_override("outline_size",12)
	banner.hide()
	G.hud.root.add_child(banner)

## words over the picture for a moment («Diez minutos después»)
func title(text: String,secs: float) -> void:
	banner.add_theme_font_override("font",_font())
	banner.text = text
	banner.modulate.a = 1.0
	banner.move_to_front()
	banner.show()
	var tw := banner.create_tween()
	tw.tween_interval(secs)
	tw.tween_property(banner,"modulate:a",0.0,0.6)
	tw.tween_callback(banner.hide)

func put_away() -> void:
	then = Callable()
	if is_instance_valid(banner): banner.hide()
	if visible: close()

# ---------------- one of the eight ----------------
func play(id: String,done: Callable) -> void:
	then = done
	open("")                                    # (cinta.gd: the screen up and the camera kept; none of its own stretches)
	rewind = 0.0
	dark_t = 0.0
	match id:
		"r1":                                     # the pay day
			_salon()
			set_node.day()
			_stand("josefa",Vector3(1.3,0,3.7),Salon.CHAIR)
			set_node.thing("libreta","libreta",Salon.CHAIR+Vector3(0.0,0.68,0.46))
			_sepia(set_node.to_global(Vector3(-0.6,1.6,5.8)),set_node.to_global(Vector3(1.9,1.0,4.2)),52.0,-0.09)
			_cards("qp_r1")
		"r2":                                     # the call
			_cab()
			var shot: Array = set_node.parked(G)
			_sepia(shot[0],shot[1],58.0,0.08)
			_cards("qp_r2")
		"r3":                                     # the four trips, and the one back
			_trip(0)
			_cards("qp_r3")
		"r4":                                     # in they come
			_salon()
			set_node.open_door()
			_stand("asuncion",Vector3(-0.05,0,0.85),Vector3(-0.05,0,3.0))
			set_node.carry("asuncion","silla","silla_alta")
			_sepia(set_node.to_global(Vector3(1.2,0.95,3.2)),set_node.to_global(Vector3(-0.05,1.6,0.4)),38.0,0.13)
			_cards("qp_r4")
		"r5":                                     # the room as they found it: the only one nobody corrects
			_salon()
			set_node.settle()
			set_node.open_door()
			for e in [["paca",Vector3(-0.05,0,0.5)],["maruja",Vector3(0.7,0,1.5)],["josefa",Vector3(-1.1,0,2.9)],
					["anselmo",Vector3(1.55,0,2.05)],["felipe",Vector3(-0.25,0,3.75)]]:
				_stand(e[0],e[1],Salon.CHAIR)
			set_node.frozen = true
			_sepia(set_node.to_global(Vector3(-1.9,1.95,0.4)),set_node.to_global(Vector3(2.3,0.9,4.6)),52.0,-0.07,0.0)
			_cards("qp_r5")
		"c0":                                     # the tape, wound back to the thud
			_tape(U)
			_cards("qp_c0")
		"c1":                                     # the key
			_tape(KEY)
			_cards("qp_c1")
		"c2":                                     # out they go, each with their own
			_tape(AT["qp_c2"][0])
			set_node.open_door()
			_cards("qp_c2")
			cards.insert(1,[q._name("josefa"),Loc.t("qp_c2_jos")[0],-1,"qp_c2_jos"])
		_:
			_done()

func _done() -> void:
	var cb := then
	then = Callable()
	close()
	if cb.is_valid(): cb.call()

# ---------------- the sets ----------------
func _salon() -> void:
	_strike()
	set_node = Salon.new()
	set_node.build(G)

func _cab() -> void:
	_strike()
	set_node = Cab.new()
	set_node.build(G)

func _sepia(eye: Vector3,focus: Vector3,fov: float,roll: float,jumps := 0.25) -> void:
	mode = "plaza"
	jump = jumps
	_look(true,jumps,0.0)
	_frame(eye,focus,fov,roll)

## her camera, the counter at `secs` (cinta.gd _door, which builds the room as the 20 has it)
func _tape(secs: float) -> void:
	_strike()
	_door(secs,secs)
	mode = "plaza"

func _stand(id: String,at: Vector3,towards: Vector3):
	var d := towards-at
	return set_node.put(id,q._look_of(id),at,atan2(d.x,d.z))

func _trip(k: int) -> void:
	_cab()
	var shot: Array = set_node.ride(G,TRIPS[k][0],TRIPS[k][1]) if k>=0 and k<TRIPS.size() else set_node.back(k>=TRIPS.size())
	_sepia(shot[0],shot[1],48.0,0.07 if k%2==0 else -0.07)

## off through the door with `kind`, from `from`; `lag`: a step behind somebody
func _cross(id: String,kind: String,from: Vector3,lag := 0.0,how := "") -> void:
	var f = _stand(id,from,MID)
	if f==null:
		return
	if kind!="": set_node.carry(id,kind,how)
	set_node.walk(id,[MID+Vector3(lag*0.5,0,lag),OUT],1.15)

# ---------------- what is told ----------------
func _cards(key: String) -> void:
	var lines: Array = Loc.t(key)
	for i in lines.size():
		var text: String = lines[i]
		cards.append(["" if text.begins_with("~~") else q._name(WHO[key][i]),text.replace("~~",""),i,key])
	after = _done
	_beat()
	view.queue_redraw()

func _beat() -> void:
	if cards.is_empty() or not is_instance_valid(set_node): return
	var key: String = cards[0][3]
	var i: int = cards[0][2]
	if AT.has(key) and i>=0: t = AT[key][i]
	if i in REWINDS.get(key,[]):
		rewind = 0.9
	match key:
		"qp_r1":
			match i:
				1: set_node.carry("josefa","sobre")
				2:
					set_node.let_go("josefa")
					set_node.thing("sobre","sobre",Salon.CHAIR+Vector3(0.06,0.71,0.44),0.3)
				4:                                       # run back: left on the chair's arm, not a word
					set_node.let_go("josefa")
					set_node.thing("sobre","sobre",Salon.CHAIR+Vector3(-0.41,0.69,0.12),0.2)
		"qp_r2":
			match i:
				2: set_node.note(set_node.cast["koke"])
				4: set_node.phone(set_node.cast["koke"],false)
		"qp_r3":
			match i:
				2: _trip(1)
				4: _trip(2)
				6: _trip(3)
				9: _trip(-1)
				11: _trip(TRIPS.size())
		"qp_r4":
			match i:
				2:                                       # run back: the chair put down, very politely
					set_node.let_go("asuncion")
					set_node.thing("silla","silla",Vector3(0.62,0,1.15),-0.4)
					_sepia(set_node.to_global(Vector3(1.5,1.1,3.6)),set_node.to_global(Vector3(0.1,1.0,0.6)),48.0,0.1)
				4:                                       # run back again: the chair first, nobody seen to carry it; all behind
					set_node.gone("asuncion")
					set_node.thing("silla","silla",Vector3(-0.05,0.72,1.05))
					_sepia(set_node.to_global(Vector3(1.5,1.1,3.6)),set_node.to_global(Vector3(0.0,1.0,0.6)),48.0,0.08)
					for e in [["felipe",Vector3(-0.42,0,0.42)],["josefa",Vector3(0.3,0,0.4)],["alcalde",Vector3(-0.08,0,0.2)],
							["asuncion",Vector3(0.05,0,0.62)],["anselmo",Vector3(0.45,0,0.16)]]:
						_stand(e[0],e[1],Vector3(e[1].x,0,3.0))
		"qp_c1":
			if i==4:                                    # the door open: the Paca in the frame, a chair over her shoulder, and all
				set_node.open_door()
				var paca = _stand("paca",Vector3(-0.5,0,0.5),Vector3(1.6,0,3.6))
				if paca!=null: paca.hand_at = Vector3(0.24,1.0,0.36)
				set_node.thing("silla","silla",Vector3(0.0,0.95,0.2))
				set_node.slide("silla",Vector3(2.7,0.95,3.5),2.6)
				var k := 0
				for id in ["asuncion","felipe","josefa","alcalde","ecoletas","anselmo","maruja","alberto"]:
					if _stand(id,OUT+Vector3(0.12*(k%3-1),0,-1.3-0.2*k),MID)!=null:     # (out in the street yet: the chair is first)
						set_node.walk(id,[MID+Vector3(0.3*(k%3),0,0.2*k),Vector3(2.5+0.25*(k%3),0,3.2+0.3*k)],1.7)
					k += 1
		"qp_c2":
			if i>=1: set_node.clear_people()
			match i:
				0:                                       # a cloth over the mirror
					var jos = _stand("josefa",Vector3(1.1,0,0.85),Vector3(1.1,0,0.0))
					if jos!=null: jos.hand_at = Vector3(0.2,1.5,0.42)
					set_node.cover_mirror()
				1:
					set_node.take("lampara")
					_cross("anselmo","lampara",Vector3(2.3,0,1.8))
				2:
					_cross("felipe","sillon",Vector3(2.5,0,3.3))
					_cross("asuncion","silla",Vector3(2.7,0,4.2),0.9)
				3:
					set_node.take("comoda")
					_cross("ecoletas","comoda",Vector3(2.1,0,1.7))
					_cross("anselmo","",Vector3(2.3,0,2.7),0.9)
				4:                                       # he looks at the time, and on he goes
					set_node.take("reloj")
					var mayor = _stand("alcalde",Vector3(-2.2,0,1.3),MID)
					if mayor!=null:
						set_node.carry("alcalde","reloj")
						set_node.walk("alcalde",[Vector3(-1.2,0,1.25),Vector3(-1.19,0,1.25),Vector3(-1.2,0,1.26),OUT],0.55)
				5:
					_cross_phone("vison",Vector3(2.4,0,3.0))
					_cross("paca","",Vector3(2.6,0,3.9),0.9)
				6:
					set_node.take("tele")
					_cross_phone("tele",Vector3(2.4,0,3.0))
				7:                                       # it does not go through at the first try
					set_node.take("aparador")
					var a = _stand("alcalde",Vector3(1.3,0,1.2),OUT)
					if a!=null:
						set_node.carry("alcalde","aparador")
						set_node.walk("alcalde",[Vector3(0.35,0,0.7),Vector3(0.8,0,1.3),OUT],0.8)
					if _stand("ecoletas",Vector3(2.2,0,1.9),OUT)!=null:
						set_node.walk("ecoletas",[Vector3(1.2,0,1.2),Vector3(1.6,0,1.8),MID,OUT],0.8)
				8:                                       # the folder, shown to the camera
					var alb = _stand("alberto",Vector3(1.9,0,1.6),Vector3(-0.5,0,4.6))
					if alb!=null:
						set_node.carry("alberto","carpeta")
						alb.hand_at = Vector3(0.22,1.38,0.5)
						set_node.walk("alberto",[Vector3(0.5,0,2.3)],1.0,false)
				9:
					set_node.take("espejo")
					_cross("josefa","espejo",Vector3(1.1,0,0.85))
				10:
					_cross("paca","maquina",Vector3(2.4,0,3.0))
				11:                                      # she comes back, close; a hand out; black
					var paca2 = _stand("paca",OUT,Vector3(-0.6,0,3.7))
					if paca2!=null:
						paca2.hand_at = Vector3(0.2,1.5,0.6)
						set_node.walk("paca",[Vector3(-0.6,0,3.7)],1.3,false)
					dark_t = 4.0                     # (she is there in under three seconds: the hand a moment, then black)

func _cross_phone(kind: String,from: Vector3):
	_cross("maruja",kind,from)
	var f = set_node.people.get("maruja")
	if f!=null and is_instance_valid(f): f.phone = true
	return f

# ---------------- every frame, and the buttons ----------------
func tick(dt: float) -> void:
	super.tick(dt)
	if rewind>0.0:
		rewind = maxf(0.0,rewind-dt)
		(film.material as ShaderMaterial).set_shader_parameter("jump",1.0 if rewind>0.0 else jump)
	if dark_t>0.0:
		dark_t -= dt
		if dark_t<=0.0 and set_node is Salon: set_node.lights_out()

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		if e.pressed and not cards.is_empty(): _next()
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if not cards.is_empty(): _next()

extends RefCounted
## Chapter 21, «Que en paz descansemos» (guion/fable/mision_21.md, approved 25 Dec 2026). You show the Maruja the tape
## and she fills the square. Up on the bandstand you bring the papers out in their order: with each one a neighbour
## speaks, another corrects them, and the town tells by itself what happened that night. The last one is the tape.
##   - eight blocks, saved after each: a game shut half way comes back on the bandstand, at the next block;
##   - a paper before its turn gets «eso es de después», one already read «ese ya está leído»: nothing can be lost;
##   - the clock and the rain are stopped from the moment the square fills until it empties.
## stats: descansemos = maruja > sube > p1 … p8 > despues > done; qp_base (the day it counts the morning from),
## qp_justi (her tape given back), qp_dia (the day it ended: the close counts from it).
## Everybody in the square is a stand-in with the neighbour's look (inauguracion.gd); the real ones are put away
## meanwhile, all but the Eusebio, who does not leave his kiosk and is heard over the Maruja's phone.
## NEVER RUN: written before this session's turn with the game.
const Fair = preload("res://scripts/feria_mazo.gd")
const Papers = preload("res://scripts/panel_coartadas.gd")
const Film = preload("res://scripts/cinta_plaza.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")
const Hall = preload("res://scripts/verbena_sintrom.gd")
const Studio = preload("res://scripts/estudio_patio.gd")
const Perch = preload("res://scripts/perchos.gd")
const ORDER := ["maruja","sube","p1","p2","p3","p4","p5","p6","p7","p8","despues","done"]
const STEPS := ["p1","p2","p3","p4","p5","p6","p7","p8"]
const PAPER := {"p1":["libreta_eufrasia"],"p2":["albaran_eufrasia"],"p3":["ficha_sintrom"],
	"p4":["calco_maruja","reclamacion_coartadas"],"p5":["acta_coartadas"],"p6":["entrada_autos"],"p7":["dibujo_mazo"],
	"p8":["cinta_entrada"]}
## the papers of the bag (inventario.gd key_items) and the key of each one's name: the 19's eight, and the tape
const PAPERS := [["libreta_eufrasia","trapos_book"],["albaran_eufrasia","ol_old"],["ficha_sintrom","sin_token"],
	["calco_maruja","ar_token"],["reclamacion_coartadas","co_recl_name"],["acta_coartadas","co_acta_name"],
	["entrada_autos","au_ticket"],["dibujo_mazo","mazo_draw"],["cinta_entrada","co_cinta_name"]]
const PC := 10
const TRUST := 20                                 # (the user, 26 Dec 2026: «Prefiero +20, +25 es mucho»)
const INVOLVED := ["maruja","juani","paca","josefa","felipe","alcalde","ecoletas","anselmo","eusebio","koke","alberto",
	"edmundo","loli","venancio","multiusos"]
## the front row, left to right as the bandstand sees it; then who is up on it, and the Justi among the rest
const ROW := ["multiusos","loli","edmundo","venancio","koke","reme","bego","josefa","paca","felipe","asuncion","anselmo",
	"alcalde","ecoletas","alberto"]
const UP := {"maruja":Vector2(-1.5,2.0),"juani":Vector2(1.7,2.1)}
const YOU := Vector2(0.0,1.7)
const CROWD := 20
const FROM := 9.0
const TO := 21.0
const WHO := {
	"qp_m_tarde":["maruja"], "qp_m_in":["","","cinta","maruja","","maruja","maruja","maruja","","maruja"],
	"qp_t_in":["","juani","multiusos","alcalde","maruja","maruja","maruja"],
	"qp_luego":["josefa","koke","maruja","eusebio"], "qp_ya":["maruja"], "qp_p1":["","josefa","maruja","josefa"],
	"qp_p1b":["","paca","felipe","paca","anselmo","paca","edmundo","maruja","paca"],
	"qp_p2":["","loli","paca","eusebio"], "qp_p2b":["koke","maruja"],
	"qp_p3":["","maruja","plaza","bego","maruja","paca","maruja","paca","","bego","maruja","alberto"],
	"qp_p4":["","maruja","","alberto","maruja","alberto","maruja","alberto","uno","otro","alcalde"],
	"qp_p5":["","maruja","felipe","alcalde","multiusos","multiusos","alcalde","multiusos","alberto","koke"],
	"qp_p6":["","koke"], "qp_p6b":["felipe","alcalde","koke","maruja","josefa"],
	"qp_p7":["","reme","paca","josefa","felipe","maruja","","asuncion","maruja","","paca"],
	"qp_p8":["","maruja","juani"], "qp_p8a":["","justi","","justi","maruja",""], "qp_p8b":["felipe"],
	"qp_p8c":["","eusebio","venancio","felipe","asuncion","josefa","anselmo","paca","maruja"],
	"qp_f1":["","anselmo","maruja","anselmo","maruja","josefa","","maruja","ecoletas","ecoletas","eusebio","felipe","asuncion","maruja"],
	"qp_f2":["venancio","josefa","josefa","venancio","josefa"], "qp_f3":["felipe","paca","paca"],
	"qp_f5":["edmundo","maruja","anselmo","josefa",""]}
var G
var panel
var film
var last := ""
var staged := false                              # the square is full: the stand-ins are up
var running := false                             # a block is being told
var figs := {}                                   # id -> the stand-in
var crowd := []
var put_away := []                               # the real neighbours: [n, away, visible]
var props := {}
var turn := 0                                    # whose «eso es de después» comes next
var previous := []
var hint_t := 0.0
var _coming := false
var _fresh := false

func _init(game) -> void:
	G = game
	panel = Papers.new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	panel.phase_name = "descansemos"
	panel.title_key = "qp_ask"
	panel.done_key = "qp_visto"
	panel.cols = 5
	film = Film.new()
	G.hud.root.add_child(film)
	film.setup(self)

func reset() -> void:
	panel.no_back = false
	panel.close()
	film.put_away()
	_strike(false)
	last = ""
	turn = 0
	_coming = false

# ---------------- where it stands ----------------
func available() -> bool:
	return G.rosco!=null and G.rosco.available() and G.rosco.done() and (G.stats.has("descansemos") or _morning())

## the morning after the 20: «Mañana», the Paca said
func _morning() -> bool:
	return G.stats.has("qp_base") and G.day_n>int(G.stats.get("qp_base",G.day_n))

func stage() -> String:
	return String(G.stats.get("descansemos","maruja")) if available() else ""

func done() -> bool:
	return G.stats.get("descansemos","")=="done"

func active() -> bool:
	return stage() not in ["","done"]

func past(st: String) -> bool:
	return available() and ORDER.find(stage())>=ORDER.find(st)

func in_hours() -> bool:
	return G.clock>=FROM and G.clock<TO

func objective() -> String:
	var st := stage()
	if st in ["","done"]:
		return Loc.t("log_done")
	if st in ["maruja","sube"]:
		return Loc.t("qp_obj_"+st)
	return Loc.t("qp_obj_cinta" if st in ["p8","despues"] else "qp_obj_orden")

func visit() -> Array:
	if not active():
		return []
	var text := objective()
	match stage():
		"maruja":
			var n = G.named.get("maruja")
			return [text,n.p,n] if n!=null and is_instance_valid(n) else [text,null]
		"sube":
			return [text,spot(0.0,1.5)]
	return [text,null]

func givers(free_hands: bool) -> Array:
	var n = G.named.get("maruja")
	return [n] if free_hands and stage()=="maruja" and in_hours() and n!=null and is_instance_valid(n) else []

## the papers already read: those of the blocks behind
func read() -> Array:
	var out := []
	var at := STEPS.find(stage())
	if stage()=="despues": at = STEPS.size()
	for i in maxi(at,0):
		out.append_array(PAPER[STEPS[i]])
	return out

## the papers you carry now, as [id, name] (the panel's)
func held() -> Array:
	var have := []
	for it in G.inventario.key_items():
		have.append(String(it.id))
	return PAPERS.filter(func(p): return p[0] in have)

# ---------------- the bandstand's own frame ----------------
## x to the right as the bandstand looks at the square, z out towards the steps and the people (plaza.gd _bandstand)
func _xf() -> Transform3D:
	var pz = G.world.plaza
	return pz.global_transform*Transform3D(Basis(Vector3.UP,PI-pz.STAND_TURN),Vector3(pz.STAND.x,0,pz.STAND.y))

func spot(x: float,z: float) -> Vector2:
	var v := _xf()*Vector3(x,0,z)
	return Vector2(v.x,v.z)

## `y` over the floor of the square (the bandstand's own is 1 m up)
func high(x: float,y: float,z: float) -> Vector3:
	var v := _xf()*Vector3(x,0,z)
	return Vector3(v.x,float(G.world.plaza.level)+y,v.z)

func _local(p: Vector2) -> Vector2:
	var v := _xf().affine_inverse()*Vector3(p.x,0,p.y)
	return Vector2(v.x,v.z)

func _heading(from: Vector2,to: Vector2) -> float:
	var d := to-from
	return atan2(d.x,d.y)

# ---------------- every frame ----------------
func tick(dt: float) -> void:
	if G.rosco==null or not G.rosco.available() or not G.rosco.done():
		return
	if not G.stats.has("qp_base"):                 # (the first look with the 20 done: it opens the morning after)
		G.stats["qp_base"] = int(G.stats.get("ro_dia",G.day_n))
	if not available():
		return
	var st := stage()
	if st=="done" or _coming or G.phase not in ["play","free"] or G.dlg!=null or G._ask!=null or G.cine_lock or G.side!=null:
		return
	if st in ["sube","despues"] or st in STEPS:
		if not staged:                              # (a game loaded half way: back on the bandstand, the square full)
			_come_back()
			return
		if st=="sube":
			var at := _local(G.player.p)
			var foot := Vector2(0.0,7.0)
			if absf(at.x)<5.0 and at.y>-3.6 and at.y<3.3 and G.player.global_position.y>float(G.world.plaza.level)+0.8:
				_up()
			elif at.distance_to(foot)>18.0 and G.in_car==null:      # (the whole town is waiting: nobody walks off)
				var back := foot+(at-foot).normalized()*18.0
				G.player.p = spot(back.x,back.y)
				G.player.sync()
		elif not running and not panel.visible and not film.visible:
			_keep_up()
			hint_t -= dt
			if Input.is_action_just_pressed("interact"):
				_ask()
			elif hint_t<=0.0:
				hint_t = 5.0
				G.hud.toast(Loc.t("qp_ask"),2.5)
	var key := st+str(G.indoors)+str(in_hours())
	if key!=last and active():
		last = key
		G._show_step()

## nobody comes down from the bandstand until it is over (mision_21.md, 3)
func _keep_up() -> void:
	var at := _local(G.player.p)
	var kept := at.clamp(Vector2(-4.6,-2.4),Vector2(4.6,2.9))
	if kept!=at:
		G.player.p = spot(kept.x,kept.y)
		G.player.sync()

# ---------------- talking ----------------
func _name(id: String) -> String:
	match id:
		"": return ""
		"cinta","plaza","uno","otro","bego": return Loc.t("qp_n_"+id)
		"tele": return Loc.t("ro_n_tele")
		"asuncion","reme","justi": return Loc.t("n_"+id)
	var n = G.named.get(id)
	return n.shown_name() if n!=null and is_instance_valid(n) else Loc.t("n_"+id)

func _voice(id: String) -> String:
	var n = G.named.get(id)
	if n!=null and is_instance_valid(n):
		return String(n.voice)
	if id in ["asuncion","reme"]: return "old_f"
	if id in ["bego","justi"]: return "adult_f"
	return "old_m" if id in ["felipe","otro"] else "adult_m"

## who the bubble points at: the Eusebio is the Maruja's phone, «la plaza» is nobody's
func _figure(id: String):
	match id:
		"eusebio": id = "maruja"
		"uno": return crowd[3] if crowd.size()>3 and is_instance_valid(crowd[3]) else null
		"otro": return crowd[7] if crowd.size()>7 and is_instance_valid(crowd[7]) else null
	var f = figs.get(id)
	return f if f!=null and is_instance_valid(f) else null

## the lines of `key` one after another, each with who says it and its shot; `alt` is another wording of the first
## line; `upto` stops before that line (the rest is run again from it)
func _run(key: String,after: Callable,i := 0,alt := "",upto := -1) -> void:
	if not staged:
		return
	var a: Array = Loc.t(key)
	if i>=a.size() or i==upto:
		after.call()
		return
	var id: String = WHO[key][i]
	_cue(key,i)
	_shot(id)
	G.say(_name(id),Loc.t(alt) if i==0 and alt!="" else a[i],_voice(id),_run.bind(key,after,i+1,"",upto),_figure(id))

## what is seen to happen with a line
func _cue(key: String,i: int) -> void:
	var mar = figs.get("maruja")
	if mar!=null and is_instance_valid(mar):
		mar.phone = WHO[key][i]=="eusebio"
	match [key,i]:
		["qp_p3",8]: _lift("bego",0.45)                  # the Bego holds up the coat she brings on her arm
		["qp_p3",10]: _lift("bego",0.0)
		["qp_p8",0]: _lift("juani",0.3)                  # the Juani raises the camera
		["qp_p8a",2]:                                    # her tape goes back to the Justi
			G.stats["qp_justi"] = true
		["qp_f1",0],["qp_p7",6]:                         # the Maruja's sheet
			if mar!=null and is_instance_valid(mar): mar.hand_at = Vector3(0.3,1.15,0.32)
		["qp_f5",4]:
			G.hud.stamp(Loc.t("stamp_done"))

func _lift(id: String,up: float) -> void:
	var f = figs.get(id)
	var thing = props.get(id)
	if f==null or not is_instance_valid(f) or thing==null or not is_instance_valid(thing):
		return
	var base: Vector3 = thing.get_meta("base")
	thing.position = base+Vector3.UP*up
	f.hand_at = Vector3(base.x,base.y+up+0.12,base.z-0.04)

# ---------------- the camera ----------------
func _frame(eye: Vector3,focus: Vector3,fov := 46.0) -> void:
	if previous.is_empty():
		previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.beacon.visible]
	G.beacon.hide()
	G.hud.card_box.hide()
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.fov = fov
	G.cam.look_at(focus)

func _free_camera() -> void:
	if previous.is_empty():
		return
	G.cam_fixed = null
	G.cam_pos = previous[0]
	G.cam_look = previous[1]
	G.cam.global_transform = previous[2]
	G.cam.fov = previous[3]
	G.beacon.visible = previous[4]
	previous.clear()

## the square from behind you: the three on the bandstand, and the town below
func _wide() -> void:
	_frame(high(0.6,3.6,-2.2),high(0.0,1.3,8.5),52.0)

## the whole of it, from behind the people
func _far() -> void:
	_frame(high(-2.0,4.6,14.6),high(0.0,2.0,2.0),50.0)

func _shot(id: String) -> void:
	match id:
		"": return                                   # (a stage direction keeps the shot it found)
		"plaza","uno","otro":
			_frame(high(0.0,3.2,2.6),high(0.0,1.3,9.6),50.0)
			return
		"eusebio": id = "maruja"
	var f = figs.get(id)
	if f==null or not is_instance_valid(f):
		_wide()
		return
	var at := _local(f.p)
	if UP.has(id):                                   # up on the bandstand: from the front, the people out of the picture
		_frame(high(at.x*1.45,2.65,at.y+3.5),high(at.x,2.3,at.y),40.0)
	else:                                            # down in the square: from the bandstand's edge
		_frame(high(at.x*0.55,2.9,4.3),high(at.x,1.35,at.y),36.0)

# ---------------- the Maruja ----------------
## talked to in the street (game.gd talk_to, ahead of everybody else's talk): true if it was this chapter's
func talk(n) -> bool:
	if not available() or G.side!=null or G.phase not in ["play","free"]:
		return false
	if staged and (n in crowd or n in figs.values()):      # the stand-ins: nobody has a word for you alone today
		if stage() in STEPS and not running: _ask()
		return true
	if n.id!="maruja" or stage()!="maruja":
		return false
	if not in_hours():
		G.say(n.shown_name(),Loc.t("qp_m_tarde"),n.voice,null,n)
		return true
	_maruja(n,0)
	return true

func _maruja(n,i: int) -> void:
	var a: Array = Loc.t("qp_m_in")
	if i>=a.size():
		_coming = true
		G.cine_lock = true
		G.escenas.fade(1.0,0.6,_fill.bind(true))
		return
	var id: String = WHO["qp_m_in"][i]
	if i==a.size()-1: n.phone = true
	G.say(n.shown_name() if id=="maruja" else _name(id),a[i],String(n.voice),_maruja.bind(n,i+1),n if id!="cinta" else null)

# ---------------- the square fills ----------------
func _look_of(id: String) -> Dictionary:
	match id:
		"asuncion": return Centre.TABLE_LOOKS["asuncion"].duplicate(true)
		"reme": return Fair.LOOKS["r"].duplicate(true)
		"bego": return Hall.BEGO.duplicate(true)
		"justi": return Studio.JUSTI.duplicate(true)
	var n = G.named.get(id)
	if n!=null and is_instance_valid(n) and not (n.look_data as Dictionary).is_empty():
		return (n.look_data as Dictionary).duplicate(true)
	return Perch.LOOK.duplicate(true) if id=="felipe" else {}

func _stand_in(id: String,at: Vector2,towards: Vector2):
	var look := _look_of(id)
	if look.is_empty():
		return null
	var k = G._make_npc("",look,_voice(id),at)
	k.still = true
	k.walker = false
	k.home = at
	k.state = "busy"
	k.h = _heading(at,towards)
	k.sync()
	figs[id] = k
	return k

## a thing held in the right hand: a child of the figure, its place kept for _lift
func _held_thing(id: String,build: Callable,at: Vector3) -> void:
	var f = figs.get(id)
	if f==null:
		return
	var node := Fair.group(f,at)
	build.call(node)
	node.set_meta("base",at)
	props[id] = node
	f.hand_at = Vector3(at.x,at.y+0.12,at.z-0.04)

func _chair(node: Node3D) -> void:                # the Asunción's, held by its back
	Fair.part(node,"box",0x8a5a34,Vector3(0,-0.28,0.0),Vector3(0.36,0.04,0.36))
	Fair.part(node,"box",0x8a5a34,Vector3(0,0.0,-0.17),Vector3(0.36,0.5,0.04))
	for x in [-0.16,0.16]:
		for z in [-0.16,0.16]:
			Fair.part(node,"box",0x6d4526,Vector3(x,-0.5,z),Vector3(0.04,0.42,0.04))

func _coat(node: Node3D) -> void:                 # the Maruja's own coat, a year on the Bego's rack
	Fair.part(node,"box",0x7a2f3a,Vector3(0,-0.22,0),Vector3(0.3,0.5,0.14))
	Fair.part(node,"box",0x5e222c,Vector3(0,0.04,0),Vector3(0.34,0.06,0.18))

func _camera(node: Node3D) -> void:               # the Juani's (juani.gd's own is the game's; this one is only held)
	Fair.part(node,"box",0x26262a,Vector3(0,0,0),Vector3(0.2,0.16,0.3))
	Fair.part(node,"box",0x3a3a40,Vector3(0,0,0.2),Vector3(0.1,0.1,0.12))

## black on the screen: everybody to their place. `fresh`: from the Maruja's call («Diez minutos después»)
func _fill(fresh: bool) -> void:
	_strike(false)
	staged = true
	_fresh = fresh
	G.clock_hold = true
	G.set_rain(false,99999.0)
	# the real ones out of the way, all but the Eusebio in his kiosk
	for id in ROW+UP.keys()+["justi"]:
		var n = G.named.get(id)
		if n!=null and is_instance_valid(n):
			n.phone = false
			put_away.append([n,n.away,n.visible])
			n.away = true
			n.hide()
	var you := spot(YOU.x,YOU.y)
	for id in UP:
		_stand_in(id,spot(UP[id].x,UP[id].y),spot(UP[id].x*0.6,12.0))
	var n_row := ROW.size()
	for i in n_row:
		var x := (i-(n_row-1)/2.0)*1.25
		_stand_in(ROW[i],spot(x,8.0+0.022*x*x),you)
	_stand_in("justi",spot(2.2,10.0),you)
	_held_thing("asuncion",_chair,Vector3(0.42,0.95,0.22))
	_held_thing("bego",_coat,Vector3(0.4,0.95,0.26))
	_held_thing("juani",_camera,Vector3(0.34,1.2,0.34))
	for row in 2:
		for j in CROWD/2:
			var x := (j-(CROWD/2-1)/2.0)*1.55+(0.7 if row==1 else 0.0)
			if row==0 and absf(x-2.2)<0.8:            # (the Justi's place)
				continue
			var at := spot(x+randf_range(-0.25,0.25),(10.1 if row==0 else 11.7)+0.02*x*x+randf_range(-0.2,0.2))
			var kind: int = int(G.NEIGHBOUR_MIX.pick_random())
			var voice: String = G.NEIGHBOUR_VOICES[kind]
			var look: Dictionary = G._neighbour_look(voice)
			look.erase("carro")
			var f = G._make_npc("",look,voice,at)
			f.display_name = str(kind)
			f.still = true
			f.walker = false
			f.home = at
			f.state = "busy"
			f.h = _heading(at,you)+randf_range(-0.12,0.12)
			f.sync()
			crowd.append(f)
	var st := stage()
	if fresh:
		G.stats["descansemos"] = "sube"
		G._save(G.save_si)
		G.player.p = spot(0.4,7.0)                  # at the foot of the steps, the town behind you
		G.player.h = _heading(G.player.p,spot(0.0,0.0))
	elif st=="sube":
		G.player.p = spot(0.4,7.0)
		G.player.h = _heading(G.player.p,spot(0.0,0.0))
	else:
		G.player.p = you
		G.player.h = _heading(you,spot(0.0,12.0))
	G.player.sync()
	if fresh:
		_far()
		film.title(Loc.t("qp_diez"),2.6)
		G.escenas.fade(0.0,0.9,_filled)
	else:
		G.escenas.fade(0.0,0.6,_filled)

## the picture is back. From the Maruja's call the square is looked at from afar a moment more, under its words
func _filled() -> void:
	if _fresh:
		_fresh = false
		G.get_tree().create_timer(2.3).timeout.connect(_filled)
		return
	if not staged:
		return
	_coming = false
	G.cine_lock = false
	var st := stage()
	if st=="sube":
		_free_camera()
	elif st=="despues":
		_after(0)
	elif st in STEPS:
		_ask()
	G._show_step()

func _come_back() -> void:
	if _coming or G.world.plaza==null:
		return
	_coming = true
	G.cine_lock = true
	G.escenas.fade(1.0,0.4,_fill.bind(false))

func _up() -> void:
	if running:
		return
	running = true
	G.player.p = spot(YOU.x,YOU.y)
	G.player.h = _heading(G.player.p,spot(0.0,12.0))
	G.player.sync()
	_far()
	_run("qp_t_in",_end_block.bind("p1"))

# ---------------- the papers ----------------
func _ask() -> void:
	running = false
	hint_t = 5.0
	if stage() not in STEPS:
		return
	_wide()
	panel.done_ids = read()
	panel.open("show","plaza")

## from the panel: this paper shown
func shown(_stop: String,paper: String) -> void:
	var st := stage()
	if st not in STEPS or running:
		return
	running = true
	if paper in read():
		_run("qp_ya",_ask)
	elif paper in PAPER[st]:
		_block(st,paper)
	else:                                          # before its turn: «eso es de después», each time somebody else
		var a: Array = Loc.t("qp_luego")
		var i := turn%a.size()
		turn += 1
		var id: String = WHO["qp_luego"][i]
		_shot(id)
		var mar = figs.get("maruja")
		if mar!=null and is_instance_valid(mar): mar.phone = id=="eusebio"
		G.say(_name(id),a[i],_voice(id),_ask,_figure(id))

func _end_block(next: String) -> void:
	G.stats["descansemos"] = next
	G._save(G.save_si)
	var mar = figs.get("maruja")
	if mar!=null and is_instance_valid(mar):
		mar.phone = false
		mar.hand_at = null
	if next=="despues":
		_after(0)
	else:
		_ask()
	G._show_step()

## a memory or a stretch of the tape, and then the square again as it was left
func _see(id: String,then: Callable) -> Callable:
	return film.play.bind(id,_seen.bind(then))

func _seen(then: Callable) -> void:
	if not staged:
		return
	_wide()
	then.call()

func _block(st: String,paper: String) -> void:
	match st:
		"p1": _run("qp_p1",_see("r1",_run.bind("qp_p1b",_end_block.bind("p2"))))
		"p2": _run("qp_p2",_see("r2",_run.bind("qp_p2b",_end_block.bind("p3"))))
		"p3": _run("qp_p3",_end_block.bind("p4"))
		"p4": _run("qp_p4",_letters,0,"qp_p4_alt" if paper=="reclamacion_coartadas" else "",3)
		"p5": _run("qp_p5",_end_block.bind("p6"))
		"p6": _run("qp_p6",_see("r3",_run.bind("qp_p6b",_end_block.bind("p7"))))
		"p7": _run("qp_p7",_end_block.bind("p8"))
		"p8":
			var tail := _see("c2",_end_block.bind("despues"))
			var room := _see("r4",_see("r5",_run.bind("qp_p8c",tail)))
			var door := _see("c1",_run.bind("qp_p8b",room))
			_run("qp_p8",_see("c0",_run.bind("qp_p8a",door)))

## the two hands, one over the other, on the screen: the 19's sheet, already rubbed
func _letters() -> void:
	panel.no_back = true
	panel.open("rub","plaza")
	panel.rubbed_all()

func rubbed() -> void:
	panel.no_back = false
	_run("qp_p4",_end_block.bind("p5"),3)

# ---------------- afterwards ----------------
func _after(i: int) -> void:
	if not staged:
		return
	running = true
	var next := _after.bind(i+1)
	match i:
		0: _run("qp_f1",next)
		1: _run("qp_f2",next)
		2: _run("qp_f3",next)
		3: _offer(next)
		4: _run("qp_f5",next)
		_:
			_coming = true
			G.cine_lock = true
			G.escenas.fade(1.0,1.4,_empty)

## Edmundo would buy the notebook: both answers are a no
func _offer(next: Callable) -> void:
	var a: Array = Loc.t("qp_f4")
	_shot("edmundo")
	G.hud.card_box.hide()
	var buttons := []
	for j in 2:
		buttons.append([a[1+j],_refused.bind(G.phase,a[3],next)])
	G.ask(_figure("edmundo"),_name("edmundo"),a[0],buttons)

func _refused(phase: String,answer: String,next: Callable) -> void:
	G.phase = phase
	_shot("paca")
	G.say(_name("paca"),answer,_voice("paca"),next,_figure("paca"))

## the stand-ins away, the real ones back, the camera and the weather given back
func _strike(_seen: bool) -> void:
	for f in figs.values()+crowd:
		if is_instance_valid(f):
			G.npcs.erase(f)
			f.queue_free()
	figs.clear()
	crowd.clear()
	props.clear()
	for e in put_away:
		if is_instance_valid(e[0]):
			e[0].away = e[1]
			e[0].visible = e[2]
	put_away.clear()
	_free_camera()
	if staged:
		staged = false
		G.clock_hold = false
		G.set_rain(false,0.0)
	running = false

func _empty() -> void:
	_strike(true)
	G.player.p = spot(0.4,7.0)
	G.player.h = _heading(G.player.p,spot(0.0,16.0))
	G.player.sync()
	_finish()
	_coming = false
	G.cine_lock = false
	G.escenas.fade(0.0,1.2)

func _finish() -> void:
	if stage()!="despues":
		return
	G.stats["descansemos"] = "done"
	G.stats["qp_dia"] = G.day_n
	if not G.stats.has("cierre"): G.stats["cierre"] = "duerme"      # (the close begins with the night's sleep: cierre.md)
	G.add_pc(PC,true)
	for id in INVOLVED:
		if G.named.has(id): G.folk.add(id,TRUST)
	G._refresh_counts()
	G.diario.publish("descansemos")
	G.chismes.mission_over("descansemos")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()

# ---------------- the bag ----------------
## what the bag says of the notebook once the town has heard it (inventario.gd)
func book_desc(usual: String) -> String:
	return Loc.t("qp_lib_desc") if done() else usual

# ---------------- the screens (game.gd, phase "descansemos") ----------------
func input(e: InputEvent) -> void:
	if film.visible: film.input(e)
	elif panel.visible: panel.input(e)

func screen_tick(dt: float) -> void:
	if film.visible: film.tick(dt)
	elif panel.visible: panel.tick(dt)

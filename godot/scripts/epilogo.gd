extends RefCounted
## The epilogue, «Echar perlas a los cerdos» (guion/fable/epilogo.md and epilogo_dialogos.md; the user, 26 Dec 2026:
## «Visto bueno al epílogo, con el azafrán en la gorrinera. Creado por LomoXGames»). With the upper floor built and
## the close seen, the square of loose bricks on the back wall of your room, under your peña's graffiti, can be taken
## out: the money of the Eufrasia was there, and the two pigs of the corral behind have eaten it. The Paca comes in
## at the knocks, Edmundo Monedero behind her, and when it is told the last picture is «Creado por LomoXGames».
## The morning after there is a way out to a patio, and the sty with Chris P. Beacon and Bamboleos, who are yours:
## a hello and something to eat, once a day each, as Rodolfo (perros.gd); their trust is folk.gd's and they put on
## lustre with it.
##
## The house's part is Pretil's (casa_dentro.gd set_epilogo and its spots), the pigs' model Texturas's (gorrino.gd),
## the furniture Sistemas's (muebles.gd gift, clear_for). In the save: stats.epilogo (0, 1 the hole open, 2 the patio:
## fondo_casa.gd passes it to the house), stats.ep_dia (the day of the scene), stats.ep_hola / ep_come (pig -> day)
## and stats.ep_paca (the day the Paca last spoke of them).

const Fair = preload("res://scripts/feria_mazo.gd")
const Pig = preload("res://scripts/gorrino.gd")
const Goods = preload("res://scripts/genero_mercao.gd")
const PIGS := ["chris","bamboleos"]
const HOLD := 1.6                  # seconds the button is held to take the bricks out
const SIGN_REACH := 1.7            # from the sign on the wall, and close up to that wall: beside whatever stands before it
const SIGN_BACK := 0.95            # ...no further out from the wall than this (further down the bed, the button is the bed's)
const PIG_REACH := 1.3
const TRUST := 5                   # a hello, and something to eat: once a day each (as Rodolfo)
const WALK := 1.15
const FOOD := ["kebab","bocata","pollo","medio","bacaladitos","galletas_perro"]      # (and the market's meals; ham and saffron apart)
const HAM := ["jamon_taper","jamon"]
const ART := "res://assets/epilogo/"
const LOGO := "res://assets/intro/lomo_games.png"
const FRAMES := 24                 # the mascot's strip: six across, four down
const FRAME_S := 0.13              # seconds each (its own gif's pace)
## [the text's key, who says each line ("" nobody: it is told), the picture of each]
const TOLD := [
	["ep_hueco",["","","",""],["hueco","hueco","gorrino","gorrino"]],
	["ep_paca_entra",["","p"],["paca","paca"]],
	["ep_edmundo_entra",["","e","p","e",""],["entra","edmundo","paca","edmundo","gorrino"]],
	["ep_cuenta",["e","p","e","p","","e","p","p","e","p","e"],["edmundo","paca","edmundo","paca","trio","edmundo","paca","paca","edmundo","gorrino","edmundo"]],
	["ep_queda",["e","","e","p","p","p","e","p","","p"],["edmundo","gorrino","edmundo","gorrino","paca","trio","edmundo","trio","entra","pared"]],
]

var G
var on := false                    # the scene is being told
var rows: Array = []               # [who, line, picture, what happens as it begins]
var row := -1
var folk := {}                     # "paca"/"edmundo" -> the figure of the scene
var going: Array = []              # [figure, where to (the house's own metres), gone when there]
var tracking: Array = []           # [who, eye, fov, how high the head]: the picture that follows one of them
var stood: Array = []              # [where, heading]: where you were when you began, beside the bed; you are put back there
const PACA_AT := Vector2(0.9,4.6)         # where she stops, in the house's own metres (you are at the hole, at -0.77, 5.25)
const EDMUNDO_AT := Vector2(1.7,3.6)      # and he, a step behind her
const ASIDE := Vector2(-0.95,-0.1)        # where you get up and step to as she comes in: the hole is left in sight between the two of you
var previous: Array = []
var dark := 0.0                    # the black over the picture, and where it is going
var dark_to := 0.0
var after_dark: Callable
var card: Control                  # the last picture
var card_t := 0.0
var mascot: AtlasTexture
var held := 0.0
var bar: ColorRect
## The house and the pigs have just been made, and the first pictures of them take a phone up to a second and a half: they
## are drawn under the black, and only then is it lifted (Optimización, 27 Dec 2026: the hole opened in a jump).
const SETTLE := 5
var settled := 0
var pigs := {}                     # id -> {"node", "at" (the house's metres), "h", "to", "wait", "does"}
var said_none := -1                # the day you were last told you carry nothing to eat

func _init(game) -> void:
	G = game

## a new game, a game loaded, the title
func reset() -> void:
	if on:                                         # (the game left half way: nothing of it is kept, and you are not moved)
		stood = []
		_strike()
		dark = 0.0
		dark_to = 0.0
		after_dark = Callable()
		G.hud.fade.modulate.a = 0.0
	_no_pigs()
	held = 0.0
	if is_instance_valid(bar): bar.hide()

# ---------------- where it stands ----------------
func stage() -> int:
	return int(G.stats.get("epilogo",0))

func _home() -> bool:
	return G.casa!=null and G.indoors and G.inside_of==G.casa and MapData.town==""

## the house has its upper floor (and with it the square of loose bricks)
func _built() -> bool:
	return G.casa!=null and int(G.casa.state)>=5 and not G.chavisca and not G.coop

## the bricks can be taken out: the upper floor and the close, in whatever order they came
func available() -> bool:
	return _built() and G.cierre!=null and G.cierre.done() and stage()==0

func done() -> bool:
	return stage()>=1

## the Agenda, after what it says of the house (fondo_casa.gd): the wall sounds hollow; then, its patio and its pigs
func log_tail() -> String:
	if done(): return Loc.t("ep_log_hecho")
	return Loc.t("ep_log_hueco") if available() else ""

func is_pig(id: String) -> bool:
	return id in PIGS

func pig_name(id: String) -> String:
	return Loc.t("n_"+id)

## the house's own metres (x across, z deeper in) from a spot of the map, and to the world
func _local(p: Vector2) -> Vector2:
	return p-G.casa.INSIDE

func _world(x: float,y: float,z: float) -> Vector3:
	return G.casa.global_transform*Vector3(x,y,z)

func _sign() -> Vector2:
	var s: Vector2 = G.casa.senal_spot
	return Vector2(s.x,s.y+0.75)                   # (on the wall itself)

# ---------------- each frame ----------------
func tick(dt: float) -> void:
	if dark!=dark_to:
		dark = move_toward(dark,dark_to,dt/0.35)
		G.hud.fade.modulate.a = dark
		if dark==dark_to and after_dark.is_valid():
			var then := after_dark
			after_dark = Callable()
			then.call()
	if on:
		if settled>0 and Engine.get_process_frames()>=settled:
			settled = 0
			_dim(0.0,_next_row)
		_tell(dt)
		return
	_morning()
	_pigs_tick(dt)
	_hold_tick(dt)

## the morning after: the builders have been (the way out, the patio, the hole shut with its little door). As the
## works of the house (fondo_casa.gd): from seven, and never rebuilt with you looking at it
func _morning() -> void:
	if stage()!=1 or _home() or G.phase not in ["play","free"] or int(G.day_n)<=int(G.stats.get("ep_dia",G.day_n)) or float(G.clock)<7.0:
		return
	_dawn()

func _dawn() -> void:
	G.stats["epilogo"] = 2
	_no_pigs()
	G.fondo_casa._apply()
	G.hud.toast(Loc.t("t_casa_obra_hecha") % Loc.t("ep_obra"),6.0)
	Sfx.jingle([523,659,784,1047],0.1)

## game.gd _wake_up, before it saves: a night slept in the house, under the black of the sleep
func woke() -> void:
	if stage()==1 and _home() and int(G.day_n)>int(G.stats.get("ep_dia",G.day_n)):
		_dawn()

# ---------------- the sign on the wall (game.gd: the prompt and the action) ----------------
## "" | "nota" (the builders' paper, before the close) | "quitar" | "hola:<pig>" | "come:<pig>"
func here() -> String:
	if on or not _home() or G.dlg!=null or G.cine_lock or G.phase not in ["play","free"] or G.side!=null:
		return ""
	var pp: Vector2 = G.player.p
	if stage()==0 and _built() and G.casa.senal_spot!=Vector2.ZERO and pp.distance_to(_sign())<SIGN_REACH and pp.y>_sign().y-SIGN_BACK:
		return "quitar" if available() else "nota"
	if stage()>=2:
		var best := ""
		var near := PIG_REACH
		for id in pigs:
			var d: float = _local(pp).distance_to(pigs[id]["at"])
			if d<near:
				near = d
				best = id
		if best!="":
			return ("come:" if _next(best)=="come" else "hola:")+best
	return ""

func prompt() -> String:
	var k := here()
	match k:
		"nota": return Loc.t("ep_p_nota")
		"quitar": return Loc.t("ep_p_quitar")
		"": return ""
	return Loc.t("ep_p_comer" if k.begins_with("come:") else "ep_p_hola") % pig_name(k.get_slice(":",1))

func interact() -> void:
	var k := here()
	if k=="nota":
		G.say("",Loc.t("ep_nota"),"adult_m")
	elif k.contains(":"):
		_pig_act(k.get_slice(":",1))
	# ("quitar" is held: _hold_tick)

func _hold_tick(dt: float) -> void:
	if here()!="quitar" or not Input.is_action_pressed("interact"):
		held = 0.0
		if is_instance_valid(bar): bar.hide()
		return
	held += dt
	if not is_instance_valid(bar):
		bar = ColorRect.new()
		bar.color = Color(0.36,0.78,0.38)          # (green: what there is to do)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		G.hud.root.add_child(bar)
	var view: Vector2 = G.hud.root.get_viewport_rect().size
	bar.show()
	bar.position = Vector2(view.x*0.5-110.0,view.y*0.72)
	bar.size = Vector2(220.0*clampf(held/HOLD,0.0,1.0),8.0)
	if held>=HOLD:
		held = 0.0
		bar.hide()
		_begin()

# ---------------- the scene ----------------
func _begin() -> void:
	on = true
	stood = [G.player.p,G.player.h]
	row = -1
	G.cine_lock = true
	G.clock_hold = true
	G.hud.cine(true)
	G.hud.set_prompt("")
	G.hud.toast("")
	Sfx.noise(0.5,-12.0)
	_dim(1.0,_open)

func _dim(to: float,then := Callable()) -> void:
	dark_to = to
	after_dark = then
	if dark==dark_to and then.is_valid():
		after_dark = Callable()
		then.call()

## under the black: the bricks are out (the house is built again: casa_dentro.gd), what stood before the sign is
## moved, the pig is at the far end of the hole and you before it
func _open() -> void:
	var c = G.casa
	var mid: Vector2 = _local(_sign())
	G.stats["epilogo"] = 1
	G.fondo_casa._apply()
	G.muebles.clear_for("sala",Rect2(mid.x-1.3,mid.y-2.7,2.6,2.7))      # (after the house is built again: only hidden, muebles.gd)
	var moved: bool = not (G.muebles._away as Array).is_empty()      # (something stood before the sign: it is said)
	G.muebles.clear_for("sala",Rect2(mid.x-1.3,0.9,4.2,mid.y-0.9))   # (and where the two of them walk and stand, and the pictures are taken from)
	G.player.p = c.senal_spot
	G.player.h = c.senal_h
	G.player.sync()
	G.player.reset_physics_interpolation()
	_pigs_build()
	if pigs.has("chris"):
		pigs["chris"]["node"].billete(true)
	rows = []
	if moved:
		rows.append(["",Loc.t("ep_aparta")[0],"hueco",""])
	var night: bool = float(G.clock)<7.0 or float(G.clock)>=22.0
	for part in TOLD:
		var lines: Array = Loc.t(part[0])
		if part[0]=="ep_paca_entra":
			rows.append(["p",Loc.t("ep_paca_entra_noche" if night else "ep_paca_entra_dia"),"entra","paca"])
		for i in lines.size():
			var does := ""
			match [part[0],i]:
				["ep_edmundo_entra",0]: does = "edmundo"
				["ep_queda",1]: does = "suelta"
				["ep_queda",3]: does = "asoma"
				["ep_queda",8]: does = "sale"
			if part[0]=="ep_queda" and i==7:           # (before she sends him packing: what you owe, or that you owe nothing)
				var owed: int = G.fondo_casa.owed()
				rows.append(["e",String(Loc.t("ep_edm_debe")).replace("{debe}",G.fondo_casa._eur(owed)) if owed>0 else Loc.t("ep_edm_nada"),"edmundo",""])
			rows.append([part[1][i],lines[i],part[2][i],does])
	_shot("hueco")
	settled = Engine.get_process_frames()+SETTLE   # (the black is lifted in tick)

func _next_row() -> void:
	if not on: return
	row += 1
	if row>=rows.size():
		_dim(1.0,_card)
		return
	var r: Array = rows[row]
	_shot(r[2])
	match r[3]:
		"paca":
			_enters("paca",PACA_AT)
			_aside()
		"edmundo": _enters("edmundo",EDMUNDO_AT)
		"suelta":
			if pigs.has("chris"): pigs["chris"]["node"].billete(false)
			Sfx.beep(660.0,0.08)
		"asoma":
			if pigs.has("bamboleos"):
				var b: Dictionary = pigs["bamboleos"]
				b["to"] = (pigs["chris"]["at"] as Vector2)+Vector2(0.62,0.3)
				b["wait"] = 0.0
		"sale":
			if folk.has("edmundo"): going.append([folk["edmundo"],Vector2(0.4,0.3),true])
	var who := ""
	var voice := "adult_m"
	var f = null
	if r[0]!="":
		var id: String = "paca" if r[0]=="p" else "edmundo"
		var n = G.named.get(id)
		if id=="edmundo" and (n==null or not is_instance_valid(n)): n = G.fondo_casa.edmundo
		who = n.shown_name() if n!=null and is_instance_valid(n) else G.folk_name(id)
		voice = String(n.voice) if n!=null and is_instance_valid(n) else ("old_f" if id=="paca" else "adult_m")
		f = folk.get(id)
	G.say(who,r[1],voice,_next_row,f)

## you get up from before the hole and turn to her (out of the picture, which is on the door just then)
func _aside() -> void:
	var at: Vector2 = _local(G.casa.senal_spot)+ASIDE
	var to: Vector2 = PACA_AT-at
	G.player.p = G.casa.INSIDE+at
	G.player.h = atan2(to.x,to.y)
	G.player.sync()
	G.player.reset_physics_interpolation()

## one of the two comes in by your door, which is open, and walks up to the hole
func _enters(id: String,to: Vector2) -> void:
	if folk.has(id): return
	var n = G.named.get(id)
	var look: Dictionary = G.fondo_casa.EDMUNDO_LOOK if id=="edmundo" else {}
	if n!=null and is_instance_valid(n) and n.get("look_data") is Dictionary and not (n.look_data as Dictionary).is_empty():
		look = n.look_data
	var from := Vector2(0.3 if id=="paca" else 0.6,0.5)
	var f = Fair.guest(G.casa,"epilogo_"+id,Vector3(from.x,0.0,from.y),0.0,look)
	folk[id] = f
	going.append([f,to,false])
	Sfx.noise(0.12,-18.0)

func _tell(dt: float) -> void:
	var i := 0
	while i<going.size():
		var w: Array = going[i]
		var f = w[0]
		if not is_instance_valid(f):
			going.remove_at(i)
			continue
		var at := Vector2(f.position.x,f.position.z)
		var d: Vector2 = (w[1] as Vector2)-at
		if d.length()<=WALK*dt:
			if w[2]: f.hide()
			else:                                      # (stopped: she looks at you, he at her)
				var whom: Vector2 = (_local(G.player.p) if f==folk.get("paca") else PACA_AT)-at
				f.h = atan2(whom.x,whom.y)
				f.sync()
			going.remove_at(i)
			continue
		at += d.normalized()*WALK*dt
		f.position = Vector3(at.x,0.0,at.y)
		f.h = atan2(d.x,d.y)
		f.sync()
		f.anim(true,dt,WALK)
		i += 1
	for id in folk:
		var s = folk[id]
		if is_instance_valid(s) and s.visible and not going.any(func(w): return w[0]==s): s.idle_tick(dt)
	_pigs_tick(dt)
	if not tracking.is_empty() and folk.has(tracking[0]) and is_instance_valid(folk[tracking[0]]):
		var head: Vector3 = (folk[tracking[0]] as Node3D).global_position+Vector3(0.0,float(tracking[3]),0.0)
		_frame(tracking[1],head,tracking[2])      # (the picture follows whoever is walking in)
	if is_instance_valid(card):
		_card_tick(dt)

func _frame(eye: Vector3,focus: Vector3,fov := 44.0) -> void:
	if previous.is_empty():
		previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.beacon.visible]
	G.beacon.hide()
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.fov = fov
	G.cam.look_at(focus)

## the pictures, in the house's own metres: the hole is in the back wall (z = 6), your door at z = 0
func _shot(id: String) -> void:
	var s: Vector2 = _local(_sign())
	var deep: float = s.y
	tracking = []
	G.player.visible = id!="hueco" and id!="gorrino"      # (those two are what you see, on your knees before the hole)
	match id:
		"hueco": _frame(_world(s.x,0.95,deep-1.0),G.casa.hueco_at,46.0)
		"gorrino":
			var snout: Vector3 = G.casa.hueco_at+Vector3(0.0,-0.1,0.5)
			if pigs.has("chris"):
				var g = pigs["chris"]["node"]
				snout = (g as Node3D).global_transform*Vector3(0.0,float(g.alto())*0.62,float(g.largo())*0.5)
			_frame(_world(s.x-0.06,1.02,deep-0.72),snout,30.0)
		"entra": _frame(_world(s.x-1.25,1.6,4.2),_world(0.5,1.1,1.6),50.0)       # (the door, from past you)
		"paca": _follow("paca",_world(s.x-1.15,1.4,3.6),PACA_AT,40.0,0.95)       # (from your left, your shoulder in it)
		"edmundo": _follow("edmundo",_world(1.9,1.45,deep-0.3),EDMUNDO_AT,45.0,1.0)
		"trio": _frame(_world(0.6,2.3,0.8),_world(-0.3,0.9,5.4),56.0)            # (from the door, high: the three of you and the hole)
		"pared": _frame(_world(-0.2,1.5,2.6),_world(s.x+0.15,0.75,deep),42.0)    # (the back wall, the hole between the two of you)

## a picture of one of the two, from a place that is clear of them and of you, turning with them as they walk in
func _follow(id: String,eye: Vector3,stands: Vector2,fov: float,high: float) -> void:
	tracking = [id,eye,fov,high]
	var at: Vector3 = (folk[id] as Node3D).global_position if folk.has(id) and is_instance_valid(folk[id]) else _world(stands.x,0.0,stands.y)
	_frame(eye,at+Vector3(0.0,high,0.0),fov)

# ---------------- the last picture: «Creado por LomoXGames» ----------------
func _card() -> void:
	if not on: return
	var root: Control = G.hud.root
	var view: Vector2 = root.get_viewport_rect().size
	var k: int = maxi(1,int(view.y/720.0))         # (whole numbers, no smoothing: it is drawn dot by dot)
	card = ColorRect.new()
	(card as ColorRect).color = Color.BLACK
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(card)
	var y: float = view.y*0.5-190.0*k
	var by := ART+"creado_"+String(Loc.lang)+".png"
	if ResourceLoader.exists(by):
		y = _put(load(by),4*k,view.x*0.5,y)
	else:                                          # (no drawn letters for this language: the game's own)
		var l := Label.new()
		l.text = Loc.t("ep_creado")
		l.add_theme_font_size_override("font_size",30*k)
		l.add_theme_color_override("font_color",Color(1.0,0.965,0.878))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0.0,y)
		l.size = Vector2(view.x,40.0*k)
		card.add_child(l)
		y += 40.0*k
	y += 44.0*k
	y = _put(load(LOGO),k,view.x*0.5,y)
	y += 60.0*k
	var strip: Texture2D = load(ART+"lomorsin_hoja.png") if ResourceLoader.exists(ART+"lomorsin_hoja.png") else null
	var name_tex: Texture2D = load(ART+"lomoxsoft.png") if ResourceLoader.exists(ART+"lomoxsoft.png") else null
	var side := 0.0
	if strip!=null:
		side = float(strip.get_width())/6.0
		mascot = AtlasTexture.new()
		mascot.atlas = strip
		mascot.region = Rect2(0,0,side,float(strip.get_height())/4.0)
	var wide: float = side*k+(28.0*k+name_tex.get_width()*4.0*k if name_tex!=null else 0.0)
	var x: float = view.x*0.5-wide*0.5
	if mascot!=null:
		var m := TextureRect.new()
		m.texture = mascot
		m.stretch_mode = TextureRect.STRETCH_SCALE
		m.position = Vector2(x,y)
		m.size = Vector2(side*k,side*k)
		card.add_child(m)
		x += side*k+28.0*k
	if name_tex!=null:
		var t := TextureRect.new()
		t.texture = name_tex
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.size = Vector2(name_tex.get_width()*4.0*k,name_tex.get_height()*4.0*k)
		t.position = Vector2(x,y+(side*k-t.size.y)*0.5)
		card.add_child(t)
	card_t = 0.0
	G.hud.cine(false)
	_dim(0.0)

## a picture centred on x, its top at y, each dot `k` pixels; returns where it ends
func _put(tex: Texture2D,k: int,x: float,y: float) -> float:
	var t := TextureRect.new()
	t.texture = tex
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.size = Vector2(tex.get_width()*k,tex.get_height()*k)
	t.position = Vector2(x-t.size.x*0.5,y)
	card.add_child(t)
	return y+t.size.y

func _card_tick(dt: float) -> void:
	card_t += dt
	if mascot!=null:
		var n: int = int(card_t/FRAME_S)%FRAMES
		var w: float = mascot.region.size.x
		var h: float = mascot.region.size.y
		mascot.region = Rect2((n%6)*w,(n/6)*h,w,h)
	var press: bool = Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("m_accept")
	if dark_to==0.0 and (card_t>9.0 or (card_t>3.0 and press)):
		_dim(1.0,_over)

# ---------------- back to you ----------------
func _over() -> void:
	_strike()
	G.stats["ep_dia"] = int(G.day_n)
	G.chismes.mission_over("epilogo")              # (the town talks of it: chisme_epilogo)
	var framed: bool = G.muebles.gift("billete_enmarcado")
	G._save(G.save_si)
	G._show_step()
	_dim(0.0)
	G.hud.toast(Loc.t("ep_logro"),6.0)
	Sfx.jingle([523,659,784,1047,1319],0.11)
	if framed:
		G.get_tree().create_timer(6.5).timeout.connect(func():
			if not on and G.dlg==null: G.hud.toast(Loc.t("ep_t_billete"),6.0))

func _strike() -> void:
	on = false
	settled = 0
	rows = []
	row = -1
	for id in folk:
		var f = folk[id]
		if is_instance_valid(f):
			f.hide()
			f.queue_free()
	folk.clear()
	going.clear()
	if is_instance_valid(card): card.queue_free()
	card = null
	mascot = null
	if pigs.has("chris"): pigs["chris"]["node"].billete(false)
	tracking = []
	G.player.visible = true
	G.muebles.clear_back()
	if stood.size()==2:                            # (what was moved is back: you too, where you stood)
		G.player.p = stood[0]
		G.player.h = stood[1]
		G.player.sync()
		G.player.reset_physics_interpolation()
	stood = []
	G.cam_fixed = null
	if not previous.is_empty():
		G.cam_pos = previous[0]
		G.cam_look = previous[1]
		G.cam.global_transform = previous[2]
		G.cam.fov = previous[3]
		G.beacon.visible = previous[4]
		previous.clear()
	G.hud.cine(false)
	G.cine_lock = false
	G.clock_hold = false

# ---------------- the two pigs ----------------
func _lustre(id: String) -> int:
	return clampi(int(G.folk.trust(id)/G.folk.MARK),0,3)

func _no_pigs() -> void:
	for id in pigs:
		var g = pigs[id]["node"]
		if is_instance_valid(g): g.queue_free()
	pigs.clear()

## the two of them, in the sty behind your wall: with the hole open, one at its far end and the other by him
func _pigs_build() -> void:
	_no_pigs()
	var c = G.casa
	if c==null or c.gorrino_at==Vector2.ZERO:
		return
	var by: Vector2 = _local(c.gorrino_at)
	var area := Rect2(_local(c.gorrinos_area.position),c.gorrinos_area.size)
	for i in PIGS.size():
		var id: String = PIGS[i]
		var g = Pig.new()
		c.add_child(g)
		g.build(i,_lustre(id))
		var at: Vector2 = by if i==0 else area.position+area.size*Vector2(0.75,0.7)
		if stage()>=2 and i==0:
			at = area.position+area.size*Vector2(0.3,0.35)
		var h: float = PI if i==0 and stage()==1 else 2.4
		g.position = Vector3(at.x,0.0,at.y)
		g.rotation.y = h
		g.anim("mastica" if i==0 and stage()==1 else "quieto")
		pigs[id] = {"node":g,"at":at,"h":h,"to":at,"wait":2.0+3.0*i,"does":"","made":stage()}

func pig_head(id: String):
	if not pigs.has(id) or not is_instance_valid(pigs[id]["node"]) or not _home():
		return null
	var g: Node3D = pigs[id]["node"]
	return g.global_position+Vector3(0.0,float(g.alto())+0.35,0.0)

## each frame in the house: they are there while you are (and built again when the house is)
func _pigs_tick(dt: float) -> void:
	if not _home() or stage()<1:
		if not pigs.is_empty(): _no_pigs()
		return
	if pigs.is_empty() or not is_instance_valid(pigs[PIGS[0]]["node"]) or int(pigs[PIGS[0]]["made"])!=stage():
		_pigs_build()
		if pigs.is_empty(): return
	var c = G.casa
	var area := Rect2(_local(c.gorrinos_area.position),c.gorrinos_area.size)
	for id in pigs:
		var s: Dictionary = pigs[id]
		var g = s["node"]
		var d: Vector2 = (s["to"] as Vector2)-(s["at"] as Vector2)
		var step: float = float(g.velocidad)*dt
		if d.length()>step:                        # (on his way: he turns to it and walks)
			var want: float = atan2(d.x,d.y)
			s["h"] = lerp_angle(float(s["h"]),want,1.0-exp(-4.0*dt))
			if absf(angle_difference(float(s["h"]),want))<0.7:
				s["at"] = (s["at"] as Vector2)+d.normalized()*step
			g.anim("anda")
		else:
			if s["does"]=="pila":                    # (at the trough, its head down into it)
				s["h"] = lerp_angle(float(s["h"]),0.0,1.0-exp(-4.0*dt))
				g.comida = c.COMEDERO_ALTO
				g.anim("come")
			elif s["does"]=="come":                  # (what you have thrown him, off the floor)
				g.comida = 0.0
				g.anim("come")
			elif stage()==1 and id=="chris":
				g.anim("mastica")
			else:
				g.anim("mastica" if int(s["wait"])%2==1 and s["does"]=="rumia" else "quieto")
			s["wait"] = float(s["wait"])-dt
			if float(s["wait"])<=0.0 and stage()>=2 and not on:
				_wander(id,s,area)
		g.position = Vector3((s["at"] as Vector2).x,0.0,(s["at"] as Vector2).y)
		g.rotation.y = float(s["h"])

## where next: a turn about the sty, a while chewing, or to the trough (one at a time, and never onto the other)
func _wander(id: String,s: Dictionary,area: Rect2) -> void:
	var other: Dictionary = pigs[PIGS[1] if id==PIGS[0] else PIGS[0]]
	var trough: Vector2 = _local(G.casa.comedero)
	var pick := randf()
	s["does"] = ""
	if pick<0.2 and other["does"]!="pila" and (other["at"] as Vector2).distance_to(trough)>1.0:
		s["to"] = trough
		s["does"] = "pila"
		s["wait"] = randf_range(5.0,9.0)
		return
	if pick<0.5:
		s["does"] = "rumia"
		s["wait"] = randf_range(3.0,6.0)
		return
	for tries in 6:
		var to: Vector2 = area.position+Vector2(randf(),randf())*area.size
		if to.distance_to(other["at"])>0.95 and to.distance_to(other["to"])>0.95:
			s["to"] = to
			break
	s["wait"] = randf_range(1.5,4.0)

## what the button does by one of them now: his hello of the day, then something to eat if you carry it
func _next(id: String) -> String:
	var day: int = int(G.day_n)
	if int((G.stats.get("ep_hola",{}) as Dictionary).get(id,-1))!=day:
		return "hola"
	if int((G.stats.get("ep_come",{}) as Dictionary).get(id,-1))!=day and _food()!="":
		return "come"
	return "nada"

## what goes out of your bag for them: any food first, ham after it, and saffron only if there is nothing else
func _food() -> String:
	var inv: Dictionary = G.stats.get("inv",{})
	for id in inv:
		if int(inv[id])>0 and (String(id) in FOOD or String(id) in Goods.MEALS):
			return String(id)
	for id in HAM:
		if int(inv.get(id,0))>0:
			return id
	return "azafran" if int(G.saffron)>0 else ""

func _pig_act(id: String) -> void:
	if not pigs.has(id): return
	var s: Dictionary = pigs[id]
	var day: int = int(G.day_n)
	var to: Vector2 = (s["at"] as Vector2)-_local(G.player.p)
	G.player.h = atan2(to.x,to.y)
	G.player.sync()
	match _next(id):
		"hola":
			var said: Dictionary = G.stats.get("ep_hola",{})
			said[id] = day
			G.stats["ep_hola"] = said
			s["to"] = s["at"]                        # (he stops, and turns his snout to you)
			s["h"] = atan2(-to.x,-to.y)
			s["does"] = "rumia"
			s["wait"] = 3.0
			Sfx.beep(180.0,0.09,2,-12.0,-30.0)
			G.comunidad.meet(id)
			G.folk.add(id,TRUST)
		"come":
			var what := _food()
			if what=="": return
			G.inventario.remove_item(what,1)
			var fed: Dictionary = G.stats.get("ep_come",{})
			fed[id] = day
			G.stats["ep_come"] = fed
			s["to"] = s["at"]
			s["h"] = atan2(-to.x,-to.y)
			s["does"] = "come"
			s["wait"] = 4.0
			Sfx.noise(0.1,-16.0)
			G.hud.toast(Loc.t("ep_t_azafran" if what=="azafran" else ("ep_t_jamon" if what in HAM else "ep_t_come")),4.0)
			G.folk.add(id,TRUST)
		_:
			if _food()=="" and said_none!=day and int((G.stats.get("ep_come",{}) as Dictionary).get(id,-1))!=day:
				said_none = day
				G.hud.toast(Loc.t("ep_t_sin_comida"),4.0)
			Sfx.beep(180.0,0.09,1,-14.0,-30.0)
	var g = s["node"]
	if is_instance_valid(g) and int(g.lustre)!=_lustre(id):
		g.set_lustre(_lustre(id))                  # (a mark of trust more: he has put on lustre)

# ---------------- the Paca, afterwards (game.gd talk_to): a word about them, once a day ----------------
func talk(n) -> bool:
	if n==null or String(n.id)!="paca" or stage()<2 or on or int(G.stats.get("ep_paca",-1))==int(G.day_n):
		return false
	var lines: Array = Loc.t("ep_paca_despues")
	var fed: Dictionary = G.stats.get("ep_come",{})
	var today: bool = PIGS.all(func(id): return int(fed.get(id,-1))==int(G.day_n))
	G.stats["ep_paca"] = int(G.day_n)
	G.say(n.shown_name(),lines[1 if today else 0],n.voice,null,n)
	return true

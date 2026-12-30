extends "res://scripts/probador.gd"
## Same input and typography as the wardrobe, but the only preview is the seated
## figure in the salon. Keep the saved head unchanged until a cut is confirmed.
const STYLE := 10
const BEARD := 8
const STUBBLE := 23
const HAIR := 4
const ROWS := 7
const JADE := Color("153f3cf5")
const GOLD := Color("ffda91")
const MINT := Color("b4d8c9")
const FIG = preload("res://scripts/chara.gd")

var game
var swivel: Node3D
var rest_angle: float
var stylist
var station: Vector2
var facing: float
var fov: float
var comb: Node3D
var hand: Vector3
var elapsed := 0.0
var store: String
var rates: Dictionary
var cost: int:
	get:
		if not rates.has("beard"):
			return rates.cut
		# Charge only for changes kept in the preview. Colour is included in
		# either service. On its own it follows the hair, or a bald man's beard.
		var hair: bool = outfit[STYLE] != original[STYLE]
		var beard: bool = outfit[BEARD] != original[BEARD] or outfit[STUBBLE] != original[STUBBLE]
		if hair and beard:
			return rates.get("both",rates.cut+rates.beard)
		if beard:
			return rates.beard
		if hair:
			return rates.get("fade",rates.cut) if outfit[STYLE] in Creator.GRUTA_FADES else rates.cut
		return rates.beard if outfit[STYLE] == bald else rates.cut
var trying := false
var close_up := 0.0
var beard_focus := 0.0
var original: Array
var bald := -1

func begin(g,chair: Node3D,n,tariff: Dictionary) -> void:
	game = g
	swivel = chair
	rest_angle = chair.rotation.y
	stylist = n
	station = n.p
	facing = n.h
	fov = g.cam.fov
	store = g.shop_ropa.store
	rates = tariff
	physique = g.fisico.shape()
	bald = Creator.OPTIONS[STYLE].values.find(FIG.CALVO)
	for i in Creator.OPTIONS[HAIR].values.size():
		if Creator.OPTIONS[HAIR].values[i] != null:
			dyes.append(i)
	original = Creator.clean(g.look_sel)
	original[0] = Creator.NOTHING[0]
	original[Creator.CARETA] = 0
	if not original[HAIR] in dyes:
		original[STYLE] = bald
		original[HAIR] = dyes[0]
	outfit = original.duplicate()
	_section(STYLE)
	var p := chair.global_position
	g.sit_down({"p":Vector2(p.x,p.z),"y":p.y+.687,"h":rest_angle+PI})
	n.tick_bark(30.0)
	var offset := Vector3(-1.22,0,.44).rotated(Vector3.UP,rest_angle)
	n.p = Vector2(p.x+offset.x,p.z+offset.z)
	n.h = atan2(p.x-n.p.x,p.z-n.p.y)
	n.sync()
	hand = n._hr.position
	comb = _comb()
	n._hr.get_parent().add_child(comb)
	_model()
	frame(0)
	queue_redraw()

# The retired three-day beard is now an independent layer in the creator.
# Changing tabs only changes the cursor, never the other half of the preview.
func _section(slot: int) -> void:
	option = slot
	items = []
	if slot==STYLE and store=="gruta":
		items.append_array(Creator.GRUTA_FADES)
	for i in Creator.OPTIONS[slot].values.size():
		# Retain a previous fade when visiting another shop for a shave.
		if not Creator.skipped(slot,i) or (slot==STYLE and store!="gruta" and i==original[STYLE] and i in Creator.GRUTA_FADES):
			items.append(i)
	index = maxi(0,items.find(outfit[slot]))

func _has_beard() -> bool:
	return outfit[BEARD] != 0 or outfit[STUBBLE] != 0

func _can_dye() -> bool:
	return outfit[STYLE] != bald or _has_beard()

func _comb() -> Node3D:
	var prop := preload("res://scripts/obra.gd").new()
	prop.box(-.025,.04,-.045,.05,.402,.052,0xef9946)
	for i in 12:
		prop.box(-.015,.15+i*.025,0,.03,.013,.091,0xf5b058)
	prop._commit()
	return prop

func _model() -> void:
	var holder: Node3D = game.sitting.fig
	for node in holder.get_children():
		holder.remove_child(node)
		node.queue_free()
	var actor := FIG.new()
	holder.add_child(actor.sit(_look(outfit),false))
	actor.free()

func frame(dt: float) -> void:
	close_up = lerpf(close_up,1.0 if trying else 0.0,1.0-exp(-10.0*dt))
	beard_focus = lerpf(beard_focus,1.0 if trying and option==BEARD else 0.0,1.0-exp(-10.0*dt))
	elapsed += dt
	var reach := Vector3(.21,1.08,.701) if store in ["tinf_barberia","gruta","dario"] else Vector3(.43,1.04,.47)
	stylist._hr.position = reach+Vector3.UP*.04*sin(elapsed*3)
	comb.position = stylist._hr.position
	comb.rotation.x = .33+.08*sin(elapsed*3)
	swivel.rotation.y = rest_angle+PI+game._face_turn
	game.player.h = swivel.rotation.y
	game.player.sync()
	var center := swivel.global_position
	var camera: Camera3D = game.cam
	camera.fov = lerpf(44.0,34.0,close_up)
	camera.position = center+Vector3(.32,2.08,-3.35+.51*close_up).rotated(Vector3.UP,rest_angle)
	camera.look_at(center+Vector3(.54-.17*close_up,1.31+.42*close_up-.15*beard_focus,.12).rotated(Vector3.UP,rest_angle))

func _finish(cut: bool) -> void:
	if cut:
		game.money -= cost
		game.shop_ropa.bought = 1
		for slot in [STYLE,BEARD,STUBBLE]:
			game._armario_was[slot] = outfit[slot]
		if _can_dye():
			game._armario_was[HAIR] = outfit[HAIR]
		game._refresh_counts()
		game.shop_ropa.bye = game.shop_ropa.bye.trim_suffix("_bye")+"_bought"
		Sfx.jingle([659,784,988],.07)
	swivel.rotation.y = rest_angle
	comb.queue_free()
	stylist._hr.position = hand
	stylist.p = station
	stylist.h = facing
	stylist.sync()
	game.cam.fov = fov
	game.stand_up()
	game._close_armario(false)

func _changed() -> bool:
	for slot in [STYLE,BEARD,STUBBLE]:
		if outfit[slot] != original[slot]:
			return true
	return _can_dye() and outfit[HAIR] != original[HAIR]

func choose(what: String) -> void:
	if what in ["turn_left","turn_right"]:
		game._face_turn += PI/4 if what=="turn_right" else -PI/4
		return
	message = ""
	if what in ["hair","beard"]:
		_section(BEARD if what=="beard" else STYLE)
	elif what == "stubble":
		if not trying or option != BEARD:
			return
		outfit[STUBBLE] = 1-outfit[STUBBLE]
		_model()
	elif what == "back":
		if not trying:
			_finish(false)
			return
		trying = false
		outfit = original.duplicate()
		game._face_turn = 0.0
		_model()
	elif what == "accept" and trying:
		if not _changed():
			receipt(Loc.t("pelu_actual"))
		elif game.money < cost:
			receipt(Loc.t("t_ropa_poor") % cost,true)
			Sfx.beep(196,.12,1,-16)
		else:
			_finish(true)
		return
	elif what.begins_with("col_") or what.begins_with("dye_"):
		if not trying or not _can_dye():
			return
		var at := posmod(dyes.find(outfit[HAIR])+(1 if what=="col_next" else -1),dyes.size())
		if what.begins_with("dye_"):
			at = int(what.substr(4))
			if at < 0 or at >= dyes.size():
				return
		outfit[HAIR] = dyes[at]
		_model()
	else:
		match what:
			"up","left": index = posmod(index-1,items.size())
			"down","right": index = (index+1)%items.size()
			"accept": trying = true
			_:
				if not what.begins_with("pick_"):
					return
				var at := int(what.substr(5))
				if at < 0 or at >= items.size():
					return
				index = at
				trying = true
		if trying:
			outfit[option] = items[index]
			_model()
	Sfx.beep(520,.035,1,-19)
	queue_redraw()

func spot(p: Vector2) -> String:
	var local := get_global_transform().affine_inverse()*p
	return "panel" if local.x < 503 or _at(local)!="" else "turn"

func _page(step: int) -> String:
	return "up" if step<0 else "down"

func input_event(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_TAB:
				choose("beard" if option==STYLE else "hair")
				return true
			KEY_B:
				choose("stubble")
				return true
			KEY_V:
				return false
	if e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				choose("beard" if option==STYLE else "hair")
				return true
			JOY_BUTTON_Y:
				choose("stubble")
				return true
			JOY_BUTTON_RIGHT_STICK:
				return false
	return super.input_event(e)

func _control(id: String,title: String,r: Rect2,primary := false) -> void:
	hit[id] = r
	_panel(r,GOLD if primary else (JADE if id.begins_with("turn_") else Color("ffffff17")),10)
	_text(title,r.grow(-6),25,JADE if primary else PAPER,sans)

func _draw() -> void:
	if game==null:
		return
	hit.clear()
	var h := 562 if trying else 698
	var y := 51
	_panel(Rect2(36,y+6,454,h),Color("0c1a173e"),20)
	_panel(Rect2(36,y,454,h),JADE,20,Color("d9b685"),2)
	_text(stylist.shown_name() if store=="gruta" else Loc.t("moda_"+store),Rect2(64,68,386,59),43,GOLD,pen,true)
	var prices: String = Loc.t("tinf_barberia_precio") % [rates.cut,rates.beard] if rates.has("beard") else Loc.t("pelu_precio") % cost
	if rates.has("fade"):
		prices = Loc.t("gruta_precio") % [rates.fade,rates.cut,rates.beard]
	_text(prices,Rect2(65,129,386,32),19 if rates.has("fade") else 22,PAPER,sans,true)
	draw_line(Vector2(62,179),Vector2(464,179),Color("ffffff55"),1.5)
	_control("hair",Loc.t("pelu_pelo"),Rect2(59,193,157,52),option==STYLE)
	_control("beard",Loc.t("pelu_barba"),Rect2(223,193,157,52),option==BEARD)
	_text("%d / %d"%[index+1,items.size()],Rect2(382,193,90,52),20,GOLD,sans)
	if trying:
		_control("left","‹",Rect2(60,262,58,60))
		_control("right","›",Rect2(408,262,58,60))
		_text(names[option][outfit[option]],Rect2(124,262,278,60),32,PAPER,sans)
		if option==BEARD:
			var key := "" if Touch.on else ((Controls.pad_label("y") if Controls.pad else "B")+"   ")
			_control("stubble",key+Loc.t("pelu_sombra")+("   ✓" if outfit[STUBBLE] else "   –"),Rect2(60,335,406,53),bool(outfit[STUBBLE]))
		else:
			var beard: String = names[BEARD][outfit[BEARD]]
			if outfit[STUBBLE]:
				beard = beard+"  +  "+Loc.t("pelu_sombra") if outfit[BEARD] else Loc.t("pelu_sombra")
			_text(beard,Rect2(62,335,402,53),24,MINT,sans)
		if _can_dye():
			_text(Loc.t("pelu_conjunto" if _has_beard() and outfit[STYLE]!=bald else "pelu_tinte"),Rect2(62,399,394,34),21,MINT,sans,true)
			for i in dyes.size():
				var p := Vector2(87+i*50,470)
				hit["dye_%d"%i] = Rect2(p-Vector2(24,28),Vector2(48,56))
				if dyes[i]==outfit[HAIR]:
					draw_arc(p,21,0,TAU,32,GOLD,4,true)
				draw_circle(p,16,Creator.swatch(HAIR,dyes[i]),true,-1,true)
		_control("back",Loc.t("pelu_otro"),Rect2(60,526,160,62))
		_control("accept",Loc.t("pelu_accept")%cost if _changed() else Loc.t("pelu_actual"),Rect2(230,526,236,62),_changed())
		if message!="":
			_panel(Rect2(37,625,452,65),RED if poor else JADE,14)
			_text(message,Rect2(49,629,428,56),23,PAPER,sans,false,true)
	else:
		first = clampi(index-3,0,items.size()-ROWS)
		for j in ROWS:
			var i := first+j
			var r := Rect2(59,251+j*55,408,53)
			hit["pick_%d"%i] = r
			if i==index:
				_panel(r,GOLD,9)
			var ink := JADE if i==index else PAPER
			_text(names[option][items[i]],Rect2(79,r.position.y,324,53),26,ink,sans,true)
			if items[i]==original[option]:
				_text("✓",Rect2(407,r.position.y,40,53),25,ink,sans)
		_control("up","▲",Rect2(59,658,60,62))
		_control("down","▼",Rect2(124,658,60,62))
		_control("back",Loc.t("pelu_salir"),Rect2(193,658,146,62))
		_control("accept",Loc.t("pelu_ver"),Rect2(348,658,119,62),true)
	_control("turn_left","‹",Rect2(1138,678,72,64))
	_control("turn_right","›",Rect2(1328,678,72,64))
	_panel(Rect2(1212,678,114,64),JADE,10)
	_text(Loc.t("fit_hints")[2],Rect2(1218,678,102,64),23,PAPER,sans)
	if not Touch.on:
		var pad := Controls.pad
		var hints := [("↕  "+Loc.t("fit_hints")[1]), (Controls.pad_label("rs") if pad else "Q E")+"  "+Loc.t("fit_hints")[2]]
		hints.append((Controls.pad_label("rb") if pad else "Tab")+"  "+Loc.t("pelu_seccion"))
		if trying and _can_dye():
			hints.append((Controls.pad_label("lt")+" "+Controls.pad_label("rt") if pad else "Z X")+"  "+Loc.t("pelu_tinte"))
		hints.append((Controls.pad_label("a") if pad else Controls.glyph("ok"))+"  "+Loc.t("fit_hints")[3])
		hints.append((Controls.pad_label("b") if pad else "Esc")+"  "+Loc.t("c_back"))
		_panel(Rect2(36,763,1368,42),JADE,10)
		for i in hints.size():
			var w := 1368.0/hints.size()
			_text(hints[i],Rect2(39+w*i,763,w-6,42),20,PAPER,sans)

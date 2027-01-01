## 0.6.6 · the close (guion/fable/cierre.md, approved 26 Dec 2026). The night after the square you sleep. In the morning
## you step out of your door and two people of the street, of those who used to ask whose you were, greet you by your
## name. The phone rings: the Paca, two steps away, looking the other way, wants an errand done. You sigh. MATRITELLUS,
## painted, over the opening's flight run backwards, with the credits going up. And the street is yours again.
##
## Kept in stats.cierre: "duerme" (set by descansemos.gd when the square empties) → "sal" (the first time you wake at
## home) → "hecho" (the credits over: the story is whole). Nothing is saved inside the scene: cut short, it is told again.
## Texts: fin_*. The errand of the oil (cierre.md §6) and the furniture coming back (§8) are not in this file yet.
extends RefCounted

const Fair = preload("res://scripts/feria_mazo.gd")
const ORDER := ["duerme","sal","hecho"]
const GLIDE := 9.0                 # the opening's own glide, a shot (game.gd, phase "flyover")
const ROLL := 44.0                 # the credits: pixels a second
const SKIP := 1.0                  # seconds the button is held to skip them
const WALK := 1.25
const LANE := 0.8                  # the two of the street pass this far from you, on the kerb's side
const PACA := 2.3                  # her pavement of always: this far along from where you stand (game.gd _start_flyover)

## what ticks the credits and the flight: while they last the game's tick is the flyover's, which calls nobody
class Roll extends Control:
	var host
	func _process(dt: float) -> void:
		if host!=null: host.roll_tick(dt)

var G
var on := false                    # the scene is being told
var beat := ""                     # "", "vecina", "vecino", "ring", "call", "after", "fly"
var folk := {}                     # "vecina"/"vecino"/"paca" -> the figure
var going := []                    # [figure, where to, said]
var previous := []
var kept := {}                     # what the scene borrowed
var seen := -1                     # the line of the talk the picture was last set for
var sigh := -1.0
var turn := 1.0                    # you turning to her: 0..1
var turned := [0.0,0.0]            # from which heading to which
var outside := {}                  # who of the street came in from outside the picture
var quiet := false                 # nothing was being said the frame before (a press that shuts a line does not take the call)
var opening := []                  # the picture opening: [eye, focus, fov, eye, focus, fov, seconds gone, seconds]
var roll: Roll
var column: Control
var hint: Label
var bar: ColorRect
var shots := []
var shot_i := 0
var shot_t := 0.0
var dwell := GLIDE
var held := 0.0
var closing := false

var recao                          # the errand that comes after it (cierre_recao.gd)
var vuelven                        # and the furniture that comes back, a piece a morning (cierre_muebles.gd)

func _init(game) -> void:
	G = game
	recao = preload("res://scripts/cierre_recao.gd").new(game)
	vuelven = preload("res://scripts/cierre_muebles.gd").new(game)

## a new game, a game loaded, the title: nothing of the scene is left standing
func reset() -> void:
	recao.reset()
	vuelven.reset()
	if on: _strike(false)
	on = false
	beat = ""
	closing = false

# ---------------- where it stands ----------------
func available() -> bool:
	return G.descansemos!=null and G.descansemos.done() and not G.chavisca and not G.coop

func stage() -> String:
	return String(G.stats.get("cierre","duerme")) if available() else ""

func done() -> bool:
	return G.stats.get("cierre","")=="hecho"

func active() -> bool:
	return stage() in ["duerme","sal"]

func objective() -> String:
	match stage():
		"duerme": return Loc.t("obj_sleep")
		"sal": return Loc.t("fin_obj_sal")
	return Loc.t("log_done")

## the arrow: to your door while you are out and it is bed you want; none inside, where the bed and the door are in sight
func visit() -> Array:
	if not active():
		return recao.visit()
	var text := objective()
	if stage()=="duerme" and not G.indoors and MapData.town=="":
		return [text,G.entradas.spot(G.casa,false) if G.casa!=null else _door()]
	return [text,null]

func givers(free_hands: bool) -> Array:
	return recao.givers(free_hands)

## the objective and the arrow are this script's: the night and the morning of the close, and then the errand
func guides() -> bool:
	return active() or (recao.active() and MapData.town=="")

## game.gd: somebody talked to, the co-op's gate, a knock in the car
func talk(n) -> bool:
	return recao.talk(n)

func gate() -> bool:
	return recao.gate()

func crashed(car,impact: float) -> void:
	recao.crashed(car,impact)

## the piece left at your door: the prompt and the action
func here() -> String:
	return vuelven.here()

func prompt() -> String:
	return vuelven.prompt()

func interact() -> void:
	vuelven.interact()

## game.gd _wake_up, before it saves: the first sleep in your own house after the square is the night of the story
func woke() -> void:
	vuelven.woke()
	if stage()=="duerme" and MapData.town=="" and (G.casa==null or (G.indoors and G.inside_of==G.casa)):
		G.stats["cierre"] = "sal"

# ---------------- the street by your door ----------------
func _door() -> Vector2:
	return G.casa.out_spawn if G.casa!=null else G.places["home"]["p"]

## where you stand: the spot the game began at
func _spot() -> Vector2:
	return G._home_pavement if G._home_pavement!=Vector2.ZERO else _door()

func _along() -> Vector2:
	var u = G._start.get("u") if G._start!=null else null
	return (u as Vector2).normalized() if u is Vector2 and (u as Vector2).length()>0.1 else Vector2(1,0)

## from your pavement straight out to the middle of the street
func _out() -> Vector2:
	var u := _along()
	var mid = G._start.get("p") if G._start!=null else null
	if mid is Vector2:
		var d: Vector2 = (mid as Vector2)-_spot()
		d -= u*d.dot(u)
		if d.length()>0.3:
			return d.normalized()
	return Vector2(-u.y,u.x)

func _heading(from: Vector2,to: Vector2) -> float:
	var d := to-from
	return atan2(d.x,d.y)

func _up(p: Vector2,y: float) -> Vector3:
	return MapData.at(p,y)

## the hour's greeting: morning, afternoon, night
func _hour() -> int:
	return 0 if G.clock>=6.0 and G.clock<14.0 else (1 if G.clock>=14.0 and G.clock<21.0 else 2)

## your name where the line has it; in a game with no Padrón, what anybody would call you
func _yours(line: String) -> String:
	var nm: String = G.padron.player_name() if G.padron!=null else ""
	return line.replace("{nombre}",nm if nm!="" else String(Loc.t("fin_sin_nombre")))

## what the people of the street say aloud as they pass you, once the close is over: two of the hour and two of any
## hour, by your name (padron.gd whispers)
func greetings() -> Array:
	var pairs: Array = Loc.t("fin_saludo")
	var out: Array = []
	for w in (pairs[_hour()] as Array)+(pairs[3] as Array):
		out.append(_yours(String(w)))
	return out

# ---------------- every frame ----------------
func tick(dt: float) -> void:
	if on:
		_tell(dt)
	elif stage()=="sal" and _clear():
		_begin()
	elif done():
		recao.tick(dt)
	if not on: vuelven.tick(dt)

## out in your street, on foot, with nothing else going on
func _clear() -> bool:
	return G.phase in ["play","free"] and not G.indoors and G.in_car==null and G.dlg==null and G._ask==null and not G.cine_lock \
		and G.side==null and G.phone_call==null and MapData.town=="" and G.player.p.distance_to(_door())<9.0

func _begin() -> void:
	on = true
	turn = 1.0
	beat = ""
	seen = -1
	sigh = -1.0
	quiet = false
	opening = []
	G.cine_lock = true
	G.clock_hold = true
	kept = {"rain":G.raining,"cars":[]}
	if G.raining: G.set_rain(false,99999.0)
	for car in G.cars:                             # (whatever is parked by your door is out of the picture while it lasts)
		if is_instance_valid(car) and car.visible and car!=G.in_car and (car.p as Vector2).distance_to(_spot())<18.0:
			kept["cars"].append(car)
			car.hide()
	G.hud.cine(true)
	G.hud.set_prompt("")
	G.hud.toast("")                                # (a notice left over from indoors)
	var me := _spot()
	G.player.p = me
	G.player.h = _heading(me,me+_out())
	G.player.sync()
	var paca = G.named.get("paca")                 # (hers is the two-shot: out of the first picture)
	if paca!=null and is_instance_valid(paca):
		kept["paca"] = [paca.away,paca.visible]
		paca.phone = false
		paca.away = true
		paca.hide()
	_shot("calle")
	G.say("",Loc.t("fin_escena")[0],"adult_m",_passes.bind("vecina"))

## a figure of the scene, stood on the street's own floor like the people of the town (chara.gd _sink)
func _figure(id: String,at: Vector2,face: float,look: Dictionary):
	var f = Fair.guest(G,"cierre_"+id,_up(at,0.0),face,look)
	f.p = at
	f.set_down = true
	f.sync()
	folk[id] = f
	return f

## one of the street comes along your pavement: she from behind the picture, he towards it
func _passes(who: String) -> void:
	if not on: return
	var me := _spot()
	var u := _along()
	var lane := me+_out()*LANE
	var from: Vector2 = lane+u*4.6 if who=="vecina" else lane-u*11.0      # (both come in over an edge of the picture)
	var to: Vector2 = lane-u*30.0 if who=="vecina" else lane+u*3.8
	var voice := "adult_f" if who=="vecina" else "old_m"
	var f = _figure(who,from,_heading(from,to),G._neighbour_look(voice))
	outside[who] = not G.cam.is_position_in_frustum(f.global_position+Vector3(0,1.3,0))
	going.append([f,to,false,who,voice])
	beat = who

func _greeted(who: String) -> void:
	if not on: return
	if who=="vecina":
		G.say("",Loc.t("fin_escena")[1],"adult_m",_passes.bind("vecino"))
	else:
		G.say("",Loc.t("fin_escena")[2],"adult_m",_rings)

func _rings() -> void:
	if not on: return
	if going.any(func(w): return w[3]=="vecino"):      # (he is still on his way out of the picture: a moment on your own)
		beat = "espera"
		return
	var paca = G.named.get("paca")
	if paca==null or not is_instance_valid(paca):
		_title()
		return
	var lines: Array = Loc.t("fin_paca_tel")
	var at := _spot()+_along()*PACA              # (out of the picture until it opens)
	var f = _figure("paca",at,_heading(at,at+_along()),(paca.look_data as Dictionary).duplicate(true))
	f.phone = true
	G.phone_call = {"npc":"paca","say":[lines[0],lines[1],lines[2]],"plain":true,"after":_hung,"ring":0.2,"on":false}
	G.hud.phone(true,paca.shown_name(),Loc.t("ph_incoming"),paca.look_data)
	beat = "ring"
	quiet = false
	G.say("",Loc.t("fin_escena")[3],"adult_m",func(): pass)

## the walkers, the phone, and the picture that goes with each line
func _tell(dt: float) -> void:
	var me := _spot()
	var u := _along()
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
			f.hide()
			going.remove_at(i)
			continue
		at += d.normalized()*WALK*dt
		f.p = at
		f.position = _up(at,0.0)
		f.h = atan2(d.x,d.y)
		f.sync()
		f.anim(true,dt,WALK)
		var near: float = (at-me).dot(u)
		if not w[2] and G.dlg==null and ((w[3]=="vecina" and near<-0.9) or (w[3]=="vecino" and near>-2.6)):
			w[2] = true
			var key := "fin_hola" if w[3]=="vecina" else "fin_otra"
			G.say(Loc.t("fin_n_"+w[3]),_yours(Loc.t(key)[_hour()]),w[4],_greeted.bind(w[3]),f)
		i += 1
	for n in G.npcs:                               # (nobody of the town shouts over this)
		if is_instance_valid(n) and n._bark_t>0.0: n.tick_bark(99.0)
	for y in G.recadera.youth:
		if is_instance_valid(y) and y.driver!=null and y.driver.is_barking(): y.driver.tick_bark(99.0)
	for id in folk:                                # (those standing breathe)
		var s = folk[id]
		if is_instance_valid(s) and s.visible and not going.any(func(w): return w[0]==s): s.idle_tick(dt)
	if not opening.is_empty():
		opening[6] = float(opening[6])+dt
		var k: float = smoothstep(0.0,1.0,clampf(float(opening[6])/float(opening[7]),0.0,1.0))
		_frame((opening[0] as Vector3).lerp(opening[3],k),(opening[1] as Vector3).lerp(opening[4],k),lerpf(opening[2],opening[5],k))
		if k>=1.0: opening = []
	if turn<1.0:                                   # (you turn to her as the picture opens)
		turn = minf(1.0,turn+dt/1.2)
		G.player.h = lerp_angle(turned[0],turned[1],smoothstep(0.0,1.0,turn))
		G.player.sync()
	var call = G.phone_call
	match beat:
		"espera":
			_rings()
		"ring":
			if call==null:                             # (hung up by something else: on with it)
				_hung()
			elif not call["on"]:                       # (no "left": nobody gives up, it rings until you take it)
				if quiet and G.dlg==null and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("m_accept")):
					G._answer_call()
				quiet = G.dlg==null
			if G.phone_call!=null and G.phone_call["on"]:
				beat = "call"
				seen = -1
		"call":
			var line: int = int(G.dlg["i"]) if G.dlg!=null else -1
			if line!=seen:
				seen = line
				if line==1:                             # (what you see, not what she says: no name on it)
					G.hud.set_dlg_name("")
					_reveal()
				elif line==2 and G.dlg!=null:
					var paca = G.named.get("paca")
					if paca!=null: G.hud.set_dlg_name(paca.shown_name(),G._speaker_colour(G.dlg.get("from")))
		"after":
			var line2: int = int(G.dlg["i"]) if G.dlg!=null else -1
			if line2!=seen:
				seen = line2
				if line2==1:
					_shot("tu")
					sigh = 0.0
	if sigh>=0.0:
		sigh += dt
		_sigh(sigh)

## the picture opens: she is two steps away, on her pavement of always, the phone at her ear, looking the other way
func _reveal() -> void:
	var me := _spot()
	var eye := _up(me+_along()*(PACA+2.6)+_out()*minf(2.4,_reach()),1.5)
	opening = [G.cam_pos,G.cam_look,G.cam.fov,eye,_up(me+_along()*1.2,1.3),44.0,0.0,1.8]
	turned = [G.player.h,_heading(me,me+_along())]
	turn = 0.0

## the call is over (game.gd _hang_up has put your phone away)
func _hung() -> void:
	if not on or beat=="after": return
	beat = "after"
	seen = -1
	var f = folk.get("paca")
	if f!=null and is_instance_valid(f):
		f.phone = false
		if f.has_method("glad_eyes"): f.glad_eyes(true)      # (chara.gd: glad eyes and no smile)
		opening = []
		_shot("paca")
	var lines: Array = Loc.t("fin_paca_tel")
	G.say("",[lines[3],lines[4]],"adult_m",_title)

## the head goes back as the air comes in, and down as it goes out
func _sigh(t: float) -> void:
	var me = G.player
	if me.neck==null:
		sigh = -1.0
		return
	var back := sin(clampf(t/1.2,0.0,1.0)*PI)
	var down := smoothstep(0.9,1.7,t)*(1.0-smoothstep(2.6,3.4,t))
	me.neck.rotation.x = -0.14*back+0.3*down
	if t>3.4:
		me.neck.rotation.x = 0.0
		sigh = -1.0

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

## the pictures of the scene
func _shot(id: String) -> void:
	var me := _spot()
	var u := _along()
	var out := _out()
	match id:
		"calle":                                   # from the street, you on your pavement and your front behind you, looking
			_frame(_up(me+u*1.6+out*minf(3.0,_reach()),1.55),_up(me-u*0.9,1.25),42.0)      # down it: her pavement is behind the picture
		"dos":                                     # the opening's last: across the street, the two of you on your pavement
			var pair := _pair()
			_frame(pair[1],pair[2],46.0)
		"paca":
			var at := me+u*PACA
			_frame(_up(at+u*2.3+out*1.9,1.5),_up(at,1.3),36.0)
		"tu":
			_frame(_up(me+u*2.5+out*minf(1.7,_reach()),1.5),_up(me,1.26),36.0)      # (from her side, she out of it)

## the middle of your street, in front of your door
func _mid() -> Vector2:
	var me := _spot()
	var mid = G._start.get("p") if G._start!=null else null
	if not (mid is Vector2):
		return me+_out()*3.0
	var u := _along()
	return (mid as Vector2)+u*(me-(mid as Vector2)).dot(u)

## the opening's last shot (game.gd _start_flyover): [high over the street, across the street from your door, what it looks at]
## how far out from your spot a camera may stand without going into the fronts across the street
func _reach() -> float:
	var mid := _mid()
	return (mid-_spot()).dot(_out())+minf(1.9,MapData.room_at(mid+_out()*2.0)+1.0)

func _pair() -> Array:
	var me := _spot()
	var u := _along()
	var out := _out()
	var home: Vector2 = me+u*1.15
	var mid := _mid()
	var across: float = minf(1.9,MapData.room_at(mid+out*2.0)+1.0)
	var stand: Vector2 = mid+out*across-u*6.0
	var high: Vector2 = mid+out*16.0-u*85.0
	var aim: Vector2 = home-out*1.2
	var gy: float = MapData.height(home)
	return [Vector3(high.x,gy+55.0,high.y),Vector3(stand.x,gy+2.3,stand.y),Vector3(aim.x,gy+1.7,aim.y)]

# ---------------- MATRITELLUS, the flight back and the credits ----------------
func _title() -> void:
	if not on: return
	beat = "title"
	_shot("dos")
	G.say("",Loc.t("fin_titulo")[0],"adult_m",_fly)

## the opening's five shots (game.gd _start_flyover) the other way round, each run from its end to its start:
## your street, the mill, a terrace, the square, the church
func _flight() -> Array:
	var church: Vector2 = G._title_center
	var plaza: Vector2 = MapData.poi("Plaza del Ayuntamiento")
	var mill: Vector2 = MapData.poi("Molino")
	var bar: Vector2 = G.props.terrazas[1]["p"] if G.props.terrazas.size()>1 else plaza
	var shot := func(c: Vector2,from: Vector2,h0: float,to: Vector2,h1: float,look_h: float) -> Array:
		var gy: float = MapData.height(c)
		return [Vector3(c.x+from.x,gy+h0,c.y+from.y),Vector3(c.x+to.x,gy+h1,c.y+to.y),Vector3(c.x,gy+look_h,c.y)]
	var list: Array = [
		shot.call(church,Vector2(-150,110),95.0,Vector2(40,90),60.0,8.0),
		shot.call(plaza,Vector2(45,40),26.0,Vector2(-30,30),15.0,5.0),
		G._terraza_shot(bar,shot),
		shot.call(mill,Vector2(60,40),22.0,Vector2(-45,40),14.0,7.0),
		_pair()]
	var mine: Array = G._fly_shots
	G._fly_shots = list
	G._fly_in_reach()                              # (a phone's fog: each shot comes in to where the town is still drawn)
	list = G._fly_shots
	G._fly_shots = mine
	var back: Array = []
	for i in range(list.size()-1,-1,-1):
		back.append([list[i][1],list[i][0],list[i][2]])
	return back

func _fly() -> void:
	if not on: return
	beat = "fly"
	shots = _flight()
	shot_i = -1
	held = 0.0
	closing = false
	G.cam_fixed = null
	G.hud.title_reset()
	G.hud.title_name_in()
	roll = Roll.new()
	roll.host = self
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)
	roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	G.hud.root.add_child(roll)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation",4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view: Vector2 = roll.get_viewport_rect().size
	var wide := 560.0
	var window := Control.new()                    # (between the black bars: the text comes out of one and goes into the other)
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.position = Vector2(0.0,G.hud.CINE_BAR)
	window.size = Vector2(view.x,view.y-2.0*G.hud.CINE_BAR)
	roll.add_child(window)
	var fall := Gradient.new()                     # (a shade under the text, so that it reads over roofs and sky)
	fall.set_color(0,Color(0,0,0,0))
	fall.set_color(1,Color(0,0,0,0.6))
	var cloth := GradientTexture2D.new()
	cloth.gradient = fall
	cloth.width = 64
	cloth.height = 4
	var shade := TextureRect.new()
	shade.texture = cloth
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.position = Vector2(view.x-wide-300.0,0.0)
	shade.size = Vector2(wide+300.0,window.size.y)
	window.add_child(shade)
	window.add_child(column)
	for line in Loc.credits():
		if line is Dictionary:
			var role := _text(line.head,22,wide)
			role.add_theme_color_override("font_color",Color("ffdc91"))
			column.add_child(role)
			column.add_child(_text(line.sub,19,wide))
			var space := Control.new()
			space.custom_minimum_size = Vector2(0,8)
			column.add_child(space)
			continue
		if String(line).strip_edges()=="":
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(0,26)
			column.add_child(gap)
		else:
			column.add_child(_text(String(line),19,wide))
	column.size = Vector2(wide,0)
	column.position = Vector2(view.x-wide-70.0,window.size.y+10.0)
	hint = _text(Loc.t("fin_saltar"),17,320.0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hint.position = Vector2(48.0,view.y-G.hud.CINE_BAR-44.0)
	hint.modulate.a = 0.45
	roll.add_child(hint)
	bar = ColorRect.new()
	bar.color = Color("fff6e0")
	bar.position = Vector2(48.0,view.y-G.hud.CINE_BAR-14.0)
	bar.size = Vector2(0.0,4.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	roll.add_child(bar)
	dwell = GLIDE
	G.phase = "flyover"
	_next_shot()

func _text(s: String,px: int,wide: float) -> Label:
	var l: Label = G.hud._label(px,Color("fff6e0"))
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(wide,0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_color_override("font_outline_color",Color(0.12,0.07,0.03,0.9))
	l.add_theme_constant_override("outline_size",8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## the game's own flyover glides the one shot it is given (game.gd _tick_game): one at a time, from here
func _next_shot() -> void:
	shot_i += 1
	shot_t = 0.0
	if shot_i>=shots.size():
		return
	G._fly_shots = [shots[shot_i]]
	G._fly_i = -1
	if shot_i+1<shots.size() and G.world.lotes!=null and G.world.lotes.districts!=null:
		G.world.lotes.districts.anticipate(shots[shot_i+1][0],shots[shot_i+1][2])

## every frame of the credits (Roll): the text goes up, the shots follow one another, the button skips
func roll_tick(dt: float) -> void:
	if not on or beat!="fly" or closing or not is_instance_valid(roll):
		return
	if G.phase!="flyover" or G.paused or G.menu.visible:      # (a pause, a menu: wait)
		return
	if shot_i==0 and shot_t==0.0:                  # (what the text lasts is what the flight lasts: cierre.md §7)
		var whole: float = (column.size.y+(column.get_parent() as Control).size.y+20.0)/ROLL
		dwell = clampf(whole/float(maxi(1,shots.size())),6.0,16.0)
	shot_t += dt
	if shot_t>=dwell and shot_i<shots.size()-1:
		_next_shot()
	G._fly_t = GLIDE*minf(1.0,shot_t/dwell)        # (the game's glide is nine seconds: stretched or shortened to the shot's)
	column.position.y -= ROLL*dt
	if shot_i==0 and shot_t>5.0 and G.hud.title_name.modulate.a>=0.99:
		G.hud.title_out(2.5)
	var pressed: bool = Input.is_action_pressed("interact") or Input.is_action_pressed("m_accept")
	held = held+dt if pressed else 0.0
	hint.modulate.a = move_toward(hint.modulate.a,1.0 if pressed else 0.45,dt*2.0)
	bar.size.x = 150.0*clampf(held/SKIP,0.0,1.0)
	if held>=SKIP or column.position.y+column.size.y<-20.0:
		_close()

## dark, everything back where it was, and the story is whole
func _close() -> void:
	if closing: return
	closing = true
	var tw: Tween = G.create_tween()
	tw.tween_property(G.hud.fade,"modulate:a",1.0,0.9)
	tw.tween_callback(_over)
	tw.tween_interval(0.3)
	tw.tween_property(G.hud.fade,"modulate:a",0.0,1.4)

func _over() -> void:
	_strike()
	on = false
	beat = ""
	closing = false
	G.stats["cierre"] = "hecho"
	G.stats["fin_mueble_dia"] = int(G.day_n)      # (the first piece comes tomorrow: cierre_muebles.gd)
	G.phase = "play" if G.steps[G.si]["type"]!="tbc" else "free"
	G._save(G.save_si)
	G._show_step()

## the scene's things away and what it borrowed given back (also when a game is left half way through it)
func _strike(put_you := true) -> void:
	for id in folk:
		var f = folk[id]
		if is_instance_valid(f):
			f.hide()
			f.queue_free()
	folk.clear()
	going.clear()
	if is_instance_valid(roll):
		roll.host = null
		roll.queue_free()
	roll = null
	G.hud.title_out(0.3)
	opening = []
	if sigh>=0.0:
		sigh = -1.0
		if G.player.neck!=null: G.player.neck.rotation.x = 0.0
	if G.phone_call!=null and G.phone_call.get("after")==_hung:
		G.phone_call = null
		G.hud.phone(false)
		G.player.phone = false
	var paca = G.named.get("paca")
	if kept.has("paca") and paca!=null and is_instance_valid(paca):
		paca.away = kept["paca"][0]                # (where the scene left her: her pavement of always, two steps from you)
		paca.visible = true
		paca.p = _spot()+_along()*PACA
		paca.h = _heading(paca.p,_spot())
		paca.sync()
		paca.reset_physics_interpolation()
	G.cam_fixed = null
	if not previous.is_empty():
		G.cam_pos = previous[0]
		G.cam_look = previous[1]
		G.cam.global_transform = previous[2]
		G.cam.fov = previous[3]
		G.beacon.visible = previous[4]
		previous.clear()
	G._fly_i = -1
	G.hud.cine(false)
	G.cine_lock = false
	G.clock_hold = false
	for car in kept.get("cars",[]):
		if is_instance_valid(car): car.show()
	if kept.has("rain"): G.set_rain(kept["rain"],240.0 if kept["rain"] else 0.0)      # (0: the day's own weather again)
	kept.clear()
	if put_you:
		G.player.p = _spot()
		G.player.h = _heading(_spot(),_spot()+_out())
		G.player.sync()

extends Control
## The tape's screen (chapter 20, rosco.gd): the Juani's camera's viewfinder (camara.gd _draw_view) over a closed set,
## with «► PLAY», the tape's counter and a date nobody ever set. Hold right to wind on, left to wind back; let go and
## it plays. At its marks it drops to playing speed by itself and what is heard is written at the foot. Three uses:
## the tape of the door (recuerdo_salon.gd from her camera), the Justi's programme (recuerdo_plato.gd, as a memory) and
## the tape again, with the hunt's square taken to the mirror. The two memories are seen without the viewfinder, in
## sepia (FILM: a first version, to be shown and approved on its own) and with the camera tilted.
## NEVER RUN: written before this session's turn with the game.
const Salon = preload("res://scripts/recuerdo_salon.gd")
const Plato = preload("res://scripts/recuerdo_plato.gd")
const FAST := 80.0                # how many of the tape's seconds a second wound
const U := 760.0                  # 00:12:40: «…con la U…», the cry, the thud
const KEY := 4000.0               # 01:06:40: a key in the lock
const SHOW_U := 1300.0            # the programme's tape: twenty letters at 65 s, and the U
const SHOW_HOUR := 20*3600+56*60  # ...which its clock gives as 20:56
const HOLD := 3.0                 # the square on the mirror for this long fills the meter (juani.gd)
const LEAK := 0.2
const BOX := 0.15                 # (camara.gd)
const MARKS := [[1000.0,"ro_a_tele","tele"],[1260.0,"ro_a_anun1","tele"],[1720.0,"ro_a_fuera1",""],
	[2340.0,"ro_a_tiempo","tele"],[2520.0,"ro_a_fuera2",""],[3060.0,"ro_a_anun2","tele"],[3300.0,"ro_a_fuera3",""],
	[3600.0,"ro_a_espejo",""],[3940.0,"ro_a_coche",""]]
const FILM := """shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float jump = 0.0;
uniform float burn = 0.0;
uniform float white = 0.0;
float h(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
void fragment(){
	vec2 uv = SCREEN_UV;
	float t = floor(TIME*14.0);
	uv.y = fract(uv.y+jump*0.12*(h(vec2(t,1.0))-0.3));
	uv.x += (h(vec2(t,2.0))-0.5)*0.004;
	vec3 c = texture(screen,uv).rgb;
	float g = dot(c,vec3(0.299,0.587,0.114));
	vec3 s = vec3(g*1.08,g*0.86,g*0.62);
	s *= 0.9+0.1*h(vec2(t,3.0));
	s += (h(uv*vec2(640.0,360.0)+t)-0.5)*0.09;
	s *= 1.0-0.55*step(abs(uv.x-h(vec2(t,4.0))),0.0012)*step(0.6,h(vec2(t,5.0)));
	vec2 d = uv-0.5;
	s *= 1.0-dot(d,d)*1.5;
	float corner = length((uv-vec2(1.0,0.0))*vec2(1.0,1.3))+0.08*h(floor(uv*40.0));
	float e = 1.0-smoothstep(burn*0.55,burn*0.55+0.22,corner);
	s = mix(s,vec3(0.16,0.07,0.02),e*step(0.001,burn));
	COLOR = vec4(mix(s,vec3(1.0,0.96,0.86),white),1.0);
}"""
var q
var G
var mode := ""
var t := 0.0                      # the tape's counter, seconds
var cap := 0.0
var cards := []                   # what is being told, one at a time: [who, text, beat]
var after := Callable()
var sub := ""
var sub_t := 0.0
var slow := 0.0                   # at a mark: this long at playing speed whatever is held
var aim := false
var square := Vector2(0.5,0.5)    # the square's middle, a fraction of the picture
var meter := 0.0
var memory := false               # a memory is on: no viewfinder, sepia
var set_node
var film: ColorRect
var grain: TextureRect
var view: Control
var previous := []
var before := ""
var was_hud := false
var old_mouse := 0
var hits := {}
var wind := 0                     # a button of the screen held: -1 back, 1 on
var wound := false
var clock := 0.0
var white := 0.0
var can_close := true                    # (the square's tape is not put away half way)
var phase_name := "rosco"                 # (game.gd routes input and tick by this phase: cinta_plaza.gd has its own)

func setup(service) -> void:
	q = service
	G = q.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	film = ColorRect.new()
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = FILM
	film.material = mat
	add_child(film)
	grain = TextureRect.new()
	grain.texture = preload("res://scripts/camara.gd")._noise_tex()
	grain.stretch_mode = TextureRect.STRETCH_TILE
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grain.offset_left = -64
	grain.offset_top = -64
	grain.modulate = Color(1,1,1,0.07)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grain)
	view = Control.new()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.draw.connect(_draw_view)
	add_child(view)
	hide()

# ---------------- in and out ----------------
func open(id: String) -> void:
	before = G.phase
	G.phase = phase_name
	G.dragging = false
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	G.hud.toast("")
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.player.visible,G.beacon.visible]
	G.beacon.hide()
	G.player.hide()
	cards.clear()
	sub = ""
	sub_t = 0.0
	slow = 0.0
	aim = false
	wind = 0
	wound = false
	white = 0.0
	move_to_front()
	show()
	match id:
		"c1":
			_door(0.0,U)
			_tell("ro_c1_in",[],Callable())
		"c1_again":
			_door(0.0,U)
		"c2":
			_second()
		"av":
			_door(U,KEY)
		"capped":
			_door(0.0,KEY)
		"prog":
			_show(0.0)
			_tell("ro_p_in",[],Callable())
		"prog_again":
			_show(SHOW_U)
			_the_u()

func close() -> void:
	if not visible: return
	hide()
	_strike()
	G.cam_fixed = null
	G.cam_pos = previous[0]
	G.cam_look = previous[1]
	G.cam.global_transform = previous[2]
	G.cam.fov = previous[3]
	G.player.visible = previous[4]
	G.beacon.visible = previous[5]
	previous.clear()
	G.phase = before
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.2
	Input.mouse_mode = old_mouse
	Touch.refresh_activity()
	hits.clear()
	cards.clear()
	G._show_step()

func _strike() -> void:
	if is_instance_valid(set_node):
		set_node.hide()
		set_node.queue_free()
	set_node = null

func _frame(eye: Vector3,focus: Vector3,fov: float,roll := 0.0) -> void:
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.fov = fov
	G.cam.look_at(focus)
	if roll!=0.0: G.cam.rotate_object_local(Vector3.BACK,roll)

func _look(on: bool,jump := 0.0,burn := 0.0) -> void:
	memory = on
	film.visible = on
	grain.visible = not on
	var mat: ShaderMaterial = film.material
	mat.set_shader_parameter("jump",jump)
	mat.set_shader_parameter("burn",burn)
	mat.set_shader_parameter("white",0.0)

## the tape of the door: her camera, from `from` and no further than `to`
func _door(from: float,to: float) -> void:
	if not (set_node is Salon):
		_strike()
		set_node = Salon.new()
		set_node.build(G)
	mode = "door"
	t = from
	cap = to
	_look(false)
	_frame(set_node.to_global(Salon.EYE),set_node.to_global(Salon.AIM),52.0)

func _show(from: float) -> void:
	_strike()
	set_node = Plato.new()
	set_node.build(G)
	mode = "show"
	t = from
	cap = SHOW_U
	_look(true)
	var shot: Array = set_node.wide()
	_frame(shot[0],shot[1],46.0,shot[2])
	set_node.lit(int(t/65.0))

# ---------------- what is told ----------------
## the lines of `key`, one at a time; `who` names who says each (a line between ~~ is nobody's); then `then`
func _tell(key: String,who: Array,then: Callable) -> void:
	var lines = Loc.t(key)
	if lines is String: lines = [lines]
	for i in lines.size():
		var text: String = lines[i]
		var hush := text.begins_with("~~")
		var tag := ""
		if not hush and i<who.size() and who[i]!="":
			tag = Loc.t("story_photo") if who[i]=="eufrasia" else Loc.t(("n_" if who[i]=="paca" else "ro_n_")+who[i])
		cards.append([tag,text.replace("~~",""),i,key])
	after = then
	_beat()
	view.queue_redraw()

func _beat() -> void:
	if cards.is_empty() or not is_instance_valid(set_node): return
	var card: Array = cards[0]
	if card[3]=="ro_salon": set_node.beat(card[2])
	if card[3]=="ro_p_u":
		set_node.lit(20,20)
		if card[2]==2: set_node.fail(20)
		if card[2]==6:                                # the ear, tilted; the film burns from a corner
			var shot: Array = set_node.ear()
			_frame(shot[0],shot[1],24.0,shot[2])
			_look(true,0.4,1.0)
		elif card[2]==7:
			var back: Array = set_node.wide()
			_frame(back[0],back[1],46.0,back[2])
			_look(true,0.0,0.0)

func _next() -> void:
	if cards.is_empty(): return
	var told: Array = cards.pop_front()
	if told[3]=="ro_salon" and told[2]==4:          # white, and back: she is sat, still
		white = 1.0
		set_node.settle()
	if not cards.is_empty():
		_beat()
	else:
		var then := after
		after = Callable()
		if then.is_valid(): then.call()
	view.queue_redraw()

func _mark(mark: Array) -> void:
	var text: String = Loc.t(mark[1])
	sub = text.replace("~~","") if mark[2]=="" else "%s —%s" % [Loc.t("ro_n_"+mark[2]),text]
	sub_t = 4.2
	slow = 3.2

# ---------------- the chapter's stretches ----------------
func _reached() -> void:
	if mode=="show":
		_the_u()
		return
	match q.stage():
		"cinta1":
			_tell("ro_c1_u",["tele_lejos"],_tell.bind("ro_c1_out",[],_first))
		"avanza":
			_tell("ro_a_llave",[],_tell.bind("ro_a_paca",["paca"],_tell.bind("ro_a_out",[],_key)))
		_:
			sub = Loc.t("ro_cap")
			sub_t = 4.0

func _first() -> void:
	close()
	q.first_pass()

func _key() -> void:
	close()
	q.key_heard()

func _the_u() -> void:
	t = SHOW_U
	_tell("ro_p_u",["presentadora","presentadora","concursante","voz","concursante","presentadora","","presentadora"],
		_tell.bind("ro_p_out",[],_hour))

func _hour() -> void:
	if q.stage()!="programa":
		close()
		return
	q.programme_seen()
	_second()

## the tape again, at the thud: the square, to the mirror
func _second() -> void:
	_door(U,U)
	mode = "mirror"
	square = Vector2(0.24,0.7)                  # (away from the mirror: it has to be taken there)
	meter = 0.0
	_tell("ro_c2_in",[],func(): aim = true)

func _broken() -> void:
	aim = false
	_tell("ro_c2_rompe",[],_room)

func _room() -> void:
	mode = "room"
	_look(true,0.25,0.0)
	_frame(set_node.to_global(Vector3(0.3,1.5,5.85)),set_node.to_global(Vector3(2.3,1.0,4.7)),50.0,-0.09)
	_tell("ro_salon",["","eufrasia","tele","eufrasia",""],_back)

func _back() -> void:
	_door(U,KEY)
	_tell("ro_c2_out",[],q.memory_seen)

# ---------------- every frame, and the buttons ----------------
func tick(dt: float) -> void:
	clock += dt
	sub_t = maxf(0.0,sub_t-dt)
	if white>0.0:
		white = maxf(0.0,white-dt*0.7)
		(film.material as ShaderMaterial).set_shader_parameter("white",white)
	grain.position = Vector2(randf_range(-64,0),randf_range(-64,0))
	view.queue_redraw()
	if not cards.is_empty(): return
	var dir := Input.get_vector("m_left","m_right","m_up","m_down")
	if aim:
		if dir.length_squared()>0.01:
			square = (square+dir*dt*0.42).clamp(Vector2(0.08,0.12),Vector2(0.92,0.88))
		var at: Vector2 = G.cam.unproject_position(set_node.mirror_at())/Vector2(get_viewport_rect().size)
		var reach := BOX*size.y
		var off := (at-square)*size
		if absf(off.x)<reach and absf(off.y)<reach: meter += dt/HOLD
		else: meter = maxf(0.0,meter-LEAK*dt)
		if meter>=1.0: _broken()
		return
	if mode not in ["door","show"]: return
	var way := wind if wind!=0 else (1 if dir.x>0.5 else (-1 if dir.x<-0.5 else 0))
	if slow>0.0:
		slow -= dt
		way = 0
	var old := t
	t = clampf(t+(FAST*way if way!=0 else 1.0)*dt,0.0,cap)
	if mode=="door" and way>=0:
		for mark in MARKS:
			if old<mark[0] and t>=mark[0]:
				t = mark[0]
				_mark(mark)
				break
		if old<U and t>=U and cap>U:
			sub = "%s —%s" % [Loc.t("ro_n_tele_lejos"),Loc.t("ro_c1_u")[0]]
			sub_t = 3.0
	if mode=="show":
		set_node.lit(int(t/65.0),int(t/65.0) if way==0 else -1)
		(film.material as ShaderMaterial).set_shader_parameter("jump",0.5 if way!=0 else 0.0)
		if way!=0: wound = true
		elif wound and t<cap:                        # let go before the U: the film jumps, nothing is understood
			wound = false
			sub = Loc.t("ro_p_salta")[0].replace("~~","")
			sub_t = 3.5
	if t>=cap and old<cap: _reached()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		if not e.pressed:
			wind = 0
			return
		var point := get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				match cmd:
					"x": close()
					"rw": wind = -1
					"ff": wind = 1
				return
		if not cards.is_empty(): _next()
		elif aim: square = point/size
		return
	if aim and (e is InputEventMouseMotion or e is InputEventScreenDrag):
		if e is InputEventScreenDrag or (e.button_mask&MOUSE_BUTTON_MASK_LEFT)!=0 or not Controls.pad:
			square = ((get_global_transform().affine_inverse()*Vector2(e.position))/size).clamp(Vector2(0.08,0.12),Vector2(0.92,0.88))
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if not cards.is_empty(): _next()

# ---------------- what is drawn over the picture ----------------
func _font() -> Font:
	return Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else ThemeDB.fallback_font

func _readout(pos: Vector2,text: String,px: int) -> void:
	view.draw_string_outline(_font(),pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color(0,0,0,0.42))
	view.draw_string(_font(),pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color.WHITE)

func _button(cmd: String,text: String,r: Rect2,u: float) -> void:
	hits[cmd] = r
	view.draw_rect(r,Color(0,0,0,0.5))
	view.draw_rect(r,Color(1,1,1,0.85),false,2.0*u)
	view.draw_string(_font(),r.position+Vector2(0,r.size.y*0.68),text,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,int(r.size.y*0.5),Color.WHITE)

func _draw_view() -> void:
	if not visible: return
	hits.clear()
	var s: Vector2 = view.size
	var u: float = minf(s.y/720.0,s.x/900.0)
	var white_ink := Color(1,1,1,0.9)
	var m := 34.0*u
	var font := _font()
	var fs := int(26*u)
	if not memory:
		var l := 46.0*u
		for c in [[Vector2(m,m),Vector2(1,1)],[Vector2(s.x-m,m),Vector2(-1,1)],[Vector2(m,s.y-m),Vector2(1,-1)],[Vector2(s.x-m,s.y-m),Vector2(-1,-1)]]:
			var p: Vector2 = c[0]
			var d: Vector2 = c[1]
			view.draw_line(p,p+Vector2(d.x*l,0),white_ink,3.0*u)
			view.draw_line(p,p+Vector2(0,d.y*l),white_ink,3.0*u)
		var way := wind
		if way==0 and cards.is_empty() and not aim: way = int(signf(Input.get_axis("m_left","m_right")))
		_readout(Vector2(m+22*u,m+40*u),"◄◄" if way<0 else ("►►" if way>0 and slow<=0.0 else "► PLAY"),fs)
		var secs := int(t)
		_readout(Vector2(s.x-m-170*u,m+40*u),"%02d:%02d:%02d" % [secs/3600,(secs/60)%60,secs%60],fs)
		if fmod(clock,1.0)<0.55:
			_readout(Vector2(m+22*u,s.y-m-22*u),"1-1-1990 · 00:00",int(22*u))
		var b0 := Vector2(s.x-m-74*u,s.y-m-40*u)
		view.draw_rect(Rect2(b0,Vector2(52*u,22*u)),white_ink,false,2.0*u)
		view.draw_rect(Rect2(b0+Vector2(52*u,6*u),Vector2(5*u,10*u)),white_ink)
		for i in 3:
			view.draw_rect(Rect2(b0+Vector2((4+i*16)*u,4*u),Vector2(12*u,14*u)),white_ink)
	else:
		if mode=="show":                             # the programme's own titles, and its clock
			_readout(Vector2(m+10*u,m+44*u),"PASALACABRA",int(34*u))
			_readout(Vector2(m+10*u,m+78*u),"347",int(24*u))
			var hour := SHOW_HOUR-int(SHOW_U-t)
			_readout(Vector2(s.x-m-120*u,s.y-m-18*u),"%02d:%02d" % [hour/3600,(hour/60)%60],int(34*u))
	if aim:
		var c2 := square*s
		var r := BOX*s.y
		view.draw_rect(Rect2(c2-Vector2(r,r),Vector2(r,r)*2.0),Color(1,1,1,0.75),false,2.0*u)
		view.draw_line(c2-Vector2(10*u,0),c2+Vector2(10*u,0),white_ink,1.5*u)
		view.draw_line(c2-Vector2(0,10*u),c2+Vector2(0,10*u),white_ink,1.5*u)
		var mid := Vector2(s.x/2.0,s.y-m-30*u)
		var bw := 300.0*u
		view.draw_rect(Rect2(mid-Vector2(bw/2,8*u),Vector2(bw,16*u)),Color(0,0,0,0.45))
		view.draw_rect(Rect2(mid-Vector2(bw/2,8*u),Vector2(bw*clampf(meter,0.0,1.0),16*u)),Color(0.95,0.9,0.5,0.95))
		view.draw_rect(Rect2(mid-Vector2(bw/2,8*u),Vector2(bw,16*u)),white_ink,false,2.0*u)
		_foot(Loc.t("ro_aim"),"",m+72*u,u,false)
	# the buttons: wind back, wind on, put the camera away
	if cards.is_empty() and not aim and mode in ["door","show"]:
		var words: PackedStringArray = Loc.t("ro_keys").split(" · ")
		if Touch.on:
			_button("rw","◄◄",Rect2(m+10*u,s.y*0.5-45*u,110*u,90*u),u)
			_button("ff","►►",Rect2(s.x-m-120*u,s.y*0.5-45*u,110*u,90*u),u)
		elif words.size()==3:
			# (the tape winds with m_left / m_right: the arrows, or a pad's cross)
			var arrows: Array = [Loc.t("key_dpad")+" ←",Loc.t("key_dpad")+" →"] if Controls.pad else ["←","→"]
			var hint := "%s  %s     %s  %s     %s  %s" % [arrows[0],words[0],arrows[1],words[1],Controls.glyph("esc"),words[2]]
			var px := int(18*u)
			var width := maxf(1,s.x-460*u)
			var tw := font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			if tw>width: px = maxi(10,floori(px*width/tw))
			view.draw_rect(Rect2((s.x-minf(tw,width))/2-12*u,m+6*u,minf(tw,width)+24*u,42*u),Color(0,0,0,0.5))
			view.draw_string(font,Vector2((s.x-width)/2,m+34*u),hint,HORIZONTAL_ALIGNMENT_CENTER,width,px,white_ink)
	if Touch.on and can_close: _button("x","×",Rect2(s.x-m-70*u,m+60*u,60*u,60*u),u)
	if not cards.is_empty():
		_foot(cards[0][1],cards[0][0],s.y-m-150*u,u,true)
	elif sub_t>0.0 and sub!="" and not aim:
		_foot(sub,"",s.y-m-110*u,u,false)

## a line at the foot of the picture, in a dark band: `tag` over it if somebody says it; `more` = it waits for you
func _foot(text: String,tag: String,y: float,u: float,more: bool) -> void:
	var s: Vector2 = view.size
	var font := _font()
	var px := int(25*u)
	var width := minf(s.x-140*u,980*u)
	var x := (s.x-width)/2
	var tall := font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,width,px).y
	view.draw_rect(Rect2(x-18*u,y-12*u,width+36*u,tall+(46 if tag!="" else 24)*u),Color(0,0,0,0.62))
	if tag!="":
		view.draw_string(font,Vector2(x,y+18*u),tag,HORIZONTAL_ALIGNMENT_CENTER,width,int(19*u),Color(0.98,0.84,0.45))
		y += 24*u
	view.draw_multiline_string(font,Vector2(x,y+font.get_ascent(px)),text,HORIZONTAL_ALIGNMENT_CENTER,width,px,-1,
		Color.WHITE if tag!="" else Color(0.9,0.9,0.86))
	if more and fmod(clock,0.9)<0.6:
		view.draw_string(font,Vector2(x+width-6*u,y+tall+6*u),"▼",HORIZONTAL_ALIGNMENT_LEFT,-1,int(18*u),Color.WHITE)

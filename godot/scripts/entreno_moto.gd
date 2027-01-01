extends RefCounted
## Jonathan's free practice and head-to-head race. Only the ordered destinations matter, even if
## the rider misses every ramp and goes all the way around the block.
const Cup = preload("res://scripts/copa_mototruca.gd")
const Driver = preload("res://scripts/piloto_mototruca.gd")
const Lights = preload("res://scripts/luces_carrera.gd")
const Ramps = preload("res://scripts/rampas_moto.gd")
const Rula = preload("res://scripts/rula.gd")
const Fleet = preload("res://scripts/recados.gd")
const Menu = preload("res://scripts/menu.gd")
const START := Vector2(35.0,-249.55)
const POINTS := [Vector2(149.3,-227.1), Vector2(165,-151.5), Vector2(96.2,-167.4), Vector2(78.3,-303.1), Vector2(54.1,-235.6)]
const RADIUS := 8.0
const LIMIT := 180.0
var lights := Lights.new()
var ramps := Ramps.new()
var active := false
var stage := -1
var points: Array = POINTS
var origin := START
var index := 0
var elapsed := 0.0
var edition := 0
var _return := {}
var _loan: Rula
var _slot: Control
var _label: Label
var _started := false
var rival: Driver
var countdown := 0.0
var result := ""
var _previous := Vector2.ZERO
var _last_line := -1
var _last_hondo := -1
var _banner: Label
var _leading := false

func offer(g, n) -> bool:
	if active or g.coop or g.indoors or g.in_car or g.recadera.riding or g.side != null or g.phone_call or g.police.chasing or g.cine_lock:
		return false
	var prior: String = g.phase
	n.tick_bark(30)
	var opts := [[Loc.t("moto_practice"), _choose.bind(g,n,prior,"go")],
		[Loc.t("moto_duel"), _choose.bind(g,n,prior,"duel")],
		[Loc.t("cup_title") % Cup.progress(g), _choose.bind(g,n,prior,"cup")],
		[Loc.t("maxi_hablar"), _choose.bind(g,n,prior,"chat")],
		[Loc.t("moto_later"), _choose.bind(g,n,prior,"leave")]]
	var invite: String = Loc.t("moto_invite")
	if g.stats.has("mototruca_ms"):
		invite += " " + Loc.t("moto_best") % (float(g.stats.mototruca_ms)/1000.0)
	g.ask(n,n.shown_name(),invite,opts)
	return true

func _choose(g, n, prior: String, action: String) -> void:
	g.phase = prior
	g.talk_npc = null
	if action == "chat":
		g.talk_npc = n
		g._chat(n,{})
	elif action=="cup":
		Cup.menu(g,self)
	elif action in ["go","duel"] and g.recadera.available():
		start(g,action=="duel")

func start(g, duel := false, route := -1, heat := -1) -> void:
	if active or (heat>=0 and (not duel or not Cup.unlocked(g,heat))):
		return
	stage = heat
	origin = START
	if stage==Cup.REVERSE:
		origin = Cup.EAST
	elif stage==Cup.HONDO:
		origin = Cup.NORTH
	points = Cup.course(stage,POINTS)
	_return = {"p":g.player.p,"h":g.player.h,"yaw":g.cam_yaw,"pos":g.cam_pos,"look":g.cam_look,"beacon":g.beacon.visible}
	active = true
	_started = false
	index = 0
	elapsed = 0.0
	result = ""
	_previous = origin
	_leading = false
	countdown = 3.0 if duel else 0.0
	g.beacon.hide()
	g.arrow.hide()
	MapData.clear_route()
	if stage==Cup.HONDO:
		g.props.get_node("DescensoHondo").race_open = true
	else:
		# Keep the original ramps of the final when adding heats.
		var layout := 2 if stage==Cup.FINAL else stage
		ramps.setup(g, edition if stage<0 else layout, origin, stage==Cup.REVERSE)
	edition += 1
	lights.create(g)
	_advance_lights(g)
	_loan = Rula.new(Rula.Livery.RED_27)
	Fleet.build_ride(g.recadera, _loan, false)
	var f := (Vector2(115,-164.6) if stage==Cup.REVERSE else (POINTS.back() as Vector2)) - origin
	if stage==Cup.HONDO:
		f = Vector2(82.3,-281.3)-origin
	var heading := atan2(f.x,f.y)
	_loan.global_transform = Transform3D(Basis(Vector3.UP,heading),Vector3(origin.x,MapData.foot(origin),origin.y))
	g.recadera.mount(_loan)
	g.recadera._clear_hint()
	g.player.reset_physics_interpolation()
	_loan.reset_physics_interpolation()
	g.cam_yaw = heading
	g.cam_look = g.player.global_position + Vector3.UP * 1.2
	g.cam_pos = g.cam_look - _loan.basis.z * 5.2 + Vector3.UP * 2.0
	if duel:
		var choice := randi_range(0,2)
		if _last_line < 0:
			choice = Driver.Line.PALLETS
		elif choice == _last_line:
			choice = (choice+1+randi_range(0,1))%3
		if route>=0:
			choice = route
		if stage==Cup.HONDO:
			# Vary the duel on retries. Tests can request either line.
			choice = Driver.Line.BANK if _last_hondo!=Driver.Line.BANK else Driver.Line.TRAILERS
			if route in [Driver.Line.BANK,Driver.Line.TRAILERS]:
				choice = route
			_last_hondo = choice
		elif stage>=0:
			choice = Driver.Line.PALLETS if stage==Cup.FINAL else Driver.Line.STREET
		else:
			_last_line = choice
		rival = Driver.new()
		rival.setup(g,self,choice,randf()<0.35 if stage<0 else stage==Cup.SPRINT)
		_banner = Label.new()
		_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_banner.add_theme_font_override("font",Menu.paint_font())
		_banner.add_theme_font_size_override("font_size",82)
		_banner.add_theme_color_override("font_color",g.hud.GOLD)
		_banner.add_theme_color_override("font_outline_color",Color("221509"))
		_banner.add_theme_constant_override("outline_size",12)
		_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g.hud.play_ui.add_child(_banner)
		_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
		_banner.offset_left = -225
		_banner.offset_right = 225
		_banner.offset_top = 124
		_banner.text = "3"
		g.hud.toast(Loc.t("cup_grid")%Loc.t(Cup.NAMES[stage]) if stage>=0 else Loc.t("moto_grid"),2.8)
	else:
		g.hud.toast(Loc.t("moto_free_line"), 4.0)
	_board(g)
	if Touch.on:
		Touch.refresh_activity()

func _advance_lights(g) -> void:
	lights.show_point(points,index)
	var markers := []
	for light in [lights.upcoming,lights.current]:
		if light.visible:
			var colour: Color = light.material_override.get_shader_parameter("base_color")
			colour.a = 1.0
			markers.append([Vector2(light.position.x,light.position.z),colour])
	g.hud.minimap.race_lights = markers
	g.hud.bigmap.race_lights = markers

func _board(g) -> void:
	var panel: PanelContainer = g.hud._skinned("slate")
	_label = Label.new()
	_label.add_theme_font_override("font",Menu.paint_font())
	_label.add_theme_font_size_override("font_size",25)
	_label.add_theme_color_override("font_color",g.hud.GOLD)
	_label.add_theme_color_override("font_outline_color",Color("221509"))
	_label.add_theme_constant_override("outline_size",4)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_label)
	_slot = g.hud._slot(g.hud.play_ui,panel,Control.SIZE_SHRINK_BEGIN if Touch.on else Control.SIZE_SHRINK_END,Control.SIZE_SHRINK_BEGIN,12,108 if Touch.on else 16)
	_refresh()

func _refresh() -> void:
	var mark: String = Loc.t("moto_finish") if index == points.size()-1 else "%s %d/%d" % [Loc.t("xandro_cp"),index+1,points.size()]
	_label.text = "  %s   ·   %02d:%02d.%d  " % [mark, floori(elapsed/60.0), floori(elapsed)%60, floori(elapsed*10.0)%10]
	if stage>=0:
		var heat: String = Loc.t("cup_title") % (stage+1)
		if stage==Cup.FINAL:
			heat += "  ·  "+Loc.t("cup_lap") % (1 if index<POINTS.size() else 2)
		_label.text = "  "+heat+"  \n"+_label.text
	if rival:
		if countdown>0:
			if stage<0:
				_label.text += "\n  El Clavel  "
			return
		var rank := "1/2" if _leading else "2/2"
		_label.text += "\n  " + (Loc.t("moto_retired") if rival.retired else Loc.t("moto_rank") % rank) + "  "

func _duel_tick(g, dt: float) -> void:
	if countdown>0:
		countdown = maxf(0.0,countdown-dt)
		_banner.text = str(ceili(countdown)) if countdown>0 else Loc.t("moto_go")
		if countdown==0.0:
			_refresh()
		return
	elapsed += dt
	_banner.visible = elapsed<0.7
	if elapsed>=LIMIT:
		close(g)
		return
	var before := rival.p
	rival.tick(dt)
	var theirs := false
	var ours: bool = g.player.p.distance_squared_to(points[index])<=RADIUS*RADIUS
	if not rival.retired and rival.riding and rival.p.distance_squared_to(points[rival.index])<=RADIUS*RADIUS:
		rival.index += 1
		theirs = rival.index==points.size()
	if ours:
		index += 1
		if index<points.size():
			_advance_lights(g)
			if stage==Cup.HONDO and index==5:
				g.hud.toast(Loc.t("cup_fork"),3.6)
			if stage==Cup.FINAL and index==POINTS.size():
				g.hud.toast(Loc.t("cup_last"),2.0)
	if theirs or index==points.size():
		var win := not theirs
		if theirs and index==points.size():
			# Fraction of the final tick to the edge of the finish circle.
			var goal: Vector2 = points.back()
			win = Geometry2D.segment_intersects_circle(_previous,g.player.p,goal,RADIUS) <= Geometry2D.segment_intersects_circle(before,rival.p,goal,RADIUS)
		if stage>=0:
			result = Cup.finish(g,stage,maxi(1,roundi(elapsed*1000.0))) if win else "cup_lost"
		elif win:
			var ms := roundi(elapsed*1000.0)
			var best := ms < int(g.stats.get("mototruca_ms",999999))
			g.stats["mototruca_ms"] = mini(ms,int(g.stats.get("mototruca_ms",999999)))
			g.stats["mototruca_wins"] = int(g.stats.get("mototruca_wins",0))+1
			result = "moto_record" if best else "moto_won"
		else:
			result = "moto_lost"
		close(g,win)
		return
	_previous = g.player.p
	_leading = rival.retired or index>rival.index or (index==rival.index and _previous.distance_squared_to(points[index]) <= rival.p.distance_squared_to(points[index]))
	if ours or floori((elapsed-dt)*10) != floori(elapsed*10):
		var dot := [[rival.p,Color("1765fa")]]
		g.hud.minimap.race_cars = dot
		g.hud.bigmap.race_cars = dot
		_refresh()

func tick(g, dt: float, frozen: bool) -> void:
	if g.recadera.riding != _loan and not g.recadera.remount(_loan):   # (thrown off against something: the clock runs on)
		if g.player.is_knocked() and g.phase in ["free","play"]:
			return
		close(g, false, g.phase in ["free","play"] and not g.indoors and not g.cine_lock and not g.in_car)
		return
	g.beacon.hide()
	if frozen:
		return
	if rival:
		_duel_tick(g,dt)
		return
	if not _started:
		_started = g.recadera.speed > 0.1
		if not _started:
			return
	var last_tenth := floori(elapsed * 10.0)
	elapsed += dt
	if elapsed >= LIMIT:
		close(g, false)
		return
	if g.player.p.distance_squared_to(points[index]) <= RADIUS * RADIUS:
		index += 1
		if index == points.size():
			close(g, true)
			return
		_advance_lights(g)
	elif last_tenth == floori(elapsed * 10.0):
		return
	_refresh()

func close(g, finished := false, restore := true) -> void:
	if not active:
		return
	active = false
	if rival:
		rival.close()
		rival = null
		countdown = 0.0
		_banner.hide()
		_banner.queue_free()
		_banner = null
		g.hud.minimap.race_cars = []
		g.hud.bigmap.race_cars = []
	if g.recadera.riding == _loan:
		g.recadera.dismount(false)
	_loan.hide()
	_loan.queue_free()
	_loan = null
	lights.clear()
	g.hud.minimap.race_lights = []
	g.hud.bigmap.race_lights = []
	if stage==Cup.HONDO:
		g.props.get_node("DescensoHondo").race_open = false
	ramps.clear(g)
	_slot.hide()
	_slot.queue_free()
	_slot = null
	_label = null
	g.beacon.visible = _return.beacon and not g.hud_hidden
	g._route_t = 0.0
	if restore:
		g.player.p = _return.p
		g.player.h = _return.h
		g.player.velocity = Vector3.ZERO
		g.player.sync()
		g.player.reset_physics_interpolation()
		g.cam_yaw = _return.yaw
		g.cam_pos = _return.pos
		g.cam_look = _return.look
		if stage>=0:
			if result!="" and g.recadera.available() and not g.police.chasing:
				Cup.menu(g,self,Loc.t(result)%elapsed)
			else:
				g.hud.toast(Loc.t(result)%elapsed if result!="" else Loc.t("cup_end"),4.0)
		elif result != "":
			g.hud.toast(Loc.t(result) % elapsed,5.0)
		else:
			g.hud.toast(Loc.t("moto_result") % elapsed if finished else Loc.t("moto_end"), 4.0)
		g._input_lock = 0.25
	stage = -1
	_return = {}
	if Touch.on:
		Touch.refresh_activity()

extends "res://scripts/muebles_papel.gd"
## Home vehicle selector. Only the displayed model is built. Rendering
## the isolated viewport once per change also keeps it cheap on phones.
const Models = preload("res://scripts/modelos.gd")
const Euro = preload("res://scripts/fondo_casa.gd")
const NAVY := Color("162d46")
const SKY := Color("80cbca")
const PHOTO := Rect2(68,147,680,408)
var shop
var dealer
var offer_day := -1
var G
var before: String
var mouse: int
var playing: bool
var ids: Array
var id: String
var confirm := false
var message := ""
var hits := {}
var preview: SubViewport
var model: Node3D
var drag := false
var lens: Camera3D
var speed: float
var power: float
var title: String

func setup(service) -> void:
	shop = service
	G = shop.G
	ids = shop.STOCK.keys()
	if G.anuncios:
		G.anuncios.honor_unlocked.connect(queue_redraw)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func open(room = null) -> void:
	if visible:
		return
	dealer = room
	offer_day = G.day_n
	_start_panel("garaje_casa")
	choose(shop.buying() if dealer else (shop.DEFAULT if G.porton.pending() else shop.selected()))
	if Touch.on:
		Touch._context_tick()

func _start_panel(mode: String) -> void:
	before = G.phase
	G.phase = mode
	G.dragging = false
	mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	playing = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	G._hold_world(true)
	move_to_front()
	show()
	_init_view()

func close() -> void:
	if not visible:
		return
	dealer = null
	preview.queue_free()
	preview = null
	model = null
	lens = null
	drag = false
	hits.clear()
	hide()
	G.phase = before
	G._hold_world(false)
	G.hud.play_ui.visible = playing
	G._input_lock = 0.18
	Input.mouse_mode = mouse

func _init_view() -> void:
	preview = SubViewport.new()
	preview.size = Vector2i(850,510)
	preview.own_world_3d = true
	preview.transparent_bg = true
	preview.msaa_3d = Viewport.MSAA_2X
	add_child(preview)
	lens = Camera3D.new()
	preview.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.environment = Environment.new()
	lens.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color = Color("fff7ec")
	lens.environment.ambient_light_energy = 0.54
	for i in 2:
		var light := DirectionalLight3D.new()
		preview.add_child(light)
		light.rotation_degrees = Vector3(-46,148 if i==0 else -35,0)
		light.light_energy = 0.68 if i==0 else 0.42

func choose(key: String) -> void:
	id = key
	message = ""
	confirm = false
	drag = false
	if model:
		model.free()
	var length: float
	var height: float
	var col: int = shop.offer(id,offer_day) if dealer else shop.colour(id)
	if shop.is_bike(id):
		var b = shop.bike(id,col if dealer else -1)
		b.build(false)
		if not dealer:
			shop.finish_bike(id,b)
		preview.add_child(b)
		model = b
		speed = b.top_speed
		power = b.thrust.x
		length = 2.0
		height = 1.37
	else:
		var kind: String = shop.kind(id)
		var spec: Dictionary = shop.Car.SPECS[kind]
		if id == shop.GOLD_VAN:
			spec = shop.Car.Gold.spec(spec)
		speed = spec.max
		power = spec.acc
		model = Models.make_from(Models.SK,kind,spec,col)
		if id == shop.GOLD_VAN:
			shop.Car.Gold.dress(model)
		elif not dealer and shop.condition(id).get("metal",false):
			Models.repaint(kind,model,col,true)
		if id=="fiambre": shop.G.fiambre.dress(model)
		preview.add_child(model)
		var extent: Vector3 = model.get_meta("size")
		length = extent.z
		height = extent.y
	title = shop.title(id)
	_frame_model(length,height,shop.is_bike(id))

func _frame_model(length: float,height: float,cycle: bool) -> void:
	# A soft contact shadow turns with the model.
	var shadow := MeshInstance3D.new()
	shadow.mesh = PlaneMesh.new()
	shadow.mesh.size = Vector2(length*(0.46 if cycle else 0.77),length*1.35)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var texture := GradientTexture2D.new()
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5,0.5)
	texture.fill_to = Vector2(1,0.5)
	texture.gradient = Gradient.new()
	texture.gradient.offsets = PackedFloat32Array([0.0,0.62,1.0])
	texture.gradient.colors = PackedColorArray([Color("10202bc0"),Color("10202b98"),Color("10202b00")])
	mat.albedo_texture = texture
	shadow.material_override = mat
	model.add_child(shadow)
	lens.size = maxf(length*0.79,height*1.45)
	var centre := Vector3.UP*height*0.51
	lens.position = centre+Vector3(0,2.4,8)
	lens.look_at(centre)
	_turn(1.02 if not cycle else 1.22)

func _turn(angle: float) -> void:
	model.rotation.y += angle
	model.reset_physics_interpolation()
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func _can_see_premium() -> bool:
	return id == shop.GOLD_VAN and G.anuncios != null and G.anuncios.on() and not G.anuncios.golismeo()

func _cost(mine: bool) -> int:
	return shop.price(id) if (mine and not dealer) or (not mine and dealer) else 0

func _caption(mine: bool, cost: int) -> String:
	if confirm:
		return Loc.t("gar_confirm")%Euro._eur(cost)
	if dealer and mine:
		return Loc.t("gar_back")
	if not mine and _can_see_premium():
		return Loc.t("ad_premium")
	if not mine and not dealer:
		return Loc.t("gar_route" if shop.STOCK[id].has("shop") else "gar_back")
	if mine and cost>0:
		return Loc.t("gar_service")
	return Loc.t("gar_take" if mine else "gar_buy_new")

func touch_buttons() -> Array:
	if id.is_empty() or not visible:
		return []
	var mine: bool = shop.owns(id)
	var cost := _cost(mine)
	var caption := _caption(mine,cost)
	if caption == Loc.t("gar_back"):
		caption = Loc.t("tch_ok")
	return [[caption,"m_accept","big","unavailable" if cost>G.money else "m_accept"],
		[Loc.t("gar_cancel" if confirm else "gar_back"),"m_back",""]]

func action(key: String) -> void:
	if not visible:
		return
	match key:
		"back":
			if not confirm:
				close()
				return
			confirm = false
			message = ""
		"left","right":
			if not confirm and not dealer:
				choose(ids[posmod(ids.find(id)+(1 if key=="right" else -1),ids.size())])
		"turn":
			_turn(PI*0.25)
		"store":
			if not confirm and not dealer and id==shop.live_id:
				shop.store()
				message = ""
		"ok":
			if dealer and shop.owns(id):
				close()
				return
			if not dealer and not shop.owns(id):
				if _can_see_premium():
					close()
					G._open_pause()
					G.anuncios._open(true)
					return
				var dealer_id: String = shop.STOCK[id].get("shop","")
				close()
				if shop.shops.has(dealer_id):
					G.put_pin(shop.shops[dealer_id].door_out)
				return
			var cost: int = shop.price(id)
			if cost>0 and cost>G.money:
				return
			if cost>0 and not confirm:
				confirm = true
			elif dealer:
				var result: String = shop.purchase(id,offer_day)
				close()
				G.hud.toast(Loc.t(result),4.0)
				return
			else:
				message = shop.take(id,confirm)
				if not visible:
					return
				confirm = false
	queue_redraw()
	if Touch.on:
		Touch._context_tick()

func _board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func input(e: InputEvent) -> void:
	if G.phase=="garaje_casa" and e is InputEventAction and e.has_meta("touch_dpad"):
		if dealer or e.action in ["m_up","m_down"]:
			_turn((-1 if e.action in ["m_left","m_up"] else 1)*PI*0.25)
			return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION:
			return
		if not e.pressed:
			drag = false
		elif e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT:
				action("back")
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				action("left" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "right")
		else:
			var p: Vector2 = _board().affine_inverse()*e.position
			for key in hits:
				if hits[key].has_point(p):
					action(key)
					return
			drag = PHOTO.has_point(p)
		return
	if drag and (e is InputEventMouseMotion or e is InputEventScreenDrag):
		if e.device!=InputEvent.DEVICE_ID_EMULATION:
			_turn(e.relative.x*0.012)
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		action("back")
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		action("ok")
	elif e.is_action_pressed("m_left",true) or e.is_action_pressed("m_right",true):
		action("left" if e.is_action_pressed("m_left",true) else "right")
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index in [JOY_BUTTON_X,JOY_BUTTON_Y]:
			action("turn" if e.button_index==JOY_BUTTON_X else "store")
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_R: action("turn")
			KEY_G: action("store")
			KEY_A: action("left")
			KEY_D: action("right")

func _padlock(centre: Vector2) -> void:
	var shackle := centre-Vector2(0,18)
	for ink in [NAVY,PAPER]:
		var width := 15.0 if ink==NAVY else 8.0
		draw_arc(shackle,18,PI,TAU,32,ink,width,true)
		for side in [-1,1]:
			var end := shackle+Vector2(18*side,0)
			draw_line(end-Vector2.DOWN,end+Vector2(0,16),ink,width,true)
	var plate := Rect2(centre-Vector2(33,9),Vector2(66,51))
	_box(plate,Color("d69229"),10,NAVY,4)
	_box(Rect2(plate.position+Vector2(4,4),Vector2(58,38)),GOLD,6)
	var key := centre+Vector2(0,11)
	draw_circle(key,7.5,NAVY,true,-1,true)
	_box(Rect2(key+Vector2(-4,2),Vector2(8,15)),NAVY,2)

func _bay() -> void:
	# Shutter, tiled floor, enamel stripe and workbench.
	_box(Rect2(36,116,744,510),NAVY,12)
	draw_rect(Rect2(44,124,728,298),Color("e5deca"))
	for x in [110,697]:
		draw_rect(Rect2(x,124,10,296),Color("a7a48e"))
	for y in range(124,414,21):
		draw_rect(Rect2(120,y,577,21),Color("bbc6c6"))
		draw_rect(Rect2(120,y,577,3),Color("96a7ab"))
		draw_rect(Rect2(120,y+3,577,2),Color("d9e3de"))
	for x in [44,707]:
		draw_rect(Rect2(x,284,65,136),BLUE)
		draw_rect(Rect2(x,268,65,9),RED)
	for x in [167,457]:
		_box(Rect2(x,135,202,15),NAVY,4)
		_box(Rect2(x+5,141,192,9),Color("ffffd9"),3)
	draw_rect(Rect2(44,414,728,200),Color("a8a798"))
	for j in 5:
		for i in 10:
			var r := Rect2(44+i*72.8,414+j*40,72.8,40)
			draw_rect(r,Color("d9d4c3") if (i+j)%2==0 else Color("cac5b4"))
	for i in 4:
		_box(Rect2(61,395-i*21,78,23),Color("303840"),7)
		draw_rect(Rect2(66,402-i*21,68,2),Color("50565a"))
	_box(Rect2(660,310,95,108),RED,3)
	for j in 4:
		draw_rect(Rect2(667,317+24*j,81,18),Color("9e3930"))
		draw_rect(Rect2(687,320+24*j,41,3),PAPER)
	draw_rect(Rect2(655,303,105,10),NAVY)
	var locked: bool = G.phase=="garaje_casa" and dealer==null and not shop.owns(id)
	var tint := Color("fff0ce") if id == shop.GOLD_VAN else Color("273642")
	var first: bool = not dealer and id==shop.DEFAULT and G.porton.first_pick()
	var frame := PHOTO.grow_individual(-54,-24.4,-54,-40.4) if first else PHOTO
	draw_texture_rect(preview.get_texture(),frame,false,tint if locked else Color.WHITE)
	if locked:
		_padlock(Vector2(691,209) if id == shop.GOLD_VAN else PHOTO.get_center())
	draw_rect(Rect2(44,553,728,65),NAVY)
	_bay_controls()
	if first:
		_tips()

func _tips() -> void:
	var tips: Array = Loc.t("gp_tips")
	for i in 2:
		var y := 132 if i==0 else 485
		var inset := 0.0
		if Touch.on and i==1:
			# The top direction overlaps the paper, but should leave the words clear.
			var top_key := Touch._dpad_centre()+Vector2(Touch.DPAD_BTN_R+10,-Touch.DPAD_ARM)
			if top_key.y-Touch.DPAD_BTN_R < (_board()*Vector2(0,y+62)).y:
				inset = maxf(0,(_board().affine_inverse()*top_key).x-87)
		_box(Rect2(67,y,682,62),NAVY,8)
		_box(Rect2(67,y,8,62),GOLD,4)
		_label(tips[i*2],Rect2(87+inset,y+2,645-inset,27),20,GOLD,true)
		_label(tips[i*2+1],Rect2(87+inset,y+27,645-inset,31),19,PAPER,true)

func _bay_controls() -> void:
	var left := 56.0
	if Touch.on and Touch._dpad_centre().y-Touch.DPAD_HIT_R < (_board()*Vector2(0,618)).y:
		left = maxf(left,(_board().affine_inverse()*Touch.MENU_CLEARANCES[0]).x)
	if dealer:
		_label(Loc.t("gar_today"),Rect2(left,558,616-left if Touch.on else 495,55),23 if Touch.on else 19,PAPER)
		_turn_button(Rect2(625,556,134,59) if Touch.on else Rect2(562,556,143,57))
		return
	var counter := Rect2(131,559,118,52)
	var dots := 408.0
	var spacing := 19.0
	if Touch.on:
		counter = Rect2(left,559,94,52)
		dots = (counter.end.x+634)*0.5
		spacing = minf(spacing,(634-counter.end.x)/ids.size())
	for i in ids.size():
		var at := Vector2(dots+(float(i)-(ids.size()-1)*0.5)*spacing,585)
		draw_circle(at,10 if ids[i]==id else 6,GOLD if ids[i]==id else (SKY if shop.owns(ids[i]) else Color("647283")),true,-1,true)
	if not confirm:
		for side in [-1,1]:
			var key := "left" if side<0 else "right"
			var r := Rect2(370+side*318,553,76,63)
			if Touch.on:
				# Keep both arrows clear of the D-pad, even when it overlaps the strip.
				r = Rect2(376+side*322,252,64,64)
			hits[key] = r
			_box(r,Color("314964"),8)
			_chevron(r.get_center(),Vector2.RIGHT*side,PAPER,14)
	_label("%02d / %02d" % [ids.find(id)+1,ids.size()],counter,22 if Touch.on else 19,PAPER)
	_turn_button(Rect2(644,556,115,59) if Touch.on else Rect2(562,556,119,57))

func _turn_button(rect: Rect2) -> void:
	hits.turn = rect
	if Touch.on:
		_box(rect,Color("314964"),8)
	_label(Loc.t("gar_turn"),rect,23 if Touch.on else 20,SKY)

func _touch_lines(text: String, rect: Rect2, px: int, ink: Color) -> void:
	var font: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else ThemeDB.fallback_font
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var h := font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,px,-1,flags).y
	while h>rect.size.y and px>13:
		px -= 1
		h = font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,px,-1,flags).y
	draw_multiline_string(font,rect.position+Vector2(0,(rect.size.y-h)*0.5+font.get_ascent(px)),text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,px,-1,ink,flags)

func _stat(y: int,label: String,value: String,fraction: float) -> void:
	_label(label,Rect2(840,y,215,32),23 if Touch.on else 19,INK,true)
	_label(value,Rect2(1060,y,140,32),24 if Touch.on else 20,BLUE)
	_box(Rect2(842,y+37,356,7),RULE,3)
	_box(Rect2(842,y+37,maxf(2,356*clampf(fraction,0,1)),7),BLUE,3)

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	hits.clear()
	draw_set_transform_matrix(_board())
	var wall := _board().affine_inverse()*Rect2(Vector2.ZERO,size)
	draw_rect(wall,SAND)
	draw_rect(Rect2(wall.position.x,wall.position.y,wall.size.x,90-wall.position.y),NAVY)
	draw_rect(Rect2(wall.position.x,88,wall.size.x,6),GOLD)
	for i in 4:
		for j in 3:
			if (i+j)%2==0:
				draw_rect(Rect2(42+16*i,21+16*j,16,16),GOLD)
	_pen(dealer.row[0] if dealer else Loc.t("gar_title"),Rect2(124,0,454,88),46,PAPER,false,true)
	# A bonus never reduces completion for an existing collection.
	var total := ids.size()-1
	var count: int = ids.filter(func(k): return k!=shop.GOLD_VAN and shop.owns(k)).size()
	var progress: String = Loc.t("gar_count")%[count,total]
	if not dealer:
		progress += "  ·  %d%%"%floori(100.0*count/total)
	_label(progress,Rect2(590,0,332,88),22,SKY)
	_label(Loc.t("gar_wallet"),Rect2(935,0,125,88),20,PAPER)
	_pen(Euro._eur(G.money),Rect2(1060,0,185,88),32,GOLD)
	_bay()
	_sheet(Rect2(798,116,450,342) if Touch.on else Rect2(803,116,440,510))
	var mine: bool = shop.owns(id)
	var cost := _cost(mine)
	var badge := "active" if id==shop.selected() else ("mine" if mine else "new")
	if dealer:
		badge = "owned" if mine else "new"
	elif not mine:
		badge = "locked"
	_box(Rect2(835,138,178,35),OLIVE if mine else RED,5)
	_label(Loc.t("gar_"+badge),Rect2(842,138,164,35),21 if Touch.on else 18,PAPER)
	_label(Loc.t("gar_"+id),Rect2(1028,138,176,35),21 if Touch.on else 18,MUTED)
	_pen(title,Rect2(838,178,370,66),42,NAVY,false,true)
	if id==shop.DEFAULT:
		_label(Loc.t("gar_default"),Rect2(840,233,368,38),21,BLUE,true)
	elif id==shop.GOLD_VAN and (not mine or id!=shop.live_id) and cost==0:
		_pen(Loc.t("ad_honor"),Rect2(840,230,365,45),30,Color("926018"),false,true)
	elif not mine and not dealer:
		var store: String = shop.STOCK[id].get("shop","")
		var where: String = shop.STORES[store][0] if store!="" else Loc.t("gar_special")
		_pen(where,Rect2(840,230,365,45),30,RED,false,true)
	elif not mine or cost>0:
		_pen(Euro._eur(cost),Rect2(840,230,365,45),32,RED,false,true)
	elif not dealer and id==shop.live_id and not confirm:
		hits.store = Rect2(836,233,367,41)
		_box(hits.store,SAND,5)
		var store_key := "" if Touch.on else (Controls.pad_label("y")+"   " if Controls.pad else "G   ")
		_label(store_key+Loc.t("gar_save"),hits.store,19,BLUE)
	_rule(839,283,366)
	var speed_text := "%d km/h" % roundi(speed*3.6)
	if id == shop.GOLD_VAN:
		speed_text = "%d / %d km/h" % [shop.Car.Gold.TOP,shop.Car.Gold.BOOST]
	_stat(296,Loc.t("oro_speed" if id == shop.GOLD_VAN else "gar_speed"),speed_text,speed/37)
	_stat(350 if Touch.on else 357,Loc.t("gar_power"),"%.1f m/s²"%power,power/12)
	var info := ""
	if confirm:
		info = Loc.t("gar_after")%Euro._eur(G.money-cost)
	elif dealer:
		info = Loc.t("gar_delivered" if mine else "gar_home")
	elif id == shop.GOLD_VAN and cost==0:
		info = Loc.t("oro_perks")
		if mine:
			info += "  ·  %s %d%%" % [Loc.t("gar_fuel"),roundi(100*shop.condition(id).get("fuel",1.0))]
	elif not mine:
		var row: Dictionary = shop.STOCK[id]
		info = Loc.t("gar_hint_"+row.prize) if row.has("prize") else (Loc.t("gar_always") if G.chavisca else Loc.t("gar_hours"))
	elif mine and cost>0:
		var old: Dictionary = shop.condition(id)
		info = Loc.t("gar_hp0") if old.get("hp",1.0)<=0 else ""
		if old.get("fuel",1.0)<=0:
			info += (" + " if info!="" else "")+Loc.t("gar_fuel0")
		info += " · "+Euro._eur(cost)
	elif mine and not shop.is_bike(id):
		var old: Dictionary = shop.condition(id)
		var full: float = shop.Car.SPECS[shop.kind(id)].hp
		info = "%s %d%%   ·   %s %d%%"%[Loc.t("gar_hp"),roundi(100*old.get("hp",full)/full),Loc.t("gar_fuel"),roundi(100*old.get("fuel",1.0))]
	var shortfall: bool = cost>0 and cost>G.money
	if shortfall:
		info = Loc.t("gar_funds")%Euro._eur(cost-G.money)
	if message!="":
		info = message
	if Touch.on:
		_touch_lines(info,Rect2(810,398,426,56),22,RED if shortfall or message!="" else BLUE)
		_footer(wall,[],Loc.t("gar_touch_buy" if dealer else "gar_touch"))
		return
	_label(info,Rect2(838,411,370,58),19,RED if shortfall or message!="" else BLUE)
	hits.ok = Rect2(834,473,378,68)
	if not dealer and id==shop.DEFAULT and G.porton.first_pick() and not shortfall:
		_box(hits.ok.grow(5),NAVY,12)
		_box(hits.ok.grow(2),PAPER,10)
	_box(hits.ok,MUTED if shortfall else (OLIVE if confirm else GOLD),9)
	var caption := _caption(mine,cost)
	_pen(caption,hits.ok.grow(-9),29,PAPER if confirm or shortfall else NAVY)
	hits.back = Rect2(835,549,376,59)
	_label(Loc.t("gar_cancel" if confirm else "gar_back"),hits.back,22,BLUE)
	var pad := Controls.pad
	if dealer:
		_footer(wall,[[Controls.pad_label("x") if pad else "R",Loc.t("gar_turn_tip")],[Controls.pad_label("a") if pad else Controls.glyph("interact"),caption],[Controls.pad_label("b") if pad else "Esc",Loc.t("gar_back")]],Loc.t("gar_touch_buy"))
		return
	_footer(wall,[["‹  ›",Loc.t("gar_browse")],[Controls.pad_label("x") if pad else "R",Loc.t("gar_turn_tip")],[Controls.pad_label("a") if pad else Controls.glyph("interact"),caption],[Controls.pad_label("b") if pad else "Esc",Loc.t("gar_back")]],Loc.t("gar_touch"))

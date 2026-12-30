extends "res://scripts/muebles_fondos.gd"
## Shop card and interior editor. Draw and hit-test in the same 1280 × 720 coordinate system.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Product = preload("res://scripts/mueble.gd")
const Art = preload("res://scripts/lienzos.gd")
const Portrait = preload("res://scripts/retrato_chiki.gd")
const PAGE := 5
var shop
var G
var before := ""
var old_mouse: int
var editing := false
var camera: Camera3D
var preview: SubViewport
var prints := {}
var qty := 1
var items := []
var history := []
var selected := 0
var room := "sala"
var moving := {}
# Keep the requested cell across turns. A long piece may temporarily need
# to slide away from a wall when its footprint swaps width and depth.
var turn_origin := Vector2i.ZERO
var status := ""
var hits := {}
var drag := false
var spin := 0
var original_visible := true
var hud_visible := true
var dirty := false
var heirloom := ""
var tutorial_index := -1

func setup(service) -> void:
	shop = service
	G = shop.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	resized.connect(_resize)
	Controls.device_changed.connect(queue_redraw)

func _resize() -> void:
	if visible:
		if editing and camera!=null:
			_position_camera()
		queue_redraw()

func _begin(home: bool) -> void:
	before = G.phase
	G.phase = "muebles"
	G.dragging = false
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud_visible = G.hud.play_ui.visible
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	G.entradas.visible = false
	original_visible = G.player.visible
	G.player.visible = false
	editing = home
	heirloom = ""
	tutorial_index = -1
	status = ""
	spin = 0
	drag = false
	hits.clear()
	move_to_front()
	show()
	queue_redraw()

func close() -> void:
	if not visible:
		return
	if editing:
		shop.render(shop.state.items)
		G.cam.make_current()
		camera.queue_free()
		camera = null
	else:
		if preview!=null:
			preview.queue_free()
			preview = null
		shop.receipt = {}
	G.player.visible = original_visible
	G.entradas.visible = true
	G.phase = before
	G.hud.play_ui.visible = hud_visible
	G._door_cool = 0.3
	G._input_lock = 0.16
	Input.mouse_mode = old_mouse
	history.clear()
	items = []
	moving = {}
	hits.clear()
	prints.clear()
	heirloom = ""
	tutorial_index = -1
	hide()

func inspect_item(return_sku := "") -> void:
	_begin(false)
	# A return shares the preview, but has no purchase receipt or stock slot.
	heirloom = return_sku
	qty = 1
	if heirloom=="" and shop.receipt.store=="chiki":
		if shop.receipt.sku in Cat.PORTRAITS:
			preview = Portrait.new()
			add_child(preview)
			preview.setup(G.player.look)
			_style(0)
		return # flat artwork fills the card at its native aspect ratio
	preview = SubViewport.new()
	preview.size = Vector2i(528,396)
	preview.own_world_3d = true
	preview.transparent_bg = true
	preview.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(preview)
	var item := Product.new()
	preview.add_child(item)
	item.build(heirloom if heirloom!="" else shop.receipt.sku,false)
	var lens := Camera3D.new()
	preview.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	var extent := Vector2(Cat.cells(item.sku))*0.5
	lens.size = maxf(1.05,maxf(extent.length()*0.92,item.height_m*1.12+extent.length()*0.44))
	var centre := Vector3.UP*item.height_m*0.49
	lens.position = centre+Vector3(3.1,3.8,-6.7)
	lens.look_at(centre)
	# Keep pale upholstery below clipping against the illustrated backgrounds.
	lens.environment = Environment.new()
	lens.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color = Color.WHITE
	lens.environment.ambient_light_energy = 0.46
	for i in 2:
		var light := DirectionalLight3D.new()
		preview.add_child(light)
		light.rotation_degrees = Vector3(-48,150 if i==0 else -52,0)
		light.light_energy = 0.62 if i==0 else 0.28

func decorate() -> void:
	shop.tick()
	if not shop.can_decorate():
		return
	_begin(true)
	room = G.casa.room_at(G.player.p).name
	items = shop.state.items.duplicate(true)
	items.reverse()
	selected = 0
	if G.trapos!=null and G.trapos.stage()=="casa":
		tutorial_index = items.find_custom(func(p): return p.sku==G.trapos.SKU and p.room=="")
		if tutorial_index>=0:
			selected = tutorial_index
	history.clear()
	moving = {}
	dirty = false
	camera = Camera3D.new()
	G.casa.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.near = 0.012
	camera.far = 2.85
	camera.make_current()
	_position_camera()

func _board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func _grid() -> Rect2:
	var area: Rect2 = shop.plan.rooms[room].area
	var scale_m := minf(712/area.size.x,448/area.size.y)
	return Rect2(Vector2(412,308)-area.size*scale_m/2,area.size*scale_m)

func _position_camera() -> void:
	if size.y<=0:
		return
	var cfg: Dictionary = shop.plan.rooms[room]
	var area: Rect2 = cfg.area
	var k := _grid().size.x/area.size.x
	var metres := k*_board().x.x
	var offset := (_board()*_grid().get_center()-size/2)/metres
	var mid := area.get_center()+offset
	# Right in the house is -X as seen from its door. Look down from under the lintel.
	camera.size = size.y/metres
	camera.transform = Transform3D(Basis(Vector3.LEFT,Vector3.BACK,Vector3.UP),Vector3(mid.x,cfg.y+2.42,mid.y))

func _select(idx: int) -> void:
	if items.is_empty():
		return
	selected = posmod(idx,items.size())
	status = ""
	queue_redraw()

func _change_room(dir: int) -> void:
	var keys: Array = shop.plan.rooms.keys()
	room = keys[posmod(keys.find(room)+dir,keys.size())]
	_position_camera()
	if not moving.is_empty():
		moving.room = room
		if Cat.wall(moving.sku):
			_hang([moving.turn,moving.x if int(moving.turn)%2==0 else moving.z])
		else:
			_move(Vector2i(moving.x,moving.z))
	else:
		status = ""
	queue_redraw()

func _pick() -> void:
	if items.is_empty():
		return
	moving = items[selected].duplicate()
	moving.erase("original")
	if moving.room!="":
		room = moving.room
		_position_camera()
		if moving.has("on"):                     # (its cell is wherever what it stands on has got to)
			var at: Vector2 = shop.plan.shown(moving,items).get_center()-shop.plan.rooms[room].area.position
			var cell := Vector2i((at*2-Vector2(Cat.cells(moving.sku,moving.turn))*0.5).round())
			moving.x = cell.x
			moving.z = cell.y
	else:
		moving.room = room
		moving.erase("on")
		moving.erase("slot")
		if Cat.wall(moving.sku):
			for turn in 4:
				var end: Vector2i = shop.plan.limits(moving.merged({"turn":turn},true))
				for along in (end.x if turn%2==0 else end.y)+1:
					if shop.plan.validate(moving.merged({"turn":turn,"x":along,"z":along},true),items)=="":
						_hang([turn,along])
						return
			_hang([0,0])
			return
		var last: Vector2i = shop.plan.limits(moving)
		for y in range(last.y,-1,-1):
			for x in range(last.x+1):
				moving.x = x
				moving.z = y
				if shop.plan.validate(moving,shop.plan.carry(items,selected,moving))=="":
					_move(Vector2i(x,y))
					return
	if Cat.wall(moving.sku):
		_hang([moving.turn,moving.x if int(moving.turn)%2==0 else moving.z])
		return
	_move(Vector2i(moving.x,moving.z))

## What hangs goes along the walls: [which one, where along it]
func _hang(at: Array) -> void:
	moving.turn = int(at[0])%4
	var last: Vector2i = shop.plan.limits(moving)
	moving.x = clampi(int(at[1]),0,maxi(0,last.x)) if moving.turn%2==0 else 0
	moving.z = clampi(int(at[1]),0,maxi(0,last.y)) if moving.turn%2 else 0
	_show_move()

func _show_move() -> void:
	var temp: Array = shop.plan.carry(items,selected,moving)
	status = shop.plan.validate(moving,temp)
	shop.render(temp,moving.uid)
	queue_redraw()

func _move(pos: Vector2i,rotating := false) -> void:
	var last: Vector2i = shop.plan.limits(moving)
	moving.x = clampi(pos.x,0,maxi(0,last.x))
	moving.z = clampi(pos.y,0,maxi(0,last.y))
	if not rotating:
		turn_origin = Vector2i(moving.x,moving.z)
	moving.erase("on")
	moving.erase("slot")
	moving.merge(shop.plan.perch(moving,items),true)      # (a small thing over a table stands on it)
	_show_move()

## One step back: the piece, and whatever stood on it
func _snapshot() -> void:
	var was := {}
	for i in items.size():
		if i==selected or (items[i].has("on") and int(items[i].on)==int(items[selected].uid)):
			was[i] = items[i].duplicate()
	history.append([selected,was])
	dirty = true

func _put() -> void:
	var temp: Array = shop.plan.carry(items,selected,moving)
	if shop.plan.validate(moving,temp)!="":
		return
	_snapshot()
	items = temp
	_cancel_move()

func _cancel_move() -> void:
	moving = {}
	status = ""
	drag = false
	shop.render(items)
	queue_redraw()

func _undo() -> void:
	if history.is_empty():
		return
	var old: Array = history.pop_back()
	selected = old[0]
	for i in old[1]:
		items[i] = old[1][i]
	if items[selected].room!="":
		room = items[selected].room
		_position_camera()
	dirty = not history.is_empty()
	_cancel_move()

func _save() -> void:
	if dirty:
		var result := items.duplicate()
		result.reverse()
		status = shop.apply(result)
		if status!="":
			queue_redraw()
			return
	close()
	G.hud.toast(Loc.t("mob_saved"),2.0)

func portrait_ready() -> bool:
	return preview is Portrait and preview.finished

func _style(delta: int) -> void:
	var ticket: Dictionary = shop.receipt
	var index := posmod(Cat.PORTRAITS.find(ticket.sku)+delta,Cat.PORTRAITS.size())
	ticket.sku = Cat.PORTRAITS[index]
	ticket.price = Cat.price(ticket.sku)
	preview.select_style(index)
	status = ""

func action(cmd: String) -> void:
	if not visible:
		return
	if not editing:
		match cmd:
			"back": close()
			"left","right":
				if preview is Portrait:
					_style(1 if cmd=="right" else -1)
				elif heirloom=="" and Cat.repeatable(shop.receipt.sku):
					qty = clampi(qty+(1 if cmd=="right" else -1),1,9)
			"turn":
				if preview==null or preview is Portrait:
					return
				spin = posmod(spin+1,4)
				preview.get_child(0).rotation.y = spin*PI/2
			"ok":
				if heirloom!="":
					close()
					G.trapos.claim()
					return
				if shop.receipt.store=="tulio":
					close()
					return
				var desc := "%d × %s"%[qty,Cat.title(shop.receipt.sku)]
				status = shop.buy(qty)
				if status=="":
					close()
					G.hud.toast(Loc.t("mob_delivered")%desc,3.0)
		queue_redraw()
		return
	if cmd=="prev" or cmd=="next":
		_change_room(-1 if cmd=="prev" else 1)
	elif cmd=="store":
		if not items.is_empty() and items[selected].room!="":
			_snapshot()
			var away: Dictionary = items[selected].duplicate()
			away.room = ""
			for key in ["original","on","slot"]:
				away.erase(key)
			items = shop.plan.carry(items,selected,away)
			status = ""
			_cancel_move()
	elif not moving.is_empty():
		var p := Vector2i(moving.x,moving.z)
		if Cat.wall(moving.sku) and cmd in ["turn","left","right","up","down"]:
			if cmd=="turn":
				_hang([int(moving.turn)+1,moving.x+moving.z])
			else:
				_hang(shop.plan.step_wall(moving,{"left":Vector2i.RIGHT,"right":Vector2i.LEFT,"up":Vector2i.DOWN,"down":Vector2i.UP}[cmd]))
			return
		match cmd:
			"back": _cancel_move()
			"ok": _put()
			"turn":
				moving.turn = (int(moving.turn)+1)%4
				_move(turn_origin,true)
			"left": _move(p+Vector2i.RIGHT)
			"right": _move(p+Vector2i.LEFT)
			"up": _move(p+Vector2i.DOWN)
			"down": _move(p+Vector2i.UP)
	elif cmd.begins_with("row"):
		_select(int(cmd.substr(3)))
	else:
		match cmd:
			"back": close()
			"save": _save()
			"undo": _undo()
			"up": _select(selected-1)
			"down": _select(selected+1)
			"left": _change_room(-1)
			"right": _change_room(1)
			"ok": _pick()
	queue_redraw()

func _point(pos: Vector2,pressed: bool) -> void:
	var p := _board().affine_inverse()*get_global_transform().affine_inverse()*pos
	if pressed:
		for cmd in hits:
			if hits[cmd].has_point(p):
				action(cmd)
				return
	if not editing or not _grid().has_point(p):
		return
	var area: Rect2 = shop.plan.rooms[room].area
	var local := area.size*(_grid().end-p)/_grid().size
	if moving.is_empty():
		if pressed:
			for layer in 4:                      # (from the top: what stands on something, what hangs, the furniture, the rugs)
				for i in items.size():
					if items[i].room==room and _layer(items[i])==layer and shop.plan.shown(items[i],items).grow(0.1 if layer==1 else 0.0).has_point(local+area.position):
						_select(i)
						_pick()
						return
	elif pressed or drag:
		drag = true
		if Cat.wall(moving.sku):
			_hang(shop.plan.nearest_wall(room,moving.sku,local))
			return
		_move(Vector2i((local*2-Vector2(Cat.cells(moving.sku,moving.turn))/2).round()))

func _layer(piece: Dictionary) -> int:
	if piece.has("on"):
		return 0
	return 1 if Cat.wall(piece.sku) else (3 if Cat.Home.rug(piece.sku) else 2)

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed:
			drag = false
		elif e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT:
				action("back")
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				action("up" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "down")
		elif e.device!=InputEvent.DEVICE_ID_EMULATION:
			_point(e.position,true)
		return
	if e is InputEventScreenDrag or (e is InputEventMouseMotion and drag):
		_point(e.position,false)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_R: action("turn"); return
			KEY_F: action("save"); return
			KEY_X,KEY_DELETE: action("store"); return
			KEY_Z: action("undo"); return
			KEY_Q: action("prev"); return
			KEY_TAB: action("next"); return
			KEY_A: action("left"); return
			KEY_D: action("right"); return
	if e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_X: action("turn"); return
			JOY_BUTTON_Y: action("store"); return
			JOY_BUTTON_START: action("save"); return
			JOY_BUTTON_LEFT_SHOULDER: action("undo"); return
			JOY_BUTTON_RIGHT_SHOULDER: action("next"); return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		action("back")
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		action("ok")
	else:
		for dir in ["up","down","left","right"]:
			if e.is_action_pressed("m_"+dir,true):
				action(dir)
				return

func _dimensions(id: String,r := 0) -> String:
	var xy := Cat.cells(id,r)
	if Cat.wall(id):
		var wide := "%.1f"%(Cat.model(id)[4]*0.5)
		return Loc.t("mob_wide")%(wide.replace(".",",") if Loc.comma() else wide)
	var metres := "%.1f × %.1f m"%[xy.x*0.5,xy.y*0.5]
	return "%d × %d %s   ·   "%[xy.x,xy.y,Loc.t("mob_cells")]+(metres.replace(".",",") if Loc.comma() else metres)

func _arrow(cmd: String,r: Rect2,d: Vector2,enabled := true) -> void:
	if enabled:
		hits[cmd] = r
	if r.size.x>200:
		_rule(r.position.x,r.get_center().y,141)
		_rule(r.end.x-141,r.get_center().y,141)
		r = Rect2(r.get_center()-Vector2(41,20),Vector2(82,40))
	_box(r,BLUE if enabled else SAND,6)
	_chevron(r.get_center(),d,PAPER if enabled else MUTED,minf(11,r.size.y*0.19))

func _action(cmd: String,word: String,r: Rect2,ink := INK,enabled := true,marked := false) -> void:
	if enabled:
		hits[cmd] = r
	_pen(word,r.grow(-6),28,ink if enabled else Color("ad9f89"),marked and enabled)

func _accept_key() -> String:
	if Controls.pad:
		return Controls.pad_label("a")
	# The editor handles these shortcuts before the remappable action.
	if Controls.keys.interact in [KEY_R, KEY_F, KEY_X, KEY_DELETE, KEY_Z, KEY_Q, KEY_TAB, KEY_A, KEY_D]:
		return Controls.glyph("ok")
	return Controls.glyph("interact")

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	hits.clear()
	draw_set_transform_matrix(_board())
	var wall := _board().affine_inverse()*Rect2(Vector2.ZERO,size)
	if not editing:
		draw_rect(wall,WALL)
		_card(wall)
	else:
		var frame := _grid()
		# The live orthographic view must remain open exactly under the grid.
		draw_rect(Rect2(wall.position,Vector2(wall.size.x,frame.position.y-wall.position.y)),WALL)
		draw_rect(Rect2(wall.position.x,frame.end.y,wall.size.x,wall.end.y-frame.end.y),WALL)
		draw_rect(Rect2(wall.position.x,frame.position.y,frame.position.x-wall.position.x,frame.size.y),WALL)
		draw_rect(Rect2(frame.end.x,frame.position.y,wall.end.x-frame.end.x,frame.size.y),WALL)
		_floor_plan(frame)
		_draw_list()
		_editor_footer(wall)

func _showroom(store: String) -> void:
	_box(Rect2(41,90,662,441),SHADE,8)
	_box(Rect2(39,86,662,441),PAPER,8,RULE,1)
	# Project the four feet into the card. Leave floor under the far edge
	# even for a long bed, without shifting the wall during a quarter turn.
	var picture := Rect2(95,87,550,412.5)
	var item = preview.get_child(0)
	var lens: Camera3D = preview.get_child(1)
	var camera_space := lens.basis.inverse()
	var scale_m := picture.size.y/lens.size
	var extent := Vector2(Cat.cells(item.sku,spin))*0.5
	var mid := picture.get_center()+Vector2.DOWN*float(item.height_m)*0.49*scale_m*camera_space.y.y
	var far := 0.5*scale_m*(maxf(extent.x,extent.y)*absf(camera_space.z.y)+minf(extent.x,extent.y)*absf(camera_space.x.y))
	var floor_top := clampi(floori(mid.y-far-15),202,362)
	_backdrop(store,floor_top)
	var soft: bool = Cat.model(item.sku)[2] in ["lamp","round","pouf","coatstand","globes"]
	for amount in [1.04,0.96,0.88]:
		var shadow := PackedVector2Array()
		for i in 32:
			var d := Vector2.from_angle(i*TAU/32)
			if not soft:
				d = d*0.32+d/maxf(absf(d.x),absf(d.y))*0.68
			var foot := camera_space*Vector3(d.x*extent.x,0,d.y*extent.y)
			shadow.append(mid+Vector2(4,4)+Vector2(foot.x,-foot.y)*scale_m*0.5*float(amount))
		draw_colored_polygon(shadow,Color("60361e18"))
	draw_texture_rect(preview.get_texture(),picture,false)
	var turn := Rect2(275,488,190,57)
	_sheet(turn)
	_action("turn","↻  "+Loc.t("mob_turn"),turn,BLUE)
	_sheet(Rect2(40,565,660,71))
	_pen("Calle del Santo" if store=="tulio" else Loc.t("mob_send"),Rect2(56,568,628,63),27,OLIVE)

func _print_for(id: String) -> Texture2D:
	if not prints.has(id):
		prints[id] = Art.picture(id)
	return prints[id]

func _art_card(wall: Rect2,id: String,problem: String,accept: String) -> void:
	var image := Rect2(68,88,600,480)
	_box(Rect2(image.position+Vector2(5,8),image.size).grow(32),SHADE)
	var commission := preview is Portrait
	var row := Cat.model(id)
	_box(image.grow(32),Color.hex(row[6]*256+255),3)
	_box(image.grow(21),Color.hex(row[7]*256+255),2)
	_box(image.grow(15),Color("55291e"),2)
	if not commission:
		draw_texture_rect(_print_for(id),image,false)
	elif portrait_ready():
		draw_texture_rect(preview.get_texture(),image,false)
	else:
		draw_rect(image,PAPER)
		_pen(Loc.t("chiki_painting"),image,32,INK)
	_sheet(Rect2(738,30,508,606))
	_ribbon(Vector2(761,30))
	_pen(Loc.t("chiki_art"),Rect2(775,62,436,52),28,OLIVE)
	if commission:
		_arrow("left",Rect2(764,125,54,60),Vector2.LEFT)
		_arrow("right",Rect2(1164,125,54,60),Vector2.RIGHT)
		_pen(Cat.title(id),Rect2(822,123,338,65),34,INK,true)
	else:
		_pen(Cat.title(id),Rect2(768,123,448,65),39,INK,true)
	_label(_dimensions(id),Rect2(764,197,456,37),20,BLUE)
	_rule(771,253,442)
	_pen("«"+Loc.t("nota_"+id)+"»",Rect2(773,275,438,53),26,INK)
	_pen("%d €"%Cat.price(id),Rect2(768,345,448,68),47,BLUE)
	_label(Loc.t("mob_balance")%G.money,Rect2(775,423,431,40),21,INK)
	if problem!="":
		_pen(Loc.t(problem),Rect2(767,483,446,42),24,RED)
	else:
		_label(Loc.t("mob_send"),Rect2(767,483,446,42),19,OLIVE)
	_rule(771,542,442)
	_action("back",Loc.t("mob_back"),Rect2(763,549,186,78))
	_action("ok",accept,Rect2(966,549,246,78),BLUE,problem in ["","mob_write"],true)
	var hints := [[_accept_key(),accept],[Controls.pad_label("b") if Controls.pad else "Esc",Loc.t("mob_back")]]
	if commission:
		hints.push_front(["← →",Loc.t("chiki_style")])
	_footer(wall,hints,Loc.t("chiki_style" if commission else "mob_send"))

func _card(wall: Rect2) -> void:
	var claim := not heirloom.is_empty()
	var id: String = heirloom if claim else shop.receipt.sku
	var store: String = "cash_mover" if claim else shop.receipt.store
	var multi := not claim and Cat.repeatable(id)
	var accept: String = Loc.t("trapos_claim" if claim else "mob_buy")
	var problem := ""
	if not claim and store!="tulio":
		problem = status if status=="mob_write" else shop.problem(qty)
	if store=="chiki":
		_art_card(wall,id,problem,accept)
		return
	_sign(store,ThemeDB.fallback_font if store=="tulio" else shop.shops[store].sign_font)
	_showroom(store)
	_sheet(Rect2(738,30,508,606))
	_ribbon(Vector2(761,30))
	_pen(Cat.title(id),Rect2(772,78,440,64),39,INK,true)
	_label(_dimensions(id),Rect2(764,158,456,37),22,BLUE)
	if store=="tulio":
		_label(Loc.t("mob_display"),Rect2(762,202,460,35),21,RED)
		_rule(771,257,442)
		_pen(Loc.t("mob_weekdays"),Rect2(772,274,440,59),29,INK)
		_label("9:30 – 14:00   ·   16:30 – 20:30",Rect2(772,332,440,42),22,BLUE)
		_pen(Loc.t("mob_saturday"),Rect2(772,397,440,59),29,INK)
		_label("10:00 – 14:00   ·   17:00 – 20:00",Rect2(772,455,440,42),22,BLUE)
		_rule(771,542,442)
		_action("back",Loc.t("mob_back"),Rect2(763,549,449,78),BLUE,true,true)
		_footer(wall,[[Controls.pad_label("x") if Controls.pad else "R",Loc.t("mob_turn")],[Controls.pad_label("b") if Controls.pad else "Esc",Loc.t("mob_back")]],Loc.t("mob_touch_shop"))
		return
	_label(Loc.t("trapos_measure") if claim else Loc.t("mob_have")%shop.owned(id),Rect2(762,202,460,35),19,MUTED)
	_rule(771,257,442)
	if claim:
		_pen(Loc.t("trapos_look"),Rect2(760,280,464,61),27,RED)
		_pen(Loc.t("trapos_free"),Rect2(764,362,456,65),33,BLUE)
		_label(Loc.t("trapos_delivery"),Rect2(762,458,460,44),19,INK)
	else:
		_label(Loc.t("mob_many" if multi else "mob_one"),Rect2(775,280,222,51),21,INK,true)
		if multi:
			for side in [-1,1]:
				var r := Rect2(1072+side*76,279,58,53)
				var enabled := qty>1 if side<0 else qty<9
				if enabled:
					hits["left" if side<0 else "right"] = r
				_box(r,BLUE if enabled else SAND)
				_label("−" if side<0 else "+",r,32,PAPER if enabled else MUTED)
			_pen(str(qty),Rect2(1060,275,82,56),31,INK)
		_label("%d × %d €"%[qty,Cat.price(id)],Rect2(776,358,203,62),23,INK,true)
		_pen("%d €"%(qty*Cat.price(id)),Rect2(993,350,214,73),42,BLUE)
		_label(Loc.t("mob_balance")%G.money,Rect2(775,436,431,40),21,INK,true)
		if problem!="":
			_pen(Loc.t(problem),Rect2(767,483,446,42),24,RED)
	_rule(771,542,442)
	_action("back",Loc.t("mob_back"),Rect2(763,549,186,78))
	_action("ok",accept,Rect2(966,549,246,78),BLUE,problem in ["","mob_write"],true)
	var hints := [[Controls.pad_label("x") if Controls.pad else "R",Loc.t("mob_turn")]]
	if multi:
		hints.append(["← →",Loc.t("mob_quantity")])
	hints.append([_accept_key(),accept])
	hints.append([Controls.pad_label("b") if Controls.pad else "Esc",Loc.t("mob_back")])
	_footer(wall,hints,Loc.t("mob_touch_shop"))

func _plan_edges(frame: Rect2) -> void:
	var ink := Color("62799a")
	draw_rect(frame.grow(3),Color("977456"),false,5)
	draw_rect(frame.grow(7),Color("d4bd9b"),false,2)
	var k: float = frame.size.x/shop.plan.rooms[room].area.size.x*0.5
	for i in int(frame.size.x/k)+1:
		var p := Vector2(frame.end.x-i*k,frame.end.y+9)
		draw_line(p,p+Vector2(0,7 if i%2==0 else 4),ink,1.3)
	for j in int(frame.size.y/k)+1:
		var p := Vector2(frame.position.x-9,frame.end.y-j*k)
		draw_line(p,p-Vector2(7 if j%2==0 else 4,0),ink,1.3)
	_tools(_board(),frame)

func _tile_rect(piece: Dictionary,frame: Rect2,k: float) -> Rect2:
	var r: Rect2 = shop.plan.shown(piece,items)
	r.position -= shop.plan.rooms[piece.room].area.position
	return Rect2(frame.end-r.end*k*2,r.size*k*2)

func _floor_plan(frame: Rect2) -> void:
	var cfg: Dictionary = shop.plan.rooms[room]
	var k: float = frame.size.x/cfg.area.size.x*0.5
	for i in range(cfg.grid.x+1):
		var x := frame.end.x-i*k
		draw_line(Vector2(x,frame.position.y),Vector2(x,frame.end.y),Color("fffbe196"),1.25)
	for j in range(cfg.grid.y+1):
		var y := frame.end.y-j*k
		draw_line(Vector2(frame.position.x,y),Vector2(frame.end.x,y),Color("fffbe196"),1.25)
	draw_rect(frame,PAPER,false,3)
	var anchors: Array = cfg.anchors.duplicate()
	for entry in items:
		if entry.room==room and entry.sku in ["armario","heredada"] and entry.uid!=moving.get("uid"):
			anchors.append_array(shop.plan.approaches(entry).filter(func(at): return cfg.area.has_point(at)))
	for p in anchors:
		var centre: Vector2 = frame.end-(p-cfg.area.position)*k*2
		draw_circle(centre,5,INK)
		draw_circle(centre,3,GOLD)
	var active: Dictionary = moving if not moving.is_empty() else (items[selected] if items.size()>0 else {})
	if active.get("room","")==room:
		var r := _tile_rect(active,frame,k)
		var c := GOLD if moving.is_empty() else (Color("48f0ab") if status=="" else Color("ff6750"))
		draw_rect(r,Color(c,0.25))
		draw_rect(r,c,false,4)
		var v := Vector2.DOWN.rotated(PI*0.5*int(active.turn))
		var mid := r.get_center()+v*(r.size*0.5-Vector2.ONE*6)
		draw_colored_polygon(PackedVector2Array([mid+v*5,mid+v.orthogonal()*7-v*6,mid-v.orthogonal()*7-v*6]),c)
	_plan_edges(frame)
	_pen(Loc.t("mob_decor"),Rect2(36,5,334,62),39,INK,true)
	_arrow("prev",Rect2(399,16,56,48),Vector2.LEFT)
	_pen(Loc.t("mob_"+room),Rect2(464,10,261,57),26,BLUE)
	_arrow("next",Rect2(734,16,56,48),Vector2.RIGHT)
	_sheet(Rect2(34,557,756,83))
	if _lesson()!="":
		_draw_tutorial()
	else:
		var message: String = Loc.t(status) if status!="" else Loc.t(_moving_tip() if not moving.is_empty() else "mob_legend")
		_pen(message,Rect2(50,561,724,39),23,BLUE if status=="" else RED)
		_label(Loc.t("mob_grid")%[cfg.grid.x,cfg.grid.y],Rect2(50,603,724,31),17,INK)

func _moving_tip() -> String:
	if moving.sku=="manta": return "gan_drape"
	if Cat.wall(moving.sku):
		return "mob_drag_wall"
	return "mob_drag_top" if moving.sku in Cat.SMALL else "mob_drag"

func _lesson() -> String:
	if tutorial_index<0 or status in ["mob_changed","mob_write"]:
		return ""
	if not moving.is_empty():
		if selected!=tutorial_index:
			return ""
		return "move" if status=="" else "blocked"
	if items[tutorial_index].room!="":
		return "save"
	return "pick" if selected==tutorial_index else "find"

func _draw_tutorial() -> void:
	var lesson := _lesson()
	var step := 3 if lesson=="save" else (2 if not moving.is_empty() else 1)
	var accent := RED if lesson=="blocked" else BLUE
	var title: String = Loc.t(status) if lesson=="blocked" else Loc.t("trapos_guide_"+lesson)
	var tip: String = Loc.t("trapos_tip_"+lesson)
	if lesson=="move":
		tip = Loc.t("trapos_tip_touch" if Touch.on else ("trapos_tip_pad" if Controls.pad else "trapos_tip_move"))
		if Controls.pad and not Touch.on:
			tip = Controls.pad_text(tip)
	_pen("%d/3"%step,Rect2(42,568,75,55),32,accent,true)
	draw_line(Vector2(122,570),Vector2(122,627),RULE)
	_pen(title,Rect2(140,561,633,39),24,accent,false,true)
	_label(tip,Rect2(140,601,633,33),18,INK,true)

func _sketch(piece: Dictionary,position_on_sheet: Vector2,k: float) -> void:
	var sku: String = piece.sku
	if sku=="boda" or sku in Cat.PAINTINGS or sku in Cat.FRAMED:
		var picture := Rect2(position_on_sheet-Vector2(25,20)*k,Vector2(50,40)*k)
		draw_rect(picture.grow(3*k),WOOD)
		if sku in Cat.FRAMED:
			var uid := int(piece.uid)
			if not prints.has(uid):
				prints[uid] = Portrait.print_of(piece.get("portrait",""))
			if prints[uid]!=null:
				draw_texture_rect(prints[uid],picture,false)
		else:
			draw_texture_rect(_print_for(sku),picture,false)
		return
	if sku=="manta":
		var pattern := preload("res://scripts/manta_lana.gd").pattern(int(piece.get("yarn",273)))
		draw_texture_rect(pattern,Rect2(position_on_sheet-Vector2(18,22)*k,Vector2(36,44)*k),false)
		return
	if sku=="tapete":
		var yarn := preload("res://scripts/lana.gd").colours(int(piece.get("yarn",273)))
		draw_set_transform_matrix(_board()*Transform2D(0,Vector2.ONE*k,0,position_on_sheet))
		for j in 3:
			for i in 12:
				draw_circle(Vector2.from_angle(i*TAU/12)*(18-7*j),7,Color.hex((int(yarn[2-j])<<8)|255),true,-1,true)
		draw_set_transform_matrix(_board())
		return
	var row: Array = [] if Cat.Home.INFO.has(sku) else Cat.model(sku)
	_icon(_board(),sku,row,position_on_sheet,k)

func _draw_list() -> void:
	_sheet(Rect2(814,22,436,618))
	_ribbon(Vector2(835,22))
	_pen(Loc.t("mob_storage"),Rect2(872,29,260,55),33,INK)
	_label("%d / %d"%[selected+1 if items else 0,items.size()],Rect2(1138,34,90,45),18,BLUE)
	if not moving.is_empty():
		_draw_move()
		return
	_arrow("up",Rect2(836,91,392,42),Vector2.UP,items.size()>1)
	if items.is_empty():
		_pen(Loc.t("mob_empty"),Rect2(840,216,382,52),27,INK)
		_label("Cash Mover  ·  Alameda",Rect2(840,276,382,42),19,BLUE)
	var start := clampi(selected-2,0,maxi(0,items.size()-PAGE))
	for j in mini(PAGE,items.size()):
		var idx := start+j
		var it: Dictionary = items[idx]
		var row := Rect2(836,136+j*60,392,60)
		hits["row"+str(idx)] = row
		var chosen := idx==selected
		if j>0:
			_rule(838,row.position.y,387)
		_sketch(it,row.position+Vector2(33,30),1.0)
		_pen(Cat.title(it.sku),Rect2(row.position+Vector2(73,0),Vector2(311,34)),24 if chosen else 21,BLUE if chosen else INK,chosen,true)
		var where: String = Loc.t("mob_"+it.room) if it.room!="" else Loc.t("mob_stored")
		if it.has("on"):
			var under: Dictionary = shop.plan.host(it,items)
			if not under.is_empty():
				where += "  ·  "+Loc.t("mob_over")%Cat.title(under.sku)
		if it.uid<0:
			where += "  ·  "+Loc.t("mob_original")
		_label(where,Rect2(row.position+Vector2(74,36),Vector2(308,22)),15,RED if idx==tutorial_index else MUTED,true)
	_arrow("down",Rect2(836,439,392,42),Vector2.DOWN,items.size()>1)
	var placed: bool = not items.is_empty() and items[selected].room!=""
	_action("ok",Loc.t("mob_move" if placed else "mob_place"),Rect2(834,482,192,50),BLUE,not items.is_empty(),_lesson()=="pick")
	_action("store",Loc.t("mob_pack"),Rect2(1038,482,192,50),INK,placed)
	_action("undo",Loc.t("mob_undo"),Rect2(837,532,389,45),INK,not history.is_empty())
	_rule(839,577,387)
	_action("back",Loc.t("mob_cancel"),Rect2(834,578,192,57))
	_action("save",Loc.t("mob_save"),Rect2(1038,578,192,57),BLUE,true,_lesson()=="save")

func _draw_move() -> void:
	_rule(839,86,387)
	_sketch(moving,Vector2(1032,139),2.1)
	_pen(Cat.title(moving.sku),Rect2(839,176,386,45),29,BLUE,true)
	_label(_dimensions(moving.sku,moving.turn),Rect2(839,232,386,32),19,INK)
	for cmd in ["left","right","up","down"]:
		var v: Vector2 = {"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN}[cmd]
		_arrow(cmd,Rect2(Vector2(992,356)+v*81,Vector2(80,68)),v)
	_pen("%d°"%(90*int(moving.turn)),Rect2(996,361,72,56),28,INK)
	if items[selected].room!="":
		_action("turn",Loc.t("mob_turn"),Rect2(834,510,192,64),BLUE)
		_action("store",Loc.t("mob_pack"),Rect2(1038,510,192,64))
	else:
		_action("turn","↻  "+Loc.t("mob_turn"),Rect2(838,510,388,64),BLUE)
	_rule(839,577,387)
	_action("back",Loc.t("mob_back"),Rect2(834,578,192,57))
	_action("ok",Loc.t("mob_put"),Rect2(1038,578,192,57),BLUE,status=="",_lesson()=="move")

func _editor_footer(wall: Rect2) -> void:
	var pad := Controls.pad
	var hints := []
	var guide := ""
	if moving.is_empty():
		hints.append(["↑ ↓",Loc.t("fit_hints")[1]])
		hints.append(["← →",Loc.t("mob_room")])
		var placed: bool = not items.is_empty() and items[selected].room!=""
		hints.append([_accept_key(),Loc.t("mob_move" if placed else "mob_place")])
		if placed:
			hints.append([Controls.pad_label("y") if pad else "X",Loc.t("mob_pack")])
		hints.append([Controls.pad_label("lb") if pad else "Z",Loc.t("mob_undo")])
		hints.append([Controls.pad_label("start") if pad else "F",Loc.t("mob_save")])
		hints.append([Controls.pad_label("b") if pad else "Esc",Loc.t("mob_cancel")])
	else:
		hints.append(["↔ ↕",Loc.t("mob_move")])
		hints.append([Controls.pad_label("x") if pad else "R",Loc.t("mob_turn")])
		hints.append([Controls.pad_label("rb") if pad else "Q Tab",Loc.t("mob_room")])
		if items[selected].room!="":
			hints.append([Controls.pad_label("y") if pad else "X",Loc.t("mob_pack")])
		hints.append([_accept_key(),Loc.t("mob_put")])
		hints.append([Controls.pad_label("b") if pad else "Esc",Loc.t("mob_back")])
	if Touch.on:
		guide = Loc.t("mob_grid")%[shop.plan.rooms[room].grid.x,shop.plan.rooms[room].grid.y] if _lesson()!="" else Loc.t("mob_touch_rooms")
	_footer(wall,hints,guide)

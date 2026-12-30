extends "res://scripts/garaje_panel.gd"
## Shares the garage's isolated turntable, never the live vehicle's meshes
## or materials. Only a confirmed work order can reach the workshop.
const Bike = preload("res://scripts/mobileta.gd")
const Car = preload("res://scripts/car.gd")
const SOLID := [0xf4f4f0,0x1f1f24,0x8d99ae,0xd42027,0xef7f1a,0xe6c229,0x2f8a3a,0x158e90,0x6fb7e6,0x254196,0x7d3fc4,0xef8fa9]
const METAL := [0xd8e3ee,0x535c72,0xaf213b,0xce7649,0xd5a438,0x16865c,0x1b82ba,0x6952b7]
const SERVICES := {"repair":0,"random":10,"paint":50,"metal":150,"original":25,"swap":10}
var vehicle
var station
var cycle := false
var options: Array = []
var service := ""
var colour_index := 0
var resume_tour := Callable()

# Only the data the turntable reads. No physics body, keys or entry in the town's fleet.
class DisplayPanda:
	var kind := "panda"
	var spec: Dictionary = Car.SPECS.panda
	var hp := 80.0
	var paint := 0xd42027
	var factory_paint := 0xd42027
	var metallic := false

func tour(then: Callable) -> void:
	var v = G.in_car if G.in_car!=null else G.recadera.riding
	if v==null:
		# Conversations usually start on foot, a few metres from the parked car.
		var nearest := 18.0
		for parked in [G.paca_car,shop.live]:
			if not is_instance_valid(parked) or not parked.visible: continue
			var pos: Vector3 = parked.global_position
			var distance: float = G.player.p.distance_to(Vector2(pos.x,pos.z))
			if distance < nearest:
				nearest = distance
				v = parked
	if not (v is Bike) and (not (v is Car) or G.cop_car(v) or v.gold_edition or v.kind=="yondir"):
		v = DisplayPanda.new()
	resume_tour = then
	_open_bay(v,{})

func gift(v) -> bool:
	if G.coop or G.chavisca or not G.stats.get("xandro_intro",false) or G.stats.get("taller_regalo_usado",false):
		return false
	return is_instance_valid(v) and (v==G.paca_car or (v==shop.live and shop.owns(shop.live_id)))

static func random_paint(v) -> int:
	if not (v is Bike) and v.kind=="yondir":
		return Models.Y_YELLOW if v.paint==Models.Y_GREEN else Models.Y_GREEN
	var pool := SOLID.duplicate()
	pool.erase(v.paint)
	return pool.pick_random()

func inspect(v,where: Dictionary) -> void:
	if visible or not where.has("garage") or (not (v is Bike) and G.cop_car(v)):
		return
	_open_bay(v,where)

func _open_bay(v,where: Dictionary) -> void:
	vehicle = v
	station = where
	cycle = v is Bike
	confirm = false
	message = ""
	options = []
	if not cycle:
		options.append("repair")
	if not cycle and v.kind=="yondir":
		options.append("swap")
	else:
		options.append_array(["random","paint","metal","original"])
	service = "repair" if not resume_tour.is_valid() and not cycle and v.hp<v.spec.hp else ("swap" if options.has("swap") else "paint")
	colour_index = 0
	_start_panel("taller")
	title = v.title if cycle else v.spec.name
	if v==shop.live:
		title = shop.title(shop.live_id)
	if cycle:
		# Copy the existing trim, number and luggage without a second driver.
		model = v.duplicate(0)
		preview.add_child(model)
		model.transform = Transform3D.IDENTITY
		_frame_model(2.12,1.37,true)
	elif v.kind in ["brofost","primo","gaseosas"]:
		# Procedural vans have no SK model. Build fresh panels and enamel
		# in the turntable's own world, independent of the parked van.
		var van := Car.new()
		van.arcade = true
		van.freeze = true
		preview.add_child(van)
		van.set_physics_process(false)
		van.setup(v.kind,v.factory_paint,Vector2.ZERO,0.0)
		van.position = Vector3.ZERO
		model = van
		_frame_model(v.spec.len,2.7,false)
	else:
		model = Models.make_from(Models.SK,v.kind,v.spec,v.paint)
		preview.add_child(model)
		var extent: Vector3 = model.get_meta("size")
		_frame_model(extent.z,extent.y,false)
	_select(service)

func close() -> void:
	super.close()
	vehicle = null
	station = null
	resume_tour = Callable()

func cost(key: String) -> int:
	if key=="paint" and gift(vehicle):
		return 0
	return mini(G.money,G.repair_price(vehicle)) if key=="repair" else SERVICES[key]

func palette() -> Array:
	return METAL if service=="metal" else SOLID

func colour() -> int:
	match service:
		"original": return vehicle.factory_paint
		"swap": return random_paint(vehicle)
		"paint","metal": return palette()[colour_index]
	return vehicle.paint

func metal() -> bool:
	return service=="metal" or (service in ["repair","random"] and vehicle.metallic)

func _select(key: String) -> void:
	service = key
	if key in ["paint","metal"]:
		colour_index = maxi(0,palette().find(vehicle.paint))
		if colour()==vehicle.paint and metal()==vehicle.metallic:
			colour_index = (colour_index+1)%palette().size()
	_preview()

func _preview() -> void:
	if cycle:
		Bike.coat(model,vehicle.factory_paint,colour(),metal())
	elif model is Car:
		(model as Car).repaint(colour(),metal())
	else:
		Models.repaint(vehicle.kind,model,colour(),metal())
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func unavailable() -> String:
	if service=="repair":
		if vehicle.hp>=vehicle.spec.hp:
			return Loc.t("paint_intact")
	elif service!="random" and colour()==vehicle.paint and metal()==vehicle.metallic:
		return Loc.t("paint_same")
	if cost(service)>G.money:
		return Loc.t("gar_funds")%Euro._eur(cost(service)-G.money)
	return ""

func action(key: String) -> void:
	if not visible:
		return
	if resume_tour.is_valid() and key in ["ok","back"]:
		var then := resume_tour
		close()
		then.call()
		return
	if key=="turn":
		_turn(PI*0.25)
	elif key=="back":
		if not confirm:
			close()
			return
		confirm = false
	elif key=="ok":
		if unavailable()!="":
			return
		if not confirm:
			confirm = true
		else:
			var job := {"key":service,"cost":cost(service),"paint":random_paint(vehicle) if service=="random" else colour(),"metal":service=="metal"}
			var v = vehicle
			var where = station
			close()
			G._work_order(v,where,job)
			return
	elif not confirm:
		if key in options:
			_select(key)
		elif key in ["up","down"] or (key in ["left","right"] and not service in ["paint","metal"]):
			_select(options[posmod(options.find(service)+(-1 if key in ["up","left"] else 1),options.size())])
		elif service in ["paint","metal"]:
			if key.begins_with("swatch_"):
				colour_index = int(key.get_slice("_",1))
			elif key in ["left","right"]:
				colour_index = posmod(colour_index+(1 if key=="right" else -1),palette().size())
			_preview()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_up",true) or e.is_action_pressed("m_down",true):
		action("up" if e.is_action_pressed("m_up",true) else "down")
	elif e is InputEventKey and e.pressed and e.physical_keycode in [KEY_W,KEY_S]:
		action("up" if e.physical_keycode==KEY_W else "down")
	else:
		super.input(e)

func _bay_controls() -> void:
	if service in ["paint","metal"]:
		var colours := palette()
		var step := 594.0/colours.size()
		for i in colours.size():
			var c := Vector2(51+(i+0.5)*step,585)
			if not confirm:
				hits["swatch_"+str(i)] = Rect2(c-Vector2(step/2,30),Vector2(step,60))
			var active := i==colour_index
			draw_circle(c,23 if active else 18,GOLD if active else Color("55687a"),true,-1,true)
			draw_circle(c,19 if active else 17,NAVY,true,-1,true)
			draw_circle(c,16,Color.hex((int(colours[i])<<8)|255),true,-1,true)
			if service=="metal":
				draw_arc(c,11,3.54,5.04,18,Color("ffffffaa"),2.6,true)
	else:
		_label(Loc.t("paint_note_"+service),Rect2(62,556,565,56),19,PAPER)
	hits.turn = Rect2(655,556,110,56)
	_label(Loc.t("gar_turn"),hits.turn,20,SKY)

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0 or not is_instance_valid(vehicle):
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
	_pen(Loc.t("paint_title"),Rect2(123,0,410,88),42,PAPER,false,true)
	_label(title,Rect2(560,0,346,88),25,SKY)
	_label(Loc.t("gar_wallet"),Rect2(931,0,125,88),20,PAPER)
	_pen(Euro._eur(G.money),Rect2(1060,0,185,88),32,GOLD)
	_bay()
	_sheet(Rect2(803,116,440,510))
	var visiting := resume_tour.is_valid()
	_label(Loc.t("paint_demo" if visiting else "paint_work"),Rect2(830,128,387,38),19,MUTED,true)
	var y := 174
	for key in options:
		var r := Rect2(827,y,392,49)
		if not confirm:
			hits[key] = r
		var active: bool = key==service
		_box(r,BLUE if active else SAND,6)
		_label(Loc.t("paint_"+key),Rect2(r.position+Vector2(12,0),Vector2(279,49)),20,PAPER if active else INK,true)
		_label(Euro._eur(cost(key)),Rect2(1117,y,94,49),20,GOLD if active else BLUE)
		y += 55
	var disabled := "" if visiting else unavailable()
	var info: String = Loc.t("gar_after")%Euro._eur(G.money-cost(service)) if confirm else title
	if not confirm and service in ["paint","metal"]:
		info = Loc.t("paint_choose")
	if visiting:
		info = Loc.t("paint_try")
	elif service=="paint" and gift(vehicle):
		info = Loc.t("paint_gift")
	if disabled!="":
		info = disabled
	_label(info,Rect2(830,447,386,38),18,RED if disabled!="" else BLUE)
	var caption: String = Loc.t("gar_confirm")%Euro._eur(cost(service)) if confirm else Loc.t("paint_next")
	if visiting:
		caption = Loc.t("xandro_trabajito")
	hits.ok = Rect2(829,490,388,62)
	_box(hits.ok,MUTED if disabled!="" else (OLIVE if confirm else GOLD),8)
	_pen(caption,hits.ok.grow(-8),27,PAPER if confirm or disabled!="" else NAVY)
	hits.back = Rect2(829,556,388,58)
	_label(Loc.t("gar_cancel" if confirm else "gar_back"),hits.back,22,BLUE)
	_footer(wall,[["↑ ↓",Loc.t("paint_work")],["‹  ›",Loc.t("paint_colour")],[Controls.pad_label("x") if Controls.pad else "R",Loc.t("gar_turn")],[Controls.pad_label("a") if Controls.pad else Controls.glyph("interact"),caption],[Controls.pad_label("b") if Controls.pad else "Esc",Loc.t("gar_back")]],Loc.t("paint_touch"))

extends RefCounted
## Daily self-service furniture sales. The slot's stats own both the receipt and every copy.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Product = preload("res://scripts/mueble.gd")
const Inherited = preload("res://scripts/mueble_casa.gd")
const Plan = preload("res://scripts/plano_muebles.gd")
const FurniturePanel = preload("res://scripts/muebles_panel.gd")
const Chara = preload("res://scripts/chara.gd")
var G
var panel
var state := {}
var plan := Plan.new()
var renovation := -1
var yard := false
var models := {}
var shops := {}
var here := ""
var near := -1
var receipt := {}
var home_hint := false
var shop_hint := false
var sleeper: Node3D
var quilt: Node3D
var _away := []                      # (uids hidden for a scene: clear_for)

func setup(game) -> void:
	G = game
	panel = FurniturePanel.new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	for key in Cat.POOLS:
		var store = G.world.get(key)
		if store!=null:
			shops[key] = store

func restore() -> void:
	if shops.is_empty() or G.casa==null:
		return
	if panel.visible:
		panel.close()
	if not G.stats.has("muebles"):
		G.stats["muebles"] = {"seed":randi_range(1,2147483646),"next":1,"items":[],"day":-1,"shops":{}}
	state = G.stats.muebles
	shop_hint = false
	home_hint = false
	here = ""
	near = -1
	_refresh_day()
	_rebuild_home()

func _refresh_day() -> void:
	if int(state.day)!=G.day_n:
		state.day = G.day_n
		state.shops = {}
	for key in shops:
		if not state.shops.has(key):
			state.shops[key] = {"ids":Cat.stock(key,G.day_n,int(state.seed)),"sold":[]}
		var stock: Dictionary = state.shops[key]
		shops[key].dentro.show_stock(stock.ids,stock.sold,G.day_n)

func _rebuild_home() -> void:
	if G.sitting.has("return_to"):
		G.stand_up()
	rise()
	renovation = G.casa.state
	yard = Plan.yard(G.casa)
	plan.build(G.casa)
	Cat.Home.furnish(state.items,renovation,plan.rooms)
	var returned := plan.reconcile(state.items)
	if returned>0:
		G.hud.toast(Loc.t("mob_return_one") if returned==1 else Loc.t("mob_return")%returned,4.0)
	render(state.items)
	_facilities()

func _facilities() -> void:
	var home = G.casa
	var spots := plan.facilities(state.items)
	home.wardrobe_spot = Vector2.INF
	home.bed_spot = Vector2.INF
	home.bed_area = Rect2()
	for item in state.items:
		if item.room=="" or not spots.has(item.sku):
			continue
		if item.sku=="armario":
			home.wardrobe_front = plan.front(item)
			home.wardrobe_spot = home.INSIDE+spots.armario
		elif item.sku=="heredada":
			home.bed_area = plan.footprint(item)
			home.bed_spot = home.INSIDE+spots.heredada

func tick() -> void:
	if shops.is_empty() or G.casa==null:
		return
	if state.is_empty() or not is_same(state,G.stats.get("muebles")):
		restore()
	if int(state.day)!=G.day_n:
		_refresh_day()
	if renovation!=G.casa.state or yard!=Plan.yard(G.casa):
		_rebuild_home()
	here = ""
	near = -1
	if not G.indoors:
		if G.in_car==null and G.world.koketa!=null and G.world.koketa.tulio!=null and G.world.koketa.tulio.near_window(G.player.p):
			here = "tulio"
			near = 0
		return
	if G.inside_of==null:
		return
	for key in shops:
		var room = shops[key].dentro
		if room==G.inside_of and room.open:
			here = key
			near = room.nearest(G.player.p)
			break

func can_decorate() -> bool:
	return G.indoors and G.inside_of==G.casa and G.casa!=null and not state.is_empty() and not G.casa.room_at(G.player.p).name in Plan.NO_ROOM

func at_editor() -> bool:
	return G.player.p.distance_to(G.casa.INSIDE+Plan.DECORATE)<0.32

## Only committed items in this room are usable. Measure to the edge (even at
## the foot of a double bed), then select the nearest cushion across its width.
func rest_near() -> Dictionary:
	if models.is_empty() or not G.indoors or G.inside_of!=G.casa or panel.visible or not G.sitting.is_empty():
		return {}
	var pos: Vector2 = G.player.p
	var local: Vector2 = pos-G.casa.INSIDE
	if at_editor():
		return {}
	var room: String = G.casa.room_at(pos).name
	var facing := Vector2(sin(G.player.h),cos(G.player.h))
	var best := INF
	var result := {}
	for item in state.items:
		if item.room!=room or not models.has(int(item.uid)):
			continue
		var model: Product = models[int(item.uid)]
		if model.places.is_empty():
			continue
		var rect := plan.footprint(item)
		var edge := local.clamp(rect.position,rect.end)
		var distance := local.distance_to(edge)
		if distance>0.79:
			continue
		# Turning towards a piece breaks ties in a tight row of chairs.
		var score := distance-0.18*facing.dot(local.direction_to(edge))
		if score>=best:
			continue
		best = score
		var here := model.to_local(G.player.global_position)
		var place := model.places[0]
		for p in model.places:
			if absf(p.x-here.x)<absf(place.x-here.x):
				place = p
		var at := model.to_global(place)
		var forward := -model.global_basis.z
		result = {"uid":int(item.uid),"bed":model.bed,"p":Vector2(at.x,at.z),"y":at.y,
			"h":atan2(forward.x,forward.z),"place":place}
	return result

## Keep the walking body beside the mattress, at the exact accessible point
## it will wake up on. Only its likeness goes on the bed during the fade.
func lie_down(rest: Dictionary) -> void:
	var model: Product = models[rest.uid]
	var who := Chara.new()
	who.setup(G.player.look.duplicate())
	who.set_blink(1.0)
	# Only the head is above the covers. Keeping the hidden outfit out of the
	# scene prevents winter coats, skirts and accessories piercing the quilt.
	sleeper = who.neck
	who.inner.remove_child(sleeper)
	who.free()
	Chara.FigureLight.set_room(sleeper,not bool(model.get_meta("open",false)))
	model.add_child(sleeper)
	var pillow: Vector3 = rest.place
	quilt = model.cover(pillow)
	sleeper.scale = Vector3.ONE*0.91
	sleeper.rotation = Vector3(-PI/2+0.14,PI,0)
	sleeper.position = Vector3(pillow.x,1.035,pillow.z-1.49)
	G.player.vis.visible = false

func rise() -> void:
	if not is_instance_valid(sleeper):
		return
	sleeper.queue_free()
	sleeper = null
	quilt.queue_free()
	quilt = null
	G.player.vis.visible = true

## View the seated player from the front quarter, or the sleeper from the
## side. Try both sides of the furniture, keeping the camera inside the room.
func rest_view() -> Array:
	var sleeping := is_instance_valid(sleeper)
	var focus: Vector3 = G.player.global_position+Vector3.UP*1.03
	var front: Vector3 = G.player.global_basis.z
	if sleeping:
		focus = sleeper.to_global(Vector3(0,0.98,0))
		front = -sleeper.get_parent().global_basis.z
	var centre := Vector2(focus.x,focus.z)
	var area: Rect2 = plan.rooms[G.casa.room_at(G.player.p).name].area
	area = area.grow(-0.4)
	area.position += G.casa.INSIDE
	var eye := centre
	var best := -INF
	for angle in ([1.22,-1.22,0.65,-0.65,2.1,-2.1] if sleeping else [0.72,-0.72,1.22,-1.22,1.85,-1.85]):
		var offset := Vector2(front.x,front.z).rotated(angle)*(2.35 if sleeping else 2.98)
		var candidate := (centre+offset).clamp(area.position,area.end)
		var score := centre.distance_to(candidate)-0.25*absf(absf(angle)-(1.22 if sleeping else 0.72))
		if score>best:
			best = score
			eye = candidate
	return [Vector3(eye.x,G.player.global_position.y+(2.31 if sleeping else 1.94),eye.y),focus]

func entered(place) -> void:
	if shops.is_empty():
		return
	tick()
	if G.trapos!=null and G.side==null:
		if here=="cash_mover" and G.trapos.stage()=="tienda":
			G.hud.toast(Loc.t("trapos_shop_hint"),6.0)
			return
		if place==G.casa and G.trapos.stage()=="casa" and not G.trapos._placed():
			G.hud.toast(Loc.t("trapos_home_hint"),6.0)
			return
	if not shop_hint and here!="":
		shop_hint = true
		G.hud.toast(Loc.t("mob_hint"),4.5)
	elif place==G.casa and not models.values().any(func(model): return model.bed):
		G.hud.toast_warning(Loc.t("mob_no_bed"),4.5)
	elif not home_hint and place==G.casa:
		home_hint = true
		G.hud.toast(Loc.t("mob_home_hint" if state.items.any(func(p): return p.uid>0 and p.room=="") else "mob_home_edit"),4.5)

func prompt() -> String:
	if near<0 or here=="":
		return ""
	if here=="tulio":
		return Loc.t("mob_view")+" · "+Cat.title("sofa_tulio")
	var stock: Dictionary = state.shops[here]
	var id: String = stock.ids[near]
	return Loc.t("mob_view")+" · "+Cat.title(id)+" · "+(Loc.t("mob_sold") if stock.sold.has(id) else "%d €"%Cat.price(id))

func inspect_item() -> void:
	tick()
	if near<0 or here=="":
		return
	if here=="tulio":
		receipt = {"store":here,"sku":"sofa_tulio"}
		panel.inspect_item()
		return
	var stock: Dictionary = state.shops[here]
	var id: String = stock.ids[near]
	receipt = {"store":here,"day":G.day_n,"index":near,"sku":id,"price":Cat.price(id)}
	panel.inspect_item()

func owned(id: String) -> int:
	var n := 0
	for p in state.items:
		if p.sku==id:
			n+=1
	return n

func inspect_painting(pose := false) -> void:
	tick()
	if not G.pintadas.exhibiting() or state.is_empty():
		return
	var id: String = Cat.PORTRAITS[0] if pose else G.pintadas.painting()
	receipt = {"store":"chiki","day":G.day_n,"sku":id,"price":Cat.price(id)}
	panel.inspect_item()

func problem(quantity: int) -> String:
	if receipt.get("store")=="chiki":
		var commission: bool = receipt.sku in Cat.PORTRAITS
		if not G.pintadas.exhibiting() or receipt.day!=G.day_n or (not commission and receipt.sku!=G.pintadas.painting()) \
				or not is_same(state,G.stats.get("muebles")) or receipt.price!=Cat.price(receipt.sku):
			return "mob_changed"
		if quantity!=1:
			return "mob_qty"
		if commission and not panel.portrait_ready():
			return "chiki_painting"
		if not commission and owned(receipt.sku)>0:
			return "mob_sold"
		return "mob_funds" if G.money<receipt.price else ""
	if receipt.is_empty() or not shops.has(receipt.store):
		return "mob_changed"
	var store = shops[receipt.store]
	if not G.indoors or G.inside_of!=store.dentro or not store.open_at(G.weekday,G.clock):
		return "mob_shut"
	if receipt.day!=G.day_n or receipt.day!=state.day or not is_same(state,G.stats.get("muebles")):
		return "mob_changed"
	var stock: Dictionary = state.shops[receipt.store]
	var id: String = receipt.sku
	if stock.ids[receipt.index]!=id or Cat.price(id)!=receipt.price or store.dentro.nearest(G.player.p)!=receipt.index:
		return "mob_changed"
	if stock.sold.has(id):
		return "mob_sold"
	if quantity<1 or quantity>9 or (quantity!=1 and not Cat.repeatable(id)):
		return "mob_qty"
	if G.money<int(receipt.price)*quantity:
		return "mob_funds"
	return ""

## Move one already-paid decoration into the same saved collection as shop furniture.
func store_from_bag(id: String) -> bool:
	if not Cat.MARKET.has(id) or state.is_empty() or not is_same(state,G.stats.get("muebles")):
		return false
	if int(G.stats.get("inv",{}).get(id,0)) < 1:
		return false
	G.inventario.remove_item(id,1)
	state.items.append({"uid":int(state.next),"sku":id,"room":"","x":0,"z":0,"turn":0})
	state.next = int(state.next)+1
	return true

## Something given back or found, straight into storage: once only, however often it is asked for. True if it is there.
func gift(id: String, portrait := "") -> bool:
	if state.is_empty() or not is_same(state,G.stats.get("muebles")) or not Cat.known(id):
		return false
	if not state.items.any(func(p): return p.sku==id):
		if id in Cat.FRAMED and portrait.is_empty(): return false
		state.items.append({"uid":int(state.next),"sku":id,"room":"","x":0,"z":0,"turn":0})
		if not portrait.is_empty(): state.items.back().portrait = portrait
		state.next = int(state.next)+1
	return true

## Out of the way for a scene: hides whatever stands or hangs over `area` (metres of the house's plan) of a room, with
## what is on it; `clear_back` puts it back. Nothing saved is touched.
func clear_for(room: String,area: Rect2) -> void:
	clear_back()
	for p in state.get("items",[]):
		var under := plan.host(p,state.items)
		var base: Dictionary = p if under.is_empty() else under
		if base.room==room and models.has(int(p.uid)) and plan.footprint(base).intersects(area):
			models[int(p.uid)].visible = false
			models[int(p.uid)].body.collision_layer = 0
			_away.append(int(p.uid))

func clear_back() -> void:
	for p in state.get("items",[]):
		if int(p.uid) in _away and models.has(int(p.uid)):
			models[int(p.uid)].visible = true
			models[int(p.uid)].body.collision_layer = 1 if plan.on_floor(p) else 0
	_away.clear()

func buy(quantity: int) -> String:
	var error := problem(quantity)
	if error!="":
		return error
	var id: String = receipt.sku
	# A unique painting is sold while the player owns it, even after a day change.
	var gallery: bool = receipt.store=="chiki"
	var portrait := ""
	if id in Cat.PORTRAITS:
		portrait = panel.preview.snapshot()
		if portrait.is_empty():
			return "mob_write"
	var stock: Dictionary = {} if gallery else state.shops[receipt.store]
	G.money -= int(receipt.price)*quantity
	for i in quantity:
		state.items.append({"uid":int(state.next),"sku":id,"room":"","x":0,"z":0,"turn":0})
		if not portrait.is_empty():
			state.items.back().portrait = portrait
		state.next = int(state.next)+1
	if not gallery and not Cat.repeatable(id):
		stock.sold.append(id)
	if not G.coop and not G._save(G.save_si):
		state.items.resize(state.items.size()-quantity)
		state.next = int(state.next)-quantity
		if not gallery:
			stock.sold.erase(id)
		G.money += int(receipt.price)*quantity
		return "mob_write"
	if not gallery:
		shops[receipt.store].dentro.show_stock(stock.ids,stock.sold,G.day_n)
	G._refresh_counts()
	return ""

func render(items: Array,ghost := -1) -> void:
	var keep := {}
	for p in items:
		if p.room=="" or not plan.rooms.has(p.room) or not Cat.known(p.sku):
			continue
		var uid := int(p.uid)
		var node = models.get(uid)
		var chair: String = plan.host(p,items).get("sku","") if p.sku=="manta" else ""
		if node!=null and (node.sku!=p.sku or (p.sku in ["tapete","manta"] and (node.yarn!=int(p.get("yarn",Product.Yarn.DEFAULT)) or node.draped_on!=chair)) or (p.sku in Cat.FRAMED and node.portrait!=p.get("portrait",""))):
			node.free()
			node = null
		if node==null:
			node = Inherited.new() if Cat.Home.INFO.has(p.sku) else Product.new()
			G.casa.add_child(node)
			if node is Inherited:
				node.furnish(G.casa,p.sku,uid)
			else:
				node.build(p.sku,true,p.get("portrait",""),int(p.get("yarn",Product.Yarn.DEFAULT)),chair)
			models[uid] = node
		node.position = plan.centre(p,items)
		node.rotation.y = -PI*0.5*int(p.turn)
		var open: bool = p.room=="patio"            # (the yard is in the sun, everything else under the house's lamps)
		if bool(node.get_meta("open",false))!=open:
			node.set_meta("open",open)
			for m in node.find_children("*","VisualInstance3D",true,false):
				Chara.Parts.set_render_layer(m, 1 if open else 1<<10)
		node.body.collision_layer = 0 if uid==ghost or not plan.on_floor(p) else 1
		if node is Inherited:
			node.make_room(items.any(func(q): return q.has("on") and int(q.on)==uid and q.room!=""))
		keep[uid] = true
	for uid in models.keys():
		if not keep.has(uid):
			models[uid].free()
			models.erase(uid)

func apply(items: Array) -> String:
	if renovation!=G.casa.state or yard!=Plan.yard(G.casa) or not is_same(state,G.stats.get("muebles")) or items.size()!=state.items.size():
		return "mob_changed"
	for i in items.size():
		var p = items[i]
		if p.uid!=state.items[i].uid or p.sku!=state.items[i].sku or (p.room!="" and plan.validate(p,items)!=""):
			return "mob_changed"
	var previous: Array = state.items
	state.items = items.duplicate(true)
	if not G.coop and not G._save(G.save_si):
		state.items = previous
		return "mob_write"
	render(state.items)
	_facilities()
	# Editing can put an obstacle where the hidden player was standing.
	var current: String = G.casa.room_at(G.player.p).name
	var room: Dictionary = plan.rooms[current].duplicate(true)
	var obstacles: Array = room.blocks
	for p in items:
		if p.room==current and plan.on_floor(p) and not Cat.Home.rug(p.sku):
			obstacles.append(plan.footprint(p))
	room.anchors.append(G.player.p-G.casa.INSIDE)
	if not plan.connected(room,obstacles):
		G.player.p = G.casa.INSIDE+room.anchors[0]
		G.player.sync()
	return ""

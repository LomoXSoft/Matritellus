extends RefCounted
## Home collection. The Z15 always belongs to the story. Only one additional
## vehicle is ever live, even if the player leaves it across town.
const Car = preload("res://scripts/car.gd")
const Front = preload("res://scripts/casa_fachada.gd")
const Moped = preload("res://scripts/mobileta.gd")
const Rides = preload("res://scripts/recados.gd")
const DEFAULT := "z15"
const GOLD_VAN := Car.Gold.ID
const Rula = preload("res://scripts/rula.gd")
const Maxi = preload("res://scripts/supersonico.gd")
const STOCK := {
	"z15":{"colour":0xf4f4f0},
	"avispino":{"price":350,"bike":true,"shop":"errejota","paints":[0xc32a1e,0x45949d,0x26479d]},
	"mobileta":{"price":275,"bike":true,"shop":"errejota","paints":[0x7d919e,0x408256,0xd4a638]},
	"rula":{"price":1250,"bike":true,"shop":"errejota","paints":[1,2]},
	"panda":{"price":950,"shop":"valdeacero","colour":0xe6c229},
	"cuatrolatas":{"price":1400,"shop":"valdeacero","colour":0x6aa6d4},
	"carga":{"price":1950,"shop":"renol","kind":"z15","paints":[0xc9ced3,0x1f1f24],"title":"Z15 Carga"},
	"tractor":{"price":3200,"shop":"agro","colour":0xc8281e},
	"yondir":{"price":5950,"shop":"agro","colour":0x2f8a3a,"paints":[0x2f8a3a,0xf2c81e]},
	"tunero":{"price":4800,"shop":"xandro","paints":[0x7d3fc4,0x1f1f24]},
	"edison":{"price":8500,"shop":"motor","colour":0xf4f4f0},
	"julietta":{"price":12000,"shop":"motor","colour":0xd42027},
	GOLD_VAN:{"kind":"z15","colour":Car.Gold.PAINT},
	"racing":{"prize":"xandro","kind":"tunero","colour":0xe6b422,"title":"Tunero Competición"},
	"supersonico":{"prize":"maxi","bike":true,"title":"Paseíto Supersónico"},
	"mototruca":{"prize":"jonathan","bike":true,"title":"Rula RR Mototrucá"},
	"fiambre":{"prize":"venancio","colour":0x482039},
}
const STORES := {
	"motor":["Motor Quijote",0xb22d36,"ate_05",5.2],
	"renol":["Renol Comerciales",0xf4bb25,"atn_3006",11.18],
	"agro":["Agro Mancha",0x335682,"atq_305",14.64],
	"valdeacero":["Valdeacero Ocasión",0x2573bc,"",-2.35],
	"xandro":["Xandro Sport",0xa3d435,"",-10.36],
	"errejota":["Errejota Motos",0xf8c126,"",5.1],
}
var shops := {}
var marks := []
var G
var panel
var live
var live_id := ""
var gate: Vector2
var house
var _gold_remarks := {}

# Only the four actual neighbours, and only if free to speak. One aside per day each.
func gold_remark(at: Vector2) -> bool:
	for id in ["maruja","paca","koke","ecoletas"]:
		var n = G.named.get(id)
		if not n or n.away or not n.visible or n.state not in ["idle","walk"] or n.phone or n.is_barking():
			continue
		if n.p.distance_squared_to(at)>100.0 or _gold_remarks.get(id)==G.day_n:
			continue
		if id=="ecoletas" and G.eco!=null and G.eco.occupied():
			continue
		n.bark(Loc.t("oro_"+id),3.4)
		_gold_remarks[id] = G.day_n
		return true
	return false

func setup(game) -> void:
	G = game
	house = G.world.get("casa_fuera")
	if house == null:
		return
	gate = house.fronts[0].spot(Front.GATE.get_center().x,1.0)
	panel = preload("res://scripts/garaje_panel.gd").new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	_dealers()

func here() -> bool:
	if not panel or G.player.p.distance_squared_to(gate)>2.25 or G.recadera.riding or not G.recadera.available():
		return false
	return G.player.on_car==null and not G.entreno_moto.active and not G.xandro.running() and not G.koke.running() \
		and not G.police.chasing and G.police.bust_t<=0.0 and not G.in_cutscene()

func state() -> Dictionary:
	return G.stats.get("garaje",{})

func owns(id: String) -> bool:
	# A restored purchase applies to every slot. Never trust a save's owned list for this reward.
	if id == GOLD_VAN:
		return G.anuncios != null and G.anuncios.premium
	return id==DEFAULT or (STOCK.has(id) and id in state().get("owned",[]))

func selected() -> String:
	var id := str(state().get("selected",DEFAULT))
	return id if owns(id) else DEFAULT

func grant(id: String) -> bool:
	if id == GOLD_VAN or not STOCK.has(id) or owns(id):
		return false
	var d := state()
	var owned: Array = d.get("owned",[])
	if owned.is_empty(): G.stats.gar_tip = true
	owned.append(id)
	d.owned = owned
	G.stats.garaje = d
	return true

func is_bike(id: String) -> bool:
	return STOCK[id].get("bike",false)

func kind(id: String) -> String:
	return STOCK[id].get("kind",id)

func title(id: String) -> String:
	if id == GOLD_VAN:
		return Loc.t("oro_title")
	if STOCK[id].has("title"):
		return STOCK[id].title
	if is_bike(id):
		return {"avispino":"El Avispino","mobileta":"La Mobileta","rula":"La Rula RR"}[id]
	return Car.SPECS[kind(id)].name

func offer(id: String,day: int) -> int:
	var row: Dictionary = STOCK[id]
	var paints: Array = row.paints if row.has("paints") else Car.SPECS[kind(id)].colors
	return int(paints[posmod(day+STOCK.keys().find(id),paints.size())])

func bike(id: String,paint: int = -1):
	if paint<0:
		paint = original(id)
	match id:
		"rula": return Rula.new(paint)
		"mototruca": return Rula.new(Rula.Livery.BLUE_06,true)
		"supersonico":
			var chair = Maxi.new()
			chair.taken = true
			return chair
	var b := Moped.new(id)
	b.paint = paint
	return b

func _dealers() -> void:
	var plots := {}
	for h in MapData.houses:
		plots[h.id] = h
	for key in STORES:
		var row: Array = STORES[key]
		var along: Vector2
		var point: Vector2
		if row[2]!="":
			if not plots.has(row[2]):
				continue
			var h: Dictionary = plots[row[2]]
			along = Vector2(h.u[0],h.u[1]).normalized()
			point = Vector2(h.o[0],h.o[1])+along*row[3]
		else:
			var garages: Array = G.garages.filter(func(g): return g.id==key)
			if garages.is_empty():
				continue
			var garage = garages[0]
			along = garage.right.normalized()
			point = garage.mouth+along*row[3]
			if key=="errejota":
				point = garage.mouth+along*(garage.door_w*0.5+2.2)
		var room = preload("res://scripts/exposicion_motor.gd").new()
		shops[key] = room
		room.build(self,key,point,along,Vector2(2370,-925+STORES.keys().find(key)*155))
		marks.append({"p":room.door_out,"kind":"motor"})

func visit():
	return G.inside_of if G.indoors and G.inside_of in shops.values() else null

func buying() -> String:
	var room = visit()
	if room==null or not room.open or G.coop:
		return ""
	return room.nearest(G.player.p)

func purchase(id: String,day: int) -> String:
	if not STOCK.has(id) or not STOCK[id].has("shop") or not panel or not panel.visible or panel.dealer==null or panel.id!=id or not panel.confirm:
		return "gar_expired"
	if buying()!=id or day!=G.day_n or panel.dealer!=visit() or not panel.dealer.selling() or panel.dealer.id!=STOCK[id].shop:
		return "gar_expired"
	if owns(id):
		return "gar_owned"
	var cost: int = STOCK[id].price
	if cost>G.money:
		return "gar_expired"
	grant(id)
	var d := state()
	var paints: Dictionary = d.get("paints",{})
	paints[id] = offer(id,day)
	d.paints = paints
	G.money -= cost
	G._refresh_counts()
	panel.dealer.update_tags()
	return "gar_delivered"

func prize(id: String) -> void:
	if grant(id):
		G.hud.toast(Loc.t("gar_prize")%title(id),5.0)

func podium(index: int,count: int) -> void:
	var done: Dictionary = G.stats.get("gar_podiums",{})
	if G.stats.get("xandro_won",false):
		done["0"] = true
	done[str(index)] = true
	G.stats.gar_podiums = done
	if done.size()>=count:
		prize("racing")

func maxi_won() -> bool:
	return G.stats.has("maxi_best_ms") and G.stats.has("maxi_plaza_best_ms") and G.stats.has("maxi_reina_best_ms")

func _condition(c) -> Dictionary:
	return {"paint":c.paint, "metal":c.metallic, "hp":c.hp, "fuel":c.fuel, "nitro":c.nitro, "burnt":c.burnt}

func condition(id: String) -> Dictionary:
	if id==DEFAULT:
		return _condition(G.paca_car)
	if live_id==id and is_instance_valid(live):
		if live is Moped:
			return {"paint":live.paint,"metal":live.metallic}
		if not is_bike(id):
			return _condition(live)
	return state().get("cars",{}).get(id,{})

func original(id: String) -> int:
	if id == GOLD_VAN:
		return Car.Gold.PAINT
	var row: Dictionary = STOCK[id]
	var base: int = row.get("colour",row.get("paints",[0])[0])
	var colour_id := int(state().get("paints",{}).get(id,base))
	return Car.Modelos.yondir_paint(colour_id) if id=="yondir" else colour_id

func colour(id: String) -> int:
	if id == GOLD_VAN:
		return Car.Gold.PAINT
	var value := int(condition(id).get("paint",original(id)))
	return Car.Modelos.yondir_paint(value) if id=="yondir" else value

func finish_bike(id: String,b) -> void:
	var record := condition(id)
	if b is Moped and record.has("paint"):
		b.repaint(int(record.paint),record.get("metal",false))

func snapshot() -> void:
	if not panel or G.coop:
		return
	var d := state()
	var cars: Dictionary = d.get("cars",{})
	if is_instance_valid(live) and owns(live_id) and (live is Moped or not is_bike(live_id)):
		cars[live_id] = condition(live_id)
	if G.paca_car:
		cars[DEFAULT] = {"paint":G.paca_car.paint,"metal":G.paca_car.metallic}
	d.cars = cars
	G.stats.garaje = d

func clear() -> void:
	if panel and panel.visible:
		panel.close()
	_despawn()

func store() -> void:
	snapshot()
	_despawn()
	G.stats.garaje.selected = DEFAULT

func _despawn() -> void:
	if is_instance_valid(live):
		if G.in_car==live or G.recadera.riding==live:
			G._drop_car()
		if is_bike(live_id):
			G.recadera.mounts.erase(live)
		else:
			if G.near_car==live:
				G.near_car = null
			if G.viaje and G.viaje.car_ref==live:
				G.viaje.car_ref = null
			G.cars.erase(live)
			live.collision_layer = 0
			live.collision_mask = 0
		live.hide()
		live.queue_free()
	live = null
	live_id = ""

func restore() -> void:
	clear()
	_gold_remarks.clear()
	if panel and G.paca_car:
		var van: Dictionary = state().get("cars",{}).get(DEFAULT,{})
		G.paca_car.repaint(int(van.get("paint",STOCK[DEFAULT].colour)),van.get("metal",false))
	if panel and not G.coop and maxi_won():
		grant("supersonico")
	var id := selected()
	if not panel or G.coop or id==DEFAULT:
		return
	# A resumed delivery still starts in Paca's van. A full street never
	# invalidates ownership, the player can recall the vehicle later.
	var bay := _bay(id)
	if not bay.is_empty():
		_spawn(id,bay)

func _bay(id: String) -> Dictionary:
	var road := MapData.nearest_road(gate)
	if road.is_empty():
		return {}
	var u: Vector2 = road.u
	var across := Vector2(-u.y,u.x)
	# The first errand leaves for the cooperative. Prefer its side of the road.
	var oil_trip: bool = id==DEFAULT and G.porton.oil_trip()
	if oil_trip:
		u = G.porton.coop_direction(road.p,u)
		across = Vector2(-u.y,u.x)
	elif (gate-road.p).dot(across)<0:
		across = -across
		u = -u
	var spec: Dictionary = Car.SPECS.get(kind(id),{"len":2.1,"wid":0.95})
	var half := float(spec.wid)*0.5+0.15
	var reach := float(spec.len)*0.5+0.22
	var side := maxf(0.0,float(road.seg.hw)-half-0.55)
	var h := atan2(u.x,u.y)
	var box := BoxShape3D.new()
	box.size = Vector3(half*2,1.75,reach*2)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.collision_mask = G.ON_FOOT_MASK | 4
	var skip: Array[RID] = []
	if is_instance_valid(live) and not is_bike(live_id):
		skip.append(live.get_rid())
	if id==DEFAULT:
		skip.append(G.paca_car.get_rid())
	query.exclude = skip
	# Keep clear of the neighbour and the projecting balcony on the right.
	# Stay just right of centre with Paca ahead on the left pavement.
	var spots: Array[Vector2] = []
	if oil_trip:
		for offset in [minf(side,0.2),0.0,side,-side]:
			for shift in [-9.5,-8.0,-5.5,-3.0,-11.0,0.0,3.0,5.5,8.0,11.0]:
				spots.append(road.p + u*shift + across*offset)
	else:
		for shift in [0.0,3.0,-3.0,5.5,-5.5,8.0,-8.0,11.0,-11.0]:
			for offset in [side,-side,0.0]:
				spots.append(road.p + u*shift + across*offset)
	for p in spots:
		if MapData.room_at(p)<half or MapData.room_at(p+u*reach)<half or MapData.room_at(p-u*reach)<half:
			continue
		query.transform = Transform3D(Basis(Vector3.UP,h),MapData.at(p,1.2))
		if not G.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			continue
		# Some pedestrians and distant cars don't have an active
		# collision layer. Leave enough room to pull away too.
		var occupied := false
		for c in G.cars:
			if c!=live and not (id==DEFAULT and c==G.paca_car) and c.p.distance_to(p)<reach+float(c.spec.len)*0.5+0.65:
				occupied = true
				break
		if occupied:
			continue
		for n in G.npcs:
			if n.visible and n.p.distance_squared_to(p)<pow(reach+1.6,2):
				occupied = true
				break
		if occupied:
			continue
		for b in G.recadera.mounts:
			if b!=live and b.visible and b.global_position.distance_to(MapData.at(p))<reach+0.9:
				occupied = true
				break
		if not occupied:
			return {"p":p,"h":h}
	return {}

func _spawn(id: String,bay: Dictionary):
	if is_bike(id):
		live = bike(id)
		Rides.build_ride(G.recadera,live,false)
		finish_bike(id,live)
		live.global_transform = Transform3D(Basis(Vector3.UP,bay.h),Vector3(bay.p.x,MapData.foot(bay.p),bay.p.y))
		G.recadera.mounts.append(live)
	elif id==DEFAULT:
		G.porton.unpark()
		G.paca_car.place(bay.p,bay.h)
		G.paca_car.park()
		return G.paca_car
	else:
		var old := condition(id)
		live = Car.new()
		G.add_child(live)
		live.setup(kind(id),original(id),bay.p,bay.h,id == GOLD_VAN)
		live.factory_paint = original(id)
		if not live.gold_edition and (live.paint!=colour(id) or old.get("metal",false)):
			live.repaint(colour(id),old.get("metal",false))
		if id=="fiambre": G.fiambre.dress(live.model)
		live.set_meta("keep",true)
		live.set_meta("garaje_casa",true)
		live.park()
		live.damage(maxf(0,live.hp-float(old.get("hp",live.hp))))
		live.fuel = float(old.get("fuel",1.0))
		live.nitro = float(old.get("nitro",1.0))
		live.burnt = bool(old.get("burnt",false))
		G.cars.append(live)
	live_id = id
	return live

# A trip carries the ownership tag, never infer it from the make of
# a passing car. Reuse the parked copy when returning to Madridejos.
func returning(id: String,p: Vector2,h: float,gold := false):
	if gold != (selected() == GOLD_VAN):
		return null
	if not panel or kind(selected())!=id or selected()==DEFAULT or is_bike(selected()):
		return null
	if not is_instance_valid(live):
		return _spawn(selected(),{"p":p,"h":h})
	live.place(p,h)
	return live

func price(id: String) -> int:
	if not owns(id):
		return STOCK[id].get("price",0)
	var data := condition(id)
	# Only immobilised vehicles require service, at the workshop rate
	# for a wreck and a small reserve for an empty tank.
	return (G.REPAIR_MAX if data.get("hp",1.0)<=0 else 0)+(10 if data.get("fuel",1.0)<=0 else 0)

func take(id: String,confirmed: bool) -> String:
	if not panel or not panel.visible or panel.dealer!=null or not owns(id) or panel.id!=id:
		return ""
	var cost := price(id)
	if cost>0 and (not confirmed or G.money<cost):
		return Loc.t("gar_funds")%str(maxi(0,cost-G.money))
	var bay := _bay(id)
	if bay.is_empty():
		return Loc.t("gar_blocked")
	snapshot()
	clear()
	var d := state()
	d.selected = id
	G.stats.garaje = d
	G.money -= cost
	G._refresh_counts()
	var debut: bool = id==DEFAULT and G.porton.first_pick()
	var ride = _spawn(id,bay)
	if is_bike(id):
		G.recadera.mount(ride)
	else:
		if ride.hp<=0:
			ride.repair()
		if ride.fuel<=0:
			ride.fuel = 0.1
		G._enter_car(ride)
	G.cam_yaw = bay.h
	if debut:
		G.porton.depart()
	elif id!=DEFAULT and G.stats.get("gar_tip",false):
		G.stats.erase("gar_tip")
		G.hud.toast(Loc.t("gp_store"),6.0)
	return ""

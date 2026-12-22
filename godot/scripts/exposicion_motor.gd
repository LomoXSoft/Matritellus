extends "res://scripts/obra.gd"
## Six pedestrian showrooms. Keep street displays cheap: build each room
## on first entry and only instantiate stock for the current visit.
const Models = preload("res://scripts/modelos.gd")
const Front = preload("res://scripts/fachada_motor.gd")
const HALF := 7.6
const D := 13.0
const TALL := 5.4
const CHAR := 0x232e39
const IVORY := 0xfff9eb
const LIGHT := 0xe9e9e1
const INDOORS := 1 << 10
var shop
var id: String
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var open := false
var enter_key: String
var closed_key := "gar_closed"
var front: Front
var row: Array
var paint: int
var stock := []
var pads := {}
var tags := {}
var display: Node3D
var day := -1
var origin: Vector2
var dark: bool

func build(service,key: String,point: Vector2,axis: Vector2,at: Vector2) -> void:
	shop = service
	W = shop.G.world
	id = key
	row = shop.STORES[id]
	paint = row[1]
	dark = id in ["xandro","errejota","renol"]
	name = "Sala_"+id
	enter_key = "gar_enter_"+id
	W.add_child(self)
	var out := Vector2(-axis.y,axis.x)
	door_out = point+out*0.56
	out_spawn = door_out+out*1.72
	out_h = atan2(out.x,out.y)
	origin = at
	in_door = origin+Vector2(0,0.45)
	in_spawn = origin+Vector2(0,2.77)
	front = Front.new()
	front.build(W,point,axis,id,row)
	for sku in shop.STOCK:
		if shop.STOCK[sku].get("shop","")==id:
			stock.append(sku)
	open = selling()
	front.power(open)

func selling() -> bool:
	var g = shop.G
	var h: float = g.clock
	return not g.coop and (g.chavisca or (g.weekday<6 and ((h>=9 and h<14) or (h>=16.5 and h<20.5))))

func _process(_dt: float) -> void:
	var active := selling()
	if active!=open:
		open = active
		front.power(open)
		update_tags()
	if display and shop.G.inside_of!=self:
		_clear()
	elif display and day!=shop.G.day_n:
		_exhibit()

func prepare_visit(into: bool) -> void:
	if not into:
		_clear()
		return
	if pads.is_empty():
		_build_room()
	_exhibit()

func _clear() -> void:
	if display:
		display.queue_free()
		display = null
	tags.clear()

func _exhibit() -> void:
	_clear()
	day = shop.G.day_n
	display = Node3D.new()
	add_child(display)
	for sku in stock:
		var col: int = shop.offer(sku,day)
		var unit: Node3D
		var cycle: bool = shop.is_bike(sku)
		if cycle:
			unit = shop.bike(sku,col)
			unit.build(false)
		else:
			var model: String = shop.kind(sku)
			unit = Models.make_from(Models.SK,model,shop.Car.SPECS[model],col)
		display.add_child(unit)
		var pad: Vector2 = pads[sku]
		unit.position = Vector3(pad.x,0.086,pad.y)
		unit.rotation.y = (1.96 if cycle else (2.49 if id=="agro" else 2.26))*(-1 if pad.x>0 else 1)
		var tag := Label3D.new()
		display.add_child(tag)
		tag.font_size = 60
		tag.pixel_size = 0.00242
		tag.outline_size = 0
		tag.double_sided = false
		tag.modulate = Parts.col(0xfff3cf)
		tag.transform = _ticket(sku).translated_local(Vector3(0,0,0.035))
		tags[sku] = tag
	_layers(display)
	update_tags()

func update_tags() -> void:
	for sku in tags:
		var text: String = "%d €"%shop.STOCK[sku].price
		if not open:
			text = Loc.t("gar_shut")
		elif shop.owns(sku):
			text = Loc.t("gar_owned")
		tags[sku].text = shop.title(sku)+"\n"+text

func nearest(pp: Vector2) -> String:
	var distance := 1.68
	var best := ""
	for sku in pads:
		var gap: Vector2 = (pp-origin-pads[sku]).abs()-_half(sku)
		var d := gap.max(Vector2.ZERO).length()
		if d<distance:
			distance = d
			best = sku
	return best

func _half(sku: String) -> Vector2:
	return Vector2(1.42,1.04) if shop.is_bike(sku) else Vector2(2.62,2.45)

func _layers(node: Node) -> void:
	if node is VisualInstance3D:
		node.layers = INDOORS
	for child in node.get_children():
		_layers(child)

func _build_room() -> void:
	level = MapData.height(origin)
	for x in [-8,0,8]:
		for z in [-1,7,14]:
			level = maxf(level,MapData.height(origin+Vector2(x,z)))
	level += 0.15
	position = Vector3(origin.x,level,origin.y)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-8,-1),Vector2(8,-1),Vector2(8,14),Vector2(-8,14)]),level))
	var bulbs := StandardMaterial3D.new()
	bulbs.albedo_color = Parts.col(IVORY)
	_mats["lamp"] = _glow(bulbs,1.65)
	_shell()
	_desk()
	for i in stock.size():
		var sku: String = stock[i]
		var pad := Vector2(0,6.65)
		if stock.size()==2:
			pad.x = 3.96 if i==0 else -3.96
		elif stock.size()==3:
			pad = Vector2((1-i)*4.48,5.63 if i==1 else 7.12)
		pads[sku] = pad
		var half := _half(sku)
		var at := Vector3(pad.x,0.034,pad.y)
		solid(at+Vector3.UP*0.73,Vector3(half.x*2,1.53,half.y*2))
		cbox(at,Vector3(half.x*2,0.068,half.y*2),paint)
		cbox(at+Vector3.UP*0.04,Vector3(half.x*2-0.18,0.021,half.y*2-0.18),0x55606a if not dark else 0xc3c6c7)
		var ticket := _ticket(sku)
		var foot := ticket.origin
		box(foot.x-0.06,0.08,foot.z-0.05,0.12,foot.y-0.08,0.1,CHAR)
		_xf = ticket
		box(-0.88,-0.27,-0.03,1.76,0.54,0.06,CHAR)
		box(-0.88,0.22,0.031,1.76,0.05,0.006,paint)
		home()
	_dressing()
	_commit()
	_layers(self)

func _word(text: String,at: Vector3,h: float,col: int) -> void:
	var l := _text(text,at,96,col,h/96)
	l.rotation.y = PI
	l.double_sided = false

func _wall(at: Vector3,sz: Vector3,col: int) -> void:
	solid(at,sz)
	cbox(at,sz,col)

func _shell() -> void:
	var rims := Node3D.new()
	add_child(rims)
	var wall := 0x47525c if dark else 0xe7e6df
	var floor := 0x797e88 if dark else 0xcacccd
	box(-HALF,-0.15,0,2*HALF,0.15,D,floor)
	box(-HALF,TALL,0,2*HALF,0.12,D,wall)
	for x in range(-7,8):
		box(x,0,0,0.012,0.004,D,0x939698)
	for z in 13:
		box(-HALF,0,z,2*HALF,0.004,0.012,0x939698)
	for end in [-0.08,D+0.08]:
		_wall(Vector3(0,TALL/2,end),Vector3(HALF*2,TALL,0.16),wall)
	for s in [-1,1]:
		var x: float = s*HALF
		_wall(Vector3(x+s*0.08,TALL/2,D/2),Vector3(0.16,TALL,D),wall)
		cbox(Vector3(x,0.44,D/2),Vector3(0.12,0.88,D),CHAR)
		cbox(Vector3(x,1.0,D/2),Vector3(0.14,0.18,D),paint)
		for j in 4:
			var z := 1.65+j*3.13
			cbox(Vector3(x,2.77,z),Vector3(0.13,2.92,2.85),CHAR)
			if id in ["motor","renol","agro","valdeacero"]:
				cbox(Vector3(x,2.79,z),Vector3(0.17,2.72,2.64),0x92b7cc)
				cbox(Vector3(x,2.04,z),Vector3(0.19,1.18,2.64),0x658495)
				cbox(Vector3(x,3.59,z),Vector3(0.2,0.07,2.66),CHAR)
				cbox(Vector3(x,2.75,z),Vector3(0.22,2.84,0.059),CHAR)
			else:
				for k in 5:
					cbox(Vector3(x,1.78+k*0.48,z),Vector3(0.18,0.032,2.68),0x71808d)
				for k in 3:
					var centre := Vector3(x-s*0.1,2.85,z+(k-1)*0.84)
					for ring in [[0.38,0x17181c],[0.253,0xb9c0c8],[0.2,0x38414a],[0.061,paint]]:
						var wheel := Parts.part("cyl",ring[1],centre,Vector3(ring[0],0.24-ring[0]*0.26,ring[0]))
						wheel.rotation.z = PI/2
						rims.add_child(wheel)
			cbox(Vector3(x*0.48,TALL-0.18,z),Vector3(5.2,0.26,0.3),CHAR)
			cbox(Vector3(x*0.48,TALL-0.32,z),Vector3(4.99,0.053,0.23),"lamp")
		for x2 in [1.32,6.65]:
			box(s*x2-0.05,0.009,0,0.1,0.007,D,paint)
		box(s*5.45-0.13,0,12.68,0.26,TALL,0.32,paint)
	box(-5.28,1.62,12.8,10.56,2.95,0.14,CHAR)
	box(-5.28,1.6,12.72,10.56,0.14,0.08,paint)
	box(-5.28,4.52,12.74,10.56,0.05,0.06,"lamp")
	_word(String(row[0]).to_upper(),Vector3(0,3.45,12.76),0.74,IVORY)
	_word({"motor":"ELÉCTRICOS     /     DEPORTIVOS","renol":"VEHÍCULOS COMERCIALES","agro":"MAQUINARIA AGRÍCOLA","xandro":"COMPETICIÓN     /     PREPARACIÓN","errejota":"DOS RUEDAS","valdeacero":"SEGUNDA MANO"}[id],Vector3(0,2.48,12.76),0.29,paint if dark else IVORY)
	for side in [-1,1]:
		for i in 4:
			for j in 3:
				if (i+j)%2==0:
					box(side*5.56+i*0.27-(1.08 if side<0 else 0.0),2.95+j*0.27,12.7,0.27,0.27,0.07,IVORY if dark else paint)
	if rims.get_child_count():
		Parts.merge_under(rims)
	# Glass doors back to the street.
	box(-1.64,0,0,3.28,3.1,0.1,CHAR)
	for s in [-1,1]:
		cbox(Vector3(0.8*s,1.5,0.11),Vector3(1.46,2.87,0.055),0x5c7784)
		cbox(Vector3(0.8*s,1.13,0.16),Vector3(1.46,0.16,0.05),paint)
		cbox(Vector3(0.12*s,1.1,0.23),Vector3(0.07,0.73,0.08),IVORY)


func _ticket(sku: String) -> Transform3D:
	var pad: Vector2 = pads[sku]
	var off := clampf(-pad.x*0.39,-1.55,1.55)
	if pad.x==0 and id!="errejota":
		off = 1.74
	var cycle: bool = shop.is_bike(sku)
	if cycle:
		off = 1.16 if pad.x<=0 else -1.16
	return Transform3D(Basis(Vector3.RIGHT,0.5)*Basis(Vector3.UP,PI),Vector3(pad.x+off,0.31 if cycle else 0.51,pad.y-_half(sku).y+0.12))

func _dressing() -> void:
	var rack := Node3D.new()
	add_child(rack)
	for s in [-1,1]:
		var x: float = 6.52*s
		match id:
			"renol","agro":
				# Stacks of deliveries on timber pallets and steel shelves.
				var width := 0.84 if id=="agro" else 1.6
				if id=="agro":
					x = 7.07*s
				for z in [4.3,7.63,10.96]:
					_wall(Vector3(x,0.085,z),Vector3(width,0.17,2.4),0x926443)
					for side in [-1,1]:
						box(x-(width/2)*s-0.06,0,z+1.23*side,0.12,3.8,0.12,paint)
						box(x-width/2,3.62,z+1.23*side,width,0.11,0.11,paint)
					for j in 2:
						var y := 0.19+j*1.77
						box(x-width/2,y,z-1.28,width,0.13,2.56,0xcc6c32)
						for k in 3:
							var zz: float = z-1.1+k*0.76
							if id=="renol":
								var h := 0.82 if (k+j)%2==0 else 1.19
								box(x-0.6,y+0.14,zz,1.18,h,0.71,0xd4a469 if k%2 else 0xb8824b)
								box(x-0.608,y+0.141,zz+0.28,1.2,h,0.091,0xf2cc87)
								box(x-0.29,y+0.48,zz-0.008,0.45,0.31,0.01,IVORY)
							else:
								for n in 3:
									var sack := Parts.part("ball",0xe5d6ac if n%2 else 0x7d9964,Vector3(x,y+0.36+n*0.39,zz+0.37),Vector3(0.41,0.25,0.41))
									rack.add_child(sack)
				for k in [2.4,6.6,10.8]:
					cbox(Vector3(0,TALL-0.12,k),Vector3(15,0.21,0.13),0x6a747a)
					bar(Vector3(x,3.85,k),Vector3(x*0.57,5.33,k),0.14,0.13,0x6a747a)
			"motor","valdeacero":
				for z in [10.7,2.95]:
					rack.add_child(Parts.part("cyl",CHAR,Vector3(x,0.35,z),Vector3(0.4,0.7,0.4)))
					for n in 8:
						var leaf := Parts.part("ball",0x557c3d if n%2 else 0x719f51,Vector3(x,1.18,z),Vector3(0.16,0.8,0.185))
						leaf.rotation = Vector3(0,n*TAU/8,0.28+n*0.094)
						leaf.position += leaf.basis.y*0.25
						rack.add_child(leaf)
				if id=="motor":
					_wall(Vector3(x,0.43,8.94),Vector3(1.37,0.82,1.21),0x613a34)
					cbox(Vector3(x,0.92,9.43),Vector3(1.39,0.89,0.22),0x774a40)
					for side in [-1,1]:
						cbox(Vector3(x+side*0.62,0.69,8.97),Vector3(0.18,0.69,1.27),0x75463b)
			"xandro","errejota":
				for j in 2:
					for k in 3:
						var z := 10.77+1.02*j
						var centre := Vector3(x,0.19+k*0.38,z)
						rack.add_child(Parts.part("cyl",0x1e2025,centre,Vector3(0.5,0.365,0.5)))
						rack.add_child(Parts.part("cyl",0x090b0f,centre+Vector3.UP*0.177,Vector3(0.296,0.026,0.296)))
				if id=="xandro":
					for k in 23:
						for line in 2:
							box(x-0.5+line*0.5,0.01,k*0.5,0.5,0.008,0.5,IVORY if (k+line)%2==0 else CHAR)
	if id in ["errejota","valdeacero"]:
		for j in 2:
			for k in 23:
				var x := -7.29+0.65*k
				var flag := Parts.part("cone",[paint,IVORY,0xc43833][k%3],Vector3(x,4.52+absf(x)*0.084,3.66+j*6.45),Vector3(0.26,0.59,0.03))
				flag.rotation.z = PI
				rack.add_child(flag)
			for s in [-1,1]:
				bar(Vector3(0,4.8,3.66+j*6.45),Vector3(s*7.58,5.4,3.66+j*6.45),0.022,0.022,CHAR)
	Parts.merge_under(rack)

func _desk() -> void:
	_wall(Vector3(0,0.58,11.38),Vector3(4.5,1.16,1.1),CHAR)
	box(-2.31,1.16,10.77,4.62,0.094,1.21,IVORY)
	box(-2.25,0.19,10.81,4.5,0.12,0.024,paint)
	_word("VENTAS",Vector3(0,0.72,10.786),0.28,IVORY)
	box(-1.18,1.24,11.3,0.11,0.36,0.16,CHAR)
	box(-1.56,1.46,11.28,0.92,0.56,0.11,CHAR)
	box(0.91,1.25,11.21,0.51,0.074,0.36,paint)
	for s in [-1,1]:
		var x: float = 4.27*s
		_wall(Vector3(x,0.48,11.82),Vector3(1.86,0.96,0.92),paint)
		for j in 4:
			box(x-0.87,0.09+0.21*j,11.32,1.74,0.18,0.04,CHAR)
			box(x-0.28,0.18+0.21*j,11.29,0.56,0.023,0.04,IVORY)
		for i in 4:
			var h := 0.37+i%2*0.13
			box(x-0.62+0.32*i,0.96,11.58,0.25,h,0.21,IVORY if i%2 else CHAR)
			box(x-0.56+0.32*i,0.96+h,11.62,0.095,0.074,0.1,paint)

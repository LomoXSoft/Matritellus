extends Node
## Pistas junto a Oasis. X runs towards the end of Buenaventura Enguidaño,
## S follows the Paseo south. The four corners follow the PNOA orthophoto
## adjusted to the asphalt in the game. The strip outside the wall is public.
const O := Vector2(403.2,762.9)
const U := Vector2(273.6,107.5)
const NW := Vector2(12,-6.5)
const NE := Vector2(138,-10.25)
const SW := Vector2(13.13,79.7)
const SE := Vector2(139,76.8)
const RED := 0x8c3029
const STEEL := 0x465059
const BRICK := "brick_orange"
const GLASS := 0xc3d3cf
const SILL := 0x9b806f
const BAYS := [[6.56,-2.16,"panda",0xf4f4f0],[6.68,16.75,"cuatrolatas",0x6aa6d4],
	[6.58,33.73,"z15",0x1f1f24],[6.63,60.9,"panda",0x26262b]]
const TREES := [[8.9,2.29,3,0.68],[8.95,19.74,0,0.88],[9.2,29.8,0,1.31],
	[9.08,46.6,0,1.52],[9.14,56.9,0,1.04],[9.24,66.74,0,0.98],[9.36,77.8,0,1.41]]
var H
var next_bay := 0
var cooldown := 0.0
var containers := []

func furniture() -> void:
	# Leave the narrow section beyond the last lamppost walkable.
	H.W.sin_muebles.append(Rect2(at(133,-10.65)-Vector2(3,2),Vector2(6,4)))
	var edge := at(NE.x,NE.y)-at(NW.x,NW.y)
	for i in 4:
		var p := at(NW.x,NW.y)+edge.normalized()*(57.68+i*1.76)-edge.normalized().orthogonal()*0.72
		containers.append(p)
		H.W.extra_props.append(["container",p,PI-edge.angle(),[2,0,1,3][i]])

static func at(x: float,s: float) -> Vector2:
	return O+U.normalized()*x+Vector2(-U.y,U.x).normalized()*s

static func ring(corners: Array) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for p in corners:
		polygon.append(at(p.x,p.y))
	return polygon

static func plan() -> Dictionary:
	var grove := []
	for row in TREES:
		var p := at(row[0],row[1])
		grove.append([p.x,p.y,row[2],row[3],row[1]*0.55])
	for i in 9:
		var p := at(79.4+i*4.4,14.45+sin(3.55*i))
		grove.append([p.x,p.y,0,0.64+0.12*cos(i),i*2.35])
	var centre := at(73,35)
	# Recess the entrance behind the row of recycling containers. Keep
	# the narrow pavement continuous in front of their actual colliders.
	var direction := (NE-NW).normalized()
	var setback := -direction.orthogonal()*1.35
	var a := NW+direction*40.25
	var b := NW+direction*66.95
	return {"id":"pistas_oasis","o":centre,"u":Vector2.RIGHT,"base":MapData.height(centre),
		"len":126,"h":4.5,"grove":grove,"boundary":ring([NW,a,a+setback,b+setback,b,NE,SE,SW]),
		"landing":ring([a,b,b+setback,a+setback]),
		"cleared":ring([Vector2(3.7,-8),NE,SE,SW,Vector2(3.7,79.7)])}

# One car at a time near the player. These are ordinary usable cars.
func _process(dt: float) -> void:
	cooldown -= dt
	if cooldown>0:
		return
	cooldown = 0.32
	var g = H.W.get_parent()
	if g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	if g.player.p.distance_squared_to(at(6.6,32))<19600:
		park_next(g)

func park_next(g) -> void:
	if next_bay>=BAYS.size():
		return
	var bay: Array = BAYS[next_bay]
	next_bay += 1
	if next_bay==BAYS.size():
		set_process(false)
	var p := at(bay[0],bay[1])
	if g.player.p.distance_to(p)<3.0 or g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(p)<4.8):
		return
	var dir := U.normalized()*(1 if next_bay%2==0 else -1)
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup(bay[2],bay[3],p,atan2(dir.x,dir.y))
	car.park()
	g.cars.append(car)

func frame(a: Vector2,b: Vector2) -> float:
	var p := at(a.x,a.y)
	var q := at(b.x,b.y)
	H._yard_frame(p,q-p)
	return p.distance_to(q)

func gy(x: float,z := 0.0) -> float:
	return H._ground(x,z,0.0).y

func floor_strip(x: float,s: float,w: float,depth: float,key,lift: float) -> void:
	H._ugena_floor(ring([Vector2(x,s),Vector2(x+w,s),Vector2(x+w,s+depth),Vector2(x,s+depth)]),key,lift)

func paving() -> void:
	for row in [["oas_park",0xb4a89a,"asphalt"],["oas_sand",0xd3c0a3,"tierra"]]:
		H._mats[row[0]] = H.W._tmat(row[1],row[2],2.65)
		H._tools[row[0]] = H.Acc.new()
	H._ugena_floor(H.def.boundary,"oas_sand",-0.023)
	H._ugena_floor(H.def.landing,"solado",0.032)
	H._ugena_floor(ring([Vector2(3.72,-7.39),Vector2(11.98,-7.75),SW,Vector2(3.72,79.8)]),"oas_park",0.009)
	H._ugena_floor(ring([Vector2(10.27,-6.8),NW,SW,Vector2(10.27,79.7)]),"solado",0.033)
	H._ugena_floor(ring([Vector2(10.27,-7.75),Vector2(138,-11.57),NE,NW]),"solado",0.032)
	frame(Vector2.ZERO,Vector2.RIGHT)
	for j in 43:
		var s := -6.5+2*j
		var h := gy(10.27,s+1)
		H.box(10.21,h-0.085,s,0.14,0.12 if s>=35 and s<43 else 0.18,2,SILL)
	for tree in TREES:
		H._round_tree_bed(at(tree[0],tree[1]))
	# Concrete joints and drain slots in the parking apron.
	frame(Vector2.ZERO,Vector2.RIGHT)
	for i in 15:
		var s := -4.8+i*5.77
		var a: Vector3 = H._ground(3.8,s,0.015)
		var b: Vector3 = H._ground(10.25,s,0.015)
		H.quad(a,b,b+Vector3.BACK*0.026,a+Vector3.BACK*0.026,0x928879,Vector3.UP)
		if i%4==0:
			H.box(9.7,b.y-0.056,s,0.46,0.069,0.29,STEEL)
			for k in 6:
				H.box(9.73+0.071*k,b.y+0.013,s+0.03,0.027,0.008,0.23,0x232627)

# Straight wire mesh with a few millimetres of red paint. Only two
# triangles per panel. The steel edges stay visible at a distance.
func mesh_material() -> void:
	var img := Image.create(64,64,false,Image.FORMAT_RGBA8)
	img.fill(Color(0.35,0.12,0.1,0))
	for i in 64:
		for j in 3:
			img.set_pixel(i,j,Color("772926"))
			img.set_pixel(j,i,Color("772926"))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.3
	H._mats["oas_net"] = mat
	H._tools["oas_net"] = H.Acc.new()

func mesh_panel(x: float,w: float,y: float,h: float,z: float,colour: int) -> void:
	var a := Vector3(x,y,z)
	var b := Vector3(x+w,y,z)
	var uv := Vector2(w*9,0)
	var up := Vector2(0,h*9)
	H.quad(a,b,b+Vector3.UP*h,a+Vector3.UP*h,"oas_net",Vector3.BACK,[Vector2.ZERO,uv,uv+up,up])
	for level in [y,y+h-0.053]:
		H.box(x,level,z-0.032,w,0.053,0.064,colour)
	var count := ceili(w/1.53)
	for k in count+1:
		H.box(x+w*k/count-0.026,y,z-0.039,0.052,h,0.078,colour)

func brick(x: float,w: float,top: float) -> void:
	H.box(x,H.FOOT,-0.305,w,top-H.FOOT,0.305,BRICK)
	var base_y := gy(x+w/2)+0.27
	H.box(x,H.FOOT,-0.011,w,base_y-H.FOOT,0.04,SILL)
	H.box(x-0.009,top,-0.33,w+0.018,0.069,0.365,0xb47c5e)

func red_door(x: float,w: float,y: float,h: float) -> void:
	H.box(x,H.FOOT,-0.222,w,h+y-H.FOOT,0.085,RED)
	H.box(x,y+h-0.073,-0.135,w,0.073,0.038,0x652421)
	for j in range(1,ceili(h/0.165)):
		H.box(x,y+j*0.165,-0.146,w,0.017,0.031,0x6a231f)
	H.box(x+0.115,y+0.98,-0.125,0.171,0.041,0.066,STEEL)

func paseo() -> void:
	var length := frame(NW,SW)
	var start := 0.0
	for row in [[27.7,1.35],[43.0,5.86],[55.2,1.72],[77.91,1.5],[length,0]]:
		var x: float = row[0]
		var w: float = row[1]
		var top := gy(x)+2.96
		brick(start,x-start,top)
		if w==0:
			break
		var y := gy(x+w*0.5)
		if w>4:
			H.box(x,H.FOOT,-0.158,w,y+0.86-H.FOOT,0.095,RED)
			mesh_panel(x,w,y+0.86,1.57,-0.097,RED)
			for edge in [x,x+w/2,x+w]:
				H.box(edge-0.04,y-0.08,-0.101,0.08,2.52,0.079,RED)
		else:
			red_door(x,w,y,2.29)
			H.box(x,y+2.29,-0.305,w,top-y-2.29,0.305,BRICK)
			H.box(x-0.021,top,-0.33,w+0.042,0.069,0.365,0xb47c5e)
		start = x+w
	# Two openings for reading the meters and a short service cable.
	for x in [71.0,71.57]:
		H.box(x,gy(x)+1.2,0,0.51,0.36,0.071,0xcac0ad)
		H.box(x+0.075,gy(x)+1.31,0.071,0.36,0.14,0.026,STEEL)
	var last := Vector2.ZERO
	for x in [6.9,39.52,73.43]:
		var y := gy(x,0.38)
		H.box(x-0.084,H.FOOT,0.29,0.168,7.21+y-H.FOOT,0.18,0x8c8276)
		H.box(x-0.16,y+6.78,0.24,0.32,0.08,0.28,STEEL)
		var end := Vector2(x,y+6.82)
		if last.x>0:
			var prev := last
			for i in range(1,11):
				var t := i/10.0
				var next := last.lerp(end,t)+Vector2.UP*(2.6*t*(1-t))
				H._bar(prev,next,0.39,0.034,STEEL)
				H._bar(next,prev,0.39,0.034,STEEL)
				prev = next
		last = end

func pillar(x: float,y: float) -> void:
	H.box(x-0.226,H.FOOT,-0.373,0.452,y+3.83-H.FOOT,0.49,BRICK)
	H.box(x-0.252,y+3.79,-0.4,0.504,0.089,0.54,RED)
	H.box(x-0.19,y+3.87,-0.319,0.38,0.414,0.38,GLASS)
	for a in [x-0.22,x-0.016,x+0.186]:
		for z in [-0.35,0.064]:
			H.box(a,y+3.87,z,0.038,0.422,0.038,RED)
	H.box(x-0.265,y+4.27,-0.406,0.53,0.057,0.57,RED)
	for side in [-1,1]:
		var e: float = x+side*0.31
		H.quad(Vector3(x,y+4.58,0.18),Vector3(e,y+4.32,0.18),Vector3(e,y+4.32,-0.44),Vector3(x,y+4.58,-0.44),RED,Vector3(side,1,0).normalized())
	for z in [-0.435,0.174]:
		H.tri(Vector3(x-0.31,y+4.32,z),Vector3(x+0.31,y+4.32,z),Vector3(x,y+4.58,z),RED,Vector3.BACK if z>0 else Vector3.FORWARD)

func fence(x: float,end: float,n: int) -> void:
	var w := (end-x)/n
	for j in n+1:
		var l := x+j*w
		pillar(l,gy(l))
		if j<n:
			var top := gy(l+w*0.5)+1.58
			brick(l,w,top)
			mesh_panel(l,w,top+0.075,1.62,-0.125,RED)

func portal() -> void:
	var w := frame(NE,NW)
	var c := w-53.6
	var y := gy(c)
	fence(0,c-13.35,10)
	fence(c+13.35,w,7)
	for z in [c-13.35,c+13.12]:
		H.box(z,H.FOOT,-1.62,0.23,y+3.16-H.FOOT,1.64,BRICK)
	H._xf = H._xf.translated_local(Vector3.FORWARD*1.35)
	for side in [-1,1]:
		var x: float = c+side*7.95
		brick(x-5.39,10.78,y+3.095)
		var win: float = c+side*5.61
		H.box(win-1.09,y+1.53,0,2.18,0.84,0.06,0x353639)
		H.box(win-1.03,y+1.6,0.058,2.06,0.68,0.022,0x978f81)
		for j in 17:
			H.box(win-1.01+0.125*j,y+1.55,0.08,0.031,0.78,0.049,0x662a24)
		H.box(win-0.037,y+1.55,0.08,0.074,0.78,0.062,RED)
		H.box(x-5.36,y+3.17,-6.69,10.72,0.144,6.83,0xa9513e)
		H.box(x-5.36,H.FOOT,-6.69,10.72,y+3.17-H.FOOT,6.34,BRICK)
		H.box(x,H.FOOT,0,0.29,y+3.19-H.FOOT,0.123,BRICK)
		H.box(c+2.52*side-0.24,H.FOOT,-5.54,0.48,y+4.06-H.FOOT,0.48,BRICK)
		pillar(c+2.52*side,y)
		# Two faces to the canopy, including its pale soffit.
		var a := Vector3(c,y+5.23,0.78)
		var b := Vector3(c+3.26*side,y+4.13,0.78)
		var n := Vector3(side*0.34,1,0).normalized()
		var back := Vector3.FORWARD*7.06
		H.quad(a,b,b+back,a+back,0x9b483b,n)
		H.quad(a,b,b+back,a+back,0xf5dfbd,-n)
		for j in 6:
			var z := 0.78-1.4*j
			var edge := Vector2(b.x,b.y)
			var peak := Vector2(a.x,a.y)
			H._bar(edge,peak,z,0.145,RED)
			H._bar(peak,edge,z,0.145,RED)
			H.box(c-2.66,y+4.09,z-0.04,5.32,0.1,0.087,RED)
			H.box(c-0.05,y+4.15,z-0.04,0.1,1.08,0.087,RED)
			H._bar(Vector2(c,y+4.14),peak.lerp(edge,0.54),z,0.098,RED)
		H.box(b.x-0.052,b.y-0.107,-6.28,0.104,0.139,7.06,RED)
	H.box(c-2.42,H.FOOT,-0.18,4.84,y+0.96-H.FOOT,0.136,RED)
	mesh_panel(c-2.42,4.84,y+0.96,2.15,-0.086,RED)
	H.box(c-0.064,y,-0.05,0.128,3.16,0.067,RED)
	red_door(c+0.33,1.08,y,2.09)
	H.box(c+4.5,y+0.18,0.01,0.9,0.85,0.095,0xaea69a)
	H.box(c+4.94,y+0.52,0.102,0.06,0.09,0.035,STEEL)

func rear(a: Vector2,b: Vector2) -> void:
	var w := frame(a,b)
	var n := ceili(w/8)
	for i in n:
		brick(i*w/n,w/n,gy((i+0.5)*w/n)+2.35)

# Static courts behind the railings. The painted lines use the same
# terrain triangles as the paving, so they also meet on the slope.
func court(x: float,s: float,w: float,d: float,surface: int,mode: String) -> void:
	floor_strip(x,s,w,d,surface,0.003)
	var across := w>d
	var half := (8.7 if mode=="futsal" else 5.48)
	var reach := 18.5 if mode=="futsal" else 11.89
	var l := (Vector2(reach,half) if across else Vector2(half,reach))
	var c := Vector2(x+w/2,s+d/2)
	var mark := 0xe7ede5
	for side in [-1,1]:
		floor_strip(c.x-l.x,c.y+l.y*side-0.046,2*l.x,0.092,mark,0.012)
		floor_strip(c.x+l.x*side-0.046,c.y-l.y,0.092,2*l.y,mark,0.012)
	if mode=="futsal":
		floor_strip(c.x-half,c.y-0.06,2*half,0.12,mark,0.012)
		for side in [-1,1]:
			var sy: float = c.y+reach*side
			floor_strip(c.x-5.7,sy-5.3*side,11.4,0.12,mark,0.012)
			for offset in [-5.7,5.7]:
				floor_strip(c.x+offset,minf(sy,sy-5.3*side),0.12,5.3,mark,0.012)
			frame(Vector2.ZERO,Vector2.RIGHT)
			var g := gy(c.x,sy)
			for post in [-1.5,1.5]:
				H.box(c.x+post-0.055,g-0.08,sy,0.11,2.1,0.11,mark)
			H.box(c.x-1.555,g+2.01,sy,3.11,0.11,0.11,mark)
		return
	var service := 6.4
	var alley := 1.37
	for side in [-1,1]:
		var lo: float = half-alley
		if across:
			floor_strip(c.x+side*service,c.y-lo,0.08,2*lo,mark,0.012)
			floor_strip(c.x-reach,c.y+side*lo,2*reach,0.08,mark,0.012)
		else:
			floor_strip(c.x-lo,c.y+side*service,2*lo,0.08,mark,0.012)
			if alley>0:
				floor_strip(c.x+side*lo,c.y-reach,0.08,2*reach,mark,0.012)
	if across:
		floor_strip(c.x-service,c.y,service*2,0.08,mark,0.012)
	else:
		floor_strip(c.x,c.y-service,0.08,service*2,mark,0.012)
	frame(c,c+(Vector2.DOWN if across else Vector2.RIGHT))
	var y := gy(0)
	mesh_panel(-half,2*half,y,0.91,0,STEEL)
	H.box(-half,y+0.89,-0.05,2*half,0.054,0.1,mark)

func courts() -> void:
	for i in 3:
		# Level the three courts on the existing strip. Leave a path by
		# the projecting corner of the entrance building on the east.
		var cx := 23.31+11.65*i
		var centre := at(cx,3.595)
		var high := -INF
		var low := INF
		for j in 6:
			for k in 11:
				var h := MapData.height(at(cx-5+2*j,-6.405+2*k))
				high = maxf(high,h)
				low = minf(low,h)
		var track := preload("res://scripts/pista_padel.gd").new()
		H.add_child(track)
		track.position = Vector3(centre.x,high+0.065,centre.y)-H.position
		track.rotation.y = -U.angle()
		track.build(i,high-low+0.18)
	floor_strip(80,-7.55,36.4,20.33,0x729179,-0.009)
	court(85,-4.23,26.4,13.69,0xb56951,"tennis")
	court(32.4,32.07,18.1,36.12,0x528db7,"tennis")
	court(50.57,32.07,18.13,36.12,0x5184a6,"tennis")
	court(71.89,23.95,29.88,44.1,0x417e9f,"futsal")
	frame(Vector2.ZERO,Vector2.RIGHT)
	for lamp in [Vector2(17,4),Vector2(40.78,4),Vector2(53.8,4),Vector2(76.4,12),
			Vector2(111.6,12),Vector2(31,40),Vector2(31,61),Vector2(70.29,36),Vector2(70.29,60),
			Vector2(103,36),Vector2(103,60)]:
		var y := gy(lamp.x,lamp.y)
		H.box(lamp.x-0.09,y-0.11,lamp.y,0.18,8.5,0.18,STEEL)
		H.box(lamp.x-1.07,y+8.28,lamp.y,2.14,0.095,0.14,STEEL)
		for j in [-0.84,0,0.84]:
			H.box(lamp.x+j-0.25,y+8.35,lamp.y,0.5,0.42,0.22,STEEL)
			H.box(lamp.x+j-0.215,y+8.4,lamp.y-0.02,0.43,0.32,0.031,0xecebdd)

func draw(h) -> void:
	H = h
	name = "AparcamientoOasis"
	H.add_child(self)
	furniture()
	mesh_material()
	paving()
	paseo()
	portal()
	rear(SW,SE)
	rear(SE,NE)
	courts()
	H._xf = Transform3D.IDENTITY

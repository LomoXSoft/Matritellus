extends "res://scripts/parcela.gd"
## An isolated, walkable set. Keep the deck and collisions asleep in town.
const ORIGIN := Vector2(-1090,-1820)
const RED := 0xc53546
const WINE := 0x922738
const TIMBER := 0xc38a51
const FRAME := 0x995c35
const CHROME := 0xc7d1d1
const TILE := 0xdcd9c9
const INK := 0x283641
const LAP := Rect2(33,-7.25,25,15)
const SCHOOL := Rect2(35,14,13,7.5)
const SITE := [Vector2(0,-11),Vector2(63,-11),Vector2(63,11.5),Vector2(53,24.5),Vector2(27,24.5),Vector2(24,16),Vector2(0,16)]
const PASS_KEY := "piscina_climatizada_pase"
const TURN := 2.5
const LANE := 2.5
var taquilla := preload("res://scripts/piscina_verano_taquilla.gd").new(PASS_KEY)
var bath := preload("res://scripts/bano.gd").new(true)
var basins := [LAP,SCHOOL]
var crew
var swimmers
var bikes: Array[Dictionary] = []
var enter_key: String:
	get:
		return "p_entrar" if golismeo() or taquilla.remaining(W.get_parent())>0 else "verano_prompt"
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var in_h := PI/2
var site: Dictionary
var radius2: float
var open: bool:
	get:
		var g = W.get_parent()
		return golismeo() or (g.clock>=10 and g.clock<closing(g.weekday))
var closed_key: String:
	get:
		return "cubierta_lv" if W.get_parent().weekday<5 else ("cubierta_s" if W.get_parent().weekday==5 else "cubierta_d")

static func closing(day: int) -> int:
	return 22 if day<5 else (18 if day==5 else 14)

func setup(world,door: Vector2,spawn: Vector2) -> void:
	W = world
	name = "SalaClimatizada"
	W.add_child(self)
	door_out = door
	out_spawn = spawn
	out_h = door.direction_to(spawn).angle_to(Vector2.DOWN)
	_frame(ORIGIN,Vector2.RIGHT,MapData.height(ORIGIN))
	var high := level
	for i in 14:
		for j in 9:
			high = maxf(high,MapData.height(spot(i*5,j*5-12)))
	_frame(ORIGIN,Vector2.RIGHT,high+0.28)
	in_door = spot(0.26,0)
	in_spawn = spot(3.35,0)
	site = _poly_deck(PackedVector2Array(SITE),level)
	radius2 = site.r2
	visible = false
	process_priority = 100
	set_process(false)

func request_entry(g) -> void:
	taquilla.request(g,self)

func _process(_dt: float) -> void:
	var g = W.get_parent()
	if not g.indoors or g.inside_of!=self:
		prepare_visit(false)
		return
	taquilla.closing(g,self)

# The last 2.5 metres at each end are open for turning and changing lanes.
func lane_step(previous: Vector2,target: Vector2) -> Vector2:
	if target.x>LAP.position.x+TURN and target.x<LAP.end.x-TURN:
		var lane := clampi(floori((previous.y-LAP.position.y)/LANE),0,5)
		var lower := LAP.position.y+lane*LANE
		target.y = clampf(target.y,lower+0.52,lower+LANE-0.52)
	return target

func room_at(_p: Vector2) -> Dictionary:
	return {} # Orbit camera with wall avoidance, including in the changing rooms.

func contains(p: Vector2) -> bool:
	return p.distance_squared_to(site.o)<radius2 and Geometry2D.is_point_in_polygon(p,site.poly)

func prepare_visit(on: bool) -> void:
	if visible==on:
		return
	if body==null:
		_build()
		MapData.decks.append(site)
	site.r2 = radius2 if on else 0.0
	body.collision_layer = 1 if on else 0
	visible = on
	if on:
		bath.begin(W.get_parent(),self)
		if crew!=null:
			crew.visit(true)
		if swimmers!=null:
			swimmers.visit(true)
	else:
		if crew!=null:
			crew.visit(false)
		if swimmers!=null:
			swimmers.visit(false)
		bath.finish()
	set_process(on)

func _block(x: float,z: float,w: float,d: float,h: float,key) -> void:
	box(x,0,z,w,h,d,key)
	solid(Vector3(x+w/2,h/2,z+d/2),Vector3(w,h,d))

func _build() -> void:
	for entry in [["day",0xc6e8f4,1.3],["shade",0xfff3d9,0.93],["tube",0xfff9df,2.1],["glass",0x91b6bf,0.4]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Parts.col(entry[1])
		_mats[entry[0]] = _glow(m,entry[2])
	flat(PackedVector2Array(SITE),0,0x939a9b)
	box(0,0.002,-11,24,0.009,27,0x636e7b)
	for i in SITE.size():
		var w := face(SITE[i],SITE[(i+1)%SITE.size()])
		var h := 5.2 if i>=5 else 6.7
		solid(_xf*Vector3(w/2,h/2,-0.1),Vector3(w+0.05,h,0.2),_xf.basis.get_euler().y)
		if i>=1 and i<=4:
			_glazing(w,h)
		else:
			box(-0.02,-0.1,-0.21,w+0.04,h+0.1,0.218,RED)
			for j in int(w/1.5):
				box(j*1.5,0,0.01,0.018,3.8,0.021,WINE)
			box(0.034,3.82,0.015,w-0.068,h-3.84,0.13,0xb6b6af)
		home()
	_roof()
	_lobby()
	for side in [-1,1]:
		_lockers(side)
	_gym()
	_pool(LAP,true)
	_pool(SCHOOL,false)
	_gallery()
	_commit()
	for node in get_children():
		if node is VisualInstance3D:
			node.layers = 1<<10

func _glazing(w: float,h: float) -> void:
	var size := w/ceilf(w/2.95)
	box(0,0,-0.15,w,h,0.12,"day")
	box(0,0,0,w,0.18,0.15,WINE)
	for j in int(round(w/size)):
		var x := size*j
		box(x,0,0,0.078,h,0.15,WINE)
		# Soft silhouettes of the trees outside the lower panes.
		box(x,0.19,-0.025,size,0.53,0.02,0x9ca992)
		box(x+0.037,2.8,0.018,size-0.061,h-2.822,0.043,"shade")
		for y in [2.77,3.9,5.02,6.14]:
			if y<h:
				box(x+0.038,y,0.08,size-0.067,0.065,0.09,0xb0a594)
		if j%3==0:
			bar(Vector3(x,2.84,0.14),Vector3(x+size,h,0.14),0.065,0.066,0xaa9b88)

func _roof() -> void:
	# Two longitudinal pitches and a translucent band above the teaching pool.
	for x in [0,12]:
		box(x-0.037,5.2,-11.032,12.091,0.16,27.067,0xdedbd0)
	for i in 24:
		box(i+0.043,4.94,-10.97,0.132,0.29,26.94,TIMBER)
	for z in [-9.4,-2.1,2.1,10.3,15.2]:
		box(0.053,4.48,z,23.91,0.52,0.32,TIMBER)
		for x in [3.4,8.8,14.4,19.5]:
			box(x,4.35,z+0.01,2.37,0.083,0.23,"tube")
	box(23.95,6.6,-11.06,39.12,0.2,22.68,0xdad7ca)
	box(24.022,5.17,-11.035,0.21,1.57,22.615,0xcdccc4)
	box(24.07,5.18,11.42,38.91,1.46,0.11,"shade")
	for x in [26,32,38,44,50,56]:
		box(x,5.15,11.34,0.18,1.51,0.215,FRAME)
		box(x,0.92,-10.9,1.37,0.9,0.063,TILE)
		for j in 4:
			box(x+0.12,1.12+j*0.15,-10.8,1.04,0.068,0.028,0x348099 if j<3 else WINE)
	var wing := PackedVector2Array([Vector2(24,11.5),Vector2(63,11.5),Vector2(53,24.5),Vector2(27,24.5),Vector2(24,16)])
	flat(wing,5.16,0xdcd8cd)
	for i in range(1,5):
		var a := wing[i]
		var b := wing[(i+1)%5]
		var c := wing[0]
		tri(Vector3(a.x,5.15,a.y),Vector3(b.x,5.15,b.y),Vector3(c.x,5.15,c.y),0xe5ddcb,Vector3.DOWN)
	for i in 22:
		box(24.082,6.32,-10.65+i,38.87,0.295,0.16,TIMBER)
	for i in 13:
		box(26.9,4.88,11.7+i,35.6-i*0.77,0.3,0.14,TIMBER)
	for i in 7:
		var x := 25.5+6.05*i
		box(x,5.39,-11,0.35,1.0,22.62,TIMBER)
		box(x-0.018,5.36,-10.97,0.386,0.065,22.57,FRAME)
		var d := minf(13.0,(63-x)*1.3)
		box(x,4.24,11.36,0.37,0.72,d,TIMBER)
		_block(x-0.045,11.1,0.44,0.46,6.52,TIMBER)
		for z in [-8.7,1,9.7]:
			box(x-0.046,5.03,z,0.45,0.33,0.36,INK)
			box(x-0.027,4.99,z+0.018,0.41,0.05,0.322,"tube")
		box(x+0.02,3.1,10.92,0.32,0.54,0.2,INK)
		box(x+0.05,3.16,10.9,0.26,0.37,0.03,0x4e565d)
	_duct(Vector3(29,4.09,-10.85),Vector3(29,4.09,10.32))
	_duct(Vector3(29,4.09,10.32),Vector3(62.93,4.09,10.32))
	_duct(Vector3(49.6,3.87,10.32),Vector3(49.6,3.87,24.4))

func _duct(a: Vector3,b: Vector3) -> void:
	var dir := (b-a).normalized()
	var along := Vector3.UP.cross(dir)
	var radius := 0.395
	for j in 16:
		var n := Vector3.UP.rotated(dir,j*TAU/16)
		var m := Vector3.UP.rotated(dir,(j+1)*TAU/16)
		quad(a+n*radius,b+n*radius,b+m*radius,a+m*radius,0xebeae5,(n+m).normalized())
	for i in int(a.distance_to(b)/2):
		var q := a+dir*(i*2+1)
		for s in [-1,1]:
			var end: Vector3 = q+along*s*radius
			bar(end,end+Vector3.UP*(5.2-q.y),0.021,0.022,CHROME)
		bar(q-along*radius-Vector3.UP*radius,q+along*radius-Vector3.UP*radius,0.053,0.041,CHROME)
	ball(a,radius,0xebeae5,1,12,8)
	ball(b,radius,0xebeae5,1,12,8)

func _label(words: String,x: float,y: float,z: float,scale := 0.0035) -> void:
	face(Vector2(x,z),Vector2(x,z+1))
	_sign(words,Vector3(0,y,0),52,0xfffcf2,scale)
	home()

func _lobby() -> void:
	# Return doors at the street end, desk to the right, two waiting seats.
	box(0.02,0,-2.14,0.12,3,4.28,"glass")
	for z in [-2.12,-1.19,0,1.19,2.1]:
		box(0.15,0,z,0.07,3,0.075,CHROME)
	for y in [0.12,1.05,2.48,2.96]:
		box(0.16,y,-2.14,0.084,0.062,4.28,TILE)
	face(Vector2(0.18,0),Vector2(0.18,-1))
	box(-0.61,3,-0.01,1.22,0.36,0.08,0x21815d)
	_sign("SALIDA",Vector3(0,3.2,0.09),56,0xffffff,0.0036)
	home()
	_block(6.75,1.72,0.82,5.08,1.08,RED)
	_block(6.76,1.67,3.32,0.19,3.67,RED)
	_block(9.92,1.7,0.22,5.17,3.67,RED)
	box(6.68,1.08,1.68,0.96,0.055,5.22,INK)
	box(9.37,0.03,1.96,0.56,1.41,4.86,TIMBER)
	for i in 4:
		var z := 2.5+i*0.68
		drum(Vector3(9.62,1.44,z),0.115,0.11,0.08,INK)
		drum(Vector3(9.62,1.52,z),0.09,0.032,0.15,0xca8b2c)
		drum(Vector3(9.62,1.67,z),0.036,0.15,0.21+0.07*(i%2),0xffcf5a)
	box(7.46,1.06,3.65,0.11,0.43,0.8,INK)
	bar(Vector3(7.08,1.15,2.4),Vector3(6.99,1.58,2.4),0.04,0.04,INK)
	ball(Vector3(6.99,1.58,2.4),0.054,INK,1.7,8,5)
	_label("RECEPCIÓN",6.64,0.61,4.18,0.005)
	box(9.78,1.94,4.93,0.081,1.09,0.83,TILE)
	for i in 7:
		box(9.72,2.11+i*0.11,5.02,0.055,0.053,0.64,RED if i==6 else 0x99978c)
	box(9.65,3.27,2.1,0.19,0.148,2.56,"tube")
	_block(6.75,-6.8,0.24,5.05,4.46,RED)
	_label("PISCINAS    →",6.7,2.56,-3.86)
	_label("GIMNASIO    →",6.7,2.19,-3.86)
	_label("VESTUARIOS    →",6.7,1.82,-3.86)
	_block(5.89,-5.38,0.72,2.86,0.42,0x344656)
	for z in [-3.32,-4.21]:
		box(5.87,0.42,z-0.37,0.65,0.086,0.74,0x196293)
		box(6.47,0.49,z-0.33,0.073,0.62,0.66,0x196293)
		for j in 3:
			box(6.45,0.85+j*0.071,z-0.19,0.02,0.024,0.38,INK)
	drum(Vector3(6.3,0,1.72),0.16,0.2,0.63,CHROME)
	drum(Vector3(6.3,0.63,1.72),0.21,0.21,0.08,INK)
	# Drinks corner and the wall-mounted AED.
	_block(8.9,-10.65,1.12,3.08,2.27,INK)
	for i in 5:
		for j in 6:
			box(8.84,0.59+0.3*i,-10.51+0.438*j,0.081,0.2,0.28,[0xde4938,0x76bd7c,0xeba749,0x48a8d7][(i+j)%4])
		box(8.78,0.53+i*0.3,-10.58,0.14,0.035,2.75,CHROME)
	box(8.81,0.2,-9.6,0.06,0.22,1.13,0x15181f)
	for x in [2.4,5.8]:
		drum(Vector3(x,0,-8.56),0.17,0.11,0.76,CHROME)
		drum(Vector3(x,0.76,-8.56),0.77,0.77,0.084,RED,18)
		solid(Vector3(x,0.45,-8.56),Vector3(1.38,0.9,1.38))
		for s in [-1,1]:
			var z: float = -8.56+s*1.12
			_block(x-0.28,z-0.29,0.56,0.58,0.42,RED)
			box(x-0.28,0.42,z+s*0.25,0.56,0.48,0.06,RED)
	box(0.05,1.1,3.22,0.37,0.64,0.6,TILE)
	box(0.43,1.23,3.29,0.03,0.34,0.46,0x2d9455)
	box(0.47,1.26,3.48,0.02,0.27,0.08,TILE)
	box(0.47,1.35,3.39,0.02,0.08,0.26,TILE)

func _lockers(s: int) -> void:
	# A dry entrance and a pool-side exit per room. Above the privacy screens
	# daylight comes through the high polycarbonate band.
	var lo := -11.0 if s<0 else 2.0
	var hi := -2.0 if s<0 else 11.0
	var mid := (lo+hi)/2
	for x in [13.1,15.46,17.4]:
		bath.cabins.append(Vector2(x,s*5.45))
		bath.cabins.append(Vector2(x,s*8.95))
	bath.cabins.append(Vector2(21.54,mid))
	for i in 3:
		if i<2 or s>0:
			bath.showers.append(Vector2(19.88+1.4*i,s*8.9))
	_block(11,lo,0.24,9,4.42,RED)
	_block(23.8,lo,0.24,9,4.42,RED)
	_block(11,lo if s>0 else hi-0.2,1.2,0.2,3.64,RED)
	_block(14.55,lo if s>0 else hi-0.2,6.12,0.2,3.64,RED)
	_block(22.96,lo if s>0 else hi-0.2,1.04,0.2,3.64,RED)
	_block(11.075,lo+0.052 if s<0 else hi-0.212,12.88,0.16,4.35,TILE)
	box(11,3.64,s*1.9-0.079,13,1.54,0.158,"shade")
	box(11,2.74,s*1.91-0.08,13,0.9,0.16,RED)
	_label("VESTUARIO "+("1" if s<0 else "2"),10.97,2.18,mid,0.005)
	for x in [12.93,21.85]:
		face(Vector2(x,s*1.79),Vector2(x-s,s*1.79))
		_sign("VESTUARIO "+("1" if s<0 else "2"),Vector3(0,3.14,0.08),45,0xffffff,0.0037)
		home()
	var end := lo+0.2 if s<0 else hi-0.83
	_block(11.36,end,7.44,0.62,2.08,CHROME)
	for i in 4:
		var col := 11.48+i*2.83
		box(col,2.38,end+0.25-s*0.59,2.73,1.68,0.11,"shade")
		box(col+1.29,2.35,end+0.23-s*0.59,0.089,1.74,0.16,CHROME)
	for i in 8:
		box(11.24,1.5,mid-3.3+i*0.88,0.107,0.107,0.37,TILE)
		box(11.36,1.54,mid-3.19+i*0.88,0.055,0.09,0.055,CHROME)
	for i in 16:
		for j in 2:
			var x := 11.4+i*0.46
			var z := end+0.31-s*0.335
			box(x,0.07+j,z-0.023,0.437,0.964,0.046,RED)
			box(x+0.32,0.55+j,z-s*0.043,0.059,0.106,0.049,INK)
			for k in 3:
				box(x+0.13,0.84+j+k*0.04,z-s*0.04,0.17,0.018,0.02,WINE)
	for z in [mid,mid+1.66*s]:
		box(12.14,0.47,z,5.68,0.105,0.49,TIMBER)
		for x in [12.21,14.92,17.64]:
			box(x,0,z,0.07,0.48,0.49,TILE)
		solid(Vector3(15,0.29,z+0.245),Vector3(5.7,0.58,0.49))
	for i in 3:
		var z := mid-2.4+i*1.52
		_block(22.13,z,1.64,0.11,2.26,TILE)
		if i<2:
			_block(22.18,z+0.11,0.11,1.39,1.97,RED)
			ball(Vector3(22.07,1,z+0.38),0.07,CHROME)
	for i in 3:
		var x := 19.17+1.4*i
		_block(x,end-0.48,0.09,1.53,2.1,TILE)
		var z := end+0.3-s*0.73
		box(x,2.06,z,1.4,0.048,0.06,CHROME)
		for j in 8:
			box(x+0.08+j*0.105,0.23,z+0.032*(j%2),0.11,1.76,0.048,0xf5f2e7 if j%2 else 0xd7e9ed)
			for y in [0.5,1.2,1.33]:
				box(x+0.08+j*0.105,y,z+0.032*(j%2)-0.02,0.111,0.055,0.084,0x67a7ca)
	solid(Vector3(21.3,1,end+0.3),Vector3(4.2,2,1.52))

func _gym() -> void:
	_block(0,7.16,1.4,0.18,4.55,RED)
	_block(4.36,7.16,6.8,0.18,4.55,RED)
	_block(0,15.77,24,0.17,4.57,RED)
	_block(11,10.96,0.24,4.84,4.45,RED)
	_block(11.26,11.01,12.71,4.71,4.5,0xbfb8ab)
	box(0,0.012,7.36,11,0.023,8.4,0xd7b26e)
	box(0.03,0.83,8.1,0.14,3.47,7.47,"day")
	for i in 5:
		box(0.15,0.83,8.1+1.83*i,0.11,3.51,0.066,CHROME)
	box(0.08,0.05,15.55,10.88,4.48,0.17,0xefe9dc)
	box(0.08,0.05,7.37,1.32,4.48,0.04,0xefe9dc)
	box(4.36,0.05,7.37,6.6,4.48,0.04,0xefe9dc)
	box(0.2,1.94,8.1,0.061,0.075,7.47,CHROME)
	for x in [2,8]:
		box(x,3.2,15.33,0.52,0.84,0.28,INK)
		box(x+0.07,3.29,15.27,0.38,0.45,0.069,0x546371)
	for i in 6:
		var x := 1.8+2.56*(i%3)
		var z := 9.5+3.46*floorf(i/3.0)
		for offset in [-0.53,0.53]:
			box(x-0.38,0.05,z+offset,0.76,0.102,0.08,INK)
		bar(Vector3(x,0.14,z-0.49),Vector3(x,0.14,z+0.56),0.12,0.12,TILE)
		bar(Vector3(x,0.12,z-0.42),Vector3(x,0.96,z+0.37),0.12,0.12,TILE)
		bar(Vector3(x,0.1,z+0.36),Vector3(x,1.29,z-0.44),0.09,0.09,INK)
		box(x-0.18,0.94,z+0.19,0.36,0.12,0.36,INK)
		box(x-0.14,1.25,z-0.51,0.28,0.136,0.19,0x394659)
		box(x-0.09,1.37,z-0.48,0.18,0.035,0.11,0x8cddcd)
		bikes.append(preload("res://scripts/gimnasio_modelo.gd").make_bike(self,x,z))
		for s in [-1,1]:
			bar(Vector3(x+s*0.29,1.28,z-0.48),Vector3(x+s*0.29,1.42,z-0.27),0.065,0.067,INK)
		box(x-0.32,1.27,z-0.48,0.64,0.096,0.079,INK)
		for j in 14:
			var a := TAU*j/14
			var b := TAU*(j+1)/14
			bar(Vector3(x,0.39+cos(a)*0.27,z-0.31+sin(a)*0.27),Vector3(x,0.39+cos(b)*0.27,z-0.31+sin(b)*0.27),0.09,0.065,INK)
		solid(Vector3(x,0.64,z),Vector3(0.7,1.3,1.29))
	_block(9.77,8.68,0.69,5.87,0.85,INK)
	for i in 11:
		for x in [9.78,10.15]:
			drum(Vector3(x,0.86,8.92+i*0.5),0.15,0.15,0.14,0x454954,10)
		box(9.8,0.9,8.89+i*0.5,0.41,0.06,0.06,CHROME)
	_block(8.29,10.45,0.61,2.18,0.48,RED)

func _pool(r: Rect2,lanes: bool) -> void:
	var x := r.position.x
	var z := r.position.y
	var w := r.size.x
	var d := r.size.y
	box(x-0.58,0.008,z-0.58,w+1.16,0.042,d+1.16,TILE)
	box(x-0.23,0.034,z-0.23,w+0.46,0.052,d+0.46,0x78b5c5)
	# Project a rippled image of the overhead timber and high windows into
	# the surface, without another viewport or screen-space reflections.
	var key := "lengths" if lanes else "teaching"
	var water := ShaderMaterial.new()
	water.shader = preload("res://scripts/climatizada_agua.gdshader")
	water.set_shader_parameter("span",r.size)
	water.set_shader_parameter("lanes",lanes)
	_mats[key] = water
	bath.water.append(water)
	quad(Vector3(x,0.102,z),Vector3(x+w,0.102,z),Vector3(x+w,0.102,z+d),Vector3(x,0.102,z+d),key,Vector3.UP,[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	solid(Vector3(r.get_center().x,1.3,r.get_center().y),Vector3(w,2.65,d))
	for side in [0,1]:
		for i in int(w*5):
			box(x+i*0.2,0.016,z-0.52+(d+0.795)*side,0.022,0.049,0.245,0xa9aea8)
		for j in int(d*5):
			box(x-0.52+(w+0.795)*side,0.016,z+j*0.2,0.245,0.049,0.022,0xa9aea8)
		_ladder(x+1.84,z+side*d,side*2-1,0 if lanes else 1)
		_ladder(x+w-1.84,z+side*d,side*2-1,0 if lanes else 1)
	if lanes:
		for i in range(1,6):
			for j in range(5,45):
				var col := 0xd13843 if j<10 or j>39 or j%5==0 else 0xfff7f1
				bar(Vector3(x+j*0.5,0.153,z+i*2.5),Vector3(x+(j+1)*0.5,0.153,z+i*2.5),0.105,0.105,col)
		# Pool hoist seat and pivot.
		drum(Vector3(40,0,-7.95),0.12,0.09,1.68,CHROME)
		box(39.93,0.56,-8,0.14,0.16,1.33,CHROME)
		box(39.7,0.72,-7.16,0.6,0.14,0.56,TILE)
		box(39.7,0.85,-7.16,0.6,0.54,0.11,TILE)
		solid(Vector3(40,0.9,-7.76),Vector3(0.65,1.75,1.02))
	else:
		bath.ladders.append({"point":Vector2(x,r.get_center().y),"normal":Vector2.LEFT,"basin":1,"ramp":true})
		for rail in [17.12,18.43]:
			bar(Vector3(34.15,0,rail),Vector3(34.15,1.1,rail),0.064,0.064,CHROME)
			bar(Vector3(34.15,1.1,rail),Vector3(35,1.1,rail),0.064,0.064,CHROME)
			bar(Vector3(35,1.1,rail),Vector3(36.8,0.1,rail),0.064,0.064,CHROME)

func _ladder(x: float,z: float,s: int,index: int) -> void:
	bath.ladders.append({"point":Vector2(x,z),"normal":Vector2(0,s),"basin":index})
	for offset in [-0.31,0.31]:
		var last := Vector3(x+offset,0.02,z+s*0.63)
		for i in 11:
			var a := PI*i/10
			var tip := Vector3(x+offset,0.61+sin(a)*0.426,z+s*(0.2+0.43*cos(a)))
			bar(last,tip,0.05,0.052,CHROME)
			last = tip
		bar(last,last-Vector3.UP*0.57,0.05,0.05,CHROME)
	solid(Vector3(x,0.56,z+s*0.27),Vector3(0.7,1.11,0.74))

func _gallery() -> void:
	# Raked visitor seating facing the turning end of the long pool.
	for i in 5:
		box(24.11,0,-10.65,4.14-i*0.78,0.35+i*0.38,8.48,0xb7b2ac)
		box(28.21-i*0.78,0.29+i*0.38,-10.61,0.076,0.076,8.4,0x666666)
	solid(Vector3(26.19,1,-6.43),Vector3(4.21,2.1,8.55))
	for i in 8:
		box(28.36,0,-10.45+i*1.16,0.05,1.37,0.05,CHROME)
	for y in [0.85,1.35]:
		box(28.36,y,-10.46,0.06,0.055,8.18,CHROME)
	for x in [32,44,55]:
		for i in 18:
			var a := i*TAU/18
			var b := (i+1)*TAU/18
			bar(Vector3(x+0.39*cos(a),1.81+0.39*sin(a),-10.81),Vector3(x+0.39*cos(b),1.81+0.39*sin(b),-10.81),0.145,0.13,TILE if i%5==0 else 0xff8a30)
	# Noodles, kickboards and floating mats.
	var colours := [0x0c9bad,0xe85242,0xeac349,0x57b27c,0x4583c5]
	_block(49.8,22.26,2.21,1.05,0.56,0x274771)
	for i in 5:
		var prev := Vector3(49.95,0.25,22.35+i*0.17)
		for j in 12:
			var a := j*PI/11
			var tip := Vector3(50.88-0.92*cos(a),1.3+0.67*sin(a),22.35+i*0.17)
			bar(prev,tip,0.092,0.11,colours[i])
			prev = tip
		box(51.96,0.05+i*0.124,22.33,1.28,0.113,0.79,colours[i])
	solid(Vector3(52.6,0.4,22.71),Vector3(1.33,0.8,0.8))
	for x in [28.12,29.23,30.34]:
		_block(x,24.16,0.94,0.17,1.79,0x319cbd)
	# Shadow joints of the poolside slabs.
	for i in 37:
		box(24.1+i,-0.015,-10.98,0.015,0.028,22.43,0x788385)
	for j in 23:
		box(24.034,-0.015,j-10.6,38.91,0.028,0.013,0x788385)

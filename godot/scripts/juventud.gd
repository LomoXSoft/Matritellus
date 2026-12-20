extends "res://scripts/parcela.gd"
## Former institute. Retain the ten cadastral parts, including the low links.
const Sala = preload("res://scripts/juventud_sala.gd")
const O := Vector2(395.72,622.1)
const U := Vector2(0.9267,0.3755)
const RED := 0x883b32
const RAIL := 0x67332d
const STONE_GREY := 0xb9b2a1
const BLUE := 0x185366
const GATE := Vector2(48,27.35)
const DOOR := Vector2(35.32,27.35)
var dentro: Sala
var strips := []
var leaves: Node3D

# Transfer just the stone fronts, keeping the baked eaves, base levels and physics.
func reserve() -> void:
	if MapData.town!="" or MapData.walls.size()<=5:
		return
	var walls: Array = MapData.walls[5]
	var levels: Array = MapData.wall_y[5]
	var ids := []
	_frame(O,U.normalized(),MapData.height(O))
	for i in levels.size():
		var j := i*7
		if walls[j]<341 or walls[j]>446 or walls[j+1]<589 or walls[j+1]>695:
			continue
		var a := _to_frame(Vector2(walls[j],walls[j+1]))
		var b := _to_frame(Vector2(walls[j+2],walls[j+3]))
		var bounds := Rect2(-23,-26,62,81) if a.y<60 else Rect2(-21,65,7,18)
		if bounds.has_point(a) and bounds.has_point(b):
			ids.append(i)
			strips.append([b,a,levels[i]-level,walls[j+4]])
	if strips.size()!=82:
		push_warning("Former institute footprint changed. Keeping the map fronts.")
		strips.clear()
		return
	ids.reverse()
	for i in ids:
		levels.remove_at(i)
		for j in 7:
			walls.remove_at(i*7)

func build(world) -> void:
	W = world
	name = "Juventud"
	W.add_child(self)
	if strips.is_empty():
		set_process(false)
		return
	var pane := StandardMaterial3D.new()
	pane.albedo_color = Parts.col(0x304550)
	pane.emission_enabled = true
	pane.emission = Parts.col(0xffcd85)
	_mats["ci"] = pane
	for row in strips:
		_front(row[0],row[1],row[2],row[3])
	_roofs()
	_yard()
	_commit()
	leaves = Node3D.new()
	add_child(leaves)
	var y := ground(DOOR.x,DOOR.y)+0.04
	face(Vector2(35.03,28.85),Vector2(35.03,25.85),y)
	for i in 2:
		var x := 0.18+i*1.33
		box(x,0,0.13,1.31,2.52,0.06,RED)
		box(x+0.08,0.48,0.2,1.15,1.89,0.025,"vidrio")
		box(x+0.09,1.12,0.235,1.13,0.079,0.04,RED)
	_commit_merged(leaves)
	home()
	dentro = Sala.new()
	dentro.build(W,spot(DOOR.x,DOOR.y),U.normalized())
	_process(0)

func _process(_dt: float) -> void:
	var g = W.get_parent()
	if dentro==null or g==null or g.get("clock")==null:
		return
	var on: bool = golismeo() or (g.clock>=16 and g.clock<22)
	if on!=dentro.open or leaves.visible==on:
		leaves.visible = not on
		dentro.open = on
		_mats["ci"].emission_energy_multiplier = 0.19 if on else 0.0

func _front(a: Vector2,b: Vector2,y: float,h: float) -> void:
	var w := face(a,b,y)
	var entry := absf(a.x-35.02)<0.05 and absf(a.y-32.08)<0.06
	quad(Vector3(0,-3,0),Vector3(w,-3,0),Vector3(w,h,0),Vector3(0,h,0),"white",Vector3.BACK)
	box(0.005,-2,-0.032,w-0.01,2.5,0.084,"granite")
	box(0.01,h-0.23,-0.085,w-0.02,0.21,0.24,STONE_GREY)
	if entry:
		_entrance(w,ground(DOOR.x,DOOR.y)-y+0.04,h)
		return
	if w<2.15:
		return
	var count := maxi(1,roundi(w/3.25))
	var step := w/count
	for floor_i in (2 if h>6 else 1):
		for i in count:
			var x := step*(i+0.5)
			var bottom := 1.18+floor_i*3.69
			var width := minf(2.38,step*0.68)
			if floor_i==0 and w>18 and i==1:
				box(x-0.96,-0.44,0.066,1.92,3.26,0.06,RED)
				for s in [-1,1]:
					box(x+0.47*s-0.39,1.16,0.138,0.78,1.53,0.05,"vidrio")
				continue
			_pane(x,bottom,width,0.24+0.14*((i*3+floor_i)%4))
	home()

func _pane(x: float,y: float,w: float,blind: float) -> void:
	box(x-w/2,y,0.012,w,1.84,0.06,RAIL)
	box(x-w/2+0.06,y+0.072,0.084,w-0.12,1.7,0.028,"vidrio")
	box(x-0.036,y+0.038,0.124,0.072,1.74,0.035,STONE_GREY)
	box(x-w/2-0.068,y-0.08,-0.012,w+0.136,0.087,0.24,STONE_GREY)
	box(x-w/2+0.02,y+1.86-blind,0.168,w-0.04,blind,0.048,0xcac9be)

func _entrance(w: float,y: float,h: float) -> void:
	var x := w/2
	tri(Vector3(0,h,0),Vector3(w,h,0),Vector3(x,h+1.49,0),"white",Vector3.BACK)
	for s in [-1,1]:
		bar(Vector3(x,h+1.5,0.04),Vector3(x+s*x,h,0.04),0.11,0.16,0xc0ad98)
		_pane(x+s*3.14,y+1.09,1.96,0.44)
		box(x+s*1.46-0.09,y-0.2,0.018,0.18,2.97,0.25,RED)
		box(x+s*0.29-0.12,h+0.33,0.055,0.24,0.53,0.04,RAIL)
	box(x-1.36,y-0.1,0.045,2.72,2.76,0.06,"ci")
	for i in [-1,1]:
		var px: float = x+i*0.68
		box(px-0.661,y+0.02,0.086,1.322,0.33,0.037,RED)
		box(px-0.649,y+1.11,0.105,1.298,0.085,0.018,0xd1bb93)
		box(x+i*0.16-0.03,y+0.81,0.142,0.06,0.59,0.06,0xe2d6af)
	box(x-0.04,y,0.09,0.08,2.58,0.035,RAIL)
	box(x-1.95,y+2.67,-0.1,3.9,0.14,1.31,STONE_GREY)
	box(x-2.31,y+2.93,0.022,4.62,0.66,0.082,BLUE)
	_sign("CENTRO DE INFORMACIÓN JUVENIL",Vector3(x,y+3.26,0.12),56,0xfff9df,0.00385)
	box(x+1.69,y+1.54,0.06,0.39,0.55,0.07,BLUE)
	_sign("i",Vector3(x+1.89,y+1.82,0.15),62,0xffffff,0.006)
	home()

func _roofs() -> void:
	home()
	# Long tiled ridges along the two classroom blocks.
	_xf = Transform3D(Basis(Vector3.UP,PI/2),Vector3.ZERO)
	_hip(7.5,21.5,-11.6,32.2,-8.44-level,2.09,0.39,30)
	_hip(-52.3,-42.4,-15.5,19.5,-9.55-level,1.76,0.29,24)
	home()
	for i in 11:
		var tr := Transform3D(Basis(Vector3.RIGHT,0.32),Vector3(-7+i*1.51,-8.44-level,50.2))
		tbox(tr.scaled_local(Vector3(1.47,0.11,2.29)),0x3f5064)
		tbox(tr.translated_local(Vector3(0,0.066,0)).scaled_local(Vector3(1.39,0.04,2.15)),0x273446)

func _yard() -> void:
	var court := PackedVector2Array()
	for q in [Vector2(-22,-29),Vector2(26,-29),Vector2(40,-18),Vector2(48,7),Vector2(48,83),Vector2(-22,83)]:
		court.append(spot(q.x,q.y))
	_no_furniture(court)
	_lay_map(court,0.036,"hormigon")
	# The avenue's baked pavement ends several metres short of the school wall.
	_lay_map(PackedVector2Array([spot(48,7),spot(52.4,7),spot(53.3,36),spot(54.1,83),spot(48,83)]),0.052,"acera")
	_lay_map(PackedVector2Array([spot(48,24.65),spot(53.42,24.34),spot(53.58,30.36),spot(48,30.05)]),0.075,"hormigon")
	# Fill both slopes behind the white gable, over the front projection.
	var eaves := -13.03-level
	for s in [-1,1]:
		var z: float = GATE.y+s*4.74
		roof([Vector3(35.065,eaves,z),Vector3(35.065,eaves+1.49,GATE.y),Vector3(31.96,eaves+1.49,GATE.y),Vector3(31.96,eaves,z)])
	tri(Vector3(31.96,eaves,32.09),Vector3(31.96,eaves,22.61),Vector3(31.96,eaves+1.49,GATE.y),"white",Vector3.LEFT)
	var fence := [Vector2(48,24.3),Vector2(48,7),Vector2(40,-18),Vector2(26,-29),Vector2(-22,-29),Vector2(-23,83),Vector2(48,83),Vector2(48,30.4)]
	for i in range(1,fence.size()):
		_rail(fence[i-1],fence[i])
	for z in [24.29,30.41]:
		var y := ground(48,z)
		box(47.66,y-0.22,z-0.34,0.68,2.97,0.68,"brick")
		box(47.59,y+2.72,z-0.41,0.82,0.137,0.82,STONE_GREY)
		solid(Vector3(48,y+1.3,z),Vector3(0.68,2.88,0.68))
		box(45.03,y+0.061,z-0.083,2.62,2.22,0.166,0x263839)
		solid(Vector3(46.34,y+1.1,z),Vector3(2.62,2.22,0.166))
		for i in 10:
			box(45.125+i*0.26,y+0.105,z-0.104,0.063,2.119,0.208,0x394b48)
	face(Vector2(48,33.6),Vector2(48,31),ground(48,32.3))
	box(0,1.05,0.17,2.6,1.41,0.081,BLUE)
	box(0.04,1.36,0.255,2.52,1.061,0.029,0xfff8eb)
	_sign("INFORMACIÓN",Vector3(1.3,2.07,0.303),55,BLUE,0.00485)
	_sign("JUVENIL",Vector3(1.3,1.67,0.303),64,BLUE,0.0055)
	_sign("LA MANCHA",Vector3(1.3,1.20,0.29),42,0xffffff,0.0041)
	home()
	for xz in [[43,15],[44,21],[41,36],[44,45],[40,56],[43,67],[41,77],[29,68],[30,78],[28,49],[-16,-26],[-5,-26],[8,-27],[19,-27],[36,-19],[-14,20],[-16,29]]:
		_tree(xz[0],xz[1])
	_pitch()

func _rail(a: Vector2,b: Vector2) -> void:
	var count := ceili(a.distance_to(b)/3.35)
	for i in count:
		var p := a.lerp(b,float(i)/count)
		var q := a.lerp(b,float(i+1)/count)
		var y := ground(p.x,p.y)
		var w := face(p,q,y)
		box(0,-0.52,-0.128,w,1.25,0.256,"white")
		box(0,0.733,-0.153,w,0.068,0.306,STONE_GREY)
		box(0.017,0.801,-0.065,0.13,1.71,0.13,RAIL)
		for h in [0.85,2.24]:
			box(0,h,-0.038,w,0.057,0.076,RAIL)
		for k in range(1,13):
			box(w*k/13.0,0.86,-0.022,0.039,1.53,0.044,RED)
	home()
	var p3 := Vector3(a.x,ground(a.x,a.y),a.y)
	var q3 := Vector3(b.x,ground(b.x,b.y),b.y)
	solid((p3+q3)/2+Vector3.UP,Vector3(a.distance_to(b),3.1+absf(p3.y-q3.y),0.27),-(b-a).angle())

func _tree(x: float,z: float) -> void:
	var p := Vector3(x,ground(x,z),z)
	var k := 1.23+0.09*fposmod(x+z,5)
	drum(p,0.26,0.17,k*2.7,0x6a503b,9)
	for i in 5:
		var v := Vector3(cos(i*2.23),0,sin(i*2.23))
		var mid := p+(v*1.27+Vector3.UP*(3.94+0.36*i))*k
		bar(p+Vector3.UP*2.6,mid,0.137,0.148,0x574536)
		ball(mid,k*1.87,[0x506739,0x68833e,0x789244,0x598343,0x839951][i],0.88,9,5)
	solid(p+Vector3.UP*1.5,Vector3(0.46,3.2,0.46))

func _paint(x: float,z: float,w: float,d: float,lift: float,col: int) -> void:
	_lay_map(PackedVector2Array([spot(x,z),spot(x+w,z),spot(x+w,z+d),spot(x,z+d)]),lift,col)

func _pitch() -> void:
	_paint(-11,55,30,27,0.065,0x83958e)
	for x in [-9,17,4]:
		_paint(x,56,0.11,25,0.092,0xeee7d2)
	for z in [56,81]:
		_paint(-9.1,z,26.35,0.107,0.092,0xeee7d2)
	for x in [-9,17]:
		var s := 1 if x<0 else -1
		var y := ground(x,68.5)+0.1
		for z in [66.8,70.2]:
			box(x-0.05,y-0.21,z-0.05,0.1,2.32,0.1,0xfffaf0)
			solid(Vector3(x,y+1,z),Vector3(0.12,2.24,0.12))
			for j in 4:
				box(x-0.054,y+0.1+0.55*j,z-0.055,0.108,0.26,0.11,RED)
		box(x-0.055,y+2.115,66.74,0.11,0.1,3.52,0xfffaf0)
		_paint(x if s==1 else x-4.9,64.5,4.9,0.11,0.094,0xeee7d2)
		_paint(x if s==1 else x-4.9,72.5,4.9,0.11,0.094,0xeee7d2)
		_paint(x+4.9*s,64.5,0.11,8.11,0.095,0xeee7d2)

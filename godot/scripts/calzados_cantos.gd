extends "res://scripts/moda_local.gd"
## Calzados Cantos, acm_28. The measured entrance is recessed between two
## windows. Arcos 26 and MaxiPrecio on the opposite side are separate sets.
const Stock = preload("res://scripts/cantos_muestrario.gd")
const A := Vector2(97.63,237.06)
const B := Vector2(95.08,229.94)
const CENTER := 3.94
const DEPTH := 1.12
const HALF_ENTRY := 1.10
const INSIDE := Vector2(2150,1850)
const FRAME := 0x694839
const FASCIA := 0x724e39
const STONE_BASE := 0xecdabe
const LETTER := 0xffefd2

# The town outline is simplified, one edge covering several fronts.
# Only notch it if both ends of our doorway are on that same edge.
static func recess(outlines: Array) -> void:
	var axis := A.direction_to(B)
	var normal := Vector2(-axis.y,axis.x)
	var mid := A+axis*CENTER
	for i in outlines.size():
		var ring: PackedVector2Array = outlines[i]
		var j := ring.find(Vector2(97.68,237.05))
		if j<0:
			continue
		var a := ring[j]
		var b := ring[(j+1)%ring.size()]
		var left := mid-axis*HALF_ENTRY
		var right := mid+axis*HALF_ENTRY
		if Geometry2D.get_closest_point_to_segment(left,a,b).distance_to(left)>0.1 or Geometry2D.get_closest_point_to_segment(right,a,b).distance_to(right)>0.1:
			continue
		for p in [right,right-normal*DEPTH,left-normal*DEPTH,left]:
			ring.insert(j+1,p)
		outlines[i] = ring
		return

func build_shop(world) -> void:
	W = world
	id = "cantos"
	parcel = "acm_28"
	name = "CalzadosCantos"
	W.add_child(self)
	var axis := A.direction_to(B)
	var normal := Vector2(-axis.y,axis.x)
	var mid := A+axis*CENTER
	door = mid-normal*DEPTH
	var y := MapData.foot(mid+normal*0.15)
	face(mid,mid+axis,y)
	MapData.decks.append({"o":mid,"r2":4.0,"top":y,"poly":PackedVector2Array([
		mid-axis*HALF_ENTRY+normal*0.04,mid+axis*HALF_ENTRY+normal*0.04,
		door+axis*HALF_ENTRY,door-axis*HALF_ENTRY])})
	display = Node3D.new()
	shutter = Node3D.new()
	add_child(display)
	add_child(shutter)
	display.visible = false
	_emitter("window",0x223039,0xb7bd9e)
	_emitter("strip",0xcebea2,0xffe6b2)
	_emitter("sign",FASCIA,0xb66d3a)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.39,0.65,0.78,0.14)
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	_mats["pane"] = glass
	# The caps over the two rows of warehouse blinds above the fascia.
	for h in [3.39,5.52]:
		box(-0.2,h-4.97-y,0.23,0.084,1.27,0.139,0x513429)
	var lintel := -4.97+2.79-y
	box(-3.49,2.34,-0.36,6.65,lintel-2.31,0.418,"sign")
	_sign("C A L Z A D O S    C A N T O S",Vector3(-0.16,(2.34+lintel)*0.5,0.075),72,LETTER,0.0044)
	box(-3.53,lintel,0.016,6.73,0.045,0.143,FRAME)
	box(-3.56,2.64,0.02,0.14,0.26,0.12,0xdac6a3)
	box(3.20,2.4,0.01,0.2,0.24,0.075,0xb24833)
	box(3.22,2.51,0.087,0.16,0.032,0.008,LETTER)
	_window(-3.48,-HALF_ENTRY,0)
	_window(HALF_ENTRY,3.16,1)
	_vestibule()
	_commit()
	# The real doors are at the back. A roller shutter covers them after hours.
	for j in 23:
		box(-1.04,j*0.101,-DEPTH+0.12,2.08,0.098,0.034,0x8e8279 if j%2 else 0x998e84)
	box(-1.04,0,-DEPTH+0.154,2.08,0.064,0.03,FRAME)
	_commit_merged(shutter)
	_lamp(-1.6,2.13,3.35)
	_lamp(1.48,2.13,3.35)
	home()
	dentro = Room.new()
	dentro.build(W,id,INSIDE,door,normal,0x743c32,0xffdb96)
	refresh()

func _vestibule() -> void:
	box(-HALF_ENTRY,-0.09,-DEPTH,2*HALF_ENTRY,0.09,DEPTH+0.045,0xcbab88)
	for i in 6:
		box(-1.1+i*0.44,0,-DEPTH,0.009,0.003,DEPTH,0x947f6d)
	for i in 4:
		box(-1.1,0,-i*DEPTH/3,2.2,0.003,0.009,0x947f6d)
	box(-1.1,2.30,-1.23,2.2,0.065,1.29,FRAME)
	box(-0.45,2.275,-0.67,0.9,0.025,0.19,"strip")
	box(-1.11,0,-DEPTH-0.09,2.22,2.32,0.095,FRAME)
	for side in [-1,1]:
		var x: float = side*0.52
		box(x-0.46,0.25,-DEPTH+0.009,0.92,1.96,0.027,"window")
		box(x-0.46,0.25,-DEPTH+0.038,0.92,1.96,0.016,"pane")
		box(side*0.085-0.016,0.95,-DEPTH+0.053,0.032,0.49,0.065,0xe2bc75)
		box(side*1.065-0.042,0,-DEPTH,0.084,2.32,0.085,FRAME)
	box(0.24,1.17,-DEPTH+0.059,0.37,0.28,0.015,LETTER)
	_text("10–14   17–21",Vector3(0.425,1.31,-DEPTH+0.082),40,FRAME,0.00115)

func _window(a: float,b: float,bay: int) -> void:
	var w := b-a
	var inner := b if bay==0 else a
	var outer := a if bay==0 else b
	box(a,-0.23,-1.34,w,0.66,1.40,STONE_BASE)
	box(a,0.43,-1.34,w,0.06,1.40,FRAME)
	box(a,0.46,-1.34,w,1.9,0.07,0x443329)
	box(minf(outer,outer-0.045),0.46,-1.32,0.06,1.90,1.35,FASCIA)
	box(a,2.26,-1.3,w,0.08,1.36,FRAME)
	box(a+0.12,2.235,-0.52,w-0.24,0.025,0.16,"strip")
	box(a,0.49,0.005,w,1.77,0.018,"pane")
	box(inner-0.009,0.49,-1.21,0.018,1.77,1.23,"pane")
	for x in [a,b]:
		box(x-0.022,0.46,-0.025,0.044,1.8,0.078,FRAME)
	if bay==1:
		for i in 6:
			box(a+0.09,0.059+0.054*i,0.065,0.83,0.024,0.025,0x99897c)
	# Slim cylindrical stands at the outer ends, as in the older shopfront.
	var stand := outer+(0.212 if bay==0 else -0.212)
	drum(Vector3(stand,0.46,-0.325),0.143,0.143,1.76,0xe7d9be,12)
	for k in 5:
		var h := 0.47+0.35*k
		drum(Vector3(stand,h,-0.325),0.181,0.181,0.028,0x557090,12)
		Stock.shoe(self,Vector3(stand,h+0.03,-0.15),1+5*((k+bay)%3),0.0,0.92)
	for row in 4:
		var y := 0.46+row*0.447
		var z := -0.80 if row else -0.35
		if row:
			box(a+0.04,y-0.044,z-0.34,w-0.08,0.044,0.68,0xbe9565)
		for j in 4:
			var x := a+(j+0.5)*w/4
			if row==0 and absf(x-stand)<0.4:
				continue
			Stock.shoe(self,Vector3(x,y,z),row*3+j+bay*6,0.49 if j%2 else -0.47,1.13)
	# Return displays visible as you walk between the two glass cases.
	for i in 3:
		var x := inner+(-0.2 if bay==0 else 0.2)
		box(x-0.15,0.46,-1.22+i*0.29,0.30,0.46-i*0.12,0.27,0xd1a37c)
		Stock.shoe(self,Vector3(x,0.92-i*0.12,-1.09+i*0.29),i+bay*5,1.45,0.92)

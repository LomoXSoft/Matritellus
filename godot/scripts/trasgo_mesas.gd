extends "res://scripts/parcela.gd"
## Dining furniture, common to the terrace and the off-map room.
const IRONWORK := 0x242936
const SLATE := 0x344452
const LINEN := 0xfff4db
const HONEY := 0xb57741
const WINE := 0x8c3640
const LEAF := 0x437451
var service := preload("res://scripts/trasgo_servicio.gd").new()
var chairs: Array[Vector2] = []
var tables: Array[Vector2] = []

func table_for(p: Vector2) -> int:
	for i in chairs.size():
		if chairs[i].distance_squared_to(p)<0.12:
			return i
	return -1

func _dining_table(x: float,z: float,inside: bool) -> void:
	var w := 0.59 if inside else 0.46
	var leg := HONEY if inside else IRONWORK
	var tw := w*2
	var depth := 0.98 if inside else 0.87
	solid(Vector3(x,0.42,z),Vector3(tw,0.84,depth))
	box(x-w,0.769,z-depth/2,tw,0.065,depth,leg)
	box(x-w+0.006,0.837,z-depth/2+0.006,tw-0.012,0.018,depth-0.012,LINEN if inside else 0xced3d3)
	if inside:
		box(x-0.19,0.858,z-0.502,0.38,0.012,1.004,WINE)
		for s in [-1,1]:
			box(x-0.19,0.56,z+s*0.501-0.008,0.38,0.296,0.016,WINE)
			drum(Vector3(x+s*0.329,0.86,z-0.22),0.047,0.057,0.12,0xacc7c7,8)
		drum(Vector3(x,0.876,z-0.27),0.054,0.042,0.154,HONEY,9)
		for i in 3:
			ball(Vector3(x+0.042*(i-1),1.043+i*0.024,z-0.27),0.058,LEAF,1.26,7,4)
	else:
		drum(Vector3(x,0.02,z),0.252,0.22,0.042,leg,10)
		drum(Vector3(x,0.065,z),0.048,0.048,0.709,leg,8)
	for s in [-1,1]:
		var cx: float = x+s*(w+0.409)
		for q in [-1,1]:
			if inside:
				box(x+s*0.49-0.038,0,z+q*0.401-0.038,0.076,0.78,0.076,leg)
			for k in [-1,1]:
				bar(Vector3(cx+0.221*k,0,z+q*0.237),Vector3(cx+0.161*k,0.44,z+q*0.182),0.041,0.041,leg)
			bar(Vector3(cx+s*0.201,0.46,z+q*0.225),Vector3(cx+s*0.468,0.953,z+q*0.225),0.045,0.045,leg)
		box(cx-0.246,0.421,z-0.263,0.492,0.078,0.526,leg)
		for k in 4:
			box(cx+s*(0.383+k*0.029)-0.02,0.701+0.064*k,z-0.246,0.04,0.05,0.492,leg)
		if inside:
			box(cx-0.22,0.505,z-0.239,0.44,0.043,0.478,WINE)
		solid(Vector3(cx,0.298,z),Vector3(0.424,0.596,0.448))
		seat(cx,0.542 if inside else 0.495,z,0.23,Vector3(-s,0,0))
		chairs.append(spot(cx,z))
		tables.append(Vector2(x+s*0.241,z+0.086))

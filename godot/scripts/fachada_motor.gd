extends "res://scripts/obra.gd"
## Mounted on the existing glazed bays. Coordinates are relative to the
## pedestrian door so the original repair lanes and shared mural stay intact.
const INK := 0x222936
const WHITE := 0xf6f3eb
var sign: Label3D
var shutters := Node3D.new()
var lamps := Node3D.new()

func build(world,point: Vector2,axis: Vector2,key: String,row: Array) -> void:
	W = world
	name = "Ventas_"+key
	W.add_child(self)
	level = MapData.foot(point+Vector2(-axis.y,axis.x)*0.45)
	transform = Transform3D(Basis(Vector3.UP,atan2(-axis.y,axis.x)),Vector3(point.x,level,point.y))
	var paint: int = row[1]
	var white := key in ["motor","valdeacero","agro"]
	var text := WHITE if white else INK
	var width := 1.7
	var height := 2.85
	var board := 3.8
	var end := 0.0
	match key:
		"motor","renol":
			var half := 5.2 if key=="motor" else 11.16
			var h := 7.65 if key=="motor" else 5.62
			var top := 4.12 if key=="motor" else 5.12
			width = 2.15
			board = half*1.72
			height = top-0.64
			end = half
			box(-half,-0.23,0.10,half*2,h+0.25,0.12,WHITE if key=="motor" else 0x90979b)
			for i in range(-int(half),int(half)+1):
				box(i,h-1.6,0.225,0.021,1.56,0.024,0xb7bdbe)
			if key=="motor":
				for i in 6:
					box(-4.84+i*1.62,4.43,0.24,1.56,2.4,0.05,0x557183)
					box(-4.84+i*1.62,5.98,0.291,1.56,0.46,0.01,0x7892a6)
			else:
				for i in 83:
					box(-11+i*0.268,3.54,0.225,0.038,1.98,0.027,0x747c82)
			for side in [-1,1]:
				var span := half-1.43
				var n := 2 if key=="motor" else 4
				for i in n:
					var centre: float = side*(1.15+span*(i+0.5)/n)
					var w := span/n-0.084
					box(centre-w/2,0.18,0.245,w,2.82,0.075,0x284456)
					box(centre-w/2,1.29,0.321,w,1.68,0.018,0x537488)
					box(centre-w/2,2.35,0.341,w,0.59,0.012,0x7d99a8)
					box(centre-w/2,1.14,0.343,w,0.087,0.02,paint)
					box(centre-w/2,1.035,0.343,w,0.045,0.02,WHITE)
			box(-half,3.02,0.21,half*2,0.16,0.43,INK)
			box(-half,h-0.1,0.22,half*2,0.15,0.25,INK)
		"agro":
			height = 4.35
			board = 10.1
			width = 3.8
			box(-14.6,4.86,0.16,29.24,0.26,0.49,paint)
			box(-5.3,3.62,0.12,10.6,0.13,0.62,INK)
			for sx in [-1,1]:
				box(sx*2.15-0.1,-0.12,0.22,0.2,3.76,0.24,paint)
				box(sx*2.15-0.11,0,0.22,0.22,1.12,0.28,0xffbb27)
		"valdeacero":
			# Narrow workshop. A service hatch beside the main shutter.
			width = 0.86
			board = 1.08
			height = 2.61
		"xandro":
			board = 3.6
			height = 3.1
		"errejota":
			width = 1.21
			board = 2.84
	var hh := 0.48 if board<4 else 0.88
	var base := 1.08 if key=="valdeacero" else 0.0
	var dh := minf(3.13,height-hh*0.5-0.03)
	box(-board*0.5,height-hh/2,0.36,board,hh,0.14,paint)
	var caption: String = "OCASIÓN" if key=="valdeacero" else String(row[0]).to_upper()
	sign = _text(caption,Vector3(0,height,0.512),100,text,minf(hh*0.008,board/(caption.length()*75.0)))
	sign.double_sided = false
	sign.visibility_range_end = 115
	box(-width/2-0.066,base-0.05,0.258,width+0.132,dh-base+0.05,0.147,INK)
	box(-width/2,base+0.07,0.411,width,dh-base-0.19,0.03,0x28465b)
	box(-width/2,base+(dh-base)*0.63,0.443,width,(dh-base)*0.22,0.018,0x637e90)
	box(-width/2,base+0.44,0.464,width,0.08,0.018,paint)
	if base==0:
		box(-0.035,0,0.47,0.07,dh,0.05,INK)
		for s in [-1,1]:
			box(s*0.125-0.02,0.9,0.526,0.04,0.68,0.04,0xd4dce1)
	else:
		box(-0.52,base,0.25,1.04,0.08,0.45,INK)
	_commit()
	add_child(shutters)
	box(-width/2,base,0.54,width,dh-base,0.035,0x565e67)
	for i in int((dh-base)/0.147):
		box(-width/2,base+i*0.147,0.577,width,0.024,0.015,0x363e48)
	_commit_merged(shutters)
	add_child(lamps)
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(0xffedb5)
	_mats["lamp"] = _glow(m,1.8)
	box(-width/2,dh-0.052,0.56,width,0.046,0.07,"lamp")
	if end>0:
		for side in [-1,1]:
			box(1.14 if side>0 else -end+0.27,2.92,0.36,end-1.41,0.045,0.043,"lamp")
	_commit_merged(lamps)

func power(on: bool) -> void:
	shutters.visible = not on
	lamps.visible = on
	sign.shaded = not on

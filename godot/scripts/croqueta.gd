extends "res://scripts/perro_dorado.gd"
## Croqueta, Gachitas' elderly golden. The companion rig is shared with the
## round original. Only the fur, head and proportions are specific to her.
const GOLD := 0xb47c49
const WHEAT := 0xc28b58
const CREAM := 0xefdbbd
const SILVER := 0xe5d6c6
enum { COAT, MASK, BIB, EAR_FUR, PLUME }
var _paint: StandardMaterial3D

# Elliptical sections from back to front (or bottom to top for hanging fur).
# Each section has longitudinal position, centre offset and the two radii.
# Shift the ridges between sections for flowing waves without separate hairs.
func _coat(parent: Node3D, rows: Array, colour: int, centre := Vector3.ZERO,
		upright := false, waves := 0, sides := 20, area := COAT) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := Parts.col(colour)
	for i in rows.size():
		var r: Array = rows[i]
		var t := float(i)/(rows.size()-1)
		for j in sides:
			var a := TAU*j/sides
			var wave := 0.0
			if waves>0:
				wave = sin(t*PI)*cos(waves*a+1.5*sin(9*t+2*a)+0.45*sin(13*t))
			var width: float = sin(a)*r[2]*(1.0+0.037*wave)
			var depth: float = cos(a)*r[3]*(1.0+0.042*wave)
			var v := Vector3(width,r[0],r[1]+depth) if upright else Vector3(width,r[1]-depth,r[0])
			var tint := base
			if area==PLUME:
				var fall := maxf(0,cos(a))
				v.y -= 0.108*fall*fall*sin(t*PI)
				tint = base.lerp(Parts.col(0xe4b883),0.21+0.38*fall+0.11*wave)
			elif area==BIB:
				var front := maxf(0,cos(a))
				v.y += (1.0-front)*0.20*pow(1.0-t,1.8)*smoothstep(0.0,0.23,t)
				v.y += wave*0.041*front*(1.0-t)
				v.z += (0.01+0.021*wave)*front*sin(t*PI)
				tint = base.lerp(Parts.col(0xf3dbbb),clampf(0.66*pow(front,3.0)+0.16*wave,0,1))
			elif area==EAR_FUR:
				v.y -= 0.024*wave*pow(1.0-t,3.0)
				v.x += 0.025*sin(t*8)
				tint = base.lerp(Parts.col(0xe4b883),0.21*(1.0-t)+0.095*wave)
			elif area==MASK:
				var patch := Vector2((absf(v.x)-0.141)/0.19,(v.y-0.045)/0.15)
				var around_eye := 1.0-smoothstep(0.55,1.30,patch.length())
				var cheeks := (1.0-smoothstep(-0.15,0.07,v.y))*smoothstep(0.02,0.232,v.z)
				var bridge := (1.0-smoothstep(0.04,0.135,absf(v.x)))*(1.0-smoothstep(0.012,0.165,v.y))
				var white := maxf(cheeks,maxf(around_eye,bridge)*smoothstep(0.07,0.226,v.z))
				tint = base.lerp(Parts.col(SILVER),white)
			elif waves>0:
				tint = base.lerp(Parts.col(CREAM),0.15*(1.0-t)+wave*0.065)
				tint = tint.darkened((1.0-wave)*0.025)
			st.set_color(tint.srgb_to_linear())
			st.add_vertex(v)
			if i>0:
				var lo := (i-1)*sides+j
				var next := (i-1)*sides+(j+1)%sides
				if i>1:
					st.add_index(lo)
					st.add_index(lo+sides)
					st.add_index(next)
				if i<rows.size()-1:
					st.add_index(next)
					st.add_index(lo+sides)
					st.add_index(next+sides)
	st.generate_normals()
	var piece := MeshInstance3D.new()
	piece.mesh = st.commit()
	piece.position = centre
	piece.material_override = _paint
	parent.add_child(piece)
	return piece

func _build_model() -> void:
	name = "Croqueta"
	_paint = Parts.mat(0xffffff).duplicate()
	_paint.vertex_color_use_as_albedo = true
	# Broad barrel, high withers and round haunches.
	_coat(body,[[-0.415,-0.076,0,0],[-0.381,-0.055,0.205,0.288],
		[-0.319,-0.068,0.339,0.463],[-0.238,-0.068,0.423,0.546],
		[-0.134,-0.068,0.469,0.615],[-0.025,-0.061,0.492,0.66],
		[0.077,-0.067,0.482,0.67],[0.173,-0.068,0.447,0.641],
		[0.268,-0.06,0.384,0.571],[0.353,-0.046,0.273,0.445],
		[0.406,0.035,0.141,0.289],[0.431,0.191,0,0]],GOLD,Vector3.ZERO,true,15,64)
	# One scalloped bib. The coat is shorter at the shoulders, with a pale
	# stripe from her chin to the metal tag and long waves below it.
	_coat(body,[[-0.355,0.426,0,0],[-0.321,0.418,0.157,0.105],
		[-0.28,0.418,0.239,0.159],[-0.19,0.412,0.307,0.213],
		[-0.08,0.407,0.354,0.248],[0.001,0.405,0.366,0.256],
		[0.07,0.404,0.357,0.25],[0.138,0.398,0.36,0.253],
		[0.2,0.40,0.34,0.235],[0.32,0.41,0.32,0.233],
		[0.4,0.415,0.27,0.215],[0.51,0.41,0,0]],WHEAT,Vector3.ZERO,true,12,60,BIB)
	for s in [-1,1]:
		for j in 2:
			var leg := Node3D.new()
			leg.position = Vector3(s*0.218,0,0.388 if j==0 else -0.418)
			_coat(leg,[[-0.349,0,0,0],[-0.29,0,0.089,0.089],[-0.187,-0.01,0.094,0.093],
				[-0.06,0,0.114,0.114],[0.085,0,0.142,0.143],[0.16,0,0,0]],WHEAT,Vector3.ZERO,true,0,12)
			_piece(leg,0xe2b782,Vector3(0,-0.307,0.052),Vector3(0.122,0.086,0.176))
			for toe in [-1,0,1]:
				_piece(leg,0xeac292,Vector3(toe*0.065,-0.326,0.158-abs(toe)*0.023),Vector3(0.053,0.058,0.078))
			Parts.merge_under(leg)
			legs.append(leg)
			add_child(leg)
	# Collar tucked under the ears, dipping towards the tag below the chin.
	var collar := Parts.part("ring_thin",0xe1dacb,Vector3(0,0.131,0.422),Vector3(0.388,0.145,0.332))
	collar.rotation.x = 0.49
	body.add_child(collar)
	var clasp := Vector3(0,-0.033,0.693)
	var loop := Parts.part("ring_thin",0xa2a19d,clasp,Vector3.ONE*0.025)
	loop.rotation.z = PI/2
	body.add_child(loop)
	var medallion := clasp+Vector3(0,-0.074,0.004)
	var tag := Parts.part("cyl",0xbfc6c9,medallion,Vector3(0.061,0.018,0.061))
	tag.rotation.x = PI/2
	body.add_child(tag)
	_piece(body,0x69757c,medallion+Vector3(0,-0.011,0.011),Vector3(0.019,0.015,0.006))
	for i in [-1,0,1]:
		_piece(body,0x69757c,medallion+Vector3(0.023*i,0.018-0.008*abs(i),0.012),Vector3(0.008,0.01,0.005))
	Parts.merge_under(body)
	body.add_child(head)
	head.position = Vector3(0,0.409,0.43)
	_face()
	Parts.merge_under(head)
	body.add_child(tail)
	tail.position = Vector3(0,0.097,-0.61)
	_coat(tail,[[-0.715,0.124,0,0],[-0.615,0.112,0.046,0.066],
		[-0.497,0.104,0.077,0.103],[-0.367,0.075,0.095,0.126],
		[-0.266,0.044,0.105,0.128],[-0.143,0.022,0.098,0.129],
		[-0.053,0.007,0.092,0.109],[0.024,0,0,0]],
		GOLD,Vector3.ZERO,false,6,24,PLUME)

func pose_at(dt: float, pace: float, cooking: bool) -> void:
	super.pose_at(dt,pace,cooking)
	# Keep her gaze level as the forequarters rise when she sits.
	head.rotation.x += 0.34*sin(PI*pose)+0.10-0.09*pose

func _face() -> void:
	_coat(head,[[-0.289,0.026,0,0],[-0.25,0.02,0.174,0.161],[-0.165,0.011,0.276,0.249],
		[-0.056,0.006,0.332,0.297],[0.021,0,0.336,0.304],[0.104,-0.002,0.317,0.287],
		[0.158,-0.009,0.294,0.26],[0.20,-0.014,0.267,0.23],[0.24,-0.021,0.232,0.188],
		[0.27,-0.027,0.19,0.15],[0.294,-0.035,0.13,0.115],[0.312,-0.051,0,0]],
		0xc28c58,Vector3.ZERO,false,0,36,MASK)
	for s in [-1,1]:
		var ear := _coat(head,[[-0.35,0,0,0],[-0.32,0.02,0.06,0.076],
			[-0.265,0.03,0.1,0.126],[-0.193,0.02,0.12,0.163],[-0.09,0,0.124,0.179],
			[0.025,-0.007,0.113,0.166],[0.143,-0.026,0.092,0.14],
			[0.178,-0.048,0.082,0.106],[0.202,-0.061,0,0]],
			0xa86a39,Vector3(s*0.323,0.012,0.005),true,8,32,EAR_FUR)
		ear.rotation.z = s*0.244
		ear.rotation.y = -s*0.14
		# Soft brown eyes, dark lids, little pin-light reflected above the pupil.
		var eye := Node3D.new()
		eye.position = Vector3(s*0.138,0.055,0.259)
		eye.rotation.y = 0.44*s
		head.add_child(eye)
		_piece(eye,0x573629,Vector3(0,0.003,0),Vector3(0.066,0.055,0.027),s*0.05)
		_piece(eye,0x271e1d,Vector3(0,0.001,0.009),Vector3(0.061,0.052,0.031))
		_piece(eye,0x6a402b,Vector3(0,-0.004,0.019),Vector3(0.05,0.046,0.026))
		_piece(eye,0x201b1a,Vector3(-s*0.004,0.003,0.028),Vector3(0.04,0.039,0.021))
		_piece(eye,0xfffcf6,Vector3(-0.017,0.021,0.046),Vector3.ONE*0.0125)
		_piece(eye,0xcfa373,Vector3(0.015,-0.027,0.041),Vector3.ONE*0.006)
		_piece(head,0x895335,Vector3(s*0.171,-0.05,0.255),Vector3.ONE*(0.01 if s<0 else 0.006))
	# Short open jaw, grey chin and just a glimpse of pink inside the lip.
	_piece(head,CREAM,Vector3(0,-0.207,0.286),Vector3(0.134,0.083,0.153))
	_piece(head,0x2d1f20,Vector3(0,-0.180,0.319),Vector3(0.145,0.094,0.128))
	_piece(head,0xcb7878,Vector3(0,-0.225,0.402),Vector3(0.076,0.031,0.043))
	_coat(head,[[0.188,-0.062,0,0],[0.247,-0.081,0.183,0.119],[0.301,-0.084,0.164,0.116],
		[0.352,-0.088,0.151,0.096],[0.409,-0.09,0.138,0.083],[0.46,-0.096,0.119,0.072],
		[0.481,-0.086,0.086,0.047],[0.489,-0.081,0,0]],SILVER)
	for s in [-1,1]:
		_piece(head,SILVER,Vector3(s*0.054,-0.119,0.409),Vector3(0.081,0.065,0.081))
		for pnt in [[0.09,-0.112,0.481],[0.067,-0.135,0.488],[0.105,-0.141,0.466]]:
			_piece(head,0xa78a71,Vector3(s*pnt[0],pnt[1],pnt[2]),Vector3.ONE*0.006)
	_coat(head,[[-0.068,0,0,0],[-0.048,0.012,0.05,0.041],[-0.009,0.011,0.086,0.052],
		[0.023,0.005,0.087,0.052],[0.046,-0.009,0.063,0.036],[0.055,-0.016,0,0]],
		0x694234,Vector3(0,-0.041,0.486),true,0,16)
	for s in [-1,1]:
		_piece(head,0x251d1b,Vector3(s*0.046,-0.052,0.54),Vector3(0.021,0.015,0.008),s*0.39)

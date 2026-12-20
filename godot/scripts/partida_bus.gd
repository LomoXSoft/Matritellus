extends "res://scripts/parcela.gd"
## Fixed double-decker on the left of the taproom. Its rear platform faces
## the gate. Local +X runs down the body and +Z looks into the courtyard.
const BUS_RED := 0x912e20
const BUS_SEAM := 0x712621
const BUS_RIM := 0xd35437
const RUBBER := 0x26232a
const HUB := 0xc3b7a3
const PANE := 0x242830
const BUS_POS := Vector2(2.40,17.42)
const BUS_LEN := 10.02
const BUS_R := 1.24

func _bus_disc(mid: Vector3,r: float,d: float,key: int) -> void:
	var save := _xf
	_xf *= Transform3D(Basis(Vector3.RIGHT,PI/2),mid)
	drum(Vector3.ZERO,r,r,d,key,16)
	_xf = save

func _bus_wheel(x: float,side: int) -> void:
	var c := Vector3(x,0.508,side*1.214)
	_bus_disc(c-Vector3.BACK*0.095,0.524,0.19,RUBBER)
	_bus_disc(c+Vector3.BACK*(side*0.104-0.017),0.315,0.034,HUB)
	_bus_disc(c+Vector3.BACK*(side*0.132-0.018),0.23,0.036,0x776a5d)
	_bus_disc(c+Vector3.BACK*(side*0.154-0.022),0.148,0.044,0xbfb5aa)
	for k in 6:
		var theta := k*TAU/6
		_bus_disc(c+Vector3(cos(theta)*0.185,sin(theta)*0.185,side*0.16-0.013),0.025,0.026,RUBBER)
	for k in 12:
		var a := PI*k/12
		var b := PI*(k+1)/12
		bar(c+Vector3(cos(a)*0.568,sin(a)*0.568,side*0.07),c+Vector3(cos(b)*0.568,sin(b)*0.568,side*0.07),0.076,0.068,BUS_SEAM)

# Loft the two decks independently. The top curves inwards towards a
# narrow cream roof. Short chamfers round off the four corners.
func _skin(first: float,profiles: Array) -> void:
	var prev := PackedVector3Array()
	for profile in profiles:
		var y: float = profile[0]
		var r: float = profile[1]
		var a: float = first+profile[2]
		var b: float = BUS_LEN-profile[2]
		var edge := PackedVector3Array([Vector3(a,y,r-0.16),Vector3(a+0.16,y,r),Vector3(b-0.16,y,r),Vector3(b,y,r-0.16),
			Vector3(b,y,-r+0.16),Vector3(b-0.16,y,-r),Vector3(a+0.16,y,-r),Vector3(a,y,-r+0.16)])
		if not prev.is_empty():
			for j in 8:
				var k := (j+1)%8
				var n := (prev[k]-prev[j]).cross(edge[j]-prev[j]).normalized()
				quad(prev[j],prev[k],edge[k],edge[j],profile[3],n)
		prev = edge
	for i in range(1,7):
		tri(prev[0],prev[i],prev[i+1],profiles[-1][3],Vector3.UP)

func _bus_windows(x: float,y: float,w: float,side: int,upper: bool,glass: bool) -> void:
	var h := 0.891 if upper else 0.828
	var z := side*(1.243 if upper else 1.247)
	var r := 0.093
	# Rounded rubber gaskets around the original openings. Most panes
	# facing the tables are closed off in red, as in the recent photos.
	var colour := PANE if glass else (0x85291b if upper else 0x9e3322)
	for k in 2:
		var d := 0.026*k
		var front := z+side*k*0.013
		var tint := colour if k else (0x5d1d19 if upper else RUBBER)
		var pts := PackedVector3Array()
		for q in 4:
			var corner := Vector3((1 if q==0 or q==3 else -1)*(w/2-r),(1 if q<2 else -1)*(h/2-r),0)
			for j in 3:
				var a := PI/2*(q+j/2.0)
				pts.append(Vector3(x,y,front)+corner+Vector3(cos(a),sin(a),0)*(r-d))
		for j in range(1,pts.size()-1):
			tri(pts[0],pts[j],pts[j+1],tint,Vector3.BACK*side)
	if glass:
		cbox(Vector3(x,y+0.17,z+side*0.033),Vector3(w-0.08,0.029,0.026),BUS_SEAM)
		cbox(Vector3(x-w*0.23,y,z+side*0.032),Vector3(0.021,h-0.09,0.021),0x55463c)
	elif not upper:
		cbox(Vector3(x,y+0.25,z+side*0.033),Vector3(0.53,0.127,0.018),BUS_SEAM)
		cbox(Vector3(x,y-0.25,z+side*0.033),Vector3(w-0.085,0.02,0.021),BUS_RIM)

func _double_decker() -> void:
	var rear := ground(BUS_POS.x,BUS_POS.y)+0.085
	var front := ground(BUS_POS.x,BUS_POS.y-BUS_LEN)+0.085
	_xf = Transform3D(Basis(Vector3.UP,PI/2)*Basis(Vector3.BACK,atan2(front-rear,BUS_LEN)),Vector3(BUS_POS.x,rear,BUS_POS.y))
	_skin(1.46,[[0.23,1.14,0,BUS_SEAM],[0.44,1.24,0,BUS_RED],[2.28,1.24,0,BUS_RED],[2.34,1.228,0,BUS_RIM]])
	_skin(0,[[2.32,1.23,0,BUS_SEAM],[2.55,1.24,0,BUS_RED],[3.92,1.24,0,BUS_RED],
		[4.13,1.205,0.035,BUS_RED],[4.30,1.107,0.145,BUS_RED],[4.385,0.895,0.265,0xcd4630],[4.406,0.75,0.4,0xe6c79e]])
	box(0,0.196,-1.194,9.97,0.151,2.38,BUS_SEAM)
	box(0.093,0.334,-1.11,1.405,0.074,2.246,0x383435)
	box(0.013,0.384,-1.219,1.53,1.968,0.107,BUS_RED)
	box(0.02,0.37,-1.17,0.099,1.987,2.39,BUS_RED)
	box(0.1,2.216,-1.22,1.38,0.144,2.43,BUS_SEAM)
	for i in 4:
		box(0.49+i*0.241,0.38,0.82-i*0.278,0.912-i*0.244,0.19*(i+1),0.29,0x47372e)
		box(0.48+i*0.241,0.56+0.19*i,0.82-i*0.278,0.912-i*0.244,0.025,0.302,0xba8e52)
	for x in [0.19,1.39]:
		drum(Vector3(x,0.361,1.12),0.033,0.033,1.924,0xbca77b,8)
	box(0.408,0.363,1.18,0.039,1.91,0.047,BUS_RED)
	for s in [-1,1]:
		for i in 6:
			_bus_windows(1.048+i*1.579,3.519,1.534,s,true,s<0 or i==0 or i==5)
		for i in 5:
			_bus_windows(2.242+i*1.508,1.69,1.459,s,false,s<0)
		_bus_windows(9.43,1.69,0.732,s,false,true)
		for y in [1.209,2.279,2.938]:
			var start := 0.19 if y>2.2 else 1.51
			box(start,y,1.247*s-0.017,9.668-start,0.031,0.034,BUS_SEAM)
		for x in [2.019,7.91]:
			_bus_wheel(x,s)
		for j in 6:
			cbox(Vector3(2.078+1.384*j,0.546,1.247*s),Vector3(0.018,0.497,0.012),BUS_SEAM)
	# Upper rear glass, number blind, vents, tail lamps and a narrow bumper.
	for i in [-1,1]:
		cbox(Vector3(-0.02,3.51,i*0.523),Vector3(0.048,0.811,0.975),PANE)
		cbox(Vector3(-0.048,3.704,i*0.523),Vector3(0.019,0.03,0.958),BUS_SEAM)
		cbox(Vector3(-0.052,0.805,i*0.954),Vector3(0.095,0.292,0.158),0x5f2321)
		cbox(Vector3(-0.10,0.823,i*0.954),Vector3(0.024,0.151,0.096),0xe25b2c)
	cbox(Vector3(-0.062,0.425,0),Vector3(0.126,0.114,2.34),RUBBER)
	cbox(Vector3(-0.056,1.551,0),Vector3(0.14,1.075,1.595),0x453731)
	for i in 9:
		cbox(Vector3(-0.141,1.125+i*0.101,0),Vector3(0.047,0.037,1.477),0x705048)
	home()
	solid(Vector3(BUS_POS.x,1.976+(front+rear)/2,BUS_POS.y-BUS_LEN/2),Vector3(2.57,4.29,BUS_LEN))
	_commit()

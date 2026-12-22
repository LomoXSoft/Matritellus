extends "res://scripts/parcela.gd"
## Oval gravel refuge between the two carriageways of Juan Carlos I.
## The baked ring runs a little east of the aerial. Keep all posts inside it.
const CENTRE := Vector2(-530.15,171.14)
const EDGE := 0x454846
const WHITE := 0xf6f0dc
const RED := 0xb83c32
const CAP := 0.145
var signs: Array[Vector2] = []
var heads: Array[Vector3] = []
var lamp := StandardMaterial3D.new()

func build(world) -> void:
	W = world
	name = "RotondaTerradas"
	W.add_child(self)
	_frame(CENTRE,Vector2.RIGHT,MapData.height(CENTRE))
	_mats["gravilla"] = W._tmat(0xc3b19c,"asphalt",1.3)
	_mats["pintura"] = W._tmat(0x77727a,"asphalt",3.0)
	_mats["luz"] = lamp
	lamp.emission_enabled = true
	lamp.emission = Color(1.0,0.93,0.77)
	# Paint over the automatic pavement left in the middle of the road.
	_island(Vector2.ZERO,2.65,3.28,"gravilla")
	_island(Vector2(19.2,1.08),2.2,1.08,"acera")
	_mast()
	_median()
	_disc(Vector2(-3.48,1.88),-1.29)
	_disc(Vector2(3.35,-1.89),1.87)
	_disc(Vector2(-1.28,-2.61),-2.95)
	_commit()

func _loop(c: Vector2,half: float,r: float,n: int,s: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for side in [1,-1]:
		var start := -PI/2 if side==1 else PI/2
		for i in n:
			pts.append(c+Vector2(side*half,0)+Vector2.from_angle(start+PI*i/n)*r)
		for j in s:
			pts.append(c+Vector2(side*half*(1.0-2.0*j/s),side*r))
	return pts

func _island(c: Vector2,half: float,r: float,key: String) -> void:
	var n := 12 if r>2 else 6
	var outside := _loop(c,half,r,n,6)
	var inside := _loop(c,half,r-0.245,n,6)
	var apron := _loop(c,half,r+1.6,n,6)
	var paint := _loop(c,half,r+0.18,n,6)
	var gap := _loop(c,half,r+0.065,n,6)
	_lay_map(_world_loop(apron),0.042,"pintura")
	_lay_map(_world_loop(inside),CAP-0.014,key)
	_no_furniture(_world_loop(outside))
	for i in outside.size():
		var j := (i+1)%outside.size()
		var tint := RED if i%2 else WHITE
		var a := outside[i]
		var b := outside[j]
		var normal := Vector3(b.y-a.y,0,a.x-b.x).normalized()
		quad(_at(a,0.01),_at(b,0.01),_at(b,CAP),_at(a,CAP),tint,normal)
		quad(_at(a,CAP),_at(b,CAP),_at(inside[j],CAP),_at(inside[i],CAP),tint,Vector3.UP)
		quad(_at(inside[i],CAP),_at(inside[j],CAP),_at(inside[j],0.1),_at(inside[i],0.1),tint,-normal)
		quad(_at(paint[i],0.058),_at(paint[j],0.058),_at(gap[j],0.058),_at(gap[i],0.058),WHITE,Vector3.UP)

func _world_loop(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts:
		out.append(spot(q.x,q.y))
	return out

func _at(p: Vector2,y: float) -> Vector3:
	return Vector3(p.x,ground(p.x,p.y)+y,p.y)

# Planted refuge between Camino de Consuegra and the avenue.
func _median() -> void:
	var p := PackedVector2Array([Vector2(-545.85,165.66),Vector2(-547.65,162.33),
		Vector2(-549.35,161.61),Vector2(-566.8,161.84),Vector2(-566.8,169.75)])
	_mats["arena"] = W._tmat(0xe4c896,"pavement",1.82)
	_lay_map(p,0.036,"arena")
	_no_furniture(p)
	for x in [-556.34,-550.79]:
		var base := MapData.at(Vector2(x,163.67),0.033)-position
		cbox(base+Vector3.UP*0.192,Vector3(2.28,0.46,1.44),0xc98756)
		cbox(base+Vector3.UP*0.427,Vector3(2.37,0.072,1.51),0xe2bc8e)
		cbox(base+Vector3.UP*0.466,Vector3(2.13,0.024,1.28),0x6a4836)
		solid(base+Vector3.UP*0.22,Vector3(2.32,0.52,1.46))
		# Low red-leaf plums either side of the iron bench.
		for i in 5:
			var a := i*2.4
			var q := base+Vector3(0.73*sin(a),2.13+0.48*(i%2),0.68*cos(a))
			bar(base+Vector3.UP*0.43,q,0.084,0.086,0x553836)
			ball(q,0.881,0x773f4b if i%2 else 0x613144,1.12,8,5)
	var b := MapData.at(Vector2(-553.32,165.29),0.04)-position
	for s in [-1,1]:
		for z in [-0.22,0.22]:
			bar(b+Vector3(s*0.76,-0.071,z),b+Vector3(s*0.76,0.45,z*0.83),0.062,0.056,EDGE)
		bar(b+Vector3(s*0.76,0.42,-0.18),b+Vector3(s*0.76,0.96,-0.31),0.054,0.056,EDGE)
	for j in 4:
		cbox(b+Vector3(0,0.453,-0.19+j*0.13),Vector3(1.86,0.046,0.104),EDGE)
		cbox(b+Vector3(0,0.58+j*0.112,-0.216-j*0.026),Vector3(1.86,0.083,0.045),EDGE)
	solid(b+Vector3.UP*0.31,Vector3(1.83,0.709,0.536))
	seat(b.x,b.y+0.48,b.z,0.79)

func _mast() -> void:
	drum(Vector3.UP*0.055,0.221,0.194,0.175,EDGE,10)
	drum(Vector3.UP*0.22,0.121,0.061,8.52,0x262933,12)
	drum(Vector3.UP*0.36,0.13,0.13,0.96,0x32353e,10)
	solid(Vector3(0,4.36,0),Vector3(0.26,8.72,0.26))
	for i in 4:
		var arm := Basis(Vector3.UP,0.27+i*PI/2)
		bar(Vector3.UP*8.46,arm*Vector3(0,8.77,1.04),0.064,0.056,EDGE)
		_xf = Transform3D(arm*Basis(Vector3.RIGHT,-0.17),arm*Vector3(0,8.78,1.1))
		cbox(Vector3.ZERO,Vector3(0.336,0.109,0.71),EDGE)
		cbox(Vector3.DOWN*0.057,Vector3(0.295,0.043,0.61),"luz")
		heads.append(transform*(_xf*(Vector3.DOWN*0.15)))
		home()
	W.lamp_spots.append(transform * (Vector3.UP * 8.63))

func _disc(p: Vector2,angle: float) -> void:
	var base := _at(p,CAP-0.02)
	signs.append(spot(p.x,p.y))
	solid(base+Vector3.UP*0.64,Vector3(0.13,1.31,0.13))
	_xf = Transform3D(Basis(Vector3.UP,angle),base)
	box(-0.035,-0.04,-0.035,0.07,1.42,0.07,0x869090)
	slab(oval(0,1.15,0.394,0.394,32),0.081,0.038,WHITE)
	slab(oval(0,1.15,0.367,0.367,32),0.094,0,0x1659bd)
	for i in 3:
		var a := i*TAU/3+0.23
		var arc := PackedVector2Array()
		for j in 10:
			arc.append(Vector2(0,1.15)+Vector2.from_angle(a+j*0.143)*0.265)
		for j in range(9,-1,-1):
			arc.append(Vector2(0,1.15)+Vector2.from_angle(a+j*0.143)*0.208)
		slab(arc,0.109,0,WHITE)
		var u := Vector2.from_angle(a+1.29)
		var head := Vector2(0,1.15)+u*0.236
		slab(PackedVector2Array([head-u*0.077,head+u*0.077,head+u.orthogonal()*0.126]),0.11,0,WHITE)
	_xf = _xf.rotated_local(Vector3.UP,PI)
	slab(oval(0,1.15,0.392,0.392,32),-0.039,0,0x979994)
	home()

func set_night(dark: float) -> void:
	lamp.emission_energy_multiplier = dark*1.72

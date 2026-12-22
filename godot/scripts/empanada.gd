extends "res://scripts/vinas_parque.gd"
## La Empanada. The plot is still bare ground in the baked map.
## Local +z runs from the swings towards the street, +x to the right as you enter.
const CENTRE := Vector2(-859.5, -520.0)
const ACROSS := Vector2(-0.18, -0.984)
const DOUBLE := Vector2(-3.0, -1.6)
const PONY := Vector2(-3.35, 2.45)
const PICKETS := [0xd52f31, 0xffc42c, 0x215eb2]
const DARK_GREEN := 0x283a35
const GREEN := 0x17895a
const TIMBER := 0x9b6239
var benches: Array[Vector2] = []

func _material(key) -> Material:
	if key is String and key == "arena":
		if not _mats.has(key):
			_mats[key] = W._tmat(0xe2c69c, "earth", 1.6)
		return _mats[key]
	return super(key)

func build(world) -> void:
	W = world
	name = "La Empanada"
	level = 0.0
	W.add_child(self)
	_frame(CENTRE, ACROSS)
	area = PackedVector2Array([Vector2(-888,-526), Vector2(-884,-531), Vector2(-846,-535),
			Vector2(-835,-528), Vector2(-854,-502)])
	rubber = _wpoly([Vector2(-5.8,-5), Vector2(5.8,-5), Vector2(5.8,5), Vector2(-5.8,5)])
	outline = rubber
	fits = true
	# Walkable layers in descending order, so the first deck hit is the top surface.
	_lay(rubber, L_RUBBER, "caucho")
	_lay(_wpoly([Vector2(-2,5), Vector2(2,5), Vector2(2,23.8), Vector2(-2,19.5)]), 0.065, "adoquin")
	_lay(area, L_PAVE, "arena")
	_enc()
	_fence(Vector2(-5.8,5), Vector2(-1.2,5), false, true)
	_fence(Vector2(1.2,5), Vector2(5.8,5))
	_fence(Vector2(5.8,5), Vector2(5.8,-5))
	_fence(Vector2(5.8,-5), Vector2(-5.8,-5))
	_fence(Vector2(-5.8,-5), Vector2(-5.8,5))
	_rider(PONY, PICKETS[1], PICKETS[0])
	_slide_house(Vector2(2.65,-1.3))
	_sign(Vector2(3.55,9.3))
	home()
	_swing(DOUBLE, PICKETS[0])
	_garden()
	home()
	_commit()
	_finish_park()
	var seats := []
	for dx: float in [-0.6, 0.6]:
		seats.append({"p": _p(DOUBLE.x + dx, DOUBLE.y), "f": fv})
	_prepare_zones([{"name": "empanada", "rubber": rubber, "seats": seats,
			"riders": [{"p": _p(PONY.x, PONY.y), "f": fu}], "gate": [_p(0,6.3), _p(0,4)]}])

func _ground_at(q: Vector2, lift: float) -> Vector3:
	return Vector3(q.x, _g(_p(q.x, q.y)) + lift, q.y)

## One collider per bay, with both rails and the pickets following the slope.
func _fence(a: Vector2, b: Vector2, mesh := false, last_post := false) -> void:
	var count := ceili(a.distance_to(b) / 2.4)
	var step := (b - a) / count
	var axis := fu * step.x + fv * step.y
	var lift := L_PAVE if mesh else L_RUBBER
	var post := 0.055 if mesh else 0.09
	for i in range(count + 1):
		var q := a + step * i
		var base := _ground_at(q, lift)
		if i < count or last_post:
			cbox(base + Vector3.UP * 0.48, Vector3(post,1.08,post), DARK_GREEN)
		if i == count:
			break
		var end := _ground_at(q + step, lift)
		var mid := _p(q.x,q.y) + axis * 0.5
		solid_world(_v3(mid, (base.y + end.y) * 0.5 + 0.45), Vector3(step.length(),1.1,0.12), atan2(-axis.y,axis.x))
		if mesh:
			for j in range(6):
				var up := Vector3.UP * (0.12 + j * 0.16)
				bar(base + up, end + up, 0.018, 0.018, DARK_GREEN)
		else:
			for h: float in [0.16,0.83]:
				bar(base + Vector3.UP * h, end + Vector3.UP * h, 0.076, 0.055, DARK_GREEN)
		var slats := roundi(step.length() / 0.21)
		var width := 0.016 if mesh else step.length() / slats - 0.045
		var size := Vector3(width,0.87,0.016 if mesh else 0.05)
		if absf(step.y) > 0.0:
			size = Vector3(size.z,size.y,size.x)
		for j in range(slats):
			var p := base.lerp(end, (j + 0.5) / slats)
			cbox(p + Vector3.UP * 0.52, size, DARK_GREEN if mesh else PICKETS[(i * slats + j) % 3])

func _slide_house(c: Vector2) -> void:
	var o := _ground_at(c, L_RUBBER)
	var top := o + Vector3.UP * 2.52
	var corners := [Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(1,0,1),Vector3(-1,0,1)]
	for i in range(4):
		var d: Vector3 = corners[i]
		cbox(o + d * 0.66 + Vector3.UP * 1.2, Vector3(0.13,2.7,0.13), TIMBER)
		roof([top + d, top + corners[(i+1)%4], top + Vector3.UP * 0.63], GREEN)
	cbox(top,Vector3(2,0.12,2),GREEN)
	ball(top + Vector3.UP * 0.63,0.105,PICKETS[1])
	cbox(o + Vector3.UP * 1.14, Vector3(1.48,0.14,1.48), PICKETS[0])
	for side: float in [-1,1]:
		for i in range(5):
			cbox(o + Vector3(side * 0.66,1.53,(i-2)*0.22), Vector3(0.07,0.66,0.12), PICKETS[1])
		cbox(o + Vector3(side * 0.66,1.9,0), Vector3(0.12,0.1,1.35), PICKETS[2])
		bar(o + Vector3(side*0.46,1.24,-0.7),o + Vector3(side*0.46,-0.08,-1.48),0.08,0.08,GREEN)
	for j in range(4):
		cbox(o + Vector3(0,0.2+j*0.27,-1.35+j*0.16),Vector3(0.9,0.08,0.22),PICKETS[1])
	var start := o + Vector3(0,1.18,0.72)
	var finish := _ground_at(c + Vector2(0,3.0), L_RUBBER + 0.21)
	bar(start,finish,0.84,0.09,GREEN)
	cbox(finish + Vector3(0,0,0.23),Vector3(0.84,0.09,0.5),GREEN)
	for side: float in [-0.4,0.4]:
		var edge := Vector3(side,0.08,0)
		bar(start+edge,finish+edge,0.09,0.22,0x55b547)
		cbox(finish + Vector3(side*0.8,-0.13,0.22), Vector3(0.085,0.27,0.085), DARK_GREEN)
	solid_world(_v3(_p(c.x,c.y-0.35),o.y+1.1),Vector3(1.5,2.4,2.25),atan2(-fu.y,fu.x))
	solid_world(_v3(_p(c.x,c.y+2.1),o.y+0.6),Vector3(0.87,1.4,2.8),atan2(-fu.y,fu.x))
	toys += 1

func _sign(q: Vector2) -> void:
	var o := _ground_at(q, L_PAVE)
	for dx: float in [-0.96,0.96]:
		cbox(o + Vector3(dx,1.13,0),Vector3(0.12,2.42,0.12),TIMBER)
	cbox(o + Vector3.UP * 1.88, Vector3(2.48,0.96,0.15), DARK_GREEN)
	cbox(o + Vector3(0,1.88,0.08), Vector3(2.35,0.83,0.025), 0xffefcd)
	_text("La Empanada",o + Vector3(0,1.98,0.1),72,DARK_GREEN,0.0043)
	_text("PARQUE INFANTIL",o + Vector3(0,1.68,0.1),44,0x8f392d,0.003)
	for j in range(3):
		cbox(o + Vector3((j-1)*0.26,2.195,0.1),Vector3(0.26,0.045,0.01),PICKETS[j])
	solid_world(_v3(_p(q.x,q.y),o.y+1.15),Vector3(2.48,2.4,0.15),atan2(-fu.y,fu.x))

func _bench(q: Vector2, face: Vector2) -> void:
	var p := _p(q.x,q.y)
	_slat_bench(p,face)
	preload("res://scripts/asientos.gd").add(p,_g(p)+L_PAVE+0.455,face)
	benches.append(p)
	_frame(CENTRE,ACROSS)

func _garden() -> void:
	var bed := [Vector2(-8,9),Vector2(-3,9),Vector2(-3,14),Vector2(-6,13)]
	_lay(_wpoly(bed),0.075,"tierra",false)
	_lay(_wpoly([Vector2(2.5,11),Vector2(10,11),Vector2(10,16),Vector2(2.5,18)]),0.075,"tierra",false)
	_enc()
	# Low edging around the rocks, and shrubs behind the green mesh.
	for i in range(bed.size()):
		bar(_ground_at(bed[i-1],0.1),_ground_at(bed[i],0.1),0.12,0.15,"bordillo")
	for q: Vector2 in [Vector2(3.4,12.2),Vector2(4,16),Vector2(5.3,15.8),Vector2(7.5,13),Vector2(8,14)]:
		ball(_ground_at(q,0.15),0.55,"seto",0.76,8,4)
	_fence(Vector2(2.5,11),Vector2(2.5,18),true)
	_fence(Vector2(2.5,18),Vector2(8,18),true,true)
	for r: Vector3 in [Vector3(-4,11,0.78),Vector3(-5.2,10.6,0.62),Vector3(-4.9,11.8,0.48),Vector3(-3.6,12.4,0.54)]:
		ball(_ground_at(Vector2(r.x,r.y),0.13),r.z,0xb0916b,0.7,7,4)
		solid_world(_v3(_p(r.x,r.y),_g(_p(r.x,r.y))+0.25),Vector3(r.z*1.5,0.65,r.z*1.5),0)
	home()
	for t: Vector3 in [Vector3(-7.3,4,5.6),Vector3(-6,11.7,6.3),Vector3(5.8,14,6.1),Vector3(9,8,5.1),
			Vector3(8.4,-2,6.2),Vector3(3,-8,5.2),Vector3(-5,-8,6.0),Vector3(-11,1,5.0),
			Vector3(8,-13,5.7),Vector3(2,-14,5.4),Vector3(10,-21,6.1),Vector3(11,2,4.7)]:
		_tree(_p(t.x,t.y),t.z,t.z*0.36,false)
	_bench(Vector2(-4,7.3),-fv)
	_bench(Vector2(7.6,2.2),-fu)
	_bench(Vector2(-8,-2),fu)
	_lamp(Vector2(-4.2,15))
	_lamp(Vector2(6.7,6.6))
	_lamp(Vector2(-2,-7.2))
	_bin(Vector2(-5.7,7.2))

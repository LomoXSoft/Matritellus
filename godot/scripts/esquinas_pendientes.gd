extends RefCounted
## Street View, November 2024. The open lots at Florido and El Cristo
## have closed frontages. Consuegra keeps the open plot next to the pine.
const Survey := preload("res://scripts/medianeras.gd")
const FLORIDO := [
	Vector2(-631.07,78.72),
	Vector2(-619.14,63.26),
	Vector2(-629.9,54.86),
	Vector2(-631.26,57.92),
	Vector2(-638.59,68.44),
	Vector2(-642.27,71.13)
]
const LEPANTO := [
	Survey.LE_JOIN,
	Vector2(622.47,331.24),
	Vector2(624.04,332.97),
	Vector2(633.27,334.52),
	Vector2(636.27,322.66),
	Vector2(636.78,318.8),
	Vector2(633.59,318.47)
]
const CRISTO := [
	Vector2(286.89,403.18),
	Vector2(302.9,406.26),
	Vector2(304.38,404.84),
	Vector2(304.52,402.61),
	Survey.CR_JOIN,
	Vector2(291.46,389.81),
	Vector2(289.18,389.57),
	Vector2(289.02,393.55),
	Vector2(287.27,393.48)
]
const WHITE := 0xf8f5eb
const BLACK := 0x292731
const GREEN := 0x326249
const IRON := 0x383435
var h
var lime := "r"+str(WHITE)

static func plans() -> Array:
	var result := []
	for row in [
		["patio_florido",FLORIDO,Vector2(-630,66),4.3,[]],
		["lepanto_paz",LEPANTO,Vector2(628,326),8.4,[
			[Vector2(620.97,332.05),Vector2(-1,-0.16),"walk"]]],
		["tapia_cristo",CRISTO,Vector2(297,398),4.1,[
			[Vector2(305.73,403.58),Vector2(-0.06,1),"no"],
			[Vector2(309.27,387.38),Vector2(0.22,-1),"ban"]]]]:
		result.append({"id":row[0],"o":row[2],"u":Vector2.RIGHT,"base":MapData.height(row[2]),
			"len":21.0,"h":row[3],"outline":PackedVector2Array(row[1]),"signs":row[4]})
	return result

func draw(builder) -> void:
	h = builder
	match h.id:
		"patio_florido": _florido()
		"lepanto_paz": _lepanto()
		"tapia_cristo": _cristo()
		"monjas_porche": _monjas()
		"juan_cocheras": _cocheras()
		"lindero_consuegra": _consuegra()
	h._xf = Transform3D.IDENTITY

func _edge(p: Array,i: int,walk := false) -> float:
	var a: Vector2 = p[i]
	var b: Vector2 = p[(i+1)%p.size()]
	h._yard_frame(a,b-a)
	var w := a.distance_to(b)
	if walk:
		h._court_walk(w)
	return w

func _surface(p: Array,mat,lift: float) -> void:
	h._xf = Transform3D.IDENTITY
	var verts := PackedVector3Array()
	for pt in p:
		var v: Vector2 = pt-h.o
		verts.append(h._ground(v.x,v.y,lift))
	h._tile_plane(verts,false,mat)

# Paved strip round a mitre, between the square ends of the two footways.
func _turn(p: Array,i: int) -> void:
	var a: Vector2 = p[i]
	var left := -Vector2(p[i-1]).direction_to(a).orthogonal()
	var right := -a.direction_to(p[i+1]).orthogonal()
	h._xf = Transform3D.IDENTITY
	var mid: Vector2 = a-h.o
	var start: Vector3 = h._ground(mid.x,mid.y,0.043)
	var last := Vector3.ZERO
	for j in 9:
		var v := mid+left.rotated(left.angle_to(right)*j/8.0)*maxf(0.05,MapData.road_edge_dist(a)-0.25)
		var end: Vector3 = h._ground(v.x,v.y,0.043)
		if j>0:
			h.tri(start,last,end,"solado",Vector3.UP)
		last = end

func _florido() -> void:
	_surface(FLORIDO,"grava",0.047)
	_turn(FLORIDO,1)
	var w := _edge(FLORIDO,0,true)
	_screen(0,w)
	# Meter cabinet with three inspection slots by the crossing.
	var y: float = h._ground(w-1.6,0,0.02).y
	h.box(w-1.99,y-0.09,0,0.78,1.36,0.24,0xbcae92)
	h.box(w-1.94,y+0.29,0.235,0.68,0.94,0.042,0xe5dfcf)
	for j in 3:
		h.box(w-1.88+j*0.205,y+1.013,0.274,0.13,0.09,0.016,IRON)
	h.box(w-1.94,y+0.68,0.275,0.68,0.013,0.009,0x897d6d)
	# The recess behind the mesh, including the open lean-to on the left.
	h.box(4.55,h.FOOT,-12.07,9.42,4.55,4.69,"r"+str(0xe4d6ba))
	h.box(4.51,2.77,-7.41,9.51,0.08,0.15,0x9b8669)
	h.box(4.47,3.12,-12.17,9.6,0.12,4.89,0xbdb6a3)
	h.box(8.42,2.11,-7.35,1.53,0.62,0.075,0x4a5850)
	h.grille(8.42,2.11,1.53,0.62,-7.25)
	h.box(0.2,h.FOOT,-11.91,4.36,4.22,0.19,"r"+str(0xc8b89d))
	h.box(0.13,2.78,-12.03,4.47,0.12,4.68,0x894637)
	for x in [0.26,4.34]:
		h.box(x,h.FOOT,-7.6,0.09,4.22,0.09,GREEN)
	h.box(0.63,h.FOOT,-11.72,3.61,3.88,0.08,GREEN)
	for j in 10:
		h.box(0.65,0.08+j*0.22,-11.64,3.57,0.028,0.03,0x4c755c)
	for x in [3.2,8.48,12.33,16.05]:
		_sapling(x,-3.3-fmod(x,2.3))
	w = _edge(FLORIDO,1,true)
	_screen(0,5.48)
	_screen(9.42,w)
	y = h._ground(7.45,0,0.01).y
	for x in [5.48,7.45]:
		h.box(x,y-0.19,-0.09,1.95,2.23,0.078,0x578465)
		for a in [x,x+1.9]:
			h.box(a,y-0.19,-0.015,0.066,2.29,0.064,GREEN)
		for b in [0.03,1.89]:
			h.box(x,y+b,0,1.96,0.057,0.053,GREEN)
		h._bar(Vector2(x,y+0.07),Vector2(x+1.93,y+1.89),0.04,0.022,GREEN)
	h.box(7.31,y+0.97,0.04,0.23,0.047,0.052,IRON)
	# Short returns between the two blind party walls.
	for i in [2,3,4,5]:
		w = _edge(FLORIDO,i)
		h.box(0,h.FOOT,-0.16,w,3.55,0.15,"r"+str(0xcabda6))

func _screen(a: float,b: float) -> void:
	var n := ceili((b-a)/2.35)
	var step := (b-a)/n
	for i in n+1:
		var x := a+step*i
		var y: float = h._ground(x,0,0).y
		h.box(x-0.028,y-0.1,-0.07,0.056,1.95,0.069,GREEN)
		if i==n:
			continue
		var end: float = h._ground(x+step,0,0).y
		# Woven privacy screen. A little sag between the posts, no alpha sorting.
		var left := Vector3(x,y+1.77,-0.021)
		var right := Vector3(x+step,end+1.77,-0.021)
		var mid := (left+right)*0.5+Vector3(0,-0.069,0.033)
		var dy := Vector3.DOWN*1.83
		for j in 2:
			var u := left if j==0 else mid
			var v := mid if j==0 else right
			var shade := 0x669272 if (i+j)%3==0 else 0x709a7b
			h.quad(u,v,v+dy,u+dy,shade,Vector3.BACK)
			h.quad(u,v,v+dy,u+dy,0x4e745c,Vector3.FORWARD)
		for j in [0,1,6,9,13]:
			var u := left+Vector3(0,-0.123*j,0.041)
			var v := right+Vector3(0,-0.123*j-0.038,0.041)
			h.quad(u,v,v+Vector3.DOWN*0.014,u+Vector3.DOWN*0.014,0x507d62,Vector3.BACK)

func _sapling(x: float,z: float) -> void:
	var y: float = h._ground(x,z,0).y
	h.box(x,y,z,0.064,1.84,0.063,0x785339)
	for i in 3:
		h.box(x-0.29+i*0.07,y+1.55+i*0.26,z-0.26,0.62-i*0.14,0.48,0.56-i*0.09,[0x617938,0x72933e,0x91ad53][i])

# La Paz 41. The first four metres of Lepanto are a walled terrace.
func _lepanto() -> void:
	var p := LEPANTO
	_surface(p,"solado",0.055)
	var start: Vector2 = p[0].move_toward(p[1],4.15)
	var back: Vector2 = p[3].lerp(p[4],0.87)
	var shell := [start,p[1],p[2],p[3],back]
	var deck: float = -1.03-h.base
	var top: float = 2.12-h.base
	var w := _edge(p,0,true)
	var terrace := deck+0.22
	h.box(0,h.FOOT,-0.23,4.16,terrace-h.FOOT,0.23,lime)
	_balusters(0,4.15,terrace,-0.12)
	h.box(0,terrace-0.18,-3.04,4.17,0.18,2.88,0xe3d7c7)
	for i in [4,5,6]:
		var side := _edge(p,i)
		h.box(0,h.FOOT,-0.15,side,terrace-h.FOOT,0.15,lime)
	for i in 5:
		w = _edge(shell,i,i==1 or i==2)
		if i>=3:
			h.box(0,h.FOOT,-0.21,w,top-h.FOOT,0.205,lime)
			continue
		var holes := []
		var sill := deck+0.86
		if i==1:
			var y: float = h._ground(w/2,0,0.135).y
			holes.append(Rect2(0.58,y,1.18,2.52))
			holes.append(Rect2(0.48,deck,1.38,2.16))
			h.box(0.58,y,-0.29,1.18,2.52,0.06,0xb7a483)
			for k in 13:
				h.box(0.607+k*0.088,y,-0.23,0.024,2.17,0.023,0xd4c19b)
			h.box(0.61,y+2.18,-0.219,1.12,0.26,0.026,0x443d33)
			for k in 9:
				h.box(0.65+0.127*k,y+2.18,-0.193,0.025,0.26,0.025,0xd4c19b)
			h.box(1.48,y+0.88,-0.215,0.049,0.21,0.094,IRON)
			h.box(0.54,y-0.11,-0.28,1.26,0.11,0.39,0xb2a58c)
			h.box(0.103,deck-0.66,0,0.38,0.29,0.036,0x222432)
			var plate := Node3D.new()
			plate.transform = h._xf
			h.add_child(plate)
			h._words(plate,"41",Vector3(0.294,deck-0.515,0.045),64,WHITE,0.0039,0.30)
			plate.get_child(0).visibility_range_end = 48
			h.window(0.48,deck,1.38,2.16,0,0.8)
			h.box(-0.09,deck-0.23,-0.035,w+0.18,0.23,0.62,WHITE)
			h.box(-0.13,deck-0.17,0.559,w+0.26,0.074,0.073,0xe1dfd7)
			_balusters(-0.087,w+0.174,deck,0.51)
			for x in [-0.06,w-0.065]:
				h.box(x,deck,0,0.13,0.97,0.54,lime)
		else:
			if i==2:
				var x := w-3.1
				var y: float = h._ground(x+1.36,0,0.0).y
				holes.append(Rect2(x,h.FOOT,2.79,deck-0.19-h.FOOT))
				h.box(x,h.FOOT,-0.17,2.79,deck-0.19-h.FOOT,0.07,0xe8e5dc)
				h.box(x+0.065,deck-0.66,-0.099,2.66,0.36,0.02,0x786f62)
				for k in 2:
					h.box(x+0.91+k*0.91,deck-0.66,-0.078,0.06,0.36,0.05,WHITE)
				for k in 30:
					h.box(x+0.04+k*0.091,y-0.2,-0.105,0.014,deck-y-0.56,0.013,0xcac9c4)
				for sx in [x+0.91,x+1.84]:
					h.box(sx,y-0.12,-0.087,0.022,2.16,0.017,0x928e83)
				h.box(x+0.91,y+2.02,-0.086,0.95,0.024,0.016,0x928e83)
				h.box(x+1.66,y+0.95,-0.08,0.072,0.064,0.07,IRON)
				holes.append(Rect2(1.06,deck-2.37,1.76,1.39))
				h.window(1.06,deck-2.37,1.76,1.39,0,1.0,WHITE,WHITE)
			var centres := [1.71,4.78,7.99] if i==2 else [1.6,4.97,8.15]
			for k in 3:
				var x: float = centres[k]-0.59
				holes.append(Rect2(x,sill,1.18,1.39))
				h.window(x,sill,1.18,1.39,0,0.26 if i==0 and k==1 else 0.96,WHITE,0xf2eee3)
				h.box(x-0.04,sill-0.056,-0.04,1.26,0.048,0.14,0x826046)
			h._finca_wire(w,deck+0.68,0.014)
		h.wall(0,w,h.FOOT,top,0,0.28,holes,lime)
		var plinth := deck-2.35
		h.wall(0,w,h.FOOT,plinth,0.034,0.05,holes,BLACK)
		for y in [plinth-0.31,plinth-0.62]:
			h.wall(0,w,y,y+0.009,0.039,0.009,holes,0x656361)
		h.wall(0,w,plinth,plinth+0.036,0.068,0.09,holes,0x777572)
	_turn(p,1)
	_turn(p,2)
	_roof(shell,top)

func _balusters(x: float,w: float,y: float,z: float) -> void:
	h.box(x,y,z-0.098,w,0.155,0.194,WHITE)
	h.box(x-0.02,y+0.866,z-0.119,w+0.04,0.09,0.238,WHITE)
	var n := roundi(w/0.249)
	for j in n:
		var mid := x+(j+0.5)*w/n
		h.box(mid-0.037,y+0.14,z-0.037,0.074,0.73,0.074,WHITE)
		for dy in [0.151,0.782]:
			h.box(mid-0.071,y+dy,z-0.071,0.142,0.085,0.142,0xedece3)
		h.box(mid-0.065,y+0.32,z-0.065,0.13,0.186,0.13,WHITE)

func _roof(p: Array,y: float,peak := Vector2(1.26,0.21),dormer := true) -> void:
	h._xf = Transform3D.IDENTITY
	var e := []
	for i in p.size():
		var v: Vector2 = p[i]
		var left := -Vector2(p[i-1]).direction_to(v).orthogonal()
		var right := -v.direction_to(p[(i+1)%p.size()]).orthogonal()
		var q: Vector2 = v-h.o+(left+right)*(0.58 if i<3 else 0.12)/(1+left.dot(right))
		e.append(Vector3(q.x,y+0.18,q.y))
	var hi := Vector3(peak.x,y+1.74,peak.y)
	for i in p.size():
		var j := (i+1)%p.size()
		var a: Vector3 = e[i]
		var b: Vector3 = e[j]
		var down := Vector3.DOWN*0.18
		var start: Vector2 = p[i]-h.o
		var end: Vector2 = p[j]-h.o
		h.quad(Vector3(start.x,y,start.y),Vector3(end.x,y,end.y),b+down,a+down,WHITE,Vector3.DOWN)
		h.quad(a+down,b+down,b,a,WHITE,(b-a).cross(Vector3.UP))
		h._tile_plane(PackedVector3Array([a,b,hi]))
		if i>2:
			continue
		var count := ceili(a.distance_to(b)/0.22)
		for k in count:
			var v := a.lerp(b,(k+0.5)/count)
			h.box(v.x-0.078,v.y-0.031,v.z-0.078,0.156,0.083,0.156,0xb65a31)
	if not dormer:
		return
	_edge(p,2)
	h.box(4.09,y+0.45,-2.36,1.19,0.94,1.21,lime)
	h.box(4.18,y+0.856,-1.14,1.01,0.435,0.034,0x53483d)
	for i in 4:
		h.box(4.21,y+0.89+i*0.095,-1.103,0.95,0.044,0.03,0xb79877)
	h.tri(Vector3(4.09,y+1.39,-1.15),Vector3(5.28,y+1.39,-1.15),Vector3(4.685,y+1.75,-1.15),WHITE,Vector3.BACK)
	for x in [3.94,5.43]:
		h._tile_plane(PackedVector3Array([Vector3(x,y+1.36,-1),Vector3(4.685,y+1.78,-1),Vector3(4.685,y+1.78,-2.43),Vector3(x,y+1.36,-2.43)]))

func _cristo() -> void:
	_surface(CRISTO,"grava",0.065)
	for i in [1,2]:
		_turn(CRISTO,i)
	for i in 4:
		var w := _edge(CRISTO,i,true)
		var a: float = h._ground(0,0,2.52).y
		var b: float = h._ground(w,0,2.52).y
		if i==0:
			# Grey folded gate and its two white pillars on Doctor Fleming.
			var gate: float = h._ground(4.0,0,2.7).y
			h._finca_door(2.07,3.8,gate,0xa5aaa9,true)
			for x in [1.73,5.87]:
				h.box(x,h.FOOT,-0.36,0.34,gate+0.36-h.FOOT,0.405,lime)
				h.box(x-0.027,gate+0.36,-0.39,0.394,0.091,0.46,0xdedacc)
			_whitewall(0,1.74,a,gate-0.2,true)
			_whitewall(6.2,w,gate-0.2,b,true)
			h._finca_meter(6.54)
		else:
			_whitewall(0,w,a,b,i==1)
	# Low, inward-facing roofs behind the parapet. Keep the centre open.
	_edge(CRISTO,0)
	_shed(0.25,-11.8,6.0,10.52,2.59)
	_shed(6.25,-12.58,5.68,5.44,2.36)
	_shed(13.56,-12.0,3.13,10.38,1.92)
	# The house paves its own two fronts. Join them across the chamfer.
	var corner := [Survey.CR_JOIN,Survey.CR_SIDE,Survey.CR_FRONT,Survey.CR_NEIGHBOR]
	_turn(corner,1)
	_turn(corner,2)
	var cut := _edge(corner,1,true)
	var floor_y: float = Survey.CR_BASE-h.base
	h.box(-0.01,h.FOOT,-0.05,cut+0.02,floor_y+3.1-h.FOOT,0.07,"r"+str(0xe8a890))
	h.box(-0.01,h.FOOT,-0.05,cut+0.02,floor_y+0.56-h.FOOT,0.08,"r"+str(0xb6aeaa))
	h.box(-0.06,floor_y+6.2,-0.06,cut+0.12,0.2,0.23,0xe6b688)
	var span := _edge(corner,0)
	var deck: float = Survey.CR_BASE-h.base+3.1
	var centre := span*0.733
	h.box(centre-1.55,deck-0.035,0,3.1,0.768,0.44,"brick_red")
	h.rail(centre,deck+0.774,3.07,0.28,0.41)
	h._finca_wire(span,deck+0.037,0)

func _whitewall(x: float,end: float,a: float,b: float,tiled: bool) -> void:
	var n := ceili((end-x)/1.4)
	for i in n:
		var l := lerpf(x,end,float(i)/n)
		var r := lerpf(x,end,float(i+1)/n)
		var top := lerpf(a,b,(i+0.5)/n)
		h.box(l,h.FOOT,-0.34,r-l,top-h.FOOT,0.34,lime)
		h.box(l,top-0.025,-0.37,r-l,0.116,0.41,0xe2dfd5)
		if tiled:
			for j in 6:
				h.box(l+(j+0.5)*(r-l)/6-0.064,top+0.075,-0.396,0.128,0.087,0.49,WHITE)

func _shed(x: float,z: float,w: float,d: float,y: float) -> void:
	h.box(x,h.FOOT,z,w,y-h.FOOT,d,"r"+str(0xe6e1d3))
	h.box(x-0.06,y,z-0.065,w+0.12,0.1,d+0.13,0xbab9ad)
	for i in int(w/0.33):
		h.box(x+i*0.33,y+0.099,z,0.036,0.036,d,0xcfcfc6)

# Monjas 119, Juan XXIII 23 and the open lot on Consuegra (November 2024).
# Only the missing ground is registered. The top storey at Monjas also
# spans the existing stone-fronted wing of cip_m119.
const MONJAS := [
	Vector2(-526.86,-503.91),Vector2(-529.24,-515.64),Vector2(-533.08,-518.73),
	Vector2(-535.22,-519.26),Vector2(-536.47,-508.04),Vector2(-535.53,-507.92),
	Vector2(-531.16,-507.40),Vector2(-530.64,-504.35)]
const JUAN := [
	Vector2(466.69,-62.30),Vector2(468.39,-71.26),Vector2(459.02,-75.86),
	Vector2(456.58,-65.45),Vector2(455.70,-62.65)]
const CONSUEGRA := [
	Vector2(-512.04,-610.84),Vector2(-504.12,-609.57),
	Vector2(-504.16,-609.26),Vector2(-512.09,-610.53)]
const OCHRE := 0xe9c48b
const TRIM := 0x996441
const BASEMENT := 0x696158

static func second_plans() -> Array:
	var result := []
	for row in [
		["monjas_porche",MONJAS,Vector2(-534.5,-514.0),9.2,[]],
		["juan_cocheras",JUAN,Vector2(462,-69),4.4,[]],
		["lindero_consuegra",CONSUEGRA,Vector2(-520,-607),9.4,
			[[-524.1,-598.66,0,0.61,1.31],[-513.2,-597.1,0,0.46,3.98]]]]:
		result.append({"id":row[0],"o":row[2],"u":Vector2.RIGHT,"base":MapData.height(row[2]),
			"len":32.0 if row[0]=="lindero_consuegra" else 16.0,"h":row[3],
			"outline":PackedVector2Array(row[1]),"grove":row[4]})
		if not row[4].is_empty():
			result.back().fit_trees = _consuegra_trees
	return result

static func _consuegra_trees(world,first: int,grove: Array) -> void:
	for i in grove.size():
		var tree: Dictionary = world.tree_info[first+i]
		if not tree.p.is_equal_approx(Vector2(grove[i][0],grove[i][1])):
			continue
		var stem: Transform3D = tree.xf_t
		var crown: Transform3D = tree.xf_l
		var lean := Vector3(-0.49,0,-0.17) if i else Vector3(-0.27,0,0.12)
		stem.basis = stem.basis.scaled_local(Vector3(0.52,1,0.52))
		stem.basis.y += lean
		stem.origin += lean*0.5
		crown.origin += lean
		crown.basis = crown.basis.scaled_local(Vector3(0.91,0.77,0.94))
		tree.xf_t = stem
		tree.xf_l = crown
		tree.tm.set_instance_transform(tree.ti,stem)
		tree.lm.set_instance_transform(tree.leaf_i,crown)

func _monjas() -> void:
	var p := MONJAS
	var cream := "r"+str(OCHRE)
	var deck: float = 22.32-h.base
	var top := deck+3.99
	var sill := deck-3.18
	var rim: Vector2 = p[0].move_toward(p[1],5.16)
	var shell := [rim,p[1],p[2],Survey.MONJAS_JOIN,Vector2(-543.22,-508.85)]
	_surface(p,"solado",0.054)
	_turn(p,1)
	_turn(p,2)
	var w := _edge(p,0,true)
	# Small enclosed garden and return against the surviving workshop.
	h.box(0,h.FOOT,-0.23,5.17,sill-h.FOOT,0.24,"stone")
	_balusters(0,5.16,sill,-0.105)
	for x in [0.0,4.91]:
		h.box(x,sill,-0.23,0.25,1.2,0.26,WHITE)
		h.box(x-0.03,sill+1.18,-0.26,0.31,0.1,0.32,WHITE)
	for x in [0.94,2.52,4.15]:
		_porch_pot(x,sill,-1.23)
	w = _edge(p,7)
	h.box(0,h.FOOT,-0.26,w,deck-h.FOOT,0.26,cream)
	h.box(0,h.FOOT,-0.04,w,sill+0.36-h.FOOT,0.06,"stone")
	h.box(-0.02,deck,-0.29,w+0.04,0.14,0.34,TRIM)
	# The arch openings are recessed. The low rail and gate follow the
	# collision line. The door, reveals and plants sit behind the arcade.
	for i in 5:
		w = _edge(shell,i,i==1)
		if i>=3:
			h.box(0,sill-0.23,-0.24,w,top-sill+0.23,0.24,cream)
			continue
		var holes := []
		for x in ([w*0.26,w*0.74] if i!=2 else [w*0.34,w*0.76]):
			var y := deck+0.23 if i!=2 else deck+1.02
			var height := 2.26 if i!=2 else 1.47
			var width := 1.02 if i!=2 else 1.44
			holes.append(Rect2(x-width/2,y,width,height))
			h.window(x-width/2,y,width,height,0,0.985 if i!=2 else 0.76,0x563e32,0xded7c7)
			for ox in [x-width/2-0.16,x+width/2]:
				h.box(ox,y-0.12,-0.04,0.16,height+0.28,0.098,"brick_brown")
			h.box(x-width/2,y+height,-0.04,width,0.16,0.098,"brick_brown")
			if i!=2:
				h.rail(x,y,width+0.23,0.002,0.98)
		h.wall(0,w,deck,top,0,0.28,holes,cream)
		for y in [deck+1.01,deck+1.93,top-0.34]:
			h.wall(0,w,y,y+0.08,0.039,0.066,holes,TRIM)
		h.box(-0.04,deck-0.12,-0.08,w+0.08,0.23,0.19,"brick_brown")
		h.box(w-0.086,sill-0.5,-0.03,0.084,top-sill+0.5,0.116,0x6a4830)
		if i==2:
			# The ground-floor window and stone plinth continue around Cipreses.
			var x := w*0.76-0.65
			var y := sill+1.06
			h.wall(0,w,h.FOOT,deck,0,0.28,[Rect2(x,y,1.3,1.35)],cream)
			h.box(0,h.FOOT,-0.18,w,sill+0.61-h.FOOT,0.21,"stone")
			h.window(x,y,1.3,1.35,0,0.97,0x563e32,0xc0ad97)
			h.grille(x-0.06,y-0.04,1.42,1.45,0)
			h._court_walk(w)
			continue
		var end := w if i==0 else w*0.51
		h.box(0,sill-0.17,-1.68,w,0.17,1.68,0x997c5b)
		h.box(0,deck-0.21,-1.78,w,0.21,1.79,cream)
		var bays := 2 if i==0 else 1
		for j in bays:
			var x := j*end/bays
			var span := end/bays
			_porch_arch(x,span,sill,deck)
			if i==0 and j==0:
				h.rail(x+span/2,sill,span-0.24,-0.19,1.33)
				h.box(span*0.5,sill,-0.088,0.045,1.33,0.047,IRON)
				h.box(0,sill,-1.72,0.23,deck-sill,1.61,cream)
				h.box(span*0.5-0.59,sill,-1.62,1.18,2.46,0.11,0x563d2e)
				for k in 6:
					h.box(span*0.5-0.53+k*0.18,sill+0.08,-1.53,0.15,2.29,0.044,0x886141)
			else:
				_balusters(x+0.11,span-0.22,sill,-0.12)
				_porch_pot(x+span*0.63,sill,-0.87)
		h.box(0,h.FOOT,-0.32,end,sill-h.FOOT,0.32,"stone")
		h.box(0,sill,-1.83,w,deck-sill,0.19,cream)
		if i==1:
			var mid := (end+w)/2
			var y := sill+1.01
			var opening := [Rect2(mid-0.61,y,1.22,1.29)]
			h.wall(end,w,h.FOOT,deck,0,0.25,opening,cream)
			h.box(end,h.FOOT,-0.19,w-end,sill+0.62-h.FOOT,0.22,"stone")
			h.box(end-0.05,sill,-1.74,0.15,deck-sill,1.67,cream)
			h.window(mid-0.61,y,1.22,1.29,0,1.0,0x543a29,0x9e8774)
			h.grille(mid-0.66,y-0.04,1.32,1.37,0)
	_roof(shell,top,Vector2(-536.6,-514.05)-h.o,false)

func _porch_pot(x: float,y: float,z: float) -> void:
	h.box(x-0.21,y,z-0.21,0.42,0.44,0.42,0xa25032)
	h.box(x-0.24,y+0.37,z-0.24,0.48,0.09,0.48,0xc96a40)
	for k in 3:
		h.box(x-0.24+k*0.12,y+0.45+k*0.24,z-0.19,0.41-k*0.071,0.41,0.37,0x507039+k*0x0d0e02)

func _porch_arch(x: float,w: float,y: float,deck: float) -> void:
	var radius := w*0.5-0.15
	var spring := deck-0.97
	for j in [x,x+w-0.15]:
		h.box(j,y,-0.34,0.15,spring-y,0.37,"brick_brown")
		h.box(j-0.025,spring-0.13,-0.37,0.2,0.14,0.42,TRIM)
	for k in 16:
		var a := PI*k/16
		var b := PI*(k+1)/16
		var l := Vector3(x+w/2-radius*cos(a),spring+0.68*sin(a),0)
		var r := Vector3(x+w/2-radius*cos(b),spring+0.68*sin(b),0)
		var lt := Vector3(l.x,deck,l.z)
		var rt := Vector3(r.x,deck,r.z)
		h.quad(l,r,rt,lt,"r"+str(OCHRE),Vector3.BACK)
		h.quad(l,r,r+Vector3.FORWARD*0.34,l+Vector3.FORWARD*0.34,TRIM,Vector3.DOWN)
		h.quad(l+Vector3.BACK*0.032,r+Vector3.BACK*0.032,r+Vector3(0,0.146,0.032),l+Vector3(0,0.146,0.032),
			0x936142 if k%2 else 0xa47451,Vector3.BACK)

# Two zinc doors on Juan XXIII. The older roof has two translucent
# sheets, with the taller section next to the San Rafael corner.
func _cocheras() -> void:
	var p := JUAN
	var stucco := "r"+str(0xd0c7b5)
	var w := _edge(p,0,true)
	var y: float = h._ground(w/2,0,0.06).y
	var split := 3.64
	var end := y+3.46
	var low := end-0.44
	for i in 2:
		var l := split if i else 0.0
		var r := w if i else split
		var x := w-3.54 if i else 0.24
		var width := 3.16 if i else 3.04
		var cap := end if i else low
		var lintel := cap-0.22
		var holes := [Rect2(x,h.FOOT,width,lintel-h.FOOT)]
		if i:
			holes.append(Rect2(split+0.38,y+1.01,1.22,1.61))
			h.window(split+0.38,y+1.01,1.22,1.61,0,1.0,0x513f38,0x867968)
			h.grille(split+0.32,y+0.95,1.34,1.73,0)
		h.wall(l,r,h.FOOT,cap,0,0.26,holes,stucco)
		h.wall(l,r,h.FOOT,y+0.42,0.023,0.05,holes,0x938878)
		h._finca_door(x,width,lintel,0x666d72 if i else 0x848682,i==1)
		h.box(l-0.03,cap,-0.05,r-l+0.06,0.1,0.32,0x777470)
		for j in ceili((r-l)/0.146):
			h.box(l+j*0.146,cap+0.062,-0.04,0.074,0.077,0.352,0x96948d)
		if i==0:
			h.box(l+0.04,cap-0.07,-0.08,r-l-0.08,0.07,0.75,0x494941)
			for k in 3:
				h.box(l+0.18+k*1.6,cap-0.19,-0.06,0.06,0.12,0.58,IRON)
	h.box(0.06,y-0.2,0.012,0.076,low-y+0.21,0.067,0x676663)
	_turn(p,1)
	var side := _edge(p,1)
	# Taper the narrow pavement as it reaches the white house.
	for i in 12:
		var l := side*i/12
		var r := side*(i+1)/12
		h.quad(h._ground(l,0,0.057),h._ground(r,0,0.057),h._ground(r,1.1-r*0.046,0.057),h._ground(l,1.1-l*0.046,0.057),"solado",Vector3.UP)
	h.box(0,h.FOOT,-0.24,side,end-h.FOOT,0.24,stucco)
	h.tri(Vector3(0,end+0.115,0),Vector3(side,end+0.115,0),Vector3(side,end+0.59,0),stucco,Vector3.BACK)
	h.box(0,h.FOOT,-0.026,side,y+0.46-h.FOOT,0.041,0x938878)
	h.box(-0.02,end,-0.18,side+0.04,0.14,0.36,0x87847a)
	h._finca_wire(side,end-0.35,0)
	for x in [0.18,4.87]:
		h.box(x,h.FOOT,-0.01,0.079,end-h.FOOT,0.083,0x70695e)
	for j in 3:
		h.box(6.7+j*0.29,end-0.89,0,0.23,0.22,0.028,0x4c4941)
		for k in 3:
			h.box(6.7+j*0.29,end-0.85+k*0.066,0.026,0.23,0.022,0.028,0x827667)
	for i in [2,3,4]:
		var span := _edge(p,i)
		h.box(0,h.FOOT,-0.16,span,end+0.59-h.FOOT,0.16,stucco)
	h._xf = Transform3D.IDENTITY
	var tail := PackedVector3Array()
	for i in [3,4,0]:
		var q: Vector2 = p[i]-h.o
		tail.append(Vector3(q.x,low+0.59 if i!=0 else low+0.09,q.y))
	h._tile_plane(tail,false,"uralita")
	# Run the corrugations up the slope, including over the two light bands.
	var front: Vector2 = p[0].move_toward(p[1],split)
	var back: Vector2 = p[3].lerp(p[2],0.26)
	h._xf = Transform3D.IDENTITY
	for row in [[p[0],front,p[3],back,low],[front,p[1],back,p[2],end]]:
		var v := PackedVector3Array()
		for j in [0,1,3,2]:
			var q: Vector2 = row[j]-h.o
			v.append(Vector3(q.x,row[4]+(0.09 if j<2 else 0.59),q.y))
		h._tile_plane(v,false,"uralita")
		if row[4]==low:
			for z in [0.13,0.56]:
				var a: Vector3 = v[0].lerp(v[3],z)+Vector3.UP*0.038
				var b: Vector3 = v[1].lerp(v[2],z)+Vector3.UP*0.038
				var offset := (v[3]-v[0])*0.075
				h.quad(a,b,b+offset,a+offset,0xd1e4e6,Vector3.UP)
	# Follow the fall of both sheets. A level cap would stick up above
	# the lower eaves when seen from Juan XXIII.
	h._yard_frame(front,back-front)
	var depth := front.distance_to(back)
	var a := Vector3(0,low,0.04)
	var b := Vector3(depth,low+0.5,0.04)
	var up := Vector3.UP*(end-low+0.12)
	var inside := Vector3.FORWARD*0.14
	h.quad(a,b,b+up,a+up,stucco,Vector3.BACK)
	h.quad(a+up,b+up,b+up+inside,a+up+inside,0x95958e,Vector3.UP)
	h.quad(a,a+up,a+up+inside,a+inside,stucco,Vector3.LEFT)
	h.quad(a+inside,a+up+inside,b+up+inside,b+inside,stucco,Vector3.FORWARD)

# The clear plot on Consuegra is open. The brick return is the end
# of the existing house, not a fence around the plot or across the lane.
func _consuegra() -> void:
	var p := CONSUEGRA
	var w := _edge(p,0)
	var cap: float = h._ground(w*0.5,0,2.52).y
	h.box(-0.16,h.FOOT,0,w+0.16,cap-h.FOOT,0.31,"brick_red")
	h.box(-0.18,cap,-0.02,w+0.22,0.11,0.35,0xb46542)
	for x in [0.0,w*0.5,w-0.31]:
		h.box(x,h.FOOT,0.29,0.31,cap-h.FOOT,0.076,"brick_orange")
	var a := Vector2(-534.11,-614.43)
	var b := Vector2(-514.06,-611.18)
	h._yard_frame(a,b-a)
	var face := a.distance_to(b)
	var y: float = 19.14-h.base
	# Courses of exposed blockwork, old mortar and the little roof vents.
	h.box(0,h.FOOT,-0.06,face,y+0.1-h.FOOT,0.12,"stone")
	h.box(0,y+3.23,-0.04,face,0.092,0.094,0xb27a55)
	for i in 8:
		h.box(face-3.75+i*0.43,y+3.19+0.04*sin(i),0.052,0.42,0.13+0.07*cos(i),0.02,0xc1aa90)
	for i in [4.1,7.37,10.47,13.63,16.79]:
		for j in 2:
			h.box(i+j*0.112,y+5.88,0.006,0.083,0.15,0.027,0x653323)
	h.box(face-0.12,h.FOOT,-0.97,2.18,y+3.5-h.FOOT,1.01,"brick_red")
	h.box(face-0.15,y+3.5,-1.05,2.29,0.11,1.13,0xaca18d)
	# Two small trees stand in cutouts in the sidewalk. The pine belongs to Turleque.
	var edge := [Vector2(-531.42,-599.74),Vector2(-504.16,-595.92)]
	var length := _edge(edge,0)
	for i in ceili(length):
		var l := length*i/ceili(length)
		var r := length*(i+1)/ceili(length)
		h.quad(h._ground(l,-1.44,0.048),h._ground(r,-1.44,0.048),h._ground(r,0.43,0.048),h._ground(l,0.43,0.048),"solado",Vector3.UP)
	for row in h.def.grove:
		var pos := Vector2(row[0],row[1])
		h._yard_frame(pos,edge[1]-edge[0])
		h.quad(h._ground(-0.48,-0.48,0.066),h._ground(0.48,-0.48,0.066),h._ground(0.48,0.48,0.066),h._ground(-0.48,0.48,0.066),0x87674a,Vector3.UP)

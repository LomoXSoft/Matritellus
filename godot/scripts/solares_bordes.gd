extends RefCounted
## Edges of five vacant plots. Outline rings are for enclosed yards only.
## Open verges use a separate weed mask. All coordinates in map metres.
const Cierres := preload("res://scripts/cierres_segunda.gd")
const Segunda := preload("res://scripts/fachadas_segunda.gd")
const CONCRETE := 0xb6ab99
const TILE := 0x9b4931
const METAL := 0x524e49
const GREEN := 0x215739
const SUCESO_W := [Vector2(446.86,-340.25),Vector2(429.35,-341.26),Vector2(436.42,-362.25),
	Vector2(446.8,-363.55),Vector2(446.81,-349.88)]
const SUCESO_E := [Vector2(484.95,-343.59),Vector2(494.55,-345.54)]
# The south edge of this yard stops at the back of the shed. Cash Mover's
# forecourt on the national road, including its access, stays outside it.
const GALDOS := [Vector2(772.41,-157.43),Vector2(777.0,-158.17),Vector2(785.95,-164.54),
	Vector2(806.5,-173.65),Vector2(789.66,-214.15),Vector2(767.65,-206.76),Vector2(767.25,-205.82)]
const TRIUNFO := [Vector2(296.77,-697.27),Vector2(250.75,-725.51),Vector2(239.57,-701.19),
	Vector2(262.72,-682.20),Vector2(269.0,-678.53),Vector2(284.75,-673.46)]
const PGP := [Vector2(528.36,722.04),Vector2(530.11,717.57),Vector2(533.86,707.99)]
const ORTEGA := [Vector2(208.22,-847.81),Vector2(221.87,-855.27),
	Vector2(271.58,-890.91),Vector2(276.6,-914.15),Vector2(240.44,-916.1)]
const GRASS := {"suceso":0.55,"eduardo":0.29,"ortega":0.20}
const REEDS := [Vector2(429.43,-340.75),Vector2(446.85,-340.13),Vector2(465.34,-340.30),
	Vector2(494.35,-345.43),Vector2(497.22,-331.67),Vector2(458.36,-324.74),Vector2(425.32,-315.52)]
const EDGES := [Vector2(533.98,708.0),Vector2(548.46,713.7),Vector2(538.85,739.44),
	Vector2(523.08,735.68),Vector2(528.43,722.04)]
const BOXES := {
	"ortega":[[Vector2(223.36,-878.42),Vector2(-0.406,0.914)],
		[Vector2(230.81,-895.41),Vector2(-0.406,0.914)],
		[Vector2(255.40,-875.71),Vector2(0.816,-0.578)]],
	"eduardo":[[Vector2(544.76,716.62),Vector2(0.347,-0.938)]]
}

var h

static func plans() -> Array:
	var result := []
	for row in [["suceso",SUCESO_W,REEDS],["galdos",GALDOS,GALDOS],["triunfo",TRIUNFO,TRIUNFO],
			["ortega",[],ORTEGA],["eduardo",[],EDGES]]:
		var land := PackedVector2Array(row[2])
		var anchor := land[0]
		var rings := []
		if not row[1].is_empty():
			rings.append(PackedVector2Array(row[1]))
		if row[0]=="suceso":
			var shift: Vector2 = SUCESO_E[0].direction_to(SUCESO_E[1]).orthogonal()*0.27
			rings.append(PackedVector2Array([SUCESO_E[0],SUCESO_E[1],SUCESO_E[1]+shift,SUCESO_E[0]+shift]))
		if row[0]=="eduardo":
			rings.append(PackedVector2Array([Vector2(526.4,726.96),PGP[0],Vector2(524.78,720.74),Vector2(522.92,725.61)]))
		for cabinet in BOXES.get(row[0],[]):
			var p: Vector2 = cabinet[0]
			var u: Vector2 = cabinet[1]*0.32
			var v := u.orthogonal()*0.6
			rings.append(PackedVector2Array([p-u-v,p+u-v,p+u+v,p-u+v]))
		var d := {"id":"borde_solar","site":row[0],"o":anchor,"u":Vector2.RIGHT,
			"base":MapData.height(anchor),"len":1.0,"h":3.0,"cleared":land,"rings":rings}
		if GRASS.has(row[0]):
			d.verge_density = GRASS[row[0]]
		if row[0]=="ortega":
			d.lamps = [[Vector2(239.24,-862.13),Vector2(0.578,0.816)],
				[Vector2(266.13,-881.21),Vector2(0.578,0.816)]]
		result.append(d)
	result.append_array(Segunda.plans())
	result.append_array(Cierres.plans())
	return result

func build(builder) -> void:
	h = builder
	match h.def.site:
		"suceso": _suceso()
		"galdos": _galdos()
		"triunfo": _triunfo()
		"eduardo": _eduardo()
		"ugena": Segunda.ugena(self)
		"naves": Segunda.naves(self)
		"ilusion","socorro","soledad","cipreses_5a","buen_suceso","amarguillo","alto_patio": Cierres.build(self)
	for cabinet in BOXES.get(h.def.site,[]):
		_cabinet(cabinet[0],cabinet[1])
	h._xf = Transform3D.IDENTITY

func _frame(a: Vector2,b: Vector2) -> float:
	h._yard_frame(a,b-a)
	return a.distance_to(b)

func _y(x: float,dy: float) -> float:
	return h._ground(x,0,dy).y

# Stepped coping along the slope. The last panel ends exactly at the turn.
func _panels(x: float,end: float,height: float,key,cap: int,bay := 4.3,posts := true) -> void:
	var count := ceili((end-x)/bay)
	for i in count:
		var a := lerpf(x,end,float(i)/count)
		var b := lerpf(x,end,float(i+1)/count)
		var foot := minf(_y(a,-0.36),_y(b,-0.36))
		var top := _y((a+b)*0.5,height)
		h.box(a-0.017,foot,-0.26,b-a+0.034,top-foot,0.26,key)
		h.box(a-0.035,top,-0.31,b-a+0.07,0.077,0.35,cap)
		if posts:
			h.box(a-0.089,foot,-0.295,0.18,top-foot,0.34,CONCRETE)
		else:
			h.box(a-0.01,foot,-0.266,b-a+0.02,top-foot-height+0.14,0.28,0xbfb8ab)

func _pier(x: float,top: float) -> void:
	var foot := _y(x,-0.45)
	h.box(x-0.19,foot,-0.32,0.38,top-foot,0.39,"r"+str(0xbbb2a1))
	h.box(x-0.22,top,-0.35,0.44,0.075,0.45,0x897f6f)
	h.box(x-0.17,top+0.075,-0.29,0.34,0.054,0.34,TILE)

# A pair of low-pitched corrugated sheets, ridge parallel to the long wall.
func _shed(a: Vector2,b: Vector2,depth: float,rise: float,key) -> void:
	var w := _frame(a,b)
	var y := _y(w/2,rise)
	var foot := minf(_y(0,-0.5),_y(w,-0.5))-1.0
	h.box(0,foot,-depth,w,y-foot,depth,key)
	for x in [0,w]:
		h.tri(Vector3(x,y,0),Vector3(x,y,-depth),Vector3(x,y+0.85,-depth/2),key,
			Vector3.LEFT if x==0 else Vector3.RIGHT)
	for z in [0.18,-depth-0.18]:
		h._tile_plane(PackedVector3Array([Vector3(-0.13,y,z),Vector3(w+0.13,y,z),
			Vector3(w+0.13,y+0.85,-depth/2),Vector3(-0.13,y+0.85,-depth/2)]),false,"uralita")
		h.box(-0.14,y-0.11,z-0.045,w+0.28,0.13,0.09,0x706963)
	for x in [0.22,w-0.33]:
		h.box(x,foot,0.03,0.1,y-foot,0.10,0x797d79)
		h.box(x,y-0.2,0.012,0.105,0.13,0.16,0x727975)

# Replace the automatic loading doors that faced the open ground. The
# original building outlines, bases, eaves and roofs are retained.
static func warehouse(b,precast: bool) -> void:
	var w: float = b.length
	var top: float = b.top
	var key = "r"+str(0xe4dbc7) if precast else "brick_salmon"
	b.box(0,b.FOOT,-0.1,w,top-b.FOOT,0.1,key)
	b.box(0,b.FOOT,0,w,1.97,0.026,0xb6a48c)
	b.box(-0.015,top-0.15,-0.05,w+0.03,0.16,0.2,0xb5ab96)
	var count := ceili(w/3.3)
	for j in count:
		var l := j*w/count
		b.box(l-0.06,b.FOOT,-0.06,0.12,top-b.FOOT,0.126,CONCRETE)
		if precast:
			for k in range(1,7):
				b.box(l,k*0.77,0.01,w/count,0.024,0.014,0xa9a393)
		else:
			for k in 6:
				b.box(l+0.06+(k%2)*0.12,top-0.3-k*0.09,0.002,0.23,0.088,0.016,0xbca789)
	b.box(w-0.14,b.FOOT,0.062,0.084,top-b.FOOT,0.082,0x827a6e)
	for j in 6:
		b.box(w-0.155,j*0.88,0.055,0.12,0.036,0.108,0x625951)
	var caps := ceili(w/0.33)
	for j in caps:
		b.box(j*w/caps,top-0.095,0.101,w/caps-0.013,0.06,0.038,0xa2816c)
	b._arroyo_wear(0,w,0.41,0.033,0x918574,2)

func _suceso() -> void:
	var w := _frame(SUCESO_W[1],SUCESO_W[0])
	_panels(0,w,2.77,"brick_salmon",TILE)
	w = _frame(SUCESO_W[2],SUCESO_W[1])
	_panels(0,w,2.56,"brick_red",TILE)
	w = _frame(SUCESO_W[3],SUCESO_W[2])
	_panels(0,w,2.42,"brick_salmon",TILE)
	w = _frame(SUCESO_W[4],SUCESO_W[3])
	_panels(0,w,2.42,"brick_salmon",TILE)
	_shed(Vector2(433,-350.4),Vector2(444,-350.9),8.36,3.8,"brick_red")
	w = _frame(SUCESO_E[0],SUCESO_E[1])
	_panels(0,w,2.85,"brick_red",TILE)

func _galdos() -> void:
	var w := _frame(GALDOS[6],GALDOS[0])
	_panels(0,w,2.38,"render",TILE,5.75,false)
	h._arroyo_wear(0,w,0.24,0.018,0xa39987,4)
	# Galvanised wall arms and the low service line above the whitewash.
	for i in 3:
		var x := 4.3+19.2*i
		var y := _y(x,2.4)
		h.box(x,y-0.46,-0.02,0.071,2.76,0.09,METAL)
		for dy in [-0.31,0.08]:
			h.box(x-0.04,y+dy,-0.04,0.15,0.076,0.14,0x82796d)
		h.box(x,y+2.25,0.01,0.07,0.063,1.24,METAL)
		h.box(x-0.10,y+2.18,0.99,0.25,0.105,0.59,0x777e81)
		h.box(x-0.085,y+2.131,1.02,0.216,0.05,0.54,0xf2e5b7)
		if i<2:
			for j in 6:
				var xa := x+3.2*j
				var xb := xa+3.2
				h._bar(Vector2(xa,_y(xa,4.27)-sin(PI*j/6)*0.32),
					Vector2(xb,_y(xb,4.27)-sin(PI*(j+1)/6)*0.32),0.018,0.023,0x302a2a)
	for i in 6:
		w = _frame(GALDOS[i],GALDOS[i+1])
		if i==3:
			# The road side is a yard, with a much lower plinth and railings.
			_panels(0,w,0.62,"render",TILE,5.4,false)
			for j in ceili(w/0.22):
				var x := j*0.22
				h.box(x,_y(x,0.48),-0.19,0.04,1.76,0.04,0x364b59)
			for j in 10:
				var a := j*w/10
				var b := (j+1)*w/10
				for y in [0.89,2.12]:
					h._bar(Vector2(a,_y(a,y)),Vector2(b,_y(b,y)),-0.17,0.053,0x364b59)
		else:
			_panels(0,w,2.37,"render",TILE,5.2,false)
	_shed(Vector2(769.05,-196.82),Vector2(776.42,-198.8),7.92,2.94,"render")

func _triunfo() -> void:
	for i in TRIUNFO.size()-1:
		var length := _frame(TRIUNFO[i],TRIUNFO[i+1])
		_panels(0,length,2.25,"r"+str(0xafa595),0x897d6b,4.7)
	var w := _frame(TRIUNFO[-1],TRIUNFO[0])
	var gate := w-5.86
	var right := gate+4.83
	var top := _y(gate,2.60)
	h._val_blocks()
	for limits in [Vector2(0,gate),Vector2(right,w)]:
		var n := ceili((limits.y-limits.x)/4.3)
		for j in n:
			var a := lerpf(limits.x,limits.y,float(j)/n)
			var b := lerpf(limits.x,limits.y,float(j+1)/n)
			var y := _y((a+b)*0.5,2.38)
			h.box(a,y-2.85,-0.29,b-a,2.85,0.285,"r"+str(0xa19788))
			h.quad(Vector3(a,y-2.85,0),Vector3(b,y-2.85,0),Vector3(b,y,0),Vector3(a,y,0),
				"val_blocks",Vector3.BACK,[Vector2(a/1.76,1.64),Vector2(b/1.76,1.64),Vector2(b/1.76,0),Vector2(a/1.76,0)])
			h.box(a,y,-0.31,b-a,0.075,0.34,0x948673)
			h.box(a-0.09,y-2.85,-0.31,0.18,2.93,0.35,0xb7af9e)
	h._finca_door(gate,right-gate,top,GREEN,true,false,true)
	for x in [gate,right]:
		_pier(x,top+0.12)
		for y in [top-2.12,top-0.36]:
			h.box(x-0.071,y,-0.094,0.14,0.24,0.11,0x605e50)
	h.box(gate-0.30,top-0.44,0.04,0.064,3.54,0.065,METAL)
	h._bar(Vector2(gate-0.27,top+3.1),Vector2(gate-0.62,top+3.1),0.073,0.057,METAL)
	h._arroyo_wear(0,gate-0.18,0.23,0.009,0x958371,23)
	# Catastro 4500016 records the shed with zero floors. Its roof and
	# the small separate shelter are both visible on the orthophoto.
	_shed(Vector2(246.28,-703.43),Vector2(263.73,-693.42),13.40,4.13,"r"+str(0xc8b7a3))
	_shed(Vector2(279.64,-691.58),Vector2(285.26,-689.04),4.47,2.49,"brick_salmon")

func _eduardo() -> void:
	# Two rear elevations on Pedro García del Panzano. Leave the corner
	# and the existing passage north of the houses entirely untouched.
	for i in 2:
		var w := _frame(PGP[i],PGP[i+1])
		var roof: float = -18.82-h.base+6.37
		var y := _y(w/2,0.0)
		var upper := roof if i else y+2.55
		h.box(0,y-0.3,-0.07,w,upper-y+0.3,0.13,"brick_salmon")
		h.box(0,y-0.36,0.06,w,1.01,0.04,"r"+str(0xb7a692))
		h.box(0,y+0.65,0.055,w,0.055,0.058,CONCRETE)
		if i:
			for u in [0.18,w*0.49,w-0.24]:
				h.box(u,y+0.69,0.069,0.17,roof-y-0.69,0.026,CONCRETE)
			for by in [3.06,5.48]:
				h.box(0,y+by,0.066,w,0.17,0.021,CONCRETE)
			h.box(0,roof-0.21,0.065,w,0.21,0.04,"r"+str(0xc8c0af))
		else:
			h.box(0,upper,-0.12,w,0.064,0.24,TILE)
		h._arroyo_wear(0,w,0.29,0.114,0x9f907c,8)
	var last := Vector2(526.4,726.96)
	var width := _frame(last,PGP[0])
	_panels(0,width,2.29,"brick_salmon",TILE)

func _cabinet(p: Vector2,axis: Vector2) -> void:
	_frame(p,p+axis)
	var y := _y(0,0.0)
	h.box(-0.33,y-0.30,-0.19,0.66,0.68,0.38,0xc0ad8e)
	h.box(-0.31,y+0.38,-0.18,0.62,0.95,0.36,"r"+str(0xe4e0d4))
	h.box(-0.335,y+1.33,-0.20,0.67,0.052,0.4,0xc6c1af)
	h.box(-0.257,y+0.49,0.183,0.514,0.74,0.013,0x948d7e)
	h.box(-0.241,y+0.51,0.19,0.482,0.702,0.016,0xd2cfc0)
	for x in [-0.168,0.083]:
		h.box(x,y+0.983,0.204,0.087,0.115,0.018,0x4c4942)
	for j in 4:
		h.box(-0.162,y+0.57+0.041*j,0.205,0.324,0.014,0.014,0x79776d)
	h.box(0.149,y+0.795,0.205,0.038,0.039,0.017,METAL)

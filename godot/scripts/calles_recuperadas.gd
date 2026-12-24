extends RefCounted

# Tramos peatonales ausentes de la red de tráfico. En cada extremo se mide
# el corte con el bordillo vecino (x = a + b*z), no con el eje de la vía.
# Origen, dirección, corte inicial y final, centro y pendiente transversal
# en planta, semiancho, y límites exteriores del solado.
const ROAD := .056
const WALK := .073
const LANES := {
	"cipreses":[Vector2(-371.6513,-479.8296),Vector2(.4802235,-.8771462),Vector2(-.83,.19),Vector2(66.0,-.31),Vector2(-1.88,.035),4.3,-10.65,9.7],
	"concordia":[Vector2(414.0959,-227.4397),Vector2(.304033,-.9526615),Vector2(-1.52,-.046),Vector2(60.1,-.754),Vector2(-.4,.002),2.62,-4.73,3.88],
	"picasso":[Vector2(727.706,375.0514),Vector2(.9018325,.4320857),Vector2(-1.92,0),Vector2(33.07,0),Vector2(-.2,.005),2.39,-3.78,3.55],
	"velazquez":[Vector2(644.6363,549.1537),Vector2(.8995578,.4368018),Vector2(-2.66,0),Vector2(30.2,0),Vector2(-.09,0),1.87,-2.89,2.77]
}
# Sólo se renuevan los paños automáticos. Extremos originales, calle,
# número de paño, altura y cota de arranque de la cubierta menos altura.
const FRONTS := {
	Vector4(-374.66,-490.76,-376.15,-488.16): ["cipreses",0,3.6,14.43],
	Vector4(-376.18,-491.61,-377.66,-489.02): ["cipreses",1,6.7,14.59],
	Vector4(-374.72,-495.67,-376.83,-491.99): ["cipreses",2,6.7,14.42],
	Vector4(-372.62,-499.35,-374.72,-495.67): ["cipreses",3,6.7,14.18],
	Vector4(-368.91,-500.8,-370.45,-498.11): ["cipreses",4,3.6,13.8],
	Vector4(-370.43,-501.67,-371.96,-498.97): ["cipreses",5,6.7,13.94],
	Vector4(-367.37,-503.5,-368.91,-500.8): ["cipreses",6,4.0,13.62],
	Vector4(-368.89,-504.36,-370.43,-501.67): ["cipreses",7,7.1,13.76],
	Vector4(-367.43,-508.4,-369.54,-504.73): ["cipreses",8,7.1,13.55],
	Vector4(-365.33,-512.08,-367.43,-508.4): ["cipreses",9,6.7,13.28],
	Vector4(-361.62,-513.54,-363.16,-510.85): ["cipreses",10,3.6,12.92],
	Vector4(-363.14,-514.4,-364.68,-511.71): ["cipreses",11,6.7,13.03],
	Vector4(-360.08,-516.23,-361.62,-513.54): ["cipreses",12,4.0,12.74],
	Vector4(-361.6,-517.1,-363.14,-514.4): ["cipreses",13,7.1,12.86],
	Vector4(-360.14,-521.15,-362.25,-517.46): ["cipreses",14,7.1,12.66],
	Vector4(-358.04,-524.82,-360.14,-521.15): ["cipreses",15,6.78,12.43],
	Vector4(-354.33,-526.28,-355.87,-523.58): ["cipreses",16,3.68,12.14],
	Vector4(-355.85,-527.14,-357.39,-524.45): ["cipreses",17,6.78,12.22],
	Vector4(-352.79,-528.97,-354.33,-526.28): ["cipreses",18,3.68,12.01],
	Vector4(-354.31,-529.83,-355.85,-527.14): ["cipreses",19,6.78,12.1],
	Vector4(-352.91,-533.79,-354.97,-530.2): ["cipreses",20,6.78,11.98],
	Vector4(-360.11,-487.11,-358.49,-489.76): ["cipreses",21,6.86,13.21],
	Vector4(-361.6,-488.02,-359.98,-490.66): ["cipreses",22,3.76,13.33],
	Vector4(-357.85,-489.36,-355.63,-492.97): ["cipreses",24,6.86,13.0],
	Vector4(-355.63,-492.97,-353.42,-496.59): ["cipreses",26,6.86,12.79],
	Vector4(-354.05,-496.97,-352.43,-499.61): ["cipreses",27,6.86,12.61],
	Vector4(-355.54,-497.89,-353.92,-500.53): ["cipreses",28,3.76,12.72],
	Vector4(-352.43,-499.61,-350.81,-502.26): ["cipreses",29,7.1,12.44],
	Vector4(-353.92,-500.53,-352.3,-503.17): ["cipreses",30,4.0,12.55],
	Vector4(-350.17,-501.87,-347.95,-505.48): ["cipreses",32,7.1,12.24],
	Vector4(-347.95,-505.48,-345.73,-509.09): ["cipreses",34,7.18,12.04],
	Vector4(-346.37,-509.48,-344.75,-512.13): ["cipreses",35,7.18,11.88],
	Vector4(-347.86,-510.39,-346.24,-513.03): ["cipreses",36,4.08,11.96],
	Vector4(-344.75,-512.13,-343.13,-514.77): ["cipreses",37,7.18,11.75],
	Vector4(-346.24,-513.03,-344.62,-515.68): ["cipreses",38,4.08,11.83],
	Vector4(-342.49,-514.38,-340.27,-517.99): ["cipreses",40,7.18,11.6],
	Vector4(-340.49,-518.12,-338.86,-520.76): ["cipreses",41,6.78,11.5],
	Vector4(-342.41,-519.29,-340.78,-521.93): ["cipreses",42,3.68,11.58],
	Vector4(-338.86,-520.76,-334.9,-527.21): ["cipreses",44,6.78,11.38],
	Vector4(413.95,-241.82,413.13,-239.25): ["concordia",0,7.1,6.2],
	Vector4(414.76,-244.35,413.95,-241.82): ["concordia",1,7.1,6.51],
	Vector4(417.25,-252.07,414.76,-244.35): ["concordia",2,4.0,6.49],
	Vector4(420.2,-261.22,418.22,-255.1): ["concordia",3,5.5,6.86],
	Vector4(424.88,-275.74,420.2,-261.22): ["concordia",4,6.94,7.53],
	Vector4(422.88,-242.78,424.9,-249.12): ["concordia",5,4.08,5.55],
	Vector4(424.9,-249.12,427.09,-255.99): ["concordia",6,4.0,5.88],
	Vector4(427.09,-255.99,429.16,-262.47): ["concordia",7,6.94,6.05],
	Vector4(732.72,381.08,739.88,384.56): ["picasso",0,3.6,-10.49],
	Vector4(739.88,384.56,747.17,388.09): ["picasso",1,3.68,-10.58],
	Vector4(657.42,552.29,650.26,548.81): ["velazquez",0,7.1,-14.71],
	Vector4(647.92,553.62,650.9,555.06): ["velazquez",1,6.86,-15.32],
	Vector4(650.9,555.06,655.09,557.08): ["velazquez",2,6.86,-15.23],
	Vector4(655.08,557.08,662.38,560.62): ["velazquez",3,7.1,-15.42],
}

static func _limit(row: Array, end: int, offset: float) -> Vector2:
	var line: Vector2 = row[2+end]
	var centre: Vector2 = row[4]
	var x := (line.x+line.y*(centre.x+offset))/(1.0-line.y*centre.y)
	return Vector2(x,centre.x+x*centre.y+offset)

static func _world(row: Array, point: Vector2) -> Vector2:
	var axis: Vector2 = row[1]
	return row[0]+axis*point.x+axis.orthogonal()*-point.y

static func _outer(row: Array, end: int, sign_z: int) -> Vector2:
	var z: float = row[6 if sign_z<0 else 7]
	var line: Vector2 = row[2+end]
	return _world(row,Vector2(line.x+line.y*z,z))

static func plans() -> Array:
	var result := []
	for street in LANES:
		var row: Array = LANES[street]
		var land := PackedVector2Array([_outer(row,0,-1),_outer(row,1,-1),_outer(row,1,1),_outer(row,0,1)])
		var rings := []
		if street=="cipreses":
			for span in [[8.14,16.58,false],[22.8,31.28,false],[37.47,45.97,false],[52.15,56.26,false],
					[15.1,23.57,true],[29.8,38.23,true],[44.45,48.65,true],[51.8,59.15,true]]:
				var right: bool = span[2]
				var slope := .051 if right else .019
				var z := 4.22 if right else -8.0
				var a := _world(row,Vector2(span[0],z+slope*span[0]))
				var b := _world(row,Vector2(span[1],z+slope*span[1]))
				if right:
					var tmp := a
					a = b
					b = tmp
				var back := (b-a).normalized().orthogonal()*.18
				rings.append(PackedVector2Array([a,b,b+back,a+back]))
		result.append({"id":"calle_recuperada","street":street,"o":row[0],"u":Vector2.RIGHT,
			"base":MapData.height(row[0]),"len":1.0,"h":3.0,"cleared":land,"rings":rings})
	return result

var h
var street: String

func build(builder) -> void:
	h = builder
	street = h.def.street
	# Keep these two surfaces identifiable when the houses are merged.
	# The shared ground survey reads them back in both cache modes.
	h._mats["lane_walk"] = h.W.AspectoS.paving(h.W._tmat(0xdcd5c8,"pavement",2.0))
	h._mats["lane_road"] = h.W._tmat(0x77727a,"asphalt",3.0)
	h._tools["lane_walk"] = h.Acc.new()
	h._tools["lane_road"] = h.Acc.new()
	_paving(LANES[street])
	for ring in h.def.rings:
		_court(ring[0],ring[1])
	for ends in FRONTS:
		var spec: Array = FRONTS[ends]
		if spec[0]!=street:
			continue
		var a := Vector2(ends.z,ends.w)
		var axis := Vector2(ends.x,ends.y)-a
		h._yard_frame(a,axis)
		_front(axis.length(),spec[1],spec[2],spec[3]-h.base)
	_returns()
	h._xf = Transform3D.IDENTITY

# Las esquinas ya tienen fachada por la calle transversal. Sólo se
# visten sus lienzos ciegos, respetando la cubierta y el volumen.
func _returns() -> void:
	var sides := []
	match street:
		"picasso":
			sides = [[728.66,371.5,743.02,378.45,0x596889], [743.02,378.45,757.31,385.38,0x92674e],
				[732.72,381.08,725.67,377.67,0x956647],[754.32,391.55,747.17,388.09,0x94684e]]
		"concordia":
			sides = [[434.09,-277.9,429.16,-262.47,0xbb7444]]
		"velazquez":
			sides = [[669.54,564.1,662.38,560.62,0x9a704e],[664.71,555.83,671.88,559.3,0x956c4a]]
	for line in sides:
		var a := Vector2(line[0],line[1])
		var b := Vector2(line[2],line[3])
		h._yard_frame(a,b-a)
		var w := a.distance_to(b)
		var y: float = h._ground(w*.5,0,.07).y
		var tone: int = line[4]
		h.box(.015,y-.45,-.03,w-.03,.96,.064,h._mat(tone))
		h.box(.015,y+.49,0,w-.03,.055,.05,0xd3c0a3)
		h.box(0,y+2.55,.041,w,.034,.038,0x423934)
		h.box(w-.24,y-.28,.01,.084,2.95,.09,0x695b4a)
		for j in (2 if w>11 else 1):
			var x := w*(.22+j*.48) if w>11 else w*.48
			h.box(x-.08,y+.88,-.02,1.58,1.39,.08,"brick_red")
			h.box(x,y+.95,.05,1.42,1.22,.034,0x41372d)
			h.box(x+.05,y+1,.082,1.32,1.12,.025,0x344354)
			h.box(x+.06,y+1.49,.114,1.30,.64,.029,0xe3d6c1)
			h.box(x-.09,y+.87,.043,1.60,.07,.155,0xc3b09a)
			h.grille(x,y+.96,1.42,1.21,.105)
		if w>11:
			var x := w*.50
			h.box(x-.12,y-.32,-.02,1.41,2.72,.072,"brick_red")
			h.wood_door(x,y,1.17,2.29,.061,0x553320)
			h._cab(x+1.39,y+1.2,.38,.35)

func _paving(row: Array) -> void:
	var road := PackedVector2Array()
	for s in [-1,1]:
		var a := _limit(row,0,s*row[5])
		var b := _limit(row,1,s*row[5])
		var p := _world(row,a)
		var q := _world(row,b)
		var d := (q-p).normalized()
		if s<0:
			road.append_array([p-d*.58,q+d*.58])
		else:
			road.append_array([q+d*.58,p-d*.58])
		h._ugena_floor(PackedVector2Array([p,q,_outer(row,1,s),_outer(row,0,s)]),"lane_walk",WALK)
		h._yard_frame(p,d)
		var length := p.distance_to(q)
		var count := ceili(length/1.35)
		for j in count:
			var x := length*j/count
			var x1 := length*(j+1)/count
			_tile(x,x1,0,s*.15,.078,0xbfb8ab)
			_tile(x,x1,0,-s*.17,.061,0x928d89)
			var l: Vector3 = h._ground(x,0,.078)
			var r: Vector3 = h._ground(x1,0,.078)
			h.quad(l,r,r-Vector3.UP*.055,l-Vector3.UP*.055,0x99928a,Vector3.FORWARD*s)
		for x in [3.0,length-3.0]:
			_tile(x,x+.54,-s*.025,-s*.32,.064,0x565152)
			for k in 6:
				_tile(x+.043+k*.08,x+.085+k*.08,-s*.06,-s*.28,.067,0x282728)
		if street=="cipreses":
			for j in range(1,int(length/.46)-1):
				for k in 3:
					if (j+k)%2==0:
						_tile(j*.46,(j+1)*.46,s*(.16+k*.46),s*(.61+k*.46),.077,0xbc8b7b)
	h._ugena_floor(road,"lane_road",ROAD)

func _tile(x: float, xx: float,z: float,zz: float,y: float,colour: int) -> void:
	h.quad(h._ground(x,z,y),h._ground(xx,z,y),h._ground(xx,zz,y),h._ground(x,zz,y),colour,Vector3.UP)

func _court(a: Vector2,b: Vector2) -> void:
	h._yard_frame(a,b-a)
	var w := a.distance_to(b)
	var n := roundi(w/4.2)
	for j in n:
		var x := j*w/n
		var span := w/n
		var floor_y: float = h._ground(x+span*.5,0,.04).y
		var gate := x if j==0 else x+span-1.05
		var fence := x+1.05 if j==0 else x
		h.box(fence,floor_y-.27,-.17,span-1.05,1.04,.17,"brick_red")
		h.box(fence,floor_y+.74,-.2,span-1.05,.08,.23,0xcb9b74)
		h._rail(fence,span-1.05,-.09,floor_y+.8,1.01,0x49332b)
		h._rail(gate,1.05,-.09,floor_y,1.81,0x49332b)
		h.box(gate,floor_y-.12,-.12,1.05,.85,.063,0x513b31)
		h.box(gate+.8,floor_y+.94,-.03,.15,.04,.05,0xc5985a)
		for dx in [gate,gate+1.02,fence+(span-1.05 if j==0 else 0.0)]:
			h.box(dx-.052,floor_y-.18,-.16,.104,2.02,.16,0x402e26)

func _front(w: float, j: int, height: float, base: float) -> void:
	var top := base+height
	var y: float = h._ground(w*.5,0,.073).y
	var row := street=="cipreses"
	var upper := row and height>5 and w<3.6
	var paint = 0xfff6df
	var trim = 0xbc8a63
	var plinth = "stone"
	var wood := 0x60402a
	match street:
		"cipreses":
			paint = 0xe7bd7a if j<21 else 0xecc889
			plinth = "brick_red"
			wood = 0x442d1f
		"picasso":
			paint = 0xfffaf0 if j==0 else 0xc49b7a
			trim = "brick_red"
		"velazquez":
			paint = "brick_red" if j in [0,3] else 0xe8cfa1
			trim = 0xe8d7b8
		"concordia":
			paint = [0xe8af73,0xe8af73,0xf6e6c6,0xc6b188,0xe8d2a3,0xf1dfbc,0xf4e7d0,0xe8c185][j]
			plinth = h._mat(0xb27b58 if j<3 else 0x877466)
	var holes := []
	var low := []
	var garage := (row and height<5 and j not in [0,12,22,38]) or (street=="concordia" and j in [2,4,6])
	if not upper:
		var x := .24 if w<3.6 else .51
		if garage:
			var width := minf(3.35,w-x*2)
			var gate := Rect2(x,y-.22,width,2.73)
			holes.append(gate)
			low.append(Rect2(x,y-2,width,4.51))
			h.sheet_door(x,y-.21,width,2.72,0,0x293d32 if j%3!=1 else 0x68412e,.13)
			h.surround(gate,0,trim,.1,true)
			x += width+.54
		if (not row or height>5) and w-x>=1.38 and not (street=="concordia" and j==0) and not (street=="velazquez" and j==2):
			var door := Rect2(x,y-.24,1.19,2.62)
			holes.append(door)
			low.append(Rect2(x,y-2,1.19,4.38))
			h._inset_entry(door,wood,0xa15936 if street=="picasso" else trim)
			x += 1.68
		if w-x>=1.43:
			var count := maxi(1,roundi((w-x)/2.9))
			var span := (w-x-.2)/count
			for i in count:
				var width := minf(span-.36,1.68)
				var win := Rect2(x+span*(i+.5)-width*.5,y+.93,width,1.39)
				holes.append(win)
				h.window(win.position.x,win.position.y,width,1.39,0,.22+.17*((j+i)%5),wood,0xe8dcc1)
				h.grille(win.position.x,win.position.y,width,1.39,0)
				if not row:
					h.surround(win,0,trim,.075)
		h.wall(0,w,y-1.6,y+.69,.022,.08,low,plinth)
		if w>4:
			h._cab(.085,y+1.05,.29,.39)
	if height>5.9:
		var count := maxi(1,roundi(w/3.15))
		for i in count:
			var x := (i+.5)*w/count-.65
			var sill := top-2.46
			holes.append(Rect2(x,sill,1.30,1.47))
			h.window(x,sill,1.30,1.47,0,.35+.14*((i+j)%5),0xf3ebd4,0xe6ddc9)
			if not row and (i+j)%2==0:
				h._rail(x-.07,1.44,.095,sill-.05,.5,0x352f28)
	h.wall(0,w,minf(y-1.7,base-1.4),top,0,.28,holes,h._mat(paint))
	h.box(0,top-.17,-.03,w,.13,.25,0xf4deb7)
	h.box(0,top-.05,-.02,w,.08,.28,0xb4603a)
	if not row or height<5:
		h.box(0,y+2.86,.02,w,.036,.047,0x413731)
		if j%3==0:
			h.box(w-.13,y-.18,.015,.086,top-y+.05,.088,0x836452)

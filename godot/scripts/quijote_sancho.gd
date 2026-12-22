extends "res://scripts/parcela.gd"
## Don Quixote and Sancho, seen from Santa Ana. Two tiers of granite
## fieldstone and a rounded brick plinth. Coordinates in the island frame.
const Chara = preload("res://scripts/chara.gd")
const CENTRE := Vector2(892.15, 252.65)
const BRONZE := 0x805c33
const DARK := 0x392718
const GOLD := 0xb88e55
const COAT := 0x624326
const R := 7.22
const BASE := 1.18
var discs := 0

func build(world) -> void:
	W = world
	name = "QuijoteYSancho"
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	_frame(CENTRE, Vector2.RIGHT, MapData.height(CENTRE))
	_mats["lajas"] = Tex.mat("stone_wall@2.45", Color(0.81,0.84,0.88))
	_mats["tejar"] = Tex.mat("brick_wall_003@1.6", Color(1.0,0.86,0.75))
	for i in 64:
		var a := Vector2.from_angle(i * TAU / 64)
		var b := Vector2.from_angle((i + 1) * TAU / 64)
		var ca := ground(a.x * R, a.y * R)
		var cb := ground(b.x * R, b.y * R)
		var tint := 0xb54b3e if i % 2 else 0xfff6e2
		_ring(a,b,R,R,ca-0.09,cb-0.09,ca+0.135,cb+0.135,tint)
		_ring(a,b,R,R-0.24,ca+0.135,cb+0.135,ca+0.135,cb+0.135,tint)
		_ring(a,b,R-0.24,3.98,ca+0.126,cb+0.126,0.44,0.44,"lajas")
		_ring(a,b,3.98,3.98,0.44,0.44,0.63,0.63,"bordillo")
		_ring(a,b,3.98,3.8,0.63,0.63,0.63,0.63,"bordillo")
		tri(_at(a,3.8,0.625),_at(b,3.8,0.625),Vector3.UP*0.625,"lajas",Vector3.UP)
		_ring(a,b,R+0.12,R+0.25,ca+0.03,cb+0.03,ca+0.03,cb+0.03,0xf5f2e7)
		if i%4==0:
			var u := Vector2.from_angle((i+2)*TAU/64)
			var end := Vector2.from_angle((i+4)*TAU/64)
			var top := ground(u.x*R,u.y*R)+0.13
			var deck := _poly_deck(PackedVector2Array([a*R,end*R,end*3.88,a*3.88]), level+(top+0.44)*0.5)
			deck["grad"] = u*((top-0.44)/(R-3.98))
			MapData.decks.append(deck)
	MapData.decks.append(_poly_deck(oval(0,0,3.98,3.98,48),level+0.63))
	# A long racetrack-shaped podium. The two figures look down Santa Ana.
	var frame := Transform3D(Basis(Vector3.UP,-1.34),Vector3.ZERO)
	_xf = frame
	for i in 32:
		var a := _end(i)
		var b := _end((i+1)%32)
		var n := (b-a).orthogonal().normalized()
		var up := Vector3.UP
		quad(_at(a,1,0.6),_at(b,1,0.6),_at(b,1,1.12),_at(a,1,1.12),"tejar",Vector3(n.x,0,n.y))
		quad(_at(a,1.02,1.12),_at(b,1.02,1.12),_at(b,1.02,BASE),_at(a,1.02,BASE),"bordillo",Vector3(n.x,0,n.y))
		tri(_at(a,1.02,BASE),_at(b,1.02,BASE),up*BASE,"bordillo",up)
	solid(Vector3(0,0.5,0),Vector3(5.85,1.12,1.42),-1.34)
	_cast_pair(frame)
	home()
	for deg in [209.0,282.0,24.0,99.0]:
		var d := Vector2.from_angle(deg_to_rad(deg))
		var p := d * 6.48
		_xf = Transform3D(Basis(Vector3.UP,atan2(d.x,d.y)),_at(p,1,ground(p.x,p.y)+0.15))
		_roundel()
		discs += 1
	home()
	_commit()

func _at(d: Vector2, r: float, y: float) -> Vector3:
	return Vector3(d.x*r,y,d.y*r)

func _ring(a: Vector2,b: Vector2,r: float,s: float,ya: float,yb: float,za: float,zb: float,key) -> void:
	var n := Vector3(a.x*(za-ya),r-s,a.y*(za-ya)).normalized()
	if n.y < 0: n = -n
	quad(_at(a,r,ya),_at(b,r,yb),_at(b,s,zb),_at(a,s,za),key,n)

func _end(i: int) -> Vector2:
	return Vector2.from_angle((i%16)*PI/15.0-PI/2.0) * (0.78 if i<16 else -0.78) + Vector2(2.24 if i<16 else -2.24,0)

func _roundel() -> void:
	drum(Vector3.ZERO,0.033,0.033,0.52,0x737371,8)
	slab(oval(0,0.57,0.332,0.332,24),0.05,0.04,0xcacbc6)
	slab(oval(0,0.57,0.313,0.313,24),0.057,0,0x1759ae)
	for i in 3:
		var a := i*TAU/3.0+0.19
		var m := Vector2(0,0.57)
		var pts := PackedVector2Array()
		for j in 9:
			pts.append(m + Vector2.from_angle(a+j*0.16)*0.231)
		for j in range(8,-1,-1):
			pts.append(m + Vector2.from_angle(a+j*0.16)*0.175)
		slab(pts,0.069,0,0xfffcf4)
		var u := Vector2.from_angle(a+1.28)
		var tip := m+u*0.202
		slab(PackedVector2Array([tip-u*0.075,tip+u*0.075,tip-u.orthogonal()*0.126]),0.07,0,0xfffcf4)

# Pose two ordinary villagers, then keep only the cast figures, as at Cash Mover.
func _cast_pair(frame: Transform3D) -> void:
	var finishes := {}
	for tone in [DARK,COAT,BRONZE,GOLD]:
		var metal := StandardMaterial3D.new()
		metal.albedo_color = Parts.col(tone)
		metal.metallic = 0.7
		metal.roughness = 0.42
		metal.rim_enabled = true
		metal.rim = 0.4
		metal.emission_enabled = true
		metal.emission = Parts.col(tone)*0.7
		metal.emission_energy_multiplier = 0.3
		finishes[tone] = metal
	for knight in [true,false]:
		var who := Chara.new()
		who.setup({"skin":BRONZE,"hair":DARK,"shirt":BRONZE,"shoes":COAT,"socks":COAT,
				"eye_color":COAT,"shoe_type":1,"hair_style":10 if knight else 0,
				"build":0.81 if knight else 1.28,"top":0 if knight else 13,
				"face":11 if knight else 1,"eyes":0 if knight else 1,"brows":6 if knight else 5,
				"hat":"" if knight else "straw","hat_band":COAT})
		if knight:
			_knight(who)
		else:
			_squire(who)
		var figure := who.vis
		who.remove_child(figure)
		who.free()
		figure.name = "DonQuijote" if knight else "SanchoPanza"
		figure.transform = frame * Transform3D(Basis(Vector3.UP,0.12 if knight else -0.24),
				Vector3(-1.68 if knight else 1.68,BASE,0))
		figure.scale = Vector3.ONE*(1.24 if knight else 1.065)
		# Burnished ridges and dark recesses keep the eyes and clothes legible.
		for mi: MeshInstance3D in figure.find_children("*","MeshInstance3D",true,false):
			var mat := mi.material_override as StandardMaterial3D
			var tone := BRONZE
			if mat!=null:
				var tint := mat.albedo_color
				if tint.r<0.29:
					tone = DARK
				elif tint.r<0.45:
					tone = COAT
				elif tint.r>0.67 and tint.g>0.54:
					tone = GOLD
			mi.material_override = finishes[tone]
		Parts.merge_under(figure,[],true)
		add_child(figure)

func _sleeve(who: Chara, side: float, hand: Vector3) -> void:
	var start := Vector3(side*who._r(0.82)*0.86,0.81,0)
	var elbow := Vector3(side*(who._r(0.61)+0.108),0.59,hand.z*0.43)
	for p in [[start,elbow,0.112,COAT],[elbow,hand,0.093,COAT],[elbow.lerp(hand,0.63),elbow.lerp(hand,0.78),0.108,GOLD]]:
		var a: Vector3 = p[0]
		var b: Vector3 = p[1]
		var m := Parts.part("cyl",p[3],(a+b)*0.5,Vector3(p[2],a.distance_to(b),p[2]))
		m.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
		who.inner.add_child(m)
	who.inner.add_child(Parts.part("ball",COAT,elbow,Vector3.ONE*0.106))
	var palm := who._hl if side<0 else who._hr
	palm.position = hand

func _knight(who: Chara) -> void:
	# The barber's basin with its raised rim, long nose and pointed goatee.
	var helm := Node3D.new()
	helm.position = Vector3(0,1.713,0)
	helm.rotation.z = 0.106
	who.neck.add_child(helm)
	helm.add_child(Parts.part("cyl",GOLD,Vector3.ZERO,Vector3(0.596,0.041,0.53)))
	helm.add_child(Parts.part("ring_thin",GOLD,Vector3.UP*0.022,Vector3(0.605,0.29,0.54)))
	helm.add_child(Parts.part("dome",BRONZE,Vector3.ZERO,Vector3(0.424,0.269,0.424)))
	helm.add_child(Parts.part("dome",GOLD,Vector3.UP*0.054,Vector3(0.039,0.257,0.408)))
	who.neck.add_child(Parts.part("ball",BRONZE,Vector3(0,1.345,0.5),Vector3(0.046,0.086,0.063)))
	var beard := Parts.part("cone",DARK,Vector3(0,1.009,0.382),Vector3(0.11,0.306,0.072))
	beard.rotation.x = PI-0.18
	who.neck.add_child(beard)
	who._band(COAT,0.447,0.069)
	who._band(GOLD,0.304,0.031)
	for side in [-1,1]:
		who._add("ball",GOLD,Vector3(side*0.298,0.848,0),Vector3(0.171,0.105,0.201))
	_sleeve(who,-1,Vector3(-0.605,0.926,0.246))
	_sleeve(who,1,Vector3(0.442,0.719,0.294))
	var lance := Node3D.new()
	lance.position = who._hl.position
	lance.rotation.z = 0.107
	who.inner.add_child(lance)
	lance.add_child(Parts.part("cyl",COAT,Vector3.UP*0.37,Vector3(0.026,2.60,0.026)))
	lance.add_child(Parts.part("cyl",GOLD,Vector3.UP*1.63,Vector3(0.04,0.072,0.04)))
	lance.add_child(Parts.part("cone",GOLD,Vector3.UP*1.775,Vector3(0.066,0.238,0.041)))
	var shield := Node3D.new()
	shield.position = who._hr.position+Vector3(0,-0.064,0.134)
	shield.rotation.y = 0.22
	who.inner.add_child(shield)
	for row in [[GOLD,0.353,0.0],[COAT,0.324,0.019],[BRONZE,0.28,0.033]]:
		var disc := Parts.part("cyl",row[0],Vector3.BACK*row[2],Vector3(row[1],0.044,row[1]))
		disc.rotation.x = PI/2
		shield.add_child(disc)
	shield.add_child(Parts.part("ball",GOLD,Vector3.BACK*0.058,Vector3(0.108,0.108,0.068)))
	for i in 10:
		var d := Vector2.from_angle(i*TAU/10.0)
		shield.add_child(Parts.part("ball",GOLD,Vector3(d.x*0.302,d.y*0.302,0.045),Vector3.ONE*0.017))

func _squire(who: Chara) -> void:
	var pivot := Vector3.UP*1.38
	var tilt := Basis(Vector3.UP,-0.12)*Basis(Vector3.BACK,0.079)
	who.neck.transform = Transform3D(tilt,pivot-tilt*pivot)
	who.neck.add_child(Parts.part("ball",BRONZE,Vector3(0,1.335,0.509),Vector3(0.075,0.068,0.06)))
	who._band(DARK,0.474,0.098,0.036)
	# A wineskin held close to the waist, the stopper angled towards his companion.
	_sleeve(who,-1,Vector3(-0.362,0.709,0.537))
	_sleeve(who,1,Vector3(0.103,0.524,0.642))
	var skin := Node3D.new()
	skin.position = Vector3(-0.117,0.61,0.6)
	skin.rotation.z = 0.65
	who.inner.add_child(skin)
	skin.add_child(Parts.part("ball",COAT,Vector3.ZERO,Vector3(0.17,0.228,0.114)))
	skin.add_child(Parts.part("cone",COAT,Vector3.UP*0.168,Vector3(0.15,0.326,0.102)))
	skin.add_child(Parts.part("cyl",DARK,Vector3.UP*0.284,Vector3(0.052,0.118,0.051)))
	skin.add_child(Parts.part("cyl",GOLD,Vector3.UP*0.341,Vector3(0.062,0.049,0.062)))

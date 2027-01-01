extends "res://scripts/obra.gd"
## Spoil from clearing the river, dragged up by tractor. The only added
## collision is this pile, entirely above the north bank. No flight assist.
const P := preload("res://scripts/perfil_descenso.gd")
const ID := "descenso_amarguillo"
const F := P.AXIS
const R := Vector2(F.y,-F.x)
const EDGE := P.WIDTH*.5
const SHOULDER := 2.45
const AIR := 6.5
var props
var bloom: Dictionary
var reveal: Node3D
var base_y: float

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "DescensoAmarguillo"
	props.add_child(self)
	home()
	_mats["barro"] = W._tmat(0x93724f,"tierra",2.3)
	_mats["arena"] = W._tmat(0xc5ac82,"tierra",3.1)
	_mats["surco"] = W._tmat(0xa88b66,"tierra",1.9)
	var rng := RandomNumberGenerator.new()
	rng.seed = 71308
	for line in P.TRACKS:
		_tracks(line,rng)
	_fields(rng)
	_spoil(rng)
	_commit()
	_flower()

func _tracks(line: Array,rng: RandomNumberGenerator) -> void:
	var prev := PackedVector3Array()
	for i in line.size():
		var p: Vector2 = line[i]
		var f: Vector2 = (line[mini(i+1,line.size()-1)]-line[maxi(0,i-1)]).normalized()
		var row := PackedVector3Array()
		var wear := rng.randf_range(.15,.28)
		for w in [-rng.randf_range(1.7,2.18),-.86-wear,-.86+wear,.86-wear,.86+wear,rng.randf_range(1.7,2.18)]:
			row.append(MapData.at(p+f.orthogonal()*w,-.075))
		if i>0:
			for k in 5:
				quad(prev[k],prev[k+1],row[k+1],row[k],"surco" if k%2 else "arena",Vector3.UP)
		prev = row
		# Scattered stones on the scraped outer edges.
		for j in 5:
			var at := p+f.orthogonal()*rng.randf_range(1.76,2.55)*(-1 if j%2 else 1)+f*rng.randf_range(-1.6,1.6)
			ball(MapData.at(at,-.11),rng.randf_range(.07,.22),0xa48a69 if j%2 else 0xc3b495,.64,5,3)

func _fields(rng: RandomNumberGenerator) -> void:
	# Field edges are broken where the tractor crosses. Rough hedges and
	# low windrows of cleared stone still follow the direction of the furrows.
	for e in [[-720,287,-689,276.8],[-689,268,-663,281],[-667,290,-667,309],
			[-686,337,-680,353],[-673,356,-656,359],[-650,349,-634,350],[-642,358,-620,363]]:
		var a := Vector2(e[0],e[1])
		var b := Vector2(e[2],e[3])
		for i in 7:
			var p := a.lerp(b,(i+rng.randf())/7)
			for j in 6:
				var q := p+Vector2(rng.randf_range(-1.3,1.3),rng.randf_range(-.75,.75))
				if j<2 and i%3!=0:
					ball(MapData.at(q,.12),rng.randf_range(.58,1.06),0x6a763d if j else 0x829146,.85,7,4)
				else:
					ball(MapData.at(q,-.04),rng.randf_range(.2,.52),0x99805f if j%2 else 0xc2a984,.72,6,3)
	# Staff gauges by the ford, the gravel bar and the take-out.
	for p in [Vector2(-780,267.7),Vector2(-685,321.3),Vector2(-557,409.8)]:
		var foot := Vector3(p.x,MapData.foot(p)-.25,p.y)
		bar(foot,foot+Vector3.UP*2.35,.13,.14,0x635042)
		for k in 20:
			var offset := Vector3(-.092,k*.1+.31,0)
			var w := .18 if k%5 else .255
			box(foot.x+offset.x,foot.y+offset.y,foot.z-w*.5,.038,.1,w,0xfcf0d7 if k%2 else 0x42546a)
		box(foot.x-.09,foot.y+2.31,foot.z-.13,.18,.17,.26,0xc05830)

func _pt(x: float,z: float,y: float) -> Vector3:
	var p := P.LIP+R*x+F*z
	return Vector3(p.x,base_y+y,p.y)

# A single trapezoid for walking and a single convex hull for wheels.
# Separate shoulders would leave a hairline seam along the two ridges.
static func _height(d: Dictionary,p: Vector2) -> float:
	var rel := p-P.LIP
	var top: float = d.top+rel.dot(F)*P.RISE/P.RUN
	top -= maxf(absf(rel.dot(R))-EDGE,0.0)*P.RISE/SHOULDER
	return maxf(top,MapData.height(p))

func _spoil(rng: RandomNumberGenerator) -> void:
	var toe := P.LIP-F*P.RUN
	base_y = MapData.height(toe)-.02
	var centre := (toe+P.LIP)*.5
	var yaw := atan2(F.x,F.y)
	var wedge := StaticBody3D.new()
	wedge.collision_mask = 0
	var hull := ConvexPolygonShape3D.new()
	var half := P.RUN*.5
	var side := EDGE+SHOULDER
	hull.points = PackedVector3Array([Vector3(-EDGE,0,-half),Vector3(EDGE,0,-half),
		Vector3(-side,0,half),Vector3(side,0,half),Vector3(-EDGE,P.RISE,half),Vector3(EDGE,P.RISE,half)])
	var cs := CollisionShape3D.new()
	cs.shape = hull
	wedge.add_child(cs)
	wedge.transform = Transform3D(Basis(Vector3.UP,yaw),Vector3(centre.x,base_y,centre.y))
	add_child(wedge)
	props.ramps.append({"p":centre,"h":yaw,"width":P.WIDTH,"length":P.RUN,"height":P.RISE,"body":wedge,"descenso":true})
	var poly := PackedVector2Array([toe-R*EDGE,toe+R*EDGE,P.LIP+R*(EDGE+SHOULDER),P.LIP-R*(EDGE+SHOULDER)])
	var grade := F*P.RISE/P.RUN
	MapData.decks.append({"o":centre,"poly":poly,"r2":45.0,"top":base_y+P.RISE,"pisa":_height,"grad":grade,"fit_shoes":true})
	var cuts := [-EDGE,-1.73,-1.08,-.64,.64,1.08,1.73,EDGE]
	for i in cuts.size()-1:
		var l: float = cuts[i]
		var r: float = cuts[i+1]
		var key := "barro" if i==0 or i==6 else ("surco" if i%2==0 else "arena")
		quad(_pt(l,-P.RUN,-.04),_pt(r,-P.RUN,-.04),_pt(r,0,P.RISE-.04),_pt(l,0,P.RISE-.04),key,Vector3(-grade.x,1,-grade.y).normalized())
	var front := Vector3(F.x,0,F.y)
	quad(_pt(-EDGE,0,-.28),_pt(EDGE,0,-.28),_pt(EDGE,0,P.RISE-.04),_pt(-EDGE,0,P.RISE-.04),"barro",front)
	for s in [-1,1]:
		var inner: float = EDGE*s
		var outer: float = (EDGE+SHOULDER)*s
		var a := _pt(inner,-P.RUN,0)
		var b := _pt(inner,0,P.RISE)
		var c := _pt(outer,0,0)
		var face := (b-a).cross(c-a).normalized()
		var lower := Vector3.DOWN*.04
		tri(a+lower,b+lower,c+lower,"surco",face if face.y>0 else -face)
		tri(_pt(inner,0,-.28),b+lower,c+lower,"barro",front)
		tri(a+lower,c+lower,_pt(outer,-P.RUN,-.27),"barro",Vector3.UP)
		for j in 38:
			var z := rng.randf_range(-P.RUN,0)
			var x: float = (EDGE+SHOULDER*(1.0+z/P.RUN)+rng.randf_range(-.18,.74))*s
			ball(_pt(x,z,-.08),rng.randf_range(.12,.43),[0xa28466,0x806950,0xb29978][j%3],.65,7,4)
		# Whitewashed survey stakes at the edge, with a faded ochre band.
		_stake(_pt(inner,-.6,P.RISE*.89))
		_stake(MapData.at(P.TRACKS[1][0]+R*s*3.2,-.12))
	# Layered aggregate exposed on the cut face, away from the driving surface.
	for j in 88:
		var x := rng.randf_range(-4.9,4.9)
		var h := (1.0-maxf(absf(x)-EDGE,0)/SHOULDER)*P.RISE
		var y := rng.randf_range(-.18,h*.78)
		ball(_pt(x,.03,y),rng.randf_range(.18,.48),[0x8e795c,0x746656,0x9e8a70,0xb09d80][j%4],.66,6,4)

func _stake(p: Vector3) -> void:
	bar(p-Vector3.UP*.15,p+Vector3.UP*.65,.095,.095,0x695038)
	bar(p+Vector3.UP*.65,p+Vector3.UP*.88,.095,.095,0xe5dac2)
	bar(p+Vector3.UP*.88,p+Vector3.UP*1.04,.095,.095,0xbe4f25)

func _flower() -> void:
	reveal = Node3D.new()
	reveal.hide()
	add_child(reveal)
	var flower := preload("res://scripts/pickups.gd").saffron_mesh()
	var p := P.LIP+F*AIR
	flower.position = Vector3(p.x,base_y+P.RISE+.4,p.y)
	flower.scale *= 1.18
	reveal.add_child(flower)
	if props.game.pickups!=null:
		props.game.pickups.dress(flower)
	bloom = {"node":flower,"p":p,"id":ID,"hidden":true,"air_only":true}
	props.game.flowers.append(bloom)

func _physics_process(_dt: float) -> void:
	var g = props.game
	if g.player==null or bloom.get("gone",false):
		return
	var car = g.in_car
	var bike = g.recadera
	var motor: bool = car==null and bike!=null and bike.on_motorbike()
	if car==null and not motor:
		reveal.hide()
		return
	var pos: Vector3 = g.player.global_position if motor else car.global_position
	var delta := Vector2(pos.x,pos.z)-P.LIP
	var along := delta.dot(F)
	reveal.visible = along>-41 and along<AIR+3 and absf(delta.dot(R))<9 and pos.y>=base_y-.45
	if not reveal.visible or (delta-F*AIR).length_squared()>1.55:
		return
	var flying: bool = (bike.jump.flying and bike.jump.ramp.has("descenso")) if motor else car.airborne()
	if flying and absf(pos.y+.82-(bloom.node.position.y+.93))<1.12:
		g._take_flower(g.flowers.find(bloom))

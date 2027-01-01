extends "res://scripts/parcela.gd"
## Shared by Camino Hondo, the winery and the loading yard under the solar panels.
var props
var gates: Array
var race_open := false  # Las Avenidas. The leading cars can be a town away from the player.
var bloom: Dictionary
var reveal: Node3D

# A single triangulation for the visible crest, the wheel collision and the
# foot planes. A separate body under the lip lets the bike use salto_moto.
static func _floor_at(d: Dictionary,p: Vector2) -> float:
	return maxf(MapData.height(p), d.top+(p-d.o).dot(d.grad))

func _facet(a: Vector3,b: Vector3,c: Vector3,key,faces: PackedVector3Array) -> void:
	var n := (b-a).cross(c-a).normalized()
	if n.y<0:
		n = -n
		faces.append_array(PackedVector3Array([a,b,c]))
	else:
		faces.append_array(PackedVector3Array([a,c,b]))
	var poly := PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)])
	var o := poly[0]
	var r2 := maxf(o.distance_squared_to(poly[1]),o.distance_squared_to(poly[2]))+.1
	MapData.decks.append({"o":o,"top":a.y,"poly":poly,"r2":r2,"grad":-Vector2(n.x,n.z)/n.y,
		"pisa":_floor_at,"fit_shoes":true})
	tri(a,b,c,key,n)

func _collision(faces: PackedVector3Array,origin: Vector3,turn: float) -> StaticBody3D:
	var base := StaticBody3D.new()
	base.collision_mask = 0
	base.transform = Transform3D(Basis(Vector3.UP,turn),origin)
	var local := base.transform.affine_inverse()
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(local*faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	base.add_child(cs)
	add_child(base)
	return base

func _air_flower(id: String,p: Vector2,y: float) -> void:
	reveal = Node3D.new()
	reveal.hide()
	add_child(reveal)
	var flower := preload("res://scripts/pickups.gd").saffron_mesh()
	flower.position = Vector3(p.x,y,p.y)
	flower.scale *= 1.16
	reveal.add_child(flower)
	if props.game.pickups!=null:
		props.game.pickups.dress(flower)
	bloom = {"node":flower,"p":p,"id":id,"hidden":true,"air_only":true}
	props.game.flowers.append(bloom)

func _check_air_flower(g,car,pos: Vector3,p: Vector2,lip: Vector2,f: Vector2,air: float,tag: String) -> void:
	var bike = g.recadera
	var motor: bool = car==null and bike!=null and bike.on_motorbike()
	var rel := p-lip
	reveal.visible = (motor or car!=null) and not bloom.get("gone",false) and rel.dot(f)>-34 and rel.dot(f)<air+3 and absf(rel.cross(f))<10
	if not reveal.visible or p.distance_squared_to(bloom.p)>1.65:
		return
	var flying: bool = (bike.jump.flying and bike.jump.ramp.has(tag)) if motor else car.airborne()
	if flying and absf(pos.y+.82-(bloom.node.position.y+.93))<1.17:
		g._take_flower(g.flowers.find(bloom))

func _wheel_marks(path: Array) -> void:
	var prev := PackedVector3Array()
	for i in path.size()-1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i+1]
		var back: Vector2 = path[maxi(i-1,0)]
		var next: Vector2 = path[mini(i+2,path.size()-1)]
		var count := ceili(a.distance_to(b)/.85)
		for j in count+int(i==path.size()-2):
			var u := float(j)/count
			var p := a.cubic_interpolate(b,back,next,u)
			var n := p.direction_to(a.cubic_interpolate(b,back,next,u+.006)).orthogonal()
			var row := PackedVector3Array()
			var w := .125+.025*sin(2.31*p.x+p.y)
			for off in [-.84-w,-.84+w,.84-w,.84+w]:
				var q: Vector2 = p+n*off
				row.append(Vector3(q.x,MapData.foot(q)+.036,q.y))
			if not prev.is_empty():
				for k in [0,2]:
					quad(prev[k],prev[k+1],row[k+1],row[k],"marca",Vector3.UP)
			prev = row

func _sliding_gate(rail: Basis,centre: Vector3,w: float,h: float,panel: int,rib: int,rail_colour: int) -> void:
	var check := PhysicsShapeQueryParameters3D.new()
	var volume := BoxShape3D.new()
	volume.size = Vector3(w+.55,4.0,3.5)
	check.shape = volume
	check.transform = Transform3D(rail,centre+Vector3.UP*1.65)
	check.collision_mask = 2
	var gate := {"p":Vector2(centre.x,centre.z),"basis":rail,"check":check,"slide":0.0,"leaves":[]}
	var saved := body
	for s: int in [-1,1]:
		var leaf := AnimatableBody3D.new()
		leaf.collision_mask = 0
		var origin := centre+rail.x*(w*.25*s)
		leaf.transform = Transform3D(rail,origin)
		add_child(leaf)
		body=leaf
		var r := w*.25
		box(-r,0,-.045,r*2,h,.09,panel)
		for j in 16:
			box(-r+2*r*(j+.45)/16,0,-.062,.044,h,.124,rib)
		for dy in [.04,h-.12]:
			box(-r,dy,-.076,2*r,.08,.15,rail_colour)
		box(-s*(r-.16)-.05,1,-.078,.1,.18,.16,0xaf9969)
		solid(Vector3(0,h*.5,0),Vector3(2*r+.02,h+.12,.13))
		_commit_merged(leaf)
		gate.leaves.append([leaf,origin,rail.x*(r*2+.14)*s])
	body=saved
	gates.append(gate)

func _slide(door: Dictionary,p: Vector2,car,dt: float) -> void:
	var rel: Vector2 = p-door.p
	var d2 := rel.length_squared()
	if (race_open and door.slide==1) or (not race_open and d2>26*26 and door.slide==0):
		return
	var out := Vector2(door.basis.z.x,door.basis.z.z)
	var along := rel.dot(out)
	var near := race_open or (absf(rel.cross(out))<3.65 and along<3.6 and along> -12)
	if car!=null:
		var v := Vector2(car.linear_velocity.x,car.linear_velocity.z)
		near = near or (absf(v.dot(out))>2 and (rel+v*.85).length_squared()<32)
	if door.slide>0.0 and d2<9*9:
		near = true
	var slide := move_toward(door.slide,1.0 if near else 0.0,dt*(1.75 if near else .85))
	if slide==door.slide:
		return
	if not near and not get_world_3d().direct_space_state.intersect_shape(door.check,1).is_empty():
		return
	door.slide = slide
	for leaf in door.leaves:
		leaf[0].position = leaf[1]+leaf[2]*slide

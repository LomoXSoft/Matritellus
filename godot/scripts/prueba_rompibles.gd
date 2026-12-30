extends RefCounted

# Destructive, opt-in self-test on a freshly loaded town. Exercise the normal
# sweep and next-day repair, including the deferred trunk colliders. Batches
# keep the number of simultaneous rigid bodies bounded even in olive groves.
const BATCH := 128

class Impact:
	var spec := {}
	var vel := Vector2(9,0)
	var linear_velocity := Vector3(9,0,0)
	var r := 0.8
	var off := 1.0
	var h := PI/2.0
	var p := Vector2.ZERO

	func strike(props,at: Vector2) -> void:
		p = at-Vector2(off,0)-vel*0.05
		props.sweep(self)

var car := Impact.new()
var errors := 0
var graphics := DisplayServer.get_name()!="headless"

func _expect(ok: bool, what: String, p: Vector2) -> void:
	if not ok:
		if errors<16:
			print("ROMPIBLES error ",what," ",p)
		errors += 1

func _standing(pr,b,home: Transform3D) -> bool:
	if not is_instance_valid(b) or not b.freeze or not b.visible or b.collision_layer!=16 or b.collision_mask!=0:
		return false
	var at: Vector2 = b.get_meta("p")
	# A post may be parented to a rotated avenue hundreds of metres
	# from the origin. Allow for the physics round-trip to world space.
	if b.position.distance_to(home.origin)>0.001 or not b.basis.is_equal_approx(home.basis):
		return false
	if pr._grid.get(pr._key(at),[]).count(b)!=1:
		return false
	for child in b.get_children():
		if child is CollisionShape3D and child.shape!=null and not child.disabled:
			return true
	return false

func _tree(tree: Dictionary,down: bool) -> bool:
	if tree.down!=down or tree.shape.disabled!=down:
		return false
	for pair in [["tm","ti","xf_t"],["lm","leaf_i","xf_l"],["fm","fi","xf_l"]]:
		if pair[0]=="fm" and tree.get("fm")==null:
			continue
		var mm: MultiMesh = tree[pair[0]]
		var slot: int = tree[pair[1]]
		if mm==null or slot<0 or (graphics and slot>=mm.instance_count):
			return false
		if graphics:
			var pose := mm.get_instance_transform(slot)
			if down:
				if pose.origin.y> -49.0:
					return false
			elif not pose.is_equal_approx(tree[pair[2]]):
				return false
	return true

func _batch(t,g,items: Array,trees: bool,round_n: int) -> void:
	var pr = g.props
	var day: int = g.day_n
	var down := []
	var homes := []
	var cross = g.world.cruce
	for item in items:
		if trees:
			var tr: Dictionary = g.world.tree_info[item]
			if not tr.down:
				car.strike(pr,tr.p)
			_expect(tr.down,"tree missed",tr.p)
		else:
			var at: Vector2 = item.get_meta("p")
			if item.freeze:
				car.strike(pr,at)
			_expect(not item.freeze and item.collision_layer==32 and not pr._grid[pr._key(at)].has(item),"prop missed",at)
	# Count neighbours struck by the same bumper, too. The next batch may hit
	# them again, which must not let an old cleanup timer hide the new body.
	for d in pr._down:
		var b = d.b
		var pt: Vector2 = b.get_meta("p")
		down.append(b)
		homes.append(b.get_meta("home"))
		var generation := int(b.get_meta("knocks"))
		pr._tidy(b,generation-1)
		_expect(not b.freeze and b.visible,"stale timer",pt)
		if round_n==1:
			pr._tidy(b,generation)
			_expect(b.freeze and not b.visible and b.collision_layer==0,"cleanup",pt)
	var dropped: Array = pr._felled.duplicate()
	_expect(pr.mend(false)==0,"same-day repair",Vector2.ZERO)
	await t._frames(1)
	for d in dropped:
		var tr: Dictionary = g.world.tree_info[d.i]
		_expect(_tree(tr,true),"standing after impact",tr.p)
	g.day_n = day+1
	pr.mend(false)
	g.day_n = day
	await t._frames(1)
	for j in down.size():
		_expect(_standing(pr,down[j],homes[j]),"prop restoration",Vector2(homes[j].origin.x,homes[j].origin.z))
	for d in dropped:
		var tr: Dictionary = g.world.tree_info[d.i]
		_expect(_tree(tr,false) and not is_instance_valid(d.wreck),"tree restoration",tr.p)
	_expect(pr._down.is_empty() and pr._felled.is_empty(),"pending repairs",Vector2.ZERO)
	if cross!=null and cross.has_method("fallen"):
		_expect(cross.fallen().is_empty() and not cross.broken,"crossroads",Vector2.ZERO)

# An actual camera must prevent an overnight repair until it turns away.
func _watch(t,g,p: Vector2,dir: Vector2,tag: String) -> void:
	var pr = g.props
	var day: int = g.day_n
	var from := MapData.at(p+dir*6.4,2.4)
	var target := MapData.at(p,1.5)
	var cam: Camera3D = g.cam
	cam.global_position = from
	cam.look_at(target)
	cam.current = true
	await _photo(t,tag+"_antes")
	var count: int = pr.broken_count
	car.strike(pr,p)
	await _photo(t,tag+"_golpe")
	g.day_n = day+1
	pr.mend(false)
	var waiting := false
	for d in pr._down:
		waiting = waiting or p.distance_to(d.b.get_meta("p"))<0.01
	for d in pr._felled:
		waiting = waiting or p.distance_to(g.world.tree_info[d.i].p)<0.01
	t._check(pr.broken_count>count and g.sees(p) and waiting,"breakable objects | still in view "+tag)
	cam.look_at(from+(from-target))
	cam.reset_physics_interpolation()
	await t._frames(3)
	t._check(not g.sees(p),"breakable objects | out of sight "+tag)
	pr._process(pr.MEND_EVERY+0.1)
	g.day_n = day
	t._check(pr._down.is_empty() and pr._felled.is_empty(),"breakable objects | automatic repair "+tag)
	cam.look_at(target)
	await _photo(t,tag+"_vuelta")

func _photo(t,id: String) -> void:
	if not t.shots or not graphics:
		await t._frames(2)
		return
	await t._frames(8)
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/rotura_"+id+".jpg",0.95)

# Placements by the municipal crew are public props like any other. In
# particular the five recycling banks stand on top of the raised pavement.
func _street_checks(seen: Dictionary) -> void:
	const Street = preload("res://scripts/mobiliario_calles.gd")
	var expected := {}
	for row in Street.ADD:
		expected[row[1]] = row[0]
	var row_count := 0
	for b in seen:
		var p: Vector2 = b.get_meta("p")
		var kind: String = b.get_meta("kind")
		if expected.has(p) and expected[p] == kind:
			_expect(absf(b.position.y - MapData.foot(p)) < 0.01,"new furniture height",p)
			expected.erase(p)
		if kind == "container":
			_expect(not Street.NO_BAY.has(Vector2i(p.round())), "container in facade", p)
			if p.distance_to(Vector2(-214.17,-36.31)) < 4.2:
				_expect(absf(b.position.y - MapData.foot(p)) < 0.01, "Arroyuelo deck", p)
				row_count += 1
		if kind == "bench":
			_expect(p.distance_to(Vector2(-461.66,-676.22)) > 2.0, "bench at garage", p)
	_expect(row_count == 5, "Arroyuelo containers", Vector2(-214.17,-36.31))
	for p in expected:
		_expect(false,"missing " + expected[p],p)

func run(t,g) -> void:
	var pr = g.props
	var trees: Array = g.world.tree_info
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	await t._frames(4)
	pr.set_process(false)
	var by_kind := {}
	var by_tree := {}
	var cross = g.world.cruce
	var seen := {}
	var standing := []
	for i in trees.size():
		var tr: Dictionary = trees[i]
		if tr.down: # removed by the map builder, not by an impact
			continue
		standing.append(i)
		by_tree[tr.kind] = by_tree.get(tr.kind,0)+1
		_expect(pr._tree_grid.get(pr._key(tr.p),[]).count(i)==1 and _tree(tr,false),"initial tree",tr.p)
	for cell in pr._grid:
		for b in pr._grid[cell]:
			var kind = b.get_meta("kind")
			if kind=="maniqui":
				b.set_out(true)
			by_kind[kind] = by_kind.get(kind,0)+1
			_expect(not seen.has(b) and _standing(pr,b,b.transform),"initial prop",b.get_meta("p"))
			seen[b] = true
	if MapData.town == "":
		_street_checks(seen)
	print("ROMPIBLES trees ",standing.size()," cleared ",trees.size()-standing.size()," ",by_tree," props ",seen.size()," ",by_kind)
	t._check(errors==0 and not standing.is_empty() and not seen.is_empty(),"breakable objects | initial registration")
	const Clavel = preload("res://scripts/clavel_cruce.gd")
	await _watch(t,g,Clavel.cv(104.6,-9.6),Vector2(-0.98,0.2),"clavel")
	var trunk := preload("res://scripts/plazoleta_arcos.gd").TREE
	MapData.road_edge_dist(trunk)
	var dir: Vector2 = trunk.direction_to(MapData.seg_point(MapData.road_hit,trunk))
	await _watch(t,g,trunk,dir,"arbol")
	for b in seen:
		if b.get_meta("kind")=="cabina" and b.get_meta("p").distance_to(Vector2(109,-105))<5.0:
			await _watch(t,g,b.get_meta("p"),Vector2(-0.45,-0.89),"cabina")
			break
	t._check(errors==0,"breakable objects | registration and visibility")
	var blind: bool = g.dev_blind
	g.dev_blind = true
	for round_n in 2:
		var props := []
		for cell in pr._grid:
			for b in pr._grid[cell]:
				if not b.has_meta("on_knock"):
					props.append(b)
		for j in range(0,props.size(),BATCH):
			await _batch(t,g,props.slice(j,j+BATCH),false,round_n)
		if cross!=null and cross.has_method("fallen"):
			var parts := []
			for q in cross._parts:
				parts.append(q.body)
			await _batch(t,g,parts,false,round_n)
			for q in cross._parts:
				_expect(_standing(pr,q.body,q.body.transform),"signal replacement",q.p)
		print("ROMPIBLES furniture round ",round_n+1," errors ",errors)
		for j in range(0,standing.size(),BATCH):
			await _batch(t,g,standing.slice(j,j+BATCH),true,round_n)
		var total := 0
		for cell in pr._grid:
			total += pr._grid[cell].size()
		print("ROMPIBLES round ",round_n+1," errors ",errors," standing ",total)
		t._check(total==seen.size() and errors==0,"breakable objects | full cycle %d"%[round_n+1])
	g.dev_blind = blind
	pr.set_process(true)

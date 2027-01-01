extends RefCounted
## Distances along the existing Turleque road from Cipreses towards the
## fields. Positive offsets lie on the Ugena side. The two sides have
## different setbacks, openings and planting, even around the same bend.

const ROAD := "Carretera de Madridejos a Turleque"
const PINE_E := [86,110,118,125,134,144,153,163,197,254,265,280,292,300,314,336]
const PINE_W := [84,96,105,117,127,137,148,159,168,174,201,216,229,247,259,271,283,320,341]
const LIGHTS := [38,63,101,139,170,213,263,305,333]

# A centreline with a shared normal at each bend. The strips on either
# side meet at the same vertex even when they use different materials.
static func route() -> Curve2D:
	var line := Curve2D.new()
	for road in MapData.roads:
		if road.n==ROAD and MapData.nodes[road.p[0]].distance_to(Vector2(-524.4,-522.7))<1:
			for i in road.p:
				line.add_point(MapData.nodes[i])
			break
	return line

static func along(line: Curve2D,s: float) -> Vector2:
	return line.sample_baked(s-1.6).direction_to(line.sample_baked(s+1.6))

static func at(line: Curve2D,s: float,d: float) -> Vector2:
	return line.sample_baked(s)-along(line,s).orthogonal()*d

static func strip(line: Curve2D,a: float,b: float,d: float,e: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	var steps := ceili((b-a)/3.0)
	for i in steps+1:
		ring.append(at(line,lerpf(a,b,float(i)/steps),d))
	for i in range(steps,-1,-1):
		ring.append(at(line,lerpf(a,b,float(i)/steps),e))
	return ring

# Opening in the return wall behind the roadside shed (local street distance, offset).
static func aspas_gate(line: Curve2D) -> PackedVector2Array:
	var a := at(line,257,-31)
	var b := at(line,245,-10.2)
	return PackedVector2Array([a.lerp(b,.32),a.lerp(b,.58)])

static func plan() -> Dictionary:
	var line := route()
	if line.get_baked_length()<347.0:
		return {}
	var grove := []
	for side in [-1,1]:
		for s in PINE_E if side>0 else PINE_W:
			var offset := 5.51 if side>0 else 6.62+0.38*cos(s*3.1)
			if side>0 and s>248:
				offset = 6.39
			var p := at(line,s,offset*side)
			var size := 0.78+0.18*sin(s*0.84)+0.085*cos(s*1.12)
			grove.append([p.x,p.y,3,size,s*0.87])
	for s in [192,208,237]:
		var p := at(line,s,6.12)
		grove.append([p.x,p.y,0,1.08,s*0.44])
	var lamps := []
	for s in LIGHTS:
		var p := at(line,s,5.19 if s<180 else 5.52)
		lamps.append([p,along(line,s).orthogonal()])
	var signs := []
	for row in [[51,5.05,"hump"],[67,5.12,"walk"],[129,-5.83,"hump"],[269,-6.14,"limit"]]:
		signs.append([at(line,row[0],row[1]),along(line,row[0])*(-signf(row[1])),row[2]])
	# Endpoints run from left to right as seen from outside. The gap
	# between 184 and the existing sheds carries an uncharted dirt lane.
	var west := [
		at(line,82,-10.9),at(line,99,-10.4),at(line,120,-10.16),
		at(line,144,-10.12),at(line,165,-9.93),at(line,184,-9.65)]
	var east := [Vector2(-559.16,-679.03),at(line,146,8.05),
		at(line,130,8.29),at(line,118,8.41),Vector2(-537.56,-624.15)]
	var north := [at(line,245,-10.2),at(line,268,-10.32),at(line,289,-10.35),at(line,306,-10.7)]
	# Front, end, height, finish, then optional doors (offset, width,
	# colour, height). Leave the actual driveways between plots open.
	var gate := aspas_gate(line)
	var walls := [
		[Vector2(-568.46,-602.2),west[0],2.65,"brick_red"],
		[west[0],west[1],2.71,"brick_red"],
		[west[1],west[2],2.79,"brick_red",[[10.1,4.55,0x67696a,2.88]]],
		[west[2],west[3],2.81,"brick_red"],
		[west[3],west[4],2.84,"brick_red",[[6.25,1.32,0x695b51,2.46],[8.46,4.88,0x525657,3.04]]],
		[west[4],west[5],2.85,"brick_red",[[12.91,4.73,0x727274,3.31]]],
		[west[5],at(line,186,-38),2.87,"brick_red",[[15.3,3.2,0x556d61,2.75]]],
		[at(line,192.9,-29),Vector2(-594.65,-701.2),2.68,"brick_red"],
		[east[0],east[1],2.53,"ochre"],
		[east[1],east[2],2.49,"ochre",[[8.72,3.41,0x446353,2.72]]],
		[east[2],east[3],2.53,"brick_red"],
		[east[3],east[4],2.67,"brick_red",[[11.1,4.1,0x873828,3.05]]],
		[at(line,257,-31),gate[0],2.3,"brick_red"],
		[gate[1],north[0],2.3,"brick_red"],
		[north[0],north[1],2.34,"brick_red"],
		[north[1],north[2],2.59,"brick_red"],
		[north[2],north[3],3.05,"brick_red",[[6.19,4.5,0x5c6166,3.27],[11.03,4.83,0x626568,3.19]]],
		[north[3],at(line,305,-23),2.65,"brick_red"]
	]
	return {"id":"turleque","o":at(line,180,0),"u":Vector2.RIGHT,"len":348.0,"h":3.0,
		"base":MapData.height(at(line,180,0)),"line":line,"grove":grove,"lamps":lamps,
		"signs":signs,"walls":walls,"cleared":strip(line,79,342,-10.65,8.36),
		"fit_trees":fit_trees}

# Change the existing instances, not the shared meshes. Their rest poses
# must also be used when a felled tree returns or a square gets rebuilt.
static func fit_trees(world,first: int,grove: Array) -> void:
	for i in grove.size():
		var row: Array = grove[i]
		var tree: Dictionary = world.tree_info[first+i]
		if row[2]!=3 or not tree.p.is_equal_approx(Vector2(row[0],row[1])):
			continue
		var sway := Vector3(sin(row[4]*1.7),0.0,cos(row[4]))*0.67
		var stem: Transform3D = tree.xf_t
		var leaves: Transform3D = tree.xf_l
		var stretch := 0.91+0.17*sin(row[4])
		var dy := (stretch-1.0)*4.2
		stem.basis.y += sway+Vector3.UP*dy
		stem.origin += (sway+Vector3.UP*dy)*0.5
		leaves.origin += sway+Vector3.UP*(dy+0.36)
		leaves.basis = leaves.basis.scaled_local(Vector3(0.79,1.42,0.83))
		tree.xf_t = stem
		tree.xf_l = leaves
		tree.tm.set_instance_transform(tree.ti,stem)
		tree.lm.set_instance_transform(tree.leaf_i,leaves)

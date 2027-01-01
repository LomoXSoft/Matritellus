extends RefCounted
## Earned shapes are a property of the rendered look, never an index in
## Creator. The original build stays in the look even in the changing room.
const TERNESCO := "ternesco"
const MAZAO := "mazao"

# Each ring gives (height, half width, half depth, forward offset) in metres.
# The same section planes cut the torso, clothes, prints and swim stripes.
const ROUND := [
	Vector4(0.245,0.495,0.471,0.021), Vector4(0.33,0.589,0.547,0.046),
	Vector4(0.46,0.655,0.611,0.081), Vector4(0.59,0.654,0.623,0.089),
	Vector4(0.72,0.596,0.565,0.069), Vector4(0.84,0.512,0.47,0.044),
	Vector4(0.935,0.413,0.374,0.022), Vector4(0.995,0.333,0.325,0.008)]
const STRONG := [
	Vector4(0.245,0.364,0.356,0.0), Vector4(0.405,0.32,0.302,0.0),
	Vector4(0.51,0.314,0.291,0.007), Vector4(0.645,0.425,0.339,0.009),
	Vector4(0.775,0.544,0.391,0.017), Vector4(0.88,0.581,0.402,0.017),
	Vector4(0.945,0.54,0.373,0.013), Vector4(0.995,0.404,0.325,0.0)]
const LIMIT := 160
static var _cache := {}

static func profile(look: Dictionary) -> String:
	var name: String = look.get("physique","")
	return name if name in [TERNESCO,MAZAO] else ""

static func hand_size(shape: String) -> Vector3:
	return Vector3(0.151,0.149,0.151) if shape==TERNESCO else Vector3(0.149,0.16,0.148)

static func hand_x(shape: String,pad: float) -> float:
	return (0.735 if shape==TERNESCO else 0.626)+pad*0.92

# Transform the existing cone coordinates, preserving relief (buttons, seams)
# and keeping textures on their own panels even where a long triangle spans
# the whole shirt. The thin and normal characters never go through this path.
static func _section(rings: Array,y: float) -> Vector3:
	var h := clampf(y,0.245,0.995)
	var i := 1
	while h>rings[i].x and i<rings.size()-1:
		i+=1
	var a: Vector4 = rings[i-1]
	var b: Vector4 = rings[i]
	var section := a.lerp(b,(h-a.x)/(b.x-a.x))
	var base := 0.44-(h-0.245)*0.18667
	return Vector3(section.y/base,section.w,section.z/base)

class GarmentPanel:
	var points: PackedVector3Array
	var normals: PackedVector3Array
	var uv: PackedVector2Array
	var uv2: PackedVector2Array
	var colors: PackedColorArray
	var indices: PackedInt32Array
	var edges := {}

	func _init(a: Array,xf: Transform3D) -> void:
		points = xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		if a[Mesh.ARRAY_NORMAL]!=null:
			normals = a[Mesh.ARRAY_NORMAL]
		if a[Mesh.ARRAY_TEX_UV]!=null:
			uv = a[Mesh.ARRAY_TEX_UV]
		if a[Mesh.ARRAY_TEX_UV2]!=null:
			uv2 = a[Mesh.ARRAY_TEX_UV2]
		if a[Mesh.ARRAY_COLOR]!=null:
			colors = a[Mesh.ARRAY_COLOR]
		if a[Mesh.ARRAY_INDEX]!=null:
			indices = a[Mesh.ARRAY_INDEX]
		else:
			indices = PackedInt32Array(range(points.size()))

	func _edge(i: int,j: int,h: float) -> int:
		var key := Vector2i(mini(i,j),maxi(i,j))
		if edges.has(key):
			return edges[key]
		var f := (h-points[i].y)/(points[j].y-points[i].y)
		var k := points.size()
		points.append(points[i].lerp(points[j],f))
		if not normals.is_empty():
			normals.append(normals[i].lerp(normals[j],f).normalized())
		if not uv.is_empty():
			uv.append(uv[i].lerp(uv[j],f))
		if not uv2.is_empty():
			uv2.append(uv2[i].lerp(uv2[j],f))
		if not colors.is_empty():
			colors.append(colors[i].lerp(colors[j],f))
		edges[key] = k
		return k

	func cut(h: float) -> void:
		edges.clear()
		var result := PackedInt32Array()
		for n in range(0,indices.size(),3):
			var a := indices[n]
			var b := indices[n+1]
			var c := indices[n+2]
			var lo := minf(points[a].y,minf(points[b].y,points[c].y))
			var hi := maxf(points[a].y,maxf(points[b].y,points[c].y))
			if h<=lo+0.00001 or h>=hi-0.00001:
				result.append(a)
				result.append(b)
				result.append(c)
				continue
			var lower := PackedInt32Array()
			var upper := PackedInt32Array()
			var prev := c
			for i: int in [a,b,c]:
				var y := points[i].y-h
				var last := points[prev].y-h
				if y*last<0 and absf(y)>0.00001 and absf(last)>0.00001:
					var v := _edge(prev,i,h)
					lower.append(v)
					upper.append(v)
				if y<=0.00001:
					lower.append(i)
				if y>=-0.00001:
					upper.append(i)
				prev = i
			for poly in [lower,upper]:
				for j in range(1,poly.size()-1):
					result.append(poly[0])
					result.append(poly[j])
					result.append(poly[j+1])
		indices = result

	func arrays() -> Array:
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = points
		out[Mesh.ARRAY_INDEX] = indices
		if not normals.is_empty():
			out[Mesh.ARRAY_NORMAL] = normals
		if not uv.is_empty():
			out[Mesh.ARRAY_TEX_UV] = uv
		if not uv2.is_empty():
			out[Mesh.ARRAY_TEX_UV2] = uv2
		if not colors.is_empty():
			out[Mesh.ARRAY_COLOR] = colors
		return out

# Project one anchor onto the fitted garment. Hard objects keep their own
# proportions even where the garment changes width sharply.
static func mount(shape: String,p: Vector3) -> Vector3:
	var s := _section(ROUND if shape==TERNESCO else STRONG,p.y)
	return Vector3(p.x*s.x,p.y,p.z*s.z+s.y)

static func _fit(source: Mesh,xf: Transform3D,shape: String,camera: bool) -> ArrayMesh:
	var key := [source.get_instance_id(),xf,shape,camera]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	var rings := ROUND if shape==TERNESCO else STRONG
	var bounds := xf*source.get_aabb()
	var inv := xf.affine_inverse()
	var to_body := inv.basis.transposed()
	var to_mesh := xf.basis.transposed()
	var housing := Transform3D.IDENTITY
	if camera:
		# The strap and housing share the black surface of cuello_camara.
		# Keep the lens circular. Pivot the case at its back plate.
		var back := Vector3(0,0.658,0.371)
		var rot := Basis(Vector3.RIGHT,-0.39 if shape==TERNESCO else 0.61).scaled(Vector3.ONE*1.14)
		housing = inv*Transform3D(rot,mount(shape,xf*back)-rot*back)
	for surface in source.get_surface_count():
		var panel := GarmentPanel.new(source.surface_get_arrays(surface),xf)
		for ring: Vector4 in rings:
			if ring.x>bounds.position.y+0.012 and ring.x<bounds.end.y-0.012:
				panel.cut(ring.x)
		var samples := {}
		for i in panel.points.size():
			var p := panel.points[i]
			if camera and p.y<=0.72:
				panel.points[i] = housing*(inv*p)
				if not panel.normals.is_empty():
					panel.normals[i] = (housing.basis*panel.normals[i]).normalized()
				continue
			if not samples.has(p.y):
				samples[p.y] = [_section(rings,p.y),(_section(rings,p.y+0.025)-_section(rings,p.y-0.025))/0.05]
			var s: Vector3 = samples[p.y][0]
			panel.points[i] = inv*Vector3(p.x*s.x,p.y,p.z*s.z+s.y)
			if not panel.normals.is_empty():
				# Inverse transpose of the local stretch, including the belly slope.
				var slope: Vector3 = samples[p.y][1]
				var normal := to_body*panel.normals[i]
				normal.x /= s.x
				normal.z /= s.z
				normal.y -= normal.x*p.x*slope.x+normal.z*(p.z*slope.z+slope.y)
				panel.normals[i] = (to_mesh*normal).normalized()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,panel.arrays())
		out.surface_set_material(surface,source.surface_get_material(surface))
	if _cache.size()>=LIMIT:
		_cache.clear()
	_cache[key] = out
	return out

# Bottoms are separate pieces. Tuck only the top, before the physique pass,
# so a zip or pocket cannot show through trousers on any of the five builds.
const BELT_EDGE := 0.491
static func _tucked(source: Mesh,xf: Transform3D,radius: float) -> Mesh:
	var key := [source.get_instance_id(),xf,radius]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	var inv := xf.affine_inverse()
	for surface in source.get_surface_count():
		var panel := GarmentPanel.new(source.surface_get_arrays(surface),xf)
		panel.cut(0.55) # Preserve the shape and UVs above this short fold.
		panel.cut(BELT_EDGE)
		for i in panel.points.size():
			var p := panel.points[i]
			if p.y<=BELT_EDGE+0.00001:
				# Fold the hidden hem inside the belt, including coat tails,
				# pockets and prints. It must not reach down into the trousers.
				var under := p.y<BELT_EDGE-0.00001
				p.y = maxf(p.y,BELT_EDGE-0.016)
				var limit := radius-0.016 if under else radius
				var xz := Vector2(p.x,p.z).limit_length(limit)
				p = Vector3(xz.x,p.y,xz.y)
			panel.points[i] = inv*p
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,panel.arrays())
		out.surface_set_material(surface,source.surface_get_material(surface))
	if _cache.size()>=LIMIT:
		_cache.clear()
	_cache[key] = out
	return out

static func tuck_since(c,first: int,seam: float) -> void:
	var radius: float = c._r(BELT_EDGE)+seam*c._girth
	for i in range(c.inner.get_child_count()-1,first-1,-1):
		var part := c.inner.get_child(i) as MeshInstance3D
		if part==null: continue
		var bounds := part.transform*part.mesh.get_aabb()
		if bounds.position.y>=BELT_EDGE: continue
		if bounds.end.y<=BELT_EDGE:
			part.free()
			continue
		var fitted := _tucked(part.mesh,part.transform,radius)
		_replace_mesh(part,fitted)

static func _replace_mesh(part: MeshInstance3D, fitted: Mesh) -> void:
	var overrides := []
	for si in part.mesh.get_surface_count():
		overrides.append(part.get_surface_override_material(si))
	part.mesh = fitted
	for si in overrides.size():
		if overrides[si]!=null:
			part.set_surface_override_material(si,overrides[si])

static func fit_since(c,first: int) -> void:
	if c.physique=="":
		return
	for i in range(first,c.inner.get_child_count()):
		var part := c.inner.get_child(i) as MeshInstance3D
		if part==null or part.mesh==null or part.has_meta("fitted_rigid"):
			continue
		_replace_mesh(part,_fit(part.mesh,part.transform,c.physique,part.has_meta("camera_strap")))

# The skull is local to its centre. Ink and facial hair use body space.
static var _cheeks := {}
static func cheek_point(p: Vector3) -> Vector3:
	var amount := smoothstep(-0.02,0.26,-p.y)*smoothstep(0.13,0.355,absf(p.x))
	return Vector3(p.x*(1.0+0.125*amount),p.y,p.z*(1.0+0.035*amount))

static func cheeks(source: Mesh,centre_y := 1.38) -> ArrayMesh:
	if _cheeks.has(source):
		return _cheeks[source]
	var centre := Vector3.UP*centre_y
	var result := ArrayMesh.new()
	for i in source.get_surface_count():
		var arrays := source.surface_get_arrays(i)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for j in points.size():
			points[j] = centre+cheek_point(points[j]-centre)
		arrays[Mesh.ARRAY_VERTEX] = points
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	_cheeks[source] = result
	return result

extends RefCounted
## The look of 0.6.3 (the user, 23 Dec 2026: «Poco esfuerzo en lo que más impresiona. La luz, los materiales, los
## árboles y el suelo se ven en todas las calles»). Pieces every street shares. APPROVED by the user on 23 Dec 2026
## («Me gusta. Visto bueno. Se ve bastante mejor»), so they are on; to compare:   --sin-aspecto   turns all of them
## off,   --aspecto=suelo,arboles,luz,fachadas   leaves only those named
##
##   suelo    the asphalt and the slabs of world.gd's _tmat in larger painted pictures (tools/aspecto_tex.py): 16 and 8 m
##            before they repeat instead of 3 and 2, with grit, a repair here and there, each slab of its own shade
##   arboles  crowns made of lobes in place of the 12-sided balls, darker in their hollows and below, with loose leaves
##            breaking the outline on a computer; each tree of a slightly different green; tapered trunks with branches
##   luz      see luz.gd
##   fachadas the wear of the houses' walls and the age of their tiles (0.6.4, APPROVED by the user on 24 Dec 2026)

const Parts = preload("res://scripts/parts.gd")
const ROADS := [0x77727a, 0x6f6c73, 0x6a686e, 0x6a6b6c]      # (the greys the streets and the car parks are laid in)
static var _on := {}
static var _read := false
static var _texs := {}

static func on(what: String) -> bool:
	if not _read:
		_read = true
		_on = {"suelo": true, "arboles": true, "luz": true, "fachadas": true}
		for a: String in OS.get_cmdline_user_args():
			if a == "--sin-aspecto":
				_on = {}
			elif a.begins_with("--aspecto="):
				_on = {}
				for k in a.trim_prefix("--aspecto=").split(","):
					_on[k] = true
	return _on.has(what)

static func phone() -> bool:
	# (--mallas-movil: the phone's package has its hand-built places made on a computer, tools/caches_envio.py)
	return OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--presets-movil") or OS.get_cmdline_user_args().has("--mallas-movil")

static func _pic(name: String) -> Texture2D:
	if not _texs.has(name):
		var path := "res://assets/aspecto/%s.png" % name
		if ResourceLoader.exists(path):
			_texs[name] = load(path)
		else:                                     # (a new picture, not brought into the project yet)
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			img.generate_mipmaps()
			_texs[name] = ImageTexture.create_from_image(img)
	return _texs[name]

## a grey of asphalt, new or worn: all of them wear the same picture, each with its own shade (the user, 25 Dec 2026: «el
## asfalto es distinto y creo que puede ser un problema extendido en otras zonas»: those not in ROADS kept the old one)
static func greyish(hex: int) -> bool:
	var c := Color.hex((hex << 8) | 0xff)
	return hex in ROADS or (c.s < 0.12 and c.v > 0.28 and c.v < 0.66)

## world.gd _tmat's material for that colour and texture, dressed for the new look (the same material, the same cost)
static func dress(m: StandardMaterial3D, hex: int, kind: String, metres: float) -> void:
	var slab := kind == "pavement"
	if not on("suelo") or not (slab or (kind == "asphalt" and greyish(hex))):
		return
	m.albedo_texture = _pic("acera" if slab else "asfalto")
	# (a tile of 'pavement' is 4 x 4 slabs and the new picture 16 x 16: every place keeps the size of its slabs)
	m.uv1_scale = Vector3.ONE / (metres * 4.0 if slab else 16.0)
	if not phone():      # (big blotches over it, so that the picture's own repeat does not show down a long street)
		m.detail_enabled = true
		m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
		m.detail_albedo = _pic("manchas")
		m.uv2_triplanar = true
		m.uv2_world_triplanar = true
		m.uv2_scale = Vector3.ONE / 47.0

## The town's own pavement (0xdcd5c8, "pavement"), street by street: chequers of cream and red-brown where the real
## street has them, plain slabs elsewhere (the user, 23 Dec 2026: «algunas aceras son de cuadrados grises y otras de
## damero»), always laid along the street. Which, and which way: assets/aspecto/aceras_mapa.png, a byte a metre, made
## by tools/aceras_mapa.py from the houses' own photos. Three chequers fit against two ordinary slabs. Both patterns
## meet at the joint of a whole metre, even when the street crosses the plan diagonally. The places built by hand keep the paving they were given.
const PAVING := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D slabs : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plan : filter_nearest, repeat_disable;
uniform sampler2D blots : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 origin;
uniform vec3 tint : source_color;
uniform vec3 cream : source_color;
uniform vec3 dark : source_color;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	ivec2 c = ivec2(floor(wp.xz - origin));
	ivec2 n = textureSize(plan, 0);
	int v = 0;
	if (c.x >= 0 && c.y >= 0 && c.x < n.x && c.y < n.y) {
		v = int(texelFetch(plan, c, 0).r * 255.0 + 0.5);
	}
	float a = float(v & 127) * (1.5707963 / 128.0);
	mat2 turn = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a)));      // (the street's direction becomes x)
	vec2 metres = turn * wp.xz;
	// Read the kind of paving at the centre of a complete row, in street
	// coordinates. Never split a red tile on the world grid at a crossing.
	vec2 mid = (floor(metres) + 0.5) * turn;
	ivec2 cell = ivec2(floor(mid - origin));
	if (cell != c && cell.x >= 0 && cell.y >= 0 && cell.x < n.x && cell.y < n.y) {
		v = int(texelFetch(plan, cell, 0).r * 255.0 + 0.5);
	}
	float scale = v >= 128 ? 3.0 : 2.0;
	vec2 dx = turn * dFdx(wp.xz) * scale;
	vec2 dy = turn * dFdy(wp.xz) * scale;
	vec2 p = metres * scale;
	vec3 col = textureGrad(slabs, p / 16.0, dx / 16.0, dy / 16.0).rgb * 1.10;
	if (v >= 128) {
		vec2 w = max(abs(dx) + abs(dy), vec2(0.001));
		// The shallow grooves on the small pressed tiles, only up close.
		float footprint = max(w.x, w.y);
		if (footprint < 0.09) {
			vec2 groove = abs(fract(p * 6.0 + 0.5) - 0.5);
			float relief = 1.0 - smoothstep(0.01, 0.07 + footprint * 2.0, min(groove.x, groove.y));
			col *= 1.0 - 0.16 * relief * (1.0 - smoothstep(0.012, 0.09, footprint));
		}
		vec2 i = 2.0 * (abs(fract((p - 0.5 * w) * 0.5) - 0.5) - abs(fract((p + 0.5 * w) * 0.5) - 0.5)) / w;
		col *= mix(dark, cream, 0.5 - 0.5 * i.x * i.y);
	} else {
		col *= tint;
	}
#ifdef BLOTS
	col *= texture(blots, wp.xz / 47.0).rgb * 1.08;
#endif
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
"""
static var _paving: ShaderMaterial

static func paving(plain: Material) -> Material:
	if not on("suelo") or MapData.town != "":
		return plain
	if _paving == null:
		var where = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_tipo.json"))
		if not (where is Dictionary):
			return plain
		var sh := Shader.new()
		sh.code = PAVING if phone() else PAVING.replace("render_mode cull_disabled;", "render_mode cull_disabled;\n#define BLOTS")
		_paving = ShaderMaterial.new()
		_paving.shader = sh
		_paving.set_shader_parameter("slabs", _pic("acera"))
		_paving.set_shader_parameter("plan", _pic("aceras_mapa"))
		_paving.set_shader_parameter("blots", _pic("manchas"))
		_paving.set_shader_parameter("origin", Vector2(where["o"][0], where["o"][1]))
		_paving.set_shader_parameter("tint", Parts.col(0xdcd5c8))
		_paving.set_shader_parameter("cream", Parts.col(0xeae0cc))
		_paving.set_shader_parameter("dark", Parts.col(0x94604f))
	return _paving

# ---------------- the houses' walls and roofs ----------------
## (0.6.4, the user, 24 Dec 2026: «De acuerdo» to a trial, «Visto bueno» the same day)
## The merged houses' one shader (lotes.gd TINT_SHADER) with the wear of the real fronts: dust and damp at the foot,
## the rain's streaks, blotches of sun, and on a few of them the paint gone. How worn a house is goes by where it
## stands: most are well kept, as in the photos. All that can be is worked out at the corners; a pixel pays one read.
const WEAR_HEAD := """
uniform sampler2D wear_pic : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wear_ground : filter_linear, repeat_disable;
uniform vec4 wear_where;          // (the ground's first corner and one over its size)
uniform vec4 wear_k;              // (how much of: dirt, bare patches, dulling, blotches)
varying vec3 wear_at;             // (along the wall, up it from the ground, how worn)
varying float wear_wall;
// (how much each stain darkens: written for light counted as it is; the Compatibility renderer of the phones counts the
// colours as they are seen, where the same factor would look about twice as dark: 24 Dec 2026, seen in the pictures)
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const vec3 WEAR_DAMP = vec3(0.805, 0.775, 0.730);
const float WEAR_SPOTS = 0.45;
const float WEAR_RIM = 0.14;
const vec2 WEAR_PLASTER = vec2(0.877, 0.230);
#else
const vec3 WEAR_DAMP = vec3(0.62, 0.57, 0.50);
const float WEAR_SPOTS = 1.0;
const float WEAR_RIM = 0.28;
const vec2 WEAR_PLASTER = vec2(0.75, 0.50);
#endif

vec3 worn(vec3 c, vec3 w, vec3 at, float wall) {
	float g = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, vec3(g) * vec3(1.10, 1.0, 0.88), wear_k.z);
	float up = at.y;
	float a = at.z;
	c *= 1.0 + (w.r - 0.5) * wear_k.w * WEAR_SPOTS * (0.6 + a);
	float foot = smoothstep(1.35, 0.0, up + (w.r - 0.5) * 1.6) * (0.60 + 0.40 * a);
	float rain = w.g * smoothstep(0.6, 3.2, up) * (0.50 + 0.50 * a);
	c *= mix(vec3(1.0), WEAR_DAMP, clamp((foot * 0.80 + rain * 0.85) * wear_k.x, 0.0, 1.0) * wall);
	float dust = smoothstep(0.42, 0.0, up + (w.b - 0.5) * 0.35) * 0.45 * wear_k.x * wall;
	c = mix(c, WEAR_DUST, dust);
	float line = 1.02 - (0.10 + 0.30 * smoothstep(1.6, 0.0, up)) * smoothstep(0.55, 1.0, a) * wear_k.y * wall;
	float bare = smoothstep(line, line + 0.012, w.b);
	float edge = smoothstep(line - 0.03, line, w.b) - bare;
	c = mix(c, WEAR_BARE * (WEAR_PLASTER.x + WEAR_PLASTER.y * w.r), bare);
	return c * (1.0 - WEAR_RIM * edge);
}
"""
const WEAR_VERTEX := """
	vec3 wear_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wear_floor = textureLod(wear_ground, (wear_p.xz - wear_where.xy) * wear_where.zw, 0.0).r;
	wear_at.x = (abs(NORMAL.x) > abs(NORMAL.z) ? VERTEX.z : VERTEX.x);
	wear_at.y = wear_p.y - wear_floor;
	wear_at.z = textureLod(wear_pic, floor(wear_p.xz / 9.0) * vec2(0.37, 0.61), 5.0).r;
	wear_at.z = smoothstep(0.30, 0.80, wear_at.z);
	wear_wall = 1.0 - smoothstep(0.3, 0.7, abs(NORMAL.y));
"""
static var _ground: ImageTexture
static var _ground_of = null      # (the town it is of: a trip to another brings its own)

static func wear_code(code: String) -> String:
	var c := code.replace("void vertex() {", WEAR_HEAD + "\nvoid vertex() {")
	c = c.replace("\ttint = COLOR.rgb * base_col;", "\ttint = COLOR.rgb * base_col;" + WEAR_VERTEX)
	c = c.replace("ALBEDO = lin(tint * tint_k) * albedo_tex.rgb;",
		"vec3 wear_w = texture(wear_pic, vec2(wear_at.x, -wear_at.y) / 6.0).rgb;\n\tALBEDO = worn(lin(tint * tint_k) * albedo_tex.rgb, wear_w, wear_at, wear_wall);")
	c = c.replace("EMISSION = lin(tint * glow_k) * albedo_tex.rgb * emission_energy;",
		"EMISSION = worn(lin(tint * glow_k) * albedo_tex.rgb, wear_w, wear_at, wear_wall) * emission_energy;")
	# (the two colours it mixes in, as the renderer at hand counts light: lotes.gd lin())
	return c.replace("WEAR_DUST", "lin(vec3(0.66, 0.57, 0.46))").replace("WEAR_BARE", "lin(vec3(0.70, 0.62, 0.52))")

static func wear(sm: ShaderMaterial, kind: String) -> void:
	if _ground == null or _ground_of != MapData.town:
		_ground_of = MapData.town
		var nx := maxi(2, MapData.rnx)
		var nz := maxi(2, MapData.rnz)
		var im := Image.create(nx, nz, false, Image.FORMAT_RH)
		for j in range(MapData.rnz):
			for i in range(MapData.rnx):
				im.set_pixel(i, j, Color(MapData.rh[j * MapData.rnx + i], 0, 0))
		_ground = ImageTexture.create_from_image(im)
	sm.set_shader_parameter("wear_pic", _pic("desgaste"))
	sm.set_shader_parameter("wear_ground", _ground)
	# (a corner of the ground's grid is the middle of its pixel)
	var wide := Vector2(maxi(2, MapData.rnx), maxi(2, MapData.rnz)) * MapData.rg
	sm.set_shader_parameter("wear_where", Vector4(MapData.rx0 - MapData.rg * 0.5, MapData.rz0 - MapData.rg * 0.5, 1.0 / wide.x, 1.0 / wide.y))
	sm.set_shader_parameter("wear_k", {"r": Vector4(1.0, 1.0, 0.0, 0.24), "w": Vector4(0.5, 0.0, 0.0, 0.12)}.get(kind, Vector4(0.9, 0.0, 0.22, 0.30)))

## the clay tiles' own age over their photo: browner and greyer than new ones, no two stretches alike, with lichen
static func dress_tiles(m: StandardMaterial3D) -> void:
	if not on("fachadas"):
		return
	if phone():
		m.albedo_color = m.albedo_color * Color(0.64, 0.76, 0.88)
		return
	m.detail_enabled = true
	m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	m.detail_albedo = _pic("tejas_edad")
	m.uv2_triplanar = true
	m.uv2_world_triplanar = true
	m.uv2_scale = Vector3.ONE / 11.0

## ...and those of the plain gables (world.gd ROOF_SHADER)
static func dress_gables(sm: ShaderMaterial) -> void:
	if not on("fachadas"):
		return
	var c: String = sm.shader.code
	if phone():
		c = c.replace(".rgb * COLOR.rgb;", ".rgb * COLOR.rgb * vec3(0.64, 0.76, 0.88);")
	else:
		c = c.replace("varying vec2 metres;", "uniform sampler2D age : source_color, filter_linear_mipmap, repeat_enable;\nvarying vec2 metres;\nvarying vec2 wide;")
		c = c.replace("void vertex() {", "void vertex() {\n\twide = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz / 11.0;")
		c = c.replace(".rgb * COLOR.rgb;", ".rgb * COLOR.rgb * texture(age, wide).rgb;")
	sm.shader.code = c
	sm.set_shader_parameter("age", _pic("tejas_edad"))

# ---------------- trees ----------------
## the lobes of a crown, in the unit ball's frame: [middle, radius] each. The crown's outside is as far out as the
## farthest of them in every direction, so it is one closed skin with creases where two of them meet.
static func _lobes(kind: String) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var out := []
	var rows: Array = [[0.62, 5, 0.40, 0.44], [0.10, 7, 0.52, 0.45], [-0.42, 5, 0.42, 0.42]]      # [height, how many, out, radius]
	if kind == "pino":
		rows = [[0.42, 6, 0.42, 0.42], [0.0, 9, 0.60, 0.40], [-0.35, 6, 0.40, 0.38]]
	for r: Array in rows:
		var a0 := rng.randf() * TAU
		for i in range(int(r[1])):
			var a := a0 + TAU * (i + rng.randf_range(-0.22, 0.22)) / float(r[1])
			out.append([Vector3(cos(a) * float(r[2]), float(r[0]) + rng.randf_range(-0.1, 0.1), sin(a) * float(r[2])), float(r[3]) * rng.randf_range(0.86, 1.14)])
	out.append([Vector3(0.05, 0.72 if kind != "pino" else 0.5, -0.04), 0.36])
	out.append([Vector3.ZERO, 0.62])
	return out

static func _out_to(lobes: Array, d: Vector3) -> Array:      # [how far out along d, that lobe's normal there]
	var best := 0.0
	var n := d
	for l: Array in lobes:
		var c: Vector3 = l[0]
		var b := c.dot(d)
		var h := b * b - c.length_squared() + float(l[1]) * float(l[1])
		if h > 0.0 and b + sqrt(h) > best:
			best = b + sqrt(h)
			n = (d * best - c).normalized()
	return [best, n]

static func crown_mesh(kind: String) -> ArrayMesh:
	var lobes := _lobes(kind)
	var ico := _ico(2 if phone() else 3)
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var cs := PackedColorArray()
	for d: Vector3 in ico[0]:
		var o := _out_to(lobes, d)
		vs.append(d * float(o[0]))
		ns.append((d * 0.45 + (o[1] as Vector3) * 0.55).normalized())
		# hollows and undersides in shade, the tops in the sun: painted in, as the old ball had no shape to throw a shadow
		var k := clampf(0.60 + (float(o[0]) - 0.80) * 0.9 + d.y * 0.20, 0.42, 1.0)
		cs.append(Color(k * (0.94 + 0.06 * d.y), k, k * (0.96 - 0.08 * d.y)))
	var idx: PackedInt32Array = ico[1]
	if not phone():
		_leaves(lobes, vs, ns, cs, idx, 190 if kind != "pino" else 260, kind)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_COLOR] = cs
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## sprigs standing out of the skin: a bent leaf of two triangles each, opaque (no see-through pictures: a phone pays
## those dearly, and a computer's shadows too)
static func _leaves(lobes: Array, vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, idx: PackedInt32Array, count: int, kind: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) + 7
	for i in range(count):
		var y := 1.0 - 2.0 * (i + 0.5) / count
		var a := i * 2.39996 + rng.randf_range(-0.3, 0.3)
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var o := _out_to(lobes, d)
		var at := d * (float(o[0]) - 0.035)
		var n: Vector3 = o[1]
		var side := n.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
		var tip := (n * rng.randf_range(0.55, 1.0) + side.cross(n) * rng.randf_range(-0.8, 0.8)).normalized()
		var L := rng.randf_range(0.10, 0.17)
		var w := side * L * 0.42
		var b := vs.size()
		vs.append_array([at, at + tip * L * 0.55 + w, at + tip * L, at + tip * L * 0.55 - w])
		var k := clampf(0.66 + (float(o[0]) - 0.80) * 0.9 + d.y * 0.22, 0.46, 1.0) * rng.randf_range(0.92, 1.1)
		for j in range(4):
			ns.append(n)
			cs.append(Color(k * 1.03, k, k * 0.86))
		idx.append_array([b, b + 1, b + 2, b, b + 2, b + 3, b, b + 2, b + 1, b, b + 3, b + 2])

## what the places built by hand (obra.gd) call their trees' leaves: their balls of these become leafy() ones
const LEAFY := {"leaf": 1, "hoja": 1, "copa": 1, "pino": 1, "hoja_platano": 1, "hoja_olmo": 1, "hoja_alamo": 1, "hoja_acacia": 1, "hoja_sauce": 1}
static var _icos := {}

## one ball of a hand-built tree's crown: a bumpy, softly lit ball in place of the old faceted one, with sprigs on its
## skin on a computer. On a phone 80 triangles, fewer than the ball it replaces.
static func leafy(st: SurfaceTool, xf: Transform3D, mid: Vector3, r: float, squash: float) -> void:
	var times := 1 if phone() else 2
	if not _icos.has(times):
		_icos[times] = _ico(times)
	var ico: Array = _icos[times]
	var at := xf * mid
	var ph := Vector3(at.x * 1.7, at.y * 2.3, at.z * 1.3)       # (each ball its own bumps)
	var ps := PackedVector3Array()
	var ns := PackedVector3Array()
	for d: Vector3 in ico[0]:
		var o := _bump(d, ph)
		ps.append(xf * (mid + Vector3(d.x, d.y * squash, d.z) * r * float(o[0])))
		var n: Vector3 = o[1]
		ns.append((xf.basis * Vector3(n.x, n.y / squash, n.z)).normalized())
	for i: int in ico[1]:
		st.set_normal(ns[i])
		st.add_vertex(ps[i])
	if phone():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(at * 10.0))
	for i in range(clampi(int(r * r * 34.0), 14, 90)):
		var y := rng.randf_range(-0.7, 1.0)
		var a := rng.randf() * TAU
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var o := _bump(d, ph)
		var n := (o[1] as Vector3)
		var p := mid + Vector3(d.x, d.y * squash, d.z) * r * (float(o[0]) - 0.03)
		var side := n.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
		var tip := (n * rng.randf_range(0.55, 1.0) + side.cross(n) * rng.randf_range(-0.8, 0.8)).normalized()
		var L := rng.randf_range(0.20, 0.34)
		var w := side * L * 0.4
		var q := [xf * p, xf * (p + tip * L * 0.55 + w), xf * (p + tip * L), xf * (p + tip * L * 0.55 - w)]
		st.set_normal((xf.basis * n).normalized())
		for k in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:
			st.add_vertex(q[k])

static func _bump(d: Vector3, ph: Vector3) -> Array:            # [how far out along d, the skin's normal there]
	var a := d * 4.3 + ph
	var h := 0.075 * (sin(a.x) + sin(a.y) + sin(a.z)) * 0.8
	var slope := Vector3(cos(a.x), cos(a.y), cos(a.z)) * 0.075 * 0.8 * 4.3
	return [1.0 + h, (d - (slope - d * slope.dot(d))).normalized()]

static func stamp() -> String:       # (for what is kept made between boots: sitios_cache.gd)
	on("")
	return ",".join(_on.keys())

static func _ico(times: int) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var p: Array[Vector3] = []
	for v: Vector3 in [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
			Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]:
		p.append(v.normalized())
	var f: Array = [0, 5, 11, 0, 1, 5, 0, 7, 1, 0, 10, 7, 0, 11, 10, 1, 9, 5, 5, 4, 11, 11, 2, 10, 10, 6, 7, 7, 8, 1,
		3, 4, 9, 3, 2, 4, 3, 6, 2, 3, 8, 6, 3, 9, 8, 4, 5, 9, 2, 11, 4, 6, 10, 2, 8, 7, 6, 9, 1, 8]      # (clockwise seen from outside: Godot's front)
	for n in range(times):
		var mids := {}
		var g := []
		for i in range(0, f.size(), 3):
			var m := []
			for e: Array in [[f[i], f[i + 1]], [f[i + 1], f[i + 2]], [f[i + 2], f[i]]]:
				var key := Vector2i(mini(e[0], e[1]), maxi(e[0], e[1]))
				if not mids.has(key):
					mids[key] = p.size()
					p.append((p[e[0]] + p[e[1]]).normalized())
				m.append(mids[key])
			g.append_array([f[i], m[0], m[2], f[i + 1], m[1], m[0], f[i + 2], m[2], m[1], m[0], m[1], m[2]])
		f = g
	return [p, PackedInt32Array(f)]

## a trunk in the "cyl"'s frame (radius 1, height 1, its middle at 0), narrowing up, with three limbs into the crown
static func trunk_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_limb(st, [Vector3(0, -0.5, 0), Vector3(0, -0.36, 0), Vector3(0.1, 0.05, 0.06), Vector3(0.0, 0.5, 0.0)], [1.25, 0.86, 0.68, 0.60], 8)
	for i in range(3):
		var a := 0.6 + i * TAU / 3.0
		var o := Vector3(cos(a), 0, sin(a))
		_limb(st, [Vector3(0, 0.34, 0), o * 1.9 + Vector3(0, 0.56, 0), o * 3.4 + Vector3(0, 0.82, 0)], [0.42, 0.34, 0.2], 5)
	st.generate_normals()
	return st.commit()

static func _limb(st: SurfaceTool, pts: Array, rads: Array, sides: int) -> void:
	for i in range(pts.size() - 1):
		for s in range(sides):
			var a := TAU * s / sides
			var b := TAU * (s + 1) / sides
			var q := []
			for e: Array in [[i, a], [i, b], [i + 1, b], [i + 1, a]]:
				q.append((pts[e[0]] as Vector3) + Vector3(cos(e[1]), 0, sin(e[1])) * float(rads[e[0]]))
			for v in [q[0], q[1], q[2], q[0], q[2], q[3]]:
				st.set_smooth_group(0)
				st.add_vertex(v)

## the green of the tree standing there: a little lighter, darker, drier or fresher than its neighbour's
static func tint(p: Vector2) -> Color:
	var h := hash(Vector2i((p * 10.0).round()))
	var v := 0.90 + 0.20 * float(h & 255) / 255.0
	var w := (float((h >> 8) & 255) / 255.0 - 0.5) * 0.14
	return Color(v * (1.0 + w), v, v * (1.0 - w))

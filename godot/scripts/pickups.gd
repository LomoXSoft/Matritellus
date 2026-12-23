extends Node3D
## 3D floating, spinning, glowing item pickups (GTA III / Vice City / San Andreas style).
## Spawned whenever the player obtains an object in the world (spray can, Tokken 9 posters, baseball bat,
## roast ham, Josefa's phone, takeaway food, etc.): a tilted 3D mesh rotating smoothly inside a glowing
## translucent halo disc + subtle ground ring. Walking into it collects it with a chime and toast.

const Parts = preload("res://scripts/parts.gd")
const ARMAS := "res://assets/motin/armas.glb"
const POSTER_TEX := "res://assets/recress/cartel.png"
const REACH := 1.55

const HALO_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec3 glow_color : source_color = vec3(1.0, 0.25, 0.22);
uniform float pulse = 0.0;
uniform bool by_time = false;     // (game.gd's lean_pickups: the beat from the shader's clock, not set on each halo every tick)
void vertex() {
	// Spherical billboard facing camera
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(INV_VIEW_MATRIX[2].xyz, 0.0),
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0)
	);
}
void fragment() {
	vec2 d = (UV - 0.5) * 2.0;
	float r = length(d);
	float outer = smoothstep(1.0, 0.78, r);
	float ring = smoothstep(0.55, 0.80, r) * outer;
	float core = smoothstep(0.85, 0.0, r) * 0.32;
	float a = (ring * 0.72 + core) * (0.88 + 0.12 * sin(by_time ? TIME * 4.5 : pulse));
	ALBEDO = glow_color * (1.2 + ring * 0.8);
	ALPHA = clamp(a, 0.0, 0.92);
}
"""

const COLORS := {
	"bate": Color(1.0, 0.24, 0.20),
	"spray": Color(0.95, 0.22, 0.75),
	"carteles": Color(0.22, 0.84, 1.0),
	"jamon": Color(1.0, 0.74, 0.20),
	"movil": Color(0.25, 0.92, 0.52),
	"kebab": Color(1.0, 0.62, 0.18),
	"azafran": Color(0.72, 0.34, 0.98),
	"tabaco": Color(0.98, 0.78, 0.24),
	"cajetilla": Color(0.98, 0.78, 0.24),
	"pitillo": Color(0.98, 0.78, 0.24),
	"pollo": Color(1.0, 0.66, 0.22),
	"galletas_perro": Color(1.0, 0.72, 0.24),
	"bacaladitos": Color(0.45, 0.82, 1.0),
	"vino": Color(0.86, 0.26, 0.42),
	"cafe": Color(0.92, 0.66, 0.36),
	"bragas": Color(1.0, 0.62, 0.80),
}

var G
var items: Array = []            # [{id, kind, p, node, spin, halo_mat, label, on_take, age, collected}]
var _halo_shader: Shader
var _armas: PackedScene
var _poster_tex: Texture2D
var _t := 0.0

func setup(game) -> void:
	G = game
	_halo_shader = Shader.new()
	_halo_shader.code = HALO_SHADER

func clear() -> void:
	for it in items:
		if is_instance_valid(it["node"]):
			it["node"].queue_free()
	items.clear()

## Spawns a floating spinning glowing 3D pickup at world position `pos` (Vector2).
## opts: {label: String, on_take: Callable, tag: String}
func spawn(kind: String, pos: Vector2, opts := {}) -> Dictionary:
	var tag: String = String(opts.get("tag", ""))
	if tag != "":
		for old in items.duplicate():
			if String(old.get("tag", "")) == tag:
				_remove(old)
	var root := Node3D.new()
	pos = _off_the_player(pos)
	var y: float = MapData.foot(pos)
	root.position = Vector3(pos.x, y, pos.y)
	var col: Color = COLORS.get(kind, Color(0.28, 0.92, 0.45))
	var hmat := _decor(root, col)

	# Spinning tilted 3D item mesh
	var spin := Node3D.new()
	spin.position = Vector3(0.0, 1.02, 0.0)
	var mesh_root := _build_mesh(kind)
	spin.add_child(mesh_root)
	root.add_child(spin)
	return _finish_spawn(kind, pos, opts, tag, root, spin, hmat)

## the halo and the ring every item has round it (GTA III style); its halo's material, to pulse
func _decor(root: Node3D, col: Color) -> ShaderMaterial:
	# Glowing translucent GTA III-style circular halo around the item
	var halo := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.45, 1.45)
	halo.mesh = qm
	var hmat := ShaderMaterial.new()
	hmat.shader = _halo_shader
	hmat.set_shader_parameter("glow_color", col)
	if G != null and bool(G.get("lean_pickups")):
		hmat.set_shader_parameter("by_time", true)
	halo.material_override = hmat
	halo.position = Vector3(0.0, 1.02, 0.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(halo)

	# Subtle glowing ground ring underneath
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.42
	tm.outer_radius = 0.56
	tm.rings = 24
	tm.ring_segments = 4
	ring.mesh = tm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(col.r, col.g, col.b, 0.48)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.material_override = rmat
	ring.scale = Vector3(1.0, 0.08, 1.0)
	ring.position = Vector3(0.0, 0.04, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	return hmat

func _finish_spawn(kind: String, pos: Vector2, opts: Dictionary, tag: String, root: Node3D, spin: Node3D, hmat: ShaderMaterial) -> Dictionary:
	var caption: String = String(opts.get("caption", ""))
	var lbl: Label3D = null
	if caption != "":
		lbl = Label3D.new()
		lbl.text = caption
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.font_size = 54
		lbl.pixel_size = 0.0042
		lbl.outline_size = 14
		lbl.modulate = Color("fff6e0")
		lbl.outline_modulate = Color("2b1b10")
		lbl.position = Vector3(0.0, 1.82, 0.0)
		root.add_child(lbl)

	if bool(opts.get("indoors", false)):
		_set_layer(root, 1 << 10)

	add_child(root)
	var rec := {
		"kind": kind,
		"tag": tag,
		"p": pos,
		"node": root,
		"spin": spin,
		"halo_mat": hmat,
		"cap": lbl,
		"label": String(opts.get("label", _default_label(kind))),
		"on_take": opts.get("on_take", Callable()),
		"auto": bool(opts.get("auto", true)),
		"age": 0.0,
		"born": _t,                              # (when it was put down: near() lets it be taken 0.25 s on, turning or not)
		"collected": false,
	}
	items.append(rec)
	return rec

## Something to pick up never appears where you are standing (the user, 21 Nov 2026: "muchos de los que te piden
## recoger aparecen exactamente donde está el jugador ubicado, por lo que se cogen automáticamente y no da tiempo a ver
## el modelo"): too close to you, it goes 2.4 m off, the first way round you with no wall in between. And whatever is
## is only ever taken with the action button (near()/take(): the user, 21 Nov 2026, "para evitar coger el objeto por
## accidente sería mejor que sea necesario pulsar el botón de acción").
func _off_the_player(pos: Vector2) -> Vector2:
	if G == null or G.get("player") == null or G.player == null:
		return pos
	var pp: Vector2 = G.player.p
	if pp.distance_to(pos) > REACH + 0.6:
		return pos
	var space: PhysicsDirectSpaceState3D = G.get_world_3d().direct_space_state
	var ahead := Vector2(sin(G.player.h), cos(G.player.h))
	for turn in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4, PI]:
		var q: Vector2 = pp + ahead.rotated(turn) * 2.4
		var y0: float = MapData.foot(pp) + 0.9
		var ray := PhysicsRayQueryParameters3D.create(Vector3(pp.x, y0, pp.y), Vector3(q.x, y0, q.y), 1)
		if space.intersect_ray(ray).is_empty():
			return q
	return pos

## The saffron flowers (the town's, the hidden ones, any): as they are, a flower, but floating, turning and with the
## halo of everything else that is picked up (the user, 21 Nov 2026). `root` keeps its place; what it held turns.
var _dressed: Array = []
func dress(root: Node3D) -> void:
	if root == null or not is_instance_valid(root) or root.has_meta("dressed"):
		return
	root.set_meta("dressed", true)
	var layers := _layers_of(root)
	var spin := Node3D.new()
	spin.position = Vector3(0.0, 0.42, 0.0)
	for c in root.get_children():
		root.remove_child(c)
		spin.add_child(c)
	root.add_child(spin)
	var hmat := _decor(root, COLORS["azafran"])
	if layers != 1:
		_set_layer(root, layers)
	_dressed.append({"root": root, "spin": spin, "halo_mat": hmat, "age": randf() * 3.0})

func _layers_of(n: Node) -> int:
	if n is MeshInstance3D:
		return (n as MeshInstance3D).layers
	for c in n.get_children():
		var l := _layers_of(c)
		if l != 1:
			return l
	return 1

func _set_layer(n: Node, mask: int) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).layers = mask
	for c in n.get_children():
		_set_layer(c, mask)

## the item within reach to be taken with the action button (null: none). Not those bought at a counter ("auto" false:
## Tomasa's tobacco, the pitillos), which have a button of their own.
func near(pp: Vector2):
	if G.in_car != null or not (G.phase == "play" or G.phase == "free") or G.dlg != null or G.cine_lock or G.menu.visible:
		return null
	var best = null
	var bd := REACH
	for it in items:
		if not bool(it.get("auto", true)) or it["collected"] or _t - float(it.get("born", -1e9)) < 0.25:      # (not its age: a far one stands still with lean_pickups, 11 Dec 2026)
			continue
		var d: float = (it["p"] as Vector2).distance_to(pp)
		if d < bd:
			bd = d
			best = it
	return best

func prompt(it) -> String:
	return Loc.t("p_coger") % String(it["label"] if String(it["label"]) != "" else _default_label(String(it["kind"])))

func take(it) -> void:
	if it != null:
		_collect(it)

func take_tag(tag: String) -> bool:
	for it in items.duplicate():
		if String(it.get("tag", "")) == tag:
			_collect(it)
			return true
	return false

func remove_tag(tag: String) -> void:
	for it in items.duplicate():
		if String(it.get("tag", "")) == tag:
			_remove(it)

func _default_label(kind: String) -> String:
	var k := "inv_n_" + kind
	return Loc.t(k) if Loc.TX.has(k) else kind

func _build_mesh(kind: String) -> Node3D:
	var holder := Node3D.new()
	holder.rotation.z = deg_to_rad(22.0)
	match kind:
		"bate":
			if _armas == null and ResourceLoader.exists(ARMAS):
				_armas = load(ARMAS)
			var built := false
			if _armas != null:
				var all := _armas.instantiate()
				var piece: Node3D = all.find_child("bate", true, false) as Node3D
				if piece != null:
					var mine := piece.duplicate() as Node3D
					mine.transform = Transform3D.IDENTITY
					mine.scale = Vector3.ONE * 1.15
					mine.position = Vector3(0.0, -0.35, 0.0)
					holder.add_child(mine)
					built = true
				all.free()
			if not built:
				holder.add_child(Parts.part("cyl", 0x9b6b3c, Vector3(0.0, 0.0, 0.0), Vector3(0.09, 0.85, 0.09)))
				holder.add_child(Parts.part("cyl", 0x26262b, Vector3(0.0, -0.35, 0.0), Vector3(0.06, 0.22, 0.06)))
		"spray":
			holder.add_child(Parts.part("cyl", 0xd83295, Vector3(0.0, -0.04, 0.0), Vector3(0.18, 0.42, 0.18)))
			holder.add_child(Parts.part("cyl", 0xf4f0e4, Vector3(0.0, -0.02, 0.0), Vector3(0.185, 0.16, 0.185)))
			holder.add_child(Parts.part("cyl", 0xd0d4da, Vector3(0.0, 0.21, 0.0), Vector3(0.13, 0.09, 0.13)))
			holder.add_child(Parts.part("cyl", 0x26262b, Vector3(0.0, 0.28, 0.0), Vector3(0.05, 0.07, 0.05)))
		"carteles":
			var board := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.46, 0.62, 0.05)
			board.mesh = bm
			var pm := StandardMaterial3D.new()
			if _poster_tex == null and ResourceLoader.exists(POSTER_TEX):
				_poster_tex = load(POSTER_TEX)
			if _poster_tex != null:
				pm.albedo_texture = _poster_tex
			else:
				pm.albedo_color = Color("3a86ff")
			pm.emission_enabled = true
			pm.emission = Color(0.25, 0.55, 0.9)
			pm.emission_energy_multiplier = 0.35
			board.material_override = pm
			holder.add_child(board)
			# Rolled poster tube beside it
			holder.add_child(Parts.part("cyl", 0xf4ecd8, Vector3(0.22, -0.02, 0.06), Vector3(0.11, 0.62, 0.11)))
			holder.add_child(Parts.part("cyl", 0xd42a2a, Vector3(0.22, -0.02, 0.06), Vector3(0.12, 0.06, 0.12)))
		"jamon":
			holder.add_child(Parts.part("cyl", 0xc8ccd2, Vector3(0.0, -0.14, 0.0), Vector3(0.58, 0.05, 0.42)))
			holder.add_child(Parts.part("ball", 0xa84624, Vector3(-0.04, 0.04, 0.0), Vector3(0.44, 0.28, 0.30)))
			holder.add_child(Parts.part("cyl", 0xf4ecd8, Vector3(0.22, 0.08, 0.0), Vector3(0.07, 0.16, 0.07)))
		"movil":
			holder.add_child(Parts.part("box", 0x20222a, Vector3.ZERO, Vector3(0.24, 0.44, 0.04)))
			var scr := Parts.part("box", 0x45d6ff, Vector3(0.0, 0.01, 0.024), Vector3(0.20, 0.36, 0.01))
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color("45d6ff")
			sm.emission_enabled = true
			sm.emission = Color("45d6ff")
			sm.emission_energy_multiplier = 0.8
			scr.material_override = sm
			holder.add_child(scr)
		"kebab":
			holder.add_child(Parts.part("cyl", 0xd8dce0, Vector3(0.0, -0.06, 0.0), Vector3(0.18, 0.40, 0.18)))
			holder.add_child(Parts.part("cyl", 0xe5be7a, Vector3(0.0, 0.16, 0.0), Vector3(0.17, 0.12, 0.17)))
			holder.add_child(Parts.part("ball", 0x5aa84f, Vector3(0.0, 0.22, 0.0), Vector3(0.15, 0.08, 0.15)))
		"pollo":                                     # a roast chicken on its tray: golden body, two drumsticks, the tray
			holder.rotation.z = deg_to_rad(10.0)
			holder.add_child(Parts.part("box", 0xd8d4cc, Vector3(0, -0.16, 0), Vector3(0.62, 0.05, 0.42)))
			holder.add_child(Parts.part("ball", 0xc8782e, Vector3(0, 0.02, 0), Vector3(0.42, 0.3, 0.32)))
			for sx in [-1.0, 1.0]:
				var leg := Parts.part("cyl", 0xb5652a, Vector3(0.2, 0.06, sx * 0.1), Vector3(0.07, 0.22, 0.07))
				leg.rotation.z = -1.1
				holder.add_child(leg)
				holder.add_child(Parts.part("ball", 0xf1e6d0, Vector3(0.3, 0.1, sx * 0.1), Vector3(0.05, 0.05, 0.05)))
		"azafran":                                   # the town's saffron flower (game.gd): a stem, five purple petals, the red stigma
			holder.rotation.z = 0.0
			var fl := saffron_mesh()
			fl.position = Vector3(0.0, -0.45, 0.0)
			fl.scale = Vector3.ONE * 1.4
			holder.add_child(fl)
		"pitillo":
			# One loose cigarette at the grocer's for Wenceslao.
			holder.add_child(Parts.part("cyl", 0xf4f2ec, Vector3(0, 0.07, 0), Vector3(0.042, 0.40, 0.042)))
			holder.add_child(Parts.part("cyl", 0xd99b4a, Vector3(0, -0.20, 0), Vector3(0.043, 0.14, 0.043)))
		"tabaco", "cajetilla":
			# Classic red-and-white hard cigarette pack with gold trim and one cigarette peeking out
			holder.add_child(Parts.part("box", 0xf4f2ec, Vector3(0.0, -0.08, 0.0), Vector3(0.28, 0.26, 0.13)))
			holder.add_child(Parts.part("box", 0xc82420, Vector3(0.0, 0.13, 0.0), Vector3(0.286, 0.16, 0.136)))
			holder.add_child(Parts.part("box", 0xe6b422, Vector3(0.0, 0.045, 0.0), Vector3(0.292, 0.03, 0.142)))
			holder.add_child(Parts.part("box", 0x26262b, Vector3(0.0, -0.10, 0.068), Vector3(0.20, 0.06, 0.008)))
			holder.add_child(Parts.part("cyl", 0xf4f2ec, Vector3(0.07, 0.27, 0.0), Vector3(0.022, 0.16, 0.022)))
			holder.add_child(Parts.part("cyl", 0xd99b4a, Vector3(0.07, 0.36, 0.0), Vector3(0.023, 0.05, 0.023)))
		"cafe":
			# a takeaway coffee for Wenceslao El Multiusos (multiusos.gd): a white paper cup, a brown sleeve, a dark lid
			holder.add_child(Parts.part("cyl", 0xf4efe4, Vector3(0.0, 0.0, 0.0), Vector3(0.2, 0.32, 0.2)))
			holder.add_child(Parts.part("cyl", 0x8a5a34, Vector3(0.0, 0.0, 0.0), Vector3(0.212, 0.12, 0.212)))
			holder.add_child(Parts.part("cyl", 0x3a2a20, Vector3(0.0, 0.175, 0.0), Vector3(0.225, 0.035, 0.225)))
			holder.add_child(Parts.part("cyl", 0x3a2a20, Vector3(0.0, 0.2, 0.0), Vector3(0.12, 0.02, 0.12)))
		"bragas":
			# Josefa's knickers (bragas.gd): big, flesh-coloured, a white band at the waist with a little pink bow, lace at the legs
			holder.add_child(Parts.part("box", 0xe9d2b8, Vector3(0.0, 0.03, 0.0), Vector3(0.46, 0.20, 0.075)))
			holder.add_child(Parts.part("box", 0xe9d2b8, Vector3(0.0, -0.11, 0.0), Vector3(0.30, 0.10, 0.07)))
			holder.add_child(Parts.part("box", 0xe9d2b8, Vector3(0.0, -0.19, 0.0), Vector3(0.15, 0.08, 0.065)))
			holder.add_child(Parts.part("box", 0xf6efe4, Vector3(0.0, 0.15, 0.0), Vector3(0.48, 0.05, 0.085)))
			for sx in [-1.0, 1.0]:
				holder.add_child(Parts.part("box", 0xf6efe4, Vector3(0.19 * sx, -0.085, 0.0), Vector3(0.09, 0.03, 0.082)))
				holder.add_child(Parts.part("box", 0xd9728a, Vector3(0.028 * sx, 0.15, 0.047), Vector3(0.045, 0.034, 0.012)))
			holder.add_child(Parts.part("box", 0xb8506a, Vector3(0.0, 0.15, 0.05), Vector3(0.018, 0.022, 0.012)))
		"galletas_perro":
			# Kraft dog-treat box with a big golden bone biscuit peeking out in front
			holder.add_child(Parts.part("box", 0x2c7a5b, Vector3(0.0, -0.02, -0.04), Vector3(0.32, 0.38, 0.14)))
			holder.add_child(Parts.part("box", 0xf4ecd8, Vector3(0.0, 0.02, 0.032), Vector3(0.26, 0.20, 0.012)))
			# Classic golden bone-shaped biscuit floating cleanly on the front/top
			var bone := Node3D.new()
			bone.position = Vector3(0.0, 0.02, 0.09)
			bone.rotation.z = deg_to_rad(-18.0)
			bone.add_child(Parts.part("box", 0xd89b44, Vector3.ZERO, Vector3(0.30, 0.09, 0.06)))
			for sx: float in [-0.15, 0.15]:
				for sy: float in [-0.045, 0.045]:
					bone.add_child(Parts.part("ball", 0xd89b44, Vector3(sx, sy, 0.0), Vector3(0.062, 0.062, 0.05)))
			holder.add_child(bone)
		"vino":
			# Vasile's "Don Sifón" (vasile.gd): a pack of three wine bricks in plastic film, claret with a cream band
			# and the brand's little siphon in white, a straw on top of the middle one
			for k in range(3):
				var bx: float = (k - 1) * 0.105
				holder.add_child(Parts.part("box", 0x7a1f3d, Vector3(bx, 0.0, 0.0), Vector3(0.10, 0.24, 0.07)))
				holder.add_child(Parts.part("box", 0xf1ece0, Vector3(bx, 0.055, 0.0), Vector3(0.102, 0.05, 0.072)))
				holder.add_child(Parts.part("box", 0xb5243e, Vector3(bx, -0.05, 0.0365), Vector3(0.06, 0.07, 0.004)))
				holder.add_child(Parts.part("cyl", 0xf4f2ec, Vector3(bx, -0.045, 0.039), Vector3(0.018, 0.045, 0.004)))
				holder.add_child(Parts.part("box", 0xe8e2d4, Vector3(bx + 0.03, 0.13, 0.0), Vector3(0.014, 0.025, 0.014)))
			holder.add_child(Parts.part("box", 0xdfe6ea, Vector3(0.0, -0.105, 0.0), Vector3(0.325, 0.03, 0.076)))      # the film's band round them
			holder.add_child(Parts.part("cyl", 0xe9d45a, Vector3(0.0, 0.2, 0.0), Vector3(0.008, 0.12, 0.008)))
			holder.scale = Vector3.ONE * 1.45
		"bacaladitos":
			# La Pili's "bacaladitos" (pili.gd): a whole pale fish on a white tray -- a panga, as she finds out
			holder.rotation.z = deg_to_rad(10.0)
			holder.add_child(Parts.part("box", 0xf4f4f2, Vector3(0.0, -0.1, 0.0), Vector3(0.62, 0.035, 0.26)))      # the foam tray
			holder.add_child(Parts.part("ball", 0xd6dade, Vector3(0.0, 0.0, 0.0), Vector3(0.5, 0.15, 0.12)))         # its body
			holder.add_child(Parts.part("ball", 0x7d8690, Vector3(0.0, 0.045, 0.0), Vector3(0.46, 0.08, 0.1)))       # a darker back
			holder.add_child(Parts.part("ball", 0xc4c9ce, Vector3(0.22, -0.005, 0.0), Vector3(0.14, 0.12, 0.105)))   # the head
			for sz in [-1.0, 1.0]:
				holder.add_child(Parts.part("ball", 0x1c1c20, Vector3(0.265, 0.02, sz * 0.05), Vector3(0.025, 0.025, 0.012)))      # eyes
				var tail := Parts.part("box", 0x8e969e, Vector3(-0.29, sz * 0.04, 0.0), Vector3(0.12, 0.03, 0.02))
				tail.rotation.z = sz * 0.6
				holder.add_child(tail)
			var fin := Parts.part("box", 0x8e969e, Vector3(0.0, 0.085, 0.0), Vector3(0.18, 0.04, 0.012))
			fin.rotation.z = -0.25
			holder.add_child(fin)
		_:
			holder.add_child(Parts.part("ball", 0xf2c230, Vector3.ZERO, Vector3(0.32, 0.32, 0.32)))
	return holder

func _remove(it: Dictionary) -> void:
	if is_instance_valid(it["node"]):
		it["node"].queue_free()
	items.erase(it)

func _collect(it: Dictionary) -> void:
	if it["collected"]:
		return
	it["collected"] = true
	Sfx.jingle([659, 880, 1175], 0.06)
	if it["label"] != "" and G != null and G.hud != null:
		G.hud.toast(Loc.t("t_pickup") % String(it["label"]), 2.8)
	var cb: Callable = it["on_take"]
	if cb.is_valid():
		cb.call()
	var nd: Node3D = it["node"]
	items.erase(it)
	if is_instance_valid(nd):
		var tw := create_tween()
		tw.tween_property(nd, "scale", Vector3.ONE * 1.45, 0.14)
		tw.parallel().tween_property(nd, "position:y", nd.position.y + 0.45, 0.14)
		tw.tween_property(nd, "scale", Vector3.ONE * 0.01, 0.12)
		tw.tween_callback(nd.queue_free)

const SPIN_NEAR := 60.0
const FAR_EVERY := 4
var _tick_n := 0
var _due: Array = [[], [], [], []]       # (lean_pickups) the items to turn on a tick, by the tick % FAR_EVERY
var _was_talking := false
var _due_dressed: Array = [[], [], [], []]

func _spin_dressed(f: Dictionary, fstep: float) -> void:
	f["age"] = float(f["age"]) + fstep
	(f["spin"] as Node3D).rotation.y += fstep * 2.5
	(f["spin"] as Node3D).position.y = 0.42 + sin(_t * 3.0 + float(f["age"])) * 0.10
	if not bool(G.get("lean_pickups")):
		(f["halo_mat"] as ShaderMaterial).set_shader_parameter("pulse", _t * 4.5)

func _spin_it(it: Dictionary, step: float) -> void:
	it["age"] = float(it["age"]) + step
	var spin: Node3D = it["spin"]
	spin.rotation.y += step * 2.5
	spin.position.y = 1.02 + sin(_t * 3.0 + float(it["age"])) * 0.10
	if not bool(G.get("lean_pickups")):
		(it["halo_mat"] as ShaderMaterial).set_shader_parameter("pulse", _t * 4.5)
func tick(dt: float, pp: Vector2) -> void:
	_t += dt
	# the big sale tags («Don Sifón», «Comprar…») are not shown while you talk to someone: in MaxiPrecio's talk shot
	# Vasile's tag floated before Maxi's face (Pretil's picture, 8 Dec 2026)
	var talking: bool = (G.dlg != null or G._ask != null) and (G.talk_npc != null or (G.entradas != null and G.entradas.talk_cam))
	# (the user, 9 Dec 2026: «Todo», Optimización: a pickup or a dressed piece further than SPIN_NEAR from the camera turns
	# and bobs one tick in FAR_EVERY, by as much as it would have in them: the ~100 of them were 0.13 ms of a computer's
	# tick, 0.5 of a phone's. Which are far is worked out every FAR_EVERY ticks.)
	_tick_n += 1
	var check: bool = _tick_n % FAR_EVERY == 0
	var eye: Vector3 = G.cam.global_position if G.cam != null else Vector3.ZERO
	# (game.gd's lean_pickups: between the ticks that look at them all, only the near ones are gone through, from lists
	# made on those ticks; the far ones stand still. Optimización, 11 Dec 2026)
	var lean: bool = bool(G.get("lean_pickups"))
	if talking != _was_talking:              # (the tags shown or hidden: all of them, this tick)
		_was_talking = talking
		check = true
	if lean and not check:
		for it in _due[_tick_n % FAR_EVERY]:
			if is_instance_valid(it["node"]):
				_spin_it(it, dt)
	else:
		if lean:
			_due = [[], [], [], []]
		var i := items.size()
		while i > 0:
			i -= 1
			var it: Dictionary = items[i]
			if not is_instance_valid(it["node"]):
				items.remove_at(i)
				continue
			var cap = it.get("cap")
			if cap != null and is_instance_valid(cap) and cap.visible == talking:
				cap.visible = not talking
			if check:
				it["far"] = (it["node"] as Node3D).global_position.distance_squared_to(eye) > SPIN_NEAR * SPIN_NEAR
			if lean:                             # (only the near ones turn: as with what is dressed, below)
				if it.get("far", false):
					continue
				for q in range(FAR_EVERY):
					(_due[q] as Array).append(it)
			var step: float = dt
			if it.get("far", false):
				if (_tick_n + i) % FAR_EVERY != 0:
					continue
				step = dt * FAR_EVERY
			_spin_it(it, step)
	if lean and not check:                   # (the same with what is dressed: the ~100 flowers and the like)
		for f in _due_dressed[_tick_n % FAR_EVERY]:
			if is_instance_valid(f["root"]) and (f["root"] as Node3D).visible:
				_spin_dressed(f, dt)
		return
	if lean:
		_due_dressed = [[], [], [], []]
	var j := _dressed.size()
	while j > 0:
		j -= 1
		var f: Dictionary = _dressed[j]
		if not is_instance_valid(f["root"]):
			_dressed.remove_at(j)
			continue
		if check:
			f["far"] = (f["root"] as Node3D).global_position.distance_squared_to(eye) > SPIN_NEAR * SPIN_NEAR
		if lean:                                 # (a far one stands still: turning one in four ticks, the ~60 flowers of the
			if f.get("far", false):              #  town still cost a phone 0.3 ms; at 60 m nobody sees it turn. Hidden
				continue                         #  near ones are listed too: they may be shown before the next look)
			for q in range(FAR_EVERY):
				(_due_dressed[q] as Array).append(f)
		if not (f["root"] as Node3D).visible:
			continue
		var fstep: float = dt
		if f.get("far", false):
			if (_tick_n + j) % FAR_EVERY != 0:
				continue
			fstep = dt * FAR_EVERY
		_spin_dressed(f, fstep)

static func saffron_mesh() -> Node3D:
	var fl := Node3D.new()
	fl.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		fl.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	fl.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	return fl

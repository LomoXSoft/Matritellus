extends Node3D
## Visual root shared by walking and seated figures. A neighbour can be at
## work while the player is still in town, or in the patio while we are inside.
const Parts := preload("res://scripts/parts.gd")
const ROOM := 1 << 10
var _doors
var _last := Vector2.INF
var _threshold: Callable
var _indoors := false

func _enter_tree() -> void:
	if get_viewport() != get_tree().root:
		return # portraits and dressing-room previews have their own lighting
	add_to_group(&"town_figures")
	var doors := get_tree().get_first_node_in_group(&"figure_doors")
	if doors != null:
		follow_doors(doors)

func _exit_tree() -> void:
	set_notify_transform(false)
	_doors = null
	_threshold = Callable()
	_last = Vector2.INF

func follow_doors(doors) -> void:
	_doors = doors
	set_notify_transform(true)
	_update_room()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and _doors != null:
		_update_room()

func _update_room() -> void:
	var feet := global_position
	var at := Vector2(feet.x,feet.z)
	# Doors teleport between isolated sets. Cache the precise test for
	# walk-in rooms nearby. Only revisit the door list after a large move.
	if at.distance_squared_to(_last) > 30.0 * 30.0:
		_last = at
		_threshold = _doors.light_threshold(at)
		if _threshold.is_null():
			var site = _doors.light_site(at)
			_switch(site != null and site.get("al_aire") != true)
	if not _threshold.is_null():
		_switch(_threshold.call(feet))

func _switch(inside: bool) -> void:
	if _indoors == inside:
		return
	_indoors = inside
	set_room(self,inside)

func dressed() -> void:
	if _indoors:
		set_room(self,true)

static func set_room(root: Node3D, inside: bool) -> void:
	for mesh: MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		if mesh.layers == 1 or mesh.layers == ROOM:
			Parts.set_render_layer(mesh, ROOM if inside else 1)

## Only the figures use this finish. The scenery may use the very same base
## paints. Leave them intact, and keep the sun's existing shadow maps.
const BASE_RIM := 0.35
const DAY_RIM := 0.11
static var _outside := false
static var _finishes := {}
static var _live := {}

static func set_outside(active: bool) -> void:
	if active == _outside:
		return
	_outside = active
	for paint in _finishes.values():
		_light(paint)
	for id in _live.keys():
		var mat = _live[id].get_ref()
		if mat == null:
			_live.erase(id)
		else:
			_light(mat)

static func _light(mat: Material) -> void:
	var rim := DAY_RIM if _outside else BASE_RIM
	if mat is ShaderMaterial:
		mat.set_shader_parameter("figure_rim",rim)
	else:
		var paint := mat as StandardMaterial3D
		paint.rim = rim
		paint.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP if _outside else BaseMaterial3D.DIFFUSE_BURLEY

# Register a figure's own changing paint without copying its colour.
static func register(mat: Material) -> void:
	_live[mat.get_instance_id()] = weakref(mat)
	_light(mat)

# Keep the variants of the shared palette alive as long as their source paint.
static func finish(source: StandardMaterial3D) -> StandardMaterial3D:
	if not _finishes.has(source):
		var mat := source.duplicate() as StandardMaterial3D
		mat.set_meta("figure_paint",true)
		_finishes[source] = mat
		_light(mat)
	return _finishes[source]

# A figure can carry the original paint or its shadow-aware copy.
static func matches(paint: Material, source: StandardMaterial3D) -> bool:
	return paint != null and (paint == source or paint == _finishes.get(source))

static func dress(root: Node3D) -> void:
	# Once per outfit, after batching. Surface overrides keep cached meshes intact.
	for mi: MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var base := mi.get_active_material(i) as StandardMaterial3D
			if base == null or not base.rim_enabled or base.has_meta("figure_paint") or not is_equal_approx(base.rim,BASE_RIM):
				continue
			if mi.material_override != null:
				mi.material_override = finish(base)
				break
			mi.set_surface_override_material(i,finish(base))

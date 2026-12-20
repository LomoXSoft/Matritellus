extends RefCounted
## Only the unshadowed primitives of the initial, standing street furniture.
## Recipes are shared by all copies of a model. Rigid bodies, interaction,
## collision shapes, the original grid and all shadow casters stay in place.
const Parts = preload("res://scripts/parts.gd")
const CELL := 64.0
const STEP := 6.0
const IN := 24.0
const OUT := 64.0
const TYPES := ["sign", "bench", "bin", "container", "bollard", "table", "chair", "noparking", "bikerack"]

class Piece:
	var mesh: Mesh
	var mat: Material
	var pose: Transform3D
	var far: float
	var shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	func _init(mi: MeshInstance3D) -> void:
		mesh = mi.mesh
		mat = mi.material_override
		pose = mi.transform
		far = mi.get_meta("far0", 0.0)
		shadow = mi.cast_shadow

	func put(body: RigidBody3D) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.transform = pose
		mi.cast_shadow = shadow
		if far > 0.0:
			Parts._range(mi, far)
		body.add_child(mi)
		return mi

class Model:
	var fixed: Array[Piece] = []
	var details: Array[Piece] = []
	var reach := 0.0

class Entry:
	var body: RigidBody3D
	var model: Model
	var nodes: Array[MeshInstance3D] = []
	var loose := false

class Block:
	var rect: Rect2
	var items: Array[Entry] = []
	var reach := 0.0
	var loaded := false

var _models := {}
var _blocks := {}
var _by_body := {}
var _eyes := PackedVector2Array()
var _scale := -1.0
var _lead := Vector2.ZERO
var _target := Vector2.INF
var _resident := 0
var _total := 0
var _drops := 0
var _created := 0
var _timing := OS.get_cmdline_user_args().has("--timing")
var _peak_us := 0

# The first example of each variant is built by props.gd itself. Reuse
# the exact result of Parts.thin instead of duplicating its size thresholds.
func needs_model(kind: String, variant: int) -> bool:
	return not _models.has(kind) or not _models[kind].has(variant)

func register(body: RigidBody3D, p: Vector2, kind: String, variant: int) -> void:
	if not kind in TYPES:
		return
	var model: Model
	if needs_model(kind, variant):
		for child in body.get_children():
			if not child is MeshInstance3D or child.get_child_count() != 0 or child.get_script() != null:
				return
		model = Model.new()
		for mi: MeshInstance3D in body.get_children():
			Parts.thin(mi)
			var piece := Piece.new(mi)
			if piece.shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and piece.far > 0.0:
				model.details.append(piece)
				model.reach = maxf(model.reach, piece.far)
				mi.free()
			else:
				model.fixed.append(piece)
		if not _models.has(kind):
			_models[kind] = {}
		_models[kind][variant] = model
	else:
		model = _models[kind][variant]
		for piece in model.fixed:
			piece.put(body)
	if model.details.is_empty():
		return
	var key := Vector2i((p / CELL).floor())
	if not _blocks.has(key):
		var fresh := Block.new()
		fresh.rect = Rect2(Vector2(key) * CELL, Vector2.ONE * CELL)
		_blocks[key] = fresh
	var block: Block = _blocks[key]
	var item := Entry.new()
	item.body = body
	item.model = model
	block.items.append(item)
	block.reach = maxf(block.reach, model.reach)
	_by_body[body] = item
	_total += model.details.size()

func _show(item: Entry) -> void:
	if not item.nodes.is_empty() or not is_instance_valid(item.body):
		return
	for piece in item.model.details:
		item.nodes.append(piece.put(item.body))
	_resident += item.nodes.size()
	_created += item.nodes.size()

func _hide(item: Entry) -> void:
	_resident -= item.nodes.size()
	_drops += item.nodes.size()
	for mi in item.nodes:
		if is_instance_valid(mi):
			mi.free()
	item.nodes.clear()

# A knocked-over bench can tumble well beyond its old square. Keep its
# detail attached to the body until the normal repair logic returns it.
func loose(body: RigidBody3D, moving: bool) -> void:
	var item: Entry = _by_body.get(body)
	if item == null:
		return
	item.loose = moving
	if moving:
		_show(item)
	else:
		var pos: Vector2 = body.get_meta("p")
		var block: Block = _blocks[Vector2i((pos / CELL).floor())]
		if not block.loaded:
			_hide(item)

func _changed(eyes: PackedVector2Array, scale: float, lead: Vector2, target: Vector2) -> bool:
	if _scale != scale or eyes.size() != _eyes.size() or target != _target or _lead.distance_squared_to(lead) >= 16.0 * 16.0:
		return true
	for i in eyes.size():
		if _eyes[i].distance_squared_to(eyes[i]) >= STEP * STEP:
			return true
	return false

static func _within(rect: Rect2, eye: Vector2, radius: float) -> bool:
	return eye.distance_squared_to(eye.clamp(rect.position, rect.end)) <= radius * radius

func update(eyes: PackedVector2Array, lead := Vector2.ZERO, target := Vector2.INF) -> void:
	var scale: float = Parts.draw * Parts.detail
	if eyes.is_empty() or not _changed(eyes, scale, lead, target):
		return
	var first := _eyes.is_empty()
	var start := Time.get_ticks_usec() if _timing else 0
	_eyes = eyes
	_scale = scale
	_lead = lead
	_target = target
	for block: Block in _blocks.values():
		var radius := block.reach * scale + (OUT if block.loaded else IN)
		var need := scale <= 0.0
		if not need:
			for eye in eyes:
				if _within(block.rect, eye, radius):
					need = true
					break
		if not need and eyes.size() == 1:
			need = (lead != Vector2.ZERO and _within(block.rect, eyes[0] + lead, radius)) \
				or (target.is_finite() and _within(block.rect, target, radius))
		if block.loaded == need:
			continue
		block.loaded = need
		for item in block.items:
			if need:
				_show(item)
			elif not item.loose:
				_hide(item)
	if _timing:
		_peak_us = maxi(_peak_us, Time.get_ticks_usec() - start)
		if first:
			print("mobiliario: ", snapshot())

func snapshot() -> Dictionary:
	return {"blocks": _blocks.size(), "bodies": _by_body.size(), "total": _total,
		"resident": _resident, "created": _created, "dropped": _drops, "peak_us": _peak_us}

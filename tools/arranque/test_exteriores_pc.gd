extends SceneTree
## --headless --path godot --script .../tools/arranque/test_exteriores_pc.gd -- --selftest --sitios-cache
## Also run with --sin-sitios-extra. Every file below belongs to this process.
var checks := 0
var failures := 0
var cache
var map
var base_decks: Array
var base_outlines: Array
var path := "user://test_exteriores_%d" % OS.get_process_id()
var skip := OS.get_cmdline_user_args().has("--sin-sitios-extra")

class Fixture extends Node:
	var chavisca := false

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _visit(node: Node, parts: Array) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for i in node.mesh.get_surface_count():
			var mat: Material = node.get_active_material(i)
			parts.append([hash(node.mesh.surface_get_arrays(i)), node.visibility_range_end, node.cast_shadow,
				cache._settings(mat) if mat != null else null])
	elif node is Label3D:
		var font = node.font
		parts.append([node.text, node.pixel_size, node.font_size, node.modulate,
			font.font_names if font is SystemFont else null, font.font_weight if font is SystemFont else null])
	for child in node.get_children():
		_visit(child, parts)

func _state(w, field: String) -> Array:
	var place = w.get(field)
	_check(place != null and place.W == w, field + " attached")
	if place == null:
		return []
	var geometry := []
	_visit(w, geometry)
	var report := [cache._fingerprint(w.get_children()), hash(geometry),
		hash([map.outlines, map.decks, w.lamp_spots, w.extra_props, w.sin_muebles, cache.Obra.n_solids, cache.Asientos.list])]
	if field == "hostal":
		_check(place.fits and place.solar.size() == 2, field + " walls")
		report.append([place.door_feet, place.sign_text, place.openings, place.solar.map(func(s): return s.segments)])
	else:
		var shop = place.tienda
		_check(shop != null and shop.W == w and shop.get_parent() == w, field + " interior")
		report.append([place.door, shop.door_out, shop.out_spawn, shop.in_door, shop.in_spawn, shop.slot, shop.keeper_spot, shop.open])
		for opened in [false, true]:
			place.set_open(opened)
			_check(shop.open == opened, field + " hours")
			if field == "mercamona":
				_check(place._shut.visible != opened, field + " shutters")
			else:
				_check(place._mats.has("luz") and (place._mats.luz.emission_energy_multiplier > 0) == opened, field + " lamps")
		if field == "masahorro":
			_check(not place.vinas.is_empty() and place.vinas.all(func(s): return s in map.segs), "street references")
			_check(place.parked.is_empty() and not place.bay_spots.is_empty(), "parking state")
			report.append([place.lamps, place.bay_spots, place.outline, place.trolleys])
	return report

func _run() -> void:
	if not OS.get_cmdline_user_args().has("--selftest"):
		quit(2)
		return
	cache = load("res://scripts/sitios_cache.gd")
	var world = load("res://scripts/world.gd")
	world._cache_sitios = false # Test site files explicitly. Keep other caches out of this fixture.
	map = root.get_node("MapData")
	var game := Fixture.new()
	root.add_child(game)
	base_decks = map.decks.duplicate()
	base_outlines = map.outlines.duplicate()
	cache._dir = path
	cache._said = true
	cache._baking = false
	cache._ship_key = ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	var church = load("res://scripts/iglesia.gd").new()
	var wall := path + "/iglesia.pared"
	var original: PackedByteArray = church._paint_wall()
	_check(church._wall_pixels(wall, "a") == original, "church pixels kept")
	_check(church._wall_pixels(wall, "a") == original, "church pixels restored")
	var f0 := FileAccess.open(wall, FileAccess.WRITE)
	f0.store_8(0)
	f0.close()
	_check(church._wall_pixels(wall, "a") == original, "church pixels repaired")
	_check(church._wall_pixels(wall, "b") == original, "church changed recipe")
	f0 = FileAccess.open(wall, FileAccess.READ)
	_check(f0.get_var(false).key == "b", "church invalidation")
	f0.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(wall))
	church.free()
	for step: String in cache.PC_PLACES:
		var field: String = cache.PC_PLACES[step]
		var file: String = path + "/" + step + ".bin"
		var control := []
		for mode in ["direct", "write", "read", "repair", "reread"]:
			map.decks = base_decks.duplicate()
			map.outlines = base_outlines.duplicate()
			map._wall_grid.clear()
			map.on_deck(Vector2.ZERO)
			cache.Obra.n_solids = 0
			cache.Asientos.list.clear()
			cache.state.clear()
			var w = world.new()
			game.add_child(w)
			seed(1599)
			if mode == "repair" and not skip and FileAccess.file_exists(file):
				var f := FileAccess.open(file, FileAccess.WRITE)
				f.store_8(0)
				f.close()
			var enabled: bool = mode != "direct"
			var work: Array = cache.wrap(w, [[field, Callable(w, step)]], enabled, false)
			var start := Time.get_ticks_usec()
			await work[0][1].call()
			var elapsed := Time.get_ticks_usec() - start
			var state := _state(w, field)
			print("EXTERIOR ", field, " ", mode, " ", elapsed / 1000.0, " ms ", state.slice(0, 3))
			if not enabled:
				control = state
			_check(control == state, field + " same geometry, materials, map and live state " + mode)
			_check(FileAccess.file_exists(file) == (enabled and not skip), field + " cache file " + mode)
			var hit: bool = String(cache.state.get(step, "")).begins_with("read in")
			_check(hit == (mode in ["read", "reread"] and not skip), field + " cache state " + mode)
			w.free()
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.free()
	print("EXTERIORES PC ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)

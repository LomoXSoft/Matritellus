extends SceneTree
# In an isolated PC laboratory only. --headless --path <copy> --script <absolute path> -- --selftest --sitios-cache
var checks := 0
var failed := 0
var cache
var map
var folder := "user://test_seis_%d" % OS.get_process_id()

class Fixture extends Node:
	var chavisca := false
	var day_n := 1
	var weekday := 1
	var clock := 12.0
	var sky_fx := {"night": 0.0}
	var flowers: Array = []

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func _visit(node: Node, report: Array) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for i in node.mesh.get_surface_count():
			var material: Material = node.get_active_material(i)
			report.append([hash(node.mesh.surface_get_arrays(i)), node.visibility_range_end, node.cast_shadow,
				cache._settings(material) if material != null else null])
	elif node is MultiMeshInstance3D and node.multimesh != null:
		report.append([node.transform, node.multimesh.instance_count, hash(node.get_meta("xf", []))])
	elif node is Light3D:
		report.append([node.transform, node.visible, node.light_color, node.light_energy, node.shadow_enabled])
	for child in node.get_children():
		_visit(child, report)

func _state(w, field: String, host: Fixture) -> Array:
	var site = w.get(field)
	_check(site != null and site.W == w and site.get_parent() == w, field + " attached")
	if site == null:
		return []
	var geometry := []
	_visit(w, geometry)
	var report := [cache._fingerprint(w.get_children()), hash(geometry),
		hash([map.outlines, map.decks, map._wall_grid, map.sin_paso, w.lamp_spots, w.extra_props, w.sin_muebles,
		cache.Obra.n_solids, cache.Asientos.list])]
	report.append(host.flowers.map(func(f): return [f.get("id"), f.get("p"), f.get("hidden")]))
	_check(host.flowers.size() == (2 if field == "cementerio" else 1), field + " flowers")
	_check(host.flowers.all(func(f): return is_instance_valid(f.node) and f.get("hidden") == true), field + " live flowers")
	if field == "cementerio":
		_check(site._mm.is_empty() and site._glow_mi != null and site._white_mm != null, "cemetery effects")
		report.append([site.bus_stop, site.shelter, site.gate_in, site.gate_out, site.saffron, site.trees_put,
			site.candles, site.graves, site.pair_rows, site.words, site._white, site._candle_at])
		_check(w.tree_info.size() == site.trees_put.size(), "tree count")
		var floors := []
		for i in range(map.decks.size() - int(site.decks), map.decks.size()):
			var deck: Dictionary = map.decks[i]
			var point: Vector2 = deck["o"]
			floors.append([map.on_deck(point), map.foot(point)])
		_check(not floors.is_empty() and floors.any(func(pair): return pair[0]), "cemetery footprint")
		report.append(floors)
		if not site._white.is_empty() and site._glow_mi != null:
			var first := int(site._white[0][0])
			host.sky_fx.night = 1.0
			w.fell_tree(first)
			site.tick(1.0)
			_check(not site._white[0][2] and site._glow_mi.visible, "night, tree down")
			host.sky_fx.night = 0.0
			w.unfell_tree(first)
			site.tick(1.0)
			_check(site._white[0][2] and not site._glow_mi.visible, "day, tree restored")
		return report
	var room = site.dentro
	_check(room != null and room.get_parent() == w and room.W == w, field + " interior")
	if room == null:
		return report
	report.append([site.door, room.door_out, room.in_door, room.in_spawn, room.out_spawn, room.out_h, room.open])
	if field == "camponuevo":
		_check(room.camino == site.camino and room.camino.get_parent() == room and room.open, "same side entrance")
		report.append([site.camino.door_out, site.camino.in_door, site.camino.in_spawn, site.camino.out_spawn, site.camino.out_h])
		_check(site._lights.size() == 4 and room._lights.size() == 4 and site._pc_spots.is_empty(), "four towers each")
		for hour in [22.0,12.0]:
			host.clock = hour
			site._process(0.0)
			for i in site._lights.size():
				var light = site._lights[i]
				_check(light is SpotLight3D and light.get_index() == i and light.visible == (hour >= 19.75), "tower order and light")
		return report
	for opened in [false,true]:
		site.set_open(opened)
		_check(room.open == opened and site._shut.visible != opened and site._open.visible == opened, field + " shop hours")
		_check(site._lights.all(func(l): return l.visible == opened), field + " lights")
		if field != "optica":
			_check(site.maniqui.out == opened and site.maniqui.W == w, field + " mannequin")
	if field == "tetoqa":
		_check(site.dummies.size() == site._slots.size() and site.semaforo.W == w, "dummies and traffic light")
	host.chavisca = true
	_check(site.open_at(6,2.0), field + " golismeo")
	host.chavisca = false
	return report

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--selftest") or not args.has("--sitios-cache"):
		quit(2)
		return
	cache = load("res://scripts/sitios_cache.gd")
	var world = load("res://scripts/world.gd")
	world._cache_sitios = false
	map = root.get_node("MapData")
	var host := Fixture.new()
	root.add_child(host)
	var decks: Array = map.decks.duplicate()
	var outlines: Array = map.outlines.duplicate()
	var walks: Array = map.sin_paso.duplicate()
	cache._dir = folder
	cache._said = true
	cache._baking = false
	cache._ship_key = ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for field: String in cache.PC_EXTERIORS.values():
		var step := "_build_" + field
		var file := folder + "/" + step + ".bin"
		var skip := args.has("--sin-sitios-extra")
		var control := []
		for mode in ["direct", "write", "read", "repair", "reread"]:
			map.decks = decks.duplicate()
			map.outlines = outlines.duplicate()
			map.sin_paso = walks.duplicate()
			map._wall_grid.clear()
			var sentinel := Vector2(15000.0, 17000.0)
			if field == "cementerio":
				# A fresh headless world has no previous floors. Make the same
				# alias as foot() does before the cemetery in a full boot.
				map.decks.push_front({"o": sentinel, "ax": Vector2.RIGHT, "half": 2.0, "wide": 2.0, "ramp": 1.0, "top": 37.5})
				_check(map.on_deck(sentinel) and is_same(map.decks, map._deck_list), "prior deck indexed")
			else:
				map.on_deck(Vector2.ZERO)
			var prior: Array = map.decks
			var prior_n := prior.size()
			var prior_hash := hash(prior)
			cache.Obra.n_solids = 0
			cache.Asientos.list.clear()
			cache.state.clear()
			host.flowers.clear()
			var w = world.new()
			host.add_child(w)
			w.tree_body = Node3D.new()
			w.add_child(w.tree_body)
			seed(1599)
			if mode == "repair" and not skip and FileAccess.file_exists(file):
				var bad := FileAccess.open(file, FileAccess.WRITE)
				bad.store_8(0)
				bad.close()
			var enabled: bool = mode != "direct"
			var work: Array = cache.wrap(w, [[field, Callable(w, step)]], enabled, false)
			var start := Time.get_ticks_usec()
			await work[0][1].call()
			var elapsed := Time.get_ticks_usec() - start
			if field == "cementerio":
				var place = w.get(field)
				_check(place != null and place.decks > 0 and map.decks.size() == prior_n + place.decks, "all cemetery floors")
				_check(hash(map.decks.slice(0, prior_n)) == prior_hash, "same old prefix")
				if enabled and not skip:
					_check(not is_same(prior, map.decks) and prior.size() == prior_n and hash(prior) == prior_hash, "preserved indexed alias")
				_check(is_equal_approx(map.foot(sentinel), 37.5) and is_same(map.decks, map._deck_list) and map._deck_n == map.decks.size(), "reindex on first foot")
			var state := _state(w, field, host)
			print("EXTERIORS ", field, " ", mode, " ", elapsed / 1000.0, " ms ", state.slice(0,3))
			if not enabled:
				control = state
			_check(control == state, field + " equivalent " + mode)
			_check(FileAccess.file_exists(file) == (enabled and not skip), field + " cache file " + mode)
			var hit: bool = String(cache.state.get(step, "")).begins_with("read in")
			_check(hit == (mode in ["read", "reread"] and not skip), field + " cache state " + mode)
			w.free()
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	host.free()
	print("EXTERIORS PC ", checks, " checks, ", failed, " failures")
	quit(1 if failed else 0)

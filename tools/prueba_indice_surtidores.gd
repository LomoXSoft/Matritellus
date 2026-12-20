extends SceneTree
## Godot --headless --path godot --script ../tools/prueba_indice_surtidores.gd -- --selftest
## Check all real providers, including new scripts, against the historical traversal.

var errors := 0
var checks := 0
var scanner

func _init() -> void:
	_run.call_deferred()

func _verify(world: Node, count: int) -> void:
	checks += 1
	var reference: Array = scanner._walk(world, 3)
	var actual: Array = scanner._stations(world)
	if reference != actual or reference.size() != count:
		errors += 1
		printerr("Station index mismatch ", checks, " slow ", reference.size(), " fast ", actual.size(), " expected ", count)

func _run() -> void:
	if not OS.has_feature("editor") or not OS.get_cmdline_user_args().has("--selftest"):
		quit(2)
		return
	var providers := []
	for file in DirAccess.get_files_at("res://scripts"):
		if not file.ends_with(".gd"):
			continue
		var path := "res://scripts/" + file
		if FileAccess.get_file_as_string(path).contains("\nfunc surtidores("):
			providers.append(load(path))
	if providers.size() < 5:
		printerr("Missing fuel providers")
		quit(1)
		return
	scanner = load("res://scripts/gasolina.gd").new()
	root.add_child(scanner)
	var w := Node3D.new()
	var away := Node3D.new()
	root.add_child(w)
	root.add_child(away)
	for i in providers.size():
		w.add_child(providers[i].new())
		_verify(w, i + 1)
	var count := providers.size()
	var move := w.get_child(3)
	w.move_child(move, 0)
	move.add_child(providers[0].new())
	_verify(w, count)
	move.reparent(away)
	_verify(away, 1)
	_verify(w, count - 1)
	root.remove_child(w)
	_verify(w, count - 1)
	root.add_child(w)
	move.reparent(w)
	_verify(away, 0)
	var parent := w
	for i in 4:
		var child := Node3D.new()
		parent.add_child(child)
		child.add_child(providers[0].new())
		_verify(w, count + mini(i + 1, 3))
		parent = child
	w.free()
	_verify(away, 0)
	away.free()
	scanner.free()
	print("STATION INDEX ", providers.size(), " scripts, ", checks, " checks, ", errors, " failures")
	quit(0 if errors == 0 else 1)

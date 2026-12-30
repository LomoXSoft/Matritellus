extends RefCounted
## Phones with a PowerVR chip make nothing beforehand (siesta.gd _frail): python tools/run_tests.py lote=powervr
## A phone made up beside the real one, with the name of the chip that is asked for; everything is put back.

class Phone extends "res://scripts/siesta.gd":
	func _phone() -> bool:                       # (whatever this computer draws with)
		return true

func run(t, g) -> void:
	var was: Dictionary = Settings.data.duplicate(true)
	var real = g.siesta
	var state := [g.phase, g.paused, g.luz_fx.all_night, g.luz_fx.level, g.cine_lock]
	real.goteo.off = true
	var S := Phone.new()
	S.forced = true
	g.add_child(S)
	S.setup(g)
	S.set_process(false)
	S.goteo.set_process(false)
	g.siesta = S
	for c in [["PowerVR B-Series BXM-8-256", "Imagination Technologies", true], ["POWERVR ROGUE GE8320", "", true], ["", "Imagination Technologies", true],
			["IMG BXM-8-256", "", true], ["Adreno (TM) 810", "Qualcomm", false], ["Mali-G57 MC2", "ARM", false], ["Xclipse 940", "Samsung", false], ["", "", false]]:
		S.chip = [c[0], c[1]]
		var who := "%s / %s" % [c[0], c[1]]
		var none: bool = c[2]
		t._check(S.skip_previews() == none, "%s: graphics previews at boot" % who)
		var weather = preload("res://scripts/tormenta.gd").new()
		g.add_child(weather)
		weather.setup(g)
		t._check(weather._bolt.visible == not none, "%s: lightning preview" % who)
		weather.free()
		Settings.data["shadows"] = 1
		Settings.data["sombras"] = ""
		Settings.data["noche"] = ""
		t._check(S.holds() == not none, "%s: %s" % [who, "no board" if none else "the board, as before"])
		g.sun.shadow_enabled = false
		g.apply_graphics()
		t._check(g.sun.shadow_enabled == none, "%s: shadows %s" % [who, "at once" if none else "wait for the board"])
		# the first night's turn, with the map open: its list is empty, so all it does is say that it is done
		S.mark()
		var d = S.goteo
		d._filled = true
		d.queue = []
		d.view = SubViewport.new()
		d._wait = 0.0
		d._touched = -100000
		g.luz_fx.all_night = false
		g.luz_fx.level = 1
		g.phase = "play"
		g.cine_lock = false
		g.paused = true
		d._process(0.1)
		t._check((String(Settings.data["noche"]) == "") == none, "%s: goteo %s" % [who, "does nothing" if none else "works, as before"])
		t._check(g.luz_fx.all_night, "%s: the second sun stays on by night" % who)
		if is_instance_valid(d.view):
			d.view.free()
		d.view = null
	Settings.data["shadows"] = 0
	S.goteo._process(0.1)
	t._check(not g.luz_fx.all_night and not S.holds(), "without shadows, nothing of all this")
	g.siesta = real
	real.goteo.off = false
	S.queue_free()
	g.phase = state[0]
	g.paused = state[1]
	g.luz_fx.all_night = state[2]
	g.luz_fx.level = state[3]
	g.cine_lock = state[4]
	Settings.data = was
	g.apply_graphics()

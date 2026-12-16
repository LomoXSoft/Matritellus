extends RefCounted
## --selftest --guardado-seguro. All writes below are in this run's own paths.
const Store = preload("res://scripts/guardado_seguro.gd")

func _money(path: String) -> int:
	var d = Store.read_slot(path)
	return int(d.get("money", -1)) if d is Dictionary else -1

func run(t) -> void:
	var g = t.g
	var prefix: String = g.save_prefix
	g.save_prefix = "user://selftest_seguro_%d_" % Time.get_ticks_usec()
	var path: String = g._slot_path(g.slot)
	var dst := ProjectSettings.globalize_path(path)
	var legacy := {"si": 2, "day": 0, "money": 137}
	var ok := Store.write_slot(path, legacy)
	t._check(ok and _money(path) == 137, "a legacy slot with a day and mission step is accepted")
	if not ok:
		g.save_prefix = prefix
		return
	g.money = 246
	t._check(g._save(g.save_si) and _money(path) == 246 and _money(path + ".bak") == 137,
		"normal save publishes a complete new slot and keeps the previous JSON")
	t._check(not Store.write_slot(path, {"money": 0}) and _money(path) == 246,
		"an invalid staged snapshot cannot replace the last valid slot")
	var moved := DirAccess.rename_absolute(dst, dst + ".old") == OK
	t._check(moved and _money(path) == 246 and Store.from_backup(path) and Store.write_slot(path, legacy),
		"interruption between moving the primary and publishing the new slot recovers the last committed save")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string("{")
		f.close()
	t._check(_money(path) == 246 and g._slot_label(g.slot).contains(Loc.t("m_backup")),
		"a truncated primary offers the previous save")
	var recovered: Dictionary = g._book_slot(g.slot)
	t._check(recovered.has("do") and recovered.mission == Loc.t("m_backup") and "246" in recovered.summary,
		"the book names the backup and uses its balance")
	t._check(Store.write_slot(path, legacy) and _money(path + ".bak") == 246,
		"writing over a corrupt slot preserves its good backup")
	DirAccess.remove_absolute(dst)
	t._check(g._load_slot(g.slot) == null and not Store.occupied(path),
		"an intentionally deleted slot stays empty despite its backup")
	var empty: Dictionary = g._book_slot(g.slot)
	t._check(empty.get("plain", false) and not empty.has("do") and empty.mission == Loc.t("m_empty"),
		"the book cannot open a deleted slot")
	var other := (int(g.slot) + 1) % 3
	var other_path: String = g._slot_path(other)
	var preview := {"si": g._idx("maruja"), "clock": 11.5, "money": 50, "weekday": 0}
	if Store.write_slot(other_path, preview):
		g.menu.open("slots")
		var book = g.menu.book
		t._check(book != null and book.selected == other and book._who == "maruja" and book._note.text == Loc.t("obj_maruja")
			and "11:30" in g.menu._items[other].summary, "the book opens on the first playable save with its time, neighbour and objective")
		g.menu._move(1)
		t._check(g.menu.sel == 3, "navigation skips both empty slots and reaches Back")
		g.menu.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(other_path))
	else:
		t._check(false, "write the book preview fixture")
	g.money = 131
	var saved: bool = g._save(g.save_si)
	t._check(saved and not FileAccess.file_exists(path + ".bak"), "a new game does not inherit a deleted slot's backup")
	# A directory in the temporary file's place fails staging on all supported platforms.
	var blocked := DirAccess.make_dir_absolute(dst + ".tmp") == OK
	t._check(blocked, "failed-write fixture blocks the staging file")
	if blocked:
		g.money = 300
		g._pause_save()
		t._check(g.hud.toast_label.get_parsed_text().contains(Loc.t("t_save_error")) and _money(path) == 131,
			"manual save reports failure without overwriting the old slot")
		var count: int = g.autosaves
		var enabled: bool = Settings.data["autoguardado"]
		Settings.data["autoguardado"] = true
		g.autosave_test = true
		g._auto_due = true
		g._autosave_tick()
		t._check(not g._auto_due and g.autosaves == count and _money(path) == 131,
			"failed autosave neither counts as saved nor retries every frame")
		Settings.data["autoguardado"] = enabled
		g.autosave_test = false
		var v = g.viaje
		g.stats.erase("bus_viajes")
		v.buy_ticket(6, true)
		v.leave("camunas", "bus")
		t._check(g.money == 300 and not g.stats.has("bus_viajes") and not v.going and not v.written and not g.cine_lock
			and not v.save_locked() and not MapData.viaje.has("trip") and _money(path) == 131,
			"failed inter-town departure refunds both tickets and restores control before unloading the town")
		var removed := DirAccess.remove_absolute(dst + ".tmp") == OK
		t._check(removed and g._save(g.save_si) and _money(path) == 300,
			"after the write problem is solved the same slot can be saved again")
	for suffix in ["", ".bak", ".old", ".tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(dst + suffix)
	g.save_prefix = prefix

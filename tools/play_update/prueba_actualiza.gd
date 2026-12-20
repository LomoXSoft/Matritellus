extends Node

# Exercise real updater code with a fake Play plugin. No browser, login or device.
const Updater = preload("res://actualiza.gd")
class FakePlay extends RefCounted:
	signal update_info(availability: int, code: int, immediate: bool, flexible: bool)
	signal update_failed(why: String)
	signal update_state(status: int)
	signal update_result(result: int)
	var calls := 0
	var starts := 0
	var immediate_requested := false
	var allowed := true
	func check() -> void:
		calls += 1
	func start(immediate: bool) -> bool:
		starts += 1
		immediate_requested = immediate
		return allowed

class Probe extends Updater:
	var store_visits := 0
	func open_store() -> void:
		opened = PLAY_STORE
		store_visits += 1

var found := 0
var checks := 0
var failed := 0

func update_found() -> void:
	found += 1

func update_changed() -> void:
	pass

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func begin() -> Probe:
	var u := Probe.new()
	add_child(u)
	u.setup(self)
	u.mine = "0.5.0"
	u._bind_play(FakePlay.new())
	u._ask_play()
	return u

func _ready() -> void:
	var a := begin()
	a._ask_play()
	expect(a._gp.calls == 1 and a.state == "asking", "one active request")
	a._gp.update_failed.emit("simulated network error")
	await get_tree().process_frame
	expect(a.state == "failed" and not a.available() and not a._gp_timer.is_stopped(), "retry scheduled")
	a._play_timeout()
	expect(a._gp.calls == 2 and a.state == "asking", "retries once")
	a._gp.update_info.emit(2, 505, false, false)
	await get_tree().process_frame
	expect(a.available() and a.play and a.latest == "0.5.5" and found == 1, "offer without native flow")
	a.go()
	expect(a.store_visits == 1 and a._gp.starts == 0, "store fallback")
	a._gp.update_failed.emit("late failure")
	a._gp.update_info.emit(1, 0, false, false)
	await get_tree().process_frame
	expect(a.available() and found == 1, "late failure does not clear offer")
	var b := begin()
	b._gp.update_info.emit(2, 505, true, true)
	await get_tree().process_frame
	b.go()
	expect(b._gp.starts == 1 and b._gp.immediate_requested and b.store_visits == 0, "immediate")
	b._gp.update_result.emit(0)
	await get_tree().process_frame
	expect(b.store_visits == 0, "cancel stays in the game")
	b.go()
	expect(b.store_visits == 1 and b._gp.starts == 1, "no reused AppUpdateInfo")
	var c := begin()
	c._play_info(2, 505, false, true)
	c._gp.allowed = false
	c.go()
	expect(c._gp.starts == 1 and not c._gp.immediate_requested and c.store_visits == 1, "refused flexible flow")
	var d := begin()
	d._play_info(2, 505, false, true)
	d.go()
	d._gp.update_result.emit(1)
	await get_tree().process_frame
	expect(d.store_visits == 1, "async flow failure")
	var e := begin()
	e._play_info(0, 0, false, false)
	expect(e.state == "failed", "unknown is not current")
	e._play_timeout()
	e._play_timeout()
	e._play_timeout()
	expect(e.state == "failed" and e._gp.calls == 2 and e._gp_timer.is_stopped(), "no endless retry")
	e._play_info(2, 505, true, false)
	expect(e.available(), "late successful reply")
	var f := begin()
	f._play_info(1, 0, false, false)
	expect(f.state == "same" and not f.available(), "not available")
	f._notification(NOTIFICATION_APPLICATION_RESUMED)
	expect(f._gp.calls == 1, "no repeated request on immediate return")
	f._gp_sent_ms -= Updater.PLAY_REFRESH_MS
	f._notification(NOTIFICATION_APPLICATION_RESUMED)
	expect(f._gp.calls == 2, "resume refresh")
	f._play_info(2, 500, true, false)
	expect(not f.available(), "no same version")
	var h := Updater.new()
	h.dry = true
	h.open_store()
	expect(h.opened == "https://play.google.com/store/apps/details?id=com.lomoxgames.matritellus", "manual store link")
	h.free()
	print("PLAY_CHECKS ", checks, " FAILED ", failed)
	get_tree().quit(1 if failed else 0)

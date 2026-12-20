extends SceneTree
## Godot --headless --audio-driver Dummy --path godot --script ../tools/prueba_motor_arranque.gd -- --selftest

var failed := 0

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func _run() -> void:
	var sfx = root.get_node("Sfx")
	var player: AudioStreamPlayer = sfx._engine
	_check(not player.playing, "engine running before gameplay")
	sfx.engine(false, 0.0)
	_check(not player.playing and player.volume_db <= -79.0, "engine running on foot")
	for sound in ["car", "electric", "avispino", "rula", "diesel", "car"]:
		sfx.engine(true, 5.0, 0.2, sound)
		var expected: AudioStream = sfx._car
		match sound:
			"electric": expected = sfx._electric
			"diesel": expected = sfx._tractor
			"avispino", "rula": expected = sfx.moped_loop(sound)
		_check(expected != null and player.stream == expected and player.playing, sound)
		var playback := player.get_stream_playback()
		sfx.engine(true, 6.0, 0.3, sound)
		_check(player.get_stream_playback() == playback, "loop restarted " + sound)
		sfx.hold(true)
		_check(sfx.held() and player.stream_paused, "pause " + sound)
		sfx.hold(false)
		_check(not sfx.held() and not player.stream_paused and player.playing, "resume " + sound)
	sfx.engine(false, 0.0)
	_check(not player.playing, "engine running after exit")
	sfx.engine(true, 1.0)
	_check(player.playing and player.stream == sfx._car, "same car re-entry")
	sfx.engine(false, 0.0)
	print("MOTOR ARRANQUE ", failed, " failures")
	quit(0 if failed == 0 else 1)

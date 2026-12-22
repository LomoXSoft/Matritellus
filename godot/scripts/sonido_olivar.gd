extends Node
## A small speaker inside the cab. The town's radio stays paused on its own track.
var radio := AudioStreamPlayer3D.new()
var motor := AudioStreamPlayer.new()
var speaker: StringName
var tunes := []
var song := 0
var active := false
var rustle := 0.0
var last_swing := 0.0
var last_critical := 0.0

func install(tractor: Node3D) -> void:
	speaker = "Olivar%d"%get_instance_id()
	var idx := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(idx,speaker)
	AudioServer.set_bus_send(idx,"Music")
	var bass := AudioEffectHighPassFilter.new()
	bass.cutoff_hz = 385
	var grit := AudioEffectDistortion.new()
	grit.mode = AudioEffectDistortion.MODE_ATAN
	grit.drive = 0.24
	grit.post_gain = 11.0
	var treble := AudioEffectLowPassFilter.new()
	treble.cutoff_hz = 3100
	for effect in [bass,grit,treble]: AudioServer.add_bus_effect(idx,effect)
	tractor.add_child(radio)
	radio.position = Vector3(0,1.68,0)
	radio.bus = speaker
	radio.unit_size = 12.0
	radio.max_db = -9
	radio.volume_db = -10
	radio.panning_strength = 0.65
	radio.attenuation_filter_cutoff_hz = 1850.0
	radio.finished.connect(_next)
	if not Ambience.stations.is_empty():
		var st: Dictionary = Ambience.stations[maxi(0,Ambience.station-1)]
		tunes = st.tracks.duplicate()
		song = int(st.i)
	add_child(motor)
	motor.bus = "SFX"
	motor.volume_db = -60

func _next() -> void:
	for i in tunes.size():
		var file: String = tunes[song%tunes.size()]
		song += 1
		var stream := Ambience._file_stream(file,tunes.size()==1)
		if stream==null: continue
		var first := radio.stream==null
		radio.stream = stream
		radio.play(minf(19,stream.get_length()*0.21) if first else 0)
		return
	radio.stream = Ambience._stream("lofi",true)
	if radio.stream: radio.play()

func page(id: String) -> void:
	active = id in ["unload","role","harvest","pull","extra","dump","cook","break","lunch"]
	if active and radio.stream==null: _next()
	radio.stream_paused = not active
	motor.stop()
	last_swing = 0
	last_critical = 0

func pause(on: bool) -> void:
	radio.stream_paused = on or not active
	motor.stream_paused = on

func step(dt: float,m,pulling: bool) -> void:
	var r: int = m.s.role
	var running: bool = not pulling and ((r==0 and m.latch>=0) or (r==1 and m.held))
	if running and not motor.playing:
		motor.stream = Sfx._make(84 if r==0 else 284,0.5,3 if r==0 else 1,0,true)
		motor.volume_db = -52
		motor.play()
	if motor.playing:
		motor.pitch_scale = (1.0+0.12*m.heat/100.0 if r==0 else 0.95)+sin(m.time*48)*0.043+m.swing[0]*0.26
		motor.volume_db = move_toward(motor.volume_db,-26 if running else -60,dt*148)
		if motor.volume_db<=-59: motor.stop()
	if not pulling:
		if m.swing[0]>last_swing:
			Sfx.noise([0.24,0.09,0.18,0.095][r],-24)
			if r>=2: Sfx.beep(243 if r==2 else 390,0.11,2,-17,-160)
		if m.critical>last_critical:
			Sfx.beep(1050,0.13,2,-19,420)
			Sfx.beep(1575,0.22,2,-24,630)
		last_swing = m.swing[0]
		last_critical = m.critical
	rustle -= dt
	if rustle<=0 and ((pulling and m.held) or (not pulling and m.turning>0)):
		rustle = 0.3 if pulling else 0.22
		Sfx.noise(0.31 if pulling else 0.13,-28)

func _exit_tree() -> void:
	var idx := AudioServer.get_bus_index(speaker)
	if idx>0: AudioServer.remove_bus(idx)

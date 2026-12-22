extends AudioStreamPlayer3D
## Las pistas de calle ya llevan el timbre del altavoz. La distancia y la
## dirección las resuelve Godot desde el remolque, no desde el tractor.
const RANGE := 36.0
const LEVEL := -6.0
const DUCK := -17.0
var last_time := -1.0

func install(holder: Node3D,track: AudioStream,height: float) -> void:
	holder.add_child(self)
	if track is AudioStreamOggVorbis: track.loop = true
	stream = track
	bus = "Music"
	position.y = height
	unit_size = 7.5
	max_distance = RANGE
	panning_strength = 0.74
	volume_db = LEVEL
	max_db = LEVEL

func follow(listener: Vector2,seconds: float,dt: float,enabled: bool,speaking: bool) -> void:
	var p := global_position
	if not enabled or listener.distance_squared_to(Vector2(p.x,p.z))>=RANGE*RANGE:
		if playing: stop()
		last_time = -1
		return
	var jump := not playing or absf(seconds-last_time)>0.5
	var target := DUCK if speaking else LEVEL
	volume_db = target if jump else move_toward(volume_db,target,dt*(68.0 if speaking else 21.0))
	max_db = volume_db
	# Al doblar una esquina o cargar partida la pieza ya va por su compás.
	if jump: play(fposmod(seconds,stream.get_length()))
	last_time = seconds

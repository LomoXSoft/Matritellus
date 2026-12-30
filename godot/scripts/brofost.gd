extends "res://scripts/furgoneta_reparto.gd"
const Body = preload("res://scripts/brofost_body.gd")
const LOOK := {"hat":"cap","hat_color":0x1d4882,"hair":0x4e2f20,"skin":0xffbe88,"shirt":0x2269ae,"top":4,"brows":1,"face":5,"shoes":0x242637}
const DAYS := [
	["real_73","real_59","real_47","real_33","tin_x11","bar","rom_19","regidor_12","clavel_28","clavel_62","out"],
	["constitucion_77","constitucion_75","constitucion_49","constitucion_25","tin_x11","bar","romero_35b","delicias_30","delicias_56","clavel_72","out"]
]

func _init(game) -> void:
	super(game,"brofost",LOOK,DAYS,Vector2(-61.22,95.41),-0.75)

func _load_box() -> void:
	fill_parcel(box)

static func fill_parcel(parcel: Node3D) -> void:
	parcel.add_child(Parts.part("box",0xf4f8ff,Vector3.ZERO,Vector3(0.71,0.39,0.43)))
	parcel.add_child(Parts.part("box",0x215796,Vector3(0,0.15,0),Vector3(0.725,0.087,0.45)))
	Body.decal(parcel,Body.MARK,Vector3(0,-0.032,0.218),Vector2(0.55,0.184),0)

func _cooler() -> AudioStreamPlayer3D:
	var hum := AudioStreamWAV.new()
	hum.mix_rate = 11025
	hum.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	data.resize(hum.mix_rate*2)
	for i in hum.mix_rate:
		var t := TAU*i/hum.mix_rate
		var wave := sin(94*t)+0.4*sin(188*t)+0.22*sin(281*t)+0.08*sin(376*t)
		data.encode_s16(i*2,roundi(wave*(1+0.07*sin(3*t))*7000))
	hum.data = data
	hum.loop_mode = AudioStreamWAV.LOOP_FORWARD
	hum.loop_end = hum.mix_rate
	var audio := AudioStreamPlayer3D.new()
	audio.stream = hum
	audio.bus = "SFX"
	audio.position = Vector3(0,2.3,1)
	audio.unit_size = 3.0
	audio.max_distance = 15.0
	audio.volume_db = -16.0
	van.add_child(audio)
	return audio

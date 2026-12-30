extends "res://scripts/furgoneta_reparto.gd"
const Body = preload("res://scripts/primo_body.gd")
const LOOK := {
	"hat":"","hair":0x513020,"hair_style":35,"skin":0xd99060,"face":9,
	"brows":1,"eye_color":0x523422,"glasses":2,
	"top":17,"shirt":0x00b8dd,"shirt2":0x23374e,"shirt3":0xe1f6fc,
	"shoe_type":6,"shoes":0x493227,"build":1.055
}
# Use the opposite approach to Brofost each day and park further along for lunch.
const DAYS := [
	["constitucion_81","constitucion_71","constitucion_55","constitucion_31","tinf_c50","bar","stana_16","stana_28","stana_42","stana_50","out"],
	["real_69","real_55","real_45","real_25","tinf_c7","bar","roma_45","roma_37","roma_27","roma_17","out"]
]

func _init(game) -> void:
	super(game,"primo",LOOK,DAYS,Vector2(-77.0,97.0),-0.16)

func _load_box() -> void:
	fill_parcel(box)

static func fill_parcel(parcel: Node3D) -> void:
	Body.parcel(parcel,Vector3.ZERO,Vector3(0.70,0.44,0.46))

extends "res://scripts/furgoneta_reparto.gd"
const Body = preload("res://scripts/gaseosas_body.gd")
const LOOK := {
	"hair_style":5,"hair":0x633125,"skin":0xffbc86,"lashes":1,"earrings":1,
	"brows":0,"eye_color":0x44633f,"hat":"cap","hat_color":0xb82936,
	"top":17,"shirt":0x108885,"shirt2":0x21394b,"shirt3":0xffce42,
	"shoe_type":0,"shoes":0xf8f2de
}
const DAYS := [
	["clavel_14","clavel_38","clavel_60","regidor_45","rom_21","bar","stana_54","stana_62","stana_72","stana_74b","out"],
	["delicias_39","delicias_21t","delicias_3","real_63","real_53","bar","rom_18b","rom_24c","clavel_22","clavel_64","out"]
]
const DRINKS := ["cafe","roster","gaseosa","m_horchata","m_chocolate","vino"]

func _init(game) -> void:
	super(game,"gaseosas",LOOK,DAYS,Vector2(-69.0,96.0),-1.42)

# Leave the doorstep clear of the long cab, including the view from the road.
func _address(id: String, front: Vector2) -> void:
	super._address(id,front)
	if id in ["bar","out"] or not stops.has(id): return
	var stop: Dictionary = stops[id]
	var room: float = (stop.p-MapData.nodes[stop.a]).dot(stop.u)
	stop.p -= stop.u*clampf(room-5.0,0.0,2.85)

func _load_box() -> void:
	driver.voice = "adult_f"
	fill_parcel(box)

static func fill_parcel(parcel: Node3D) -> void:
	Body.crate(parcel,Vector3.ZERO,Body.RED,true)
	Parts.merge_under(parcel)

func _handoff(dt: float,pp: Vector2) -> void:
	super._handoff(dt,pp)
	if box.visible:
		driver.box_hands(box.position+Vector3(-0.385,0.015,-0.05),box.position+Vector3(0.385,0.015,-0.05))

func _walk(at: Vector2,dt: float,speed := 1.62) -> bool:
	return super._walk(at,dt,maxf(2.45,speed))

func chat() -> void:
	if not can_chat(G.player.p): return
	driver.tick_bark(30.0)
	_face_player(G.player.p)
	G.player.h = driver.h+PI
	G.talk_npc = driver
	var before: String = G.phase
	G.ask(driver,driver.shown_name(),Loc.t("gaseosas_q").pick_random(),[
		[Loc.t("venta_comprar"),_choose.bind(before,"buy")],
		[Loc.t("venta_hablar"),_choose.bind(before,"chat")],
		[Loc.t("venta_nada"),_choose.bind(before,"leave")]])

func _choose(before: String,what: String) -> void:
	G.phase = before
	G.talk_npc = null
	if not can_chat(G.player.p): return
	match what:
		"buy": G.mostrador._window(driver,{"id":kind,"goods":DRINKS},before)
		"chat": super.chat()

func tick(dt: float,pp: Vector2) -> void:
	if is_instance_valid(driver) and (G.talk_npc==driver or G.mostrador.win.get("n")==driver):
		return
	super.tick(dt,pp)

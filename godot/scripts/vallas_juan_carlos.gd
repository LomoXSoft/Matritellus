extends "res://scripts/parcela.gd"
## Two hoardings on the vacant corner at Las Viñas. Local +Z looks up the avenue.
const Pancarta = preload("res://scripts/pancarta.gd")
const Ads = preload("res://scripts/anuncios_juan_carlos.gd")
const CENTRE := Vector2(-514.43, 187.87)
const ALONG := Vector2(-3.28, 7.77)
const STEEL := 0x555e58
const RIM := 0x884735
const UV := [Vector2(0,1), Vector2(1,1), Vector2(1,0), Vector2(0,0)]
var event_lines: Array[Label3D] = []
var title: Label3D
var caption: Label3D
var print_face := StandardMaterial3D.new()
var day := -1
var game

func build(world) -> void:
	W = world
	name = "VallasJuanCarlos"
	W.add_child(self)
	game = W.get_parent()
	_frame(CENTRE, ALONG.normalized(), MapData.height(CENTRE))
	for x: float in [-3.75, 0.0, 3.75]:
		var y := ground(x,-0.23)
		cbox(Vector3(x,y,-0.23),Vector3(0.52,0.42,0.55),"hormigon")
		cbox(Vector3(x,y+0.23,-0.23),Vector3(0.34,0.05,0.31),STEEL)
		box(x-0.085,y+0.24,-0.305,0.17,7.14-y,0.15,STEEL)
		solid(Vector3(x,y+0.5,-0.23),Vector3(0.24,1.3,0.23))
	_mats["evento"] = Pancarta.tela()
	_mats["anuncio"] = print_face
	_panel(0.98,"anuncio")
	_panel(4.23,"evento")
	solid(Vector3(0,4.175,-0.09),Vector3(8.44,6.39,0.4))
	_event()
	title = _sign("",Vector3(-1.53,3.025,0.05),96,0xffffff,0.01)
	caption = _sign("",Vector3(-1.53,1.92,0.05),64,0xffffff,0.008)
	_commit()
	_refresh()

func _panel(y: float, key: String) -> void:
	# Two courses of rails behind the sheet, folded edges, cover strips and fixings.
	cbox(Vector3(0,y+1.57,-0.046),Vector3(8.4,3.10,0.092),0xabaea3)
	for h: float in [0.32,2.82]:
		cbox(Vector3(0,y+h,-0.122),Vector3(8.31,0.11,0.068),0x707973)
	for i in range(-4,5):
		cbox(Vector3(i*0.94,y+1.57,-0.097),Vector3(0.031,3.04,0.016),0x7f8882)
	for x: float in [-4.16,4.16]:
		cbox(Vector3(x,y+1.57,0),Vector3(0.12,2.94,0.22),RIM)
	for h: float in [0.05,3.09]:
		cbox(Vector3(0,y+h,0.003),Vector3(8.44,0.1,0.22),RIM)
		for i in range(-4,5):
			cbox(Vector3(i*1.03,y+h,0.117),Vector3(0.033,0.033,0.019),0xbcafa2)
	quad(Vector3(-4.11,y+0.09,0.014),Vector3(4.11,y+0.09,0.014),
		Vector3(4.11,y+3.05,0.014),Vector3(-4.11,y+3.05,0.014),key,Vector3.BACK,UV)

func _event() -> void:
	var flower := StandardMaterial3D.new()
	flower.albedo_texture = preload("res://assets/tinf_mural/flor.png")
	flower.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_mats["flor"] = flower
	Pancarta.oculta(flower,self)
	for side: int in [-1,1]:
		var x := 3.36 * side
		quad(Vector3(x-0.59,4.39,0.038),Vector3(x+0.59,4.39,0.038),
			Vector3(x+0.59,5.57,0.038),Vector3(x-0.59,5.57,0.038),"flor",Vector3.BACK,UV)
		Pancarta.frutas(self,Transform3D(Basis(),Vector3(x,4.79,0.044)),1.44,side>0)
	for i in 2:
		var l := _sign(Pancarta.linea(i),Vector3(0,6.38 if i==0 else 5.18,0.052),
			96 if i==0 else 64,Pancarta.color(i),0.012 if i==0 else 0.008)
		Pancarta.apunta(l,i,7.57 if i==0 else 5.18)
		event_lines.append(l)

func _process(_delta: float) -> void:
	if game.day_n != day:
		_refresh()

# Save games, sleep and travel all restore the same absolute day counter.
func _refresh() -> void:
	day = game.day_n
	var ad: Array = Ads.LIST[posmod(day,Ads.LIST.size())]
	print_face.albedo_texture = Ads.poster(ad)
	title.font = Ads.SCRIPT if ad[7] else _negrita()
	_line(title,ad[0],ad[2],4.36,0.0095 if ad[7] else 0.013)
	_line(caption,ad[1],ad[3],4.26,0.008)

func _line(label: Label3D, words: String, ink: int, width: float, pixel: float) -> void:
	label.text = words
	label.modulate = Parts.col(ink)
	var length := label.font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
	label.pixel_size = minf(pixel,width/length)

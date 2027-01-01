extends RefCounted
const Foski = preload("res://scripts/foski.gd")
const Parts = preload("res://scripts/parts.gd")
const TOP := 112
const INCOGNITO := 113
const COAT := 0xb88552
const GREEN := 0x8dff2a
const ANGELUS_NUMBER := "13"          # on his vest, chest and back (bad luck: he is the one who asks you about death)
const SHORTS := 0x1c1d24
const PIPING := 0xf4f1e8
const DIGITS := {                     # five by seven, for a number on a vest
	"0": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"], "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
	"2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"], "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
	"4": ["10010", "10010", "10010", "11111", "00010", "00010", "00010"], "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
	"6": ["01110", "10000", "11110", "10001", "10001", "10001", "01110"], "7": ["11111", "00001", "00010", "00100", "00100", "01000", "01000"],
	"8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"], "9": ["01110", "10001", "10001", "01111", "00001", "00001", "01110"]}

## Ángelus's vest is a basketball one (the user, 26 Nov 2026: "Ponle algún número a la camiseta de Ángelus, que parezca
## más una camiseta de basket que eso que parece un vestido"): his number on chest and back, white piping, and dark
## shorts under its hem, so that the green stops at the waist. (Put on again after any set_look.)
static func _print(c, disguised: bool) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = dorsal(ANGELUS_NUMBER)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.roughness = 1.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	Foski.print_on(c, m, 0.2, 0.7, 64.0 / 44.0, "angelus_dorsal")
	if disguised: return
	var back: MeshInstance3D = Foski.print_on(c, m, 0.27, 0.68, 64.0 / 44.0, "angelus_dorsal_atras")
	back.rotation.y = PI

static func jersey(c) -> void:
	_print(c,false)
	c._band(SHORTS, 0.36, 0.24, 0.014)
	c._band(PIPING, 0.487, 0.022, 0.017)                # the vest's hem
	c._band(PIPING, 0.893, 0.014, 0.007)                # ...and its neck and armholes
	for sx in [-1.0, 1.0]:
		c._strip(PIPING, sx * PI / 2.0, 0.5, 0.88, 0.03, 0.005, 0.012)
		c._strip(GREEN, sx * PI / 2.0, 0.26, 0.47, 0.03, 0.017, 0.012)      # the stripe goes on down the shorts, in the vest's green

## a number for a vest: white, dark-edged
static var _dorsal := {}
static func dorsal(text: String) -> ImageTexture:
	if _dorsal.has(text):
		return _dorsal[text]
	const CELL := 5
	const W := 64
	const H := 44
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 0.0))
	var x0: int = int((W - (text.length() * 6 - 1) * CELL) * 0.5)
	var y0: int = int((H - 7 * CELL) * 0.5)
	var edge: Color = Parts.col(0x123a18)
	for grow in [2, 0]:                                  # its dark edge first, the white over it
		for i in range(text.length()):
			var rows: Array = DIGITS.get(text[i], [])
			for r in range(rows.size()):
				for q in range(5):
					if String(rows[r])[q] == "1":
						img.fill_rect(Rect2i(x0 + (i * 6 + q) * CELL - grow, y0 + r * CELL - grow, CELL + grow * 2, CELL + grow * 2), edge if grow > 0 else Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	_dorsal[text] = tex
	return tex

## The open raincoat rather defeats the purpose of the disguise.
static func coat(c) -> void:
	var r: float = c._r(0.7)
	var step := 0.06/r
	c._band(0x71442d,0.455,0.055,0.009)
	c._band(0x75492c,0.272,0.021,0.008)
	for i in range(-2,3):
		c._strip(GREEN,i*step,0.49,0.906,0.072,0.002,0.008)
	_print(c,true)
	c._strip(SHORTS,0,0.248,0.49,0.07,0.01,0.014)
	for side in [-1,1]:
		var edge: float = side*step*2.85
		c._strip(0x7b4d33,edge,0.49,0.9,0.067,0.01,0.015)
		c._strip(0xe4b978,edge,0.57,0.9,0.059,0.022,0.014)
		c._strip(0xe4b978,edge+side*step,0.8,0.87,0.083,0.015,0.022)
		c._strip(0x74422b,side*0.86,0.37,0.4,0.133,0.013,0.013)
		c._strip(0xdca76e,side*0.86,0.388,0.425,0.146,0.017,0.018)
		for y in [0.35,0.455,0.55]:
			c._dot(0x37291f,side*0.25,y,0.035,0.5,0.023)

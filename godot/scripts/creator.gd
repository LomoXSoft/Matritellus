extends RefCounted
## Character creation: the list of choices and how a set of choices becomes a look for chara.gd.
## A character is saved as an array of indices, one per option, in this order. New options and new values are only
## ever appended, so old saves stay valid.

const CharaS = preload("res://scripts/chara.gd")

# Award-only selection codes. The renderer uses the same polo and kit as the neighbours.
const TENNIS := [107,108,109,110]
const TENNIS_KITS := [
	{"shirt":0xfffaf0,"hat":"diadema","hat_color":0xd8282e,"tennis_trim":0xc92432},
	{"shirt":0x94c8ed,"hat":"cap","hat_color":0xf8f6e9,"tennis_trim":0x21457a},
	{"shirt":0xeb146b,"hat":"visera","hat_color":0xfffcf4,"tennis_trim":0xffeecb},
	{"shirt":0x7032a4,"hat":"cinta","hat_color":0x46dfbf,"tennis_trim":0x74ffe0}]

static func tennis_kit(i: int) -> Dictionary:
	return TENNIS_KITS[i].merged({"top":39,"bottom":4,"shoe_type":23,"shoes":0xfaf7ef})

const OPTIONS := [
	{"key": "hat", "values": ["cap", "beret", "straw", "", "parpusa", "fedora", "bombin", "pamela", "panoleta", "diadema", "beisbol", "beisbol_atras", "vaquero", "chef", "mantilla", "visera", "lana", "copa", "pescador", "cinta", "invierno", "duende", "panama", "pompon", "panoleta_lunares", "panoleta_encaje", "mantilla_encaje"]},      # (4 on: from free models, chara.gd SOMBREROS; 13: chef hat)
	{"key": "hat_color", "values": [0x1f9a55, 0xc0392b, 0x2f6bb5, 0xe6b422, 0x26262b, -1, 0xf2efe6, 0x855446, 0x2c4a7a]},      # a cap's colour, or the band round a straw hat (-1: red and gold)
	{"key": "shirt", "values": [0xe8553d, 0x3b5fa8, 0xf8f8f8, 0x7fb069, 0xe6c229, 0x26262b, 0xef8fa9, 0x9d4edd, 0xef7f1a, 0x2a9d8f, 0x8a6a48, 0x8d99ae]},
	{"key": "skin", "values": [0xfbd7b5, 0xf6c9a0, 0xe9b58c, 0xc98e5f, 0x8d5a3b, 0xffe6d4, 0xd9a078, 0x593726]},
	{"key": "hair", "values": [0x5a3a22, 0x2a1c14, 0xd9a441, 0xb5451b, 0xd9d9de, null, 0x3b6fd9, 0xe86aa6, 0x9a9aa0, 0x97633b, 0xbe974b, 0x13121b, 0x791e38]},
	{"key": "eyes", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]},
	{"key": "eye_color", "values": [0x2a1c14, 0x111111, 0x2f6bb5, 0x3f7d4a, 0xb9812e, 0x7d8a96, 0x7b52ab, 0x4c9c96, 0x9a692f, 0x636e35]},
	{"key": "brows", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]},                  # (4-5: from free models, chara.gd CEJAS; 6-8: expressive curved brows)
	{"key": "face", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]}, # beards, see chara.gd and rasgos.gd
	{"key": "gender", "values": [0, 1]},          # 0 man, 1 woman: only changes how people talk to you
	{"key": "hair_style", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56]},     # (13 on: from free models, chara.gd PELOS; 17 buzz cut in hair colour; 31 curlers; 32 bald; 33 shaved grey; 34 four hairs; 35 mop of curls; 36-45 custom short/men's styles, PELOS_CORTOS)
	{"key": "pena", "values": [0, 1, 2, 3, 4, 5]},      # your peña (crew): see PENAS
	{"key": "glasses", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]},
	{"key": "earrings", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]},
	{"key": "pendant", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]},          # (6 on: custom neckwear, chara.gd CUELLO)
	{"key": "top", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, CharaS.Confeccion.MANCHEGA, CharaS.Confeccion.JERSEY_HOMBRO, CharaS.Confeccion.SOBRECAMISA, CharaS.Confeccion.CHIKI, TENNIS[0], TENNIS[1], TENNIS[2], TENNIS[3], CharaS.Confeccion.GANCHILLO, CharaS.Jersey.TOP, CharaS.Jersey.INCOGNITO, CharaS.Confeccion.X_PROPIACION]},     # (27-29: the Sunday clothes, shops only) (21: the peña's T-shirt, the wardrobe's; 22 dress, 23 Hawaiian shirt, 24 lab/work coat)     # (11 on: from free models, chara.gd ROPA; 9 and 10 are neighbours' own)
	{"key": "build", "values": [1.0, 0.86, 1.2]},
	{"key": "shoe_type", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23]},       # canvas, boots, alpargatas, flip-flops; 4 bare feet; 5..14 custom shoes (chara.gd CALZADO)
	{"key": "shoes", "values": [0x4a3424, 0x1b1b1f, 0xf8f8f8, 0xb23a3a, 0x3b5fa8, 0x3f7d4a, 0xe6c229, 0xef8fa9]},
	{"key": "lashes", "values": [0, 1, 2, 3]},             # eyelashes: none, fine, a doll's, winged liner
	{"key": "panuelo", "values": [0, 1]},               # your peña's neckerchief, its point down your back with the peña's graffiti on it (the wardrobe's)
	{"key": "shirt2", "values": [-1, 0xe8553d, 0x3b5fa8, 0xf8f8f8, 0x7fb069, 0xe6c229, 0x26262b, 0xef8fa9, 0x9d4edd, 0xef7f1a, 0x2a9d8f, 0x8a6a48, 0x8d99ae]},      # clothes with more parts: the second one's colour (-1 as it comes)
	{"key": "shirt3", "values": [-1, 0xe8553d, 0x3b5fa8, 0xf8f8f8, 0x7fb069, 0xe6c229, 0x26262b, 0xef8fa9, 0x9d4edd, 0xef7f1a, 0x2a9d8f, 0x8a6a48, 0x8d99ae]},      # ...and the third's
	{"key": "barba3", "values": [0, 1]},                # three days' beard, yes or no, in the beard's colour, with any beard or none
	{"key": "canas", "values": [0, 1, 2, 3, 4]},           # grey hairs: none, streaks, salt and pepper, mostly grey, grey temples/fade (26 Nov 2026)
	{"key": "brow_color", "values": [-1, 0x2a1c14, 0x5a3a22, 0x9a9aa0, 0xd9d9de, 0xd9a441, 0xb5451b, 0x97633b, 0xbe974b, 0x13121b, 0x791e38]},      # the eyebrows' colour (-1: the hair's)
	{"key": "nose", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]},
	{"key": "estampado", "values": [0, 1, 2, 3]},       # the print on a dress: plain, little flowers, polka dots, checks
	{"key": "toquilla", "values": [-1, 0x1b1b1f, 0x6a2433, 0x4a3a5e, 0x2b3352, 0x7a7d80, 0xe6dfcf, 0xb08a4a, 0x8a5a3a, 0x3f5e45]},      # a crocheted shawl (25 Nov 2026): none, black, wine, plum, navy, grey, cream, mustard, brown, green
	{"key": "mandil", "values": [-1, 0x2f5fb8, 0xd23b3b, 0xe87aa8, 0x2f9a4a, 0x26262b, 0x6a4fb0, CharaS.GACHITAS]},      # a gingham apron: none, blue, red, pink, green, black, purple
	{"key": "tatu_cara", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]},       # a tattoo on the face (6 Dec 2026, chara.gd _tatu_cara): changed later at Tatuajes Veneno
	{"key": "tatu_manos", "values": [0, 1, 2, 3, 4, 5, 6, 7]},           # ...and on the hands, with rings (chara.gd _tatu_manos)
	{"key": "piercing", "values": [0, 1, 2, 3, 4, 5, 6]},                   # in the eyebrow: silver or gold, a hoop or a bar (chara.gd _piercing; in the wardrobe, as earrings)
	{"key": "careta", "values": ["", "cuernos", "chata", "cerdo"]},   # a mask of Camuñas's Pecados (14 Dec 2026): none, the Pecado's, the Pecadilla's, the Pecado Mayor's. Only their stall has them (careta.gd); worn and taken off at the wardrobe
	{"key": "bottom", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8]},
	{"key": "mark", "values": [0, 1, 2, 3, 4, 5, 6, 7, 8]},
	{"key": "bags", "values": [0, 1, 2]},
	{"key": "scale", "values": [1.0, 0.93, 1.07]},
	{"key": "head_shape", "values": [0, 1, 2, 3, 4]},
	{"key": "ears", "values": [0, 1, 2, 3]},
	{"key": "blush", "values": [0, 1, 2, 3, 4]},
]

## The choices come on two pages: Lustre (what you were born with, more or less) and Pintas (what you have put on).
const TABS := [
	[9, 11, 16, 3, 4, 10, 24, 8, 23, 7, 25, 19, 5, 6, 38, 26, 39, 40, 35, 36, 37],
	[0, 1, 15, 2, 21, 22, 27, 28, 29, 17, 18, 12, 13, 32, 14, 30, 31],
]
## Options that are not in the creator: only the wardrobe at home has them (the user, 16 November 2026: "El armario solo
## tendrá el lustre que selecciona el jugador en el creador de personaje + el pañuelo de la peña")
const WARDROBE_ONLY := [20, 33, 34]
## values of an option that only the wardrobe has (the user, 16 November 2026: "Aparte del pañuelo el armario también
## tiene una camiseta básica con el logo de la peña y su color principal"): the creator passes them by
static var manchega_index: int = OPTIONS[15].values.find(CharaS.Confeccion.MANCHEGA)
static var pompom_index: int = OPTIONS[0].values.find("pompon")
static var vicky_index: int = OPTIONS[14].values.find(20)
static var scarf_index: int = OPTIONS[14].values.find(19)
static var wool_index: int = OPTIONS[15].values.find(CharaS.Confeccion.GANCHILLO)
static var incognito_index: int = OPTIONS[15].values.find(CharaS.Jersey.INCOGNITO)
static var edmundo_index: int = OPTIONS[15].values.find(CharaS.Confeccion.X_PROPIACION)
static var angelus_index: int = OPTIONS[15].values.find(CharaS.Jersey.TOP)
static var chiki_index: int = OPTIONS[15].values.find(CharaS.Confeccion.CHIKI)
const WARDROBE_ONLY_VALUES := {15: [21]}
const PENA_TEE := 21                                # top: the peña's T-shirt (its colour is the peña's: look)
static func _reward_top(index: int) -> bool:
	return index in [manchega_index,chiki_index,angelus_index,incognito_index,wool_index,edmundo_index] or OPTIONS[15].values[index] in TENNIS

static func wardrobe_only(option: int, index: int) -> bool:
	if (option==0 and index==pompom_index) or (option==14 and index in [scarf_index,vicky_index]): return true
	return (option==15 and _reward_top(index)) or (WARDROBE_ONLY_VALUES.has(option) and OPTIONS[option]["values"][index] in WARDROBE_ONLY_VALUES[option])

## values kept for old saves that the creator no longer offers: the three days' beard as a beard (the user, 16 November
## 2026: "quitaría la barba de 3 días como barba y la pondría como un check aparte de si o no, y que sea del mismo color
## que la barba, así la gente podrá elegir si quiere solo bigote o bigote y barba"). It is option 23 now; clean() turns
## an old one into it. And hair_style 3, the old "cropped" that cuts through the head: the creator offers the shaved head
## (33) instead (the user, 17 November 2026), and a save with it gets that. Neighbours who wear 3 keep it as it was.
const RETIRED := {8: [5], 10: [3]}
const STUBBLE_FACE := 5
const CROPPED := 3
const SHAVED := 33
## values that only shops have (the user, 8 Dec 2026: «Todo lo que creemos para Lustre y Pintas ya no irá al creador de
## personajes. Solo se podrá desbloquear en tiendas»): the creator passes them by, the shops sell them (game.gd
## ropa_for_sale) and once bought they are in the wardrobe. The Sunday clothes of the mass (14 Dec 2026): the jacket,
## the cloth coat, the mass dress and the veil.
const GRUTA_FADES := [50,51]
const SHOP_ONLY_VALUES := {10: GRUTA_FADES, 15: [27, 28, 29], 0: ["mantilla","mantilla_encaje"]}
const FIRST_SHOP := {29: 7, 0: 15, 12: 12, 13: 10, 14: 13, 15: 27, 17: 15, 30: 9, 31: 7, 32: 5, 34: 1}
static func shop_only(option: int, index: int) -> bool:
	if (option==0 and index==pompom_index) or (option==14 and index in [scarf_index,vicky_index]): return false
	# Creator pieces appended after the shop items to keep saved indices stable.
	if option==0 and OPTIONS[0].values[index] in ["panama","panoleta_lunares","panoleta_encaje"]: return false
	if (option==12 and index==18) or (option==15 and _reward_top(index)):
		return false
	return index >= int(FIRST_SHOP.get(option, 999)) or (SHOP_ONLY_VALUES.has(option) and OPTIONS[option]["values"][index] in SHOP_ONLY_VALUES[option])

static func skipped(option: int, index: int) -> bool:
	return wardrobe_only(option, index) or shop_only(option, index) or (RETIRED.has(option) and OPTIONS[option]["values"][index] in RETIRED[option])

## the wardrobe's rows: the creator's Pintas, and the neckerchief
const WARDROBE := [0, 1, 15, 2, 28, 29, 17, 18, 12, 13, 32, 14, 20, 33, 34]
## for each option of the wardrobe that can be taken off, the value that is "nothing"
const NOTHING := {0: 3, 12: 0, 13: 0, 14: 0, 17: 4, 20: 0, 28: 0, 29: 0, 32: 0, 33: 0, 34: 0}

## What the wardrobe has to begin with: what you put on in the creator, each with taking it off where that can be
## done, and the neckerchief of your peña. option (as text, for the save) -> the values you have.
static func wardrobe_from(sel: Array) -> Dictionary:
	var out := {}
	for opt in WARDROBE:
		var have: Array = [int(sel[opt])] if opt < sel.size() else [0]
		if opt == 20:
			have = [0, 1]
		elif opt == CARETA:                           # (a mask is only ever bought: none to begin with)
			have = [0]
		elif NOTHING.has(opt) and not (int(NOTHING[opt]) in have):
			have.append(int(NOTHING[opt]))
		for v in WARDROBE_ONLY_VALUES.get(opt, []):       # (and what only the wardrobe has: the peña's T-shirt)
			var at: int = OPTIONS[opt]["values"].find(v)
			if at >= 0 and not (at in have):
				have.append(at)
		out[str(opt)] = have
	return out

## which page an option is on, and its row there (rows count from 1)
static func where(option: int) -> Array:
	for tab in range(TABS.size()):
		var row: int = TABS[tab].find(option)
		if row >= 0:
			return [tab, row + 1]
	return [0, 0]

## The peñas. Their logos (Luis's, 13 November 2026) are what they spray on the walls: assets/penas/<PENA_IDS>.png
## (tools/make_penas.py). Each one's colour is its logo's, for the neckerchief its members wear.
const PENAS := ["Nietos de Marzo", "La Croquetilla", "El Bordillo", "Peña Centradito", "Costrola Peña", "Peña Al Prao'"]      # (as their logos say)
const PENA_IDS := ["nietos", "croquetilla", "bordillo", "centradito", "costrola", "al_prao"]
const PENA_COLORS := [Color("2f63d6"), Color("f28a00"), Color("f2c200"), Color("8cc63f"), Color("d42a1e"), Color("1e8c3a")]
const KERCHIEFS := [0x2f63d6, 0xf28a00, 0xf2c200, 0x8cc63f, 0xd42a1e, 0x1e8c3a]      # the same colours, for the neckerchief


## options that are a colour: the creator shows a sample of it beside its name
const COLOUR_OPTIONS := [1, 2, 3, 4, 6, 18, 21, 22, 25, 28, 29]

## the colour to show beside option `option` at value `value` (null if it is not a colour; [inside, round it] for two)
static func swatch(option: int, value: int):
	if not (option in COLOUR_OPTIONS):
		return null
	var v = OPTIONS[option]["values"][value]
	if v == null or (int(v) < 0 and option >= 21):      # (and no shawl, no apron)
		return null                                 # (bald; a part of the clothes as it comes)
	if int(v) < 0:
		return [Color("c0392b"), Color("f2c230")]
	return Color.hex((int(v) << 8) | 0xff)

## an option that does not apply with the rest of the choices: a cap's colour with nothing to put it on, a hairstyle
## with no hair, a colour for shoes on bare feet, the clothes' colour on the peña's T-shirt (it is the peña's), a colour
## for a part the clothes have not got
static func not_used(sel: Array, option: int) -> bool:
	var top := int(OPTIONS[15]["values"][sel[15]])
	if top in TENNIS and option in [1,2,18]: return true
	match option:
		1:
			return sel[0] in [1,3,13] or OPTIONS[0].values[sel[0]] in ["mantilla","mantilla_encaje"]
		10, 24:
			return OPTIONS[4]["values"][sel[4]] == null
		25:
			return OPTIONS[7]["values"][sel[7]] == 3
		27:
			return not (top in [22, CharaS.REBECA_VESTIDO])
		18:
			return sel[17] == 4
		2:
			return top == PENA_TEE or (top >= 91 and top <= 96) or top in [98,99,CharaS.Jersey.TOP,CharaS.Jersey.INCOGNITO,CharaS.Confeccion.X_PROPIACION,CharaS.Confeccion.MANCHEGA,CharaS.Confeccion.CHIKI]
		21:
			return top_parts(top) < 2
		22:
			return top_parts(top) < 3
	return false

## How many parts of different colours a top has (the user, 16 November 2026: "Para las que tengan varias capas puedes
## añadir al creador de personaje color 1, color 2, color 3..."): those from free models, as many as their materials;
## the old ones, one.
static func top_parts(top: int) -> int:
	if top==CharaS.Confeccion.GANCHILLO: return 3
	if top == 2:
		var mt: Mesh = CharaS.pieza("ropa_traje")
		return mt.get_surface_count() if mt != null else 1
	if top == 22 or top == 24 or top == CharaS.REBECA_VESTIDO:
		return 2
	if top < CharaS.FIRST_ROPA or top - CharaS.FIRST_ROPA >= CharaS.ROPA.size():
		return 1
	var m: Mesh = CharaS.pieza(CharaS.ROPA[top - CharaS.FIRST_ROPA])
	return m.get_surface_count() if m != null else 1

static func defaults() -> Array:
	var out: Array = []
	for i in range(OPTIONS.size()):
		out.append(1 if i == 3 else (3 if i == 0 else (5 if i == 17 else 0)))        # (bare-headed: no cap unless you put one on; the new trainers, 16 Nov 2026)
	return out

static func random() -> Array:
	var out: Array = []
	for i in range(OPTIONS.size()):
		var pick: int = 0 if i in WARDROBE_ONLY or (i in RARE and randf() < 0.7) else _random_pick(i)      # (the creator's own choices only; a tattoo, now and then)
		out.append(0 if skipped(i, pick) else pick)
	return out

## Aleatorio, one option: any of its values; the shawl and the apron (the user, 9 Dec 2026: «El botón aleatorio siempre
## activa mandil y toquilla, que deberían ser mucho menos frecuentes ... cada uno tenga un 20% de probabilidades de
## activarse, y ahí ya el color aleatorio») only one time in five, and then in any of their colours
const SOMETIMES := {"toquilla": 0.2, "mandil": 0.2, "mark": 0.25, "bags": 0.16, "scale": 0.4, "head_shape": 0.6, "ears": 0.45, "blush": 0.55}
static func _random_pick(opt: int) -> int:
	if opt==0:
		# Include the headscarves after the shop items without rolling those items.
		var hat := randi() % OPTIONS[0].values.size()
		while skipped(0,hat):
			hat = randi() % OPTIONS[0].values.size()
		return hat
	var count: int = FIRST_SHOP.get(opt, OPTIONS[opt]["values"].size())
	var key: String = String(OPTIONS[opt].get("key", ""))
	if SOMETIMES.has(key) and count > 1:
		return 0 if randf() >= float(SOMETIMES[key]) else 1 + randi() % (count - 1)
	return randi() % count

## Randomises only the options on page `tab` (0 Lustre, 1 Pintas), keeping the other page intact.
static func random_tab(sel: Array, tab: int) -> Array:
	var out: Array = clean(sel)
	for opt: int in TABS[clampi(tab, 0, TABS.size() - 1)]:
		if opt in WARDROBE_ONLY:
			continue
		var count: int = OPTIONS[opt]["values"].size()
		var pick: int = _random_pick(opt)
		var tries := 0
		while skipped(opt, pick) and tries < count:
			pick = (pick + 1) % count
			tries += 1
		out[opt] = pick
	return out

## the tattoos' options (the face, the hands): not in the wardrobe, they are on you; Kiko el Tatus changes them
const TATU_CARA := 30
const TATU_MANOS := 31
const TATTOOS := [TATU_CARA, TATU_MANOS]
const PIERCING := 32            # the eyebrow's piercing: Kiko's too, but in the wardrobe (as earrings)
const CARETA := 33              # a mask of Camuñas's Pecados: only from their stall (careta.gd)
const RARE := [TATU_CARA, TATU_MANOS, PIERCING]      # (Aleatorio: none of them, most of the time)

## fixes up a loaded/short selection so it is always valid
static func clean(sel) -> Array:
	var out := defaults()
	if sel is Array:
		# Optional yarn metadata follows the numeric creator choices. Old looks stay unchanged.
		var extra: bool = not sel.is_empty() and sel.back() is Dictionary
		for i in range(mini(sel.size()-int(extra),out.size())):
			out[i] = clampi(int(sel[i]), 0, OPTIONS[i]["values"].size() - 1)
		if extra:
			var yarn := {}
			for key in ["gorro","bufanda"]:
				if sel.back().has(key): yarn[key] = clampi(int(sel.back()[key]),0,511)
			if not yarn.is_empty(): out.append(yarn)
	if OPTIONS[8]["values"][out[8]] == STUBBLE_FACE:   # (a three days' beard saved as a beard: no beard, and the three days')
		out[8] = 0
		out[23] = 1
	if OPTIONS[10]["values"][out[10]] == CROPPED:     # (the old cropped hair: the shaved head it looks like now)
		out[10] = OPTIONS[10]["values"].find(SHAVED)
	# A save from the shirt version may still have trousers selected.
	if out[15] == manchega_index or OPTIONS[15].values[out[15]] in TENNIS:
		out[34] = 0
	return out

## One-piece outfits cover the waist. For a separate skirt/trousers preview the peña shirt is always available.
static func match_bottom(sel: Array, opt: int) -> void:
	var top: int = OPTIONS[15].values[sel[15]]
	if top in TENNIS:
		if opt in [0,17,34]:
			sel[15] = OPTIONS[15].values.find(PENA_TEE)
		else:
			sel[34] = 0
		return
	if sel[34] == 0:
		return
	if top in [22,25,29,CharaS.Confeccion.MANCHEGA] or top in CharaS.Confeccion.DRESSES:
		if opt == 34:
			sel[15] = OPTIONS[15].values.find(PENA_TEE)
		else:
			sel[34] = 0

static func look(sel: Array) -> Dictionary:
	if sel.size()<OPTIONS.size(): sel = clean(sel)
	var o := {}
	for i in range(OPTIONS.size()):
		o[OPTIONS[i]["key"]] = OPTIONS[i]["values"][sel[i]]
	if o.hat=="pompon" or o.pendant==19:
		var yarn := preload("res://scripts/lana.gd")
		for opt in [0,14]:
			if yarn.equipped(sel,opt):
				o = yarn.outfit(o,yarn.accessory_code(sel,opt),opt)
	if o.top in TENNIS:
		o.merge(tennis_kit(TENNIS.find(o.top)),true)
	elif o["hat"] == "cap":
		o["emblem"] = 0x1f9a55 if o["hat_color"] == 0xe6b422 else 0xf2c230
	if o["hat"] in ["straw","panama"]:
		o["hat_band"] = o["hat_color"]
	o["kerchief"] = KERCHIEFS[o["pena"]]
	if int(o["top"]) >= 91 and int(o["top"]) <= 96:
		o["shirt"] = KERCHIEFS[int(o["top"]) - 91]
	if int(o["top"]) == CharaS.Confeccion.MANCHEGA:
		o["shirt"] = CharaS.Confeccion.BLACK_WOOL
		o["bottom"] = 0
	if int(o["top"]) == CharaS.Jersey.INCOGNITO:
		o["shirt"] = CharaS.Jersey.COAT
		o["bottom"] = 0
	if int(o["top"]) == CharaS.Jersey.TOP:
		o["shirt"] = CharaS.Jersey.GREEN
	if int(o["top"]) == CharaS.Confeccion.X_PROPIACION:
		o["shirt"] = CharaS.Confeccion.WASHED_BLACK
	if int(o["top"]) == CharaS.Confeccion.CHIKI:
		o["shirt"] = CharaS.Confeccion.DENIM
	if int(o["top"]) == PENA_TEE:                     # (the peña's T-shirt is in the peña's colour)
		o["shirt"] = KERCHIEFS[o["pena"]]
	return o

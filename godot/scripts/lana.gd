extends RefCounted
## A piece stores one colour recipe. IDs in the save are independent of
## the order of clothes in the wardrobe and of the language of the UI.
const DYES := [0,4,2,3,9,1,7,6]
const DEFAULT := 273
const FATHER := 336

static func encode(colours: Array) -> int:
	return int(colours[0])*64+int(colours[1])*8+int(colours[2])

static func decode(code: int) -> Array:
	return [(code>>6)&7,(code>>3)&7,code&7]

static func selection(code: int) -> Array:
	var v := decode(code)
	return [DYES[v[0]],DYES[v[1]]+1,DYES[v[2]]+1]

const GARMENTS := {"gorro":0,"bufanda":14,"jersey":15}
const COLLECTIONS := {0:"uc_gorros",14:"uc_bufandas",15:"uc_jerseys"}
const Creator = preload("res://scripts/creator.gd")

static func model(opt: int) -> int:
	match opt:
		0: return Creator.pompom_index
		14: return Creator.scarf_index
		15: return Creator.wool_index
	return -1

static func equipped(sel: Array,opt: int) -> bool:
	return COLLECTIONS.has(opt) and sel[opt]==model(opt)

static func accessory_code(sel: Array,opt: int) -> int:
	return int(sel.back().get(GARMENTS.find_key(opt),-1)) if sel.back() is Dictionary else -1

static func match_recipe(sel: Array, recipes: Array,opt := 15) -> int:
	if opt!=15:
		var code := accessory_code(sel,opt)
		return recipes.find_custom(func(v): return int(v)==code)
	var current := [int(sel[2]),int(sel[21]),int(sel[22])]
	for i in recipes.size():
		if selection(int(recipes[i]))==current: return i
	return -1

static func dress(sel: Array, code: int,opt := 15) -> void:
	if opt!=15:
		# Copy on write. The dressing-room preview and saved look may share a palette.
		var colours_by_slot: Dictionary = sel.pop_back().duplicate() if sel.back() is Dictionary else {}
		colours_by_slot[GARMENTS.find_key(opt)] = code
		sel.append(colours_by_slot)
		return
	var picks := selection(code)
	sel[2] = picks[0]
	sel[21] = picks[1]
	sel[22] = picks[2]

static func colours(code: int) -> Array:
	var picks := decode(code)
	for i in 3:
		picks[i] = Creator.OPTIONS[2].values[DYES[picks[i]]]
	return picks

static func outfit(look: Dictionary,code: int,opt := 15) -> Dictionary:
	var yarn := colours(code if code>=0 else DEFAULT)
	if opt==0: return look.merged({"hat":"lana","hat_color":yarn[0],"hat_yarn":yarn},true)
	if opt==14: return look.merged({"pendant":19,"scarf_yarn":yarn},true)
	return look.merged({"top":preload("res://scripts/confeccion.gd").GANCHILLO,
		"shirt":yarn[0],"shirt2":yarn[1],"shirt3":yarn[2]},true)

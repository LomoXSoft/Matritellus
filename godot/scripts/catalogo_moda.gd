extends RefCounted
## Prices use look values, not the indices stored by the wardrobe. Only translate at the fitting room.
const Creator = preload("res://scripts/creator.gd")
# A single tariff covers the whole visit unless the shop quotes beard work separately.
const SERVICES := {"pelu":{"cut":10}, "dario":{"cut":12,"beard":7,"both":15}, "gruta":{"cut":12,"beard":7,"both":15,"fade":8}, "tinf_barberia":{"cut":9,"beard":5}}
const STOCK := {
	"maxiprecio": {
		15: {0:10, 1:20, 3:18, 4:25, 5:32, 6:25, 7:16, 8:10, 11:24, 12:28, 13:24, 14:36, 15:25, 16:22, 17:15, 18:20, 19:15, 20:40, 22:30, 23:25, 24:30, 25:35, 27:60, 28:60, 29:45,
			39:12, 40:15, 41:20, 42:25, 43:25, 44:30, 45:35, 46:40, 47:45, 48:55, 49:25, 51:35, 52:40, 53:45, 55:60},
		34: {1:18, 2:24, 4:30, 6:20},
		28: {0x1b1b1f:25, 0x6a2433:25, 0x4a3a5e:25, 0x2b3352:25, 0x7a7d80:25, 0xe6dfcf:25, 0xb08a4a:25, 0x8a5a3a:25, 0x3f5e45:25},
		29: {0x2f5fb8:12, 0xd23b3b:12, 0xe87aa8:12, 0x2f9a4a:12, 0x26262b:12, 0x6a4fb0:12}},
	"aldonza": {15: {2:90, 59:45, 60:50, 61:75, 62:85, 63:95, 64:120, 65:140, 66:160, 67:200, 68:250, 104:45}, 34: {3:45, 5:55}},
	"koketa": {15: {57:85, 58:120, 69:25, 70:30, 71:35, 72:40, 73:45, 74:55, 75:65, 76:75, 77:100, 78:150, 105:35}, 34: {7:30, 8:45}},
	"amv": {15: {31:12, 54:50, 56:75, 79:25, 81:12, 88:30}, 13: {5:35, 6:25, 7:12, 12:15, 13:45}, 14: {1:90, 2:30, 3:25, 15:40, 17:75}},
	"disfraces": {15: {97:28, 98:32, 99:38, 100:45, 50:30, 86:105, 87:135}, 0: {"bombin":40, "vaquero":40, "chef":25, "copa":50}, 14: {7:18, 11:12}},
	"romeral": {15: {0:10, 1:20, 4:25, 5:32, 8:10, 11:24, 13:24, 16:22, 39:12, 40:15, 41:20, 42:25, 43:25, 44:30, 45:35, 47:45, 104:45, 105:35}, 34: {1:18, 2:24, 6:20}},
	"real_grados": {15: {7:16, 33:14, 34:22, 84:18, 101:25, 102:29}, 17: {11:15, 14:30}, 14: {8:12, 9:15}},
	"cantos": {17: {0:20, 1:45, 2:18, 5:35, 8:25, 9:28, 10:60, 11:15, 12:50, 13:55, 15:40, 16:50, 18:85, 20:95}},
	"pisacastana": {17: {0:20, 1:45, 2:18, 3:15, 5:35, 6:50, 7:30, 8:25, 9:28, 10:60, 11:15, 12:50, 13:55, 14:30, 15:40, 16:50, 17:65, 18:85, 19:120, 20:95, 21:85, 22:140, 23:45}},
	"optica": {12: {1:20, 2:25, 3:30, 4:20, 7:25, 10:50, 11:15, 12:25, 13:40, 14:35}},
	"tinf_optica": {12: {5:35, 6:55, 8:65, 9:40, 15:75, 16:120, 17:150}},
	"tetoqa": {
		14: {1:90, 2:30, 3:25, 4:45, 5:10, 6:20, 7:18, 8:12, 9:15, 10:60, 11:12, 12:18, 13:20, 14:35, 15:40, 16:25, 17:75, 18:55},
		0: {"cap":10, "beret":15, "straw":18, "parpusa":18, "fedora":35, "bombin":40, "pamela":45, "panoleta":8, "panoleta_lunares":8, "panoleta_encaje":8, "diadema":10, "vaquero":40, "chef":25, "lana":15, "copa":50, "pescador":20, "beisbol":25, "beisbol_atras":25, "visera":30, "cinta":25},
		13: {1:8, 2:15, 4:18, 5:35, 6:25, 7:12, 8:10, 12:15, 13:45}},
	"tinf_c22": {13: {3:20, 9:20, 10:35, 11:30}, 32: {1:20, 2:20, 3:20, 4:20, 5:35, 6:30}},
}
## Local designs on the weekly rail. The market keeps its own eight staples.
const WEEKLY := {
	"maxiprecio": {80:20, 82:35, 84:18, 90:40},
	"aldonza": {86:105, 87:135},
	"amv": {91:55, 92:55, 93:55, 94:55, 95:55, 96:55},
	"koketa": {79:25, 83:35, 88:30},
	"romeral": {46:40, 48:55, 82:35},
	"mercao": {81:6, 85:10, 89:5},
}
const MARKET := {31:5, 32:8, 33:10, 34:15, 35:18, 36:20, 37:25, 38:35}
const SHARED := {
	"ropa_h": ["maxiprecio", [0, 1, 3, 4, 5, 6, 8, 13, 19, 23, 27]],
	"ropa_m": ["maxiprecio", [0, 7, 13, 16, 19, 22, 24, 25, 28, 29]],
	"zapatos": ["pisacastana", [0, 2, 3, 8, 11, 14]],
	"gafas": ["optica", [1, 2, 4, 7, 11]],
	"bisuteria": ["tetoqa", [1, 2, 4, 7, 8]],
}
static func stock(id: String, opt: int, day: int) -> Dictionary:
	var out: Dictionary = STOCK.get(id, {}).get(opt, {}).duplicate()
	if opt == 15 and WEEKLY.has(id):
		var rail: Dictionary = WEEKLY[id]
		var week := floori(maxi(0, day) / 7.0)
		var count := 2 if id == "amv" else 1
		for i in count:
			var v = rail.keys()[(week * count + i) % rail.size()]
			out[v] = rail[v]
	return out

static func fitting(prices: Dictionary, opt: int, id := "") -> Dictionary:
	var values: Array = Creator.OPTIONS[opt].values
	var each := {}
	var skip := []
	var weekly := []
	for i in values.size():
		if prices.has(values[i]):
			each[i] = prices[values[i]]
			if opt == 15 and WEEKLY.get(id, {}).has(values[i]):
				weekly.append(i)
		else:
			skip.append(i)
	return {"prices": each, "skip": skip, "weekly": weekly}

static func shop(id: String, opt: int, day: int) -> Dictionary:
	var result := fitting(stock(id, opt, day), opt, id)
	result["store"] = id
	result["sections"] = STOCK[id].keys()
	return result

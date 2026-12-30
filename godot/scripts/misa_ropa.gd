extends RefCounted
## The Sunday clothes (guion/eventos.md 6, the fifth delivery of the mass; the user, 14 Dec 2026: «Me parece bien,
## hazlas»): a Sunday jacket, a cloth coat with a brooch, a dress for mass and a mass veil (chara.gd AMERICANA, ABRIGO,
## VESTIDO_MISA, "mantilla"), and a V-neck jersey for the children. Sold in shops only, never in the creator
## (creator.gd SHOP_ONLY_VALUES): the MaxiPrecio (Sistemas) and the Mercao's stalls (mercao.gd).
##   - The mass's anonymous neighbours wear them (misa_gente.gd _look): they are made for the mass and gone after it.
##   - The old women who go (Paca, Josefa, Dolores, Tomasa, Pili) put the coat on over their own colour from seven to
##     two, the three oldest the veil too; the shawl and the apron stay at home. The other neighbours with a name keep
##     their own clothes (the user, 14 Dec: they are known by them). Changed and changed back where you do not see it,
##     or at once when a game is loaded.

const CharaS = preload("res://scripts/chara.gd")
const VIEJAS := {"paca": true, "josefa": true, "dolores": true, "tomasa": false, "pili": false}      # id -> the veil too
const JACKETS := [0x4a4d55, 0x4a4d55, 0x2b3352, 0x5a4636, 0x26262b, 0x6f7480]      # marengo grey above all
const COATS := [0x6a2433, 0xb08a4a, 0x2b3352, 0x7a7d80, 0x26262b, 0x3f5e45, 0x5a4636]
const DRESSES := [0x2b3352, 0x6a2433, 0x3f5e45, 0x4a3a5e, 0x26262b, 0x4f7d8f]
const KID_JERSEYS := [0x2b3352, 0x3f5e45, 0x6a2433, 0x7a7d80, 0xb23a3a]
const KID_DRESSES := [0xef8fa9, 0x8fb8de, 0xf4f1e8, 0x2b3352, 0xe6c229]
const BLACK := 0x1b1b1f
const MASS_SHOES := 13                           # creator.gd shoe_type: «Zapatos de misa»
const UNSEEN := 40.0

var M                                            # misa.gd
var G

func setup(misa) -> void:
	M = misa
	G = misa.G

## an anonymous neighbour's look, dressed for Sunday (in place)
static func sunday(look: Dictionary, voice: String) -> Dictionary:
	look.erase("toquilla")
	look.erase("mandil")
	look["shirt2"] = -1
	look["shirt3"] = -1
	look["shoe_type"] = MASS_SHOES
	look["shoes"] = [BLACK, BLACK, 0x4a3424].pick_random()
	look["domingo"] = true
	if int(look.get("pendant", 0)) == 5:           # (the peña's neckerchief: not over a Sunday jacket)
		look["pendant"] = 0
	match voice:
		"kid":
			if bool(look.get("nina", false)):
				look["top"] = CharaS.VESTIDO_MISA
				look["shirt"] = KID_DRESSES.pick_random()
				look["hat"] = ["", "diadema"].pick_random()
			else:
				look["top"] = CharaS.JERSEY_PICO
				look["shirt"] = KID_JERSEYS.pick_random()
				look["hat"] = ""
		"adult_f":
			look["top"] = [CharaS.VESTIDO_MISA, CharaS.VESTIDO_MISA, CharaS.ABRIGO].pick_random()
			look["shirt"] = (DRESSES if int(look["top"]) == CharaS.VESTIDO_MISA else COATS).pick_random()
			look["hat"] = ""
			look["shoe_type"] = [MASS_SHOES, 12].pick_random()
		"old_f":
			look["top"] = [CharaS.ABRIGO, CharaS.ABRIGO, CharaS.VESTIDO_MISA].pick_random()
			look["shirt"] = (DRESSES if int(look["top"]) == CharaS.VESTIDO_MISA else COATS).pick_random()
			look["hat"] = ["mantilla", "mantilla_encaje"].pick_random() if randf() < 0.45 else ""
		"old_m":
			look["top"] = CharaS.AMERICANA
			look["shirt"] = JACKETS.pick_random()
			look["hat"] = "beret" if randf() < 0.6 else ""
			look["hat_color"] = 0x26262b
		_:
			look["top"] = CharaS.AMERICANA
			look["shirt"] = JACKETS.pick_random()
			look["hat"] = ""
	if int(look["top"]) == CharaS.ABRIGO:
		look["pendant"] = 0                     # (a chain over the coat's collar read as a wimple: under it)
	return look

## is this old woman in her Sunday clothes now? (from seven to two, if she goes: not behind her counter, not kept home)
func wears(id: String, n) -> bool:
	if not VIEJAS.has(id) or M.phase() == "" or not M.gente.on or not M.gente.calls(id):
		return false
	if G.eventos != null and G.eventos._keepers.has(id) and G.get("paseos") != null and G.paseos != null and not G.paseos.out(n):
		return false                              # (her shop is open: as every day)
	return true

## every half second (misa.gd), and at once (`now`) when a game is begun or loaded
func sync(now := false) -> void:
	if G == null or G.get("named") == null:
		return
	for id: String in VIEJAS:
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n) or not (n.look is Dictionary):
			continue
		var want: bool = wears(id, n)
		if bool((n.look as Dictionary).get("domingo", false)) == want:
			continue
		if not now and G.player != null and not n.away and (n.p as Vector2).distance_to(G.player.p) < UNSEEN and G.sees(n.p):
			continue                              # (not before your eyes)
		if not want:
			n.set_look(n.look_data)
			continue
		var o: Dictionary = (n.look_data as Dictionary).duplicate(true)
		o["top"] = CharaS.ABRIGO
		for k in ["toquilla", "mandil", "carro", "carro_color", "carro_dibujo"]:      # (nor the shopping trolley, as the rest: misa_gente.gd)
			o.erase(k)
		o["shoe_type"] = MASS_SHOES
		o["shoes"] = BLACK
		o["pendant"] = 0                        # (her chain and her cross under the coat: over its collar it read as a wimple)
		if bool(VIEJAS[id]):
			o["hat"] = "mantilla"
		o["domingo"] = true
		n.set_look(o)

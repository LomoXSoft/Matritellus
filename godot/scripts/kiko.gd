extends RefCounted
## Kiko el Tatus, the tattooist of «Tatuajes Veneno», house 22 of the Calle del Teniente Infante, the corner with the
## Cervantes. The house and its inside are Pretil's (tinf_c22.gd and its dentro); Kiko and the tattoos are Sistemas's
## (chara.gd _tatu_cara, _tatu_manos; creator.gd TATTOOS; game.gd open_shop_ropa).
##
## What the user asked for, 6 December 2026: «Estaría bien añadir un sistema de tatuajes, lo añadimos al creador de
## personajes y si quieres cambiártelo puedas ir a Tatuajes Veneno. Necesitamos varios tatuajes (sobre todo en cara y
## cosas para las manos, también se pueden hacer y cambiar pendientes), hacer Tatuajes Veneno por dentro con un tatuador
## que tenga un moño rubio/castaño, barba y ropa de hipster, gafapasta, pendientes y un tatuaje tribal en la cara y las
## manos con "anillos" (parecido a Foski) que se llame Kiko el Tatus, y te hable un poco etéreo, como si su trabajo fuese
## un concepto astral y superior al umbral humano.»
##
## How he works (as the opticians, fatima.gd and dalia.gd):
##   - He stands in his shop while it is open (its dentro: kiko_spot, kiko_h); with it shut he walks (paseos.gd).
##   - The first time he says who he is (kiko_hello), then one of his talks in turn (kiko_chat); after it he asks which
##     «portal» to open: the face, the hands or the ears.
##   - Each is the fitting room's screen (game.gd open_shop_ropa) with every design of the creator. A tattoo is not kept
##     in the wardrobe: it is on you from the moment it is paid for ("tatu"), and "Ninguno" takes it off (at the same
##     price). Earrings go to the wardrobe as the glasses do, and you leave the shop wearing them ("wear").

const Creator = preload("res://scripts/creator.gd")

const Catalog = preload("res://scripts/catalogo_moda.gd")
const PRICES := {"cara": 50, "manos": 40, "orejas": 20, "ceja": 20}      # (mine: the user has set no prices; clothes and glasses are 20)
const EARRINGS := 13            # the creator's option for earrings (Creator.OPTIONS "earrings")
const FIRST := "kiko"           # stats: the day you first talked to him
## a man bun in dark blond, a full beard, thick black frames, black plugs in his ears, a red checked shirt, boots; the
## tribal on his face and the tribal and rings on his hands
const LOOK := {
	"top": 3, "shirt": 0x7a2a2a, "skin": 0xf0c8a4, "hair": 0xa77d4a, "hair_style": 41, "face": 2, "brows": 1,
	"eyes": 0, "eye_color": 0x3f7d4a, "glasses": 2, "earrings": 8, "tatu_cara": 4, "tatu_manos": 4,
	"shoe_type": 1, "shoes": 0x4a3424, "build": 0.95, "scale": 1.0, "hat": "",
}

var G
var n                           # Kiko (npc.gd)
var _t := 0.0
var _chat_i := 0

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null or d.get("kiko_spot") == null:
		return
	n = G._make_npc("kiko", LOOK.duplicate(), "adult_m", d.kiko_spot)
	n.still = true
	n.away = true
	n.visible = false

func _shop():
	return G.world.get("tinf_c22") if G != null and G.get("world") != null else null

func _inside():
	var s = _shop()
	return s.get("dentro") if s != null else null

func open() -> bool:
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	var s = _shop()
	return s != null and s.has_method("open_at") and bool(s.open_at(int(G.weekday), float(G.clock)))

## where you stand for it: [spot, the way you face] (before Kiko: the set's client_spot; nobody sits on the couch yet)
func fitting() -> Array:
	var d = _inside()
	if d != null and d.get("client_spot") != null:
		return [d.client_spot, float(d.client_h)]
	var to_him: Vector2 = (n.p - G.player.p) if n != null else Vector2(0.0, 1.0)
	return [G.player.p, atan2(-to_him.x, -to_him.y)]

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if n == null or not is_instance_valid(n):
		return
	if _out_of_shot and G.phase != "armario":      # (the trying on over: back in sight)
		_out_of_shot = false
		n.visible = not n.away
	var d = _inside()
	if open() and (n.away or G.paseos.back(n)):      # (back from a walk with the shop shut: paseos.gd)
		n.away = false
		n.visible = true
		n.p = d.kiko_spot
		n.home = d.kiko_spot
		n.h = float(d.kiko_h) if d.get("kiko_h") != null else n.h
		n.sync()
		n.reset_physics_interpolation()
	elif not open() and not (G.indoors and G.inside_of == d) and not G.paseos.take(n, G.paseos.door_of(d)) and not n.away:
		n.away = true
		n.visible = false

func talk(who) -> bool:
	if who == null or who.id != "kiko":
		return false
	var lines: Array
	if not G.stats.has(FIRST):
		G.stats[FIRST] = int(G.day_n)
		G.folk.meet("kiko")
		lines = Loc.t("kiko_hello")
	else:
		if G.folk.amistad.chat(who,_offer.bind(who)): return true
		var pool: Array = Loc.t("kiko_chat")
		lines = pool[_chat_i % pool.size()]
		_chat_i += 1
	G.say(who.shown_name(), lines, who.voice, func(): _offer(who))
	return true

func _offer(who) -> void:
	var prev: String = G.phase
	G.ask(who, who.shown_name(), Loc.t("kiko_q") % [PRICES["cara"], PRICES["manos"], PRICES["orejas"]], [
		[Loc.t("kiko_cara"), func():
			G.phase = prev
			try_on("cara")],
		[Loc.t("kiko_manos"), func():
			G.phase = prev
			try_on("manos")],
		[Loc.t("kiko_orejas"), func():
			G.phase = prev
			try_on("orejas")],
		[Loc.t("kiko_ceja"), func():
			G.phase = prev
			try_on("ceja")],
		[Loc.t("kiko_no"), func():
			G.phase = prev
			G.say(who.shown_name(), [Loc.t("kiko_bye").pick_random()], who.voice)],
	])

## to the chair: `what` "cara", "manos", "orejas" or "ceja" (the eyebrow's piercing: the user, 6 Dec 2026)
## While you try them on he is out of the picture (the user, 8 Dec 2026: «El Tatus sale delante mientras me pruebo tatuajes y
## no se ve bien»): you stand right before him, so the fitting room's camera had him in front of you; back when it closes.
var _out_of_shot := false
func try_on(what: String) -> void:
	var f: Array = fitting()
	var kind := {"col": -1, "poor": "kiko_poor", "bought": "kiko_bought", "bye": "kiko_bye", "title": "arm_shop_title_" + what}
	match what:
		"cara":
			kind.merge({"opt": Creator.TATU_CARA, "tatu": true, "have": "arm_have_tatu", "have_btn": "arm_have_btn_tatu"})
		"manos":
			kind.merge({"opt": Creator.TATU_MANOS, "tatu": true, "have": "arm_have_tatu", "have_btn": "arm_have_btn_tatu"})
		"ceja":
			kind.merge({"opt": Creator.PIERCING, "wear": true, "have": "arm_have_piercing", "have_btn": "arm_have_btn_piercing"})
		_:
			kind.merge({"opt": EARRINGS, "wear": true, "have": "arm_have_pendientes", "have_btn": "arm_have_btn_pendientes"})
	if what in ["orejas", "ceja"]:
		kind.merge(Catalog.fitting(Catalog.STOCK.tinf_c22[kind.opt], kind.opt), true)
	G.open_shop_ropa(f[0], f[1], Vector2.ZERO, int(PRICES[what]), n, kind)
	if G.phase == "armario" and n != null and is_instance_valid(n):      # (you stand before him: he would be between the camera and you)
		_out_of_shot = true
		n.visible = false

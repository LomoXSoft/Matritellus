extends RefCounted
## La Estanquera, behind the counter of the estanco of the Calle de la Palma 1 (the user via Pretil, 1 Dec 2026: "tan solo
## necesita la flecha y el interior, que vendan tabaco. NPC: La Estanquera, mediana edad, rubia rizada. Comentarios
## genéricos de dependienta de estanco de momento."). The shop and its inside are Pretil's (palma_estanco.gd,
## palma_estanco_dentro.gd: clerk_spot/clerk_h, client_spot/client_h, open, sale_spot); she and the sale are ours.
##
##   - Behind the counter while the shop is open (its hours: palma_estanco.open_at, Monday to Friday 9-14 and 17-20:30,
##     Saturday 9-14; in the Modo Golismeo always); shut, out for a walk round its door, as every keeper (paseos.gd).
##   - Middle-aged, blonde mop of curls, a burgundy cardigan over a cream top, earrings.
##   - Tobacco, bought by talking to her since 10 Dec 2026 (mostrador.gd; sale_spot is the estanco's slot for a mission's
##     thing): a pack of three pitillos for 6 €, the same pack as at los chinos (fumar.gd
##     give); its tag is its name only and its button «Comprar (6 €)» (the user, 29 Nov 2026). Only once Tomasa Malvora's
##     errand is done (the user, 1 Dec 2026: "Después de la misión de la Tomasa, antes que diga que está esperando a que le
##     repartan el tabaco, que hay una señora que se ha llevado las cajetillas de medio pueblo y están sin stock"):
##     till then no pack, and her talks are those (Loc "estanquera_sin"). In the Modo Golismeo there are no sales.
##   - Her talks (Loc "estanquera", cycled by game.gd _chat): what a tobacconist says, nothing of the town's stories yet.

const LOOK := {
	"top": 16, "shirt": 0x7a2838, "shirt2": 0xf1ece0, "skin": 0xf1c7a3, "hair": 0xe2c068, "hair_style": 35, "brows": 0,
	"eyes": 0, "eye_color": 0x4a6a8a, "lashes": 1, "earrings": 1, "face": 0, "glasses": 0, "build": 1.05, "scale": 0.95,
	"hat": "",
}
const PRICE := 6                # a pack of three pitillos, as at los chinos (tomasa.gd PRICE)

var G
var n                           # La Estanquera (npc.gd)
var _t := 0.0

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("estanquera", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.still = true
	n.walker = false
	n.away = true
	n.visible = false
	n.lines_key = "estanquera_sin"

func _shop():
	return G.world.get("palma_estanco") if G != null and G.get("world") != null else null

func _inside():
	var s = _shop()
	return s.get("dentro") if s != null else null

## the shop's hours (the Modo Golismeo: always)
func open() -> bool:
	if bool(G.chavisca):
		return true
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	var s = _shop()
	return s != null and s.has_method("open_at") and bool(s.open_at(int(G.weekday), float(G.clock)))

func _clerk_spot() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	if d.get("clerk_spot") is Vector2:
		return d.clerk_spot
	return G.entradas.spot(d, true) + Vector2(0.0, -3.0)

## where the pack lies on the counter (Pretil's sale_spot, a Vector3 in the world), on the ground plane
func _sale() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	if d.get("sale_spot") is Vector3:
		return Vector2(d.sale_spot.x, d.sale_spot.z)
	return (_clerk_spot() + (d.client_spot if d.get("client_spot") is Vector2 else _clerk_spot())) / 2.0

## tobacco to sell: once Tomasa's errand is done (before, a lady has taken half the town's packs); never in the Golismeo
func stocked() -> bool:
	return not bool(G.chavisca) and G.get("tomasa") != null and G.tomasa.done()

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if n == null or not is_instance_valid(n):
		return
	n.lines_key = "estanquera" if stocked() else "estanquera_sin"      # (out of stock: what she talks about)
	var d = _inside()
	if open() and (n.away or G.paseos.back(n)):      # (back from a walk with the shop shut: paseos.gd)
		_place()
	elif not open() and not (G.indoors and G.inside_of == d) and not G.paseos.take(n, G.paseos.door_of(d)) and not n.away:
		n.away = true
		n.visible = false
	elif open() and not n.away and n.state == "idle" and not G.paseos.out(n) and n.p.distance_to(_clerk_spot()) > 0.6 and not G.sees(n.p):
		_place()                                     # (sent off somehow: back behind her counter where nobody sees it)

func _place() -> void:
	var d = _inside()
	var at := _clerk_spot()
	n.away = false
	n.visible = true
	n.state = "idle"
	n.p = at
	n.home = at
	n.h = float(d.clerk_h) if d != null and d.get("clerk_h") != null else n.h
	n.sync()

# (her tobacco: sold by talking to her, mostrador.gd; on the counter only while an errand wants it)

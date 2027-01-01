extends RefCounted
## The clothes and accessories shops (the user, 23 November 2026: "Al colgar desbloqueas todas las tiendas de ropa y
## complementos disponibles. Aparecen como un icono de pesetas"). Shut to you until Josefa's Vizum (fondo_casa.gd
## _vizum; the user first gave it to Tía Paca, then to Josefa, who has the business errands: she rings once you walk
## away from Tía Paca after the tax debt, "una cosa es serlo y otra parecerlo", and sends you 60 € for
## some decent clothes); from then on their doors let you in and a peseta marks each on the map (minimap.gd).
##
## Today: the MaxiPrecio (Pretil's maxiprecio.gd; Maxi inside, maxi.gd), the Tetoqa (Pretil's tetoqa.gd, accessories) and the
## Pisacastaña (Pretil's pisacastana.gd, shoes). A new one goes in SHOPS: the
## world's name for it, what it sells and where its mark goes (its `door`, before its steps or its door, on the pavement).
## What it sells picks its icon on the map (the user, 23 Nov 2026: "iconos para el mapa para las tiendas de ropa, de
## complementos y zapaterías"): the peseta's gold coin with a shirt, a ring or a shoe on it (minimap.gd _shop_icon).

## The Tetoqa is Pretil's accessories shop at Santa Ana and the Cristo; the Pisacastaña, Pretil's shoe shop at Arcos and
## Argentina ("Mismo tratamiento que las otras dos tiendas pero solo con zapatos", the user). One not built yet has no mark.
## Glasses are the opticians' and only theirs (the user, 23 Nov 2026, of the Óptica Corsa of the Calle del Salvador:
## "icono de gafas, y dividimos las tiendas entre complementos y gafas, gafas en las ópticas y complementos en las
## tiendas de complementos"): Pretil's optica.gd, Fátima Corsa inside (fatima.gd).
const KINDS := ["ropa", "complementos", "zapatos", "gafas", "pelu"]
const SHOPS := {
	"pelu": "pelu",
	"tinf_barberia": "pelu",
	"gruta": "pelu",
	"dario": "pelu",
	"aldonza": "ropa",
	"koketa": "ropa",
	"amv": "complementos",
	"disfraces": "ropa",
	"romeral": "ropa",
	"real_grados": "ropa",
	"maxiprecio": "ropa",
	"tetoqa": "complementos",
	"pisacastana": "zapatos",
	"cantos": "zapatos",
	"optica": "gafas",
	"tinf_optica": "gafas",          # (the Óptica Calia, Pretil's: shut like the Corsa until Josefa's Vizum)
	"tinf_c22": "complementos",      # (Tatuajes Veneno, Pretil's: tattoos and earrings, Kiko el Tatus; kiko.gd)
}

const Catalog = preload("res://scripts/catalogo_moda.gd")
const STAFF := {
	"gruta": {"age_years":21,"top":40,"shirt":0xfff9ee,"hair_style":51,"hair":0x271c19,"skin":0xeab08a,"face":18,"brows":9,"earrings":2,"shoe_type":2},
	"dario": {"top":40,"shirt":0x20232b,"hair_style":50,"hair":0x34211c,"skin":0xe9b58c,"face":13,"brows":10,
		"eyes":8,"ears":1,"head_shape":1,"earrings":2,"pendant":2,"shoe_type":2},
	"tinf_barberia": {"top":40,"shirt":0xfdf0db,"hair_style":14,"hair":0x493122,"face":12,"glasses":2,"shoe_type":2},
	"pelu": {"top":40,"shirt":0x285955,"hair_style":19,"hair":0x9d482e,"earrings":5,"glasses":2,"shoe_type":2},
	"cantos": {"top":40,"shirt":0x893942,"hair_style":14,"hair":0x553326,"earrings":5,"glasses":3,"shoe_type":15},
	"tetoqa": {"top":59,"shirt":0xb9616c,"hair_style":35,"earrings":12,"pendant":15,"hair":0x61352a},
	"aldonza": {"top":62,"shirt":0x662038,"hair_style":14,"earrings":5,"glasses":13,"hair":0x482519},
	"amv": {"top":40,"shirt":0x4c8799,"hair_style":4,"hair":0x5c3323,"pendant":15,"earrings":13},
	"disfraces": {"top":97,"shirt":0x853391,"hat":"copa","hat_color":0x302336,"hair_style":0,"hair":0x442018},
	"romeral": {"top":39,"shirt":0x4d7047,"hair_style":20,"face":1,"hair":0x39211b},
	"real_grados": {"top":42,"shirt":0xefbb37,"hair_style":55,"hair":0x372119,"glasses":8,"glasses_color":0x632851,
		"brows":9,"mark":2,"lashes":1},
	"koketa": {"top":78,"shirt":0x2d233a,"hair_style":6,"earrings":11,"hair":0xc34a55},
}
var clerks := {}
var duo := preload("res://scripts/gruta_equipo.gd").new()
var shifts := preload("res://scripts/turnos_moda.gd").new()
var G
var remaining := 0.0

func setup(game) -> void:
	G = game
	shifts.G = game
	G.add_child(duo)
	duo.set_process(false)
	for id in STAFF:
		var store = G.world.get(id)
		if store == null or store.dentro == null:
			continue
		var d = store.dentro
		var clerk_id: String = "moda_gruta_juanma" if id=="gruta" else "moda_"+id
		var clerk = G._make_npc(clerk_id,STAFF[id].duplicate(),"adult_m" if id in ["romeral","tinf_barberia","gruta","dario"] else "adult_f",d.clerk_spot)
		clerk.lines_key = clerk_id+"_calle" if Loc.TX.has(clerk_id+"_calle") else "generic"
		clerk.still = true
		clerk.h = d.clerk_h
		clerk.sync()
		clerks[id] = clerk
		if id=="gruta":
			duo.setup(G,d,clerk)
	tick(0.0)

func entering(place) -> bool:
	for id in clerks:
		if G.world.get(id).dentro != place:
			continue
		if place.open:
			for n in (duo.barbers if id=="gruta" else [clerks[id]]):
				shifts.activity.erase(n.id)
				shifts.arrived.erase(n.id)
				G.mostrador.off_shift(n,place,true,true)
				n.away = false
				n.visible = true
		return true
	return false

func tick(dt: float) -> void:
	if G.recadera.ana != null and G.recadera.ana.rider != null:
		G.recadera.ana.follow(dt)
	if duo.second!=null:
		duo.tick(G,G.world.gruta.dentro,clerks.gruta,dt)
	remaining -= dt
	if remaining > 0.0:
		return
	remaining = 0.35
	for id in clerks:
		var d = G.world.get(id).dentro
		var n = clerks[id]
		if shifts.WEEK.has(id):
			shifts.tick(id,n,d)
			continue
		_shift(n,d)
		if id=="gruta":
			_shift(duo.second,d)

func _shift(n,d) -> void:
	var working: bool = d.open or G.inside_of==d
	if G.mostrador.off_shift(n,d,working,false):
		return
	if n.away==working:
		n.away = not working
		n.visible = working

func talk(n) -> bool:
	if not n.id.begins_with("moda_"):
		return false
	var id: String = n.id.trim_prefix("moda_")
	if n in duo.barbers:
		id = "gruta"
	elif clerks.get(id) != n:
		return false
	var d = G.world.get(id).dentro
	if G.inside_of != d or not unlocked():
		return false
	if not G.folk.amistad.chat(n,_browse.bind(n,d,id)):
		_browse(n,d,id)
	return true

func _browse(n,d,id: String) -> void:
	if Catalog.SERVICES.has(id):
		G.open_haircut(id,d.chairs[1 if n==duo.second else 0])
		return
	var opt: int = Catalog.STOCK[id].keys()[0]
	var kind := Catalog.shop(id,opt,G.day_n)
	kind.merge({"title":"moda_"+id, "opt":opt, "col":preload("res://scripts/probador.gd").COLOURS.get(opt,-1), "poor":"moda_poor", "bought":"moda_bought", "bye":"moda_bye"})
	G.open_shop_ropa(d.probador_spot,d.probador_h,Vector2.ZERO,kind.prices.values().min(),n,kind)

func unlocked() -> bool:
	return G != null and (G.stats.has("vizum") or bool(G.get("coop")))

## is this place (a set's dentro) one of them, and shut to you yet?
func shut(place) -> bool:
	if unlocked() or place == null:
		return false
	for id in SHOPS:
		var s = G.world.get(id) if G.get("world") != null else null
		if s != null and s.get("dentro") == place:
			return true
	return false

## for the map: {p, kind} at each, once they are open to you
func marks() -> Array:
	var out: Array = []
	if not unlocked():
		return out
	for id in SHOPS:
		var s = G.world.get(id) if G.get("world") != null else null
		if s == null:
			continue
		if s.get("door") != null:
			out.append({"p": s.door, "kind": SHOPS[id]})
		elif s.get("dentro") != null and s.dentro.get("door_out") is Vector2:   # (Pretil's Óptica Calia keeps no `door`: its set's way out)
			out.append({"p": s.dentro.door_out, "kind": SHOPS[id]})
	return out

func stylist_for(store: String,chair: Node3D):
	if store=="gruta" and chair==G.world.gruta.dentro.chairs[1]:
		return duo.second
	return clerks[store]

func salon_chair() -> Dictionary:
	var id: String = G.inside_of.salon_id
	if not clerks.has(id) or not unlocked():
		return {}
	var d = G.inside_of
	for chair in d.chairs:
		var at: Vector3 = chair.global_position
		if G.player.p.distance_to(Vector2(at.x,at.z)) < 1.28:
			return {"store":id,"salon":chair,"p":Vector2(at.x,at.z),"y":at.y+.687}
	return {}

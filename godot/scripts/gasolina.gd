extends Node3D
## The fuel tank, and filling it at the petrol stations (the economy's review, the user, 8 Dec 2026: «El depósito se puede
## gastar y rellenar, pero que dure mucho (p.e 6 minutos conduciendo sin parar), todos los coches que se roben tienen el
## 100% del depósito. Habrá que poner un cilindro de objetivo como el que ya tenemos pero más pequeño y al lado de los
## surtidores: que funcione igual que el taller, pitas y activas el efecto (llenar el depósito) que ponga en pantalla
## cuanto costaria (p.e "Rellenar Depósito X€")»).
##
## - car.gd `fuel` (0..1) starts full on every car, so a car you take is full; only the one you drive spends it, by the
##   throttle you give it: FUEL_SECS seconds of the pedal down empty it. Empty, the engine gives no push (game.gd
##   _drive_car), and «Estoy atascado» (rescate.gd) is there for whoever is left stranded.
## - Nothing is spent in races and runs against the clock (Xandro's, Koke's taxi), in the Modo Golismeo, in co-op, on
##   autopilot or at an arcade circuit.
## - The stations' scripts (Pretil's: pedroprix.gd, autolavado.gd, gasolinera_europa.gd, gasolinera.gd) say where a car
##   stops at their pumps: `surtidores()` -> [{p: Vector2, key: precios.gd's key of their Gasolina 95}]. A small orange
##   ring stands there with a pump turning over it, as the garages' blue ring does; stopped in it, the prompt says what
##   filling the tank costs that day (TANK litres at the station's price of the day), and the horn fills it. With less
##   money than that, it fills as much as the money pays for.

const PreciosS = preload("res://scripts/precios.gd")
const Parts = preload("res://scripts/parts.gd")
const FUEL_SECS := 360.0         # seconds of the pedal right down that empty a full tank
const TANK := 45.0               # litres in a full tank
const LOW := 0.15                # the tank's warning
const RING_R := 2.2              # the ring, smaller than a garage's (4 m)
const REACH := 2.6               # how near its middle the car stands to be in it
const MAX_SPEED := 4.0           # and how slowly it goes

var G
var pumps: Array = []            # {p, key, node, spin}
var at = null                    # the pump the car you drive is stopped at (null: none)
var _looked := 0.0               # seconds since the stations were last looked for
var _warned = null               # the car the low tank was told of
var _empty_told = null           # ... and the empty one

func setup(game) -> void:
	G = game

## whether the car you drive spends fuel just now
func spends(c) -> bool:
	if c == null or c.arcade or bool(G.get("chavisca")) or bool(G.get("coop")) or G.get("autopilot") != null:
		return false
	if G.get("xandro") != null and G.xandro.running():
		return false
	if G.get("koke") != null and G.koke.running():
		return false
	return true

## the throttle the car gets: none with an empty tank; and the tank goes down with it
func drive(c, thr: float, dt: float) -> float:
	if not spends(c):
		return thr
	if c.fuel <= 0.0:
		if thr != 0.0 and _empty_told != c:
			_empty_told = c
			G.hud.toast(Loc.t("t_gasolina_vacio"), 5.0, false, &"reserve")
			Sfx.beep(180.0, 0.25, 2, -12.0)
		return 0.0
	c.fuel = maxf(0.0, c.fuel - dt * absf(thr) / FUEL_SECS)
	if c.fuel < LOW and _warned != c:
		_warned = c
		G.hud.toast(Loc.t("t_gasolina_poca"), 4.0, false, &"reserve")
		Sfx.beep(520.0, 0.08, 2, -14.0)
	elif c.fuel >= LOW and _warned == c:
		_warned = null
	if c.fuel > 0.0 and _empty_told == c:
		_empty_told = null
	return thr

## the price of a litre at this pump today, in cents
func litre(e: Dictionary) -> int:
	var s: String = PreciosS.price(int(G.day_n), String(e["key"]))
	return int(round(float(s) * 100.0))

## what filling the tank of `c` costs here today (euros, whole)
func cost(c, e: Dictionary) -> int:
	return maxi(1, ceili((1.0 - c.fuel) * TANK * litre(e) / 100.0))

func _process(dt: float) -> void:
	if G == null:
		return
	_looked -= dt
	if _looked <= 0.0:
		_looked = 5.0 if pumps.is_empty() else 60.0
		_find()
	for e in pumps:
		if is_instance_valid(e["spin"]):
			e["spin"].rotation.y += dt * 2.0

## every frame at the wheel (game.gd): the pump the car is stopped at
func check(c) -> void:
	at = null
	if c == null or c.fuel >= 0.995 or not spends(c):
		return
	for e in pumps:
		if (e["p"] as Vector2).distance_to(c.p) < REACH and c.vel.length() < MAX_SPEED:
			at = e
			return

## the prompt while stopped at a pump
func prompt(c) -> String:
	if at == null or c == null:
		return ""
	var k := cost(c, at)
	return Loc.t("p_gasolina") % k if int(G.money) >= k else Loc.t("p_gasolina_tab") % [k, int(G.money)]

## the horn at a pump: fills the tank (as much as the money pays for); true if it did something
func honk(c) -> bool:
	if at == null or c == null:
		return false
	var full := cost(c, at)
	var pay := mini(full, int(G.money))
	if pay <= 0:
		G.hud.toast(Loc.t("t_gasolina_sin"), 3.5, false, &"reserve")
		Sfx.beep(200.0, 0.2, 2, -12.0)
		return true
	var share: float = float(pay) / float(full)
	c.fuel = minf(1.0, c.fuel + (1.0 - c.fuel) * share)
	G.money -= pay
	G._refresh_counts()
	_warned = null
	_empty_told = null
	at = null
	Sfx.jingle([523, 659, 784], 0.09)
	G.hud.toast(Loc.t("t_gasolina_lleno") % pay if share >= 0.999 else Loc.t("t_gasolina_algo") % pay, 4.0, false, &"fuel")
	return true

## the stations that say where their pumps are
func _find() -> void:
	var w = G.get("world")
	if w == null:
		return
	var seen := {}
	for e in pumps:
		seen[e["p"]] = true
	for n in _stations(w):
		for s in n.call("surtidores"):
			var p: Vector2 = s["p"]
			if seen.has(p):
				continue
			seen[p] = true
			_ring(p, String(s.get("key", "gasolina")))

## Match the original four levels below the world. The search stops at
## the first provider on a branch, even if it has another one as a child.
func _stations(w: Node) -> Array:
	if not w.is_inside_tree():
		return _walk(w, 3)
	var stations := []
	for candidate: Node in w.get_tree().get_nodes_in_group(&"matritellus_fuel_stations"):
		var parent := candidate.get_parent()
		var depth := 1
		while parent != null and parent != w and depth < 4 and not parent.has_method("surtidores"):
			parent = parent.get_parent()
			depth += 1
		if parent == w and candidate.has_method("surtidores"):
			stations.append(candidate)
	return stations

func _walk(n: Node, depth: int) -> Array:
	var out: Array = []
	for ch in n.get_children():
		if ch.has_method("surtidores"):
			out.append(ch)
		elif depth > 0:
			out.append_array(_walk(ch, depth - 1))
	return out

## a small orange ring where a car stops at the pumps, and a pump turning over it
func _ring(p: Vector2, key: String) -> void:
	var g := Node3D.new()
	g.position = MapData.at(p)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.55, 0.12, 0.35)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ring := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = RING_R; cm.bottom_radius = RING_R; cm.height = 3.0; cm.cap_top = false; cm.cap_bottom = false
	ring.mesh = cm
	ring.material_override = m
	ring.position.y = 1.5
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(ring)
	var spin := Node3D.new()                     # a little petrol pump: its body, its window, its hose
	spin.position.y = 2.4
	spin.scale = Vector3.ONE * 0.6
	spin.add_child(Parts.part("box", 0xf28a1e, Vector3.ZERO, Vector3(0.5, 0.9, 0.32)))
	spin.add_child(Parts.part("box", 0xfff6e0, Vector3(0, 0.18, 0.17), Vector3(0.34, 0.22, 0.02)))
	spin.add_child(Parts.part("box", 0x2b2b2b, Vector3(0.3, -0.05, 0), Vector3(0.08, 0.6, 0.08)))
	g.add_child(spin)
	add_child(g)
	pumps.append({"p": p, "key": key, "node": g, "spin": spin})

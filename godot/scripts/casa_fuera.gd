extends Node3D
## The outside of the house you inherit, Calle de Alemania 5, in its six states (the user, 21 November 2026, through
## Sistemas: the missions of the house; "Que Pretil haga los modelados y tú los sistemas de juegos"). Six fronts built
## once, all in the same place (casa_fachada.gd), and only one shown and solid:
##
##     G.world.casa_fuera.set_state(n)        n = 0 as inherited · 1 done up · 2, 3, 4 the three enlargements · 5 the upper floor
##
## Sistemas keeps the state (G.stats["casa"]["estado"]) and calls this on loading a game and the morning a work is
## done (fondo_casa.gd). The house of the map (`alemania_5`) is handed over as ["obra"] in casas_calles.gd: casas.gd
## draws nothing of it. Its street door is where it was in every state (`door`, `openings()`).

const FachadaS = preload("res://scripts/casa_fachada.gd")
const HOUSE := "alemania_5"
const STATES := 6

var W
var state := -1
var fronts: Array = []              # the six, in order
var door := Vector2.ZERO            # before its street door, on the map
var pieces := 0                     # of the six together (the self-test)
var plaque: Node3D = null           # the «Vecino de honor» plaque, when the ad-free version is yours (honor)

func build(world, hd: Dictionary) -> void:
	W = world
	W.add_child(self)
	for i in range(STATES):
		var f = FachadaS.new()
		f.build(world, hd, i)
		fronts.append(f)
		pieces += f.pieces
	var f0 = fronts[0]
	door = f0.spot(FachadaS.DOOR.position.x + FachadaS.DOOR.size.x / 2.0, 1.0)
	set_state(0)

## which of its six fronts stands there: the others are neither seen nor solid, and their lanterns are not lit
func set_state(n: int) -> void:
	n = clampi(n, 0, STATES - 1)
	if n == state:
		return
	if state >= 0:                                   # (the lanterns of the front that goes: no longer the town's to light)
		for p in fronts[state].lanterns:
			W.lamp_spots.erase(p)
	for i in range(fronts.size()):
		var f = fronts[i]
		var on: bool = i == n
		f.visible = on
		if f.body != null:
			(f.body as StaticBody3D).collision_layer = 1 if on else 0
	for p in fronts[n].lanterns:
		if not W.lamp_spots.has(p):
			W.lamp_spots.append(p)
	state = n

## The plaque of the «Vecino de honor» (the ad-free version of the Google Play package, anuncios.gd; the user, 8 Dec
## 2026, of the proposal «una placa dorada de "Vecino de honor" en la fachada de tu casa»: «me gustan todas tus
## propuestas»): a plate of brass on a dark board, screwed to the wall right of the street door, between its white
## surround and the window, under the lantern -- clear of everything in every state (the window on the left comes
## with state 3). Only seen; it gives nothing.
func honor(on: bool) -> void:
	if not on:
		if plaque != null:
			plaque.visible = false
		return
	if plaque == null:
		if fronts.is_empty():
			return
		plaque = Node3D.new()
		W.add_child(plaque)
		plaque.transform = fronts[0].transform
		var x := FachadaS.DOOR.end.x + 0.48                 # (2.64 the door's end, 0.16 its surround; the window at 3.4)
		var board := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.4, 0.3, 0.02)
		board.mesh = bm
		var dark := StandardMaterial3D.new()
		dark.albedo_color = Color("3a2418")
		board.material_override = dark
		board.position = Vector3(x, 1.6, 0.01)
		plaque.add_child(board)
		var plate := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.36, 0.26, 0.012)
		plate.mesh = pm
		var brass := StandardMaterial3D.new()
		brass.albedo_color = Color("e2b43a")
		brass.metallic = 0.75
		brass.roughness = 0.3
		plate.material_override = brass
		plate.position = Vector3(x, 1.6, 0.026)
		plaque.add_child(plate)
		var words := Label3D.new()
		words.text = Loc.t("ad_plaque_text")
		words.modulate = Color("4a3208")
		words.outline_size = 0
		words.font_size = 48
		var font: Font = words.font if words.font != null else ThemeDB.fallback_font
		var wide := 1.0
		for ln in words.text.split("
"):
			wide = maxf(wide, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, words.font_size).x)
		words.pixel_size = minf(0.0021, 0.3 / wide)              # (its widest line inside the plate)
		words.shaded = false
		words.double_sided = false
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.position = Vector3(x, 1.6, 0.034)
		plaque.add_child(words)
		for sx in [-0.15, 0.15]:                            # its four screws
			for sy in [-0.1, 0.1]:
				var sc := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.008
				cm.bottom_radius = 0.008
				cm.height = 0.006
				cm.radial_segments = 8
				sc.mesh = cm
				sc.material_override = brass
				sc.rotation_degrees.x = 90.0
				sc.position = Vector3(x + sx, 1.6 + sy, 0.034)
				plaque.add_child(sc)
	plaque.visible = true

## the openings of the front as it stands now, for whoever needs them (casa_dentro.gd): [[Rect2 (x along the front from
## its left end as seen from the street, y from the pavement), "door" | "win" | "gate" | "garage"], ...]
func openings() -> Array:
	return fronts[maxi(state, 0)].openings() if not fronts.is_empty() else []

## how high its eaves are now
func top() -> float:
	return fronts[maxi(state, 0)].top if not fronts.is_empty() else 3.5

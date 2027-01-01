extends Node

const Parts = preload("res://scripts/parts.gd")
## The places you restore with Puntos Cívicos, made something to see and to remember (the user, 9 Dec 2026: «Ahora mismo
## es pulsar un botón y ya, no se siente que se haya hecho nada y tampoco queda muy claro donde está el "botón" que
## desbloquea. Quizás cargar una escena cinemática ? Ver gente en las inauguraciones?»; of my proposal, the same day:
## «Si a todo y que además en la cinemática, cuando toque cortar la cinta, salga un botón de acción en pantalla para
## cortarla, tipo QTE»). For the four of them: the old bridge (a step of the story), the bullring and the bus station
## (arreglos.gd) and the Sala Cavernas (fiesta.gd).
##   1 Before each door while it is unrestored, a works sign of the Ayuntamiento on two posts (OBRA VECINAL, what it
##     costs); once you know what the Puntos Cívicos are for, the green arrow of the small shops over the spot where you
##     pay; and the place in the big map's list (game.gd _map_missions, "arreglo:<id>").
##   2 Paid by holding the action button down a second while a ring fills round what it costs. Short of points, the ring
##     stops red at what you have and says how many are missing.
##   3 Black, «Unos días después…» and the noise of the works; then the place restored, a detail and a crane shot.
##   4 The opening: a red ribbon on two posts before the door, neighbours of no name round it, the mayor (a stand-in with
##     his look, the real one keeps his post) takes the credit; then a button on screen and a closing ring: you cut the
##     ribbon. Missed, he urges you; missed twice more, he cuts it himself. Applause, rockets, black.
##   5 Where the sign stood, a stone with a brass plaque with your name from the Padrón (stats "inaug_<id>"); the
##     neighbours stay round it chatting until you have gone and an hour or two has passed; and the town talks of it
##     (chismes.gd: "arreglo_<id>", the bridge's own "puente" news as before).
## In the free mode the places are restored from the start: no sign, no plaque. The self-test (any mode but its own,
## --inauguracion) pays at once, as before.

const HOLD := 1.0                     # seconds the button is held to pay
const RIB := 0.8                      # the ribbon: how far out from the door
const STAND := 0.95                   # ...and you, that far out from it
const CROWD := 20                     # neighbours of no name at the opening (the user: «Añadiría más vecinos y más separados entre si»)
const FAN_HALF := 1.13                # (radians: the crowd's fan reaches 65 degrees to each side of the way out)
const KNOWN_MAX := 10                 # ...and in front of them, those with a name you have met (the user: «vecinos con nombre ... que has conocido al menos una vez»)
const NO_KNOWN := ["goat", "alcalde", "multiusos", "cajera_noche", "cajera_mercamona", "cajera_masahorro", "camarero_rize", "camarero_onis", "dependiente_vet"]      # (the mayor has his stand-in; El Pochi comes too: the user, 9 Dec 2026, «Que el Pochi pueda salir también en todo»)
const QTE_T := 3.2                    # seconds of each go at the ribbon
const LINGER := 1.5                   # game hours, at least, that the neighbours stay round it
const IDS := ["puente", "toros", "estacion", "cavernas"]
const MAYOR_LOOK := {"top": 1, "shirt": 0x2c3e50, "hair": 0xb8b8bc, "face": 1, "brows": 1, "glasses": 1, "scale": 1.0, "build": 1.1}
const GREEN := Color(0.36, 0.86, 0.45)
const RED := Color(0.9, 0.24, 0.2)

var G
var quick := false                    # pay at once, no scene (the self-test's other modes)
var speed := 1.0                      # (the self-test's own mode: quicker)
var stage := ""                       # "" | hold | short | black | reveal | speech | qte | cut | out
var id := ""                          # the place being paid for, or opened
var hold_t := 0.0
var t := 0.0                          # seconds in the stage
var misses := 0
var cut_by := ""                      # "you" | "mayor" (the self-test)
var signs := {}                       # id -> Node3D: the works sign and its arrow, or the stone with its plaque
var crowd: Array = []                 # the neighbours still round a place, [figure]
var _crowd_at := Vector2.ZERO
var _crowd_since := 0.0               # (day_n * 24 + clock when the opening ended)
var _mayor = null
var _known: Array = []                # stand-ins of the neighbours with a name you know, at the opening only
var _ribbon: Array = []               # [left post, right post, left half, right half] while it is there
var _fx: Array = []                   # [node, velocity, life] of the rockets
var _f := {}                          # the place's frame: door, out, side, rib, stand, mayor, centre, up
var _layer: CanvasLayer
var _ring: Control
var _card: Label
var _qte: Control
var _qte_text: RichTextLabel
var _sync_t := 0.0
var _spin := 0.0
var _clap_t := 0.0
var _work_i := 0
var _bark_t := 3.0                    # (one of the neighbours round it says something now and then, one at a time)

func setup(game) -> void:
	G = game
	var args := OS.get_cmdline_user_args()
	quick = args.has("--selftest") and not args.has("--inauguracion")
	_layer = CanvasLayer.new()
	_layer.layer = 90
	add_child(_layer)
	_ring = Ring.new()
	_ring.visible = false
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_ring)
	_card = Label.new()
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.add_theme_font_size_override("font_size", 40)
	_card.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	_card.modulate.a = 0.0
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_card)
	_qte = Qte.new()
	_qte.visible = false
	_qte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_qte)
	_qte_text = RichTextLabel.new()
	_qte_text.bbcode_enabled = true
	_qte_text.fit_content = true
	_qte_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_qte_text.scroll_active = false
	_qte_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_qte_text.add_theme_font_size_override("normal_font_size", 34)
	_qte_text.add_theme_color_override("default_color", Color.WHITE)
	_qte_text.add_theme_constant_override("outline_size", 8)
	_qte_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_qte.add_child(_qte_text)

# ---------------- the places ----------------
func place(which: String):
	match which:
		"puente":
			return G.get("bridge")
		"toros", "estacion":
			return G.arreglos.place(which) if G.arreglos != null else null
		"cavernas":
			return G.fiesta.sala if G.fiesta != null else null
	return null

## restored (the bridge: open)
func done(which: String) -> bool:
	var pl = place(which)
	if pl == null:
		return true
	if which == "puente":
		return not pl.closed()
	return pl.get("restored") == true

## what it costs
func cost(which: String) -> int:
	match which:
		"puente":
			if G.si >= 0 and G.si < G.steps.size() and String(G.steps[G.si]["type"]) == "unlock":
				return int(G.steps[G.si].get("cost", 10))
			return 10
		"cavernas":
			return int(G.fiesta.FIX_COST)
	return int(G.arreglos.PLACES[which]["cost"])

## whether it can be paid for now at all (the bridge: only at its step of the story)
func on_offer(which: String) -> bool:
	if G.chavisca or done(which) or place(which) == null:
		return false
	if which == "puente":
		return G.phase == "play" and G.si >= 0 and G.si < G.steps.size() and String(G.steps[G.si]["type"]) == "unlock"
	if which == "estacion" and G.get("plataforma") != null and G.plataforma != null and not G.plataforma.may_fix():
		return false                             # (the station: only once Alberto's three are won over, plataforma.gd)
	return true

## where you stand to pay
func spot(which: String) -> Vector2:
	match which:
		"puente":
			var b = place(which)
			var side: float = 1.0 if (G.player.p - b.p).dot(b.u) >= 0.0 else -1.0
			return b.p + b.u * side * (float(b.half) + 1.6)
		"cavernas":
			return G.fiesta.fix_spot()
	return G.arreglos.spot(which)

## the place's frame: its door, which way is out from it, across, and where everybody goes
func frame(which: String) -> Dictionary:
	var pl = place(which)
	var door: Vector2
	var out: Vector2
	var centre: Vector2
	var wide := 2.6
	var up := 4.0
	match which:
		"puente":
			var side: float = 1.0 if (G.player.p - pl.p).dot(pl.u) >= 0.0 else -1.0
			out = pl.u * side
			door = pl.p + out * float(pl.half)
			centre = pl.p
			wide = 3.4
			up = 1.5
		"toros":
			var d: Vector2 = pl._p(float(pl.DOOR) + 2.57, float(pl.R) + 0.3)
			door = pl.spot(d.x, d.y)
			centre = pl.spot(0.0, 0.0)
			out = (door - centre).normalized()
			up = 5.0
		"estacion":
			door = pl.door
			centre = pl.map_at(float(pl.LEN) / 2.0, (float(pl.MID) + float(pl.SOUTH)) / 2.0)
			out = (door - centre).normalized()
			up = 4.5
		"cavernas":
			door = pl.P(float(pl.DOOR_X), 0.0)
			out = (pl.P(float(pl.DOOR_X), 1.0) - door).normalized()
			centre = pl.P(float(pl.DOOR_X), -6.0)
	var side := Vector2(-out.y, out.x)
	var rib: Vector2 = door + out * RIB
	return {"door": door, "out": out, "side": side, "rib": rib, "stand": rib + out * STAND, "mayor": rib + out * 0.85 + side * 1.35,
		"centre": centre, "wide": wide, "up": up}

## (game.gd _map_missions) the places waiting for their works, in the big map's list, once you know what P.C. are
func map_rows() -> Array:
	var out: Array = []
	if not G.pc_on() or G.chavisca:
		return out
	for which in ["toros", "estacion", "cavernas"]:
		if on_offer(which):
			out.append({"id": "arreglo:" + which, "label": String(Loc.t("inaug_mapa")) % [String(Loc.t("inaug_sitio_" + which)), cost(which)], "p": spot(which)})
	return out

# ---------------- the sign, its arrow, the stone ----------------
func begin() -> void:
	_clear_crowd()
	for k in signs.keys():
		if is_instance_valid(signs[k]):
			signs[k].queue_free()
	signs.clear()
	stage = ""
	_sync_t = 0.0

func _sync_signs() -> void:
	for which in IDS:
		var pl = place(which)
		var want := ""
		if pl != null:
			if on_offer(which):
				want = "sign"
			elif done(which) and G.stats.has("inaug_" + which):
				want = "stone"
		var has = signs.get(which)
		if has != null and is_instance_valid(has) and String(has.get_meta("kind")) == want and (want != "sign" or which != "puente" \
				or (has.get_meta("at") as Vector2).distance_to(spot(which)) < 0.5):
			continue
		if has != null and is_instance_valid(has):
			has.queue_free()
		signs.erase(which)
		if want == "sign":
			signs[which] = _make_sign(which)
		elif want == "stone":
			signs[which] = _make_stone(which)

func _sign_at(which: String) -> Array:
	var f := frame(which)
	var s: Vector2 = spot(which)
	var at: Vector2 = (f["rib"] as Vector2) + (f["out"] as Vector2) * 0.7 + (f["side"] as Vector2) * (float(f["wide"]) / 2.0 + 1.5)      # (by the door, clear of the neighbours at the opening)
	return [at, atan2(-(f["out"] as Vector2).x, -(f["out"] as Vector2).y) + PI, s]

func _label(text: String, size: int, col: Color, pos: Vector3, outline := 0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0025
	l.modulate = col
	l.outline_size = outline
	l.outline_modulate = Color(0, 0, 0, 0.6)
	l.position = pos
	l.double_sided = false
	l.shaded = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## a works sign of the Ayuntamiento on two posts, by the spot where you pay, facing the street; and the green arrow
func _make_sign(which: String) -> Node3D:
	var a: Array = _sign_at(which)
	var at: Vector2 = a[0]
	var n := Node3D.new()
	n.name = "ObraVecinal_" + which
	n.set_meta("kind", "sign")
	n.set_meta("at", a[2])
	var board := Node3D.new()
	board.position = MapData.at(at, 0.0)
	board.rotation.y = float(a[1])
	n.add_child(board)
	for x in [-0.55, 0.55]:
		board.add_child(Parts.part("box", 0x6f747a, Vector3(x, 0.95, 0.0), Vector3(0.06, 1.9, 0.06)))
	board.add_child(Parts.part("box", 0xf2f0ea, Vector3(0.0, 1.55, 0.03), Vector3(1.36, 0.92, 0.03)))
	board.add_child(Parts.part("box", 0x1f4e8c, Vector3(0.0, 1.9, 0.05), Vector3(1.36, 0.22, 0.012)))
	board.add_child(Parts.part("box", 0xe0a526, Vector3(0.0, 1.12, 0.05), Vector3(1.36, 0.06, 0.012)))
	board.add_child(_label(String(Loc.t("inaug_cartel_ayto")), 34, Color.WHITE, Vector3(0.0, 1.9, 0.06)))
	board.add_child(_label(String(Loc.t("inaug_cartel_obra")), 64, Color(0.12, 0.12, 0.14), Vector3(0.0, 1.69, 0.05)))
	board.add_child(_label(String(Loc.t("inaug_sitio_" + which)), 36, Color(0.18, 0.18, 0.2), Vector3(0.0, 1.52, 0.05)))
	board.add_child(_label(String(Loc.t("inaug_cartel_coste")), 30, Color(0.12, 0.35, 0.7), Vector3(0.0, 1.33, 0.05)))      # (what it costs only in the ring: the user)
	# the arrow over the spot, as at the small shops' doors (entradas.gd), only once the points mean something to you
	var mark := Node3D.new()
	mark.name = "mark"
	mark.position = MapData.at(a[2], 0.0)
	var arrow := MeshInstance3D.new()
	arrow.name = "arrow"
	arrow.mesh = G.marcas._arrow_mesh
	arrow.material_override = G.entradas._mat
	arrow.scale = Vector3.ONE * 2.2
	arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.add_child(arrow)
	var hull := MeshInstance3D.new()
	hull.mesh = arrow.mesh
	hull.material_override = G.entradas._ink
	hull.scale = Vector3(1.07, 1.05, 1.5)
	hull.position = Vector3(0.0, -0.015, 0.0)
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow.add_child(hull)
	var ring := MeshInstance3D.new()
	ring.name = "ring"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.48
	tm.outer_radius = 0.62
	tm.rings = 24
	tm.ring_segments = 4
	ring.mesh = tm
	ring.material_override = G.entradas._ring_mat
	ring.scale = Vector3(1.0, 0.08, 1.0)
	ring.position.y = 0.04
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.add_child(ring)
	n.add_child(mark)
	add_child(n)
	return n

## where the sign stood: a stone with a brass plaque, your name on it
func _make_stone(which: String) -> Node3D:
	var a: Array = _sign_at(which)
	var n := Node3D.new()
	n.name = "Placa_" + which
	n.set_meta("kind", "stone")
	var st := Node3D.new()
	st.position = MapData.at(a[0], 0.0)
	st.rotation.y = float(a[1])
	n.add_child(st)
	st.add_child(Parts.part("box", 0xb9b2a4, Vector3(0.0, 0.5, 0.0), Vector3(0.7, 1.0, 0.32)))
	st.add_child(Parts.part("box", 0xa49d8f, Vector3(0.0, 0.03, 0.0), Vector3(0.86, 0.06, 0.46)))
	st.add_child(Parts.part("box", 0xb08a3e, Vector3(0.0, 0.62, 0.165), Vector3(0.56, 0.5, 0.012)))
	var who := String(G.stats.get("inaug_" + which, ""))
	var text: String = (String(Loc.t("inaug_placa")) % who.to_upper()) if who != "" else String(Loc.t("inaug_placa_todos"))
	var l := _label(text, 16, Color(0.25, 0.17, 0.05), Vector3(0.0, 0.66, 0.173))
	l.width = 210.0
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.add_child(l)
	st.add_child(_label(String(Loc.t("inaug_sitio_" + which)).to_upper(), 15, Color(0.36, 0.33, 0.3), Vector3(0.0, 0.25, 0.162)))
	add_child(n)
	return n

# ---------------- paying ----------------
## the place you could pay for where you stand ("" if none), on foot
func here() -> String:
	if stage != "" or G.chavisca or not G.pc_on() or not (G.phase == "play" or G.phase == "free") or G.in_car != null or G.dlg != null or G.indoors:
		return ""
	if G._can_unlock():
		return "puente"
	if G.fiesta != null and G.fiesta.can_fix():
		return "cavernas"
	if G.arreglos != null:
		return G.arreglos.here()
	return ""

## the action button pressed there (game.gd interact): held a second, it pays; the self-test's other modes pay at once
func press(which: String) -> void:
	if which == "" or stage != "":
		return
	if quick:
		_pay(which, false)
		return
	id = which
	stage = "hold"
	hold_t = 0.0
	t = 0.0
	_ring.visible = true

func _pay(which: String, quiet: bool) -> void:
	match which:
		"puente":
			G._unlock_bridge(quiet)
		"cavernas":
			G.fiesta.fix(quiet)
		_:
			G.arreglos.fix(quiet, which)

func _hold_tick(dt: float) -> void:
	var c := cost(id)
	var have: float = clampf(float(G.pc) / float(c), 0.0, 1.0)
	if stage == "short":
		t += dt
		_ring.set("k", minf(hold_t / HOLD, have))
		if t > 1.6:
			_ring.visible = false
			stage = ""
		_ring.queue_redraw()
		return
	if not Input.is_action_pressed("interact") or G.in_car != null or G.player.p.distance_to(spot(id)) > 5.0:
		_ring.visible = false
		stage = ""
		return
	hold_t += dt
	var k: float = hold_t / HOLD
	_ring.set("k", minf(k, have))
	_ring.set("red", false)
	_ring.set("text", "%d P.C." % c)
	_ring.set("sub", String(Loc.t("inaug_tienes")) % G.pc)
	_ring.queue_redraw()
	if k >= have and have < 1.0:                  # (short of points: it stops there, red)
		stage = "short"
		t = 0.0
		_ring.set("red", true)
		_ring.set("sub", String(Loc.t("inaug_falta")) % (c - G.pc))
		Sfx.beep(220.0, 0.2, 1, -12.0)
		G.hud.toast_warning(Loc.t("t_puente_short") % [c, G.pc], 4.0)
		return
	if k >= 1.0:
		_ring.visible = false
		Sfx.jingle([523, 659, 784], 0.07)
		_start()

# ---------------- the scene ----------------
func _start() -> void:
	stage = "black"
	t = 0.0
	_work_i = 0
	misses = 0
	cut_by = ""
	_f = frame(id)
	G.cine_lock = true
	G.escenas.fade(1.0, 0.5 / speed, _in_black)

## in the black: paid, restored, the sign gone; the ribbon, the neighbours and the mayor put out; you at the ribbon
func _in_black() -> void:
	_pay(id, true)
	_card.text = String(Loc.t("inaug_dias"))
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 1.0, 0.4 / speed)
	if signs.has(id) and is_instance_valid(signs[id]):
		signs[id].queue_free()
	signs.erase(id)
	G.stats["inaug_" + id] = G.padron.player_name() if G.padron != null else ""
	_clear_crowd()
	_put_ribbon()
	_put_people()
	t = 0.0

func _put_ribbon() -> void:
	_ribbon = ribbon(self,_f["rib"],_f["side"],float(_f["wide"]))

static func ribbon(parent: Node,rib: Vector2,side: Vector2,width: float) -> Array:
	var pieces := []
	var half := width/2.0
	var h := atan2(side.x, side.y)
	for sgn in [-1.0, 1.0]:
		var post := Node3D.new()
		post.position = MapData.at(rib + side * sgn * half, 0.0)
		post.add_child(Parts.part("cyl", 0xc9ccd1, Vector3(0, 0.5, 0), Vector3(0.03, 1.0, 0.03)))
		post.add_child(Parts.part("cyl", 0x3a3d42, Vector3(0, 0.02, 0), Vector3(0.15, 0.04, 0.15)))
		post.add_child(Parts.part("ball", 0xd9b84a, Vector3(0, 1.04, 0), Vector3(0.05, 0.05, 0.05)))
		parent.add_child(post)
		pieces.append(post)
	for sgn in [-1.0, 1.0]:                       # (each half hangs from its post: turned on it when cut)
		var hinge := Node3D.new()
		hinge.position = MapData.at(rib + side * sgn * half, 0.98)
		hinge.rotation.y = h + (PI if sgn > 0.0 else 0.0)
		var band := Parts.part("box", 0xc8161d, Vector3(0, 0, half / 2.0), Vector3(0.012, 0.08, half))
		hinge.add_child(band)
		if sgn < 0.0:                             # (the bow in the middle)
			hinge.add_child(Parts.part("ball", 0xc8161d, Vector3(0, 0, half), Vector3(0.03, 0.08, 0.08)))
		parent.add_child(hinge)
		pieces.append(hinge)
	return pieces

func _put_people() -> void:
	var out: Vector2 = _f["out"]
	var side: Vector2 = _f["side"]
	var rib: Vector2 = _f["rib"]
	var face_in := atan2(-out.x, -out.y)
	G.player.p = _f["stand"]
	G.player.h = face_in
	G.player.sync()
	G.cam_yaw = G.player.h
	_mayor = G._make_npc("", MAYOR_LOOK.duplicate(), "adult_m", _f["mayor"])
	_mayor.still = true
	_mayor.walker = false
	_mayor.h = atan2(out.x, out.y)
	_mayor.home = _f["mayor"]
	_mayor.state = "busy"
	_mayor.sync()
	if G.get("multiusos") != null and G.multiusos != null:     # (Wenceslao El Multiusos, painting by the door: multiusos.gd)
		G.multiusos.opening(_f)
	_crowd_at = rib
	# those with a name you have met, in front (stand-ins with their look: the real ones stay where they are; one already
	# within sight of the place is left out, not doubled)
	var met: Array = []
	if G.folk != null:
		for kid in G.folk.ids():
			if kid in NO_KNOWN or not G.named.has(kid) or G.folk.trust(kid) < 0:
				continue
			var real = G.named[kid]
			if not is_instance_valid(real) or real.away or (real.look as Dictionary).is_empty() or real.p.distance_to(rib) < 45.0:
				continue
			met.append(real)
	met.shuffle()
	met = met.slice(0, KNOWN_MAX)
	if id == "estacion" and G.named.has("alberto"):      # (Alberto, whose platform it was, always in front: plataforma.gd)
		var al = G.named["alberto"]
		met.erase(al)
		if is_instance_valid(al) and not al.away and not (al.look as Dictionary).is_empty() and al.p.distance_to(rib) >= 45.0:
			met.push_front(al)
			met = met.slice(0, KNOWN_MAX)
	_known.clear()
	var slots: Array = _fan(rib, out, side)
	for real in met:
		if slots.is_empty():
			break
		var at: Vector2 = slots.pop_front()
		var k = G._make_npc("", (real.look as Dictionary).duplicate(true), String(real.voice), at)
		k.still = true
		k.walker = false
		k.home = at
		k.state = "busy"
		var tk: Vector2 = rib - at
		k.h = atan2(tk.x, tk.y) + randf_range(-0.15, 0.15)
		k.sync()
		_known.append(k)
	var n := 0
	for at in slots:
		if n >= CROWD:
			break
		var kind: int = int(G.NEIGHBOUR_MIX.pick_random())
		var voice: String = G.NEIGHBOUR_VOICES[kind]
		var look: Dictionary = G._neighbour_look(voice)
		look.erase("carro")
		var f = G._make_npc("", look, voice, at)
		f.lines_key = "inaug_charla"
		f.line_i = randi() % 1000
		f.display_name = str(kind)
		f.still = true
		f.walker = false
		f.home = at
		var to: Vector2 = rib - at
		f.h = atan2(to.x, to.y) + randf_range(-0.2, 0.2)
		f.sync()
		crowd.append(f)
		n += 1

## Where the crowd stands: arcs round the ribbon, the first 3.2 m off it with people 1.9 m apart, each further arc
## farther back (2 m and more) and looser (0.55 m more between them), up to 65 degrees to each side; nobody on a road's
## carriageway or behind a wall. Arc by arc, each arc in no order, so that the first places are the front ones.
func _fan(rib: Vector2, out: Vector2, side: Vector2) -> Array:
	var slots: Array = []
	var space = G.get_world_3d().direct_space_state if G.is_inside_tree() else null
	var from3: Vector3 = MapData.at(rib + out * 1.0, 1.0)
	for r in range(7):
		var d: float = 3.2 + 2.0 * r + 0.25 * r * r
		var gap: float = 1.9 + 0.55 * r
		var half: float = minf(FAN_HALF, (4.5 + 2.2 * r) / d)
		var step: float = gap / d
		var row: Array = []
		var a: float = -half + (step * 0.5 if r % 2 == 1 else 0.0)
		while a <= half + 0.001:
			var aa: float = a + randf_range(-0.15, 0.15) * step
			var dd: float = d + randf_range(-0.3, 0.3) * (1.0 + 0.3 * r)
			var at: Vector2 = rib + (out * cos(aa) + side * sin(aa)) * dd
			a += step
			if at.distance_to(_f["stand"]) < 1.4 or at.distance_to(_f["mayor"]) < 1.4:
				continue
			var road: Dictionary = MapData.nearest_road(at)
			if not road.is_empty() and road.get("seg") != null and (road["p"] as Vector2).distance_to(at) < float(road["seg"].hw) - 0.2:
				continue
			if space != null and not space.intersect_ray(PhysicsRayQueryParameters3D.create(from3, MapData.at(at, 1.0), 1)).is_empty():
				continue
			row.append(at)
		row.shuffle()
		slots.append_array(row)
	return slots

func _w(p: Vector2, up: float) -> Vector3:
	return MapData.at(p, up)

## the place restored: a detail of its door and a crane shot of all of it
func _reveal() -> void:
	stage = "reveal"
	t = 0.0
	var door: Vector2 = _f["door"]
	var out: Vector2 = _f["out"]
	var side: Vector2 = _f["side"]
	var up: float = _f["up"]
	G.escenas.speed = speed
	G.escenas.play([
		[_w(door + out * 2.9 - side * 3.0, 2.3), _w(door + out * 2.6 - side * 2.4, 2.0), _w(door, up * 0.55), _w(door, up * 0.45), 3.0],
		[_w(door + out * 18.0 - side * 7.0, 7.5), _w(door + out * 13.0 - side * 3.5, 4.2), _w(_f["centre"], up * 0.7), _w(_f["rib"], 1.6), 4.5]],
		_speech)
	G.escenas.fade(0.0, 0.8 / speed)
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 0.0, 0.4 / speed)

## the mayor's words, the camera on the neighbours, on him, on you
func _speech() -> void:
	stage = "speech"
	t = 0.0
	var rib: Vector2 = _f["rib"]
	var out: Vector2 = _f["out"]
	var side: Vector2 = _f["side"]
	var m: Vector2 = _f["mayor"]
	var who := String(G.padron.player_name()) if G.padron != null else ""
	var lines: Array = []
	for l in (Loc.t("inaug_alcalde_" + id) as Array):
		lines.append(String(l).replace("{quien}", who if who != "" else String(Loc.t("inaug_quien_nadie"))))
	G.escenas.talk(String(Loc.t("n_alcalde")), lines, "adult_m", [
		[_w(rib + out * 1.5 + side * 6.2, 2.4), _w(rib + out * 1.6 + side * 5.6, 2.3), _w(rib + out * 2.6, 1.3), _w(rib + out * 2.5, 1.35), 6.0],
		[_w(m + out * 2.3 - side * 0.7, 1.6), _w(m + out * 2.0 - side * 0.6, 1.6), _w(m, 1.55), _w(m, 1.55), 6.0],
		[_w(m + out * 1.5 + side * 1.2, 1.7), _w(m + out * 1.4 + side * 1.0, 1.7), _w(_f["stand"], 1.3), _w(_f["stand"], 1.3), 6.0]],
		_qte_go)

## a go at the ribbon: the button on screen and a ring closing round it
func _qte_go() -> void:
	stage = "qte"
	t = 0.0
	var rib: Vector2 = _f["rib"]
	var out: Vector2 = _f["out"]
	var side: Vector2 = _f["side"]
	if misses == 0:
		G.escenas.play([[_w(rib + out * 1.9 - side * 1.6, 1.3), _w(rib + out * 1.6 - side * 1.3, 1.25), _w(rib + side * 0.2, 0.95), _w(rib + side * 0.2, 0.95), 60.0]])
		_mayor.h = atan2((_f["stand"] - _f["mayor"]).x, (_f["stand"] - _f["mayor"]).y)
		_mayor.sync()
	_qte_text.text = G.hud.as_shown(G.hud.prompt, Controls.fill("<interact> " + String(Loc.t("inaug_qte")))).replace("[img height=%d]" % Controls.ICON_H, "[img height=46]")
	_qte.visible = true
	_qte.set("k", 1.0)

func _qte_tick(dt: float) -> void:
	t += dt * speed
	_qte.set("k", clampf(1.0 - t / QTE_T, 0.0, 1.0))
	_qte.queue_redraw()
	_qte_text.position = Vector2((_qte.size.x - _qte_text.size.x) / 2.0, _qte.size.y * 0.72)
	if t >= QTE_T:
		_qte.visible = false
		misses += 1
		if misses >= 3:
			_mayor.bark(String(Loc.t("inaug_alcalde_corta")), 2.6)
			stage = "wait"
			t = 0.0
			get_tree().create_timer(1.6 / speed).timeout.connect(func(): _cut("mayor"))
			return
		var urges: Array = Loc.t("inaug_alcalde_prisa")
		_mayor.bark(String(urges[(misses - 1) % urges.size()]), 2.2)
		stage = "wait"
		get_tree().create_timer(1.6 / speed).timeout.connect(_qte_go)

## snip: the halves drop, applause, the neighbours cheer, rockets; the mayor says it is open; black
func _cut(by: String) -> void:
	if stage == "cut" or stage == "out":
		return
	cut_by = by
	stage = "cut"
	t = 0.0
	_qte.visible = false
	Sfx.beep(2400.0, 0.03, 2, -10.0)
	Sfx.beep(1900.0, 0.03, 2, -12.0)
	for i in [2, 3]:
		if i < _ribbon.size() and is_instance_valid(_ribbon[i]):
			var tw := create_tween()
			tw.tween_property(_ribbon[i], "rotation:x", 1.45, 0.5 / speed).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	var rib: Vector2 = _f["rib"]
	var out: Vector2 = _f["out"]
	var side: Vector2 = _f["side"]
	G.escenas.play([
		[_w(rib - out * 0.2 - side * 3.8, 3.0), _w(rib - out * 0.1 - side * 3.3, 2.8), _w(rib + out * 3.0, 1.2), _w(rib + out * 2.8, 1.3), 3.2],
		[_w(rib + out * 10.0 + side * 1.5, 1.1), _w(rib + out * 9.0 + side * 1.2, 1.2), _w(_f["door"], float(_f["up"]) + 6.0), _w(_f["door"], float(_f["up"]) + 7.0), 3.4]],
		_close)
	G.escenas.cheer(crowd + _known)
	_mayor.bark(String(Loc.t("inaug_queda_" + id)), 3.0)
	_clap_t = 2.8
	for k in range(4):
		get_tree().create_timer((3.4 + k * 0.55) / speed).timeout.connect(_rocket)

func _rocket() -> void:
	if not is_inside_tree():
		return
	var from: Vector3 = _w(_f["door"] + (_f["side"] as Vector2) * randf_range(-6.0, 6.0) - (_f["out"] as Vector2) * 3.0, 1.0)
	var r := _spark(Color(1.0, 0.85, 0.5), 0.16)
	r.position = from
	_fx.append([r, Vector3(randf_range(-1.0, 1.0), 18.0, randf_range(-1.0, 1.0)), 0.8, true])
	Sfx.beep(500.0, 0.6, 1, -16.0, 900.0)

func _spark(col: Color, r: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 6
	sm.rings = 3
	m.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

func _fx_tick(dt: float) -> void:
	for i in range(_fx.size() - 1, -1, -1):
		var e: Array = _fx[i]
		var m: MeshInstance3D = e[0]
		if not is_instance_valid(m):
			_fx.remove_at(i)
			continue
		e[2] = float(e[2]) - dt
		var v: Vector3 = e[1]
		if not bool(e[3]):
			v.y -= 6.0 * dt
			e[1] = v
		m.position += v * dt
		if not bool(e[3]):
			(m.material_override as StandardMaterial3D).albedo_color.a = clampf(float(e[2]) / 0.6, 0.0, 1.0)
		if float(e[2]) <= 0.0:
			if bool(e[3]):                        # (up it went: it bursts)
				Sfx.noise(0.12, -12.0)
				var col: Color = [Color(1.0, 0.3, 0.3), Color(0.4, 0.9, 1.0), Color(1.0, 0.9, 0.3), Color(0.6, 1.0, 0.5)].pick_random()
				for k in range(26):
					var s := _spark(col, 0.22)
					s.position = m.position
					var d := Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized() * randf_range(6.0, 10.0)
					_fx.append([s, d, 1.3, false])
			m.queue_free()
			_fx.remove_at(i)

func _close() -> void:
	stage = "out"
	G.escenas.fade(1.0, 0.5 / speed, _after)

## back to the town: the mayor gone to his vino de honor, the neighbours still round it; the news; for the bridge, its step
func _after() -> void:
	G.escenas.calm(crowd)
	G.escenas.end()
	G.escenas.speed = 1.0
	if _mayor != null and is_instance_valid(_mayor):
		G.npcs.erase(_mayor)
		_mayor.queue_free()
	_mayor = null
	if G.get("multiusos") != null and G.multiusos != null:
		G.multiusos.opening_over()
	G.escenas.calm(_known)
	for k in _known:                              # (those with a name go back to their own lives in the black)
		if is_instance_valid(k):
			G.npcs.erase(k)
			k.queue_free()
	_known.clear()
	for f in crowd:                               # (now chatting in twos and threes, facing the place or each other)
		if is_instance_valid(f):
			f.h += randf_range(-1.2, 1.2)
			f.sync()
	_crowd_since = float(G.day_n) * 24.0 + G.clock
	_sync_signs()
	G.escenas.fade(0.0, 0.6 / speed)
	var which := id
	id = ""
	stage = ""
	G.hud.toast(Loc.t({"puente": "t_puente_open", "toros": "t_toros_open", "estacion": "t_estacion_open", "cavernas": "t_cavernas_open"}[which]), 7.0)
	if which == "puente":
		G._complete_step()
	elif G.chismes != null:
		G.chismes.mission_over("arreglo_" + which)

func _clear_crowd() -> void:
	for f in crowd:
		if is_instance_valid(f):
			G.npcs.erase(f)
			f.queue_free()
	crowd.clear()

## the neighbours go home once you have gone and the time has passed (nobody vanishes before your eyes)
func _crowd_tick() -> void:
	if crowd.is_empty() or stage != "":
		return
	var now: float = float(G.day_n) * 24.0 + G.clock
	if now - _crowd_since >= LINGER and G.player.p.distance_to(_crowd_at) > 45.0 and not G.sees(_crowd_at):
		_clear_crowd()
		return
	_bark_t -= get_process_delta_time()
	if _bark_t <= 0.0 and G.player.p.distance_to(_crowd_at) < 12.0 and not crowd.any(func(c): return is_instance_valid(c) and c.is_barking()):
		_bark_t = randf_range(4.0, 8.0)
		var f = crowd.pick_random()
		if is_instance_valid(f):
			f.bark(String((Loc.t("inaug_corro") as Array).pick_random()), 2.6)

func _process(dt: float) -> void:
	if G == null or G.player == null:
		return
	_spin += dt
	_sync_t -= dt
	if _sync_t <= 0.0:
		_sync_t = 1.0
		_sync_signs()
	for which in signs:                           # (the arrows bob and turn, as at the shops' doors)
		var s = signs[which]
		if not is_instance_valid(s) or not s.has_node("mark"):
			continue
		var mark: Node3D = s.get_node("mark")
		mark.visible = G.pc_on() and G.in_car == null and stage == "" and (G.phase == "play" or G.phase == "free") and not G.indoors
		if mark.visible:
			var arrow: Node3D = mark.get_node("arrow")
			arrow.position.y = 1.15 + sin(_spin * 3.0) * 0.12
			arrow.rotation.y = _spin * 2.2
			(mark.get_node("ring") as Node3D).scale = Vector3.ONE * (1.0 + 0.08 * sin(_spin * 4.0)) * Vector3(1.0, 0.08, 1.0)
	_ring.size = _layer.get_viewport().get_visible_rect().size if _layer.get_viewport() != null else Vector2(1280, 720)
	_qte.size = _ring.size
	match stage:
		"hold", "short":
			_hold_tick(dt)
		"black":
			t += dt * speed
			_works(dt)
			if t >= 2.8:
				_reveal()
		"qte":
			_qte_tick(dt)
	if _clap_t > 0.0:
		_clap_t -= dt
		if randf() < 0.55:
			Sfx.noise(randf_range(0.02, 0.05), randf_range(-24.0, -16.0))
	_fx_tick(dt)
	_crowd_tick()

## the noise of the works in the black: hammer, saw, drill
func _works(_dt: float) -> void:
	var beats := [0.25, 0.55, 0.85, 1.0, 1.15, 1.7, 1.9, 2.1, 2.35]
	while _work_i < beats.size() and t >= float(beats[_work_i]):
		match _work_i % 3:
			0:
				Sfx.noise(0.05, -9.0)
			1:
				Sfx.beep(170.0, 0.35, 1, -18.0, 40.0)
			2:
				Sfx.beep(900.0, 0.25, 2, -22.0)
		_work_i += 1

## the button pressed while the ribbon waits (a pad, the keyboard, the mouse, the button on a phone's screen: touch.gd
## sends it as an event too)
func _input(e: InputEvent) -> void:
	if stage == "qte" and t > 0.3 and e.is_action_pressed("interact") and not e.is_echo():
		_cut("you")
		get_viewport().set_input_as_handled()

## (touch.gd) the button on screen while the ribbon waits
func touch_buttons() -> Array:
	if stage == "qte":
		return [[String(Loc.t("inaug_tch")), "interact", "big"]]
	if G.dlg != null:                             # (the mayor's words: Seguir, or a phone stays on his first line; a player, Dec 2026)
		return [[String(Loc.t("tch_go_on")), "interact", "big"]]
	return []

## (the self-test) the scene at a glance
func busy() -> bool:
	return stage != "" and stage != "hold" and stage != "short"

# ---------------- what is drawn on the screen ----------------
## the ring round what it costs, filling while the button is held
class Ring extends Control:
	var k := 0.0
	var red := false
	var text := ""
	var sub := ""
	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y * 0.62)
		var r := 46.0
		draw_circle(c, r + 10.0, Color(0, 0, 0, 0.55))
		draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.18), 9.0, true)
		if k > 0.0:
			draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * k, 48, Color(0.9, 0.24, 0.2) if red else Color(0.36, 0.86, 0.45), 9.0, true)
		var f := ThemeDB.fallback_font
		draw_string(f, c + Vector2(-60, 7), text, HORIZONTAL_ALIGNMENT_CENTER, 120, 20, Color.WHITE)
		draw_string(f, c + Vector2(-120, r + 34), sub, HORIZONTAL_ALIGNMENT_CENTER, 240, 18, Color(0.9, 0.24, 0.2) if red else Color(1, 1, 1, 0.85))

## the cut: a big ring closing round the button
class Qte extends Control:
	var k := 1.0
	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y * 0.6)
		var r := 58.0
		draw_circle(c, r + 12.0, Color(0, 0, 0, 0.5))
		draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * k, 56, Color(1.0, 0.86, 0.3), 10.0, true)
		draw_circle(c, 30.0, Color(0.78, 0.09, 0.11))
		var f := ThemeDB.fallback_font
		draw_string(f, c + Vector2(-30, 9), "✂", HORIZONTAL_ALIGNMENT_CENTER, 60, 28, Color.WHITE)

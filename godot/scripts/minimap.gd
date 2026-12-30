extends Control
## Draws the street map: a small north-up minimap around the player, or the whole town when full = true.

const Plano = preload("res://scripts/plano_turistico.gd")
var full := false
var parade  # Itinerario de Reyes, sólo en el plano grande y el día del desfile.
var plan
var zoom := 1.0              # (the whole town: how much closer, and how far from its middle; game.gd _map_nav)
var pan := Vector2.ZERO
var center := Vector2.ZERO
var heading := 0.0
var round := false           # on its plate: no frame of its own, and it turns so that the way you look is up
var spin := 0.0              # ...which is this way (the camera's heading)
var dark_gps := false        # sleek dark modern satnav palette for in-dash car GPS screens (Edison, Julietta)
var radius := 150.0
var target = null            # Vector2 or null
var target_door := false     # the target is a shop's door, the person inside it (game.gd guide_door): a door in the green dot
var givers: Array = []       # [where, round photo (or null)]: who has a mission for you (marcas.gd)
var cars: Array = []
var cops: Array = []
var repairs: Array = []
var ramps: Array = []
var spray: Array = []        # walls La Chiki told you of, not yours yet (pintadas.gd hinted)
var saffron_shops: Array = [] # the saffron sellers, once Tía Paca has told you of them (azafran.gd): a saffron circle each
var clothes_shops: Array = [] # the clothes, accessories and shoe shops, once Josefa's Vizum has opened them: [{p, kind}] (tiendas_ropa.gd)
var race_lights: Array = [] # Ordered checkpoints, no connecting path.
var race_route := PackedVector2Array() # street race circuit / sprint polyline (xandro.gd)
var race_cars: Array = []     # street race rival dots: [[Vector2 pos, Color col], ...] (xandro.gd)
var coop_players: Array = []  # co-op peer dots: [{p, name, color, indoors}, ...] (coop.gd)
var blink := false
var missions: Array = []     # selectable missions on the big map: [{id, label, p}, ...]
var tracked_id := "auto"
var map_sel := 0
var marking := false            # the big map: moving the cross to put your marker (game.gd _map_mark), the list let go
const VIEWS := 3            # the big map's views (mapa_vistas.gd VIEWS)
var view := 0                # the big map's view: 0 misiones, 1 vecinos, 2 minijuegos (mapa_vistas.gd; game.gd set_map_view)
var people: Array = []       # in Vecinos and Minijuegos: [where, photo or null, track id, something for you now, name, not met] (mapa_vistas.gd marks)
var _tab_rects: Array = []   # the views' tabs, Rect2 in local coordinates
var _row_first := 0          # the first row of the list drawn (a long list scrolls with the one picked)
var _row_rects: Array = []   # Rect2 in local coordinates for mouse/touch click
var _giver_hits: Array = []  # [Vector2 local_pos, float radius, String giver_id, optional label rect]
var last_draw_us := 0        # how long its last drawing took, in microseconds (selftest --mapa-zoom)
var _passes := [[], [], []]  # segments by road kind: asphalt, dirt, footpath
const CELL := 90.0
var _seg_cells := [{}, {}, {}]      # the same, by map cell: Vector2i -> Array (so the minimap only looks at what is near)
var _ring_cells := {}
# The whole town on the big map (full), in metres and put together once: each drawing then only places and scales
# it (the user, 28 Nov 2026: «El juego se ralentiza hasta debajo de los 5 fps cuando hago zoom o muevo el mapa» --
# every drawing went through the 42,000 corners of the blocks and the 7,500 bits of street one by one, in GDScript)
var _town_built := false
var _blk_lines := PackedVector2Array()   # every edge of every block, two points a line
var _road_lines: Array = []              # [kind, half width, PackedVector2Array]: the streets by kind and width, as drawn
var _extras_src = null                   # (the extras they were made from: zonas.gd puts in a new array each time)
var _extras_lines: Array = []            # [kind, half width, PackedVector2Array]: runs of the zones' lines, in their order
# ...drawn on a layer of their own under the map's marks (_town): moving the map only moves it, and it is drawn again
# only when the zoom has changed by more than TOWN_REDO (its line widths are in pixels at the zoom it was drawn at)
var _town: Node2D = null
var _town_k := 0.0                       # the pixels a metre it was drawn at
var town_draws := 0                      # how many times it has been drawn (selftest --mapa-zoom)
const TOWN_REDO := 0.12
## What stands off the town's own plan, drawn as its streets and blocks are (zonas.gd fills it once, _plan: the
## cemetery's zone -- its road, the A-4, the cemetery's wall, the solar plant; Pretil, 25 Nov 2026, lines put in only).
## Each: [kind, PackedVector2Array of points no farther apart than some 30 m, half its width in metres]; kind 0 to 2 a
## road as the town's (asphalt, dirt, footpath), 3 an outline as a block's.
static var extras: Array = []

const INK := Color("3a2a12")
const GOLD := Color("f2c230")

## the gold coin of radius r at `at`, with a darker rim and ring (the peseta, and the shops' icons on it)
func _coin(at: Vector2, r: float) -> void:
	draw_circle(at, r + 1.2, INK)
	draw_circle(at, r, Color("c99419"))
	draw_circle(at, r * 0.8, GOLD)
	draw_arc(at, r * 0.8, 0.0, TAU, 24, Color("b07d12"), maxf(1.0, r * 0.08), true)

## The shops' icons (the user, 23 Nov 2026: "iconos para el mapa para las tiendas de ropa, de complementos y
## zapaterías. Que encajen con nuestro estilo"): the coin of the peseta, which the user chose for them first, and on it
## in ink what they sell: a shirt (ropa), a ring with its stone (complementos), an ordinary shoe (zapatos). The user
## asked for the ring over the handbag drawn first ("Figuras más reconocibles"), and for an ordinary shoe over the heeled
## boot that came next ("la bota está rara. Mejor un icono de zapato normal").
## The shapes are in units of the coin's radius, y down (drawn first in tools/iconos_mapa.py).
const SHIRT := [Vector2(-0.17, -0.52), Vector2(-0.40, -0.44), Vector2(-0.66, -0.16), Vector2(-0.48, 0.0), Vector2(-0.33, -0.12),
	Vector2(-0.33, 0.52), Vector2(0.33, 0.52), Vector2(0.33, -0.12), Vector2(0.48, 0.0), Vector2(0.66, -0.16), Vector2(0.40, -0.44),
	Vector2(0.17, -0.52), Vector2(0.09, -0.40), Vector2(0.0, -0.37), Vector2(-0.09, -0.40)]
const GEM := [Vector2(-0.17, -0.62), Vector2(0.17, -0.62), Vector2(0.33, -0.46), Vector2(0.0, -0.12), Vector2(-0.33, -0.46)]
const SHOE := [Vector2(-0.62, -0.28), Vector2(-0.32, -0.20), Vector2(-0.06, -0.34), Vector2(0.20, -0.20), Vector2(0.44, -0.08),
	Vector2(0.60, 0.05), Vector2(0.64, 0.19), Vector2(0.60, 0.28), Vector2(0.0, 0.28), Vector2(-0.20, 0.17), Vector2(-0.30, 0.17),
	Vector2(-0.30, 0.34), Vector2(-0.60, 0.34), Vector2(-0.64, 0.06)]

func _glyph(at: Vector2, r: float, pts: Array) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(at + q * r)
	draw_colored_polygon(out, INK)

func _shop_icon(at: Vector2, r: float, kind: String) -> void:
	match kind:
		"motor":
			_coin(at,r)
			draw_rect(Rect2(at-Vector2(0.65,0.12)*r,Vector2(1.3,0.44)*r),INK)
			draw_polyline(PackedVector2Array([at+Vector2(-0.49,-0.05)*r,at+Vector2(-0.32,-0.45)*r,at+Vector2(0.32,-0.45)*r,at+Vector2(0.49,-0.05)*r]),INK,1.8,true)
			for s in [-1,1]:
				draw_circle(at+Vector2(0.41*s,0.34)*r,0.17*r,INK)
		"ropa":
			_coin(at, r)
			_glyph(at, r, SHIRT)
		"complementos":
			_coin(at, r)
			var band := PackedVector2Array()                 # the band, an oval: seen a little from above
			for i in range(25):
				var t := TAU * i / 24.0
				band.append(at + Vector2(cos(t) * 0.44, 0.2 + sin(t) * 0.30) * r)
			draw_polyline(band, INK, maxf(1.5, r * 0.17), true)
			_glyph(at, r, GEM)                               # the stone sat on it, cut
			draw_line(at + Vector2(-0.33, -0.46) * r, at + Vector2(0.33, -0.46) * r, GOLD, maxf(1.0, r * 0.06), true)
		"pelu":
			_coin(at,r)
			for side in [-1,1]:
				draw_arc(at+Vector2(.31*side,.36)*r,.21*r,0,TAU,12,INK,maxf(1.3,.14*r),true)
				draw_line(at+Vector2(.18*side,.23)*r,at+Vector2(-.45*side,-.58)*r,INK,maxf(1.6,.18*r),true)
		"zapatos":
			_coin(at, r)
			_glyph(at, r, SHOE)
			draw_line(at + Vector2(0.0, 0.19) * r, at + Vector2(0.58, 0.19) * r, GOLD, maxf(1.0, r * 0.07), true)      # the welt of its sole
		"gafas":                                         # the opticians: a pair of round glasses on the coin
			_coin(at, r)
			var w := maxf(1.4, r * 0.15)
			for sx in [-1.0, 1.0]:
				draw_arc(at + Vector2(sx * 0.3, 0.08) * r, r * 0.22, 0.0, TAU, 18, INK, w, true)
			draw_arc(at + Vector2(0.0, 0.08) * r, r * 0.1, PI * 1.15, PI * 1.85, 6, INK, w * 0.8, true)      # the bridge
			draw_line(at + Vector2(-0.52, 0.02) * r, at + Vector2(-0.66, -0.1) * r, INK, w * 0.8, true)      # the arms
			draw_line(at + Vector2(0.52, 0.02) * r, at + Vector2(0.66, -0.1) * r, INK, w * 0.8, true)
		"mercao":                                        # El Mercao' while it is there (eventos.gd): a stall's awning on the coin
			_coin(at, r)
			var wl := maxf(1.4, r * 0.14)
			_glyph(at, r, [Vector2(-0.44, -0.5), Vector2(0.44, -0.5), Vector2(0.64, -0.12), Vector2(-0.64, -0.12)])
			for sx in [-0.43, 0.0, 0.43]:
				draw_circle(at + Vector2(sx, -0.12) * r, r * 0.2, INK)
			for sx in [-0.5, 0.5]:
				draw_line(at + Vector2(sx, -0.1) * r, at + Vector2(sx, 0.56) * r, INK, wl, true)
			draw_line(at + Vector2(-0.6, 0.3) * r, at + Vector2(0.6, 0.3) * r, INK, wl * 1.2, true)
		_:
			_peseta(at, r)

## a peseta of radius r at `at`: the gold coin, and on it a dark P with two strokes across
func _peseta(at: Vector2, r: float) -> void:
	var ink := INK
	_coin(at, r)
	var w: float = maxf(1.4, r * 0.17)
	var x0: float = at.x - r * 0.28
	var top: float = at.y - r * 0.5
	var bot: float = at.y + r * 0.52
	draw_line(Vector2(x0, top), Vector2(x0, bot), ink, w, true)          # the stem
	var bc := Vector2(x0 + r * 0.16, at.y - r * 0.22)                      # the bowl, to the right of it
	draw_arc(bc, r * 0.28, -PI / 2.0, PI / 2.0, 12, ink, w, true)
	draw_line(Vector2(x0, top), Vector2(bc.x, top), ink, w, true)
	draw_line(Vector2(x0, bc.y + r * 0.28), Vector2(bc.x, bc.y + r * 0.28), ink, w, true)
	for yy in [at.y - r * 0.3, at.y - r * 0.12]:                         # struck through, twice
		draw_line(Vector2(at.x - r * 0.52, yy), Vector2(at.x + r * 0.42, yy), ink, maxf(1.0, w * 0.7), true)

func _cell(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))

func _ready() -> void:
	clip_contents = true
	for s in MapData.segs:
		_passes[s.road["k"]].append(s)
		var cells: Dictionary = _seg_cells[s.road["k"]]
		var key := _cell((s.a + s.b) / 2.0)
		if not cells.has(key):
			cells[key] = []
		cells[key].append(s)
	for ring in MapData.outlines:
		var key2 := _cell(ring[0])
		if not _ring_cells.has(key2):
			_ring_cells[key2] = []
		_ring_cells[key2].append(ring)
	if full:
		_town = Node2D.new()
		_town.name = "Pueblo"
		_town.show_behind_parent = true      # (under everything the map draws itself: the route, the marks, the list)
		_town.draw.connect(_draw_town)
		add_child(_town)

func _build_town() -> void:
	_town_built = true
	_blk_lines = PackedVector2Array()
	for ring in MapData.outlines:
		var n: int = ring.size()
		for i in range(n):
			_blk_lines.append(ring[i])
			_blk_lines.append(ring[(i + 1) % n])
	_road_lines = []
	for pass_i in [1, 2, 0]:                    # (the same order as before: dirt, then footpaths, the asphalt on top)
		var by := {}
		var widths: Array = []
		for s in _passes[pass_i]:
			if not by.has(s.hw):
				by[s.hw] = []
				widths.append(s.hw)
			var into: Array = by[s.hw]
			into.append(s.a)
			into.append(s.b)
		for w in widths:
			_road_lines.append([pass_i, float(w), PackedVector2Array(by[w])])

func _build_extras() -> void:
	_extras_src = extras
	_extras_lines = []
	var run: Array = []
	var key := ""
	for zx in extras:                           # (one run while the kind and the width stay the same: drawn in the same order)
		var zpts: PackedVector2Array = zx[1]
		var k2 := "%d|%s" % [int(zx[0]), str(float(zx[2]))]
		if k2 != key:
			if not run.is_empty():
				_extras_lines[-1][2] = PackedVector2Array(run)
			key = k2
			run = []
			_extras_lines.append([int(zx[0]), float(zx[2]), PackedVector2Array()])
		for zi in range(zpts.size() - 1):
			run.append(zpts[zi])
			run.append(zpts[zi + 1])
	if not run.is_empty():
		_extras_lines[-1][2] = PackedVector2Array(run)

func _draw_town() -> void:
	if not _town_built:
		_build_town()
	if not is_same(extras, _extras_src):
		_build_extras()
	town_draws += 1
	var k := maxf(_town_k, 0.0001)
	var cols := [Color("66758c"), Color("2d3544"), Color("3e495c")] if dark_gps else [Color("fffef8"), Color("c5a06b"), Color("d2c49e")]
	var blk_line := Color("273142") if dark_gps else Color("cfbd96")
	var far := 20000.0                          # (the ground: well past anywhere the map can be moved to)
	_town.draw_rect(Rect2(MapData.xmin - far, MapData.zmin - far, MapData.xmax - MapData.xmin + far * 2.0, MapData.zmax - MapData.zmin + far * 2.0),
		Color("11161f") if dark_gps else Color("f3edd6"))
	if _blk_lines.size() > 1:                    # city blocks
		_town.draw_multiline(_blk_lines, blk_line, 1.0 / k)
	for rl in _road_lines:
		var kind: int = rl[0]
		var colour: Color = Color("f7d795") if kind == 0 and not dark_gps and rl[1] >= 4.0 else cols[kind]
		_town.draw_multiline(rl[2], colour, maxf(2.0 if kind == 0 else 1.0, float(rl[1]) * 2.0 * k * 0.8) / k)
	for ex in _extras_lines:                     # (off the town's plan: the zones' roads and outlines, zonas.gd _plan)
		var ek: int = ex[0]
		if (ex[2] as PackedVector2Array).size() > 1:
			_town.draw_multiline(ex[2], cols[ek] if ek < 3 else blk_line, maxf(2.0 if ek == 0 else 1.0, float(ex[1]) * 2.0 * k * 0.8) / k)

## The round corner map's streets, blocks and zone lines, drawn on a layer of their own round a spot (_near_c) and only
## moved and turned after that, drawn again once you are NEAR_SLACK m from that spot or its scale changes (Optimización,
## 10 Dec 2026: drawn anew each frame, this map cost 0.7 ms a frame on a PC, several on a phone). `--minimapa-viejo`:
## every frame, as before.
const RAMP_COL := Color("f28c1e")
static var NEAR_LAYER: bool = not OS.get_cmdline_user_args().has("--minimapa-viejo")
const NEAR_SLACK := 45.0
var _near: Node2D = null
var _near_c := Vector2.ZERO
var _near_k := 0.0
var _near_r := 0.0
var _near_extras = null
var near_draws := 0                      # how many times it has been drawn (selftest)
var near_draw_us := 0                    # how long its last drawing took

func _near_update(c: Vector2, k: float, sz: Vector2) -> void:
	if _near == null:
		_near = Node2D.new()
		_near.name = "Cerca"
		_near.show_behind_parent = true          # (under the route, the marks, the arrow and the heat ring)
		_near.draw.connect(_draw_near)
		add_child(_near)
	if _near_k <= 0.0 or absf(k / _near_k - 1.0) > 0.03 or c.distance_to(_near_c) > NEAR_SLACK or not is_same(extras, _near_extras) or _near_r != radius:
		_near_k = k
		_near_c = c
		_near_r = radius
		_near_extras = extras
		_near.queue_redraw()
	_near.transform = Transform2D(spin - PI, sz / 2.0) * Transform2D(0.0, (_near_c - c) * k) * Transform2D(0.0, Vector2.ONE * (k / _near_k), 0.0, Vector2.ZERO)

func _draw_near() -> void:
	var t_us := Time.get_ticks_usec()
	near_draws += 1
	var k := _near_k
	var c := _near_c
	var far := _near_r + 60.0 + NEAR_SLACK
	var reach := far * far
	var big := far * k * 1.5
	_near.draw_rect(Rect2(-big, -big, big * 2.0, big * 2.0), Color("e9d9a6"))
	var cols := [Color("fffdf6"), Color("cdb07a"), Color("f3ead2")]
	var blk_line := Color("b79c6e")
	var here := _cell(c)
	var span := int(ceil(far / CELL))
	for cx in range(here.x - span, here.x + span + 1):
		for cy in range(here.y - span, here.y + span + 1):
			for ring in _ring_cells.get(Vector2i(cx, cy), []):
				if ring[0].distance_squared_to(c) > reach:
					continue
				var pts := PackedVector2Array()
				for q in ring:
					pts.append((q - c) * k)
				pts.append(pts[0])
				_near.draw_polyline(pts, blk_line, 1.0)
	for pass_i in [1, 2, 0]:
		var cells: Dictionary = _seg_cells[pass_i]
		for cx in range(here.x - span, here.x + span + 1):
			for cy in range(here.y - span, here.y + span + 1):
				for s in cells.get(Vector2i(cx, cy), []):
					if s.a.distance_squared_to(c) > reach:
						continue
					_near.draw_line((s.a - c) * k, (s.b - c) * k, cols[pass_i], maxf(2.0 if pass_i == 0 else 1.0, s.hw * 2.0 * k * 0.8))
	for zx in extras:
		var zpts: PackedVector2Array = zx[1]
		var zkind: int = zx[0]
		var zcol: Color = cols[zkind] if zkind < 3 else blk_line
		var zwide: float = maxf(2.0 if zkind == 0 else 1.0, float(zx[2]) * 2.0 * k * 0.8)
		for zi in range(zpts.size() - 1):
			if zpts[zi].distance_squared_to(c) > reach:
				continue
			_near.draw_line((zpts[zi] - c) * k, (zpts[zi + 1] - c) * k, zcol, zwide)
	near_draw_us = Time.get_ticks_usec() - t_us

## Keep infrequently changing artwork separate from the marker positions.
## Only the round HUD uses these layers. The large map owns its own hit boxes.
class MapIcon extends Node2D:
	var kind := ""
	var radius := 0.0
	var portrait: Texture2D

	func show_at(xf: Transform2D, what: String, r := 0.0, photo: Texture2D = null) -> void:
		transform = xf
		if kind != what or radius != r or portrait != photo:
			kind = what
			radius = r
			portrait = photo
			queue_redraw()
		visible = true

	func _draw() -> void:
		match kind:
			"goal", "door":
				var door := kind == "door"
				draw_circle(Vector2.ZERO, 10.0 if door else 8.0, Color("4a3424"))
				draw_circle(Vector2.ZERO, 8.0 if door else 6.0, Color("38d64d"))
				if door:
					var rect := Rect2(-3.5, -5.5, 7.0, 10.0)
					draw_rect(rect, Color("6b3f22"))
					draw_rect(rect, Color("f8f2e2"), false, 1.2)
					draw_circle(Vector2(1.6, 0.6), 0.9, Color("f2c94c"))
			"giver":
				draw_circle(Vector2.ZERO, radius + 1.5, Color("1a1612"))
				if portrait != null:
					draw_texture_rect(portrait, Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false)
				else:
					draw_circle(Vector2.ZERO, radius - 1.0, Color("f2e6c8"))
			"player":
				var triangle := PackedVector2Array([Vector2(0,-10),Vector2(7,8),Vector2(0,4),Vector2(-7,8)])
				draw_colored_polygon(triangle, Color("e8553d"))
				draw_polyline(triangle + PackedVector2Array([triangle[0]]), Color.WHITE, 1.5, true)

var _use_icons := (OS.has_feature("android") or OS.get_cmdline_user_args().has("--mapa-iconos")) and not OS.get_cmdline_user_args().has("--mapa-iconos-clasicos")
var _icons: Node2D
var _goal: MapIcon
var _faces: Node2D
var _marker: MapIcon

func _show_layers(active: bool, count: int) -> void:
	if active and _icons == null:
		_icons = Node2D.new()
		_icons.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_icons)
		_goal = MapIcon.new()
		_icons.add_child(_goal)
		_faces = Node2D.new()
		_icons.add_child(_faces)
		_marker = MapIcon.new()
		_icons.add_child(_marker)
	if _icons == null:
		return
	_icons.visible = active
	_goal.visible = target != null
	var keep := count if active else 0
	while _faces.get_child_count() < keep:
		_faces.add_child(MapIcon.new())
	while _faces.get_child_count() > keep:
		_faces.get_child(-1).free()

static func _project_route(points: PackedVector2Array, c: Vector2, k: float, half: Vector2) -> PackedVector2Array:
	# Subtract first, then scale. Combining the transforms loses precision
	# near the player when the route is far from the world origin.
	var local := Transform2D(0.0, -c) * points
	return Transform2D(Vector2(k, 0), Vector2(0, k), half) * local

func _draw() -> void:
	var t_us := Time.get_ticks_usec()
	var sz := size
	var k: float
	var c: Vector2
	var half := sz / 2.0
	var field := Rect2()
	if full:
		if plan == null:
			plan = Plano.new()
		var frame := _frame()
		k = frame[0]
		c = frame[1]
		half = frame[2]
		field = frame[3]
	else:
		k = sz.x / (2.0 * radius)
		c = center
	var mid := half                               # (the middle of the control, whatever the turning does to `half`)
	var near_ok: bool = NEAR_LAYER and round and not full and not dark_gps
	if _near != null and _near.visible != near_ok:
		_near.visible = near_ok
	if _town == null and not near_ok:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("11161f") if dark_gps else Color("e9d9a6"))
	if round and not full:                        # from here on everything is drawn from the middle, turned
		draw_set_transform(half, spin - PI, Vector2.ONE)
		half = Vector2.ZERO
	var reach := (radius + 60.0) * (radius + 60.0)
	var cols := [Color("66758c"), Color("2d3544"), Color("3e495c")] if dark_gps else [Color("fffdf6"), Color("cdb07a"), Color("f3ead2")]
	var blk_line := Color("273142") if dark_gps else Color("b79c6e")
	var blk_fill := Color("19202c")
	var bare: bool = full and view > 0            # (a view of people: the town and their faces, nothing else on it)
	if full:                                      # (the town: its layer, placed and scaled; drawn again only for a new zoom)
		var redo: bool = _town_k <= 0.0 or absf(k / _town_k - 1.0) > TOWN_REDO or not is_same(extras, _extras_src)
		if redo:
			_town_k = k
			_town.queue_redraw()
		_town.position = half - c * k
		_town.scale = Vector2(k, k)
	elif near_ok:                                 # (the streets near: a layer of their own, only moved and turned; _near_update)
		_near_update(c, k, sz)
	else:
		var here := _cell(c)
		var span := int(ceil((radius + 60.0) / CELL))
		for cx in range(here.x - span, here.x + span + 1):
			for cy in range(here.y - span, here.y + span + 1):
				for ring in _ring_cells.get(Vector2i(cx, cy), []):
					if ring[0].distance_squared_to(c) > reach:
						continue
					var pts := PackedVector2Array()
					for q in ring:
						pts.append((q - c) * k + half)
					if dark_gps and pts.size() >= 3:
						draw_colored_polygon(pts, blk_fill)
					pts.append(pts[0])
					draw_polyline(pts, blk_line, 1.0)
		for pass_i in [1, 2, 0]:
			var cells: Dictionary = _seg_cells[pass_i]
			for cx in range(here.x - span, here.x + span + 1):
				for cy in range(here.y - span, here.y + span + 1):
					for s in cells.get(Vector2i(cx, cy), []):
						if s.a.distance_squared_to(c) > reach:
							continue
						draw_line((s.a - c) * k + half, (s.b - c) * k + half, cols[pass_i], maxf((2.6 if dark_gps else 2.0) if pass_i == 0 else 1.0, s.hw * 2.0 * k * 0.8))
	for zx in (extras if not full and not near_ok else []):        # (off the town's plan: the zones' roads and outlines, zonas.gd _plan)
		var zpts: PackedVector2Array = zx[1]
		var zkind: int = zx[0]
		var zcol: Color = cols[zkind] if zkind < 3 else blk_line
		var zwide: float = maxf(2.0 if zkind == 0 else 1.0, float(zx[2]) * 2.0 * k * 0.8)
		for zi in range(zpts.size() - 1):
			if not full and zpts[zi].distance_squared_to(c) > reach:
				continue
			draw_line((zpts[zi] - c) * k + half, (zpts[zi + 1] - c) * k + half, zcol, zwide)
	if full and is_instance_valid(parade) and parade.G.clock<parade.END:
		plan.parade_route(self,k,half-c*k)
	var pts: PackedVector2Array = MapData.route_pts
	var line := PackedVector2Array()
	if pts.size() > 1:
		if pts.size() >= 16:
			line = _project_route(pts, c, k, half)
			line.insert(0, (center - c) * k + half)
		else:
			line.append((center - c) * k + half)
			for q in pts:
				line.append((q - c) * k + half)
		if full:
			draw_polyline(line,Color("fff8e4"),9.0,true)
			draw_polyline(line,Plano.RED,5.5,true)
		elif dark_gps:
			draw_polyline(line, Color(0.18, 0.58, 1.0, 0.35), 8.5, true)
			draw_polyline(line, Color("389cff"), 4.0, true)
		else:
			draw_polyline(line, Color("2fb84a"), 4.0)          # (the way to what you are after: green, as everything that is: 16 Nov 2026)
	if race_route.size() > 1 and not bare:
		var rline := PackedVector2Array()
		for q in race_route:
			rline.append((q - c) * k + half)
		draw_polyline(rline, Color(0.15, 0.1, 0.04, 0.65), 6.0, true)
		draw_polyline(rline, Color("f5b922"), 3.4, true)
	for q in (cars if not full else []):              # (the cars to take and the ramps: the corner map only, the user 9 Dec 2026)
		if not full and q.distance_squared_to(c) > reach:
			continue
		draw_rect(Rect2((q - c) * k + half - Vector2(2, 2), Vector2(4, 4)), Color("7b5ea7"))
	for q in (repairs if not bare else []):           # talleres / gasolineras
		if not full and q.distance_squared_to(c) > reach:
			continue                             # (off the corner map: it is not drawn at all)
		draw_rect(Rect2((q - c) * k + half - Vector2(4, 4), Vector2(8, 8)), Color("21b6d7"))
	for q in (ramps if not full else []):
		if not full and q.distance_squared_to(c) > reach:
			continue
		var rp: Vector2 = (q - c) * k + half
		# (a plain triangle: draw_primitive, not draw_colored_polygon, which works out a new polygon for the card each
		# frame -- the 19 ramps cost 0.15 ms of a PC's frame that way; Optimización, 10 Dec 2026)
		draw_primitive(PackedVector2Array([rp + Vector2(0, -5), rp + Vector2(5, 4), rp + Vector2(-5, 4)]), PackedColorArray([RAMP_COL, RAMP_COL, RAMP_COL]), PackedVector2Array())
	for q in (spray if not bare else []):             # a wall La Chiki thinks she saw: a spray-paint blot
		var rel: Vector2 = (q - c) * k
		if not full and rel.length() > sz.x / 2.0 - 10.0:
			continue                             # (off the corner map: it is on the big one)
		var sp: Vector2 = rel + half
		draw_circle(sp, 6.0, Color("1a1612"))
		draw_circle(sp, 4.5, Color("e0399b"))
	for q in (saffron_shops if not bare else []):     # a saffron seller: a circle the colour of saffron with its purple flower in the middle
		var rel2: Vector2 = (q - c) * k
		if not full and rel2.length() > sz.x / 2.0 - 10.0:
			continue
		var sq: Vector2 = rel2 + half
		draw_circle(sq, 8.0, Color("1a1612"))
		draw_circle(sq, 6.5, Color("d9461c"))
		draw_circle(sq, 3.0, Color("8a4fb5"))
	for q in (clothes_shops if not bare else []):     # a clothes, accessories or shoe shop: the peseta's coin with what it sells on it
		var rel3: Vector2 = (q["p"] - c) * k
		if not full and rel3.length() > sz.x / 2.0 - 10.0:
			continue
		_shop_icon(rel3 + half, 9.0, String(q["kind"]))
	for q in (cops if not bare else []):              # Los Pitufos
		draw_circle((q - c) * k + half, 5.0, Color("2f6bff") if blink else Color("ffffff"))
	for rc in (race_cars if not bare else []):        # Street race rivals (xandro.gd)
		var rcp: Vector2 = ((rc[0] as Vector2) - c) * k + half
		draw_circle(rcp, 5.2, Color("141210"))
		draw_circle(rcp, 3.8, rc[1] as Color)
	for light in race_lights:
		var offset: Vector2 = (light[0] - c) * k
		if not full:
			offset = offset.limit_length(sz.x / 2.0 - 20.0)
		var point := offset + half
		draw_circle(point, 8.0, Color("211914"))
		draw_circle(point, 6.0, light[1])
		draw_circle(point, 2.1, Color.WHITE)
	var layered := _use_icons and round and not full and not dark_gps and coop_players.is_empty()
	_show_layers(layered, givers.size())
	if target != null:
		var tp: Vector2 = (target - c) * k
		var edge := sz.x / 2.0 - (24.0 if round else 8.0)
		if not full and tp.length() > edge:
			tp = tp.normalized() * edge
		if layered:
			_goal.show_at(Transform2D(spin - PI, mid) * Transform2D(0.0, tp), "door" if target_door else "goal")
		elif full and not target_door:
			if not bare:
				plan.pin(self,tp+half)
		elif target_door:          # (the person is inside: a door in the green, the way in -- entradas.gd)
			var dc := tp + half
			draw_circle(dc, 10.0, Color("4a3424"))
			draw_circle(dc, 8.0, Color("38d64d"))
			draw_rect(Rect2(dc - Vector2(3.5, 5.5), Vector2(7.0, 10.0)), Color("6b3f22"))
			draw_rect(Rect2(dc - Vector2(3.5, 5.5), Vector2(7.0, 10.0)), Color("f8f2e2"), false, 1.2)
			draw_circle(dc + Vector2(1.6, 0.6), 0.9, Color("f2c94c"))
		else:
			draw_circle(tp + half, 8.0, Color("4a3424"))
			draw_circle(tp + half, 6.0, Color("38d64d"))
	# who has a mission for you: their photo in a circle, kept upright however the map turns; at the edge if far off
	_giver_hits.clear()
	var player_pos := (center - c)*k + half
	if bare:                    # the people of the view: their photos, a green arrow over whoever has something for you now
		# Reserve space for the tracked face before placing the other neighbours.
		var has_destination := false
		var ordered := people
		for i in ordered.size():
			var id := String(ordered[i][2])
			if tracked_id == id or tracked_id == "npc:"+id:
				ordered = people.duplicate()
				ordered.push_front(ordered.pop_at(i))
				break
		var placed := []
		for pv in ordered:
			var pid := String(pv[2])
			if not pid.contains(":"):
				pid = "npc:" + pid
			var picked := tracked_id == pid
			var pr := 21.0 if picked else (18.0 if zoom >= 2.0 else 13.0)
			var site: Vector2 = ((pv[0] as Vector2) - c) * k + mid
			var pat: Vector2 = plan.face_at(self,field,site,player_pos,pr,picked)
			if pat == Vector2.INF:
				continue
			if picked:
				has_destination = true
			placed.append(pv)
			_giver_hits.append([pat, pr + 6.0, pid, Rect2()])
		# Draw portraits over all leader lines. Fit labels into the remaining gaps.
		for i in placed.size():
			var pv: Array = placed[i]
			var hit: Array = _giver_hits[i]
			var pat: Vector2 = hit[0]
			var pr: float = hit[1]-6.0
			var picked: bool = hit[2] == tracked_id
			plan.frame(self,pat,pr,picked)
			if pv.size() > 5 and bool(pv[5]):    # not met yet: a black shape, head and shoulders, on grey (comunidad.gd)
				draw_circle(pat, pr - 1.0, Color("9a9086"))
				draw_circle(pat + Vector2(0.0, -3.2), 4.6, Color("15110e"))
				var sh := PackedVector2Array()
				for kk in range(13):
					var aa: float = PI + PI * kk / 12.0
					sh.append(pat + Vector2(cos(aa) * 8.2, 10.5 + sin(aa) * 8.0))
				var keep := PackedVector2Array()
				for q in sh:
					if q.distance_to(pat) <= pr - 1.0:
						keep.append(q)
					else:
						keep.append(pat + (q - pat).normalized() * (pr - 1.0))
				draw_colored_polygon(keep, Color("15110e"))
			elif pv[1] != null:
				plan.portrait(self,pv[1],pat,pr)
			else:
				draw_circle(pat, pr - 1.0, Color("f2e6c8"))
			if bool(pv[3]) and pat.y >= field.position.y + pr + 13:
				var tip := pat + Vector2(0.0, -pr - 3.0)
				var tri := PackedVector2Array([tip, tip + Vector2(-6.0, -9.0), tip + Vector2(6.0, -9.0)])
				draw_colored_polygon(tri, Color("38d64d"))
				draw_polyline(tri + PackedVector2Array([tip]), Color("1a1612"), 1.2)
			hit[3] = plan.face_label(self,field,pat,player_pos,pr,pv,picked)
		# A route may point to a mission or a neighbour in another tab.
		if not has_destination and target != null and not target_door:
			plan.pin(self,(target-c)*k+half)
	if not givers.is_empty() and not bare:
		var turn := (spin - PI) if (round and not full) else 0.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var shown := 0
		for gv in givers:
			var gp: Vector2 = ((gv[0] as Vector2) - c) * k
			var r := 15.0 if full else 13.0
			if not full:
				var edge2 := sz.x / 2.0 - (26.0 if round else 14.0)
				if gp.length() > edge2:
					gp = gp.normalized() * edge2
					r = 10.0
			var at := mid + gp.rotated(turn) if not full else gp + mid
			if full:
				at = plan.face_at(self,field,at,player_pos,r)
				if at == Vector2.INF:
					continue
			if layered:
				var face := _faces.get_child(shown) as MapIcon
				face.show_at(Transform2D(0.0, at), "giver", r, gv[1])
				shown += 1
				continue
			var gid: String = String(gv[2]) if gv.size() > 2 else ""
			var tracked_here: bool = full and gid != "" and tracked_id == "giver:" + gid
			if full:
				plan.frame(self,at,r,tracked_here)
			else:
				draw_circle(at,r+1.5,Color("1a1612"))
			if full and gv[1] != null:
				plan.portrait(self,gv[1],at,r)
			elif gv[1] != null:
				draw_texture_rect(gv[1], Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false)
			else:
				draw_circle(at, r - 1.0, Color("f2e6c8"))
			if full and gid != "":
				_giver_hits.append([at, r + 6.0, gid])
		if round and not full:
			draw_set_transform(mid, spin - PI, Vector2.ONE)
	if full:                    # the cross in the middle: where "Marcador aquí" puts your marker
		var cl := 22.0 if marking else 12.0
		if marking:             # (yours to move: bigger, in a ring, in the objective's green)
			draw_arc(mid, 15.0, 0.0, TAU, 32, Color("1d6b2e"), 4.5, true)
			draw_arc(mid, 15.0, 0.0, TAU, 32, Color("2fb84a"), 2.5, true)
		draw_line(mid - Vector2(cl, 0), mid + Vector2(cl, 0), Color("4a3424"), 2.0)
		draw_line(mid - Vector2(0, cl), mid + Vector2(0, cl), Color("4a3424"), 2.0)
	if not coop_players.is_empty():
		var turn_cp := (spin - PI) if (round and not full) else 0.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var cfont: Font = ThemeDB.fallback_font
		for cp in coop_players:
			var dp: Vector2 = ((cp["p"] as Vector2) - c) * k
			if not full:
				var edge_cp := sz.x / 2.0 - (24.0 if round else 12.0)
				if dp.length() > edge_cp:
					dp = dp.normalized() * edge_cp
			var at_cp := mid + dp.rotated(turn_cp) if not full else dp + mid
			var pr_cp := 7.5 if full else 6.0
			draw_circle(at_cp, pr_cp + 2.0, Color("1a1612"))
			draw_circle(at_cp, pr_cp, cp["color"])
			if bool(cp.get("indoors", false)):
				draw_circle(at_cp, pr_cp * 0.45, Color.WHITE)
			if full:
				var cnm := String(cp.get("name", ""))
				if cnm != "":
					var cnw: float = cfont.get_string_size(cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
					var cnpos := at_cp + Vector2(-cnw / 2.0, pr_cp + 15.0)
					draw_string_outline(cfont, cnpos, cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color("f8f2e2"))
					draw_string(cfont, cnpos, cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("2a221c"))
		if round and not full:
			draw_set_transform(mid, spin - PI, Vector2.ONE)
	if layered:
		_marker.show_at(Transform2D(spin - PI, mid) * Transform2D(PI - heading, Vector2.ZERO), "player")
	else:
		var pp := player_pos
		var arrow := PackedVector2Array()
		for v in [Vector2(0, -10), Vector2(7, 8), Vector2(0, 4), Vector2(-7, 8)]:
			arrow.append(pp + v.rotated(PI - heading))
		if full:
			draw_circle(pp,13.0,Color.WHITE,true,-1,true)
			draw_circle(pp,10.5,Plano.BLUE,true,-1,true)
		draw_colored_polygon(arrow, Plano.BLUE if full else (Color("2ea4ff") if dark_gps else Color("e8553d")))
		draw_polyline(arrow + PackedVector2Array([arrow[0]]), Color.WHITE, 1.8 if dark_gps else 1.5, true)
	if not round:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("4a3424"), false, 4.0)
	_row_rects.clear()
	_tab_rects.clear()
	if full:
		plan.draw(self,k,half-c*k,line)

	last_draw_us = Time.get_ticks_usec() - t_us
## the big map: the point of the town under its cross (its middle), and under a spot of the screen (null off the town)
func _frame() -> Array:
	var field := Plano.field(size)
	var k: float = minf(field.size.x / (MapData.xmax - MapData.xmin), field.size.y / (MapData.zmax - MapData.zmin)) * zoom
	var c := Vector2((MapData.xmax + MapData.xmin) / 2.0, (MapData.zmax + MapData.zmin) / 2.0) + pan
	return [k, c, field.get_center(), field]

func cross() -> Vector2:
	return _frame()[1]

func world_at(global_pos: Vector2):
	var f := _frame()
	var local := global_pos - global_position
	if not f[3].has_point(local) or control_at(global_pos) != "":
		return null
	var w: Vector2 = (local - f[2]) / float(f[0]) + (f[1] as Vector2)
	if w.x < MapData.xmin or w.x > MapData.xmax or w.y < MapData.zmin or w.y > MapData.zmax:
		return null
	return w

func row_at(global_pos: Vector2) -> int:
	var lp := global_pos - global_position
	for i in range(_row_rects.size()):
		if (_row_rects[i] as Rect2).has_point(lp):
			return i + _row_first
	return -1

func control_at(global_pos: Vector2) -> String:
	return plan.control_at(global_pos - global_position) if plan != null else ""

func tab_at(global_pos: Vector2) -> int:
	var lp := global_pos - global_position
	for i in range(_tab_rects.size()):
		if (_tab_rects[i] as Rect2).has_point(lp):
			return i
	return -1

func giver_at(global_pos: Vector2) -> String:
	var lp := global_pos - global_position
	if full and (not _frame()[3].has_point(lp) or control_at(global_pos) != ""):
		return ""
	var best := ""
	var best_d := INF
	for g in _giver_hits:                        # (the nearest face: at the whole town's zoom they overlap)
		var d: float = lp.distance_to(g[0] as Vector2)
		if d <= float(g[1]) and d < best_d:
			best_d = d
			best = String(g[2])
	return best

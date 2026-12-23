extends Node
## The letters of the signs share their sheets (Optimización, 23 Dec 2026, approved by the user). Godot keeps, for each
## font at each size and each outline, sheets of its own: over 64 px one is 1024 x 1024, 2 MB in memory and 2 more on the
## card, even for four letters. With some 1480 signs, nearly each with its own size, that was 236 MB and as much again
## (PC, the phone's settings). Here, on phones, each fixed sign is given one of a few sizes as it comes in, its pixel
## made larger or smaller by as much: it measures the same in the street. Equal system fonts made by different places
## become one font.
## - Before anything is drawn: Label3D makes its letters at the end of the frame, so game.gd's _board_frame calls
##   arrange() after each step of the loading; later, in play, _process does.
## - Left alone: letters that turn to you (names, what people say) and the places that change their letters' size as
##   you play (KEEP).
## --letras-juntas: on a PC too. --letras-sueltas: as before, everywhere.

const SIZES := [32, 64, 128]
const DENSE := 180.0              # pixels a metre of letter is worth: what a phone shows of it from 3 m (540 lines, 55 degrees)
const SLACK := 1.15               # (a size this much short is good enough: the next one up is four times the sheet)
const KEEP := ["vallas_juan_carlos.gd", "pancarta.gd", "maquinas_bar.gd", "npc.gd"]

static var _me = null
static var arranged := 0
var _new: Array = []              # instance ids of the letters come in since the last arrange()
var _fonts := {}                  # what a font is -> the first one of its kind

static func wanted() -> bool:
	var args := OS.get_cmdline_user_args()
	return not args.has("--letras-sueltas") and (OS.has_feature("mobile") or args.has("--letras-juntas"))

static func start(g: Node) -> void:
	if not wanted() or (_me != null and is_instance_valid(_me)):
		return
	_me = new()
	_me.name = "Letras"
	_me.process_priority = 1000
	_me.process_mode = Node.PROCESS_MODE_ALWAYS
	g.get_tree().node_added.connect(_me._came)
	g.add_child(_me)

static func arrange() -> void:
	if _me != null and is_instance_valid(_me):
		_me._arrange()

func _came(n: Node) -> void:
	if n is Label3D:
		_new.append(n.get_instance_id())

func _process(_dt: float) -> void:
	if not _new.is_empty():
		_arrange()

func _arrange() -> void:
	for id in _new:
		var l = instance_from_id(id)
		if l is Label3D and not l.has_meta("letras"):
			_one(l)
	_new.clear()

func _one(l: Label3D) -> void:
	if l.billboard != BaseMaterial3D.BILLBOARD_DISABLED or l.fixed_size or l.has_meta("pc_ancho"):      # (pc_ancho: pancarta.gd fits it to its cloth later on)
		return
	var p: Node = l
	while p != null and p.get_script() == null:
		p = p.get_parent()
	if p != null and p.get_script().resource_path.get_file() in KEEP:
		return
	l.set_meta("letras", l.font_size)
	if l.font != null:
		l.font = _shared(l.font)
	var old := l.font_size
	var tall := old * l.pixel_size * absf(l.global_transform.basis.get_scale().y if l.is_inside_tree() else l.scale.y)
	var need := minf(float(old), tall * DENSE)
	var to: int = SIZES[-1]
	for s in SIZES:
		if s * SLACK >= need:
			to = s
			break
	var k := float(to) / float(old)
	if to != old:
		l.font_size = to
		l.pixel_size /= k
		l.width *= k
		l.offset *= k
		l.line_spacing *= k
	if l.outline_size > 0:                       # (even widths only: each width is a sheet of its own)
		l.outline_size = maxi(2, roundi(l.outline_size * k / 2.0) * 2)
	arranged += 1

func _shared(f: Font) -> Font:
	var key := _kind(f)
	if key == "":
		return f
	if not _fonts.has(key):
		_fonts[key] = f
	return _fonts[key]

## what a font is, in words ("" = its own kind, left as it is)
func _kind(f: Font) -> String:
	if f is SystemFont:
		return "s|%s|%d|%d|%s|%d|%s|%s|%s" % [",".join(f.font_names), f.font_weight, f.font_stretch, f.font_italic, f.antialiasing,
			f.generate_mipmaps, f.multichannel_signed_distance_field, str(f.fallbacks)]
	if f is FontVariation:
		var b := _kind(f.base_font) if f.base_font != null else "none"
		if b == "":
			b = str(f.base_font.get_instance_id())
		return "v|%s|%s|%s|%s|%s|%d|%d|%d|%d|%s" % [b, f.variation_embolden, f.variation_transform, f.variation_opentype, f.opentype_features,
			f.spacing_glyph, f.spacing_space, f.spacing_top, f.spacing_bottom, str(f.fallbacks)]
	return ""

extends RefCounted
## Screen print for Edmundo's old band shirt. The player's artwork faces
## forward at u=.25. The back is hand lettered so it needs no installed font.
const Parts = preload("res://scripts/parts.gd")
const LETTERS := {
	"A":"M0 60L8 0H25L32 60H20L19 47H12L10 60ZM13 36H18L16 12Z",
	"C":"M32 22H19V12H13V48H19V37H32V53L25 60H7L0 53V7L7 0H25L32 7Z",
	"D":"M1 0H23L32 9V51L23 60H1ZM13 11V49H19V11Z",
	"E":"M1 0H31V12H14V24H28V35H14V48H31V60H1Z",
	"H":"M0 0H12V23H20V0H32V60H20V36H12V60H0Z",
	"I":"M1 0H15V60H1Z",
	"L":"M1 0H14V47H31V60H1Z",
	"M":"M0 60V0H13L19 26L26 0H39V60H28V28L22 51H16L11 28V60Z",
	"N":"M0 60V0H12L21 30V0H32V60H21L11 29V60Z",
	"O":"M7 0H25L32 7V53L25 60H7L0 53V7ZM13 12V48H19V12Z",
	"P":"M0 0H25L32 7V31L25 39H13V60H0ZM13 11V28H20V11Z",
	"R":"M0 0H25L32 7V29L26 35L33 60H20L14 38H12V60H0ZM12 11V27H20V11Z",
	"S":"M32 18H20V11H12V21L32 32V53L25 60H7L0 53V40H12V49H20V39L0 27V7L7 0H25L32 7Z",
	"T":"M0 0H32V13H22V60H10V13H0Z",
	"W":"M0 0H11L14 33L19 8H25L30 33L32 0H43L37 60H26L22 36L17 60H6Z",
	"Y":"M0 0H13L17 21L21 0H34L23 36V60H10V36Z",
	",":"M0 47H13V58L5 69H0L4 60H0Z",
}

static func _line(text: String, y: int, width: int, height: int, tilt: int, ink: String) -> String:
	var pen := 0
	var letters := ""
	for ch in text:
		if ch!=" ":
			letters += '<path transform="translate(%d 0)" d="%s"/>' % [pen, LETTERS[ch]]
		pen += int({"I":16," ":12,"M":39,"W":43,",":13}.get(ch,32))+5
	return '<g transform="translate(1152 %d) rotate(%d) translate(%d 0) scale(%f %f)" fill="#%s" fill-rule="evenodd">%s</g>' % [
		y, tilt, -width/2, float(width)/(pen-5), float(height)/60.0, ink, letters]

static var _cloth: StandardMaterial3D
static var _cuts := {}

static func dress(c, source: ArrayMesh) -> void:
	if not _cloth:
		_cloth = fabric()
	var tucked: bool = c.look.get("bottom",0)>0
	var key := [c.physique,c._girth,tucked]
	if not _cuts.has(key):
		# The build and waistband change how much printing space there is.
		# Adjust the UVs, keeping the underlying cut and its fit unchanged.
		var arrays := source.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for i in uv.size():
			var y := points[i].y
			var radius: float = c._r(y)
			if c.physique!="":
				radius = c.Silhouette.mount(c.physique,Vector3(radius,y,0)).x
			var stretch := maxf(1.0,lerpf(1.0,radius/0.38,0.78))
			var centre := 0.25 if uv[i].x<0.5 else 0.75
			var dx := (uv[i].x-centre)*stretch
			if tucked:
				dx *= 1.25
				uv[i].y = minf(1.0,uv[i].y*1.49)
			# Leave the side seams and the small red tag at their original width.
			if absf(uv[i].x-centre)<0.20:
				uv[i].x = centre+clampf(dx,-0.19,0.19)
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		_cuts[key] = mesh
	var shirt: MeshInstance3D = c._put_shell(_cuts[key],_cloth)
	shirt.rotation.y = PI/2.0 # seam under the arm
	shirt.scale = Vector3(c._girth,1,c._girth)

static func fabric() -> StandardMaterial3D:
	var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="480">
<rect width="1536" height="480" fill="#000"/>
<path fill="#18171c" d="M0 0h1536v28H0zM0 448h1536v32H0zM763 28h10v420h-10zM0 28h5v420H0zM1531 28h5v420h-5z"/>
<path stroke="#302e33" stroke-width="2" d="M0 23h1536M0 454h1536M0 462h1536"/>
<path fill="#e11217" d="M932 262l40 1-13-6 398-24-17 8 38 1-18 15 13 61-28 1 12 5-411 25 15-10-25 3 6-40-7-10zM785 395h-34v41h34z"/>
<path stroke="#eee8dd" stroke-width="5" d="M758 403l20 24m-19-2 17-22"/>"""
	svg += _line("NI DIOS,",58,303,74,-4,"f8f6ec")
	svg += _line("NI AMO,",154,299,72,2,"f8f6ec")
	svg += _line("NI HIPOTECA",262,395,61,-4,"060507")
	svg += _line("EDDY WORLD",362,258,41,-5,"f8f6ec")
	svg += """<path fill="#ec1016" d="M1009 428l283-29-93 17 70-3-125 11zM995 178l-43 14 29-20-18-22zM1307 111l45-17-24 23 14 17z"/></svg>"""
	var canvas := Image.new()
	canvas.load_svg_from_string(svg)
	var logo: Image = Parts.texture("res://assets/moda/x_propiacion.png").get_image()
	if logo.is_compressed(): logo.decompress()
	logo.convert(canvas.get_format())
	if logo.get_size()!=Vector2i(430,384):
		logo.resize(430,384,Image.INTERPOLATE_BILINEAR)
	canvas.blit_rect(logo,Rect2i(Vector2i.ZERO,logo.get_size()),Vector2i(169,57))
	# A little wear on the lettering. The same specks stay put across changes of outfit.
	var rng := RandomNumberGenerator.new()
	rng.seed = 114
	for i in 1350:
		canvas.set_pixel(rng.randi_range(946,1358),rng.randi_range(55,409),Color.BLACK)
	var wash := Image.create(1536,480,false,canvas.get_format())
	wash.fill(Color(0.8,0.76,0.92,0.124))
	canvas.blend_rect(wash,Rect2i(Vector2i.ZERO,canvas.get_size()),Vector2i.ZERO)
	canvas.generate_mipmaps()
	var tee := StandardMaterial3D.new()
	tee.albedo_texture = ImageTexture.create_from_image(canvas)
	tee.roughness = 1.0
	return tee

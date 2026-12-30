extends RefCounted
## A single swatch for the paper pattern, furniture planner and cloth in the world.
const Yarn = preload("res://scripts/lana.gd")
const TILE := 40
const BORDER := 6
const GRID := Vector2i(4,5)
static var patterns := {}

static func pattern(code: int) -> Texture2D:
	if patterns.has(code): return patterns[code]
	var yarn := Yarn.colours(code)
	var palette := yarn.map(func(n): return Color.hex((int(n)<<8)|255))
	var size := GRID*TILE+Vector2i.ONE*BORDER*2
	var cloth := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	cloth.fill(palette[1])
	# Only three distinct squares. Stitch them together with a contrasting seam.
	var tiles := []
	for i in 3:
		var tile := Image.create(TILE,TILE,false,Image.FORMAT_RGBA8)
		for y in TILE:
			for x in TILE:
				var p := Vector2(x-19.5,y-19.5)
				var d := maxf(absf(p.x),absf(p.y))
				var r := p.length()
				var loop := 10.1+2.6*cos(8*p.angle())
				var ix := i
				if d>17: ix = 1
				elif d>14: ix = (i+2)%3
				elif r<4: ix = (i+2)%3
				elif r<loop: ix = (i+1)%3
				var c: Color = palette[ix]
				if d>19 or absf(r-loop)<0.6 or x%5==absi(y%5-2):
					c = c.darkened(0.23)
				elif (x+1)%5==absi(y%5-2):
					c = c.lightened(0.16)
				tile.set_pixel(x,y,c)
		tiles.append(tile)
	for y in GRID.y:
		for x in GRID.x:
			cloth.blit_rect(tiles[(x+2*y)%3],Rect2i(0,0,TILE,TILE),Vector2i(x,y)*TILE+Vector2i.ONE*BORDER)
	for i in range(0,size.x,5):
		for y in [0,size.y-5]:
			cloth.fill_rect(Rect2i(i,y,3,5),palette[2])
	for i in range(0,size.y,5):
		for x in [0,size.x-5]:
			cloth.fill_rect(Rect2i(x,i,5,3),palette[2])
	cloth.generate_mipmaps()
	if patterns.size()>=12: patterns.erase(patterns.keys()[0])
	patterns[code] = ImageTexture.create_from_image(cloth)
	return patterns[code]

## Follow the bevels of the backrest. Same fabric, folded flat when stored off the sofa.
static func cloth(code: int,chair: String) -> MeshInstance3D:
	var spread := not chair.is_empty()
	var wing := chair=="sillon_eufrasia"
	var width := 0.60 if spread else 0.43
	# (depth, height) pairs in the seat's local space, front edge first.
	var profile := [Vector2(-0.174,0.077),Vector2(0.174,0.077)]
	if wing:
		profile = [Vector2(0.20,0.666),Vector2(0.231,1.235),Vector2(0.266,1.309),
			Vector2(0.421,1.31),Vector2(0.472,1.264),Vector2(0.466,1.095)]
	elif chair in ["sofa_casa","butaca_casa"]:
		var height := 0.92 if chair=="sofa_casa" else 0.90
		var deep := 0.45 if chair=="sofa_casa" else 0.40
		profile = [Vector2(0.179,height-0.36),Vector2(0.179,height),Vector2(0.2,height+0.013),
			Vector2(deep,height+0.013),Vector2(deep+0.019,height),Vector2(deep+0.019,height-0.20)]
	elif chair=="mecedora":
		profile = [Vector2(0.048,0.687),Vector2(0.164,1.27),Vector2(0.226,1.36),
			Vector2(0.36,1.384),Vector2(0.441,1.363),Vector2(0.441,1.224)]
	elif chair=="pales":
		profile = [Vector2(0.038,0.629),Vector2(0.101,1.054),Vector2(0.14,1.11),
			Vector2(0.278,1.126),Vector2(0.393,0.998),Vector2(0.396,0.827)]
	elif chair=="damasco":
		# Heights relative to the curved back of the chaise.
		profile = [Vector2(0.205,-0.36),Vector2(0.205,0.01),Vector2(0.25,0.047),
			Vector2(0.424,0.047),Vector2(0.472,0.013),Vector2(0.472,-0.24)]
	elif spread:
		profile = [Vector2(0.143,0.615),Vector2(0.21,1.069),Vector2(0.247,1.127),
			Vector2(0.398,1.145),Vector2(0.474,1.088),Vector2(0.471,0.898)]
	var lengths := [0.0]
	for k in range(1,profile.size()):
		lengths.append(lengths.back()+profile[k].distance_to(profile[k-1]))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(1,profile.size()):
		for x in 16:
			for step in [0,1,2,2,1,3]:
				var u := float(x+(step%2))/16
				var row: int = k-1+step/2
				var yz: Vector2 = profile[row]
				var v: float = 1.0-float(lengths[row])/lengths.back()
				var wave := sin(5*PI*u)
				var offset := (u-0.5)*width
				if chair=="damasco":
					offset += 0.19
					yz.y += 0.673+0.51*smoothstep(-0.74,0.76,offset)
				st.set_uv(Vector2(u,v if spread else 0.65+0.35*v))
				st.add_vertex(Vector3(offset,yz.y+0.004*wave,yz.x-0.008*wave))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = pattern(code)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

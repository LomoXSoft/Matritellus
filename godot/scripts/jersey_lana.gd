extends RefCounted
## Seamless jacquard. One texel grid cell per loop, with a folded rib at
## the bottom, two borders of contrast yarn and a band of eight diamonds.
const Parts = preload("res://scripts/parts.gd")
static var cache := {}

static func fabric(base: int, edge: int, accent: int) -> StandardMaterial3D:
	if edge<0: edge = 0xfff0cc
	if accent<0: accent = 0xb64733
	var key := Vector3i(base,edge,accent)
	if cache.has(key): return cache[key]
	var img := Image.create(256,96,false,Image.FORMAT_RGBA8)
	var colours := [Parts.col(base), Parts.col(edge), Parts.col(accent)]
	for y in 96:
		var row := y/4
		for x in 256:
			var col := x/4
			var idx := 0
			if row<2 or row>=21 or row in [5,15]:
				idx = 1
			elif row in [3,17]:
				idx = 2 if col%2 else 0
			elif row>=7 and row<=13:
				var count := absi((col+4)%8-4)+absi(row-10)
				idx = 1 if count==3 else (2 if count<=1 or count==5 else 0)
			var thread: Color = colours[idx]
			var ridge := absi(2*(x%4)-3)
			var shade := (0.85 if ridge==3 else 1.0) if row>=21 else (0.8 if y%4==ridge else 1.0)
			img.set_pixel(x,y,thread.darkened(1.0-shade))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.roughness = 1.0
	if cache.size()>=12: cache.erase(cache.keys()[0])
	cache[key] = mat
	return mat

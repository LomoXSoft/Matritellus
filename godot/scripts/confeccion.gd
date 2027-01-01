extends RefCounted
## Fitted outer layers for the cone-shaped characters. All cuts follow the wearer's build.
const Parts = preload("res://scripts/parts.gd")
const CREAM := 0xfff3d9
const INK := 0x202235
const GOLD := 0xe7b54a
const MANCHEGA := 103
## Tops made after the jumpsuit go above it: saved wardrobes store positions.
const JERSEY_HOMBRO := 104
const SOBRECAMISA := 105
const CHIKI := 106
const ULTIMA := CHIKI
const GANCHILLO := 111 # 107 to 110 belong to the tennis outfits
const X_PROPIACION := 114 # Ángelus's vest and raincoat are 112 and 113.
const WASHED_BLACK := 0x19181d
const DENIM := 0x396692
const TEE := 0xf3f1ea
const BLACK_WOOL := 0x19191e
const PRINTS := [31,32,33,34,35,36,37,38,42,47,49,50,51,52,54,55,56,57,61,62,65,68,70,71,72,73,74,75,76,79,80,81,82,83,84,85,86,87,88,89,90]
const DRESSES := [61,65,68,74,87]
const COATS := [34,38,48,63,66,84]
const JACKETS := [37,43,44,45,46,47,53,55,57,58,62,64,67,72,73,75,76,77,78,82,86]
static var cuts := {}
static var prints := {}

static func pad(k: int) -> float:
	if k == X_PROPIACION: return 0.032
	if k in COATS or k in [58,GANCHILLO]:
		return 0.075
	if k in JACKETS or k >= 91 or k in DRESSES:
		return 0.055
	return 0.032

## One continuous UV seam down the back. The lower edge turns in to meet the body.
static func cut(k: int, lift: float) -> ArrayMesh:
	var key := Vector2i(k, roundi(lift*1000))
	if cuts.has(key):
		return cuts[key]
	var skirt := k in DRESSES or k in [-5,-6,-7]
	var low := k < 0
	var hem := 0.24
	if skirt or k in COATS:
		hem = 0.16 if k in [68,87] else 0.21
	elif k == MANCHEGA:
		hem = 0.175
	elif k == 69:
		hem = 0.56
	elif k == 70:
		hem = 0.205
	# Separate skirts start under the belt, with the pleats below its edge.
	var high := (0.452 if skirt else 0.48) if low else 0.995
	var cols := 48 if skirt or k == MANCHEGA else 24
	var rows := 12 if k in [58,MANCHEGA,X_PROPIACION] else 4
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(-1,rows+2):
		var t := clampf(float(j)/rows,0,1)
		var y := lerpf(hem,high,t)
		for i in range(cols+1):
			var u := float(i)/cols
			var a := (u if k==CHIKI else u-0.5)*TAU # jacket seam under the buttons
			var flare := 0.0
			if skirt and not (low and j==rows):
				flare = pow(maxf(0,(0.6-y)/0.42),1.6)*(0.145 if k == 68 else 0.08)
				if k in [68,87,-5]:
					flare += 0.024*(i%2)*(1.0-t)
			if k == 58:
				flare += 0.029*(j%2)
			if k == 70:
				flare += 0.026*(1.0-t)
			var radius := 0.44-(y-0.245)*0.18667
			if j >= 0 and j <= rows:
				radius += lift+flare
			else:
				radius -= 0.035
			st.set_uv(Vector2(u,1.0-t))
			st.set_normal(Vector3(sin(a),0.19+flare,cos(a)).normalized())
			var point := Vector3(sin(a)*radius,y,cos(a)*radius)
			if k == MANCHEGA and j <= 1:
				# Two rounded trouser hems, joined under the body. Keep the same UVs
				# across the fold so the stripes meet on both sides of the inseam.
				var fold := pow(absf(cos(a)),24.0)
				if j == 1:
					point.z *= 1.0-0.045*fold
				else:
					point.x *= 0.88
					point.z *= 0.82-0.45*fold
					point.y += 0.066*fold
			st.add_vertex(point)
			if i > 0 and j >= 0:
				var p := (j+1)*(cols+1)+i
				for v in [p-cols-2,p-1,p,p-cols-2,p,p-cols-1]:
					st.add_index(v)
	cuts[key] = st.commit()
	return cuts[key]

# One repeat of the woven bands. The two rows of interlocking gold lozenges
# run all the way around the torso, with an integer number of repeats at the seam.
static func manchega() -> StandardMaterial3D:
	if prints.has(MANCHEGA):
		return prints[MANCHEGA]
	var img := Image.create(64,256,false,Image.FORMAT_RGBA8)
	img.fill(Parts.col(BLACK_WOOL))
	# Mirror the coloured bands around the two woven gold borders.
	for stripe in [[5,3,0xecc34c],[15,23,0x195bb0],[38,23,0x009d73],
			[61,23,0xd20938],[84,6,0xfffcf0],[95,2,0xf5d569],
			[118,2,0xf5d569],[125,3,0xfffcf0]]:
		for y in [stripe[0],256-stripe[0]-stripe[1]]:
			img.fill_rect(Rect2i(0,y,64,stripe[1]),Parts.col(stripe[2]))
	var thread := Color("ffdb58")
	for centre in [107,148]:
		for x in 64:
			for y in range(-9,10):
				var dx := absf(fposmod(x+8,16)-8)
				if absf(dx+absf(y)-7.5)<2.6 or dx+absf(y)<2:
					img.set_pixel(x,centre+y,thread)
	# Fine alternating warp and weft soften into the ground colour at gameplay distance.
	for y in 256:
		for x in 64:
			if (x+y)%4==0:
				img.set_pixel(x,y,img.get_pixel(x,y).darkened(0.11))
	img.generate_mipmaps()
	var fabric := StandardMaterial3D.new()
	fabric.albedo_texture = ImageTexture.create_from_image(img)
	fabric.uv1_scale = Vector3(8,1,1)
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	fabric.roughness = 1.0
	prints[MANCHEGA] = fabric
	return fabric

static func cloth(c, k: int, colour: int, lift: float) -> void:
	var scale3 := Vector3(c._girth,1,c._girth)
	if k==CHIKI:
		if not prints.has(k):
			prints[k] = preload("res://scripts/cazadora_chiki.gd").fabric()
		c._put_shell(cut(k,lift),prints[k]).scale = scale3
		return
	c._put_shell(cut(k,lift),manchega() if k==MANCHEGA else Parts.mat(colour)).scale = scale3
	if k not in PRINTS:
		return
	if not prints.has(k):
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = Parts.texture("res://assets/moda/tejido_%d.png" % k)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.4
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = 0.96
		prints[k] = mat
	c._put_shell(cut(k,lift+0.002),prints[k]).scale = scale3

static func pocket(c, a: float, y: float, colour: int, trim: int, lift: float) -> void:
	c._strip(colour,a,y-0.06,y+0.056,0.135*c._girth,lift,0.019)
	c._strip(trim,a,y+0.031,y+0.062,0.14*c._girth,lift+0.008,0.016)
	c._dot(GOLD,a,y+0.04,0.013,0.5,lift+0.034)

# Costumes with fixed fabric also override the shirt colour on the sleeves.
static func fabric_colour(k: int,colour: int) -> int:
	match k:
		98: return 0xffc124
		99: return 0x222134
		X_PROPIACION: return WASHED_BLACK
		CHIKI: return DENIM
		MANCHEGA: return BLACK_WOOL
	return colour

static func top(c, k: int, colour: int, skin: int) -> void:
	var g: float = c._girth
	if k == X_PROPIACION:
		preload("res://scripts/camiseta_edmundo.gd").dress(c,cut(k,0.012))
		return
	var dark: int = c._mix(colour,INK,0.48)
	var light: int = c._mix(colour,CREAM,0.4)
	var trim := INK if Parts.col(colour).get_luminance() > 0.58 else CREAM
	var pad0 := pad(k)-0.02
	var lift: float = (pad0+0.009)*g
	if k == 58:
		lift += 0.029*g
	if k in [38,66]:
		trim = 0xf2dab1
	if k == 69:
		c._band(skin,0.5,0.16,0.003)
		c._band(INK,0.335,0.19,0.006)
	if k == GANCHILLO:
		var edge := int(c.look.get("shirt2",-1))
		if edge<0: edge = 0xfff0cc
		var wool := preload("res://scripts/jersey_lana.gd").fabric(colour,edge,c.look.get("shirt3",-1))
		c._put_shell(cut(k,pad0),wool).scale = Vector3(g,1,g)
		c._band(edge,0.92,0.072,0.073*g)
		return
	colour = fabric_colour(k,colour)
	cloth(c,k,colour,pad0)
	if k>=97:
		_special(c,k,colour,lift)
		return
	if k in [33,34,36,39,41,44,46,47,48,54,60,62,63,64,67,72,76,77,78,80,84,86]:
		for side in [-1,1]:
			var lapel := k in [47,62,63,64,67,77,78]
			var y := 0.812 if lapel else 0.91
			var m = c._acc("box",INK if k in [67,78] else light, Vector3(side*0.105*g,y,c._r(y)+lift-0.008),Vector3(0.113*g,0.29 if lapel else 0.126,0.038))
			m.rotation = Vector3(-c._slope(),side*0.19,-side*0.48)
		if k not in [44,54,76,77,78,80]:
			var stop := 0.72 if k in [39,80] else 0.36
			c._strip(dark,0,stop,0.99,0.043*g,lift)
			for j in range(5):
				var by := 0.88-j*0.118
				if by >= stop:
					c._dot(trim,0,by,0.017,0.55,lift+0.014)
	if k in [35,37,44,45,52,53,55,57,58,75,76,77,78]:
		c._band(dark,0.942,0.094,pad0+0.022)
		c._strip(INK,0,0.26,0.968,0.036*g,lift)
		c._strip(0xe4ddca,0,0.26,0.968,0.009*g,lift+0.005)
		c._strip(GOLD,0,0.799,0.87,0.024*g,lift+0.018)
	if k == 39 and c.look.has("tennis_trim"):
		c._band(c.look.tennis_trim,0.627,0.041,pad0+0.006)
		c._band(c.look.tennis_trim,0.576,0.014,pad0+0.006)
	if k in [40,41,44,50,60]:
		pocket(c,-0.51,0.71,light,dark,lift)
	if k in [41,46]:
		for side in [-1,1]:
			c._strip(GOLD,side*0.83,0.28,0.97,0.009*g,lift)
	if k in [43,46,76,82]:
		for side in [-1,1]:
			pocket(c,side*0.55,0.724,dark,light,lift)
			pocket(c,side*0.73,0.46,light,dark,lift)
			if k in [43,82]:
				pocket(c,side*0.295,0.46,light,dark,lift)
	if k in [34,38,48,63,66,84]:
		c._band(trim,0.928,0.118,0.08)
		for side in [-1,1]:
			pocket(c,side*0.56,0.45,dark,light,lift)
			if k in [38,66]:
				for i in 5:
					c._dot(trim,side*(0.14+i*0.158),0.83+i*0.017,0.069,0.53,lift+0.018)
			if k == 84:
				for i in 3:
					c._dot([0xfac121,0xd94754,0x27adb0][i],side*(0.46+i*0.1),0.542,0.025,0.52,lift+0.035)
		if k == 48:
			for y in [0.78,0.62,0.46]:
				c._strip(0xd29951,0,y-0.018,y+0.018,0.195*g,lift+0.022)
	if k in [34,44,61,63,65,68,74,84,86,87,88]:
		c._band(0xb22d38 if k in [86,87,88] else trim,0.576,0.079,pad0+0.015)
		c._dot(GOLD,0,0.576,0.038,0.49,lift+0.016)
	if k in [59,68,87]:
		for j in 17:
			c._dot(CREAM,j*TAU/17,0.863+0.025*cos(j*TAU/17),0.072,0.4,lift)
		if k == 59:
			for j in 5:
				c._dot(light,0,0.8-0.071*j,0.059,0.52,lift+0.01)
	if k in [43,47,62,64,67,72,77,78,82,86]:
		c._strip(CREAM,0,0.59 if k != 72 else 0.28,0.99,0.144*g,lift+0.004)
		if k in [64,67,86]:
			for side in [-1,1]:
				c._dot(INK,side*0.14,0.85,0.058,0.45,lift+0.038)
			c._dot(GOLD,0,0.85,0.035,0.55,lift+0.049)
		if k == 64:
			c._strip(dark,0,0.39,0.74,0.154*g,lift+0.023)
			for j in 3:
				c._dot(GOLD,0,0.45+j*0.107,0.017,0.6,lift+0.043)
	if k in [49,51,89]:
		for side in [-1,1]:
			c._strip(skin,side*1.35,0.68,0.986,0.205*g,lift)
			c._strip(trim,side*0.88,0.68,0.986,0.04*g,lift)
	if k in [53,73] or k >= 91:
		c._acc("ball",dark,Vector3(0,0.815,-c._r(0.84)),Vector3(0.32*g,0.155,0.138*g))
		for side in [-1,1]:
			c._strip(CREAM,side*0.26,0.775,0.98,0.018,lift+0.012)
		if k >= 91:
			c._pena_print(k-91, pad0*g+0.016)
	if k == 78:
		for side in [-1,1]:
			for j in 6:
				c._dot(0xc9cede,side*(0.45+j*0.04),0.59+0.05*j,0.018,0.7,lift+0.015)
	if k in [42,49,51,56,69,70,71,73,75,90] or k >= 91:
		c._band(trim,0.954,0.049,pad0+0.01)
		c._band(dark,0.575 if k==69 else 0.275,0.048,pad0+0.012)
	if k == 90:
		for i in 14:
			var bulb = c._acc("ball",[0xff4343,0x33d986,0xffd051][i%3],Vector3(sin(i*TAU/14),0,cos(i*TAU/14))*(c._r(0.6)+lift)+Vector3.UP*0.6,Vector3.ONE*0.031)
			var mat: StandardMaterial3D = bulb.material_override.duplicate()
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			bulb.material_override = mat

static func _special(c, k: int, colour: int, lift: float) -> void:
	var g: float = c._girth
	match k:
		97:
			for i in 17:
				c._dot(CREAM,TAU*i/17,0.895,0.077,0.65,lift+0.006)
			for s in [-1,1]:
				c._dot(0x24bba2,0.245*s,0.815,0.086,0.58,lift+0.045)
			for j in 4:
				c._dot([0xe72e42,0xffcf1b,0x24bba2,0xff639d][j],0,0.814-0.155*j,0.056,0.84,lift+0.049)
			for j in 16:
				c._dot(GOLD if j%2==0 else CREAM,0.64+j*0.32,0.42+(j%3)*0.141,0.037,0.45,lift)
		98:
			for j in 4:
				c._band(INK,0.32+j*0.19,0.093,lift/g+0.008)
			for s in [-1,1]:
				var wing = c._acc("ball",0xbce8ec,Vector3(s*0.314*g,0.715,-0.362*g),Vector3(0.221*g,0.266,0.06))
				wing.rotation.z = -s*0.62
		99:
			for j in 8:
				c._strip(CREAM,0,0.324+j*0.077,0.379+j*0.077,0.059,lift)
			for s in [-1,1]:
				for j in 5:
					for h in 5:
						c._dot(CREAM,s*(0.14+h*0.158),0.864-j*0.084-0.005*h*h,0.038,0.48,lift+0.009)
		100,101:
			for j in 22:
				var a := j*2.4
				var y := 0.30+fmod(j*0.237,0.56)
				var star_col := GOLD if k==100 else CREAM
				for turn in [0.0,PI/2]:
					var radius: float = c._r(y)+lift
					var ray = c._acc("box",star_col,Vector3(sin(a)*radius,y,cos(a)*radius),Vector3(0.017,0.086,0.013))
					ray.rotation = Vector3(-c._slope(),a,turn)
			c._band(GOLD if k==100 else CREAM,0.933,0.06,lift/g+0.011)
			if k == 100:
				c._band(INK,0.514,0.076,lift/g+0.012)
				c._dot(GOLD,0,0.514,0.052,0.55,lift+0.017)
			else:
				c._strip(CREAM,0,0.255,0.921,0.03,lift)
				pocket(c,-0.48,0.7,colour,CREAM,lift)
		MANCHEGA:
			# Short zip above the pattern, with a brass pull. No placket through the border.
			c._strip(BLACK_WOOL,0,0.807,0.976,0.036*g,lift,0.012)
			c._strip(GOLD,0,0.84,0.932,0.010*g,lift+0.008,0.006)
			c._dot(GOLD,0,0.824,0.019,0.55,lift+0.013)
			for a in [0.0,PI]:
				c._strip(BLACK_WOOL,a,0.254,0.386,0.018*g,lift-0.006,0.009)
		102:
			for s in [-1,1]:
				pocket(c,s*0.58,0.415,colour,CREAM,lift)
				var lapel = c._acc("box",CREAM,Vector3(s*0.105*g,0.78,c._r(0.78)+lift),Vector3(0.083*g,0.427,0.044))
				lapel.rotation = Vector3(-c._slope(),s*0.17,-s*0.46)
			c._band(CREAM,0.584,0.067,lift/g+0.005)
			c._strip(CREAM,0.21,0.33,0.61,0.049,lift+0.016)
			c._dot(CREAM,0.19,0.58,0.055,0.9,lift+0.016)
		CHIKI:
			var hem := 0.495 if int(c.look.get("bottom",0))>0 else 0.257
			c._band(0x234161,0.96,0.065,lift/g)
			c._strip(0x23486f,0,hem,0.973,0.058*g,lift,0.014)
			for s in [-1,1]:
				var a: float = s*0.24
				var r: float = c._r(0.9)+lift
				var fold = c._acc("box",0x709ac1,Vector3(sin(a)*r,0.899,cos(a)*r),Vector3(0.119*g,0.138,0.032))
				fold.rotation = Vector3(-c._slope(),a,-s*0.61)
			for i in 6:
				var y := 0.891-0.118*i
				if y>hem: c._dot(0xffcb76,0,y,0.017,0.55,lift+0.009)
		JERSEY_HOMBRO:
			# Round neck and hem in rib, three brass buttons along each shoulder.
			var rib: int = c._mix(colour,CREAM,0.16) if Parts.col(colour).get_luminance() < 0.3 else c._mix(colour,INK,0.2)
			c._band(rib,0.962,0.056,lift/g+0.008)
			c._band(rib,0.272,0.05,lift/g+0.008)
			# Not under a neckerchief (the fiestas' or the pena's): its roll lies on the shoulder seam and the buttons' tips came through it.
			if int(c.look.get("pendant",0)) != 5 and int(c.look.get("panuelo",0)) != 1:
				for s in [-1,1]:
					for j in 3:
						c._dot(GOLD,s*(0.36+j*0.17),0.925-j*0.02,0.024,0.6,lift+0.014)
		SOBRECAMISA:
			# Plain overshirt worn open over a white T-shirt. Buttons on the wearer's left front.
			var edge: int = c._mix(colour,INK,0.4)
			var fold: int = c._mix(colour,CREAM,0.16)
			var button: int = c._mix(colour,CREAM,0.5)
			# Over trousers or a skirt the fronts stop at the waistband.
			var low := 0.495 if int(c.look.get("bottom",0)) > 0 else 0.262
			# Everything lies close to the cloth, so a chain, a medal or pearls stay on top of it.
			var base: float = lift-0.009*g
			# The collar stand shows at the sides and the back; the T-shirt and the points hide it in front.
			c._band(fold,0.966,0.05,base/g+0.004)
			# The T-shirt front in five narrow strips that follow the curve of the body.
			for i in range(-2,3):
				c._strip(TEE,i*0.108,low,0.99,0.056*g,base+0.006,0.008)
			for s in [-1,1]:
				c._strip(edge,s*0.29,low,0.93,0.034*g,base+0.009,0.01)
				var a: float = s*0.43
				var radius: float = c._r(0.9)+lift
				var point = c._acc("box",fold,Vector3(sin(a)*radius,0.9,cos(a)*radius),Vector3(0.105*g,0.135,0.036))
				point.rotation = Vector3(-c._slope(),a,-s*0.42)
				c._strip(edge,s*0.66,0.715,0.737,0.118*g,lift+0.004,0.014)
				c._dot(button,s*0.66,0.7,0.014,0.55,lift+0.012)
			for j in 4:
				var by := 0.82-j*0.105
				if by > low+0.03:
					c._dot(button,0.29,by,0.017,0.55,lift+0.004*g+0.016)

# The waistband follows the cloth, not the room reserved for necklaces and
# other accessories. Leave the bulk of thick jackets above the belt.
static func waist(top_id: int) -> float:
	if top_id==69: return 0.0 # cropped top
	if top_id==70: return 0.028 # flared hem
	if (top_id>=31 and top_id<=ULTIMA) or top_id in [GANCHILLO,X_PROPIACION]:
		return pad(top_id)-0.02
	match top_id:
		12,13,14,28: return 0.035
		2,15,16,17,20,24,27: return 0.02
		5,11,18,19: return 0.012
	return 0.0

static func bottom(c, k: int, top_id: int, first_piece: int) -> void:
	if k <= 0 or k > 8 or top_id == MANCHEGA:
		return
	var colour: int = [0,0x345989,0x865633,0x303141,0x253147,0x76344b,0xa5303b,0x486598,0x4d5539][k]
	var seam := waist(top_id)
	c.Silhouette.tuck_since(c,first_piece,seam)
	var lift := seam+0.004
	cloth(c,-k,colour,lift)
	c._band(0x302728,0.47,0.042,lift+0.003)
	c._dot(GOLD,0,0.47,0.021,0.5,(lift+0.009)*c._girth)
	if k in [1,2,3,4,8]:
		c._strip(INK,0,0.247,0.45,0.017,lift*c._girth,0.006)
		for side in [-1,1]:
			c._strip(CREAM if k==4 else INK,side*1.38,0.248,0.45,0.025,(lift-0.001)*c._girth,0.006)
			if k == 8:
				pocket(c,side*0.82,0.35,0x656c45,0x434c31,lift*c._girth+0.008)
	elif k == 6:
		for j in 30:
			c._dot(CREAM,j*TAU/15+(j/15)*0.21,0.3 if j<15 else 0.393,0.024,0.45,(lift+(0.064 if j<15 else 0.04))*c._girth)
	elif k == 7:
		for j in 3:
			c._dot(GOLD,0,0.402-j*0.071,0.014,0.4,(lift+0.037+0.018*j)*c._girth)


static func hat(c, kind: String, col: int) -> void:
	var trim := GOLD if col != GOLD else INK
	match kind:
		"copa":
			c._add("cyl",col,Vector3(0,1.73,0),Vector3(0.58,0.043,0.56))
			c._add("cyl",col,Vector3(0,1.94,0),Vector3(0.409,0.41,0.409))
			c._add("cyl",trim,Vector3(0,1.81,0),Vector3(0.415,0.074,0.415))
		"lana":
			var threads: Array = c.look.get("hat_yarn",[])
			c._add("dome",col,Vector3(0,1.73,0),Vector3(0.47,0.315,0.47))
			c._add("cyl",c._mix(col,INK,0.32) if threads.is_empty() else threads[1],Vector3(0,1.73,0),Vector3(0.487,0.142,0.487))
			if threads.is_empty():
				c._add("ball",CREAM,Vector3(0,2.073,0),Vector3.ONE*0.098)
			else:
				c._add("cyl",threads[2],Vector3(0,1.725,0),Vector3(0.491,0.027,0.491))
				c._add("ball",threads[2],Vector3(0,2.114,0),Vector3.ONE*0.135)
				for i in 7:
					var a := i*TAU/7
					c._add("ball",threads[2],Vector3(0.084*cos(a),2.10+0.026*sin(a*3),0.084*sin(a)),Vector3.ONE*0.066)
		"pescador":
			c._add("cyl",col,Vector3(0,1.81,0),Vector3(0.454,0.285,0.454))
			for j in 4:
				var r := 0.47+0.039*j
				c._add("cyl",col,Vector3(0,1.777-j*0.035,0),Vector3(r,0.042,r))
			c._add("cyl",trim,Vector3(0,1.85,0),Vector3(0.46,0.028,0.46))
		_:
			c._add("cyl",col,Vector3(0,1.699,0),Vector3(0.494,0.114,0.494))
			c._add("cyl",CREAM,Vector3(0,1.715,0),Vector3(0.498,0.024,0.498))
			if kind == "visera":
				c._add("ball",col,Vector3(0,1.654,0.393),Vector3(0.421,0.038,0.33)).rotation.x = 0.105

static func shoe(put: Callable, k: int, col: int, skin: int, side: float) -> void:
	var trim := CREAM if Parts.col(col).get_luminance()<0.65 else INK
	var sole := INK if k in [15,18,19,20] else CREAM
	if k == 19:
		put.call("ball",skin,Vector3(0,0.03,0),Vector3(0.095,0.065,0.166)).rotation.x = 0.42
		put.call("ball",col,Vector3(0,-0.064,0.103),Vector3(0.11,0.063,0.145))
		put.call("cyl",INK,Vector3(0,-0.044,-0.117),Vector3(0.018,0.164,0.018))
		put.call("ball",col,Vector3(0,0.043,-0.092),Vector3(0.109,0.05,0.081))
		return
	var offset := 0.037 if k == 17 else 0.0
	put.call("cyl",sole,Vector3(0,-0.101+offset,0.033),Vector3(0.136,0.055+offset*2,0.216))
	put.call("ball",col,Vector3(0,-0.025+offset,0.031),Vector3(0.14,0.091,0.214))
	put.call("ball",col,Vector3(0,0.025+offset,-0.043),Vector3(0.13,0.097,0.135))
	match k:
		15,16,20:
			put.call("box",trim if k==16 else col,Vector3(0,0.058,0.111),Vector3(0.224,0.026,0.066))
			put.call("box",GOLD if k==15 else trim,Vector3(0,0.077,0.117),Vector3(0.094,0.022,0.032))
			if k == 20:
				put.call("ball",CREAM,Vector3(side*0.05,0.024,0.187),Vector3(0.043,0.014,0.023))
			if k == 16:
				for s in [-1,1]:
					put.call("ring_thin",CREAM,Vector3(0.035*s,0.09,0.09),Vector3.ONE*0.04)
		17,18:
			put.call("cyl",col,Vector3(0,0.104,-0.045),Vector3(0.132,0.226,0.148))
			put.call("cyl",trim,Vector3(0,0.076,-0.045),Vector3(0.139,0.039,0.154))
			put.call("box",GOLD,Vector3(side*0.13,0.076,0),Vector3(0.028,0.051,0.066))
		_:
			for j in 3:
				put.call("box",trim,Vector3(0,0.093-0.017*j,0.034+j*0.035),Vector3(0.149,0.014,0.015))
			for j in (3 if k==23 else 1):
				put.call("box",GOLD if k==22 else trim,Vector3(side*0.132,0,0.016-j*0.04),Vector3(0.014,0.091,0.027)).rotation.x = -0.46
			if k == 21:
				for j in 6:
					put.call("cyl",INK,Vector3(0.072 if j%2 else -0.072,-0.124,-0.087+0.11*floori(j/2.0)),Vector3(0.026,0.026,0.026))

static func frames(c, k: int) -> void:
	var rim: int = [GOLD,0x85482a,0x833047,0xe8ecf1,INK,0x14101a][k-12]
	var y := 1.343 if k == 12 else 1.421
	c._acc("box",rim,Vector3(0,y,0.548),Vector3(0.142,0.024,0.021))
	for side in [-1,1]:
		var x: float = 0.18*side
		var r := 0.169 if k>=15 else 0.135
		var h := 0.073 if k == 12 else (0.117 if k == 16 else r)
		var rot: float = 0.27*side if k == 14 else 0.0
		var ring = c._acc("ring_thin" if k==12 else "ring",rim,Vector3(x,y,0.547),Vector3(r,r,h))
		ring.rotation = Vector3(PI/2,0,rot)
		c._acc("box",rim,Vector3(side*0.422,y,0.28),Vector3(0.033,0.032,0.57)).rotation.y = -side*0.355
		if k >= 15:
			c._acc("ball",[0x3086c2,0x3e5368,0x261d37][k-15],Vector3(x,y,0.55),Vector3(r,h,0.035))
			c._acc("box",0xbde5f2,Vector3(x-0.052,y+0.039,0.585),Vector3(0.022,0.095,0.007)).rotation.z = -0.52
		if k in [14,16]:
			c._acc("box",rim,Vector3(x,y+0.098,0.556),Vector3(0.355,0.047,0.029)).rotation.z = rot

static func ears(c, k: int) -> void:
	for s in [-1,1]:
		var p := Vector3(s*0.515,1.262,0.045)
		if k == 10:
			c._acc("ring",INK,p,Vector3.ONE*0.066).rotation.x = PI/2
			continue
		c._acc("ball",GOLD,p,Vector3.ONE*0.025)
		for j in 2:
			if k == 11:
				c._acc("box",GOLD,p+Vector3(s*j*0.026,-0.05-0.071*j,0),Vector3(0.033,0.103,0.026)).rotation.z = s*0.48
			elif k == 12:
				if c.physique==c.Silhouette.TERNESCO:
					# Let the pair hang diagonally away from the cheek.
					var drop := Vector3(s*(0.055 if j else -0.015),-0.105,-0.025 if j else 0.025)
					var stem = c._acc("box",0x397547,p+drop*0.5,Vector3(0.012,drop.length(),0.014))
					stem.quaternion = Quaternion(Vector3.DOWN,drop.normalized())
					c._acc("ball",0xc42e47,p+drop,Vector3.ONE*0.043)
				else:
					c._acc("box",0x397547,p+Vector3(0,-0.046,0),Vector3(0.012,0.109,0.014)).rotation.z = 0.55 if j else -0.55
					c._acc("ball",0xc42e47,p+Vector3(0.042 if j else -0.042,-0.105,0),Vector3.ONE*0.043)
			else:
				c._acc("ball",0x86dbed,p+Vector3(0,-0.06-0.083*j,0),Vector3(0.034,0.055,0.034))

static func neckwear(c, k: int) -> void:
	var pad: float = c._neck_pad(int(c.look.get("top",0)),true)*c._girth+0.018
	if k==19:
		# Both fringed ends follow the slope of the outer garment.
		var yarn: Array = c.look.get("scarf_yarn",[0x3b5fa8,CREAM,0xe8553d])
		var rise: float = maxf(0.059,pad/c._girth+0.025)
		c._band(yarn[0],0.911,0.16,rise)
		c._band(yarn[1],0.856,0.043,rise+0.004)
		c._band(yarn[2],0.907,0.033,rise+0.004)
		var widths := [0.09,0.043,0.043,0.111,0.043,0.043,0.056]
		for end in 2:
			var a := -0.43+0.39*end
			var lift: float = rise*c._girth+0.001-0.008*end
			var y := 0.861
			for i in widths.size():
				var h: float = widths[i]*(1.0-0.21*end)
				c._strip(yarn[i%3],a,y-h,y,0.158*c._girth,lift,0.038)
				y -= h
			for j in 5:
				c._strip(yarn[1+j%2],a+(j-2)*0.065,y-0.059+0.009*(j%2),y,0.021,lift,0.023)
	elif k in [13,14,18]:
		var y := 0.51 if k==13 else 0.427
		var a := 0.0 if k==13 else -0.64
		var col: int = {13:INK,14:0x9c5030,18:0x971c48}[k]
		if k == 13:
			c._band(INK,y,0.066,pad/c._girth)
		else:
			for j in 18:
				var t := j/17.0
				c._dot(GOLD if k==18 else col,lerpf(0.83,a,t),lerpf(0.975,y,t),0.032,0.5,pad+0.009)
		var at: Vector3 = Vector3(sin(a),0,cos(a))*(c._r(y)+pad+0.032)+Vector3.UP*y
		if c.physique!="":
			# Only the strap bends. Keep the case and zip together at its end.
			var out := Vector3(sin(a),0,cos(a))
			at = c.Silhouette.mount(c.physique,at-out*0.032)+out*0.043
		var bag = c._acc("box",col,at,Vector3(0.338,0.182,0.128))
		var zip = c._acc("box",GOLD,at+Vector3(sin(a)*0.07,0.024,cos(a)*0.07),Vector3(0.244,0.019,0.019))
		for piece in [bag,zip]:
			piece.rotation.y = a
			if c.physique!="":
				piece.set_meta("fitted_rigid",true)
	elif k == 15:
		for j in 24:
			var a := TAU*j/24
			c._dot(0x23b3a9 if j%3 else GOLD,a,0.823-0.108*cos(a),0.045,0.9,pad)
	else:
		c._band(GOLD if k==17 else 0x932647,0.88,0.071,pad/c._girth)
		c._dot(0x299eae if k==17 else CREAM,0,0.865,0.052,0.72,pad+0.015)
		if k==16:
			for s in [-1,1]:
				c._strip(0x932647,0.12*s,0.62,0.867,0.071,pad+0.015)

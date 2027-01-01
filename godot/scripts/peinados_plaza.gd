extends RefCounted

## Haircuts 52–56. Keep the same scalp and dye when a hat tucks the curls in.
const MONO_BAJO := 52
const PERMANENTE := 53
const RULO_ALTO := 54
const PUNTAS := 55
const RAPADO_NUDO := 56
const PANOS := ["panoleta","panoleta_lunares","panoleta_encaje","mantilla","mantilla_encaje"]
const HEAD := Vector3.UP*1.38

static func hair(c,style: int,colour: int,cut: int) -> void:
	if cut>0 and c.look.get("hat","") not in ["cinta","visera"]:
		c._under_hat(colour,cut)
		return
	# Continuous swept hair from forehead to nape below the styled locks.
	c._under_hat(colour,3)
	match style:
		MONO_BAJO:
			for s in [-1,1]:
				var wave = c._add("ball",colour,Vector3(s*.23,1.72,.24),Vector3(.286,.119,.205))
				wave.rotation.z = -s*.44
				wave.rotation.y = s*.34
			c._add("ball",colour,Vector3(0,1.194,-.46),Vector3(.254,.17,.164))
			for j in 9:
				var a := j*TAU/9
				var lock = c._add("ball",colour,Vector3(.159*cos(a),1.19+.108*sin(a),-.555),Vector3(.108,.07,.087))
				lock.rotation.z = a+1.0
		PERMANENTE:
			# Short, close rolls around the hairline, with a second row behind.
			for j in 13:
				var a := TAU*j/13
				var y := .115+.237*cos(a)
				var w := sqrt(.49*.49-y*y)
				c._add("ball",colour,HEAD+Vector3(w*sin(a),y,w*cos(a)),Vector3(.131,.123,.131))
			for j in 9:
				var a := TAU*(j+.45)/9
				c._add("ball",colour,HEAD+Vector3(.333*sin(a),.35+.092*cos(a),.315*cos(a)-.07),Vector3(.156,.152,.156))
			c._add("ball",colour,Vector3(0,1.826,-.04),Vector3(.296,.149,.297))
		RULO_ALTO:
			c._add("ball",colour,Vector3(0,1.739,-.075),Vector3(.514,.315,.46))
			for i in 3:
				var lock = c._add("ball",colour,Vector3(.027-i*.028,1.803+i*.061,.265-i*.089),Vector3(.404,.148,.166))
				lock.rotation.z = .24
				lock.rotation.y = -.18
			for s in [-1,1]:
				c._add("ball",colour,Vector3(.441*s,1.588,.02),Vector3(.116,.219,.291)).rotation.z = -s*.305
		PUNTAS:
			for s in [-1,1]:
				c._add("ball",colour,Vector3(.438*s,1.479,-.062),Vector3(.129,.344,.287)).rotation.z = s*.145
			for i in 10:
				var a := lerpf(1.33,TAU-1.33,i/9.0)
				var lock = c._add("ball",colour,Vector3(.48*sin(a),1.211+.05*cos(a),.49*cos(a)),Vector3(.162,.099,.156))
				lock.rotation = Vector3(.35,a,0)
			c._add("ball",colour,Vector3(-.092,1.719,.291),Vector3(.334,.121,.143)).rotation.z = .38

# Map the square of fabric over the crown around an axis tilted towards
# the nape. The print runs continuously across the folds, without a pole seam.
static var _cloth := {}
static var _fabrics := {}
static func scarf(c,hat: String,colour: int) -> void:
	var veil := hat=="mantilla_encaje"
	var lace := veil or hat=="panoleta_encaje"
	if veil: colour = 0x24212a
	var key := Vector2i(2 if lace else (1 if hat=="panoleta_lunares" else 0),colour)
	if not _fabrics.has(key):
		_fabrics[key] = _fabric(key.x,colour)
	var shape := 2 if veil else (1 if lace else 0)
	if not _cloth.has(shape):
		_cloth[shape] = _cut(lace,veil)
	var mi := MeshInstance3D.new()
	mi.mesh = _cloth[shape]
	mi.material_override = _fabrics[key]
	if c.physique==c.Silhouette.TERNESCO: mi.mesh = c.Silhouette.cheeks(mi.mesh)
	c.neck.add_child(mi)
	if not veil:
		c._add("ball",colour,Vector3(0,1.136,-.532),Vector3(.122,.091,.092)).rotation.z = .26

static func _cut(lace: bool, veil: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 64
	const ROWS := 12
	for i in N+1:
		var a := i*TAU/N
		var ca := cos(a)
		var sa := sin(a)
		var hem := .5+.5*cos(32*a)
		for j in ROWS+1:
			var u := float(j)/ROWS
			var arc := PI*.50-.077*absf(sa)+(.038*hem if lace else 0.0)
			var r := u*arc
			var d := Vector3(sa*sin(r),cos(r),ca*sin(r)).rotated(Vector3.RIGHT,-.816)
			var back := smoothstep(-.28,.88,-d.z)
			var side := smoothstep(.3,.88,absf(d.x))
			var fold := sin(17*a+2.6*u)*.005+cos(8*a+u)*.007
			var v := d*(.556+.055*back+fold*u)
			v.y -= (.36 if veil else .024)*side*pow(u,4)
			if veil:
				v.y -= .16*back*u
				v.z -= .05*back*u
				v.x *= 1.0+.17*u*u+.115*side*u
			else:
				v.z -= .058*back*u
				v.x *= 1.0+.028*u*u
			st.set_uv(Vector2(.5,.5)+Vector2(sa,ca)*(.493*u))
			st.set_normal(d)
			st.add_vertex(HEAD+v)
			if i>0 and j>0:
				_quad(st,i*(ROWS+1)+j,ROWS+1)
	if not veil:
		# Two folded ends hang free below the knot, clear of the collar.
		for s in [-1,1]:
			var start := (N+1)*(ROWS+1)+(56 if s==1 else 0)
			for i in 8:
				var t := i/7.0
				for j in 7:
					var f := j/3.0-1.0
					var w := .054+.084*t
					var x: float = s*(.038+.153*t+w*f)
					var y: float = 1.158-t*(.272+.059*s-.075*f)
					var z := -.552-.095*t+.022*cos(5*f+t)+.052*t*f
					st.set_uv(Vector2(.49+.12*f,.54+.275*t))
					st.set_normal(Vector3(.27*s,-.2,-1).normalized())
					st.add_vertex(Vector3(x,y,z))
					if i>0 and j>0: _quad(st,start+i*7+j,7)
	return st.commit()

static func _quad(st: SurfaceTool,p: int,stride: int) -> void:
	for q in [p-stride-1,p-1,p,p-stride-1,p,p-stride]: st.add_index(q)

# A mipmapped swatch per dye and weave. No per-frame shader or transparent
# layer over the face. The lace is printed over a tonal backing, even on the loose ends.
static func _fabric(pattern: int,colour: int) -> StandardMaterial3D:
	var base := Color.hex((colour<<8)|255)
	var trim := Color("fff7de") if base.get_luminance()<.64 else Color("50648b")
	var light := base.get_luminance()>.47
	var lining := base.lerp(Color("635367"),.44) if light else base.lerp(Color("c2b9cb"),.39)
	var thread := base.lerp(Color.WHITE,.03 if not light else .67)
	const SIZE := 160
	var img := Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			var p := Vector2(x+.5,y+.5)-Vector2.ONE*SIZE*.5
			var r := p.length()
			var ink := base
			match pattern:
				0:
					var a := absf(fposmod(p.x+14,28)-14)
					var b := absf(fposmod(p.y+14,28)-14)
					var blend := (.43 if a<5 else 0.0)+(.43 if b<5 else 0.0)
					if absf(a-8)<.94 or absf(b-8)<.94: blend = .91
					if minf(a,b)<1: blend *= .35
					ink = base.lerp(trim,blend)
				1:
					var dx := fposmod(x+7*floorf(y/13.0),14)-7
					if Vector2(dx,y%13-6).length()<2.4: ink = trim
				2:
					var cell := Vector2(fposmod(x+10*floorf(y/20.0),20)-10,y%20-10)
					var flower := cell.length()<5.65+2.45*cos(5*cell.angle()) and cell.length()>1.4
					var mesh := (x+y)%6==0 or (x-y)%6==0
					ink = thread if flower else (base if mesh else lining)
			if r>66 and pattern==1: ink = base
			if r>74 or absf(r-70)<.99:
				ink = base if pattern==2 or r>77 else trim
			img.set_pixel(x,y,ink)
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	return mat

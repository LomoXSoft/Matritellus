extends Node3D
## These meshes live on the Oasis plot, including during practice. Only
## the camera-side wall comes out. The ball always sees all four walls.
const B = preload("res://scripts/bola_padel.gd")
const COLOURS := [0x318479,0xbb6150,0x307aa6]
const LINE := 0xfff9df
const POST := 0x20343f
const EDGE := 0x435862
var number: int
var back: MeshInstance3D
var surfaces := {}
var materials := {}

func build(index: int, rise: float) -> void:
	number = index
	name = "Padel%d"%(number+1)
	add_to_group("pistas_padel")
	_materials()
	_deck(rise)
	_wall(Vector3(0,0,-B.Z),Vector3.RIGHT,false)
	for side in [-1,1]:
		_wall(Vector3(side*B.X,0,0),Vector3.BACK,true)
	_flush("Pista")
	_wall(Vector3(0,0,B.Z),Vector3.RIGHT,false)
	back = _flush("Fondo")
	materials.clear()

func _materials() -> void:
	for key in ["paint","glass","wire"]:
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.88
		if key=="glass":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.21
		elif key=="wire":
			var img := Image.create(32,32,false,Image.FORMAT_RGBA8)
			img.fill(Color(1,1,1,0))
			for j in 3:
				for i in 32:
					img.set_pixel(i,j,Color.WHITE)
					img.set_pixel(j,i,Color.WHITE)
			img.generate_mipmaps()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.235
		materials[key] = m

func _flush(label: String) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	for key in surfaces:
		var st: SurfaceTool = surfaces[key]
		st.set_material(materials[key])
		st.commit(mesh)
	surfaces.clear()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.visibility_range_end = 145
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance

func _quad(a: Vector3,u: Vector3,v: Vector3,col: int,key := "paint",alpha := 1.0,tiles := 1.0) -> void:
	if not surfaces.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces[key] = tool
	var st: SurfaceTool = surfaces[key]
	var normal := v.cross(u).normalized()
	var color := Color.hex((col<<8)|255)
	color.a = alpha
	var size := Vector2(u.length(),v.length())*tiles
	for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		st.set_normal(normal)
		st.set_color(color)
		st.set_uv(corner*size)
		st.add_vertex(a+u*corner.x+v*corner.y)

func _box(c: Vector3,size: Vector3,col: int) -> void:
	var a := c-size*0.5
	var b := c+size*0.5
	var x := Vector3.RIGHT*size.x
	var y := Vector3.UP*size.y
	var z := Vector3.BACK*size.z
	_quad(a,x,y,col)
	_quad(a,y,z,col)
	_quad(a,z,x,col)
	_quad(b,-y,-x,col)
	_quad(b,-z,-y,col)
	_quad(b,-x,-z,col)

func _deck(rise: float) -> void:
	_box(Vector3.DOWN*(rise*0.5),Vector3(10.21,rise,20.05),0xaba7a0)
	var tone: int = COLOURS[number]
	for i in 10:
		_quad(Vector3(-5,0.004,-10+2*i),Vector3.RIGHT*10,Vector3.BACK*2,tone+0x060806*(i%2))
	for side in [-1,1]:
		_quad(Vector3(-5,0.009,side*B.SERVICE-0.032),Vector3.RIGHT*10,Vector3.BACK*0.064,LINE)
		_box(Vector3(side*4.96,0.53,0),Vector3(0.095,1.06,0.095),POST)
	_quad(Vector3(-0.032,0.008,-B.SERVICE-0.2),Vector3.RIGHT*0.064,Vector3.BACK*(B.SERVICE*2+0.4),LINE)
	_quad(Vector3(-5,0,0),Vector3.RIGHT*10,Vector3.UP*B.NET,0x1b2d36,"wire",1,7)
	_box(Vector3(0,B.NET-0.035,0),Vector3(10,0.07,0.045),LINE)
	_box(Vector3(0,0.03,0),Vector3(10,0.052,0.04),POST)

func _wall(c: Vector3,axis: Vector3,lateral: bool) -> void:
	var span := B.Z if lateral else B.X
	var up := Vector3.UP
	var depth := Vector3.RIGHT if lateral else Vector3.BACK
	for i in int(span):
		var start := -span+i*2
		var a := c+axis*start
		var h := B.glass_height(start+1) if lateral else B.GLASS
		var top := B.fence_height(start+1) if lateral else B.BACK
		if h>0:
			_quad(a,axis*2,up*h,0x86dced,"glass",0.22)
			_quad(a+axis*0.3+up*(h-0.65),axis*0.16,axis*0.57+up*0.55,0xdafbff,"glass",0.33)
			_quad(a+axis*0.55+up*(h-0.65),axis*0.055,axis*0.57+up*0.55,0xdafbff,"glass",0.16)
			for offset in [0.09,1.91]:
				for y in [0.26,h-0.26]:
					_box(a+axis*offset+up*y,Vector3(0.062,0.068,0.062),0xb2c5c6)
			_box(a+axis+up*h,axis*2+depth*0.06+up*0.05,EDGE)
		_quad(a+up*h,axis*2,up*(top-h),POST,"wire",1,5.5)
		for y in [0.06,top]:
			_box(a+axis+up*y,axis*2+depth*0.088+up*0.09,POST)
		var post := B.BACK if i<=1 or i>=int(span)-1 or not lateral else top
		_box(a+up*post*0.5,Vector3(0.082,post,0.082),POST)
		if lateral and i in [4,5]:
			_box(a+axis+up*2.35,axis*2+depth*0.081+up*0.081,EDGE)
	if lateral:
		_box(c+axis*span+up*B.BACK*0.5,Vector3(0.082,B.BACK,0.082),POST)
	else:
		# Number on the top band, readable from either end of the plot.
		_box(c+up*3.48,Vector3(0.71,0.78,0.1),POST)
		for j in ([1,2] if number==0 else ([0,1,3,4,6] if number==1 else [0,1,2,3,6])):
			var x: float = [0,0.16,0.16,0,-0.16,-0.16,0][j]
			var y: float = [0.27,0.135,-0.135,0,-0.135,0.135,-0.27][j]
			_box(c+Vector3(x,3.48+y,0),Vector3(0.39,0.071,0.121) if x==0 else Vector3(0.071,0.3,0.121),LINE)

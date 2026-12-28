extends Node3D
## Alumbrado desmontable del cruce. Una superficie por fachada o tendido,
## un solo material para todo el barrio y una sola copia del dibujo del copo.
const WHITE := Color("f5fbff")
const BLUE := Color("145aff")
const SKY := Color("65caff")
const GOLD := Color("ffbd51")
const CREAM := Color("fff1ba")
const ROSE := Color("ff6274")
const WIRE := Color("414553")
var material := ShaderMaterial.new()
var flakes: Array[MeshInstance3D] = []
var fronts: Array[MeshInstance3D] = []
var businesses := preload("res://scripts/luces_negocios.gd").new()
var alemania := preload("res://scripts/luces_alemania.gd").new()
var surface := SurfaceTool.new()
var vertex := 0

func build(world) -> void:
	material.shader = preload("res://scripts/luces_real.gdshader")
	_begin()
	_snowflake()
	var motif := surface.commit()
	# Desde las cuatro bocas del cruce, siguiendo los quiebros del empedrado.
	for arm in world.real_cruce.arms:
		var path := Curve2D.new()
		for p in arm.pts: path.add_point(p)
		var distance := 12.0
		while distance < arm.long - 4.0:
			var p := path.sample_baked(distance)
			var u := path.sample_baked(distance-1).direction_to(path.sample_baked(distance+1))
			var m := _mount(motif,100)
			m.global_position = Vector3(p.x,MapData.height(p)+5.38,p.y)
			m.global_rotation.y = atan2(u.x,u.y)
			# Salvar los balcones que vuelan sobre la Real y los miradores del banco.
			var narrow: bool = arm.name=="S" or (arm.name=="N" and distance<40)
			m.scale = Vector3(0.75 if narrow else 0.84,0.93,1)
			flakes.append(m)
			distance += 19.0
	_shops(world)
	alemania.build(self,get_parent().solid)

func illuminate(k: float) -> void:
	material.set_shader_parameter("night",k)

func _mount(mesh: ArrayMesh,limit: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	m.visibility_range_end = limit
	m.visibility_range_end_margin = 4
	add_child(m)
	return m

func _begin() -> void:
	vertex = 0
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)

# UV.x recorre el ancho del halo. UV.y distingue tensor, tubo y serie de bombillas.
func _strip(a: Vector2,b: Vector2,col: Color,width := 0.13,repeat := 0,frame := Transform3D.IDENTITY) -> void:
	var side := a.direction_to(b).orthogonal()*width
	var start := 1 if repeat>0 else repeat
	var end := start+maxi(0,repeat)
	surface.set_color(col)
	for v in [Vector4(a.x-side.x,a.y-side.y,-1,start),Vector4(b.x-side.x,b.y-side.y,-1,end),
			Vector4(b.x+side.x,b.y+side.y,1,end),Vector4(a.x+side.x,a.y+side.y,1,start)]:
		surface.set_uv(Vector2(v.z,v.w))
		surface.add_vertex(frame*Vector3(v.x,v.y,0))
	# Los cuatro vértices se comparten entre los dos triángulos.
	var i := vertex
	vertex += 4
	for offset in [0,1,2,0,2,3]: surface.add_index(i+offset)

func _snowflake() -> void:
	_strip(Vector2(-6.3,1.27),Vector2(6.3,1.27),WIRE,0.012,-1)
	for i in 6:
		var u := Vector2.UP.rotated(i*TAU/6)
		_strip(Vector2.ZERO,u*1.27,WHITE)
		_strip(u*0.39,u.rotated(TAU/6)*0.39,BLUE,0.10)
		for s in [-1,1]:
			var v := u.rotated(s*PI/4)
			_strip(u*0.51,u*0.51+v*0.35,BLUE,0.105)
			_strip(u*0.8,u*0.8+v*0.39,WHITE,0.115)
	for s in [-1,1]:
		_strip(Vector2(s*1.77,1.27),Vector2(s*1.77,0.63),WIRE,0.01,-1)
		var prev := Vector2(s*1.13,0)
		for j in range(1,43):
			var t := j/42.0
			var a := t*TAU*1.55
			var r := 0.84-0.77*t
			var p := Vector2(s*(1.97-r*cos(a)),r*sin(a))
			var overlap := prev.direction_to(p)*0.012
			_strip(prev-overlap,p+overlap,BLUE.lerp(SKY,t*t),0.125)
			prev = p

func _chain(a: Vector2,b: Vector2,c: Color) -> void:
	_strip(a,b,c,0.095,maxi(1,roundi(a.distance_to(b)/0.17)))

# Huecos en el marco local de cada negocio, a la cara exterior del cierre.
# Se deja libre el umbral. En los escaparates la tira vuelve por el alféizar.
func _frame(x0: float,x1: float,bottom: float,top: float,c: Color,door := false) -> void:
	_chain(Vector2(x0,bottom),Vector2(x0,top),c)
	_chain(Vector2(x0,top),Vector2(x1,top),c)
	_chain(Vector2(x1,top),Vector2(x1,bottom),c)
	if not door: _chain(Vector2(x1,bottom),Vector2(x0,bottom),c)

func _front(place: Node3D,z := 0.085,y := 0.0) -> void:
	var m := _mount(surface.commit(),52)
	m.global_transform = place.global_transform.translated_local(Vector3(0,y,z))
	fronts.append(m)
	_begin()

func _shops(w) -> void:
	_begin()
	var d = w.real_dany
	_frame(d.WIN_L[0],d.WIN_L[1],d.SILL,d.HEAD,SKY)
	_frame(d.DOOR_S[0],d.DOOR_S[1],d.STEP,d.HEAD,CREAM,true)
	_frame(d.WIN_R[0],d.WIN_R[1],d.SILL,d.HEAD,SKY)
	_front(d,0.095,d.f0)
	var g = w.real_garra
	# Los dos zócalos de Garra están a distintas alturas por la cuesta.
	var right: float = g.PA.distance_to(g.PB)-g.PIER_N
	for pair in [[g.PIER_S,g.MOUTH0],[g.MOUTH1,right]]:
		var y: float = g.ground((pair[0]+pair[1])*0.5,0.4)+g.PLINTH
		_frame(pair[0],pair[1],y,g.SHOP_TOP,CREAM)
	_chain(Vector2(g.MOUTH0,g.SHOP_TOP),Vector2(g.MOUTH1,g.SHOP_TOP),GOLD)
	for x in [g.MOUTH0,g.MOUTH1]:
		_chain(Vector2(x,g.ground(x,0.4)+0.12),Vector2(x,g.ground(x,0.4)+g.PLINTH),GOLD)
	_front(g)
	var h = w.real_paso
	for pair in [[h.W10,h.W11],[h.W20,h.W21],[h.W30,h.W31]]:
		_frame(pair[0],pair[1],h.SILL,h.HEAD,CREAM)
	_frame(h.SD0,h.SD1,0.13,h.HEAD,GOLD,true)
	_front(h,0.14)
	var b = w.real_bar
	_frame(b.WF0,b.WF1,0.15,b.HEAD,GOLD,true)
	_frame(b.EW0,b.EW1,0.9,2.75,CREAM)
	_front(b,0.12)
	var c = w.real_chuches
	_frame(c.CD0,c.CD1,0.14,2.3,CREAM,true)
	_frame(c.CW0,c.CW1,0.8,c.HEAD,ROSE)
	_frame(c.MA0,c.MA1,0.6,c.HEAD,SKY)
	_frame(c.MD0,c.MD1,0.14,2.35,WHITE,true)
	_front(c,0.11)
	# Telefonía, ortopedia, joyería y heladería comparten la fachada de Real 8.
	_frame(0.55,2.8,0.12,2.45,SKY,true)
	_frame(4.2,6.2,0.14,2.4,WHITE,true)
	_frame(6.5,7.9,0.45,2.4,SKY)
	_frame(8.1,9.45,0.45,2.4,SKY)
	_frame(22.14,23.90,0.35,2.45,GOLD)
	_frame(23.95,24.65,0.12,2.45,CREAM,true)
	_frame(25.3,26.12,0.35,2.45,GOLD)
	_frame(34.5,35.4,0.12,2.3,CREAM,true)
	_frame(35.6,36.4,0.9,2.3,ROSE)
	_frame(36.6,39.7,0.25,2.45,CREAM)
	_front(w.real_largo,0.12)
	var bar = w.salv_bar
	_frame(bar.DOOR[0],bar.DOOR[1],0.15,bar.HEAD,GOLD,true)
	_frame(bar.WINDOW.position.x,bar.WINDOW.end.x,bar.WINDOW.position.y,bar.WINDOW.end.y,CREAM)
	_front(bar,0.13)
	var e = w.salv_esquina
	for a in [e.AG_DOOR,e.JW_DOOR]: _frame(a[0],a[1],0.15,a[2],WHITE,true)
	_frame(e.AG_WIN[0],e.AG_WIN[1],0.45,e.AG_WIN[2],SKY)
	_frame(e.JW_WIN[0],e.JW_WIN[1],0.5,e.JW_WIN[2],GOLD)
	_front(e)
	var baz = w.salv_bazar
	for r in [baz.SHOP1,baz.LONG]: _frame(r.position.x,r.end.x,r.position.y,r.end.y-0.52,ROSE)
	# El arco de piedra del bazar sigue la misma curva que la fábrica.
	var arch: PackedVector2Array = baz._arc_pts(baz.BAZ[0],baz.BAZ[1],baz.BAZ[2],baz.BAZ[3],10)
	for i in arch.size()-1: _chain(arch[i],arch[i+1],CREAM)
	for end in [arch[0],arch[-1]]: _chain(Vector2(end.x,0.11),end,CREAM)
	_front(baz)
	_corners(w)

func _corners(w) -> void:
	var bank = w.real_esquina
	_frame(bank.TW0,bank.TW1,0.82,2.3,GOLD)
	_frame(bank.TD0,bank.TD1,0.13,2.3,CREAM,true)
	_frame(bank.WA0,bank.WA1,bank.SILL_B,bank.HEAD,SKY)
	_frame(bank.WB0,bank.WB1,bank.SILL_B,bank.HEAD,SKY)
	_front(bank)
	for pair in [[bank.WC0,bank.WC1],[bank.WD0,bank.WD1],[bank.WE0,bank.WE1]]:
		_frame(pair[0],pair[1],bank.SILL_B,bank.HEAD,SKY)
	_frame(bank.SD0,bank.SD1,0.12,2.15,WHITE,true)
	_side(bank,bank.PD,bank.PE)
	var shops = w.real_salvador
	# La peluquería abre, el antiguo local de calzados está en alquiler.
	_frame(shops.BARBER[0],shops.BARBER[1],shops.ground(1.5,0.4)+0.13,2.7,SKY,true)
	_front(shops)
	var u: Vector2 = shops.P_C.direction_to(shops.P_R)
	for pair in [shops.R_DOOR,shops.R_WIN]:
		var p: Vector2 = shops.P_C+u*((pair[0]+pair[1])*0.5)-u.orthogonal()*0.4
		var ground: float = MapData.height(p)-shops.level
		var door: bool = pair==shops.R_DOOR
		_frame(pair[0],pair[1],ground+(0.12 if door else shops.R_SILL),ground+shops.R_HEAD,CREAM if door else ROSE,door)
	_side(shops,shops.P_C,shops.P_R)

# La segunda fachada tiene su propio eje, en metros del plano del pueblo.
func _side(place: Node3D,a: Vector2,b: Vector2) -> void:
	var u := a.direction_to(b)
	var m := _mount(surface.commit(),52)
	m.global_rotation.y = -u.angle()
	m.global_position = Vector3(a.x,place.level,a.y)+m.global_basis.z*0.10
	fronts.append(m)
	_begin()

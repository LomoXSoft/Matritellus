extends RefCounted
## Tiras cortas en los dinteles. La geometría se junta por manzana y usa
## el mismo material de los copos, con el halo y las bombillas en una pasada.
const Houses = preload("res://scripts/casas.gd")
const TONES := [Color("ffcd74"),Color("fff1ba"),Color("91dfff"),Color("ff9483"),Color("fff1ba")]
const CELL := 32.0
var blocks := {}
var anchors := {}
var meshes: Array[MeshInstance3D] = []

func build(game,lights) -> void:
	_named(game)
	_more_fronts(game)
	_streets()
	for key in blocks:
		var middle := Vector3((key.x+0.5)*CELL,0,(key.y+0.5)*CELL)
		lights._begin()
		for item in blocks[key]:
			var frame: Transform3D = item[0]
			frame.origin -= middle
			var width: float = item[1]
			var color: Color = item[2]
			if item[3]:
				_swags(lights,frame,width,color)
				continue
			var prev := Vector2(-width/2,0)
			var n := clampi(roundi(width/0.8),2,6)
			for i in range(1,n+1):
				var t := float(i)/n
				var next := Vector2(width*(t-0.5),-0.18*width*t*(1-t))
				lights._strip(prev,next,color,0.091,maxi(2,roundi(width/n/0.21)),frame)
				prev = next
		var m: MeshInstance3D = lights._mount(lights.surface.commit(),48)
		m.global_position = middle
		meshes.append(m)
	blocks.clear()

func _add(id: String,frame: Transform3D,width: float) -> void:
	var p := frame.origin
	var cell := Vector2i(floori(p.x/CELL),floori(p.z/CELL))
	if not blocks.has(cell): blocks[cell] = []
	blocks[cell].append([frame,clampf(width,0.84,4.6),TONES[id.hash()%TONES.size()],id.begins_with("balcon_")])
	anchors[id] = frame

func _at(id: String,at: Vector2,normal: Vector2,height: float,width: float) -> void:
	_add(id,Transform3D(Basis(Vector3.UP,atan2(normal.x,normal.y)),Vector3(at.x,height,at.y)),width)

# Distancia desde la fachada hasta la marca de entrada, altura y ancho del dintel.
# Usamos la puerta exterior aunque el negocio esté cerrado por horario o historia.
const ENTRIES := {
	"comunal":["tienda",0.35,3.04,2.6], "noche":["tienda",-0.35,2.74,2.1],
	"boyo":["tienda",0,2.27,1.6], "chinos":["tienda",0.15,2.42,2.6], "correos":["tienda",0.3,2.48,2.2],
	"bancosancho":["tienda",-0.45,2.44,1.6], "sancho_banco":["banco",-0.45,2.48,2.4],
	"merkocarry":["tienda",0.25,2.83,3.8], "mercamona":["tienda",0.25,3.04,4.2],
	"masahorro":["tienda",-0.25,2.68,3.8],
	"cash_mover":["dentro",0.42,3.95,2.95], "alameda_decoracion":["dentro",0.42,2.63,2.8],
	"cuevas":["dentro",-0.6,2.64,3.2], "vet2":["dentro",0.15,2.44,1.75],
	"veterinario":["dentro",-0.35,2.45,2.1], "palma_estanco":["dentro",0,2.43,1.78],
	"vivero":["dentro",0.5,2.64,2.3], "cerveceria_terradas":["dentro",0.44,2.75,2.6],
	"trasgo":["dentro",0.54,2.78,2.8], "reencuentro":["dentro",0.35,2.55,2.47],
	"taperia":["dentro",0.54,2.57,2.4],
	"dario":["dentro",1.15,2.7,3.54], "gruta":["dentro",-1.1,2.7,4.35], "pelu":["dentro",1.14,2.77,5.75], "tinf_barberia":["dentro",1.14,2.77,5.75], "cantos":["dentro",-1.12,2.52,5.9], "aldonza":["dentro",0.36,2.49,2.45], "koketa":["dentro",0.36,2.35,1.9],
	"amv":["dentro",0.36,2.48,2.3], "disfraces":["dentro",0.36,2.56,2.6],
	"romeral":["dentro",0.36,2.48,2.25], "maxiprecio":["dentro",0.53,2.91,2.4],
	"tetoqa":["dentro",0.5,2.45,2.0], "pisacastana":["dentro",0.5,2.45,1.8],
	"optica":["dentro",0.5,2.36,1.9], "tinf_optica":["dentro",0.3,2.4,2.55],
	"tinf_c22":["dentro",0,2.45,1.6]
}

func _door(id: String,room,offset: float,h: float,width: float) -> void:
	var normal := Vector2(sin(room.out_h),cos(room.out_h))
	var foot: Vector2 = room.door_out-normal*offset
	_at(id,foot+normal*0.31,normal,MapData.height(foot+normal*0.5)+h,width)

func _local(id: String,place: Node3D,pos: Vector3,width: float,angle := 0.0) -> void:
	_add(id,place.global_transform*Transform3D(Basis(Vector3.UP,angle),pos),width)

func _street_edge(id: String,a: Vector2,b: Vector2,x: float,h: float,width: float) -> void:
	var u := a.direction_to(b)
	var p := a+u*x-u.orthogonal()*0.13
	_at(id,p,-u.orthogonal(),MapData.height(p)+h,width)

func _named(game) -> void:
	var w = game.world
	for id in ENTRIES:
		var store = w.get("bancosancho" if id=="sancho_banco" else id)
		if store==null: continue
		var row: Array = ENTRIES[id]
		var room = store.get(row[0])
		if room!=null: _door(id,room,row[1],row[2],row[3])
	# The asador's awning spans the door and window together.
	_local("asador",w.asador,Vector3(w.asador.SHOP.get_center().x,2.35,0.71),2.68)
	_door("vip",game.vip,0.1,2.5,2.15)
	_door("recress",game.recress.sala,0.7,2.66,2.6)
	# El letrero de Ocasión va sobre una ventanilla junto al portón del taller.
	const DEALERS := {"valdeacero":[2.35,1.04],"xandro":[2.81,2.15],"errejota":[2.58,1.62],
			"agro":[3.54,4.15],"motor":[3.03,3.35],"renol":[3.03,3.35]}
	for key in game.garaje_casa.shops:
		var lintel: Array = DEALERS.get(key,[2.52,2.15])
		_local(key,game.garaje_casa.shops[key].front,Vector3(0,lintel[0],0.67),lintel[1])
	# Comida para llevar y locales con mostrador a la calle.
	for row in [["kebabdeluxe",1.4,2.47],["todopizza",1.6,2.66],["teledurum",1.2,2.45],
			["miguelangel",1.0,2.6],["sorpasso",1.0,2.55]]:
		var store = w.get(row[0])
		var z: Vector3 = store.global_basis.z
		var normal := Vector2(z.x,z.z)
		_at(row[0],store.door-normal*(row[1]-0.24),normal,MapData.height(store.door)+row[2],2.35)
	_local("toti",w.toti,Vector3(2.42,2.01,1.37),4.4)
	_local("kebab",game.kebab,Vector3(10.98,2.18,game.kebab.FRONT+1.58),4.4)
	const Henry = preload("res://scripts/henry.gd")
	var front := Henry.WALL_A.direction_to(Henry.WALL_B)
	var mid := Henry.WALL_A.lerp(Henry.WALL_B,0.5)
	_at("henry",mid-front.orthogonal()*0.26,-front.orthogonal(),MapData.height(mid)+2.73,3.42)
	for garage in game.garages:
		_at("taller_"+garage.id,garage.mouth+garage.out*0.16,garage.out,MapData.height(garage.mouth)+garage.door_h+0.19,garage.door_w)
	_street_edge("rize",w.rize.CN,w.rize.CS,11.2,2.55,2.1)
	_street_edge("clinica",w.clinica.X,w.clinica.NW,3.83,2.22,1.8)
	_street_edge("sopiss",w.sopiss.SE,w.sopiss.NE,5.77,2.45,2.05)
	_local("tulio",w.koketa.tulio,Vector3(2.18,2.31,0.36),3.88)
	_local("tulio_puerta",w.koketa.tulio,Vector3(5.33,2.01,0.38),1.68)
	_local("quiosco",w.plaza,Vector3(-19.89,2.39,55.75),3.2,PI/2)
	_local("chuches_plaza",w.plaza,Vector3(25.65,2.25,62.28),2.15,-0.42)
	_local("cafeteria_estacion",w.estacion,Vector3(3.3,2.52,15.59),3.14)
	_local("taller_lapiz",w.lapiz,Vector3(2.3,2.69,0.13),2.65)
	_local("dulces",w.lapiz,Vector3(w.lapiz.GATE.get_center().x,2.65,-w.lapiz.BACK+0.13),2.45)
	# Otros escaparates del centro, incluidas las tiendas que comparten portal.
	_local("farmacia",w.farmacia,Vector3(18.1,2.46,0.13),3.5)
	_local("drogueria",w.farmacia,Vector3(27.1,3.0,0.16),2.7)
	_local("perfumeria",w.farmacia,Vector3(30.42,3.0,-2.11),2.8,1.2)
	_local("real_banco",w.real_banco,Vector3(6.41,2.71,0.18),3.8)
	var kiosk = w.real_banco
	var out: Vector2 = kiosk.kiosk_at.direction_to(kiosk.buyer_spot)
	_at("doce",kiosk.kiosk_at+out*(kiosk.K_W/2+0.15),out,MapData.height(kiosk.kiosk_at)+2.16,kiosk.K_W)
	_local("real_joya",w.real_joya,Vector3(1.95,2.47,0.12),3.1)
	_local("fotos",w.real_chuches,Vector3(10.55,2.42,0.12),1.68)
	_local("agencia",w.real_mirador,Vector3(15.4,2.53,0.13),3.2)
	_local("real_grados",w.real_grados,Vector3(3.33,2.56,0.2),3.85)
	_local("clara",w.real_grados,Vector3(11.5,2.56,0.2),2.85)
	_local("notaria",w.real_largo,Vector3(12.68,2.52,0.13),0.92)
	_local("abogado",w.real_largo,Vector3(32,2.15,0.13),3.1)
	_local("simpar",w.salv_cuatro,Vector3(2.6,2.53,0.11),3.95)
	_local("casa_completo",w.salv_trece,Vector3(1.33,2.45,0.12),1.85)
	_local("barberia",w.tinf_barberia,Vector3(2.2,2.39,0.18),2.77)
	_local("recado",w.tinf_trece,Vector3(-61.3,2.4,94.87),3.75,0.15)
	_local("casino",w.tinf_catorce,Vector3(-54.98,2.53,104.28),3.22,-3.12)
	_local("roble",w.tinf_optica,Vector3(-3.52,2.71,72.6),2.72,2.07)
	_local("agujas",w.tinf_optica,Vector3(-6.3,2.71,67.51),2.65,2.07)
	_local("farmacia_tinf",w.tinf_farmacia,Vector3(2.85,2.56,96.93),4.3,-2.996)
	_local("frutas",w.cajal_5,Vector3(2.75,2.69,0.135),3.3,-0.017)
	_local("mazapanes",w.cajal_5,Vector3(10.1,2.78,0.255),2.92,-0.017)
	_local("seguros",w.salv_cervantes,Vector3(-43.03,2.51,11.35),2.94,2.66)
	_outskirts(w)

func _outskirts(w) -> void:
	if not w.pedroprix.is_empty():
		_local("pedroprix",w.pedroprix[0],Vector3(0.12,2.64,7.05),2.4,PI/2)
	if not w.gasolinera.is_empty():
		_local("gasolinera",w.gasolinera[0],Vector3(2.46,2.55,7.38),2.7,PI/2)
	if not w.cafebar.is_empty():
		_local("cafebar",w.cafebar[0],Vector3(15.0,2.4,2.78),2.02,PI/2)
	if w.gasolinera_europa.size()>1:
		_local("gasolinera_europa",w.gasolinera_europa[1],Vector3(-4.8,2.56,-0.13),1.8,PI)
	_street_edge("autolavado",Vector2(487.84,-688.97),Vector2(486.88,-684.5),2.65,2.47,2.2)
	_street_edge("labradores",Vector2(567.2,-607.3),Vector2(593.2,-617.2),9.55,2.3,1.9)
	_street_edge("plasticos",Vector2(-283.7,340.9),Vector2(-297.6,336.7),6.95,2.8,3.7)
	_street_edge("almazara",w.almazara.OA,w.almazara.OB,11.1,2.4,1.8)
	_local("bodega",w.coop,Vector3(20.42,2.63,9.6),2.4,-PI/2)
	_local("coop",w.coop,Vector3(67,4.52,36.8),3.7,PI)

# Los frentes hechos a mano pueden reunir varios comercios en un solo edificio.
func _more_fronts(game) -> void:
	var w = game.world
	_local("instalaciones",w.bancosancho,Vector3(25.65,2.38,0.12),1.95)
	_local("electricidad",w.bancosancho,Vector3(28.75,2.44,0.31),3.7)
	_local("eslabon",w.salv_bar,Vector3(0.82,2.64,0.15),1.26)
	_local("pelotazo",w.cerveceria_terradas,Vector3(6.18,4.23,0.55),3.4)
	_local("real_ocre",w.real_ocre,Vector3(5.96,2.41,0.26),4.3)
	_local("real_gris",w.real_gris,Vector3(4.68,2.55,0.16),2.88)
	_street_edge("tinf_c18",w.tinf_c18.PA,w.tinf_c18.PB,3.72,2.73,3.8)
	for plate in w.petril.get_children():
		if plate is Label3D and plate.text=="MUSEO":
			_local("museo_azafran",plate,Vector3(0.14,-0.43,0.21),2.17)
			break
	if w.sancho_lados.has("sancho_s"):
		var row = w.sancho_lados.sancho_s
		for i in row.modules.size():
			var span: Array = row.modules[i]
			var width := minf(4.2,span[1]-span[0]-0.72)
			_local("sancho_%d"%i,row,Vector3(span[0]+0.38+width/2,span[2]+2.72,0.12),width)
	if w.tanatorio.size()>1:
		_local("tanatorio",w.tanatorio[1],Vector3(12.2,2.43,0.16),1.7)
	if not w.tanatorio_sur.is_empty():
		_local("tanatorio_sur",w.tanatorio_sur[0],Vector3(27.86,3.67,5.1),4.35,PI/2)
	for af in game.zonas.afueras.values():
		var u: Vector2 = af.NAVE_S.direction_to(af.NAVE_N)
		_at("camiones",af.NAVE_S+u*44.25-u.orthogonal()*0.22,-u.orthogonal(),af.level+5.09,4.55)
	for id in ["sa_galerias","estrella_chaflan"]:
		var wall: Dictionary = w.street_faces.get(id,{})
		var built := false                      # the block on Santa Ana is a house of its own since 0.7.1 (sta_o)
		if wall.is_empty() and id=="sa_galerias":
			for h in MapData.houses:
				if h.id=="sta_o":
					wall = h
					built = true
		if wall.is_empty(): continue
		var spans := [[1.52,2.75,2.2],[4.36,2.86,2.94]] if id=="estrella_chaflan" else [
			[1.77,3.91,3.28],[6.65,3.91,2.7],[9.63,3.91,2.96],[16.49,3.91,3.4],[23.15,3.91,4.45]]
		if built: spans = [[2.69,3.95,4.3],[8.96,3.95,3.8],[16.36,3.95,3.7],[23.66,3.95,3.5]]
		for i in spans.size():
			var s: Array = spans[i]
			_front_at(id+"_"+str(i),wall,s[0],s[1],0.13,s[2])

func _front_at(id: String,h: Dictionary,x: float,y: float,depth: float,width: float) -> void:
	var u := Vector2(h.u[0],h.u[1]).normalized()
	var p := Vector2(h.o[0],h.o[1])+u*x-u.orthogonal()*depth
	_at(id,p,-u.orthogonal(),float(h.base)+y,width)

# Locales sin rótulo ni hueco de tipo shop. Centro relativo, alto y ancho.
const UNMARKED := {
	"stana_30":[0.50,2.68,3.2], "terradas_2":[0.52,2.55,1.51], "rem_14":[0.38,2.42,1.64],
	"ats_mue":[0.40,2.68,3.9], "abajo_10":[0.65,2.46,2.2], "md_45d":[0.38,2.47,1.8],
	"sto_14":[0.72,4.18,3.65], "santo_69":[0.65,3.39,3.6], "rafael_65":[0.7,2.97,4.0],
	"rafael_68a":[0.7,3.16,3.44], "maria_16":[0.5,2.45,1.5], "tembleque_54":[0.15,2.75,2.85],
	"tembleque_97":[0.4,3.17,3.2], "mgt_34":[0.5,2.57,2.5], "sap_5a":[0.50,2.96,3.25],
	"arcos_14":[0.80,2.48,1.72], "tinf_c7b":[0.82,2.65,2.05], "tin_x6":[0.8,2.47,1.57],
	"tin_x10":[0.3,2.78,3.07]
}

# La calle de la esquina se dibuja de b a a igual que en Casas._facade.
# El índice identifica el tramo de la parcela, incluso en la ferretería del patio.
const CORNERS := {
	"real_80":[0,[0.33,1.8,2.3],[0.66,2.1,2.3]],
	"zaragoza_34":[3,[0.54,2.64,2.53]],
	"md_rot":[0,[0.12,3,2.51],[0.32,3,2.51],[0.75,4.2,2.16,1.04]],
	"sie_ind":[0,[0.55,4.42,2.64]]
}

func _corner(h: Dictionary) -> void:
	var row: Array = CORNERS[h.id]
	var e: Array = h.pieces[0].edges[row[0]]
	var a := Vector2(e[0],e[1])
	var b := Vector2(e[2],e[3])
	var normal := -b.direction_to(a).orthogonal()
	for i in range(1,row.size()):
		var s: Array = row[i]
		_at("lado_%s_%d"%[h.id,i],b.lerp(a,s[0])+normal*(s[3] if s.size()>3 else 0.15),normal,h.base+s[2],s[1])

# Un balcón por casa elegida. El mismo vecino cuelga su adorno al volver
# a cargar la partida o al abrir una foto de Chema.
var balconies := 0

func _balcony(h: Dictionary,spec: Dictionary) -> void:
	if spec.floors.size()<2: return
	var ground: Dictionary = spec.floors[0]
	var upper: Dictionary = spec.floors[1]
	var z := float(upper.get("fly",ground.get("fly",0.0)))
	var y := float(ground.get("h",3.0))+0.94
	var name := "balcon_"+String(h.id)
	if upper.has("terrace"):
		var tr: Array = upper.terrace
		var width := minf(4.55,(tr[1]-tr[0])*h.len-0.1)
		if width<1.6: return
		_front_at(name,h,(tr[0]+tr[1])*h.len/2,y,z+tr[2]+0.065,width)
	else:
		var rail := false
		for op in upper.get("open",[]):
			if op[0]!="bal": continue
			var opts: Dictionary = op[-1] if op[-1] is Dictionary else {}
			if opts.get("nb",false): continue
			var width := float(opts.get("bw",op[2]+0.7))
			_front_at(name,h,op[1]*h.len,y,z+0.46,width)
			rail = true
			break
		if not rail: return
	balconies += 1

func _swags(lights,frame: Transform3D,width: float,color: Color) -> void:
	# Dos pequeñas ondas, con una estrella colgada en la unión de las tiras.
	for side in [-1,1]:
		var prev := Vector2.ZERO
		for i in range(1,5):
			var t := i*0.25
			var next := Vector2(width*side*t*0.5,-1.05*t*(1.0-t))
			lights._strip(prev,next,color,0.082,maxi(1,roundi(width/1.36)),frame)
			prev = next
	var top := Vector2(0,-0.13)
	var prev := top
	for i in range(1,11):
		var r := 0.102 if i%2 else 0.22
		var next := Vector2(0,-0.35)+Vector2.DOWN.rotated(i*TAU/10)*r
		lights._strip(prev,next,Color("fff0bc"),0.064,0,frame)
		prev = next

# Las casas del mapa conservan la descripción aunque se carguen desde caché.
# Solo se desglosan los locales y las casas que van a llevar luces.
func _streets() -> void:
	for h in MapData.houses:
		var id := String(h.id)
		if UNMARKED.has(id):
			var entry: Array = UNMARKED[id]
			_front_at("local_"+id,h,entry[0]*h.len,entry[1],0.19,entry[2])
		if CORNERS.has(id): _corner(h)
		var recipe: Array = Houses.Short.HOUSES.get(id,[])
		# Igual que en casas.gd, la obra actual sustituye también a las fichas antiguas de Real.
		if recipe.size()==1 and recipe[0]=="obra": continue
		var decorate := id.hash()%18==0 and recipe.size()>=3 and (" bal " in String(recipe[2]) or " ter " in String(recipe[2]))
		var spec: Dictionary
		if Houses.SPECS.has(id):
			spec = Houses.SPECS[id]
		else:
			if recipe.size()<2: continue
			# Algunos inmuebles empiezan por opciones de construcción antes del bajo.
			if not decorate and not recipe.any(func(line): return "shop " in line or "sign " in line): continue
			spec = Houses._unpack(recipe)
		if spec.get("floors",[]).is_empty(): continue
		if decorate: _balcony(h,spec)
		var ground: Dictionary = spec.floors[0]
		var spans := []
		var sill := minf(2.64,float(h.get("h",6.2))-0.48) if spec.floors.size()==1 else 2.64
		for sign in ground.get("signs",[]):
			spans.append(Vector3((sign[0]+sign[1])*0.5*h.len,(sign[1]-sign[0])*h.len,sill))
		for op in ground.get("open",[]):
			if op[0]!="shop": continue
			var x: float = op[1]*h.len
			if spans.any(func(s): return absf(s.x-x)<(s.y+op[2])*0.5): continue
			if ground.get("plates",[]).any(func(p): return p[2] in ["sevende","sealquila"] and absf(p[0]*h.len-x)<op[2]*0.5): continue
			spans.append(Vector3(x,op[2],op[3]))
		if spans.is_empty(): continue
		var o := Vector2(h.o[0],h.o[1])
		var u := Vector2(h.u[0],h.u[1]).normalized()
		var normal := -u.orthogonal()
		var fly := float(ground.get("fly",0.0))
		for i in spans.size():
			var s: Vector3 = spans[i]
			var depth := fly+0.16
			# Seguir el borde de la lona o del tejadillo en vez de dejar las luces ocultas detrás.
			for aw in ground.get("awnings",[]):
				if s.x<aw[0]*h.len or s.x>aw[1]*h.len: continue
				depth = fly+1.04
				s.y = minf(s.y,(aw[1]-aw[0])*h.len)
				var half := minf(4.6,s.y)*0.5
				s.x = clampf(s.x,aw[0]*h.len+half,aw[1]*h.len-half)
				s.z = 2.16
				break
			for tile in ground.get("tejas",[]):
				if s.x<tile[0]*h.len or s.x>tile[1]*h.len: continue
				var top := float(tile[3]) if tile[3]>0 else float(ground.get("h",3.0))-0.2
				depth = fly+tile[2]+0.08
				s.z = top-tile[2]*0.42-0.045
				break
			var p := o+u*s.x+normal*depth
			# Algunos locales llevan una segunda fachada de obra delante de la casa.
			var key := Vector2i(floori(p.x/CELL),floori(p.y/CELL))
			var center := Vector3(p.x,h.base+s.z,p.y)
			var near: Array = blocks.get(key,[])
			if near.any(func(item):return item[0].origin.distance_squared_to(center)<1.5): continue
			_at("casa_%s_%d"%[id,i],p,normal,center.y,s.y)

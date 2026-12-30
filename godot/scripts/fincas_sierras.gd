extends "res://scripts/parcela.gd"
## The small country plots between the Camino de las Sierras and the bypass (point 07 of the third round,
## guion/tercera_vuelta_urbana.html; Luis, 23 Dec 2026). The map had their houses standing loose in a bare field.
## Traced from Catastro's parcels and the IGN's aerial photo; the walls, gates and trees from Street View
## (October 2019 along the track, November 2024 at the corner). The yards stay yards: walls, hedges, orchards and
## pools, no new houses. The two dirt lanes between them stay open.
##
## Hooked from entradas_norte.gd (plans, build). Map coordinates: x east, z south. No names, numbers or plates.

# --- closed plots (navigation and collision use the same ring) ---
const NORTE := [Vector2(-659.3,713.6),Vector2(-670.6,752.4),Vector2(-677.4,782.6),Vector2(-678.2,788.4),
	Vector2(-708.6,782.4),Vector2(-722.8,777.2),Vector2(-766.0,762.1),Vector2(-754.0,727.0),Vector2(-746.2,729.5),
	Vector2(-738.8,705.9),Vector2(-746.2,703.2),Vector2(-738.7,682.2),Vector2(-709.9,693.6)]
const PINAR := [Vector2(-746.2,703.2),Vector2(-738.8,705.9),Vector2(-746.2,729.5),Vector2(-754.0,727.0),
	Vector2(-766.0,762.1),Vector2(-775.2,759.6),Vector2(-788.0,756.6),Vector2(-816.0,747.5),Vector2(-848.0,737.4),
	Vector2(-856.7,731.1),Vector2(-835.8,673.1)]
const PISCINA := [Vector2(-814.2,752.9),Vector2(-783.1,764.2),Vector2(-809.0,842.1),Vector2(-843.2,825.9)]
const HUERTA := [Vector2(-747.4,777.2),Vector2(-709.1,790.9),Vector2(-733.0,866.8),Vector2(-772.7,854.7)]
# --- the lanes: open ground, only kept clear of scrub ---
const CAMINO := [Vector2(-675.6,792.6),Vector2(-677.0,800.6),Vector2(-677.7,803.6),Vector2(-709.1,790.6),
	Vector2(-747.4,776.9),Vector2(-783.1,763.9),Vector2(-814.2,752.6),Vector2(-850.4,741.0),Vector2(-848.2,737.8),
	Vector2(-816.0,747.8),Vector2(-788.0,756.9),Vector2(-766.0,762.4),Vector2(-722.8,777.5),Vector2(-708.6,782.7),
	Vector2(-678.4,788.8)]
const LINDE := [Vector2(-656.9,712.7),Vector2(-659.3,713.3),Vector2(-709.9,693.3),Vector2(-738.7,681.9),
	Vector2(-737.2,677.4),Vector2(-708.2,688.9),Vector2(-655.9,709.0)]

const BLOCK := 0xcdb48c              # split-faced pale blocks
const BLOCK2 := 0xb89f79
const CREAM := 0xd9c7a4
const ZINC := 0xa9afb2
const WHITE := 0xeceeec
const CLOTH := 0x2c6547
const BLUE := 0x3f74a4
const RUST := 0x6b3f33
const STEEL := 0x7d868a
const DARK := 0x3b3d3e

# --- trees: [x, z, kind, size, turn]; kinds as world.gd crown() ---
const POPLARS := [[-662.8,717.2,0,0.86,0.3],[-664.4,721.6,0,1.0,1.4],[-665.7,725.8,0,0.94,2.2],[-666.9,730.0,0,1.07,3.1],
	[-668.0,734.4,0,0.98,4.4],[-669.2,738.7,0,1.04,5.2],[-670.4,743.0,0,0.9,0.9],[-669.6,712.4,0,0.96,2.7],[-689.4,704.6,0,0.84,3.7]]
const PINES := [[-771.5,723.5,3,1.72,0.4],[-780.5,718.0,3,1.9,1.9],[-789.8,721.5,3,1.76,3.0],[-796.5,729.6,3,1.66,4.1],
	[-785.0,730.5,3,1.94,5.0],[-792.0,740.0,3,1.7,0.8],[-779.0,740.5,3,1.6,2.4]]
const NORTE_TREES := [
	[-673.6,757.6,0,1.3,0.6],[-675.9,764.4,0,1.12,2.1],[-693.6,711.2,0,1.45,1.0],[-676.5,717.0,0,0.8,3.3],[-679.2,741.5,0,0.86,4.0],
	[-706.4,734.4,0,0.98,5.1],[-712.6,732.0,0,0.92,0.2],[-717.0,734.6,0,0.72,2.9],[-731.6,699.6,0,1.12,1.7],[-724.6,703.4,0,0.95,4.7],
	[-691.6,776.4,0,1.02,3.9],[-684.6,782.6,0,0.78,1.1],[-681.6,771.0,0,0.7,5.5],[-703.4,759.4,0,0.9,0.1],
	[-727.2,768.6,0,1.32,2.5],[-731.0,744.6,0,0.7,4.2],[-752.8,742.4,0,1.05,3.2],
	[-756.0,751.0,1,0.6,0.5],[-750.4,753.2,1,0.55,1.6],[-745.0,755.0,1,0.62,2.7],[-757.6,757.4,1,0.58,3.8],[-751.6,759.6,1,0.6,4.9],[-745.8,761.6,1,0.52,0.9],[-740.0,763.6,1,0.6,2.0]]
const PISCINA_TREES := [[-815.6,763.0,0,1.05,0.4],[-809.6,771.0,0,0.88,2.2],[-790.6,769.2,0,0.7,3.1],[-816.6,782.4,0,1.02,4.4],
	[-810.2,784.6,2,0.82,1.2],[-803.0,813.4,0,0.84,5.0],[-822.0,803.4,0,0.76,0.7],[-794.6,792.4,2,0.74,2.0]]
const HUERTA_TREES := [[-713.6,794.6,0,0.86,1.3],[-726.2,787.6,0,0.74,0.2],[-745.0,781.0,0,0.92,2.9],[-719.6,817.6,0,0.7,4.6],
	[-728.6,833.6,0,1.0,3.5],[-732.8,841.0,0,0.86,5.4],[-763.4,834.6,0,0.6,1.0]]

static func plans() -> Array:
	# Continue the cleared verge round the two cultivated plots, without
	# extending the neighbouring huerta's fence or its navigation blocker.
	const Farms = preload("res://scripts/palmos.gd")
	var clear := PackedVector2Array(CAMINO.slice(0,5))
	clear.append_array(PackedVector2Array([Farms.point(17.4,0.24),Farms.point(17.4,44),
		Farms.point(-17.4,44),Farms.point(-17.4,0.24)]))
	clear.append_array(PackedVector2Array(CAMINO.slice(5)))
	return [
		{"id":"sierras_norte","approach":true,"sierras":true,"boundary":PackedVector2Array(NORTE),
			"grove":POPLARS+NORTE_TREES,"fit_trees":fit_poplars,"cleared":PackedVector2Array(LINDE)},
		{"id":"sierras_pinar","approach":true,"sierras":true,"boundary":PackedVector2Array(PINAR),
			"grove":PINES.duplicate(),"fit_trees":fit_pines},
		{"id":"sierras_piscina","approach":true,"sierras":true,"boundary":PackedVector2Array(PISCINA),"grove":PISCINA_TREES.duplicate()},
		{"id":"sierras_huerta","approach":true,"sierras":true,"boundary":PackedVector2Array(HUERTA),
			"grove":HUERTA_TREES.duplicate(),"cleared":clear}]

## Lombardy poplars out of the round-headed tree: the same instances, drawn up into a column.
static func fit_poplars(world,first: int,_grove: Array) -> void:
	for i in POPLARS.size():
		_stretch(world,first+i,POPLARS[i],Vector3(0.42,1.75,0.42),1.5)

static func fit_pines(world,first: int,_grove: Array) -> void:
	for i in PINES.size():
		_stretch(world,first+i,PINES[i],Vector3(0.78,1.5,0.78),0.9)

static func _stretch(world,at: int,row: Array,size: Vector3,up: float) -> void:
	if at<0 or at>=world.tree_info.size():
		return
	var tree: Dictionary = world.tree_info[at]
	if not tree.p.is_equal_approx(Vector2(row[0],row[1])):
		return
	var leaves: Transform3D = tree.xf_l
	leaves.basis = leaves.basis.scaled_local(size)
	leaves.origin += Vector3.UP*up
	tree.xf_l = leaves
	tree.lm.set_instance_transform(tree.leaf_i,leaves)

# ---------------- the whole ----------------
var ring_now := PackedVector2Array()
var fine := {}                        # the thin wires, a mesh of their own seen from near only

func build(world,site: Dictionary) -> Node3D:
	W = world
	set_meta("landscaped_outdoors",true)
	set_meta("weeds_by_ring",true)
	name = String(site.id).to_pascal_case()
	_mats["camino"] = W._tmat(0xb79a74,"tierra",3.1)
	_mats["labor"] = W._tmat(0x8d6a4b,"tierra",2.2)
	_mats["surco"] = W._tmat(0x73533a,"tierra",1.7)
	_mats["cesped"] = W._tmat(0x5f8a3e,"leaf",1.5)
	_mats["seto"] = W._tmat(0x476b35,"leaf",1.1)
	_mats["seto2"] = W._tmat(0x6f5a3c,"leaf",1.2)
	_mats["grava"] = Tex.mat("granular_concrete",Color(0.78,0.75,0.69))
	_mats["bloque"] = Tex.mat("granular_concrete",Color(0.86,0.72,0.52))
	_mats["enfoscado"] = Tex.mat("granular_concrete",Color(0.88,0.8,0.66))
	_mats["velo"] = _veil(Color(0.93,0.95,0.95,0.13))
	_mats["red_azul"] = _veil(Color(0.3,0.52,0.66,0.86))
	_mats["red_verde"] = _veil(Color(0.13,0.42,0.3,0.88))
	ring_now = site.boundary
	match site.id:
		"sierras_norte": _norte()
		"sierras_pinar": _pinar()
		"sierras_piscina": _piscina()
		"sierras_huerta": _huerta()
	home()
	_commit()
	if not fine.is_empty():
		var near := Node3D.new()
		near.name = "Alambres"
		add_child(near)
		_tools = fine
		fine = {}
		_commit_merged(near)
		for mi in near.get_children():
			Parts._range(mi,58.0)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return self

static func _veil(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	return m

## (the open ground is drawn 0.18 under the physics one, world.gd ROAD_Y; the dirt tracks at -0.09)
func _lay(pts: Array,key,lift := -0.14) -> void:
	home()
	_lay_map(PackedVector2Array(pts),lift,key)

# ---------------- fences ----------------
## The run from a to b in bays that step with the ground. `draw` is called with each bay's index and width, its frame
## set: x along it as seen from outside, z out of the plot, y 0 at the ground. The solid goes all along.
func _run(a: Vector2,b: Vector2,bay: float,draw: Callable,tall := 2.6,closed := true) -> void:
	var mid := (a+b)*0.5
	var n := (b-a).normalized()
	if Geometry2D.is_point_in_polygon(mid+Vector2(-n.y,n.x)*0.6,ring_now):
		var keep := a
		a = b
		b = keep
	var count := maxi(1,ceili(a.distance_to(b)/bay))
	for i in count:
		var p := a.lerp(b,float(i)/count)
		var q := a.lerp(b,float(i+1)/count)
		var y := MapData.height((p+q)*0.5)
		var w := face(p,q,y)
		draw.call(i,w)
		if closed:
			home()
			var m := (p+q)*0.5
			solid(Vector3(m.x,y+tall*0.5-0.3,m.y),Vector3(w+0.06,tall+0.9,0.26),-(q-p).angle())
	home()

func _wire(x: float,y: float,z: float,w: float,h: float,d: float,key) -> void:
	var keep := _tools
	_tools = fine
	box(x,y,z,w,h,d,key)
	_tools = keep

func _base(w: float,h := 0.64) -> void:
	box(-0.02,-0.6,-0.12,w+0.04,h+0.6,0.24,"bloque")
	box(-0.02,h,-0.135,w+0.04,0.05,0.27,BLOCK2)
	_wire(0,h*0.5,0.121,w,0.012,0.006,BLOCK2)

## White welded mesh on a low block wall: the plot of the poplars.
func _blanca(_i: int,w: float) -> void:
	_base(w)
	box(-0.03,0.6,-0.035,0.06,1.46,0.07,WHITE)
	box(0,0.76,0.0,w,0.025,0.02,WHITE)
	box(0,1.98,0.0,w,0.03,0.025,WHITE)
	quad(Vector3(0,0.7,0),Vector3(w,0.7,0),Vector3(w,2.0,0),Vector3(0,2.0,0),"velo",Vector3.BACK)
	for y in [1.07,1.38,1.69]:
		_wire(0,y,0.0,w,0.014,0.014,WHITE)
	var k := floori(w/0.2)
	for j in range(1,k):
		_wire(j*w/k,0.72,0.004,0.011,1.3,0.011,WHITE)

## Grey frames with the hedge pressed against them, some bays with a green cloth over it.
func _seto_malla(i: int,w: float,cloth: Array,hedge := true) -> void:
	_base(w)
	for x in [0.0,w-0.045]:
		box(x,0.62,-0.025,0.045,1.42,0.05,ZINC)
	for y in [0.7,2.0]:
		box(0,y,-0.02,w,0.04,0.045,ZINC)
	if cloth.has(i):
		quad(Vector3(0.04,0.74,-0.03),Vector3(w-0.04,0.74,-0.03),Vector3(w-0.04,2.0,-0.03),Vector3(0.04,2.0,-0.03),CLOTH,Vector3.BACK)
		quad(Vector3(0.04,0.74,-0.034),Vector3(w-0.04,0.74,-0.034),Vector3(w-0.04,2.0,-0.034),Vector3(0.04,2.0,-0.034),CLOTH,Vector3.FORWARD)
	else:
		var m := floori(w/0.2)
		for j in range(1,m):
			_wire(j*w/m,0.72,-0.004,0.01,1.28,0.01,ZINC)
	if hedge:
		_hedge(w,2.12+0.11*sin(i*2.1),0.6,"seto2" if i%5==2 and not cloth.has(i) else "seto")

func _hedge(w: float,h: float,deep: float,key) -> void:
	box(-0.02,-0.4,-0.08-deep,w+0.04,h+0.26,deep,key)
	box(0.03,h-0.14,-0.02-deep*0.92,w-0.06,0.14,deep*0.8,key)

func _seto(i: int,w: float,h := 1.95) -> void:
	_hedge(w,h+0.12*sin(i*1.9),0.85,"seto")

func _tapia(_i: int,w: float,h: float,key,cap: int) -> void:
	box(-0.02,-0.6,-0.11,w+0.04,h+0.6,0.22,key)
	box(-0.04,h,-0.15,w+0.08,0.07,0.3,cap)

## Low wall with dark sheet panels between block posts.
func _paneles(_i: int,w: float,sheet: int) -> void:
	_base(w,0.7)
	box(-0.15,-0.5,-0.16,0.3,2.5,0.32,"bloque")
	box(-0.19,2.0,-0.2,0.38,0.08,0.4,BLOCK2)
	box(0.15,0.82,-0.03,w-0.3,1.08,0.05,sheet)
	for j in 5:
		_wire(0.16,0.98+j*0.2,0.022,w-0.32,0.02,0.012,DARK)

func _chapa(_i: int,w: float,sheet: int) -> void:
	box(0,-0.3,-0.03,w,2.15,0.05,sheet)
	var k := ceili(w/0.34)
	for j in k:
		_wire(j*w/k+0.1,-0.2,0.02,0.12,2.03,0.03,sheet)
	box(-0.04,-0.4,-0.1,0.08,2.4,0.08,STEEL)

## Posts and wires with a net tied to them, as round the kitchen garden.
func _red(i: int,w: float,nets: Dictionary) -> void:
	drum(Vector3(0,-0.5,0),0.045,0.045,2.2,STEEL,6)
	for y in [0.12,0.8,1.5]:
		box(0,y,-0.008,w,0.016,0.016,STEEL)
	var net: String = nets.get(i,nets.get(-1,""))
	if net!="":
		var y1 := 1.18 if net=="red_azul" else 1.5
		quad(Vector3(0,-0.2,0.02),Vector3(w,-0.2,0.02),Vector3(w,y1+0.05*sin(i*2.7),0.02),Vector3(0,y1,0.02),net,Vector3.BACK)
	else:
		quad(Vector3(0,0.1,0.0),Vector3(w,0.1,0.0),Vector3(w,1.5,0.0),Vector3(0,1.5,0.0),"velo",Vector3.BACK)

func _pillar(x: float,h: float,wide := 0.46,spike := true) -> void:
	box(x-wide/2,-0.6,-wide/2,wide,h+0.6,wide,"bloque")
	for j in ceili(h/0.4):
		_wire(x-wide/2-0.004,0.2+j*0.4,-wide/2-0.004,wide+0.008,0.012,wide+0.008,BLOCK2)
	box(x-wide/2-0.04,h,-wide/2-0.04,wide+0.08,0.07,wide+0.08,CREAM)
	if spike:
		var r := wide/2+0.01
		var top := Vector3(x,h+0.44,0)
		var c := [Vector3(x-r,h+0.07,r),Vector3(x+r,h+0.07,r),Vector3(x+r,h+0.07,-r),Vector3(x-r,h+0.07,-r)]
		for j in 4:
			var out: Vector3 = [Vector3.BACK,Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT][j]
			tri(c[j],c[(j+1)%4],top,CREAM,(out+Vector3.UP*0.55).normalized())

## Two leaves of grey bars over a closed foot, between block pillars. Always shut.
func _porton(a: Vector2,b: Vector2,hex := ZINC,spike := true,arch := 0.24,low := 0.72) -> void:
	_run(a,b,99.0,func(_i: int,w: float) -> void:
		var h := 2.0
		_pillar(0.23,h+0.35,0.46,spike)
		_pillar(w-0.23,h+0.35,0.46,spike)
		var x0 := 0.5
		var span := w-1.0
		box(x0-0.3,-0.45,-0.45,span+0.6,0.4,0.9,"grava")
		box(x0,0.09,-0.025,span,low,0.05,hex)
		box(x0,low+0.06,-0.035,span,0.05,0.07,hex)
		box(x0,1.42,-0.03,span,0.045,0.06,hex)
		box(x0+span/2-0.035,0.06,-0.04,0.07,h+arch-0.14,0.08,hex)
		var k := roundi(span/0.13)
		for j in k+1:
			var t := float(j)/k
			var top := h-0.12+arch*sin(PI*t)
			box(x0+t*(span-0.022),low+0.08,-0.011,0.022,top-low,0.022,hex)
		for j in 8:
			var t0 := j/8.0
			var t1 := (j+1)/8.0
			bar(Vector3(x0+t0*span,h-0.16+arch*sin(PI*t0),0),Vector3(x0+t1*span,h-0.16+arch*sin(PI*t1),0),0.05,0.05,hex))

# ---------------- plots ----------------
func _norte() -> void:
	_lay(LINDE,"camino",-0.084)
	# the kitchen garden, its furrows, the gravel by the shed, the lawn, the three drives
	_lay([Vector2(-711.6,696.2),Vector2(-697.0,702.0),Vector2(-703.2,738.0),Vector2(-721.0,732.8)],"labor")
	for i in 6:
		var t := 0.1+i*0.15
		var p := Vector2(-711.6,696.2).lerp(Vector2(-697.0,702.0),t)
		var q := Vector2(-721.0,732.8).lerp(Vector2(-703.2,738.0),t).lerp(p,0.16)
		var side := p.direction_to(q).orthogonal()*0.35
		_lay([p-side,p+side,q+side,q-side],"surco",-0.11)
	_lay([Vector2(-671.0,750.6),Vector2(-687.0,749.0),Vector2(-681.0,729.2),Vector2(-677.0,727.6),Vector2(-672.4,741.0)],"grava")
	_lay([Vector2(-679.0,787.4),Vector2(-698.6,783.6),Vector2(-696.6,771.0),Vector2(-683.6,770.6)],"cesped")
	_lay([Vector2(-700.4,784.2),Vector2(-708.0,781.6),Vector2(-703.6,763.4),Vector2(-696.6,766.2)],"cesped")
	_lay([Vector2(-717.0,778.6),Vector2(-722.0,777.0),Vector2(-713.4,745.8),Vector2(-708.6,747.4)],"grava")
	_lay([Vector2(-732.8,773.2),Vector2(-736.4,772.0),Vector2(-729.6,749.0),Vector2(-725.6,750.2)],"grava")
	_lay([Vector2(-760.6,763.4),Vector2(-764.6,762.0),Vector2(-756.6,738.0),Vector2(-752.8,739.4)],"grava")
	_pool(Vector2(-703.0,774.4),Vector2(0.27,-0.963),10.4,5.2)
	_pool(Vector2(-735.6,753.6),Vector2(0.24,-0.971),9.4,5.0)
	_pool(Vector2(-721.0,761.0),Vector2(0.31,-0.951),7.6,3.7)
	# east, along the track
	_run(NORTE[0],Vector2(-669.62,749.05),2.55,_blanca)
	_porton(Vector2(-669.62,749.05),Vector2(-671.0,754.2),ZINC,false,0.4,0.62)
	_run(Vector2(-671.0,754.2),NORTE[2],2.5,_seto_malla.bind([1,2,3,4,5,8]))
	_porton(NORTE[2],NORTE[3],ZINC,true,0.28,0.95)
	# south, along the lane
	_run(NORTE[3],Vector2(-704.2,783.27),2.5,_seto_malla.bind([]))
	_run(Vector2(-704.2,783.27),NORTE[4],2.2,_seto_malla.bind([0,1],false))
	_run(NORTE[4],Vector2(-717.0,779.32),2.8,_red.bind({}))
	_run(Vector2(-717.0,779.32),NORTE[5],2.9,_chapa.bind(ZINC))
	_run(NORTE[5],Vector2(-732.4,773.85),3.2,_paneles.bind(DARK))
	_porton(Vector2(-732.4,773.85),Vector2(-737.0,772.24),STEEL,true,0.1,1.2)
	_run(Vector2(-737.0,772.24),Vector2(-760.2,764.13),4.1,_tapia.bind(1.72,"brick",0x93563b))
	_porton(Vector2(-760.2,764.13),Vector2(-765.0,762.45),DARK,true,0.0,1.3)
	_run(Vector2(-765.0,762.45),NORTE[6],2.0,_tapia.bind(1.72,"brick",0x93563b))
	# west, against the pine plot, and the north lane
	_run(NORTE[6],NORTE[7],3.6,_tapia.bind(1.85,"enfoscado",BLOCK2))
	_run(NORTE[7],NORTE[8],4.0,_tapia.bind(1.85,"enfoscado",BLOCK2))
	_run(NORTE[8],NORTE[9],2.4,_seto)
	_run(NORTE[9],NORTE[10],4.0,_seto)
	_run(NORTE[10],NORTE[11],2.4,_seto)
	_run(NORTE[11],Vector2(-729.0,686.03),2.4,_seto)
	_porton(Vector2(-729.0,686.03),Vector2(-724.6,687.78),RUST,true,0.0,1.5)
	_run(Vector2(-724.6,687.78),NORTE[12],2.5,_chapa.bind(RUST))
	_run(NORTE[12],Vector2(-681.2,704.94),3.4,_tapia.bind(1.35,"enfoscado",WHITE))
	_porton(Vector2(-681.2,704.94),Vector2(-676.3,706.88),0x6d7f92,false,0.0,0.8)
	_run(Vector2(-676.3,706.88),NORTE[0],2.55,_blanca)
	# the party walls inside; the houses already close part of the long one
	for part in [[Vector2(-739.6,731.7),Vector2(-725.8,736.3)],[Vector2(-710.2,741.5),Vector2(-671.6,754.36)]]:
		_run(part[0],part[1],3.6,_tapia.bind(1.7,"enfoscado",BLOCK2),2.0)
	_run(Vector2(-711.2,694.6),Vector2(-722.4,735.6),2.4,_seto.bind(1.7),2.0)
	_run(Vector2(-735.9,771.6),Vector2(-728.6,749.6),3.6,_tapia.bind(1.7,"enfoscado",BLOCK2),2.0)
	_run(Vector2(-722.2,776.4),Vector2(-713.2,749.2),2.4,_seto.bind(1.8),2.0)
	_run(Vector2(-708.4,781.6),Vector2(-698.4,747.4),2.6,_seto.bind(1.8),2.0)
	_tower(Vector2(-685.4,790.3),0.32)
	_cabinet(Vector2(-681.8,791.0),Vector2(-0.96,0.28))

func _pinar() -> void:
	_lay([Vector2(-764.0,711.0),Vector2(-782.0,705.4),Vector2(-800.4,712.0),Vector2(-812.8,731.0),Vector2(-801.0,734.6),Vector2(-786.0,713.6)],"grava")
	_lay([Vector2(-767.0,760.8),Vector2(-774.6,759.0),Vector2(-770.8,739.6),Vector2(-765.4,741.6)],"cesped")
	_pool(Vector2(-763.2,731.6),Vector2(0.3,-0.954),10.0,4.6)
	_run(PINAR[4],PINAR[5],3.2,_tapia.bind(1.6,"brick",0x93563b))
	_porton(PINAR[5],Vector2(-780.6,758.33),DARK,true,0.18,0.9)
	_run(Vector2(-780.6,758.33),PINAR[6],3.7,_tapia.bind(1.6,"brick",0x93563b))
	_run(PINAR[6],PINAR[7],4.1,_tapia.bind(1.6,"brick",0x93563b))
	_run(PINAR[7],PINAR[8],4.1,_tapia.bind(1.45,"enfoscado",BLOCK2))
	_run(PINAR[8],PINAR[9],4.0,_tapia.bind(1.45,"enfoscado",BLOCK2))
	_run(PINAR[9],PINAR[10],3.1,_red.bind({}))
	_run(PINAR[10],Vector2(-797.6,685.9),3.1,_red.bind({}))
	_run(Vector2(-797.6,685.9),PINAR[0],3.9,_tapia.bind(1.7,"enfoscado",BLOCK2))

func _piscina() -> void:
	_pool(Vector2(-818.6,792.2),Vector2(0.965,0.262),13.0,7.6)
	_lay([Vector2(-812.0,806.6),Vector2(-799.4,806.4),Vector2(-804.6,824.0),Vector2(-822.0,818.6)],"grava")
	# the store at the corner stands on the lane's own line
	_run(Vector2(-804.2,756.55),Vector2(-797.6,758.95),3.4,_tapia.bind(1.6,"enfoscado",BLOCK2))
	_porton(Vector2(-797.6,758.95),Vector2(-793.0,760.62),STEEL,true,0.0,1.3)
	_run(Vector2(-793.0,760.62),PISCINA[1],3.3,_tapia.bind(1.6,"enfoscado",BLOCK2))
	_run(PISCINA[1],PISCINA[2],2.6,_seto.bind(1.8))
	_run(PISCINA[2],PISCINA[3],3.2,_red.bind({}))
	_run(PISCINA[3],PISCINA[0],2.6,_seto.bind(1.8))
	home()
	_box_solid(PISCINA[0],Vector2(-804.2,756.55))

func _huerta() -> void:
	_lay(CAMINO,"camino",-0.084)
	# Open fields west of the existing enclosure. Neither gate closes the lane.
	var plots := preload("res://scripts/fincas_palmos.gd").new()
	add_child(plots)
	plots.build(W)
	_lay([Vector2(-745.6,781.6),Vector2(-712.4,793.6),Vector2(-719.0,814.6),Vector2(-748.6,812.6),Vector2(-754.8,808.0)],"labor")
	for i in 5:
		var along := Vector2(-0.326,0.945)
		var a := Vector2(-744.0,784.0)+Vector2(0.945,0.326)*i*1.5
		var b := a+along*15.0
		var side := along.orthogonal()*0.42
		_lay([a-side,a+side,b+side,b-side],"cesped" if i%2==0 else "surco",-0.11)
	_lay([Vector2(-740.0,818.0),Vector2(-721.4,816.0),Vector2(-724.6,824.4),Vector2(-738.0,827.0)],"grava")
	# nets tied to the wires: blue along most of it, green at the corner by the fig tree
	_run(HUERTA[0],Vector2(-717.2,788.0),3.2,_red.bind({-1:"red_azul",9:"red_verde"}))
	_run(Vector2(-717.2,788.0),HUERTA[1],2.8,_red.bind({-1:"red_verde"}))
	_run(HUERTA[1],Vector2(-717.4,817.25),3.2,_red.bind({-1:"red_azul",0:"red_verde"}))
	_run(Vector2(-717.4,817.25),Vector2(-719.0,822.33),2.7,_chapa.bind(RUST))
	_run(Vector2(-719.0,822.33),HUERTA[2],3.2,_red.bind({3:"red_verde",4:"red_verde"}))
	_run(HUERTA[2],HUERTA[3],3.3,_red.bind({}))
	_run(HUERTA[3],Vector2(-763.9,827.7),3.3,_red.bind({}))
	_run(Vector2(-763.9,827.7),Vector2(-759.6,814.6),14.0,func(_i: int,_w: float) -> void: pass)
	_run(Vector2(-759.6,814.6),HUERTA[0],3.3,_red.bind({}))

## closed by a house of the map: the solid only
func _box_solid(a: Vector2,b: Vector2) -> void:
	var m := (a+b)*0.5
	solid(MapData.at(m,1.2),Vector3(a.distance_to(b),3.4,0.26),-(b-a).angle())

# ---------------- things ----------------
func _pool(c: Vector2,u: Vector2,length: float,wide: float) -> void:
	var y := -INF
	var v := u.orthogonal()
	for s in [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]:
		y = maxf(y,MapData.height(c+u*length*0.5*s.x+v*wide*0.5*s.y))
	face(c-u*(length*0.5+0.8),c+u*(length*0.5+0.8),y+0.02)
	var l := length+1.6
	var d := wide+1.6
	box(0,-0.8,-d/2,l,0.84,0.8,CREAM)
	box(0,-0.8,d/2-0.8,l,0.84,0.8,CREAM)
	box(0,-0.8,-d/2+0.8,0.8,0.84,wide,CREAM)
	box(l-0.8,-0.8,-d/2+0.8,0.8,0.84,wide,CREAM)
	box(0.8,-0.7,-wide/2,length,0.62,wide,0x3f8fc4)
	for x in [1.0,1.5]:
		bar(Vector3(x,-0.05,-wide/2+0.1),Vector3(x,0.75,-wide/2-0.1),0.04,0.04,ZINC)
	home()

## The lattice pole of the medium-voltage line at the corner, with its cross-arm and red insulators.
func _tower(p: Vector2,turn: float) -> void:
	var u := Vector2.from_angle(turn)
	face(p-u*0.5,p+u*0.5,MapData.height(p))
	var tall := 11.4
	var half := func(y: float) -> float: return lerpf(0.52,0.21,y/tall)
	box(-0.25,-0.5,-0.75,1.5,0.72,1.5,"grava")
	var rows := 13
	for j in rows:
		var y0 := 0.2+(tall-0.2)*j/rows
		var y1 := 0.2+(tall-0.2)*(j+1)/rows
		var a: float = half.call(y0)
		var b: float = half.call(y1)
		var lower := [Vector3(0.5-a,y0,a),Vector3(0.5+a,y0,a),Vector3(0.5+a,y0,-a),Vector3(0.5-a,y0,-a)]
		var upper := [Vector3(0.5-b,y1,b),Vector3(0.5+b,y1,b),Vector3(0.5+b,y1,-b),Vector3(0.5-b,y1,-b)]
		for k in 4:
			bar(lower[k],upper[k],0.075,0.075,STEEL)
			var n := (k+1)%4
			if j%2==0:
				bar(lower[k],upper[n],0.04,0.04,STEEL)
			else:
				bar(lower[n],upper[k],0.04,0.04,STEEL)
			bar(upper[k],upper[n],0.035,0.035,STEEL)
	for y in [tall-0.1,tall-1.35]:
		var arm := 1.55 if y>tall-1.0 else 1.05
		box(0.5-arm,y,-0.06,arm*2,0.11,0.12,STEEL)
		for x in [-arm+0.08,0.0,arm-0.14]:
			drum(Vector3(0.5+x,y-0.42,0.0),0.075,0.05,0.4,0x9c3a2c,8)
	box(0.18,tall-3.3,0.24,0.64,0.16,0.3,STEEL)
	for x in [0.24,0.45,0.66]:
		drum(Vector3(x,tall-3.12,0.4),0.05,0.05,0.42,0x9c3a2c,8)
		bar(Vector3(x,tall-3.2,0.42),Vector3(0.72,0.8,0.36),0.03,0.03,DARK)
	home()
	var y := MapData.height(p)
	solid(Vector3(p.x,y+2.0,p.y),Vector3(1.0,4.6,1.0),-turn)
	# Its line goes over the plots to a concrete post on the north lane.
	var q := Vector2(-706.4,690.4)
	var foot := MapData.at(q)
	drum(foot-Vector3.UP*0.5,0.17,0.11,10.4,0xb9b6ad,8)
	var across := p.direction_to(q).orthogonal()
	bar(foot+Vector3(across.x,0,across.y)*1.3+Vector3.UP*9.7,foot-Vector3(across.x,0,across.y)*1.3+Vector3.UP*9.7,0.1,0.1,STEEL)
	solid(foot+Vector3.UP*2.0,Vector3(0.36,4.6,0.36))
	for s in [-1.2,0.0,1.2]:
		var off := Vector3(across.x,0,across.y)*float(s)
		var a := MapData.at(p,tall-0.05)+off
		var b := foot+Vector3.UP*9.85+off
		var prev := a
		for k in range(1,11):
			var t := k/10.0
			var next := a.lerp(b,t)-Vector3.UP*5.2*t*(1.0-t)
			bar(prev,next,0.028,0.028,0x2b2a29)
			prev = next

## The whitewashed box of the transformer with its brown doors and the small meter beside it.
func _cabinet(p: Vector2,out: Vector2) -> void:
	var along := Vector2(out.y,-out.x)
	var y := MapData.height(p)
	face(p-along*0.72,p+along*0.72,y)
	box(0,-0.4,-1.1,1.44,1.72,1.1,"white")
	box(-0.07,1.32,-1.17,1.58,0.12,1.24,0xd4cfc2)
	for x in [0.24,0.75]:
		box(x,0.42,0.0,0.47,0.78,0.03,0x5e2c22)
		for j in 4:
			box(x+0.07,0.52+j*0.07,0.03,0.33,0.022,0.012,0x3f1d17)
	box(2.1,-0.3,-0.36,0.42,1.0,0.3,"white")
	box(2.16,0.36,-0.06,0.3,0.22,0.02,0x54585a)
	home()
	solid(Vector3(p.x-out.x*0.55,y+0.8,p.y-out.y*0.55),Vector3(1.5,2.0,1.2),-along.angle())

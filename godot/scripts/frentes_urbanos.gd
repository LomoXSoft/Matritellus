extends "res://scripts/casas.gd"
## Selected street faces of otherwise automatic blocks. Leave all the source
## walls in place for gameplay, occlusion, graffiti, lights and collision.
## Endpoints in bake order, looking from behind the wall (right to left).
const FACES := {
	Vector4(-350.3,-48.38,-345.48,-57.29): ["toledano_ocho",4.0],
	Vector4(455.49,-340.3,446.86,-340.25): ["suceso_ladrillo",5.5],
	Vector4(446.86,-340.25,446.81,-349.88): ["suceso_lateral",5.5],
	Vector4(465.34,-340.36,455.49,-340.3): ["suceso_panel",5.5],
	Vector4(471.35,-341.44,465.34,-340.36): ["suceso_medio",5.5],
	Vector4(484.94,-343.67,477.08,-342.24): ["suceso_remate",4.08],
	Vector4(477.08,-342.24,471.35,-341.44): ["suceso_este",5.5],
	Vector4(-520.67,-404.08,-528.01,-404.24): ["mag_crema",7.18],
	Vector4(87.48,57.25,92.34,58.42): ["salvador_low",4.08],
	Vector4(-50.43,-50.16,-56.35,-53.85): ["colon_slope",6.94],
	Vector4(-35.92,20.86,-32.75,25.05): ["cervantes_pair",7.02],
	Vector4(-32.75,25.05,-30.91,30.21): ["cervantes_tall",10.12],
	Vector4(204.85,-526.37,209.64,-523.81): ["triunfo_side",3.76],
	Vector4(-546.58,127.59,-548.88,131.42): ["rollo_side",3.84],
	Vector4(-598.3,88.22,-600.07,90.89): ["pedro_side",4.0],
	Vector4(201.29,-521.57,204.85,-526.37): ["triunfo_end",3.76],
	Vector4(58.38,376.66,59.13,371.96): ["extremadura_end",6.86],
	Vector4(-452.3,-21.23,-448.04,-21.26): ["monjas_end",3.68],
	Vector4(-327.02,-377.51,-331.35,-379.83): ["comisario_infill",4.0],
	Vector4(-162.69,-603.9,-161.37,-608.56): ["cerro_dos",3.92],
	Vector4(-161.37,-608.56,-160.15,-612.86): ["cerro_cuatro",4.08],
	Vector4(-157.68,-621.57,-156.5,-625.74): ["cerro_ocho",4.08],
	Vector4(-169.05,-627.68,-170.35,-623.26): ["cerro_tres",3.6],
	Vector4(-548.92,123.76,-546.58,127.59): ["rollo_turn",3.84],
	Vector4(-554.2,120.77,-548.92,123.76): ["rollo_wall",3.84],
	Vector4(-602.73,83.54,-598.3,88.22): ["pedro_brick",4.0],
	Vector4(-607.4,78.62,-602.73,83.54): ["pedro_hedge",3.6],
	Vector4(-327.91,-576.99,-328.95,-572.09): ["dulcinea_nave",4.08],
	Vector4(-333.45,-525.65,-329.93,-521.85): ["cipreses_ochre",9.88],
	Vector4(99.38,-679.27,92.85,-677.98): ["estrella_chaflan",4.08],
	Vector4(100.35,-680.79,99.38,-679.27): ["estrella_east",4.08],
	Vector4(92.85,-677.98,90.97,-679.15): ["estrella_west",4.08],
	Vector4(676.78,181.85,667.52,179.89): ["ana_109",4.0],
	Vector4(667.52,179.89,669.18,172.09): ["ana_return",4.0],
	Vector4(-435.34,-451.24,-438.71,-443.31): ["comisario_stone",4.08],
	Vector4(522.54,587.66,528.88,590.01): ["fernando_side",3.84],
	Vector4(61.71,15.14,69.74,18.41): ["colon_salvador",6.94],
	Vector4(-432.45,-430.46,-428.63,-440.62): ["quijote_dos",6.94],
	Vector4(716.92,91.18,714.35,94.76): ["alegria_reja",3.6],
	Vector4(748.62,-17.67,748.25,-22.71): ["maria_porton",3.92],
	Vector4(754.17,-16.43,748.62,-17.67): ["rafael_tapia",3.92],
	Vector4(191.08,73.25,186.98,71.82): ["sa_portal",6.86],
	Vector4(695.22,209.85,720.68,214.88): ["sa_galerias",13.06],
	Vector4(801.11,0.82,801.12,-3.47): ["mgt_cochera",6.86],
	Vector4(801.68,4.89,801.58,0.81): ["mgt_porche",6.86],
}
const METAL := 0x332a28
const SAND := 0xd3a87a
const BLUE := 0x456577
const CHALK := 0xe9e3d6
const PLINTH := 0x92664e

static func select_face(targets: Dictionary, ends: Vector4, h: float, y: float) -> bool:
	if Calles.FRONTS.has(ends):
		var face: Array = Calles.FRONTS[ends]
		return is_equal_approx(h,face[2]) and is_equal_approx(y,face[3])
	if not FACES.has(ends):
		return false
	var rule: Array = FACES[ends]
	if not is_equal_approx(h,rule[1]):
		return false
	var start := Vector2(ends.z,ends.w)
	var span := Vector2(ends.x,ends.y)-start
	var axis := span.normalized()
	targets[rule[0]] = {"id":rule[0],"o":[start.x,start.y],"u":[axis.x,axis.y],
		"len":span.length(),"base":y,"h":h}
	return true

func _roof_edge(y: float, depth: float, timber := false, span := -1.0) -> void:
	if span<0:
		span = length
	# Seat the extended fascia inside the tile lip rather than leaving
	# two coplanar faces at the junction.
	box(0,y-0.18,-0.01,span,0.16 if span>length else 0.145,depth,0x75503a)
	box(0,y-0.035,-0.01,span,0.062,depth+0.03,"tiles")
	var count := roundi(span/0.198)
	for i in count:
		box((i+0.5)*span/count-0.071,y-0.054,depth-0.09,0.142,0.112,0.15,0xb65c39)
	if timber:
		for i in 9:
			box(0.13+i*(span-0.35)/8.0,y-0.31,0,0.095,0.135,depth-0.04,0x553320)

func _cab(x: float, y: float, w: float, h: float) -> void:
	box(x,y,0.003,w,h,0.05,0x887565)
	box(x+0.023,y+0.023,0.05,w-0.046,h-0.046,0.02,0xdedacc)
	for i in 3:
		box(x+w*(0.16+i*0.25),y+h-0.15,0.068,w*0.16,0.084,0.014,0x625448)

func _rail(x: float, w: float, z: float, y: float, h: float, colour: int) -> void:
	for offset in [0.07,h-0.055]:
		box(x,y+offset,z,w,0.044,0.045,colour)
	var count := roundi(w/0.123)
	for i in range(count+1):
		box(x+i*(w-0.024)/count,y,z+0.004,0.024,h,0.027,colour)

func _sa_portal() -> void:
	# Two shuttered lights above a split vestibule. Both landings are
	# set back into the existing block, well behind the pavement line.
	var w := length
	wall(0,w,3.3,top,0,0.29,[Rect2(0.69,4.18,w-1.38,1.58)],"brick_red")
	window(0.69,4.18,w-1.38,1.58,0,1.0,0x704531,0xd3d1c6)
	box(0.62,4.09,0,w-1.24,0.08,0.17,0x7d5746)
	_roof_edge(top,0.62,true)
	box(0,3.26,-0.33,w,0.064,0.38,0x785142)
	box(0,3.44,0,w,0.033,0.036,METAL)
	for x in [0,w-0.2]:
		box(x,FOOT,-2.62,0.2,3.31-FOOT,2.63,CHALK)
	box(0,3.16,-2.64,w,0.14,2.4,0xb2aaa0)
	box(0.12,FOOT,-2.72,w-0.24,3.3-FOOT,0.16,0x95877d)
	for i in 4:
		box(0.19,FOOT,-2.57,2.05,0.215+0.179*i-FOOT,2.53-i*0.327,0xb3a99a)
		box(0.19,0.173+0.179*i,-0.18-i*0.327,2.05,0.048,0.16,CHALK)
	box(0.62,0.748,-2.565,1.08,2.17,0.12,0x583524)
	box(0.7,0.816,-2.44,0.92,1.98,0.035,0x794731)
	box(1.47,1.68,-2.402,0.078,0.083,0.071,0xbe9b53)
	box(2.46,0.06,-2.56,0.79,2.4,0.09,0x36302b)
	window(3.34,1.55,0.69,0.8,-2.26,0.05)
	grille(3.34,1.55,0.69,0.8,-2.42)
	box(2.23,FOOT,-2.6,w-2.42,0.07-FOOT,2.6,0x81786b)
	_rail(2.24,w-2.43,-0.09,0.07,1.27,BLUE)
	for i in 12:
		box(2.23,0.07,-0.1-i*0.133,0.036,1.27,0.033,BLUE)
	box(2.217,1.29,-1.62,0.063,0.057,1.61,BLUE)
	box(3.07,0.63,-0.043,0.24,0.125,0.036,0x82989d)
	box(3.17,0.073,-0.06,0.044,1.25,0.059,BLUE)

func _mgt_cochera() -> void:
	var cx := length*0.5
	var ochre := "r"+str(SAND)
	wall(0,length,FOOT,top,0,0.28,[Rect2(cx-1.42,FOOT,2.84,3.13-FOOT),Rect2(cx-0.86,3.99,1.72,2.08)],ochre)
	for x in [0,cx+1.42]:
		box(x,FOOT,0,cx-1.42,0.98-FOOT,0.033,PLINTH)
	for x in [cx-0.99,cx+0.86]:
		box(x,3.99,0,0.13,2.2,0.06,0x77533e)
	box(cx-0.86,6.07,0,1.72,0.12,0.06,0x77533e)
	window(cx-0.86,3.99,1.72,2.08,0,0.37,CHALK,0xe0ded2)
	balcony(cx,3.99,1.96,0,0.39,METAL)
	box(cx-1.42,FOOT,-0.29,2.84,3.145-FOOT,0.063,0x392827)
	for i in 29:
		box(cx-1.405+i*0.098,FOOT,-0.222,0.022,2.74-FOOT,0.023,0x523c30)
	box(cx-1.39,2.75,-0.218,2.78,0.31,0.034,0x667277)
	for i in 19:
		box(cx-1.37+i*0.15,2.74,-0.18,0.029,0.35,0.031,METAL)
	box(cx+0.39,FOOT,-0.197,0.05,2.51-FOOT,0.05,METAL)
	box(cx+1.17,0.94,-0.199,0.12,0.038,0.08,0xc3aa6c)
	box(cx-1.57,3.128,-0.01,3.14,0.202,0.137,"w"+str(0x573724))
	box(length-0.52,1.3,0,0.32,0.269,0.143,0x653525)
	box(length-0.48,1.46,0.14,0.24,0.03,0.02,METAL)
	_roof_edge(top,0.42)

func _mgt_porche() -> void:
	var paint := "r"+str(0xdeb88b)
	# The survey sets the loggia back by half a metre. Close the return
	# to the garage but keep the covered space within the blocked lot.
	box(-0.027,FOOT,0,0.07,top-FOOT,0.51,paint)
	wall(0,length,3.32,top,0,0.276,[Rect2(0.81,4.27,1.27,1.37)],paint)
	window(0.81,4.27,1.27,1.37,0,0.28,CHALK,0xd3cdc3)
	for x in [0.705,2.08]:
		box(x,4.27,0,0.105,1.49,0.072,0x956e4e)
	box(0.81,5.64,0,1.27,0.12,0.072,0x956e4e)
	_roof_edge(top,0.36)
	_roof_edge(3.43,0.43)
	box(0,FOOT,-1.69,length,3.36-FOOT,0.11,0x84604b)
	for x in [0,length-0.26]:
		box(x,FOOT,-1.6,0.26,3.32-FOOT,1.6,paint)
	box(0,3.19,-1.65,length,0.14,1.68,0x805b41)
	box(1.43,FOOT,-1.59,1.11,2.58-FOOT,0.085,0x452a22)
	box(0.25,FOOT,-1.61,length-0.5,0.06-FOOT,1.55,0xad9986)
	for side in [-1,1]:
		var edge := 0.26 if side<0 else length-0.26
		var x := 0.0 if side<0 else length*0.5+0.47
		var w := length*0.5-0.47
		box(x,FOOT,-0.18,w,0.742-FOOT,0.208,PLINTH)
		box(x,0.74,-0.195,w,0.09,0.27,0xb99471)
		_rail(x+(0.26 if side<0 else 0.0),w-0.26,-0.077,0.82,2.36,METAL)
		# Rounded shoulders of the opening under the tiled canopy.
		for i in 10:
			var a := PI*i/20.0
			var b := PI*(i+1)/20.0
			var p := Vector3(edge-side*0.55*(1-cos(a)),2.65+0.55*sin(a),0)
			var q := Vector3(edge-side*0.55*(1-cos(b)),2.65+0.55*sin(b),0)
			quad(p,q,Vector3(q.x,3.24,0),Vector3(p.x,3.24,0),paint,Vector3.BACK)
	var cx := length*0.5
	_rail(cx-0.47,0.94,-0.076,0.05,3.14,METAL)
	box(cx-0.47,0.045,-0.088,0.94,0.738,0.061,0x49332b)
	for i in 3:
		for j in 3:
			box(cx-0.413+0.293*i,0.1+0.22*j,-0.027,0.24,0.164,0.028,0x654638)
	_cab(length-0.76,0.21,0.61,0.7)

func _sa_galerias() -> void:
	# Two bays of flats, with a central passage and a tiled shop base.
	# Preserve the height of the baked roof, not the four repeated storeys.
	var w := length
	var brick := "brick"
	var dark := 0x4a362c
	for span in [[0,3.54],[3.54,5.25],[5.25,8.06],[8.06,11.23],[11.23,14.67],[14.67,18.3],[18.3,20.44],[20.44,w]]:
		var x: float = span[0]
		var width: float = span[1]-x
		var bottom := _ground(x,0,0.07).y
		var lobby := x in [3.54,11.23,18.3]
		var d := 1.41 if lobby else 0.22
		box(x,FOOT,-d-0.09,width,4.14-FOOT,0.092,0x382e2b if lobby else 0x283e45)
		box(x,FOOT,-d,0.13,4.14-FOOT,d+0.03,0xb4ada0)
		if lobby:
			box(x+width-0.12,FOOT,-d,0.12,4.14-FOOT,d,0x9c988e)
			box(x,bottom-0.08,-d,width,0.09,d,0x918679)
			box(x,3.87,-d,width,0.25,d,0x938776)
			if x==11.23:
				for i in 18:
					box(x+0.11,0.16+0.182*i,-1.34,width-0.22,0.15,0.12,0x495152)
			else:
				box(x+width-1.24,bottom,-d+0.01,1.0,2.77,0.09,0x685043)
				box(x+width-1.17,bottom+0.14,-d+0.1,0.86,2.38,0.035,0x56696b)
				box(x+width-1.09,bottom+1.01,-d+0.134,0.044,0.39,0.04,CHALK)
				box(x+0.21,1.54,-d+0.015,0.24,0.42,0.085,0xc0ad8e)
		else:
			box(x,FOOT,-d,width,0.98-FOOT,d+0.016,0xb1b1a6)
			var count := ceili(width/1.26)
			for i in count:
				var pos := x+width*i/count
				box(pos,0.98,-0.21,0.048,2.86,0.138,0x646960)
				if i%2==1:
					box(pos+0.05,1,-0.195,width/count-0.06,2.82,0.025,0x445556)
			for h in [0.98,3.79]:
				box(x,h,-0.215,width,0.072,0.251,0x747970)
			for h in [0.17,0.57]:
				box(x,h,0.016,width,0.014,0.01,0x837f76)
	box(w-0.13,FOOT,-0.213,0.13,4.11-FOOT,0.23,0xb4ada0)
	box(0,3.84,-0.25,w,0.34,0.32,0xd7d0bc)
	box(0,4.18,-0.25,w,0.146,0.45,dark)
	var apertures := []
	for i in 12:
		var cx := 1.38+i*(w-2.76)/11.0
		var tall := i in [0,2,4,5,6,8,9,11]
		var sw := 1.24 if tall else 1.06
		var y := 4.93 if tall else 5.61
		var x := cx-sw/2
		apertures.append(Rect2(x,y,sw,7.37-y))
		window(x,y,sw,7.37-y,0,[0.95,0.3,0.59,0.84,0.11][i%5],dark,0x523e32)
		if tall:
			_rail(x-0.015,sw+0.03,0.015,y,1.08,METAL)
	wall(0,w,4.32,8.26,0,0.284,apertures,brick)
	apertures.clear()
	for i in 6:
		var sw := (w-1.3)/6.0-0.62
		var x := 0.96+i*(w-1.3)/6.0
		apertures.append(Rect2(x,8.75,sw,2.73))
		box(x,8.73,-0.948,sw,2.81,0.1,0x754533)
		for edge in [x,x+sw-0.066]:
			box(edge,8.735,-0.884,0.066,2.78,0.62,0x835337)
		for y in [8.71,11.48]:
			box(x,y,-0.89,sw,0.05,0.944,0xb39875)
		window(x+sw*0.49,8.76,1.48,2.51,-0.56,0.42+0.24*(i%3),dark,0x44332b)
		_rail(x,sw,-0.048,8.76,1.07,METAL)
	wall(0,w,8.26,top,0,0.29,apertures,brick)
	for x in [0.05,11.07,w-0.16]:
		box(x,4.23,0,0.097,top-4.41,0.105,dark)
		for y in [4.86,7.11,10.05,12.12]:
			box(x-0.018,y,0,0.132,0.061,0.136,METAL)
	_roof_edge(top,0.54)

# The back of the Salvador flats. Match their brick, grille and basement
# vents, without repeating the tavern or making a second street entrance.
func _colon_salvador() -> void:
	var brick := "brick_brown"
	var low := []
	var high := []
	for i in 3:
		var x := length*(i+0.5)/3.0
		low.append(Rect2(x-0.795,1.08,1.59,1.58))
		high.append(Rect2(x-0.927,4.23,1.854,1.64))
		window(x-0.795,1.08,1.59,1.58,0,0.68 if i==0 else 0.25,0x43332a,0xb6b09b)
		grille(x-0.795,1.08,1.59,1.58,0,0.047)
		window(x-0.927,4.23,1.854,1.64,0.185,[0.81,0.22,0.53][i],CHALK,0xebe4d6)
		box(x-0.96,5.87,0.186,1.92,0.12,0.053,0x835338)
		box(x-0.78,0.166,0.068,1.56,0.317,0.03,0x352f2a)
		for j in 3:
			box(x-0.78,0.2+0.091*j,0.1,1.56,0.026,0.029,0x72695f)
	box(0,FOOT,-0.27,length,0.68-FOOT,0.34,"r"+str(0xb9ac9c))
	box(0,0.65,0,length,0.067,0.122,0xb59472)
	wall(0,length,0.68,3.37,0,0.28,low,brick)
	box(0,3.31,-0.25,length,0.14,0.47,0x73513a)
	wall(0,length,3.45,top,0.185,0.47,high,brick)
	box(0,top-0.13,0.18,length,0.138,0.14,0xb99478)
	box(0,top-0.18,0.18,length,0.05,0.106,METAL)

# The narrow brick reveals and upper lights face the uphill street.
# Keep the entrance flush with the sloping foot of the wall.
func _quijote_dos() -> void:
	var ochre := "r"+str(0xd8c098)
	var frame := 0x553826
	var jamb := 3.64
	var entry := Rect2(jamb,FOOT,1.34,2.52-FOOT)
	var low := [Rect2(0.65,0.96,1.58,1.38),Rect2(8.13,0.69,1.96,1.4)]
	var upper := [Rect2(0.89,3.98,1.18,1.89),Rect2(3.14,4.51,0.56,1.36),Rect2(4.88,4.51,0.56,1.36)]
	wall(0,length,FOOT,top,0,0.282,[entry]+low+upper,ochre)
	for r: Rect2 in low:
		window(r.position.x,r.position.y,r.size.x,r.size.y,0,0.32,frame,0x775135)
		grille(r.position.x,r.position.y,r.size.x,r.size.y,0,0.09)
		box(r.position.x-0.048,r.end.y+0.01,0,r.size.x+0.096,0.061,0.159,0x976541)
	for r: Rect2 in upper:
		window(r.position.x,r.position.y,r.size.x,r.size.y,0,0.52,frame,0x60402a)
	balcony(1.48,3.98,1.42,0,0.27,METAL)
	# The plinth steps down to the corner. Use sloped trim across the long run.
	for span in [[0.0,jamb-0.51],[entry.end.x+0.51,length]]:
		var x: float = span[0]
		var w: float = span[1]-x
		var y := 0.785-0.05*x
		var fall := 0.05*w
		var a := Vector3(x,y,0.036)
		var b := Vector3(x+w,y-fall,0.036)
		quad(Vector3(x,FOOT,0.036),Vector3(x+w,FOOT,0.036),b,a,"brick_red",Vector3.BACK)
		quad(a,b,b-Vector3.BACK*0.04,a-Vector3.BACK*0.04,0xbb976f,Vector3.UP)
		_bar(Vector2(x,y),Vector2(x+w,y-fall),0.05,0.046,0xac855b)
	for x in [jamb-0.51,entry.end.x]:
		box(x,FOOT,0,0.51,3.37-FOOT,0.093,"brick_red")
	box(jamb,2.52,0,entry.size.x,0.85,0.093,"brick_red")
	box(jamb,FOOT,-0.318,entry.size.x,2.52-FOOT,0.08,0x3e291c)
	for i in 2:
		var x := jamb+0.055+0.65*i
		for j in 10:
			box(x+0.054*j,FOOT,-0.236,0.049,2.43-FOOT,0.031,0x70462c if j%3 else 0x603824)
		box(jamb+0.58+0.146*i,1.0,-0.204,0.04,0.218,0.055,0xc0a16c)
	var a := _ground(jamb,0.104,0.052)
	var b := _ground(entry.end.x,0.104,0.052)
	quad(a,b,b-Vector3.BACK*0.41,a-Vector3.BACK*0.41,0xc2b09a,Vector3.UP)
	box(0,top-0.19,0,length,0.11,0.106,0xba946e)
	box(0,top-0.08,0,length,0.085,0.151,0x9e7957)
	box(0,3.36,0,length,0.026,0.032,0x362f27)

# Ochre render with the diagonal tiled skirt and painted grille on Alegria.
func _alegria_reja() -> void:
	var paint := "r"+str(0xf4f2e8)
	var teal := 0x409489
	var x := length*0.5-0.592
	var y := 1.28
	var w := 1.184
	var h := 1.39
	box(0,FOOT,-0.29,length,1.124-FOOT,0.343,"r"+str(0x9f4f31))
	box(0,1.096,0,length,0.07,0.091,0x733c2a)
	for i in 15:
		var dx := length/15.0
		for j in 4:
			var a := Vector2(i*dx,j*0.27)
			var b := Vector2((i+1)*dx,(j+1)*0.27)
			if (i+j)%2==0:
				_bar(a,b,0.061,0.014,0x753a22)
			else:
				_bar(a+Vector2(dx,0),b-Vector2(dx,0),0.061,0.014,0x753a22)
	wall(0,length,1.12,top,0,0.282,[Rect2(x,y,w,h)],paint)
	window(x,y,w,h,0,0.42,CHALK,0xbfb8a2)
	for edge in [x-0.12,x+w]:
		box(edge,y,0,0.12,h+0.12,0.055,0xaf5837)
		for j in 4:
			box(edge-0.05,y+0.027+0.38*j,0,0.216,0.177,0.078,0xbd6641)
	box(x,y+h,0,w,0.12,0.055,0xaf5837)
	for i in 9:
		box(x+0.144*i,y,0.092,0.027,h,0.024,teal)
	for at in [0,0.225,1.15,1.362]:
		box(x,y+at,0.069,w,0.028,0.058,teal)
	for i in 4:
		for j in [0.111,1.256]:
			var mid := Vector2(x+0.16+i*0.288,y+j)
			for k in [-1,1]:
				for l in [-1,1]:
					_bar(mid+Vector2(0.122*k,0),mid+Vector2(0,0.096*l),0.125,0.022,teal)
	box(0,top-0.13,0,length,0.071,0.094,0xdac6a0)

# Two sides of the same low corner garage. Keep the corner and the
# existing roof. The dark green sheet gate belongs on the short front.
func _maria_porton() -> void:
	var concrete := "r"+str(0x9b9b8e)
	var leaf := 3.64
	var x := (length-leaf)*0.5
	wall(0,length,FOOT,top,0,0.277,[Rect2(x,FOOT,leaf,2.978-FOOT)],concrete)
	box(x,FOOT,-0.287,leaf,2.978-FOOT,0.077,0x20382d)
	for i in 47:
		var step := leaf/47.0
		box(x+step*i,FOOT,-0.208,step-0.017,2.894-FOOT,0.045,0x2d523e)
		box(x+step*i,FOOT,-0.169,0.014,2.88-FOOT,0.016,0x385d47)
	for edge in [x,x+leaf-0.072,x+leaf*0.5-0.038]:
		box(edge,FOOT,-0.149,0.072,2.96-FOOT,0.045,0x1d3f32)
	box(x,2.9,-0.154,leaf,0.077,0.057,0x1d3f32)
	box(x+leaf*0.5+0.089,0.97,-0.15,0.161,0.049,0.087,0x282f29)
	var a := _ground(x,0.072,0.043)
	var b := _ground(x+leaf,0.072,0.043)
	quad(a,b,b-Vector3.BACK*0.32,a-Vector3.BACK*0.32,0xb4ada4,Vector3.UP)
	box(0,top-0.118,0,length,0.127,0.114,0xb7b4a1)
	for edge in [0,length-x]:
		box(edge,FOOT,0,x,0.37-FOOT,0.033,"r"+str(0x787970))

func _rafael_tapia() -> void:
	var x := length-1.54
	var width := 0.714
	var pale := "r"+str(0xdddaca)
	var mortar := "r"+str(0x979789)
	box(0,FOOT,-0.232,length,0.329-FOOT,0.26,"r"+str(0x86867b))
	wall(0,length,0.324,2.81,0,0.264,[Rect2(x,1.56,width,0.84)],pale)
	box(0,2.81,-0.28,length,top-2.81,0.292,mortar)
	for i in 5:
		box(0,2.85+0.207*i,0.013,length,0.013,0.012,0x787971)
		for j in 9:
			box(0.11+0.24*(i%2)+j*0.61,2.865+0.207*i,0.013,0.012,0.183,0.011,0x787971)
	box(x,1.56,-0.272,width,0.84,0.037,0x383731)
	grille(x,1.56,width,0.84,0,0.035)
	box(0,top-0.118,0,length,0.127,0.114,0xb7b4a1)
	box(0,0.33,0,0.14,2.53,0.031,mortar)

# Two roofs need a new envelope. Omit only the matching visual primitives,
# never the walls or roof data used by the rest of the town.
const CIP_FLAT := [21.21,2.0,-336.28,-518.37,-335.92,-518.96,-337.12,-519.69,
	-333.45,-525.65,-329.93,-521.85,-333.22,-516.5,-334.41,-517.22,
	-335.67,-515.18,-335.23,-516.09,-336.16,-516.66,-335.43,-517.85]
const NAVE_GABLE := [-337.51,-578.52,20.84,4.9,0.413,17.32,0.0]
const CIP_END := Vector4(-333.45,-525.65,-329.93,-521.85)
const NAVE_END := Vector4(-327.91,-576.99,-328.95,-572.09)
const NAVE_RING := [-327.91,-576.99,-328.95,-572.09,-347.99,-580.44,-346.06,-584.95]

static func _front_edges(coords: Array, first: int, height: float) -> Dictionary:
	var edges := {}
	for i in range(first,coords.size(),2):
		var j := first if i+2==coords.size() else i+2
		edges[Vector4(coords[i],coords[i+1],coords[j],coords[j+1])] = height
	return edges

static func _intact(style: int, edges: Dictionary) -> bool:
	var w: Array = MapData.walls[style]
	var found := 0
	for i in range(0,w.size(),7):
		var ends := Vector4(w[i],w[i+1],w[i+2],w[i+3])
		if edges.has(ends) and is_equal_approx(edges[ends],w[i+4]):
			found += 1
	return found==edges.size()

static func roof_walls() -> Dictionary:
	var result := {}
	if MapData.town != "":
		return result
	if MapData.roofs_flat.has(CIP_FLAT):
		var cip := _front_edges(CIP_FLAT,2,9.88)
		for edge in [Vector4(-334.9,-527.21,-333.45,-525.65),Vector4(-329.93,-521.85,-329.58,-521.48),
				Vector4(-329.58,-521.48,-328.59,-520.41),Vector4(-338.86,-520.76,-334.9,-527.21),
				Vector4(-328.59,-520.41,-330.58,-517.18),Vector4(-330.58,-517.18,-332.85,-513.46)]:
			cip[edge] = 6.78
		if _intact(0,cip):
			result.merge(cip)
	if MapData.roofs_gable.has(NAVE_GABLE):
		var nave := _front_edges(NAVE_RING,0,4.08)
		if _intact(3,nave):
			result.merge(nave)
	if _intact(2,Rollo.sides()):
		result.merge(Rollo.sides())
	return result

var covered_area := 0.0
var footprint_area := 0.0

func _ring_for(coords: Array, first: int) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in range(first,coords.size(),2):
		ring.append(_local(Vector2(coords[i],coords[i+1])))
	for i in ring.size():
		footprint_area += ring[i].cross(ring[(i+1)%ring.size()])*0.5
	footprint_area = absf(footprint_area)
	return ring

func _tile_plane(pts: PackedVector3Array, town_uv := false, material := "tiles") -> void:
	var shape := PackedVector2Array()
	for pt in pts:
		shape.append(Vector2(pt.x,pt.z))
	var idx := Geometry2D.triangulate_polygon(shape)
	for k in range(0,idx.size(),3):
		var a := pts[idx[k]]
		var b := pts[idx[k+1]]
		var c := pts[idx[k+2]]
		var norm := (b-a).cross(c-a)
		covered_area += absf(norm.y)*0.5
		if norm.y<0:
			norm = -norm
		var uv := []
		for v: Vector3 in [a,b,c]:
			uv.append((spot(v.x,v.z) if town_uv else Vector2(v.x,v.z))/1.6)
		tri(a,b,c,material,norm.normalized(),uv)

func _reveal(a: Vector3,b: Vector3,y: float,mat) -> void:
	var n := Vector3(b.z-a.z,0,a.x-b.x).normalized()
	quad(Vector3(a.x,y,a.z),Vector3(b.x,y,b.z),b,a,mat,n)

func _driveway(x: float,w: float,depth: float) -> void:
	var a := _ground(x,0.063,0.041)
	var b := _ground(x+w,0.063,0.041)
	quad(a,b,b-Vector3.BACK*depth,a-Vector3.BACK*depth,0xb6aea1,Vector3.UP)
	_reveal(b,a,FOOT,0x96897d)

func _sheet_gate(x: float,w: float,h: float,tint: int) -> void:
	box(x,FOOT,-0.295,w,h-FOOT,0.081,tint)
	var count := roundi(w/0.115)
	for i in count:
		box(x+i*w/count,FOOT,-0.215,0.018,h-FOOT,0.024,0x423e32)
	box(x+w*0.5-0.032,FOOT,-0.2,0.064,h-FOOT,0.065,METAL)
	box(x+w*0.5+0.07,0.94,-0.19,0.173,0.039,0.093,METAL)
	_driveway(x,w,0.38)

func _dulcinea_nave() -> void:
	var brick := "brick_red"
	var ring := _ring_for(NAVE_RING,0)
	var pts := PackedVector3Array()
	for q in ring:
		pts.append(Vector3(q.x,top,q.y))
	var apex := pts[0].lerp(pts[1],0.5)+Vector3.UP*1.35
	var back := pts[2].lerp(pts[3],0.5)+Vector3.UP*1.35
	_tile_plane(PackedVector3Array([pts[0],apex,back,pts[3]]))
	_tile_plane(PackedVector3Array([apex,pts[1],pts[2],back]))
	tri(pts[0],apex,pts[1],brick,Vector3.BACK)
	tri(pts[2],back,pts[3],brick,Vector3(pts[3].z-pts[2].z,0,pts[2].x-pts[3].x).normalized())
	var gate := Rect2(0.79,FOOT,length-1.58,3.13-FOOT)
	wall(0,length,FOOT,top,0,0.28,[gate],brick)
	_sheet_gate(gate.position.x,gate.size.x,gate.end.y,0x927547)
	box(0.54,3.13,0,length-1.08,0.22,0.129,0x988474)
	for edge in [0,length-0.79]:
		box(edge,FOOT,0,0.79,0.61-FOOT,0.035,0x978679)
	_cab(0.16,1.19,0.42,0.62)
	for i in range(1,4):
		var a := pts[i]
		var b := pts[(i+1)%4]
		var n := Vector3(b.z-a.z,0,a.x-b.x).normalized()
		_reveal(a,b,FOOT,brick)
		var lower := Vector3.UP*0.61
		var p := Vector3(a.x,0,a.z)+n*0.022
		var q := Vector3(b.x,0,b.z)+n*0.022
		_reveal(p+lower,q+lower,FOOT,0x978679)
		if i!=2:
			for j in 6:
				var u0 := p.lerp(q,(j+0.38)/6.0)
				var u1 := p.lerp(q,(j+0.63)/6.0)
				_reveal(u0+Vector3.UP*3.62,u1+Vector3.UP*3.62,3.19,0x42312a)
				for k in 3:
					var v := Vector3.UP*(3.28+0.117*k)+n*0.017
					quad(u0+v,u1+v,u1+v+Vector3.UP*0.029,u0+v+Vector3.UP*0.029,0x977153,n)
	for side in [0,1]:
		var start := pts[side]
		var line := Vector2(start.x,start.y)
		var end := Vector2(apex.x,apex.y)
		_bar(line,end,0.024,0.14,0x8c4a31)
		for j in 16:
			var at := line.lerp(end,(j+0.5)/16.0)
			box(at.x-0.073,at.y-0.065,-0.06,0.146,0.12,0.18,0xb85d3e)
	for j in 5:
		box(length/2-0.465,3.637+0.096*j,0,0.93,0.065,0.023,0x44332c)
		for k in 6:
			box(length/2-0.432+k*0.153,3.636+0.096*j,0.021,0.04,0.074,0.016,0xa65534)

func _cipreses_ochre() -> void:
	var ochre := "r"+str(0xe4bf6c)
	var plinth := "r"+str(0xa67747)
	var ring := _ring_for(CIP_FLAT,2)
	var pts := PackedVector3Array()
	for q in ring:
		pts.append(Vector3(q.x,6.845-0.174*q.y,q.y))
	_tile_plane(pts)
	for i in pts.size():
		if i==3: # public front below
			continue
		var start := pts[i]
		var end := pts[(i+1)%pts.size()]
		# Interior party walls terminate behind the porch and garage.
		if i==2 or i==4:
			var cut := start.lerp(end,(-1.36-start.z)/(end.z-start.z))
			_reveal(start if i==4 else cut,cut if i==4 else end,3.37,ochre)
			if i==2:
				end = cut
			else:
				start = cut
		_reveal(start,end,FOOT,ochre)
	# The two cadastral wings share a nearly straight frontage.
	var left := _local(Vector2(-328.59,-520.41)).x
	var right := _local(Vector2(-334.9,-527.21)).x
	for pair in [[Vector2(-338.86,-520.76),Vector2(-334.9,-527.21),6.83],
			[Vector2(-328.59,-520.41),Vector2(-330.58,-517.18),6.68],
			[Vector2(-330.58,-517.18),Vector2(-332.85,-513.46),6.78]]:
		var v := _local(pair[0])
		var w := _local(pair[1])
		var n := Vector3(w.y-v.y,0,v.x-w.x).normalized()
		var a := Vector3(v.x,pair[2],v.y)
		var b := Vector3(w.x,pair[2],w.y)
		_reveal(a,b,FOOT,ochre)
		_reveal(Vector3(v.x,0.87,v.y)+n*0.028,Vector3(w.x,0.87,w.y)+n*0.028,FOOT,plinth)
		var x := Vector3(v.x,1.29,v.y)+n*0.03
		var z := Vector3(w.x,1.29,w.y)+n*0.03
		var p := x.lerp(z,0.37)
		var q := x.lerp(z,0.6)
		_reveal(p+Vector3.UP*1.27,q+Vector3.UP*1.27,1.29,0x443832)
		for j in 10:
			var bar := p.lerp(q,j/10.0)+n*0.023
			_reveal(bar+Vector3.UP*1.31,bar+(q-p).normalized()*0.023+Vector3.UP*1.31,1.25,0x151716)
	var openings := []
	for x in [left+1.24,2.1,right-1.42]:
		openings.append(Rect2(x-0.574,4.114,1.148,1.534))
		window(x-0.574,4.114,1.148,1.534,0,0.95 if x<4.0 else 0.53,CHALK,0xf5ebcf)
		box(x-0.644,5.646,0,1.288,0.081,0.07,0xba8743)
	wall(left,right,3.37,6.845,0,0.28,openings,ochre)
	box(left,6.62,-0.17,right-left,0.18,0.72,0xaa7336)
	box(left,6.8,-0.19,right-left,0.076,0.768,"tiles")
	for i in 48:
		box(left+0.026+i*(right-left)/48.0,6.784,0.471,0.146,0.103,0.156,0xae5734)
	# Covered terrace set entirely behind the railing.
	var l := left+0.28
	var r := 4.13
	for x in [left,r]:
		box(x,FOOT,-1.34,0.28,3.39-FOOT,1.344,ochre)
		box(x,FOOT,0,0.28,0.9-FOOT,0.038,plinth)
	box(l,FOOT,-1.33,r-l,0.186-FOOT,1.33,0xb18a60)
	box(l,3.1,-1.35,r-l,0.27,1.41,0xb28650)
	wall(l,r,0.17,3.13,-1.28,0.25,[Rect2(0.06,1.18,1.67,1.45)],"r"+str(0xc69c52))
	window(0.06,1.18,1.67,1.45,-1.28,0.85)
	grille(0.06,1.18,1.67,1.45,-1.28)
	box(2.46,0.19,-1.275,1.175,2.56,0.085,0x582e20)
	box(2.55,0.27,-1.187,0.989,2.39,0.03,"w"+str(0x814827))
	box(3.35,1.26,-1.149,0.052,0.23,0.047,0xbb923d)
	_rail(l,r-l,-0.033,0.18,1.58,METAL)
	for x in [l,0.18,2.32,3.73,r-0.063]:
		box(x,0.16,-0.062,0.062,1.658,0.067,METAL)
		box(x-0.018,1.812,-0.081,0.099,0.061,0.098,METAL)
	var gx := r+0.28
	var width := right-0.28-gx
	box(gx,2.72,-0.28,right-gx,0.65,0.28,ochre)
	box(right-0.28,FOOT,-0.28,0.28,2.72-FOOT,0.28,ochre)
	_sheet_gate(gx,width,2.72,0x543a2b)
	box(left,3.072,0,right-left,0.137,0.6,0x905331)
	box(left,3.2,0,right-left,0.115,0.68,"tiles")
	for i in 48:
		box(left+i*(right-left)/48.0,3.185,0.584,0.148,0.137,0.139,0xb4633b)
	_cab(left+0.012,0.38,0.251,0.46)

# Two painted fronts. The original, unobstructed tag surfaces stay at z=0.
func _toledano_ocho() -> void:
	Solares.Segunda.toledano(self)

const PAINT_AREAS := {"toledano_ocho":Vector2(2.57,6.43),"estrella_chaflan":Vector2(2.90,5.83),"comisario_stone":Vector2(3.12,5.42)}

func _estrella_chaflan() -> void:
	var brick := "brick_buff"
	var cx := length/2
	var shop := Rect2(0.47,1.003,2.1,1.69)
	wall(0,length,FOOT,3.54,0,0.28,[shop],brick)
	box(0,FOOT,0,length,0.58-FOOT,0.019,"r"+str(0xb3947c))
	box(shop.position.x,shop.position.y,-0.23,2.1,1.69,0.066,0x365568)
	for edge in [0.47,1.51,2.51]:
		box(edge,1,-0.161,0.054,1.69,0.07,0x6d6055)
	for h in [1.01,2.62]:
		box(0.47,h,-0.152,2.1,0.056,0.112,0xa69b86)
	box(0.41,0.912,-0.067,2.22,0.09,0.196,0x73513a)
	# Closed shop shutter under the peña emblem. Nothing projects over it.
	var x := 2.9
	box(x,0.12,0,2.93,2.66,0.012,0xa18b77)
	for i in 23:
		box(x,0.15+0.114*i,0.012,2.93,0.012,0.005,0x796654)
	for edge in [x-0.085,x+2.93]:
		box(edge,0.118,0,0.085,2.73,0.081,0x65513f)
	box(2.79,2.78,0,3.15,0.24,0.151,0x856445)
	_cab(6.09,0.64,0.389,0.558)
	var d := 0.21
	box(0,3.48,-0.12,length,0.182,d+0.4,0x90725c)
	wall(0,length,3.64,6.803,d,0.342,[Rect2(cx-1.534,3.826,3.068,2.193)],brick)
	window(cx-1.534,3.826,3.068,2.193,d,0.64,0x533830,0x694e47)
	balcony(cx,3.826,3.23,d,0.296,METAL)
	box(0,6.69,-1.23,length,0.12,1.45,"tiles")
	for side in [0,length-0.08]:
		box(side,3.6,-1.23,0.08,3.19,1.44,brick)
	_roof_edge(6.84,0.57)
	_join_corner(0,_local(Vector2(90.97,-679.15)))
	_join_corner(length,_local(Vector2(100.35,-680.79)))

# Close the wedge between the two perpendicular offsets at each turn.
func _join_corner(x: float,neighbor: Vector2) -> void:
	var direction := (neighbor-Vector2(x,0)).normalized()
	if x==0:
		direction = -direction
	var normal := Vector3(-direction.y,0,direction.x)
	for band in [[3.48,3.66,0.49,0.26,0x90725c],[3.66,6.66,0.21,0.15,"brick_buff"],
			[6.66,6.805,0.56,0.5,0x75503a],[6.805,6.862,0.59,0.53,"tiles"],
			[6.862,6.898,0.613,0.553,0xb65d3e]]:
		var hub := Vector3(x,band[1],0)
		var front := hub+Vector3.BACK*float(band[2])
		var side := hub+normal*float(band[3])
		var rise := Vector3.UP*(float(band[1])-float(band[0]))
		_reveal(front if x==0 else side,side if x==0 else front,band[0],band[4])
		tri(hub,front,side,band[4],Vector3.UP)
		tri(hub-rise,front-rise,side-rise,band[4],Vector3.DOWN)


func _estrella_return(aluminium: bool) -> void:
	var w := length
	var width := w-0.64
	var y := 2.79 if aluminium else 2.53
	var bottom := FOOT if aluminium else 1.035
	var brick := "brick_buff"
	wall(0,w,FOOT,3.55,0,0.27,[Rect2(0.32,bottom,width,y-bottom)],brick)
	if aluminium:
		_sheet_gate(0.32,width,y,0xb7b9b6)
	else:
		window(0.32,bottom,width,y-bottom,0,0.46)
	box(0,3.48,-0.23,w,0.18,0.49,0x967965)
	wall(0,w,3.65,6.8,0.15,0.35,[Rect2(0.39,4.52,w-0.78,1.395)],brick)
	window(0.39,4.52,w-0.78,1.395,0.15,0.78,0x584238,0x60443e)
	box(0,6.68,-0.86,w,0.13,1.03,"tiles")
	for side in [0,w-0.082]:
		box(side,3.6,-0.823,0.082,3.2,0.973,brick)
	_roof_edge(6.84,0.51)

func _estrella_east() -> void:
	_estrella_return(false)

func _estrella_west() -> void:
	_estrella_return(true)

func _comisario_stone() -> void:
	var paint := "r"+str(0xe0c890)
	var hole := Rect2(5.72,FOOT,2.47,2.677-FOOT)
	var lights := [Rect2(0.67,0.815,0.843,1.395),Rect2(2.21,0.738,0.726,1.42)]
	wall(0,length,FOOT,top,0,0.285,[hole]+lights,paint)
	for r: Rect2 in lights:
		window(r.position.x,r.position.y,r.size.x,r.size.y,0,0.52,0x493726,0x674430)
		grille(r.position.x,r.position.y,r.size.x,r.size.y,0,0.071)
	_sheet_gate(hole.position.x,hole.size.x,hole.end.y,0x345241)
	box(0,FOOT,0,hole.position.x,0.298-FOOT,0.026,"stone")
	box(hole.end.x,FOOT,0,length-hole.end.x,0.298-FOOT,0.026,"stone")
	box(5.621,hole.end.y,0,2.66,0.127,0.112,0xab8063)
	box(length-0.126,FOOT,0,0.126,top-FOOT,0.046,"brick_red")
	box(0,3.319,0,length,0.034,0.053,METAL)
	box(0,top-0.124,0,length,0.132,0.159,0xc0ad81)

# Only the existing built edge of the lot. The corner of bare ground
# between it and the road must remain traversable.
func _ana_109() -> void:
	var render := "r"+str(0xf0dda8)
	var door := Rect2(4.556,FOOT,1.128,2.638-FOOT)
	var lights := [Rect2(3.018,1.06,0.84,1.37),Rect2(6.294,1.017,0.774,1.456),Rect2(7.86,1.017,0.774,1.456)]
	wall(0,length,FOOT,top,0,0.29,[door]+lights,render)
	box(0,FOOT,0,door.position.x,0.88-FOOT,0.043,"r"+str(0x9e9072))
	box(door.end.x,FOOT,0,length-door.end.x,0.88-FOOT,0.043,"r"+str(0x9e9072))
	for r: Rect2 in lights:
		window(r.position.x,r.position.y,r.size.x,r.size.y,0,0.32,0x56372b,0x906854)
		grille(r.position.x,r.position.y,r.size.x,r.size.y,0,0.06)
		box(r.position.x-0.04,0.938,0,r.size.x+0.08,0.063,0.14,0xb08359)
	box(door.position.x,FOOT,-0.295,door.size.x,door.end.y-FOOT,0.086,METAL)
	for i in 12:
		box(4.593+0.088*i,FOOT,-0.21,0.081,2.571-FOOT,0.036,0x713b2c)
	box(5.43,1.166,-0.17,0.047,0.17,0.039,0xe3b66b)
	_driveway(door.position.x,door.size.x,0.38)
	_cab(4.021,1.191,0.327,0.378)
	box(0,FOOT,0,0.21,top-FOOT,0.11,0xcab98e)
	box(2.397,FOOT,0,0.136,top-FOOT,0.074,0xc7ae82)
	box(2.317,FOOT,0,0.067,top-FOOT,0.086,0x745a42)
	_roof_edge(top,0.302)

func _ana_return() -> void:
	box(0,FOOT,-0.235,length,top-FOOT,0.235,"r"+str(0xe4cf99))
	box(0,FOOT,0,length,0.87-FOOT,0.046,"r"+str(0x9e9072))
	box(0,0.829,0,length,0.064,0.065,0xb3a081)
	box(length-0.21,FOOT,0,0.21,top-FOOT,0.11,0xcab98e)
	box(0,top-0.184,0,length,0.174,0.182,0xc3b495)
	for i in 34:
		box(i*length/34.0,top-0.021,0,length/34.0-0.008,0.071,0.187,0xd3be8c)

# Street-facing infill only. The cafe and its existing frontage are
# still built by sag_sf2. No signage, seating or new interaction here.
func _fernando_side() -> void:
	var paint := "r"+str(0xe8b848)
	var door := Rect2(2.815,FOOT,1.118,2.54-FOOT)
	var pane := Rect2(0.568,0.877,1.828,1.547)
	var side := Rect2(4.675,FOOT,1.132,2.542-FOOT)
	wall(0,length,FOOT,top,0,0.293,[door,pane,side],paint)
	for span in [[0,door.position.x],[door.end.x,side.position.x],[side.end.x,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.61-FOOT,0.046,"r"+str(0xb0aca4))
	window(pane.position.x,pane.position.y,pane.size.x,pane.size.y,0,0.21,CHALK,0xe5dcc3)
	grille(pane.position.x,pane.position.y,pane.size.x,pane.size.y,0)
	for opening: Rect2 in [door,side]:
		var x := opening.position.x
		var w := opening.size.x
		box(x,FOOT,-0.284,w,2.55-FOOT,0.059,CHALK)
		for edge in [x-0.09,x+w]:
			box(edge,FOOT,0,0.09,2.538-FOOT,0.052,0xf5ebca)
		box(x-0.096,2.539,0,w+0.192,0.094,0.079,CHALK)
		_driveway(x,w,0.35)
	for i in 19:
		box(2.815+0.058*i,0.076,-0.207,0.056,2.41,0.04 if i%2 else 0.058,0x9d3e2e if i%2 else 0xe7d2ab)
	box(4.732,1.812,-0.213,1.004,0.654,0.04,0x576977)
	for i in 8:
		box(4.747+0.134*i,1.809,-0.172,0.027,0.661,0.028,CHALK)
	box(4.814,1.021,-0.214,0.134,0.032,0.095,METAL)
	box(0,top-0.146,0,length,0.141,0.289,0xc09a64)
	box(0,top-0.031,0,length,0.054,0.322,0xf1dfbc)

# [street edge, wall style, original roof, footprint, other exposed edges].
# An empty footprint means the flat roof covers a small front courtyard.
const RETROFITS := {
	"salvador_low": [Vector4(87.48,57.25,92.34,58.42),2,[89.82,60.36,6.3,5.14,0.206,4.75,2.0],
		[87.48,57.25,92.34,58.42,92.35,62.88,90.15,63.06,86.21,62.24],
		[Vector4(92.37,63.52,92.35,62.88),Vector4(92.35,62.88,90.15,63.06),Vector4(90.15,63.06,86.21,62.24)]],
	"triunfo_end": [Vector4(201.29,-521.57,204.85,-526.37),0,[205.5,-522.75,6.45,5.89,-2.675,24.41,2.0],
		[201.29,-521.57,204.85,-526.37,209.64,-523.81,207.07,-518.7],[Vector4(209.64,-523.81,207.07,-518.7),Vector4(204.85,-526.37,209.64,-523.81)]],
	"extremadura_end": [Vector4(58.38,376.66,59.13,371.96),3,[70.79,374.55,24.69,5.28,-3.116,-4.69,4.0],
		[58.38,376.66,59.13,371.96,83.2,372.23,83.06,377.5],[Vector4(83.06,377.5,58.38,376.66),Vector4(59.13,371.96,83.2,372.23),Vector4(83.2,372.23,83.06,377.5)]],
	"monjas_end": [Vector4(-452.3,-21.23,-448.04,-21.26),1,[-450.14,-19.1,4.34,4.27,1.556,8.89,4.0],
		[-452.3,-21.23,-448.04,-21.26,-447.97,-16.96,-452.24,-16.94],[Vector4(-448.04,-21.26,-447.97,-16.96),Vector4(-447.97,-16.96,-452.24,-16.94)]],
	"comisario_infill": [Vector4(-327.02,-377.51,-331.35,-379.83),2,[-328.11,-380.63,4.94,4.49,0.495,14.42,1.0],
		[-327.02,-377.51,-331.35,-379.83,-329.22,-383.78,-324.93,-381.32],[Vector4(-329.22,-383.78,-324.93,-381.32)]],
	"cerro_dos": [Vector4(-162.69,-603.9,-161.37,-608.56),2,[21.78,1.0,-161.55,-603.44,-162.69,-603.9,-161.37,-608.56,-160.24,-608.1],
		[],[Vector4(-161.55,-603.44,-162.69,-603.9)]],
	"cerro_cuatro": [Vector4(-161.37,-608.56,-160.15,-612.86),0,[22.15,4.0,-160.24,-608.1,-161.37,-608.56,-160.15,-612.86,-159.02,-612.42],
		[],[Vector4(-160.24,-608.1,-161.37,-608.56),Vector4(-160.15,-612.86,-159.02,-612.42)]],
	"cerro_ocho": [Vector4(-157.68,-621.57,-156.5,-625.74),0,[22.79,4.0,-156.56,-621.13,-157.68,-621.57,-156.5,-625.74,-155.37,-625.35],
		[],[Vector4(-156.56,-621.13,-157.68,-621.57),Vector4(-156.5,-625.74,-155.37,-625.35)]],
	"cerro_tres": [Vector4(-169.05,-627.68,-170.35,-623.26),3,[21.7,2.0,-170.35,-623.26,-171.46,-623.73,-170.18,-628.12,-169.05,-627.68],
		[],[Vector4(-170.35,-623.26,-171.46,-623.73),Vector4(-170.18,-628.12,-169.05,-627.68)]],
}

static func prepare_retrofits(walls: Dictionary, roofs: Dictionary) -> void:
	if MapData.town != "":
		return
	for key in RETROFITS:
		var spec: Array = RETROFITS[key]
		var patio: bool = spec[3].is_empty()
		var source: Array = spec[2]
		if not (MapData.roofs_flat if patio else MapData.roofs_gable).has(source):
			continue
		var h: float = FACES[spec[0]][1]
		var required := {}
		required[spec[0]] = h
		for edge in spec[4]:
			required[edge] = h
		if not _intact(spec[1],required):
			continue
		# Only the courtyard returns need to come down with the slab.
		if patio:
			walls.merge(required)
		else:
			walls[spec[0]] = h
		roofs[Vector2(source[0],source[1]) if not patio else Vector2(source[2],source[3])] = key

static func replaces(roofs: Dictionary, faces: Dictionary, source: Array, first: int) -> bool:
	var key = roofs.get(Vector2(source[first],source[first+1]))
	return key != null and faces.has(key) and RETROFITS[key][2]==source

# Four flush hips over the actual walls. The ridge stops short of both
# ends, including the two-storey neighbour on Calle del Triunfo.
func _hipped(rise: float, across := false) -> void:
	var ring := _ring_for(RETROFITS[id][3],0)
	var pts := PackedVector3Array()
	for i in 4:
		var q := ring[(i+int(across))%4]
		pts.append(Vector3(q.x,top,q.y))
	var a := (pts[0]+pts[1])*0.5
	var b := (pts[2]+pts[3])*0.5
	var inset := minf(1.94,a.distance_to(b)*0.32)
	var high := a.move_toward(b,inset)+Vector3.UP*rise
	var far_end := b.move_toward(a,inset)+Vector3.UP*rise
	_tile_plane(PackedVector3Array([pts[0],pts[1],high]))
	_tile_plane(PackedVector3Array([pts[1],pts[2],far_end,high]))
	_tile_plane(PackedVector3Array([pts[2],pts[3],far_end]))
	_tile_plane(PackedVector3Array([pts[3],pts[0],high,far_end]))

func _grated_light(r: Rect2, face: float, shade: float, frame: int) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	window(x,y,w,h,face,shade,frame,0xe2d6be)
	grille(x,y,w,h,face,0.055)
	surround(r,face,frame,0.077)

func _triunfo_end() -> void:
	_hipped(0.58)
	# Pajaritos 1 has a continuous, hand-built two-storey street front.
	# Its first two windows extend across the shallow automatic parcel.
	# Close the return and the back of that upper bay, keeping the windows.
	var plaster := "r"+str(0xe8dcc0)
	var a := Vector3(0.014,6.392,0.27)
	var b := Vector3(-0.283,6.09,-1.85)
	var c := Vector3(5.36,6.09,-1.85)
	var d := Vector3(5.62,6.392,0.112)
	_reveal(a,b,top-0.017,plaster)
	_reveal(b,c,top-0.017,plaster)
	_reveal(c,d,top-0.017,plaster)
	quad(a,b,c,d,"tiles",Vector3(0,1,-0.15).normalized(),
		[Vector2(0,0),Vector2(0,1.3),Vector2(3.5,1.3),Vector2(3.5,0)])
	box(0,FOOT,-0.102,length,top-FOOT,0.1,plaster)
	box(-0.279,5.977,-1.954,5.676,0.125,0.115,0x985e39)
	for i in 35:
		box(-0.28+i*0.161,6.069,-1.98,0.14,0.079,0.18,0xb05b37)

func _triunfo_side() -> void:
	var light := Rect2(0.76,1.15,1.15,1.22)
	var door := Rect2(2.94,FOOT,1.16,2.52-FOOT)
	wall(0,length,FOOT,top,0,0.28,[light,door],"r"+str(0xe8dcc0))
	_grated_light(light,0,0.56,0x89715d)
	_sheet_gate(door.position.x,door.size.x,door.end.y,0x594334)
	for span in [[0,2.94],[4.1,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.87-FOOT,0.033,"stone")
		box(span[0],0.865,0,span[1]-span[0],0.061,0.057,0x9a8b72)
	box(2.82,2.52,0,1.4,0.16,0.103,0x89715d)
	box(0,top-0.15,0,length-1.88,0.15,0.106,0x9c6a45)
	_cab(2.22,0.97,0.39,0.44)

func _extremadura_end() -> void:
	_hipped(1.43)
	var door := Rect2(2.87,FOOT,1.12,2.56-FOOT)
	var low := Rect2(0.81,1.03,1.14,1.47)
	var left := Rect2(0.81,4.2,1.14,1.54)
	var right := Rect2(2.87,4.2,1.12,1.54)
	wall(0,length,FOOT,top,0,0.29,[door,low,left,right],"r"+str(0xe2d6b9))
	_sheet_gate(door.position.x,door.size.x,door.end.y,0x395441)
	for light: Rect2 in [left,right,low]:
		window(light.position.x,light.position.y,light.size.x,light.size.y,0,0.36 if light==left else 0.69,0x394135)
		for edge in [light.position.x-0.34,light.end.x]:
			box(edge,light.position.y,0,0.34,light.size.y,0.058,0x486136)
			for k in [0.19,1.21]:
				box(edge,light.position.y+k,0.058,0.34,0.047,0.02,0x344c31)
	grille(low.position.x,low.position.y,low.size.x,low.size.y,0)
	box(0,FOOT,0,2.87,0.65-FOOT,0.04,"stone")
	box(door.end.x,FOOT,0,length-door.end.x,0.65-FOOT,0.04,"stone")
	box(0,3.29,0,length,0.124,0.081,0xc3b091)
	_roof_edge(top,0.245,true)

func _monjas_end() -> void:
	_hipped(0.91)
	var gate := Rect2(1.56,FOOT,2.35,2.63-FOOT)
	var vent := Rect2(0.35,1.18,0.83,1.13)
	wall(0,length,FOOT,top,0,0.28,[gate,vent],"r"+str(0xdac29a))
	_grated_light(vent,0,0.74,0x815e41)
	_sheet_gate(gate.position.x,gate.size.x,gate.end.y,0x42513e)
	box(0,FOOT,0,1.56,0.6-FOOT,0.04,"brick_red")
	box(3.91,FOOT,0,length-3.91,0.6-FOOT,0.04,"brick_red")
	box(1.45,2.63,0,2.58,0.148,0.107,0x975437)
	_roof_edge(top,0.21)

func _comisario_infill() -> void:
	_hipped(0.69,true)
	var door := Rect2(3.04,FOOT,1.09,2.47-FOOT)
	var light := Rect2(0.76,1.064,1.16,1.28)
	wall(0,length,FOOT,top,0,0.27,[door,light],"r"+str(0xd8b070))
	_grated_light(light,0,0.31,0x876444)
	_sheet_gate(door.position.x,door.size.x,door.end.y,0x70462c)
	for span in [[0,3.04],[4.13,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.733-FOOT,0.04,"r"+str(0x9a9a90))
	box(2.95,2.47,0,1.27,0.132,0.085,0x9e7547)
	_cab(2.28,1.14,0.42,0.5)
	_roof_edge(top,0.18)

# A closed gate follows the original collision line. The threshold and
# the whole forecourt are behind it. Nothing is placed on the pavement.
func _wicket(x: float, w: float, h: float, metal: int, panel: float) -> void:
	box(x,FOOT,-0.076,w,panel-FOOT,0.041,metal)
	_rail(x,w,-0.058,panel,h-panel,metal)
	for edge in [x,x+w-0.058]:
		box(edge,FOOT,-0.064,0.058,h-FOOT,0.076,metal)
	box(x+w-0.21,1.015,0.019,0.153,0.032,0.048,0xc0ad76)

func _fence_bay(x: float, w: float, sill: float, cap: float, finish, metal: int) -> void:
	box(x,FOOT,-0.21,w,sill-FOOT,0.23,finish)
	box(x,sill,-0.218,w,0.081,0.257,0xe1cead)
	_rail(x+0.035,w-0.07,-0.071,sill+0.08,cap-sill-0.08,metal)
	for i in 4:
		box(x+0.014+(w-0.061)*i/3.0,sill+0.08,-0.08,0.033,cap-sill+0.037,0.043,metal)

func _cerro_court(gate_left: bool, finish, metal: int, jamb, shade: float) -> void:
	var w := length
	var gx := 0.21 if gate_left else w-1.32
	var start := 1.53 if gate_left else 0.0
	var wx := start+0.5
	var y := 0.17
	var door := Rect2(gx,y,1.11,2.38)
	var light := Rect2(wx,1.17,w-2.53,1.284)
	# Behind the thin cadastral strip, lap the existing main building.
	box(0,FOOT,-1.23,w,y-FOOT,1.23,0xba9275)
	wall(0,w,y,3.23,-0.855,0.255,[door,light],finish)
	box(0,3.23,-1.31,w,0.093,0.56,"tiles")
	window(wx,light.position.y,light.size.x,light.size.y,-0.855,shade,CHALK,0xe8e3cc)
	grille(wx,light.position.y,light.size.x,light.size.y,-0.855)
	box(gx,y,-1.078,1.11,2.38,0.093,0x5b3827)
	for i in 5:
		box(gx+0.052+i*0.208,y+0.09,-0.984,0.18,2.19,0.031,0x885034)
	surround(door,-0.855,0xf2d6a5,0.073)
	for side in [0,w-0.15]:
		box(side,FOOT,-1.25,0.15,3.25-FOOT,0.416,finish)
		box(side,FOOT,-0.862,0.15,1.29-FOOT,0.85,finish)
		box(side,1.29,-0.86,0.15,0.07,0.85,0xd4b996)
		for j in 6:
			box(side+0.061,1.36,-0.81+j*0.125,0.024,0.81,0.022,metal)
		box(side+0.056,2.114,-0.84,0.036,0.034,0.76,metal)
	_fence_bay(start,w-1.53,1.09,2.043,finish,metal)
	for edge in [gx-0.21,gx+1.11]:
		box(edge,FOOT,-0.199,0.21,2.26-FOOT,0.24,jamb)
		box(edge-0.015,2.26,-0.221,0.24,0.08,0.282,0xe7d2ab)
	_wicket(gx,1.11,2.16,metal,1.13)
	_cab(start+0.23,0.48,0.39,0.47)

func _cerro_dos() -> void:
	_cerro_upper(6.56,0.34)
	_cerro_court(true,"r"+str(0xf3d891),0x6a3929,"brick_red",0.31)

func _cerro_cuatro() -> void:
	_cerro_upper(6.66,0.93)
	_cerro_court(false,"r"+str(0xedd28d),0x5b3324,"brick_red",0.8)
	for i in 12:
		box(0.081+i*0.252,2.87,-0.816,0.253,0.078,0.556,0xb55d38)

func _cerro_ocho() -> void:
	_cerro_court(false,"stone",METAL,"brick_red",0.46)
	box(length-1.61,2.352,-0.37,1.61,0.12,0.443,0xd5a363)
	for i in 9:
		box(length-1.605+i*0.178,2.463,-0.363,0.153,0.085,0.477,0xb35329)

func _cerro_tres() -> void:
	var gate := Rect2(1.81,FOOT,2.52,2.6-FOOT)
	var light := Rect2(0.38,1.17,0.95,1.18)
	wall(0,length,FOOT,3.23,0,0.3,[gate,light],"r"+str(0xd8b888))
	_grated_light(light,0,0.43,0x956346)
	_sheet_gate(gate.position.x,gate.size.x,gate.end.y,0x783c2b)
	for x in [0,length-0.19]:
		box(x,FOOT,-1.22,0.19,3.23-FOOT,1.205,"r"+str(0xd8b888))
	box(0,3.23,-1.32,length,0.12,1.54,"tiles")
	box(0,FOOT,0,1.81,0.73-FOOT,0.05,0xac8663)
	box(1.73,2.6,0,2.71,0.157,0.124,0xbfa382)
	_roof_edge(3.23,0.241)

const Rollo := preload("res://scripts/travesia_rollo.gd")

func _rollo_apron() -> void:
	_mats["rollo_concrete"] = W._tmat(0x999189,"asphalt",2.5)
	_tools["rollo_concrete"] = Acc.new()
	Rollo.new().build(self)

# Both short sides opposite no. 4 share a roof and coping.
func _rollo_turn() -> void:
	var high := Rect2(1.52,2.08,1.37,0.829)
	wall(0,length,FOOT,top,0,0.265,[high],"brick_red")
	_grated_light(high,0,0.45,0x674139)
	box(0,FOOT,0,length,1.52-FOOT,0.046,"stone")
	box(0,1.52,0,length,0.094,0.073,0x98755c)
	box(length-0.24,FOOT,0,0.24,top-FOOT,0.106,"brick_red")
	_roof_edge(top,0.215)

func _rollo_wall() -> void:
	box(0,FOOT,-0.252,length,top-FOOT,0.252,"r"+str(0xad4837))
	box(0,FOOT,0,length,0.36-FOOT,0.047,"stone")
	for x in [0,length-0.283]:
		box(x,FOOT,0,0.283,top-FOOT,0.081,"brick_red")
	_cab(length-1.025,0.54,0.5,0.61)
	_roof_edge(top,0.181)

func _pedro_porch(gx: float, metal: int, wall_mat) -> void:
	var w := length
	var d := 1.83
	box(0,FOOT,-d,w,0.135-FOOT,d,0xcbac8a)
	for x in [0,w-0.21]:
		box(x,FOOT,-d,0.21,top-FOOT,d,wall_mat)
	box(0,top-0.216,-d,w,0.212,d+0.092,0xc49163)
	box(0,0.134,-d,w,top-0.34,0.12,"r"+str(0xe4c892))
	box(gx,0.136,-d+0.121,2.4,2.55,0.063,0x664334)
	for i in 11:
		box(gx+0.054+i*0.211,0.203,-d+0.184,0.184,2.39,0.024,0x865b39)
	for x in [gx-0.24,gx+2.4]:
		box(x,FOOT,-0.222,0.24,2.5-FOOT,0.276,wall_mat)
		box(x-0.021,2.5,-0.245,0.282,0.1,0.322,0xe2c194)
	for x in [gx,gx+1.2]:
		_wicket(x,1.2,2.26,metal,0.47)
	_roof_edge(top,0.24)

func _pedro_brick() -> void:
	var end := length-2.64
	_pedro_porch(end,METAL,"brick_red")
	box(0,FOOT,-0.21,end-0.24,2.11-FOOT,0.236,"brick_red")
	box(0,2.11,-0.264,end,0.125,0.49,0xc0743e)
	for j in 20:
		box(j*end/20,2.235,-0.213,0.151,0.093,0.475,0x9d4628)
	_cab(0.32,0.54,0.63,0.71)
	for i in 13:
		var x := 0.21+i*0.258
		box(x,2.33,-0.139,0.093,0.721,0.098,CHALK)
		box(x-0.022,2.457,-0.159,0.137,0.211,0.138,CHALK)
	box(0,3.051,-0.207,end,0.108,0.215,CHALK)

func _pedro_hedge() -> void:
	_pedro_porch(3.13,0xf3ebd7,"brick_red")
	box(0,FOOT,-0.28,2.89,0.564-FOOT,0.301,"brick_red")
	for i in 10:
		var h := 1.38+0.069*sin(i*2.37)
		box(0.027+i*0.284,0.56,-0.57,0.308,h,0.514+0.036*cos(i*1.32),[0x47542c,0x566531,0x495e2a][i%3])
	box(5.77,FOOT,-0.25,length-5.77,2.48-FOOT,0.29,"brick_red")
	_cab(5.93,0.58,0.45,0.52)

func _rollo_side() -> void:
	var gate := Rect2(0.53,FOOT,length-1.06,2.7-FOOT)
	wall(0,length,FOOT,top,0,0.28,[gate],"brick_red")
	_sheet_gate(0.53,gate.size.x,gate.end.y,0x5c4030)
	box(0.42,2.7,0,length-0.84,0.17,0.134,0x92654d)
	for x in [0,length-0.53]:
		box(x,FOOT,0,0.53,1.52-FOOT,0.046,"stone")
		box(x,1.52,0,0.53,0.094,0.073,0x98755c)
	_roof_edge(top,0.209)

func _pedro_side() -> void:
	var light := Rect2(0.93,1.25,1.21,1.18)
	wall(0,length,FOOT,top,0,0.28,[light],"brick_red")
	_grated_light(light,0,0.94,0x855239)
	box(0,FOOT,0,length,0.47-FOOT,0.033,"stone")
	_roof_edge(top,0.21)

func _cerro_upper(height: float, shade: float) -> void:
	var w := length
	var h := 1.21
	var y := 4.26
	var left := Rect2(0.53,y,1.18,h)
	var right := Rect2(w-1.53,y,1.18,h)
	var render := "r"+str(0xf1d78d)
	wall(0,w,3.319,height,-0.863,0.274,[left,right],render)
	for r: Rect2 in [left,right]:
		window(r.position.x,y,1.18,h,-0.863,shade if r==left else 0.62,0x80563b,0xf5ebd6)
		surround(r,-0.863,0xd4a775,0.052)
	for x in [0,w-0.064]:
		box(x,3.322,-1.39,0.064,height-3.322,0.524,render)
	box(0,height-0.075,-1.43,w,0.108,0.71,"tiles")
	for i in 25:
		box(w*i/25.0,height-0.021,-0.81,w/25.0-0.02,0.096,0.144,0xb55c35)

# Only the four automatic street faces. The adjacent specials own their
# corners, party walls, openings and gameplay. Keep details off their ends.
func _inset_entry(opening: Rect2, wood: int, trim: int) -> void:
	var x := opening.position.x
	var w := opening.size.x
	var y := _ground(x+w*0.5,0.06,0.04).y
	box(x,FOOT,-0.312,w,opening.end.y-FOOT,0.042,0x493126)
	wood_door(x+0.086,y,w-0.172,opening.end.y-y-0.475,-0.264,wood)
	# The stock fanlight is flush with the frame. Seat a second pane
	# just in front of it and behind the bars to avoid flicker at an angle.
	box(x+0.086,opening.end.y-0.435,-0.195,w-0.172,0.38,0.006,0x1e222b)
	surround(opening,0,trim,0.095,true)
	_driveway(x,w,0.36)
	box(x+w+0.119,y+1.25,0.007,0.084,0.148,0.039,0x746550)
	box(x+w+0.135,y+1.281,0.046,0.052,0.04,0.014,0xd3c490)

# The rear edge bends at the yard. Keep the existing exposed walls at the
# back and fit the tiles to them, ending at the west wall of Sopiss.
func _salvador_low() -> void:
	var ring := _ring_for(RETROFITS[id][3],0)
	var pts := PackedVector3Array()
	for q in ring:
		pts.append(Vector3(q.x,top,q.y))
	var l := Vector3(0.54,top+0.97,-2.16)
	var r := Vector3(length-0.88,top+0.97,-2.16)
	_tile_plane(PackedVector3Array([pts[0],pts[1],l,r]))
	_tile_plane(PackedVector3Array([pts[1],pts[2],l]))
	_tile_plane(PackedVector3Array([pts[2],pts[3],l]))
	_tile_plane(PackedVector3Array([pts[3],pts[4],r,l]))
	_tile_plane(PackedVector3Array([pts[4],pts[0],r]))
	var light := Rect2(0.73,1.008,1.36,1.44)
	var entry := Rect2(3.045,FOOT,1.274,2.658-FOOT)
	wall(0,length,FOOT,top,0,0.277,[light,entry],"r"+str(0xf1dfbc))
	_grated_light(light,0,0.41,0x80523a)
	_inset_entry(entry,0x76452e,0xb88961)
	box(0,FOOT,0,2.946,0.736-FOOT,0.037,"stone")
	box(4.418,FOOT,0,length-4.418,0.736-FOOT,0.037,"stone")
	box(2.917,2.755,0,1.529,0.115,0.16,0xa36147)
	_cab(2.39,1.14,0.369,0.51)
	_roof_edge(top,0.245,true)

func _colon_slope() -> void:
	var light := Rect2(0.868,1.323,1.735,1.523)
	var entry := Rect2(4.612,FOOT,1.456,2.985-FOOT)
	var left := Rect2(1.429,3.994,1.233,2.049)
	var right := Rect2(4.165,3.994,1.233,2.049)
	var trim := 0xb47854
	wall(0,length,FOOT,top,0,0.28,[light,entry,left,right],"r"+str(0xf6ebd6))
	_grated_light(light,0,0.26,0x815b44)
	_inset_entry(entry,0x653a28,trim)
	# Follow the exaggerated rise of Colon without changing the pavement.
	for span in [[0.0,entry.position.x-0.097],[entry.end.x+0.097,length]]:
		var a := _ground(span[0],0.032,0.766)
		var b := _ground(span[1],0.032,0.766)
		quad(Vector3(a.x,FOOT,a.z),Vector3(b.x,FOOT,b.z),b,a,"r"+str(0xb58060),Vector3.BACK)
		quad(a,b,b-Vector3.BACK*0.035,a-Vector3.BACK*0.035,0xbf9270,Vector3.UP)
		_bar(Vector2(a.x,a.y),Vector2(b.x,b.y),0.061,0.047,0x86563d)
	for opening: Rect2 in [left,right]:
		var x := opening.position.x
		window(x,opening.position.y,opening.size.x,opening.size.y,0,0.29 if x<2 else 0.62,0x634733,0xb89868)
		surround(opening,0,trim,0.091)
		box(x-0.149,opening.end.y+0.09,0,1.53,0.112,0.132,0x935438)
	balcony(3.41,3.994,4.55,0,0.335,0x3a3530)
	for x in [1.32,2.62,4.15,5.34]:
		box(x,3.623,0,0.094,0.241,0.137,METAL)
		box(x,3.762,0.13,0.094,0.102,0.151,METAL)
	for x in [1.39,4.616]:
		box(x,4.105,0.337,0.805,0.162,0.169,0x9a482f)
		box(x-0.023,4.263,0.326,0.851,0.042,0.194,0xc26c49)
		for j in 7:
			var px: float = x+0.041+0.105*j
			var h := 0.082+0.034*(j%3)
			box(px,4.3,0.355,0.122,h,0.119,0x47612e if j%2 else 0x587438)
			if j%2:
				box(px+0.014,4.289+h,0.413,0.076,0.076,0.07,0xc43e41)
	box(0,top-0.212,0,length,0.106,0.142,trim)
	box(0,top-0.106,0,length,0.125,0.248,0xefdec0)
	for i in 23:
		box(0.038+i*0.302,top-0.296,0,0.131,0.084,0.115,0xd5b996)

# The automatic garage ends 60 cm short of the corner block. Continue its
# plaster in the plane of the street to the block's slanting party wall.
# The two tile slabs behind it also miss each other along a tapered seam.
const CERVANTES_SIDE := [-35.79,20.27,-49.48,19.58]
var garage_end := 0.0

func _cervantes_join() -> float:
	var found := false
	for house in MapData.houses:
		if house.id == "cervantes_2":
			for piece in house.pieces:
				for side in piece.edges:
					if side.slice(0,4)==CERVANTES_SIDE:
						found = true
			break
	if not found or not MapData.roofs_flat.has([7.95,1.0,-36.34,25.99,-35.92,20.86,-32.75,25.05]):
		return length
	if not MapData.roofs_flat.has([7.97,1.0,-41.77,20.12,-36.13,20.52,-36.34,25.99,
			-43.3,27.77,-50.77,28.33,-50.83,23.73,-41.8,23.65]):
		return length
	var a := _local(Vector2(CERVANTES_SIDE[0],CERVANTES_SIDE[1]))
	var b := _local(Vector2(CERVANTES_SIDE[2],CERVANTES_SIDE[3]))
	var edge := a.lerp(b,a.y/(a.y-b.y))
	# Span the exact edges of both tile planes. The rear slab is 2 cm
	# higher. Its corner projects past the street line, so clip each of
	# its sides to the front independently, with no overlapping triangles.
	var seam := _local(Vector2(-36.34,25.99))
	var tip := _local(Vector2(-36.13,20.52))
	var back := _local(Vector2(-41.77,20.12))
	var left := tip.lerp(seam,tip.y/(tip.y-seam.y))
	var right := tip.lerp(back,tip.y/(tip.y-back.y))
	var rear := a.lerp(b,(a.y-back.y)/(a.y-b.y))
	var h := 7.97-base
	var front := Vector3(length,top,0)
	var joint := Vector3(seam.x,h,seam.y)
	_tile_plane(PackedVector3Array([front,joint,Vector3(left.x,h,0)]),true)
	tri(front,Vector3(seam.x,top,seam.y),joint,0x985938,Vector3(seam.y,0,length-seam.x).normalized())
	_tile_plane(PackedVector3Array([Vector3(right.x,h,0),Vector3(back.x,h,back.y),
		Vector3(rear.x,h,rear.y),Vector3(edge.x,h,0)]),true)
	return edge.x

# Two dissimilar garage fronts along the bend. The lamps belong to the
# street, so leave a clear band between the lintels and the upper windows.
func _cervantes_pair() -> void:
	var pane := Rect2(0.55,1.067,1.016,1.558)
	var gate := Rect2(2.104,FOOT,2.629,2.84-FOOT)
	var upper := Rect2(1.769,3.966,1.684,2.138)
	var trim := 0xc49966
	garage_end = _cervantes_join()
	wall(0,garage_end,FOOT,top,0,0.28,[pane,gate,upper],"r"+str(0xf3e3c6))
	box(0,FOOT,0,gate.position.x-0.123,0.866-FOOT,0.034,"stone")
	box(gate.end.x+0.123,FOOT,0,garage_end-gate.end.x-0.123,0.866-FOOT,0.034,"stone")
	_grated_light(pane,0,0.42,0x76513b)
	box(gate.position.x,FOOT,-0.28,gate.size.x,gate.end.y-FOOT,0.038,0x654328)
	plank_doors(gate.position.x,gate.size.x,gate.end.y,0,0x8a4c29)
	_driveway(gate.position.x,gate.size.x,0.34)
	surround(gate,0,trim,0.122,true)
	box(1.923,2.962,0,2.991,0.106,0.129,0x925332)
	window(upper.position.x,upper.position.y,upper.size.x,upper.size.y,0,0.21,0x5d3925,0xa5754a)
	surround(upper,0,trim,0.114)
	box(1.547,6.21,0,2.128,0.13,0.154,0xa6603f)
	balcony(2.611,3.966,2.321,0,0.318,METAL)
	_roof_edge(top,0.23,true,garage_end)

func _cervantes_tall() -> void:
	var gate := Rect2(0.532,FOOT,2.748,2.763-FOOT)
	var pane := Rect2(3.887,1.035,1.024,1.548)
	var openings := [gate,pane]
	for y in [4.067,7.143]:
		for x in [0.845,3.413]:
			openings.append(Rect2(x,y,1.206,1.924))
	wall(0,length,FOOT,top,0,0.274,openings,"brick")
	var trim := 0xe9dabc
	for span in [[0,0.423],[3.389,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.744-FOOT,0.032,0x9b8b79)
		box(span[0],0.744,0,span[1]-span[0],0.071,0.067,trim)
	_grated_light(pane,0,0.58,0x504840)
	surround(gate,0,trim,0.108,true)
	box(gate.position.x,FOOT,-0.244,gate.size.x,gate.end.y-FOOT,0.058,0x455356)
	for i in 23:
		box(gate.position.x+0.043,gate.end.y-0.125*(i+1),-0.189,gate.size.x-0.086,0.115,0.052,0x85918f)
	for x in [0.58,3.164]:
		box(x,FOOT,-0.139,0.062,gate.end.y-FOOT,0.043,METAL)
	# Slotted vents and the recessed pull above the keyhole.
	for j in 3:
		for i in 12:
			box(0.777+0.194*i,2.184+0.125*j,-0.14,0.123,0.044,0.01,0x364043)
	box(1.737,0.561,-0.138,0.34,0.235,0.017,0x687976)
	box(1.763,0.661,-0.125,0.288,0.086,0.018,METAL)
	box(1.752,0.728,-0.111,0.31,0.025,0.05,0xb7bbb4)
	box(1.887,0.593,-0.125,0.044,0.046,0.018,0x292c2c)
	_driveway(gate.position.x,gate.size.x,0.32)
	for i in range(2,openings.size()):
		var opening: Rect2 = openings[i]
		var x := opening.position.x
		var y := opening.position.y
		window(x,y,opening.size.x,opening.size.y,0,[0.38,0.16,0.24,0.66][i-2],0x53463d,0xcac0a6)
		surround(opening,0,trim,0.078)
		box(x-0.116,opening.end.y+0.075,0,1.438,0.104,0.108,trim)
		balcony(x+0.603,y,1.623,0,0.192,METAL)
	for y in [3.684,6.766,9.814]:
		box(0,y,0,length,0.082,0.083,trim)
	box(0,top-0.112,0,length,0.117,0.182,trim)

# Surveyed joins only. No generic "fill a gap" rule: the other gaps include
# pedestrian alleys, gates, shop entrances and the passages under the arcades.
# Parcel IDs (@ = automatic wall style), street endpoints in bake order, outward
# normal, eave level in world metres, wall, plinth, plinth level, cap, depth.
# The keys also identify the paired views in guion/uniones.html.
const JOINS := {
	30: ["madrid_117","madrid_25",Vector4(88.44,-107.35,88.01,-107.55),Vector2(-0.49913,0.86652),12.27,0xe8cc98,0xd8c09a,6.29,"tile",1.24],
	69: ["cig_b242","cig_4",Vector4(12.66,247.68,13.29,248.24),Vector2(-0.04601,-0.99894),3.49,"brick_tostado",0x8a8478,-5.63,"join",0.37],
	75: ["roma_23","roma_21",Vector4(262.58,43.96,262.42,43.43),Vector2(-0.27086,0.96262),9.51,0xb8b0a0,0x8a8a88,3.63,"tile",4.4],
	77: ["roma_25","roma_23",Vector4(267.69,45.53,267.49,45.3),Vector2(-0.26924,0.96307),9.51,0xb8b0a0,0x8a8a88,3.63,"tile",1.6],
	97: ["valencia_40","valencia_42",Vector4(317.58,15.91,317.58,16.19),Vector2(0.29775,-0.95464),11.17,0xe8c880,0xa8603a,5.37,"join",0.37],
	110: ["toledo_18","toledo_22",Vector4(-243.36,-239.72,-243.82,-239.63),Vector2(-0.59587,0.80308),6.01,"brick_red",0x9a9a98,3.75,"cap",0.37],
	114: ["toledo_22","toledo_20",Vector4(-249.92,-244.16,-250.18,-244.79),Vector2(-0.59596,0.80301),7.37,0xb8bcbc,0x9a9a98,5.51,"tin",0.37],
	115: ["delicias_21","delicias_19",Vector4(144.74,-318.11,144.4,-318.83),Vector2(-0.39963,0.91668),18.77,0xf2eee4,0xd8ccb0,13.9,"join",0.37],
	126: ["trc_11","trc_9",Vector4(-98.9,350.24,-99.4,349.41),Vector2(-0.97101,-0.23902),-2.28,"brick_buff",0xd8cdb8,-8.56,"tile",3.9],
	137: ["rafael_29d","rafael_29",Vector4(369.49,-102.35,368.89,-102.91),Vector2(-0.23099,0.97296),9.16,"brick_red",0x9a9a98,6.2,"cap",0.37],
	140: ["rafael_31","rafael_29d",Vector4(374.93,-101.46,374.29,-101.23),Vector2(-0.23071,0.97302),11.8,"brick","stone",6.04,"join",0.37],
	144: ["toledo_20","toledo_20b",Vector4(-284.21,-270.03,-284.72,-270.4),Vector2(-0.58042,0.81432),7.37,0xb8bcbc,0x9a9a98,5.51,"tin",0.37],
	164: ["@1","@3",Vector4(-448.04,-21.26,-447.45,-21.27),Vector2(-0.28297,-0.95913),8.89,0xdfd5ba,"brick_red",5.89,"tile",0.74],
	168: ["vin_x3","@1",Vector4(15.3,456.78,14.51,457.26),Vector2(0.94951,0.31373),-5.62,0xe6ddca,0xa77b46,-11.94,"tile",1.2],
	191: ["monjas_9","monjas_5",Vector4(-515.5,8.9,-515.61,9.21),Vector2(0.94027,0.34043),10.07,0xece4d4,"stone",3.99,"tile",1.45],
	211: ["huertos_17","huertos_15",Vector4(-190.94,-553.92,-190.56,-553.6),Vector2(0.99982,0.01906),21.43,0xd86a3a,0xbcbab7,15.35,"tile",4.3],
	220: ["sap_8","sap_10",Vector4(-591.79,-95.42,-591.94,-95.03),Vector2(-0.20702,0.97834),5.98,0xa89878,0x8a7a68,2.68,"cap",0.37],
	228: ["vm_14","stana_101",Vector4(603.64,144.16,604.06,144.98),Vector2(0.38262,-0.92391),4.64,"brick_brown",0xc8b8a0,-1.24,"join",0.37],
	236: ["flo_68","flo_70",Vector4(-528.53,-342.64,-528.48,-342.86),Vector2(-0.9912,-0.13238),15.32,"brick_orange",0xa8a49c,11.94,"tile",5],
	247: ["nin_5","nin_3",Vector4(656.2,-113.5,656.23,-113.45),Vector2(0.99979,-0.0206),5.36,"brick_red",0xb05a40,-0.29,"join",0.37],
	252: ["sol_19","sol_17",Vector4(629.15,-268.95,628.65,-269.33),Vector2(0.03444,0.99941),8.42,0xf4f2ec,0xc87048,2.84,"join",0.37],
	259: ["sol_21","sol_19",Vector4(636.42,-269.62,635.94,-269.17),Vector2(0.03453,0.9994),8.42,0xe8a888,"stone",2.07,"join",0.37],
	261: ["sag_16","sag_22",Vector4(538.71,438.31,539.49,438.85),Vector2(0.99975,0.0225),-3.45,0xe0b070,0xa8a8a0,-7.25,"cap",0.37],
	265: ["sag_22","sag_20",Vector4(539.35,445.33,538.77,445.92),Vector2(1.0,-0.00223),-4.73,0xf0d0b8,0xa8a8a4,-7.81,"join",0.37],
	278: ["sol_30","sol_32",Vector4(665.11,-263.28,665.34,-263.39),Vector2(-0.03561,-0.99937),7.7,"brick_red","brick_dark",1.62,"tile",5.5],
	281: ["bds_10","dja_1",Vector4(653.25,305.25,653.2,305.24),Vector2(-0.12767,0.99182),1.48,0xf2f0ea,0xe0b8a8,-2.02,"cap",0.37],
	284: ["ang_24","vaf_t2",Vector4(-680.38,-260.61,-680.33,-260.73),Vector2(-0.89772,-0.44058),9.72,0xa4a298,0x949288,6.95,"cap",0.37],
	287: ["vaf_12","vaf_14",Vector4(-675.92,-284.99,-675.64,-284.22),Vector2(0.90044,0.43498),14.99,0xf4f4f2,0xa89070,8.91,"join",0.37],
	289: ["maria_16","maria_18",Vector4(739.0,-140.1,739.03,-140.15),Vector2(-0.99695,0.07807),3.38,0xf2efe8,0xa89a90,-0.37,"join",0.37],
	317: ["fgl_9","fgl_7",Vector4(701.11,622.6,701.14,622.45),Vector2(-0.97488,-0.22272),-13.9,0xc4c8ca,0x9c9b95,-16.63,"cap",6],
	324: ["@4","@4",Vector4(354.11,928.27,354.61,928.18),Vector2(-0.93067,-0.36587),-14.81,0x9ba3ae,0x556271,-19.53,"rib",6],
	325: ["mh_11","mh_9",Vector4(738.72,664.74,738.75,664.5),Vector2(-0.99201,-0.12612),-14.56,"brick_red",0xb8a078,-17.74,"tile",2],
	326: ["@4","@4",Vector4(349.05,940.45,349.52,940.12),Vector2(-0.93158,-0.36354),-15.02,0x9ba3ae,0x556271,-19.74,"rib",6],
}

# Require both endpoints on the specified buildings. Moving a plot or handing
# a house over to a special building invalidates the repair, not the building.
static func joint_specs() -> Array:
	var result := []
	if MapData.town != "":
		return result
	var wanted := {}
	for row in JOINS.values():
		var pair: Vector4 = row[2]
		wanted[Vector2(pair.x,pair.y)] = row[0]
		wanted[Vector2(pair.z,pair.w)] = row[1]
	var present := {}
	var names := {}
	for name in wanted.values():
		names[name] = true
	for house in MapData.houses:
		if not names.has(house.id) or Short.HOUSES.get(house.id)==["obra"]:
			continue
		for piece in house.pieces:
			var ring: Array = piece.ring
			for i in range(0,ring.size(),2):
				var point := Vector2(ring[i],ring[i+1])
				if wanted.get(point)==house.id:
					present[point] = true
	for style in MapData.walls.size():
		var key := "@"+str(style)
		if not names.has(key):
			continue
		var walls: Array = MapData.walls[style]
		for i in range(0,walls.size(),7):
			for j in [i,i+2]:
				var point := Vector2(walls[j],walls[j+1])
				if wanted.get(point)==key:
					present[point] = true
	for number in JOINS:
		var row: Array = JOINS[number]
		var pair: Vector4 = row[2]
		var end := Vector2(pair.x,pair.y)
		var start := Vector2(pair.z,pair.w)
		if not present.has(start) or not present.has(end):
			continue
		var normal: Vector2 = row[3].normalized()
		var axis := Vector2(normal.y,-normal.x)
		var span := (end-start).dot(axis)
		var step := (end-start).dot(normal)
		var origin := start + normal*minf(0,step)
		var level := MapData.height((start+end)*0.5)
		result.append({"id":"street_join","number":number,"o":[origin.x,origin.y],
			"u":[axis.x,axis.y],"len":span,"base":level,"h":row[4]-level,"step":step})
	return result

# Use the houses' normal cell batches, with no collision or pavement. Keep
# the step between the two fronts: a return on the projecting side and a
# recessed finish against the other jamb.
func _street_join() -> void:
	var row: Array = JOINS[def.number]
	var paint = "r"+str(row[5]) if row[5] is int else row[5]
	var plinth = row[6]
	var foot: float = row[7]-base
	var kind: String = row[8]
	var depth: float = row[9]
	var step: float = def.step
	var cheek := minf(0.055,length*0.28)
	var wall_depth := minf(depth,0.42)
	# Valencia 40 is set forward of its plot under the long balcony.
	# Turn the corner with a single pier overlapping both actual jambs.
	if def.number==97:
		var jamb := _local(Vector2(317.58,15.4))
		box(-0.035,FOOT,-0.36,jamb.x+0.15,top-FOOT,jamb.y+0.337,paint)
		box(-0.048,FOOT,-0.33,jamb.x+0.166,foot-FOOT,jamb.y+0.323,plinth)
		return
	var backing := 0.18 if def.number==77 else 0.035
	box(-backing,FOOT,-wall_depth,length+2*backing,top-FOOT,wall_depth-0.058,paint)
	box(-0.024,FOOT,-0.096,length+0.048,foot-FOOT,0.065,plinth)
	if absf(step)>0.045:
		# Behind the projecting house, carry the return past its thin front
		# skin. Otherwise an oblique view can see into the plot (Valencia).
		var lap := 0.225 if def.number==77 else 0.064
		var x := length-cheek if step>0 else -lap
		box(x,FOOT,-0.141,cheek+lap,top-FOOT-0.006,absf(step)+0.132,paint)
		box(x-0.006,FOOT,-0.109,cheek+lap+0.012,foot-FOOT-0.004,absf(step)+0.106,plinth)
	# Both ends of Roma 23 also sit ahead of the surveyed edge.
	if def.number in [75,77]:
		var end := Vector2(262.61,44.07)
		if def.number==77:
			end += Vector2(0.9614,0.2753)*4.94
		var tip := _local(end)
		var x := tip.x-0.034 if def.number!=77 else tip.x-0.105
		var z := maxf(0,step) - 0.091
		box(x,FOOT,z,0.139,top-FOOT-0.013,tip.y-z-0.009,paint)
		box(x-0.005,FOOT,z+0.006,0.149,foot-FOOT-0.012,tip.y-z-0.01,plinth)
	if kind=="tin" or kind=="rib":
		var ribs := maxi(2,roundi(length/0.165))
		for i in ribs:
			box((i+0.5)*length/ribs-0.017,foot,-0.072,0.034,top-foot-0.008,0.047,0x939ba1)
	if kind=="tile" or kind=="rib":
		var reach := 0.13 if kind=="tile" else 0.018
		var rise := minf(1.05,depth*0.245) if kind=="tile" else 0.0
		box(-0.024,top-0.101,-0.184,length+0.048,0.106,reach+0.18,0xa85533 if kind=="tile" else 0x98a0a9)
		var a := Vector3(-0.04,top,reach)
		var b := Vector3(length+0.04,top,reach)
		var back := Vector3(0,rise,-depth-reach)
		_tile_plane(PackedVector3Array([a,b,b+back,a+back]),true)
		if rise>0:
			_reveal(a,a+back,top-0.083,paint)
			_reveal(b+back,b,top-0.083,paint)
	elif kind=="cap" or kind=="tin":
		box(-0.016,top-0.031,-depth,length+0.032,0.082,depth+0.038,0xeee9de)

# Two covered parts with no above-ground storeys in the source data.
# Each sits behind an existing front and strictly inside a closed block.
# Keys are the original front's ID, footprint, height and missing roof ring.
const INFILLS := {
	"paz_t718": [
		[377.42,331.99,376.54,331.51,379.47,326.21,380.35,326.69],2.9,
		[373.66,329.91,376.56,331.52,379.67,325.87,377.41,323.13]],
	"flo_62": [
		[-532.05,-319.83,-531.16,-319.68,-532.86,-309.88,-533.75,-310.03],2.8,
		[-531.14,-319.91,-532.85,-310.08,-528.10,-310.34,-526.99,-316.46,-529.13,-316.28,-529.49,-320.07]]
}

static func enclosed_specs() -> Array:
	var result := []
	if MapData.town != "":
		return result
	for house in MapData.houses:
		if not INFILLS.has(house.id) or Short.HOUSES.get(house.id)==["obra"]:
			continue
		var row: Array = INFILLS[house.id]
		if house.pieces.size()!=1 or house.pieces[0].ring!=row[0] or not is_equal_approx(house.h,row[1]):
			continue
		var roof := PackedVector2Array()
		for i in range(0,row[2].size(),2):
			roof.append(Vector2(row[2][i],row[2][i+1]))
		# Do not build over a new route if a later bake opens the block.
		for block: PackedVector2Array in MapData.outlines:
			if not Geometry2D.is_point_in_polygon(roof[0],block):
				continue
			if Geometry2D.clip_polygons(roof,block).is_empty():
				result.append({"id":"covered_plot","front":house.id,"o":house.o,
					"u":house.u,"len":house.len,"base":house.base,"h":house.h})
				break
	return result

func _covered_plot() -> void:
	var shape := _ring_for(INFILLS[def.front][2],0)
	if not Geometry2D.is_polygon_clockwise(shape):
		shape.reverse()
	var roof := PackedVector3Array()
	for p in shape:
		roof.append(Vector3(p.x,top+0.07-0.108*(p.y+1.0),p.y))
	_tile_plane(roof,false,"uralita")
	var plaster := "r"+str(0xf4f2ec if def.front=="paz_t718" else 0xc5c1b6)
	for i in roof.size():
		var a := roof[i]
		var b := roof[(i+1)%roof.size()]
		_reveal(b,a,FOOT,plaster)

# Unbuilt street lots, by survey view. The facade endpoints already include the
# setback from the road. Rear corners and gate jambs are in the facade frame.
# Keep the rear yard beyond the garage open where the neighbours' walls turn.
const STREET_PLOTS := {
	407: [Vector2(737.6153,-12.6901),Vector2(723.5257,-15.8700),Vector2(-0.5558,-5.26),Vector2(13.8242,-5.40),3.98,Vector2(4.62,9.78)],
	156: [Vector2(349.5151,-108.5371),Vector2(363.1642,-105.2554),Vector2(-0.3538,-5.89),Vector2(13.6262,-5.80),3.77,Vector2.ZERO],
	121: [Vector2(273.1106,-187.1990),Vector2(254.1794,-192.9694),Vector2(-0.0281,-6.71),Vector2(19.7819,-6.61),3.90,Vector2.ZERO],
	336: [Vector2(233.9404,-579.7235),Vector2(243.0598,-592.4526),Vector2(-3.7879,-12.55),Vector2(10.1621,-16.74),4.87,Vector2.ZERO],
	117: [Vector2(311.1483,-29.7630),Vector2(319.7051,-27.5738),Vector2(0.0629,-4.24),Vector2(8.8629,-4.13),3.91,Vector2(0.79,4.96)],
	131: [Vector2(324.2464,-105.4906),Vector2(319.6533,-106.5180),Vector2(-0.315,-8.62),Vector2(4.6191,-8.62),4.12,Vector2(0.31,4.29)],
	308: [Vector2(444.8841,377.5061),Vector2(447.6087,370.2205),Vector2(0.5882,-4.62),Vector2(8.2882,-4.65),3.92,Vector2(3.19,7.23)]
}

# Match one real frontage even when a detached shed shares its plot.
# Each value records the catalogue length and the measured overrun
# (negative at the start, positive at the end). A new survey of the
# plot must still agree with both measurements to change the house.
const REVIEWED_CORNERS := {
	"mon_rs46":Vector2(11.76,1.803), "com_34":Vector2(12.61,2.861),
	"romero_11":Vector2(18.07,1.951), "jym_rs26":Vector2(10.04,1.405),
	"real_49":Vector2(10.53,0.856), "sanisidro_49":Vector2(21.95,0.809),
	"rosa_15":Vector2(7.78,0.763), "arcos_13":Vector2(8.76,0.709),
	"sfran_13":Vector2(16.65,0.638), "romero_33":Vector2(10.57,0.597),
	"fle_14":Vector2(14.41,0.666), "lev_st58":Vector2(8.78,0.509),
	"jym_10":Vector2(7.86,0.749), "mon_n25":Vector2(12.51,1.859),
	"rem_fp20":Vector2(19.53,0.769), "trsanto_28":Vector2(19.30,-3.168),
	"zur_blq":Vector2(12.67,-2.775), "cip_19":Vector2(31.00,-2.623),
	"sblas_30":Vector2(10.16,-2.358), "co_m123a":Vector2(15.40,-2.339),
	"sag_1":Vector2(10.46,-2.292), "terradas_15":Vector2(10.00,1.894),
	"spi_paz9":Vector2(9.53,-1.874), "sanisidro_55":Vector2(10.43,-1.601),
	"co_14":Vector2(11.40,1.273), "constitucion_44":Vector2(5.90,1.251),
	"arcos_15":Vector2(8.29,-1.155), "jym_8":Vector2(16.13,-1.032),
	"clavel_eu1":Vector2(12.51,-0.825), "rui_va23":Vector2(10.69,-0.779),
	"rosa_12":Vector2(7.60,-0.772), "flo_61":Vector2(6.03,-0.703),
	"veg_sap25":Vector2(12.22,-0.678), "pla_8":Vector2(11.15,0.662),
	"cajal_18":Vector2(9.00,0.597), "rol_b46":Vector2(7.73,-0.597),
	"peso_24":Vector2(8.84,-0.578), "fle_1":Vector2(21.59,-0.472),
	"olv_mon3":Vector2(11.79,-0.456), "paz_11":Vector2(12.10,-0.449),
	"amargura_b720":Vector2(13.86,0.419), "madrid_2":Vector2(13.87,0.399),
	"delicias_36d":Vector2(6.99,0.376), "romero_d16":Vector2(12.55,-0.373),
	"sjd_27d":Vector2(13.55,-0.345), "jx_44":Vector2(10.85,0.339),
	"monjas_b813":Vector2(17.45,0.315),
	"toledo_x13":Vector2(9.89,-0.314), "real_67":Vector2(6.58,-0.286),
	"cip_x1":Vector2(21.86,0.264), "romero_5":Vector2(8.12,0.221),
	"clavel_19":Vector2(14.24,-0.212), "valencia_37":Vector2(13.01,-0.204),
	"pla_fp16":Vector2(18.15,-0.561)
}

# These fronts have trim in absolute metres or an opening at the very
# edge. Fit only the front storeys, leaving the flank on its own scale.
class FittedHouse extends "res://scripts/casas.gd":
	func _from_spec(spec: Dictionary) -> void:
		for floor_spec in spec.floors:
			for op in floor_spec.get("open",[]):
				var gap := (0.13+float(op[2])*0.5)/length
				op[1] = clampf(op[1],gap,1.0-gap)
			for patch in floor_spec.get("patches",[]):
				var half := float(patch[1])*0.5
				var x := float(patch[0])*length
				var a := maxf(0,x-half)
				var b := minf(length,x+half)
				patch[0] = (a+b)*0.5/length
				patch[1] = b-a
		super._from_spec(spec)

static func _corner_edge(h: Dictionary) -> Dictionary:
	if h.get("clavel",false) or not Short.HOUSES.has(h.id):
		return {}
	var spec: Array = Short.HOUSES[h.id]
	if spec.size()<2 or spec[0]=="obra":
		return {}
	for level in spec:
		if "shop " in str(level) or "hueco" in str(level) or "quiebro" in str(level):
			return {}
	var origin := Vector2(h.o[0],h.o[1])
	var axis := Vector2(h.u[0],h.u[1]).normalized()
	var width: float = h.len
	var found := {}
	for piece in h.pieces:
		for edge in piece.edges:
			if edge[4] or not edge[5]:
				continue
			var a := Vector2(edge[0],edge[1])
			var b := Vector2(edge[2],edge[3])
			if axis.dot(b-a)<0:
				var tmp := a
				a = b
				b = tmp
			if absf(axis.cross(a-origin))>0.12 or absf(axis.cross(b-origin))>0.12:
				continue
			if axis.dot(b-a)<maxf(4.5,width*0.70):
				continue
			var left := axis.dot(a-origin)
			var right := width-axis.dot(b-origin)
			# Short edges along the same street can be party walls or
			# recesses. Require a measurable incursion into a cross street.
			for start in [true,false]:
				var excess: float = left if start else right
				if excess<0.20 or excess>width*0.25:
					continue
				var tip: Vector2 = origin if start else origin+axis*width
				var road := MapData.road_edge_dist(tip)
				var corner: Vector2 = a if start else b
				if road>0 or MapData.road_edge_dist(corner)-road<0.35*excess:
					continue
				if not found.is_empty():
					return {} # ambiguous front
				# In La Plata the rendered front ends before the far
				# corner. Never extend it over the plain part of the wall.
				var dir := a.direction_to(b)
				var first := a+dir*maxf(0.0,-left)
				var last := b-dir*maxf(0.0,-right)
				found = {"a":first,"b":last,"cut":-excess if start else excess}
	return found

static func _align_corners() -> void:
	var survey := OS.get_cmdline_user_args().has("--esquinas")
	for h in MapData.houses:
		if not survey and not REVIEWED_CORNERS.has(h.id):
			continue
		var edge := _corner_edge(h)
		if edge.is_empty():
			continue
		var expected: Vector2 = REVIEWED_CORNERS.get(h.id,Vector2.ZERO)
		var reviewed: bool = is_equal_approx(h.len,expected.x) and absf(edge.cut-expected.y)<0.02
		var a: Vector2 = edge.a
		var b: Vector2 = edge.b
		# Retain the original basis when the start is already exact.
		var origin := Vector2(h.o[0],h.o[1])
		var axis := Vector2(h.u[0],h.u[1]).normalized()
		var keep_basis := origin.distance_to(a)<0.005 and absf(axis.cross(b-origin))<0.04
		var span := axis.dot(b-origin) if keep_basis else a.distance_to(b)
		if survey:
			print("ESQUINA ",h.id," ",h.o," %.2f -> %.2f m "%[h.len,span],"inicio " if edge.cut<0 else "final ","ajustada" if reviewed else "revisar")
		if reviewed:
			if not keep_basis:
				var u := a.direction_to(b)
				h.o = [a.x,a.y]
				h.u = [u.x,u.y]
			h.len = span
			if h.id in ["trsanto_28","sblas_30","co_14","constitucion_44","clavel_eu1"]:
				h.fit_corner = true

# Las Viñas and Travesía de las Cruces are separate private plots.
# Nothing in either boundary shares the school's collision or gate.
const VINA_EDGE := [Vector2(-101.28,360.49),Vector2(-105.46,379.64),
	Vector2(-103.77,381.77),Vector2(-90.22,383.86)]
const CRUCES_GATE := [Vector2(-91.61,327.57),Vector2(-92.45,330.35)]

static func _school_neighbors(result: Array) -> void:
	var p := VINA_EDGE
	_cc_plot(result,"vina_verja",[_finca_strip(p[2],p[3]),_finca_strip(p[0],p[1]),_finca_strip(p[1],p[2])])
	_cc_plot(result,"cruces_verde",[_finca_strip(CRUCES_GATE[0],CRUCES_GATE[1])])

func _cruces_verde(w: float) -> void:
	_cc_walk(w,1.94,0.062)
	var metal := 0x265137
	var sill := _ground(w/2,0,0.04).y
	var key := "r"+str(0xb9a892)
	for x in [-0.08,w-0.18]:
		box(x,FOOT,-0.31,0.26,sill+2.17-FOOT,0.33,key)
		box(x-0.03,sill+2.17,-0.35,0.32,0.074,0.42,0x8c8275)
	box(0.17,FOOT,-0.2,w-0.34,sill+0.58-FOOT,0.079,metal)
	_rail(0.18,w-0.36,-0.169,sill+0.53,1.59,metal)
	for x in [0.18,w/2-0.04,w-0.24]:
		box(x,FOOT,-0.184,0.07,sill+2.1-FOOT,0.092,metal)
	for dy in [0.56,1.83]:
		box(0.18,sill+dy,-0.14,w-0.36,0.067,0.066,metal)
	# Faded notice wired to the left leaf.
	box(0.27,sill+1.11,-0.077,0.99,0.62,0.026,0xe5e1ce)
	box(0.36,sill+1.55,-0.046,0.8,0.07,0.008,0x457492)
	for j in 4:
		box(0.38,sill+1.45-0.064*j,-0.046,0.72-0.08*(j%3),0.02,0.009,0x798c8c)
	box(w/2-0.19,sill+0.9,-0.093,0.34,0.061,0.081,0x3c4538)
	box(w/2-0.043,sill+0.82,-0.012,0.081,0.116,0.031,0xa88753)

func _vina_gate(x: float,w: float) -> void:
	var y := _ground(x+w/2,0,0.046).y
	var metal := 0x49453d
	box(x,FOOT,-0.24,w,y+0.13-FOOT,0.21,0x998068)
	for j in 2:
		var a := x+j*w/2
		for h in [0.23,1.18,1.95]:
			box(a,y+h,-0.145,w/2,0.041,0.051,metal)
		for dx in [0,w/2-0.053]:
			box(a+dx,y+0.12,-0.15,0.053,2.04,0.072,metal)
		for i in range(1,14):
			var l := a+i*w/28
			box(l-0.013,y+0.136,-0.115,0.026,2.085,0.031,metal)
			_bar(Vector2(l-0.029,y+2.17),Vector2(l,y+2.25),-0.1,0.034,metal)
			_bar(Vector2(l+0.029,y+2.17),Vector2(l,y+2.25),-0.1,0.034,metal)
		_bar(Vector2(a,y+(1.15 if j==0 else 1.94)),Vector2(a+w/2,y+(1.94 if j==0 else 1.15)),-0.16,0.034,metal)
	box(x+w/2-0.18,y+0.96,-0.105,0.36,0.083,0.061,metal)
	box(x+w/2-0.045,y+0.88,-0.041,0.09,0.119,0.037,0x91754c)

func _vina_verja(w: float) -> void:
	var p := VINA_EDGE
	var gate := w-5.73
	var key := "r"+str(0xcbb496)
	_arroyo_wall(-0.075,gate,2.77,key)
	_arroyo_wall(w-0.65,w+0.045,2.23,key)
	box(gate-0.106,FOOT,-0.27,0.12,_ground(gate,0,2.72).y-FOOT,0.29,0x874732)
	_vina_gate(gate,w-0.65-gate)
	_cc_walk(w,1.35,0.058)
	var a: Vector2 = p[0].lerp(p[1],0.739)
	var b: Vector2 = p[3].lerp(Vector2(-85.4,364.23),0.326)
	var side := _street_edge(a,p[1])
	_arroyo_wall(-0.07,side+0.065,2.77,key)
	var corner := _street_edge(p[1],p[2])
	_arroyo_wall(-0.05,corner+0.05,2.77,key)
	# Keep the chamfer paved across the seam between both sidewalks.
	var lip := Vector2(-107.13,382.6)
	_ugena_floor(PackedVector2Array([p[1],p[2],Vector2(-103.82,383.13),lip,
		Vector2(-106.64,379.51)]),"solado",0.066)
	_ugena_floor(PackedVector2Array([a,p[1],p[2],p[3],b]),"grava",0.033)
	# The neighbour's rendered gable and tiled roof run along the court,
	# with the existing school fence remaining on its own side.
	var rear := Vector2(-85.4,364.23)
	var shell := PackedVector2Array([a,b,rear,p[0]])
	var roof := PackedVector3Array()
	var eave := MapData.height(a.lerp(b,0.5))-base+5.25
	for i in 4:
		var q := _local(shell[i])
		roof.append(Vector3(q.x,eave+(0.76 if i>=2 else 0.0),q.y))
	for i in 4:
		_reveal(roof[(i+1)%4],roof[i],FOOT,"r"+str(0xb9afa1))
	_tile_plane(roof,false,"tiles")
	var face := _street_edge(p[0],a)
	_arroyo_wear(0,face,0.73,0.036,0xa48d73,5)
	_finca_wire(face,eave-0.47,0.023)
	_yard_frame(a,b-a)
	var d := a.distance_to(b)
	box(-0.055,eave-0.1,-0.17,d+0.11,0.16,0.38,0x946549)
	for i in 3:
		box(0,eave-0.7-i*1.48,-0.015,d,0.052,0.041,0x9d9587)
	for i in range(1,4):
		box(d*i/4,FOOT,-0.014,0.039,eave-FOOT,0.036,0xa69e90)
	box(d-0.31,FOOT,0,0.105,eave-FOOT,0.12,0x72695e)
	_yard_frame(p[3],b-p[3])
	_cip_wall(0.055,p[3].distance_to(b),1.81,true)
	_xf = Transform3D.IDENTITY

# These are closed private garages. Use the same continuous footprint for
# physics, pedestrians, the map and vegetation, including behind the gates.
static func plan_plots() -> Array:
	var result := []
	if MapData.town != "":
		return result
	_align_corners()
	_seal_drawn_fronts()
	for number in STREET_PLOTS:
		var row: Array = STREET_PLOTS[number]
		var start: Vector2 = row[0]
		var axis := start.direction_to(row[1])
		var width := start.distance_to(row[1])
		var left: Vector2 = row[2]
		var right: Vector2 = row[3]
		var gate: Vector2 = row[5]
		var frame := Transform2D(axis,Vector2(-axis.y,axis.x),start)
		var rear := [left,right]
		var poly: PackedVector2Array = frame*PackedVector2Array([Vector2.ZERO,Vector2(width,0),right,left])
		_register_plot(poly)
		result.append({"id":"street_plot","number":number,"o":start,"u":axis,"len":width,
			"h":row[4],"base":MapData.height(start.lerp(row[1],0.5)),"rear":rear,"gate":gate})
	result.append(_juan_plan())
	_valencia_roma_plan(result)
	_four_plan(result)
	_mag_plan(result)
	_five_plan(result)
	_santo_plan(result)
	_arroyuelo_plan(result)
	_cipreses_plan(result)
	_tvinas_plan(result)
	_cierres_plan(result)
	_lindes_plan(result)
	_patio_plan(result)
	_repaso_plan(result)
	_infill_plan(result)
	_school_plan(result)
	_turleque_plan(result)
	var courts := Oasis.plan()
	_register_plot(courts.boundary)
	result.append(courts)
	var rn := ReyesNueva.plan()
	for section in rn.walls:
		_register_plot(_finca_strip(section[0],section[1],0.26))
	result.append(rn)
	var rui := Ruisenor.plan()
	_register_plot(PackedVector2Array(Ruisenor.GARDEN))
	result.append(rui)
	_register_plot(PackedVector2Array(Oliva.HOUSE))
	result.append(Oliva.plan())
	result.append(VistaAlegre.plan())
	result.append(DonPedro.plan())
	for corner in Esquinas.plans()+Esquinas.second_plans()+Cerradas.corner_plans():
		_register_plot(corner.outline)
		result.append(corner)
	for site in Entradas.plans():
		if site.has("boundary"):
			_register_plot(site.boundary)
		result.append(site)
	return result

static func _register_plot(poly: PackedVector2Array) -> void:
	if not MapData.outlines.has(poly):
		MapData.outlines.append(poly)
		if not MapData._wall_grid.is_empty():
			for i in poly.size():
				var p := poly[i]
				var q := poly[(i+1)%poly.size()]
				MapData._grid_add(MapData._wall_grid,p.min(q),p.max(q),[p,q])
	MapData.keep_walk_clear(poly)

# Measured distances along each drawn facade. Multiple recesses can share
# one house. Keep each span separate and leave the rest of the outline alone.
# Values are the original length followed by occupied intervals, in metres.
const DRAWN_FRONTS := {
	"santo_3": [41.0,Vector2(23.25,35.63)],
	"segadores_20": [16.37,Vector2(5.58,14.08)],
	"vpa_13": [18.4,Vector2(6.48,11.31)],
	"stana_28": [34.66,Vector2(11.02,21.5)],
	"argentina_31": [9.6,Vector2(0,5.5)],
	"tri_e143": [39.32,Vector2(16.77,19.81)],
	"dul_18": [28.28,Vector2(6.31,17.45)],
	"dul_5": [24.99,Vector2(4.73,12.24)],
	"sap_6": [28.13,Vector2(10.91,17.87)],
	"cip_m119": [24.256234,Vector2(2.66,4.32),Vector2(13.47,18.64)],
	"co_m123": [45.51,Vector2(0,7.13)],
	"segadores_2": [17.0,Vector2(7.27,14.76)],
	"flo_x2v": [14.96,Vector2(5.45,7.76)],
	"vin_rs65": [14.67,Vector2(3.74,8.6)],
	"pas_4": [12.67,Vector2(4.95,10.07)],
	"cvd_3x": [12.09,Vector2(6.13,7.69)],
	"rza_a24i": [8.95,Vector2(7.5,8.95)],
	"jx_2s": [24.04,Vector2(4.72,7.04),Vector2(12.58,15.87)],
	"vm_t3": [12.73,Vector2(9.42,12.62)],
	"car_18": [10.91,Vector2(0,2.73)],
	"bds_6": [21.7,Vector2(3.34,6.66)],
	"bds_6a": [13.99,Vector2(5.38,9.38)]
}

# Rosa 6, 8 and 10. The outline of the row includes the front gates,
# but omits the low side walls built by Casas._rosa. Use the same
# setback for each end, including the longer wall beside the front door.
static func rosa_returns(house: Dictionary) -> Array:
	var spec: Array = Short.ROSAS[house.id]
	var a := Vector2(house.o[0],house.o[1])
	var u := Vector2(house.u[0],house.u[1]).normalized()
	var out := -u.orthogonal()
	var result := []
	for side in 2:
		var forward: bool = (side==0)==(spec[0]=="L")
		var depth: float = spec[2] if forward else spec[3]
		var start := a+u*(0.0 if side==0 else float(house.len)-0.12)
		var rear := start+out*depth
		var front := start-out*0.2
		result.append(PackedVector2Array([front,front+u*0.12,rear+u*0.12,rear]))
	return result

const RUI_LEFT := Vector2(614.03,586.09)
const RUI_GATE := Vector2(619.34,575.29)
const RUI_YARD := [RUI_LEFT,RUI_GATE,Vector2(617.91,574.56),Vector2(612.53,585.4)]

static func _seal_drawn_fronts() -> void:
	for house in MapData.houses:
		if house.id == "parto_b301":
			for ring in preload("res://scripts/portal_parto.gd").boundaries(house):
				_register_plot(ring)
		if house.id in ["rosa_6","rosa_8","rosa_10"]:
			for ring in rosa_returns(house):
				_register_plot(ring)
		if not DRAWN_FRONTS.has(house.id):
			continue
		var spans: Array = DRAWN_FRONTS[house.id]
		if not is_equal_approx(house.len,spans[0]):
			continue
		var a := Vector2(house.o[0],house.o[1])
		var u := Vector2(house.u[0],house.u[1]).normalized()
		for i in range(1,spans.size()):
			var span: Vector2 = spans[i]
			_register_plot(_finca_strip(a+u*span.x,a+u*span.y,0.18))

const Tapias := preload("res://scripts/tapias_repaso.gd")

const Calles := preload("res://scripts/calles_recuperadas.gd")

func _calle_recuperada() -> void:
	Calles.new().build(self)

const Solares := preload("res://scripts/solares_bordes.gd")

func _suceso_ladrillo() -> void:
	Solares.warehouse(self,false)

func _suceso_lateral() -> void:
	Solares.warehouse(self,false)

func _suceso_panel() -> void:
	Solares.warehouse(self,true)

func _suceso_medio() -> void:
	Solares.warehouse(self,false)

func _suceso_remate() -> void:
	Solares.warehouse(self,false)

func _suceso_este() -> void:
	Solares.warehouse(self,false)

func _borde_solar() -> void:
	Solares.new().build(self)

static func _repaso_plan(result: Array) -> void:
	for plot in Calles.plans():
		for ring in plot.rings:
			_register_plot(ring)
		result.append(plot)
	for plot in Solares.plans():
		for ring in plot.rings:
			_register_plot(ring)
		result.append(plot)
	var rollo := Rollo.plan()
	result.append(rollo)
	for number in Tapias.FRONTS:
		var row: Array = Tapias.FRONTS[number]
		var line: Array = row[0]
		var a: Vector2 = line[0]
		for i in line.size()-1:
			var u: Vector2 = line[i].direction_to(line[i+1])
			_register_plot(_finca_strip(line[i]-u*0.02,line[i+1]+u*0.02,0.31))
		result.append({"id":"tapia_repaso","number":number,"o":a,"u":a.direction_to(line[1]),
			"base":MapData.height(a),"len":a.distance_to(line[1]),"h":row[1]})

func _tapia_repaso() -> void:
	Tapias.new().build(self)

# Juan XXIII meets Valencia. Both low wings still stand in the November
# 2024 panoramas, although the building layer leaves this parcel empty.
# Local origin at the street corner. Negative X follows Juan XXIII south,
# negative Z goes west along Valencia. Only the two wings and wall are solid.
const JX_CORNER := Vector2(444.12,49.34)
const JX_AXIS := Vector2(0.175,-0.98456843)
const JX_LONG := 22.8
const JX_SHORT := 10.4
const JX_DEPTH := 4.4
const JX_END := 22.0
const JX_GATE := 17.55

# Rear courts between Valencia and Roma. The cream corner is a shell:
# the 2024 views through the grilles and the orthophoto both show open sky.
const VAL_JOIN := Vector2(368.96,34.10)
const ROMA_JOIN := Vector2(420.66,84.20)
const ROMA_TURN := Vector2(437.4,88.78)
const JX_IN := Vector2(-JX_AXIS.y,JX_AXIS.x)
const VAL_GATE_END := JX_CORNER-JX_IN*JX_END
const JX_SOUTH := JX_CORNER-JX_AXIS*JX_LONG
const SHED_START := JX_SOUTH-JX_IN*18.0

static func _valencia_roma_plan(result: Array) -> void:
	var joins := 0
	for house in MapData.houses:
		if (house.id=="valencia_52" and house.o==[369.28,32.87]) or (house.id=="roma_49" and house.o==[402.7,82.23]):
			joins += 1
	if joins!=2:
		return
	var inside := VAL_GATE_END.direction_to(VAL_JOIN).orthogonal()*0.32
	var fence := PackedVector2Array([VAL_GATE_END,VAL_JOIN,VAL_JOIN+inside,VAL_GATE_END+inside])
	var shell := PackedVector2Array([ROMA_JOIN,ROMA_TURN,JX_SOUTH,SHED_START+JX_IN*1.86,
		Vector2(423.82,71.24),Vector2(422.04,78.62),Vector2(420.99,82.88)])
	var shed := PackedVector2Array([SHED_START,JX_SOUTH-JX_IN*JX_DEPTH,
		JX_SOUTH-JX_IN*JX_DEPTH+JX_AXIS*5.9,SHED_START+JX_AXIS*5.9])
	for ring in [fence,shell,shed]:
		_register_plot(ring)
	MapData.keep_walk_clear(PackedVector2Array([VAL_JOIN,VAL_GATE_END,JX_CORNER,JX_SOUTH,
		SHED_START,Vector2(369.4,57.6),Vector2(364.1,54.74)]))
	result.append({"id":"valencia_roma","o":ROMA_TURN,"u":JX_AXIS,"len":18.0,"h":3.35,
		"base":MapData.height(ROMA_TURN),"fence":fence,"shell":shell,"shed":shed})

# A staggered grey blockwork texture for the western part of the enclosure.
func _val_blocks(grey := false) -> void:
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	img.fill(Color("cbc7be" if grey else "867762"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1987
	for row in 8:
		for col in 5:
			var x := 64*col-32*(row%2)
			var c := Color("a6a6a3" if grey else "bdac96").darkened(rng.randf_range(0,0.12))
			img.fill_rect(Rect2i(x+1,row*32+1,62,30),c)
			img.fill_rect(Rect2i(x+1,row*32+1,62,1),c.lightened(0.13))
	for i in 5500:
		var x := rng.randi_range(0,255)
		var y := rng.randi_range(0,255)
		img.set_pixel(x,y,img.get_pixel(x,y).darkened(rng.randf_range(0,0.19)))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	# Lots batch by material key, so grey blocks must stay separate.
	var key := "grey_blocks" if grey else "val_blocks"
	_mats[key] = mat
	_tools[key] = Acc.new()

# The asphalt and the town's paving are below the wall. Bridge the
# remaining gap only as far as the existing pavement.
func _court_walk(w: float) -> void:
	for i in ceili(w):
		var l := i*w/ceili(w)
		var r := (i+1)*w/ceili(w)
		var a := _xf*Vector3(l,0,0)
		var b := _xf*Vector3(r,0,0)
		var da := maxf(0.01,MapData.road_edge_dist(spot(a.x,a.z))-0.34)
		var db := maxf(0.01,MapData.road_edge_dist(spot(b.x,b.z))-0.34)
		quad(_ground(l,-0.01,0.04),_ground(r,-0.01,0.04),_ground(r,db,0.04),_ground(l,da,0.04),"solado",Vector3.UP)

func _valencia_wall() -> void:
	_yard_frame(VAL_GATE_END,VAL_JOIN-VAL_GATE_END)
	var w := VAL_GATE_END.distance_to(VAL_JOIN)
	_court_walk(w)
	_val_blocks()
	var change := 13.95
	# Rammed earth over rubble. Erosion has exposed stones along the base.
	var rng := RandomNumberGenerator.new()
	rng.seed = 121
	for i in 9:
		var x := i*change/9
		var dx := change/9
		var y := _ground(x+dx*0.5,0,0).y
		var h := y+2.17+rng.randf_range(-0.09,0.12)
		box(x,FOOT,-0.335,dx,h-FOOT,0.334,"r"+str(0xbb8760))
		box(x,FOOT,0,dx,y+0.52-FOOT,0.024,"stone")
		for j in 6:
			var ax := x+dx*j/6
			var cap := rng.randf_range(0.03,0.14)
			box(ax,h,-0.32,dx/6,cap,0.31,0xb9855e)
			box(ax,y+0.38,0.019,dx/6-0.01,rng.randf_range(0.09,0.31),0.041,
				[0x95644c,0xa57452,0xc28e67,0x966d50][rng.randi_range(0,3)])
		if i%3==1:
			box(x-0.064,FOOT,0,0.137,h-FOOT,0.073,0xc39772)
	# Shallow steps follow the four metres of fall. Carry the black cable
	# over the steps, down the end conduit and into the party wall.
	var n := 13
	var last := Vector2.ZERO
	for i in n:
		var x := change+(w-change)*i/n
		var end := change+(w-change)*(i+1)/n
		var y := _ground((x+end)*0.5,0,0).y
		var cap := y+2.65
		box(x,FOOT,-0.32,end-x,cap-FOOT,0.312,"r"+str(0x9c8b77))
		box(x,cap,-0.36,end-x,0.084,0.395,0xbca88e)
		var foot := y-0.33
		quad(Vector3(x,foot,0),Vector3(end,foot,0),Vector3(end,cap,0),Vector3(x,cap,0),
			"val_blocks",Vector3.BACK,[Vector2(x,cap-foot),Vector2(end,cap-foot),Vector2(end,0),Vector2(x,0)].map(func(p):return p/2.0))
		var pt := Vector2(x+0.12,cap-0.14)
		if i>0:
			_bar(last,pt,0.071,0.036,0x3e3531)
		else:
			box(x+0.084,FOOT,0.032,0.072,pt.y-FOOT,0.071,0x938776)
		last = Vector2(end-0.07,cap-0.14)
		var mid := pt.lerp(last,0.5)+Vector2(0,-0.068)
		_bar(pt,mid,0.071,0.036,0x3e3531)
		_bar(mid,last,0.071,0.036,0x3e3531)
		if i==5 or i==10:
			box(x-0.04,FOOT,0.064,0.072,cap+1.42-FOOT,0.074,0x867c6f)
			box(x-0.047,cap+1.27,0.12,0.085,0.085,0.59,0x867c6f)
			box(x-0.117,cap+1.21,0.56,0.23,0.11,0.53,0x5c5753)
			box(x-0.096,cap+1.188,0.61,0.192,0.023,0.44,0xe5dfbe)
	box(w-0.094,FOOT,-0.36,0.15,last.y+0.19-FOOT,0.44,"r"+str(0xbd986e))

func _roma_grille(x: float,y: float,w: float,h: float,ornate: bool) -> void:
	box(x-0.055,y-0.065,-0.36,w+0.11,0.07,0.45,0xc1aa8d)
	if ornate:
		grille(x,y,w,h,0,0.056)
		for j in 8:
			var p := Vector2(x+w*j/8,y+h-0.16)
			var q := p+Vector2(w/16,0.16)
			_bar(p,q,0.085,0.021,METAL)
			_bar(q,p+Vector2(w/8,0),0.085,0.021,METAL)
	else:
		for i in 6:
			box(x+w*i/5-0.015,y-0.07,0.032,0.03,h+0.14,0.034,METAL)
		for i in 4:
			box(x-0.07,y+i*h/3,0.04,w+0.14,0.033,0.036,METAL)

func _roma_door(x: float,y: float) -> void:
	box(x-0.1,FOOT,-0.29,1.35,y+2.55-FOOT,0.089,0x684638)
	box(x-0.18,y-0.15,-0.22,1.51,0.17,0.48,"stone")
	for j in 2:
		var l := x+j*0.58
		box(l,y,-0.21,0.565,2.4,0.08,"w"+str(0x92674a))
		for pair in [[0.11,0.45],[0.65,1.37],[2.12,0.19]]:
			box(l+0.064,y+pair[0],-0.13,0.435,pair[1],0.044,0xc9ae87)
			box(l+0.098,y+pair[0]+0.034,-0.085,0.367,pair[1]-0.068,0.026,"w"+str(0x906446))
		box(l+0.24,y+1.01,-0.056,0.081,0.085,0.055,0x483a2f)
	box(x+1.24,y+1.34,0.005,0.07,0.132,0.033,METAL)

func _roma_front(w: float,side: bool) -> void:
	_court_walk(w)
	var start := 0.0 if side else 3.08
	var y := _ground(w*0.66,0,0).y
	var cap := y+3.19
	var holes := []
	var openings := [[3.06,1.17,1.43],[8.65,1.06,1.38],[14.65,0.83,1.32]] if side else [[8.0,1.53,1.71],[14.79,1.38,1.67]]
	for v in openings:
		var sill := _ground(v[0],0,0.97).y
		holes.append(Rect2(v[0],sill,v[1],v[2]))
		_roma_grille(v[0],sill,v[1],v[2],not side)
	if not side:
		var step := _ground(11.82,0,0.16).y
		holes.append(Rect2(11.82,step,1.16,2.4))
		_roma_door(11.82,step)
	# There are no rooms behind these windows. Let the opposite walls and
	# weeds show between the bars. The eaves are just a row of coping tiles.
	wall(start,w,FOOT,cap,0,0.36,holes,"r"+str(0xe4d5ba))
	for section in ([[start,w]] if side else [[start,11.82],[12.98,w]]):
		var left: float = section[0]
		var right: float = section[1]
		var a := _ground(left,0.015,0.73)
		var b := _ground(right,0.015,0.73)
		quad(Vector3(left,FOOT,0.015),Vector3(right,FOOT,0.015),b,a,"r"+str(0xc59777),Vector3.BACK)
	box(start,cap,-0.4,w-start,0.089,0.52,0x8e573d)
	var count := roundi((w-start)/0.208)
	for i in count:
		box(start+i*(w-start)/count,cap+0.077,-0.405,0.141,0.068,0.557,[0xaa6546,0xb47553,0x96543b][i%3])
	var ax := 7.13 if side else 6.37
	var vent := _ground(ax,0,0.19).y
	box(ax,vent,0.022,0.43,0.28,0.019,0x46382f)
	for i in 5:
		box(ax+0.054+0.076*i,vent,0.041,0.017,0.28,0.012,0x817266)
	if side:
		# A downpipe at the return covers the two cut edges of the plinth.
		var turn_y := _ground(0,0,0.73).y
		box(-0.094,FOOT,-0.43,0.55,turn_y-FOOT,0.47,"r"+str(0xc59777))
		box(-0.068,turn_y,-0.424,0.521,cap-turn_y,0.451,"r"+str(0xe4d5ba))
		box(-0.07,FOOT,0.045,0.1,cap-FOOT,0.095,0x89765d)
		for dy in [0.35,2.14]:
			box(-0.09,dy,0.037,0.14,0.044,0.124,METAL)
		# Missing plaster by the old post and the barred lights.
		for chip in [1.32,4.41,7.85,10.18,13.93,15.88]:
			var y0 := _ground(chip,0.04,0.51).y
			quad(Vector3(chip,y0,0.04),Vector3(chip+0.38,y0-0.09,0.04),
				Vector3(chip+0.26,y0+0.29,0.04),Vector3(chip+0.15,y0+0.32,0.04),0xb49b7c,Vector3.BACK)
		var pole := w-1.42
		box(pole,FOOT,0.17,0.175,cap+2.23-FOOT,0.16,"w"+str(0x985732))
		box(pole-0.064,cap+1.94,0.145,0.31,0.077,0.217,METAL)
		box(w-0.13,FOOT,-0.4,0.18,cap+0.12-FOOT,0.48,"r"+str(0xc4a483))
	else:
		# Corrugated sheet instead of a garage door at the demolished end.
		var high := _ground(1.35,0,2.33).y
		box(-0.02,FOOT,-0.22,start+0.03,high-FOOT,0.12,0x838787)
		for i in 21:
			box(0,high-0.1-i*0.119,-0.104,start,0.055,0.057,0xa9abaa if i<14 or i%3 else 0x8d7160)
		box(start-0.08,FOOT,-0.34,0.134,cap-FOOT,0.37,"stone")
		box(start+0.25,cap-1.56,0.008,0.32,0.3,0.036,0x837a6c)

func _roma_shell() -> void:
	_yard_frame(ROMA_JOIN,ROMA_TURN-ROMA_JOIN)
	_roma_front(ROMA_JOIN.distance_to(ROMA_TURN),false)
	_yard_frame(ROMA_TURN,JX_SOUTH-ROMA_TURN)
	_roma_front(ROMA_TURN.distance_to(JX_SOUTH),true)
	# The old party wall survives with only part of its triangular gable.
	var rear := SHED_START+JX_IN*1.86
	_yard_frame(rear,JX_SOUTH-rear)
	var w := rear.distance_to(JX_SOUTH)
	box(0,FOOT,-0.26,w,3.8-FOOT,0.27,"r"+str(0xeee6d4))
	box(0,2.47,0.02,w,0.18,0.087,"brick_tostado")
	var profile := [Vector2(0,4.35),Vector2(4,4.0),Vector2(8.5,4.0),Vector2(8.72,4.37),
		Vector2(11.6,5.31),Vector2(13.13,5.05),Vector2(15.54,4.21),Vector2(w,3.87)]
	for i in profile.size()-1:
		var p: Vector2 = profile[i]
		var q: Vector2 = profile[i+1]
		quad(Vector3(p.x,3.8,0),Vector3(q.x,3.8,0),Vector3(q.x,q.y,0),Vector3(p.x,p.y,0),"render",Vector3.BACK)
		_bar(p,q,0.04,0.092,0x91694c)
	# A shallow lean-to along the back of the brick wing.
	_yard_frame(SHED_START,JX_IN)
	var depth := 18.0-JX_DEPTH
	box(0,FOOT,-5.9,depth,3.73-FOOT,5.9,"r"+str(0xc89b78))
	_tile_plane(PackedVector3Array([Vector3(-0.14,4.16,0.05),Vector3(depth+0.07,4.16,0.05),
		Vector3(depth+0.07,4.77,-5.99),Vector3(-0.14,4.77,-5.99)]),false,"uralita")
	for edge in [0.0,depth]:
		tri(Vector3(edge,4.13,0),Vector3(edge,4.13,-5.9),Vector3(edge,4.76,-5.9),
			"brick_tostado",Vector3.LEFT if edge==0 else Vector3.RIGHT)
	box(-0.09,4.072,-0.102,depth+0.15,0.099,0.184,0x887568)
	box(0,3.73,-5.89,depth,0.41,5.84,"brick_tostado")
	box(0,4.14,-5.89,depth,0.6,0.13,"brick_tostado")
	_yard_frame(rear,Vector2(423.82,71.24)-rear)
	box(0,FOOT,-0.23,rear.distance_to(Vector2(423.82,71.24)),3.79-FOOT,0.25,"render")
	# The demolished house still has the return of its party wall at
	# the neighbour's recessed rear bay. On the other side the plaster
	# stops inside the plot, clear of the street-facing garage.
	var west := Vector2(422.04,78.62)
	_yard_frame(west,ROMA_JOIN-west)
	box(0,FOOT,-0.11,west.distance_to(ROMA_JOIN),3.49-FOOT,0.22,"r"+str(0xe3d3be))
	box(0,3.49,-0.12,west.distance_to(ROMA_JOIN),0.14,0.24,"brick_tostado")

# Private greenery behind the walls, baked into the same coloured meshes.
# No additional prop bodies or changes to the town's tree indices.
func _corral_tree(p: Vector2,s: float,colour: int) -> void:
	_yard_frame(p,Vector2.RIGHT)
	var y := _ground(0,0,0).y
	box(-0.15,y-0.18,-0.15,0.3,3.9*s,0.3,0x76513a)
	var c := Vector3(0,y+4.19*s,0)
	var last := PackedVector3Array()
	const SIDES := 14
	for i in 9:
		var row := PackedVector3Array()
		var angle := -PI/2+i*PI/8
		for j in SIDES:
			var dir := Vector2.from_angle(j*TAU/SIDES+i*0.09)
			row.append(c+Vector3(dir.x*cos(angle),sin(angle)*0.92,dir.y*cos(angle))*2.45*s)
		if i>0:
			for j in SIDES:
				var k := (j+1)%SIDES
				var normal := ((last[j]+last[k]+row[j]+row[k])*0.25-c).normalized()
				quad(last[j],last[k],row[k],row[j],colour,normal)
		last = row

func _valencia_roma() -> void:
	_valencia_wall()
	_roma_shell()
	_yard_frame(ROMA_JOIN,ROMA_TURN-ROMA_JOIN)
	# Pieces of the old floor and the footings stay inside the shell.
	var rng := RandomNumberGenerator.new()
	rng.seed = 456
	for i in 7:
		for j in 6:
			var x := 1.08+i*2.08
			var z := -1.95-2.04*j
			if rng.randf()<0.46:
				continue
			quad(_ground(x,z,0.065),_ground(x+2,z,0.065),_ground(x+2,z-1.96,0.065),
				_ground(x,z-1.96,0.065),"grava" if j%3 else "solado",Vector3.UP)
	for i in 40:
		var x := rng.randf_range(1.0,15.2)
		var z := rng.randf_range(-11.8,-1.2)
		box(x,_ground(x,z,0.005).y,z,rng.randf_range(0.14,0.5),rng.randf_range(0.08,0.23),0.23,
			[0xb89170,0xe1d0b4,0xc0ad95][i%3])
	_corral_tree(Vector2(370,52),1.08,0x698844)
	_corral_tree(Vector2(390.9,51),1.73,0x5c883b)
	_corral_tree(Vector2(397.2,43.56),1.31,0x608c41)
	_corral_tree(Vector2(405.3,45.46),1.42,0x548139)
	_corral_tree(Vector2(431.8,61.89),1.56,0x5b843c)
	_corral_tree(Vector2(434.2,84.6),0.68,0x859544)
	_xf = Transform3D.IDENTITY

static func _juan_plan() -> Dictionary:
	var frame := Transform2D(JX_AXIS,Vector2(-JX_AXIS.y,JX_AXIS.x),JX_CORNER)
	var poly := frame*PackedVector2Array([Vector2(-JX_LONG,0),Vector2.ZERO,Vector2(0,-JX_END),
		Vector2(-0.36,-JX_END),Vector2(-0.36,-JX_SHORT),Vector2(-JX_DEPTH,-JX_SHORT),
		Vector2(-JX_DEPTH,-JX_DEPTH),Vector2(-JX_LONG,-JX_DEPTH)])
	_register_plot(poly)
	return {"id":"juan_valencia","o":JX_CORNER,"u":JX_AXIS,"len":JX_LONG,"h":3.26,
		"base":MapData.height(JX_CORNER),"outline":poly}

# Fired hollow headers alternating with stretchers. One small repeating
# texture on two planes, rather than thousands of tiny holes in geometry.
func _juan_clay() -> void:
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	img.fill(Color("a37861"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1979
	for j in 16:
		for k in 4:
			var x := k*64+(j%2)*32
			var y := j*16
			var clay := Color("d18a60").darkened(rng.randf_range(0,0.17))
			img.fill_rect(Rect2i(x,y,21,15),clay)
			for a in 5:
				for b in 3:
					img.fill_rect(Rect2i(x+1+4*a,y+2+4*b,3,3),Color("633b2c"))
			var tone := Color("d69468").darkened(rng.randf_range(0,0.16))
			img.fill_rect(Rect2i(x+22,y,41,15),tone)
			if x+63>256:
				img.fill_rect(Rect2i(0,y,x+63-256,15),tone)
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats["juan_clay"] = mat
	_tools["juan_clay"] = Acc.new()

func _juan_front(a: float,b: float,openings: Array) -> void:
	# Sills and blocked arches are slightly proud of the old facing.
	quad(Vector3(a,FOOT,0.006),Vector3(b,FOOT,0.006),Vector3(b,top,0.006),Vector3(a,top,0.006),
		"juan_clay",Vector3.BACK,[Vector2(a,-FOOT)/1.52,Vector2(b,-FOOT)/1.52,Vector2(b,-top)/1.52,Vector2(a,-top)/1.52])
	box(a,FOOT,-0.014,b-a,0.73-FOOT,0.054,"stone")
	box(a,0.73,-0.01,b-a,0.06,0.062,0xab6446)
	for spec in openings:
		var x: float = spec[0]
		var w: float = spec[1]
		var sill := 0.79 if spec[2] else FOOT
		var h := 2.63 if spec[3] else 2.8
		var finish := "brick_red" if not spec[2] else "brick_tostado"
		box(x,sill,0.012,w,h-sill,0.046,finish)
		if spec[3]:
			for j in 10:
				var p := j/10.0
				var q := (j+1)/10.0
				var l := Vector2(x+w*p,h+0.60*p*(1-p))
				var r := Vector2(x+w*q,h+0.60*q*(1-q))
				quad(Vector3(l.x,h-0.01,0.058),Vector3(r.x,h-0.01,0.058),
					Vector3(r.x,r.y,0.058),Vector3(l.x,l.y,0.058),finish,Vector3.BACK)
				_bar(l,r,0.08,0.117,0x985434 if j%2 else 0xb86b48)
		else:
			box(x-0.12,h,0.005,w+0.24,0.12,0.075,0xb29b81)
		if spec[4]:
			var y := 0.82 if spec[2] else 1.03
			var gh := 1.21 if spec[2] else 1.48
			_rail(x+0.05,w-0.1,0.104,y,gh,0x3c302c)
			box(x+0.02,y-0.035,0.055,w-0.04,0.08,0.13,0x915e46)
	box(a,top-0.115,0,b-a,0.136,0.18,0x72452e)
	var count := roundi((b-a)/0.202)
	for j in count:
		box(a+(j+0.5)*(b-a)/count-0.072,top-0.056,0.109,0.144,0.104,0.13,0xaa603f if j%3 else 0x965033)

func _juan_valencia() -> void:
	_juan_clay()
	_juan_roof()
	# Outer walls meet at the corner, with a continuous courtyard behind.
	box(-JX_LONG,FOOT,-JX_DEPTH,JX_LONG,top-FOOT,JX_DEPTH,"brick_tostado")
	box(-JX_DEPTH,FOOT,-JX_SHORT,JX_DEPTH,top-FOOT,JX_SHORT-JX_DEPTH,"brick_tostado")
	_juan_front(-JX_LONG,0.0,[
		[-22.1,3.8,false,false,false],[-17.18,1.31,true,true,false],[-14.45,1.3,true,true,false],
		[-10.93,1.52,false,false,false],[-8.23,1.27,true,true,false],[-5.46,1.34,true,true,false],
		[-2.8,1.19,false,false,false]])
	# Small faded heart on one of the filled-in windows.
	var prev := Vector2.ZERO
	for i in 25:
		var theta := TAU*i/24.0
		var point := Vector2(-7.59,1.92)+Vector2(16*pow(sin(theta),3),
			13*cos(theta)-5*cos(2*theta)-2*cos(3*theta)-cos(4*theta))*0.017
		if i>0:
			_bar(prev,point,0.064,0.023,0x795275)
		prev = point
	# Rotate the second street into the same working plane.
	_xf = Transform3D(Basis(Vector3.UP,PI/2),Vector3.ZERO)
	_juan_front(0.0,JX_SHORT,[[2.18,1.28,true,true,true],[4.92,1.55,false,false,false],[7.98,1.47,true,true,true]])
	_juan_gate()
	box(0.79,FOOT,0.085,0.048,top-FOOT+0.36,0.05,0x553a34)
	for y in [0.62,1.94,3.01]:
		box(0.767,y,0.005,0.098,0.041,0.142,METAL)
	# The bracket stays over the pavement, clear of the junction.
	box(1.34,FOOT,0.179,0.074,4.66-FOOT,0.074,0x454239)
	box(1.34,4.59,0.231,0.074,0.07,0.80,0x454239)
	box(1.231,4.52,0.939,0.292,0.14,0.47,0x534e49)
	box(1.251,4.48,0.964,0.25,0.04,0.42,0xffefd7)
	for j in 3:
		var s := 0.22 if j==2 else 0.32
		var y := 1.86
		var z: float = [0.255,0.265,0.272][j]
		tri(Vector3(1.377-s,y+0.58*s,z),Vector3(1.377+s,y+0.58*s,z),
			Vector3(1.377,y-1.15*s,z),[0x696b6b,0xb02f22,0xfff6df][j],
			Vector3.FORWARD if j==0 else Vector3.BACK)
	box(0.26,2.38,0.012,0.49,0.36,0.042,0x3b4160)
	box(0.275,2.395,0.054,0.46,0.33,0.012,0xffefd7)
	var label := Label3D.new()
	label.text = "Calle\nValencia"
	label.font_size = 48
	label.pixel_size = 0.00202
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.outline_size = 0
	label.modulate = Parts.col(0x282e57)
	label.transform = _xf*Transform3D(Basis.IDENTITY,Vector3(0.505,2.56,0.074))
	label.visibility_range_end = 36
	add_child(label)
	_xf = Transform3D.IDENTITY

func _juan_gate() -> void:
	var gate := JX_GATE
	var render := "r"+str(0xc39570)
	box(JX_SHORT,FOOT,-0.36,gate-JX_SHORT,2.1-FOOT,0.36,render)
	box(JX_SHORT,2.1,-0.36,gate-JX_SHORT-1.6,0.81,0.36,"brick_red")
	box(gate-1.6,2.1,-0.36,1.6,0.81,0.36,"brick_pardo")
	box(JX_SHORT,2.91,-0.39,gate-JX_SHORT,0.08,0.46,0x966d50)
	for x in [gate,gate+3.46]:
		box(x,FOOT,-0.36,0.54,3.21-FOOT,0.45,render)
	box(gate+4,FOOT,-0.36,JX_END-gate-4,2.22-FOOT,0.36,render)
	box(gate+0.54,2.89,-0.36,2.92,0.32,0.45,render)
	box(gate-0.045,3.21,-0.45,4.09,0.116,0.72,0x964f35)
	for i in 20:
		box(gate+0.2*i,3.197,0.2,0.14,0.14,0.12,0xa65c3e)
	for j in 2:
		var x := gate+0.54+1.46*j
		box(x,FOOT,-0.31,1.46,2.89-FOOT,0.18,"w"+str(0x513228))
		for k in 9:
			box(x+0.1+k*0.14,FOOT,-0.13,0.134,2.79-FOOT,0.044,"w"+str([0x876353,0x765548,0x876856][(k+j)%3]))
		for s in [x+0.018,x+1.355]:
			box(s,FOOT,-0.129,0.083,2.89-FOOT,0.108,0x5f4132)
		for y in [0.19,2.16,2.78]:
			box(x+0.101,y,-0.084,1.254,0.087,0.064,0x614032)
		box(x+(1.15 if j==0 else 0.19),1.22,-0.089,0.12,0.18,0.093,METAL)

func _juan_roof() -> void:
	# Two intersecting hipped roofs, with a valley meeting the inner corner.
	var d := JX_DEPTH
	var e := 0.2
	var mid := d*0.5
	var a := Vector3(-JX_LONG-e,top,e)
	var b := Vector3(e,top,e)
	var c := Vector3(e,top,-JX_SHORT-e)
	var f := Vector3(-JX_LONG-e,top,-d-e)
	var g := Vector3(-d-e,top,-d-e)
	var k := Vector3(-d-e,top,-JX_SHORT-e)
	var r := Vector3(-JX_LONG+mid,top+0.94,-mid)
	var s := Vector3(-mid,top+0.94,-mid)
	var t := Vector3(-mid,top+0.94,-JX_SHORT+mid)
	for pts in [[a,b,s,r],[f,r,s,g],[k,c,t],[a,r,f],[b,c,t,s],[k,g,s,t]]:
		_tile_plane(PackedVector3Array(pts))
	footprint_area = (d+2*e)*(JX_SHORT+JX_LONG-d+2*e)
	box(r.x-0.05,r.y-0.041,r.z-0.084,s.x-r.x+0.14,0.136,0.168,0xa95832)
	box(t.x-0.084,t.y-0.043,t.z,0.168,0.13,s.z-t.z-0.084,0xa95832)

# Colegio Cervantes, Las Cruces. The cadastral front is the short wing
# on the right. The entrance faces the recessed side of the school.
const SCHOOL_ORIGIN := Vector2(-23.81,346.91)
const SCHOOL_END := Vector2(-51.99,328.81)
const SCHOOL_LEFT := Vector2(0.39,5.93)
const SCHOOL_RIGHT := Vector2(34.62,8.07)
const SCHOOL_BRICK := "brick_salmon"
const SCHOOL_IRON := 0x383538

const WING_START := Vector2(-48.05,320.2)
const WING_END := Vector2(-60.95,313.1)
const NEXT_JAMB := Vector2(-65.63,310.61)
const STAIR_RED := 0x883b32

static func _wing_frame() -> Transform2D:
	var along := WING_START.direction_to(WING_END)
	return Transform2D(along,Vector2(-along.y,along.x),WING_START)

# Only the visual footprint of the generic classrooms moves behind the
# arcade. Its collision remains on the original street line, at the rail.
static func _school_recess(house: Dictionary, frame: Transform2D) -> void:
	var start := frame*Vector2(1.15,-2.43)
	var end := frame*Vector2(13.23,-2.43)
	var piece: Dictionary = house.pieces[0]
	var ring: Array = piece.ring
	var edges: Array = piece.edges
	var moves := {WING_START:start,WING_END:end,
		Vector2(-50.92,327.16):frame*Vector2(1.15,-9.6),
		Vector2(-66.56,320.71):frame*Vector2(13.23,-9.38)}
	for i in edges.size():
		var vertex := Vector2(ring[i*2],ring[i*2+1])
		if not moves.has(vertex):
			continue
		var point: Vector2 = moves[vertex]
		ring[i*2] = point.x
		ring[i*2+1] = point.y
		edges[i][0] = point.x
		edges[i][1] = point.y
		edges[i-1][2] = point.x
		edges[i-1][3] = point.y
		edges[i][5] = 0
		edges[i-1][5] = 0
	house.o = [start.x,start.y]
	house.u = [frame.x.x,frame.x.y]
	house.len = start.distance_to(end)
	house.school_recess = true

# Las Viñas. Follow the three changes of bearing along the pavement,
# not the grass polygon which extends over the kerb. Keep the two
# neighbours' entrances outside this enclosed schoolyard.
const YARD := [Vector2(-90.22,383.86),Vector2(-62.05,388.65),Vector2(-48,392.12),
	Vector2(-41.28,394.99),Vector2(-29.02,372.85),Vector2(-33.08,371.08),
	Vector2(-76.23,343.4),Vector2(-80.1,342.1)]
const PITCH := Vector2(-65.35,374.65)
const PITCH_AXIS := Vector2(0.969,0.247)
const HALF_PITCH := Vector2(17.45,8.95)
const YARD_TREES := {
	Vector2(-80,354):[-78.7,384.05,0], Vector2(-77.9,368.6):[-75.2,384.9,0],
	Vector2(-75.9,383.1):[-71.6,385.6,0], Vector2(-64.1,354):[-68.6,386.45,0],
	Vector2(-62.7,369.7):[-38.2,384.9,0], Vector2(-63.6,383.2):[-58.7,388.42,0],
	Vector2(-49.3,366.8):[-44.65,392.05,0], Vector2(-51,382):[-41.5,387.9,3],
	Vector2(-40.6,369.7):[-40.2,377.35,0], Vector2(-37.1,379.8):[-36.9,381.5,0]}

static func _yard_plan() -> PackedVector2Array:
	if not _intact(5,{Vector4(-33.06,371.04,-76.2,343.36):4.4}):
		return PackedVector2Array()
	# Before the tree pass, also on cache hits. Keep the same indices and
	# random draws for every other tree in town.
	for i in MapData.trees.size():
		var t: Array = MapData.trees[i]
		if t[0]<-81 or t[0]>-37 or t[1]<353 or t[1]>384 or t[2]!=0:
			continue
		var point := Vector2(t[0],t[1])
		if YARD_TREES.has(point):
			MapData.trees[i] = YARD_TREES[point].duplicate()
	var court := PackedVector2Array(YARD)
	_register_plot(court)
	return court

static func _school_plan(result: Array) -> void:
	var school: Dictionary = {}
	var neighbor := false
	for house in MapData.houses:
		if house.id=="cruces_24":
			school = house
		elif house.id=="cruces_22":
			neighbor = Vector2(house.o[0],house.o[1])==NEXT_JAMB
	if school.is_empty() or not neighbor or school.h!=6.4 or not _intact(5,{
		Vector4(-29.47,343.28,-23.81,346.91):4.4,
		Vector4(-41.6,332.49,-35.66,336.3):4.4,
		Vector4(-51.99,328.81,-42.39,334.97):4.4}):
		return
	var wing := _wing_frame()
	if not school.get("school_recess",false):
		if school.o!=[-48.05,320.2] or school.pieces[0].ring.slice(-4)!=[-60.95,313.1,-48.05,320.2]:
			return
		_school_recess(school,wing)
	var axis := SCHOOL_ORIGIN.direction_to(SCHOOL_END)
	var frame := Transform2D(axis,Vector2(-axis.y,axis.x),SCHOOL_ORIGIN)
	var poly := frame*PackedVector2Array([SCHOOL_LEFT,SCHOOL_RIGHT,Vector2(33.38,-0.05),Vector2(0.02,-0.05)])
	_register_plot(poly)
	# The remaining bay is the external stair, not a lane. Follow the two
	# party walls and stop on the school side of the neighbour's garage.
	var stair := PackedVector2Array([Vector2(-60.94,313.05),Vector2(-65.59,310.59),
		Vector2(-67.05,314.4),Vector2(-67.95,314.27),wing*Vector2(18.64,-8.6),wing*Vector2(15.75,-8.6)])
	_register_plot(stair)
	result.append({"id":"colegio_cervantes","o":SCHOOL_ORIGIN,"u":axis,"len":SCHOOL_ORIGIN.distance_to(SCHOOL_END),
		"h":8.0,"base":MapData.height(frame*Vector2(19,5)),"outline":poly,"stair":stair,"yard":_yard_plan()})
	_school_neighbors(result)

func _school_room(x: float,w: float,face: float,y: float,h: float,lights: Array) -> void:
	var holes := []
	for light in lights:
		var r := Rect2(light[0],light[1],light[2],light[3])
		holes.append(r)
		window(r.position.x,r.position.y,r.size.x,r.size.y,face,light[4],0x835338,0xe7d9bb)
	wall(x,x+w,y,h,face,0.31,holes,SCHOOL_BRICK)

func _school_roof(x: float,w: float,front: float,back: float,y: float,rise: float) -> void:
	_tile_plane(PackedVector3Array([Vector3(x,y,front),Vector3(x+w,y,front),
		Vector3(x+w,y+rise,back),Vector3(x,y+rise,back)]))
	box(x,y-0.18,front-0.24,w,0.179,0.22,0xcfa780)
	for edge in [x,x+w-0.06]:
		quad(Vector3(edge,y-0.05,front),Vector3(edge,y-0.05,back),Vector3(edge,y+rise,back),
			Vector3(edge,y,front),SCHOOL_BRICK,Vector3.LEFT if edge==x else Vector3.RIGHT)

func _school_porch() -> void:
	# Enclose the existing solid in a glazed vestibule. The pillars and
	# notice boards are all on the school side of the closed gate.
	box(15.43,FOOT,0.06,7.56,4.52-FOOT,2.63,SCHOOL_BRICK)
	box(16.08,0.28,2.69,6.23,3.54,0.059,0x35424a)
	for i in 9:
		box(16.1+i*0.762,0.3,2.742,0.077,3.49,0.089,0x75412b)
	for y in [0.34,1.05,2.91,3.72]:
		box(16.075,y,2.749,6.24,0.085,0.12,0x78442a)
	for x in [18.98,19.4]:
		box(x,1.25,2.816,0.042,0.41,0.05,0xd7b680)
	for x in [15.49,22.4]:
		box(x,0.33,4.16,0.43,3.52,0.46,SCHOOL_BRICK)
		box(x-0.013,0.23,4.135,0.456,0.61,0.51,0x9a8676)
		box(x+0.07,2.68,4.62,0.29,0.33,0.03,0xffefd7)
		box(x+0.107,2.75,4.65,0.21,0.07,0.018,0xa43425)
	box(15.21,3.81,2.66,7.91,0.24,2.16,0xd4b387)
	_school_roof(15.13,8.07,4.92,2.53,4.046,0.58)
	for i in 3:
		box(16.1-i*0.13,0.016,2.75,6.22+i*0.26,0.52-0.095*i,1.74+i*0.29,0xc1aa91)
	for x in [14.44,23.4]:
		box(x,0.061,4.84,0.76,0.469,0.89,0x964d37)
		box(x-0.06,0.51,4.78,0.88,0.11,1.01,0xc37b54)
		for j in 3:
			box(x+0.08+j*0.17,0.61,4.97+(j%2)*0.27,0.29,0.47+j*0.08,0.32,[0x658033,0x425e25,0x4c732d][j])

func _school_fence() -> void:
	var axis := SCHOOL_LEFT.direction_to(SCHOOL_RIGHT)
	var span := SCHOOL_LEFT.distance_to(SCHOOL_RIGHT)
	_xf = Transform3D(Basis(Vector3.UP,atan2(-axis.y,axis.x)),Vector3(SCHOOL_LEFT.x,0,SCHOOL_LEFT.y))
	# Step the plinth as the road climbs, keeping the gate level.
	for limits in [[0.0,7.9],[7.9,15.0],[23.04,28.7],[28.7,span]]:
		var x: float = limits[0]
		var w: float = limits[1]-x
		var sill := _ground(x+w*0.5,0,1.0).y
		box(x,FOOT,-0.36,w,sill-FOOT,0.36,SCHOOL_BRICK)
		box(x,sill,-0.392,w,0.102,0.432,0xc4b49e)
		_rail(x+0.035,w-0.07,-0.138,sill+0.098,1.045,SCHOOL_IRON)
		for i in 4:
			box(x+0.03+i*(w-0.1)/3,sill+0.1,-0.162,0.049,1.14,0.049,SCHOOL_IRON)
	for x in [15.0,21.32]:
		box(x,FOOT,-0.38,1.72,2.23-FOOT,0.417,SCHOOL_BRICK)
		box(x-0.056,2.23,-0.425,1.832,0.121,0.526,0xbbaa92)
	box(21.57,1.35,0.03,1.22,0.65,0.069,0x61462b)
	var sign := Label3D.new()
	sign.text = "COLEGIO\nCERVANTES"
	sign.font_size = 46
	sign.pixel_size = 0.00341
	sign.outline_size = 0
	sign.modulate = Parts.col(0xffebbc)
	sign.transform = _xf*Transform3D(Basis.IDENTITY,Vector3(22.18,1.68,0.116))
	sign.visibility_range_end = 42
	add_child(sign)
	box(16.72,FOOT,-0.35,4.6,0.29-FOOT,0.41,0xcebea3)
	for x in [16.72,19.02]:
		box(x,0.28,-0.17,2.289,0.32,0.095,SCHOOL_IRON)
		_rail(x,2.292,-0.132,0.58,1.54,SCHOOL_IRON)
		box(x,0.16,-0.18,0.074,2.04,0.11,SCHOOL_IRON)
	box(16.91,1.16,-0.107,0.99,0.61,0.057,0x937759)
	for i in 3:
		box(16.95+0.31*i,1.24+0.03*i,-0.05,0.287,0.419,0.019,[0xf1dfae,0xe9a456,0xb3c6d9][i])
		box(16.99+0.31*i,1.51+0.03*i,-0.03,0.207,0.065,0.013,0x915440)
	# Extend the existing tiled walk to the wall, never into the roadway.
	for i in 35:
		var a := span*i/35.0
		var b := span*(i+1)/35.0
		var p := _ground(a,0,0.059)
		var q := _ground(b,0,0.059)
		var da := MapData.road_edge_dist(spot(SCHOOL_LEFT.x+axis.x*a,SCHOOL_LEFT.y+axis.y*a))
		var db := MapData.road_edge_dist(spot(SCHOOL_LEFT.x+axis.x*b,SCHOOL_LEFT.y+axis.y*b))
		var left := _ground(a,maxf(0.1,da-0.5),0.059)
		var right := _ground(b,maxf(0.1,db-0.5),0.059)
		quad(p,q,right,left,"solado",Vector3.UP)
		_reveal(right,left,-0.91,0xb7ac9a)
	_xf = Transform3D.IDENTITY

func _school_flight(x: float,z: float,y: float,run: float,rise: float) -> void:
	# Open steel treads with sloped stringers and guard rails on both sides.
	for i in 10:
		box(x+i*run/10,y+(i+1)*rise/10-0.085,z,run/10+0.013,0.085,1.08,0x563832)
	for side in [z,z+1.08]:
		for lift in [0.0,1.12]:
			_bar(Vector2(x,y+lift),Vector2(x+run,y+rise+lift),side,0.17 if lift==0 else 0.06,STAIR_RED)
		for i in 21:
			box(x+run*i/20-0.016,y+rise*i/20,side-0.018,0.032,1.124,0.036,STAIR_RED)

func _school_stairs() -> void:
	# The first flight runs alongside Las Cruces. The second turns back
	# under the classrooms against the rendered party wall.
	var wing := _xf
	_school_flight(14.03,-1.97,0.96,3.43,1.65)
	box(17.46,2.45,-2.14,1.37,0.16,1.29,STAIR_RED)
	_rail(17.46,1.32,-0.91,2.61,1.54,STAIR_RED)
	for x in [17.51,18.64]:
		box(x,0.86,-1.04,0.081,1.63,0.083,STAIR_RED)
	_xf = wing*Transform3D(Basis(Vector3.UP,PI/2),Vector3(17.55,0,-2.14))
	_school_flight(0,0,2.61,3.12,1.6)
	_rail(-1.27,1.26,1.14,2.59,1.55,STAIR_RED)
	_xf = wing
	# Finish the party wall up to the existing jamb, leaving the house's
	# frontage and the garage line exactly where they are.
	var jamb := _wing_frame().affine_inverse()*NEXT_JAMB
	var edge := jamb.direction_to(Vector2(19.49,-4.08))
	_xf = wing*Transform3D(Basis(Vector3.UP,atan2(-edge.y,edge.x)),Vector3(jamb.x,0,jamb.y))
	box(0,FOOT,-0.196,8.48,9.12-FOOT,0.381,"r"+str(0xe4d6be))
	box(0.022,FOOT,-0.19,7.99,1.66-FOOT,0.4,"r"+str(0xaa9e91))
	_xf = wing
	box(13.71,FOOT,-8.84,5.48,4.22-FOOT,0.34,"brick_tostado")
	box(17.23,3.96,-8.53,1.47,0.15,3.31,0xb7ab9c)
	box(15.8,0.81,-7.12,0.23,3.42,0.23,CHALK)

func _school_street_rail(x: float,w: float,y: float) -> void:
	box(x,FOOT,-0.309,w,y-FOOT,0.343,SCHOOL_BRICK)
	box(x,y,-0.335,w,0.098,0.403,0xbab09d)
	_rail(x+0.018,w-0.036,-0.125,y+0.09,1.08,SCHOOL_IRON)
	for i in 3:
		box(x+0.03+(w-0.105)*i/2,y+0.08,-0.139,0.047,1.186,0.048,SCHOOL_IRON)

func _school_wing() -> void:
	var a := _local(WING_START)
	var b := _local(WING_END)
	var axis := a.direction_to(b)
	var wing := Transform3D(Basis(Vector3.UP,atan2(-axis.y,axis.x)),Vector3(a.x,0,a.y))
	_xf = wing
	# Six classrooms set back behind the colonnade, eight windows above.
	var lights := []
	for i in 6:
		lights.append([1.37+2.01*i,1.81,1.43,1.41,[0.95,0.87,1.0,0.93,0.96,1.0][i]])
	_school_room(0.74,12.99,-1.91,FOOT,4.21,lights)
	box(1.015,FOOT,-9.41,12.715,4.18-FOOT,7.21,SCHOOL_BRICK)
	box(-0.79,FOOT,-9.89,2.02,4.15-FOOT,0.51,SCHOOL_BRICK)
	lights.clear()
	for i in 8:
		lights.append([0.245+2.32*i,5.44,1.69,1.7,[1.0,0.8,1.0,0.86,0.72,1.0,0.97,0.9][i]])
	_school_room(-0.74,19.37,0.086,4.25,7.99,lights)
	# Leave the stairwell open above the second flight.
	box(-0.74,4.12,-9.47,17.97,0.133,9.54,0xb3a38e)
	box(17.23,4.12,-2.36,1.4,0.133,2.43,0xb3a38e)
	box(17.23,4.12,-9.47,1.4,0.133,4.19,0xb3a38e)
	box(-0.76,4.195,0.061,19.4,0.058,0.04,0x854431)
	box(-0.43,4.25,-9.44,17.66,3.74,9.19,SCHOOL_BRICK)
	box(17.23,4.25,-2.36,1.4,3.74,2.11,SCHOOL_BRICK)
	box(17.23,4.25,-9.44,1.4,3.74,4.16,SCHOOL_BRICK)
	box(17.23,6.65,-5.28,1.4,1.34,2.92,SCHOOL_BRICK)
	box(18.64,4.27,-5.32,0.12,3.66,3.0,SCHOOL_BRICK)
	box(-0.84,7.99,-0.29,19.69,0.16,0.69,0xd3ac84)
	_school_roof(-0.88,19.79,0.45,-4.58,8.155,0.74)
	_school_roof(-0.88,19.79,-9.7,-4.58,8.155,0.74)
	for x in [0.37,7.16,13.93,18.14]:
		box(x,FOOT,-0.735,0.265,4.132-FOOT,0.275,CHALK)
	# Wrap the arcade around the gable on the courtyard side.
	_xf = wing*Transform3D(Basis(Vector3.UP,-PI/2),Vector3(0,0,-9.45))
	_school_room(0.0,7.51,-0.68,FOOT,4.11,[[1.27,1.59,1.12,1.46,0.9],[3.04,1.59,1.12,1.46,0.74]])
	_school_room(-0.05,9.51,0.765,4.26,7.99,[[2.1,5.63,1.44,0.97,1],[4.05,5.63,1.44,0.97,1],[6,5.63,1.44,0.97,1]])
	box(-0.19,7.99,0.68,9.91,0.15,0.19,0xcda77a)
	for x in [0.64,4.87]:
		box(x,FOOT,0.17,0.255,4.13-FOOT,0.264,CHALK)
	_xf = wing
	# The paved gallery steps uphill with the brick plinth.
	quad(Vector3(-0.21,0.564,0),Vector3(19.98,1.018,0),Vector3(19.1,1.018,-8.62),
		Vector3(-0.64,0.564,-8.62),"solado",Vector3.UP)
	_school_stairs()
	# Align the new kerb across the two old, disjoint pavement slabs.
	for i in 21:
		var x := -0.07+i*0.96
		var end := x+0.96
		var da := MapData.road_edge_dist(_on_map(x,0))
		var db := MapData.road_edge_dist(_on_map(end,0))
		quad(_ground(x,-0.01,0.079),_ground(end,-0.01,0.079),_ground(end,db-0.109,0.079),
			_ground(x,da-0.109,0.079),"solado",Vector3.UP)
		quad(_ground(x,da-0.109,0.079),_ground(end,db-0.109,0.079),_ground(end,db,0.079),
			_ground(x,da,0.079),0xb9b4a8,Vector3.UP)
		_reveal(_ground(end,db,0.079),_ground(x,da,0.079),-0.4,0x928e84)
	for i in 5:
		_school_street_rail(-0.08+4.03*i,4.03,1.354+0.101*i)
	var join := _wing_frame().affine_inverse()*spot(SCHOOL_RIGHT.x,SCHOOL_RIGHT.y)
	var turn := join.direction_to(Vector2.ZERO)
	_xf = wing*Transform3D(Basis(Vector3.UP,atan2(-turn.y,turn.x)),Vector3(join.x,0,join.y))
	_school_street_rail(0,join.length()-0.02,1.305)
	_xf = Transform3D.IDENTITY

func _colegio_cervantes() -> void:
	# Stepped windows, low classroom at the left, and a covered entrance.
	_school_room(0.13,6.68,0.46,FOOT,4.58,[[0.81,1.42,1.52,1.72,0.97],
		[2.89,1.42,1.52,1.72,1.0],[4.96,1.42,1.52,1.72,0.9]])
	_school_roof(0.08,6.9,0.86,-4.2,4.59,0.79)
	var lights := [[7.24,1.34,1.48,1.73,0.37],[11.28,1.34,1.53,1.73,1.0],[14.12,1.34,1.22,1.73,0.85]]
	for i in 6:
		lights.append([23.17+1.71*i,1.36,1.34,1.69,[0.42,0.58,0.85,0.47,0.98,0.5][i]])
	_school_room(6.81,26.68,0.44,FOOT,4.5,lights)
	_school_roof(22.91,10.56,1.49,0.21,3.8,0.39)
	lights = []
	var index := 0
	for x in [7.28,9.37,11.46,14.55,16.56,18.48,21.13,23.18,25.04,26.9,28.76,30.62,32.1]:
		lights.append([x,5.85,2.14 if index==5 else (1.19 if index>=7 else 1.49),1.51,
			[1.0,0.97,0.49,0.78,0.4,0.29,0.64,1.0,0.55,0.52,0.61,0.84,0.45][index]])
		index += 1
	_school_room(6.67,26.83,0.48,4.5,top,lights)
	box(6.67,6.89,-11.97,26.83,1.085,12.15,SCHOOL_BRICK)
	box(22.31,4.43,-3.94,11.19,2.49,4.07,SCHOOL_BRICK)
	_school_roof(6.53,27.19,0.91,-5.7,top+0.02,0.86)
	_school_roof(6.53,27.19,-12.1,-5.7,top+0.02,0.86)
	box(8.7,8.13,-4.82,0.62,1.41,0.55,"brick_red")
	box(8.61,9.54,-4.91,0.8,0.13,0.73,0xaa7c5c)
	_school_porch()
	_school_wing()
	# The playground follows the gentle slope of Las Cruces.
	quad(Vector3(0.06,-0.19,0),Vector3(33.41,0.58,0),Vector3(34.56,0.58,8.0),Vector3(0.39,-0.19,5.9),"solado",Vector3.UP)
	_school_fence()
	_school_yard()

# The yard and the school face different streets. Set a local X axis
# for each run of fence, the classrooms and the playing lines.
func _yard_frame(p: Vector2, axis: Vector2) -> void:
	var a := _local(p)
	var dir := _local(p+axis)-a
	_xf = Transform3D(Basis(Vector3.UP,atan2(-dir.y,dir.x)),Vector3(a.x,0,a.y))

# A single shallow fall towards the street keeps the lines on the slab.
func _yard_y(x: float,z: float) -> float:
	var p := _xf*Vector3(x,0,z)
	var q := spot(p.x,p.z)
	return -9.93-base-0.033*(q.y-380)-0.006*(q.x+65)

func _yard_materials() -> void:
	_mats["school_slab"] = W._tmat(0xd79c91,"asphalt",3.0)
	_tools["school_slab"] = Acc.new()
	_chain_material()

func _chain_material() -> void:
	# Chain link and goal nets share one cutout instead of individual wires.
	var img := Image.create(64,64,false,Image.FORMAT_RGBA8)
	img.fill(Color(0.36,0.34,0.31,0))
	for i in 64:
		for j in range(-1,2):
			img.set_pixel(i,(64+i+j)%64,Color("766e61"))
			img.set_pixel(i,(64-i+j)%64,Color("766e61"))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.32
	_mats["school_mesh"] = mat
	_tools["school_mesh"] = Acc.new()

func _yard_net(a: Vector3,b: Vector3,h: float,pitch := 0.2) -> void:
	var u0 := Vector2(a.distance_to(b)/pitch,0)
	var v := Vector2(0,h/pitch)
	quad(a,b,b+Vector3.UP*h,a+Vector3.UP*h,"school_mesh",(b-a).cross(Vector3.UP).normalized(),
		[Vector2.ZERO,u0,u0+v,v])

const GALV := 0x918e85
const YARD_SAND := "r13151112" # sand-coloured render
const YARD_CAP := 0xe4caaa
func _yard_wall(x: float,end: float,high: bool) -> void:
	var count := ceili((end-x)/3.35)
	var w := (end-x)/count
	var h := 2.08 if high else 1.05
	var net := 1.43 if high else 1.68
	for i in count:
		var l := x+i*w
		var r := l+w
		var y := _ground(l+w*0.5,0,h).y
		box(l,FOOT,-0.21,w,y-FOOT,0.28,YARD_SAND)
		box(l,y,-0.25,w,0.105,0.36,YARD_CAP)
		_yard_net(Vector3(l,y+0.1,0),Vector3(r,y+0.1,0),net)
		box(l-0.023,y+0.08,-0.025,0.046,net+0.1,0.05,GALV)
		if i==count-1:
			box(r-0.023,y+0.08,-0.025,0.046,net+0.1,0.05,GALV)
		if w>1.0 and (i==0 or i==count-1):
			var side := 1 if i==0 else -1
			var edge := l if i==0 else r
			_bar(Vector2(edge,y+net),Vector2(edge+side*0.94,y+0.1),0.032,0.055,GALV)

func _yard_gate(x: float) -> void:
	var y := _ground(x+1.85,0,0.015).y
	for jamb in [x-0.41,x+3.7]:
		box(jamb,FOOT,-0.34,0.41,y+2.01-FOOT,0.47,YARD_SAND)
		box(jamb-0.025,y+2.01,-0.37,0.46,0.07,0.53,YARD_CAP)
	for i in 2:
		var ax := x+1.85*i
		box(ax,y,-0.09,1.843,0.51,0.084,SCHOOL_IRON)
		_rail(ax,1.84,-0.053,y+0.48,1.61,SCHOOL_IRON)
		for edge in [ax,ax+1.79]:
			box(edge,y,-0.104,0.052,2.1,0.114,SCHOOL_IRON)
	box(x+1.75,y+0.91,0.015,0.1,0.18,0.06,0x211e1a)
	# The small blue arrow is fixed to the fence above the plinth.
	var px := x-6.57
	var py := _ground(px,0,1.76).y
	box(px-0.029,FOOT,0.115,0.058,py+0.13-FOOT,0.058,GALV)
	box(px-0.41,py-0.138,0.176,0.82,0.276,0.035,0x315a98)
	box(px-0.336,py-0.028,0.213,0.58,0.056,0.008,0xfffcf4)
	tri(Vector3(px+0.34,py,0.222),Vector3(px+0.15,py+0.103,0.222),Vector3(px+0.15,py-0.103,0.222),0xfffcf4,Vector3.BACK)

func _yard_boundary() -> void:
	for i in YARD.size():
		var a: Vector2 = YARD[i]
		var b: Vector2 = YARD[(i+1)%YARD.size()]
		_yard_frame(a,b-a)
		var w := a.distance_to(b)
		if i<3:
			for j in ceili(w):
				var l := j*w/ceili(w)
				var r := (j+1)*w/ceili(w)
				var depth := MapData.road_edge_dist(a.lerp(b,(j+0.5)/ceili(w)))-0.25
				quad(_ground(l,0,0.041),_ground(r,0,0.041),_ground(r,depth,0.041),
					_ground(l,depth,0.041),"solado",Vector3.UP)
		if i==1:
			# Keep both leaves clear of the street bench.
			var gate := 9.94
			_yard_wall(0,gate-0.41,false)
			_yard_gate(gate)
			_yard_wall(gate+4.11,w,false)
		elif i<3 or i==7:
			_yard_wall(0,w,i==7)
		elif i!=5:
			var y := _yard_y(w*0.5,0)+3.6
			box(0,FOOT,-0.19,w,y-FOOT,0.2,0xe3d8c6)
			box(0,y,-0.22,w,0.09,0.26,0xb88969)

const COURT_PAINT := 0xffe6ce
const GOAL_BLUE := 0x29659d
const GOAL_RED := 0xc54339

func _court_point(p: Vector2) -> Vector3:
	return Vector3(p.x,_yard_y(p.x,p.y)+0.014,p.y)

func _court_line(a: Vector2,b: Vector2,width := 0.1) -> void:
	var v := a.direction_to(b).orthogonal()*width*0.5
	quad(_court_point(a-v),_court_point(b-v),_court_point(b+v),_court_point(a+v),COURT_PAINT,Vector3.UP)

func _court_arc(c: Vector2,r: float,start: float,span: float,count: int) -> void:
	var prev := c+Vector2.from_angle(start)*r
	for i in count:
		var p := c+Vector2.from_angle(start+span*(i+1)/count)*r
		_court_line(prev,p)
		prev = p

# In the goal frame +Z points into the playing area.
func _school_goal() -> void:
	var y := _yard_y(0,0)
	for side in [-1,1]:
		var x: float = side*1.53
		for i in 8:
			box(x-0.045,y-0.08+0.26*i,-0.05,0.09,0.26,0.1,GOAL_RED if i%2 else 0xfff9ea)
		box(x-0.025,y-0.04,-0.94,0.05,2.06,0.05,GALV)
		for dy in [0.02,1.98]:
			box(x-0.026,y+dy,-0.95,0.052,0.05,0.92,GALV)
		_yard_net(Vector3(x,y,-0.92),Vector3(x,y,0),2,0.29)
	for i in 11:
		box(-1.575+i*3.15/11,y+2,-0.05,3.15/11,0.09,0.1,GOAL_RED if i%2==0 else 0xfff9ea)
	_yard_net(Vector3(-1.53,y,-0.92),Vector3(1.53,y,-0.92),2,0.29)
	box(-1.56,y+1.98,-0.95,3.12,0.05,0.06,GALV)
	box(-0.085,y-0.12,-1.27,0.17,3.51,0.17,GOAL_BLUE)
	box(-0.075,y+3.24,-1.12,0.15,0.15,1.94,GOAL_BLUE)
	box(-0.9,y+2.86,0.76,1.8,1.09,0.08,0xfffcf4)
	for x in [-0.31,0.27]:
		box(x,y+3.04,0.842,0.04,0.46,0.01,GOAL_BLUE)
	for dy in [3.04,3.46]:
		box(-0.27,y+dy,0.842,0.54,0.04,0.01,GOAL_BLUE)
	box(-0.089,y+3,0.848,0.178,0.05,0.2,GOAL_RED)
	var goal := _xf
	for i in 12:
		var angle := TAU*i/12
		_xf = goal*Transform3D(Basis(Vector3.UP,angle),Vector3(0,y+3.05,1.23))
		box(-0.067,-0.02,0.206,0.134,0.04,0.038,GOAL_RED)
		if i%2==0:
			box(-0.006,-0.29,0.202,0.012,0.27,0.012,0xfffcf4)
	_xf = goal

func _school_court() -> void:
	_yard_frame(PITCH,PITCH_AXIS)
	var frame := _xf
	var l := HALF_PITCH.x
	var w := HALF_PITCH.y
	_court_line(Vector2(0,-w),Vector2(0,w))
	_court_arc(Vector2.ZERO,2.9,0,TAU,36)
	for s in [-1,1]:
		_xf = frame*Transform3D(Basis(Vector3.UP,PI/2*s),Vector3(-l*s,0,0))
		_court_line(Vector2(-w,0),Vector2(w,0))
		_court_line(Vector2(-w,0),Vector2(-w,2*l))
		for j in 2:
			var r := 4.65+j*1.62
			_court_arc(Vector2(1.5,0),r,0,PI/2,12)
			_court_arc(Vector2(-1.5,0),r,PI/2,PI/2,12)
			_court_line(Vector2(-1.5,r),Vector2(1.5,r))
		_school_goal()

func _yard_classes() -> void:
	_yard_frame(Vector2(-76.2,343.36),Vector2(43.14,27.68))
	var lights := []
	for i in 19:
		if i!=12:
			lights.append([0.7+i*2.61,1.56,1.95,1.85,[0.39,0.52,0.67,0.48,0.45][i%5]])
	_school_room(0,31.72,0.66,FOOT,4.49,lights.slice(0,12))
	_school_room(34.56,16.75,0.66,FOOT,4.49,lights.slice(12))
	for x in [0.0,34.56]:
		box(x,-0.82,0.666,31.72 if x==0 else 16.75,1.13,0.053,0xad775e)
	box(31.72,3.49,0.0,2.84,1,0.66,SCHOOL_BRICK)
	box(31.48,3.54,0.64,3.32,0.14,0.62,0xd4b28e)
	box(31.72,0.02,0.1,2.84,3.46,0.15,0x42322c)
	for x in [31.78,33.15]:
		box(x,0.32,0.26,1.31,2.99,0.06,0x344152)
		box(x+0.06,0.74,0.33,1.19,0.49,0.04,0x694739)
		box(x+0.06,2.81,0.33,1.19,0.058,0.04,0xaa8762)
	for i in 3:
		box(31.41,0.54-i*0.17,0.16,3.47,0.179,0.71+i*0.37,0xc3b5a1)
	_school_roof(-0.14,51.58,1.07,-4.24,4.55,1.15)
	_school_roof(-0.14,51.58,-8.51,-4.24,4.55,1.15)
	# The older upper floor is set back behind the tiled slope.
	lights.clear()
	for i in 14:
		lights.append([0.42+2.12*i,5.32,1.63,1.64,[0.91,0.5,0.65,0.95][i%4]])
	_school_room(0,30.39,-7.95,4.42,7.53,lights)
	box(0,6.45,-9.41,30.39,1.06,1.15,SCHOOL_BRICK)
	_school_roof(-0.09,30.59,-7.62,-9.61,7.55,0.41)
	_school_roof(-0.09,30.59,-11.6,-9.61,7.55,0.41)

func _yard_play() -> void:
	_yard_frame(Vector2(-42.45,382.02),Vector2(0.52,0.85))
	var y := _yard_y(0,0)
	var green := 0x4c9765
	var yellow := 0xf0af32
	for x in [-0.71,0.61]:
		for z in [-0.71,0.61]:
			box(x,y-0.16,z,0.1,3.04,0.1,GOAL_BLUE)
		box(x,y+1.23,-0.6,0.095,0.77,1.22,green)
	box(-0.74,y+1.13,-0.74,1.48,0.11,1.48,0xa5724c)
	box(-0.94,y+2.8,-0.93,1.88,0.06,1.86,0x983925)
	for s in [-1,1]:
		var edge: float = s*0.93
		quad(Vector3(-0.94,y+2.86,edge),Vector3(0.94,y+2.86,edge),Vector3(0.94,y+3.46,0),
			Vector3(-0.94,y+3.46,0),0xc44933,Vector3(0,1,0.65*s).normalized())
		tri(Vector3(edge,y+2.85,0.93),Vector3(edge,y+2.85,-0.93),Vector3(edge,y+3.46,0),0xae3826,Vector3.RIGHT*s)
		box(s*0.46-0.033,y-0.09,-0.78,0.066,1.93,0.065,green)
	for i in 4:
		box(-0.45,y+0.21+i*0.26,-0.81,0.9,0.052,0.13,yellow)
	var tower := _xf
	_xf = tower*Transform3D(Basis(Vector3.RIGHT,0.48),Vector3(0,y+1.22,0.68))
	box(-0.43,-0.095,0,0.86,0.096,2.4,yellow)
	for x in [-0.49,0.42]:
		box(x,-0.09,0,0.07,0.25,2.4,yellow)
	_xf = tower
	box(-0.49,y+0.025,2.76,0.98,0.098,0.56,yellow)
	_yard_frame(Vector2(-37.45,377.36),Vector2(0.54,-1))
	y = _yard_y(0,0)
	for x in [-1.4,1.13]:
		box(x,y-0.16,-0.31,0.27,0.65,0.62,0x94897c)
	box(-1.6,y+0.48,-0.38,3.2,0.11,0.76,0xdbcab1)

func _school_yard() -> void:
	var yard: PackedVector2Array = def.yard
	if yard.is_empty():
		return
	_yard_materials()
	_yard_frame(Vector2.ZERO,Vector2.RIGHT)
	var surface := PackedVector3Array()
	for p in yard:
		surface.append(Vector3(p.x,_yard_y(p.x,p.y),p.y))
	var idx := Geometry2D.triangulate_polygon(yard)
	for i in range(0,idx.size(),3):
		tri(surface[idx[i]],surface[idx[i+1]],surface[idx[i+2]],"school_slab",Vector3.UP)
	_yard_boundary()
	_school_court()
	_yard_classes()
	_yard_play()
	_xf = Transform3D.IDENTITY

# Three street fronts around one empty yard, two missing homes and the
# public playground. Order the exposed edges from left to right at street
# level. The inner vertices meet the existing party walls.
const RAFAEL_YARD := [Vector2(176.59,-183.06),Vector2(171.03,-155.40),Vector2(188.47,-151.4),
	Vector2(193.82,-178.52),Vector2(187.48,-179.76),Vector2(184.68,-181.69)]
const DESCANSO := [Vector2(-32.52,-379.85),Vector2(-27.21,-387.32),Vector2(-27.64,-389.65),
	Vector2(-35.42,-396.5),Vector2(-41.47,-384.83)]
const ISIDRO := [Vector2(-460.26,-275.966),Vector2(-464.56,-271.39),Vector2(-470.8,-261),
	Vector2(-474.48,-246.33),Vector2(-471.56,-246.0),Vector2(-471.45,-246.69),
	Vector2(-467.61,-246.97),Vector2(-464.75,-258.5),Vector2(-459.35,-267.5),Vector2(-455.6,-271.87)]
const DREAMS := Vector2(-118.05,-683.51)
const DREAMS_AXIS := Vector2(0.964417,0.264386)
const PLAY_FRAME := Transform2D(DREAMS_AXIS,Vector2(-DREAMS_AXIS.y,DREAMS_AXIS.x),DREAMS)
const PLAY_GROUND := [DREAMS,Vector2(-63.43,-668.54),Vector2(-70.9,-636.49),
	Vector2(-78,-631.5),Vector2(-123.44,-667.85)]
# Low pickets in four runs, two gaps. The slide and the seesaw have
# individual footprints. The surrounding square is never a building.
const PLAY_PARTS := [Rect2(19,5,6,0.13),Rect2(27,5,8,0.13),Rect2(19,16,16,0.13),
	Rect2(19,5.13,0.13,10.87),Rect2(34.87,5.13,0.13,4.1),Rect2(34.87,11.4,0.13,4.6),
	Rect2(21.3,9,6.6,1.56),Rect2(30,12.5,3.35,0.58)]

static func _four_plan(result: Array) -> void:
	for row in [["barrio_rafael",RAFAEL_YARD,3.15],["barrio_descanso",DESCANSO,7.25],["barrio_isidro",ISIDRO,5.15]]:
		var ring := PackedVector2Array(row[1])
		_register_plot(ring)
		result.append({"id":row[0],"o":ring[1],"u":Vector2.RIGHT,"len":ring[0].distance_to(ring[1]),
			"h":row[2],"base":MapData.height(ring[1]),"outline":ring})
	var a: Vector2 = DESCANSO[3]
	var b := Vector2(-46.7,-406.46)
	var inset := a.direction_to(b).orthogonal()*0.25
	var fence := PackedVector2Array([a,b,b+inset,a+inset])
	_register_plot(fence)
	for item in result:
		if item.id=="barrio_descanso":
			item.fence = fence
	var parts := []
	for rect: Rect2 in PLAY_PARTS:
		var p := rect.position
		var q := rect.end
		var ring := PLAY_FRAME*PackedVector2Array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)])
		MapData.keep_walk_clear(ring)
		parts.append(ring)
	var grove := []
	for row in [[3.3,6,13,19,24,30,35,41,48,53],[11,6,13,42,48,53],[19,12,21,29,37,43,48,53],
			[26,28,37,43,49,53],[32,43,49,53]]:
		var depth: float = row[0]
		for x in row.slice(1):
			var p := PLAY_FRAME*Vector2(x,depth)
			grove.append([p.x,p.y,0,0.91+0.072*(grove.size()*7%6),0.0])
	result.append({"id":"barrio_suenos","o":DREAMS,"u":DREAMS_AXIS,"len":56.6,"h":4.0,
		"base":MapData.height(DREAMS),"cleared":PackedVector2Array(PLAY_GROUND),"grove":grove,"parts":parts})

func _street_edge(a: Vector2,b: Vector2) -> float:
	_yard_frame(a,b-a)
	var w := a.distance_to(b)
	_court_walk(w)
	return w

func _barrio_rafael() -> void:
	var p: PackedVector2Array = def.outline
	for i in [0,1,2,4]:
		var a := p[i]
		var b := p[i+1]
		_yard_frame(a,b-a)
		var w := a.distance_to(b)
		if i<3:
			_court_walk(w)
		var count := ceili(w/5.9)
		var span := w/count
		for j in count:
			var x := span*j
			var y := _ground(x+span*0.5,0,0).y
			var finish := "r"+str(0xddd4c6 if j%2==0 else 0xd8cfc0)
			box(x,FOOT,-0.27,span,y+3.1-FOOT,0.27,finish)
			box(x,y+3.1,-0.29,span,0.064,0.31,0xcac1b2)
			box(x,FOOT,-0.29,0.22,y+3.18-FOOT,0.32,"r"+str(0xcac6be))
			box(x,FOOT,0,span,y+0.16-FOOT,0.013,0xb6ab99)
		if i==0:
			_cab(16.2,_ground(16.2,0,0.09).y,0.89,0.87)
		if i==2:
			var x := w*0.51
			var y := _ground(x,0,0).y
			box(x,FOOT,0.002,1.3,2.38+y-FOOT,0.052,0xbab5b0)
			box(x+0.083,FOOT,0.054,1.134,2.26+y-FOOT,0.012,0x514753)
			for j in 10:
				box(x+0.12,y+0.025+j*0.222,0.066,1.06,0.21,0.015,0x756474)
			box(x+0.16,y+1.02,0.081,0.146,0.046,0.054,0x302d36)
	_xf = Transform3D.IDENTITY

# The projecting upper floor follows all three chamfer edges. The
# unrendered fence beyond the garage climbs more than a metre uphill.
func _descanso_bay(w: float,x: float,sill: float,h: float,upper: bool) -> Rect2:
	var face := 0.0
	var opening := Rect2(x,sill,w,h)
	var tint := 0x3e302f
	window(x,sill,w,h,face,0.65 if upper else 0.92,tint,0x776a65 if upper else 0x544341)
	if upper:
		var low := 3.64
		var rw := w+0.12
		wall(x-0.06,x+w+0.06,low,6.51,0.024,0.028,[opening],"r"+str(0x696b74))
		for j in 3:
			box(x-0.06,low+0.37*(j+1),0.024,rw,0.012,0.006,0x535761)
		for j in 2:
			box(x-0.06+rw*(j+1)/3,low,0.024,0.01,sill-low,0.006,0x565960)
	else:
		for j in 9:
			box(x,sill+j*h/9,-0.047,w,0.027,0.034,tint)
	return opening

func _barrio_descanso() -> void:
	var p: PackedVector2Array = def.outline
	var stone := "r"+str(0x51525d)
	var cream := "r"+str(0xf4eeea)
	for i in 5:
		var a := p[i]
		var b := p[(i+1)%5]
		var w := a.distance_to(b)
		_yard_frame(a,b-a)
		var openings := []
		if i<3:
			_court_walk(w)
		if i==0:
			for x in [0.85,6.42]:
				openings.append(_descanso_bay(1.54,x,0.94,1.66,false))
			openings.append(Rect2(3.75,FOOT,1.22,2.61-FOOT))
			box(3.75,FOOT,-0.212,1.22,2.61-FOOT,0.09,0x352c2c)
			for j in 6:
				box(3.83,-0.1+j*0.428,-0.122,1.06,0.412,0.014,"w"+str(0x764d38))
			box(4.66,0.58,-0.098,0.038,1.19,0.053,0xccccbf)
			box(5.07,1.24,0,0.11,0.18,0.025,0x343032)
			_driveway(3.75,1.22,0.26)
		elif i==2:
			openings.append(_descanso_bay(1.69,0.85,1.21,1.61,false))
			var x := 4.76
			var width := 4.63
			openings.append(Rect2(x,FOOT,width,3.04-FOOT))
			box(x,FOOT,-0.23,width,3.04-FOOT,0.06,0x493733)
			for j in 13:
				box(x+0.04,0.13+j*0.221,-0.17,width-0.08,0.211,0.027,"w"+str(0x76412a))
			for j in 3:
				box(x+0.69+j*1.35,2.57,-0.14,0.55,0.33,0.016,0x533d33)
				box(x+0.72+j*1.35,2.6,-0.124,0.49,0.27,0.014,0xa9a5a3)
			_driveway(x,width,0.28)
		wall(0,w,FOOT,0.78,0,0.3,openings,stone)
		wall(0,w,0.78,3.48,0,0.3,openings,cream)
		if i==2:
			# The pavement rises towards the garage. Step up the plinth
			# at the window, and again beyond the wooden door.
			wall(0.65,w,0.78,1.094,0.009,0.025,openings,stone)
			wall(9.39,w,1.093,1.43,0.009,0.025,openings,stone)
		if i<3:
			wall(0,w,0.74,0.79,0.018,0.04,openings,0x343137)
			for j in range(1,ceili(w/0.75)):
				wall(j*0.75,j*0.75+0.013,FOOT,0.73,0.011,0.014,openings,0x676772)
	var upper := PackedVector2Array([Vector2(-32.15,-379.64),Vector2(-26.73,-387.21),
		Vector2(-27.23,-389.88),Vector2(-35.19,-396.91),p[4]])
	var roof := PackedVector3Array()
	for i in 5:
		var a := upper[i]
		var b := upper[(i+1)%5]
		var w := a.distance_to(b)
		_yard_frame(a,b-a)
		var openings := []
		if i==0 or i==2:
			for x in [0.6,w-3.23]:
				openings.append(_descanso_bay(2.5,x,4.87,1.58,true))
		if i==0:
			openings.append(_descanso_bay(0.73,4.12,4.87,1.58,true))
		box(0,3.39,-0.75,w,0.19,0.81,0xded7cd)
		wall(0,w,3.58,7.13,0,0.33,openings,cream)
		box(-0.04,6.68,-0.24,w+0.08,0.18,0.38,0xe5ddd7)
		box(-0.03,7.13,-0.34,w+0.06,0.073,0.386,0xcac2bb)
		var q := _local(a)
		roof.append(Vector3(q.x,6.97,q.y))
	_xf = Transform3D.IDENTITY
	_tile_plane(roof,false,"grava")
	box(-7.3,6.97,-1,0.65,0.81,0.73,cream)
	box(-7.37,7.78,-1.07,0.79,0.12,0.87,0x958882)
	var w := _street_edge(def.fence[0],def.fence[1])
	var y := _ground(6.7,0,0).y
	for j in 5:
		var x := w*j/5
		var h := _ground(x+w/10,0,2.21).y
		box(x,FOOT,-0.24,w/5,h-FOOT,0.24,"brick_tostado")
		box(x,h,-0.25,w/5,0.08,0.26,0xa7563c)
	box(6,FOOT,0,1.31,y+2.03-FOOT,0.044,0x49474b)
	box(6.05,FOOT,0.044,1.21,y+1.98-FOOT,0.015,0x898c92)
	for j in 7:
		box(6.15+j*0.16,y,0.059,0.016,1.97,0.02,0x78797e)
	box(6.13,y+1,0.069,0.14,0.05,0.06,0x373538)
	_xf = Transform3D.IDENTITY

# Worn render, brick surrounds and three stretches of the same low roof.
func _isidro_window(x: float,upper: bool,openings: Array) -> void:
	var y := 3.28 if upper else 1.08
	var w := 0.79 if upper else 1.04
	var h := 1.28 if upper else 1.37
	openings.append(Rect2(x,y,w,h))
	box(x,y,-0.26,w,h,0.036,0x211c1a)
	for j in 2:
		var lx := x+0.03+j*w*0.49
		if upper and j==1:
			continue
		box(lx,y,-0.21,w*0.45,h,0.037,"w"+str(0x825c40))
		for k in 2:
			box(lx+0.055,y+0.07+k*h*0.49,-0.17,w*0.45-0.11,h*0.4,0.02,"w"+str(0x69503d))
	for side in [x-0.12,x+w]:
		box(side,y-0.09,0,0.12,h+0.18,0.044,"brick_tostado")
	box(x-0.12,y+h,0,w+0.24,0.12,0.06,"brick_tostado")
	box(x-0.13,y-0.085,0,w+0.26,0.085,0.12,0xbd986e)
	if not upper:
		grille(x,y,w,h,0,0.097)

func _isidro_render(w: float,openings: Array,tint: int) -> void:
	wall(0,w,FOOT,1.08,0,0.34,openings,"stone")
	wall(0,w,1.08,4.98,0,0.34,openings,"r"+str(tint))
	for level in [1.01,2.92,4.69]:
		wall(0,w,level,level+0.117,0.036,0.05,openings,"brick_tostado")
	for j in ceili(w/3.5):
		var x := j*w/ceili(w/3.5)
		wall(x,x+0.2,FOOT,4.95,0.031,0.05,openings,"brick_tostado")
	# Uneven edge of the lime under the last coat. Keep it off openings.
	for j in floori(w/0.22):
		var x := j*0.22
		var ok := true
		for hole: Rect2 in openings:
			if hole.grow(0.25).intersects(Rect2(x,1,0.22,0.72)):
				ok = false
		if ok:
			var h := 1.26+sin(x*2.7)*0.084
			quad(Vector3(x,1.12,0.006),Vector3(x+0.22,1.12,0.006),
				Vector3(x+0.22,h+0.09*sin(17*j),0.006),Vector3(x,h+0.13*cos(j*7),0.006),
				0xc4a788,Vector3.BACK)
	for j in 18:
		var x := w*j/18.0
		_bar(Vector2(x,3.04-0.38*sin(j*PI/18)),Vector2(x+w/18,3.04-0.38*sin((j+1)*PI/18)),0.09,0.027,0x35312e)
	_roof_edge(4.97,0.31,true,w)

func _barrio_isidro() -> void:
	var p: PackedVector2Array = def.outline
	# Submit UV-mapped tiles before the small plain boxes of the eaves.
	_xf = Transform3D.IDENTITY
	# Match ridge points at both changes of direction.
	var front := PackedVector3Array()
	var ridge := PackedVector3Array()
	var rear := PackedVector3Array()
	for i in 4:
		var a := _local(p[i])
		var b := _local(p[9-i])
		var c := (a+b)*0.5
		front.append(Vector3(a.x,4.97,a.y))
		rear.append(Vector3(b.x,4.97,b.y))
		ridge.append(Vector3(c.x,6.18,c.y))
	for i in 3:
		for side in [front,rear]:
			_tile_plane(PackedVector3Array([side[i],side[i+1],ridge[i+1],ridge[i]]))
	for i in [0,3]:
		tri(front[i],rear[i],ridge[i],"r"+str(0xd0b698),(rear[i]-front[i]).cross(ridge[i]-front[i]).normalized())
	_tile_plane(PackedVector3Array([front[3],_plot_eave(p[4]),_plot_eave(p[5]),rear[3]]))
	for i in 3:
		var w := _street_edge(p[i],p[i+1])
		var holes := []
		if i==0:
			_isidro_window(2.19,false,holes)
		elif i==1:
			_isidro_window(2.8,false,holes)
			_isidro_window(2.93,true,holes)
			_plate(3.32,2.13,0.145,"sevende")
			var x := 8.19
			holes.append(Rect2(x,FOOT,1.56,2.62-FOOT))
			_isidro_window(x+0.39,true,holes)
			_plate(x+0.78,3.36,0.144,"sevende",0x293d80)
			for side in [x-0.31,x+1.56]:
				box(side,FOOT,0,0.31,2.94-FOOT,0.114,"brick_tostado")
			box(x,2.62,0,1.56,0.32,0.114,"brick_tostado")
			wood_door(x,-0.15,1.56,2.32,-0.19,0x69402c)
			box(x,FOOT,-0.26,1.56,-0.122-FOOT,0.39,0x645546)
		else:
			_isidro_window(2.34,false,holes)
			_isidro_window(2.47,true,holes)
			holes.append(Rect2(5.41,FOOT,3.06,2.76-FOOT))
			_sheet_gate(5.41,3.06,2.76,0x6a5942)
			_isidro_window(6.53,true,holes)
			holes.append(Rect2(11.02,FOOT,3.1,2.15-FOOT))
			_sheet_gate(11.02,3.1,2.15,0x626568)
			_isidro_window(11.93,true,holes)
		_isidro_render(w,holes,[0xc8ab88,0x926c51,0xa58469][i])
		var n := -p[i].direction_to(p[i+1]).orthogonal()
		for x in [[4.8],[6.02,10.99],[1.86,9.78]][i]:
			W.extra_props.append(["valla",p[i].lerp(p[i+1],x/w)+n*0.31,atan2(n.x,n.y),1])
	for i in range(3,p.size()):
		var a := p[i]
		var b := p[(i+1)%p.size()]
		_yard_frame(a,b-a)
		box(0,FOOT,-0.26,a.distance_to(b),4.97-FOOT,0.26,"r"+str(0xd0b698))
	_xf = Transform3D.IDENTITY

func _plot_eave(p: Vector2) -> Vector3:
	var a := _local(p)
	return Vector3(a.x,4.97,a.y)

# Follow the grade on the long diagonal. The three outer edges already
# have the town's pavement. Keep the adjoining lot behind the wall bare.
func _play_surface() -> void:
	var p: PackedVector2Array = def.cleared
	var centre := _local(Vector2(-92,-662))
	for i in p.size():
		var a := _local(p[i])
		var b := _local(p[(i+1)%p.size()])
		var count := ceili(a.distance_to(b)/2.0)
		for j in count:
			var l := a.lerp(b,float(j)/count)
			var r := a.lerp(b,float(j+1)/count)
			for k in 18:
				var u0 := l.lerp(centre,k/18.0)
				var u1 := r.lerp(centre,k/18.0)
				var v0 := l.lerp(centre,(k+1)/18.0)
				var v1 := r.lerp(centre,(k+1)/18.0)
				quad(_ground(u0.x,u0.y,0.015),_ground(u1.x,u1.y,0.015),
					_ground(v1.x,v1.y,0.015),_ground(v0.x,v0.y,0.015),"grava",Vector3.UP)

# Paving on Sueños and Ilusión, cut diagonally at the common kerb.
func _checker_material() -> void:
	_mats["suenos_check"] = W._tmat(0xfaf6ee,"damero_r",1.85)
	_tools["suenos_check"] = Acc.new()

func _play_walk() -> void:
	_checker_material()
	var p: PackedVector2Array = def.cleared
	var a := _local(p[0])
	var b := _local(p[1])
	var c := _local(p[2])
	var u1 := a.direction_to(b)
	var u2 := b.direction_to(c)
	var joint := (u1+u2).orthogonal()/(1.0+u1.dot(u2))
	var line := [a+u1*0.4,b,c-u2*0.8]
	var offsets := [u1.orthogonal(),joint,u2.orthogonal()]
	for i in 2:
		var count := ceili(line[i].distance_to(line[i+1]))
		var previous := PackedVector3Array()
		for j in count+1:
			var p0: Vector2 = line[i].lerp(line[i+1],float(j)/count)
			var n: Vector2 = offsets[i].lerp(offsets[i+1],float(j)/count)
			var edge := PackedVector3Array()
			for q: Vector2 in [p0+n*1.12,p0-n*0.68]:
				edge.append(_ground(q.x,q.y,0.052))
			if j>0:
				quad(previous[0],edge[0],edge[1],previous[1],"suenos_check",Vector3.UP)
			previous = edge

func _play_fence(rect: Rect2) -> void:
	var along := rect.size.x>rect.size.y
	var w := maxf(rect.size.x,rect.size.y)
	var a := PLAY_FRAME*rect.position
	_yard_frame(a,DREAMS_AXIS if along else -DREAMS_AXIS.orthogonal())
	var z := 0.06 if along else -0.06
	var count := roundi(w/0.267)
	for j in count:
		var x := (j+0.5)*w/count
		var y := _ground(x,z,0).y
		var colour: int = [0x335250,0xe5c086,0x317798,0xf3db9b][j%4]
		box(x-0.079,y+0.11,z-0.043,0.158,0.7,0.086,colour)
	for j in ceili(w/2):
		var span := w/ceili(w/2)
		var x := span*j
		var y := _ground(x+span*0.5,z,0).y
		for h in [0.07,0.8]:
			box(x,y+h,z-0.069,span,0.089,0.138,0xd3be84)
		box(x,y-0.13,z-0.073,0.14,1.08,0.146,0x4f634a)

func _play_tower() -> void:
	const BLUE_SLIDE := 0x216cba
	const SUNNY := 0xf4ba30
	const RED_CAP := 0xd0442f
	_yard_frame(PLAY_FRAME*Vector2(24,9.78),DREAMS_AXIS)
	var y := _ground(0,0,0).y
	for x in [-0.67,0.67]:
		for z in [-0.67,0.67]:
			box(x-0.07,y-0.19,z-0.07,0.14,3.19,0.14,SUNNY)
	box(-0.77,y+1.25,-0.77,1.54,0.16,1.54,BLUE_SLIDE)
	for z in [-0.67,0.67]:
		_rail(-0.65,1.3,z,y+1.4,0.79,RED_CAP)
		box(-0.75,y+2.18,z-0.061,1.5,0.11,0.121,SUNNY)
	for i in 4:
		var a := Vector2.from_angle(PI*0.25+i*PI/2)*1.44
		var b := a.rotated(PI/2)
		var c := Vector3(a.x,y+2.96,a.y)
		var d := Vector3(b.x,y+2.96,b.y)
		tri(c,d,Vector3(0,y+3.68,0),RED_CAP,Vector3(a.x+b.x,2.7,a.y+b.y).normalized())
		box(minf(a.x,b.x)-0.043,y+2.86,minf(a.y,b.y)-0.043,absf(a.x-b.x)+0.086,0.11,absf(a.y-b.y)+0.086,RED_CAP)
	for j in 7:
		box(-2.66+0.277*j,y+0.16+j*0.18,-0.56,0.284,0.105,1.12,BLUE_SLIDE)
	for s in [-1,1]:
		var z: float = s*0.54
		_bar(Vector2(-2.66,y+0.13),Vector2(-0.63,y+1.4),z,0.106,SUNNY)
		_bar(Vector2(-2.66,y+0.85),Vector2(-0.63,y+2.12),z,0.084,SUNNY)
		for j in 4:
			box(-2.65+0.52*j,y+0.14+j*0.32,z,0.058,0.73,0.056,RED_CAP)
	var last := Vector2(0.7,y+1.37)
	for tip: Vector2 in [Vector2(1.13,y+1.33),Vector2(3.21,y+0.38),Vector2(3.83,y+0.34)]:
		for z in [-0.455,0.455]:
			_bar(last+Vector2(0,0.065),tip+Vector2(0,0.065),z,0.17,BLUE_SLIDE)
		quad(Vector3(last.x,last.y,-0.45),Vector3(last.x,last.y,0.45),Vector3(tip.x,tip.y,0.45),
			Vector3(tip.x,tip.y,-0.45),BLUE_SLIDE,Vector3.UP)
		last = tip
	box(3.42,y-0.13,-0.34,0.09,0.49,0.68,RED_CAP)
	_yard_frame(PLAY_FRAME*Vector2(31.67,12.79),DREAMS_AXIS)
	y = _ground(0,0,0).y
	box(-0.2,y-0.12,-0.26,0.4,0.65,0.52,BLUE_SLIDE)
	box(-1.68,y+0.52,-0.1,3.36,0.146,0.2,SUNNY)
	for s in [-1,1]:
		box(s*1.41-0.24,y+0.66,-0.28,0.48,0.095,0.56,RED_CAP)
		box(s*1.04-0.04,y+0.66,-0.04,0.08,0.43,0.08,BLUE_SLIDE)
		box(s*1.04-0.04,y+1.08,-0.29,0.08,0.081,0.58,BLUE_SLIDE)

# Low props must not use the town's 20 m block colliders. One mesh for
# the stepped fence and play equipment, leaving the view above it clear.
func _play_collision() -> void:
	var faces := PackedVector3Array()
	for i in PLAY_PARTS.size():
		var ring: PackedVector2Array = def.parts[i]
		var height := 0.92 if i<6 else (1.45 if i==6 else 0.79)
		var upper := PackedVector3Array()
		for p in ring:
			upper.append(MapData.at(p,height))
		for j in 4:
			var a := upper[j]
			var b := upper[(j+1)%4]
			var drop := Vector3.UP*(height+0.22)
			faces.append_array(PackedVector3Array([a,b,a-drop,b,b-drop,a-drop]))
		faces.append_array(PackedVector3Array([upper[0],upper[1],upper[2],upper[0],upper[2],upper[3]]))
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	W._shape(shape,Vector3.ZERO)

func _barrio_suenos() -> void:
	_play_collision()
	_play_surface()
	_play_walk()
	for item in def.grove:
		_yard_frame(Vector2(item[0],item[1]),DREAMS_AXIS)
		var y := _ground(0,0,0).y
		for s in [-1,1]:
			box(-0.69,y-0.12,s*0.64-0.05,1.38,0.25,0.1,0xc3b69e)
			box(s*0.64-0.05,y-0.12,-0.59,0.1,0.25,1.18,0xc3b69e)
	for j in 6:
		_play_fence(PLAY_PARTS[j])
	_play_tower()
	_xf = Transform3D.IDENTITY
	for seat in [[9,2.4,0],[16,2.4,0],[32,2.4,0],[50,6,1],[54,15,1],[54,25,1],[22,17.8,2],[8,14,2],[37,12,1]]:
		var dir := (-DREAMS_AXIS.orthogonal()).rotated(PI*0.5*seat[2])
		W.extra_props.append(["bench",PLAY_FRAME*Vector2(seat[0],seat[1]),atan2(dir.x,dir.y),0])
	for pos in [Vector2(36,1.6),Vector2(54,22),Vector2(10,14)]:
		W.extra_props.append(["bin",PLAY_FRAME*pos,0.0,0])

# Plaza de la Magdalena, November 2024. The open square runs from the
# existing corner house to Monjas. The gap north of the plot stays open.
const MAG_SQUARE := [Vector2(-535.03,-404.36),Vector2(-520.64,-404.04),Vector2(-504.94,-403.64),
	Vector2(-503.66,-403.6),Vector2(-501.92,-390.63),Vector2(-502.14,-389.45),
	Vector2(-503.38,-388.82),Vector2(-536.28,-389.53),Vector2(-537.58,-390.26),Vector2(-537.76,-391.45)]
const MAG_YARD := [Vector2(-520.64,-404.04),Vector2(-504.94,-403.64),Vector2(-507.45,-420.3),Vector2(-519.97,-420.32)]
const MAG_SHRINE := Vector2(-528.3,-391.57)
const MAG_WELL := Vector2(-512.22,-397.68)
const MAG_TREE := Vector2(-533.72,-392.66)
const MAG_LIGHTS := [Vector2(-524.44,-398.72),Vector2(-516.32,-398.54)]
const MAG_BRICK := "brick_salmon"
const MAG_POST := preload("res://scripts/farola_calle.gd")

static func _mag_plan(result: Array) -> void:
	var yard := PackedVector2Array(MAG_YARD)
	_register_plot(yard)
	var fixed := []
	for row in [[MAG_SHRINE,1.08,4],[MAG_WELL,0.77,16],[MAG_TREE,1.51,20]]:
		var ring := PackedVector2Array()
		var count: int = row[2]
		for i in count:
			var r: float = row[1]/cos(PI/count)
			ring.append(row[0]+Vector2.from_angle((i+0.5)*TAU/count)*r)
		MapData.keep_walk_clear(ring)
		fixed.append(ring)
	result.append({"id":"plaza_magdalena","o":MAG_SHRINE,"u":Vector2.RIGHT,"len":35.0,"h":4.55,
		"base":MapData.height(MAG_SHRINE),"cleared":PackedVector2Array(MAG_SQUARE),"outline":yard,"fixed":fixed,
		"grove":[[MAG_TREE.x,MAG_TREE.y,0,0.86,0.0],[-507.1,-392.06,0,1.1,0.0],
			[-504.3,-395.32,0,1.06,0.0],[-507.9,-397.6,0,1.02,0.0],[-505.52,-400.97,0,0.98,0.0],
			[-513.4,-391.27,0,0.73,0.0]]})

# The only automatic facade facing the square. Retain the roof and the
# two original party walls, and meet the pavement well below the bake datum.
func _mag_crema() -> void:
	var y := _ground(1,0,0.042).y
	var door := Rect2(0.39,FOOT,1.34,y+2.68-FOOT)
	var holes := [door]
	for x in [2.54,5.04]:
		var sill := _ground(x,0,0.95).y
		holes.append(Rect2(x,sill,1.56,1.54))
		window(x,sill,1.56,1.54,0,0.21,0x76513d)
		grille(x,sill,1.56,1.54,0,0.108)
		holes.append(Rect2(x,3.8,1.56,1.91))
		window(x,3.8,1.56,1.91,0,0.94,0x826754)
		surround(holes[-1],0,0xc3a17e,0.105)
		_rail(x-0.03,1.62,0.112,3.8,0.46,METAL)
	wall(0,length,FOOT,0.2,0,0.28,holes,"stone")
	wall(0,length,0.2,top,0,0.28,holes,"r"+str(0xf1d6ac))
	box(0.39,FOOT,-0.23,1.34,2.68+y-FOOT,0.11,0x635947)
	for i in 12:
		box(0.41+i*0.109,y,-0.115,0.1,2.65,0.022,0x9e977f if i%2 else 0xb5ab94)
	_driveway(0.39,1.34,0.28)
	for x in [0.09,length-0.15]:
		box(x,FOOT,0.03,0.081,top-FOOT,0.08,0x93603e)
	for j in 2:
		var h := 2.01+j*0.76
		box(1.82,h,0,0.64,0.64,0.34,0xa7a093)
		box(1.89,h+0.06,0.34,0.5,0.52,0.014,0x514f48)
		for k in 7:
			box(1.9,h+0.09+k*0.071,0.354,0.48,0.013,0.016,0xbeb9ad)
	box(0,3.15,0.013,length,0.038,0.024,0x574636)
	box(0,top-0.46,0,length,0.14,0.18,0xc59c76)
	_roof_edge(top,0.28)

func _mag_wall() -> void:
	var p: PackedVector2Array = def.outline
	for i in 3:
		var a := p[i]
		var b := p[i+1]
		var w := a.distance_to(b)
		_yard_frame(a,b-a)
		if i==1:
			_court_walk(w)
		var bays := ceili(w/4.2)
		for j in bays:
			var x := j*w/bays
			var width := w/bays
			var h := _ground(x+width*0.5,0,2.81).y
			box(x,FOOT,-0.29,width,h-FOOT,0.29,"brick_tostado")
			box(x,h,-0.35,width,0.094,0.43,0xbb6d4d)
			box(x+width-0.14,FOOT,-0.3,0.14,h-FOOT,0.321,0xc0ad98)
			box(x,h-0.18,0.031,width,0.031,0.035,0x4c3a2f)
		if i==0:
			var y := _ground(1.25,0,0).y
			box(0.38,FOOT,0.002,1.79,2.52+y-FOOT,0.08,0x75543a)
			wood_door(0.47,y-0.07,1.61,2.11,0.082,0x965c34)
			box(0.26,y+2.53,-0.06,2.03,0.096,0.45,0xc28b6a)
			_cab(w-1.42,y+1.48,0.86,0.55)
			# Stack of red works barriers against the wall.
			for j in 4:
				var z := 0.19+j*0.115
				for dy in [0.17,0.99]:
					box(4.12,y+dy,z,2.26,0.16,0.098,0xdc3940)
				for k in 13:
					box(4.12+k*0.182,y+0.29,z,0.08,0.76,0.093,0xd6313b)
			for x in [4.23,6.11]:
				box(x,y-0.085,0.073,0.12,0.41,0.66,0xb72d35)
		if i<2:
			_plate(w*0.56,_ground(w*0.56,0,2.19).y,0.073,"sevende",0x5c3c6b)
	# A service pole, the cable loop and two sagging runs follow the
	# brickwork, keeping the pavement at the corner clear.
	_yard_frame(p[1],p[2]-p[1])
	var y0 := _ground(1.02,0,0).y
	box(0.94,FOOT,0.021,0.16,y0+5.68-FOOT,0.16,"w"+str(0x926b43))
	box(0.9,y0+2.42,0.157,0.25,0.33,0.109,0x443936)
	for j in 17:
		var c := Vector2(0.77,y0+2.54)
		var a := Vector2.from_angle(j*TAU/17)
		var b := Vector2.from_angle((j+1)*TAU/17)
		for r in [0.19,0.256]:
			_bar(c+a*r,c+b*r,0.212,0.022,0x252326)
	for k in 2:
		var prev := Vector2(0,y0+2.68-k*0.07)
		for j in range(1,19):
			var t := j/18.0
			var q := Vector2(t*p[1].distance_to(p[2]),y0+2.68+0.63*t-k*0.07-(0.27+k*0.18)*sin(PI*t))
			_bar(prev,q,0.087,0.026,0x372d29)
			prev = q
	_xf = Transform3D.IDENTITY

# The pale brick paving has narrow grey bands across it. Resample each
# fan on the terrain, including the two rounded ends next to the crossings.
func _mag_paving() -> void:
	_mats["mag_pavers"] = W._tmat(0xd3a780,"pavement",1.24)
	_tools["mag_pavers"] = Acc.new()
	var centre := _local(Vector2(-520,-397))
	for i in MAG_SQUARE.size():
		var a := _local(MAG_SQUARE[i])
		var b := _local(MAG_SQUARE[(i+1)%MAG_SQUARE.size()])
		var count := ceili(a.distance_to(b)/1.34)
		for j in count:
			var l := a.lerp(b,float(j)/count)
			var r := a.lerp(b,float(j+1)/count)
			for k in 16:
				var v := PackedVector3Array()
				for q: Vector2 in [l.lerp(centre,k/16.0),r.lerp(centre,k/16.0),
						r.lerp(centre,(k+1)/16.0),l.lerp(centre,(k+1)/16.0)]:
					v.append(_ground(q.x,q.y,0.086))
				quad(v[0],v[1],v[2],v[3],"mag_pavers",Vector3.UP)
	for x in [-524,-520,-516]:
		_mag_line(Vector2(x,-403.95),Vector2(x-0.4,-389.22),0.21)
	_mag_line(Vector2(-536.11,-398.88),Vector2(-503.27,-398.16),0.2)
	_mag_line(Vector2(-537.15,-394.1),Vector2(-502.62,-393.36),0.2)
	for i in range(3,9):
		_mag_line(MAG_SQUARE[i],MAG_SQUARE[i+1],0.17)

func _mag_line(a: Vector2,b: Vector2,w: float) -> void:
	_yard_frame(a,b-a)
	var d := a.distance_to(b)
	for j in ceili(d):
		var x := j*d/ceili(d)
		var r := (j+1)*d/ceili(d)
		quad(_ground(x,-w/2,0.101),_ground(r,-w/2,0.101),_ground(r,w/2,0.101),_ground(x,w/2,0.101),0x91877c,Vector3.UP)
	_xf = Transform3D.IDENTITY

# Small tiled shrine. The grille faces the square, the narrow stained
# glass faces the street. Frame all four sides independently of the slope.
func _mag_arch(door: bool) -> void:
	var r := 0.764 if door else 0.36
	var y := 0.1 if door else 1.26
	var spring := 2.24 if door else 2.34
	var stone := 0xe9c9a6
	var iron := 0x453531
	box(-r,y,1.08,2*r,spring-y,0.02,0x563832 if door else 0x2d454e)
	for j in 18:
		var a := Vector2.from_angle(PI*j/18.0)
		var b := Vector2.from_angle(PI*(j+1)/18.0)
		var c := Vector2(0,spring)
		tri(Vector3(0,spring,1.099),Vector3(r*a.x,spring+r*a.y,1.099),
			Vector3(r*b.x,spring+r*b.y,1.099),0x926742,Vector3.BACK)
		_bar(c+a*(r+0.065),c+b*(r+0.065),1.116,0.13,stone)
		_bar(c+a*(r-0.037),c+b*(r-0.037),1.133,0.069,iron)
	for side in [-1,1]:
		box(side*(r+0.06)-0.06,y,1.077,0.12,spring-y,0.054,stone)
		box(side*(r-0.032)-0.033,y,1.1,0.066,spring-y,0.05,iron)
	box(-r-0.062,y-0.06,1.08,r*2+0.124,0.062,0.14,stone)
	if door:
		for k in range(1,12):
			box(-r+2*r*k/12-0.014,y,1.14,0.028,spring-y,0.032,iron)
			var radial := Vector2.from_angle(PI*k/12)
			var pivot := Vector2(0,spring)
			_bar(pivot+radial*0.082,pivot+radial*(r-0.04),1.145,0.023,iron)
		box(-r,spring-0.026,1.14,2*r,0.052,0.038,iron)
		box(-r,1.39,1.14,2*r,0.043,0.038,iron)
		box(-0.035,y,1.13,0.07,spring-y,0.061,iron)
		for s in [-1,1]:
			box(s*0.36-0.313,y,1.148,0.626,0.48,0.019,0x593b2c)
			for j in 2:
				var p := Vector2(s*0.35,1.11+j*0.56)
				for k in 12:
					_bar(p+Vector2.from_angle(k*TAU/12)*0.245,p+Vector2.from_angle((k+1)*TAU/12)*0.245,1.18,0.032,0x936934)
		for s in [-1,1]:
			box(s*0.88-0.025,2.77,1.066,0.05,0.132,0.31,iron)
			box(s*0.88-0.073,2.55,1.22,0.146,0.24,0.15,0xe6ca8e)
			box(s*0.88-0.093,2.79,1.2,0.186,0.048,0.19,iron)
	else:
		var centre := Vector2(0,1.99)
		for k in 16:
			var a := Vector2.from_angle(k*TAU/16)*Vector2(0.253,0.6)
			var b := Vector2.from_angle((k+1)*TAU/16)*Vector2(0.253,0.6)
			var q := centre+a
			var t := centre+b
			tri(Vector3(0,centre.y,1.119),Vector3(q.x,q.y,1.119),Vector3(t.x,t.y,1.119),
				0x6a8e94 if k%2==0 else 0x88aaac,Vector3.BACK)
			_bar(q,t,1.13,0.029,0xe4b163)
			_bar(q,centre,1.135,0.011,iron)
		for j in 2:
			var d := Vector2(0.158,0) if j==0 else Vector2(0,0.316)
			_bar(centre-d,centre+d,1.144,0.052,0xf1d78d)

func _mag_shrine() -> void:
	box(-1.08,FOOT,-1.08,2.16,1.02-FOOT,2.16,"slab")
	box(-1.108,1.02,-1.108,2.216,0.088,2.216,0xbe9470)
	box(-1.08,1.108,-1.08,2.16,2.108,2.16,MAG_BRICK)
	box(-1.15,3.215,-1.15,2.3,0.095,2.3,0x8c563b)
	box(-1.28,3.305,-1.28,2.56,0.12,2.56,0x734630)
	for j in 4:
		_yard_frame(MAG_SHRINE,Vector2.RIGHT.rotated(-j*PI*0.5))
		if j<3:
			_mag_arch(j==1)
		var apex := Vector3(0,4.27,0)
		var a := Vector3(-1.39,3.44,1.39)
		var b := Vector3(1.39,3.44,1.39)
		tri(a,b,apex,"tiles",Vector3(0,1.39,0.83).normalized(),[Vector2(0,1),Vector2(1.75,1),Vector2(0.875,0)])
		# Rounded clay channels taper towards the hip.
		for k in 16:
			var mid := a.lerp(b,(k+0.5)/16.0)
			var left := mid-Vector3(0.078,0.014,0)
			var right := mid+Vector3(0.078,-0.014,0)
			var crest := mid+Vector3(0,0.062,0.008)
			var end := mid.lerp(apex,0.94)+Vector3.UP*0.067
			var tile: int = [0xcb8757,0xd39866,0xbe7449,0xc88955][k%4]
			tri(left,right,crest,tile,Vector3.BACK)
			tri(left,crest,end,tile,Vector3(-0.57,0.8,0.5).normalized())
			tri(right,crest,end,tile,Vector3(0.57,0.8,0.5).normalized())
	_xf = Transform3D.IDENTITY
	box(-0.1,4.23,-0.1,0.2,0.15,0.2,0xb87c58)
	box(-0.019,4.36,-0.019,0.038,0.48,0.038,METAL)
	box(-0.14,4.67,-0.02,0.28,0.038,0.04,METAL)

func _mag_ring(y: float,r: float,h: float,pot: bool) -> void:
	var count := 26 if pot else 16
	var centre := Vector3(0,y+h-0.087,0)
	for i in count:
		var a := Vector2.from_angle(i*TAU/count)
		var b := Vector2.from_angle((i+1)*TAU/count)
		var mid := (a+b).normalized()
		var va := Vector3(a.x,0,a.y)
		var vb := Vector3(b.x,0,b.y)
		var n := Vector3(mid.x,0,mid.y)
		var up := Vector3.UP*(y+h)
		quad(va*r+Vector3.UP*(y-0.17),vb*r+Vector3.UP*(y-0.17),vb*r+up,va*r+up,MAG_BRICK,n)
		quad(va*(r+0.03)+up,vb*(r+0.03)+up,vb*(r-0.129)+up,va*(r-0.129)+up,0xe2c69a,Vector3.UP)
		quad(va*(r-0.129)+up,vb*(r-0.129)+up,vb*(r-0.129)+centre,va*(r-0.129)+centre,0x9b7758,-n)
		tri(centre,va*(r-0.128)+centre,vb*(r-0.128)+centre,0x514334 if pot else 0x2b3132,Vector3.UP)
		if pot:
			var root := centre+va*0.76
			for dx in [-0.31,0.31]:
				var tip: Vector3 = root+n*dx+Vector3.UP*(0.39+0.13*sin(i*7))
				for side in [Vector3.RIGHT,Vector3.BACK]:
					var col := 0x657a32 if i%2 else 0x738a39
					tri(root-side*0.135,root+side*0.135,tip,col,side.cross(tip-root).normalized())
					tri(root+side*0.135,root-side*0.135,tip,col,(tip-root).cross(side).normalized())

func _mag_well() -> void:
	_yard_frame(MAG_WELL,Vector2.RIGHT)
	var y := _ground(0,0,0.065).y
	_mag_ring(y,0.77,0.84,false)
	for s in [-1,1]:
		box(s*0.69-0.021,y+0.8,-0.022,0.042,1.22,0.044,METAL)
		for side in [-1,1]:
			_bar(Vector2(s*0.69,y+1.67),Vector2(s*0.69+side*0.16,y+1.95),0.015,0.025,METAL)
	for j in 18:
		var a := PI*j/18
		var b := PI*(j+1)/18
		_bar(Vector2(0.69*cos(a),y+1.95+0.51*sin(a)),Vector2(0.69*cos(b),y+1.95+0.51*sin(b)),0,0.045,METAL)
		var c := Vector2(0,y+2.25)
		_bar(c+Vector2.from_angle(2*a)*0.125,c+Vector2.from_angle(2*b)*0.125,0.025,0.039,0x815b3a)
	box(-0.021,y+2.22,0,0.042,0.25,0.04,METAL)
	box(-0.134,y+0.723,0,0.022,1.54,0.02,0x976f48)
	for j in 9:
		box(-0.65+j*0.159,y+0.78,-0.31,0.018,0.016,0.62,METAL)
	_yard_frame(MAG_TREE,Vector2.RIGHT)
	_mag_ring(_ground(0,0,0.061).y,1.51,0.62,true)
	_xf = Transform3D.IDENTITY

func _mag_furniture() -> void:
	for p in MAG_LIGHTS:
		var pole := MAG_POST.make(W,p,MAG_POST.KIND_DISC,Vector2.RIGHT)
		var d := MAG_POST.DISC_H
		var r := MAG_POST.ARM
		pole.add_child(Parts.part("",MAG_POST.GREY,Vector3(0,d+0.2,-r*0.5),Vector3(0.05,0.05,r+0.05)))
		pole.add_child(Parts.part("",MAG_POST.GREY,Vector3(0,d+0.1,-r),Vector3(0.03,0.2,0.03)))
		pole.add_child(Parts.part("cyl",MAG_POST.DARK,Vector3(0,d-0.02,-r),Vector3(0.24,0.1,0.24)))
		pole.add_child(Parts.part("cyl",MAG_POST.DARK,Vector3(0,d+0.04,-r),Vector3(0.16,0.06,0.16)))
		var glass := Parts.part("cyl",MAG_POST.GLASS,Vector3(0,d-0.075,-r),Vector3(0.21,0.03,0.21))
		pole.add_child(glass)
		# Two heads on the same breakable post share one pool of light.
		W.lamp_bodies[-1].glass.append(glass)
		W.lamp_bodies[-1].at.z = p.y
		W.lamp_bodies[-1].at.x = p.x
	for bench in [[-529.44,-393.86,PI],[-522.37,-403.08,0],
			[-506.77,-402.69,0],[-509.43,-401.06,-PI/2],[-506.02,-394.36,PI],[-532.17,-395.48,PI]]:
		W.extra_props.append(["bench",Vector2(bench[0],bench[1]),bench[2],0])
	W.extra_props.append(["bin",Vector2(-513.83,-403),0,0])
	for s in [-1,1]:
		W.extra_props.append(["maceton",MAG_WELL+Vector2(2.18*s,0),0,0])
	for item in def.grove.slice(1):
		_yard_frame(Vector2(item[0],item[1]),Vector2.RIGHT)
		for s in [-1,1]:
			box(-0.74,_ground(0,s*0.66,-0.05).y,s*0.66-0.08,1.48,0.15,0.16,0x64625f)
			box(s*0.66-0.08,_ground(s*0.66,0,-0.05).y,-0.58,0.16,0.15,1.16,0x64625f)
	_xf = Transform3D.IDENTITY

func _plaza_magdalena() -> void:
	_mag_paving()
	_mag_wall()
	_mag_shrine()
	_mag_well()
	_mag_furniture()
	var shrine := BoxShape3D.new()
	shrine.size = Vector3(2.16,3.54,2.16)
	W._shape(shrine,MapData.at(MAG_SHRINE,1.62))
	for piece in [[MAG_WELL,0.77,0.91],[MAG_TREE,1.51,0.68]]:
		var drum := CylinderShape3D.new()
		drum.radius = piece[1]
		drum.height = piece[2]+0.18
		W._shape(drum,MapData.at(piece[0],piece[2]*0.5-0.09))
	var barrier := BoxShape3D.new()
	barrier.size = Vector3(2.25,1.22,0.63)
	W._shape(barrier,MapData.at(Vector2(-515.41,-403.57),0.61))

# Street survey 6-10. A strip is solid only from the face to the inside
# of the wall. In particular the service lane at Ugena has two separate
# sides and the little garden opposite has no enclosing collision polygon.
const AGUSTIN := [Vector2(536.44,417.06),Vector2(535.04,402.89),Vector2(531.58,388.6)]
const JESUS := [Vector2(-364.54,-8.99),Vector2(-365.99,-1),Vector2(-367.04,8.15),
	Vector2(-367.23,13.85),Vector2(-367.13,22.2)]
const SANTIAGO := [Vector2(-614.69,-92.79),Vector2(-645.51,-99.22)]
const UGENA_W := [Vector2(-476.18,-656.2),Vector2(-537.39,-680.85)]
const UGENA_E := [Vector2(-433.04,-625.08),Vector2(-469.65,-652.94)]
const UGENA_PARK := Vector2(-538,-692.3)
const UGENA_U := Vector2(0.92763,0.37350)
const UGENA_FRAME := Transform2D(UGENA_U,Vector2(-0.37350,0.92763),UGENA_PARK)
const OASIS := [Vector2(312.41,705.07),Vector2(306.7,721.5),Vector2(334.66,731.9),
	Vector2(336.69,726.67),Vector2(335.79,726.37),Vector2(337.16,722.32),
	Vector2(335.84,722.61),Vector2(332.42,721.37),Vector2(336.42,710.09),
	Vector2(337.56,706.92),Vector2(322.32,702.05),Vector2(320.51,707.76)]
# Northern side of Manuel Álvarez de Ugena. The two street grids meet
# obliquely. The back fences are parallel to Úrsula, not to the kerb.
# In the park frame, -Z is away from the street. The two columns of
# URSULA_LOTS give the party line projected onto Ugena and its depth
# to the existing house. The last three values locate the main rear bay.
const URSULA_LOTS := [
	[-30.71,7.86,-30.71,-26.09,7.79],[-23.91,11.55,-21.62,-16.83,7.95],
	[-16.83,7.96,-16.83,-12.16,7.96],[-9.81,11.73,-6.87,-2.60,7.91],
	[-2.60,7.85,-2.60,2.04,7.8],[4.11,11.49,6.79,10.94,8.02],
	[10.92,5.72,10.92,17.71,5.72],[17.71,5.77,20.36,24.95,8.05],
	[24.95,8.09,24.95,29.12,8.09],[31.68,11.56,34.32,38.78,8.03],
	[38.78,8.03,38.78,43.01,8.02],[45.76,11.39,48.04,53.0,8.3],
	[53.0,8.36,53.0,57.51,8.36],[59.66,11.44,61.83,66.81,3.89]]
const UG_FENCE := [[16.0,0.07,16.0,4.1],[16.0,0.07,32.0,0.07],[35.0,0.07,55.0,0.07],[55.0,0.07,55.0,4.1]]
const UG_FOUNTAIN := Vector2(28.95,-7.03)
const UG_LAMPS := [Vector2(-14,-1.16),Vector2(4.4,-1.14),Vector2(37.8,-1.28),Vector2(54.5,-1.07),Vector2(65,-2.58)]
# Each shelter opens onto a walk. Back beams seat in the rendered wall.
const UG_BAYS := [[-11.7,-6.15],[-3.65,1.94],[4.22,10.42],[13.07,18.64],[20.41,25.9],
	[28.64,34.11],[37.33,43.09],[46.37,52.61]]
const UG_CORNER := [Vector2(53.13,-21.15),Vector2(56.56,-5.78),Vector2(56.94,-4.75),
	Vector2(57.55,-4.09),Vector2(58.42,-3.69),Vector2(59.61,-3.53),Vector2(74.78,-3.53),
	Vector2(76.32,-11.2)]
const UG_TREES := [[-8.6,1.61,1.08],[-2.5,1.58,0.96],[3.1,1.56,1.15],[9,1.68,1.07],
	[14.3,1.7,1.1],[20.4,1.79,1.17],[26.15,1.57,1.13],[39.35,1.8,1.15],
	[45.48,1.62,1.08],[51.57,1.78,1.11],[9.83,6.4,0.87],[19.63,7.35,0.94],
	[27.27,11.27,1.05],[36,9.78,1.14],[44.61,9.08,1.18],[51.74,11.7,1.02],
	[61.08,6.05,1.08],[69.26,6.14,1.13],[74.92,1.75,0.94]]

static func _ursula(s: float,depth := 0.0) -> Vector2:
	return UGENA_FRAME*Vector2(s-depth*0.21951,-9.16-s*0.225-depth*0.97561)

static func _ugena_plan(data: Dictionary) -> void:
	# Return along the stepped backs of the houses, including the recesses
	# between the gables. Only the private side of the common line is solid.
	var yards := PackedVector2Array([_ursula(-30.71),_ursula(66.8),
		_ursula(66.8,3.87),_ursula(61.8,3.87),_ursula(61.64,11.35)])
	for pair in [[57.64,11.44],[57.52,8.36],[48.04,8.25],[47.78,11.37],[42.9,11.32],
			[43,7.97],[34.31,7.99],[34.27,11.65],[29.22,11.37],[29.14,8.1],[20.36,8],
			[20.01,11.61],[17.8,11.53],[17.71,5.71],[10.9,5.69],[10.9,8.07],[6.76,8],
			[6.37,11.48],[1.88,11.39],[2.05,7.75],[-6.88,7.87],[-6.94,11.71],
			[-12.11,11.6],[-12.15,7.94],[-21.64,7.91],[-21.67,11.47],[-25.97,11.52],
			[-26.07,7.73],[-30.71,7.88]]:
		yards.append(_ursula(pair[0],pair[1]))
	data.yards = yards
	data.solids.append(yards)
	var garden := UGENA_FRAME*PackedVector2Array([Vector2(-30.71,0),Vector2(77.29,0),
		Vector2(76.3,-11.17),Vector2(68.05,-9.39),Vector2(67.17,-12.11),Vector2(64.27,-11.46),
		Vector2(61.37,-20.71),Vector2(64.35,-21.59),Vector2(64.51,-23.69),Vector2(-30.71,-2.25)])
	data.cleared = garden
	var corner := UGENA_FRAME*PackedVector2Array(UG_CORNER)
	corner.append_array(PackedVector2Array([garden[3],garden[4],garden[5],garden[6],garden[7],garden[8]]))
	data.corner = corner
	data.solids.append(corner)
	data.grove = []
	for tree in UG_TREES:
		var p := UGENA_FRAME*Vector2(tree[0],-tree[1])
		data.grove.append([p.x,p.y,0,tree[2],0.0])
	for segment in UG_FENCE:
		var a := UGENA_FRAME*Vector2(segment[0],-segment[1])
		var b := UGENA_FRAME*Vector2(segment[2],-segment[3])
		MapData.keep_walk_clear(_finca_strip(a,b,0.12))
	var rim := PackedVector2Array()
	for i in 20:
		rim.append(UGENA_FRAME*UG_FOUNTAIN+Vector2.from_angle(i*TAU/20)*2.52)
	MapData.keep_walk_clear(rim)
	for bay in UG_BAYS:
		for s in bay:
			MapData.keep_walk_clear(_finca_strip(_ursula(s-0.31,-3.65),_ursula(s+0.31,-3.65),0.66))

static func _finca_strip(a: Vector2,b: Vector2,depth := 0.28) -> PackedVector2Array:
	var inset := a.direction_to(b).orthogonal()*depth
	return PackedVector2Array([a,b,b+inset,a+inset])

static func _five_plan(result: Array) -> void:
	for row in [["finca_agustin",AGUSTIN],["finca_jesus",JESUS],["finca_santiago",SANTIAGO],
			["finca_ugena",UGENA_W],["finca_oasis",OASIS]]:
		var line: Array = row[1]
		var first: Vector2 = line[0]
		var centre := first.lerp(line[-1],0.5)
		var data := {"id":row[0],"o":centre,"u":Vector2.RIGHT,"len":first.distance_to(line[-1]),
			"base":MapData.height(centre),"solids":[],"fronts":[line]}
		match row[0]:
			"finca_agustin":
				data.cleared = PackedVector2Array(AGUSTIN+[Vector2(519.2,387.48),Vector2(515.98,402.1),
					Vector2(519.2,409.1),Vector2(519.2,419.28)])
				data.solids.append(_finca_strip(line[0],line[0].lerp(line[1],0.28),6.3))
			"finca_jesus":
				data.cleared = PackedVector2Array(JESUS+[Vector2(-352.5,19),Vector2(-355.4,2.4),Vector2(-353.9,-6.3)])
				var start := Vector2(-357.63,-5.5)
				data.solids.append(_finca_strip(start,start+Vector2(-1,11).normalized()*10.0,0.34))
				data.grove = [[-359.6,0.25,0,0.72,0.0],[-360.3,15.2,0,0.63,0.0]]
			"finca_santiago":
				data.solids.append(_finca_strip(line[0].lerp(line[1],0.72),line[1],6.9))
				var dir: Vector2 = line[0].direction_to(line[1])
				var relic: Vector2 = line[0]+dir*2+dir.orthogonal()*6.87
				data.solids.append(_finca_strip(relic,relic+dir*13.86,0.33))
				data.cleared = PackedVector2Array(SANTIAGO+[Vector2(-647,-90.3),Vector2(-649.2,-79.2),
					Vector2(-632.6,-75.3),Vector2(-618.6,-71.7)])
			"finca_ugena":
				data.fronts.append(UGENA_E)
				data.solids.append(_finca_strip(Vector2(-485.36,-629.74),UGENA_W[0]))
				data.solids.append(_finca_strip(UGENA_E[1],Vector2(-474.5,-634.98)))
				_ugena_plan(data)
			"finca_oasis":
				data.fronts = [OASIS.slice(0,3)]
				data.solids.append(PackedVector2Array(OASIS))
		if row[0]!="finca_oasis":
			for front in data.fronts:
				for i in front.size()-1:
					data.solids.append(_finca_strip(front[i],front[i+1]))
		for solid in data.solids:
			_register_plot(solid)
		result.append(data)

# Level lintels and inset doors, even where the pavement drops along the
# frontage. The metal ribs, latch and wicket are detail in the near batch.
func _finca_door(x: float,w: float,y: float,colour: int,wicket := false,boards := false,ribbed := false) -> void:
	var sill := _ground(x+w*0.5,0,0.05).y
	var h := y-sill
	var frame := 0x443930 if boards else 0x484c4b
	box(x,sill-0.28,-0.23,w,h+0.28,0.086,colour)
	for j in [x,x+w-0.055]:
		box(j,sill-0.27,-0.15,0.055,h+0.27,0.09,frame)
	box(x,y-0.06,-0.15,w,0.06,0.09,frame)
	var n := ceili((h if boards else w)/(0.18 if boards else 0.094))
	var rib := _dark(colour,0.16) if ribbed else colour
	for i in range(1,n):
		if boards:
			box(x+0.05,sill+i*h/n,-0.145,w-0.1,0.01,0.014,0x623720)
		else:
			box(x+i*w/n,sill-0.19,-0.145,0.023,h+0.14,0.028,rib)
	if not boards and w>1.3:
		box(x+w*0.5,sill-0.19,-0.116,0.028,h+0.14,0.028,frame)
	var knob := x+w*0.49
	if wicket:
		knob = x+w-1.11
		for j in [knob-0.08,knob+0.85]:
			box(j,sill-0.1,-0.115,0.028,2.12,0.04,frame)
		box(knob-0.08,sill+2,-0.115,0.96,0.03,0.04,frame)
	box(knob,sill+0.94,-0.113,0.052,0.16,0.058,frame)
	box(knob,sill+1.04,-0.064,0.135,0.026,0.029,0xc0b89f)

func _finca_meter(x: float) -> void:
	var y := _ground(x,0,0.55).y
	box(x,y,0,0.54,0.68,0.072,0xe4ded2)
	box(x+0.04,y+0.04,0.072,0.46,0.6,0.018,0xcac6b9)
	box(x+0.09,y+0.45,0.09,0.19,0.1,0.016,0x474948)
	box(x+0.38,y+0.21,0.09,0.046,0.046,0.022,0x827464)
	box(x+0.15,y-1,0.01,0.055,1,0.054,0xaba99f)

func _finca_wire(w: float,y: float,drop: float) -> void:
	for i in 4:
		var x := i*w/4
		var b := (i+1)*w/4
		_bar(Vector2(x,y-drop*x-0.09*(i%2)),Vector2(b,y-drop*b-0.09*((i+1)%2)),0.042,0.027,0x332e2b)
		if i%2==0:
			box(x,y-drop*x-0.07,-0.01,0.07,0.12,0.069,0x605850)

func _finca_agustin() -> void:
	var w := _street_edge(AGUSTIN[0],AGUSTIN[1])
	# Outbuilding by the southern party wall, then two zinc doors.
	box(0,FOOT,-6.3,3.98,2.06-FOOT,6.3,"brick_red")
	_school_roof(-0.03,4.06,0.22,-6.33,2.14,0.54)
	box(0.36,0.18,0,2.24,1.21,0.02,0x424649)
	grille(0.36,0.18,2.24,1.21,0,0.05)
	for j in 2:
		var start := 3.98 if j==0 else 8.86
		var end := 8.86 if j==0 else w
		var y := 2.11+j*0.43
		var x := start+0.73
		var width := 2.39 if j==0 else 1.24
		wall(start,end,FOOT,y,0,0.28,[Rect2(x,FOOT,width,y-FOOT-0.46)],"r"+str(0xb9b4a9))
		_finca_door(x,width,y-0.46,0x999e9c)
		box(start,y,-0.32,end-start,0.06,0.37,0x817c76)
	_finca_wire(w,1.52,-0.046)
	w = _street_edge(AGUSTIN[1],AGUSTIN[2])
	var gate := w-3.49
	wall(0,w,FOOT,3.03,0,0.28,[Rect2(gate,FOOT,2.82,2.91-FOOT),Rect2(3.43,FOOT,2.48,2.27-FOOT)],"brick_red")
	_finca_door(gate,2.82,2.91,0x69902e)
	box(gate-0.13,2.92,-0.36,3.1,0.108,0.52,0x777769)
	box(3.43,FOOT,-0.25,2.48,2.27-FOOT,0.21,"brick_orange")
	box(3.26,2.27,0,2.82,0.13,0.057,0x868179)
	for i in range(7):
		box(3.53+i*0.324,2.08,-0.04,0.19,0.087,0.014,0x563325)
	for i in [1,6,9]:
		box(i,3.03,-0.26,1.07,0.083,0.24,"brick_red")
	_finca_wire(gate,2.43,-0.038)
	_xf = Transform3D.IDENTITY

# Jagged top, with patches of limewash flaking off to reveal the earth.
func _finca_ruin(x: float,z: float,w: float,profile: Array) -> void:
	var earth := "r"+str(0xc0a587)
	var lime := "r"+str(0xe9dac3)
	var step := w/(profile.size()-1)
	for i in profile.size()-1:
		var l := x+i*step
		var r := l+step
		var a := Vector3(l,profile[i],z)
		var b := Vector3(r,profile[i+1],z)
		var back := Vector3.FORWARD*0.33
		var low := Vector3(l,FOOT,z)
		var end := Vector3(r,FOOT,z)
		quad(low,end,b,a,earth,Vector3.BACK)
		quad(low+back,end+back,b+back,a+back,earth,Vector3.FORWARD)
		quad(a,b,b+back,a+back,"brick_tostado",Vector3.UP)
		if i==0:
			quad(low,a,a+back,low+back,earth,Vector3.LEFT)
		if i==profile.size()-2:
			quad(end,b,b+back,end+back,earth,Vector3.RIGHT)
		if i%6!=3:
			var p := Vector3(l+0.026,a.y-0.09,z+0.018)
			var q := Vector3(r-0.018,b.y-0.11,z+0.018)
			var t := p-Vector3.UP*(0.68+0.83*absf(sin(i*3.5)))
			var u1 := q-Vector3.UP*(0.31+0.95*absf(cos(i*1.6)))
			quad(p,q,u1,t,lime,Vector3.BACK)
			tri(t,u1,t.lerp(u1,0.37)-Vector3.UP*0.34,lime,Vector3.BACK)
		if i%3==0:
			box(l,a.y-0.09,z-0.32,0.29,0.19,0.3,"brick_tostado")

func _finca_jesus() -> void:
	for i in JESUS.size()-1:
		var w := _street_edge(JESUS[i],JESUS[i+1])
		var y := 1.77+i*0.095
		box(-0.027,FOOT,-0.28,w+0.054,y-FOOT,0.28,"brick_red")
		box(0,0.14,-0.005,w,0.074,0.02,0x9d694f)
		box(0,y,-0.28,w,0.034,0.28,0x935039)
		for j in 3:
			var x := (j+0.27)*w/3
			box(x,y-0.18-j*0.07,0.001,0.31,0.065,0.013,0x9f4b39 if j%2 else 0xc36a4e)
		if i==0 or i==3:
			box(0.27 if i==0 else w-0.52,FOOT,-0.4,0.31,y+0.28-FOOT,0.43,"brick_tostado")
		if i==2:
			box(1.05,FOOT,0,0.091,1.9-FOOT,0.07,0x877d6e)
	# Broken limewash on the much older wall visible above the street wall.
	_yard_frame(Vector2(-357.63,-5.5),Vector2(-1,11))
	_finca_ruin(0,0,10,[2.72,2.77,2.72,2.52,2.57,2.08,1.96,2.07,2.35,2.68,2.53,2.99,2.92,2.96,2.68])
	_xf = Transform3D.IDENTITY

func _finca_santiago() -> void:
	var w := _street_edge(SANTIAGO[0],SANTIAGO[1])
	# Welded wire with a drooping fabric screen, below the tips of the posts.
	const SPAN := 2.39
	const POST := 0x5c4832
	var end := SPAN*7
	for i in 8:
		var x := i*SPAN
		var y := _ground(x,0,0).y
		box(x-0.04,y-0.12,-0.12,0.081,2.2,0.085,POST)
		if i==7:
			break
		for j in 2:
			var a := _ground(x+SPAN*j/2,-0.082,-0.1)
			var b := _ground(x+SPAN*(j+1)/2,-0.082,-0.1)
			var p := a+Vector3.UP*(1.9-j*0.154)
			var q := b+Vector3.UP*(1.746+j*0.154)
			quad(a,b,q,p,"r"+str(0x3f8348 if i%2 else 0x377c46),Vector3.BACK)
			quad(a,b,q,p,0x30603c,Vector3.FORWARD)
		for j in 12:
			var px := x+SPAN*j/12
			box(px,_ground(px,0,-0.1).y,-0.048,0.012,2.06,0.014,0x253d2c)
		for j in range(1,11):
			var h := j*0.187
			_bar(Vector2(x,y+h),Vector2(x+SPAN,_ground(x+SPAN,0,h).y),-0.024,0.012,0x253d2c)
	box(end,FOOT,-0.35,0.48,2.61-FOOT,0.35,"r"+str(0xc0986c))
	_finca_door(end+0.48,2.34,1.99,0xc3a470)
	box(end+0.44,1.99,-0.28,2.45,0.122,0.29,GALV)
	var start := end+2.82
	var gate := w-5.31
	wall(start,w,FOOT,1.74,0,0.28,[Rect2(gate,FOOT,3.8,1.74-FOOT)],"brick_red")
	for i in 3:
		box(start+i*0.74,1.74,-0.27,0.74,0.11,0.25,"brick_orange")
	_finca_door(gate,3.8,2.24,0x949795)
	box(gate-0.21,2.24,-0.33,4.22,0.19,0.38,0xc1ac91)
	var left := 0.72*w
	for x in [left,gate+3.8]:
		box(x,1.74,-0.28,gate-x if x==left else w-x,0.81,0.28,"brick_red")
	box(left,FOOT,-6.9,0.28,2.53-FOOT,6.62,"brick_tostado")
	box(left,FOOT,-6.9,w-left,2.53-FOOT,0.26,"brick_tostado")
	box(gate-0.09,2.43,-0.28,4,0.12,0.28,"brick_red")
	_tile_plane(PackedVector3Array([Vector3(left,2.56,0.14),Vector3(w,2.56,0.14),
		Vector3(w,2.99,-6.9),Vector3(left,2.99,-6.9)]),false,"uralita")
	_finca_ruin(2,-6.87,13.86,[3.79,3.8,3.82,3.72,3.64,3.72,3.61,3.64,3.46,3.28,3.35,3.18,3.25,2.88,2.57,2.63,2.24,2.12])
	for j in 3:
		box(3.2+j*3.35,0.39,-6.84,0.14,3.31-0.19*j,0.086,0x74513a)
	_xf = Transform3D.IDENTITY

# The lane into the warehouses has no centreline in MapData. Use the
# corners of the two existing sheds for the returns, never span the gap.
func _ugena_wall(line: Array,west: bool) -> void:
	var w := _street_edge(line[0],line[1])
	var grey := "r"+str(0xb8ab96)
	var sections := [0.0,12.0,29.8,39.7,51.8,w] if west else [0.0,8.35,19.1,34.1,w]
	var gates := [[8.39,3.57,0x67696a],[41.4,3.88,0xa48b65]] if west else [
		[1.44,4.39,0x9a9e9b],[11.3,2.98,0x9e7951],[35.3,2.73,0xaa895b]]
	for i in sections.size()-1:
		var x: float = sections[i]
		var b: float = sections[i+1]
		var y := _ground((x+b)*0.5,0,3.03 if i<2 else 2.64).y
		var holes := []
		for row in gates:
			var l: float = row[0]
			if l<x or l>=b:
				continue
			var width: float = row[1]
			var lintel := y-0.17
			holes.append(Rect2(l,FOOT,width,lintel-FOOT))
			_finca_door(l,width,lintel,row[2],west and i==0)
			box(l-0.24,lintel,-0.35,width+0.48,0.16,0.42,0x97836b)
			for k in [l-0.31,l+width]:
				box(k,FOOT,-0.34,0.31,y-FOOT,0.42,"brick_red" if i<3 else grey)
				for s in 3:
					box(k+0.041*s,y+s*0.074,-0.32+0.041*s,0.31-0.082*s,0.074,0.38-0.082*s,"brick_red")
		var base_y := y-(2.54 if i<2 else 2.03)
		wall(x,b,FOOT,base_y,0,0.28,holes,"brick_tostado" if west and i<2 else "r"+str(0x85745e))
		wall(x,b,base_y,y,0,0.28,holes,"brick_red" if i<3 else grey)
		box(x,y,-0.29,b-x,0.056,0.32,0x8c644f if i<3 else 0x918679)
		if i==1 or i==2:
			for j in range(1,4):
				var mid := lerpf(x,b,j*0.25)
				if west:
					box(mid,base_y,0,0.13,y-base_y,0.012,0xb4967d)
				elif i==2:
					box(mid-1.33,y-0.38,0,2.66,0.13,0.023,0xd1b391)
	_finca_meter(7.13 if west else 9.38)
	var a: Vector2 = line[0] if west else line[1]
	var rear := Vector2(-485.36,-629.74) if west else Vector2(-474.5,-634.98)
	_yard_frame(rear if west else a,a-rear if west else rear-a)
	var distance := a.distance_to(rear)
	for j in 4:
		var x := j*distance/4
		var y := _ground(x,0,2.79 if west else 2.51).y
		box(x,FOOT,-0.28,distance/4,y-FOOT,0.28,"brick_red" if west else grey)
		box(x,y,-0.31,distance/4,0.06,0.34,0x98664d if west else 0x95816f)

# Drape the two irregular parcels against the same terrain triangles as the
# road. Neither the paving nor the weed exclusion stops short of the wall.
func _ugena_floor(poly: PackedVector2Array,key,lift: float) -> void:
	var vertices := PackedVector3Array()
	for p in poly:
		vertices.append(Vector3(p.x,0,p.y))
	var laid: Array = W._drape(vertices,Geometry2D.triangulate_polygon(poly),lift)
	var points: PackedVector3Array = laid[0]
	var origin := Vector3(o.x,base,o.y)
	_xf = Transform3D.IDENTITY
	for i in range(0,points.size(),3):
		tri(points[i]-origin,points[i+1]-origin,points[i+2]-origin,key,Vector3.UP)

func _ursula_blind(x: float,y: float,z: float,w: float,drop: float) -> void:
	box(x-0.085,y-0.07,z-0.22,w+0.17,1.51,0.28,0xf1e3cc)
	box(x,y,z+0.06,w,1.36,0.029,0x354450)
	for dx in [0,w*0.49,w-0.05]:
		box(x+dx,y,z+0.086,0.052,1.36,0.029,0x603829)
	box(x,y+1.36-drop,z+0.115,w,drop,0.047,0x79513d)
	for j in int(drop/0.1):
		box(x,y+1.34-j*0.1,z+0.162,w,0.016,0.014,0x583929)
	box(x-0.08,y-0.08,z+0.06,w+0.16,0.08,0.18,0xb88561)

func _ursula_courts() -> void:
	var axis := _ursula(1)-_ursula(0)
	var chalk := "r"+str(0xf6efdb)
	var sand := "r"+str(0xd79c50)
	for i in URSULA_LOTS.size():
		var lot: Array = URSULA_LOTS[i]
		var start: float = lot[0]
		var end: float = URSULA_LOTS[i+1][0] if i+1<URSULA_LOTS.size() else 66.8
		var w := (end-start)*1.025
		var depth: float = lot[1]
		_yard_frame(_ursula(start),axis)
		var y := _ground(w*0.5,0,0).y
		var wall_y := y+2.56+0.055*(i%3)
		var colour := sand if start>=53 else chalk
		box(0,FOOT,-0.28,w,wall_y-FOOT,0.28,colour)
		box(0,y,-0.011,w,0.23,0.028,0xbc8a58 if start>=53 else 0xc3b8a5)
		box(0,wall_y,-0.32,w,0.094,0.38,0x9a5c3f)
		box(0,wall_y+0.092,-0.33,w,0.048,0.4,0xc17a53)
		box(-0.104,FOOT,-depth-0.12,0.208,wall_y-FOOT-0.13,depth-0.16,chalk)
		box(-0.137,wall_y-0.13,-depth,0.274,0.093,depth-0.28,0xb07452)
		# Rear bays line up with the existing returns. Only add the joinery
		# and the short projecting timbers. Leave the street elevations alone.
		var left: float = (lot[2]-start)*1.025
		var width: float = (lot[3]-lot[2])*1.025
		var back: float = -lot[4]+0.092
		var sill := _ground(left+width*0.5,back,4.07).y
		_ursula_blind(left+0.51,sill,back,1.46,[1.34,0.44,0.88,1.22][i%4])
		_ursula_blind(left+width-1.6,sill,back,1.13,[0.37,1.18,1.34][i%3])
		box(left+0.15,y-0.1,back,0.088,sill+2.11-y,0.096,0x67493c)
		box(left+0.05,sill+1.91,back-0.25,width-0.1,0.16,0.51,0x69402d)
		if i%2==0:
			box(left+0.34,y,back-0.19,1.04,2.38,0.26,0x67463b)
			_ursula_blind(left+2.13,y+1.08,back,1.39,0.68)
		if i in [0,2,3,5,8,10,12]:
			var cover := w*(0.62 if i%2 else 0.81)
			var roof_y := y+2.71
			var edge := -2.72 if i%2 else -3.76
			_tile_plane(PackedVector3Array([Vector3(0.13,roof_y,-0.21),Vector3(cover,roof_y,-0.21),
				Vector3(cover,roof_y+0.41,edge),Vector3(0.13,roof_y+0.41,edge)]),false,
				"uralita" if i%3 else "tiles")
			box(0.14,roof_y-0.12,-0.33,cover-0.14,0.12,0.13,0x76513b)
			for x in [0.19,cover-0.14]:
				box(x,FOOT,-0.52,0.12,roof_y-FOOT,0.12,0x75513c)
		else:
			var trellis := minf(3.21,depth-0.68)
			box(0.49,y+2.12,-trellis,w-0.98,0.026,0.029,0x4d483e)
			for j in 4:
				box(0.73+j*1.21,y+1.41-j%2*0.37,-trellis-0.018,0.88,0.72+j%2*0.37,0.049,
					[0xe9e5d7,0x627f94,0xede0c7,0xc89974][(j+i)%4])
		if i in [1,4,6,9,11]:
			var centre := Vector3(w-1.43,y+2.26,-1.69)
			box(w-1.56,y,-1.82,0.26,2.49,0.26,0x5e472d)
			_ugena_ivy(centre,Vector3(1.37,1.6,1.28),0x526c2b)
			_ugena_ivy(centre+Vector3(-0.43,0.44,0.39),Vector3(1.13,1.16,0.93),0x75943e)
	_xf = Transform3D.IDENTITY

# Irregular, rounded lobes instead of stacked diamonds. All the leaves
# use the same few colours as the other static details of the block.
func _ugena_ivy(c: Vector3,r: Vector3,colour: int) -> void:
	var last := PackedVector3Array()
	for j in 4:
		var row := PackedVector3Array()
		for i in 7:
			var a := Vector2.from_angle((i+0.29*j)*TAU/7)
			var scale_r := (0.54 if j==0 or j==3 else 1.0)*(1.0+0.11*sin(c.x*2+i*4.12+j))
			row.append(c+r*Vector3(a.x*scale_r,(j-1.5)*0.58+0.08*cos(4*i+j),a.y*scale_r))
		for i in 7:
			var k := (i+1)%7
			if j>0:
				var n := ((last[i]+last[k]+row[k]+row[i])*0.25-c).normalized()
				quad(last[i],last[k],row[k],row[i],colour,n)
			if j==0 or j==3:
				var up := Vector3.UP if j==3 else Vector3.DOWN
				tri(row[i],row[k],c+up*r.y,colour,up)
		last = row

func _ugena_shade() -> void:
	var axis := _ursula(1)-_ursula(0)
	for i in UG_BAYS.size():
		var span: Array = UG_BAYS[i]
		var a := _ursula(span[0])
		_yard_frame(a,axis)
		var w := a.distance_to(_ursula(span[1]))
		var y := _ground(w*0.5,1.8,2.74).y
		box(-0.23,y-0.19,3.21,w+0.46,0.2,0.21,0x593824)
		box(-0.17,y-0.16,0,w+0.34,0.2,0.18,0x593824)
		for j in 11:
			box(j*w/10-0.058,y,0,0.116,0.13,3.75,0x81532f)
		for x in [0.0,w]:
			var col := BoxShape3D.new()
			col.size = Vector3(0.64,3.06,0.64)
			var foot := _ursula(span[0] if x==0 else span[1],-3.32)
			W._shape(col,MapData.at(foot,1.33))
			box(x-0.16,FOOT,3.16,0.32,y-FOOT,0.32,"brick_tostado")
			for j in 5:
				_ugena_ivy(Vector3(x+0.07*cos(i+j),y-2.37+j*0.52,3.33),Vector3(0.47,0.62,0.49),
					0x384f24 if (i+j)%3 else 0x526a2b)
		for j in 6:
			var x := w*j/5
			for k in 2:
				_ugena_ivy(Vector3(x,y+0.22+0.097*cos(3*j+i),1.04+1.67*k),Vector3(1.07,0.54,1.21),
					[0x475f23,0x3e5b26,0x57742e][(j+k+i)%3])
			_ugena_ivy(Vector3(x,y-0.06,3.59),Vector3(0.91,0.48+0.14*sin(j+i),0.51),0x506d2c)
		var away := -axis.orthogonal()
		W.extra_props.append(["bench",_ursula((span[0]+span[1])*0.5,-0.73),atan2(away.x,away.y),0])

func _ugena_corner() -> void:
	var ochre := "r"+str(0xd79744)
	for i in UG_CORNER.size()-1:
		var a: Vector2 = UGENA_FRAME*UG_CORNER[i]
		var b: Vector2 = UGENA_FRAME*UG_CORNER[i+1]
		_yard_frame(a,b-a)
		var w := a.distance_to(b)
		var count := ceili(w/3.2)
		for j in count:
			var x := w*j/count
			var y := _ground(x+w/(2*count),0,1.04).y
			box(x-0.048,FOOT,-0.3,w/count+0.096,y-FOOT,0.3,ochre)
			box(x-0.044,y,-0.36,w/count+0.09,0.12,0.42,0xd4b383)
			_rail(x,w/count,-0.18,y+0.12,0.93,0x35312d)
			box(x-0.036,y+0.12,-0.196,0.072,1.04,0.073,0x36322e)
	# Side windows above the small walled garden on the bend.
	_yard_frame(_ursula(64.82,-14.74),_ursula(73,-14.74)-_ursula(64.82,-14.74))
	for x in [0.85,4.78]:
		_ursula_blind(x,19.43-base+4.04,0.14,1.69,0.88)
	_xf = Transform3D.IDENTITY
	W.extra_props.append(["bench",UGENA_FRAME*Vector2(62.21,-2.62),atan2(-UGENA_U.y,UGENA_U.x),0])

func _ugena_fence() -> void:
	for i in UG_FENCE.size():
		var segment: Array = UG_FENCE[i]
		var a := UGENA_FRAME*Vector2(segment[0],-segment[1])
		var b := UGENA_FRAME*Vector2(segment[2],-segment[3])
		var shape := ConvexPolygonShape3D.new()
		var ends := PackedVector3Array()
		for p in _finca_strip(a,b,0.12):
			for h in [-0.16,0.87]:
				ends.append(MapData.at(p,h))
		shape.points = ends
		W._shape(shape,Vector3.ZERO)
		_yard_frame(a,b-a)
		var n := roundi(a.distance_to(b)/4.0)
		var w := a.distance_to(b)/n
		for j in n:
			var x := w*j
			var y := _ground(x+w/2,0,0.049).y
			var paint: int = [0xc23730,0x2965a8,0x337044,0xe5ae41][(j+int(i==3)*3)%4]
			_rail(x,w,-0.08,y,0.74,paint)
			box(x,y-0.17,-0.1,0.067,1.03,0.09,paint)
			box(x-0.014,y+0.86,-0.11,0.096,0.058,0.11,paint)

func _ugena_fountain() -> void:
	var centre := UGENA_FRAME*UG_FOUNTAIN
	_yard_frame(centre,UGENA_U)
	var y := _ground(0,0,0).y
	_mag_ring(y,2.48,0.48,false)
	var drum := CylinderShape3D.new()
	drum.radius = 2.51
	drum.height = 0.71
	W._shape(drum,MapData.at(centre,0.125))
	for j in 16:
		var a := Vector2.from_angle(TAU*j/16)*2.35
		var b := Vector2.from_angle(TAU*(j+1)/16)*2.35
		tri(Vector3(0,y+0.42,0),Vector3(a.x,y+0.42,a.y),Vector3(b.x,y+0.42,b.y),0x579592,Vector3.UP)
		if j%2==0:
			box(a.x*0.88-0.055,y+0.41,a.y*0.88-0.055,0.11,0.125,0.11,0xb8b6a8)
	for j in 3:
		var h: float = [1.32,1.74,0.98][j]
		var col: int = [0xc4382a,0x265999,0x368344][j]
		var x := -0.43+j*0.36
		box(x,y+0.41,-0.085,0.17,h,0.17,col)
		box(x-0.011,y+0.39+h,-0.096,0.192,0.05,0.192,0xb3ada0)
		box(x-0.05,y+0.43,-0.135,0.27,0.16,0.27,0x3e4544)

func _ugena_garden() -> void:
	_ugena_floor(def.cleared,"grava",0.033)
	_ugena_floor(def.yards,"solado",0.044)
	_ugena_floor(def.corner,"cesped",0.048)
	# The road turns before the end of the garden. Join the return to the
	# existing footway on Úrsula rather than extending the straight kerb.
	_ugena_floor(UGENA_FRAME*PackedVector2Array([Vector2(75.16,0.95),Vector2(79.98,0.95),
		Vector2(77.73,-11.19),Vector2(76.27,-11.19),Vector2(74.73,-3.53)]),"solado",0.064)
	_yard_frame(UGENA_FRAME*Vector2(-30.71,0),UGENA_U)
	_court_walk(108)
	# The tapering rear walk and the paved return round the corner.
	for pair in [[-30.71,1.38,16.0,1.38],[16.0,0.18,55,0.18],[55,2.09,77.24,2.09]]:
		var l: float = pair[0]
		var r: float = pair[2]
		_ugena_floor(UGENA_FRAME*PackedVector2Array([Vector2(l,0),Vector2(r,0),
			Vector2(r,-pair[3]),Vector2(l,-pair[1])]),"solado",0.053)
	_ugena_floor(UGENA_FRAME*PackedVector2Array([Vector2(32.0,0),Vector2(35.0,0),Vector2(35,-5.7),
		Vector2(33.9,-6.8),Vector2(32,-6.8)]),"solado",0.055)
	_ugena_floor(UGENA_FRAME*PackedVector2Array([Vector2(55,0),Vector2(59.61,0),
		Vector2(59.61,-3.53),Vector2(56.56,-5.78),Vector2(53.13,-21.12),Vector2(50.76,-20.56)]),"solado",0.057)
	_ursula_courts()
	_ugena_shade()
	_ugena_corner()
	_ugena_fence()
	_ugena_fountain()
	_yard_frame(UGENA_PARK,UGENA_U)
	for tree in UG_TREES:
		var x: float = tree[0]
		var z: float = -tree[1]
		var y := _ground(x,z,0.061).y
		if x<16 or x>55:
			for s in [-1,1]:
				box(x-0.64,y-0.11,z+s*0.6-0.04,1.28,0.154,0.08,0xb7ab99)
				box(x+s*0.6-0.04,y-0.11,z-0.56,0.08,0.154,1.12,0xb7ab99)
		# Scattered dry leaves break up the bare sand beneath the trees.
		for i in 23:
			var a := Vector2.from_angle(i*2.39+x)*(0.55+i*0.054)
			var p := _ground(x+a.x,z+a.y,0.072)
			if p.z<0:
				tri(p,p+Vector3(0.096,0,0.028),p+Vector3(0.043,0.008,0.091),
					[0xceaa61,0xb38449,0x98874d][i%3],Vector3.UP)
	for i in 3:
		var x := -20.55+i*0.71
		var y := _ground(x,-2.6,0).y
		_ugena_ivy(Vector3(x,y+0.86,-2.6),Vector3(0.79,1.05,0.85),0x57742e)
	_xf = Transform3D.IDENTITY
	for p in UG_LAMPS:
		MAG_POST.make(W,UGENA_FRAME*p)
	for p in [Vector2(6.6,-1.69),Vector2(14.03,-4.21),Vector2(52.14,-4.39)]:
		W.extra_props.append(["bin",UGENA_FRAME*p,0.0,0])

func _finca_ugena() -> void:
	_ugena_wall(UGENA_W,true)
	_ugena_wall(UGENA_E,false)
	_xf = Transform3D.IDENTITY
	# Taper the dirt surface to the yard. Sample terrain at each cross section.
	for i in 14:
		var a: Vector2 = UGENA_W[0].lerp(Vector2(-485.36,-629.74),i/14.0)
		var b: Vector2 = UGENA_E[1].lerp(Vector2(-477.7,-627),i/14.0)
		var c: Vector2 = UGENA_W[0].lerp(Vector2(-485.36,-629.74),(i+1)/14.0)
		var d: Vector2 = UGENA_E[1].lerp(Vector2(-477.7,-627),(i+1)/14.0)
		if i==0:
			a += Vector2(0.5,-1.23)
			b += Vector2(0.81,-1.06)
		quad(_ground(a.x-o.x,a.y-o.y,0.045),_ground(b.x-o.x,b.y-o.y,0.045),
			_ground(d.x-o.x,d.y-o.y,0.045),_ground(c.x-o.x,c.y-o.y,0.045),"grava",Vector3.UP)
	_ugena_garden()
	_xf = Transform3D.IDENTITY

# Oasis runs along local X. The other street is not quite perpendicular.
# Both garages back onto a small courtyard, below the recessed upper floor.
const OASIS_BRICK := "oasis_facing"

# Staggered courses of pale facing brick. One small repeating texture
# for both fronts, with no extra mesh per brick or changes to town materials.
func _oasis_brickwork() -> void:
	var tile := Image.create(256,256,false,Image.FORMAT_RGB8)
	tile.fill(Color("e0c3a3"))
	var palette := ["c98e69","d6ac88","c59176","ab7558","d8b28e","b88265","dfb89b","af755c"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 20718
	for j in 32:
		for i in 8:
			var x := 32*i+16*(j%2)
			var colour := Color(palette[rng.randi_range(0,7)])
			for left in [x,x-256] if x>225 else [x]:
				var r := Rect2i(left,j*8,31,7).intersection(Rect2i(0,0,256,256))
				tile.fill_rect(r,colour)
				tile.fill_rect(Rect2i(r.position.x,j*8+6,r.size.x,1),colour.darkened(0.11))
	tile.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(tile)
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE/2.54
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[OASIS_BRICK] = material
	_tools[OASIS_BRICK] = Acc.new()

const OASIS_WOOD := 0x915631

func _oasis_lintel(x: float,w: float,y: float,lights: bool) -> void:
	for i in 29:
		var t := (i+0.5)/29
		var h := 0.19*pow(2*t-1,4)
		box(x+i*w/29,y-h,-0.13,w/29,0.28+h,0.161,0xc08659 if i%2 else 0x98603f)
	if lights:
		for i in 4:
			box(x+0.34+i*0.86,y-0.53,-0.13,0.61,0.32,0.029,0x513a2f)
			box(x+0.39+i*0.86,y-0.49,-0.101,0.51,0.24,0.023,0x384551)

func _oasis_lid(x: float,w: float,z: float,d: float,y: float,mat: String) -> void:
	var a := Vector3(x,y,z)
	var b := Vector3(x+w,y,z)
	var c := Vector3(x+w,y,z-d)
	var f := Vector3(x,y,z-d)
	var p := Vector3(x+w*0.5,y+0.91,z-1.86)
	var q := Vector3(x+w*0.5,y+0.91,z-d+1.86)
	for plane in [[a,b,p],[b,c,q,p],[c,f,q],[f,a,p,q]]:
		_tile_plane(PackedVector3Array(plane),false,mat)
	box(x,y-0.13,z-d,w,0.127,d,0x604336)

func _oasis_west() -> void:
	var w := _street_edge(OASIS[0],OASIS[1])
	var holes := [Rect2(0.94,FOOT,4.36,2.38-FOOT),Rect2(7.36,FOOT,4.25,2.45-FOOT)]
	wall(0,6.27,FOOT,3.06,0,0.3,holes,"r"+str(0xf6efe1))
	wall(6.27,12.37,FOOT,2.91,0,0.3,holes,OASIS_BRICK)
	wall(6.27,w,FOOT,0.87,0.015,0.32,holes,"slab")
	box(12.37,0.87,-0.3,w-12.37,1.56,0.3,OASIS_BRICK)
	box(12.37,2.43,-0.34,w-12.37,0.069,0.38,0x8e573d)
	_finca_door(0.94,4.36,2.38,0x664230,false,true)
	_finca_door(7.36,4.25,2.45,OASIS_WOOD,true,true)
	_oasis_lintel(7.36,4.25,2.45,false)
	for x in [0,6.27,12.1]:
		box(x,FOOT,-7.03,0.27,2.94-FOOT,6.73,OASIS_BRICK)
	box(0,FOOT,-7.04,12.37,2.92-FOOT,0.26,"r"+str(0xf0e3c9))
	_oasis_lid(0,6.31,0.37,7.56,3.21,"tiles")
	_oasis_lid(6.31,6.35,0.35,7.52,3.04,"chapa_5b5b5c")
	for i in range(24):
		box(0.18+i*0.51,2.97 if i<12 else 2.8,0,0.09,0.13,0.33,0x5c3a28)
	box(9.54,3.64,-3.72,0.41,0.65,0.42,0xeae3cf)
	box(9.48,4.3,-3.78,0.53,0.09,0.54,0x473d35)

func _finca_oasis() -> void:
	_oasis_brickwork()
	_oasis_west()
	var w := _street_edge(OASIS[1],OASIS[2])
	var openings := [Rect2(18.86,FOOT,1.18,2.39-FOOT),Rect2(21.33,FOOT,3.88,2.58-FOOT)]
	wall(0,26.24,FOOT,0.88,0.014,0.32,openings,"slab")
	wall(0,26.24,0.88,2.48,0,0.3,openings,OASIS_BRICK)
	box(0,2.48,-0.34,18.42,0.074,0.38,0x94613c)
	_finca_meter(13.78)
	_finca_door(18.86,1.18,2.39,0x804527,false,true)
	_finca_door(21.33,3.88,2.58,OASIS_WOOD,false,true)
	_oasis_lintel(21.33,3.88,2.58,true)
	wall(18.42,26.24,2.48,3.1,0,0.3,openings,OASIS_BRICK)
	for x in [18.42,25.94]:
		box(x,FOOT,-6.32,0.3,3.08-FOOT,6.02,OASIS_BRICK)
	box(18.42,3.08,-6.32,7.82,0.19,6.68,0x70442f)
	for x in [18.42,25.94]:
		box(x,3.27,-6.32,0.3,1.29,6.42,OASIS_BRICK)
	box(18.42,3.27,0.1,7.82,1.29,0.26,OASIS_BRICK)
	box(18.39,4.56,0.07,7.88,0.072,0.32,0x81523a)
	box(18.72,3.27,-6.33,7.22,0.036,6.42,"solado")
	for j in 17:
		box(18.51+0.46*j,2.98,0,0.085,0.12,0.34,0x503323)
	# At the junction with the terraces the last bay steps back.
	box(26.24,FOOT,-0.26,w-26.24,0.46-FOOT,0.26,"slab")
	_rail(26.24,w-26.24,-0.14,0.46,0.72,0x49332b)
	box(26.24,FOOT,-5.62,w-26.24,1.73-FOOT,0.29,OASIS_BRICK)
	box(26.24,FOOT,-5.33,0.22,1.19-FOOT,5.34,"slab")
	box(26.46,FOOT,-1.85,1.94,1.53-FOOT,0.63,"slab")
	box(26.4,1.53,-1.91,2.06,0.09,0.75,0xf1dfc8)
	for i in 2:
		box(26.58+i*0.92,0.41,-1.22,0.79,0.97,0.045,0xbdbaae)
		box(26.68+i*0.92,1.05,-1.17,0.21,0.21,0.025,0x404552)
	box(w-0.26,FOOT,-5.36,0.26,1.32-FOOT,5.36,OASIS_BRICK)
	# Offset rooms with brown roller blinds, a stepped gable and rear roof.
	var bays := [Rect2(12.04,4.09,1.72,1.59),Rect2(15.8,4.09,1.63,1.59),
		Rect2(19.01,3.31,1.65,2.35),Rect2(22.19,4.09,1.36,1.59)]
	wall(10.43,24.03,FOOT,6.41,-6.32,0.31,bays,OASIS_BRICK)
	for r in bays:
		window(r.position.x,r.position.y,r.size.x,r.size.y,-6.32,1,0x623720,0x975943)
	box(10.43,FOOT,-17.29,0.27,6.41-FOOT,10.66,"r"+str(0xe4c6a9))
	box(23.74,FOOT,-17.29,0.29,6.41-FOOT,10.66,OASIS_BRICK)
	box(10.7,FOOT,-17.29,13.04,6.41-FOOT,0.27,OASIS_BRICK)
	_oasis_lid(10.27,14.01,-5.98,11.51,6.52,"tiles")
	box(10.43,6.41,-6.63,8.05,1.15,0.31,OASIS_BRICK)
	box(10.43,6.41,-13.6,0.27,1.15,6.97,OASIS_BRICK)
	box(10.39,7.56,-6.66,8.14,0.068,0.37,0x785944)
	box(13.27,6.85,-13.16,0.81,1.23,0.83,OASIS_BRICK)
	box(13.17,8.08,-13.26,1.01,0.11,1.03,0x5f4b39)
	_xf = Transform3D.IDENTITY

# Travesía del Santo and Huertos. The galvanized gate and the blue one
# are on different streets and serve separate uncovered yards. The short
# corner cut keeps the kerb and the crossing clear.
const SANTO_EDGE := [Vector2(-227.42,-449.1),Vector2(-213.35,-441.36),
	Vector2(-199.11,-433.54),Vector2(-198.36,-433.86),Vector2(-195.27,-450.4),
	Vector2(-197.35,-450.86)]
const SANTO_REAR := [Vector2(-209.52,-453.7),Vector2(-218.44,-460.2),
	Vector2(-224.55,-462),Vector2(-226.23,-454.28)]
const SANTO_BLUE := 0x75a8ca
const SANTO_RUST := 0x864533

static func _santo_plan(result: Array) -> void:
	var west := PackedVector2Array([SANTO_EDGE[0],SANTO_EDGE[1]]+SANTO_REAR)
	var east := PackedVector2Array(SANTO_EDGE.slice(1)+[SANTO_REAR[0]])
	_register_plot(west)
	_register_plot(east)
	var p: Vector2 = SANTO_EDGE[1]
	result.append({"id":"santo_huertos","o":p,"u":Vector2.RIGHT,"len":32.35,"h":3.03,
		"base":MapData.height(p),"courts":[west,east],"cleared":PackedVector2Array(SANTO_EDGE+SANTO_REAR)})

func _santo_shutter(x: float,w: float,high: float,blue: bool) -> void:
	var colour := 0x497eac if blue else 0xb5bfc2
	var shade := 0x305b83 if blue else 0x899498
	var light := 0x6799ba if blue else 0xd5dbd9
	var frame := SANTO_RUST if blue else SANTO_BLUE
	var n := ceili(w/(0.091 if blue else 0.075))
	var pitch := w/n
	# Folded sheet, with alternating light and dark edges. A second skin
	# faces the yard and hides the bottom as the pavement rises.
	box(x,FOOT,-0.165,w,high-FOOT,0.071,colour)
	for i in n:
		var l := x+(i+0.14)*pitch
		box(l,FOOT,-0.096,pitch*0.36,high-FOOT,0.028,shade)
		box(l,FOOT,-0.066,pitch*0.22,high-FOOT,0.01,light)
	for j in [x-0.13,x+w]:
		box(j,FOOT,-0.23,0.13,high-FOOT+(0.42 if blue else 0.03),0.265,frame)
		box(j-0.01,high+(0.42 if blue else 0.03),-0.24,0.15,0.033,0.285,frame)
	box(x,high-0.05,-0.187,w,0.05,0.15,shade)
	if blue:
		for i in 25:
			var px := x+(i+0.5)*w/25
			box(px,high,-0.102,0.022,0.16,0.025,0x42322c)
			box(px-0.008,high+0.16,-0.11,0.038,0.045,0.041,0x42322c)
		for j in [0.41,1.96]:
			box(x+0.03,high-j,-0.214,w-0.06,0.058,0.053,0x365677)
	else:
		var handle := x+w-1.42
		var sill := _ground(handle,0,0.055).y
		var lintel := sill+2.06
		box(x+w*0.46,FOOT,-0.08,0.067,high-FOOT,0.052,0xb6b8b2)
		for px in [handle-0.077,handle+0.91]:
			box(px,FOOT,-0.054,0.051,lintel-FOOT,0.05,SANTO_BLUE)
		box(handle-0.077,lintel,-0.054,1.038,0.049,0.05,SANTO_BLUE)
		box(handle-0.251,sill+0.57,-0.036,0.043,1.11,0.079,SANTO_BLUE)
		box(handle,sill+0.94,-0.053,0.059,0.164,0.064,0x494848)
		box(handle,sill+1.05,0.011,0.16,0.029,0.057,0x656056)
		for px in [x+0.14,x+0.53]:
			var a := _ground(px,0.22,0.058)
			quad(a,_ground(px+0.28,0.22,0.058),_ground(px+0.28,0.53,0.058),
				_ground(px,0.53,0.058),0x56514c,Vector3.UP)

func _santo_panels() -> void:
	var w := _street_edge(SANTO_EDGE[0],SANTO_EDGE[1])
	var chalk := "r"+str(0xe4d5ba)
	# The old limewashed end meets the existing store below its windows.
	box(0,FOOT,-0.31,4.36,2.52-FOOT,0.31,"r"+str(0xe3cfb2))
	box(0,2.52,-0.33,4.36,0.085,0.35,0xa48a67)
	for i in 12:
		var x := 0.15+0.34*i
		var h := 0.17+0.23*absf(sin(i*1.9))
		box(x,FOOT,0,0.35,h-FOOT,0.012,0xb49b7a)
		if i%4==0:
			box(x,0.26,0.012,0.25,0.096,0.015,0xb47c55)
	var gate := w-5.22
	var span := (gate-4.36)*0.5
	for i in 2:
		var x := 4.36+i*span
		box(x,FOOT,-0.245,span,1.78-FOOT,0.245,chalk)
		box(x,1.78,-0.23,span,0.024,0.2,0x928572)
		box(x,1.804,-0.245,span,1.173,0.245,chalk)
		box(x-0.042,FOOT,-0.29,0.102,3.01-FOOT,0.324,SANTO_BLUE)
		box(x,2.977,-0.26,span,0.045,0.278,0xb8ac95)
	_santo_shutter(gate,w-gate-0.13,3.02,false)

func _santo_bricks(x: float,w: float,h: float,panels: int) -> void:
	# Leave occasional perforations and broken courses at the top edge.
	var span := w/panels
	for i in panels:
		var l := x+i*span
		var y := _ground(l+span*0.5,0,h).y
		box(l,FOOT,-0.214,span,y-FOOT,0.214,"santo_clay")
		box(l-0.031,FOOT,-0.244,0.069,y-FOOT+0.07,0.286,SANTO_RUST)
		for j in 3:
			var px := l+0.23+j*0.29
			box(px,y,-0.198,0.282,0.103,0.18,0xb96647)
			for k in 3:
				box(px+0.022+0.087*k,y+0.103,-0.166,0.061,0.005,0.106,0x6a392a)
		box(l+span-0.54,y-0.21,0,0.23,0.067,0.009,0xb4583d)

func _santo_clay() -> void:
	# Running bond shared by the two unfinished brick facades.
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	img.fill(Color("c3a78a"))
	var palette := ["ae5034","b55438","b96844","ae5034","c16542","bf5f3d"]
	for row in 16:
		for j in 8:
			var l := j*32+(row%2)*16
			var col := Color(palette[(j*7+row*5+row*j)%6])
			for px in [l,l-256] if l>225 else [l]:
				var brick := Rect2i(px,row*16,31,15).intersection(Rect2i(0,0,256,256))
				img.fill_rect(brick,col)
				img.fill_rect(Rect2i(brick.position.x,row*16+14,brick.size.x,1),col.darkened(0.18))
	img.generate_mipmaps()
	var masonry := StandardMaterial3D.new()
	masonry.albedo_texture = ImageTexture.create_from_image(img)
	masonry.uv1_triplanar = true
	masonry.uv1_world_triplanar = true
	masonry.uv1_scale = Vector3.ONE/2.26
	masonry.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats["santo_clay"] = masonry
	_tools["santo_clay"] = Acc.new()

func _santo_huertos() -> void:
	_santo_clay()
	_ugena_floor(def.courts[0],"grava",0.029)
	_santo_panels()
	var w := _street_edge(SANTO_EDGE[1],SANTO_EDGE[2])
	_santo_bricks(0,w,2.1,5)
	w = _street_edge(SANTO_EDGE[2],SANTO_EDGE[3])
	box(-0.027,FOOT,-0.221,w+0.054,2.15-FOOT,0.221,"santo_clay")
	for x in [0,w-0.045]:
		box(x,FOOT,-0.24,0.066,2.29-FOOT,0.28,SANTO_RUST)
	w = _street_edge(SANTO_EDGE[3],SANTO_EDGE[4])
	var gate := w-5.86
	_santo_bricks(0,gate,2.16,3)
	_santo_shutter(gate,3.72,_ground(gate+1.86,0,2.23).y,true)
	_santo_bricks(gate+3.72,w-gate-3.72,2.12,1)
	# The ground rises by over a metre from the bend to the white house.
	_yard_frame(SANTO_EDGE[4],SANTO_EDGE[5]-SANTO_EDGE[4])
	box(0,FOOT,-0.23,SANTO_EDGE[4].distance_to(SANTO_EDGE[5])+0.046,3.39-FOOT,0.23,"santo_clay")
	# Common boundary runs from the blue jamb to the existing party wall.
	_yard_frame(SANTO_EDGE[1],SANTO_REAR[0]-SANTO_EDGE[1])
	w = SANTO_EDGE[1].distance_to(SANTO_REAR[0])
	for j in 3:
		var x := j*w/3.0
		var y := _ground(x+w/6,0,2.24).y
		box(x,FOOT,-0.24,w/3,y-FOOT,0.24,"santo_clay")
		box(x,y,-0.25,w/3,0.05,0.26,0xb36748)
	_yard_frame(SANTO_REAR[0],SANTO_REAR[1]-SANTO_REAR[0])
	w = SANTO_REAR[0].distance_to(SANTO_REAR[1])
	box(0,FOOT,-0.23,w,3.24-FOOT,0.23,"r"+str(0xdac6a7))
	_xf = Transform3D.IDENTITY

# Calle del Arroyuelo Medio. The front follows the two road tangents
# and narrows after Huertos. The back steps around the existing houses.
const AR_EDGE := [Vector2(-259,-421.68),Vector2(-252,-414),Vector2(-226,-388),
	Vector2(-209.6,-371.54),Vector2(-207.03,-367.96),Vector2(-199.8,-354.8),
	Vector2(-194.25,-347.82),Vector2(-186.17,-334.85)]
const AR_BACK := [Vector2(-268.94,-386.98),Vector2(-257,-360.8),Vector2(-232,-342),
	Vector2(-196,-322.95)]
const AR_SIDE := [Vector2(-274.36,-413.43),Vector2(-269.99,-422.72),
	Vector2(-275.14,-425.14),Vector2(-272.55,-430.27),Vector2(-261.83,-419.04)]
const AR_WALK := Vector2(-269.42,-432.64)
const AR_VERGE := [
	[0,2.1,1.12],[0,9.1,1.03],[1,1.4,1.17],[1,8.52,1.04],[2,5.6,0.87],
	[2,14.4,1.03],[2,28.8,0.87],[3,1.9,1.01],[3,10.4,0.8],[3,20.8,1.14],
	[5,13.85,1.08]]
const AR_GATE := 4.65

const Esquinas := preload("res://scripts/esquinas_pendientes.gd")

const Cerradas := preload("res://scripts/esquinas_cerradas.gd")

func _arroyuelo_bajo_19() -> void:
	Cerradas.new().build_corner(self)

func _clavel_82() -> void:
	Cerradas.new().build_corner(self)

func _monjas_porche() -> void:
	Esquinas.new().draw(self)

func _juan_cocheras() -> void:
	Esquinas.new().draw(self)

func _lindero_consuegra() -> void:
	Esquinas.new().draw(self)

func _patio_florido() -> void:
	Esquinas.new().draw(self)

func _lepanto_paz() -> void:
	Esquinas.new().draw(self)

func _tapia_cristo() -> void:
	Esquinas.new().draw(self)

const DonPedro := preload("res://scripts/don_pedro.gd")

func _don_pedro() -> void:
	DonPedro.new().draw(self)

const VistaAlegre := preload("res://scripts/vista_alegre.gd")

func _vista_alegre() -> void:
	VistaAlegre.draw(self)

const Oliva := preload("res://scripts/arroyuelo_oliva.gd")

func _arroyuelo_oliva() -> void:
	Oliva.draw(self)

const Ruisenor := preload("res://scripts/ruisenor.gd")

func _ruisenor() -> void:
	Ruisenor.new().draw(self)

const ReyesNueva := preload("res://scripts/reyes_nueva.gd")

func _reyes_nueva() -> void:
	ReyesNueva.new().draw(self)

const Oasis := preload("res://scripts/oasis_deportes.gd")

func _pistas_oasis() -> void:
	Oasis.new().draw(self)

const Entradas := preload("res://scripts/entradas_norte.gd")
const Turleque := preload("res://scripts/turleque.gd")

static func _turleque_plan(result: Array) -> void:
	var road := Turleque.plan()
	if road.is_empty():
		return
	for section in road.walls:
		_register_plot(_finca_strip(section[0],section[1],0.26))
	result.append(road)

func _turleque_wall(row: Array) -> void:
	var start: Vector2 = row[0]
	var end: Vector2 = row[1]
	var w := start.distance_to(end)
	_yard_frame(start,end-start)
	var stucco: bool = row[3]=="ochre"
	var key := "r"+str(0xb19472) if stucco else "brick_red"
	var y := _ground(w*0.5,0,row[2]).y
	var gates := []
	if row.size()>4:
		for gate in row[4]:
			var x: float = gate[0]
			var d: float = gate[1]
			var h := _ground(x+d*0.5,0,gate[3]).y
			gates.append(Rect2(x,FOOT,d,h-FOOT))
			_finca_door(x,d,h,gate[2],d>4.0)
			for l in [x-0.218,x+d]:
				var cap := maxf(y,h)+0.116
				box(l,FOOT,-0.37,0.22,cap-FOOT,0.452,key)
				box(l-0.023,cap,-0.391,0.266,0.067,0.492,0xaa8464)
			box(x,h,-0.21,d,0.082,0.236,0x574338)
			if d>4.0:
				_finca_meter(x-0.72)
	wall(-0.034,w+0.034,FOOT,y,0.0,0.26,gates,key)
	wall(-0.045,w+0.045,y,y+0.091,0.045,0.363,gates,0xd3c0a3 if stucco else 0x864939)
	if not stucco:
		wall(0,w,y-0.212,y-0.081,0.014,0.03,gates,"brick_brown")
		if row.size()==4 and w>14:
			for i in 12:
				box(1.05+i*0.208,y-0.59,0,0.12,0.112,0.022,0x502e20)
			_arroyo_wear(0,w,0.25,0.018,0xa57452,11)

func _round_tree_bed(p: Vector2) -> void:
	_yard_frame(p,Vector2.RIGHT)
	for j in 12:
		var v := Vector2.from_angle(j*TAU/12)
		var u1 := Vector2.from_angle((j+1)*TAU/12)
		var a := _ground(v.x*0.59,v.y*0.59,0.095)
		var b := _ground(u1.x*0.59,u1.y*0.59,0.095)
		var c := _ground(u1.x*0.49,u1.y*0.49,0.095)
		var d := _ground(v.x*0.49,v.y*0.49,0.095)
		quad(a,b,c,d,0xb7a088,Vector3.UP)
		quad(a,b,b-Vector3.UP*0.125,a-Vector3.UP*0.125,0x947d65,Vector3(v.x,0,v.y))
		tri(_ground(0,0,0.041),c,d,0x785337,Vector3.UP)

# Thin pairs of wires tied to poles on the inside of the brickwork.
func _turleque_wires() -> void:
	var poles := []
	for i in [2,3,4,5,6,9,10]:
		var edge: Array = def.walls[i]
		var p: Vector2 = edge[0]+edge[0].direction_to(edge[1]).orthogonal()*0.13
		var h := 6.93+sin(i*0.8)*0.27
		_yard_frame(p,Vector2.RIGHT)
		var y := _ground(0,0,h).y
		box(-0.09,y-h, -0.09,0.18,h,0.18,0x928576)
		box(-0.16,y-0.42,-0.13,0.32,0.072,0.26,0x4e4a43)
		poles.append([p,y-0.22])
	for pair in [[0,1],[1,2],[2,3],[3,4],[4,5],[5,6]]:
		var a: Array = poles[pair[0]]
		var b: Array = poles[pair[1]]
		var span: Vector2 = b[0]-a[0]
		_yard_frame(a[0],span)
		for j in 2:
			var prev := Vector2(0,a[1]-j*0.16)
			for k in range(1,9):
				var t := k/8.0
				var next := Vector2(t*span.length(),lerpf(a[1],b[1],t)-j*0.16-(1.46+j*0.32)*t*(1-t))
				_bar(prev,next,0,0.033,0x302e2a)
				_bar(next,prev,0,0.033,0x302e2a)
				prev = next

func _turleque() -> void:
	var line: Curve2D = def.line
	for spec in [["tur_soil",0xb48e68],["tur_tracks",0xd3b28e],["tur_litter",0x916b47]]:
		_mats[spec[0]] = W._tmat(spec[1],"tierra",2.63)
		_tools[spec[0]] = Acc.new()
	# Cover only the generic pavement on the earth side. The east walk
	# stays paved up to the last houses, with a lowered lip at each gate.
	for run in [[80,184,-10.98],[184,233,-9.83],[241,307,-10.77],[307,342,-7.91]]:
		_ugena_floor(Turleque.strip(line,run[0],run[1],-4.47,run[2]),"tur_soil",-0.024)
	for run in [[83,171,8.48],[190,215,9.63],[231,244,8.32],[302,340,9.62]]:
		_ugena_floor(Turleque.strip(line,run[0],run[1],4.49,run[2]),"solado",0.018)
	_ugena_floor(Turleque.strip(line,245,302,4.49,8.47),"tur_soil",-0.024)
	for run in [[108.8,115.0],[149.5,158.4],[177.4,184],[294.6,305.8]]:
		_ugena_floor(Turleque.strip(line,run[0],run[1],-4.48,-10.89),"tur_tracks",0.002)
	# The unpaved lane opposite Ugena can be followed between the walls.
	_ugena_floor(PackedVector2Array([Turleque.at(line,184,-4.47),Turleque.at(line,192.85,-4.47),
		Turleque.at(line,192.85,-19),Turleque.at(line,191,-39),Turleque.at(line,186,-39)]),"tur_tracks",0.011)
	for row in def.walls:
		_turleque_wall(row)
	_turleque_wires()
	for t in def.grove:
		var p := Vector2(t[0],t[1])
		if t[2]==0 or MapData.road_edge_dist(p)<1.33:
			_round_tree_bed(p)
		else:
			_yard_frame(p,Vector2.RIGHT)
			for j in 10:
				var a := Vector2.from_angle(TAU*j/10)*(1.07+0.13*sin(j*4.4))
				var b := Vector2.from_angle(TAU*(j+1)/10)*(1.07+0.13*sin(((j+1)%10)*4.4))
				tri(_ground(0,0,0.004),_ground(a.x,a.y,0.004),_ground(b.x,b.y,0.004),"tur_litter",Vector3.UP)
	for run in [[83,91],[101.1,171.8],[190,214],[232,243],[303,340]]:
		for i in ceili((run[1]-run[0])/2.0):
			var s: float = run[0]+2*i
			var a := Turleque.at(line,s,4.54)
			var b := Turleque.at(line,minf(s+2,run[1]),4.54)
			_yard_frame(a,b-a)
			box(0,_ground(0,0,0.043).y-0.132,-0.06,a.distance_to(b),0.132,0.12,0xb6ab99)
	_xf = Transform3D.IDENTITY

static func _arroyuelo_plan(result: Array) -> void:
	var courts := [
		PackedVector2Array([AR_EDGE[0],AR_EDGE[1],AR_BACK[0]]+AR_SIDE),
		PackedVector2Array([AR_EDGE[1],AR_EDGE[2],AR_BACK[1],Vector2(-265,-368),
			Vector2(-268.4,-375.38),AR_BACK[0]]),
		PackedVector2Array([AR_EDGE[2],AR_EDGE[3],AR_EDGE[4],AR_BACK[2],
			Vector2(-245,-346.1),AR_BACK[1]]),
		PackedVector2Array(AR_EDGE.slice(4)+[Vector2(-193.84,-323.85),AR_BACK[3],
			Vector2(-207.5,-331.35),Vector2(-219.2,-338.92),AR_BACK[2]])]
	for yard in courts:
		_register_plot(yard)
	var grove := []
	for tree in AR_VERGE:
		var i: int = tree[0]
		var a: Vector2 = AR_WALK if i==0 else AR_EDGE[i-1]
		var axis := a.direction_to(AR_EDGE[i])
		var p: Vector2 = a+axis*tree[1]+axis.orthogonal()*2.67
		grove.append([p.x,p.y,0,tree[2],0.0])
	var p: Vector2 = AR_EDGE[2]
	var rim := PackedVector2Array([AR_WALK,Vector2(-267,-434.7),Vector2(-206.95,-374.1),
		Vector2(-203.39,-369.6),Vector2(-196.3,-356.8),Vector2(-192,-349.2),
		Vector2(-184.91,-335.4),AR_EDGE[7]])
	for i in range(3,-1,-1):
		rim.append_array(courts[i].slice([3,3,4,4][i]))
	result.append({"id":"arroyuelo_medio","o":p,"u":Vector2.RIGHT,"len":117.0,"h":3.0,
		"base":MapData.height(p),"courts":courts,"grove":grove,"cleared":rim})

# New concrete blocks, older ochre ones and the occasional replacement.
func _arroyo_blocks() -> void:
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	img.fill(Color("928675"))
	var palette := ["c6b495","cebd9e","c2b090","d2bf9e","c5b493","baa98f","cabcaa"]
	for row in 12:
		for j in 6:
			var col := Color(palette[(j*5+row*2+j*row)%7])
			var x := roundi((j+0.5*(row%2))*256/6.0)
			var y := roundi(row*256/12.0)
			for l in [x,x-256] if x>214 else [x]:
				var r := Rect2i(l,y,41,20).intersection(Rect2i(0,0,256,256))
				img.fill_rect(r,col)
				img.fill_rect(Rect2i(r.position.x,y+19,r.size.x,1),col.darkened(0.13))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE/2.63
	mat.roughness = 1.0
	_mats["arroyo_blocks"] = mat
	_tools["arroyo_blocks"] = Acc.new()

# Irregular lines of exposed earth and old lime, at a constant height
# over the local pavement even where the street drops a storey.
func _arroyo_wear(x: float,w: float,lip: float,depth: float,key,seed_n: int) -> void:
	var n := ceili(w/0.145)
	var a := _ground(x,depth,-0.05)
	var b := _ground(x,depth,lip*0.49)
	for i in n:
		var u1 := x+(i+1)*w/n
		var m := u1*1.27+seed_n
		var high := lip*(0.56+0.22*sin(m)+0.13*sin(3*m)+0.08*cos(13*m)+0.15*sin(0.7*m))
		var c := _ground(u1,depth,high)
		var d := _ground(u1,depth,-0.05)
		quad(a,d,c,b,key,Vector3.BACK)
		a = d
		b = c

func _arroyo_wall(x: float,end: float,h: float,key,old_tile := false) -> void:
	var count := ceili((end-x)/3.3)
	var step := (end-x)/count
	for i in count:
		var l := x+i*step
		var y := _ground(l+step*0.5,0,h).y
		box(l,FOOT,-0.32,step,y-FOOT,0.32,key)
		box(l-0.027,y,-0.37,step+0.054,0.083,0.435,0x966448 if old_tile else 0x857663)
		if old_tile:
			var n := ceili(step/0.22)
			for j in n:
				var k := l+j*step/n
				box(k,y+0.077,-0.38,step/n*0.63,0.061,0.485,0xb87b51 if j%4 else 0x9d5b3e)
				box(k+0.018,y+0.078,0.104,step/n*0.44,0.031,0.006,0x593a29)
		elif i>0 and i%3==0:
			box(l-0.085,FOOT,-0.36,0.17,y-FOOT,0.38,0xa6947f)
	_arroyo_wear(x,end-x,0.58,0.022,"r"+str(0xae8c68),int(h*10))
	_arroyo_wear(x,end-x,0.29,0.029,0x896445,int(x*17))

func _arroyo_gate(x: float,w: float,timber: bool) -> void:
	var h := _ground(x+w/2,0,2.64 if timber else 2.91).y
	var colour := 0x797751 if timber else 0x873f31
	var steel := 0x555542 if timber else 0x5d3129
	box(x,FOOT,-0.192,w,h-FOOT,0.14,steel)
	for i in 2:
		var l := x+i*w/2
		box(l+0.025,FOOT,-0.055,w/2-0.05,h-FOOT-0.045,0.052,colour)
		for j in 12:
			var dx := l+0.06+j*(w/2-0.11)/12
			if timber:
				# Herringbone boards on both leaves.
				var a := h-0.13-j*0.11
				var b := a-0.68
				if i==1:
					a -= 0.68
					b += 0.68
				quad(Vector3(l+0.04,a,0.005),Vector3(l+w/2-0.04,b,0.005),
					Vector3(l+w/2-0.04,b-0.097,0.005),Vector3(l+0.04,a-0.097,0.005),
					0x72654e if j%3 else 0x908065,Vector3.BACK)
			else:
				box(dx,FOOT,0,0.018,h-FOOT-0.05,0.019,0x753827)
				box(dx,h-0.16-0.04*(j%3),0.02,0.055,0.109,0.007,0x9e5941)
		for dy in [0.07,1.42,2.39]:
			box(l,h-dy,-0.025,w/2,0.05,0.081,steel)
	for j in [x-0.106,x+w/2-0.028,x+w]:
		box(j,FOOT,-0.24,0.105,h-FOOT+0.075,0.33,steel)
	box(x-0.12,h,-0.23,w+0.24,0.09,0.31,colour)
	box(x+w/2-0.24,h-1.6,0.11,0.39,0.074,0.04,0x3b342f)
	box(x+w/2-0.08,h-1.69,0.16,0.092,0.128,0.031,0xb19762)

func _arroyo_verge(x: float,end: float) -> void:
	var n := ceili(end-x)
	for j in n:
		var l := x+(end-x)*j/n
		var r := x+(end-x)*(j+1)/n
		quad(_ground(l,1.66,0.07),_ground(r,1.66,0.07),_ground(r,3.54,0.07),
			_ground(l,3.54,0.07),"arroyo_soil",Vector3.UP)
		for z in [1.56,3.54]:
			var y := _ground((l+r)*0.5,z,0.112).y
			box(l,y-0.18,z,r-l-0.012,0.18,0.12,0xb6a792)
	for u1 in range(2,int(end-x)-1,6):
		var pos := _ground(x+u1,2.24,0.47)
		var q := _xf*pos
		var place := spot(q.x,q.z)
		var free := true
		for tree in def.grove:
			if place.distance_to(Vector2(tree[0],tree[1]))<1.38:
				free = false
				break
		if not free:
			continue
		_ugena_ivy(pos,Vector3(0.53,0.5,0.45),0x637b39)
		_ugena_ivy(pos+Vector3(0.28,0.18,0.09),Vector3(0.42,0.54,0.48),0x809447)

func _arroyo_front() -> void:
	var earth := "r"+str(0xbc865f)
	var lime := "r"+str(0xe0d4bc)
	# End of Tembleque, between the two remaining buildings.
	var w := _street_edge(AR_SIDE[3],AR_SIDE[2])
	_arroyo_wall(0,1.28,2.78,earth,true)
	_arroyo_gate(1.28,3.2,true)
	_arroyo_wall(4.48,w,2.78,lime,true)
	_yard_frame(AR_EDGE[0],AR_WALK-AR_EDGE[0])
	_arroyo_verge(0.12,AR_WALK.distance_to(AR_EDGE[0])-0.7)
	for i in 7:
		w = _street_edge(AR_EDGE[i+1],AR_EDGE[i])
		match i:
			0:
				_arroyo_wall(0,2.45,2.83,"brick_red")
				_arroyo_gate(2.45,AR_GATE,false)
				_arroyo_wall(2.45+AR_GATE,w,2.77,earth,true)
				_arroyo_verge(0,2.12)
				_arroyo_verge(7.5,w)
				for k in 6:
					var l := 2.12+k*0.895
					quad(_ground(l,0,0.068),_ground(l+0.895,0,0.068),
						_ground(l+0.895,3.61,0.068),_ground(l,3.61,0.068),"grava",Vector3.UP)
			1:
				_arroyo_wall(0,19.5,2.56,"arroyo_blocks")
				_arroyo_wall(19.5,28.2,2.47,"r"+str(0xb9ab93))
				_arroyo_wall(28.2,w,2.86,"brick_red")
				_arroyo_verge(0,w)
			2,3,4,5,6:
				if i==2 or i==6:
					var stop := 5.2 if i==2 else 4.13
					_arroyo_wall(0,stop,2.68,"arroyo_blocks")
					_arroyo_wall(stop,w-3.42,2.65,lime)
					_arroyo_wear(stop,w-3.42-stop,1.39,0.033,earth,i+11)
					_arroyo_wear(stop,w-3.42-stop,0.59,0.039,0x966f4d,i+2)
					_arroyo_wall(w-3.42,w,2.65,"arroyo_blocks")
				else:
					_arroyo_wall(0,w,2.6,"arroyo_blocks")
				if i==2:
					_arroyo_verge(0,w)
				if i==4:
					_arroyo_verge(0,2.61)
					for j in 10:
						var x := 2.61+j
						quad(_ground(x,1.76,0.062),_ground(x+1,1.76,0.062),
							_ground(x+1,3.8,0.062),_ground(x,3.8,0.062),"grava",Vector3.UP)
	# Bridge each gap between the normals of two adjoining walks.
	for i in range(1,7):
		var p: Vector2 = AR_EDGE[i]
		var incoming: Vector2 = AR_EDGE[i-1].direction_to(p)
		var outgoing := p.direction_to(AR_EDGE[i+1])
		if incoming.cross(outgoing)<=0:
			continue
		var reach := MapData.road_edge_dist(p)-0.25
		_ugena_floor(PackedVector2Array([p,p+incoming.orthogonal()*reach-incoming*0.042,
			p+outgoing.orthogonal()*reach+outgoing*0.042]),"solado",0.054)

func _arroyo_divider(a: Vector2,b: Vector2) -> void:
	_yard_frame(a,b-a)
	var w := a.distance_to(b)
	var n := ceili(w/3.6)
	for i in n:
		var x := w*i/n
		var y := _ground(x+w*0.5/n,0,1.91).y
		box(x-0.04,FOOT,-0.125,w/n+0.08,y-FOOT,0.25,"r"+str(0xc0a480))
		box(x-0.05,y,-0.152,w/n+0.1,0.083,0.304,0x8c6347)

func _arroyo_fruit(p: Vector2,s: float) -> void:
	_yard_frame(p,Vector2.RIGHT)
	var y := _ground(0,0,0).y
	box(-0.104,y-0.13,-0.104,0.208,s*2.15,0.208,0x76513a)
	_ugena_ivy(Vector3(0,y+s*2.39,0),Vector3(1.65,1.28,1.61)*s,0x596c39)
	_ugena_ivy(Vector3(0.48,y+s*2.97,0.35),Vector3(1.09,0.97,1.14)*s,0x83964e)

func _arroyo_orchards() -> void:
	for i in 4:
		_ugena_floor(def.courts[i],"arroyo_fallow" if i%2 else "arroyo_soil",0.028)
	for i in 3:
		_arroyo_divider(AR_EDGE[[1,2,4][i]],AR_BACK[i])
	var rear := [AR_SIDE[0],AR_BACK[0],Vector2(-268.4,-375.38),Vector2(-265,-368),
			AR_BACK[1],Vector2(-245,-346.1),AR_BACK[2],Vector2(-219.2,-338.92),
			Vector2(-207.5,-331.35),AR_BACK[3],Vector2(-193.84,-323.85)]
	for i in rear.size()-1:
		_arroyo_divider(rear[i],rear[i+1])
	# Tin shed along the first wall, beside the planted end of the plot.
	_yard_frame(Vector2(-260.5,-394),Vector2(0.55,-0.835))
	var y := _ground(0,0,2.86).y
	box(-5.4,FOOT,-1.89,10.8,y-FOOT,3.78,"r"+str(0xccb187))
	box(-5.69,y,-2.14,11.38,0.16,4.28,0x929e9d)
	for j in 32:
		box(-5.62+j*0.355,y+0.16,-2.14,0.048,0.051,4.28,0xb2bcb6)
	box(-2.2,FOOT,1.89,3.52,y-FOOT-0.15,0.034,0x52645a)
	# A round irrigation tank, below the fruit trees.
	_yard_frame(Vector2(-247.65,-356.9),Vector2.RIGHT)
	var water := _ground(0,0,0.77)
	for i in 24:
		var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/24)
		var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/24)
		var low := Vector3(0,water.y-1.6,0)
		var rim := water+Vector3.UP*0.28
		quad(low+a*2.66,low+b*2.66,rim+b*2.66,rim+a*2.66,0xb0a18a,a+b)
		quad(rim+a*2.66,rim+b*2.66,rim+b*2.39,rim+a*2.39,0xe2d6c1,Vector3.UP)
		quad(water+a*2.39,water+b*2.39,rim+b*2.39,rim+a*2.39,0x817968,-a-b)
		tri(water,water+a*2.39,water+b*2.39,0x467c72,Vector3.UP)
	for pair in [[-269,-404],[-265,-415],[-267,-410],[-260,-409],[-249,-379],
			[-243,-353],[-232,-350],[-238,-367],[-247,-374],[-222,-345],[-212,-339],
			[-216,-340],[-205,-334],[-208,-337],[-201,-331]]:
		_arroyo_fruit(Vector2(pair[0],pair[1]),0.9+0.18*cos(pair[0]))
	# Parallel furrows and young trees leave the middle open as in the orthophoto.
	for origin in [Vector2(-259,-382),Vector2(-235,-360),Vector2(-213,-353)]:
		for i in 3:
			var a: Vector2 = origin+Vector2(2.97,2.12)*i
			var b := a+Vector2(-5.25,7.36)
			_ugena_floor(_finca_strip(a,b,1.34),"arroyo_furrows",0.052)
			for j in 3:
				_arroyo_fruit(a.lerp(b,0.12+0.37*j)+Vector2(0.5,0.34),0.66+0.13*sin(i+j*3))

func _arroyuelo_medio() -> void:
	_arroyo_blocks()
	_mats["arroyo_soil"] = W._tmat(0xb09269,"earth",2.5)
	_mats["arroyo_fallow"] = W._tmat(0xb6aa76,"earth",3.3)
	_tools["arroyo_soil"] = Acc.new()
	_tools["arroyo_fallow"] = Acc.new()
	_mats["arroyo_furrows"] = W._tmat(0x997450,"earth",1.24)
	_tools["arroyo_furrows"] = Acc.new()
	_arroyo_orchards()
	_arroyo_front()
	_xf = Transform3D.IDENTITY

# Calle de los Cipreses, looking south. Four open courts in front of the
# existing sheds. The eastern one has two gates. Keep both the service lane
# beyond cip_49 and the western builder's yard accessible.
const CIP_EDGE := [Vector2(-692.83,-538.39),Vector2(-683.04,-537.26),
	Vector2(-673.52,-536.16),Vector2(-668.92,-535.63),Vector2(-632.929,-531.36)]
const CIP_REAR := [Vector2(-693.86,-529.58),Vector2(-684.1,-528.05),
	Vector2(-684.41,-525.55),Vector2(-674.91,-524.22),Vector2(-675.84,-518.26),
	Vector2(-671.96,-517.15),Vector2(-670.95,-516.97),Vector2(-667.59,-516.34),
	Vector2(-661.39,-514.78),Vector2(-649.23,-512.82),Vector2(-647.2,-523.79),
	Vector2(-634.18,-521.4),Vector2(-633.45,-527.28)]
const CIP_PILES := [
	# Start, setback, length, depth, layers. The first entry is the fence.
	[-39.0,5.25,16.0,0.22,0],[-35.9,6.45,7.3,1.9,4],[-34.0,9.25,6.1,1.54,3],
	[-25.8,6.9,5.7,1.8,3],[-14.6,8.35,6.75,1.65,4],[-12.4,11.3,5.56,1.75,2],
	[-4.7,17.2,6.38,1.32,3]]

static func _cip_point(s: float,t: float) -> Vector2:
	var axis := Vector2(123.1,14.2).normalized()
	return Vector2(-705.2,-545.1)+axis*s-axis.orthogonal()*t

static func _cipreses_plan(result: Array) -> void:
	var p := CIP_EDGE
	var r := CIP_REAR
	var courts := [
		PackedVector2Array([p[0],p[1],r[1],r[0]]),
		PackedVector2Array([p[1],p[2],r[3],r[2],r[1]]),
		PackedVector2Array([p[2],p[3],r[6],r[5],r[4],r[3]]),
		PackedVector2Array([p[3],p[4],r[12],r[11],r[10],r[9],r[8],r[7],r[6]])]
	for ring in courts:
		_register_plot(ring)
	var parts := []
	for row in CIP_PILES:
		var a := _cip_point(row[0],row[1])
		var b := _cip_point(row[0]+row[2],row[1])
		var ring := _finca_strip(a,b,-row[3])
		parts.append(ring)
		MapData.keep_walk_clear(ring)
	var clear := PackedVector2Array([_cip_point(-39.25,4.35),_cip_point(73.3,4.39),
		r[12],r[11],r[10],r[9],r[8],r[7],r[6],r[5],r[4],r[3],r[2],r[1],r[0],
		_cip_point(12.9,23.1),_cip_point(4.32,25.9),Vector2(-711.37,-512.19),
		Vector2(-724.01,-520.46),_cip_point(-39.25,14.24)])
	result.append({"id":"cipreses_patios","o":p[3],"u":Vector2.RIGHT,"len":p[0].distance_to(p[4]),
		"h":3.35,"base":MapData.height(p[3]),"courts":courts,"cleared":clear,"parts":parts})

# One small running bond. The dark holes on the cut ends of the hollow
# bricks are in the texture rather than thousands of individual meshes.
func _cip_brick() -> void:
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	img.fill(Color("cba38a"))
	var palette := ["c56a4c","bc6043","c37555","b86045","c66d4a","b8614b","c67351"]
	for i in 16:
		for j in 9:
			var x := 32*j-16*(i%2)
			var y := 16*i
			var colour := Color(palette[(i*5+j*3+i*j)%7])
			img.fill_rect(Rect2i(x,y,31,15),colour)
			img.fill_rect(Rect2i(x,y+14,31,1),colour.darkened(0.23))
			if (3*i+5*j)%4!=0:
				for k in 2:
					img.fill_rect(Rect2i(x+24+k*4,y+3,3,9),colour.darkened(0.24))
					img.fill_rect(Rect2i(x+24+k*4,y+3,2,7),colour.darkened(0.56))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE/1.94
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness = 1.0
	_mats["cip_clay"] = mat
	_tools["cip_clay"] = Acc.new()

func _cip_wall(x: float,end: float,h: float,plain := false) -> void:
	var n := ceili((end-x)/6.7)
	var w := (end-x)/n
	for i in n:
		var l := x+i*w
		var y := _ground(l+w*0.5,0,h).y
		box(l,FOOT,-0.23,w,y-FOOT,0.23,"brick_red" if plain else "cip_clay")
		box(l,y,-0.238,w,0.034,0.245,0x964f38)
		if plain:
			box(l,y+0.034,-0.261,w,0.048,0.31,0xb0836d)
		var a := _ground(l,0.007,0.17)
		var b := _ground(l+w,0.007,0.17)
		quad(a,b,b-Vector3.UP*0.29,a-Vector3.UP*0.29,0xa78371,Vector3.BACK)

func _cip_gate(x: float,w: float,style: String) -> void:
	var green := style=="green"
	var rust := style=="rust"
	var old := style=="iron"
	var h := _ground(x+w/2,0,2.93 if green else (2.84 if rust else 3.14)).y
	var col := 0x226438 if green else (0x858688 if old else (0xacaaa2 if rust else 0xadb6c0))
	var rim := 0x244936 if green else (0x705044 if rust else 0x727880)
	var seam := 0x3e7143 if green else (0x9299a1 if old else (0x92877d if rust else 0x939fa9))
	box(x,FOOT,-0.18,w,h-FOOT,0.113,col)
	box(x+w*0.5-0.017,FOOT,-0.068,0.034,h-FOOT,0.032,rim)
	if green:
		for i in 21:
			box(x+0.015+i*(w-0.055)/20,h,-0.129,0.033,0.465,0.043,0x285235)
		box(x,h+0.453,-0.153,w,0.044,0.091,rim)
		box(x+w/2-0.079,h+0.476,-0.17,0.158,0.076,0.115,rim)
	else:
		var count := ceili(w/0.084)
		for j in count:
			var px := x+(j+0.28)*w/count
			box(px,FOOT,-0.07,0.024,h-FOOT,0.023,seam)
			if rust and (j%3==0 or j>count-9):
				var high := 0.14+0.44*absf(sin(1.7*j))
				var foot := _ground(px,0,0).y
				box(px,foot,-0.046,0.018,high,0.006,0xa57551)
				if j%2==0:
					box(px,h-high,-0.046,0.014,high,0.006,0xa77b5c)
	for l in [x-0.083,x+w]:
		if green or rust:
			var c := "r"+str(0xb49f85) if green else "cip_clay"
			var a: float = x-0.35 if l<x else l
			var y := h+(0.6 if green else 0.34)
			box(a,FOOT,-0.34,0.35,y-FOOT,0.425,c)
			box(a-0.012,y,-0.351,0.375,0.05,0.45,0xa99278)
		else:
			box(l,FOOT,-0.235,0.083,h-FOOT+0.13,0.254,rim)
	box(x,h-0.049,-0.173,w,0.054,0.13,rim)
	# Inset pedestrian door. The near gate has its handle on the other side.
	var door := x+(0.34 if rust else w-1.42)
	var sill := _ground(door,0,0.08).y
	var trim := 0xc3c6c3 if old else rim
	for k in [door,door+0.936]:
		box(k,FOOT,-0.047,0.024,sill+2.03-FOOT,0.024,trim)
	box(door,sill+2.01,-0.049,0.96,0.027,0.03,trim)
	var knob := door+(0.86 if rust else 0.08)
	box(knob,sill+0.9,-0.032,0.048,0.131,0.048,0x393631)
	box(knob-(0.105 if rust else 0),sill+0.987,0.01,0.151,0.029,0.047,0x493d32)
	# Concrete crossing, with the pavement still continuous along the kerb.
	for i in 4:
		var l := x+w*i/4
		var r := x+w*(i+1)/4
		quad(_ground(l,0,0.062),_ground(r,0,0.062),_ground(r,1.35,0.062),
			_ground(l,1.35,0.062),"grava",Vector3.UP)

func _cip_meter(x: float) -> void:
	var y := _ground(x,0,0).y
	# Window filled later with larger clay blocks and a concrete lintel.
	box(x,y+1.12,0,1.27,1.18,0.031,0xbd8166)
	for i in 5:
		for j in 3:
			var l := x+0.016+j*0.418
			box(l,y+1.135+i*0.232,0.03,0.401,0.216,0.019,0xc17655 if (i+j)%3 else 0xbb704e)
	box(x-0.15,y+2.31,0,1.56,0.137,0.063,"r"+str(0xd0b79a))
	box(x+2.52,y+1.47,0,0.52,0.453,0.091,0xd4c7af)
	box(x+2.58,y+1.53,0.093,0.395,0.32,0.021,0x89857b)
	box(x+2.63,y+1.61,0.117,0.286,0.14,0.014,0x454947)
	box(x+2.68,y+1.63,0.131,0.18,0.07,0.012,0xb4bdac)
	box(x+2.88,y+1.92,0,0.03,1.034,0.052,0x48423e)
	box(x+2.74,y+2.78,0,0.282,0.26,0.103,0xb0a594)
	box(x+2.42,y+0.2,0,0.41,0.238,0.042,0x958d7e)
	box(x-1.83,FOOT,0,0.066,y+4.16-FOOT,0.075,0x848582)

func _cip_yards() -> void:
	var r := CIP_REAR
	for i in 4:
		_ugena_floor(def.courts[i],"grava" if i!=2 else "solado",0.033)
	for pair in [[CIP_EDGE[0],r[0]],[CIP_EDGE[1],r[1]],[CIP_EDGE[2],r[3]],
			[CIP_EDGE[3],r[6]],[r[4],r[5]],[r[7],r[8]],[r[11],r[12]]]:
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		_yard_frame(a,b-a)
		var count := ceili(a.distance_to(b)/5.1)
		var w := a.distance_to(b)/count
		for i in count:
			var y := _ground((i+0.5)*w,0,2.77).y
			box(i*w-0.017,FOOT,-0.133,w+0.034,y-FOOT,0.266,"brick_red")
			box(i*w-0.025,y,-0.153,w+0.05,0.067,0.306,0xad755a)
	# Low corrugated lean-to against the existing warehouse. Keep the
	# far side and the walk from the yellow house out of the new footprint.
	var front := _cip_point(47.0,19.5)
	var corner: Vector2 = r[9].lerp(r[10],0.54)
	_yard_frame(corner,front-corner)
	var w := front.distance_to(corner)
	var y := _ground(w/2,0,2.89).y
	box(w-0.18,FOOT,-5.58,0.18,y-FOOT,5.58,"brick_red")
	box(0,FOOT,-5.61,w,y-FOOT+0.3,0.26,"brick_red")
	for i in 4:
		box((w-0.103)*i/3,FOOT,-0.15,0.103,y-FOOT,0.15,0x684d3f)
	box(0,y-0.15,-0.13,w,0.16,0.15,0x724a37)
	quad(Vector3(-0.04,y,0.24),Vector3(w+0.16,y,0.24),
		Vector3(w+0.16,y+0.34,-5.72),Vector3(-0.04,y+0.34,-5.72),
		"uralita",Vector3.UP,[Vector2.ZERO,Vector2(w,0),Vector2(w,6),Vector2(0,6)])
	box(-0.04,y-0.045,0.215,w+0.2,0.064,0.056,0xb0afac)

# Only the two blank yard faces of the existing warehouses. Their
# footprints, eaves, entrances on San Blas and collisions stay untouched.
func _cip_loading_bay() -> void:
	for i in 2:
		var a := Vector2(-711.35,-512.12) if i==0 else Vector2(-724.21,-519.06)
		var b := Vector2(-724.02,-520.41) if i==0 else Vector2(-757.84,-542.15)
		_yard_frame(a,b-a)
		var eave := (26.61 if i==0 else 27.79)-base
		var length_m := a.distance_to(b) if i==0 else 31.7
		box(0,eave-0.18,-0.05,length_m,0.12,0.26,0x51483c)
		box(0,eave-0.06,0.07,length_m,0.067,0.19,0x786859)
		for x in ([1.04,11.3] if i==0 else [5.1,13.7,22.26]):
			var y := eave-(1.46 if i==0 else 1.98)
			var w := 1.15 if i==0 else 1.47
			box(x,y,0.01,w,0.68,0.052,0x3e3029)
			box(x+0.048,y+0.051,0.062,w-0.095,0.568,0.012,0x211c1a)
			box(x-0.056,y-0.05,0, w+0.112,0.074,0.14,0x89543c)
			for k in 4:
				box(x+w*(k+1)/5.0,y,0.074,0.024,0.654,0.021,0x43332a)
		if i!=0:
			continue
		var high := eave-0.96
		box(4.04,FOOT,0,4.38,eave-FOOT-0.21,0.077,0x241d19)
		for j in 2:
			var left := 4.12+j*2.13
			box(left,FOOT,0.077,2.095,high-FOOT,0.04,0x89382d if j==0 else 0x7d352b)
			for k in 12:
				var pos := left+0.107+k*0.169
				box(pos,FOOT,0.116,0.023,high-FOOT,0.025,0x642e29)
				if k%3==0:
					box(pos+0.027,high-0.51+0.12*sin(k+j),0.118,0.028,0.39,0.007,0x9d5035)
		for x in [4.02,8.35]:
			box(x,FOOT,0,0.088,eave-FOOT-0.14,0.165,0x4e3e32)
		for j in 8:
			box(4.38+j*0.49,high,0.08,0.036,0.74,0.024,0x604e3f)
		for y in [high,high+0.38,high+0.71]:
			box(4.04,y,0.092,4.38,0.054,0.065,0x544e48)
		box(7.21,FOOT,0.141,0.92,high-FOOT-0.78,0.029,0x703026)
		box(7.25,high-1.87,0.17,0.136,0.036,0.039,0x2d2623)

func _cip_depot() -> void:
	# Leave the mouth of the yard and the whole strip by the brick gable open.
	_cip_loading_bay()
	_ugena_floor(PackedVector2Array([_cip_point(-39,5.26),_cip_point(-1.5,5.26),
		_cip_point(3.47,22.6),Vector2(-711.37,-512.19),Vector2(-724.01,-520.46),
		_cip_point(-17.22,27.28),_cip_point(-39,15.72)]),"grava",0.032)
	_yard_materials()
	var faces := PackedVector3Array()
	for i in CIP_PILES.size():
		var ring: PackedVector2Array = def.parts[i]
		var row: Array = CIP_PILES[i]
		var w: float = row[2]
		var d: float = row[3]
		var layers: int = row[4]
		_yard_frame(ring[0],ring[1]-ring[0])
		var y := _ground(w/2,d/2,0.1).y
		var h := 1.96 if i==0 else layers*0.25
		if i==0:
			for j in 8:
				var a := _ground(j*2,0.11,0.44)
				var b := _ground((j+1)*2,0.11,0.44)
				box(j*2,FOOT,0,2,(a.y+b.y)*0.5-FOOT,0.22,"brick_red")
				_yard_net(a,b,1.58,0.172)
				box(j*2,FOOT,0.076,0.064,a.y+1.6-FOOT,0.064,0x777977)
				box(j*2,a.y+1.55,0.086,2,0.027,0.038,0x787777)
			box(w,FOOT,0.076,0.064,y+1.92-FOOT,0.064,0x777977)
		else:
			var n := roundi(d/0.32)
			var pitch := d/n
			for level in layers:
				var bottom := y+level*0.25
				for l in [0.79,w-0.99]:
					box(l,FOOT if level==0 else bottom-0.057,0,0.139,
						bottom-FOOT if level==0 else 0.057,d,0x8e6945)
				# Hollow-core concrete sections with narrow flanges at both ends.
				for k in n:
					var z := k*pitch
					var a := 0.056*sin(k+i*4+level)
					var col := 0xb9b6ad if (level+k+i)%3 else 0xa39e92
					box(a,bottom,z,w,0.049,pitch-0.016,col)
					box(a,bottom+0.049,z+pitch*0.3,w,0.096,pitch*0.37,0x938e84)
					box(a,bottom+0.145,z+0.023,w,0.048,pitch-0.062,col)
		# Only the fence and the actual stacks collide. No solid lot or
		# full-height walls across the loading area.
		var top_pts := PackedVector3Array()
		for q in ring:
			top_pts.append(MapData.at(q,2.02) if i==0 else Vector3(q.x,base+y+h-0.057,q.y))
		for j in 4:
			var a := top_pts[j]
			var b := top_pts[(j+1)%4]
			var drop := Vector3.UP*(h+0.5)
			faces.append_array(PackedVector3Array([a,b,a-drop,b,b-drop,a-drop]))
		faces.append_array(PackedVector3Array([top_pts[0],top_pts[1],top_pts[2],top_pts[0],top_pts[2],top_pts[3]]))
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	W._shape(shape,Vector3.ZERO)

func _cipreses_patios() -> void:
	_cip_brick()
	_cip_yards()
	_cip_depot()
	# The terrace slopes down to the east. Take each gate's own datum.
	for i in 4:
		_street_edge(CIP_EDGE[i+1],CIP_EDGE[i])
		match i:
			0:
				_cip_wall(0,5.7,3.04,true)
				_cip_meter(2.19)
				_cip_gate(5.7,4.07,"iron")
			1:
				_cip_wall(0,5.56,3.01)
				_cip_gate(5.56,3.94,"iron")
			2:
				_cip_gate(0.36,3.91,"green")
			3:
				_cip_wall(0,7.44,2.66)
				_cip_gate(7.44,3.79,"rust")
				_cip_wall(11.23,31.76,2.74)
				_cip_gate(31.76,4.18,"galvanized")
				_cip_wall(35.94,CIP_EDGE[4].distance_to(CIP_EDGE[3]),2.81)
	_xf = Transform3D.IDENTITY

# Travesía de las Viñas. The alley is missing in the road layer.
# The north side is continuous, from the corner house to the rear garage.
const TV_EDGE := [Vector2(-186.37,309.62),Vector2(-173.66,312.36),
	Vector2(-171.41,316.57),Vector2(-174.93,327.17),Vector2(-177.61,335.23)]
const TV_REAR := [Vector2(-190.61,322),Vector2(-193.34,329.83),Vector2(-186.8,332)]
const TV_LANE := [Vector2(-167.27,309.64),Vector2(-173.27,306.6),Vector2(-178.13,304.17),
	Vector2(-185.25,300.57),Vector2(-187.23,299.45),Vector2(-190.19,307.7)]


static func _tvinas_plan(result: Array) -> void:
	var p := TV_EDGE
	var r := TV_REAR
	var courts := [PackedVector2Array([p[0],p[1],p[2],p[3],r[0]]),
		PackedVector2Array([p[3],p[4],r[2],r[1],r[0]])]
	for ring in courts:
		_register_plot(ring)
	var join := Vector2(-166.23,309.78)
	var n := TV_LANE
	var links := [
		PackedVector2Array([n[2],n[1],Vector2(-171.761,299.64),Vector2(-175.321,297.86)]),
		PackedVector2Array([n[4],n[3],Vector2(-183.433,296.083),Vector2(-184.867,295.272)])]
	for ring in links:
		_register_plot(ring)
	var lane := PackedVector2Array(n+[p[0],p[1],p[2],Vector2(-168.77,317.44),join])
	var clear := PackedVector2Array([n[0],n[1],links[0][2],links[0][3],n[2],n[3],
		links[1][2],links[1][3],n[4],n[5],p[0],r[0],r[1],r[2],p[4],Vector2(-174.97,336.1),join])
	result.append({"id":"tvinas","o":p[2],"u":Vector2.RIGHT,"len":p[2].distance_to(p[4]),
		"h":3.4,"base":MapData.height(p[2]),"courts":courts,"lane":lane,"links":links,"cleared":clear})

func _tvinas_plaster(w: float) -> void:
	_arroyo_wall(-0.04,w+0.04,2.64,"r"+str(0xc0ad95),true)
	for f in [0.17,0.64,0.87]:
		var x: float = w*f
		var y := _ground(x,0,2.59).y
		var a := Vector2(x,y)
		for j in 6:
			var b := Vector2(x+0.07*sin(2.4*j+f),y-(j+1)*0.29)
			_bar(a,b,0.009,0.014,0x927c66)
			a = b

func _tvinas_wood(w: float) -> void:
	var stucco := "r"+str(0xc0ad95)
	var h := _ground(2.04,0,2.33).y
	box(-0.07,FOOT,-0.36,0.78,h-FOOT,0.36,stucco)
	box(3.43,FOOT,-0.36,w-3.36,h-FOOT,0.36,stucco)
	box(-0.07,h,-0.36,w+0.14,0.43,0.36,stucco)
	box(-0.09,h+0.43,-0.408,w+0.18,0.066,0.49,0x966d50)
	_arroyo_wear(0,0.71,0.42,0.016,0x9c7d60,6)
	_arroyo_wear(3.43,w-3.43,0.42,0.016,0x9c7d60,3)
	box(0.71,FOOT,-0.28,2.72,h-FOOT,0.127,0x391e18)
	for i in 16:
		var x := 0.71+i*0.17
		box(x+0.006,FOOT,-0.16,0.158,h-FOOT-0.032,0.053,[0x6a392a,0x734430,0x68392c][i%3])
		for dy in [0.26,1.14,1.99]:
			box(x+0.071,h-dy,-0.11,0.029,0.03,0.016,0x352624)
	for x in [0.72,2.04,3.37]:
		box(x,FOOT,-0.115,0.05,h-FOOT,0.04,0x4c271e)
	for x in [1.9,2.21]:
		box(x,h-1.42,-0.108,0.065,0.26,0.058,0x302525)
		box(x-0.03,h-1.29,-0.06,0.12,0.044,0.051,0x93724b)
	box(0.64,h,-0.36,2.86,0.069,0.385,0x76513f)
	box(0.94,h+0.14,0,0.226,0.146,0.023,0xfff8de)
	for i in 2:
		box(1.015+i*0.046,h+0.17,0.023,0.026,0.081,0.01,0x414758)

# Curved bracket and enamel shade on the corner, batched with the wall.
func _tvinas_lamp(x: float) -> void:
	var y := _ground(x,0,2.39).y
	box(x-0.047,y,-0.172,0.094,2.85,0.096,0x643a2b)
	for dy in [0.0,0.23]:
		box(x-0.1,y+dy,-0.18,0.2,0.063,0.222,0x443c35)
	var frame := _xf
	_xf *= Transform3D(Basis(Vector3.UP,-PI/2),Vector3(x,y,-0.13))
	var upright := _xf
	var a := Vector2(0,2.07)
	for b in [Vector2(0.31,2.31),Vector2(0.73,2.43),Vector2(1.53,2.45),Vector2(2.08,2.38)]:
		_xf = upright*Transform3D(Basis(Vector3.BACK,a.angle_to_point(b)),Vector3(a.x,a.y,0))
		box(-0.013,-0.032,-0.032,a.distance_to(b)+0.026,0.064,0.064,0x57534f)
		a = b
	_xf = upright
	box(1.96,2.26,-0.144,0.72,0.14,0.29,0x777b79)
	box(2.05,2.17,-0.113,0.53,0.09,0.228,0xedead9)
	_xf = frame

# Fit the roof and the side walls to the same tapering footprint as the
# collision. Keep the two existing garage doors on the public side.
func _tvinas_link(ring: PackedVector2Array, low: bool) -> void:
	_xf = Transform3D.IDENTITY
	var y := (-3.57 if low else -0.41)-base
	var stucco := "r"+str(0xc8bcaa if low else 0xf0e9dd)
	var roof := PackedVector3Array()
	for i in ring.size():
		var p := _local(ring[i])
		roof.append(Vector3(p.x,y+(0.76 if low and i>=2 else 0.0),p.y))
	for i in ring.size():
		_reveal(roof[(i+1)%ring.size()],roof[i],FOOT,stucco)
	_tile_plane(roof,false,"tiles" if low else "solado")
	_yard_frame(ring[0],ring[1]-ring[0])
	var w := ring[0].distance_to(ring[1])
	# Let the render overlap the few centimetres between the map outlines
	# and the visible corners of the adjoining houses.
	box(-0.063,FOOT,-0.17,w+0.126,y-FOOT,0.2,stucco)
	if low:
		box(-0.06,y-0.16,-0.17,w+0.12,0.15,0.31,0xcfa780)
		for j in 28:
			box(j*w/28,y-0.017,-0.03,w/38,0.059,0.24,0xad6d45 if j%3 else 0xc48050)
		_arroyo_wear(0,w,0.27,0.044,"r"+str(0xb9a892),3)
		var start := Vector2(0,_ground(-4,0,3.04).y)
		for j in range(1,7):
			var f := j/6.0
			var end := Vector2(w*f,start.y-0.045*(4-j))
			_bar(start,end,0.053,0.038,0x59645b)
			start = end
		box(w-0.155,start.y-0.13,0.038,0.084,0.21,0.071,0x665954)
	else:
		box(-0.04,FOOT,0.028,w+0.08,_ground(w,0,0.67).y-FOOT,0.06,0xc0ad94)
		box(-0.04,y-0.15,0.021,w+0.08,0.15,0.16,0xe7d9c7)
		_bar(Vector2(0,_ground(w+4,0,3.11).y),Vector2(w,_ground(w+4,0,3.11).y),0.088,0.037,0x5d7972)

func _tvinas_alley() -> void:
	_tvinas_link(def.links[0],true)
	_tvinas_link(def.links[1],false)
	var p := TV_LANE
	_yard_frame(p[3],p[2]-p[3])
	var w: float = p[3].distance_to(p[2])
	var y := _ground(4,0,0).y
	box(0,FOOT,-0.05,w,y+3.26-FOOT,0.12,"r"+str(0xf0e9dd))
	box(0,FOOT,0.07,w,y+0.67-FOOT,0.034,0xc0ad94)
	box(1.48,FOOT,0.068,4.23,y+2.7-FOOT,0.066,0x44332e)
	for j in 35:
		box(1.54+0.119*j,FOOT,0.13,0.03,y+2.69-FOOT,0.026,0x604840)
	for x in [1.32,5.71]:
		box(x,FOOT,0.074,0.16,y+2.71-FOOT,0.13,0xe7d9c7)
	box(1.32,y+2.7,0.074,4.55,0.16,0.13,0xe7d9c7)
	_bar(Vector2(0,y+3.11),Vector2(w,y+3.04),0.088,0.037,0x5d7972)
	box(5.86,y+2.68,0.076,0.062,0.37,0.05,0x4f524d)
	# The two upper windows look out over the alley.
	box(0,y+3.26,-0.05,w,-0.41-base-y-3.26,0.12,"r"+str(0xf0e9dd))
	for x in [1.01,5.22]:
		box(x,y+3.92,0.07,1.39,1.51,0.056,0xe3ceac)
		box(x+0.07,y+4.0,0.126,1.25,1.36,0.028,0x43332a)
		box(x+0.115,y+4.05,0.154,1.16,1.26,0.022,0x35404a)
		box(x+0.67,y+4.05,0.177,0.056,1.26,0.033,0x583a26)
		box(x-0.045,y+3.91,0.068,1.48,0.08,0.2,0xdfd5c6)
	var a: Vector2 = p[5].move_toward(p[4],2.1)
	_yard_frame(a,p[4]-a)
	w = a.distance_to(p[4])
	y = _ground(w/2,0,0).y
	var cornice := 0.12-base
	var white := "r"+str(0xf7f5eb)
	box(0,FOOT,-0.028,w,cornice-FOOT,0.175,white)
	box(0,FOOT,0.147,w,y+3.08-FOOT,0.054,0x464745)
	box(0.52,FOOT,0.196,3.28,y+2.79-FOOT,0.061,0x636669)
	for i in 23:
		box(0.54,y+0.118*i,0.257,3.24,0.016,0.02,0x424547)
	box(4.05,FOOT,0.195,1.31,y+2.73-FOOT,0.091,0x2d2623)
	box(4.2,y+0.86,0.283,0.041,0.55,0.067,0xd4cabc)
	box(5.61,y+1.35,0.206,0.161,0.25,0.048,0xcec2a8)
	box(0,y+3.08,0.143,w,0.87,0.34,white)
	box(0,y+3.95,0.147,w,2.1,0.016,0xbfbeb6)
	for x in [0.0,1.32,2.49,5.53]:
		box(x,y+3.95,0.16,0.71 if x==0.0 else 0.52,2.12,0.28,white)
	for x in [0.71,1.84,3.01,5.01,6.05]:
		box(x,y+3.95,0.16,1.99 if x==3.01 else 0.51,2.1,0.064,0x29343b)
		box(x,y+3.95,0.226,0.044,2.1,0.048,0x171c1d)
	box(0,y+6.05,0.146,w,cornice-y-6.05,0.334,white)
	rail(w/2,y+3.95,w,0.362,0.66)

func _tvinas() -> void:
	var p := TV_EDGE
	var r := TV_REAR
	_mats["tv_concrete"] = W._tmat(0xc0beb9,"asphalt",2.5)
	_tools["tv_concrete"] = Acc.new()
	_ugena_floor(def.lane,"tv_concrete",0.061)
	_mats["tv_earth"] = W._tmat(0xc3a77d,"asphalt",2.0)
	_tools["tv_earth"] = Acc.new()
	_ugena_floor(def.courts[0],"tv_earth",0.029)
	_ugena_floor(def.courts[1],"grava",0.029)
	for pair in [[r[0],p[3]],[r[1],r[0]],[r[2],r[1]]]:
		_yard_frame(pair[0],pair[1]-pair[0])
		_arroyo_wall(-0.06,pair[0].distance_to(pair[1])+0.07,2.23,"r"+str(0xb99c79))
	_yard_frame(r[0],p[3]-r[0])
	for j in 9:
		_ugena_ivy(_ground(1.5+j*1.38,-1.34,0.31),Vector3(1.06,0.57+0.16*sin(j),0.66),0x556932 if j%2 else 0x647944)
	for j in 17:
		var v := _ground(1.1+fmod(j*3.21,12.5),0.74+0.27*sin(j),0.045)
		_ugena_ivy(v,Vector3(0.31,0.14,0.24),0x918350 if j%3 else 0x8c904e)
	_yard_frame(p[1],p[0]-p[1])
	_tvinas_plaster(p[0].distance_to(p[1]))
	_tvinas_lamp(11.37)
	_yard_frame(p[2],p[1]-p[2])
	_tvinas_wood(p[1].distance_to(p[2]))
	var w := _street_edge(p[3],p[2])
	_tvinas_plaster(w)
	_tvinas_lamp(w-0.18)
	# The service cable runs between two clamps above the coping.
	box(0.19,2.22,-0.19,0.06,2.22,0.06,0x645041)
	var frame := _xf
	var start := Vector2(0.22,4.27)
	for j in range(1,9):
		var f := j/8.0
		var end := Vector2(0.22+f*(w-0.4),4.27+0.41*f-1.11*f*(1.0-f))
		_xf = frame*Transform3D(Basis(Vector3.BACK,start.angle_to_point(end)),Vector3(start.x,start.y,-0.139))
		box(-0.01,-0.013,-0.013,start.distance_to(end)+0.02,0.026,0.026,0x3e3735)
		start = end
	_xf = frame
	_ugena_ivy(_ground(w-0.19,0.14,0.13),Vector3(0.27,0.21,0.18),0x82934b)
	w = _street_edge(p[4],p[3])
	_cip_wall(-0.035,2.86,2.52,true)
	var y := _ground(5.4,0,3.13).y
	box(2.58,FOOT,-0.33,0.34,y+0.18-FOOT,0.38,"brick_red")
	box(w-0.44,FOOT,-0.38,0.47,y+0.42-FOOT,0.43,"r"+str(0xb4a799))
	_cip_gate(2.92,w-3.36,"galvanized")
	box(2.92+(w-3.36)/2,FOOT,-0.036,0.033,y-FOOT-0.01,0.024,0x9e5734)
	_tvinas_alley()
	_xf = Transform3D.IDENTITY

# Small breaks between party walls. The first edge always faces the street.
# Keep the two public lanes separate from the solid parcels, including where
# the road layer stops at their mouths.
const CC_CL_W := [Vector2(248.93,-195.66),Vector2(243.03,-177.37),Vector2(236.67,-157.36),
	Vector2(234.02,-147.14),Vector2(232.05,-141.47)]
const CC_CL_E := [Vector2(254.18,-192.97),Vector2(252.26,-186.64),Vector2(247.58,-171.35),
	Vector2(244.11,-159.81),Vector2(242.29,-153.87),Vector2(240.09,-146.64),Vector2(237.75,-139.67)]
const CC_CIP := [Vector2(-623.68,-531.16),Vector2(-623.96,-524.95),Vector2(-624.44,-514.56),
	Vector2(-624.73,-508.25),Vector2(-649.23,-512.82),Vector2(-661.39,-514.78),Vector2(-667.59,-516.34),
	Vector2(-668.52,-510.96),Vector2(-662.78,-510.37),Vector2(-653.89,-508.99),Vector2(-645.2,-507.24),
	Vector2(-636.1,-505.43),Vector2(-621.37,-502.47),Vector2(-620.19,-518.84),Vector2(-619.38,-530.61)]

static func _cc_plot(result: Array,style: String,solids: Array,lane := PackedVector2Array()) -> void:
	for ring in solids:
		_register_plot(ring)
	var front: PackedVector2Array = solids[0]
	var origin := front[0] if lane.is_empty() else lane[0].lerp(lane[lane.size() >> 1],0.5)
	result.append({"id":"cierre_urbano","style":style,"o":origin,"u":Vector2.RIGHT,
		"len":front[0].distance_to(front[1]),"h":3.4,"base":MapData.height(origin),
		"solids":solids,"lane":lane,"cleared":front if lane.is_empty() else lane})

static func _cierres_plan(result: Array) -> void:
	_cc_plot(result,"madera",[_finca_strip(Vector2(342.85,-110.04),Vector2(349.515,-108.537))])
	_cc_plot(result,"revoco",[_finca_strip(Vector2(340.13,-102.06),Vector2(335.81,-103.01))])
	_cc_plot(result,"santo",[_finca_strip(Vector2(-238.99,-452.49),Vector2(-235.61,-450.53))])
	_cc_plot(result,"huertos",[_finca_strip(Vector2(-195.42,-461.85),Vector2(-194.94,-464.70))])
	_cc_plot(result,"reja",[_finca_strip(Vector2(-231.62,-411.24),Vector2(-227.06,-406.91),4.6)])
	# Both party walls run obliquely to the paired garages.
	_cc_plot(result,"doble",[PackedVector2Array([Vector2(-195,-373.28),Vector2(-190.96,-364.92),
		Vector2(-188.05,-371.16),Vector2(-193.03,-377.96)])])
	_cc_plot(result,"crema",[_finca_strip(Vector2(-189,-360.95),Vector2(-187.26,-357.38),3.7)])

	var west := CC_CL_W
	var east := CC_CL_E
	var street := PackedVector2Array([west[0]+Vector2(0.12,-0.41)])
	street.append_array(PackedVector2Array(west))
	street.append(west[4]+Vector2(-0.49,1.66))
	street.append(east[6]+Vector2(-0.49,1.66))
	for j in range(east.size()-1,-1,-1):
		street.append(east[j])
	street.append(east[0]+Vector2(0.44,-1.45))
	var corner := Vector2(198.58,-150.21)
	_cc_plot(result,"clavel",[_finca_strip(west[2],west[1]),_finca_strip(east[1],east[2]),
		_finca_strip(east[3],east[4]),_finca_strip(Vector2(287.57,-183.28),Vector2(273.11,-187.2)),
		_finca_strip(Vector2(281.22,-161.29),Vector2(282.75,-166.75)),
		_finca_strip(Vector2(200.06,-158.32),corner),_finca_strip(corner,west[4]),
		_finca_strip(west[4],west[3]),_finca_strip(east[5],east[6]),
		_finca_strip(east[6],Vector2(254.36,-134.56))],street)
	var p := CC_CIP
	_cc_plot(result,"cipreses",[_finca_strip(p[2],p[1]),_finca_strip(p[13],p[12]),
		_finca_strip(p[12],p[11]),_finca_strip(p[10],p[9]),_finca_strip(p[8],p[7]),
		_finca_strip(Vector2(-694.41,-521.15),Vector2(-695.94,-508.71))],PackedVector2Array(p))

func _cc_walk(w: float,d: float,lift: float) -> void:
	var count := ceili(w/2.0)
	for i in count:
		var l := i*w/count
		var r := (i+1)*w/count
		var a := _ground(l,d,lift)
		var b := _ground(r,d,lift)
		quad(_ground(l,-0.05,lift),_ground(r,-0.05,lift),b,a,"solado",Vector3.UP)
		quad(a,b,b-Vector3.UP*0.12,a-Vector3.UP*0.12,0xb7afa4,Vector3.BACK)

func _cc_eave(w: float,y: float,colour: int) -> void:
	box(-0.05,y,-0.36,w+0.1,0.07,0.53,colour)
	var n := ceili(w/0.205)
	for i in n:
		box(i*w/n,y+0.065,-0.36,w/n*0.56,0.057,0.55,colour)
		box(i*w/n+0.01,y+0.068,0.19,w/n*0.46,0.036,0.006,0x554237)

func _cc_garage(w: float,style: String) -> void:
	var key := "r"+str({"reja":0xe2d7c6,"doble":0xaaa79c,"crema":0xd0bb92}[style])
	var y := _ground(w/2,0,3.18 if style=="reja" else 2.92).y
	var door := y-0.31
	if style=="reja":
		box(-0.04,FOOT,-0.32,2.64,y-FOOT,0.32,key)
		box(w-0.34,FOOT,-0.32,0.38,y-FOOT,0.32,"brick_red")
		box(2.6,door,-0.32,w-2.94,y-door,0.32,key)
		_finca_door(2.6,w-2.94,door-0.36,0x805038,true)
		box(2.6,door-0.36,-0.14,w-2.94,0.36,0.08,0x35404a)
		for i in 22:
			box(2.6+i*(w-2.94)/22,door-0.36,-0.05,0.025,0.36,0.04,0x3f3531)
		box(0,FOOT,0,2.6,y-2.43-FOOT,0.04,0xaaa095)
		box(0.51,y-2.43,0,1.66,1.98,0.055,"brick_red")
		box(0.66,y-2.42,0.05,1.36,1.84,0.032,0x868988)
		for j in 10:
			box(0.68+j*0.145,y-2.46,0.09,0.027,1.89,0.04,0x323132)
		for dy in [0.61,1.44,2.38]:
			box(0.58,y-dy,0.09,1.52,0.042,0.05,0x35312d)
	else:
		var n := 2 if style=="doble" else 1
		var bay := w/n
		for i in n:
			var x := bay*i
			box(x,FOOT,-0.34,0.4,y-FOOT,0.34,key)
			box(x+bay-0.4,FOOT,-0.34,0.4,y-FOOT,0.34,key)
			box(x+0.4,door,-0.34,bay-0.8,y-door,0.34,key)
			_finca_door(x+0.4,bay-0.8,door,0xe2cb97 if n==1 else 0x667277,i==0)
			for j in [x+0.33,x+bay-0.44]:
				box(j,FOOT,0,0.11,door-FOOT,0.032,0xd1cabc)
	_cc_eave(w,y,0x90897f if style=="doble" else 0xaa7153)
	_cc_roof(y,key,style=="doble")

func _cc_roof(y: float,key,sheet: bool) -> void:
	_xf = Transform3D.IDENTITY
	var roof := PackedVector3Array()
	for i in 4:
		var p := _local(def.solids[0][i])
		roof.append(Vector3(p.x,y+(0.42 if i>=2 else 0.06),p.y))
	for i in range(1,4):
		_reveal(roof[(i+1)%4],roof[i],FOOT,key)
	_tile_plane(roof,false,"uralita" if sheet else "tiles")

func _cc_portal(w: float,x: float,d: float,key,colour: int,grille := false) -> void:
	var y := _ground(x+d/2,0,2.7).y
	var lintel := y+(0.51 if grille else 0.12)
	box(-0.06,FOOT,-0.28,x+0.06,lintel-FOOT,0.28,key)
	box(x+d,FOOT,-0.28,w-x-d+0.06,lintel-FOOT,0.28,key)
	if not grille:
		box(x,y,-0.28,d,lintel-y,0.28,key)
	_finca_door(x,d,y,colour,true)
	if grille:
		for i in ceili(d/0.145):
			box(x+i*0.145,y,-0.129,0.023,lintel-y,0.022,colour)
	box(-0.065,lintel,-0.33,w+0.13,0.096,0.41,0xa4846d)
	for l in [x-0.09,x+d]:
		box(l,FOOT,-0.31,0.09,lintel-FOOT,0.35,0x964f35 if key=="brick_red" else 0xba9e80)

func _cc_lane(clavel: bool) -> void:
	_mats["cc_cement"] = W._tmat(0xc5c0b5,"asphalt",2.5)
	_tools["cc_cement"] = Acc.new()
	_ugena_floor(def.lane,"cc_cement",0.063)
	if clavel:
		for edge in [CC_CL_W,CC_CL_E]:
			for i in edge.size()-1:
				var a: Vector2 = edge[i+1] if edge==CC_CL_W else edge[i]
				var b: Vector2 = edge[i] if edge==CC_CL_W else edge[i+1]
				_yard_frame(a,b-a)
				_cc_walk(a.distance_to(b),0.63,0.127)
		_yard_frame(Vector2(251.51,-194.21),Vector2(-0.289,0.957))
		for i in range(1,13):
			var x := i*4.32
			quad(_ground(x,-2.15,0.074),_ground(x+0.018,-2.15,0.074),
				_ground(x+0.018,2.15,0.074),_ground(x,2.15,0.074),0x978f81,Vector3.UP)
	# Inset gratings at the edge, off the through line.
	var drains := [Vector2(242.6,-172.7),Vector2(239.15,-147.1)] if clavel else [Vector2(-623.7,-516),Vector2(-648,-509)]
	for p in drains:
		_yard_frame(p,Vector2(-0.29,1) if clavel else Vector2.RIGHT)
		var y := _ground(0,0,0.077).y
		box(-0.31,y-0.04,-0.2,0.62,0.04,0.4,0x433e37)
		for j in 9:
			box(-0.28+j*0.065,y,-0.19,0.036,0.008,0.38,0x756e63)
	for i in def.solids.size():
		var ring: PackedVector2Array = def.solids[i]
		var w := ring[0].distance_to(ring[1])
		_yard_frame(ring[0],ring[1]-ring[0])
		if clavel:
			if i in [3,5,6,9]:
				_court_walk(w)
			match i:
				0: _cc_portal(w,2.6,4.14,"brick_red",0x656765)
				1:
					_val_blocks()
					_arroyo_wall(-0.04,w+0.04,2.65,"r"+str(0xab9987))
					for j in 5:
						var x := w*j/5
						var r := w*(j+1)/5
						var y := _ground((x+r)/2,0,2.65).y
						quad(Vector3(x,y-2.85,0.008),Vector3(r,y-2.85,0.008),
							Vector3(r,y,0.008),Vector3(x,y,0.008),"val_blocks",Vector3.BACK,
							[Vector2(x/2,1.425),Vector2(r/2,1.425),Vector2(r/2,0),Vector2(x/2,0)])
				2: _cc_portal(w,1.04,3.54,"r"+str(0xd0b899),0x526452)
				3: _cc_portal(w,2.83,5.06,"r"+str(0xd5b7a0),0xe0a857,true)
				4: _arroyo_wall(-0.06,w+0.06,2.4,"r"+str(0xb7a891))
				_:
					_cip_wall(-0.06,w+0.06,2.62,true)
					for j in ceili(w/5.4):
						var l := j*w/ceili(w/5.4)
						var h := _ground(l,0,2.73).y
						box(l,FOOT,-0.28,0.23,h-FOOT,0.35,"brick_red")
						box(l-0.025,h,-0.31,0.28,0.05,0.41,0xb38f76)
		else:
			match i:
				0: _cc_portal(w,w-4.1,3.4,"brick_red",0x747778)
				2: _cc_portal(w,6.6,3.92,"brick_red",0x884735)
				4: _cc_portal(w,1,3.35,"r"+str(0xb0987e),0x4c5352)
				_: _cip_wall(-0.08,w+0.08,2.69,true)

# Rear of the two warehouses. Keep both public approaches, block only
# the unbuilt strip between the rear walls.
static func _lindes_plan(result: Array) -> void:
	var a := Vector2(186.82,-193.33)
	var b := Vector2(185.72,-187.43)
	_cc_plot(result,"quiebro",[_finca_strip(a,b),_finca_strip(Vector2(192.59,-206.8),Vector2(189.52,-208))],
		PackedVector2Array([Vector2(177.11,-195.28),a,b,Vector2(175.92,-189.45)]))

	# Follow the existing recesses along the whole Monjas passage. No
	# collision polygon here, including at the narrowest point by the wall.
	var walk := PackedVector2Array([Vector2(-505.92,-426.49),Vector2(-520.23,-425.51),
		Vector2(-520.1,-428.96),Vector2(-521.7,-428.93),Vector2(-521.48,-432.05),
		Vector2(-525.15,-432.53),Vector2(-525.77,-428.68),Vector2(-529.52,-429.45),
		Vector2(-532.11,-429.98),Vector2(-534.12,-419.51),Vector2(-519.97,-420.32),
		Vector2(-507.45,-420.3),Vector2(-505.11,-420.51)])
	var centre := Vector2(-519.7,-423)
	result.append({"id":"paso_monjas","o":centre,"u":Vector2.RIGHT,"len":28.0,
		"h":0.2,"base":MapData.height(centre),"cleared":walk})
	_cc_plot(result,"vinas_sur",[_finca_strip(Vector2(-225.123,343.155),Vector2(-205.242,352.356))])
	_cc_plot(result,"toledillo",[_finca_strip(Vector2(455.454,373.774),Vector2(450.811,386.005),0.105)])
	# Garages are quadrilaterals, not extrusions across oblique party walls.
	_cc_plot(result,"salud",[PackedVector2Array([Vector2(557.513,399.408),Vector2(549.003,396.992),
		Vector2(549.902,402.217),Vector2(556.511,404.093)])])
	_cc_plot(result,"domingo",[PackedVector2Array([Vector2(-333.824,31.364),Vector2(-341.547,33.742),
		Vector2(-340.807,37.517),Vector2(-332.946,35.111)])])
	_cc_plot(result,"isidro",[PackedVector2Array([Vector2(-476.5,-239.34),Vector2(-477.45,-234.36),
		Vector2(-474.523,-233.895),Vector2(-473.184,-239.095)])])

func _paso_monjas() -> void:
	_mats["ld_paving"] = W._tmat(0xc3b7a3,"asphalt",2.5)
	_tools["ld_paving"] = Acc.new()
	_ugena_floor(def.cleared,"ld_paving",0.062)
	# Tiled apron at the entrances, narrow gutter at the foot of the brick wall.
	for i in [0,9,10]:
		var a: Vector2 = def.cleared[i]
		var b: Vector2 = def.cleared[i+1]
		_yard_frame(b,a-b)
		_cc_walk(a.distance_to(b),0.47 if i==10 else 0.79,0.102)
		if i==10:
			for dx in [1.32,10.96]:
				_ld_drain(dx,0.7)
	_xf = Transform3D.IDENTITY

func _ld_drain(x: float,z: float) -> void:
	var y := _ground(x,z,0.079).y
	box(x-0.31,y-0.04,z-0.17,0.62,0.04,0.34,0x443f38)
	for j in 9:
		box(x-0.28+j*0.065,y,z-0.16,0.036,0.008,0.32,0x797267)

func _ld_quiebro() -> void:
	_ugena_floor(def.lane,"solado",0.069)
	var ring: PackedVector2Array = def.solids[0]
	_yard_frame(ring[0],ring[1]-ring[0])
	var w := ring[0].distance_to(ring[1])
	_cc_portal(w,2.38,3.14,"r"+str(0xe4d9c6),0x363739)
	var h := _ground(3.95,0,2.82).y
	box(-0.06,h+0.086,-0.28,w+0.12,0.42,0.28,"r"+str(0xe4d9c6))
	box(-0.08,h+0.5,-0.33,w+0.16,0.08,0.42,0xbfb5a1)
	_finca_meter(1.46)
	_arroyo_wear(0,2.38,0.28,0.019,0xb39176,8)
	_ld_drain(4.09,0.54)
	ring = def.solids[1]
	w = _street_edge(ring[0],ring[1])
	_arroyo_wall(-0.07,w+0.07,2.85,"r"+str(0xe2d6c1),true)
	_cc_walk(w,1.8,0.061)
	_xf = Transform3D.IDENTITY

func _ld_vinas(w: float) -> void:
	var x := 2.12
	var end := x+3.41
	_cip_wall(-0.055,x,2.43,true)
	_cip_wall(end,w+0.055,2.43,true)
	var y := _ground(x+1.7,0,2.48).y
	_finca_door(x,3.41,y,0x71463a,true)
	for j in [x-0.2,end-0.035]:
		box(j,FOOT,-0.36,0.235,y+0.17-FOOT,0.43,"brick_red")
	box(x-0.24,y,-0.39,3.89,0.17,0.48,"brick_red")
	_finca_meter(0.93)
	for i in 12:
		var l := end+(w-end)*i/12
		var r := end+(w-end)*(i+1)/12
		var a := _ground(l,0.016,0.32)
		var b := _ground(r,0.016,0.32)
		quad(a,b,b-Vector3.UP*0.52,a-Vector3.UP*0.52,0xc0ad8e,Vector3.BACK)
	_arroyo_wear(end,w-end,0.23,0.022,0x9e886e,7)

func _ld_toledillo(w: float) -> void:
	# The generated pavement cuts diagonally through the lot. Stop the
	# tiles at the fence and keep the original scrub behind the mesh.
	var ring: PackedVector2Array = def.solids[0]
	_mats["ld_earth"] = W._tmat(0xc3a77d,"asphalt",2.0)
	_tools["ld_earth"] = Acc.new()
	_ugena_floor(PackedVector2Array([ring[0],ring[1],Vector2(463.68,389.26),
		Vector2(467.72,376.71)]),"ld_earth",0.087)
	_yard_frame(ring[0],ring[1]-ring[0])
	for j in 5:
		var l := w-4.01+0.052*sin(j*2.7)
		var z := -0.07-j*0.49
		quad(_ground(l,z,0.102),_ground(l+1.09,z,0.102),
			_ground(l+1.09,z-0.44,0.102),_ground(l,z-0.44,0.102),"grava",Vector3.UP)
	_chain_material()
	var gate := w-4.1
	var posts := [0.0,gate/4,gate/2,gate*0.75,gate,gate+1.28,w-0.04]
	for i in posts.size():
		var x: float = posts[i]
		var a := _ground(x,-0.045,0.048)
		box(x-0.032,a.y-0.22,-0.082,0.064,2.16,0.064,GALV)
		box(x-0.04,a.y+1.92,-0.09,0.08,0.036,0.08,0x685543)
		if i==posts.size()-1:
			break
		var b := _ground(posts[i+1],-0.045,0.048)
		_yard_net(a,b,1.81,0.18)
		for lift in [0.02,1.83]:
			_bar(Vector2(x,a.y+lift),Vector2(b.x,b.y+lift),-0.045,0.036,GALV)
		if i in [0,4,5]:
			_bar(Vector2(x,a.y+1.76),Vector2(b.x,b.y+0.06),-0.016,0.038,GALV)
		if i==4:
			_bar(Vector2(x,a.y+0.84),Vector2(b.x,b.y+0.84),-0.01,0.049,0x827464)
			box(b.x-0.18,b.y+0.8,-0.025,0.24,0.11,0.08,0x624b3a)
			box(b.x-0.104,b.y+0.72,0.052,0.069,0.116,0.031,0xc49b51)

# Two unequal garage openings on Santo Domingo. The wheel is a flat
# wrought-iron ornament fixed to the ochre leaf.
func _ld_wheel(c: Vector2) -> void:
	for i in 20:
		var a := Vector2.from_angle(i*TAU/20)
		var b := Vector2.from_angle((i+1)*TAU/20)
		_bar(c+a*0.37,c+b*0.37,0.008,0.041,0x603824)
		if i%2==0:
			_bar(c,c+a*0.35,0.012,0.023,0x603824)
	box(c.x-0.058,c.y-0.058,-0.01,0.116,0.116,0.069,0x492c1b)

func _ld_garages(w: float,style: String) -> void:
	var y := _ground(w*0.5,0,2.96).y
	var door := y-0.32
	var key := "r"+str({"salud":0xc09769,"domingo":0xe4d3bc,"isidro":0x978c77}[style])
	var left := 0.38 if style=="isidro" else 0.93
	var end := w-0.38 if style=="isidro" else 3.94
	box(-0.06,FOOT,-0.32,left+0.06,door-FOOT,0.32,key)
	box(-0.06,door,-0.32,w+0.12,y-door,0.32,key)
	var colour: int = {"salud":0x613a28,"domingo":0x716862,"isidro":0x757b80}[style]
	_finca_door(left,end-left,door,colour,style!="salud")
	if style=="domingo":
		box(end,FOOT,-0.32,0.59,door-FOOT,0.32,key)
		box(w-0.33,FOOT,-0.32,0.39,door-FOOT,0.32,key)
		var x := end+0.59
		var d := w-0.33-x
		box(x,FOOT,-0.19,d,door-FOOT,0.13,0xaf8655)
		for j in 3:
			box(x+d*j/2-0.03,FOOT,-0.064,0.06,door-FOOT,0.081,0x91673d)
		for j in 10:
			var h := door-0.055-j*0.17
			for dx in [0.05,d-0.05]:
				_bar(Vector2(x+dx,h),Vector2(x+d/2,h-0.88),-0.041,0.024,0x85633c)
				box(x+dx-0.01,h-0.02,-0.031,0.025,0.036,0.036,0x584630)
		_ld_wheel(Vector2(x+d*0.25,door-0.61))
		_ld_wheel(Vector2(x+d*0.75,door-0.61))
		box(x+d*0.5-0.1,door-1.6,0.018,0.2,0.052,0.045,0x533925)
		box(4.21,FOOT,0,0.093,y-FOOT,0.1,0x794635)
		_finca_wire(w,y-0.12,0.016)
	else:
		box(end,FOOT,-0.32,w-end+0.06,door-FOOT,0.32,key)
		if style=="salud":
			for span in [Vector2(0,left),Vector2(end,w)]:
				box(span.x,FOOT,0,span.y-span.x,y-2.19-FOOT,0.028,0x926b4a)
				_arroyo_wear(span.x,span.y-span.x,0.36,0.034,0x775338,7)
			_finca_meter(0.13)
			box(0.31,y-1.74,0,0.033,1.74,0.036,0x544d46)
			_finca_wire(w,y-0.11,0.005)
		else:
			for i in 5:
				box(left+0.03+i*(end-left-0.12)/4,FOOT,-0.115,0.046,door-FOOT,0.055,0x4e565d)
			box(left,door-0.46,-0.11,end-left,0.061,0.054,0x4e565d)
			box(left+0.91,door-0.85,-0.07,0.24,0.17,0.028,0xe2dcca)
	_cc_eave(w,y,0x787673 if style=="isidro" else 0x965839)
	_cc_roof(y,key,style=="isidro")

func _cierre_urbano() -> void:
	var style: String = def.style
	if style=="quiebro":
		_ld_quiebro()
		return
	if not def.lane.is_empty():
		_cc_lane(style=="clavel")
		_xf = Transform3D.IDENTITY
		return
	var edge: PackedVector2Array = def.solids[0]
	var w := _street_edge(edge[0],edge[1])
	var y := _ground(w/2,0,0).y
	match style:
		"madera":
			_tvinas_wood(w)
			_cc_eave(w,y+2.83,0x9e7858)
		"revoco":
			box(-0.04,FOOT,-0.28,w+0.08,y+2.97-FOOT,0.28,"r"+str(0xe1c7bb))
			box(0,FOOT,0,w,y+0.44-FOOT,0.034,0xb49b8a)
			_cc_eave(w,y+2.97,0x847b71)
			_finca_wire(w,y+2.39,0.035)
			box(w-0.39,y+2.17,0.015,0.28,0.36,0.15,0x938271)
			box(w-0.365,y+2.2,0.16,0.23,0.3,0.024,0xb3a99a)
		"santo":
			# trsanto_26 already renders the front across both pieces, including
			# the green gate. Back the missing stretch without a second facade.
			box(-0.04,FOOT,-0.32,w+0.08,y+3.89-FOOT,0.24,"r"+str(0xe3daca))
			_arroyo_wear(0.22,w-0.26,0.29,0.057,0x927c65,9)
			box(w-0.91,y+0.84,0.05,0.46,0.48,0.051,0x997659)
			box(w-0.88,y+0.87,0.10,0.4,0.42,0.013,0xbeb296)
		"huertos":
			# The adjacent garage pier is set back from the two pavement slabs.
			quad(_ground(-0.18,-0.08,0.057),_ground(w+1.22,-0.08,0.057),
				_ground(w+1.22,3.54,0.057),_ground(-0.18,3.54,0.057),"solado",Vector3.UP)
			var key := "r"+str(0xd6b591)
			var h := y+2.13
			box(-0.05,FOOT,-0.28,0.39,h-FOOT,0.28,key)
			box(1.21,FOOT,-0.28,w-1.16,h-FOOT,0.28,key)
			box(-0.05,h,-0.28,w+0.1,0.51,0.28,key)
			_finca_door(0.34,0.87,h,0x898581)
			for i in 6:
				for j in 4:
					box(1.215+i*0.28,y-0.26+j*0.26,0,0.272,0.253,0.032,[0x9f542d,0xb36537,0xaa6139][(i+j*2)%3])
			_cc_eave(w,y+2.64,0xa36a46)
		"vina_verja": _vina_verja(w)
		"cruces_verde": _cruces_verde(w)
		"vinas_sur": _ld_vinas(w)
		"toledillo": _ld_toledillo(w)
		"salud","domingo","isidro": _ld_garages(w,style)
		_: _cc_garage(w,style)
	_xf = Transform3D.IDENTITY

# Private yards, keyed by their original survey ID. Left to right from
# the street, then height, wall finish, gate offset, width and colour.
const PATIO_WALLS := {
	# Calle de las Delicias
	75:[Vector2(235.24,-279.85),Vector2(225.88,-283.64),2.48,"brick_red",0.15,3.15,0x743136],
	# Calle de Juan XXIII
	430:[Vector2(459.82,20.13),Vector2(458.69,25.23),3.12,0xd3be96,0.12,3.22,0xe4ddc4],
	# Calle de San Rafael
	431:[Vector2(537,-64.82),Vector2(541.98,-63.68),2.68,0xece2d2,0.69,3.78,0x817656],
	# Calle de Fray Petronillo Cobo
	437:[Vector2(632.41,-189.5),Vector2(632,-195.87),2.38,"brick_red",0,0,0],
	# Calle de San Blas
	187:[Vector2(-580.73,-459.94),Vector2(-570.23,-458.43),2.45,"brick_red",0,0,0],
	# Calle de los Cipreses
	193:[Vector2(-478.2,-504.35),Vector2(-489.68,-508.21),2.22,0xbca789,8.48,3.09,0xb09d8c],
	# Calle Santa Clara
	114:[Vector2(-381.86,112.18),Vector2(-381.11,115.73),2.71,0xc0ad8e,0.32,2.95,0x525957],
	# Calle del Florido
	224:[Vector2(-587.14,-41),Vector2(-586.43,-44.89),2.86,"brick_red",0.18,2.74,0x9f9e94],
	# Calle de San Rafael
	395:[Vector2(774.91,-4.36),Vector2(766.44,-6.24),2.38,"brick_red",0,0,0],
	# Calle del Porvenir
	387:[Vector2(728.8,168.13),Vector2(721.22,166.38),2.83,0xdabe8f,0.18,3.21,0x733e34],
	# Calle de Fray Benito Romero
	442:[Vector2(350.43,-19.18),Vector2(357.51,-17.37),2.69,0xefe9dc,0,0,0],
	# Calle de la Virgen de Gracia
	32:[Vector2(204.38,209.1),Vector2(198.88,207.48),2.89,0xe8c7ae,1.12,3.41,0x69372b],
	# Rosa del Salvador · corrugated factory frontage
	21:[Vector2(303.71,349.90),Vector2(301.33,348.95),3.29,"brick_red",0.125,2.18,0x897460],
	# Virgen de Gracia
	29:[Vector2(340.51,252.12),Vector2(331.15,248.95),2.88,"brick_buff",0.18,3.83,0x764331],
	# Luna
	61:[Vector2(263.17,-15.46),Vector2(263.69,-17.37),2.86,0xe3bda1,0.12,1.74,0x696563],
	# San Rafael
	71:[Vector2(429.17,-88.64),Vector2(432.54,-87.84),3.12,"brick_rose",0.18,2.62,0x92979d],
	# Romero
	76:[Vector2(197.85,-247.96),Vector2(200.59,-240.41),2.51,"brick_red",0,0,0],
	# Triunfo
	93:[Vector2(168.95,-477.27),Vector2(166.05,-473.28),2.85,0xc7b99f,1.03,2.69,0x20452d],
	# Toledo
	135:[Vector2(-363.79,-321.15),Vector2(-362.23,-320.27),2.8,0xe9d9c0,0,0,0],
	# Ángeles
	179:[Vector2(-581.23,-277.44),Vector2(-583.87,-271.39),2.96,"brick_red",0.095,2.64,0x655f57],
	# Sancho Panza
	194:[Vector2(-394.84,-453.31),Vector2(-389.40,-465.13),2.95,0xdfc3a0,0,0,0],
	# Vega · dark gate and weathered green gate
	222:[Vector2(-633.83,-36.26),Vector2(-631.09,-34.15),3.16,0xe4dbcd,0.25,2.46,0x4c3431],
	223:[Vector2(-603.05,-12.66),Vector2(-596.58,-7.69),2.52,0xc0ad8e,2.71,2.83,0x52632b],
	# Travesía de las Cruces
	256:[Vector2(-94.32,313.67),Vector2(-93.15,310.34),2.94,0xdbc2a2,0.19,2.88,0x265737],
	# Real
	264:[Vector2(-67.33,-96.86),Vector2(-65.58,-103.74),2.74,"brick_red",3.17,0.95,0x88857f],
	# Unnamed lane near Socorro
	269:[Vector2(-72.11,-521.29),Vector2(-75.00,-514.15),2.82,0xd5b28a,4.52,2.42,0x86a9bf],
	# Huertos
	297:[Vector2(-193.41,-394.77),Vector2(-193.90,-391.59),2.64,0xb99d78,1.31,1.53,0x835434],
	# Santa María
	399:[Vector2(735.25,-82.42),Vector2(734.66,-90.31),2.69,"brick_salmon",0,0,0],
	# Valencia · low wall on the vacant plot
	439:[Vector2(294.76,2.89),Vector2(301.55,4.75),1.69,"brick_red",5.65,1.26,0xa2835b],
	# Suspiro
	443:[Vector2(401.13,303.07),Vector2(403.25,298.91),2.89,0xceaaa2,0,0,0],
	# Don Antonio de la Osa
	467:[Vector2(494.08,705.23),Vector2(485.96,702.20),2.78,"brick_red",1.17,2.84,0x535751],
	# Manuel de Falla · pedestrian door between two garages
	475:[Vector2(678.54,-206.41),Vector2(677.52,-206.30),2.28,0xd5bf9e,0.065,0.89,0xb7b4a8],
	# Ruiseñor
	482:[Vector2(677.47,457.53),Vector2(679.02,454.38),2.87,0xe4b894,0.19,2.71,0x593a30]
}

# Entrances with an inset door, a grille or a roof. As for PATIO_WALLS,
# endpoints run left to right as seen from outside. The gate is at z=0.
const DETAILED_PATIOS := {
	23:[Vector2(245.83,286.17),Vector2(239.74,283.95),2.87], # Granada
	25:[Vector2(132.71,297.72),Vector2(137.02,298.19),3.48], # Rosa del Salvador
	36:[Vector2(175.59,236.17),Vector2(180.50,236.76),2.8], # Molino
	58:[Vector2(357.18,122.64),Vector2(367.44,125.18),3.32], # Santa Ana
	178:[Vector2(-499.17,-366.43),Vector2(-499.59,-370.93),1.96], # Monjas
	183:[Vector2(-549.49,-446.91),Vector2(-555.55,-447.84),3.28], # San Blas
	186:[Vector2(-711.61,-495.47),Vector2(-708.52,-493.28),3.02],
	233:[Vector2(-632.82,-311.84),Vector2(-626.56,-308.27),3.71], # Pizarro
	251:[Vector2(-487,305.8),Vector2(-489.85,311.93),2.83], # Valdespino
	268:[Vector2(-28.40,-556.60),Vector2(-34.36,-557.20),2.73], # Socorro
	280:[Vector2(-308.35,238.67),Vector2(-304.52,238.25),2.58], # Arroyuelo Bajo
	289:[Vector2(-239.68,-71.85),Vector2(-234.90,-68.84),3.19], # Mirador
	299:[Vector2(-155.48,-405.33),Vector2(-150.67,-401.85),3.04], # Travesía del Santo
	305:[Vector2(-353.02,34),Vector2(-356.22,34.98),3.34], # Santo Domingo
	313:[Vector2(-10.94,-640.72),Vector2(-12.33,-648.83),2.74], # Federico Martín Bahamontes
	397:[Vector2(776.57,-60.34),Vector2(772.88,-60.70),3.04], # Clavel
	440:[Vector2(267.02,-40.57),Vector2(277.38,-37.91),2.61] # Fray Benito Romero
}

# Missing houses from the street survey. Front corners (left to right),
# eave height and returns in map space. The same ring closes the roof,
# walls and collision so the public side follows the existing pavement.
const INFILL_HOUSES := {
	20:[Vector2(124.61,361.47),Vector2(123.91,370.08),6.35,
		Vector2(127.72,369.73),Vector2(132.13,370.35),Vector2(130.30,363.33),Vector2(126.43,361.21)],
	59:[Vector2(229.63,39.93),Vector2(221.61,37.80),4.12,Vector2(220.42,42.73),Vector2(228.48,44.86)],
	230:[Vector2(-600.57,-323.35),Vector2(-601.85,-329.70),6.21,Vector2(-606.54,-322.52),Vector2(-603.86,-317.69)],
	261:[Vector2(-155.24,79.25),Vector2(-155.14,81.78),6.31,Vector2(-148.72,81.36),Vector2(-148.72,78.61)],
	265:[Vector2(-75.11,-346.14),Vector2(-68.50,-339.57),6.52,Vector2(-65.59,-345.82),Vector2(-72.79,-350.06)],
	300:[Vector2(-140.28,-435.77),Vector2(-142.74,-437.38),3.54,Vector2(-145.21,-433.49),Vector2(-142.70,-431.89)],
	476:[Vector2(638.23,-252.63),Vector2(636.87,-248.68),6.22,Vector2(644.21,-249.47),Vector2(644.02,-252.91)],
	487:[RUI_GATE,Vector2(621.76,570.4),3.12,Vector2(615.92,567.57),Vector2(613.67,572.08)]
}

static func _infill_plan(result: Array) -> void:
	_register_plot(PackedVector2Array(RUI_YARD))
	for number in INFILL_HOUSES:
		var row: Array = INFILL_HOUSES[number]
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var ring := PackedVector2Array([a,b])
		for j in range(3,row.size()):
			ring.append(row[j])
		_register_plot(ring)
		result.append({"id":"patio_manzana","number":number,"o":a,"u":a.direction_to(b),
			"base":MapData.height(a),"len":a.distance_to(b),"h":row[2],"plot":ring})

# The open front is fitted below. Split the returns at the ridge,
# including the two extra bends where Los Arcos meets the corner house.
func _infill_shell(y: float,key,rise: float) -> void:
	var ring: PackedVector2Array = def.plot
	var eaves := PackedVector3Array()
	var rear := ring.size()/2
	for i in ring.size():
		var p := _local(ring[i])
		var ridge := i>1 and i!=rear and i!=rear+1
		eaves.append(Vector3(p.x,y+(rise if ridge else 0.0),p.y))
	if ring.size()==4:
		eaves.insert(2,eaves[1].lerp(eaves[2],0.5)+Vector3.UP*rise)
		eaves.append(eaves[4].lerp(eaves[0],0.5)+Vector3.UP*rise)
	for i in range(1,6):
		_reveal(eaves[(i+1)%6],eaves[i],FOOT,key)
	var a := eaves[0]+Vector3.BACK*0.19
	var b := eaves[1]+Vector3.BACK*0.19
	_tile_plane(PackedVector3Array([a,b,eaves[2],eaves[5]]))
	_tile_plane(PackedVector3Array([eaves[5],eaves[2],eaves[3],eaves[4]]))
	box(-0.02,y-0.15,-0.05,length+0.04,0.15,0.24,0x775039)
	for j in ceili(length/0.18):
		box(j*0.18,y-0.024,-0.04,0.114,0.052,0.246,0xc17b4c if j%3 else 0x9e5736)

func _infill_window(holes: Array,x: float,y: float,w: float,h: float,drop: float,bars := false,blind := 0xe9e3d6,face := 0.0) -> void:
	holes.append(Rect2(x,y,w,h))
	window(x,y,w,h,face,drop,0x59483c,blind)
	box(x-0.055,y-0.058,face-0.18,w+0.11,0.058,0.27,0xd4c4ae)
	if bars:
		grille(x-0.025,y,w+0.05,h,face+0.01)

func _infill_arcos(s: float,y: float) -> void:
	var split := 5.67
	var plaster := "r"+str(0xc3ac92)
	_infill_shell(y,plaster,0.62)
	var holes := [Rect2(2.39,FOOT,0.9,s+2.42-FOOT)]
	curtain_door(2.39,s,0.9,2.42,0,{"c":"842f23+68261d","sw":0.042})
	box(2.34,s-0.075,-0.26,1.0,0.079,0.36,"stone")
	for x in [0.62,4.14]:
		_infill_window(holes,x,s+1.04,0.93,1.23,0.89,true)
		_infill_window(holes,x-0.07,s+4.08,1.07,1.39,1.0)
	wall(-0.04,split,FOOT,y,0,0.3,holes,plaster)
	wall(-0.04,split,FOOT,s+1.16,0.026,0.038,holes,"r"+str(0x918579))
	_arroyo_wear(0,2.32,0.23,0.033,0x7d7164,20)
	holes.clear()
	_infill_window(holes,6.42,s+0.97,1.32,1.58,0.92,true)
	_infill_window(holes,6.34,s+3.89,1.48,1.64,0.87)
	wall(split,length+0.05,FOOT,y,0.045,0.34,holes,"render")
	box(split,FOOT,0.044,length-split+0.05,s+0.88-FOOT,0.037,"r"+str(0xb28966))
	for h in [1.01,2.55,3.54,5.55]:
		wall(split,length,s+h,s+h+0.084,0.073,0.04,holes,0xcbbda4)
	_rail(6.32,1.51,0.18,s+3.89,0.39,METAL)
	box(split-0.05,FOOT,0.074,0.093,y-FOOT,0.085,0x443630)
	_finca_wire(length,s+3.18,0.014)
	box(split,s+3.29,0.064,length-split,0.038,0.035,METAL)

# The shop on Roma is a closed display, with a glazed leaf and Venetian
# blinds. Its sign is fictional and has no trading or navigation marker.
func _infill_roma(s: float,y: float) -> void:
	var ochre := "r"+str(0xe3b36e)
	_infill_shell(y,ochre,0.64)
	var holes := []
	for x: float in [0.59,4.76]:
		var door := x>4
		var d := 2.26 if door else 2.77
		var low := s+0.65
		holes.append(Rect2(x,low,d,1.66))
		box(x-0.052,low-0.067,-0.23,d+0.104,0.067,0.29,0x806950)
		if door:
			holes.append(Rect2(x+d,FOOT,0.99,s+2.31-FOOT))
			box(x+d,s-0.07,-0.26,1.0,0.08,0.36,"stone")
		for j in (3 if door else 2):
			var px: float = x+j*d*0.5
			var w := 0.99 if j==2 else d*0.5
			var by := s if j==2 else low
			var h := s+2.31-by
			box(px,by,-0.23,w,h,0.064,0x424542)
			box(px+0.043,by+0.055,-0.161,w-0.086,h-0.103,0.029,0x9c9b8e)
			for k in floori((h-0.13)/0.067):
				box(px+0.048,by+0.063+k*0.067,-0.131,w-0.096,0.053,0.007,0xcac6af)
			box(px+w*0.84,by+0.072,-0.119,0.012,h-0.143,0.01,0x837f70)
			if j==2:
				box(px+0.049,by+0.87,-0.126,0.035,0.42,0.085,METAL)
	wall(-0.06,length+0.05,FOOT,y,0,0.32,holes,ochre)
	wall(-0.06,length+0.05,FOOT,s+0.26,0.031,0.058,holes,0x655b49)
	box(0.61,s+3.04,0,0.38,0.53,0.035,0x473d30)
	_rail(0.59,0.42,0.075,s+3.01,0.59,METAL)
	box(2.07,s+2.72,-0.035,3.54,0.86,0.23,0x7d3529)
	box(2.13,s+2.78,0.191,3.42,0.74,0.018,0xa05641)
	var sign := Label3D.new()
	sign.text = "DECOBARRO"
	sign.font_size = 60
	sign.pixel_size = 0.008
	sign.outline_size = 0
	sign.modulate = Parts.col(0xffe6a3)
	sign.position = Vector3(3.84,s+3.15,0.217)
	sign.visibility_range_end = 42
	add_child(sign)
	box(length-0.16,FOOT,0.022,0.08,y-FOOT,0.071,0x674737)

func _infill_paloma(s: float,y: float) -> void:
	_infill_shell(y,"brick_red",0.76)
	_court_walk(length)
	var holes := [Rect2(4.51,FOOT,1.0,s+2.58-FOOT)]
	_infill_window(holes,0.56,s+1.02,2.52,1.48,0.24,true,0xe0d4c7)
	_infill_window(holes,2.05,s+3.24,2.1,2.25,0.54)
	wall(-0.048,length+0.048,FOOT,y,0,0.32,holes,"brick_red")
	wall(-0.048,length+0.048,FOOT,s+0.91,0.041,0.06,holes,"brick_tostado")
	curtain_door(4.51,s+0.18,1.0,2.4,0,{"c":"aa8b7a+775c54","sw":0.07})
	box(4.45,FOOT,-0.28,1.12,s+0.18-FOOT,0.49,"slab")
	box(4.41,FOOT,0.202,1.2,s+0.09-FOOT,0.19,"slab")
	balcony(length/2,s+3.22,length-0.42,0,0.75,0x914033)
	for x in [0.37,1.76,3.15,4.54,5.93]:
		box(x,s+3.039,-0.026,0.05,0.06,0.736,0x793832)
	for x in [0.32,4.06]:
		box(x,s+2.46,0,0.095,0.19,0.17,METAL)
		box(x-0.044,s+2.52,0.155,0.18,0.198,0.17,0xe5d2af)
		box(x-0.065,s+2.701,0.135,0.23,0.057,0.21,METAL)
	_finca_wire(length,s+2.98,0.014)
	box(3.33,s+1.33,0,0.39,0.308,0.129,METAL)
	box(3.36,s+1.53,0.128,0.33,0.029,0.015,0xaca390)

func _infill_cajal(s: float,y: float) -> void:
	var key := "r"+str(0xb9a689)
	_infill_shell(y,key,0.86)
	var d := length-0.33
	var holes := [Rect2(0.16,FOOT,d,s+2.83-FOOT)]
	_infill_window(holes,0.66,s+3.34,1.23,2.19,0.92,false,0x634231)
	wall(-0.053,length+0.059,FOOT,y,0,0.31,holes,key)
	_patio_timber(0.16,d,s+2.83,0x886237,false)
	var x := 0.16+d*0.54
	for j in 2:
		box(x+j*0.86,s,-0.093,0.038,1.77,0.036,0x573d2b)
		box(x,s+0.15+j*1.6,-0.088,0.89,0.042,0.038,0x61422a)
		for k in 5:
			box(x+0.071+k*0.18,s+0.33+j*1.23,-0.094,0.023,0.023,0.022,METAL)
	balcony(length/2,s+3.31,1.73,0,0.31,METAL)
	_finca_wire(length,s+3.014,0.015)
	box(0.105,s+2.82,-0.095,d+0.11,0.086,0.14,"w"+str(0x775135))

func _infill_travesia(s: float,y: float) -> void:
	_santo_clay()
	_infill_shell(y,"santo_clay",0.73)
	var ledge := s+3.03
	var gate := length-2.94
	var holes := [Rect2(gate,FOOT,2.69,s+2.55-FOOT)]
	_finca_door(gate,2.69,s+2.55,0xd5b98b)
	for i in 8:
		box(gate+i*0.318,s+2.67,0.012,0.146,0.22,0.021,0x382921)
	# Dry brick filling the former entrance and window. The jambs are
	# still toothed and the concrete lintels remain above each opening.
	for r: Rect2 in [Rect2(0.39,FOOT,1.96,s+2.42-FOOT),Rect2(3.31,s+1.02,1.62,1.4)]:
		holes.append(r)
		box(r.position.x,r.position.y,-0.27,r.size.x,r.size.y,0.193,"brick_orange")
		box(r.position.x-0.09,r.end.y,0,r.size.x+0.18,0.102,0.038,0xd1bb9c)
		for j in 8:
			var by := r.end.y-0.27*(j+1)
			if by>r.position.y:
				box(r.position.x,by,-0.105,0.089,0.128,0.113,0xba6748)
				box(r.end.x-0.081,by,-0.105,0.081,0.128,0.113,0xbe6946)
	wall(-0.06,length+0.063,FOOT,ledge,0,0.31,holes,"santo_clay")
	holes.clear()
	var lip := 0.39
	box(0.038,ledge-0.17,-0.075,length-0.076,0.17,lip+0.136,0xbfb5a4)
	_infill_window(holes,3.86,s+4.0,1.56,1.68,1.0,false,0xf5f2e9,lip)
	_infill_window(holes,6.91,ledge+0.07,1.46,2.58,1.0,false,0xf5f2e9,lip)
	holes.append(Rect2(1.02,ledge,1.59,2.61))
	box(1.02,ledge,0.05,1.59,2.61,0.038,0x261d1b)
	for j in 11:
		var low := ledge+0.043+sin(j*1.6)*0.065
		box(1.036+0.14*j,low,0.11,0.145,ledge+2.61-low,0.07+0.028*sin(j*1.55),0x30554d if j%3 else 0x41665b)
	wall(0,length,ledge,y,lip,0.44,holes,"santo_clay")
	box(0,y-0.135,0.15,length,0.15,0.371,0xc0ad95)
	_tile_plane(PackedVector3Array([Vector3(0,y,0.16),Vector3(length,y,0.16),
		Vector3(length,y-0.075,0.55),Vector3(0,y-0.075,0.55)]))
	_finca_wire(length,ledge-0.26,0.007)
	_finca_meter(2.58)

func _infill_santo(s: float,y: float) -> void:
	var key := "r"+str(0xd0c3b3)
	_infill_shell(y,key,0.5)
	var holes := []
	for x in [0.36,length-1.11]:
		_infill_window(holes,x,s+0.91,0.87,1.35,0.86,true)
	wall(-0.056,length+0.06,FOOT,y,0,0.32,holes,key)
	wall(-0.056,length+0.06,FOOT,s+0.98,0.032,0.044,holes,"r"+str(0x9b938a))
	_arroyo_wear(0,length,0.21,0.034,0x73695d,300)
	box(-0.055,y-0.123,0.165,length+0.11,0.126,0.075,0x843d34)
	box(0.092,FOOT,0.042,0.082,y-FOOT-0.128,0.081,0x864d3b)
	for j in 3:
		box(0.08,s+0.42+j*1.18,0.032,0.11,0.045,0.11,0x49342d)

func _infill_cobo(s: float,y: float) -> void:
	_infill_shell(y,"brick_red",0.81)
	var holes := [Rect2(0.27,FOOT,0.94,s+2.37-FOOT)]
	panel_door(0.27,s,0.94,2.37,0,0x613720)
	box(0.26,FOOT,-0.21,0.96,s+0.03-FOOT,0.31,"slab")
	for x in [1.69,2.81]:
		_infill_window(holes,x,s+0.92,0.77,1.44,0.74,true,0x674538)
	_infill_window(holes,0.49,s+4.04,1.07,1.39,0.64,false,0x6a483d)
	_infill_window(holes,2.32,s+4.04,0.92,1.39,0.85)
	wall(-0.052,length+0.06,FOOT,y,0,0.32,holes,"brick_red")
	wall(-0.05,length-0.14,FOOT,s+2.69,0.028,0.053,holes,"r"+str(0xdcb995))
	wall(-0.05,length+0.064,FOOT,s+0.47,0.048,0.036,holes,"stone")
	box(-0.04,s+2.69,-0.05,length+0.08,0.17,0.112,"brick_brown")
	_finca_wire(length,s+2.66,0.013)

# The green garage fits between the enclosed stair and the barred windows
# of number 48. The gate and rail sit on the same street line as both houses.
func _infill_ruisenor(s: float,y: float) -> void:
	var white := "r"+str(0xf6f1e4)
	var gold := "r"+str(0xe2bc48)
	_infill_shell(y,white,0.64)
	var x := 0.3
	var d := 2.71
	var lintel := s+2.55
	var holes := [Rect2(x,FOOT,d,lintel-FOOT)]
	_infill_window(holes,3.54,s+1.01,1.30,1.31,0.24,true,0xe3d3b6)
	wall(0,length,FOOT,s+0.67,0,0.27,holes,gold)
	wall(0,length,s+0.67,y-0.15,0,0.27,holes,white)
	_finca_door(x,d,lintel,0x27623c)
	for a in [x-0.09,x+d]:
		box(a,FOOT,0,0.09,lintel-FOOT+0.08,0.062,0xd1ad46)
	box(x-0.09,lintel,0,d+0.18,0.085,0.062,0xcea13c)
	_finca_wire(length,y-0.29,0.013)
	_court_walk(length)
	_yard_frame(RUI_LEFT,RUI_GATE-RUI_LEFT)
	var w := RUI_LEFT.distance_to(RUI_GATE)
	var iron := 0x332e2b
	var low := _ground(w*0.5,0,0.65).y
	# Match the doorway and the foot of the stairs with a small iron gate.
	var gate := w-3.54
	for span in [Vector2(0,gate),Vector2(gate+1.26,w)]:
		var l: float = span.x
		var width: float = span.y-l
		box(l,FOOT,-0.23,width,low-FOOT,0.23,"stone")
		box(l,low,-0.27,width,0.065,0.31,0x9a583b)
		var bays := ceili(width/2.2)
		for j in bays+1:
			box(l+width*j/bays-0.027,low,-0.15,0.054,1.04,0.055,iron)
		var bars := ceili(width/0.152)
		for j in bars:
			box(l+width*(j+0.5)/bars,low+0.06,-0.13,0.023,0.94,0.025,iron)
		for level in [low+0.14,low+0.89]:
			box(l,level,-0.145,width,0.037,0.048,iron)
	box(gate,FOOT,-0.16,1.26,low-FOOT+0.04,0.073,0x873822)
	for j in 10:
		box(gate+0.062+j*0.126,low,-0.135,0.026,0.99,0.031,iron)
	box(gate,low+0.89,-0.14,1.26,0.038,0.05,iron)
	box(gate+1.06,low+0.31,-0.12,0.19,0.052,0.073,iron)
	_xf = Transform3D.IDENTITY

func _infill_house(n: int) -> void:
	var s := _ground(length*0.5,0,0.055).y
	var y := s+top
	match n:
		20: _infill_arcos(s,y)
		59: _infill_roma(s,y)
		230: _infill_paloma(s,y)
		261: _infill_cajal(s,y)
		265: _infill_travesia(s,y)
		300: _infill_santo(s,y)
		476: _infill_cobo(s,y)
		487: _infill_ruisenor(s,y)

static func _patio_plan(result: Array) -> void:
	for number in PATIO_WALLS.keys()+DETAILED_PATIOS.keys():
		var row: Array = DETAILED_PATIOS[number] if DETAILED_PATIOS.has(number) else PATIO_WALLS[number]
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var axis := a.direction_to(b)
		# Only the thickness behind the frontage is solid. Leave the existing pavement.
		_register_plot(_finca_strip(a-axis*0.02,b+axis*0.02,0.31))
		result.append({"id":"patio_manzana","number":number,"o":a,"u":axis,
			"base":MapData.height(a),"len":a.distance_to(b),"h":row[2]})

func _patio_manzana() -> void:
	var n: int = def.number
	if INFILL_HOUSES.has(n):
		_infill_house(n)
		return
	if DETAILED_PATIOS.has(n):
		_detailed_patio(n)
		return
	var r: Array = PATIO_WALLS[n]
	var key = r[3] if r[3] is String else "r"+str(r[3])
	var w := length
	var y := _ground(w*0.5,0,r[2]).y
	var l: float = r[4]
	var d: float = r[5]
	if d==0:
		_arroyo_wall(-0.04,w+0.04,r[2],key,n in [395,399])
		if n==187 or n==437:
			var count := roundi(w/2.87)
			for i in count+1:
				box(i*(w-0.18)/count,FOOT,-0.36,0.18,y-FOOT+0.055,0.414,0xad8a70 if n==437 else "brick_red")
		_patio_fittings(n,0,0,y,y)
		if n==442:
			box(0,FOOT,0,w,y-2.27-FOOT,0.024,0x887967)
		return
	var h := y-(0.12 if n in [430,431,193] else 0.24)
	if n in [21,179,264,297]:
		h = y-(0.68 if n in [21,264] else 0.47)
	box(-0.04,FOOT,-0.31,l+0.04,y-FOOT,0.31,key)
	box(l+d,FOOT,-0.31,w-l-d+0.04,y-FOOT,0.31,key)
	box(l,h,-0.31,d,y-h,0.31,key)
	if n==32:
		box(l,FOOT,-0.21,d,h-FOOT,0.08,r[6])
		for i in 13:
			box(l,i*0.21,-0.128,d,0.018,0.014,0x42241b)
		for x in [l-0.13,l+d]:
			box(x,FOOT,0,0.13,h-FOOT,0.08,0x764331)
		box(l-0.13,h,0,d+0.26,0.13,0.08,0x764331)
	elif n in [297,439]:
		_patio_timber(l,d,h,r[6],n==439)
	else:
		_finca_door(l,d,h,r[6],n in [21,29,61,75,222,430])
	if n in [29,32,61,93,224,269,297,387,482]:
		_cc_eave(w,y,0x99492c)
	else:
		box(-0.04,y,-0.38,w+0.08,0.085,0.47,0x897463)
	if n in [32,387,431,430]:
		var foot := 0x775044 if n in [32,387] else 0xb9a382
		box(0,FOOT,0,l,y-r[2]+0.62-FOOT,0.02,foot)
		box(l+d,FOOT,0,w-l-d,y-r[2]+0.62-FOOT,0.02,foot)
	if n==193:
		for j in 9:
			box(0,0.21*(j+1),0,l,0.012,0.008,0x897e70)
			for k in 20:
				box(0.42*k+0.21*(j%2),0.21*j,0,0.009,0.21,0.007,0x897e70)
	if n in [193,75]:
		_arroyo_wear(0.06 if n==193 else l+d+0.1,7.8 if n==193 else w-l-d-0.15,0.44,0.018,0x926349,n)
	if n in [224,114,430,75]:
		_finca_wire(w,y-0.22,0.012)
	if n in [224,431]:
		_finca_meter(w-0.78 if n==224 else 0.09)

	_patio_fittings(n,l,d,h,y)

func _patio_timber(l: float,d: float,h: float,colour: int,low: bool) -> void:
	var sill := _ground(l+d*0.5,0,0.06).y
	var boards := 8 if low else 10
	var pitch := d/boards
	box(l,FOOT,-0.23,d,h-FOOT,0.092,0x463124)
	for i in boards:
		var tint := colour if i%3 else (0x94724b if low else 0x784829)
		box(l+pitch*i+0.006,FOOT,-0.14,pitch-0.012,h-FOOT-0.018,0.046,tint)
		for y in [sill+0.21,h-0.23]:
			box(l+pitch*(i+0.5),y,-0.095,0.022,0.024,0.016,0x43332a)
	for x in [l,l+d-0.056]:
		box(x,FOOT,-0.106,0.056,h-FOOT,0.082,0x5c422c)
	for y in [sill+0.07,h-0.132]:
		box(l+0.04,y,-0.102,d-0.08,0.115,0.055,colour)
	var x := l+d*(0.84 if low else 0.46)
	var y := sill+(0.76 if low else 0.93)
	box(x,y,-0.096,0.08,0.18,0.044,0x352c24)
	box(x-0.084,y+0.09,-0.053,0.14,0.032,0.04,0xb0905c)

# Small fittings share the street batches. The gates are part of the wall.
func _patio_fittings(n: int,l: float,d: float,h: float,y: float) -> void:
	var w := length
	var sill := _ground(w*0.5,0,0).y
	var base_colours := {29:0x9c7658,61:0x9d503c,71:0x995e62,93:0x847765,
		135:0xb49b77,222:0x969187,269:0x778490,443:0xa27d72,482:0xc28359}
	if base_colours.has(n):
		var top_y := sill+(1.01 if n in [71,135] else 0.63)
		if d==0:
			box(0,FOOT,0,w,top_y-FOOT,0.024,base_colours[n])
		else:
			box(0,FOOT,0,l,top_y-FOOT,0.024,base_colours[n])
			box(l+d,FOOT,0,w-l-d,top_y-FOOT,0.024,base_colours[n])
	if n in [21,61,71,76,222,223,256,264,443]:
		_finca_wire(w,y-0.18,0.015)
	if n in [76,264,443]:
		_finca_wire(w,y-0.24,0.029)
	match n:
		21: # Galvanised fascia above the doors.
			box(0,h,0,w,y-h,0.048,0xc0b5a7)
			for j in 23:
				box(0.11*j,h,0.048,0.021,y-h,0.028,0x928779)
			box(0,h,0.07,w,0.047,0.05,0x745545)
		93,223,297,482:
			# Raised lintel with its own small coping.
			var trim := 0xe7d9be if n==297 else 0x9d805d
			for x in [l-0.11,l+d]:
				box(x,FOOT,0,0.11,y-FOOT+0.12,0.07,trim)
			box(l-0.11,h,0,d+0.22,y-h+0.12,0.078,trim)
			box(l-0.17,y+0.12,-0.36,d+0.34,0.075,0.59,0x93674b)
			if n==223:
				_finca_meter(l-0.93)
				_arroyo_wear(0,l-0.12,0.57,0.02,0x876846,223)
				_arroyo_wear(l+d+0.12,w-l-d-0.12,0.38,0.02,0x92755b,24)
				for j in 27:
					var z := 0.04+0.042*(j%5)
					box(l+0.08+fmod(j*1.29,d-0.15),sill+0.16+fmod(j*0.59,1.90),-0.111,0.041,z,0.008,0x80472a)
		179: # Metal grille above the solid leaves.
			box(l,h,0,d,y-h,0.011,0x383430)
			for j in 14:
				box(l+j*d/14,h,0.011,0.027,y-h,0.036,0x939089)
			box(l,h,0,d,0.041,0.043,0x65625b)
		222:
			var x := l+d+0.15
			box(x,sill+1.12,0,0.34,0.38,0.108,0x983229)
			box(x-0.024,sill+1.5,0,0.388,0.048,0.148,0x6f221d)
			box(x+0.04,sill+1.41,0.109,0.26,0.026,0.011,0x39211f)
		467:
			_finca_meter(l+d+0.32)
			box(l-0.1,h,0,d+0.2,0.11,0.08,0x988b78)
		475:
			for j in 7:
				box(l+0.14,h-0.52+j*0.056,-0.098,d-0.28,0.022,0.031,0x797871)

# The two visible cheeks, plus a lintel when the door is lower than the wall.
func _court_opening(x: float,d: float,h: float,y: float,key,depth := 0.34) -> void:
	box(-0.035,FOOT,-depth,x+0.035,y-FOOT,depth,key)
	box(x+d,FOOT,-depth,length-x-d+0.035,y-FOOT,depth,key)
	if y>h:
		box(x,h,-depth,d,y-h,depth,key)

func _court_base(x: float,d: float,h: float,key) -> void:
	box(0,FOOT,0,x,h-FOOT,0.023,key)
	box(x+d,FOOT,0,length-x-d,h-FOOT,0.023,key)

# Sloping sheet with side returns, back wall and a shaded underside.
func _court_cover(y: float,depth: float,key,span := -1.0) -> void:
	var w := length if span<0 else span
	var roof := PackedVector3Array([Vector3(-0.04,y,0.21),Vector3(w+0.04,y,0.21),
		Vector3(w+0.04,y+0.31,-depth),Vector3(-0.04,y+0.31,-depth)])
	_tile_plane(roof,false,"uralita")
	for j in range(1,4):
		_reveal(roof[(j+1)%4],roof[j],FOOT,key)
	box(0,y-0.09,-depth,w,0.08,depth,0x51483e)
	box(-0.045,y-0.09,0,w+0.09,0.094,0.22,0x756e63)
	for j in ceili(w/0.18):
		box(j*0.18,y-0.013,0.013,0.081,0.047,0.22,0xa39a8b)

func _court_diamonds(x: float,d: float,low: float,h: float,colour: int) -> void:
	var count := roundi(d/0.34)
	for i in count:
		var a := x+d*i/count
		var b := x+d*(i+1)/count
		_bar(Vector2(a,low),Vector2(b,h),-0.044,0.022,colour)
		_bar(Vector2(b,low),Vector2(a,h),-0.044,0.022,colour)
	for z in [x,x+d-0.05,x+d*0.5-0.025]:
		box(z,low,-0.085,0.05,h-low,0.062,colour)
	for y in [low,h-0.057]:
		box(x,y,-0.085,d,0.057,0.068,colour)

func _court_porch(n: int,y: float) -> void:
	var w := length
	var wood := n==25
	var metal := 0x252229 if wood else 0x304533
	var depth := 1.65 if wood else 3.25
	var floor_y := _ground(w*0.5,0,0.063).y
	var h := y-0.39
	var key := "r"+str(0xf0e3ce if wood else 0xbe9476)
	var x := 0.28 if wood else 0.16
	var d := w-2*x
	_court_opening(x,d,h,y,key,depth)
	# Recessed floor, darker away from the street. Cover the generated paving
	# inside the two vestibules without changing the walking surface outside.
	for j in 3:
		var z := -depth*j/3
		var b := -depth*(j+1)/3
		var tones := [0xc1ac91,0xab9174,0x957e68] if wood else [0x9a846e,0x766454,0x584a40]
		quad(_ground(x,z,0.106),_ground(x+d,z,0.106),_ground(x+d,b,0.106),_ground(x,b,0.106),tones[j],Vector3.UP)
	box(0,y,-depth,w,0.09,depth+0.09,0x977762)
	box(x,h,-depth,d,0.019,depth-0.05,0xb5a089 if wood else 0x584b41)
	if wood:
		# The oak leaves are well back behind the low wrought iron gate.
		var left := (w-2.57)/2
		box(0,FOOT,-depth-0.14,w,y-FOOT,0.14,0xcdb498)
		for j in 16:
			var u := left+j*0.16
			box(u,FOOT,-depth,0.15,h-FOOT-0.15,0.15,[0x93603c,0x865232,0x9b6946][j%3])
			for dy in [0.24,1.12,2.1,2.54]:
				box(u+0.06,floor_y+dy,-depth+0.15,0.034,0.037,0.02,0x39251e)
		for u in [left,left+1.25,left+2.5]:
			box(u,FOOT,-depth+0.15,0.047,h-FOOT-0.15,0.04,0x51331f)
		box(left+0.17,FOOT,-depth+0.16,0.024,floor_y-FOOT+2,0.017,0x3e291b)
		box(left+0.17,floor_y+2,-depth+0.16,1.08,0.029,0.02,0x3e291b)
		box(left+0.97,floor_y+1,-depth+0.165,0.14,0.048,0.065,0xe3bd74)
		_finca_wire(w,y-0.12,0.009)
	else:
		box(0,FOOT,-depth-0.1,w,y-FOOT,0.11,0x372d25)
		box(x,h-0.14,-0.26,d,0.14,0.26,0x833e28)
		box(x,FOOT,-0.15,0.079,h-FOOT,0.16,0x914932)
		for z in [-0.5,-1.7,-2.86]:
			box(x+0.05,h-0.105,z,d-0.1,0.085,0.09,0x684934)
		box(x,floor_y,-0.07,d,0.33,0.06,metal)
	var height := 1.47 if wood else 1.87
	_rail(x,d,-0.061,floor_y,height,metal)
	for u in [x,x+d/2,x+d-0.06]:
		box(u,floor_y-0.04,-0.082,0.06,height+0.135,0.085,metal)
	if wood:
		var count := roundi(d/0.123)
		for j in count+1:
			var u := x+j*(d-0.024)/count
			_bar(Vector2(u-0.016,floor_y+height),Vector2(u+0.012,floor_y+height+0.093),-0.012,0.031,metal)
			_bar(Vector2(u+0.04,floor_y+height),Vector2(u+0.012,floor_y+height+0.093),-0.012,0.031,metal)

func _court_shed(n: int,y: float) -> void:
	var w := length
	var sill := _ground(w/2,0,0.06).y
	var key := "r"+str(0xdcd1be)
	match n:
		58,299:
			var santa := n==58
			var x := 0.43 if santa else 0.35
			var d := 3.71 if santa else 2.92
			var h := y-0.28
			var stone := "slab" if santa else "stone"
			_court_opening(x,d,h,y,key)
			_court_base(x,d,sill+(1.34 if santa else 0.81),stone)
			_finca_door(x,d,h,0x525a5e if santa else 0x666d6a,santa)
			var win := x+d+(1.19 if santa else 0.79)
			var width := 1.54 if santa else 1.25
			box(win-0.08,sill+1.09,0.024,width+0.16,1.32,0.048,0x716356)
			box(win,sill+1.15,0.072,width,1.19,0.043,0x29343b)
			if santa:
				for j in 7:
					box(win,sill+1.69+j*0.09,0.116,width,0.084,0.03,0xaba8a0)
				_finca_meter(w-1.08)
				for u in [win+width+0.58,w-1.64]:
					box(u,FOOT,0.023,0.032,y-FOOT,0.028,0xa99c86)
			else:
				for u in [x-0.16,x+d]:
					box(u,FOOT,0.024,0.16,y-FOOT,0.025,stone)
			grille(win,sill+1.13,width,1.22,0.15,0.044)
			box(win-0.095,sill+1.058,0.02,width+0.19,0.078,0.21,0xc6b49b)
			_court_cover(y,4.85,key)
			_finca_wire(w,y-0.16,0.012)
		183,233:
			var barn := n==233
			var x := 0.26 if barn else 2.82
			var d := 3.98 if barn else 2.96
			var h := y-(1.01 if barn else 0.61)
			key = "r"+str(0xb99c7b if barn else 0xc3ac78)
			_court_opening(x,d,h,h,key)
			_finca_door(x,d,h,0x929b99 if barn else 0x53332a,true)
			box(-0.04,h,-0.31,w+0.08,0.125,0.38,0x5d4231 if barn else 0xac9469)
			box(0,h,-0.52,w,y-h,0.043,0x352f28)
			for u in [0.025,x-0.12,x+d,w-0.145]:
				box(u,h,-0.14,0.12,y-h,0.148,0x733e29 if barn else 0xb2996f)
			if barn:
				box(x+d,h-0.64,0,w-x-d,0.72,0.038,"brick_orange")
				# Folded green canvas hanging beneath the steel beam.
				for j in 9:
					var f := float(j)/9
					var g := float(j+1)/9
					var a := Vector3(x+d*f,h+0.78-0.52*f-0.09*sin(f*PI),-0.068+0.042*(j%2))
					var b := Vector3(x+d*g,h+0.78-0.52*g-0.09*sin(g*PI),-0.068+0.042*((j+1)%2))
					quad(a,b,Vector3(b.x,y-0.11,b.z),Vector3(a.x,y-0.11,a.z),0x446855 if j%2 else 0x54755d,Vector3.BACK)
			else:
				_finca_meter(x-0.85)
				box(1.04,FOOT,0,0.089,y-FOOT,0.103,0x905330)
			_court_cover(y,4.05 if barn else 3.51,key)
		186:
			var h := y-0.53
			_court_opening(0.25,2.51,h+0.34,y,"r"+str(0xc9bead))
			_finca_door(0.25,2.51,h,0x604740)
			box(0.25,h,-0.19,2.51,0.34,0.05,0x342820)
			_rail(0.25,2.51,-0.115,h,0.34,0x76504a)
			_court_cover(y,3.54,key)

func _detailed_patio(n: int) -> void:
	var w := length
	var y := _ground(w*0.5,0,top).y
	var sill := _ground(w*0.5,0,0.055).y
	match n:
		25,305:
			_court_porch(n,y)
		58,183,186,233,299:
			_court_shed(n,y)
		23,289:
			var mirador := n==289
			var x := 1.24 if mirador else 2.45
			var d := 3.17 if mirador else 2.86
			var h := y-0.44
			var low := sill+(1.99 if mirador else 0.99)
			var colour := 0x4b5a3b if mirador else 0x284b31
			_court_opening(x,d,h,y,"r"+str(0xbe9e81 if mirador else 0xc4a884))
			_court_base(x,d,sill+0.74,"brick_red" if not mirador else 0x926b55)
			_finca_door(x,d,low,colour)
			_court_diamonds(x,d,low,h,colour)
			# A small tree in the enclosed patio is visible through the grille.
			var spot_x := x+d*0.68
			var foot := _ground(spot_x,-3.81,0.1)
			box(foot.x-0.075,foot.y-0.12,foot.z-0.075,0.15,1.93,0.15,0x664630)
			_ugena_ivy(foot+Vector3(0,2.01,0),Vector3(1.13,0.98,1.08),0x667835)
			_ugena_ivy(foot+Vector3(-0.49,2.44,0.13),Vector3(0.82,0.69,0.85),0x83994a)
			_finca_wire(w,y-0.22,0.019)
			if mirador:
				for j in 3:
					box(x,low-0.07-j*0.089,-0.064,d,0.052,0.058,0x596c40)
					box(-0.035,y-0.28+j*0.133,-0.015,w+0.07,0.064,0.08+j*0.041,0x967459)
				for u in [x-0.14,x+d]:
					box(u,FOOT,0.024,0.14,h-FOOT,0.062,0xac8d6a)
				box(x-0.18,h,0,d+0.36,0.12,0.128,0x887057)
				_arroyo_wear(0,x-0.16,0.96,0.029,0x856249,19)
			else:
				box(-0.03,y,-0.36,w+0.06,0.08,0.404,0x775c44)
		36,268:
			var mill := n==36
			var x := 0.14 if mill else w-2.89
			var d := 2.34 if mill else 2.71
			var h := y-0.28
			var plaster := "r"+str(0xf2eee6 if mill else 0xc7ab85)
			_court_opening(x,d,h,y,plaster)
			_court_base(x,d,sill+(0.95 if mill else 0.69),"r"+str(0x2848a0) if mill else 0x9c785b)
			_finca_door(x,d,h,0x794736 if mill else 0x513932)
			if mill:
				box(-0.03,h,0,x+d+0.43,y-h,0.061,"brick_buff")
				for u in [0.0,x+d]:
					box(u,FOOT,0.027,0.14,h-FOOT,0.05,"brick_buff")
				box(x+d+0.15,FOOT,0,0.10,y-FOOT,0.081,0xe7d6bc)
			else:
				box(x-0.16,FOOT,0.03,0.16,h-FOOT,0.14,0xa49981)
				box(x-0.22,h,0,d+0.4,0.099,0.22,0x818478)
				_arroyo_wear(0,x-0.2,0.37,0.029,0x786952,268)
			box(-0.04,y,-0.34,w+0.08,0.075,0.45,0xa09078)
			_finca_wire(w,y-0.13,0.016)
		178: # A chain-link fence across the vacant lot, not a solid wall.
			_chain_material()
			for i in 4:
				var u := 0.032+(w-0.064)*i/3
				var fy := _ground(u,0,0.03).y
				box(u-0.032,FOOT,-0.073,0.064,fy-FOOT+1.98,0.074,GALV)
				box(u-0.11,fy-0.14,-0.18,0.22,0.24,0.215,0xa69985)
				if i<3:
					var v := 0.032+(w-0.064)*(i+1)/3
					var a := _ground(u,-0.034,0.036)
					var b := _ground(v,-0.034,0.036)
					_yard_net(a,b,1.88,0.16)
					_bar(Vector2(u,a.y+1.88),Vector2(v,b.y+1.88),-0.01,0.036,GALV)
			# The lot angles away from the fence along the two party walls.
			_mats["monjas_soil"] = W._tmat(0x947156,"earth",1.56)
			_tools["monjas_soil"] = Acc.new()
			for j in 5:
				var z := -0.058-1.42*j
				var a := -z*0.147
				var b := a+1.42*0.147
				quad(_ground(a,z,0.123),_ground(a+w,z,0.123),
					_ground(b+w,z-1.42,0.123),_ground(b,z-1.42,0.123),"monjas_soil",Vector3.UP)
				var dx := w+0.18*j-0.29
				box(dx,FOOT,z-1.42,0.22,sill-FOOT+0.71+0.22*j,1.43,"brick_red")
			for j in 16:
				var z := -0.6-fmod(j*0.73,3.8)
				var u := 0.29-0.15*z+fmod(j*1.337,w-1.11)
				box(u,_ground(u,z,0.094).y,z,0.19+0.042*(j%3),0.096+0.034*(j%4),0.17,0xa46b47 if j%2 else 0x937656)
			for j in 5:
				var c := _ground(1.23+0.74*j,-2.38-0.59*(j%3),0.21)
				_ugena_ivy(c,Vector3(0.35,0.23,0.27),0x757333)
		251:
			var d := (w-0.92)*0.5
			for u in [0.0,0.29+d,w-0.29]:
				var span := 0.34 if u>0.1 and u<w-0.4 else 0.30
				box(u,FOOT,-0.32,span,y-FOOT,0.32,0xf2e5d9)
				box(u,FOOT,0,span,sill+0.61-FOOT,0.028,0xa46d51)
			box(0,y-0.29,-0.32,w,0.29,0.32,0xefe9e1)
			_finca_door(0.29,d,y-0.29,0x923632)
			_finca_door(w-0.29-d,d,y-0.29,0x44332f)
			box(-0.05,y,-0.34,w+0.10,0.08,0.46,0x9e8a73)
			_rail(0.07,w-0.14,-0.11,y+0.065,1.28,0x4d4643)
			for j in 4:
				box(0.06+j*(w-0.19)/3,y,-0.124,0.066,1.41,0.072,0x453731)
		280:
			# The two garages are already present on either side of the blue door.
			var x := 1.74
			_court_opening(x,0.92,y-0.52,y,"r"+str(0xb9a183))
			_finca_door(x,0.92,y-0.52,0x346798)
			_court_base(x,0.92,sill+0.44,"stone")
			for j in 2:
				box(x-0.12+j*1.14,FOOT,0,0.10,y-FOOT-0.48,0.053,0xccb38f)
			box(x-0.14,y-0.52,0,1.21,0.09,0.09,0xd3c1a8)
			_cc_eave(w,y,0x9a7757)
		313:
			var gate := w-2.81
			var plaster := "r"+str(0xf1e6d7)
			_court_opening(gate,2.61,y-0.14,y,plaster)
			_court_base(gate,2.61,sill+0.52,0x854833)
			_finca_door(gate,2.61,y-0.14,0x533732)
			box(0,FOOT,0.026,1.98,y-FOOT+0.37,0.09,plaster)
			box(0.33,sill,0.119,1.22,2.38,0.051,0x453126)
			grille(0.34,sill,1.2,2.38,0.17,0.022)
			box(0.18,sill+2.38,0.09,1.58,0.13,0.16,0x974f32)
			box(-0.04,y+0.37,-0.35,2.09,0.106,0.65,0x84472d)
			_cc_eave(w,y,0x9e5e3b)
		397:
			var x := 1.49
			var d := 1.04
			var h := y-0.63
			_court_opening(x,d,h,y,"brick_buff")
			_court_base(x,d,sill+0.62,"stone")
			_finca_door(x,d,h,0x573025,false,true)
			for u in [x-0.15,x+d]:
				box(u,FOOT,0.024,0.15,h-FOOT,0.126,0xc1a37c)
			box(x-0.19,h,0,d+0.38,0.15,0.168,0xbca17b)
			for u in ceili(w/0.305):
				box(u*0.305,y-0.19,0,0.15,0.16,0.13,0xc89060)
			box(-0.04,y-0.04,-0.37,w+0.08,0.11,0.58,0xc99c71)
			_cc_eave(w,y+0.07,0xae6d45)
		440:
			var x := 3.24
			var d := 3.22
			_court_opening(x,d,y,y,0xd0b48d)
			_finca_door(x,d,y,0xb0afaa,true)
			for side in [[0.0,x],[x+d,w]]:
				var a: float = side[0]
				var b: float = side[1]
				for j in 12:
					var t := y-j*0.225
					box(a,t,0,b-a,0.011,0.009,0xe3cda9)
					for k in ceili((b-a)/0.54):
						var u := a+k*0.54+(j%2)*0.27
						if u<b-0.02:
							box(u,t-0.225,0,0.012,0.225,0.008,0xe3cda9)
				box(a,y,-0.36,b-a,0.077,0.45,0xa1845d)
			for u in [x-0.16,x+d]:
				box(u,FOOT,0.01,0.16,y-FOOT+0.096,0.092,0xe3cca8)

func _plot_top(p: Vector2) -> Vector3:
	return Vector3(p.x,top-p.y*(0.047 if def.number==336 else 0.095),p.y)

func _street_plot() -> void:
	var number: int = def.number
	var rear: Array = def.rear
	var left: Vector2 = rear.front()
	var right: Vector2 = rear.back()
	var gate: Vector2 = def.gate
	var plaster := "r"+str({407:0xeee7d4,156:0xc2ac8b,121:0xc4b49f,117:0xcbbca3,131:0xb8aa98}.get(number,0xe3d8c2))
	var finish := "brick_red" if number in [308,336] else plaster
	var tiled := number in [117,308]
	var a := _plot_top(Vector2.ZERO)
	var b := _plot_top(Vector2(length,0))
	var c := _plot_top(right)
	var d := _plot_top(left)
	footprint_area = absf(length*right.y+right.cross(left))*0.5
	_tile_plane(PackedVector3Array([a,b,c,d]),false,"tiles" if tiled else "uralita")
	var side := "brick_pardo" if number==121 else finish
	_reveal(a,d,FOOT,side)
	_reveal(c,b,FOOT,side)
	_reveal(d,c,FOOT,finish)
	var holes := []
	if gate != Vector2.ZERO:
		var opening := Rect2(gate.x,FOOT,gate.y-gate.x,3.23-FOOT)
		holes.append(opening)
		_plot_gate(opening)
	if tiled:
		_roof_edge(top,0.22,true)
	else:
		box(0,top-0.085,-0.01,length,0.09,0.23,"uralita")
		box(0,top-0.17,0.18,length,0.094,0.088,0x64594e)
		var pipe := length-0.19
		box(pipe,FOOT,0.048,0.08,top-FOOT-0.15,0.09,0x70695e)
		for y in [0.35,1.8,top-0.42]:
			box(pipe-0.02,y,0.04,0.12,0.05,0.112,METAL)
	match number:
		407: _rafael_home(holes)
		156: _rafael_barn(holes)
		121: _clavel_store(holes)
		336: _triunfo_store()
		117: _benito_store(holes)
		131: _rafael_garage(gate)
		308: _silos_store(holes)
	wall(0,length,FOOT,top,0,0.29,holes,finish)

func _plot_gate(opening: Rect2) -> void:
	var x := opening.position.x
	var w := opening.size.x
	var h := opening.end.y
	var colour: int = {407:0x724524,117:0x57321f,131:0x323834,308:0x184338}[def.number]
	# Back the recessed doors down to the terrain even on sloping pavements.
	box(x,FOOT,-0.28,w,h-FOOT,0.03,_dark(colour))
	match def.number:
		407:
			plank_doors(x,w,h,0,colour)
		117:
			studded_doors(x,0,w,h,0,colour)
		131:
			sheet_door(x,0,w,h,0,colour,0.12)
		308:
			sheet_door(x,0,w,h,0,colour,w/8.0)
			box(x,0.18,-0.165,w,0.16,0.025,_dark(colour))
	var mid := x+w*0.5
	for handle in [mid-0.16,mid+0.12]:
		box(handle,1.08,-0.206,0.046,0.19,0.10,0x211e1a)
	box(x-0.14,h,0.008,w+0.28,0.16,0.082,colour)
	for sx in [x-0.12,opening.end.x]:
		box(sx,FOOT,0.008,0.12,h-FOOT,0.07,colour)
	_driveway(x,w,0.29)

func _rafael_home(holes: Array) -> void:
	# A low house in the style of its two neighbours. No front photo survives
	# in the local record.
	for x in [0.73,10.36,12.41]:
		var light := Rect2(x,1.04,1.25,1.44)
		holes.append(light)
		_grated_light(light,0,0.55 if x<1 else 0.30,0x715038)
		box(x-0.16,2.65,0,1.57,0.084,0.13,0x98603f)
	holes.append(Rect2(2.83,FOOT,1.23,2.51-FOOT))
	wood_door(2.83,0,1.23,2.13,-0.19,0x775033)
	_driveway(2.83,1.23,0.26)
	for span in [[0,2.83],[4.06,4.52],[9.90,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.63-FOOT,0.045,"stone")
		box(span[0],0.61,0,span[1]-span[0],0.075,0.064,0x786656)
	_cab(2.30,1.09,0.34,0.4)
	box(0,top-0.36,0,length,0.12,0.08,0xd4b393)

func _rafael_barn(holes: Array) -> void:
	holes.append(Rect2(9.56,FOOT,3.01,3.13-FOOT))
	plank_doors(9.56,3.01,3.13,0,0x593520)
	_driveway(9.56,3.01,0.27)
	for span in [[0,9.56],[12.57,length]]:
		box(span[0],FOOT,0,span[1]-span[0],0.28-FOOT,0.019,"r"+str(0x9e886e))
	box(9.37,3.13,0,3.39,0.11,0.09,0x694129)
	for i in 14:
		box(0.18+i*1.03,top-0.19,0,0.069,0.112,0.2,0x574438)
	box(3.21,top-0.41,0,0.058,0.33,0.15,METAL)
	box(3.16,top-0.44,0.08,0.155,0.11,0.13,0xd6c696)

func _clavel_store(holes: Array) -> void:
	var green := 0x375845
	holes.append(Rect2(0.95,FOOT,2.88,3.08-FOOT))
	_sheet_gate(0.95,2.88,3.08,green)
	var light := Rect2(4.79,1.15,1.25,1.39)
	holes.append(light)
	_grated_light(light,0,0.79,green)
	box(0.81,3.08,0,3.16,0.125,0.09,0x7d6853)
	box(3.83,FOOT,0,length-3.83,0.33-FOOT,0.017,"r"+str(0xa38d76))
	box(0,top-0.33,0,length,0.097,0.062,0x846e5c)
	_cab(4.06,0.67,0.36,0.46)

func _triunfo_store() -> void:
	# The street sees the long blind wall. The two high vents face the lot.
	box(0,FOOT,0,length,0.31-FOOT,0.037,"r"+str(0xb4a38c))
	box(0,top-0.39,0,length,0.19,0.045,0x9c5841)
	for x in [0.05,4.9,10.4,length-0.36]:
		box(x,0.31,0,0.21,top-0.7,0.062,"brick_red")
	var end: Vector2 = def.rear.back()
	var side := (end-Vector2(length,0)).normalized()
	_xf = Transform3D(Basis(Vector3.UP,atan2(-side.y,side.x)),Vector3(length,0,0))
	for x in [8.44,12.22]:
		box(x,3.70,0.005,0.74,0.68,0.019,0x2d2822)
		box(x-0.08,3.62,0.008,0.90,0.08,0.09,0xd4b393)
		for j in 3:
			box(x+0.16+j*0.18,3.70,0.026,0.025,0.68,0.03,METAL)
	_xf = Transform3D.IDENTITY

func _benito_store(holes: Array) -> void:
	var light := Rect2(5.96,1.02,1.69,1.52)
	holes.append(light)
	_grated_light(light,0,0.81,0x5d493b)
	box(0.48,3.39,0,4.79,0.12,0.096,0xa49276)
	box(5.08,FOOT,0,length-5.08,0.37-FOOT,0.025,"r"+str(0xa4947b))
	_cab(0.13,1.28,0.36,0.45)

func _rafael_garage(gate: Vector2) -> void:
	box(gate.x-0.09,3.43,0,gate.y-gate.x+0.18,0.34,0.087,0x363933)
	for j in 4:
		box(gate.x,3.45+j*0.078,0.086,gate.y-gate.x,0.023,0.021,0x585a51)
	_cab(0.016,1.48,0.19,0.35)

func _silos_store(holes: Array) -> void:
	holes.append(Rect2(1.48,FOOT,1.06,2.44-FOOT))
	_sheet_gate(1.48,1.06,2.44,0xc4b887)
	for span in [[1.29,1.44,2.44],[3.02,4.39,3.42]]:
		box(span[0],span[2],0,span[1],0.13,0.072,0xa38c71)
	box(0,2.78,0,1.44,0.14,0.045,0xa58a69)
	box(0,FOOT,0,1.48,0.22-FOOT,0.022,0x8c6e5a)

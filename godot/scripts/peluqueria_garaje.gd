extends "res://scripts/moda_local.gd"
## Calle Real. Shop and neighbouring metal garage share a brick lintel.
const INSIDE := Vector2(2150,1740)
const TEAL := 0x28514d
const GOLD := 0xf2ce8d
const OAK := 0x583a33

func build_shop(world,hd: Dictionary) -> void:
	W = world
	id = "pelu"
	name = "PeluqueriaGaraje"
	parcel = hd.id
	W.add_child(self)
	var a := Vector2(hd.o[0],hd.o[1])
	var axis := Vector2(hd.u[0],hd.u[1]).normalized()
	var normal := Vector2(-axis.y,axis.x)
	var mid := a+axis*3.53
	door = mid+normal*.09
	face(a,a+axis,MapData.foot(mid+normal*.32))
	display = Node3D.new()
	shutter = Node3D.new()
	add_child(display)
	add_child(shutter)
	display.visible = false
	_emitter("window",0x253339,0x96826b)
	_emitter("strip",0xe2dece,0xffe6c6)
	_emitter("sign",0x453332,0xffd393)
	_tiles(float(hd.base)+3.0-_xf.origin.y)
	# Two lines of individual letters with offset shadows, like the old sign.
	for row in [["Peluquería",1.24,2.77,.00431],["Garaje",1.96,2.49,.00466]]:
		var pos := Vector3(row[1],row[2],.109)
		_text(row[0],pos+Vector3(.019,-.02,-.029),78,0x897a74,row[3])
		_sign(row[0],pos,78,0x403633,row[3])
	box(.98,3.012,.045,.045,.046,.277,OAK)
	box(.817,2.97,.264,.38,.064,.125,"sign")
	box(.838,2.951,.273,.33,.021,.107,"strip")
	# The deep display contains a blind, products and a plant.
	box(.55,.28,-.43,1.68,1.96,.14,"window")
	box(.53,.229,-.38,1.72,.079,.52,0xcac1b2)
	for x in [.545,2.159]:
		box(x,.253,-.39,.082,1.976,.47,OAK)
	box(.55,2.167,-.39,1.68,.082,.48,OAK)
	for i in 12:
		box(.628,2.08-.067*i,-.039,1.53,.061,.045,0xe6dbbc)
	for x in [.83,1.94]:
		box(x,1.34,.009,.009,.81,.009,0xc1ac8d)
	# Glass door with an overhead light, a brass pull and two notices.
	box(2.91,-.028,-.22,1.421,2.617,.221,OAK)
	box(2.975,2.255,.002,1.29,.274,.021,"window")
	for x in [2.979,3.549]:
		box(x,.083,.002,.495 if x<3.5 else .712,2.088,.03,"window")
		box(x,.085,.033,.495 if x<3.5 else .712,.232,.029,0x755446)
		box(x+.037,.49,.034,.027,1.45,.006,0x627273)
	# Slivers of reflected sky in the dark glass.
	for x in [3.053,3.653]:
		for offset in [0.0,.085]:
			bar(Vector3(x,1.716+offset,.039),Vector3(x+.341,2.042+offset,.039),.021,.009,0x686966)
	box(3.488,.91,.032,.048,.475,.107,0xc39154)
	box(2.895,-.053,-.08,1.473,.094,.269,0xc7b99f)
	_poster()
	_commit()
	# Only the lit display and open sign are exchanged at closing time.
	box(.65,.815,-.29,1.497,.042,.34,0xbc996b)
	for i in 6:
		var x := .746+i*.234
		var h := .195+.047*(i%3)
		drum(Vector3(x,.857,-.154),.075,.061,h,[TEAL,0xb85d40,0xfff3d9][i%3],10)
		drum(Vector3(x,.857+h,-.154),.034,.034,.051,GOLD,8)
		box(x-.044,.92,-.095,.088,.08,.014,0xffeac8)
	for i in 3:
		box(1.48,.309+i*.123,-.21,.518,.11,.258,[TEAL,0xd18d6a,0xfff0d7][i])
	drum(Vector3(1,.31,-.129),.117,.167,.196,0xb35e42,12)
	for i in 6:
		bar(Vector3(1,.482,-.129),Vector3(.81+i*.075,.756-absf(i-2.5)*.064,-.107),.065,.044,0x52835f)
	box(.64,2.132,-.237,1.509,.026,.097,"strip")
	box(3.588,.716,.048,.613,.163,.025,TEAL)
	var open_label := _text("ABIERTO",Vector3(3.893,.8,.079),52,0xffefcf,.0021)
	open_label.reparent(display,false)
	_commit_merged(display)
	_lamp(1.28,2.32,2.72)
	# A cream blind in the window and a bronze shutter in front of the door.
	for i in 15:
		box(.628,.304+.068*i,-.039,1.53,.064,.045,0xd8ccb0)
	for i in 24:
		box(2.916,.043+.105*i,.146,1.402,.102,.026,0x68544d if i%2 else 0x77615a)
	box(2.913,.04,.173,1.408,.079,.026,OAK)
	box(3.44,.138,.176,.389,.072,.036,0x403432)
	_commit_merged(shutter)
	home()
	dentro = Room.new()
	dentro.build(W,id,INSIDE,door,normal,TEAL,GOLD)
	dentro.out_spawn = mid+normal*.784
	refresh()

func _print_disc(p: Vector3,r: float,col: int,ratio := 1.0) -> void:
	p.z = .086+(p.z-.087)*.115
	for i in 16:
		var a := Vector2.from_angle(i*TAU/16)*r
		var b := Vector2.from_angle((i+1)*TAU/16)*r
		tri(p,p+Vector3(a.x,a.y*ratio,0),p+Vector3(b.x,b.y*ratio,0),col,Vector3.BACK)

func _poster() -> void:
	box(3.61,1.05,.049,.588,.742,.018,0xf6e9ce)
	box(3.64,1.13,.069,.521,.545,.015,0xdda698)
	_print_disc(Vector3(3.88,1.421,.087),.191,0x5e2a24,1.16)
	_print_disc(Vector3(3.987,1.418,.139),.121,0xf7c69a,1.19)
	_print_disc(Vector3(3.849,1.545,.151),.133,0x5e2a24,.74)
	_print_disc(Vector3(4.043,1.441,.248),.014,OAK)
	_print_disc(Vector3(3.915,1.35,.235),.022,GOLD)
	_text("COLOR",Vector3(3.903,1.113,.105),46,TEAL,.00221)
	box(3.746,1.882,.05,.472,.202,.019,0xf9eedf)
	_text("CITA PREVIA",Vector3(3.978,1.982,.076),42,OAK,.00151)

func _tiles(top: float) -> void:
	# Clip the honeycomb around the window and door, keeping one grid across the joints.
	for r: Rect2 in [Rect2(.01,-.33,.54,top+.33),Rect2(.55,-.33,1.68,.59),Rect2(.55,2.23,1.68,top-2.23),
			Rect2(2.23,-.33,.68,top+.33),Rect2(2.91,2.58,1.42,top-2.58),Rect2(4.33,-.33,.28,top+.33)]:
		box(r.position.x,r.position.y,-.32,r.size.x,r.size.y,.372,0x978c88)
		var clip := PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
		for i in range(floori(r.position.x/.234),ceili(r.end.x/.234)+1):
			for j in range(-2,ceili(top/.2702)+1):
				var center := Vector2(i*.234,(j+(i%2)*.5)*.2702)
				if not r.grow(.16).has_point(center):
					continue
				var hex := PackedVector2Array()
				for k in 6:
					hex.append(center+Vector2.from_angle(k*PI/3)*.152)
				for poly in Geometry2D.intersect_polygons(hex,clip):
					var col: int = [0xdad1cf,0xd3caca,0xe2dbd7,0xdcd6d1][posmod(i*13+j*3+i*j,4)]
					for k in range(1,poly.size()-1):
						tri(Vector3(poly[0].x,poly[0].y,.057),Vector3(poly[k].x,poly[k].y,.057),Vector3(poly[k+1].x,poly[k+1].y,.057),col,Vector3.BACK)

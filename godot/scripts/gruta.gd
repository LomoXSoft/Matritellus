extends "res://scripts/moda_local.gd"
## White, single-storey extension in front of the former garage on Mirasierra.
const INSIDE := Vector2(2150,1800)
const DEPTH := 2.48
const WIDTH := 3.43
const CHALK := 0xfffcf4
const RAILING := 0x763027
const INK := 0x1e2228
const COPPER := 0xd99560
const ALU := 0xe6e4dc
const BLACK := 0x12141a

func open_at(day: int,hour: float) -> bool:
	return golismeo() or (day < 6 and hour >= 10 and hour < (14.5 if day==5 else 14.0))

func build_shop(world,hd: Dictionary) -> void:
	W = world
	id = "gruta"
	name = "LaGruta"
	parcel = hd.id
	var u := Vector2(hd.u[0],hd.u[1]).normalized()
	var normal := Vector2(-u.y,u.x)
	var a := Vector2(hd.o[0],hd.o[1])
	door = a+u*1.72+normal*DEPTH
	level = MapData.foot(door+normal*.38)
	transform = Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(normal.x,0,normal.y)),Vector3(a.x,level,a.y))
	W.add_child(self)
	display = Node3D.new()
	shutter = Node3D.new()
	add_child(display)
	add_child(shutter)
	display.visible = false
	_emitter("window",0x293740,0x928373)
	_emitter("strip",0xf4eece,0xffdda3)
	_emitter("sign",0x222228,0x944f2b)
	_extension()
	_patio(hd.len)
	_commit()
	_window()
	_commit_merged(display)
	_lamp(1.72,2.38,2.24)
	lamps[0].position.z = DEPTH+.29
	for i in 24:
		box(.415,.018+i*.101,DEPTH-.037,2.60,.099,.039,0xb7b9b8 if i%2 else 0xc3c4c0)
	box(.407,.012,DEPTH,2.616,.066,.029,INK)
	box(1.615,.127,DEPTH,.214,.045,.02,0x494549)
	_commit_merged(shutter)
	# One continuous limit shared by the glass, gate and front railings.
	solid(Vector3(hd.len*.5,1.08,DEPTH*.5),Vector3(hd.len,2.76,DEPTH))
	var ring := PackedVector2Array([a,a+u*hd.len,a+u*hd.len+normal*DEPTH,a+normal*DEPTH])
	MapData.outlines.append(ring)
	MapData.keep_walk_clear(ring)
	dentro = Room.new()
	dentro.build(W,id,INSIDE,door,normal,INK,COPPER)
	dentro.out_spawn = door+normal*.79
	refresh()

func _extension() -> void:
	box(0,-.54,-.055,WIDTH,3.54,DEPTH-.435,"white")
	for x in [0.0,WIDTH-.414]:
		box(x,-.54,DEPTH-.52,.414,3.54,.52,"white")
	box(0,2.453,DEPTH-.515,WIDTH,.553,.52,"white")
	box(.395,-.499,DEPTH-.51,2.64,.521,.547,"granite")
	box(-.065,2.982,-.08,WIDTH+.13,.088,DEPTH+.188,ALU)
	# Row of curved tile ends, white jambs and transom.
	for i in 20:
		var x := .027+i*.178
		for j in 6:
			var a := PI*j/6
			var b := PI*(j+1)/6
			var p := Vector3(x+.089*cos(a),3.067+.064*sin(a),DEPTH+.122)
			var q := Vector3(x+.089*cos(b),3.067+.064*sin(b),DEPTH+.122)
			quad(p,q,q+Vector3.FORWARD*.47,p+Vector3.FORWARD*.47,0xaa5432,Vector3(0,sin(a),0)+Vector3.RIGHT*cos(a))
			tri(Vector3(x,3.064,p.z),p,q,0x87331e,Vector3.BACK)
	box(.405,.02,DEPTH-.51,2.62,2.44,.037,"window")
	for x in [.414,1.087,2.251,2.923]:
		box(x,.022,DEPTH-.176,.092,2.435,.086,CHALK)
	for y in [.023,2.061,2.38]:
		box(.411,y,DEPTH-.174,2.606,.082,.086,CHALK)
	box(2.242,.845,DEPTH-.08,.028,.491,.081,ALU)
	for y in [.828,1.34]:
		box(2.188,y,DEPTH-.102,.092,.03,.066,ALU)
	bar(Vector3(2.211,.842,DEPTH-.033),Vector3(2.211,1.345,DEPTH-.033),.044,.044,CHALK)
	# Keep the original white fascia and a small studio mark.
	box(.624,2.512,DEPTH+.006,2.181,.402,.047,"sign")
	_sign("L A   G R U T A",Vector3(1.714,2.776,DEPTH+.06),64,CHALK,.00359)
	_sign("H A I R   S T U D I O",Vector3(1.714,2.59,DEPTH+.06),42,COPPER,.00247)
	box(3.128,1.054,DEPTH,.228,.329,.092,0x992d21)
	box(3.148,1.296,DEPTH+.093,.188,.024,.01,BLACK)
	box(3.178,1.161,DEPTH+.094,.128,.052,.009,ALU)
	box(3.173,1.635,DEPTH,.119,.182,.039,INK)
	box(3.21,1.673,DEPTH+.04,.043,.036,.012,CHALK)
	# Air conditioner above the gate, set back against the original wall.
	box(3.554,2.565,.045,.854,.512,.383,ALU)
	for i in 10:
		box(3.604,2.651+i*.034,.428,.442,.014,.021,0x5d5b5e)
	box(4.197,2.964,.429,.123,.039,.018,BLUE_GREY)

const BLUE_GREY := 0x40535f

func _window() -> void:
	# Two lit niches behind the fixed panes and a glimpse of a barber chair.
	box(.463,2.343,DEPTH-.258,2.498,.031,.087,"strip")
	for x in [.51,2.358]:
		for j in 3:
			var y := .47+j*.448
			box(x,y,DEPTH-.404,.548,.035,.192,COPPER)
			for i in 3:
				var p := Vector3(x+.079+i*.178,y+.035,DEPTH-.309)
				var h := .122+.037*((i+j)%3)
				drum(p,.057,.056,h,[INK,CHALK,BLUE_GREY][(j+i)%3],8)
				drum(p+Vector3.UP*h,.033,.031,.041,BLACK,8)
				box(p.x-.038,p.y+.046,p.z+.05,.076,.043,.009,COPPER)
	box(1.263,.71,DEPTH-.416,.895,1.211,.066,0x707c81)
	box(1.291,.741,DEPTH-.345,.838,1.14,.025,0x34404b)
	for i in 2:
		bar(Vector3(1.342+i*.081,1.332,DEPTH-.31),Vector3(1.597+i*.081,1.767,DEPTH-.31),.027,.01,0x55666a)
	box(1.328,.645,DEPTH-.302,.772,.59,.131,BLACK)
	box(1.437,1.278,DEPTH-.28,.554,.14,.109,INK)
	box(1.673,.094,DEPTH-.29,.078,.561,.08,ALU)
	box(1.39,.084,DEPTH-.296,.641,.043,.103,ALU)
	box(1.484,1.552,DEPTH-.131,.462,.134,.044,INK)
	var tag := _text("ABIERTO",Vector3(1.716,1.62,DEPTH-.08),48,CHALK,.00184)
	tag.reparent(display,false)

func _patio(end: float) -> void:
	# Fence on a rendered red plinth, closed gate and return at the party line.
	box(WIDTH,-.296,0,end-WIDTH,.336,DEPTH-.058,"granite")
	box(WIDTH,-.441,DEPTH-.152,end-WIDTH,.795,.142,RAILING)
	box(end-.13,-.39,.015,.13,1.51,DEPTH-.07,"white")
	for x in [WIDTH,4.817,end-.157]:
		box(x,-.144,DEPTH-.17,.147,1.435,.184,"white")
		box(x-.019,1.28,DEPTH-.188,.185,.053,.213,ALU)
	for bounds in [[WIDTH+.142,4.818],[4.964,end-.15]]:
		var span: float = bounds[1]-bounds[0]
		for y in [.364,1.307]:
			box(bounds[0],y,DEPTH-.104,span,.043,.047,RAILING)
		var count := ceili(span/.139)
		for j in count:
			var x: float = bounds[0]+span*(j+.5)/count
			box(x-.012,.369,DEPTH-.089,.024,1.081,.027,RAILING)
			tri(Vector3(x-.03,1.42,DEPTH-.059),Vector3(x+.03,1.42,DEPTH-.059),Vector3(x,1.508,DEPTH-.059),RAILING,Vector3.BACK)
	for x in [WIDTH+.152,4.764]:
		box(x,.046,DEPTH-.133,.048,1.445,.082,RAILING)
	box(4.622,1.003,DEPTH-.052,.154,.032,.082,BLACK)

extends Node3D
## The Eufrasia's room that night (chapter 20): a closed set over the house, the same room with the same measures
## (casa_dentro.gd: 6 x 6 m, the door in the wall at z = 0, +Z into the room), full of furniture. One set and two
## cameras: hers, on a shelf over the bed's head and looking at the door (the tape), and the memory's, in the room.
## The plan is guion/fable/mision_20_salon.png: the telly and the wing chair are out of what her camera takes and in
## what the mirror over the sideboard gives back. FIRST PASS, written without seeing it: places, sizes and the mirror's
## picture are to be checked with a photo from EYE.
const Fair = preload("res://scripts/feria_mazo.gd")
const Room = preload("res://scripts/casa_dentro.gd")
const LOOK := {"hat":"bun","eyes":8,"eye_color":2759700,"brows":6,"brow_color":4733492,"face":0,"nose":2,"glasses":1,
	"earrings":5,"pendant":3,"toquilla":1776415,"scale":0.9,"skin":16763277,"hair":15721680,"top":34,"shirt":6956083,
	"shoe_type":11,"shoes":6956083}       # (guion/fable/figuras/looks.json "eufrasia_noche": approved 25 Dec 2026)
const EYE := Vector3(-0.7,1.92,5.82)       # her camera
const AIM := Vector3(0.25,1.2,0.0)         # ...and what it looks at: the door, the mirror at its right
const MIRROR := Vector3(1.1,1.56,0.035)    # the middle of the glass
const GLASS := Vector2(0.8,0.6)
const TV := Vector3(2.45,0.0,5.62)
const CHAIR := Vector3(2.3,0.0,4.4)
const WOOD := 0x5a3a22
const DARK := 0x40281a
var seated
var stood
var glow: OmniLight3D
var screen: MeshInstance3D
var view: SubViewport
var pieces := {}                            # chapter 21: what each thing is made of, to take it out of the room
var _piece_name := ""
var _piece_from := 0
var people := {}                            # ...the figures it puts in, by name
var walkers := []                           # ...and those on their way: [figure, points, speed, gone at the end]
var dark: MeshInstance3D
var cloth: MeshInstance3D
var sun: OmniLight3D
var frozen := false                         # nobody moves (the room as they found it)
var things := {}                            # loose things put in for a plan, by name
var still := false                          # the film came back: she does not move any more
var t := 0.0

func box(x: float,y: float,z: float,w: float,h: float,d: float,colour: int) -> MeshInstance3D:
	return Fair.part(self,"box",colour,Vector3(x,y,z),Vector3(w,h,d))

func flat(at: Vector3,size: Vector2,colour: Color,face := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	m.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = colour
	m.material_override = mat
	add_child(m)
	m.position = at
	m.rotation.y = face
	return m

func build(g) -> void:
	g.add_child(self)
	global_position = g.casa.global_position+Vector3.UP*64
	var half: float = Room.HALF
	var deep: float = Room.D
	var tall: float = Room.TALL
	box(0,-0.05,deep/2,half*2,0.1,deep,0x9a6a4a)                         # the floor, of baked clay
	box(0,tall+0.05,deep/2,half*2,0.1,deep,0xd8d2c2)
	for band in [[0.0,0.95,0x2f4f9a],[0.95,tall,0xece8dc]]:               # the walls: blue below, whitewash above
		var y: float = (band[0]+band[1])/2
		var h: float = band[1]-band[0]
		box(0,y,-0.05,half*2,h,0.1,band[2])
		box(0,y,deep+0.05,half*2,h,0.1,band[2])
		for side in [-1,1]:
			box(side*(half+0.05),y,deep/2,0.1,h,deep,band[2])
	_piece("puerta")
	box(-0.05,1.075,0.02,1.04,2.15,0.04,WOOD)                             # the street door, shut
	_piece("")
	for x in [-0.62,0.52]:
		box(x,1.125,0.03,0.1,2.25,0.06,0x4a2e1c)
	box(-0.05,2.2,0.03,1.24,0.1,0.06,0x4a2e1c)
	_piece("puerta")
	box(0.36,1.07,0.06,0.05,0.14,0.04,0x26262a)
	_piece("aparador")
	# her sideboard (the one of chapter 13, with its odd handle) and, over it, the mirror
	box(1.5,0.45,0.27,1.6,0.9,0.5,0x6f3d28)
	box(1.5,0.91,0.27,1.68,0.04,0.56,DARK)
	for i in 3:
		box(1.0+0.5*i,0.62,0.53,0.46,0.34,0.02,0x7c4630)
		box(1.0+0.5*i,0.62,0.55,0.1,0.03,0.03,0xd9b35a if i==1 else 0x26262a)
	_piece("espejo")
	var frame := box(MIRROR.x,MIRROR.y,0.012,GLASS.x+0.12,GLASS.y+0.12,0.024,DARK)
	_mirror()
	_piece("")
	# the bed and the wardrobe, where they are today
	box(-0.7,0.28,deep-1.03,1.74,0.5,2.05,0xd9cdb4)
	box(-0.7,0.56,deep-1.03,1.78,0.08,2.09,0xb8a888)
	box(-0.7,0.75,deep-0.05,1.8,1.5,0.08,WOOD)
	box(-0.7,1.74,deep-0.14,0.5,0.03,0.24,WOOD)                           # the shelf her camera stands on
	box(-half+0.3,1.0,3.3,0.6,2.0,1.9,0x7a5236)
	_piece("tele")
	# the telly, against the back wall, and the wing chair before it, its back to the door
	box(TV.x,0.3,TV.z,0.8,0.6,0.5,DARK)
	box(TV.x,0.86,TV.z,0.72,0.52,0.46,0x2b2622)
	screen = flat(Vector3(TV.x,0.87,TV.z-0.235),Vector2(0.56,0.4),Color(0.72,0.8,1.0),PI)
	glow = OmniLight3D.new()
	glow.position = Vector3(TV.x,0.9,TV.z-0.7)
	glow.light_color = Color(0.62,0.74,1.0)
	glow.omni_range = 4.6
	glow.shadow_enabled = false
	add_child(glow)
	_piece("sillon")
	box(CHAIR.x,0.24,CHAIR.z,0.74,0.26,0.7,0x7c3f33)
	box(CHAIR.x,0.7,CHAIR.z-0.36,0.74,1.16,0.16,0x7c3f33)
	for side in [-1,1]:
		box(CHAIR.x+side*0.41,0.42,CHAIR.z,0.12,0.5,0.74,0x6d362c)
		box(CHAIR.x+side*0.4,1.08,CHAIR.z-0.24,0.1,0.4,0.24,0x6d362c)   # its ears
	_piece("reloj")
	# what the town carries out in chapter 21: the clock, the chest of drawers, the priest's lamp
	box(-half+0.16,1.1,1.2,0.3,2.0,0.44,DARK)
	flat(Vector3(-half+0.32,1.72,1.2),Vector2(0.26,0.26),Color(0.93,0.9,0.78),PI/2)
	_piece("comoda")
	box(half-0.28,0.45,1.6,0.52,0.9,1.1,0x6a4630)
	_piece("lampara")
	box(half-0.3,1.08,1.6,0.1,0.36,0.1,0xb99a55)
	box(half-0.3,1.34,1.6,0.3,0.2,0.3,0xe9dcb4)
	_piece("")
	var lamp := OmniLight3D.new()                   # hardly any light but the telly's
	lamp.position = Vector3(0,2.2,2.6)
	lamp.light_color = Color(1.0,0.9,0.72)
	lamp.omni_range = 7.5
	lamp.light_energy = 0.22
	lamp.shadow_enabled = false
	add_child(lamp)
	# the Eufrasia, in her dressing gown: sat before the telly, and stood (the memory's)
	seated = Fair.Guest.new()
	seated.id = "eufrasia"
	seated.look_data = LOOK.duplicate()
	add_child(seated)
	seated.add_child(seated.sit(seated.look_data,false))
	seated.position = CHAIR+Vector3(0,0.1,0.14)
	stood = Fair.guest(self,"eufrasia",CHAIR+Vector3(0,0,0.62),0.0,LOOK)
	stood.hide()
	for m in find_children("*","VisualInstance3D",true,false):
		if m!=frame and not m.has_meta("glass"): m.layers = 1<<10
	frame.layers = 1<<11

## the mirror's picture: a second camera where hers would be behind the wall, cut at the glass (near), on a small
## picture put on the glass the other way round. Not a true mirror: enough for a telly's light and the back of a chair
func _mirror() -> void:
	view = SubViewport.new()
	view.size = Vector2i(320,240)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var cam := Camera3D.new()
	view.add_child(cam)
	var from := to_global(Vector3(EYE.x,EYE.y,-EYE.z))
	var at := to_global(Vector3(MIRROR.x,MIRROR.y,0))
	cam.global_position = from
	cam.look_at(at)
	cam.fov = rad_to_deg(2.0*atan(GLASS.y*0.5/from.distance_to(at)))
	cam.near = from.distance_to(at)*0.985
	cam.far = 30.0
	cam.cull_mask = 1<<10
	var glass := flat(MIRROR,GLASS,Color.WHITE)
	glass.set_meta("glass",true)
	glass.layers = 1<<11
	var mat: StandardMaterial3D = glass.material_override
	mat.albedo_texture = view.get_texture()
	mat.albedo_color = Color(0.86,0.9,0.92)
	mat.uv1_scale = Vector3(-1,1,1)
	mat.uv1_offset = Vector3(1,0,0)

## where the mirror is, for the frame of the second pass
func mirror_at() -> Vector3:
	return to_global(MIRROR)

## the memory's beats (the lines of «ro_salon», in order)
func beat(i: int) -> void:
	match i:
		0,1,2:
			seated.show()
			stood.hide()
		3:                                          # up she gets, and points at the telly
			seated.hide()
			stood.show()
			stood.hand_at = Vector3(0.3,1.3,0.5)
		4:                                          # the hand to the chest; the film goes white and comes back: sat, still
			stood.hand_at = Vector3(0.05,1.05,0.16)

func settle() -> void:
	stood.hide()
	seated.show()
	still = true

func _process(dt: float) -> void:
	t += dt
	var k := 0.55+0.3*sin(t*7.3)*sin(t*2.9)+0.15*sin(t*23.0)
	glow.light_energy = 0.9*clampf(k,0.15,1.0)
	(screen.material_override as StandardMaterial3D).albedo_color = Color(0.72,0.8,1.0)*clampf(0.6+k*0.5,0.4,1.1)
	if not still and is_instance_valid(seated) and seated.neck!=null:
		seated.neck.rotation.x = 0.04*sin(t*1.7)
	for id in people:
		var f = people[id]
		if is_instance_valid(f) and f.visible and not frozen and not _walking(f): f.idle_tick(dt)
	var i := 0
	while i<walkers.size():
		var w: Array = walkers[i]
		var f = w[0]
		if not is_instance_valid(f):
			walkers.remove_at(i)
			continue
		var to: Vector3 = w[1][0]
		var d: Vector3 = to-f.position
		d.y = 0.0
		var step: float = float(w[2])*dt
		if d.length()<=step:
			f.position = Vector3(to.x,f.position.y,to.z)
			w[1].pop_front()
			if w[1].is_empty():
				f.anim(false,dt,0.0)
				if w[3]: f.hide()
				walkers.remove_at(i)
				continue
		else:
			f.position += d.normalized()*step
			f.h = atan2(d.x,d.z)
			f.sync()
		f.anim(true,dt,float(w[2]))
		i += 1

# ---------------- chapter 21: the same room by day, with people, and emptied ----------------
## everything built from here to the next call is the thing of that name (take)
func _piece(piece: String) -> void:
	if _piece_name!="":
		var list: Array = pieces.get(_piece_name,[])
		for i in range(_piece_from,get_child_count()):
			list.append(get_child(i))
		pieces[_piece_name] = list
	_piece_name = piece
	_piece_from = get_child_count()

func _walking(f) -> bool:
	return walkers.any(func(w): return w[0]==f)

## somebody has carried it off
func take(piece: String) -> void:
	for n in pieces.get(piece,[]):
		if is_instance_valid(n) and n is Node3D: n.hide()
	if piece=="espejo" and is_instance_valid(cloth): cloth.hide()

## the street door open: the night in its place (the walls are whole: nothing is seen beyond)
func open_door(on := true) -> void:
	for n in pieces.get("puerta",[]):
		if is_instance_valid(n) and n is Node3D: n.visible = not on
	if on and dark==null:
		dark = flat(Vector3(-0.05,1.075,0.03),Vector2(1.04,2.15),Color(0.015,0.015,0.03))
	if dark!=null: dark.visible = on

## in a dead woman's house the mirrors are covered
func cover_mirror() -> void:
	if cloth==null:
		cloth = box(MIRROR.x,MIRROR.y-0.05,0.05,GLASS.x+0.22,GLASS.y+0.3,0.02,0xd9d2c0)
	cloth.show()

## the day she was paid: the telly off, light through the window that is not there
func day(on := true) -> void:
	screen.visible = not on
	glow.visible = not on
	if on and sun==null:
		sun = OmniLight3D.new()
		sun.position = Vector3(0.4,2.3,3.4)
		sun.light_color = Color(1.0,0.95,0.84)
		sun.omni_range = 9.0
		sun.light_energy = 1.25
		sun.shadow_enabled = false
		add_child(sun)
	if sun!=null: sun.visible = on

## she is there or she is not (the room after her: the bed took her, nobody is shown moving her)
func her(on: bool) -> void:
	seated.visible = on
	stood.hide()

## a neighbour in the room, stood at `at` and facing `face`; one of each name at a time
func put(id: String,look: Dictionary,at: Vector3,face: float):
	gone(id)
	if look.is_empty():
		return null
	var f = Fair.guest(self,id,at,face,look)
	for m in f.find_children("*","VisualInstance3D",true,false):
		m.layers = 1<<10                        # (the mirror's picture takes them too)
	people[id] = f
	return f

func gone(id: String) -> void:
	var f = people.get(id)
	if f!=null and is_instance_valid(f):
		walkers = walkers.filter(func(w): return w[0]!=f)
		f.hide()
		f.queue_free()
	people.erase(id)

func clear_people() -> void:
	for id in people.keys():
		gone(id)
	for k in things.keys():
		drop(k)

## a loose thing of `kind` (bulto) at `at`, by `name`: one of each name
func thing(key: String,kind: String,at: Vector3,turn := 0.0) -> Node3D:
	drop(key)
	var g := bulto(self,kind,at)
	g.rotation.y = turn
	things[key] = g
	return g

func drop(key: String) -> void:
	var g = things.get(key)
	if g!=null and is_instance_valid(g):
		g.hide()
		g.queue_free()
	things.erase(key)

## the tape ends: a hand over the glass
func lights_out() -> void:
	var m := flat(EYE.lerp(AIM,0.1),Vector2(4,4),Color.BLACK)      # (past the camera's near plane, before whoever stands there)
	m.layers = 1<<10                             # (her camera sees only that layer)
	(m.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	m.look_at_from_position(to_global(EYE.lerp(AIM,0.1)),to_global(EYE),Vector3.UP,true)

## off they go through these points, at a walk; `leave`: out of the picture at the last one
func walk(id: String,points: Array,speed := 1.2,leave := true) -> void:
	var f = people.get(id)
	if f!=null and is_instance_valid(f):
		walkers.append([f,points.duplicate(),speed,leave])

func busy() -> bool:
	return not walkers.is_empty()

## what the town carried out that night, small enough to be carried: built at `parent`'s feet, to be put in two hands
## or on a car's seat (recuerdo_taxi_plaza.gd)
static func bulto(parent,kind: String,at := Vector3.ZERO) -> Node3D:
	var g := Fair.group(parent,at)
	match kind:
		"lampara":
			Fair.part(g,"box",0xb99a55,Vector3(0,0.2,0),Vector3(0.1,0.4,0.1))
			Fair.part(g,"box",0xe9dcb4,Vector3(0,0.48,0),Vector3(0.3,0.2,0.3))
			Fair.part(g,"box",0x26262a,Vector3(0.05,-0.25,-0.1),Vector3(0.02,0.9,0.02),Vector3(0.5,0,0.1))
		"sillon":
			Fair.part(g,"box",0x7c3f33,Vector3(0,0.24,0),Vector3(0.74,0.26,0.7))
			Fair.part(g,"box",0x7c3f33,Vector3(0,0.7,-0.36),Vector3(0.74,1.16,0.16))
			for side in [-1,1]:
				Fair.part(g,"box",0x6d362c,Vector3(side*0.41,0.42,0),Vector3(0.12,0.5,0.74))
				Fair.part(g,"box",0x6d362c,Vector3(side*0.4,1.08,-0.24),Vector3(0.1,0.4,0.24))
		"comoda":
			Fair.part(g,"box",0x6a4630,Vector3(0,0.42,0),Vector3(0.95,0.84,0.48))
			for i in 3:
				Fair.part(g,"box",0x7c5238,Vector3(0,0.18+0.25*i,0.245),Vector3(0.85,0.2,0.02))
				Fair.part(g,"box",0x26262a,Vector3(0,0.18+0.25*i,0.26),Vector3(0.12,0.03,0.03))
		"reloj":
			Fair.part(g,"box",DARK,Vector3(0,0.5,0),Vector3(0.3,1.0,0.2))
			Fair.part(g,"box",0xeee6c8,Vector3(0,0.8,0.105),Vector3(0.22,0.22,0.01))
			Fair.part(g,"box",0xb99a55,Vector3(0,0.36,0.105),Vector3(0.05,0.4,0.01))
		"tele":
			Fair.part(g,"box",0x2b2622,Vector3(0,0.26,0),Vector3(0.72,0.52,0.46))
			Fair.part(g,"box",0x6f7884,Vector3(0,0.27,0.235),Vector3(0.56,0.4,0.01))
		"aparador":
			Fair.part(g,"box",0x6f3d28,Vector3(0,0.45,0),Vector3(1.6,0.9,0.5))
			Fair.part(g,"box",DARK,Vector3(0,0.91,0),Vector3(1.68,0.04,0.56))
		"espejo":                                  # covered, as the Josefa left it
			Fair.part(g,"box",0xd9d2c0,Vector3(0,0.36,0),Vector3(0.96,0.76,0.07))
		"maquina":                                 # the sewing machine of the Josefa's mother (chapter 14)
			Fair.part(g,"box",0x7a4f2c,Vector3(0,0.06,0),Vector3(0.66,0.12,0.34))
			Fair.part(g,"box",0x1d1d22,Vector3(0.19,0.29,0),Vector3(0.16,0.34,0.18))
			Fair.part(g,"box",0x1d1d22,Vector3(-0.05,0.42,0),Vector3(0.46,0.13,0.16))
			Fair.part(g,"box",0x1d1d22,Vector3(-0.25,0.3,0),Vector3(0.1,0.16,0.12))
			Fair.part(g,"box",0xc9a24a,Vector3(0.3,0.33,0),Vector3(0.05,0.2,0.2))
		"carpeta":
			Fair.part(g,"box",0x2f6a4a,Vector3(0,0.16,0),Vector3(0.26,0.34,0.04))
		"silla":
			Fair.part(g,"box",0x8a5a34,Vector3(0,0.44,0),Vector3(0.38,0.04,0.38))
			Fair.part(g,"box",0x8a5a34,Vector3(0,0.72,-0.18),Vector3(0.38,0.5,0.04))
			for x in [-0.17,0.17]:
				for z in [-0.17,0.17]:
					Fair.part(g,"box",0x6d4526,Vector3(x,0.22,z),Vector3(0.04,0.44,0.04))
		"sobre":                                   # the envelope of a pay day
			Fair.part(g,"box",0xf2ecd6,Vector3(0,0,0),Vector3(0.2,0.012,0.12))
		"libreta":
			Fair.part(g,"box",0x2a2a30,Vector3(0,0,0),Vector3(0.16,0.03,0.22))
		"vison":                                   # worn, not carried: over the shoulders
			Fair.part(g,"box",0x4a2f1e,Vector3(0,0.0,-0.02),Vector3(0.94,0.62,0.84))
			Fair.part(g,"box",0x5e3d27,Vector3(0,0.34,0.0),Vector3(0.8,0.12,0.78))
	return g

## where a thing goes on who carries it, and the hand that holds it: [the thing, the hand, its turn]
const HOLDS := {
	"sobre":[Vector3(0.24,1.02,0.42),Vector3(0.24,1.0,0.4),0.0], "carpeta":[Vector3(0.24,0.95,0.42),Vector3(0.24,1.1,0.4),0.0],
	"lampara":[Vector3(0.26,0.5,0.46),Vector3(0.26,0.72,0.44),0.0], "silla":[Vector3(0.0,0.3,0.6),Vector3(0.22,0.78,0.45),0.0],
	"silla_alta":[Vector3(0.0,1.62,0.12),Vector3(0.22,1.7,0.3),0.0], "reloj":[Vector3(0.0,0.22,0.47),Vector3(0.22,0.72,0.42),0.0],
	"tele":[Vector3(0.0,0.34,0.64),Vector3(0.4,0.6,0.56),0.0], "maquina":[Vector3(0.0,0.48,0.54),Vector3(0.28,0.54,0.48),0.0],
	"espejo":[Vector3(0.44,0.34,0.06),Vector3(0.42,0.7,0.22),PI/2], "sillon":[Vector3(0.0,0.2,0.95),Vector3(0.28,0.95,0.55),PI],
	"comoda":[Vector3(0.0,0.2,0.8),Vector3(0.3,0.95,0.5),0.0], "aparador":[Vector3(0.0,0.15,0.82),Vector3(0.3,0.95,0.5),0.0],
	"vison":[Vector3(0.0,0.56,0.0),null,0.0]}
var carried := {}

## `kind` in this neighbour's hands, or over the shoulders
func carry(id: String,kind: String,how := "") -> void:
	var f = people.get(id)
	if f==null or not is_instance_valid(f):
		return
	var hold: Array = HOLDS[how if how!="" else kind]
	var g := bulto(f,kind,hold[0])
	g.rotation.y = hold[2]
	for m in g.find_children("*","VisualInstance3D",true,false):
		m.layers = 1<<10
	if hold[1]!=null:
		f.hand_at = hold[1]
		carried[id] = g

## ...and out of them
func let_go(id: String) -> void:
	var g = carried.get(id)
	if g!=null and is_instance_valid(g):
		g.hide()
		g.queue_free()
	carried.erase(id)
	var f = people.get(id)
	if f!=null and is_instance_valid(f): f.hand_at = null

## a loose thing on its way
func slide(key: String,to: Vector3,secs: float) -> void:
	var g = things.get(key)
	if g!=null and is_instance_valid(g):
		create_tween().tween_property(g,"position",to,secs)

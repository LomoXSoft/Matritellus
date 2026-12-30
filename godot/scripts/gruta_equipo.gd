extends Node
## One pair of barbers per shop. A walk-in takes the spare chair only after
## the player has chosen, so neither barber is ever locked out.
const Youth = preload("res://scripts/jovenes.gd")
const Ages = preload("res://scripts/edades.gd")
const Fig = preload("res://scripts/chara.gd")
const JOSEMI := {"age_years":24,"top":40,"shirt":0x17171c,"hair_style":50,"hair":0x604234,"skin":0xeeb186,"face":9,"barba3":1,"tatu_manos":4,"brows":1,"shoe_type":2}
var barbers := []
var second
var guest: Node3D
var guest_years := -1
var next_guest := 0.0
var visiting := false
var pause := 1.2
var topic := 0
var line := 0
var other
var other_hand: Vector3
var other_angle: float
var left := 0.0

# The shop camera can put either barber against the edge of the screen.
# Fit only the active speech to that camera, including the reply after a cut.
func _process(_dt: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera==null:
		return
	for barber in barbers:
		if not barber.is_barking():
			continue
		var frame := get_viewport().get_visible_rect().size
		var area := Rect2(frame*Vector2(.046,.245),frame*Vector2(.908,.51))
		barber._label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		barber._label.width = 508
		barber._label.follow(camera,barber.global_position+Vector3.UP*2.08,area,26.0)

func setup(g,d,first) -> void:
	var spacing: float = d.chairs[1].position.z-d.chairs[0].position.z
	second = g._make_npc("moda_gruta_josemi",JOSEMI.duplicate(),"adult_m",d.clerk_spot+Vector2(0,spacing))
	second.lines_key = "moda_gruta_josemi_calle"
	second.still = true
	second.h = d.clerk_h
	second.sync()
	barbers = [first,second]
	topic = randi_range(0,Loc.t("gruta_charla").size()-1)

func _visitor(g,d) -> void:
	var look := Youth.model(posmod(g.day_n+int(g.clock)+topic,Youth.MODELS.size()))
	if Ages.group(look.age_years,"")!=Ages.YOUNG:
		return
	guest_years = look.age_years
	look.item = ""
	look.erase("hat")
	look.erase("youth_style") # Bags and headphones stay off the chair.
	var actor := Fig.new()
	guest = actor.sit(look,false)
	actor.free()
	d.add_child(guest)
	guest.position = Vector3(3.203,.282,4.075)
	guest.rotation.y = -PI/2

func _leave() -> void:
	if guest!=null:
		guest.queue_free()
		guest = null
		guest_years = -1

func tick(g,d,first,dt: float) -> void:
	if g.inside_of!=d:
		if not visiting:
			return
		visiting = false
		set_process(false)
		first.tick_bark(30.0)
		second.tick_bark(30.0)
		finish()
		_leave()
		line = 0
		pause = 1.2
		next_guest = 0
		return
	if not visiting:
		visiting = true
		set_process(true)
	if g.phase not in ["free","play"]:
		return
	if other!=null:
		left -= dt
		other._hr.position = Vector3(.21,1.08+.053*sin(left*5.0),.701)
		if left<=0:
			finish()
		return
	if not d.open:
		_leave()
		return
	next_guest -= dt
	if guest==null and next_guest<=0:
		_visitor(g,d)
	if first.is_barking() or second.is_barking():
		return
	pause -= dt
	if pause>0:
		return
	var topics: Array = Loc.t("gruta_charla")
	var pair: Array = topics[topic]
	var speaker = first if line%2==0 else second
	speaker.bark(pair[line],2.96)
	line += 1
	pause = .16
	if line==pair.size():
		line = 0
		topic = (topic+1)%topics.size()
		pause = 8.5

func start(d,first,stylist) -> void:
	first.tick_bark(30.0)
	second.tick_bark(30.0)
	line = 0
	pause = 4.0
	# Keep the other haircut visible after the close-up. The player can
	# take that seat immediately if they want to switch barbers.
	if other==stylist:
		finish()
	if guest==null or other!=null:
		return
	left = 12.0
	if not d.open:
		return
	var spare = d.chairs[1 if stylist==first else 0]
	guest.position = spare.position+Vector3.UP*.417
	guest.rotation.y = spare.rotation.y
	other = second if stylist==first else first
	other_angle = other.h
	other_hand = other._hr.position
	other.h = atan2(spare.global_position.x-other.p.x,spare.global_position.z-other.p.y)
	other.look_at_spot(null,2.0)
	other._hr.position = Vector3(.21,1.08,.701)
	other.sync()

func finish() -> void:
	if other==null:
		return
	other.h = other_angle
	other._hr.position = other_hand
	other.sync()
	other = null
	_leave()
	next_guest = 18.0

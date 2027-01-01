extends "res://scripts/chara.gd"
## A villager: wanders near home, can be talked to, and flies (harmlessly) when hit by a car.

var id := ""

func _init() -> void:
	run_from = 2.6                       # (townspeople run at the speeds they really go: a riot at 5 m/s walked, feet sliding)
	run_full = 4.6
	set_down = true          # (out in the street: on a pavement their figure goes down to it, chara.gd _sink)

var name_key := ""           # Loc key, or "" to use display_name
var display_name := ""
var name_i := -1               # an anonymous neighbour's name in Loc "nombres_<voice>" (game.gd generic_name)
var look_data := {}             # the look it was made with (portraits)
var pending_look := false

# The ring's spectators and market sellers have identities and a place in
# the simulation before they ever appear. Realise only their visual model
# and its head collider here. No names, random looks or schedules are redrawn.
var _seller_part := 0
var _seller_options: Dictionary
var _seller_eyes: Array

## When a physics tick was skipped, only these small follow-ups may go
## on the same frame as the preceding part. See Mercao._prepare_seller.
func seller_can_pair() -> bool:
	return _seller_part in [5, 9, 12]  # range limits, second shoe, final mask

## The model remains a hidden child throughout. Quitting or changing scenes
## between steps therefore frees every piece, including partially made ones.
func seller_step() -> bool:
	if not pending_look:
		return true
	if _seller_part == 0 and (inner != null or visible or not away):
		prepare_appearance()
		return true
	match _seller_part:
		0: _seller_options = _look_clothes(look_data)
		1: _seller_eyes = _look_features(_seller_options)
		2: _look_feet(_seller_options)
		3: _look_hair(_seller_options)
		4: _look_acc(_seller_options)
		5: Parts.thin(vis)
		6, 7, 8, 9, 10, 11:
			if merge_ok and not track_layers:
				_merge_pieces(_seller_eyes[0], _seller_eyes[1], _seller_part - 6)
			else:
				_seller_part = 11
		12:
			_look_mask(_seller_options)
			_seller_options = {}
			_seller_eyes = []
			_seller_part = 0
			prepare_appearance()
			return true
	_seller_part += 1
	return false

func prepare_appearance() -> void:
	if not pending_look:
		return
	# Direct arrival, time jump, or a call from on_feet: finish before showing.
	if _seller_part != 0:
		while not seller_step():
			pass
		return
	pending_look = false
	if inner == null:
		remove_child(vis)
		set_look(look_data)
		add_child(vis)
	var old := transform
	var lift := vis.position
	transform = Transform3D.IDENTITY
	vis.position = Vector3.ZERO
	head_ball()
	vis.position = lift
	transform = old
	Parts.thin(vis)
	reset_physics_interpolation()
var lines_key := ""          # Loc key holding several dialogues to cycle through
var voice := "adult_m"       # a profile from Sfx.VOICES
const Ages := preload("res://scripts/edades.gd")
var age_years := -1
var age_group := Ages.ADULT

func set_age() -> void:
	age_years = int(Ages.YEARS.get(id,look_data.get("age_years",-1)))
	age_group = Ages.group(age_years,voice)

func is_minor() -> bool:
	return age_group==Ages.CHILD or (age_years>=0 and age_years<18)

var line_i := 0
var state := "idle"          # idle | walk | fly | down
var t := 0.0
var vy := 0.0
var vel := Vector2.ZERO
var spin := 0.0
var home := Vector2.ZERO
## (> 0) its own reach, instead of the town's: whole up to 20 m short of it, fading over those 20 m (chara.gd fade_far),
## hidden and not ticked past it (game.gd _update_npcs). The Tuesday market's sellers, 70 (mercao.gd; Optimización and
## Eventos, 7 Dec 2026, the user: «déjalo en 50 metros, no me gustaría que los vendedores hiciesen pop»)
var fade_own := 0.0
var tgt := Vector2.ZERO
var still := false           # mission people stay put
var walker := false          # strolls the pavements instead of pottering about one spot
var wa := -1                 # the road node they are coming from...
var wb := -1                 # ...and the one they are heading for
var wside := 1.0             # which pavement (relative to their direction of travel)
var wpts: Array = []
var wi := 0
var far_skip := false        # far off or hidden when last looked at: game.gd's tick only looks again every fourth tick
var wstuck := 0.0
var wtries := 0                # times in a row it has got stuck on this walk
var wspeed := 1.3
var beat := {}               # a walker who keeps to one street: its road nodes (game._walker_plan)
var away := false            # riding in the player's car
var aparte = null            # the set off the map they stand in (apartes.gd), null in the town
var _label: Label3D
var _bark_t := 0.0
var wave_left := 0.0

## Overlay the empty left hand on the usual walking pose. The phone,
## shopping trolley and other carried items stay in the right hand.
func wave_pose() -> void:
	if _hl == null or state not in ["idle","walk"] or guard or phone:
		wave_left = 0.0
		return
	var elapsed := 1.45-wave_left
	var blend := smoothstep(0.0,0.28,elapsed)*smoothstep(0.0,0.34,wave_left)
	var angle := sin(elapsed*13.0)
	var raised := Vector3(-_hx-0.18-angle*0.095,1.39-absf(angle)*0.035,0.32)
	if id=="tiburcia":
		var swing := sin(elapsed*18.0)
		raised = Vector3(-_hx-0.103-swing*0.094,1.535-0.072*swing*swing,0.315)
		vis.rotation.z = 0.045*swing*blend
	_hl.position = _hl.position.lerp(raised,blend)

func shown_name() -> String:
	return Loc.t(name_key) if name_key != "" else display_name

func bark(text: String, dur := 2.6) -> void:
	if _label == null:
		_label = preload("res://scripts/murmullo.gd").new()
		_label.position = Vector3(0, 2.5 * size, 0)
		# Longer remarks grow upward, clear of the face and the courier's helmet.
		var pizza := id in ["reparto_toti","reparto_miguelangel"]
		if lines_key == "multiusos" or id in ["rufino","gumersindo","emir_kaya","juani","arturito","brofost","primo","gaseosas"] or pizza:
			_label.width = 560
			_label.pixel_size = 0.0085
			_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			_label.position.y = 2.81 if pizza else (2.36 if id == "emir_kaya" else 2.06 * size)
		if get_meta("mercao", "") == "estraperlo" or id in ["primo","brofost","gaseosas"]:
			# Leave the talk prompt over the cap, below his short aside.
			_label.position.y = 3.17 * size
			_label.pixel_size = 0.0068
			_label.width = 530
		if id in ["eulogio","lara"]:
			_label.width = 580
			_label.pixel_size = 0.0068
			_label.position.y = 2.85*size
			_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		if id=="venancio":
			_label.position.y = 2.45 * size
			_label.width = 530
			_label.pixel_size = 0.0068
			_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		if id in ["moda_amv","moda_aldonza","boyo","chiki","gachitas","tiburcia","angelus","frutera_cajal","frutero_zaragoza","edmundo"]:
			if id in ["chiki","gachitas","tiburcia","angelus","frutera_cajal","frutero_zaragoza","edmundo"]:
				_label.position.y = (2.31 if id=="tiburcia" else 2.12) * size
			_label.width = 530
			_label.pixel_size = 0.0068
			_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		add_child(_label)
	if id == "moda_amv":
		_label.position.y = 2.45 * size + maxf(0.0,vis.position.y)
	_label.text = text
	_label.visible = true
	_bark_t = dur
	if state=="down":
		_dazed_label()

func _dazed_label() -> void:
	if not _stars or not _stars.visible:
		return
	if not _label.has_meta("before_daze"):
		_label.set_meta("before_daze",[_label.pixel_size,_label.width,_label.vertical_alignment,_label.position])
		_label.pixel_size = 0.0068
		_label.width = 675
		_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.position = vis.transform * (_stars.position + _stars.basis.y*0.49)

func _restore_label() -> void:
	if _label and _label.has_meta("before_daze"):
		var previous: Array = _label.get_meta("before_daze")
		_label.pixel_size = previous[0]
		_label.width = previous[1]
		_label.vertical_alignment = previous[2]
		_label.position = previous[3]
		_label.remove_meta("before_daze")

func is_barking() -> bool:
	return _bark_t > 0.0

func tick_bark(dt: float) -> void:
	if wave_left>0.0:
		wave_left = maxf(0.0,wave_left-dt)
	if _bark_t > 0.0:
		_bark_t -= dt
		if _bark_t <= 0.0:
			_label.visible = false
			_restore_label()

# ================= knocked over: the flight and the landing (the poses: chara.gd) =================
# The user, 30 Nov 2026: "Quedaría más natural si fueses sobre su cintura y botasen un poco" -- the flight turns about
# the waist and the game's npc tick (game.gd) bounces them; then down_tick takes them through lying there, rolling
# over, the push up and up.

## in the air: turning about the waist, arms up and out
func fly_tick(dt: float) -> void:
	fall_a = wrapf(fall_a + spin * dt, -PI, PI)
	tumble_pose(fall_a)
	if vis.rotation != Vector3.ZERO:
		vis.rotation = Vector3.ZERO
	_hl.position = Vector3(-_hx - 0.12, 1.12, 0.12)
	_hr.position = Vector3(_hx + 0.12, 1.12, 0.12)

## Put somewhere else at once, where nobody sees (paseos.gd, rondas.gd, eventos.gd): on their feet, whatever they were
## at -- in the air, on the ground or halfway up from it. A shopkeeper knocked over on a walk with the shop shut went back
## to the counter still bent over on the floor, and stood there so ever after (the user, 7 Dec 2026, of the optician:
## «Algunos dependientes (como la de la óptica) salen medio atrapados bajo el suelo», «Fátima si estaba hundida, como si
## sus pies atravesasen el suelo»): unseen there, nobody's tick got them up.
func on_feet() -> void:
	prepare_appearance()
	if state == "fly" or state == "down":
		state = "idle"
	y = 0.0
	vy = 0.0
	vel = Vector2.ZERO
	spin = 0.0
	if vis.rotation != Vector3.ZERO:
		vis.rotation = Vector3.ZERO
	stand_up()

## Landed and not going up again: down, face up or face down, whichever they were nearer.
func lie_down() -> void:
	state = "down"
	fall_t = 0.0
	_fall_from = wrapf(fall_a, -PI, PI)
	fall_up = _fall_from < 0.0
	spin = 0.0

## Put straight on the ground (pulled out of a car, say), and they get up from there as after a fall.
func floor_now(face_up := true) -> void:
	state = "down"
	fall_up = face_up
	fall_a = -PI / 2.0 if face_up else PI / 2.0
	_fall_from = fall_a
	fall_t = DOWN_SETTLE
	y = 0.0
	vy = 0.0
	vel = Vector2.ZERO
	spin = 0.0
	tumble_pose(fall_a)

## Cars and two-wheelers give the owner the same extra second on the ground.
func robbed() -> void:
	floor_now(true)
	fall_t -= 1.0
	t = down_for() + 1.0
	sync()
	dazed(true)
	reset_physics_interpolation()

## One step on the ground. Returns true once they are back on their feet.
func down_tick(dt: float) -> bool:
	fall_t += dt
	if fall_up and fall_t >= DOWN_LIE + DOWN_ROLL:      # rolled right over: face down the other way round
		h = wrapf(h + PI, -PI, PI)
		rotation.y = h
		reset_physics_interpolation()
		fall_up = false
		fall_t -= DOWN_ROLL
		_rise_pose(PI / 2.0)
		inner.reset_physics_interpolation()
	var done := fall_pose(fall_t, fall_up, _fall_from)
	if is_barking():
		if _stars and _stars.visible:
			_dazed_label()
		else:
			_restore_label()
	return done

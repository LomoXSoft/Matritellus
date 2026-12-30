extends "res://scripts/obra.gd"
## La merienda de La Chiki. No item in the bag: she wants to see you try it.
enum { DRY, ROCK_HARD, UPSET, PERFECT }
var bun := Node3D.new()
var G
var ch
var before: String
var batch_day: int
var taste: int

static func available(g) -> bool:
	return not g.coop and not g.chavisca and not g.indoors and g.clock>=16 and g.clock<21 \
		and g.comida.faint==null and g.day_n>int(g.stats.get("chiki_tags",g.day_n)) \
		and g.day_n>=int(g.stats.get("chiki_roll_next",0))

# Same batch after loading the slot. Neither declining nor chatting rerolls it.
static func recipe(day: int,seed_value: int) -> int:
	var roll := posmod(hash([day,seed_value,"canela"]),100)
	if roll<30: return DRY
	if roll<60: return ROCK_HARD
	if roll<90: return UPSET
	return PERFECT

func offer(game,person,options: Array) -> void:
	G = game
	ch = person
	before = G.phase
	batch_day = G.day_n
	taste = recipe(batch_day,int(G.stats.get("muebles",{}).get("seed",0)))
	G.stats.chiki_roll_next = batch_day+3
	var prompt: String = Loc.t("roll_fan" if G.stats.get("chiki_roll_fan",false) else "roll_offer")
	options.push_front([Loc.t("roll_pass"),_decline])
	options.push_front([Loc.t("roll_try"),_bite])
	G.ask(ch,ch.shown_name(),prompt,options)
	G._ask.rolls = self
	G._ask.lower_aim = 0.59
	bun.show()
	show()
	_hold()
	reset_physics_interpolation()
	set_physics_process(true)

func _decline() -> void:
	G.phase = before
	G.say(ch.shown_name(),Loc.t("roll_keep"),ch.voice,null,ch)

func _bite() -> void:
	bun.visible = taste==ROCK_HARD
	if taste==ROCK_HARD:
		Sfx.beep(121.0,0.12,3,-8.0,-55.0)
	else:
		Sfx.noise(0.13,-14)
	var thought := taste==ROCK_HARD
	var line: String = Loc.t("roll_question")[taste]
	G.ask(null if thought else ch,Loc.t("expo_think") if thought else ch.shown_name(),"(("+line+"))" if thought else line,[
		[Loc.t("roll_praise")[taste],_answer.bind(true)],
		[Loc.t("roll_truth")[taste],_answer.bind(false)]])
	G._ask.rolls = self
	G._ask.lower_aim = 0.59
	# Keep her facing us while we think. The bubble itself has no speaker or pointer.
	if thought: G._ask.from = ch

func _answer(praise: bool) -> void:
	G.phase = before
	var liked := praise or taste==PERFECT
	G.stats.chiki_roll_fan = liked
	G.stats.chiki_roll_next = batch_day+(2 if liked else 4)
	G.folk.add("chiki",5 if liked else -2)
	var response: Array = Loc.t("roll_happy" if praise else "roll_blunt")[taste]
	G.say(ch.shown_name(),response,ch.voice,_digest.bind(taste),ch)

func _digest(result: int) -> void:
	# Start the effect when control returns. The usual fourth meal and
	# fainting warnings have priority over a snack's flavour text.
	if result==ROCK_HARD:
		G.hud.toast(Loc.t("roll_result")[result],3.2)
		return
	var meal: String = G.comida.eat()
	if meal=="faint": return
	if result in [UPSET,PERFECT]:
		G.stats.chiki_roll_until = G.mostrador.now_h()+0.25
		G.stats.chiki_roll_good = result==PERFECT
		Sfx.jingle([523,659,784] if result==PERFECT else [294,220,147],0.10)
	if meal=="":
		G.hud.toast(Loc.t("roll_result")[result],3.6)

# Pose in the same tick as Chara.anim so interpolated hands stay on the plate.
func _physics_process(_dt: float) -> void:
	if G._ask==null or G._ask.get("rolls")!=self:
		hide()
		set_physics_process(false)
		return
	_hold()

func _hold() -> void:
	var rise := 0.015*sin(G.time*3.0)
	position = Vector3(0,0.82+rise,0.62)
	rotation.x = 0.29
	for hand in [ch._hl,ch._hr]:
		hand.position = transform*Vector3(-0.278 if hand==ch._hl else 0.278,-0.085,0.0)

func _ready() -> void:
	name = "Merienda"
	process_physics_priority = 118
	set_physics_process(false)
	# Blue and white earthenware with a few stray crumbs.
	drum(Vector3.ZERO,0.20,0.32,0.043,0xf5ebd3,36)
	drum(Vector3.UP*0.043,0.32,0.32,0.009,0x235285,36)
	drum(Vector3.UP*0.052,0.30,0.30,0.005,0xfff8e5,36)
	for i in 20:
		var a := TAU*i/20.0
		ball(Vector3(0.273*cos(a),0.057,0.273*sin(a)),0.012,0x276891,0.35,6,3)
	for i in 11:
		var a := i*2.35
		var r := 0.14+0.036*(i%4)
		ball(Vector3(r*cos(a),0.063,r*sin(a)),0.009+i%3*0.003,0xb65a22,0.78,6,3)
	_commit()
	add_child(bun)
	# A raised spiral of dough, cinnamon filling and a ribbon of icing.
	drum(Vector3.UP*0.059,0.175,0.207,0.125,0xc96a28,32)
	drum(Vector3.UP*0.184,0.207,0.193,0.024,0x82421d,32)
	var previous := Vector3.ZERO
	for i in 88:
		var t := float(i)/87
		var a := t*TAU*2.85
		var r := 0.008+t*0.171
		var point := Vector3(r*cos(a),0.236-t*0.033,r*sin(a))
		ball(point,0.029,0xf2a747,1.08,8,4)
		var icing := point+Vector3.UP*0.028+Vector3(cos(a),0,sin(a))*sin(34*t)*0.008
		if i>0 and i%23!=0:
			bar(previous,icing,0.019,0.012,0xffefd3)
		previous = icing
	for a in [0.42,1.24,2.4,4.0,5.3]:
		var edge := Vector3(cos(a),0,sin(a))
		bar(edge*0.165+Vector3.UP*0.24,edge*0.21+Vector3.UP*0.20,0.023,0.016,0xffefd3)
		bar(edge*0.21+Vector3.UP*0.20,edge*0.21+Vector3.UP*0.154,0.023,0.012,0xffefd3)
		ball(edge*0.21+Vector3.UP*0.153,0.013,0xffefd3)
	_commit_merged(bun)

extends "res://scripts/obra.gd"
## Intérpretes de escenario y de calle. Frente local +Z, los pies en y=0.
const Actor = preload("res://scripts/chara.gd")
const Score = preload("res://scripts/compases_navidad.gd")
const GOLD := 0xffc653
const BLACK := 0x24212a
const WHITE := 0xfff1d8
var cast := []
var key := ""
var notes := []
var bpm := 0.0
var length_s := 0.0
var cursor := 0
var keys := []
var last_key := -1

# Sólo cambia la partitura. Los músicos y los instrumentos permanecen en sus sitios.
func set_score(track: String) -> void:
	var score: Dictionary = Score.SCORE[track]
	cursor = 0
	if last_key>=0: keys[last_key].position.y = 0.845
	last_key = -1
	notes = score.notes
	bpm = score.bpm
	length_s = score.length

func build(piece: String,outside := false) -> void:
	key = piece
	set_score(piece)
	match piece:
		"patio":
			_player("piano",Vector3(-2.39,0,0),2.29,0.84)
			_player("flute",Vector3(1.67,0,0),-0.23,0.82)
			_stand(Vector3(2.68,0,0.63))
		"ronda":
			for i in 7:
				_player(["drum","guitar","voice","voice","voice","guitar","bottle"][i],Vector3((i-3)*1.46,0,-0.65+0.08*(i-3)*(i-3)),(3-i)*0.084,0.95)
		"banda":
			if outside:
				for i in 4:
					_player(["drum","reed","brass","flute"][i],Vector3((i-1.5)*1.37,0,0),0,0.88)
			else:
				for j in 2:
					for i in 7:
						var p := Vector3((i-3)*1.52+j*0.25,0.31*j,-0.9-1.72*j+0.08*(i-3)*(i-3))
						_player(["brass","reed","flute","brass","reed","brass","drum"][(i+3*j)%7],p,(3-i)*0.095,0.91)
						_stand(p+Vector3(0.47,0,0.86))
				box(-5.65,0,-3.45,11.3,0.31,2.38,0x44333b)
				drum(Vector3(0,0,1.34),0.73,0.73,0.18,BLACK)
				_player("baton",Vector3(0,0.18,1.34),PI,1.0)
		"aguinaldo":
			for j in 3:
				_player(["drum","voice","bottle"][j],Vector3((j-1)*0.92,0,0.26 if j==1 else 0),0.0,0.69+j*0.047)
	_commit()

func _stand(p: Vector3) -> void:
	drum(p,0.2,0.06,0.08,BLACK)
	drum(p,0.025,0.025,0.91,BLACK)
	cbox(p+Vector3.UP*0.91,Vector3(0.58,0.39,0.033),BLACK)
	cbox(p+Vector3(0,0.92,-0.032),Vector3(0.52,0.34,0.018),WHITE)

func _player(role: String,at: Vector3,heading: float,k: float) -> void:
	# Las tarimas y los atriles se quedan en las coordenadas del escenario.
	if not _tools.is_empty(): _commit()
	var i := cast.size()
	var n = Actor.new()
	var outfit := {"hair_style":[1,5,7,10,16,2,0][i%7],"hair":[0x362319,0x703f23,0xaa672c,0x171420][i%4],
		"skin":[0xf5b783,0xec9e73,0xca8865][i%3],"top":1,"shirt":0x1c2943,"pants":BLACK,"shoes":BLACK,
		"glasses":1 if i%5==4 else 0,"brows":i%2}
	if key=="aguinaldo":
		outfit.shirt = [0x9e2641,0x135e51,0x47418a][i]
		outfit.hat = ["lana","invierno","duende"][i]
		outfit.hat_color = 0xffca57
	elif key=="ronda":
		outfit.shirt = BLACK
		outfit.hat = "beret" if i%2==1 else ""
		outfit.hat_color = BLACK
	elif key=="patio":
		outfit.shirt = [0x783c58,0x2d6877][i]
	n.merge_ok = true
	n.setup(outfit)
	n.collision_layer = 0
	n.collision_mask = 0
	add_child(n)
	n.position = at
	n.rotation.y = heading
	n.vis.scale = Vector3.ONE*k
	var prop := Node3D.new()
	n.inner.add_child(prop)
	var left := Vector3(-0.3,0.67,0.36)
	var right := Vector3(0.3,0.67,0.36)
	match role:
		"piano":
			box(-1.06,0,0.65,2.12,1.44,0.52,BLACK)
			box(-1.09,1.43,0.62,2.18,0.075,0.58,0x3e3033)
			box(-1.03,0.68,0.38,2.06,0.13,0.35,BLACK)
			box(-0.32,1,0.62,0.64,0.38,0.04,WHITE)
			for y in 5: box(-0.27,1.08+0.048*y,0.61,0.54,0.009,0.015,BLACK)
			for j in 2:
				for x in [-0.91,0.91]:
					cbox(Vector3(x,0.39+j*0.52,0.54),Vector3(0.09,0.74 if j==0 else 0.18,0.17),BLACK)
			box(-1.04,0.65,0.36,2.08,0.045,0.37,GOLD)
			for j in 21:
				var x := (j-10)*0.092
				var piano_key := Parts.part("box",WHITE,Vector3(x,0.845,0.51),Vector3(0.087,0.076,0.29))
				prop.add_child(piano_key)
				keys.append(piano_key)
				if j%7 in [0,1,3,4,5]: box(x+0.02,0.882,0.52,0.048,0.061,0.16,BLACK)
			left = Vector3(-0.33,0.96,0.43)
			right = Vector3(0.22,0.96,0.43)
		"baton":
			var stick := Parts.part("box",WHITE,Vector3(0,0.29,0),Vector3(0.024,0.64,0.024))
			n._hr.add_child(stick)
			stick.scale /= n._hr.scale
			stick.position /= n._hr.scale
		"flute":
			bar(Vector3(-0.19,1.13,0.47),Vector3(1.03,1.13,0.47),0.071,0.071,0xc0d9e3)
			for j in 8: ball(Vector3(0.13+j*0.091,1.18,0.47),0.031,WHITE)
			left = Vector3(0.05,1.11,0.47)
			right = Vector3(0.62,1.11,0.47)
		"brass":
			_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,1.12,0.46))
			drum(Vector3.ZERO,0.036,0.061,0.58,GOLD)
			drum(Vector3.UP*0.58,0.059,0.235,0.31,GOLD)
			drum(Vector3.UP*0.89,0.205,0.205,0.015,0x925420)
			_xf = Transform3D.IDENTITY
			for j in 3: drum(Vector3(0,0.92,0.68+j*0.089),0.034,0.034,0.34,GOLD)
			bar(Vector3(0,0.93,0.58),Vector3(0,0.93,1.05),0.054,0.054,GOLD)
			left = Vector3(-0.12,1.01,0.71)
			right = Vector3(0.11,1.22,0.77)
		"reed":
			bar(Vector3(0,1.12,0.43),Vector3(0,0.34,0.84),0.077,0.077,BLACK)
			for j in 7: ball(Vector3(0,1.02-0.091*j,0.53+0.048*j),0.046,0xb4ac99)
			drum(Vector3(0,0.22,0.86),0.135,0.053,0.18,BLACK)
			left = Vector3(-0.08,0.86,0.57)
			right = Vector3(0.08,0.56,0.72)
		"guitar":
			for j in 2:
				_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(-0.34+0.37*j,0.61+0.09*j,0.41))
				drum(Vector3.ZERO,0.309-0.08*j,0.309-0.08*j,0.17,0xc8803d)
			drum(Vector3.UP*0.172,0.101,0.101,0.02,BLACK)
			_xf = Transform3D.IDENTITY
			bar(Vector3(0.17,0.73,0.51),Vector3(0.97,1.04,0.51),0.105,0.12,0x693822)
			for j in 3: bar(Vector3(-0.38,0.57+j*0.028,0.605),Vector3(0.89,0.965+j*0.028,0.605),0.008,0.008,WHITE)
			left = Vector3(-0.17,0.67,0.63)
			right = Vector3(0.6,0.87,0.5)
		"drum":
			drum(Vector3(0,0.36,0.62),0.32,0.33,0.38,0xa43d2c)
			for h in [0.36,0.74]: drum(Vector3(0,h,0.62),0.35,0.35,0.04,WHITE)
			left = Vector3(-0.19,0.84,0.59)
			right = Vector3(0.19,0.84,0.59)
		"bottle":
			drum(Vector3(0,0.36,0.5),0.14,0.14,0.49,0x1a7251)
			drum(Vector3(0,0.85,0.5),0.14,0.055,0.086,0x1a7251)
			drum(Vector3(0,0.936,0.5),0.054,0.054,0.157,0x1a7251)
			for j in 8: drum(Vector3(0,0.4+j*0.052,0.5),0.147,0.147,0.017,0x79a568)
			left = Vector3(-0.1,0.93,0.5)
			right = Vector3(0.17,0.56,0.6)
		"voice":
			box(-0.32,0.52,0.39,0.64,0.36,0.046,0x802134)
			box(-0.28,0.86,0.383,0.56,0.054,0.037,WHITE)
	if key=="ronda":
		drum(Vector3.UP*0.31,0.455,0.42,0.16,0x2e60a1)
		for s in [-1,1]:
			ball(Vector3(s*0.305,0.8,0.115),0.168,WHITE,1.25)
			bar(Vector3(0,0.68,0.36),Vector3(0.137*s,0.98,0.257),0.091,0.091,WHITE)
	if not _tools.is_empty(): _commit_merged(prop)
	n._hl.position = left
	n._hr.position = right
	var mouth = null
	if role=="voice":
		mouth = n._acc("ball",0x6a2c2d,Vector3(0,1.15,0.432),Vector3(0.065,0.049,0.034))
	cast.append([n,role,left,right,mouth])

func perform(t: float,dt: float,walking := false) -> void:
	if t<notes[cursor][0]: cursor = 0
	while cursor+1<notes.size() and notes[cursor+1][0]<=t: cursor += 1
	var cue: Array = notes[cursor]
	var beat := TAU*t*bpm/60
	var live := t>=0.0 and t<length_s and not walking
	var sounding: bool = live and t>=cue[0] and t<cue[0]+cue[1]
	var punch := clampf(1-(t-cue[0])*8,0,1) if sounding else 0.0
	var pitch: int = cue[2]-65
	if keys:
		if last_key>=0: keys[last_key].position.y = 0.845
		last_key = clampi(10+roundi(pitch*0.6),0,20)
		keys[last_key].position.y = 0.845-punch*0.041
	for i in cast.size():
		var pair: Array = cast[i]
		var n = pair[0]
		if walking: n.anim(true,dt,1.45)
		else:
			n.idle_tick(dt)
			n.inner.rotation.z = 0.033*sin(beat*0.5+i*0.27) if live else 0.0
			n.neck.rotation.x = 0.048*cos(beat+i*0.12) if live else 0.0
		n._hl.position = pair[2]
		n._hr.position = pair[3]
		if pair[4]!=null:
			pair[4].visible = sounding
			pair[4].scale.y = 0.032+0.036*punch
		if not live: continue
		match pair[1]:
			"baton":
				n._hr.position = Vector3(0.45+0.26*sin(beat),1.04-0.37*cos(beat),0.36)
				n._hr.rotation.z = 0.57*sin(beat)
				n._hl.position = Vector3(-0.47,0.94+0.21*sin(beat/2),0.39)
			"piano":
				n._hr.position.x = (last_key-10)*0.092
				n._hr.position.y += (1-punch)*0.14
				n._hl.position.y += absf(sin(beat))*0.11
			"drum":
				n._hl.position.y += 0.123*(1+cos(beat))
				n._hr.position.y += 0.123*(1-cos(beat))
			"bottle": n._hr.position.y += 0.18*sin(beat*2)
			"guitar": n._hl.position.y += 0.135*sin(beat*2)
			"flute","brass","reed": n._hr.position.y += punch*0.043

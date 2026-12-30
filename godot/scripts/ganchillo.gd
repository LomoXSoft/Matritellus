extends "res://scripts/pleita.gd"
## Shares the table, modal input phase and fonts with Felipe's workshop.
## One pull works a cluster of stitches. Each round keeps its own spool.
const Yarn = preload("res://scripts/lana.gd")
const Blanket = preload("res://scripts/manta_lana.gd")
const WORKS := ["tapete","jersey","bufanda","gorro","manta"]
const NAMES := ["mueble_tapete","gan_jersey","gan_bufanda","gan_gorro","mueble_manta"]
const ROUNDS := [[3,4,4],[4,5,4,6,5],[3,4,4,3],[4,4,6,4],[4,4,4,4,4,2]]
const THREAD := [[0,1,2],[1,0,2,0,1],[0,1,2,0],[1,2,0,2],[0,2,1,0,2,1]]
const SPOTS := [1,2,1,0,1,2,0,2,1,0,2,1,0,1,1,2,1,0,2,0,1,2,0,1]
const GO := Rect2(724,507,332,72)
const REVERSE := Rect2(52,535,180,59)
const WINE := Color("913b49")
const FAINT := Color("ddc9aa")
const JADE := Color("296e64")
var balls := [4,2,1]
var focus := 0
var cursor := 1
var pointer := -1
var leave_choice := 1
var error := -1
var pull := Vector2.ZERO

func begin(mission,first: bool) -> void:
	super.begin(mission,false)
	selection = 0
	stage = "choose"
	pointer = -1
	error = -1

func recipe() -> int:
	return Yarn.encode(balls)

func _tint(i: int) -> Color:
	return Color.hex((int(preload("res://scripts/creator.gd").OPTIONS[2].values[Yarn.DYES[i]])<<8)|255)

func choose(i: int) -> void:
	selection = i
	sku = WORKS[i]
	stage = "palette"
	count = 0
	focus = 0
	cursor = 1
	error = -1
	drag = -1
	queue_redraw()

func back() -> void:
	pointer = -1
	drag = -1
	error = -1
	if stage=="choose":
		close()
		M._return()
	elif stage=="palette" or count==0:
		stage = "choose" if stage=="palette" else "palette"
	else:
		stage = "leave"
		leave_choice = 1
	queue_redraw()

func _total() -> int:
	return ROUNDS[selection].reduce(func(a,b): return a+b,0)

func _round_at(n: int) -> int:
	for j in ROUNDS[selection].size():
		n -= ROUNDS[selection][j]
		if n<0: return j
	return ROUNDS[selection].size()-1

func target() -> int:
	if stage=="change": return THREAD[selection][_round_at(count)]
	return SPOTS[count] if count<_total() else 1

func _resume() -> void:
	error = -1
	if count==_total(): stage = "finish"
	elif count>0 and _round_at(count)!=_round_at(count-1): stage = "change"
	else: stage = "hook"
	queue_redraw()

func undo() -> void:
	if count>0:
		count -= 1
		_resume()
		if stage=="change": stage = "hook"

func play(which: int) -> void:
	if not visible: return
	error = -1
	match stage:
		"choose": choose(selection)
		"palette":
			_resume()
			cursor = 1
		"leave":
			if which==0: stage = "choose"
			else: _resume()
		"finish":
			stage = "done"
			Sfx.jingle([392,494,587,784],0.105)
			M.completed(sku)
			return
		"hook","change":
			cursor = which
			if which!=target():
				error = 2 if stage=="change" else (count%2)
				Sfx.beep(205,0.07,1,-19.0)
			elif stage=="change":
				stage = "hook"
				Sfx.beep(617,0.06,1,-17.0)
			else:
				count += 1
				flash = 0.21
				Sfx.beep(350+count*12,0.063,1,-17.0)
				_resume()
	queue_redraw()

func _card(i: int) -> Rect2:
	return Rect2(55+344*(i%3)+(172 if i>=3 else 0),124+(i/3)*226,322,205)

func _ball_at(i: int) -> Vector2:
	return Vector2(760+i*127,222)

func _loop_at(i: int) -> Vector2:
	return Vector2(143+i*201,448)

func _colour_at(i: int) -> Vector2:
	return Vector2(748+92*(i%4),338+90*(i/4))

func input(e: InputEvent) -> void:
	if not visible or e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed: back()
		return
	if e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 0
		if pointer>=0 and pointer!=id: return
		var pos := (get_global_transform().affine_inverse()*Vector2(e.position)-size*0.5)/_scale()+BASE*0.5
		if e is InputEventScreenDrag or e is InputEventMouseMotion:
			if drag>=0:
				tip = pos
				queue_redraw()
			return
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			var which := drag
			pointer = -1
			drag = -1
			if which>=0 and not (e is InputEventScreenTouch and e.canceled):
				var delta := pos-pull
				if delta.length()<24 or (delta.y>=23 and absf(delta.x)<146): play(which)
				else: error = 3
			queue_redraw()
			return
		if EXIT.has_point(pos):
			if stage=="leave": _resume()
			else: back()
		elif stage=="choose":
			for i in WORKS.size():
				if _card(i).has_point(pos): choose(i)
		elif stage=="leave":
			if GO.has_point(pos): play(1)
			elif REVERSE.has_point(pos): play(0)
		elif stage in ["palette","finish"] and GO.has_point(pos):
			play(1)
		elif stage!="palette" and REVERSE.has_point(pos):
			undo()
		elif stage in ["palette","change"]:
			for i in 3:
				if pos.distance_to(_ball_at(i))<61:
					if stage=="palette": focus = i
					else: play(i)
					queue_redraw()
					return
			if stage=="palette":
				for i in 8:
					if pos.distance_to(_colour_at(i))<46:
						balls[focus] = i
						focus = (focus+1)%3
						queue_redraw()
		elif stage=="hook":
			for i in 3:
				if pos.distance_to(_loop_at(i))<86:
					pointer = id
					pull = pos
					tip = pos
					cursor = i
					drag = i
					queue_redraw()
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		if stage=="leave": _resume()
		else: back()
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		play(leave_choice if stage=="leave" else cursor)
	elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
		var step := 1 if e.is_action_pressed("m_right") else -1
		if stage=="choose": selection = posmod(selection+step,WORKS.size())
		elif stage=="palette": balls[focus] = posmod(balls[focus]+step,8)
		elif stage=="leave": leave_choice = 1-leave_choice
		else: cursor = posmod(cursor+step,3)
	elif e.is_action_pressed("m_up") or e.is_action_pressed("m_down"):
		if stage=="choose": selection = mini(selection+3,4) if selection<3 else selection-3
		elif stage=="palette": focus = posmod(focus+(1 if e.is_action_pressed("m_down") else -1),3)
		elif stage not in ["leave","choose"]: undo()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("402920"))
	_board()
	for j in range(-2,10):
		var y := j*91
		draw_rect(Rect2(-700,y,2520,88),[Color("8f5030"),Color("925737"),Color("a1613d")][posmod(j,3)])
		for k in 6:
			var p := Vector2(-60+posmod(j*123+k*407,1230),y+9+12*k)
			draw_line(p,p+Vector2(183,0),Color("220f071c"),3)
	draw_rect(Rect2(-700,0,2520,103),PINE)
	draw_rect(Rect2(-700,100,2520,4),GOLD)
	_label(Loc.t("gan_title"),Rect2(165,4,790,56),37,PAPER,true)
	_label(Loc.t("uc_name") if stage=="choose" else Loc.t(NAMES[selection]),Rect2(165,52,790,39),23,Color("c2e1d3"))
	_panel(EXIT,PAPER)
	_label(Loc.t("uc_back"),EXIT,22,INK,true)
	if stage=="choose":
		for i in WORKS.size():
			var r := _card(i)
			_panel(r.grow(6),GOLD if i==selection else INK)
			_panel(r,PAPER)
			_label(Loc.t(NAMES[i]),Rect2(r.position.x,r.position.y+2,r.size.x,40),24,INK,true)
			_sample(i,r.get_center(),0.475,1.0)
			var reward := mini(M.remaining(),int(M.PIECES[WORKS[i]]))
			var label: String = Loc.t("gan_wear" if Yarn.GARMENTS.has(WORKS[i]) else "gan_home")
			if reward>0: label += "   ·   "+Loc.t("uc_give")%reward
			var footer := Rect2(r.position.x+8,r.end.y-41,r.size.x-16,34)
			_panel(footer,PINE)
			_label(label,footer,19,PAPER)
		_label(Loc.t("gan_cap")%M.remaining() if M.remaining()>0 else Loc.t("gan_free"),Rect2(70,562,980,60),22,PAPER)
		return
	var palette := stage=="palette"
	var sheet := Rect2(36,130,615,467 if palette else 237)
	_panel(sheet.grow(5),INK)
	_panel(sheet,PAPER)
	for i in 21:
		var x := 52+29*i
		draw_line(Vector2(x,137),Vector2(x,sheet.end.y-7),Color("8d795527"),1)
	for j in (15 if palette else 8):
		var y := 144+29*j
		draw_line(Vector2(43,y),Vector2(644,y),Color("8d795527"),1)
	_sample(selection,sheet.get_center()+Vector2(0,-19 if palette else 0),1.36 if palette else 0.83,1.0 if palette else float(count)/_total())
	_panel(Rect2(684,125,410,478),INK)
	_panel(Rect2(688,129,402,470),PAPER)
	var label: String = Loc.t("gan_colours") if palette else Loc.t("gan_round")%[_round_at(count)+1,ROUNDS[selection].size()]
	_label(label,Rect2(701,133,374,45),25,INK,true)
	for i in 3:
		var at := _ball_at(i)
		var active: bool = i==focus if palette else i==THREAD[selection][_round_at(count)]
		if active: draw_circle(at,47,GOLD,true,-1,true)
		if stage=="change" and cursor==i: draw_arc(at,52,0,TAU,48,PINE,4,true)
		_yarn(at,37,_tint(balls[i]))
		_label(str(i+1),Rect2(at.x-19,267,38,33),20,INK,true)
	if palette:
		for i in 8:
			var at := _colour_at(i)
			draw_circle(at,35,PINE if balls[focus]==i else FAINT,true,-1,true)
			_yarn(at,29,_tint(i))
		_label(Loc.t("gan_pick" if Touch.on else "gan_keys"),Rect2(46,540,595,47),21,INK)
		_button("gan_start")
		return
	if stage=="leave":
		_label(Loc.t("gan_leave"),Rect2(697,336,385,82),24,WINE,true)
		_panel((REVERSE if leave_choice==0 else GO).grow(6),GOLD)
		_panel(REVERSE,PAPER)
		_button("gan_stay")
		_label(Loc.t("gan_drop"),REVERSE,22,WINE,true)
		return
	if count>0:
		_panel(REVERSE,PAPER)
		_label(Loc.t("gan_undo"),REVERSE,22,INK,true)
	var msg := "gan_chain" if count==0 else "gan_loop"
	if stage=="change": msg = "gan_switch"
	if stage=="finish": msg = "gan_done"
	_label(Loc.t(msg),Rect2(695,314,390,49),25,PINE,true)
	for i in _total():
		var w := 342.0/_total()
		_panel(Rect2(717+w*i,383,w-2,14),JADE if i<count else FAINT,5)
	_label("%d / %d"%[count,_total()],Rect2(734,407,310,36),21,INK)
	if stage=="finish":
		_button("gan_cut")
		_scissors()
		return
	if stage=="hook":
		_needles()
	var hint_key := "gan_pull" if Touch.on else "gan_control"
	if stage=="change": hint_key = "gan_choose_yarn"
	if error>=0: hint_key = "gan_err"+str(error)
	_label(Loc.t(hint_key),Rect2(695,461,387,69),22,WINE if error>=0 else INK)
	var text: String = Loc.t("gan_next")%(target()+1)
	_label(text,Rect2(705,531,365,45),21,PINE,true)

func _button(key: String) -> void:
	_panel(GO.grow(4),GOLD)
	_panel(GO,PINE)
	_label(Loc.t(key),GO,26,PAPER,true)

func _yarn(p: Vector2,r: float,c: Color) -> void:
	draw_circle(p+Vector2(0,3),r+2,INK,true,-1,true)
	draw_circle(p,r,c.darkened(0.13),true,-1,true)
	for i in range(-3,4):
		var pts := PackedVector2Array()
		for j in 17:
			var a := float(j)/8-1
			var x := a*sqrt(1.0-i*i*0.055)
			pts.append(p+Vector2(x,i*0.225+0.12*(1-a*a)).rotated(-0.56)*r*0.94)
		draw_polyline(pts,c.lightened(0.19),r*0.108,true)
	for i in range(-2,3):
		var pts := PackedVector2Array()
		for j in 18:
			var a := float(j)/8.5-1
			pts.append(p+Vector2(a*0.91,i*0.135-0.18*(1-a*a)).rotated(0.79)*r)
		draw_polyline(pts,c.darkened(0.21),r*0.155,true)
		draw_polyline(pts,c.lightened(0.08),r*0.092,true)

func _sample(kind: int,p: Vector2,k: float,amount: float) -> void:
	var colours := [_tint(balls[0]),_tint(balls[1]),_tint(balls[2])]
	draw_set_transform((size-BASE*_scale())*0.5+p*_scale(),0,Vector2.ONE*k*_scale())
	match WORKS[kind]:
		"tapete": _lace(colours,amount)
		"jersey": _jumper(colours,amount)
		"bufanda": _scarf(colours,amount)
		"gorro": _hat(colours,amount)
		"manta": _blanket(amount)
	_board()

func _lace(colours: Array,amount: float) -> void:
	for j in 12:
		var a := j*TAU/12
		var petal := PackedVector2Array()
		for i in 25:
			var t := i*TAU/24
			petal.append(Vector2(63-32*cos(t),16*sin(t)).rotated(a))
		var worked: bool = amount*11>=4+j/3
		draw_polyline(petal,INK if worked else FAINT,15,true)
		draw_polyline(petal,colours[1] if worked else PAPER,11,true)
		if worked:
			for i in range(0,24,2): draw_circle(petal[i],3,colours[1].lightened(0.3))
		for h in 2:
			var u := Vector2.from_angle(a+h*TAU/24)
			var b := u*102
			var edge: bool = amount*11>=8+j/3
			draw_circle(b,18,INK if edge else FAINT,true,-1,true)
			draw_circle(b,16,colours[2] if edge else PAPER,true,-1,true)
			draw_circle(b,7,colours[1] if edge else FAINT,true,-1,true)
	for i in 3:
		var c: Color = colours[0] if amount*11>=3-i else FAINT
		draw_circle(Vector2.ZERO,41-10*i,c.darkened(0.2),true,-1,true)
		draw_circle(Vector2.ZERO,38-10*i,c,true,-1,true)
	for j in 12:
		draw_circle(Vector2.from_angle(j*TAU/12)*30,5,colours[2] if amount>0.25 else PAPER,true,-1,true)
	draw_circle(Vector2.ZERO,15,colours[1] if amount>0 else PAPER,true,-1,true)

func _jumper(colours: Array,amount: float) -> void:
	var cut := PackedVector2Array([Vector2(-39,-109),Vector2(-93,-93),Vector2(-160,50),Vector2(-112,74),
		Vector2(-84,14),Vector2(-85,109),Vector2(85,109),Vector2(84,14),Vector2(112,74),Vector2(160,50),
		Vector2(93,-93),Vector2(39,-109),Vector2(-39,-109)])
	draw_colored_polygon(cut,FAINT)
	# Work the sleeves between their actual slanted seams, cuff first.
	for sign_x in [-1,1]:
		var outside := Vector2(160*sign_x,50)
		var inside := Vector2(112*sign_x,74)
		var step := Vector2(-67*sign_x,-143)/17.0
		for i in 17:
			var a := outside+step*i
			var b := inside+step*i
			var worked := i+6<=roundi(amount*24)
			var col: Color = (colours[1] if i<2 or i==15 else colours[0]) if worked else FAINT
			draw_colored_polygon(PackedVector2Array([a,b,b+step*1.1,a+step*1.1]),col)
			for j in 6:
				var p := a.lerp(b,(j+0.5)/6.0)
				draw_line(p,p+step*0.8,col.lightened(0.19),2,true)
	for i in 24:
		var y := 104-i*9
		var worked := i+1<=roundi(amount*24)
		var c: Color = colours[1] if i<3 or i in [8,18,22,23] else colours[0]
		var span := 83 if i<22 else (78 if i==22 else 48)
		draw_line(Vector2(-span,y),Vector2(span,y),c if worked else FAINT,9)
		for j in range(-10,11):
			var x := j*8
			if absi(x)>span-3: continue
			var d := absi(posmod(j+3,6)-3)+absi(i-13)
			var yarn: Color = c
			if i>=10 and i<=16:
				if d==3: yarn = colours[1]
				elif d<=1 or d==5: yarn = colours[2]
			elif i in [6,20] and j%2==0: yarn = colours[2]
			if not worked: yarn = PAPER
			draw_line(Vector2(x-3,y-4),Vector2(x,y+3),yarn.darkened(0.09),4,true)
			draw_line(Vector2(x+3,y-4),Vector2(x,y+3),yarn.lightened(0.14),4,true)
	draw_polyline(cut,INK,4,true)
	draw_arc(Vector2(0,-113),33,0,PI,22,INK,18,true)
	draw_arc(Vector2(0,-113),33,0,PI,22,colours[1] if amount==1 else PAPER,13,true)

func _needles() -> void:
	var c := _tint(balls[THREAD[selection][_round_at(count)]])
	_strand(Vector2(82,486),Vector2(604,486),8,c)
	for i in 3:
		var b := _loop_at(i)
		var dy := clampf(tip.y-pull.y,0,40) if drag==i else 0.0
		if i==target():
			draw_circle(b,57,GOLD,true,-1,true)
			draw_circle(b,50,INK,true,-1,true)
		var loop := PackedVector2Array()
		for j in 33:
			var a := j*TAU/32
			loop.append(b+Vector2(37*sin(a),37*cos(a)+dy*(1+cos(a))*0.5))
		draw_polyline(loop,INK,18,true)
		draw_polyline(loop,c,13,true)
		draw_polyline(loop,c.lightened(0.35),4,true)
		_label(str(i+1),Rect2(b.x-20,b.y-23,40,46),25,PAPER,true)
		if i==cursor:
			var hook := b+Vector2(9,11+dy-22*flash)
			var end := hook+Vector2(101,48)
			_strand(hook,end,9,Color("dcd6c7"))
			draw_arc(hook+Vector2(0,7),7,PI*0.68,PI*1.8,12,Color("eae7db"),7,true)
			_strand(end-Vector2(39,18),end+Vector2(12,6),18,JADE)

func _scissors() -> void:
	_strand(Vector2(80,466),Vector2(617,466),9,_tint(balls[1]))
	for s in [-1,1]:
		var a := Vector2(365+38*s,532)
		draw_line(a,Vector2(365-55*s,388),INK,18,true)
		draw_line(a,Vector2(365-55*s,388),Color("e0e1da"),12,true)
		draw_arc(a,21,0,TAU,32,WINE,13,true)
	draw_circle(Vector2(365,473),8,GOLD)

func _rib(a: Vector2,b: Vector2,h: float,c: Color,n: int) -> void:
	var step := (b-a)/n
	var up := step.normalized().orthogonal()*h
	draw_line(a,b,c,h+1,true)
	for j in n:
		var mid := a+step*(j+0.5)
		draw_line(mid+up*0.39-step*0.36,mid-up*0.39,c.darkened(0.17),3,true)
		draw_line(mid+up*0.39+step*0.36,mid-up*0.39,c.lightened(0.21),3,true)

func _scarf(colours: Array,amount: float) -> void:
	var made := roundi(amount*14)
	# Two tails, a loose fold and alternating tassels.
	for side in [1,-1]:
		var start := Vector2(17*side,-59)
		var dy := Vector2(7*side,18 if side==1 else 21)
		var half := dy.normalized().orthogonal()*34.0
		draw_line(start,start+dy*7,INK,74,true)
		for j in 7:
			var mid := start+dy*(j+0.5)
			var worked: bool = made>=j+(1 if side==1 else 8)
			_rib(mid-half,mid+half,dy.length(),colours[j%3] if worked else FAINT,9)
		for i in 9:
			var knot := start+dy*7+half*((i-4)/4.3)
			var end := knot+dy*(0.78+0.1*(i%2))
			draw_line(knot,end,INK,7,true)
			draw_line(knot,end,colours[1+i%2] if made>=(7 if side==1 else 14) else FAINT,4,true)
	for i in 3:
		var a := Vector2(-74,-89+17*i)
		var b := Vector2(74,-72+17*i)
		draw_line(a,b,INK,23,true)
		_rib(a,b,18,colours[[0,2,1][i]] if made>i else FAINT,18)

func _hat(colours: Array,amount: float) -> void:
	var made := roundi(amount*18)
	var dome := PackedVector2Array([Vector2(-103,44)])
	for j in 33:
		dome.append(Vector2(0,27)+Vector2.from_angle(PI+j*PI/32)*103)
	dome.append(Vector2(103,44))
	draw_colored_polygon(dome,INK)
	for i in 19:
		var y := 44-i*6
		var span := sqrt(10000.0-(y-27)*(y-27))
		_rib(Vector2(-span,y),Vector2(span,y),6,colours[0] if made>=5+i/2 else FAINT,roundi(span/4.0))
	_panel(Rect2(-113,40,226,65),INK,13)
	for j in 4:
		var y := 94-14*j
		_rib(Vector2(-108,y),Vector2(108,y),14,colours[2 if j==1 else 1] if made>j else FAINT,24)
	var p := Vector2(0,-84)
	for pass_i in 2:
		for i in 10:
			var a := Vector2.from_angle(i*TAU/10)
			var c: Color = colours[2] if made>=15+i%4 else FAINT
			draw_circle(p+a*19,15-pass_i*3,INK if pass_i==0 else c,true,-1,true)
			if pass_i==1:
				draw_line(p+a*17,p+a*26,c.lightened(0.22),3,true)
	draw_circle(p,19,colours[2] if made==18 else FAINT,true,-1,true)

func _blanket(amount: float) -> void:
	var texture := Blanket.pattern(recipe())
	var n := roundi(amount*22)
	var corner := -texture.get_size()*0.5
	var rect := Rect2(corner,texture.get_size())
	draw_rect(rect.grow(3),INK)
	draw_rect(rect,FAINT)
	if n==22:
		draw_texture(texture,corner)
		return
	if n==21: draw_rect(rect, _tint(balls[1]),false,5)
	for j in 20:
		var q := Vector2(j%4,j/4)*Blanket.TILE+Vector2.ONE*Blanket.BORDER
		var patch := Rect2(corner+q,Vector2.ONE*Blanket.TILE)
		if j<n:
			draw_texture_rect_region(texture,patch,Rect2(q,patch.size))
		else:
			draw_rect(patch.grow(-1),PAPER,false,2)
			draw_circle(patch.get_center(),10,PAPER,false,3,true)

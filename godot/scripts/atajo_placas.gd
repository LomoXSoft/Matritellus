extends "res://scripts/rampa_patio.gd"
## Opposite the winery. Over the spoil bank, through the open end of the
## solar shed, then back onto the dirt lane along the rubble yard.
const LIP := Vector2(575,-497.8)
const RUN := 6.6
const HALF := 3.05
const RISE := 1.16
const TOE := LIP-Vector2.RIGHT*RUN
const TRACK := [Vector2(550.45,-495.41),Vector2(555.5,-495.85),
	Vector2(561,-497.14),Vector2(565,-497.8),TOE,LIP,
	Vector2(584,-497.8),Vector2(590,-497.6),Vector2(595,-496.35),
	Vector2(600,-494.1),Vector2(605,-491.2),Vector2(610,-487.85),
	Vector2(615,-485.85),Vector2(621,-485.84),Vector2(635,-487.85),
	Vector2(651,-489.7),Vector2(660,-489.45),Vector2(668,-487.6)]
const METAL := 0x4a5b63
const WOOD := 0xaf8055

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "AtajoPlacas"
	props.add_child(self)
	for part in W.traseras_bodega:
		if part.parte=="este" and not part.loading_gate.is_empty():
			gates.append(part.loading_gate)
	_mats["zahorra"] = W._tmat(0xc8aa82,"tierra",2.4)
	_mats["tierra"] = W._tmat(0xb59065,"tierra",2.5)
	_mats["marca"] = W._tmat(0x87725e,"tierra",1.9)
	home()
	_lay_map(PackedVector2Array([Vector2(556,-492.6),Vector2(560,-500.9),
		Vector2(566.8,-502.4),Vector2(575,-505.3),Vector2(587,-503.5),
		Vector2(595,-501.4),Vector2(602,-497),Vector2(596,-493.8),
		Vector2(587,-492.95),Vector2(570,-490),Vector2(564,-491.2)]),.014,"zahorra")
	_bank()
	_wheel_marks(TRACK)
	_stock()
	_commit()

# Both sides feather out into loose gravel. The short backslope is also
# driveable at walking speed, including in the opposite direction.
func _bank() -> void:
	var base := MapData.height(TOE)+.23
	var rows := [[562.4,0],[565.8,base+.04],[TOE.x,base],[LIP.x,base+RISE],
		[580.6,5.69],[584,5.27],[587.4,0]]
	var earth := PackedVector3Array()
	var crest := PackedVector3Array()
	var prev := PackedVector3Array()
	for i in rows.size():
		var row := PackedVector3Array()
		for side in [-1,1]:
			var p := Vector2(rows[i][0],LIP.y+side*HALF)
			var q := p+Vector2(.23*cos(i*4.8),side*(2.08+.43*sin(i*1.6+side)))
			var high := Vector3(p.x,rows[i][1],p.y)
			if i==0 or i==rows.size()-1:
				high = MapData.at(p,-.085)
			var low := MapData.at(q,-.09)
			row.append(low if side<0 else high)
			row.append(high if side<0 else low)
		if i>0:
			var faces := crest if i==3 else earth
			for k in 3:
				var key := "zahorra" if k==1 else "tierra"
				_facet(prev[k],row[k],row[k+1],key,faces)
				_facet(prev[k],row[k+1],prev[k+1],key,faces)
		prev = row
	var mid := (LIP+TOE)*.5
	var origin := Vector3(mid.x,base,mid.y)
	_collision(earth,origin,PI*.5)
	var lip := _collision(crest,origin,PI*.5)
	props.ramps.append({"p":mid,"h":PI*.5,"width":HALF*2,"length":RUN,
		"height":RISE,"body":lip,"placas":true})

func _stock() -> void:
	# Leave the turning area between the blue trailers and the tank alone.
	# Stacks of terracotta blocks with straps, spare steel tubes and skids.
	for row in [[556.1,-491.2,.09,2],[557.55,-491.25,.04,1],[564.5,-503.2,-.12,2],
			[566.15,-503.2,-.18,2],[567.8,-503.55,-.16,1],[582.5,-502.96,.14,2],
			[584.25,-503.25,.09,1],[590.05,-490.95,.16,2],[590.45,-489.35,.17,2],
			[590.7,-487.7,.1,1],[612,-495.23,.14,1],[613.54,-495.37,.1,2]]:
		_pallet(Vector2(row[0],row[1]),row[2],row[3])
	for q in [Vector2(571.45,-503.94),Vector2(593.3,-488.2)]:
		_pipes(q)
	# Tilt-bed farm trailer next to the stockpile, off the driving line.
	var q := Vector2(592.3,-503.1)
	_xf = Transform3D(Basis(Vector3.UP,.115),MapData.at(q,.02))
	var frame := _xf
	box(-2.44,.81,-1,4.88,.18,2,0x444543)
	for side in [-1,1]:
		bar(Vector3(-2.4,.85,side*.73),Vector3(-3.99,.53,0),.12,.13,METAL)
		for x in [.12,1.42]:
			_xf = frame*Transform3D(Basis(Vector3.RIGHT,side*PI*.5),Vector3(x,.48,side*.82))
			drum(Vector3.ZERO,.49,.49,.31,0x28282a,14)
			drum(Vector3(0,.31,0),.29,.29,.04,0xb7ac94,12)
			drum(Vector3(0,.35,0),.13,.13,.06,METAL,9)
			_xf = frame
		box(2.435,.83,side*.78-.13,.055,.14,.26,0xae3020)
	box(-3.52,-.04,-.055,.11,.73,.11,METAL)
	_xf = frame*Transform3D(Basis(Vector3.BACK,-.115),Vector3(2.38,1.0,0))
	box(-4.75,0,-1.03,4.75,.12,2.06,0x644331)
	for side in [-1,1]:
		for i in 3:
			box(-4.75,.12+i*.26,side*.983-.048,4.75,.24,.096,0x975339)
		for i in 5:
			box(-4.74+i*1.15,.09,side*1.048-.045,.11,.83,.09,0x713b29)
	box(-4.75,.1,-1,.1,.79,2,0x9d573c)
	box(-.09,.1,-1,.1,.79,2,0x894732)
	for i in 4:
		ball(Vector3(-.69-i*1.09,.62,sin(i)*.1),.87,0x998267,.53,8,4)
	solid(frame*Vector3(0,1.08,0),Vector3(4.9,2.2,2.26),.115)
	solid(frame*Vector3(-3.17,.57,0),Vector3(1.65,.44,.84),.115)
	home()
	# Gravel spilling off the compacted crest, clear of the wheel tracks.
	var rng := RandomNumberGenerator.new()
	rng.seed = 58917
	for i in 95:
		var s := -1 if i%2 else 1
		var p := Vector2(rng.randf_range(565,583),LIP.y+s*rng.randf_range(3.35,4.58))
		var r := rng.randf_range(.04,.18)
		ball(Vector3(p.x,MapData.foot(p)-r*.08,p.y),r,[0xab8662,0xb79e7d,0xc0ad8e][i%3],.65,5,3)

func _pallet(q: Vector2, angle: float, count: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP,angle),MapData.at(q))
	for j in count:
		var y := j*1.03
		for i in 3:
			box(-.65+.56*i,y-.08,-.525,.17,.22,1.05,0x755132)
		for i in 5:
			box(-.69,y+.14,-.54+.22*i,1.38,.05,.18,WOOD)
		for i in 4:
			box(-.63,y+.19+i*.205,-.5,1.26,.195,1,0xa76445 if j==0 else 0xbb784f)
		for side in [-1,1]:
			box(side*.39-.026,y+.15,-.513,.052,.88,1.026,0x47443c)
	solid(_xf*Vector3(0,.51*count,0),Vector3(1.35,1.04*count,1.1),angle)
	home()

func _pipes(q: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP,.164),MapData.at(q))
	var frame := _xf
	for x in [-1.4,1.4]:
		box(x-.08,-.12,-.76,.16,.34,1.52,WOOD)
	for i in 3:
		for j in 3-i:
			_xf = frame*Transform3D(Basis(Vector3.BACK,-PI*.5),Vector3(-2.19,.47+i*.406,(i-2)*.24+j*.48))
			drum(Vector3.ZERO,.238,.238,4.38,0x777e81,12)
			for y in [-.008,4.381]:
				drum(Vector3(0,y,0),.193,.193,.007,0x333b40,12)
	solid(frame*Vector3(0,.69,0),Vector3(4.4,1.5,1.48),.164)
	home()

static func clearance(p: Vector2,yaw: float) -> float:
	var f := Vector2(sin(yaw),cos(yaw))
	var centre := Geometry2D.get_closest_point_to_segment(Vector2(603,-491),p,p-f*7)
	return 1.0-smoothstep(11,18,centre.distance_to(Vector2(603,-491)))

func _physics_process(dt: float) -> void:
	var g = props.game
	if gates.is_empty() or g.player==null:
		return
	var car = g.in_car
	var p: Vector2 = g.player.p if car==null else car.p
	if race_open or gates[0].slide>0 or p.distance_squared_to(gates[0].p)<26*26:
		_slide(gates[0],p,car,dt)

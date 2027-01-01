extends RefCounted
## Extra features shared by the creator, NPCs and portrait models. Geometry
## is cached independently of skin and hair colour, like the original brows.
const Parts = preload("res://scripts/parts.gd")
const Shapes = preload("res://scripts/silueta.gd")
static var meshes := {}

# Change proportions around the base of the chin. Apply this to the finished
# pieces, leaving the animated neck and the shared meshes untouched.
const HEADS := [Vector3.ONE,Vector3(0.90,1.10,0.98),Vector3(1.13,0.93,1.03),
	Vector3(0.87,0.89,0.93),Vector3(1.12,1.11,1.07)]

static func head_fit(o: Dictionary) -> Transform3D:
	var size: Vector3 = HEADS[clampi(int(o.get("head_shape",0)),0,HEADS.size()-1)]
	return Transform3D(Basis.from_scale(size),Vector3.UP*0.94*(1.0-size.y))

# Local x of the lobe, also used to move the clasp of every earring.
const LOBE := [0.0,0.025,0.053,0.036]
static func ears(c,kind: int,skin: int) -> void:
	if kind<=0 or kind>=LOBE.size(): return
	var shade: int = c._mix(skin,0x972d28,0.32)
	var wide := 0.091 if kind==2 else 0.069
	var tall := 0.077 if kind==1 else 0.099
	for s in [-1.0,1.0]:
		var centre := Vector3(s*(0.477+LOBE[kind]),1.361,0.016)
		var rot := Vector3(0,s*0.54,-s*0.25 if kind==2 else 0.0)
		c._acc("ball",skin,centre,Vector3(wide,tall,0.05)).rotation = rot
		var within := centre+Vector3(s*0.023,0.005,0.04)
		c._acc("ball",shade,within,Vector3(wide*0.56,tall*0.58,0.012)).rotation = rot
		if kind==3:
			c._acc("ball",skin,centre+Vector3(s*0.018,-0.078,0.0),Vector3(0.047,0.059,0.044))

static func cheeks(c,o: Dictionary,skin: int) -> void:
	var kind := int(o.get("blush",0))
	if kind==1 or (kind==0 and o.get("eyes",0)==9): return
	var heavy: bool = c.physique==Shapes.TERNESCO
	if heavy and o.get("careta","")!="": return
	var tint := 0xf59a8c
	if kind==2: tint = c._mix(skin,0xf38b52,0.53)
	if kind==3: tint = c._mix(skin,0xd6313e,0.72)
	for sx in [-1.0,1.0]:
		if sx<0 and int(o.get("tatu_cara",0))==4: continue
		if kind==4:
			var key := "hatch"+str(sx)
			if not meshes.has(key):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for i in [-1,0,1]:
					c._ink(st,0.68*sx+i*0.096,-13,[[1.7,3.8],[0,0],[-1.7,-3.8]],0.010)
				meshes[key] = st.commit()
			c._beard_mesh_on(meshes[key],c._mix(skin,0xb3324b,0.76))
		elif heavy:
			c._acc("ball",tint,Vector3(sx*0.326,1.255,0.374),Vector3(0.108,0.067,0.044))
		else:
			c._acc("ball",tint,Vector3(sx*0.3,1.27,0.37),Vector3(0.09,0.06,0.04))

static func nose(c,kind: int,skin: int) -> void:
	var shade: int = c._mix(skin,0x743c30,0.22)
	match kind:
		3: # prominent bridge and a rounded tip, above the moustache
			var bridge = c._acc("ball",shade,Vector3(0,1.362,0.51),Vector3(0.049,0.083,0.057))
			bridge.rotation.x = -0.55
			c._acc("ball",shade,Vector3(0,1.331,0.555),Vector3(0.061,0.045,0.065))
		4:
			c._acc("ball",c._mix(skin,0xd64639,0.58),Vector3(0,1.352,0.523),Vector3(0.085,0.072,0.074))
		5:
			c._acc("ball",shade,Vector3(0,1.342,0.501),Vector3(0.093,0.043,0.048))
		6:
			c._acc("ball",shade,Vector3(0,1.359,0.511),Vector3(0.043,0.034,0.055)).rotation.x = -0.44

		7: # rounded tip with two small alae
			for s in [-1,1]:
				c._acc("ball",shade,Vector3(s*0.055,1.335,0.51),Vector3(0.044,0.034,0.047))
			c._acc("ball",c._mix(skin,0xb4593b,0.38),Vector3(0,1.35,0.548),Vector3(0.077,0.072,0.087))
		8:
			c._acc("cone",shade,Vector3(0,1.35,0.559),Vector3(0.058,0.166,0.058)).rotation.x = 1.76
		9:
			c._acc("ball",shade,Vector3(0,1.357,0.50),Vector3(0.077,0.053,0.036))
			for s in [-1,1]:
				c._acc("ball",c._mix(skin,0x371510,0.55),Vector3(s*0.032,1.341,0.529),Vector3(0.014,0.009,0.006))

static func skin_detail(c,o: Dictionary,skin: int,eye_height: float) -> void:
	var bags := int(o.get("bags",0))
	if bags>0:
		# Follow the lower lid while the eyes blink. Keep clear of the blush.
		var e := -9.0 if int(o.get("eyes",0)) in [4,5,9] else -11.0-(eye_height-0.098)*95.0
		var key := Vector2i(bags,roundi(e*100))
		if not meshes.has(key):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var r := 0.012 if bags==1 else 0.022
			for side in [-1,1]:
				c._ink(st,side*0.35,e,[[-10,3.8,0.003],[-6,1,r*0.76],[0,0,r],[6,1,r*0.76],[10,3.8,0.003]],r)
			meshes[key] = st.commit()
		c._beard_mesh_on(meshes[key],c._mix(skin,0x4a2d49,0.29 if bags==1 else 0.49))
	var mark := int(o.get("mark",0))
	if mark==0: return
	var dark: int = c._mix(skin,0x28141a,0.85)
	match mark:
		7: # crow's feet, above the cheeks and outside the blink
			if not meshes.has("wrinkles"):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for s in [-1,1]:
					for i in [-1,0,1]:
						c._ink(st,s*0.64,2,[[0,i*1.6],[s*5,i*3.4-0.5],[s*11,i*5.7-1.6]],0.010,0.002)
				meshes.wrinkles = st.commit()
			c._beard_mesh_on(meshes.wrinkles,c._mix(skin,0x431c17,0.56))
		8:
			if not meshes.has("birthmark"):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				c._ink(st,-0.81,10,[[-7,1,0.003],[-5,1,0.039],[-2,1,0.056],[1,-1,0.064],[5,-2,0.044],[7,-2,0.002]],0.02)
				c._ink(st,-0.81,10,[[1,4,0.001],[3,4,0.025],[6,4,0.002]],0.01)
				meshes.birthmark = st.commit()
			c._beard_mesh_on(meshes.birthmark,c._mix(skin,0x791b36,0.63))
		6:
			# One mesh for Dani's asymmetric spots, clear of eyes and chin seam.
			if not meshes.has("granitos"):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for dot in [[-0.77,-4,0.016],[-0.61,-12,0.022],[-0.82,-14,0.014],
						[-0.43,-14,0.015],[-0.62,-21,0.021],[-0.39,-24,0.012],
						[-0.29,-30,0.019],[-0.19,-27,0.012],[0.33,-19,0.015],
						[0.51,-18,0.020],[0.64,-11,0.017],[0.76,-19,0.013],
						[0.81,-7,0.022],[0.54,-6,0.012],[0.91,1,0.014]]:
					var r: float = dot[2]
					var p: Vector3 = c._head_pt(dot[0],dot[1],0.523 if dot[1] in [-11,-12] else 0.503)
					var dx := Vector3.RIGHT.rotated(Vector3.UP,dot[0])*r
					c._add_face_tube(st,[p-dx,p-dx*0.6,p,p+dx*0.6,p+dx],
						[0.001,r*0.8,r,r*0.8,0.001],[0.001,r*0.42,r*0.6,r*0.42,0.001],false,8)
				meshes.granitos = st.commit()
			c._beard_mesh_on(meshes.granitos,c._mix(skin,0xbb3029,0.73))
		1:
			# Put the freckles on the visible surface, including the raised blush.
			var makeup := int(o.get("blush",0))
			var flat := makeup in [1,4] or (makeup==0 and int(o.get("eyes",0))==9)
			var blush := 0 if flat else (1 if int(o.get("tatu_cara",0))==4 else 2)
			var key := "freckles"+str(blush)
			if not meshes.has(key):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for s in [-1,1]:
					for dot in [[0.59,-6,0.012],[0.72,-9,0.013],[0.81,-12,0.010],
							[0.61,-13,0.011],[0.51,-17,0.009],[0.71,-19,0.011]]:
						var raised: bool = blush==2 or (blush==1 and s>0)
						var r := 0.506
						if raised and dot[1] in [-9,-12,-13]:
							r = 0.545 if dot[1]==-12 else 0.532
						var centre: Vector3 = c._head_pt(s*dot[0],dot[1]+0.7*s,r)
						var dx: Vector3 = Vector3.RIGHT.rotated(Vector3.UP,s*dot[0])*dot[2]
						c._add_face_tube(st,[centre-dx,centre,centre+dx],[0.002,dot[2],0.002],[0.002,0.009,0.002],false,6)
				meshes[key] = st.commit()
			c._beard_mesh_on(meshes[key],c._mix(skin,0x421a10,0.63))
		2,3,5:
			var spot := 0.54 if mark==2 else -0.54
			var p: Vector3 = c._head_pt(spot,-19.5,0.502)
			if c.physique==Shapes.TERNESCO:
				var origin := Vector3.UP*1.38
				p = origin+Shapes.cheek_point(p-origin)
			var wart := mark==5
			var bump = c._acc("ball",c._mix(skin,0x71352b,0.39) if wart else dark,p,
				Vector3(0.038,0.035,0.035) if wart else Vector3(0.019,0.019,0.011))
			bump.rotation = Vector3(0.34,spot,0)
		4:
			if not meshes.has("scar"):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				c._ink(st,0.77,0,[[9,10,0.003],[5,4,0.012],[-1,-1,0.010],[-1,-4,0.013],[-11,-13,0.002]],0.01)
				c._ink(st,0.77,0,[[-4,3],[2,-3]],0.006)
				meshes.scar = st.commit()
			c._beard_mesh_on(meshes.scar,c._mix(skin,0x922d28,0.58))

static func brows(c,kind: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var sections := []
		match kind:
			9: # one eyebrow raised
				sections.append([[0.15,21,0.022],[0.31,21,0.023],[0.52,20,0.013]] if side<0 else
					[[0.14,25,0.022],[0.26,30,0.024],[0.39,30,0.018],[0.55,24,0.009]])
			10: # shaved notch
				if side<0:
					sections.append([[0.13,21,0.028],[0.25,23,0.030],[0.335,24,0.026]])
					sections.append([[0.435,24,0.023],[0.56,20,0.012]])
				else:
					sections.append([[0.13,21,0.028],[0.25,23,0.030],[0.4,24,0.025],[0.56,20,0.012]])
			11:
				sections.append([[0.13,20,0.014],[0.33,20,0.013],[0.56,20,0.008]])
			12:
				sections.append([[0.12,19,0.012],[0.31,26,0.027],[0.37,26.8,0.022],[0.59,18.5,0.004]])
			13:
				sections.append([[0.10,22,0.036],[0.19,23,0.049],[0.36,23,0.046],[0.55,21,0.033],[0.62,19,0.006]])
			14:
				sections.append([[0.12,28,0.013],[0.19,27,0.026],[0.33,21,0.022],[0.46,19,0.014],[0.56,20,0.006]])
			15:
				sections.append([[0.10,19,0.015],[0.2,21,0.032],[0.34,22,0.028],[0.59,24,0.006]])
				sections.append([[0.2,21,0.011],[0.32,25,0.018],[0.41,29,0.002]])
				sections.append([[0.34,22,0.014],[0.48,25,0.017],[0.58,28,0.002]])
		for section in sections:
			var points := []
			var widths := []
			var depths := []
			for p in section:
				points.append(c._brow_pt(side*p[0],p[1],0.505))
				widths.append(p[2])
				depths.append(0.012)
			c._add_brow_tube(st,points,widths,depths)
	return st.commit()

static func beard(c,kind: int) -> ArrayMesh:
	if meshes.has(kind): return meshes[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := []
	match kind:
		14: # turned-up tips
			line = [[0.012,-15,0.015],[0.11,-15,0.036],[0.24,-18,0.04],[0.36,-18,0.028],
				[0.43,-15,0.019],[0.46,-11,0.012],[0.43,-9,0.005]]
		15:
			line = [[0.025,-12,0.014],[0.11,-12.5,0.021],[0.22,-14,0.017],[0.33,-16,0.006]]
		16: # short boxed beard, clean upper lip
			line = [[0,-48,0.072],[0.24,-46,0.081],[0.48,-41,0.088],[0.74,-32,0.073],
				[1.04,-19,0.049],[1.26,-6,0.027],[1.29,3,0.021]]
		17: # Soul patch
			_tuft(c,st,0,[[1.157,.458,.046,.017],[1.127,.442,.056,.021],[1.074,.411,.011,.014]])
		18: # Anchor
			_pair(c,st,[[.012,-14,.009],[.12,-14,.02],[.27,-16,.011],[.31,-17,.003]])
			_tuft(c,st,0,[[1.17,.465,.023,.013],[1.098,.431,.027,.02],[1.014,.373,.048,.025]])
			line = [[0,-46,.039],[.21,-44,.037],[.42,-39,.023],[.52,-32,.003]]
		19: # Pointed goatee
			_tuft(c,st,0,[[1.152,.436,.06,.03],[1.084,.403,.126,.055],
				[1.012,.369,.134,.079],[.932,.386,.092,.071],[.822,.453,.009,.012]])
		20: # Moustache joined to wide sideburns. Leave the chin bare.
			line = [[0,-14,.026],[.16,-15,.038],[.36,-21,.041],[.55,-25,.057],
				[.76,-27,.091],[.998,-22,.098],[1.18,-10,.072],[1.24,2,.042],[1.26,9,.033]]
		21: # Balbo
			_pair(c,st,[[.003,-14,.02],[.132,-15,.042],[.267,-18,.032],[.36,-23,.008]])
			_tuft(c,st,0,[[1.17,.462,.056,.017],[1.108,.425,.076,.031],[1.015,.37,.111,.044]])
			line = [[0,-49,.085],[.32,-47,.079],[.58,-41,.063],[.78,-33,.045],[.9,-25,.008]]
		22,23,24:
			_full_beard(c,st,kind)
	if not line.is_empty():
		_pair(c,st,line)
	meshes[kind] = st.commit()
	return meshes[kind]

# Symmetrical strokes on the sphere. Arc in radians, elevation in degrees,
# half-width, optional depth. All strokes share one mesh and hair material.
static func _pair(c,st: SurfaceTool,line: Array) -> void:
	for side in [-1,1]:
		var points := []
		var widths := []
		var depths := []
		for pt in line:
			points.append(c._head_pt(side*pt[0],pt[1],0.513))
			widths.append(pt[2])
			depths.append(pt[3] if pt.size()>3 else minf(pt[2],0.024))
		c._add_face_tube(st,points,widths,depths)

# Below the chin, shape a lock in profile instead of curling it under the head.
# Each ring describes height, forward reach, width, depth and optional lateral offset.
static func _tuft(c,st: SurfaceTool,side: int,rows: Array) -> void:
	var points := []
	var widths := []
	var depths := []
	for r in rows:
		points.append(Vector3(side*r[4] if r.size()>4 else 0,r[0],r[1]))
		widths.append(r[2])
		depths.append(r[3])
	c._add_face_tube(st,points,widths,depths,false,12)

static func _full_beard(c,st: SurfaceTool,kind: int) -> void:
	_pair(c,st,[[0,-42,.108,.056],[.24,-40,.126,.071],[.47,-36,.131,.078],
		[.73,-31,.12,.068],[.95,-24,.097,.039],[1.16,-11,.064],[1.25,4,.034]])
	_pair(c,st,[[.004,-14,.021],[.129,-16,.048,.035],[.268,-19,.052,.04],
		[.367,-24,.047,.034],[.431,-32,.031]])
	match kind:
		22: # Square base
			_tuft(c,st,0,[[1.155,.404,.119,.047],[1.067,.36,.298,.114],
				[.944,.367,.284,.118],[.877,.385,.253,.099],[.844,.388,.031,.042]])
		23: # Ducktail
			_tuft(c,st,0,[[1.169,.419,.072,.054],[1.091,.382,.246,.105],
				[.98,.38,.213,.114],[.887,.409,.144,.103],[.783,.462,.074,.063],[.719,.516,.009,.008]])
		24: # Forked beard
			for side in [-1,1]:
				_tuft(c,st,side,[[1.119,.396,.088,.052,.072],[1.041,.374,.145,.096,.101],
					[.947,.38,.119,.106,.114],[.862,.421,.081,.072,.138],[.784,.468,.011,.009,.176]])

# A curved scalp with an actual hairline, open temples and tapered sideburns.
# Under a hat only the part below the brim remains.
static func hair(c,style: int,colour: int,cut: int) -> void:
	var hat: String = c.look.get("hat","")
	var open := cut==0 or hat in ["visera","cinta"]
	var limit := 90 if open else (38 if cut==2 or hat=="beisbol_atras" else 28)
	var key := Vector2i(style,limit)
	if not meshes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var fringe := style in [47,48]
		var arc := 1.03 if fringe else 0.0
		const ROWS := 10
		for i in 65:
			var a := lerpf(arc,TAU-arc,i/64.0)
			var b := minf(a,TAU-a)
			var low := lerpf(38,-24,smoothstep(0.73,2.14,b))
			low -= 14*exp(-pow((b-1.26)/0.12,2))
			var high := float(limit)
			if style in [50,51]:
				low = _fade_line(b,style)
			elif fringe:
				low = lerpf(12,-23,smoothstep(1.09,2.23,b))-12*exp(-pow((b-1.29)/0.12,2))
				high = minf(high,lerpf(12,31,smoothstep(1.03,1.56,b)))
			elif style==46:
				low += 16*exp(-pow((b-0.58)/0.29,2))
			else:
				low -= (10+5*sin(6*a))*exp(-pow((a-0.51)/0.52,2))
			low = minf(low,high-0.3)
			for j in ROWS+1:
				var t := clampf((j-1.0)/(ROWS-2),0,1)
				var e := lerpf(low,high,t)
				var r := 0.526+0.009*cos(12*a)*sin(PI*t)
				if j==0 or (j==ROWS and high<90) or (fringe and i in [0,64]): r=0.483
				var v: Vector3 = c._brow_pt(a,e,r)
				st.set_normal(v.normalized())
				st.add_vertex(Vector3.UP*1.38+v)
				if i>0 and j>0:
					var p := i*(ROWS+1)+j
					for q in [p-ROWS-2,p,p-1,p-ROWS-2,p-ROWS-1,p]:
						st.add_index(q)
		if open and style==48: # long strands combed across the bald spot
			# The scalp uses indices. Strands append triangles directly.
			st.deindex()
			for i in 4:
				var line := []
				var z := 0.214-i*0.077
				for j in 17:
					var u := j/16.0
					var a := lerpf(-1.28,1.25-i*0.03,u)
					var r := sqrt(0.524*0.524-z*z)
					line.append(Vector3(r*sin(a),1.38+r*cos(a)+0.029*sin(PI*u),z-0.05*u))
				c._add_strand(st,line,0.038,0.012)
			st.index()
		meshes[key] = st.commit()
	if style in [50,51]:
		_fade(c,style,colour,limit)
	c._beard_mesh_on(meshes[key],colour)
	if not open: return
	if style==46:
		for i in 3:
			var lock = c._add("ball",colour,Vector3(0,1.795+i*0.029,0.305-i*0.127),Vector3(0.235+i*0.038,0.156,0.142))
			lock.rotation.z = -0.22
	elif style==49:
		for i in 3:
			var lock = c._add("ball",colour,Vector3(0.124-i*0.127,1.709+i*0.049,0.342-i*0.061),Vector3(0.256,0.085,0.106))
			lock.rotation.z = -0.48
			lock.rotation.y = 0.4
	elif style==50: # side sweep
		for i in 3:
			var lock = c._add("ball",colour,Vector3(.056-.036*i,1.746+.043*i,.306-.096*i),Vector3(.303,.121,.133))
			lock.rotation.z = .24
	elif style==51: # short textured crop
		for i in 5:
			var x := (i-2)*.111
			var lock = c._add("ball",colour,Vector3(x,1.801-1.08*x*x,.259),Vector3(.111,.139,.161))
			lock.rotation.x = .33

static func _fade_line(b: float,style: int) -> float:
	var side := smoothstep(.57,1.68,absf(b))
	return lerpf(39.0,12.0 if style==50 else 31.0,side)-10.0*smoothstep(1.7,2.7,absf(b))

# Only generate the translucent band below the solid top. Dye and body shape
# reuse the same material and cheek adjustment as the other close cuts.
static var _fade_mats := {}
static func _fade(c,style: int,colour: int,limit: int) -> void:
	var key := Vector2i(-style,limit)
	if not meshes.has(key):
		meshes[key] = c._shave_zone(func(b: float,e: float) -> float:
			var line := _fade_line(b,style)
			var span := lerpf(3,25,smoothstep(.57,1.18,absf(b)))
			return smoothstep(line-span,line,e) if e<=minf(line+4,limit) else 0.0,-27.0,44.0)
	if not _fade_mats.has(colour):
		var mat: StandardMaterial3D = c._shave_mat.duplicate()
		mat.albedo_color = Color(Parts.col(colour),.94)
		_fade_mats[colour] = mat
	var fade := MeshInstance3D.new()
	fade.mesh = Shapes.cheeks(meshes[key]) if c.physique==Shapes.TERNESCO else meshes[key]
	fade.material_override = _fade_mats[colour]
	fade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.neck.add_child(fade)

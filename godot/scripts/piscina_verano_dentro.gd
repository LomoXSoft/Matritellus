extends "res://scripts/parcela.gd"
## Walkable open-air set. The inexpensive street frontage stays in town.
const AXIS := Vector2(0.985,0.172)
const SMALL := Vector2(49.7,-16.6)
const CREAM := 0xfff5dc
const GREEN := 0x185642
const INOX := 0xb9cbd1
const OCHRE := 0xd59d51
const SLATE := 0x354e53
const BLUE := 0x2479a6
const CLAY := 0xab5644
const SAND := 0xe9ce99
const GARDEN := [Vector2(-34,-37),Vector2(-26,-37),Vector2(-26,-44),Vector2(53.8,-44),Vector2(62.1,48),Vector2(-34,48)]
var kiosk := preload("res://scripts/chiringuito.gd").new()
var visitors := preload("res://scripts/banistas.gd").new()
var awning: Node3D
var fiesta: Node3D
var bath := preload("res://scripts/bano.gd").new()
var basins: Array = []
var shades := 0
var parasols: Array[Vector2] = []
var benches: Array = []
var canopy: Node3D

const Seats := preload("res://scripts/asientos.gd")
const INSIDE := Vector2(-750,-1800)
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var in_h := atan2(AXIS.x,AXIS.y)
const TicketOffice := preload("res://scripts/piscina_verano_taquilla.gd")
var taquilla := TicketOffice.new()
var open: bool:
	get:
		return golismeo() or TicketOffice.bathing(W.get_parent())
var closed_key: String:
	get:
		if W.get_parent().weekday==5:
			return "vs_closed"
		return "verano_sd" if W.get_parent().weekday>=5 else "verano_lv"
var enter_key: String:
	get:
		return "verano_prompt" if TicketOffice.remaining(W.get_parent())==0 else "p_entrar"
var al_aire := true
var shown := false
var site: Dictionary
var _radius2: float
var _seats: Array = []

func setup(world,door: Vector2,spawn: Vector2) -> void:
	W = world
	name = "PiscinaVeranoDentro"
	door_out = door
	out_spawn = spawn
	out_h = atan2(-AXIS.x,-AXIS.y)
	_frame(INSIDE,AXIS.normalized(),MapData.height(INSIDE)+0.25)
	in_door = spot(-33.87,10.36)
	in_spawn = spot(-29,10.36)
	site = _poly_deck(PackedVector2Array(GARDEN),level)
	_radius2 = site.r2
	visible = false
	process_priority = 100
	W.add_child(self)
	set_process(false)

func request_entry(g) -> void:
	taquilla.request(g,self)

func room_at(_p: Vector2) -> Dictionary:
	return {} # Use the outdoor camera even when crossing the ticket hall.

func contains(p: Vector2) -> bool:
	return p.distance_squared_to(site.o)<_radius2 and Geometry2D.is_point_in_polygon(p,site.poly)

# Build only on the first visit. The body lives under World and the floor and
# seats are global, so hiding the geometry alone would leave them in the fields.
func prepare_visit(on: bool) -> void:
	if shown==on:
		return
	if body==null:
		var start := Seats.list.size()
		_build()
		_seats = Seats.list.slice(start)
		MapData.decks.append(site)
	elif on:
		Seats.list.append_array(_seats)
	else:
		for s in _seats:
			Seats.list.erase(s)
	site.r2 = _radius2 if on else 0.0
	# He can reach the kiosk while the lawn is still unloaded.
	if on:
		var kid = W.get_parent().named.get("nino_negro")
		if kid!=null and contains(kid.p) and kid.state=="idle":
			kid.p = kid.home
			kid.reset_physics_interpolation()
	body.collision_layer = 1 if on else 0
	visible = on
	shown = on
	if on:
		bath.begin(W.get_parent(),self)
		kiosk.begin(W.get_parent(),self)
		visitors.begin(W.get_parent(),self)
		_lights(W.get_parent())
	else:
		bath.finish()
		visitors.finish()
		kiosk.finish()
	set_process(on)

func _build() -> void:
	_mats["lawn"] = W._tmat(0x699947,"grass",3.7)
	_mats["sand"] = W._tmat(0xf7dc9f,"tierra",6.0)
	_mats["paving"] = Tex.mat("granite_tile_03",Color(1.0,0.93,0.78))
	_surface_materials()
	flat(PackedVector2Array(GARDEN),0,"lawn")
	_perimeter()
	_paths()
	_basin(Vector2.ZERO,21.6,50.0,3.55)
	_basin(SMALL,8.5,16.3,3.18)
	_building()
	_kiosk()
	_garden()
	# The high camera sees a strip of the car park beyond the cutaway.
	box(-52,-0.22,-37,18,0.09,85,"hormigon")
	for i in 33:
		var line := -36.8+i*2.6
		if absf(line-10)>3.4:
			box(-39.52,-0.13,line,4.9,0.012,0.082,CREAM)
	box(-39.85,-0.13,7.74,5.85,0.115,4.52,0xc3b89f)
	# Tree line visible over the changing rooms from the water.
	for i in 8:
		var z := -34.2+i*10.4
		var x := -50.3-(z+34.2)*0.023
		drum(Vector3(x,-0.5,z),0.23,0.13,4.8,0x70604a,7)
		ball(Vector3(x,4.3+sin(i)*0.5,z),2.9,0x658237 if i%2 else 0x769046,1.06,8,5)
	_commit()

# The tiled floor, lap markers, refraction and caustics share one opaque
# surface. No reflection camera or screen texture on mobile.
func _surface_materials() -> void:
	var water := Shader.new()
	water.code = """
shader_type spatial;
uniform vec2 size;
uniform bool lanes;
uniform vec2 swimmer = vec2(-20.0);
uniform vec2 direction = vec2(0.0,1.0);
uniform float submerged = 0.0;
uniform bool nocturna = false;
uniform bool hunt = false;
uniform vec2 hoop0;
uniform vec2 hoop1;
uniform vec2 hoop2;
uniform vec2 hoop3;
uniform vec2 hoop4;
float hoop(vec2 at) {
	float r = length(at);
	return 1.0-smoothstep(0.048,0.081,abs(r-0.44));
}
void fragment() {
	vec2 p = UV * size;
	float t = TIME * 1.33;
	vec2 sway = vec2(sin(p.y*4.3 + t + sin(p.x*3.4)), cos(p.x*4.7-t+sin(p.y*4.2)));
	vec2 floor_p = p + sway * 0.042;
	vec2 grid = abs(fract(floor_p*10.0)-0.5);
	float grout = smoothstep(0.415,0.49,max(grid.x,grid.y)) * (1.0-smoothstep(0.018,0.068,length(fwidth(p))));
	float edge = min(min(p.x,size.x-p.x),min(p.y,size.y-p.y));
	vec3 base = mix(vec3(0.009,0.135,0.372),vec3(0.012,0.366,0.59),exp(-edge*0.52));
	if (lanes) {
		float x = abs(fract((floor_p.x-0.8)/2.5)-0.5)*2.5;
		float y = min(floor_p.y,size.y-floor_p.y);
		float mark = max((1.0-smoothstep(0.11,0.16,x))*step(1.65,y), (1.0-smoothstep(0.10,0.15,abs(y-1.72)))*step(x,0.54));
		base *= 1.0-mark*0.70*step(0.8,min(p.x,size.x-p.x));
	} else {
		base = mix(base,vec3(0.009,0.33,0.47),0.44);
	}
	vec2 q = p*5.7+sway*0.68;
	float light = sin(q.x+t*0.81)+cos(q.y-t*0.65)+sin(0.65*q.x+0.87*q.y+t);
	float caustic = pow(1.0-clamp(abs(light)*0.84,0.0,1.0),5.0);
	float sky = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	float wave = 0.5+0.24*sway.x+0.18*sway.y;
	ALBEDO = base*(1.0-sky*0.35) + vec3(0.21,0.68,0.91)*(0.10*caustic+grout*0.055+0.028*sway.x) + vec3(0.026,0.068,0.112)*sky*wave;
	if (nocturna) {
		float beam = exp(-0.49*edge)*pow(0.5+0.5*cos(p.y*0.79+0.3*sin(t)),3.0);
		EMISSION = vec3(0.006,0.27,0.39)*(0.42+beam+0.36*wave+caustic)*mix(0.64,1.0,step(0.023,base.b));
	}
	if (hunt) {
		float gold = max(max(hoop(floor_p-hoop0),hoop(floor_p-hoop1)),
			max(hoop(floor_p-hoop2),max(hoop(floor_p-hoop3),hoop(floor_p-hoop4))));
		ALBEDO = mix(ALBEDO,vec3(1.0,0.60,0.025),gold);
		EMISSION += vec3(0.43,0.23,0.01)*gold*(0.78+0.22*sin(4.0*t));
	}
	// An opaque pool costs no extra camera. Track the swimmer in pool metres.
	vec2 rel = p-swimmer;
	float r = length(rel);
	if (r<3.0) {
		float crest = r-0.58-fract(TIME*0.94)*0.96;
		float ring = (1.0-smoothstep(0.012,0.055,abs(crest+0.029*sway.x)))*(1.0-fract(TIME*0.94));
		vec2 local = vec2(dot(rel,vec2(direction.y,-direction.x)),dot(rel,direction));
		if (submerged>0.0) {
			vec2 u = local+0.027*sway;
			float body = min(length(u)-0.47,length((u+vec2(0,0.74))*vec2(1.0,0.65))-0.34);
			for (int k=0;k<2;k++) {
				float s = float(k)*2.0-1.0;
				float kick = 0.13*sin(TIME*7.0)*s;
				body = min(body,length(u-vec2(s*0.51,-0.36+kick*2.7))-0.13);
				body = min(body,length(u-vec2(s*0.17,-1.34-kick))-0.14);
			}
			ALBEDO *= 1.0-0.52*submerged*(1.0-smoothstep(-0.02,0.06,body));
			if (r<1.2) {
				for (int k=0;k<5;k++) {
					float f = float(k);
					float age = fract(TIME*0.69+f*0.2);
					vec2 off = vec2(0.32*sin(f*2.7+age*1.8),0.3+age*0.64);
					float bubble = abs(length(local-off)-(0.018+age*0.038));
					ALBEDO += vec3(0.44,0.86,0.95)*(1.0-smoothstep(0.006,0.022,bubble))*submerged*(1.0-age);
				}
			}
		}
		float foam = 1.0-smoothstep(0.02,0.12,abs(r-0.45+0.036*sway.y));
		ALBEDO += vec3(0.43,0.72,0.84)*(foam*0.39+ring*0.45)*(0.66+0.31*sway.x)*(1.0-submerged);
	}
	NORMAL = normalize(NORMAL+vec3(sway.x,0.0,sway.y)*0.065);
	ROUGHNESS = 0.23;
	SPECULAR = 0.16;
}
"""
	for key in ["laps","shallow"]:
		var m := ShaderMaterial.new()
		m.shader = water
		m.set_shader_parameter("lanes",key=="laps")
		_mats[key] = m
	var wire := Shader.new()
	wire.code = """
shader_type spatial;
render_mode cull_disabled;
void fragment() {
	vec2 q = UV * vec2(12.,5.);
	vec2 line = abs(fract(q+0.5)-0.5);
	vec2 band = max(fwidth(q),vec2(0.001));
	vec2 mesh = (1.0-smoothstep(vec2(0.0),band+0.038,line))*clamp(0.092/band,0.1,1.0);
	ALBEDO = vec3(0.01,0.075,0.044);
	ALPHA = clamp(max(mesh.x,mesh.y),0.07,0.96);
}
"""
	var screen := ShaderMaterial.new()
	screen.shader = wire
	_mats["mesh"] = screen
	# Draw the grout per fragment, avoiding nearly 900 narrow boxes.
	var tile_shader := Shader.new()
	tile_shader.code = """
shader_type spatial;
uniform vec3 tint : source_color;
varying vec2 wall;
void vertex() {
	wall = vec2(abs(NORMAL.x)>0.5 ? VERTEX.z : VERTEX.x, VERTEX.y)*12.5;
}
void fragment() {
	vec2 gap = abs(fract(wall)-0.5);
	vec2 width = clamp(fwidth(wall),vec2(0.001),vec2(1.0));
	vec2 joint = smoothstep(vec2(0.455)-0.45*width,vec2(0.495)+0.4*width,gap);
	float grout = max(joint.x,joint.y)*(1.0-smoothstep(0.2,0.85,length(width)));
	float shade = fract(sin(dot(floor(wall),vec2(13.13,71.51)))*787.31);
	ALBEDO = mix(tint*(0.91+0.15*shade),vec3(0.67,0.74,0.77),grout*0.74);
	ROUGHNESS = 0.39;
}
"""
	for key in ["azul","rosa"]:
		var tiles_mat := ShaderMaterial.new()
		tiles_mat.shader = tile_shader
		tiles_mat.set_shader_parameter("tint",Parts.col(0x5388bc if key=="azul" else 0xc48582))
		_mats[key] = tiles_mat

func _block(pos: Vector3,d: Vector3,key) -> void:
	cbox(pos,d,key)
	solid(_xf*pos,d,_xf.basis.get_euler().y)

func _wall_run(a: Vector2,b: Vector2,h: float,key) -> void:
	var w := face(a,b)
	_block(Vector3(w/2,h/2-1.5,0),Vector3(w+0.08,h+3,0.24),key)
	box(-0.02,h,-0.165,w+0.04,0.085,0.33,CREAM)
	home()

func _perimeter() -> void:
	for i in GARDEN.size()-1:
		_wall_run(GARDEN[i],GARDEN[i+1],3.05 if i==3 else 2.48,"white")
	for ends in [Vector2(-37,-15),Vector2(23,48)]:
		var w := face(Vector2(-34,ends.x),Vector2(-34,ends.y))
		_block(Vector3(w/2,-0.19,0),Vector3(w,4.0,0.22),"white")
		for i in int(w):
			box(i,1.81,-0.12,0.65,0.48,0.24,"white")
		box(0,2.29,-0.14,w,0.16,0.28,CREAM)
		home()

func _pad(x: float,z: float,w: float,d: float,key,h := 0.037) -> void:
	box(x,-0.04,z,w,h+0.04,d,key)

func _paths() -> void:
	_pad(-34,7.45,17.4,5.1,"paving")
	_pad(-20,-34.5,3.6,68.6,"paving",0.049)
	_pad(-20,-34.5,40.5,2.18,0xd3b78f)
	_pad(-20,32,51.5,2.18,0xd3b78f)
	var span := face(Vector2(19.45,-33.5),Vector2(36.8,-16.6))
	_pad(-0.4,-1.03,span+0.7,2.06,0xd3b78f,0.042)
	home()
	_pad(36.25,-17.63,6.6,2.06,0xd3b78f)
	_pad(-26,-32,7.6,28.8,0xe3c7a6)
	_pad(-20,-28.45,2.5,51.8,0xcead84,0.056)
	for z in [-12.25,12.25]:
		_pad(-18,z,4,1.85,CREAM,0.062)

func _mesh_run(a: Vector2,b: Vector2) -> void:
	var length := face(a,b)
	var count := ceili(length/2.5)
	_block(Vector3(length/2,0.22,0),Vector3(length,0.44,0.16),"white")
	for j in count+1:
		box(length*j/count-0.032,0.42,-0.032,0.064,1.22,0.064,GREEN)
	for y in [0.49,0.58,1.48,1.57]:
		box(0,y,-0.012,length,0.018,0.024,GREEN)
	quad(Vector3(0,0.44,0),Vector3(length,0.44,0),Vector3(length,1.56,0),Vector3(0,1.56,0),"mesh",Vector3.BACK,[Vector2.ZERO,Vector2(length,0),Vector2(length,1.12),Vector2(0,1.12)])
	solid(_xf*Vector3(length/2,0.94,0),Vector3(length,1.4,0.12),_xf.basis.get_euler().y)
	home()

func _basin(p: Vector2,w: float,d: float,edge: float) -> void:
	basins.append(Rect2(p-Vector2(w,d)/2,Vector2(w,d)))
	var x := p.x-w/2
	var z := p.y-d/2
	var key := "laps" if p==Vector2.ZERO else "shallow"
	_mats[key].set_shader_parameter("size",Vector2(w,d))
	_pad(x-edge,z-edge,w+2*edge,d+2*edge,"paving",0.066)
	_pad(x-0.61,z-0.61,w+1.22,d+1.22,0xfcf9f0,0.082)
	_pad(x-0.34,z-0.34,w+0.68,d+0.68,0x68b4dd,0.095)
	quad(Vector3(x,0.102,z),Vector3(x+w,0.102,z),Vector3(x+w,0.102,z+d),Vector3(x,0.102,z+d),key,Vector3.UP,[Vector2.ZERO,Vector2(1,0),Vector2.ONE,Vector2(0,1)])
	# The walking controller stops here, including when jumping. Only bath.travel
	# moves inside this rectangle, without disabling any of the land collisions.
	solid(Vector3(p.x,1.14,p.y),Vector3(w,2.4,d))
	bath.water.append(_mats[key])
	for side in [-1,1]:
		var outer: float = p.x+side*(w/2+edge)
		var start := z-edge
		var gates := [-12.25,12.25] if key=="laps" else ([p.y] if side==-1 else [])
		for gz: float in gates:
			_mesh_run(Vector2(outer,start),Vector2(outer,gz-1.05))
			start = gz+1.05
			_shower(outer,gz,side)
		_mesh_run(Vector2(outer,start),Vector2(outer,z+d+edge))
		var end_z: float = p.y+side*(d/2+edge)
		_mesh_run(Vector2(x-edge,end_z),Vector2(x+w+edge,end_z))
		if key=="laps":
			for lz in [-21.8,-10.0,10.0,21.8]:
				_ladder(side*w/2,lz,side)
		else:
			_ladder(p.x+w*side/2,p.y+side*5.6,side)
	if key=="laps":
		_lift()
		_guard()
		for s in [-1,1]:
			var end: float = 27.77*s
			drum(Vector3(0,0.07,end),0.065,0.065,1.66,CREAM)
			_block(Vector3(0,1.61,end),Vector3(2.26,0.95,0.115),0x114369)
			box(-1.13,2.035,end-0.075,2.26,0.09,0.15,OCHRE)
			_sign("50 m  •  100 m",Vector3(0,1.78,end-0.075*s),40,CREAM,0.0058,s>0)
			_sign(Loc.t("vg_sign"),Vector3(0,1.41,end-0.075*s),36,0xffcf59,0.0058,s>0)
			solid(Vector3(0,0.65,end),Vector3(2.26,1.3,0.15))

func _shower(x: float,z: float,s: int) -> void:
	bath.showers.append(Vector2(x+s*0.4,z))
	var length := 4.65 if s==1 else 2.1
	_pad(minf(x,x+s*length),z-1.04,length,2.08,CREAM,0.074)
	for i in [-1,1]:
		var post := Vector3(x+s*0.4,0.07,z+i*0.94)
		drum(post,0.035,0.035,2.27,INOX,9)
		bar(post+Vector3.UP*2.26,Vector3(post.x,2.52,z),0.06,0.06,INOX)
		drum(post+Vector3(0,2.3,-i*0.39),0.115,0.046,0.1,INOX)
		solid(post+Vector3.UP,Vector3(0.09,2.1,0.09))
		for j in 9:
			box(x+s*0.4+j*0.036-0.16,0.077,z+0.77*i-0.07,0.019,0.006,0.14,SLATE)

func _ladder(x: float,z: float,s: int) -> void:
	bath.ladders.append({"point":Vector2(x,z),"side":s,"basin":basins.size()-1})
	for dz in [-0.36,0.36]:
		var a := Vector3(x-s*0.31,0.097,z+dz)
		var b := a+Vector3(s*1.03,0,0)
		var prev := a
		for i in range(1,10):
			var t := i/9.0
			var q := a.lerp(b,t)+Vector3.UP*(sin(PI*t)*0.56)
			bar(prev,q,0.056,0.056,INOX)
			prev = q
		drum(b,0.088,0.073,0.04,SLATE,9)
	box(x-0.17,0.097,z-0.08,0.34,0.006,0.16,CLAY)
	bar(Vector3(x-s*0.18,0.115,z-0.37),Vector3(x-s*0.18,0.115,z+0.37),0.12,0.036,INOX)
	solid(Vector3(x+s*0.25,0.23,z),Vector3(0.84,0.48,0.77))

func _lift() -> void:
	var p := Vector3(-11.63,0.08,5.85)
	drum(p,0.086,0.086,1.5,INOX)
	drum(p+Vector3.UP*1.45,0.09,0.07,0.42,BLUE)
	bar(p+Vector3.UP*1.36,p+Vector3(0.83,0.84,0),0.082,0.082,INOX)
	cbox(p+Vector3(0.88,0.49,0),Vector3(0.55,0.1,0.57),CREAM)
	cbox(p+Vector3(0.65,0.75,0),Vector3(0.1,0.52,0.57),CREAM)
	solid(p+Vector3(0,0.82,0),Vector3(0.4,1.75,0.5))

func _guard() -> void:
	for z in [-21.0,-20.3]:
		bar(Vector3(-13.6,0.06,z),Vector3(-12.9,1.93,z),0.07,0.07,CREAM)
		bar(Vector3(-12.25,0.06,z),Vector3(-12.9,1.93,z),0.07,0.07,CREAM)
	for i in 6:
		box(-13.6+0.11*i,0.29+i*0.29,-21,0.16,0.046,0.73,CREAM)
	_block(Vector3(-13.045,2,-20.65),Vector3(0.89,0.13,0.78),CREAM)
	box(-13.45,2.05,-21,0.07,0.45,0.7,BLUE)
	solid(Vector3(-12.95,1,-20.65),Vector3(1.38,2,0.85))

func _building() -> void:
	# Two matching locker rooms with a public passage through the middle.
	_pad(-34,-3,8.2,26,0xe2d6c6,0.051)
	for s in [-1,1]:
		_locker(s)
		_locker_shell(s)
		_palm(-22.07,10+9.13*s)
		_block(Vector3(-24.94,1.52,10+2.7*s),Vector3(0.27,3.04,0.29),CREAM)
		# Painted rails round the central passage.
		bar(Vector3(-24.4,0.95,10+2*s),Vector3(-20.3,0.95,10+2*s),0.065,0.067,CLAY)
		for x in [-24.38,-22.3,-20.3]:
			drum(Vector3(x,0,10+2*s),0.043,0.043,0.98,GREEN)
		solid(Vector3(-22.4,0.49,10+2*s),Vector3(4.12,1.0,0.13))
	# Ticket window and a poolside lending shelf.
	_block(Vector3(-32.8,0.6,8.37),Vector3(2.42,1.2,1.05),OCHRE)
	box(-34.12,1.2,7.77,2.65,0.09,1.26,"granite")
	for x in [-34,-31.6]:
		box(x-0.045,1.29,8.84,0.09,1.58,0.09,GREEN)
	box(-34,2.12,8.79,2.46,0.65,0.12,GREEN)
	_sign("TAQUILLA",Vector3(-32.77,2.44,8.87),68,CREAM,0.0044)
	box(-33.92,1.36,8.22,0.69,0.59,0.04,CREAM)
	for i in 5:
		box(-33.85,1.42+i*0.10,8.27,0.48+(i%2)*0.065,0.026,0.012,BLUE)
	_block(Vector3(-32.85,0.94,12.02),Vector3(1.33,1.84,0.37),0x6a4831)
	for i in 3:
		for j in 4:
			box(-33.45+j*0.308,0.32+i*0.5,11.72,0.266,0.365,0.11,[0x81beb8,CREAM,CLAY,0xe8c055,BLUE][(j+2*i)%5])
			box(-33.41+j*0.308,0.57+i*0.5,11.704,0.19,0.035,0.016,SLATE)
	box(-33.55,1.86,11.79,1.41,0.34,0.12,GREEN)
	_sign("BIBLIOPISCINA",Vector3(-32.85,2.03,11.774),46,CREAM,0.0032,true)
	for bounds in [Vector2(-15,7.44),Vector2(12.56,23)]:
		box(-34.13,-1.82,bounds.x,0.48,2.16,bounds.y-bounds.x,"granite")
		box(-34.15,0.34,bounds.x,0.5,0.113,bounds.y-bounds.x,CREAM)
	# Inside face of the double door, between the ticket window and bookshelf.
	_block(Vector3(-33.96,1.53,10),Vector3(0.19,3.06,4.8),OCHRE)
	box(-33.86,0.06,9.43,0.09,2.38,1.86,0x632f23)
	for j in 12:
		box(-33.76,0.09,9.47+j*0.15,0.04,2.28,0.14,0x873f2a)
	for z in [10.26,10.46]:
		bar(Vector3(-33.66,1.01,z),Vector3(-33.66,1.35,z),0.05,0.05,INOX)
	# Keep the walls with the rooms. Only the roof and its fittings lift away.
	_commit()
	canopy = Node3D.new()
	add_child(canopy)
	canopy.name = "CubiertaVestuarios"
	for z in [2.36,17.64]:
		box(-30.4,2.96,z-0.21,1.64,0.06,0.42,"foco")
	box(-35.25,3.02,-3.15,10.43,0.23,26.3,CREAM)
	box(-34.3,3.25,-3.16,8.8,0.55,26.32,OCHRE)
	box(-34.36,3.8,-3.2,8.92,0.085,26.4,CREAM)
	box(-33.85,3.89,-2.62,7.9,0.04,25.24,0x617078)
	for dz in [-8.7,-6.8,6.8,8.7]:
		box(-31.1,3.93,9.3+dz,1.6,0.19,1.38,CREAM)
		box(-31.04,4.12,9.36+dz,1.48,0.057,1.26,0x8db7cc)
	drum(Vector3(-30.1,3.0,10),5.41,5.41,0.38,OCHRE,36)
	drum(Vector3(-30.1,3.38,10),5.48,5.48,0.11,CREAM,36)
	_commit_merged(canopy)

func _locker(side: int) -> void:
	var z := 10.0+side*7.64
	var tile := 0x518ec8 if side<0 else 0xc98982
	var door := BLUE if side<0 else 0x985e69
	for i in 4:
		var q := z-3.85+i*1.83
		bath.cabins.append(Vector2(-32.02,q+0.91))
		box(-33.55,0.085,q,1.48,2.04,0.065,CREAM)
		box(-32.17,0.2,q+0.052,0.094,1.9,1.72,door)
		ball(Vector3(-32.035,1.04,q+1.53),0.062,INOX)
		_block(Vector3(-32.08,1.15,q),Vector3(0.08,2.3,0.078),INOX)
	box(-33.55,0.08,z+3.46,1.48,2.04,0.07,CREAM)
	solid(Vector3(-32.85,1,z-0.18),Vector3(1.53,2,7.36))
	_block(Vector3(-26.97,0.52,z+2.6),Vector3(1.02,1.04,3.38),tile)
	box(-26.55,1.22,z+0.96,0.13,0.91,3.27,INOX)
	for zz in [z+1.63,z+3.45]:
		drum(Vector3(-27,1.04,zz),0.19,0.31,0.085,CREAM)
		drum(Vector3(-27,1.126,zz),0.222,0.222,0.01,0xcedfe4)
		bar(Vector3(-26.67,1.05,zz),Vector3(-26.76,1.27,zz),0.053,0.06,SLATE)
	_block(Vector3(-26.95,0.46,z-1.94),Vector3(0.82,0.11,4.52),door)
	for b in [-3.88,-1.93,0.0]:
		box(-27.17,0.043,z+b,0.43,0.38,0.07,CREAM)
		box(-26.54,1.58,z+b,0.16,0.094,0.79,CREAM)
	seat(-26.95,0.52,z-1.95,1.92,Vector3.LEFT)

func _locker_shell(side: int) -> void:
	var z := 10.0+side*7.64
	var tile := "azul" if side<0 else "rosa"
	_block(Vector3(-33.82,1.54,z),Vector3(0.36,3.08,10.72),OCHRE)
	_block(Vector3(-30,1.54,z+side*5.25),Vector3(8,3.08,0.26),OCHRE)
	var inner := z-side*5.25
	_block(Vector3(-31.94,1.54,inner),Vector3(4.14,3.08,0.2),OCHRE)
	_block(Vector3(-27.07,1.54,inner),Vector3(2.1,3.08,0.2),OCHRE)
	box(-30,2.52,inner-0.1,2.08,0.5,0.2,OCHRE)
	# Grey high windows under the long cream eaves.
	_block(Vector3(-26.15,1.51,z),Vector3(0.28,3.02,10.55),0xf3e7d0)
	for i in 6:
		var at := z-4.9+i*1.67
		for x in [-34.055,-26.003]:
			box(x-0.04,1.73,at,0.08,1.14,1.43,0x805a3b)
			box(x-0.06,1.82,at+0.07,0.12,0.96,1.29,"vidrio")
	box(-26.01,0.065,inner+side*0.88-0.57,0.15,2.34,1.14,0x674529)
	box(-25.918,0.15,inner+side*0.88-0.48,0.09,2.13,0.96,SLATE)
	face(Vector2(-25.75,0),Vector2(-25.75,-1))
	_sign("VESTUARIOS",Vector3(-inner-side*0.88,2.65,0),40,GREEN,0.0045)
	home()
	# Small mosaic courses. Keep the two rooms on the same circulation plan.
	for x in [-33.59,-26.36]:
		box(x-0.039,0.049,z-5.12,0.078,2.98,10.24,tile)
	for i in 3:
		box(-26.48,2.14,z-3+i*2.6,0.1,0.78,1.55,0x905637)
		box(-26.51,2.21,z-2.94+i*2.6,0.06,0.64,1.43,0xd7e9f2)
	var far := z+side*5.05
	cbox(Vector3(-30.02,1.53,far),Vector3(7.46,3.04,0.224),tile)
	var glass_z := far-side*0.14
	for x in [-30.3,-29.97,-29.64]:
		for i in 9:
			box(x,0.055+i*0.326,glass_z-0.033,0.31,0.31,0.066,"foco")
	var bottle := Vector3(-28.45,0.99,far-side*0.29)
	drum(bottle,0.128,0.128,0.54,0xad251d)
	drum(bottle+Vector3.UP*0.54,0.073,0.05,0.095,SLATE)
	box(-28.65,1.82,glass_z-0.037,0.4,0.41,0.074,0xb3221d)
	box(-28.52,1.89,glass_z-0.047,0.14,0.235,0.094,CREAM)

func _kiosk() -> void:
	_block(Vector3(-31,1.55,-9),Vector3(6,3.1,12),OCHRE)
	box(-34.1,3.1,-15.08,6.35,0.19,12.16,CREAM)
	for z in [-12.2,-6.2]:
		box(-28.03,1.12,z-2.25,0.12,1.39,4.5,SLATE)
		box(-28.03,1.12,z-2.23,0.48,0.12,4.46,CREAM)
		for i in 6:
			var base := Vector3(-27.76,1.25,z-1.32+i*0.54)
			var col: int = [0xa54e3f,0x369882,0xe7a542][i%3]
			if i%2==0:
				drum(base,0.081,0.081,0.23,col,9)
				drum(base+Vector3.UP*0.23,0.081,0.042,0.068,col,9)
				drum(base+Vector3.UP*0.298,0.04,0.03,0.055,CREAM,8)
				drum(base+Vector3.UP*0.07,0.083,0.083,0.066,CREAM,9)
			else:
				drum(base,0.13,0.16,0.078,CREAM,10)
				for k in 8:
					bar(base+Vector3.UP*0.059,base+Vector3(0.107*cos(k*2),0.19+0.058*sin(k*3),0.104*sin(k*2)),0.028,0.027,0xffbf4b)
		for y in [1.71,2.1]:
			box(-27.88,y,z-2.22,0.085,0.041,4.41,0x9f6842)
			for k in 13:
				var px: float = z-1.98+0.31*k
				box(-27.88,y+0.04,px,0.065,0.245,0.172,[0x617b53,0x873d2b,0x985938,0x42797b][k%4])
				box(-27.811,y+0.105,px,0.015,0.064,0.172,0xd1bb93)
	face(Vector2(-27.78,0),Vector2(-27.78,-1))
	box(5.56,2.53,-0.14,6.88,0.56,0.17,CLAY)
	_sign("CHIRINGUITO",Vector3(9,2.8,0.05),60,CREAM,0.0064)
	home()
	face(Vector2(-27.6,0),Vector2(-27.6,-1))
	box(8.35,0.67,-0.27,1.72,1.7,0.11,0x965c37)
	box(8.42,0.76,-0.13,1.58,1.53,0.058,0x1e433a)
	for i in 4:
		_sign(["BOCATAS","SALCHIPAPAS","HELADOS","REFRESCOS"][i],Vector3(9.2,2.05-i*0.338,-0.058),49,CREAM,0.00355)
	home()
	_pad(-28,-26,8.13,22,0xd0b497,0.048)
	# Serving hatch in front of the stocked shelves. Leave the menu board
	# and the regular's spot clear, with room to pass the occupied tables.
	_block(Vector3(-26.88,0.56,-12.1),Vector3(1.42,1.08,2.95),0x138578)
	box(-27.6,1.08,-13.65,1.54,0.06,3.10,CREAM)
	for i in 12:
		box(-26.176,0.1,-13.52+i*0.244,0.024,0.91,0.049,0x45bba5)
	box(-26.16,0.87,-13.59,0.035,0.066,2.97,CREAM)
	box(-26.16,0.17,-13.59,0.035,0.066,2.97,CREAM)
	for z in [-24,-19,-14,-4]:
		for x in [-27.5,-20.67]:
			_block(Vector3(x,1.53,z),Vector3(0.1,3.05,0.1),CREAM)
		bar(Vector3(-27.5,3.02,z),Vector3(-20.67,3.02,z),0.14,0.13,CREAM)
	_commit()
	awning = Node3D.new()
	awning.name = "ToldoChiringuito"
	add_child(awning)
	for i in 20:
		box(-27.8,3.1,-24.5+1.05*i,7.5,0.096,1.045,0xf6e3bc if i%2 else 0xe9c17f)
	_commit_merged(awning)
	for z in [-21.55,-16.6,-11.6,-6.48]:
		var x := -23.66
		drum(Vector3(x,0.046,z),0.15,0.08,0.74,INOX)
		drum(Vector3(x,0.77,z),0.71,0.71,0.067,CREAM)
		solid(Vector3(x,0.42,z),Vector3(1.34,0.78,1.34))
		for s in [-1,1]:
			var q: float = z+s*1.04
			_block(Vector3(x,0.48,q+0.07*s),Vector3(0.56,0.08,0.74),CREAM)
			box(x-0.27,0.49,q+0.40*s-0.037,0.54,0.46,0.074,CREAM)
			for leg in [-0.2,0.2]:
				box(x+leg,0.04,q+0.07*s-0.29,0.05,0.43,0.58,CREAM)
			seat(x,0.52,q,0.18,Vector3.FORWARD*s)

func _tree(x: float,z: float,k: float,idx: int,y := 0.0) -> void:
	var p := Vector3(x,y,z)
	var trunk := 0x746047
	drum(p,0.255*k,0.145*k,3.8*k,trunk,8)
	solid(p+Vector3.UP*1.35,Vector3(0.43*k,2.7,0.43*k))
	for i in 4:
		var a := i*2.39+idx
		var v := Vector3(cos(a),0,sin(a))
		var low := p+Vector3.UP*(1.9*k)
		var crown := p+(v*1.32+Vector3.UP*(4.4+i*0.64))*k
		bar(low,crown,0.153,0.157,trunk)
		ball(crown,2.27*k,[0x41733f,0x729945,0x578433,0x85a542,0x3c7137][(i+idx)%5],1.10,8,5)

func _palm(x: float,z: float) -> void:
	var at := Vector3(x,0,z)
	drum(at,0.46,0.31,2.98,0x715031,10)
	for i in 10:
		drum(at+Vector3.UP*(i*0.278),0.33,0.46,0.28,0x896138 if i%2 else 0x724529,9)
	solid(at+Vector3.UP*1.45,Vector3(0.68,3,0.68))
	for i in 18:
		var a := i*2.4
		var dir := Vector3(cos(a),0,sin(a))
		var across := Vector3(-dir.z,0,dir.x)
		var origin := at+Vector3.UP*2.71
		var reach := 3.63-(i%3)*1.31
		var col: int = [0x335d31,0x487836,0x699637][i%3]
		for j in 8:
			var t := j*0.125
			var h := 2.98+0.69*(i%3)
			var start := origin+dir*t*reach+Vector3.UP*(h*t-2.85*t*t)
			t += 0.125
			var tip := origin+dir*t*reach+Vector3.UP*(h*t-2.85*t*t)
			bar(start,tip,0.053,0.038,0x72803a)
			for s in [-1,1]:
				var leaf: Vector3 = tip+dir*0.35+across*(s*(0.39-0.18*t))-Vector3.UP*(0.31*t)
				tri(start,tip,leaf,col,Vector3.UP)
				tri(start,tip,leaf,col,Vector3.DOWN)

func _parasol(p: Vector2) -> void:
	var base := Vector3(p.x,0,p.y)
	var h := 2.26+sin(p.y)*0.065
	shades += 1
	parasols.append(p)
	drum(base,0.091,0.074,h+0.67,0x5d402c,8)
	drum(base,0.119,0.108,0.31,CREAM,8)
	drum(base+Vector3.UP*(h-0.05),1.52,1.52,0.092,0x92643a,24)
	drum(base+Vector3.UP*(h+0.04),1.54,0.134,0.59,0xbe955a,24)
	drum(base+Vector3.UP*(h+0.61),0.195,0.072,0.27,0x957043,8)
	for i in 32:
		var a := TAU*i/32
		var v := Vector3(cos(a),0,sin(a))
		var tip := base+v*(1.575+0.03*cos(i*4))+Vector3.UP*(h-0.071-0.036*sin(i*7))
		var colour: int = [0xa9814e,0xd3af73,0xc7995c][i%3]
		tri(base+Vector3.UP*(h+0.67),tip,tip+Vector3(-v.z,0,v.x)*0.16,colour,Vector3.UP)
	solid(base+Vector3.UP*1.1,Vector3(0.155,2.2,0.155))

func _bench(x: float,z: float) -> void:
	benches.append(spot(x,z))
	face(Vector2(x,z),Vector2(x-1,z))
	_block(Vector3(0,0.48,0),Vector3(2.28,0.12,0.59),CREAM)
	box(-1.11,0.52,-0.305,2.22,0.52,0.119,CREAM)
	for s in [-0.94,0.94]:
		box(s-0.095,0,-0.28,0.19,0.47,0.53,CREAM)
		box(s-0.081,0.51,-0.22,0.162,0.22,0.47,CREAM)
	seat(0,0.54,0,0.84)
	home()

func _lamp(x: float,z: float) -> void:
	var pole := Vector3(x,0,z)
	drum(pole,0.091,0.05,3.7,CREAM,8)
	drum(pole+Vector3.UP*3.67,0.082,0.39,0.66,"foco",10)
	drum(pole+Vector3.UP*4.33,0.399,0.37,0.08,SLATE,10)
	solid(pole+Vector3.UP*1.45,Vector3(0.15,3.25,0.15))
	var bin := pole+Vector3(1.21,0,0)
	drum(bin,0.245,0.31,0.98,GREEN)
	for j in 6:
		drum(bin+Vector3.UP*(0.17+j*0.15),0.315,0.315,0.031,0x3b7550)
	drum(bin+Vector3.UP*0.984,0.24,0.24,0.016,0x203b39)
	solid(bin+Vector3.UP*0.5,Vector3(0.54,1,0.54))

func _garden() -> void:
	for i in 10:
		_tree(-26+i*7.3,40.5+sin(i)*2.1,1.18+0.12*cos(i),i)
		_tree(-22+i*7.31,-39.7+sin(i)*1.6,1.09+0.14*sin(i),i+2)
	for v in [Vector2(29,0),Vector2(35,0),Vector2(42,1),Vector2(48,4),Vector2(55,0),Vector2(42,24),Vector2(-30,37),Vector2(49,40)]:
		_tree(v.x,v.y,1.05,2)
	for p in [Vector2(28.6,-30.9),Vector2(18.6,-24.2),Vector2(36.8,-25.5),Vector2(22,-16.8),Vector2(29.7,-15.3),Vector2(34.2,-11.4),Vector2(22.8,-5.4),Vector2(37.6,-6.2),Vector2(22.8,1.47),Vector2(23.7,9.2),Vector2(33.4,10.3),Vector2(38.1,9.84),Vector2(23.6,17.2),Vector2(33.8,18.6),Vector2(38.1,16.8),Vector2(25,22.5),Vector2(32.6,25.5),Vector2(25.3,28.1),Vector2(45.5,32.5),Vector2(-26.8,31.8),Vector2(41.4,34.4)]:
		_parasol(p)
	for x in [-12,0,12,24]:
		_bench(x,35)
		_lamp(x+3.8,34.65)
	for x in [-14,3,17]:
		_lamp(x,-35.26)
	_palm(40.65,-30.6)
	_palm(44.2,9.3)
	bath.lawns.assign([Rect2(20.8,-25.5,15.2,6.7),Rect2(18.6,-16.2,16.9,25.9),
		Rect2(19.8,14.4,22.2,16.7),Rect2(-13.8,29.3,30.5,1.4)])
	# Sand court against the southeast walls.
	_pad(48.5,22.8,10.89,24.4,"sand")
	for s in [-1,1]:
		box(53.85+4.0*s-0.04,0.068,26.7,0.08,0.012,16.0,0x1e7493)
		box(49.81,0.068,34.7+s*8.0-0.04,8.08,0.012,0.08,0x1e7493)
	for x in [49.3,58.4]:
		drum(Vector3(x,0,34.7),0.073,0.071,2.58,CREAM)
		solid(Vector3(x,1.27,34.7),Vector3(0.19,2.6,0.19))
	box(49.3,2.38,34.7,9.1,0.07,0.07,CREAM)
	for j in 9:
		box(49.3,1.4+j*0.11,34.7,9.1,0.019,0.018,SLATE)
	for j in 65:
		box(49.3+j*0.14,1.4,34.7,0.016,1,0.016,SLATE)
	solid(Vector3(53.85,1.91,34.7),Vector3(9.1,1.09,0.1))
	# Fountain with the tipped earthenware jar.
	var f := Vector3(49.4,0,14.9)
	drum(f,1.57,1.57,0.38,0xc4aa82,18)
	drum(f+Vector3.UP*0.38,1.41,1.41,0.03,0x409cb3,18)
	for i in 16:
		ball(f+Vector3(cos(i*PI/8)*1.5,0.44,sin(i*PI/8)*1.5),0.27,0xb4966d,0.69,6,4)
	ball(f+Vector3(0.95,0.73,0),0.53,CLAY,0.75,10,5)
	drum(f+Vector3(0.57,0.83,0),0.29,0.32,0.26,0xc9794b)
	drum(f+Vector3(0.57,1.09,0),0.23,0.23,0.01,0x613f24)
	drum(f+Vector3.UP*0.4,0.092,0.037,0.79,0x9fe5ef)
	solid(f+Vector3.UP*0.45,Vector3(2.89,1,2.89))

func _lights(g) -> void:
	var on: bool = taquilla.night(g)
	if fiesta==null:
		if not on:
			return
		fiesta = preload("res://scripts/noche_piscina.gd").build()
		add_child(fiesta)
		fiesta.hide()
	if fiesta.visible==on:
		return
	fiesta.visible = on
	for mat in bath.water:
		mat.set_shader_parameter("nocturna",on)
	if on:
		g.hud.toast(Loc.t("vs_lights"),4.0)

func _process(_dt: float) -> void:
	var g = W.get_parent()
	if g==null or not g.indoors or g.inside_of!=self:
		prepare_visit(false)
		return
	taquilla.closing(g,self)
	if not shown:
		return
	kiosk.tick(_dt)
	visitors.tick(_dt)
	_lights(g)
	var p := _to_frame(g.player.p)
	var overhead: bool = g.cam!=null and g.cam.global_position.y>level+2.94
	awning.visible = not overhead or not Rect2(-31,-27,13.4,25).has_point(p)
	canopy.visible = not overhead or not Rect2(-37.1,-4.1,14.1,28.2).has_point(p)

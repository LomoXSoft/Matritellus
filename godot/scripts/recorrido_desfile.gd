extends RefCounted
## Carril de un desfile. La distancia manda también al cargar a media vuelta.
## El frente local de cada vehículo es +Z. Unidades en metros.
const HITCH := 1.94
const DRAW := 3.65
const STEP := 0.32
var path := Curve2D.new()
var length := 0.0
var marks := {}
var links := []
var angles := PackedFloat32Array()
var times := PackedFloat32Array()

func build(nodes: Array,cuts := {},exit_path: Array = []) -> void:
	path.bake_interval = 0.16
	var start: Vector2 = MapData.nodes[nodes[0]]
	path.add_point(start)
	marks[nodes[0]] = 0.0
	var last := start
	var dist := 0.0
	var points := PackedVector2Array()
	for id in nodes: points.append(MapData.nodes[id])
	# El primer punto de salida acorta la última calle hasta el desvío.
	# Los demás son giros dentro de la plaza, sin enlaces en la red de tráfico.
	if not exit_path.is_empty():
		points.resize(points.size()-1)
		for p in exit_path: points.append(p)
	for i in range(1,points.size()):
		var p := points[i]
		var incoming := p-points[i-1]
		var id: int = nodes[i] if i<nodes.size() else -1
		if i==points.size()-1:
			path.add_point(p)
			dist += last.distance_to(p)
			if id>=0: marks[id] = dist
		else:
			# Redondear el vértice sin comerse un enlace corto entre dos calles.
			var out := points[i+1]-p
			var cut: float = cuts.get(id,minf(5.4,minf(incoming.length(),out.length())*0.46))
			# Bézier racional. Los arcos circulares reparten el giro sin un pico en la bisectriz.
			var w := cos(incoming.angle_to(out)*0.5)
			var a := p-incoming.normalized()*cut
			var b := p+out.normalized()*cut
			for j in 13:
				var u := float(j)/12
				var v := 1.0-u
				var q := p+((a-p)*v*v+(b-p)*u*u)/(v*v+u*u+2*w*v*u)
				path.add_point(q)
				dist += last.distance_to(q)
				last = q
				if j==6 and id>=0: marks[id] = dist
		if id>=0:
			links.append([nodes[i-1],id,marks[nodes[i-1]],marks[id]])
	length = path.get_baked_length()
	# Integrar la rodadura del eje una sola vez. Así no se estira la lanza
	# ni se endereza de golpe si la carroza vuelve a entrar en cámara.
	var axle := start-forward(0)*(HITCH+DRAW)
	var weight := 0.0
	for k in range(ceili(length/STEP)+1):
		var s := minf(k*STEP,length)
		var pin := point(s)-forward(s)*HITCH
		var draw := axle.direction_to(pin)
		axle = pin-draw*DRAW
		angles.append(atan2(draw.x,draw.y))
		# Más tiempo en los giros cerrados. No depende de la cámara ni del jugador.
		var turn := absf(forward(s-3).angle_to(forward(s+3)))
		if k>0: weight += (s-(k-1)*STEP)*(1.0+minf(turn,1.3)*0.82)
		times.append(weight)

func point(s: float) -> Vector2:
	return path.sample_baked(clampf(s,0,length))

func forward(s: float) -> Vector2:
	s = clampf(s,0,length)
	return point(s-0.8).direction_to(point(s+0.8))

func distance_at(progress: float) -> float:
	var t := clampf(progress,0,1)*times[-1]
	var i := clampi(times.bsearch(t),1,times.size()-1)
	return lerpf((i-1)*STEP,minf(i*STEP,length),inverse_lerp(times[i-1],times[i],t))

func progress_at(s: float) -> float:
	var i := clampi(floori(s/STEP),0,times.size()-2)
	var f := clampf((s-i*STEP)/(minf(length,(i+1)*STEP)-i*STEP),0,1)
	return lerpf(times[i],times[i+1],f)/times[-1]

func draw_direction(s: float) -> Vector2:
	var i := clampi(floori(s/STEP),0,angles.size()-2)
	var yaw := lerp_angle(angles[i],angles[i+1],clampf(s/STEP-i,0,1))
	return Vector2(sin(yaw),cos(yaw))

func closures(traffic,tail: float,head: float) -> void:
	var closed: Dictionary = traffic.parade
	closed.clear()
	for link in links:
		if link[3]<tail: continue
		if link[2]>head: break
		closed[traffic.closed_key(link[0],link[1])] = true
		for i in 2:
			if link[i+2]>=tail and link[i+2]<=head:
				for side in MapData.neighbours(link[i]):
					closed[traffic.closed_key(link[i],side)] = true

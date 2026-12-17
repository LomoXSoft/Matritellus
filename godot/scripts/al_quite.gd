extends RefCounted
## Rules and clock for one visit to the ring. Times are seconds before the horns arrive.
enum Move { LEFT, RIGHT, JUMP, BACK, ANGEL, FLIP }
enum Bull { CART, BOLINDRE, RECAUDADOR, MALASOMBRA, NOTARIO, DESAHUCIO, HEREDERO }
const BASE := [50,50,100,150,200,300]
const NAMES := ["Izquierda","Derecha","Salto","De espaldas","Ángel","Mortal"]
const NAMES_EN := ["Left","Right","Jump","Back turn","Angel","Flip"]
const KEYS := ["←","→","↑","↓","↑ mantener","↑ ↑"]
const BULLS := ["Carretón","Bolindre","El Recaudador","Malasombra","El Notario","Desahucio","Heredero"]
const COATS := [0x875032,0x985032,0x312522,0x615857,0xc58b51,0x241d21,0x772d26]
const SIZE := [1.0,0.86,0.98,0.95,1.05,1.16,1.08]
const SPEED := [5.2,6.9,10.2,8.35,9.3,9.75,11.8]
const TIPS := [
	["Prueba sin miedo. El de los cuernos es de madera.","Try anything. The horns are wooden."],
	["Pequeño y de paso corto. Deja que se acerque.","Small and steady. Let him come close."],
	["Cuando crees que ya has pagao, vuelve. Acelera al final.","Thought you’d paid up? He speeds up at the end."],
	["Hace un amago y se para. Espera al segundo arreón.","He feints and stops. Wait for the second rush."],
	["Se lo piensa. Luego viene con prisas.","Takes his time. Then he’s in a hurry."],
	["Mira qué cruz tiene. Si saltas, afina mucho.","A big one. Jumping needs precise timing."],
	["Amaga y acelera. Algo había de heredar.","He feints and speeds up. It runs in the family."]]
enum Landing { STUCK, CLEAN, CLOSE, WOBBLE, FALL }
const SECONDS := [0.0,0.0,1.5,1.2,1.0,0.8]
const LIMITS := [0.115,0.28,0.48,0.74]
const FACTOR := [1.30,1.0,0.8,0.6,0.3]
const LABELS := [["Clavado","Stuck it"],["Limpio","Clean"],["Apurado","Close"],["Tambaleo","Wobble"],["Costalazo","Flat out"]]
const RESCUE_SECONDS := 0.65
const FLIGHT := 1.12
const IDEAL := 0.42
const HALF := [0.255,0.255,0.163,0.132,0.104,0.069]
const HOLD := 0.205
const DOUBLE := 0.235
const RUN := 13.0
const STORY := [Bull.BOLINDRE,Bull.MALASOMBRA,Bull.RECAUDADOR]
const CONTEST := [Bull.BOLINDRE,Bull.NOTARIO,Bull.RECAUDADOR,Bull.MALASOMBRA,Bull.DESAHUCIO,Bull.HEREDERO]
var mode: String
var training: bool
var limit: int
var record_key: String
var phase: String
var pass_n := 0
var seed_offset := 0
var kind: int
var speed: float
var size: float
var pause: float
var rush: float
var feint: float
var arrival: float
var time := 0.0
var gap := RUN
var move := -1
var takeoff := 0.0
var pending := false
var held := false
var score := 0
var points := 0
var streak := 0
var previous := -1
var perfect := false
var successful := false
var judged := false
var precision := 0
var flair := 0
var courage := 0
var variety := 0
var timing_error := 0.0
var mishap := 0
var falls := 0
var barefoot := false
var balancing := false
var rescuing := false
var chance_used := false
var saved := false
var dive_time := 0.0
var lean := 0.0
var velocity := 0.0
var steer := 0
var clock := 0.0
var start_time := 0.0
var balance_start := 0.0
var touchdown := 0.0
var finish_time := 0.0
var landing := -1
var raw_points := 0
var master := false

func _init(kind_of_game: String,offset := 0) -> void:
	mode = kind_of_game
	training = mode in ["ensayo","practica"]
	seed_offset = offset
	limit = 1 if training else (3 if mode=="final" else (5 if mode=="libre" else 0))
	record_key = {"final":"mazo_record","libre":"mazo_cinco","racha":"mazo_racha"}.get(mode,"")
	ready_pass()

func ready_pass() -> void:
	phase = "ready"
	pass_n += 1
	kind = Bull.CART
	if mode=="final":
		kind = STORY[pass_n-1]
	elif mode=="libre":
		# Five passes, with a rotating opener and the same two finals.
		kind = CONTEST[(pass_n-1+seed_offset)%4] if pass_n<=3 else CONTEST[pass_n]
	elif mode=="racha":
		kind = CONTEST[(pass_n-1)%CONTEST.size()]
	size = SIZE[kind]
	speed = SPEED[kind]
	if mode=="racha":
		speed = minf(13.2,speed*(1.0+minf(0.35,(pass_n-1)*0.024)))
	# Constant terminal speed for an honest timing gauge. Change pace before the scoring zone.
	feint = 0.54 if kind in [Bull.MALASOMBRA,Bull.HEREDERO] else 0.0
	pause = 1.05 if kind==Bull.NOTARIO else 0.0
	rush = 0.51 if kind in [Bull.RECAUDADOR,Bull.HEREDERO] else 0.0
	arrival = RUN/speed+pause+feint+rush
	time = 0.0
	gap = RUN
	move = -1
	takeoff = 0
	points = 0
	raw_points = 0
	lean = 0
	velocity = 0
	steer = 0
	clock = 0
	balancing = false
	rescuing = false
	saved = false
	master = false
	landing = -1
	touchdown = 0
	finish_time = arrival+1.42
	pending = false
	held = false
	perfect = false
	judged = false
	successful = false
	timing_error = 0
	precision = 0
	flair = 0
	courage = 0
	variety = 0
	if training:
		streak = 0
		previous = -1
		score = 0

func distance_at(t: float) -> float:
	if t<=pause:
		return RUN
	var elapsed := t-pause
	var lunge := 0.16 if feint>0 else 0.0
	if feint>0 and elapsed<lunge+feint:
		# A short lunge followed by a half step back.
		if elapsed<lunge:
			return RUN-speed*elapsed
		return RUN-speed*lunge+0.65*sin(PI*(elapsed-lunge)/feint)
	elapsed -= feint
	if rush>0:
		# Start slowly, building to full pace with 0.76 s to spare.
		var build := RUN/speed-0.76+rush-lunge
		if elapsed<build+lunge:
			var u := clampf((elapsed-lunge)/build,0,1)
			# Monotonic power curve, matching terminal velocity at the join.
			var length := RUN-(0.76+lunge)*speed
			return RUN-speed*lunge-length*pow(u,speed*build/length)
	return speed*(arrival-t)

func tolerance(i: int) -> float:
	var width: float = HALF[i]
	if training:
		width *= 1.25
	elif kind==Bull.DESAHUCIO and i in [Move.JUMP,Move.ANGEL,Move.FLIP]:
		width *= 0.73
	elif kind==Bull.HEREDERO:
		width *= 0.85
	return width

func in_zone(i: int) -> bool:
	return absf(arrival-time-IDEAL)<=tolerance(i)

func begin() -> void:
	phase = "charge"

func press_up() -> void:
	if phase!="charge" or judged or rescuing:
		return
	if pending and not held and time-takeoff<=DOUBLE:
		move = Move.FLIP
		pending = false
	elif move==-1:
		choose(Move.JUMP)
		pending = true
		held = true

func release_up() -> void:
	held = false

func choose(i: int) -> void:
	if phase=="charge" and move==-1 and not judged and i>=0 and i<BASE.size():
		move = i
		takeoff = time

func _judge() -> void:
	judged = true
	timing_error = arrival-takeoff-IDEAL
	if saved:
		successful = true
		points = 10
		previous = -1
		streak = 0
		return
	successful = move>=0 and absf(timing_error)<=tolerance(move)
	if not successful:
		streak = 0
		previous = -1
		mishap = 0 if training else (kind+falls+seed_offset)%5
		if barefoot and mishap==2:
			mishap = 1
		falls += 1
		return
	var quality := 1.0-absf(timing_error)/tolerance(move)
	perfect = quality>=0.76
	streak += 1
	precision = roundi(quality*50)
	variety = 0 if previous<0 else (-roundi(BASE[move]*0.26) if previous==move else 25)
	flair = (25 if perfect else 0)+(mini(5,streak-1)*10 if variety>=0 else 0)+variety
	courage = roundi(BASE[move]*(1.0+maxf(0,speed-7)*0.045))
	raw_points = precision+flair+courage
	previous = move
	if SECONDS[move]>0:
		balance_start = arrival+0.06 if move==Move.BACK else maxf(arrival+0.13,takeoff+0.60)
		touchdown = arrival+0.49 if move==Move.BACK else takeoff+FLIGHT
		finish_time = touchdown+1.02
	else:
		points = raw_points
		finish_time = arrival+0.98

func _near_miss() -> bool:
	if training or chance_used or pending or move<0:
		return false
	var miss := absf(arrival-takeoff-IDEAL)-tolerance(move)
	return miss>0 and miss<=0.065

func dive() -> void:
	if rescuing:
		rescuing = false
		saved = true
		dive_time = time

func _start_balance() -> void:
	balancing = true
	clock = 0.0
	start_time = time
	var side := 1 if (pass_n+seed_offset+move)%2==0 else -1
	var difficulty := 1.5-float(SECONDS[move])
	lean = side*(0.43+0.21*difficulty+0.09*absf(timing_error)/tolerance(move))
	velocity = side*(0.18+0.25*difficulty)

func _drag() -> float:
	return 12.0-6.0*(1.5-float(SECONDS[move]))

func correction() -> int:
	# Cue the release early enough for the remaining momentum to carry the bubble home.
	var brake := _drag()
	var coast := velocity*(1.0-exp(-brake*maxf(0,SECONDS[move]-clock)))/brake
	var stop := clampf(lean+coast,-1.0,1.0)
	return 0 if grade(stop)==Landing.STUCK else -int(signf(stop))

func _balance_step(dt: float) -> void:
	# Solve dv/dt = drag * (target - v). Holding accelerates, releasing coasts.
	var drag := _drag()
	var target := steer*2.35
	var decay := exp(-drag*dt)
	lean += target*dt+(velocity-target)*(1.0-decay)/drag
	velocity = target+(velocity-target)*decay
	if absf(lean)>1.0:
		lean = signf(lean)
		velocity = 0.0
	clock += dt
	time = lerpf(start_time,touchdown,clampf(clock/SECONDS[move],0,1))
	if clock+0.000001>=SECONDS[move]:
		time = touchdown
		balancing = false
		steer = 0
		landing = grade(lean)
		points = roundi(raw_points*FACTOR[landing])
		master = perfect and landing==Landing.STUCK

static func grade(offset: float) -> int:
	for i in LIMITS.size():
		if absf(offset)<=LIMITS[i]:
			return i
	return Landing.FALL

func landing_name() -> String:
	return LABELS[landing][0 if Loc.lang=="es" else 1]

func factor_text() -> String:
	var number := "%.2f"%FACTOR[landing]
	return "×"+(number.replace(".",",") if Loc.lang=="es" else number)

func _step(dt: float) -> void:
	if rescuing:
		clock += dt
		time = lerpf(start_time,arrival,minf(1,clock/RESCUE_SECONDS))
		if clock+0.000001>=RESCUE_SECONDS:
			rescuing = false
			time = arrival
			_judge()
		return
	if balancing:
		_balance_step(dt)
		return
	var slow := (perfect and time<arrival+0.32) or (saved and time<arrival+0.18)
	time += dt*(0.39 if slow else 1.0)
	if pending and time-takeoff>=(HOLD if held else DOUBLE):
		if held:
			move = Move.ANGEL
		pending = false
	if not judged:
		# A brief tap can still be waiting for its second press when the horns arrive.
		if time>=arrival:
			pending = false
		if time>=arrival-0.12 and _near_miss():
			rescuing = true
			chance_used = true
			start_time = minf(time,arrival)
			clock = 0.0
			return
		if time>=arrival:
			_judge()
	if touchdown>0 and landing<0 and time>=balance_start:
		_start_balance()
		return
	if time>=finish_time and judged:
		phase = "result"
		score += points

func tick(dt: float) -> void:
	# The QTE clock runs in real seconds while the local animation slows down.
	while phase=="charge" and dt>0.000001:
		var step := minf(dt,0.005)
		_step(step)
		dt -= step
	gap = distance_at(time)

func finished() -> bool:
	return not successful if mode=="racha" else pass_n>=limit

func best_value() -> int:
	return pass_n-1 if mode=="racha" else score

func name_of(i: int) -> String:
	return NAMES[i] if Loc.lang=="es" else NAMES_EN[i]

func bull_name() -> String:
	return "Cart" if training and Loc.lang!="es" else BULLS[kind]

func tip() -> String:
	return TIPS[kind][0 if Loc.lang=="es" else 1]

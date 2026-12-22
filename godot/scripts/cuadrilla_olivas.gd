extends RefCounted
## Each of twenty bunches contains five half-kilo gameplay units. Fruit only scores on impact.
const LENGTH := [180.0,240.0,180.0]
const START := [8.5,11.0,15.0]
const END := [10.5,14.0,17.5]
const TEAM := ["player","eusebio","paca","maruja"]
var s: Dictionary
var role := {}
var fruit := []
var dents := []
var reserves := [100.0,100.0,100.0,100.0]
var energy := [100.0,100.0,100.0,100.0]
var cooldown := [0.0,0.0,0.0,0.0]
var bots := [0.0,0.0,0.0,0.0]
var time := 0.0
var wind := 0.0
var gust := false
var heat := 0.0
var hot := false
var clock := 0.0
var trees := 0
var net := 0
var lost := 0
var carried := 0
var remaining := 100
var aim := 0
# Angle is the worker's bearing around the tree. The sight can also point into empty air.
var angle := 0.0
var height := 1.94
var turning := 0.0
var latch := -1
var last_cut := -1
var rhythm := -1.0
var critical := 0.0
var impact := 0.0
var timing := 0.0
const GREEN_FROM := 0.44
const GREEN_TO := 0.75
const BEAT := [1.95,0.87,1.05,0.78]
var stumble := 0.0
var stride := 0.0
var power := 0.0
var pulling := 0.0
var partner := 0.0
var spill := 0.0
var message := ""
var message_t := 0.0
var supplied := [0.0,0.0,0.0,0.0]
var swing := [0.0,0.0,0.0,0.0]
var target := [0,5,10,15]
var held := false
var drops := []
var rng := RandomNumberGenerator.new()

func setup(state: Dictionary) -> void:
	s = state
	rng.seed = int(state.seed)+37*int(state.part)
	for k in ["part","level","seed","fruit","floor","trees","role","start_role","mistakes","bonus","meal"]:
		s[k] = int(s[k])

func start(r: int) -> void:
	s.role = r
	if s.start_role<0: s.start_role = r
	if s.start_role!=r: s.mixed = true
	role = {"player":r,"eusebio":0,"paca":2,"maruja":3}
	for id in ["eusebio","paca","maruja"]:
		if role[id]==r: role[id] = 1
	clock = LENGTH[s.part]
	energy.fill(100.0+s.bonus)
	reserves.fill(100.0)
	supplied.fill(0.0)
	bots.fill(2.0)
	cooldown.fill(0.0)
	swing.fill(0.0)
	heat = 0
	hot = false
	trees = 0
	net = 0
	lost = 0
	carried = 0
	new_tree()

func new_tree() -> void:
	message_t = 0
	fruit.clear()
	dents.clear()
	for i in 20:
		fruit.append(5)
		dents.append(0)
	remaining = 100
	drops.clear()
	cancel()
	critical = 0
	impact = 0
	turning = 0
	height = 1.94
	aim = -1
	target = [0,5,10,15]
	angle = 0
	stride = 0
	stumble = 0
	pulling = 0
	partner = 0
	spill = 0
	bots[1] = 1.4
	bots[2] = 2.3
	bots[3] = 3.2

func hour() -> float:
	return lerpf(START[s.part],END[s.part],clampf(1-clock/LENGTH[s.part],0,1))

func kg() -> int:
	return floori((s.fruit+s.floor+net+carried)*0.5)

func supply_cost(i: int) -> float:
	return 0.9 if role[TEAM[i]] in [0,1] else 0.65

func warn(key: String) -> void:
	message = key
	message_t = 1.65

func need() -> int:
	var chosen := 0
	for i in range(1,4):
		if reserves[i]<reserves[chosen]: chosen = i
	return chosen

func supply(i: int) -> void:
	if s.role==3 and reserves[i]<65: supplied[i] = 20
	reserves[i] = 100.0
	energy[i] = minf(110.0,energy[i]+18)
	cooldown[i] = 0.6
	swing[i] = 0.4
	warn("refill")

func next_target(from: int,dir: int,low: bool) -> int:
	for step in range(1,21):
		var k := posmod(from+dir*step,20)
		if fruit[k]>0 and (not low or k%2==0): return k
	return from

func reach(a: int) -> float:
	return TAU*a/20.0

func turn(dx: float,dy: float) -> void:
	if stumble>0: return
	height = clampf(height-dy,1.23,3.8)
	if latch>=0: return
	var step := dx*(0.78 if s.level==2 else 1.0)
	angle = wrapf(angle+step,-PI,PI)
	if absf(step)>0.001: turning = 0.12
	stride += absf(step)
	if s.level==2 and stride>3.1:
		stride = 0
		stumble = 0.42
		warn("mud")

func hit(k: int,count: int,actor: int) -> void:
	if fruit[k]<=0 or count==0: return
	var take := mini(fruit[k],count)
	fruit[k] -= take
	remaining -= take
	var drift := wind*0.82 if s.level>0 else 0.0
	# Crosswind only spills fruit on exposed edges of the sheet.
	var out := absf(sin(reach(k))*2.35+drift)>3.22 and rng.randf()<0.5
	if actor==0: impact = 0.17
	if out: lost += take
	else: net += take
	drops.append([k,take,drift,out,actor])

func cancel() -> void:
	held = false
	latch = -1
	power = 0
	timing = 0
	rhythm = -1
	last_cut = -1

func green() -> bool:
	return timing>=GREEN_FROM and timing<=GREEN_TO

func _bonus(k: int,step: int) -> void:
	critical = 0.65
	warn("critical")
	# A well-timed stroke reaches the loaded side of this branch, even at the seam.
	for direction in [step,-step]:
		var neighbor := posmod(k+direction,20)
		if fruit[neighbor]>0:
			hit(neighbor,5,0)
			return

func _swing(i: int,k: int,duration: float) -> void:
	var r: int = role[TEAM[i]]
	var slow := (2.1 if reserves[i]<=0 else 1.0)*(1.36 if energy[i]<20 else 1.0)
	cooldown[i] = duration*slow
	swing[i] = 0.36
	target[i] = k
	energy[i] = maxf(0,energy[i]-0.64)
	if reserves[i]<=0: s.supplied = false
	var use: float = [4.1,1.55,1.9,1.0][r]
	reserves[i] = maxf(0,reserves[i]-use)

# The shaker works through the wood even after the hooked twig has been stripped.
func _shake(i: int,k: int) -> void:
	_swing(i,k,0.54)
	heat = minf(100,heat+19)
	if heat>=100: hot = true
	for b in 20:
		if b==k: hit(b,2,i)
		elif rng.randf()<(0.72 if i==0 and absf(angle_difference(reach(k),reach(b)))<0.7 else 0.2):
			hit(b,1,i)

func press() -> void:
	if held or stumble>0: return
	held = true
	power = 0
	if s.role==3 and aim>=0 and aim%2==1: warn("low")
	_use()

func release() -> void:
	if held and stumble<=0:
		if s.role==2 and aim>=0 and cooldown[0]<=0:
			_swing(0,aim,0.48)
			hit(aim,5,0)
			if green(): _bonus(aim,1)
		elif latch>=0 and green() and not hot:
			hit(latch,5,0)
			_bonus(latch,1)
			swing[0] = 0.36
	held = false
	power = 0
	latch = -1
	if s.role!=3:
		last_cut = -1
		rhythm = -1
		timing = 0

func _use() -> void:
	if cooldown[0]>0: return
	var k := aim
	match s.role:
		0:
			if hot: return
			if latch<0 and k>=0:
				latch = k
				rhythm = 0
			if latch>=0: _shake(0,latch)
		1:
			if k<0: return
			# Crossing to another spray feeds fresh fruit to the teeth. Dwelling cuts slowly.
			var sweep := last_cut>=0 and k!=last_cut and green()
			_swing(0,k,0.17 if k!=last_cut else 0.33)
			hit(k,5 if sweep else (3 if k!=last_cut else 1),0)
			if sweep: _bonus(k,1)
			if k!=last_cut: rhythm = 0
			last_cut = k
		3:
			if k<0 or k%2!=0: return
			_swing(0,k,0.22)
			if dents[k]>0:
				hit(k,5,0)
				if k==last_cut and green(): _bonus(k,2)
				last_cut = -1
				rhythm = -1
			else:
				dents[k] = 1
				last_cut = k
				rhythm = 0
			# One tap, one blow. A second tap completes the pair.
			held = false

func _bot_strike(i: int,k: int,r: int) -> void:
	if cooldown[i]>0: return
	match r:
		0:
			if not hot: _shake(i,k)
		1:
			_swing(i,k,0.39)
			for b in [k,posmod(k+1,20),posmod(k-1,20)]: hit(b,2 if b==k else 1,i)
		2:
			_swing(i,k,1.14)
			hit(k,5,i)
		3:
			_swing(i,k,0.47)
			dents[k] += 1
			if dents[k]>=2: hit(k,5,i)

func work(dt: float) -> void:
	time += dt
	clock = maxf(0,clock-dt)
	message_t -= dt
	gust = s.level>0 and sin(time*0.91)>0.26
	wind = (0.38+1.94*maxf(0,sin(time*0.91)))*sin(time*1.52) if s.level else 0.0
	heat = maxf(0.0,heat-dt*(24 if hot else 7))
	if heat<35: hot = false
	for i in 4:
		swing[i] = maxf(0,swing[i]-dt)
		cooldown[i] -= dt
		energy[i] = maxf(0,energy[i]-dt*0.18)
		reserves[i] = maxf(0,reserves[i]-dt*0.31*supply_cost(i))
		if reserves[i]<=0: s.supplied = false
	stumble = maxf(0,stumble-dt)
	turning = maxf(0,turning-dt)
	critical = maxf(0,critical-dt)
	impact = maxf(0,impact-dt)
	if rhythm>=0: rhythm += dt
	if held and s.role==2: power += dt
	timing = clampf((power if s.role==2 else rhythm)/BEAT[s.role],0,1)
	if hot and latch>=0:
		cancel()
		warn("hot")
	if held and stumble<=0: _use()
	for i in range(1,4):
		supplied[i] = maxf(0,supplied[i]-dt)
		# When the player carries the jug, the other three prioritise the crown.
		var pace := 1.0
		if s.role==3 and reserves[i]>=20:
			pace = 2.45 if supplied[i]>0 else 1.94
		bots[i] -= dt*pace
		if bots[i]>0: continue
		var r: int = role[TEAM[i]]
		bots[i] = [4.6,3.8,3.7,2.2][r]*(1.85 if reserves[i]<=0 else 1.0)
		if r==3 and reserves[need()]<26:
			supply(need())
			continue
		var k := next_target(target[i],1,r==3)
		if s.role==3 and r!=3:
			for step in 20:
				var upper := posmod(target[i]+step+1,20)
				if upper%2==1 and fruit[upper]>0:
					k = upper
					break
		if fruit[k]>0 and (r!=3 or k%2==0):
			_bot_strike(i,k,r)

func pull(dt: float,tap: bool) -> void:
	var weight := (1.0+(net*0.00094))*(1.26 if s.level==2 else 1.0)
	if tap: pulling += 0.054/weight
	elif held: pulling += dt*0.193/weight
	partner = minf(1,partner+dt*(0.208+0.29*clampf(pulling-partner,0,0.24))/weight)
	pulling = minf(1,pulling)
	if absf(partner-pulling)>0.25 and net>0:
		spill += dt
		if spill>0.57:
			spill = 0
			net -= 1
			lost += 1
			warn("spill")
	clock = maxf(0,clock-dt)
	message_t -= dt

func complete_tree() -> void:
	assert(remaining<=5)
	if remaining==0: s.clean = true
	trees += 1
	s.trees += 1

func unload() -> void:
	s.fruit += net
	s.floor += carried
	net = 0
	carried = 0
	lost = 0

func pay() -> int:
	return roundi((s.fruit*0.5+s.floor*0.25)*0.25*[1.0,1.25,1.5][s.level])

func rating() -> int:
	var rank := 0
	for cutoff in [300,500,700,850,1000,1100,1200]:
		if kg()>=cutoff: rank+=1
	return rank

extends "res://scripts/parcela.gd"
## Santa Ana / N-IVa. Measured in map metres on the PNOA orthophoto.
## The junction has two westbound arms, a service lane and a separate
## right turn to the north. Keep the vehicle graph exactly as baked.
const PAINT := 0xf6f3e7
const CURB := 0xbeb9ac
const CENTRE := Vector2(892.15,252.65)
var bars := 0
var islands := 0
var trees := []

func build(world) -> void:
	W = world
	name = "SalidaSantaAna"
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	_frame(CENTRE,Vector2.RIGHT,MapData.height(CENTRE))
	_mats["street"] = W._tmat(0x77727a,"asphalt",3.0)
	_mats["check"] = W._tmat(0xfaf6ee,"damero_r",2.0)
	_mats["grass"] = W._tmat(0x77964e,"leaf",2.1)
	_mats["pink"] = W._tmat(0xdebd9f,"pavement",1.17)
	_mats["pale"] = W._tmat(0xe3d8c4,"pavement",2.0)
	W.sin_muebles.append(Rect2(837,217,84,66))
	W.sin_muebles.append(Rect2(888,196,22,32))
	_paint()
	_footways()
	_trees_and_walls()
	_commit()
	W.add_trees(trees)

func _points(coords: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(0,coords.size(),2):
		pts.append(Vector2(coords[i],coords[i+1]))
	return pts

func _patch(coords: Array,key,lift: float) -> void:
	_lay_map(_points(coords),lift,key)

func _stroke(a: Vector2,b: Vector2,width: float,key=PAINT,h:=0.067) -> void:
	var n := a.direction_to(b).orthogonal()*width*0.5
	_lay_map(PackedVector2Array([a+n,b+n,b-n,a-n]),h,key)

func _path(coords: Array, width: float, key=PAINT, h:=0.067) -> void:
	var p := _points(coords)
	for i in range(1,p.size()):
		_stroke(p[i-1],p[i],width,key,h)

func _zebra(a: Vector2,b: Vector2,n: int,depth:=3.4) -> void:
	var d := a.direction_to(b).orthogonal()*depth*0.5
	for i in n:
		var mid := a.lerp(b,(i+0.5)/n)
		_stroke(mid-d,mid+d,0.49,PAINT,0.115)
		bars += 1

func _hatch(coords: Array, n: int, chevron:=false) -> void:
	var p := _points(coords)
	var a := p[0]
	var b := p[1]
	var c := p[2]
	var d := p[3]
	for i in n:
		var t := (i+0.4)/n
		var left := a.lerp(b,t)
		var right := d.lerp(c,t)
		if chevron:
			var corner := left.lerp(right,0.53)+Vector2(1.05,-1.23)
			_stroke(left,corner,0.345)
			_stroke(corner,right,0.345)
		else:
			_stroke(left,right,0.36)
	for i in 3:
		_stroke(p[i],p[i+1],0.125)
	islands += 1

func _give_way(a: Vector2,b: Vector2,front: Vector2) -> void:
	var u := a.direction_to(b)
	for i in 6:
		var p := a.lerp(b,(i+0.5)/6.0)
		_stroke(p-u*0.258,p+u*0.258,0.29)
	var m := a.lerp(b,0.5)-front*1.35
	for s: int in [-1,1]:
		_stroke(m+u*s*0.63,m-front*1.91,0.146)
	_stroke(m-u*0.67,m+u*0.67,0.15)

func _paint() -> void:
	# Continue the same grain and world UVs over the unwanted generic
	# dashes, short strips of pavement and repeated zebra at the north.
	_patch([895.36,193.1,906.53,193.65,905.52,201.95,905.5,216,904.6,230,901.5,239,884.5,239,889,220],"street",0.037)
	_patch([857,226,874,225,886,218,894,218,889,241,883,247,880,252,873,248,857,235],"street",0.037)
	_patch([893,269,902,254,920,261,923,273,914,272],"street",0.037)
	_patch([884,266,895,267,892.82,294,879.8,293,883,277],"street",0.037)
	# The zebra at the side street runs across its mouth, along the main road.
	_patch([923.53,274.01,927.09,265.75,943.64,275.08,939.22,282.7],"street",0.037)
	_zebra(Vector2(930.85,279.19),Vector2(937.57,282.7),7,3.05)
	# The white bands fan out in different directions on each approach.
	_hatch([874.2,231.7,887.4,224.1,884.3,235.78,878.7,234.0],5,true)
	_hatch([889.5,237.0,896.25,223.5,896.62,225.0,897.66,240.07],8)
	_hatch([875.05,239.45,882.32,241.26,879.54,247.86,876.9,245.4],4)
	_hatch([901.85,263.35,906.27,255.7,912.84,260.04,913.5,265.04],7)
	_hatch([889.1,273.63,889.48,268.35,895.22,268.98,890.87,274.02],3)
	_give_way(Vector2(884.13,236.15),Vector2(889.3,237.25),Vector2(-0.31,0.95))
	_give_way(Vector2(879.11,248.3),Vector2(875.96,254.2),Vector2(0.82,0.57))
	_give_way(Vector2(905.87,255.43),Vector2(909.1,250.9),Vector2(-0.78,-0.62))
	_give_way(Vector2(894.81,268.82),Vector2(898.28,266.96),Vector2(-0.19,-0.98))
	_give_way(Vector2(870.43,225.06),Vector2(872.31,230.86),Vector2(-0.95,0.31))
	_path([897.66,240.07,897.42,234,897.1,226.1,898.52,215.18,899.93,204.11],0.131)
	_path([912.84,260.04,916.9,263.96,924.7,269.1],0.13)
	_path([882.32,241.26,877.35,240.01,872.9,239.07],0.143)
	_zebra(Vector2(894.6,200.28),Vector2(905.25,201.44),11,3.8)
	_zebra(Vector2(882.1,275.72),Vector2(895.22,278.63),13,4.25)
	_zebra(Vector2(914.06,269.2),Vector2(918.85,259.18),11,3.55)
	_zebra(Vector2(866.69,258.43),Vector2(872.01,256.94),6,3.3)
	# The short crossing on the north side of the splitter.
	_zebra(Vector2(856.25,218.98),Vector2(855,223.04),4,3.48)

func _kerb(coords: Array,height:=0.126) -> void:
	var pts := _points(coords)
	for i in range(1,pts.size()):
		var a := pts[i-1]
		var b := pts[i]
		var n := a.direction_to(b).orthogonal()*0.094
		_stroke(a,b,0.195,CURB,height)
		for s: int in [-1,1]:
			var p := a+n*s
			var q := b+n*s
			quad(_on(p,-0.096),_on(q,-0.096),_on(q,height),_on(p,height),0x9e9a90,Vector3(n.x*s,0,n.y*s).normalized())

func _bed(coords: Array) -> void:
	_patch(coords,"grass",0.129)
	_kerb(coords+coords.slice(0,2),0.159)

func _footways() -> void:
	# The approach is divided by a thin strip of turf, opened at the crossing.
	_patch([810,218.8,833,225.31,850.87,231.1,850.52,232.3,833,226.6,809.65,220.12],"pink",0.093)
	_bed([813,219.69,821.53,222.1,821.26,223.08,812.75,220.65])
	_bed([832.24,225.12,840.91,227.87,840.6,228.85,831.97,226.09])
	_bed([845.3,229.32,850.79,231.12,850.49,232.14,845.02,230.33])
	_patch([855.12,232.08,869.1,236.97,874.2,238.85,873.16,242.36,869.5,240.87,854.52,233.31],"pink",0.093)
	_bed([855.68,232.52,861.75,234.6,861.38,235.96,855.27,233.37])
	_bed([865.4,235.96,872.99,238.62,872.21,241.34,864.58,237.93])
	_kerb([854.83,232.03,871.64,237.83,874.2,238.85,873.16,242.36,854.49,233.26,854.83,232.03])
	# Northern chequered pavement, narrowed as it turns towards the old hostal.
	_patch([810,209.6,839.2,214.35,876.73,213.51,883.16,203.5,891.7,202.49,888.1,212.3,882.6,218.42,875.72,222.38,857.4,224.1,850.1,221.92,810,214.1],"check",0.094)
	_kerb([810,214.1,837.2,218.1,850.1,221.92,857.4,224.1,870.46,223.58,875.72,222.38,882.6,218.42,888.1,212.3,891.7,202.49])
	# The access lane behind the row of parking spaces crosses the footway.
	_patch([839.72,218.55,847.1,218.07,852.83,218.17,857.63,219.45,868.2,219.08,874.04,222.96,860,223.55,855.93,223.52,846.81,220.66],"street",0.104)
	_kerb([839.72,218.55,847.1,218.07,852.83,218.17,857.63,219.45,868.2,219.08,874.04,222.96],0.125)
	_patch([855.08,223.12,862.1,223.88,867.04,224.08,867.11,224.52,863.5,225.14,854.57,224.57],"pink",0.103)
	# School side and the pedestrian apron of the service road.
	_patch([812,225.7,832.36,232.43,847.16,239.19,857.04,242.65,865.3,247.66,866.1,258.16,861.86,257.14,864.96,249.73,837,238.61,811.3,228.18],"check",0.095)
	_kerb([812,225.7,832.36,232.43,847.16,239.19,857.04,242.65,865.3,247.66,866.1,258.16])
	_patch([872,251.09,875.91,254.24,879,261.45,884.5,266.72,881.01,281.73,875.72,281.65,872.75,272.31],"pale",0.09)
	_kerb([872,251.09,875.91,254.24,879,261.45,884.5,266.72,881.01,281.73])
	_patch([890.3,297,896.78,271.33,902.29,267.17,910.33,268.26,925.88,275.36,923.98,278.36,919.05,284.35,902.69,291.5,900.12,298.18],"pale",0.086)
	_bed([901,269.18,907.46,268.7,911.3,272.15,902.2,286.8,896.63,282.7])
	# The forecourt of the red brick corner shop and the paved return
	# around the yard to its north.
	_patch([905.95,225.48,917.56,225.65,918.25,227.04,914.64,247.05,917.6,253.5,929.28,262.49,925.5,264.95,914.79,257.35,908.7,250.97,905.2,239.21],"pale",0.091)
	_kerb([905.95,225.48,905.2,239.21,908.7,250.97,914.79,257.35,925.5,264.95])
	_patch([906.1,185.6,918.74,185.25,918.83,211.5,925.5,219.2,906.48,215.6],"pale",0.084)
	# Refuges on the approaches to the green islands.
	_patch([877.36,231.83,878.1,230.12,880.99,229.99,881.52,231.32,880.1,232.51],"pink",0.109)
	_kerb([877.36,231.83,878.1,230.12,880.99,229.99,881.52,231.32,880.1,232.51,877.36,231.83])

func _trees_and_walls() -> void:
	# Two lines of pollarded street trees and the ivy on the school fence.
	for p: Vector2 in [Vector2(815,212.62),Vector2(821,213.81),Vector2(827,214.87),
			Vector2(833.2,215.83),Vector2(838.8,217.04),Vector2(844.21,217.43),
			Vector2(858.37,217.44),Vector2(864.5,217.14),Vector2(875.2,217.2),
			Vector2(823.1,231.35),Vector2(833.5,235.94),Vector2(853.96,243.15),
			Vector2(861.92,248.78),Vector2(903.26,270.25),Vector2(899.85,275.32),
			Vector2(877.5,275.85),Vector2(869.35,217.2)]:
		trees.append([p.x,p.y,0,0.66 if p.y<220 else 0.88,p.x*0.68])
		if p.y<220:
			_stroke(p-Vector2(0.57,0),p+Vector2(0.57,0),1.16,0x92755c,0.122)
	var a := Vector2(837.9,238.95)
	var b := Vector2(865.46,249.65)
	for i in 41:
		var p := a.lerp(b,i/40.0)
		ball(_on(p,1.26),0.679,"arbusto",1.77+0.12*sin(i*1.59),8,5)
	for i in 8:
		var p := b.lerp(Vector2(865.88,255.06),i/7.0)
		ball(_on(p,1.22),0.67,"arbusto",1.74,9,5)
	# Drystone boulders and planting in the return across from the pumps.
	for p: Vector2 in [Vector2(898.63,281.75),Vector2(901.8,277.69),Vector2(906.83,272.6)]:
		ball(_on(p,0.36),0.64,"bordillo",0.76,8,5)
		for j in 3:
			ball(_on(p+Vector2.from_angle(2.1*j),0.3),0.413,"arbusto",0.81,7,5)

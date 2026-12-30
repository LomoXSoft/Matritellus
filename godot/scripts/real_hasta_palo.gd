extends RefCounted
## Calle Real, Madrid / Alameda to the Palo. The other fronts of the two
## western plots belong to Zaragoza. Leave those elevations and their doors alone.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const Madrid = preload("res://scripts/real_madrid.gd")
const Fence = preload("res://scripts/real_valla.gd")
const FRONTS := ["real_45","real_43","real_46","real_44","real_38"]

# Only the pavement turns onto Palo. The houses keep their own thresholds.
const PALO_WALKS := ["palo_9","palo_11","palo_16"]

static func pave(f) -> void:
	# Continue the two kerbs, including the change of direction at the tin fence.
	var outwards := Fence.A44.direction_to(Fence.B38).orthogonal()*-Fence.WALK
	var west := [Madrid.FLATS[-1],Vector2(-44.11,-183.45),Vector2(-45.57,-175.39)]
	var east := [Madrid.CEMENT[-1],Vector2(-39.17,-183.5),Fence.A44+outwards]
	# Split at the terrain ridge and use the actual asphalt edge on Palo.
	var brick := [Fence.B38+outwards,Vector2(-48.97,-148),Vector2(-49.31,-146.8),
		Vector2(-49.34,-146.35),Vector2(-49.26,-145.89),Vector2(-49.05,-145.45),
		Vector2(-42.89,-139.67),Vector2(-23.924,-122.262)]
	var tile: Material = f.paving_at(f.world,true,159,Vector2(-65,-222))
	f._sheet("RealPapeleria",[
		west+[Vector2(-48.4,-176.04),Vector2(-46.78,-183.12),Vector2(-43.26,-193.43)],
		east+[Fence.A44,Vector2(-38.2,-183.05),Vector2(-35.56,-189.32)]],tile,.037)
	var turn: Material = f.paving_at(f.world,true,148,Vector2(-65,-222))
	# Continue past the crossing to the change of frontage on Palo.
	f._sheet("RealLadrillo",[brick+[Vector2(-22.43,-123.98),Vector2(-33.8,-133.9),
		Vector2(-41.79,-140.85),Vector2(-48.17,-146.39),Fence.B38]],turn,.037)
	# Cover only the protruding ends of the map's original paving ribbon.
	f._sheet("RealFirme",[west+[Vector2(-44.88,-175.25),Vector2(-41.74,-183),Vector2(-38.39,-192.59)]],
		f.world._tmat(0x77727a,"asphalt",3.0),.015)
	f._kerb(west,false,-1,-1,-1,false)
	f._kerb(east,false,1,-1,-1,false)
	f._kerb(brick,false,1,-1,-1,false)

static func _stationery(c,w: float) -> void:
	var x: float = w*.523-1.635
	var wood := 0x9b522a
	var wine := 0x602a47
	# Shop window in a deep timber frame. Keep the two entrances separate.
	c.box(x-.04,-.92,.043,3.35,.49,.038,wood)
	for u in [x,x+3.19]:
		c.box(u,-.48,-.09,.08,2.03,.115,wood)
	for y in [-.45,.21,.88]:
		c.box(x+.08,y,-.365,3.11,.048,.314,wood)
	var palette := [0xa93742,0xf4cc54,0x259497,0xe37544,0x4f779f,0x84a360]
	for j in 3:
		var low: float = [-.402,.258,.928][j]
		for i in 6:
			var u := x+.17+.497*i
			var ink: int = palette[(i+j*2)%6]
			if (i+j)%3==0:
				for k in 4:
					c.box(u,low+.066*k,-.295,.383,.063,.168,0xe9d7b4)
					c.box(u-.011,low+.066*k+.046,-.303,.403,.019,.193,ink)
			else:
				c.box(u,low,-.27,.352,.462,.072,ink)
				c.box(u+.047,low+.29,-.197,.258,.087,.009,0xffefcf)
				c.box(u+.02,low,-.197,.024,.459,.011,0x42343b)
	c.box(.02,1.66,.002,w-.04,.17,.073,wine)
	c.box(w*.371,2.624,.007,w*.422,.041,.117,0xe1b783)
	# Sloping orange canvas with sewn scallops and folding stays.
	var a := 1.83
	var b := w-.17
	var slope := Vector3(0,1,.61).normalized()
	var p := Vector3(a,2.47,.085)
	var q := Vector3(a,1.69,1.36)
	var span := Vector3(b-a,0,0)
	c.quad(p,q,q+span,p+span,0xf59623,slope)
	c.quad(p+span,q+span,q,p,0xbf641d,-slope)
	c.box(a,1.54,1.34,b-a,.16,.04,0xeb7d1b)
	var d := (b-a)/19
	for i in 19:
		var u := a+i*d
		c.quad(Vector3(u,1.54,1.37),Vector3(u+.04,1.477,1.37),
			Vector3(u+d-.04,1.477,1.37),Vector3(u+d,1.54,1.37),0xeb7d1b,Vector3.BACK)
	for u in [a+.042,b-.073]:
		c.box(u,1.651,.034,.031,.034,1.312,0xf1dfbd)
	c.box(a,1.673,1.365,b-a,.032,.031,0xffdeb0)

static func _loggia(c,w: float) -> void:
	# The back of this plot is higher than the street. Follow the floor
	# chosen for the two shuttered windows below the gallery.
	var y: float = 3.26+maxf(c._street_y(0,.12),c._street_y(w,.12))*.5
	var mid := w*.486
	for i in [-1,0,1]:
		var x: float = mid+i*1.52
		c.box(x-.51,y+.4,-1.132,1.02,1.42,.04,0x582e42)
		for j in 9:
			var dx := (j-4)*.11
			c.box(x+dx-.056,y+1.815,-1.13,.112,sqrt(.26-dx*dx),.039,0x582e42)
	c.box(mid-2.71,y+.016,-.12,5.42,.868,.26,0xf9eed6)
	c.box(mid-2.8,y+.884,-.165,5.6,.083,.352,0xb96834)
	c.box(mid-2.89,y-.186,-.017,5.78,.145,.489,0x78442d)
	for i in 34:
		c.box(mid-2.89+i*.17,y-.041,.06,.133,.097,.46,0xba6538)
	Street._pipe(c,.09,6.43)

static func finish(c) -> void:
	var w: float = c.length
	match c.id:
		"real_45":
			Street._wire(c,w,2.88)
			Street._pipe(c,.128,6.4)
			Trim._meter(c,w-.58,1.54)
			c.box(.09,6.067,0,w-.12,.092,.087,0xe2d3b9)
			for u in [.249,.562,.85]:
				c.box(u*w-.814,5.37,.004,1.628,.112,.129,0xe2d3b9)
			c.box(.566*w-.42,.127,.039,.84,.346,.019,0x473d36)
			for i in 8:
				c.box(.566*w-.39+i*.108,.12,.059,.022,.36,.022,0xd4c4a4)
		"real_43":
			Street._wire(c,w,2.69)
			c.box(.01,2.975,.376,w-.02,.13,.06,0x9c502d)
			c.box(.01,3.113,.376,w-.02,.04,.034,0x743e2b)
			for i in 1+int(w/.83):
				c.box(.02+i*.83,.038,.002,.013,2.55,.006,0x61514b)
		"real_46":
			_loggia(c,w)
		"real_44":
			_stationery(c,w)
			Street._wire(c,w,3.26)
		"real_38":
			Madrid._gallery(c,w,Vector2(-41.79,-140.85),1.86,1.32,.56,3.02,0x322c2c)
			Street._wire(c,w,2.78)
			Trim._meter(c,w*.547,.8)
			for y in [2.475,5.573]:
				c.box(.02,y,.004,w-.04,.042,.034,0xe9c9a1)

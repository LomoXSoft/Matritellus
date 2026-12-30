extends "res://scripts/moda_local.gd"
## Existing ground floor of stana_75. Follow the three openings in casas_calles.
func build_shop(world,hd: Dictionary) -> void:
	W = world
	id = "dario"
	parcel = hd.id
	var u := Vector2(hd.u[0],hd.u[1]).normalized()
	var normal := Vector2(-u.y,u.x)
	var a := Vector2(hd.o[0],hd.o[1])
	var mid: Vector2 = a+u*hd.len*.45
	door = mid+normal*.36
	W.add_child(self)
	display = Node3D.new()
	shutter = Node3D.new()
	add_child(display)
	add_child(shutter)
	display.visible = false
	_emitter("window",0x293740,0x928373)
	_emitter("strip",0xf4eece,0xffdda3)
	_emitter("sign",0x222228,0x944f2b)
	face(mid,mid+u,MapData.foot(door))
	const INK := 0x1e2228
	const COPPER := 0xd99560
	box(-4.491,2.41,.016,8.982,.711,.221,INK)
	box(-4.491,2.41,.23,8.982,.041,.039,COPPER)
	box(-4.491,3.085,.23,8.982,.041,.039,COPPER)
	box(-3.026,2.48,.232,6.052,.524,.028,"sign")
	_sign("P E L U Q U E R Í A    ·    D A R Í O",Vector3(0,2.745,.274),59,0xfff0cc,.0046)
	box(-.659,-.127,.072,1.318,2.528,.121,INK)
	box(-.587,.048,.193,1.174,2.287,.039,"window")
	box(-.587,2.062,.232,1.174,.061,.041,INK)
	box(-.587,.055,.232,1.174,.344,.041,INK)
	box(-.482,.789,.241,.045,.528,.067,COPPER)
	_commit()
	box(-.352,1.279,.246,.704,.27,.043,INK)
	var plate := _text("ABIERTO",Vector3(0,1.418,.298),52,0xfff0cc,.0025)
	plate.reparent(display,false)
	_commit_merged(display)
	_gate(0,1.32,0x595b5e,false)
	for x in [-.25*hd.len,.25*hd.len]:
		box(x-1.54,-.14,.043,3.08,2.54,.133,INK)
		box(x-1.466,.26,.18,2.932,2.063,.041,"window")
		box(x-1.453,2.188,.226,2.906,.034,.031,"strip")
		for i in 3:
			box(x-1.408,.516+i*.56,.234,2.816,.052,.045,COPPER)
			for j in 6:
				var pos := Vector3(x-1.08+j*.426,.568+i*.56,.266)
				var h: float = [.128,.34,.261][(i+j)%3]
				drum(pos,.075,.075,h,INK if j%2 else 0xc3b9ab,8)
				drum(pos+Vector3.UP*h,.058,.058,.034,COPPER if j%2 else INK,8)
				box(pos.x-.062,pos.y+.046,.338,.124,.054,.013,COPPER)
		_commit()
		_gate(x,3.1,0x595b5e,false)
	home()
	dentro = Room.new()
	dentro.build(W,id,Vector2(2150,1825),door,normal,INK,COPPER)
	dentro.out_spawn = door+normal*.82
	refresh()

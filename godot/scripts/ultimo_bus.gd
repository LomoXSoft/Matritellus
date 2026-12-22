extends "res://scripts/maquinas_bar.gd"
## In La Partida and El Pelotazo. Two decks of reels share their artwork with
## the enlarged display. A transfer exchanges one pair, never rerolls.
const GLASS := 0x12293a
const TRIM := 0xe9bc65
const RED := 0xc52c32
const OXBLOOD := 0x681b26
var transfer := false
var icons: Array[Texture2D] = []
var windows: Array[Sprite3D] = []

# Self-contained vector symbols. Rasterize the set once on first entry.
const PICTURES := [
	'<rect x="14" y="6" width="72" height="80" rx="16" fill="#ca2431"/><path fill="#651f2b" d="M20 78h14v16H20zM66 78h14v16H66z"/><path d="M22 16h56v17H22zM22 39h56v21H22z" fill="#1b3646"/><path stroke="#bfe7e5" stroke-width="4" d="M25 19h48M25 42h48"/><path stroke="#fdd697" stroke-width="4" d="M50 16v44M14 64h72"/><circle cx="27" cy="74" r="6" fill="#fff3ba"/><circle cx="73" cy="74" r="6" fill="#fff3ba"/><path stroke="#202534" stroke-width="5" d="M40 75h20"/>',
	'<path d="M29 90l7-51h28l7 51z" fill="#de9537" stroke="#573436" stroke-width="4"/><path fill="#9d3032" d="M23 42L50 20l27 22z"/><path d="M45 90V71h10v19" fill="#633738"/><path d="M19 11l62 54M19 65l62-54" stroke="#254659" stroke-width="10"/><path d="M19 11l62 54M19 65l62-54" stroke="#62adba" stroke-width="3"/><circle cx="50" cy="38" r="7" fill="#263346"/>',
	'<path d="M68 41h10c22 0 15 27-9 27" fill="none" stroke="#ac4626" stroke-width="9"/><path d="M12 37h62q0 44-31 45T12 37" fill="#c85a28"/><ellipse cx="43" cy="38" rx="31" ry="7" fill="#4a2f28"/><path d="M31 22q-9-6 0-15M49 22q-9-6 0-15M12 86h69" stroke="#673132" stroke-width="6" fill="none" stroke-linecap="round"/>',
	'<path d="M12 18h76L48 88H26l31-52H12z" fill="#cd2836" stroke="#67192f" stroke-width="5"/><path d="M19 25h53L54 56" fill="none" stroke="#ffba59" stroke-width="5"/>',
	'<path d="M43 69L63 19M23 52L63 19" stroke="#634335" stroke-width="5"/><path fill="#386e42" d="M55 23Q35 1 11 11q6 26 44 12M57 25q22-23 37-8-4 22-37 8"/><ellipse cx="30" cy="61" rx="20" ry="24" fill="#46773d"/><ellipse cx="62" cy="68" rx="20" ry="25" fill="#729629"/><path d="M21 57l3-7M53 63l3-7" stroke="#c6d665" stroke-width="7" stroke-linecap="round"/>',
	'<path d="M50 6l13 27 30 4-22 21 6 30-27-15-27 15 6-30L7 37l30-4z" fill="#ffb822" stroke="#a2511b" stroke-width="5"/><path d="M28 43l15-3 7-14" fill="none" stroke="#fff9ac" stroke-width="5"/>',
	'<path d="M12 25h76v14a11 11 0 0 0 0 22v14H12V61a11 11 0 0 0 0-22z" fill="#287c9c" stroke="#192e57" stroke-width="5"/><path d="M63 27v45M32 43h21M32 57h18" stroke="#f7e7b6" stroke-width="5" stroke-dasharray="7 3"/>'
]

func _slots() -> void:
	panel_script = preload("res://scripts/ultimo_bus_panel.gd")
	for drawing in PICTURES:
		var img := Image.new()
		var result := img.load_svg_from_string('<svg width="100" height="100" xmlns="http://www.w3.org/2000/svg">'+drawing+'</svg>',1.6)
		assert(result==OK)
		img.generate_mipmaps()
		icons.append(ImageTexture.create_from_image(img))
	# Bus front with a curved metal roof, destination blind and headlamps.
	box(-0.49,0.108,0.008,0.98,2.079,0.65,RED)
	box(-0.477,2.19,0.03,0.954,0.097,0.619,RED)
	box(-0.411,2.29,0.059,0.822,0.062,0.573,TRIM)
	for s in [-1,1]:
		var x: float = s*0.384
		cbox(Vector3(x,0.145,0.442),Vector3(0.184,0.276,0.575),DARK)
		cbox(Vector3(s*0.498,1.799,0.491),Vector3(0.052,0.224,0.163),GLASS)
		cbox(Vector3(s*0.465,1.553,0.692),Vector3(0.036,1.173,0.056),"rim")
		for i in 4:
			ball(Vector3(s*(0.14+i*0.091),2.235,0.672),0.022,"lit",1,8,4)
	box(-0.438,1.903,0.663,0.876,0.25,0.054,GLASS)
	box(-0.412,1.926,0.722,0.145,0.196,0.026,GOLD)
	_letters("7",-0.34,2.019,0.76,DARK,0.00223)
	_letters("ÚLTIMO BUS",0.081,2.021,0.733,WHITE,0.00133)
	for row in 2:
		var y := 1.676-row*0.477
		cbox(Vector3(0,y,0.69),Vector3(0.869,0.393,0.058),GLASS)
		for col in 3:
			var x := (col-1)*0.279
			cbox(Vector3(x,y,0.738),Vector3(0.25,0.29,0.033),"lit")
			var sprite := Sprite3D.new()
			sprite.position = Vector3(x,y,0.772)
			sprite.pixel_size = 0.00141
			sprite.double_sided = false
			add_child(sprite)
			windows.append(sprite)
	box(-0.438,1.423,0.669,0.876,0.038,0.048,TRIM)
	box(-0.506,0.785,0.494,1.012,0.105,0.453,OXBLOOD)
	box(-0.496,0.894,0.648,0.992,0.027,0.293,TRIM)
	for i in 3:
		drum(Vector3((i-1)*0.282,0.925,0.825),0.079,0.064,0.052,"lit" if i==1 else "rim",12)
	box(-0.474,0.145,0.661,0.948,0.634,0.153,RED)
	box(-0.499,0.169,0.818,0.998,0.091,0.087,STEEL)
	for s in [-1,1]:
		for i in 2:
			slab(oval(s*0.341,0.533,0.101-i*0.026,0.101-i*0.026,14),0.846+i*0.031,0.025,GLASS if i==0 else "lit")
	box(-0.223,0.308,0.82,0.446,0.344,0.026,GLASS)
	for i in 4:
		box(-0.18,0.346+i*0.052,0.851,0.36,0.021,0.026,STEEL)
	box(-0.121,0.561,0.85,0.242,0.047,0.033,DARK)
	_letters("1 €  /  TIRADA",0,0.838,0.966,WHITE,0.00111)
	_set_faces()

func _set_faces() -> void:
	for i in windows.size():
		windows[i].texture = icons[values[i]]

func _next_column() -> void:
	var options := [_option("maq_stop","stop")]
	if fixed<2:
		options.append(_option("maq_finish","finish"))
	_ask(Loc.t("bus_reel")%[fixed+1,G.money],options)

func _swap(v: Array,col: int) -> void:
	var a: int = v[col]
	v[col] = v[col+3]
	v[col+3] = a

func _finish_spin() -> void:
	# Pay a natural triple automatically. Offer a single swap only if
	# one of the three possible transfers would actually complete a row.
	if payout(values,model,[])==0:
		for col in 3:
			var trial := values.duplicate()
			_swap(trial,col)
			if payout(trial,model,[])>0:
				transfer = true
				var choices := []
				for k in 3:
					choices.append([Loc.t("bus_swap")%(k+1),_transfer.bind(k,serial)])
				_ask(Loc.t("bus_change"),choices)
				panel.queue_redraw()
				return
	super._finish_spin()

func _transfer(col: int,token: int) -> void:
	if not transfer or token!=serial or G.inside_of!=host:
		return
	serial += 1
	transfer = false
	G.phase = previous
	_swap(values,col)
	_set_faces()
	panel.queue_redraw()
	super._finish_spin()

func reset() -> void:
	transfer = false
	super.reset()

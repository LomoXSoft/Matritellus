extends Node3D
## A fixed activity, independent of the organiser and of the car.
const Parts = preload("res://scripts/parts.gd")
const RADIUS := 2.1
const HEIGHT := 1.65
const OBJECTIVE := Color(0.32, 0.95, 0.16, 0.44)
const SVG := '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
const FLAG := '<path d="M0 54 V-101 H81 V-37 H0" fill="#fffae8" stroke="#fff9df" stroke-width="16" stroke-linejoin="round" stroke-linecap="round"/><path d="M0 54 V-101 H81 V-37 H0" fill="#fffbed" stroke="#182d4e" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><g transform="translate(0,-101)">'
const TAXI := '<path d="M20 171 L35 85 Q38 65 57 65 H199 Q218 65 221 85 L236 171Z" fill="#ffcf42" stroke="#fff9e9" stroke-width="19" stroke-linejoin="round"/><path d="M20 171 L35 85 Q38 65 57 65 H199 Q218 65 221 85 L236 171Z" fill="#ffcf42" stroke="#182d4e" stroke-width="8" stroke-linejoin="round"/><path fill="#182d4e" fill-rule="evenodd" d="M49 85H94V98H79V142H64V98H49Z M87 142L104 85H122L140 142H125L122 131H104L101 142Z M107 119H119L113 97Z M141 85H158L167 102L176 85H192L175 113L193 142H176L166 124L157 142H140L157 113Z M196 85H210V142H196Z"/>'

var p: Vector2
var icon := Sprite3D.new()
var ring := Parts.holo_beacon(OBJECTIVE, RADIUS, HEIGHT, 1.4)
var ready_today := false

func _logo(taxi: bool) -> String:
	var svg := SVG
	if taxi:
		svg += TAXI
		for i in range(24):
			svg += '<rect fill="#192d4a" x="%d" y="%d" width="8" height="8"/>' % [32 + i * 8, 152 + (i % 2) * 8]
	else:
		for side in [-1,1]:
			svg += '<g transform="translate(128,154) scale(%d,1) rotate(31)">' % side + FLAG
			for i in range(5):
				for j in range(4):
					if (i+j) % 2 == 0:
						svg += '<rect x="%d" y="%d" width="16.3" height="16.3" fill="#192d4a"/>' % [16*i,16*j]
			svg += '</g><circle cx="0" cy="-106" r="8" fill="#c74a30" stroke="#fffae8" stroke-width="4"/></g>'
	return svg + "</svg>"

func setup(game, point: Vector2, taxi: bool, art := "") -> void:
	hide()
	game.add_child(self)
	place(point)
	add_child(ring)
	var img := Image.new()
	img.load_svg_from_string(_logo(taxi) if art=="" else SVG+art+"</svg>", 2.0)
	img.generate_mipmaps()
	icon.texture = ImageTexture.create_from_image(img)
	icon.pixel_size = 1.65 / img.get_width()
	icon.shaded = false
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	icon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(icon)

func place(point: Vector2) -> void:
	p = point
	position = Vector3(p.x, MapData.foot(p) + 0.09, p.y)

func update_marker(game, unlocked: bool, available: bool, interior := false) -> void:
	visible = unlocked and game.indoors == interior and not game.hud_hidden and not game.cine_lock and game.phase in ["play","free"]
	ready_today = visible and available and game.trabajos._free()
	if not visible:
		return
	ring.visible = ready_today
	icon.modulate = Color.WHITE if ready_today else Color(0.58,0.58,0.58,0.5)
	icon.position.y = 2.36 + (0.075 * sin(TAU * game.time / 2.5) if ready_today else 0.0)

func contains(point: Vector2) -> bool:
	return ready_today and point.distance_squared_to(p) <= RADIUS * RADIUS

func prompt_position() -> Vector3:
	return global_position + Vector3.UP * 3.12

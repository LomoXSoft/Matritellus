extends Node3D
## The set of «Pasalacabra», programme 347 (chapter 20): a closed set, the rosco, the lectern and little else. The
## presenter stands behind the lectern; the contestant sits inside the rosco. FIRST PASS, written without seeing it.
const Fair = preload("res://scripts/feria_mazo.gd")
const HOST := {"skin":16504757,"hair":3875862,"eyes":0,"eye_color":2759700,"brows":0,"brow_color":2759700,"lashes":1,
	"face":0,"earrings":1,"top":104,"shirt":1776415,"bottom":3,"shoe_type":9,"shoes":1776415,"scale":0.96,"hair_style":24}
const PLAYER := {"skin":16504757,"hair":13214298,"eyes":0,"eye_color":3107765,"brows":0,"brow_color":9071162,"face":0,
	"bottom":1,"shoe_type":5,"shoes":16316664,"scale":1.08,"hair_style":44,"top":105,"shirt":2042436,"build":1.0}
	# (guion/fable/figuras/looks.json "presentadora" and "concursante": approved 25 Dec 2026)
const LETTERS := "ABCDEFGHIJLMNÑOPQRSTUVXYZ"
const RING := Vector3(0.9,1.55,0.0)         # the rosco's middle: the contestant's chest
const R := 1.28
const BLUE := Color(0.16,0.33,0.78)
const GREEN := Color(0.2,0.68,0.3)
const RED := Color(0.78,0.16,0.14)
var discs := []
var host
var player

func build(g) -> void:
	g.add_child(self)
	global_position = g.casa.global_position+Vector3(40,64,0)
	Fair.part(self,"box",0x14183a,Vector3(0,2.0,-2.2),Vector3(12,6,0.1))
	Fair.part(self,"box",0x0d1026,Vector3(0,-0.05,0.4),Vector3(12,0.1,7))
	for i in 9:                                                          # strips of light on the back wall
		Fair.part(self,"box",0x3b57c8 if i%2 else 0xd9b35a,Vector3((i-4)*1.2,2.3,-2.12),Vector3(0.08,4.2,0.04))
	for i in LETTERS.length():
		var a := TAU*i/LETTERS.length()
		var at := RING+Vector3(sin(a),cos(a),0)*R
		var disc := MeshInstance3D.new()
		var puck := CylinderMesh.new()
		puck.top_radius = 0.135
		puck.bottom_radius = 0.135
		puck.height = 0.03
		disc.mesh = puck
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = BLUE
		disc.material_override = mat
		add_child(disc)
		disc.position = at
		disc.rotation.x = PI/2
		var l := Fair.label(self,LETTERS[i],at+Vector3(0,0,0.03),0.0036)
		l.outline_size = 0
		l.modulate = Color.WHITE
		discs.append(mat)
	Fair.part(self,"box",0x2a2f66,Vector3(RING.x,0.24,-0.1),Vector3(0.5,0.48,0.5))       # his stool
	Fair.part(self,"box",0xd9b35a,Vector3(-1.9,0.35,0.2),Vector3(0.8,0.7,0.5))            # her lectern, up to her chest
	Fair.part(self,"box",0x14183a,Vector3(-1.9,0.72,0.2),Vector3(0.9,0.05,0.6))
	host = Fair.guest(self,"presentadora",Vector3(-1.9,0,-0.25),0.35,HOST)
	player = Fair.Guest.new()
	player.id = "concursante"
	player.look_data = PLAYER.duplicate()
	add_child(player)
	player.add_child(player.sit(player.look_data,false))
	player.position = Vector3(RING.x,0.5,-0.1)
	var key := OmniLight3D.new()
	key.position = Vector3(-0.4,2.6,3.0)
	key.omni_range = 9.0
	key.light_energy = 1.1
	key.shadow_enabled = false
	add_child(key)
	for m in find_children("*","VisualInstance3D",true,false):
		m.layers = 1<<10

## the letters answered so far, green; the one being asked, lit
func lit(n: int,asking := -1) -> void:
	for i in discs.size():
		discs[i].albedo_color = GREEN if i<n else (Color(0.95,0.75,0.2) if i==asking else BLUE)

func fail(i: int) -> void:
	discs[i].albedo_color = RED

## the camera's places: the whole set; his ear
func wide() -> Array:
	return [to_global(Vector3(-0.5,1.55,4.6)),to_global(Vector3(-0.3,1.45,0)),0.07]

func ear() -> Array:
	return [to_global(Vector3(2.15,1.9,0.3)),to_global(Vector3(RING.x+0.3,1.84,-0.12)),-0.22]

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec()*0.001
	if is_instance_valid(player) and player.neck!=null:
		player.neck.rotation.x = 0.05*sin(t*2.3)

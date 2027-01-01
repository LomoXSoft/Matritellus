extends Node3D
## Matritellus — main game: world setup, player, cars, villagers, camera and the day/mission flow.

var _actor_code = preload("res://scripts/guiones_carga.gd").new("res://scripts/guiones_vecinos.gd")
const Parts = preload("res://scripts/parts.gd")
const Chara = preload("res://scripts/chara.gd")
const NpcS = preload("res://scripts/npc.gd")
const FiltrosS = preload("res://scripts/filtros.gd")      # the screen filters: the 90s console, the old TV, both (23 Nov 2026)
const CarS = preload("res://scripts/car.gd")
const WorldS = preload("res://scripts/world.gd")
const HudS = preload("res://scripts/hud.gd")
const Missions = preload("res://scripts/missions.gd")
const Creator = preload("res://scripts/creator.gd")
const IntroS = preload("res://scripts/intro.gd")
const TrafficS = preload("res://scripts/traffic.gd")
const HenryS = preload("res://scripts/henry.gd")
const ComidaS = preload("res://scripts/comida.gd")
const RegistroS = preload("res://scripts/registro.gd")
const GachaS = preload("res://scripts/gacha.gd")
const MotesS = preload("res://scripts/motes.gd")
const GachaSitiosS = preload("res://scripts/gacha_sitios.gd")
const AcerasAltasS = preload("res://scripts/aceras_altas.gd")
const FiambreS = preload("res://scripts/fiambre.gd")
const RestaurantRoom = preload("res://scripts/trasgo_sala.gd")
const CartasS = preload("res://scripts/cartas.gd")
const RayaS = preload("res://scripts/raya.gd")
const BookS = preload("res://scripts/partidas.gd")
const PaseosS = preload("res://scripts/paseos.gd")
const MapaVistasS = preload("res://scripts/mapa_vistas.gd")
const ComunidadS = preload("res://scripts/comunidad.gd")
const NovedadesS = preload("res://scripts/novedades.gd")
const AceiteSaltosS = preload("res://scripts/aceite_saltos.gd")
const ApartesS = preload("res://scripts/apartes.gd")
const PerrosS = preload("res://scripts/perros.gd")
const ViajeS = preload("res://scripts/viaje.gd")
const ViajeMapaS = preload("res://scripts/viaje_mapa.gd")
const RecressS = preload("res://scripts/recress.gd")
const CalentarS = preload("res://scripts/calentar.gd")
const GarageS = preload("res://scripts/garage.gd")
const PuenteS = preload("res://scripts/puente.gd")
const PasarelaS = preload("res://scripts/pasarela.gd")
const SkyS = preload("res://scripts/sky.gd")
const SolS = preload("res://scripts/sol_movil.gd")
const LuzS = preload("res://scripts/luz.gd")
const TormentaS = preload("res://scripts/tormenta.gd")
const SierrasS = preload("res://scripts/sierras.gd")
const LightsS = preload("res://scripts/lights.gd")
const MenuS = preload("res://scripts/menu.gd")
const AlmanaqueS = preload("res://scripts/almanaque.gd")
const CaballeteS = preload("res://scripts/caballete.gd")
const Asientos = preload("res://scripts/asientos.gd")
const ArreglosS = preload("res://scripts/arreglos.gd")
const ActualizaS = preload("res://scripts/actualiza.gd")
const SubirCalidadS = preload("res://scripts/subir_calidad.gd")
const SiestaS = preload("res://scripts/siesta.gd")
const AnunciosS = preload("res://scripts/anuncios.gd")
const FondoCasaS = preload("res://scripts/fondo_casa.gd")
const Probador = preload("res://scripts/probador.gd")
const Corte = preload("res://scripts/corte.gd")
const CatalogModa = preload("res://scripts/catalogo_moda.gd")
var muebles
const CaretaS = preload("res://scripts/careta.gd")
const CoopNetS = preload("res://scripts/coop_net.gd")

## A whole day lasts 48 minutes of play: two minutes an hour. The day of the week moves on at midnight.
const DAY_SECONDS := 48.0 * 60.0
var day_seconds := DAY_SECONDS
const VIP_PRICE := 605

## a handy hour for each part of the day (tests and screenshots jump to these; the game itself just lets time run)
const CLOCK_HOURS := {"morning": 9.5, "noon": 13.0, "afternoon": 17.25, "evening": 20.0, "night": 23.0}

## Screen-space ink: a dark line wherever depth or surface direction changes sharply (silhouettes, wall corners,
## eaves), so characters and buildings stand out from what is behind them. Fades out with distance.
const OUTLINE_SHADER := "
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_tex : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform float width = 1.25;
void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}
float lin(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 px = width / VIEWPORT_SIZE;
	mat4 inv = INV_PROJECTION_MATRIX;
	float d0 = lin(SCREEN_UV, inv);
	float dl = lin(SCREEN_UV - vec2(px.x, 0.0), inv);
	float dr = lin(SCREEN_UV + vec2(px.x, 0.0), inv);
	float du = lin(SCREEN_UV - vec2(0.0, px.y), inv);
	float dd = lin(SCREEN_UV + vec2(0.0, px.y), inv);
	float nearest = min(d0, min(min(dl, dr), min(du, dd)));
	float bend = abs(dl + dr - 2.0 * d0) + abs(du + dd - 2.0 * d0);       // zero on flat surfaces, large at a step
	float e_depth = smoothstep(0.02, 0.06, bend / nearest);
	vec3 n0 = texture(normal_tex, SCREEN_UV).rgb;
	float turn = distance(n0, texture(normal_tex, SCREEN_UV - vec2(px.x, 0.0)).rgb) + distance(n0, texture(normal_tex, SCREEN_UV + vec2(px.x, 0.0)).rgb)
		+ distance(n0, texture(normal_tex, SCREEN_UV - vec2(0.0, px.y)).rgb) + distance(n0, texture(normal_tex, SCREEN_UV + vec2(0.0, px.y)).rgb);
	float e_normal = smoothstep(0.8, 1.5, turn);
	float e = max(e_depth, e_normal) * (1.0 - smoothstep(45.0, 120.0, nearest));
	ALBEDO = vec3(0.0);                          // black (it was a dark brown, which by night came out lighter than what it outlined: the user, 15 Nov 2026)
	ALPHA = e * 0.8;
}
"

const REPAIR_MAX := 150         # a wreck costs this much to mend; less damage, less money (25 until the economy's review,
                                # the user, 8 Dec 2026, «Vale a todo»)

## what a garage charges for this car: one and a half euros a point of damage, rounded to five (0 to 150 euros)
static func repair_price(c) -> int:
	return clampi(roundi((1.0 - float(c.hp) / float(c.spec["hp"])) * 100.0 * 1.5 / 5.0) * 5, 0, REPAIR_MAX)
const ON_FOOT_MASK := 1 | 2 | 8 | 16 | 32      # world, cars, trees, street furniture, debris

## The light through the day, as key frames: [hour, sun colour, sun energy, sky top, horizon, ambient].
## Sun + ambient on a whitewashed wall has to stay near 1.4 or the whole town burns out to plain white.
## Between 6.6 and 21.0 the light is the sun, moving east to west; outside that it is the moon, which stays put.
const SUNRISE := 6.6
const SUNSET := 21.0
const SKY := [
	[0.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[5.6, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[6.6, Color(1.0, 0.6, 0.42), 0.04, Color(0.26, 0.32, 0.56), Color(0.94, 0.62, 0.46), 0.38],
	[7.6, Color(1.0, 0.8, 0.6), 0.6, Color(0.3, 0.55, 0.93), Color(0.98, 0.82, 0.68), 0.42],
	[9.5, Color(1.0, 0.93, 0.8), 0.85, Color(0.2, 0.5, 0.95), Color(0.78, 0.87, 0.96), 0.46],
	[13.0, Color(1.0, 1.0, 0.96), 0.95, Color(0.12, 0.41, 0.92), Color(0.6, 0.79, 0.97), 0.5],
	[17.25, Color(1.0, 0.9, 0.72), 0.9, Color(0.17, 0.45, 0.9), Color(0.86, 0.84, 0.78), 0.46],
	[20.0, Color(1.0, 0.58, 0.32), 0.85, Color(0.32, 0.3, 0.58), Color(1.0, 0.6, 0.38), 0.4],
	[21.0, Color(1.0, 0.5, 0.32), 0.04, Color(0.16, 0.16, 0.36), Color(0.6, 0.34, 0.3), 0.4],
	[22.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[24.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
]

var world
var hud
var props
var police
var traffic
var money := 0
var checkpoint: Dictionary      # where you come back to after being caught
var save_prefix := "user://matritellus_save_"     # three slots: ..._1.json, ..._2.json, ..._3.json (..._chavisca_1.json... for that mode)
## The Modo Chavisca (the user, 23 Nov 2026: "Un modo con sus guardados aparte sin misiones, sin heat level, sin azafrán.
## Solo dar vueltas por el pueblo y hablar con los NPCs"): chosen on the main menu, its saves apart (_slot_path).
var chavisca := false
var coop := false
var coop_mgr = null
var coop_local = null
var coop_ui = null
var coop_lobby = null
var _coop_editing_char := false
var _coop_editing_slot := 1
var _coop_char_slot := 2
var _coop_after_char := ""
var _coop_pending_arg := ""
var _coop_split_total := 0
var _coop_split_devs: Array = []
var _home_pavement := Vector2.ZERO      # (where a Modo Chavisca game puts you: in front of your door)

func police_off() -> bool:
	if coop and coop_mgr != null:
		return not bool(coop_mgr.cfg.get("police", false))
	return chavisca

func _coop_knocked(vel2: Vector2, vy0 := 3.4, spin0 := 6.5, kind := "bat") -> void:
	if in_car != null or player == null or player.is_knocked() or player.knock_cool > 0.0:
		return
	player.knock_launch(vel2, vy0, spin0)
	if hud != null:
		hud.toast(Loc.t("coop_ouch"), 2.0)
	if kind == "car":
		Sfx.noise(0.15, -14.0)
		Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
		shake = maxf(shake, 0.35)
	else:
		Sfx.beep(140.0, 0.14, 2, -6.0, -70.0)
		Sfx.noise(0.12, -9.0)
		shake = maxf(shake, 0.25)
var clock := 9.0                # the hour of the day, 0..24
var clock_hold := false         # the clock stopped (the sky still drawn): a scene inside that must end at its hour (Eventos's mass, 14 Dec 2026)
var weekday := 0                # 0 = Monday … 6 = Sunday
var unlocked := {}              # minigames you can play from the log: {"box": levels open}
var stats := {}                 # odds and ends for the log (fights won...)
var diario = preload("res://scripts/diario.gd").new(self)
var _sky_t := 0.0
var _crowd_t := 0.0
var _apart_t := 0
var _npc_tick := 0
var _doze_t := 0.0
## (--timing) a line every 5 s while playing: where you are and the most 2D items drawn in one frame since the last line
## (the Lite's crash on a phone, 6 Dec 2026: the GL 2D renderer starts a second buffer past 16384 items in a frame)
var _beat_on: bool = OS.get_cmdline_user_args().has("--timing")
var _beat_t := 5.0
var _beat_max := 0
var _beat_calls := 0
var _map_tick := 0
var tow                         # breakdowns and the tow truck (tow.gd)
var folk                        # the neighbours you know and how far they trust you (folk.gd)
var sky_fx                      # clouds, birds, moon and stars (sky.gd)
var sierras                     # the mountains on the horizon (sierras.gd)
var lights                      # lanterns, shop lights (lights.gd)
var taller                      # Talleres Valdeacero: the garage the tow truck knows (one of `garages`)
var garages: Array = []         # the garages you drive into (garage.gd)
var at_shop = null              # the repair point you are standing in (props.repairs entry)
var mending = null              # a car being mended behind the shutter: {garage, car, cost, t, clank}
var bridge                      # the old bridge over the Arroyuelo Medio (puente.gd)
var pasarela                    # the red-and-white steel one that is let down when it rains (pasarela.gd)
var raining := false            # a shower: now and then, for a while
var road_wet := 0.0             # the same of the road: wet in no time, a minute to dry (car.gd wet)
var rain := 0.0                 # how hard, 0..1 (it comes on and goes off over a few seconds)
var _rain_left := 0.0           # seconds that what set_rain asked for still lasts (then the day's own weather: _rain_today)
const RAIN_DAY := 0.10          # (the user, 24 Dec 2026: «Un 10% al día de probabilidad de lluvia estaría bien»)
var rain_rolls := not OS.get_cmdline_user_args().has("--selftest")      # (off in the self-test but where it tests it: --lluvia)
var _rain_fx: CPUParticles3D
var crecida = null              # the water of the river and of the Arroyuelos when it rains (hondo(p, true): how deep it is on the street there)
var tormenta                    # the sky of a rainy day: clouds, grey light, the odd flash (tormenta.gd)
var protesters: Array = []      # the neighbours at the demonstration by it (gone once that mission is over and you are far away)
var _protest_over := false
var _chant_t := 4.0
var firmas = null               # collecting signatures: {got, need, asked: {who: said yes?}, plan: [yes/no, in order], until, dawn}
const DAWN_AT := 6.5            # when night ends and when it falls, as the day's label has it (moment_of)
const NIGHT_AT := 21.5
var autopilot = null            # the Edison driving itself: its entry in traffic.gd, or null
var _auto_t := 0.0
var cam_fixed = null            # [where from, looking at]: the camera stays put (while the shutter is down)
## The stick on foot under a camera of its own (the user, 1 Dec 2026: «La cámara fija cuando entras a un sitio sigue
## manteniendo los controles como si la cámara no hubiese cambiado ... un poco contraintuitivo»). Inside a place
## (entradas.camera: high in a corner, on the slant) and before the shutter (cam_fixed) up, down and the sides are the
## screen's: the way that camera looks, flat. Taken when you push the stick and kept while you hold it the same way
## (`_walk_yaw`), so that the camera sliding after you does not bend your path; taken again when you let go or turn it
## round more than 60 degrees. Everywhere else the walk follows cam_yaw, as before.
var view_fixed := false         # the last frame's camera was one of those (_update_camera)
var _walk_yaw := 0.0
var _walk_in := Vector2.ZERO

## which way is up the screen on the ground where you stand (a yaw as cam_yaw's: forward is (sin, cos)): the floor a
## little above your feet on the screen, from your feet (with a camera high up and on the slant, the way it looks is not
## that: off the middle of the picture the lines on the floor lean); else the way the camera looks, flat
func view_yaw() -> float:
	var feet: Vector3 = player.global_position
	if not cam.is_position_behind(feet):
		var s: Vector2 = cam.unproject_position(feet) + Vector2(0.0, -48.0)
		var hit = Plane(Vector3.UP, feet.y).intersects_ray(cam.project_ray_origin(s), cam.project_ray_normal(s))
		if hit != null:
			var g := Vector2((hit as Vector3).x - feet.x, (hit as Vector3).z - feet.z)
			if g.length() > 0.01:
				return atan2(g.x, g.y)
	var b: Basis = cam.global_transform.basis
	var f := Vector2(-b.z.x, -b.z.z)
	if f.length() < 0.25:                    # (looking nearly straight down: the top of the screen)
		f = Vector2(b.y.x, b.y.z)
	return atan2(f.x, f.y) if f.length() > 0.001 else cam_yaw
const SCENE_REACH := 450.0       # how far from a scene's camera its people are kept drawn and moving (the NPC tick)
var scene_cast := 0              # how many of them that frame (the self-test)
var guide_door := false         # the guide leads to a shop's door, the person inside it (_guide_target: the maps draw a door)
var _bug_note := ""             # under PAUSA once a report is written from it (report_bug)
var _pause_shot: Image = null    # the picture as the pause came up (a bug report from the pause: report_bug)
var side = null                 # the side mission under way, if any: {id, who, stage: fetch | bring, t: seconds left}
var day_n := 0                  # days since the game began (the day of the week only tells you so much)
var _turbo_on := false
var at_garage := false          # standing at a garage with something to mend: the horn says "go on, then"
var _horn_cool := 0.0
var _turbo_look := 0.0
var _mg := {}                   # a minigame started from the log: where and how to put you back afterwards
var phone_call = null           # {npc, lines, ring, on}: the phone is ringing, or you are on it
var boxing
var _choice := {}               # {title, options: [[text, Callable], ...]}: a decision on the wall menu
var recalls: Array = []         # phone calls you said no to: {npc, kind: "step" | "ham"}. They ring again when you finish another mission, or you ring them
var _recall_t := 0.0            # seconds until whoever is owed a call tries again
var _step_flag := ""            # per-step state (e.g. "vip_retry": you lost the fight and have to ask again)
var _tags_done := false
var kebab                       # Kebab Luis, on its plot in the Calle de los Segadores (kebab.gd)
var clientes                    # whoever comes in off the street to eat there (clientes.gd)
var derrape                     # tyres squealing and the marks they leave (derrape.gd)
var _arrow_beat := 0.0          # the phase of the guide arrow's bob, run on its own (see _physics_process)
var motin                       # the roast ham riot outside La Cocina de Henry, and the minigame it is (motin.gd)
var foski                       # Foski, up and down the Calle del Florido (foski.gd)
var pochi                       # El Pochi, his cousin, round the same streets (pochi.gd)
var edut                        # Eduț Chelulb, "the Romanian" of the Calle del Socorro and El Cerro (edut.gd)
var vasile                      # Vasile Ciobanu, "El Rumano", round the old centre, asleep on a bench at night (vasile.gd)
var rufiano                     # Rufiano El Cupones, in the coupon kiosk of the Calle Real (rufiano.gd, in real_banco.gd's kiosk)
var mapa_vistas = MapaVistasS.new()      # the big map's two views: misiones, vecinos (mapa_vistas.gd)
var aceite_saltos = AceiteSaltosS.new()      # the oil run's trailers and bins on the Arroyuelo Alto (aceite_saltos.gd)
var apartes = ApartesS.new()                 # the sets off the map, there only while you are in them (apartes.gd)
var comunidad = ComunidadS.new()        # the guide in the pause menu: neighbours, places, counters (comunidad.gd)
var paseos = PaseosS.new()      # the unique NPCs out for a walk when nothing keeps them at a spot, shop people with their shop shut (paseos.gd)
var feliciano                   # Feliciano, at every roast ham riot, by the Poor Clares' convent the rest of the week (feliciano.gd)
var ruta                        # the walkers in tracksuits along the «ruta del colesterol», the old Madrid–Cádiz road (ruta.gd)
var perros                      # five roaming dogs of three breeds (galgo, mastin, chucho) strolling the pavements (perros.gd)
var near_dog = null
var rondas                      # the rounds of the neighbours with a name of their own, when they have no mission for you (rondas.gd)
var sabotaje                    # Don Luis's side mission: the delivery lorry and the other three kebabs (sabotaje.gd)
var pintadas                    # La Chiki's: the walls of the peñas (pintadas.gd)
var gacha                       # the gumball machines and the figures that come out of them (gacha.gd)
var cuartel_coche               # the Tricornios' car always parked at their barracks' door (cuartel_coche.gd)
var venancio                    # gestures and street chatter at his existing stops
var fiambre                     # the Volsvaguen Fiambre, the hearse parked at the funeral homes and the cemetery (fiambre.gd)
var multiusos                   # Wenceslao El Multiusos, sweeping at the doors of shut shops (multiusos.gd)
var mostrador                   # buying from whoever serves, the shops' slot for a mission's thing, the coffee (mostrador.gd)
var ninos                       # the little ones in the nursery yards, and every child at play shouting (ninos.gd)
var chismes                     # what the town says about the missions you finish (chismes.gd)
var cartas                      # letters sent from Correa, its two clerks, and the calls the day after (cartas.gd)
var padron                      # the Padrón Municipal after the creator: your name, the tile on your house, who calls you by it (padron.gd)
var first_person := false       # (no longer: indoors it was through your own eyes until 16 Nov 2026; now a fixed camera, entradas.gd)
var cine_lock := false          # a scene of a side mission is playing: your hands are off, the town goes on
var fisico = preload("res://scripts/fisico.gd").new(self)
var tobogan = preload("res://scripts/tobogan.gd").new(self)      # the slides of the parks
var comida                      # eating, and what comes of eating too much (comida.gd)
var home_spot := Vector2.ZERO   # the pavement in front of your own door
var vip                         # the V.I.P. shop: shopfront, inside and ring (vipshop.gd)
var casa                        # inside your house, Calle de Alemania 5: the bed and the wardrobe (casa_dentro.gd)
var caballete                   # the easel with your peña's graffiti, by you in the creator (caballete.gd)
var _armario_was: Array = []    # what you had on when you opened the wardrobe (Volver puts it back)
var _armario_back := "play"     # the phase before it was opened
var armario_row := 1
var vecinos_patos
var gachitas
var pandillas
var entreno_moto := preload("res://scripts/entreno_moto.gd").new()
var verano                     # Summer stories and the oil mill family.
var pool_visit = null          # Active swimming controller, only while visiting a pool.
var indoors := false            # inside the shop (a set built away from the town)
var vip_crowd: Array = []       # the neighbours who turn up for a fight
var _door_cool := 0.0
var slot := 0                   # the save slot this game lives in
var save_si := 0                # the step a save would resume from (start of the current mission)
var menu                        # the wall-styled menu (main menu, settings, pause...)
var _menu_root := "main"        # where "back" from the settings leads
var _title_pan := 1.0           # 0..1: the camera gliding in over the town when the title appears
var _input_lock := 0.0
var _terraza_d := 999.0
var _terraza_t := 0.0
var near_steal = null           # a traffic car close and slow enough to steal
var seat_here := {}             # a free bench by you, on foot (asientos.gd near): somewhere to sit down
var sitting := {}               # sat on it: {"p", "h", "y", "fig"} (sit_down / stand_up)
var recadera = preload("res://scripts/recadera.gd").new()
var talk_npc = null             # who you are talking to (talk_to), while the talk lasts
var _talk_with = null           # who the talk's shot is set up for (_talk_camera)
var _talk_side := 1.0
var _talk_room := 1.0            # how much of the way out to its place the talk camera can go (a wall behind it: 0..1)
var _fly_i := -1
var _fly_t := 0.0
var _fly_shots: Array = []
var outline: MeshInstance3D
var foco_fx                     # the soft focus in talks and scenes (desenfoque.gd)
var luz_fx                      # the light's level: 0 as it always was, 1 more depth, 2 sun rays and warmer lamps (luz.gd)
var look_sel: Array = Creator.defaults()
var story_i := 0
var creator_row := 0
var creator_tab := 0            # which page of the character creator: 0 Lustre, 1 Pintas
var _face := 0.0                # which way the player faces during character creation
var _title_center := Vector2.ZERO
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial

var player
var cars: Array = []
var npcs: Array = []
var named := {}
var flowers: Array = []
var places := {}
const TallerPanel = preload("res://scripts/taller_panel.gd")
var taller_panel: TallerPanel
var porton = preload("res://scripts/tutorial_garaje.gd").new(self)
var garaje_casa := preload("res://scripts/garaje_casa.gd").new()
var paca_car
const TotiMovilS = preload("res://scripts/toti_movil.gd")
var toti_movil: TotiMovilS
var in_car = null

var phase := "title"          # title | play | failed | ending | end | free
var paused := false
var steps: Array = Missions.STEPS
var si := -1
var moment := "morning"
var timer := 0.0
var bottles := 0
var saffron := 0
var bumped := 0
var pc := 0                     # Puntos Cívicos: earned doing people favours, spent on changing the town
var dwell := 2.0                # seconds you have to stay inside a mission's circle before it counts (not the moment you clip its edge)
var _inside_t := 0.0
var _josefa_no := false         # you turned down her errand (the next time she only asks)
var retries := 0
var delivery_time := 0.0
var delivered := 0

var cam_yaw := PI
var cam_pitch := 0.62           # camera elevation in radians: free, driven by the mouse
var cam_zoom := 1.0
var _punch_cool := 0.0
var _whisper_t := 12.0
var _recent_whispers: Array = []
var _recent_generic: Array = []
var _look_idle := 9.0             # seconds since the mouse last moved the camera
var _face_turn := 0.0           # how far the player has turned the character in the creator
var cam_pos := Vector3.ZERO
var cam_look := Vector3.ZERO
var shake := 0.0
var pull := 1.0
var dragging := false
var dlg = null                # {name, lines, i, shown, voice, on_done, cool}
var target = null             # Vector2 or null
var target_npc = null
var target_follow = null        # somebody the target goes after as they move (Tía Paca for the inheritance, who waits for an errand), or null
var near_npc = null
var near_car = null
var near_tag = null             # a rival peña's graffiti within reach
var beacon: Node3D
var arrow: Node3D
var arrow_body: Node3D          # the arrow itself (the node above also carries the distance)
var arrow_mat: ShaderMaterial
var arrow_rim: StandardMaterial3D
var arrow_far: Label3D
var map_open := false
var _nitro_latch := false               # on a touch screen, the Turbo button tapped once: on till the nitro runs out (or tapped again)
var time := 0.0
var _route_t := 0.0
var _street_t := 0.0
var _start: Dictionary

var tirones = null              # the hitch log: tirones.gd
var limite                      # the edge of the map: limite.gd
var llamadas                    # the switchboard: who rings you, and when they try again (llamadas.gd)
var marcas                      # who has a mission for you: photo on the map, green arrow over the head (marcas.gd)
var pickups                     # 3D floating spinning glowing item pickups (pickups.gd)
var regalos
var inventario                  # Animal Crossing-style pocket inventory (inventario.gd)
var tomasa                      # Tomasa Malvora & los chinos del Arroyuelo shopkeeper (tomasa.gd)
var pili                        # La Pili, her bacaladitos and La Pescadera at the Merkocarry (pili.gd)
var luto                        # the old people in mourning going round the cemetery (luto.gd)
var fiesta                      # the night crowd of the Sala Cavernas KAE, at its door and inside (fiesta.gd)
var pecados                     # Camuñas: the Pecados y Danzantes in the clock's square, every morning (camunas_fiesta.gd); null in Madridejos
var eventos                     # the Events: special situations that change the game for a while (eventos.gd; the first, El Mercao': mercao.gd)
var arreglos                    # places restored with Puntos Cívicos before their doors: the old bullring (arreglos.gd)
var subir                       # a phone with room to spare is offered better graphics, once (subir_calidad.gd; off)
var siesta                      # a phone's first shadows, made behind a board (siesta.gd)
var actualiza                   # is there a newer version out? asked when the game is opened (actualiza.gd)
var anuncios                    # the Google Play version's ads, only when asked for, and its ad-free purchase (anuncios.gd)
var tiburcia
var marciano                    # Marciano, across from the café: the eighties and the ruta del bacalao (marciano.gd)
var sopiss_gente                # the people inside Seguros Sopiss, seen and heard through the glass (sopiss_gente.gd)
var azafran                     # the four saffron sellers at the real saffron shops' doors (azafran.gd)
var semaforos                   # the traffic lights of the crossroads: their cycle, and the town's cars stopping (semaforos.gd)
var tiendas_ropa                # the clothes and accessories shops: shut to you until Josefa's Vizum (tiendas_ropa.gd)
var koke                        # Koke el Kokas: his call after the Vizum, his fleet on the fairground, the taxi run (koke.gd)
var xandro                      # Xandro: street races from Talleres Xandro, unlocked after Koke (xandro.gd)
var eco                         # El Ecoletas, under the town hall's arches after Xandro's first race: the masks (eco.gd)
var plataforma                  # «La Estación No Se Cierra», Alberto's after El Ecoletas: the station's works (plataforma.gd)
var juani                       # Juani La Apariciones and the apparition of the cemetery, after the station (juani.gd)
var trapos
var universidad
var mazo
var sintrom
var archivo
var olivas
var autos
var coartadas
var rosco
var descansemos
var cierre
var epilogo
var recuerdos
var sobremesa
var petanca
var maximiliano
var careta                      # «Una careta pa'l Eusebio», after Juani: Maruja to Camuñas's Pecados, the stall of masks (careta.gd; pueblo.gd makes it in a town to travel to)
var dron                        # the drone, a key item from «El del dron» (Calle de Zaragoza): the camera flown free over the map (dron.gd)
var camara                      # the Juani's video camera, a key item: through your own eyes with «REC» (camara.gd)
var cacas                       # the dog muck he has you pick up afterwards (cacas.gd)
var apuestas                    # Julianito El Cuartos at the campo nuevo and his bets on the football, after Koke's call (apuestas.gd, futbol.gd)
var hipoteca
var asuntos
var nadie
var sencillo
var palmos                      # Por dos palmos (por_dos_palmos.gd)
var ultima
var tenis                       # Solterón and Futuro Divorciado playing tennis on a court of the campo nuevo (tenis.gd)
var escenas                     # little scenes with a camera of their own: fades, shots, a talk over them (escenas.gd)
var rescate                     # "Estoy atascado" on the pause menu: 112, the helicopter, the health centre (rescate.gd)
var maxi                        # Maxi, the clerk of the MaxiPrecio: its clothes at 20 € into your wardrobe (maxi.gd)
var lucia                       # Lucía Garra, the drugstore Garra's assistant on the Calle Real (lucia.gd)
var estanquera                  # La Estanquera of the Calle de la Palma, and her tobacco (estanquera.gd)
var manuela                     # Manuela Moreno, the clerk of the Pisacastaña: its shoes at 20 € (manuela.gd)
var fatima                      # Fátima Corsa, the optician of the Óptica Corsa: its glasses at 20 € (fatima.gd)
var dalia                       # Dalia (Calia, later), the optician of the Óptica Calia on the Teniente Infante (dalia.gd, Pretil's set)
var kiko                        # Kiko el Tatus, the tattooist of Tatuajes Veneno on the Teniente Infante (kiko.gd, Pretil's set)
var taquilla                    # the ticket seller at the bus station's window, a placeholder (taquilla.gd)
var javi                        # Javi of the Asador de pollos: his roast-chicken orders on Tuesdays and Sundays (javi.gd)
var trabajos                    # paid work, over and over: El de las faenas on the square, and Henry's orders (trabajos.gd)
var gasolina                    # the fuel tank and filling it at the pumps (gasolina.gd)
var autobuses                   # the restored bus station's buses, and its broken gumball machine until then (autobuses.gd)
var inaug                       # the places restored with P.C.: works sign, held button, their opening with the mayor (inauguracion.gd)
var perchos                     # Felipe El Perchos and the perchos of the station's park: the phase "perchos" (perchos.gd)
var fondo_casa                  # the house you inherit, a "de fondo" line: the tax debt, the cash machine, Edmundo Monedero (fondo_casa.gd)
var fumar                       # a pitillo: a time skip, looking at the sky (fumar.gd)
# Driving camera modes: 0 = third person, 1 = first person (driver POV), 2 = GTA cinematic
var car_cam := 0
var _fp_yaw := 0.0
var _fp_pitch := 0.0
## On foot through your own eyes (the user, 2 Dec 2026: «Se podría añadir primera persona como cambio de cámara en modo
## peatón también? ... para el que le guste, puede ser muy inmersiva»): the camera key (V, the pad's left on the cross,
## the phone's Cámara) swaps it with the camera behind you, and it is remembered (Settings "foot_cam"). The look is
## cam_yaw and _fp_pitch; your body is drawn only in its shadow (_fp_body). Talks, the riot, a fall or a faint, inside
## a place and the standby shots go back to seeing you (foot_fp()).
var foot_cam := 0
var _fp_drawn := false          # (this frame's camera was through your eyes)
var _fp_hidden := false         # (your body is drawn only in its shadow)
var _fp_eye_y := 0.0
## Through your own eyes there is no HUD and no arrow (the user, 2 Dec 2026: «Yo quitaría la interfaz en primera
## persona y no mostraría la flecha de dirección en post de la inmersión (no está pensado como modo de juego
## principal)»), and no standby shots: still for FP_HINT_SECS, a line at the foot breathes slowly, «Pulsa [botón] para
## salir del modo primera persona» («quiero que sea un modo que usen para andar de chill por el mapa»).
const FP_HINT_SECS := 5.0
var _fp_ui_off := false         # (the HUD put away for it)
var _fp_still := 0.0
var _fp_moving := false         # (this frame's walk: you were going somewhere)
## the sway of the walk through your own eyes (the user, 2 Dec 2026: «añadir un leve movimiento de cámara al moverse,
## como si estuvieses andando»): two dips a stride, the head a little from side to side and a touch of roll, more when
## running; it fades in and out as you start and stop
var _fp_step := 0.0             # the stride's phase (radians: a whole turn is two steps)
var _fp_sway := 0.0             # 0 standing .. 1 walking
var _cine_pos := Vector3.ZERO
var _cine_t := 0.0
var _cine_style := 0
var _cine_blocked_t := 0.0
var _cine_ready := false
# Stunt-jump air slow-motion + cinematic camera
var air_cine := false
var _air_cine_pos := Vector3.ZERO
var _air_land_t := 0.0
var _air_side := 1.0
var entradas                    # the green arrows into the small shops, and back out (entradas.gd)
var zonas                       # the gates to the zones off the map (the cemetery), on foot or car and all (zonas.gd)
var viaje                       # to another town and back: its gates on the road, the bus, the save that says where you are (viaje.gd)
var recress                     # "Un torneo en los Galaxy Recress", the Civismo line's second mission (recress.gd)
var rally
var ladrillazo                  # LADRILLAZO, the falling-bricks machine of the Recress (ladrillazo.gd): the phase "ladrillazo"
var canaston                    # CANASTÓN, the basketball machine of the Recress (canaston.gd): the phase "canaston"
var tokken                      # Tokken 9, the fighting game on the Recress's machines (tokken.gd): the phase "tokken" is its own
var ajedrez                     # (ajedrez) the mayor's chess mission and the game on the square's boards (ajedrez_humano.gd): the phase "ajedrez"
var inside_of = null            # which set you are inside when `indoors`: V.I.P. (vip) or the Recress (recress.sala)
## Smoothed between ticks only near you or the camera (30 Nov 2026, measured on the phone's renderer: the physics
## interpolation of every neighbour, each with its dozens of pieces, and every car took half a frame -- 46 fps with it,
## 87 without). Past these a neighbour moving 5 cm a tick, or a car, is not seen to step; the car you drive always is.
const SMOOTH_NPC := 30.0
const SMOOTH_CAR := 60.0
static func smooth(node: Node, on: bool) -> void:
	var mode := Node.PHYSICS_INTERPOLATION_MODE_INHERIT if on else Node.PHYSICS_INTERPOLATION_MODE_OFF
	if node.physics_interpolation_mode != mode:
		node.physics_interpolation_mode = mode
		if on:
			node.reset_physics_interpolation()      # (from where it is now, not a glide from where it was last smoothed)

var medidor                     # the meter in a corner (medidor.gd), made the first time the graphics are set
var npc_hide_d2 := 185.0 * 185.0 # neighbours past this (squared, from you or the camera) hidden and not moved: settings' "gente"
var npc_far_d2 := 55.0 * 55.0    # and past this moved a quarter as often
var probe_far_still := false    # (--perfil --motor: the far neighbours' steps worked out but not taken)
## (the optimisation pass of 3 Dec 2026) a neighbour far off or hidden is looked at only on the ticks it would be moved
## on anyway (one in four), not every tick to find out it is still far; false: as before, for the self-test to compare
var lean_npcs := true
## (Optimización, 11 Dec 2026, step 4) the tick's own savings: the player's push against the neighbours only for those
## near (_push_near); false, or --tick-entero: as before
var lean_tick := not OS.get_cmdline_user_args().has("--tick-entero")
var lean_push := lean_tick and not OS.get_cmdline_user_args().has("--tick-sin-push")         # (each on its own, for the self-test)
var lean_flores := lean_tick and not OS.get_cmdline_user_args().has("--tick-sin-flores")
var lean_vueltas := lean_tick and not OS.get_cmdline_user_args().has("--tick-sin-vueltas")
var lean_perros := lean_tick and not OS.get_cmdline_user_args().has("--tick-sin-perros")
var lean_pickups := lean_tick and not OS.get_cmdline_user_args().has("--tick-sin-pickups")
var _push_near: Array = []
var _push_t := 0
var _flower_near: Array = []
var _npc_every := PackedInt32Array()     # (lean_tick) the neighbours moved every tick, by their number in npcs
var _npc_quarter: Array = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]     # the far ones, by number % 4
var _npc_lists_t := 0
var _npc_hid16: Array = []               # (lean_vueltas) the hidden far ones, by number % 16: looked at one tick in 16
var _npc_was_at := Vector2.INF
var _npc_jump_t := 0
var _npc_lists_n := -1
func _npc_lists() -> void:
	_npc_lists_t = 8
	_npc_lists_n = npcs.size()
	var every := PackedInt32Array()
	var q0 := PackedInt32Array()                 # (packed arrays are values: filled here, then put in the list)
	var q1 := PackedInt32Array()
	var q2 := PackedInt32Array()
	var q3 := PackedInt32Array()
	var hid: Array = []                          # (the hidden ones, by number % 16: they only stand there; see _update_npcs)
	for h in range(16):
		hid.append([])
	for i in range(npcs.size()):
		var n: NpcS = npcs[i]
		if n.away:
			continue
		if not n.far_skip:
			every.append(i)
		elif not n.visible:
			(hid[i % 16] as Array).append(i)
		elif i % 4 == 0:
			q0.append(i)
		elif i % 4 == 1:
			q1.append(i)
		elif i % 4 == 2:
			q2.append(i)
		else:
			q3.append(i)
	_npc_every = every
	_npc_quarter = [q0, q1, q2, q3]
	_npc_hid16.clear()
	for h in range(16):
		_npc_hid16.append(PackedInt32Array(hid[h]))
var _flower_t := 0
var _flower_n := -1
## (the same pass) a neighbour's pieces merged into a mesh or two for each part that moves (chara.gd _merge_pieces);
## false: in pieces, as before, for the self-test to compare
var merge_npcs := true
var prof = null                 # for hunting hitches (selftest --tirones): {part: the most milliseconds it took in one tick since last asked}
var prof_sum = null             # for the meter (medidor.gd): {part: all its milliseconds since last asked}
var _prof_t := 0
var prof_sub = null             # (Optimización, 11 Dec 2026, step 4: the self-test's --tick-partes) {piece: its microseconds}
var _sub_t := 0
## (profiling) the time since the last _sub goes down against `piece`, inside a part of the tick ("" only starts the count)
func _sub(piece: String) -> void:
	if prof_sub == null:
		return
	var now := Time.get_ticks_usec()
	if piece != "":
		prof_sub[piece] = int(prof_sub.get(piece, 0)) + now - _sub_t
	_sub_t = now

## (profiling) the time since the last mark goes down against `part`
func _mark(part: String) -> void:
	if prof == null and prof_sum == null:
		return
	var now := Time.get_ticks_usec()
	var ms := (now - _prof_t) / 1000.0
	if prof != null:
		prof[part] = maxf(float(prof.get(part, 0.0)), ms)
	if prof_sum != null:
		prof_sum[part] = float(prof_sum.get(part, 0.0)) + ms
	_prof_t = now

var _booted := false            # everything is built and the game can run
var _warming := false           # the shaders are being made behind the loading screen (calentar.gd)
var _boot: CanvasLayer          # board, saved game or map while the town loads
var raya                        # (that game, while it is up)
## A long step of the loading (the people: _setup_places_and_actors) stops now and then for a frame so that the board
## answers (the user, 29 Nov 2026: more moments in the load to play in). Everything but the loading screen is paused
## for that frame: what the step has built so far does not run half made.
const BREATH_MS := 150
var _win_t := 0                 # (ms) the last frame the board had
var _win_max := 0               # (--timing: the longest the board waited, and in which step)
var _win_max_at := ""
var _win_step := ""
var _continuous_load := false
var _kept_modes: Array = []
var _original_pause := false
var _split_groups := OS.get_cmdline_user_args().has("--vecinos-tandas")
var _event_models := OS.get_cmdline_user_args().has("--vecinos-eventos") or preload("res://scripts/precarga_pc.gd").enabled
var _deferred_people := 0
var _next_fan := 0
var _yield_us := 0
var _yield_frames := 0
var _yield_max := 0
var _yield_at := ""
const GraphicsProbe = preload("res://scripts/carga_grafica.gd")
var _load_probe: GraphicsProbe
var _gfx_stats := OS.get_cmdline_user_args().has("--perfil-grafico")
var _first_car_pending := true

func _graphics_mark(section: String) -> void:
	if not _gfx_stats:
		return
	var counts := []
	for key in PIPELINES:
		counts.append(RenderingServer.get_rendering_info(key))
	print("graphics: %s %d ms, counts %s" % [section, Time.get_ticks_msec(), str(counts)])

# Avoid pausing and waking the entire, increasingly large tree twice per
# slice. Only the loading UI, sound and input keep ticking until the scene
# is complete. Restore the exact previous state even when a load is aborted.
func _hold_town() -> void:
	_original_pause = get_tree().paused
	for node in [Ambience, Sfx, Controls]:
		_kept_modes.append(node.process_mode)
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	_continuous_load = true
	get_tree().paused = true

func _release_town() -> void:
	if not _continuous_load:
		return
	_continuous_load = false
	get_tree().paused = _original_pause
	for i in _kept_modes.size():
		[Ambience, Sfx, Controls][i].process_mode = _kept_modes[i]
	_kept_modes.clear()

func _exit_tree() -> void:
	if OS.has_feature("movie"):   # A recording can unload the game before its driver quits.
		Ambience.stop_all()
		Sfx.stop_all()
	_actor_code.finish()
	_release_town()
	if not _booted and OS.get_name() in ["Windows", "Linux"]:
		preload("res://scripts/texturas.gd").finish_requests()
		RecressS.Sala.finish_requests()

func _board_frame() -> void:
	preload("res://scripts/letras.gd").arrange()     # (the signs' letters come in since the last one share their sheets, before they are drawn)
	if _load_probe != null:
		_load_probe.request()
	var before := Time.get_ticks_usec()
	await get_tree().process_frame
	var elapsed := Time.get_ticks_usec() - before
	if _load_probe != null:
		_load_probe.check_frame()
	if _gfx_stats and elapsed >= 350000:
		print("graphics: stall %d ms after %s" % [elapsed / 1000, _win_step])
	_yield_us += elapsed
	_yield_frames += 1
	if elapsed > _yield_max:
		_yield_max = elapsed
		_yield_at = _win_step
	_win_t = Time.get_ticks_msec()

## (--timing --respiros: what took longer than 100 ms between one breath and the next, and where it was, a frame of the
## board that took over 150 ms, and when the built squares were worked out -- MapData._built_check --; Optimización,
## 11 Dec 2026, step 3)
var _breath_log: bool = OS.get_cmdline_user_args().has("--respiros")
var _npc_in_tree: bool = OS.get_cmdline_user_args().has("--vecinos-en-arbol")
var _npc_count := 0
var _npc_us := 0
var _npc_model_us := 0
var _npc_max_us := 0
var _actor_stamp := 0
var _actor_count := 0
var _actor_npc_us := 0

func _actor_mark(section := "") -> void:
	if not _breath_log:
		return
	var now := Time.get_ticks_usec()
	if section != "":
		print("actors: %s %d ms, %d npcs in %d ms" % [
			section, (now - _actor_stamp) / 1000, _npc_count - _actor_count, (_npc_us - _actor_npc_us) / 1000])
	_actor_stamp = now
	_actor_count = _npc_count
	_actor_npc_us = _npc_us
var _breath_us := 0
var _breath_built := 0
var _breath_gen := 0
var _breath_sum := {}           # (--respiros: line -> µs of work up to a breath there)
var _breath_step := ""
var _breath_n := 0
## (T0 of guion/plan_zonas.md, 13 Dec 2026, tried and taken out: drawing the board's frame between two places only
## every BREATH_MS saved under 1 s of a 54 s load on the Realme and 0.4 s on the PC -- the frames were not the cost.)
func _boot_breath(part := 0.0) -> void:
	if part > 0.0:
		_boot_part(part)
	if _breath_log:
		var now := Time.get_ticks_usec()
		var st: Array = get_stack()
		if _breath_step != _win_step:
			_breath_step = _win_step
			_breath_n = 0
		_breath_n += 1                           # (a phone's export has no stack: the step and the breath's number in it, the same on both)
		var at: String = "%s#%d%s" % [_win_step, _breath_n, (" " + String(st[1]["source"]).get_file() + ":" + str(int(st[1]["line"]))) if st.size() > 1 else ""]
		if _breath_us > 0 and now - _breath_us > 100000:
			print("boot gap: %5d ms up to %s" % [(now - _breath_us) / 1000, at])
		if _breath_us > 0:                       # (and all of it, line by line: what «actors» is made of; Optimización, Z0, 13 Dec 2026)
			_breath_sum[at] = int(_breath_sum.get(at, 0)) + (now - _breath_us)
		if MapData.built_runs != _breath_built:
			_breath_built = MapData.built_runs
			print("boot: the built squares begun (time %d): %.0f ms on this thread, up to %s" % [MapData.built_runs, MapData.built_ms, at])
		if MapData.built_gen != _breath_gen:
			_breath_gen = MapData.built_gen
			print("boot: the built squares ready (%d): %.0f ms going over the faces, %d meshes left for the end, up to %s" % [MapData.built_gen, MapData.built_work_ms, MapData.built_left, at])
		_breath_us = now
	if _boot == null or Time.get_ticks_msec() - _win_t < BREATH_MS:
		return
	_prime_house_views()
	MapData.built_step()                         # (a few of the built squares' meshes gone over each time: MapData, step 3)
	var frame_us := Time.get_ticks_usec()
	_boot_gap()
	if _continuous_load:
		await _board_frame()
		if _breath_log:
			_breath_us = Time.get_ticks_usec()
		return
	var keep: Array = []                         # (the music, the sounds and the pad's reading go on through that frame:
	for n in [Ambience, Sfx, Controls]:          # no stutter in what plays over the load, no pad step lost)
		keep.append(n.process_mode)
		n.process_mode = Node.PROCESS_MODE_ALWAYS
	var was := get_tree().paused
	get_tree().paused = true
	await _board_frame()
	get_tree().paused = was
	for k in 3:
		[Ambience, Sfx, Controls][k].process_mode = keep[k]
	_win_t = Time.get_ticks_msec()
	if _breath_log:
		var now2 := Time.get_ticks_usec()
		if now2 - frame_us > 150000:
			print("boot frame: %5d ms" % ((now2 - frame_us) / 1000))
		_breath_us = now2

func _boot_gap() -> void:
	var gap: int = Time.get_ticks_msec() - _win_t
	if _win_t > 0 and gap > _win_max:
		_win_max = gap
		_win_max_at = _win_step
var _boot_menu                  # Language selection and updates before loading the town.
var _boot_continue := false

# Only the street and the save book use weighted progress. The coach map
# consumes raw step numbers and already has its own travel-time curve.
var _boot_bar: ProgressBar
var _step_start := 0.0
var _step_end := 0.0

func _boot_part(fraction: float) -> void:
	if _boot_bar != null:
		_boot_bar.value = maxf(_boot_bar.value, lerpf(_step_start, _step_end, clampf(fraction, 0.0, 1.0)))

func _boot_range(end: float, stage: String) -> void:
	if _boot_bar == null:
		return
	_step_start = _boot_bar.value
	_step_end = end
	if _gfx_stats and stage in ["houses", "actors", "props", "graphics", "warm", "settle", "ready"]:
		print("progress: %s %.2f -> %.2f at %d ms" % [stage, _step_start, end, Time.get_ticks_msec()])

## Building the town takes a good many seconds. It is done a piece at a time with a frame drawn between pieces, so
## that the board answers while the town is being put together.
func _ready() -> void:
	# Test-only override. Never read or persist a scale in a player's save.
	if OS.get_cmdline_user_args().has("--selftest"):
		for rate in [30, 10, 6, 3, 1]:
			if OS.get_cmdline_user_args().has("--escala=" + str(rate)):
				day_seconds = 86400.0 / rate
				print("ESCALA 1:", rate, " dia_s=", day_seconds)
				break
	var timing: bool = OS.get_cmdline_user_args().has("--timing")
	if Settings.installer_boot:
		get_tree().auto_accept_quit = false
	var t_all := Time.get_ticks_msec()
	var warmed: int = preload("res://scripts/texturas.gd").warm()      # (the photographs the last start needed, read on the other cores meanwhile)
	if timing:
		print("boot: %d textures asked for ahead" % warmed)
	# A save in another town keeps the open book across the change of scene.
	_boot = get_tree().root.get_node_or_null(BookS.BOOK_LAYER)
	var book = null
	if _boot != null:
		book = _boot.get_child(0)
	else:
		_boot = CanvasLayer.new()
		_boot.layer = 60
		add_child(_boot)
	_boot.process_mode = Node.PROCESS_MODE_ALWAYS
	var bar := ProgressBar.new()                 # also read by the trip's map
	bar.step = 0.0
	bar.visible = false
	_boot.add_child(bar)
	var wall = null
	if book == null and not ViajeMapaS.hay():
		wall = preload("res://scripts/carga_pared.gd").new()
		_boot.add_child(wall)
		if Settings.installer_boot:
			wall.title(Loc.t("install_prepare"))
	var version := Label.new()
	version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version.position = Vector2(-220, -40)
	version.size = Vector2(200, 24)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version.add_theme_font_size_override("font_size", 16)
	version.add_theme_color_override("font_color", MenuS.LIME)
	version.text = "v" + String(ProjectSettings.get_setting("application/config/version", "?"))
	_boot.add_child(version)
	await get_tree().process_frame
	await get_tree().process_frame
	var testing := OS.get_cmdline_user_args().has("--selftest")
	var is_trailer := OS.get_cmdline_user_args().has("--trailer") or has_node("TrailerDirector")
	actualiza = ActualizaS.new()
	add_child(actualiza)
	actualiza.setup(self)
	subir = SubirCalidadS.new()
	subir.setup(self)
	siesta = SiestaS.new()
	add_child(siesta)
	siesta.setup(self)
	anuncios = AnunciosS.new()                 # (nothing at all but in the Google Play package: anuncios.gd)
	add_child(anuncios)
	anuncios.setup(self)
	anuncios.honor_unlocked.connect(_honor_wardrobe)
	# A new install: its language first, on a screen of its own, before anything else is said (the user, 1 Dec 2026:
	# "antes de siquiera detectar la nueva versión, ver si es una instalación nueva y pedir seleccionar idioma")
	if Settings.fresh and not is_trailer and not preparing:
		var picking := Time.get_ticks_msec()
		if wall != null:
			wall.sheet.hide()   # keep the wall, leave the heading and brush stroke to the picker
		await _pick_language(wall != null)
		if wall != null:
			wall.sheet.show()
		if timing:
			print("boot: language %d ms" % (Time.get_ticks_msec() - picking))
	if not testing and not is_trailer and not preparing and not MapData.viaje.has("from"):
		wall.title(Loc.t("upd_checking"))
		await get_tree().process_frame
		actualiza.check()
		var t_chk := Time.get_ticks_msec()
		while actualiza.state == "asking" and Time.get_ticks_msec() - t_chk < int(ActualizaS.BOOT_WAIT * 1000.0):
			await get_tree().process_frame
		if timing:
			print("boot: update check %d ms" % (Time.get_ticks_msec() - t_chk))
		if actualiza.available():
			wall.sheet.hide()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_mount_boot_menu(true)
			actualiza.offered = true
			_boot_continue = false
			_boot_menu.open("update")
			if Touch.on:
				Touch._context_tick()
			while not _boot_continue:
				await get_tree().process_frame
			_boot_menu.queue_free()
			_boot_menu = null
			if Touch.on:
				Touch._context_tick()
	var chores: Array = []
	var chore_i := 0
	var chore_t := Time.get_ticks_msec()
	if book != null:
		bar.value_changed.connect(book.set_progress)
	elif wall != null:
		wall.queue_free()
		raya = RayaS.new()
		_boot.add_child(raya)
		if Settings.installer_boot:
			raya.title(Loc.t("install_prepare"))
		_boot.move_child(version, -1)
		bar.value_changed.connect(raya.paint_street)
		chores = Loc.t("loading_chores")
		chores.shuffle()
		raya.status(chores[0])
	Settings.boot_mark(true, CalentarS.key() if Settings.android_boot != null else "")
	if Settings.android_boot != null:
		version.text += Settings.android_boot.badge()
	# Bind each callable once. Rebuilding the whole list for each step (and
	# every slice of the houses) also kept recreating the place-cache wrappers.
	var town_world := WorldS.new()
	var steps_todo: Array = [["sky", _setup_sky], ["world", func():
		world = town_world
		add_child(world)]]
	steps_todo.append_array(town_world.build_steps())
	steps_todo.append_array([["actors", _setup_places_and_actors], ["markers", _setup_markers], ["props", func():
		checkpoint = _start
		props = _actor_code.scripts().PropsS.new()
		add_child(props)
		await props.setup(self, world)
		if world.avenida_terradas!=null:
			world.avenida_terradas.register(self)
		if world.senales_urbanas!=null:
			world.senales_urbanas.register(self)
		for gar in garages:
			props.add_garage(gar)], ["lights", _setup_lights], ["the rest", _boot_rest], ["traffic cars", func(): traffic.prewarm()]])
	var warming_needed: bool = not siesta.skip_previews() and CalentarS.needed()
	var names := steps_todo.map(func(st): return st[0])
	var weights: Dictionary = ViajeMapaS.SECS.get(MapData.town, {})
	var total := 0.0
	var completed := 0.0
	if not ViajeMapaS.sigue(bar, names):
		_boot_bar = bar
		if Settings.testing_boot:
			load("res://scripts/prueba_android_carga.gd").watch_progress(self, bar)
		for stage in names:
			total += float(weights.get(stage, ViajeMapaS.SECS_STEP))
	var build_end := 72.0 if warming_needed else 87.0
	# Nothing of the town is drawn while it is being built (the user's phone, 16 Nov 2026: 0.0.11 died on the loading
	# screen). The black loading screen hid it, but every frame the graphics card was still sent the whole town as far
	# as it had got, every piece at its fullest -- small pieces are only kept from far away once it is all up (thin,
	# below) -- and with the streets added since 0.0.10 one such frame took a phone's graphics card so long that its
	# driver gave it up ("Vulkan device was lost") and the game with it. The 3D comes back on once everything is built.
	preload("res://scripts/letras.gd").start(self)
	get_viewport().disable_3d = true
	_graphics_mark("start")
	if OS.get_cmdline_user_args().has("--compilar-carga") and not preparing and DisplayServer.get_name() != "headless" and MapData.town == "" and not MapData.viaje.has("from") and RenderingServer.get_current_rendering_method() == "mobile":
		_load_probe = GraphicsProbe.new()
		_load_probe.start(self)
	if OS.get_cmdline_user_args().has("--montaje-pausado") and MapData.town == "" and not MapData.viaje.has("from"):
		_hold_town()
	var done_n := 0
	var show_chores := true
	for st in steps_todo:
		var t0 := Time.get_ticks_msec()
		_win_step = st[0]
		if _boot_bar != null:
			completed += float(weights.get(_win_step, ViajeMapaS.SECS_STEP))
			_boot_range(build_end * completed / total, _win_step)
		if _win_step == "houses":
			Settings.boot_stage("houses")
		elif _win_step == "trees":
			Settings.boot_stage("sites")
		elif _win_step == "details":
			Settings.boot_stage("details")
		elif _win_step == "traffic cars":
			Settings.boot_stage("traffic")
		elif _win_step == "actors":
			Settings.boot_stage("actors")
			show_chores = false
			_boot_status(Loc.t("loading_actors"))
		elif _win_step == "props":
			Settings.boot_stage("props")
			_boot_status(Loc.t("loading_props"))
		while (await st[1].call()) == true:      # (a step done a slice at a time -- the houses -- says true until it is done:
			if _win_step == "houses":
				_boot_part(float(world._house_i) / maxi(1, MapData.houses.size()))
			elif _win_step == "dry plants" and _boot_bar != null:
				# A cache miss can take as long as building all the houses.
				# Reweight only the work still ahead, never rewind the street.
				if world.matojos._ci == 0:
					var extra := 8.0
					completed += extra
					total += extra
					_boot_range(build_end * completed / total, "dry plants")
				_boot_part(float(world.matojos._ci) / maxi(1, world.matojos._cells.size()))
			_boot_gap()
			await _board_frame()
		# Both script groups can load after the synchronous cache wrappers
		# and before any landmark needs additional scripts.
		if _win_step == "bodies":
			_actor_code.begin()
		done_n += 1
		if _boot_bar == null:
			bar.value = 100.0 * done_n / steps_todo.size()
		else:
			_boot_part(1.0)
		if raya != null and show_chores and Time.get_ticks_msec() - chore_t > 2400:
			chore_t = Time.get_ticks_msec()
			chore_i = (chore_i + 1) % chores.size()
			raya.status(chores[chore_i])
		if done_n == 6 and OS.get_cmdline_user_args().has("--foto-carga"):     # (a picture of it, for whoever is checking)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://shots/carga.png")
		if timing:                                   # (with what memory it holds by then: a phone runs out where a PC does not)
			print("boot: %-14s %5d ms   memory %5.0f MB   video %5.0f MB%s   tex %.0f buf %.0f" % [st[0], Time.get_ticks_msec() - t0,
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
				proc_mem(), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0])
		_boot_gap()
		await _board_frame()
		if _gfx_stats and (done_n % 24 == 0 or _win_step in ["sky", "houses", "bounds", "actors", "traffic cars"]):
			_graphics_mark("part_%d" % done_n)
	if _load_probe != null:
		_load_probe.finish()
	_release_town()
	Settings.boot_stage("floor")
	# Snapshot the complete set of floor roots once. During actor setup
	# shops and other street sets are still being attached. Starting the
	# scan there could force a second full pass in a wheel or foot query.
	if _late_floor and zonas != null:
		MapData.built_roots = [world, zonas]
		MapData.built_title()
	if timing:
		print("boot: board waits %d frames, %.2f ms total, %.2f ms peak after %s" % [
			_yield_frames, _yield_us / 1000.0, _yield_max / 1000.0, _yield_at])
		print("boot: all of it     %5d ms" % (Time.get_ticks_msec() - t_all))
		print("boot: the longest wait for the board %d ms (in %s)" % [_win_max, _win_max_at])
		if _breath_log:
			print("actors: hidden models %d" % _deferred_people)
			print("actors: total %d npcs in %d ms, model %d ms, slowest %d ms" % [
				_npc_count, _npc_us / 1000, _npc_model_us / 1000, _npc_max_us / 1000])
		if _breath_log and not _breath_sum.is_empty():
			var ks: Array = _breath_sum.keys()
			ks.sort_custom(func(a, b): return _breath_sum[a] > _breath_sum[b])
			var parts: Array = []
			for k in ks:
				if _breath_sum[k] >= 40000:
					parts.append("%s %d" % [k, _breath_sum[k] / 1000])
			print("boot: the work up to each breath, ms: " + ", ".join(parts))
		if OS.get_cmdline_user_args().has("--mundo-huella"):
			world.write_fingerprints(self)
		var obra = load("res://scripts/obra.gd")
		print("boot: the places built by hand gave the physics %d solids in %d ms" % [obra.n_solids, obra.t_solids / 1000])
	# The export tool has already captured both portraits and the room
	# bounds. The build machine's graphics driver cache is never shipped.
	# A real installation still runs the entire GPU warm-up on its own GPU.
	if preparing and OS.has_feature("editor") and OS.get_cmdline_user_args().has("--solo-horneado-pc") and OS.get_cmdline_user_args().has("--hornear-suelo"):
		_boot_done()
		return
	Settings.boot_stage("graphics")
	_boot_range(build_end + 2.0, "graphics")
	_boot_status(Loc.t("loading_warm" if warming_needed else "loading_view"))
	# Present the message before the first 3D frame, which can block the main thread.
	if raya != null and DisplayServer.get_name() != "headless":
		await _board_frame()
	var thinned := 0 if OS.get_cmdline_user_args().has("--todo") else Parts.thin(self)      # (--todo: everything drawn from any distance, as it was, to compare)
	if timing:
		print("boot: %d small pieces will not be drawn from far away" % thinned)
	# Apply the player's graphics settings (on phones: Low — no MSAA/SSAO/Glow, 60 m shadows, occluders, scaled 3D,
	# shorter draw distance) BEFORE turning 3D back on, whether CalentarS runs or not. Otherwise, from the 2nd launch
	# onwards, CalentarS is skipped and _settle_pipelines() draws the whole town with desktop defaults (4x MSAA, SSAO,
	# Glow, 140 m 4-split shadows, native resolution, no occluders), crashing Android GPUs at 100 % loading.
	_warming = true
	apply_graphics()
	cam_pos = Vector3(_start["p"].x, 60, _start["p"].y + 80)
	cam.global_position = cam_pos
	cam.look_at(MapData.at(_start["p"], 1.0), Vector3.UP)
	if props != null and props.has_method("follow_sectors"):
		props.follow_sectors()
	if world.sitios_visuales != null or (world.lotes != null and world.lotes.districts != null):
		cam.reset_physics_interpolation()
		_house_views()
	if world.lotes != null and world.lotes.districts != null:
		world.lotes.districts.report()
		# Desktop experiment. Keep more already-visited cells for a rapid
		# U-turn, without requesting additional cells during startup.
		var districts = world.lotes.districts
		if districts._visual and districts.reuse_bytes > 0 and OS.get_name() in ["Windows", "Linux"] and OS.get_cmdline_user_args().has("--reserva-amplia"):
			districts.reuse_bytes = 152 * 1024 * 1024
	if world.sitios_visuales != null and OS.get_cmdline_user_args().has("--timing"):
		world.sitios_visuales.report()
	_graphics_mark("enable")
	_boot_part(1.0)
	Settings.boot_stage("enable")
	get_viewport().disable_3d = false
	if warming_needed:                          # the first time on this graphics card: its shaders made now, not while playing
		_boot_range(96.0, "warm")
		var t_warm := Time.get_ticks_msec()
		var warm = CalentarS.new()
		add_child(warm)
		await warm.run(self, _boot_part)
		_graphics_mark("museum_done")
		warm.queue_free()
		_boot_part(1.0)
		if timing:
			print("boot: shaders made  %5d ms" % (Time.get_ticks_msec() - t_warm))
	if DisplayServer.get_name() != "headless" and not siesta.skip_previews():
		await _ensaya_lluvia()
	_warming = false
	if (not Settings.testing or Settings.testing_boot) and DisplayServer.get_name() != "headless":
		Settings.boot_stage("settle")
		_boot_range(99.5, "settle")
		await _settle_pipelines(warming_needed or Settings.skip_tour())
	if MapData.viaje.has("from"):
		# Pipelines need a live 3D viewport. Only after settling, the opaque board covers the town.
		var vp := get_viewport()
		var was_disabled := vp.disable_3d
		var since := Time.get_ticks_msec()
		if MapData.built_holding and not OS.get_cmdline_user_args().has("--viaje-3d"):
			vp.disable_3d = true
		while MapData.built_holding:
			MapData.built_step(VIAJE_BUILT_MS)
			await get_tree().process_frame
		vp.disable_3d = was_disabled
		await get_tree().process_frame           # draw once under the board, consume taps before play
		if timing:
			print("boot: arrival ground wait %d ms, 3D restored %s" % [Time.get_ticks_msec() - since, str(not vp.disable_3d)])
	_boot_range(100.0, "ready")
	_boot_part(1.0)
	Settings.boot_stage("title")
	_boot_bar = null
	if petanca != null: # Only Madridejos has the day centre.
		petanca.setup_panel()
	if maximiliano!=null:
		maximiliano.setup_panel()
	if entradas != null:
		entradas.start_figure_lights()
	_booted = true
	_boot.queue_free()
	_boot = null
	raya = null
	_boot_done()

func _boot_status(line: String) -> void:
	if raya != null:
		raya.status(line)

## Since Godot 4.4 the graphics card's pipelines for what is in the scene are made in the background as it comes in, and
## the town comes in all at once at the end of the loading. Waited for here, behind the loading screen, until no more
## are being made (a second without one on a cold start, half a minute at most): the user, 17 Nov 2026, "la primera vez después de una
## instalación va a tirones, las siguientes veces va algo mejor" -- they were being made in the first minutes of play.
## The next times they come out of the disk cache, and this is over in a second or two.
const PIPELINES := [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]
static func pipelines_made() -> int:
	var n := 0
	for k in PIPELINES:
		n += RenderingServer.get_rendering_info(k)
	return n

func _settle_pipelines(cold: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var frame_start := t0
	var frames := 0
	var worst := 0
	var first := 0
	_graphics_mark("settle")
	var last := -1
	var since := Time.get_ticks_msec()
	# On a cached start require several consecutive quiet frames. Keep the
	# full grace period after an upgrade and when switching towns.
	var quiet_ms := 1000 if cold or MapData.viaje.has("from") else 350
	var quiet_frames := 0
	while Time.get_ticks_msec() - t0 < 30000:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		frames += 1
		worst = maxi(worst, now - frame_start)
		if frames == 1:
			first = now - frame_start
			Settings.boot_stage("first")
			_graphics_mark("first")
		frame_start = now
		var n := pipelines_made()
		if n != last:
			last = n
			since = now
			quiet_frames = 0
		else:
			quiet_frames += 1
		var stable := minf(float(now - since) / quiet_ms, quiet_frames / 6.0)
		_boot_part(0.55 + 0.45 * minf(stable, 1.0))
		if stable >= 1.0:
			break
	if OS.get_cmdline_user_args().has("--timing"):
		print("boot: pipelines     %5d ms (%d made by then)" % [Time.get_ticks_msec() - t0, last])
		if _gfx_stats:
			print("graphics: settle %d frames, first %d ms, peak %d ms" % [frames, first, worst])
			_graphics_mark("ready")

var luces_corte: Node = null
var siluetas: Node = null

const SKY_GROUND := Color(0.55, 0.47, 0.33)

## The graphics options (settings.gd), put into effect: called when the game is up and each time one of them changes.
func apply_graphics() -> void:
	if not _booted and not _warming:
		return
	var d: Dictionary = Settings.data
	if medidor == null and hud != null:          # (the meter in a corner, Avanzados → Medidor: medidor.gd)
		medidor = preload("res://scripts/medidor.gd").new()
		medidor.G = self
		add_child(medidor)
	if luces_corte == null:                      # (the places' lights cut off beyond a distance from the camera: luces_corte.gd)
		luces_corte = preload("res://scripts/luces_corte.gd").new()
		add_child(luces_corte)
	var few: bool = int(d.get("gente", 1)) == 0  # (Muy baja: the neighbours a long way off hidden and moved in jumps sooner)
	npc_hide_d2 = (120.0 if few else 185.0) ** 2
	npc_far_d2 = (35.0 if few else 55.0) ** 2
	if Settings.lean():                          # (Matritellus Lite, a phone's Muy baja: hidden inside its fog, and in jumps sooner still)
		npc_hide_d2 = 100.0 ** 2
		npc_far_d2 = 30.0 ** 2
	var vp := get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][int(d["aa"])]
	var resolution := 1.0
	# full screen: the resolution chosen is what the 3D is drawn at (a phone is always full screen, whatever "window"
	# says: windowed, the 3D went at the screen's own 2800 px and High lost a phone's graphics card, 1 Dec 2026)
	if (int(d["window"]) != 0 or Settings.gamescope() or OS.has_feature("mobile")) and not Settings.testing:
		var tall := maxf(1.0, float(DisplayServer.screen_get_size().y))
		resolution = minf(1.0, float((Settings.RESOLUTIONS[int(d["res"])] as Vector2i).y) / tall)
	var ups: int = mini(int(d["upscale"]), Settings.upscalers() - 1)       # (a phone: bilinear alone)
	var dyn: bool = bool(d["dynres"])
	var scale: float = resolution * Settings.SCALES[int(d["scale"])] / 100.0
	_min_scale = resolution * Settings.MIN_SHARPNESS
	if Settings.lite:
		scale = minf(1.0, Settings.LEAN_TALL / maxf(1.0, float(get_window().size.y)))
		_min_scale = 0.25
	elif Settings.lean():
		# Keep at least the old 540-line target on a 720p phone profile, even under load.
		_min_scale = maxf(_min_scale, minf(resolution, Settings.LEAN_TALL / maxf(1.0, float(get_window().size.y))))
	else:
		# Preserve the existing high-DPI safety floor for desktop and non-lean profiles.
		_min_scale = maxf(_min_scale, 0.5)
	_base_scale = maxf(scale, _min_scale)
	_dyn_k = clampf(_dyn_k, _min_scale / _base_scale, 1.0) if dyn else 1.0
	vp.scaling_3d_mode = [Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_FSR, Viewport.SCALING_3D_MODE_FSR2][ups] \
		if (_base_scale < 0.99 or dyn or ups == 2) else Viewport.SCALING_3D_MODE_BILINEAR       # (FSR 2 also smooths the edges at full size)
	vp.scaling_3d_scale = _base_scale * _dyn_k
	vp.mesh_lod_threshold = 2.5 if bool(d["lod"]) else 0.0      # (0: every mesh at its fullest, however far)
	vp.use_occlusion_culling = bool(d["occlusion"])
	if bool(d["occlusion"]):
		_make_occluders()
	vp.texture_mipmap_bias = [1.5, 0.5, 0.0][int(d["textures"])]
	env.ssao_enabled = bool(d["ssao"]) and RenderingServer.get_current_rendering_method() != "mobile"
	env.glow_enabled = bool(d["glow"])
	env.adjustment_brightness = Settings.BRIGHT[clampi(int(d.get("bright", 6)), 0, Settings.BRIGHT.size() - 1)]      # (the screen's own: settings.gd)
	var sh := int(d["shadows"])
	if siesta != null and siesta.holds():        # (a phone's first shadows wait for their board: siesta.gd)
		sh = 0
	sun.shadow_enabled = sh > 0
	if sh > 0:
		sun.directional_shadow_max_distance = [0.0, 60.0, 100.0, 140.0][sh]
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if sh == 1 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		if sh == 1 and OS.has_feature("mobile"):    # (a phone at Low: one split, 40 m -- the town drawn once more for the
			sun.directional_shadow_max_distance = 40.0       # shadows, not twice to 60 m: they were a third of its frame; 1 Dec 2026)
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][sh], true)
	cam.fov = float(d["fov"])
	var draw: float = Settings.DRAW[int(d["draw"])]
	var near_only: bool = draw > 0.0 and draw < 1.0
	cam.far = 900.0 if near_only else 1600.0
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL           # (put back after the Lite's depth fog)
	env.fog_density = 0.0009 if near_only else 0.0003          # (the haze hides where the town stops being drawn)
	env.fog_sky_affect = 0.12
	var techo: bool = draw > 0.0 and draw <= 1.0 and OS.has_feature("mobile")
	if OS.get_cmdline_user_args().has("--techo-300"):           # (the same on a PC, for pictures)
		techo = true
	if OS.get_cmdline_user_args().has("--techo-900"):
		techo = false
	if sierras != null:
		sierras.visible = not bool(d.get("silent", false))
	if bool(d.get("silent", false)):         # "Modo Silent Hill" (the user, 15 November 2026): for the humblest machines,
		draw = 0.3                           # next to nothing drawn beyond a street or two, and a thick fog all round
		cam.far = 170.0                      # to hide where it stops
		env.fog_density = 0.022
		env.fog_sky_affect = 1.0
	elif Settings.lean():                        # Matritellus Lite, a phone's Muy baja (settings.gd lean): the town drawn to 175 m, a fog from
		cam.far = 175.0                          # 90 m that is whole at 170 (the hills stay, behind it all)
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_depth_begin = 90.0
		env.fog_depth_end = 170.0
		env.fog_depth_curve = 1.0
		env.fog_density = 1.0
		env.fog_sky_affect = 0.12                # (the sky, its clouds and the hills over it: sky.gd set_near, the user, 23 Dec 2026)
	elif techo:                                  # a phone's Baja and Media (the user, 11 Dec 2026, "300 m"): the town drawn
		cam.far = 300.0                          # to 300 m, a fog from 160 m that is whole at 290 (the hills stay, behind it
		env.fog_mode = Environment.FOG_MODE_DEPTH    # all): driving 27 -> 37 fps at Baja, 19 -> 31 at Media (RMX5051)
		env.fog_depth_begin = 160.0
		env.fog_depth_end = 290.0
		env.fog_depth_curve = 1.0
		env.fog_density = 1.0
		env.fog_sky_affect = 0.12                # (0.5 until 23 Dec 2026: half the sky under the fog)
	if (techo or siluetas != null) and MapData.town == "":      # (the water tower and the bull still seen from afar under it: siluetas.gd; Madridejos's)
		if siluetas == null:
			siluetas = preload("res://scripts/siluetas.gd").new()
			add_child(siluetas)
		siluetas.set_on(self, techo and not Settings.lean() and not bool(d.get("silent", false)))
	var fx: float = [0.0, 0.4, 1.0][int(d["fx"])]
	var near_k: float = Parts.LOD_NEAR if bool(d["lod"]) else 1.0
	if draw != Parts.draw or fx != Parts.fx or near_k != Parts.detail:
		Parts.draw = draw
		Parts.fx = fx
		Parts.detail = near_k
		Parts.retune(self)
		for n in npcs:
			n.fade_cap = -1.0                    # (their fading far off put back on by the next tick: chara.gd fade_far)
	if traffic != null:
		traffic.max_cars = TrafficS.MAX_CARS if int(d["traffic"]) == 1 else 6      # (light: 6; it was 8 of 14 until 17 Nov 2026)
	# the screen filter (filtros.gd): the 90s console draws the 3D small, LINES rows, with no smoothing of edges
	var fm := clampi(int(d.get("filtro", 0)), 0, 3)
	d["filtro"] = fm
	if filtros == null:
		filtros = FiltrosS.new()
		filtros.G = self
		add_child(filtros)
	filtros.set_mode(fm)
	if FiltrosS.small(fm):
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = clampf(FiltrosS.LINES / maxf(1.0, float(get_window().size.y)), 0.25, 1.0)
		env.fog_density = maxf(env.fog_density, 0.0016)          # (a little closer, as then)
	# the light (luz.gd, the user, 1 Dec 2026): 0 as it always was, 1 more depth for every machine, 2 sun rays and warmer
	# lamps (Media and up; a phone 1 at most). The self-test keeps 0, the pictures it is compared with, unless --luz=N.
	if luz_fx != null:
		var lv: int = clampi(int(d.get("luz", 2)), 0, 2)
		if Settings.testing:
			lv = 0
			for arg in OS.get_cmdline_user_args():
				if arg.begins_with("--luz="):
					lv = clampi(int(arg.substr(6)), 0, 2)
		if OS.has_feature("mobile"):
			lv = mini(lv, 1)
		luz_fx.fog_base = env.fog_density
		luz_fx.silent = bool(d.get("silent", false)) or Settings.lean() or (techo and not bool(d.get("silent", false)))      # (Lite: its depth fog kept as it is, as the Silent Hill's)
		luz_fx._was_on = true                     # (the fog and the glow set afresh either way)
		luz_fx.set_level(lv)
		sky_fx.set_near((Settings.lean() or techo) and not bool(d.get("silent", false)))
		_apply_sky()
	if coop_local != null and coop_local.active:
		coop_local.sync_viewport_settings()

## Dynamic resolution (the user, 14 November 2026): once a second, if the frames are falling short of what they
## should be (the cap, or the screen's own rate with vsync, or 60), the 3D is drawn a step smaller; with room to
## spare it goes back up, never past the scale chosen. FSR (or bilinear, if that is what was chosen) brings it up.
var _base_scale := 1.0
var _min_scale := 1.0
var _dyn_k := 1.0                    # how much of the chosen scale is being drawn now
var _dyn_next := 0
var filtros                          # the screen filter (filtros.gd), made by apply_graphics
func _dynres() -> void:
	if not bool(Settings.data["dynres"]) or Settings.testing or FiltrosS.small(int(Settings.data.get("filtro", 0))):
		return
	var now := Time.get_ticks_msec()
	if now < _dyn_next:
		return
	_dyn_next = now + 1000
	var cap: int = Settings.FPS_CAPS[int(Settings.data["fps"])]
	var want: float = float(cap) if cap > 0 else (DisplayServer.screen_get_refresh_rate() if bool(Settings.data["vsync"]) else 60.0)
	want = clampf(want if want > 0.0 else 60.0, 30.0, 144.0)
	var fps := Engine.get_frames_per_second()
	var was := _dyn_k
	if fps < want * 0.9:
		_dyn_k = maxf(maxf(0.6, _min_scale / _base_scale), _dyn_k - 0.08)
	elif fps >= want * 0.98:
		_dyn_k = minf(1.0, _dyn_k + 0.04)
	if _dyn_k != was:
		get_viewport().scaling_3d_scale = _base_scale * _dyn_k
		if coop_local != null and coop_local.active:
			coop_local.sync_viewport_settings()

## Occlusion culling (the user, 14 November 2026): the town's walls, each a little inside itself, stand in for what
## hides what -- whatever is behind a row of houses (people, cars, trees, the houses' own pieces) is not drawn.
## Made once, the first time it is switched on.
var occluders: OccluderInstance3D
func _make_occluders() -> void:
	if occluders != null:
		return
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	for style in range(MapData.walls.size()):
		var w: Array = MapData.walls[style]
		var wy: Array = MapData.wall_y[style] if style < MapData.wall_y.size() else []
		for i in range(w.size() / 7):
			var o := i * 7
			var a := Vector2(w[o], w[o + 1])
			var b := Vector2(w[o + 2], w[o + 3])
			var h: float = w[o + 4]
			var length := a.distance_to(b)
			if length < 2.5 or h < 2.8:
				continue                             # (a stub, or a wall too low to hide much)
			var along := (b - a) / length
			var inward := Vector2(along.y, -along.x) * -0.15          # (the wall's outside is (dz, -dx): a hand's breadth in from it)
			a += along * 0.25 + inward
			b -= along * 0.25 - inward
			var base: float = wy[i] if i < wy.size() else 0.0
			var foot := maxf(base, maxf(MapData.height(a), MapData.height(b))) + 0.3
			var top := base + h - 0.35
			if top - foot < 1.5:
				continue
			var k := verts.size()
			verts.append_array([Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])
			idx.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(verts, idx)
	occluders = OccluderInstance3D.new()
	occluders.occluder = shape
	add_child(occluders)

func _boot_rest() -> void:
	police = _actor_code.scripts().PoliceS.new()
	add_child(police)
	police.setup(self)
	traffic = TrafficS.new()
	add_child(traffic)
	traffic.setup(self)
	tow = _actor_code.scripts().TowS.new()
	add_child(tow)
	tow.setup(self)
	folk = _actor_code.scripts().FolkS.new()
	folk.setup(self)
	boxing = _actor_code.scripts().BoxingS.new()
	add_child(boxing)
	boxing.setup(self)
	comida = ComidaS.new()
	add_child(comida)
	comida.setup(self)
	hud = HudS.new()
	add_child(hud)
	hud.play_ui.visible = false
	set_time(9.0)
	menu = MenuS.new()
	hud.root.add_child(menu)
	coop_mgr = CoopNetS.new()
	add_child(coop_mgr)
	coop_mgr.setup(self)
	coop_local = _actor_code.scripts().CoopLocalS.new()
	add_child(coop_local)
	coop_local.setup(self)
	coop_ui = _actor_code.scripts().CoopUiS.new()
	hud.root.add_child(coop_ui)
	coop_ui.setup(self)
	coop_lobby = _actor_code.scripts().CoopLobbyS.new()
	hud.root.add_child(coop_lobby)
	coop_lobby.setup(self)
	inventario = _actor_code.scripts().InventarioS.new()
	hud.root.add_child(inventario)
	inventario.setup(self)
	regalos = preload("res://scripts/regalos.gd").new(self)
	muebles = _actor_code.scripts().MueblesS.new()
	muebles.setup(self)
	garaje_casa.setup(self)
	taller_panel = TallerPanel.new()
	hud.root.add_child(taller_panel)
	taller_panel.setup(garaje_casa)
	mazo = preload("res://scripts/mazo.gd").new(self)
	sintrom = preload("res://scripts/sintrom.gd").new(self)
	archivo = preload("res://scripts/archivo.gd").new(self)
	olivas = preload("res://scripts/olivas.gd").new(self)
	autos = preload("res://scripts/noche_autos.gd").new(self)
	coartadas = preload("res://scripts/coartadas.gd").new(self)
	rosco = preload("res://scripts/rosco.gd").new(self)
	descansemos = preload("res://scripts/descansemos.gd").new(self)
	cierre = preload("res://scripts/cierre.gd").new(self)
	epilogo = preload("res://scripts/epilogo.gd").new(self)
	if MapData.town=="":
		recuerdos = preload("res://scripts/recuerdos.gd").new(self)
	sobremesa = preload("res://scripts/sobremesa.gd").new()
	sobremesa.setup(self)
	Controls.device_changed.connect(_on_device)
	hud.creator_pick.connect(func(what: String):
		if phase == "creator":
			_creator_input(what)
		elif phase == "armario":
			_armario_input(what))
	menu.builder = _menu_page

func _medir_memoria() -> void:
	load("res://scripts/medir_memoria.gd").run(self)
	if not OS.get_cmdline_user_args().has("--selftest"):     # (with a self-test, it goes on: pictures of the same run)
		get_tree().quit()

const VIAJE_BUILT_MS := 40.0                     # (ms a frame behind the board, arriving from another town: the loop before _booted)

func _boot_done() -> void:
	preload("res://scripts/texturas.gd").remember()          # (which photographs this start needed: the next one reads them ahead)
	if preparing:                                # the installer's run: the town built once, its caches written, and away
		Settings.boot_mark(false)
		if OS.get_cmdline_user_args().has("--hornear-suelo") and not MapData.bake_floor():
			push_error("Could not verify the floor cache for this export")
			get_tree().quit(2)
			return
		print("preparar: houses' cache %s, %d MB" % [world.lotes.cache_state, int(world.lotes.cache_bytes / 1048576)])
		get_tree().quit(0 if not String(world.lotes.cache_state).begins_with("broken") else 2)
		return
	var args := OS.get_cmdline_user_args()      # (what hand-built places lay near the ground, for the cars on the earth: behind the
	if (args.has("--selftest") and not Settings.testing_boot) or args.has("--trailer") or has_node("TrailerDirector") or MapData.viaje.has("from"):
		MapData.built_refresh()                  #  loading screen; on the way to the logo and the title what is left of it
	else:                                        #  is gone over while they are up: MapData.built_title, _process)
		MapData.built_title()
	if _breath_log:
		print("boot: the built squares at the end (%d, %d runs): %.0f ms going over the faces, %d meshes left for the end, %d squares" % [MapData.built_gen, MapData.built_runs, MapData.built_work_ms, MapData.built_left, MapData._built.size()])
	if args.has("--medir-memoria"):              # (Optimización, Z0 of guion/plan_zonas.md: what the loaded town holds, then away)
		get_tree().create_timer(4.0).timeout.connect(_medir_memoria)
	apply_graphics()
	get_tree().create_timer(BOOT_SAFE_AFTER).timeout.connect(func(): Settings.boot_mark(false))      # (the town drawn a while: it went well)
	_boot_stats = stats.duplicate(true)          # (what the town's building left in them: _leave_game puts it back)
	_boot_unlocked = unlocked.duplicate(true)
	var testing := OS.get_cmdline_user_args().has("--selftest")
	cam_pos = Vector3(_start["p"].x, 60, _start["p"].y + 80)
	if not testing and (OS.get_cmdline_user_args().has("--trailer") or has_node("TrailerDirector")):
		save_prefix = "user://selftest_save_"
		phase = "trailer"
		menu.close()
		if not has_node("TrailerDirector"):
			add_child(load("res://scripts/trailer.gd").new())
		return
	if testing:
		save_prefix = String(MapData.viaje.get("prefix", "user://selftest_save_"))         # never touch the real saves
		if coop_mgr != null:
			coop_mgr.ephemeral_profile = true
		phase = "title"
		menu.open("main")
		if viaje != null:
			viaje.resume()                       # (a trip from another town under way: the game goes on from its save)
		if Settings.testing_boot:
			add_child(load("res://scripts/prueba_android_carga.gd").new())
		else:
			add_child(load("res://scripts/selftest.gd").new())
		return
	if FileAccess.file_exists("user://matritellus_save.json") and not SaveStore.occupied(_slot_path(0)):
		DirAccess.copy_absolute("user://matritellus_save.json", _slot_path(0))      # a save from before there were slots
	if viaje != null and viaje.resume():         # (arriving from another town: the game goes on from its save, no title)
		return
	if Settings.intro_seen or MapData.viaje.has("from"):
		_after_intro()
	else:                        # the studio logo first, then the title
		phase = "intro"
		var intro = IntroS.new()
		intro.finished.connect(_after_intro)
		add_child(intro)

## the logo has faded to black: fade up on the town with the camera gliding in, then a flash and the menu
## After the loading screen, calmly (the user, 14 November 2026; the menu used to be in your face in an instant): the
## town from the air out of the black; the name fading in, in a joined-up hand; a few seconds on, at the foot of the
## screen, "press any button"; pressed, the name fades out, and only then the main menu fades in.
const TITLE_NAME_AT := 0.6                   # seconds after the town is there, the name begins to come in
const TITLE_PRESS_AT := 2.6                  # seconds after that, the line at the foot
const TITLE_PHASES := ["intro", "title_in", "press", "title_out", "title"]
var _title_seq_tw: Tween = null
var _title_named := false
var _title_press_us := 0

func _cancel_title_seq(reset_hud := true) -> void:
	if _title_seq_tw != null:
		_title_seq_tw.kill()
		_title_seq_tw = null
	if reset_hud and hud != null:
		hud.title_reset()

const BOOT_SAFE_AFTER := 12.0                # seconds of the town drawn after the loading before the safe start's mark goes

## the window closed by hand: not a start that died (the safe start, settings.gd)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_exit_audio()
		if Settings.installer_boot:
			get_tree().quit(3)
			return
		Settings.boot_mark(false)
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_slow["t0"] = -1
		if what == NOTIFICATION_APPLICATION_PAUSED and Settings.android_boot != null:
			Settings.android_boot.pause(true)
		if OS.has_feature("android") and is_node_ready():
			_save_on_background()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED]:
		# The frame counter stops while Android is showing a different app.
		_slow["t0"] = -1
		if what == NOTIFICATION_APPLICATION_RESUMED and Settings.android_boot != null:
			Settings.android_boot.pause(false)
		if not paused:
			_backgrounded = false
	elif what == NOTIFICATION_PREDELETE:
		# The sheets join the tree when opened, the bike only at actor setup.
		# Cancelling a load can leave any of them without an owning parent.
		for pending in [padron, cartas, recadera]:
			if is_instance_valid(pending) and pending.get_parent() == null:
				pending.free()
		if apuestas != null and apuestas.futbol != null:
			apuestas.futbol.host = null  # break the RefCounted cycle at teardown

func _after_intro() -> void:
	Settings.intro_seen = true
	if Settings.safe_boot:                       # (the last start died loading: this one is in Muy baja, and says so)
		Settings.safe_boot = false
		hud.toast(Loc.t("arranque_seguro"), 9.0)
	_cancel_title_seq(true)
	phase = "title_in"
	_title_named = false
	_title_pan = 0.0
	hud.fade.modulate.a = 1.0
	var tw := create_tween()
	_title_seq_tw = tw
	tw.tween_property(hud.fade, "modulate:a", 0.0, 1.5)
	tw.tween_interval(TITLE_NAME_AT)
	tw.tween_callback(func():
		if phase != "title_in":
			return
		hud.title_name_in()
		_title_named = true
		if OS.get_name() == "Android" and not MapData.built_holding:
			_title_prompt())
	tw.tween_interval(TITLE_PRESS_AT)
	tw.tween_callback(_title_prompt)

# Android can show the hint alongside the name as soon as the floor is usable.
# Keep the normal timeout for slower devices and ignore a second callback.
func _title_prompt() -> void:
	if phase != "title_in":
		return
	phase = "press"
	_input_lock = 0.0
	if _breath_log:
		print("boot: prompt at %d ms, %d meshes left" % [Time.get_ticks_msec(), MapData._pending.size()])
	hud.title_press_in(Touch.on)

## any button pressed over the name: it goes, and the menu comes
func _title_go() -> void:
	_title_press_us = Time.get_ticks_usec()
	_cancel_title_seq(false)
	phase = "title_out"
	Sfx.beep(196.0, 0.5, 1, -12.0)
	hud.title_out()
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(func():
		phase = "title"
		_input_lock = 0.35
		menu.open(_first_page())
		if _breath_log:
			print("boot: title input to menu open %d ms (includes 700 ms fade)" % [(Time.get_ticks_usec() - _title_press_us) / 1000])
		menu.modulate.a = 0.0
		create_tween().tween_property(menu, "modulate:a", 1.0, 0.6))

## the page the menu opens on: the main one, or, the first time, the word that a newer version is out
func _first_page() -> String:
	if actualiza != null and actualiza.available() and not actualiza.offered:
		actualiza.offered = true
		return "update"
	return "main"

## First launch only. Keep the two Spanish and the two Portuguese versions side by side,
## independently of the order used to cycle through them in Settings.
const PICK_LANGUAGES := {
	"es": "Manchego", "cas": "Español",
	"en": "English", "it": "Italiano",
	"pt": "Português", "br": "Português do Brasil",
	"ja": "日本語", "fr": "Français",
}
var lang_picked := ""            # (the self-test: what was chosen, and from what)
var lang_offer: Array = []
func _mount_boot_menu(over_wall: bool) -> void:
	_boot_menu = MenuS.new()
	_boot_menu.builder = _menu_page
	_boot_menu.over_wall = over_wall
	_boot.add_child(_boot_menu)

func _pick_language(over_wall: bool) -> void:
	Loc.cjk_glyphs()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var os_lang := OS.get_locale_language()
	var first: String = "es" if os_lang in ["es", "ca", "gl", "eu", "ast"] else (os_lang if os_lang in ["ja", "pt", "it", "fr"] else "en")
	if os_lang == "pt" and OS.get_locale().begins_with("pt_BR"):
		first = "br"                               # (a Brazilian phone or PC: the caipira)
	_mount_boot_menu(over_wall)
	_boot_continue = false
	_boot_menu.open("lang_pick")
	_boot_menu.sel = PICK_LANGUAGES.keys().find(first)
	_boot_menu.rebuild()
	if Touch.on:
		Touch._context_tick()
	if Settings.testing:                         # (the self-test: a look, then English chosen as a player would)
		for k in range(8):
			await get_tree().process_frame
		if DisplayServer.get_name() != "headless":      # (no frame is drawn there to take)
			await RenderingServer.frame_post_draw
			var dir := ProjectSettings.globalize_path("res://../logs")
			get_viewport().get_texture().get_image().save_png(dir + "/idioma_eleccion.png")
		lang_offer = [first, _boot_menu.sel, _boot_menu._items.map(func(it): return String(it.get("text", ""))), []]
		for k in range(PICK_LANGUAGES.size()):
			_boot_menu._move(1)
			lang_offer[3].append([PICK_LANGUAGES.keys()[_boot_menu.sel], _boot_menu._title.text])
		_boot_menu._items[PICK_LANGUAGES.keys().find("en")]["do"].call()
	while not _boot_continue:
		await get_tree().process_frame
	_boot_menu.queue_free()
	_boot_menu = null
	if Touch.on:
		Touch._context_tick()

func _lang_chosen(to: String) -> void:
	lang_picked = to
	Settings.fresh = false                       # (before it is saved: so it is never asked again)
	_set_lang(to)
	_boot_continue = true

func _active_menu():
	return _boot_menu if (_boot_menu != null and is_instance_valid(_boot_menu)) else menu

## GitHub has answered that a newer version is out (actualiza.gd): said at once if you are at the main menu
func update_found() -> void:
	if _booted and phase == "title" and menu.visible and menu.page == "main":
		menu.open(_first_page())

func update_changed() -> void:
	var m = _active_menu()
	if m != null and m.visible and m.page in ["update", "update_dl", "main"]:
		if m.page == "update_dl" and actualiza != null and actualiza.dl_state in ["ready", "error"]:
			m.open("update_dl")
		else:
			m.rebuild()

func update_progress() -> void:
	if actualiza == null:
		return
	var m = _active_menu()
	if m != null and m.visible and m.page == "update_dl":
		m.set_progress(actualiza.progress_ratio(), actualiza.progress_text())

func _update_go() -> void:
	actualiza.go()
	if actualiza.play or actualiza.by_store():      # (Google Play's own screen takes over, or downloads while you play: on you go)
		_update_dismiss()
		return
	_active_menu().open("update_go")

func _update_now() -> void:
	actualiza.start_download()
	_active_menu().open("update_dl")

func _update_dismiss() -> void:
	if _boot_menu != null:
		_boot_continue = true
	else:
		menu.open("main")

func _update_cancel() -> void:
	actualiza.cancel_download()
	_active_menu().open("update")

func _update_install() -> void:
	actualiza.apply_and_restart()

# ================= setup =================
func _setup_sky() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.ground_bottom_color = SKY_GROUND
	sky_mat.energy_multiplier = 1.12
	sky_mat.sky_curve = 0.1                 # the deep blue comes further down towards the roofs
	sky_fx = SkyS.new()
	add_child(sky_fx)
	sky_fx.setup(self)
	sierras = SierrasS.new()
	add_child(sierras)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.fog_density = 0.0003
	env.fog_sky_affect = 0.12             # (left at 1 the haze paints the whole sky the colour of the horizon)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.8                 # room above white: lit walls and white vans keep their shading
	env.ssao_enabled = RenderingServer.get_current_rendering_method() == "forward_plus"
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.8
	env.glow_enabled = true
	env.glow_intensity = 0.22           # gentle: white vans should not glow like saints
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.35
	env.adjustment_enabled = true           # a touch more colour, like a storybook
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = _load_probe == null
	sun.directional_shadow_max_distance = 140.0
	sun.light_cull_mask = 0xFFFFF & ~(1 << 10)        # render layer 11 is indoors (the shop set): no sun in there
	sun.shadow_blur = 1.6
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.3
	cam.far = 1600.0
	add_child(cam)
	cam.make_current()
	# a thin dark outline around everything, drawn from the depth and normal buffers
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var osh := Shader.new()
	# (Forward+ only: a phone's renderer has no normal buffer, and the shader failed there and drew nothing -- not
	# even made there since 1 Dec 2026, Sistemas, so it costs no compile at boot nor a full-screen pass)
	var inked := RenderingServer.get_current_rendering_method() == "forward_plus"
	if inked:
		osh.code = OUTLINE_SHADER
	var omat := ShaderMaterial.new()
	omat.shader = osh
	outline = MeshInstance3D.new()
	outline.mesh = quad
	outline.material_override = omat
	outline.extra_cull_margin = 16384.0
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outline.visible = inked
	cam.add_child(outline)
	luz_fx = LuzS.new()
	add_child(luz_fx)
	luz_fx.setup(self)
	foco_fx = preload("res://scripts/desenfoque.gd").new()
	add_child(foco_fx)
	foco_fx.setup(self)
	tormenta = TormentaS.new()
	add_child(tormenta)
	tormenta.setup(self)

func apply_moment(m: String, _instant := true) -> void:
	set_time(CLOCK_HOURS[m])

## put the clock at this hour and light the town accordingly
func set_time(hours: float) -> void:
	if paseos.horarios.G != null:
		paseos.horarios.reset()
	clock = fposmod(hours, 24.0)
	_auto_mark = -1                              # (a jump in time, a load or a sleep: the two hours count from here)
	_apply_sky()

static func moment_of(h: float) -> String:
	if h < 6.5 or h >= 21.5:
		return "night"
	if h < 12.0:
		return "morning"
	if h < 15.5:
		return "noon"
	if h < 19.5:
		return "afternoon"
	return "evening"

## Same exterior lighting in the town and in isolated outdoor viewports.
## Only the main scene advances schedules, lamps and the rest of the town.
static func apply_daylight(view, hour: float) -> Array:
	var k := 0
	while k < SKY.size() - 2 and hour >= SKY[k + 1][0]:
		k += 1
	var a: Array = SKY[k]
	var b: Array = SKY[k + 1]
	var t := clampf((hour - a[0]) / maxf(0.001, b[0] - a[0]), 0.0, 1.0)
	var top: Color = (a[3] as Color).lerp(b[3], t)
	var hor: Color = (a[4] as Color).lerp(b[4], t)
	if hour >= SUNRISE and hour <= SUNSET:
		var d := (hour - SUNRISE) / (SUNSET - SUNRISE)
		# Up in the east, over the south at midday, down in the west. (The light shines down the lamp's -z; the map's x is
		# east and its z south. It was lerpf(-100, 100): the sun came up in the west and set in the east -- found by the
		# Petril session against the convent's photos, the user, 14 November 2026.)
		view.sun.rotation_degrees = Vector3(-maxf(3.0, 72.0 * sin(d * PI)), lerpf(100.0, -100.0, d), 0.0)
	else:
		view.sun.rotation_degrees = Vector3(-48.0, 150.0, 0.0)              # the moon
	view.sun.light_color = (a[1] as Color).lerp(b[1], t)
	view.sun.light_energy = lerpf(a[2], b[2], t)
	view.sky_mat.sky_top_color = top
	view.sky_mat.sky_horizon_color = hor
	view.sky_mat.ground_horizon_color = hor
	# shade takes its colour from the sky; by day much of it is the white of the town's own walls bouncing back, so
	# white render in the shade still reads white (the user's rule), while the night stays blue
	var day := smoothstep(SUNRISE - 0.3, SUNRISE + 1.2, hour) * (1.0 - smoothstep(SUNSET - 1.2, SUNSET + 0.3, hour))
	view.env.ambient_light_color = hor.lerp(top, 0.25).lerp(Color.WHITE, lerpf(0.35, 0.72, day))
	view.env.ambient_light_energy = lerpf(a[5], b[5], t)
	view.env.fog_light_color = hor
	if view.luz_fx != null:                           # level 1-2: their own palette, shade in two tones, haze (luz.gd); 0 and indoors: as above
		var th: Array = view.luz_fx.apply(hour, day)
		if th.size() == 2:
			top = th[0]
			hor = th[1]
	# under the horizon, past where a phone draws the ground: the fog's own colour (it was a strip of sand by night)
	view.sky_mat.ground_bottom_color = view.env.fog_light_color if view.sky_fx.near_on else SKY_GROUND
	if view.sky_fx.near_on:
		view.sky_mat.ground_horizon_color = view.env.fog_light_color
	view.sky_fx.update(hour, top, hor)
	if hour < SUNRISE or hour > SUNSET:        # the night light comes from wherever the moon is
		var from: Vector3 = view.sky_fx.moon_dir()
		if from != Vector3.ZERO:
			from.y = maxf(from.y, 0.42)
			view.sun.global_basis = Basis.looking_at(-from.normalized(), Vector3.UP)
	# a phone's renderer burns white whatever a sun with shadows lights: less of it by day (sol_movil.gd); the night as it was
	var share := 1.0
	if SolS.burns(view.sun):
		var most := SolS.SHARE
		if view.has_method("under_roof") and view.under_roof():
			most = lerpf(SolS.roof(view.inside_of), SolS.SHARE, view.inside_of.open_air(view.player.p) if view.inside_of != null and view.inside_of.has_method("open_air") else 0.0)
		share = lerpf(1.0, most, day)
	SolS.weaken(view.sun, share)
	if not view.has_method("under_roof"):        # (a scene of its own; the town's, once the storm has had its say: _apply_sky)
		SolS.in_sky(view.sun, SolS.seen(view.sun))
	return [top, hor]

func _apply_sky() -> void:
	if tormenta != null:
		sky_fx.gloom = tormenta.cloud if not under_roof() else 0.0
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	var colours := apply_daylight(self, clock)
	if tormenta != null:
		colours = tormenta.paint(colours)
	SolS.in_sky(sun, sun.sky_mode == DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY)
	world.set_clock(clock)
	moment = moment_of(clock)
	var dark: float = sky_fx.night
	sierras.paint(colours[0], colours[1], dark)
	# most windows are lit in the evening; by the small hours only the odd one
	var awake := 0.62 if clock > 12.0 else lerpf(0.12, 0.3, smoothstep(5.0, 6.5, clock))
	if clock > 23.0:
		awake = lerpf(0.62, 0.2, (clock - 23.0))
	world.set_night(smoothstep(0.1, 0.6, dark), awake)
	if lights != null:
		lights.set_night(dark)
		_car_lights(dark > 0.2)

## headlights: whoever is driving has them on after dark, and throws light on the road; parked cars are dark
func _car_lights(on: bool) -> void:
	for c in cars:
		c.set_lights(on and c == in_car, true)
	for e in traffic.list:
		e["car"].set_lights(on, true)
	for e in police.cops:
		e["car"].set_lights(on, true)

## the lamps of the town, and a light for every place that stays open: shops, the garage, the terrazas
func _setup_lights() -> void:
	lights = LightsS.new()
	add_child(lights)
	lights.setup(self)
	if luz_fx != null:
		lights.set_level(luz_fx.level)
	if MapData.town == "" and not OS.get_cmdline_user_args().has("--sin-alumbrado"):
		preload("res://scripts/alumbrado.gd").new().build(self)
	for p in world.lamp_spots:
		lights.add_lamp(p)
	for e in world.lamp_bodies:                  # (the ones that can be knocked down: dark while they are, world.gd)
		var lb: RigidBody3D = e["body"]
		if props != null:
			props.adopt(lb, Vector2(lb.global_position.x, lb.global_position.z), "farola", float(e.get("rad", 0.45)), float(e.get("heat", 5.0)))
		lights.add_lamp(e["at"], lb, e.get("glass", []))
	var front := func(at: Vector2, tall: float) -> Vector3:
		return MapData.at(at, tall)
	if MapData.town == "":                       # (Madridejos's own shops; a town to travel to has only what follows)
		lights.add_shop(front.call(vip.out_spawn, 2.4), Color(0.85, 0.92, 1.0), 12.0, 2.4)          # V.I.P.: cold shop-window light
		lights.add_shop(front.call(places["henry"]["p"].lerp(named["henry"].p, 0.6), 2.6), Color(1.0, 0.82, 0.5), 12.0, 2.6)
		for lp in kebab.lamps:
			lights.add_shop(lp, Color(1.0, 0.8, 0.5), 9.0, 1.8)
	for gar in garages:
		lights.add_shop(front.call(gar.mouth + gar.out * 3.5, gar.door_h), Color(0.95, 0.97, 1.0), 16.0, 2.4)
	if MapData.town == "":
		lights.add_shop(front.call(MapData.coop_point(float(MapData.coop.get("gate", 114.0)), 13.0), 4.5), Color(1.0, 0.9, 0.7), 20.0, 2.6)
		lights.add_shop(front.call(places["kiosk"]["p"], 3.0), Color(1.0, 0.8, 0.5), 14.0, 2.2)
	for t in props.terrazas:                     # the bars: strings of bulbs over the tables
		lights.add_shop(front.call(t["p"], 2.8), Color(1.0, 0.76, 0.42), 11.0, 2.3)

## time goes by: two minutes an hour
func clock_frozen() -> bool:
	return clock_hold or (coop and coop_mgr != null and int(coop_mgr.cfg.get("clock_speed", 1)) == 0)

func _advance_clock(dt: float) -> void:
	if clock_frozen():
		_sky_t -= dt
		if _sky_t <= 0.0:
			_sky_t = 0.25
			_apply_sky()
			hud.obj_tag.text = _tag()
		return
	if saffron_day >= 0 and day_n != saffron_day:
		_spread_saffron()                        # (a new day: the streets' saffron somewhere else)
	clock += dt * 24.0 / day_seconds
	if clock >= 24.0:
		clock -= 24.0
		weekday = (weekday + 1) % 7
		day_n += 1
		if kebab != null:
			kebab.seat_day(day_n)             # (another table has people at it today)
	var two_h: int = (day_n * 24 + floori(clock)) / AUTOSAVE_HOURS
	if _auto_mark < 0:
		_auto_mark = two_h
	elif two_h != _auto_mark:
		_auto_mark = two_h
		_auto_due = true
	_sky_t -= dt
	if _sky_t <= 0.0:
		_sky_t = 0.25
		_apply_sky()
		hud.obj_tag.text = _tag()

func _perp(u: Vector2) -> Vector2:
	return Vector2(-u.y, u.x)

## a parked car's make, in the town's mix: the village runs on Pandas, Z15s and tractors
static func _park_make() -> String:
	var roll := randf()
	if roll >= 0.22 and roll < 0.36:
		return "cuatrolatas"
	if roll >= 0.36 and roll < 0.63:
		return "z15"
	if roll >= 0.63 and roll < 0.77:
		return "tractor"
	if roll >= 0.77 and roll < 0.84:
		return "yondir"
	if roll >= 0.84 and roll < 0.89:
		return "tunero"
	if roll >= 0.89 and roll < 0.96:
		return "edison"
	if roll >= 0.96:
		return "julietta"
	return "panda"

## Parked cars where you are (the user, 5 Dec 2026: "tuve que hacer la misión casi entera andando porque no encontré
## ningún coche aparcado"): those of the load were all there would ever be, and every one taken or towed was gone for
## good. With fewer than PARK_NEAR within PARK_R of you, one more is parked out of sight 70-150 m off; past
## PARK_EXTRA_MAX of these, the furthest one nobody sees is taken away for it.
const PARK_NEAR := 6
const PARK_R := 160.0
const PARK_EXTRA_MAX := 24
var _park_t := 4.0
var _park_extra: Array = []
# Random parking must leave the approach and landing clear. The street
# skips are known before the first cars spawn, trailers come later.
func _ramp_lane(at: Vector2) -> bool:
	if at.distance_to(PasarelaS.NEAR.move_toward(PasarelaS.UP, 11.0)) < 16.0:      # (nor where the footbridge by the square swings when it rains)
		return true
	if props != null:
		for row in props.ramps:
			if _near_jump(at, row.p, row.h):
				return true
	else:
		for req in world.extra_ramps:
			if _near_jump(at, req[0], req[1]):
				return true
	return false

func _near_jump(at: Vector2, centre: Vector2, heading: float) -> bool:
	var delta := at - centre
	if delta.length_squared() > 27.0 * 27.0:
		return false
	var f := Vector2(sin(heading), cos(heading))
	var along := delta.dot(f)
	return along > -14.0 and along < 26.0 and absf(delta.cross(f)) < 5.0

# Keep the two lines of traffic clear up to 1.9 m each side of the
# road axis. The exact width of each car is checked at the final spot.
const PARK_LANE := 1.9
const PARK_OFFSET := PARK_LANE + 1.1
const PARK_HALF_ROAD := PARK_OFFSET + 1.25

## Ambient cars only. Leave clearance for the kerb offset, the initial
## two-metre shift and the vehicle itself. Named cars keep their own sites.
func _ambient_parking_clear(at: Vector2) -> bool:
	if MapData.near_junction(at, 9.0):
		return false
	var road := MapData.nearest_road(at)
	return not road.is_empty() and road.seg.hw >= PARK_HALF_ROAD and _parking_offset(road) >= PARK_OFFSET

func _parking_offset(road: Dictionary) -> float:
	return minf(road.seg.hw - 1.25, maxf(0.0, MapData.side_room(road) - 1.7))

func _park_topup(pp: Vector2) -> void:
	if indoors or not (phase == "play" or phase == "free") or cine_lock or coop:      # (co-op: the cars are shared as they were made)
		return
	var near := 0
	for c in cars:
		if is_instance_valid(c) and c != in_car and c.p.distance_squared_to(pp) < PARK_R * PARK_R:
			near += 1
			if near >= PARK_NEAR:
				return
	_park_extra = _park_extra.filter(func(c): return is_instance_valid(c) and cars.has(c))
	if _park_extra.size() >= PARK_EXTRA_MAX:
		var old = null
		var od := 300.0 * 300.0
		for c in _park_extra:
			var d2: float = c.p.distance_squared_to(pp)
			if c != in_car and not c.running and d2 > od and not sees(c.p):
				od = d2
				old = c
		if old == null:
			return
		cars.erase(old)
		_park_extra.erase(old)
		old.queue_free()
	for k in range(6):
		var ang := randf() * TAU
		var r := MapData.nearest_road(pp + Vector2(cos(ang), sin(ang)) * randf_range(70.0, 150.0))
		if r.is_empty() or not MapData.drivable(r["seg"]):
			continue
		var at: Vector2 = r["p"]
		if at.distance_to(pp) < 60.0 or sees(at) or at.distance_to(PuenteS.AT) < 50.0 or not _ambient_parking_clear(at):
			continue
		if cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(at) < 9.0):
			continue
		if MapData.garages.any(func(d): return Vector2(d["m"][0], d["m"][1]).distance_to(at) < 20.0):
			continue
		if world.sin_muebles.any(func(q): return q is Rect2 and (q as Rect2).has_point(at)):
			continue
		if _ramp_lane(at):
			continue
		var nc = _park_near(at, 0.0, _park_make(), 0, true)
		if nc != null:
			if sees(nc.p):                       # (it ended up in view after all: not out of thin air)
				cars.erase(nc)
				nc.queue_free()
				continue
			_park_extra.append(nc)
			return

func _park_near(pos: Vector2, shift: float, kind: String, hex: int, ambient := false):
	var r := MapData.nearest_road(pos)
	var u: Vector2 = r["u"]
	var flip := 1.0 if randf() < 0.5 else -1.0
	var side := _parking_offset(r)     # tuck in against the kerb, if the street has room
	# Where the room was measured is not where the car ends up: `shift` metres on, the street may have narrowed, or
	# bent away altogether (past the end of this stretch there may be the house on the corner). A car is never left
	# standing in a wall -- the physics would throw it out on to its side. If it does not fit there it is tried
	# against the other kerb, nearer the middle, in the middle; then the same the other way along the street, and at
	# the spot itself.
	var half: float = float(CarS.SPECS[kind]["wid"]) / 2.0 + 0.2
	var reach: float = float(CarS.SPECS[kind]["len"]) * 0.42
	var funeral = world.tanatorio[0] if not world.tanatorio.is_empty() else null
	var fits := func(at: Vector2) -> bool:
		# Ambient cars can skip the spot. Keep both lanes clear
		# and leave the sidewalk clear even for the wider tractors.
		if ambient:
			var offset := absf((at - r.p).dot(_perp(u)))
			if offset < half + PARK_LANE or offset + half > r.seg.hw:
				return false
		for k in [-1.0, 0.0, 1.0]:
			var probe: Vector2 = at + u * reach * k
			if MapData.room_at(probe) < half or (funeral != null and not funeral.parking_clear(probe, half)):
				return false
		return true
	var spot: Vector2 = r["p"] + u * shift + _perp(u) * side * flip
	if not fits.call(spot):
		var found := false
		for along in [shift, -shift, 0.0]:
			for other in [side * flip, -side * flip, side * flip * 0.5, -side * flip * 0.5, 0.0]:
				var alt: Vector2 = r["p"] + u * float(along) + _perp(u) * float(other)
				if not found and fits.call(alt):
					spot = alt
					found = true
		if not found:
			if ambient:
				return null
			spot = r["p"]
	var c = CarS.new()
	add_child(c)
	c.setup(kind, hex, spot, atan2(u.x, u.y) + (0.0 if flip > 0.0 else PI))
	c.park()
	cars.append(c)
	return c

## the standard kinds of anonymous neighbour: index into Loc "generic_names" -> voice profile
const NEIGHBOURS_LITE := 48     # (Matritellus Lite: half of them; settings.gd lite)
const NEIGHBOURS := 96          # anonymous neighbours in all; the ones out walking keep turning up wherever you are
const NEIGHBOUR_VOICES := ["adult_m", "adult_m", "old_m", "old_f", "adult_m", "old_m", "adult_f", "adult_f", "old_f", "kid"]
## 10/20/30/40 children, young people, adults and seniors. Keep the
## ten existing name/voice indices. The 48 and 96 prefixes round by head.
const NEIGHBOUR_MIX := [2,0,9,1,3,6,7,5,0,2,1,8,4,9,6,3,2,7,6,3]
const Youth = preload("res://scripts/jovenes.gd")

func street_look(i: int) -> Dictionary:
	var slot := i%NEIGHBOUR_MIX.size()
	var kind: int = NEIGHBOUR_MIX[slot]
	if kind in [1,7]:
		return Youth.outfit(slot,i/NEIGHBOUR_MIX.size())
	return _neighbour_look(NEIGHBOUR_VOICES[kind])

## Picks the next stretch of pavement for a strolling neighbour: on to a neighbouring junction along one side of
## the street. They cut the corner 4-5 m short of each junction, which is where the zebra crossings are painted,
## and now and then they simply cross over.
func _walker_plan(n) -> void:
	if prof_sub != null:
		prof_sub["#walker_plan"] = int(prof_sub.get("#walker_plan", 0)) + 1
	var a: int = n.wb if n.wb >= 0 else MapData.nearest_node(n.p)
	var opts := MapData.neighbours(a)
	if not n.beat.is_empty():                    # one who keeps to a street: on along it, and back at its ends
		if not n.beat.has(a):                    # (knocked off it: back to the nearest point of it)
			var near_b := -1
			for i in n.beat:
				if near_b < 0 or MapData.nodes[i].distance_to(n.p) < MapData.nodes[near_b].distance_to(n.p):
					near_b = i
			n.wa = -1
			n.wb = near_b
			n.wpts = [MapData.nodes[near_b]]
			n.wi = 0
			return
		opts = opts.filter(func(o): return n.beat.has(o))
	if a < 0 or opts.is_empty():
		n.walker = false
		return
	var b: int = opts.pick_random()
	if opts.size() > 1:
		while b == n.wa:
			b = opts.pick_random()
	if randf() < 0.07:
		n.wside = -n.wside
	n.wa = a
	n.wb = b
	var s = MapData.seg_between(a, b)
	var from: Vector2 = MapData.nodes[a]
	var to: Vector2 = MapData.nodes[b]
	var d := to - from
	var length := maxf(d.length(), 0.01)
	var u := d / length
	var room: float = minf(float(MapData.clr[a]), float(MapData.clr[b]))
	var off: float = clampf(MapData.fitted_hw(s) + 0.9, 0.9, maxf(0.9, room - 0.55)) * n.wside
	var inset := minf(4.6, length * 0.3)
	n.wpts = MapData.walk_line(from, to, off, inset)     # (round a terrace on the street: MapData.sin_paso)
	n.wi = 0

## a look that matches a standard voice: grey hair for the old, buns and long hair for the women, small for kids
func _neighbour_look(voice: String) -> Dictionary:
	var shirts := [0xd9643a, 0x3b5fa8, 0x7fb069, 0xe6c229, 0xef8fa9, 0x2a9d8f, 0x9d4edd, 0xf4f1e8, 0xef7f1a, 0x8a6a48, 0x8d99ae, 0x26262b, 0xb23a3a, 0x4f7d8f]
	# (the user, 23 Nov 2026: dark or black skin, one in twenty; 26 Nov 2026: less ultra-pale skin 0xfbd7b5 -> ~10.6 %)
	var skin: int = ([0xc98e5f, 0x8d5a3b, 0x5e3a26] if randf() < 0.05 else [0xf6c9a0, 0xf6c9a0, 0xf6c9a0, 0xe9b58c, 0xe9b58c, 0xe9b58c, 0xd49a6a, 0xd49a6a, 0xfbd7b5]).pick_random()
	var o := {"shirt": shirts.pick_random(), "skin": skin, "hat_color": shirts.pick_random()}
	var old := voice.begins_with("old")
	o["hair"] = [0xd9d9de, 0xe8e8ea, 0xb9b3a8, 0xb4b4ba, 0x9a9aa0, 0x7d7d84].pick_random() if old else [0x2a1c14, 0x2a1c14, 0x5a3a22, 0x5a3a22, 0xb5651d, 0x111111, 0xd9a441, 0xb5451b].pick_random()
	o["build"] = [0.86, 0.94, 1.0, 1.0, 1.08, 1.2].pick_random()
	o["scale"] = randf_range(0.93, 1.06)
	o["eyes"] = ([0, 1, 4, 5, 7] if voice == "kid" else ([0, 0, 1, 3, 5, 7] if voice == "adult_f" else ([0, 0, 2, 5, 6] if voice == "old_f" else ([0, 0, 2, 2, 6, 8] if voice == "old_m" else [0, 0, 0, 2, 3, 4, 6, 8])))).pick_random()
	o["eye_color"] = [0x2a1c14, 0x2a1c14, 0x111111, 0x2f6bb5, 0x3f7d4a, 0xb9812e, 0x7d8a96].pick_random()
	if voice == "adult_f" and randf() < 0.55:
		o["lashes"] = [1, 1, 2, 3].pick_random()
	elif voice == "old_f" and randf() < 0.25:
		o["lashes"] = 1
	o["kerchief"] = Creator.KERCHIEFS.pick_random()
	if randf() < (0.5 if old else 0.22):
		if voice == "old_f":
			o["glasses"] = [1, 1, 2, 4, 8].pick_random()
		elif voice == "old_m":
			o["glasses"] = [1, 1, 2, 2, 4, 7].pick_random()
		elif voice == "adult_f":
			o["glasses"] = [1, 2, 5, 5, 6, 7, 8].pick_random()
		else:
			o["glasses"] = [1, 2, 2, 5, 5, 6, 7].pick_random()
	match voice:
		"kid":                                   # a zagal or a zagala, half and half (the user, 2 Dec 2026: "No es lo mismo un zagal que una zagala"): "nina" in the look, for the name (generic_name)
			o["scale"] = randf_range(0.6, 0.74)
			o["nina"] = randf() < 0.5
			if o["nina"]:                        # long hair, a ponytail, pigtails, a bob, plaits, buns (chara.gd: 2, 5, 7, 9, 12; 16 two buns, 21 high ponytail, 22 long plait, 24 bob, 25 low pigtails)
				o["hat"] = ["", "", "", "", "diadema"].pick_random()
				o["hair_style"] = [2, 5, 5, 7, 7, 9, 12, 16, 21, 22, 24, 25].pick_random()
			else:
				o["hat"] = ["", "", "", "cap", "beisbol", "beisbol_atras"].pick_random()
				o["hair_style"] = [0, 0, 3, 6, 11, 36, 36, 37, 38, 38, 39, 39, 41, 42, 42, 43, 44, 45].pick_random()
			o["top"] = [0, 19, 4, 4, 5, 12, 18].pick_random()
			o["shoe_type"] = [0, 0, 5, 5].pick_random()
			o["shoes"] = [0x1b1b1f, 0xf8f8f8, 0xb23a3a, 0x3b5fa8, 0x3f7d4a].pick_random()
			o["brows"] = [0, 3].pick_random()
		"adult_f":
			o["hair_style"] = [2, 2, 1, 5, 5, 9, 9, 11, 12, 4, 7, 39, 42, 44].pick_random()
			o["top"] = [0, 0, 1, 3, 4, 8, 12, 16, 19, 22, 22].pick_random()
			o["hat"] = ["", "", "", "", "straw", "pamela", "diadema"].pick_random()
			o["shoe_type"] = [0, 2, 5, 8, 9, 9, 12].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f, 0xf8f8f8, 0xb23a3a, 0xef8fa9].pick_random()
			o["brows"] = 0
			if randf() < 0.65:
				o["earrings"] = [1, 2, 2, 4, 5, 6, 7].pick_random()
			if randf() < 0.4:
				o["pendant"] = [1, 2, 4, 5, 5].pick_random()
			if randf() < 0.08:
				o["hair"] = [0x3b6fd9, 0xe86aa6].pick_random()
		"old_f":
			o["hair_style"] = [1, 1, 9, 9, 11, 0, Chara.Peinados.MONO_BAJO, Chara.Peinados.PERMANENTE,
				Chara.Peinados.RULO_ALTO, Chara.Peinados.PUNTAS].pick_random()
			o["scale"] = randf_range(0.86, 0.96)
			o["top"] = [7, 7, 7, 16, 16, 1, 0].pick_random()
			o["shoe_type"] = [2, 9, 9, 11, 13].pick_random()
			o["shoes"] = [0x1b1b1f, 0x4a3424, 0x4a3424].pick_random()
			o["brows"] = 0
			if randf() < 0.28:                            # traditional Manchego headscarf reserved for elderly women NPCs
				o["hat"] = ["panoleta","panoleta","panoleta_lunares","panoleta_lunares","panoleta_encaje"].pick_random()
				match o["hat"]:
					"panoleta_encaje": o["hat_color"] = 0xf2efe6
					"panoleta_lunares": o["hat_color"] = [0x855446,0x2c4a7a,0x1b1b1f].pick_random()
					_: o["hat_color"] = [0xf2efe6,0x1b1b1f,0x2c4a7a].pick_random()
			if randf() < 0.75:
				o["earrings"] = [1, 5, 5].pick_random()
			if randf() < 0.55:
				o["pendant"] = [2, 3, 3, 4, 9].pick_random()
			# La Pili's pieces, now and then (the user, 25 Nov 2026: "Sí, alguna"): the mop of curls;
			# a cardigan over a dress with a print (random canas removed from NPC pool: the user, 26 Nov 2026)
			if randf() < 0.14:
				o["hair_style"] = Chara.MATA
			if randf() < 0.16:
				o["top"] = Chara.REBECA_VESTIDO
				o["shirt2"] = [0x2b3352, 0x2b3352, 0x1b1b1f, 0x3a2a40, 0x24402e].pick_random()
				o["estampado"] = [1, 1, 2, 0].pick_random()
		"old_m":
			o["hat"] = ["beret", "beret", "parpusa", "straw", "", "cap"].pick_random()
			o["hair_style"] = [0, 10, 10, 3, 37, 40, 40, 43, 44].pick_random()
			o["face"] = [0, 1, 1, 2, 4, 4, 5, 6, 7].pick_random()
			o["brows"] = 1
			o["top"] = [1, 1, 3, 6, 6, 13, 15, 0].pick_random()
			o["shoe_type"] = [1, 2, 6, 13, 13].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f].pick_random()
			if randf() < 0.2:
				o["pendant"] = [2, 3, 9].pick_random()
			if randf() < 0.22:                           # grey temples / grey fade with dark top hair (like Don Luis: 26 Nov 2026)
				o["hair"] = [0x2a1c14, 0x3a2a22, 0x5a3a22].pick_random()
				o["canas"] = 4
		_:
			o["hat"] = ["", "", "", "cap", "cap", "beisbol", "straw"].pick_random()
			o["hair_style"] = [0, 0, 3, 3, 8, 8, 4, 6, 5, 10, 11, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45].pick_random()
			o["face"] = [0, 0, 0, 1, 2, 3, 5, 5, 7, 8].pick_random()
			o["brows"] = [0, 1, 1, 2].pick_random()
			o["top"] = [0, 0, 1, 2, 3, 4, 5, 12, 14, 18, 23].pick_random()
			o["shoe_type"] = [0, 1, 5, 5, 6, 10, 13].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f, 0xf8f8f8, 0x3b5fa8].pick_random()
			if randf() < 0.12:
				o["earrings"] = [3, 3, 8, 9].pick_random()
			if randf() < 0.28:
				o["pendant"] = [1, 1, 3, 5, 5].pick_random()
			if randf() < 0.07:
				o["hair"] = null
			elif randf() < 0.10:                         # occasional mature man with grey temples / grey fade
				o["canas"] = 4
	if o.get("hat", "") == "cap" and randf() < 0.55:     # the cap the bank gives away: half the province has one
		o["hat_color"] = 0x1f8a55
		o["emblem"] = 0xf2c230
	if voice != "kid" and randf() < 0.05:                # 5 % of non-kid neighbours carry a lit cigarette
		o["smoke"] = true
	# the toquilla and the mandil (the user, 25 Nov 2026: "Para las ancianas habría que añadir de ropa posible una
	# toquilla (negra para el cementerio, de colores fuera) y para todas las mujeres no niñas un posible mandil"): a
	# coloured shawl on some of the old women, a gingham apron on some women, more of the old ones (chara.gd _layers)
	if voice == "old_f" and randf() < 0.18:
		o["toquilla"] = [0x6a2433, 0x4a3a5e, 0x2b3352, 0x7a7d80, 0xe6dfcf, 0xb08a4a, 0x8a5a3a, 0x3f5e45].pick_random()
	if randf() < float({"old_f": 0.22, "adult_f": 0.08}.get(voice, 0.0)):
		o["mandil"] = [0x2f5fb8, 0x2f5fb8, 0xd23b3b, 0xe87aa8, 0x2f9a4a, 0x26262b, 0x6a4fb0].pick_random()
	# the Manchegan shopping trolley (the user, 25 Nov 2026: "probabilidad del 20% en mujeres y del 5% en hombres" of
	# the old ones): tartan, mostly the red of the user's photo; "Más colores" (the user, 25 Nov 2026): other tartans,
	# and one in four plain or with flowers (chara.gd _carrito)
	if randf() < float({"old_f": 0.2, "old_m": 0.05}.get(voice, 0.0)):
		o["carro"] = true
		o["carro_color"] = [0xb8202a, 0xb8202a, 0xb8202a, 0xa01c2c, 0x2a3f7a, 0x2f5a36, 0x2a2a2e, 0x6a4030, 0x6a3a8a, 0x7a7d80, 0xc8a040, 0x3a7a9a].pick_random()
		var cut := randf()
		if cut < 0.13:
			o["carro_dibujo"] = "liso"
		elif cut < 0.25:
			o["carro_dibujo"] = "flores"
	if voice != "kid" and randf() < 0.18:
		var rail: Array = [39, 40, 41, 45, 46, 53, 55, 56, 70, 72, 75]
		if old:
			rail = [34, 42, 59, 84] if voice == "old_f" else [39, 42, 43, 47, 82]
		elif voice == "adult_f":
			rail += [59, 61, 69, 74]
		o.top = rail.pick_random()
	_clean_npc_look(o)
	return o

## Prevents conflicting random layer combinations on anonymous town NPCs (keeping full freedom in the Creator).
static func _clean_npc_look(o: Dictionary) -> void:
	var top_id: int = int(o.get("top", 0))
	var pend: int = int(o.get("pendant", 0))
	var hair_st: int = int(o.get("hair_style", 0))
	var face_id: int = int(o.get("face", 0))
	if int(o.get("toquilla", -1)) >= 0:
		if top_id in [12, 14, 20]:
			o["top"] = 7
			top_id = 7
		if pend in [5, 8, 9]:
			o["pendant"] = 0
			pend = 0
	if int(o.get("mandil", -1)) >= 0:
		if top_id in [12, 14, 20]:
			o["top"] = 1
			top_id = 1
		if pend == 8:
			o["pendant"] = 0
			pend = 0
	if top_id in [12, 13, 14, 20]:
		if hair_st in [2, 9, 15, 20, 22, 28, 29, 30]:
			o["hair_style"] = 5
		if face_id == 6:
			o["face"] = 2
			face_id = 2
	if face_id in [2, 6, 8, 9, 10] and pend in [5, 6, 7, 9, 10, 11, 12]:
		o["pendant"] = 0

## an anonymous neighbour standing at an exact spot (used by terrazas); still = they stay put
## a look for somebody driving a car: a neighbour's, with the voice they would have if they got out
func driver_look() -> Dictionary:
	var kind := randi() % NEIGHBOUR_VOICES.size()
	while NEIGHBOUR_VOICES[kind] == "kid":         # (children do not drive: the user, 17 Nov 2026)
		kind = randi() % NEIGHBOUR_VOICES.size()
	var o := _neighbour_look(NEIGHBOUR_VOICES[kind])
	o["voice_i"] = kind
	o.erase("carro")                               # (the trolley does not drive)
	return o

## Uniformed driver for police / Guardia Civil patrol cars (Pitufo: blue uniform + blue cap; Tricornio: clone of Ramírez).
func officer_look(kind: String) -> Dictionary:
	if kind == "tricornio":
		var base: Dictionary = named["ramirez"].look_data.duplicate() if named.has("ramirez") else {"face": 1, "top": 1, "build": 1.12, "shirt": 0x3f6b45, "hair": 0x2a1c14, "hat": "tricorn"}
		base["voice_i"] = 0
		return base
	return {
		"face": randi_range(0, 6),
		"top": 1,
		"shirt": 0x2456b8,
		"hair": [0x2a1c14, 0x5a3a22, 0x111111, 0x7b5b38, 0xb8b8c0].pick_random(),
		"hair_style": randi_range(0, 5),
		"hat": "cap",
		"hat_color": 0x2456b8,
		"voice_i": 0,
	}

## An anonymous neighbour's name (the user, 2 Dec 2026: "Necesitamos más nombres para NPC aleatorios, se repiten
## enseguida. Que sean manchegos/de pueblo/clásico mote rural"): one of Loc "nombres_<voice>" (the old kinds of
## "generic_names" and the town's nicknames), dealt out of a shuffled deck so nobody shares one until the deck runs out;
## kept as an index (npc.name_i), so it follows the language. The mourners (luto.gd) keep theirs; somebody known, their own.
var _name_deck := {}            # Loc key: indices still to deal
func _deal_name(key: String) -> int:
	var deck: Array = _name_deck.get(key, [])
	if deck.is_empty():
		deck = range((Loc.t(key) as Array).size())
		deck.shuffle()
	var i := int(deck.pop_back())
	_name_deck[key] = deck
	return i

## the list an anonymous neighbour's name (and nickname, motes.gd) comes from: their voice's; a zagala's for a girl
func name_voice(n) -> String:
	return _name_voice_of(String(n.voice), n.look_data)
func _name_voice_of(voice: String, look: Dictionary) -> String:
	return "kid_f" if voice == "kid" and bool(look.get("nina", false)) else voice

func generic_name(n) -> String:
	if n.id != "" or not String(n.display_name).is_valid_int():
		return n.shown_name()
	var kind := int(n.display_name)
	var key: String = "nombres_" + name_voice(n)
	if kind < 0 or kind >= NEIGHBOUR_VOICES.size() or not Loc.TX.has(key):
		var old: Array = Loc.t("generic_names")
		return String(old[kind]) if kind >= 0 and kind < old.size() else n.shown_name()
	var pool: Array = Loc.t(key)
	if n.name_i < 0 or n.name_i >= pool.size():
		n.name_i = _deal_name(key)
		var nv := name_voice(n)
		if MotesS.body(nv, n.name_i) != "" or n.look_data.has("mote_se_ve"):    # (dealt here, not at spawn_neighbour: dressed now)
			n.look_data = MotesS.dress(n.look_data, nv, n.name_i)
			n.set_look(n.look_data)
	return String(pool[n.name_i])

## (with `look`: that very person -- the driver of a car, getting out of it)
func spawn_neighbour(p: Vector2, still := false, look: Dictionary = {}, hidden_event := false):
	var kind: int = int(look["voice_i"]) if look.has("voice_i") else int(NEIGHBOUR_MIX.pick_random())
	var lk: Dictionary = look if not look.is_empty() else _neighbour_look(NEIGHBOUR_VOICES[kind])
	var nv: String = _name_voice_of(NEIGHBOUR_VOICES[kind], lk)       # (the name dealt now, so a nickname of the body is worn from the start: motes.gd)
	var ni: int = _deal_name("nombres_" + nv) if Loc.TX.has("nombres_" + nv) else -1
	var n = _make_npc("", MotesS.dress(lk, nv, ni), NEIGHBOUR_VOICES[kind], p, hidden_event)
	n.name_i = ni
	n.lines_key = "generic"
	n.line_i = randi() % 1000
	n.display_name = str(kind)       # index into Loc "generic_names"
	n.still = still
	return n

const MILLER_AT := Vector2(-279.5, -735.9)     # Tío Gerardo, in the mill's yard a few steps from its door (molino.gd)

## Dolores Fuertes D'Varriga (the user, 16 November 2026): an old lady forever going up and down the Calle de la
## Amargura, who complains, to whoever stops her, about whoever gave a street a name like that. She keeps to that
## street (her `beat`: its nodes), at an old lady's pace.
const DOLORES_STREET := "Calle de la Amargura"
func _add_dolores() -> void:
	var beat := {}
	var mid := Vector2.ZERO
	for r in MapData.roads:
		if String(r["n"]) == DOLORES_STREET and int(r["k"]) == 0:
			var p: PackedInt32Array = r["p"]
			for i in p:
				beat[int(i)] = true
			mid = MapData.nodes[p[p.size() / 2]]
	if beat.is_empty():
		return
	var d = _add_npc("dolores", {"top": 7, "shirt": 0x2f2f36, "hair": 0xd8b25e, "hat": "bun", "earrings": 1, "pendant": 3, "glasses": 1, "brows": 0, "scale": 0.88, "build": 1.12}, "old_f", mid, 2.0)      # (a dark flowery housecoat, a little cross; dyed blonde since 23 Nov 2026, the user)
	d.walker = true
	d.beat = beat
	d.wspeed = 0.85

## Niño Negro Gordo de Pueblo (the user, 16 November 2026): a bonny boy with very dark skin who talks of nothing but the
## pool and its salchipapas, his bike, and the sandwiches he likes and why (Loc "nino_negro"). He stands by the square's
## playground, just outside its fence on the side of the square, looking in.
const NINO_NEGRO_LOOK := {"top": 0, "shirt": 0x3b8fd9, "skin": 0x4a2c1c, "hair": 0x111111, "hair_style": 3, "brows": 0, "eyes": 1,
	"eye_color": 0x2a1c14, "build": 1.45, "scale": 0.74, "shoe_type": 0, "shoes": 0xf4f1e8, "hat": ""}
func _add_nino_negro() -> void:
	if world == null or world.plaza == null:
		return
	var pl = world.plaza
	var play := Vector2(pl.PLAY.x, pl.PLAY.y)
	var out: Vector2 = -play.normalized()                     # (towards the middle of the square)
	var lp: Vector2 = play + out * (float(pl.PLAY_R) + 1.4)
	var at: Vector2 = pl.spot(lp.x, lp.y)
	var look_to: Vector2 = pl.spot(play.x, play.y)
	var n = _make_npc("nino_negro", NINO_NEGRO_LOOK, "kid", at)
	var to: Vector2 = look_to - at
	n.h = atan2(to.x, to.y)
	n.still = true

## what somebody you have just walked past may mutter about you: matched to sex and age (plus mission gossip)
func whisper_pool(n) -> Array:
	var aside := String(n.id) + "_aparte"
	if Loc.TX.has(aside):
		return Loc.t(aside)
	var v: String = String(n.voice)
	var fem_s: bool = v.ends_with("_f")
	var base: Array = []
	if n.id=="" and n.age_group=="young":
		base = Loc.t("whisper_young")
	elif v == "kid":
		base = Loc.t("whisper_kid")
	elif v.begins_with("old"):
		if randf() < 0.7:
			base = Loc.t("whisper_old") + Loc.t("whisper_old_f" if fem_s else "whisper_old_m")
		else:
			base = Loc.t("whisper") + Loc.t("whisper_f" if fem_s else "whisper_m")
	else:
		base = Loc.t("whisper") + Loc.t("whisper_f" if fem_s else "whisper_m")
	var resolved: Array = Loc.speaker(base, fem_s)
	return padron.whispers(resolved, String(n.id)=="") + chismes.whispers()

## Don Luis's own: his red apron with its bib and its strings (on him, and on his figure out of a gumball machine:
## gacha.gd; the grey at his temples now comes from his grey fade in look["fade_color"])
func dress_luis(c) -> void:
	c._acc("box", 0xb5202a, Vector3(0.0, 0.5, c._r(0.5) + 0.03), Vector3(0.62, 0.66, 0.04))
	c._acc("box", 0xb5202a, Vector3(0.0, 0.88, c._r(0.88) + 0.03), Vector3(0.36, 0.22, 0.04))
	for sx in [-1.0, 1.0]:
		c._acc("box", 0xb5202a, Vector3(sx * 0.16, 0.99, c._r(0.99) - 0.02), Vector3(0.04, 0.1, 0.12))

func _add_npc(id: String, look: Dictionary, voice: String, pos: Vector2, shift := 0.0):
	var r := MapData.nearest_road(pos, true)
	var u: Vector2 = r["u"]
	var side := 1.0 if (pos - r["p"]).dot(_perp(u)) >= 0.0 else -1.0
	return _make_npc(id, look, voice, r["p"] + u * shift + _perp(u) * minf(r["seg"].hw + 1.1, maxf(1.0, MapData.side_room(r) - 0.7)) * side)

func _make_npc(id: String, look: Dictionary, voice: String, at: Vector2, hidden_event := false):
	var measure := _breath_log and not _booted and not _warming
	var t0 := Time.get_ticks_usec() if measure else 0
	var n = NpcS.new()
	n.merge_ok = merge_npcs                      # (their pieces merged: chara.gd _merge_pieces)
	# The intermediate clothing meshes only need local transforms. Join the
	# tree once the figure is merged, before head_ball reads global transforms.
	if _npc_in_tree:
		add_child(n)
	if hidden_event and _event_models and not _booted and not _warming:
		n.pending_look = true
		n.setup_body()
		n.look = look
		n.size = float(look.get("scale", 1.0))
		n.vis.scale = Vector3.ONE * n.size
		_deferred_people += 1
	else:
		n.setup(look)
	if not _npc_in_tree:
		add_child(n)
	if measure:
		_npc_model_us += Time.get_ticks_usec() - t0
	n.look_data = look
	n.id = id
	n.voice = voice
	n.set_age()
	n.collision_layer = 0          # nothing bumps into villagers physically; cars send them flying in code
	# The street furniture too (the yellow works fences...), and a ball round the head as wide as the head and its hat:
	# the body's capsule is narrower than they are, and they went into fences and put their heads into the fronts of the
	# houses (the user, 3 Dec 2026: «lo vecinos clippean mucho en objetos y si se acercan a fachadas»).
	n.collision_mask = 1 | 8 | 16
	if not n.pending_look:
		n.head_ball()
	n.p = at
	n.home = n.p
	n.h = randf() * TAU
	n.t = randf() * 3.0
	n.sync()
	npcs.append(n)
	if id != "":
		n.name_key = "n_" + id
		n.lines_key = id
		named[id] = n
	if measure:
		var spent := Time.get_ticks_usec() - t0
		_npc_us += spent
		_npc_count += 1
		_npc_max_us = maxi(_npc_max_us, spent)
	return n

# La Chiki: dos moños, chándal noventero y riñonera.
const CHIKI_LOOK := {
	"hair_style": 16, "hair": 0x17161e, "skin": 0xe9b58c,
	"eyes": 2, "eye_color": 0x2a1c14, "lashes": 2, "brows": 0,
	"top": 55, "shirt": 0x3b5fa8, "pendant": 13,
	"shoe_type": 5, "shoes": 0x1b1b1f, "build": 1.0,
}

## The old bridge over the Calle del Arroyuelo Medio (puente.gd), Alberto, who is fighting to keep it standing, and
## La Chiki, who came along because she had nothing else on.
func _setup_bridge() -> void:
	bridge = PuenteS.new()
	bridge.build(self, world)
	pasarela = PasarelaS.new()
	pasarela.build(self)
	var here: Dictionary = MapData.nearest_road(bridge.spot(0.0, -5.0))
	places["bridge"] = here
	var alberto = _make_npc("alberto", {"pendant": 5, "top": 3, "shirt": 0xb23a3a, "hair": 0x111111, "hair_style": 15, "barba3": 1, "face": 0, "brows": 1, "hat": "cap", "hat_color": 0x1f8a55, "emblem": 0xf2c230},
		"adult_m", bridge.alberto_spot())
	alberto.still = true
	alberto.h = atan2(-bridge.across.x * bridge.open, -bridge.across.y * bridge.open)
	alberto.sync()
	var chiki = _make_npc("chiki", CHIKI_LOOK.duplicate(), "adult_f", bridge.spot(-bridge.open * 0.9, 0.8))
	chiki.still = true
	chiki.h = atan2(-bridge.u.x, -bridge.u.y) + 0.5
	chiki.sync()
	await _protest_spawn(true)

## The demonstration: a knot of neighbours in the street on the near side of the bridge. Some mean it (placards,
## slogans), some have come to see who else came.
func _protest_spawn(loading := false) -> void:
	if not protesters.is_empty():
		return
	bridge.dress(true)
	var texts: Array = Loc.t("placards")
	var boards := [0xf4f1e8, 0xf2e2a0, 0xf4f1e8, 0xe6d3c0, 0xf4f1e8, 0xdfe9d2]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var back := atan2(-bridge.u.x, -bridge.u.y)      # facing up the street, the bridge behind them
	var k := 0
	for row in range(3):
		for col in range(3):
			var n = spawn_neighbour(bridge.spot((col - 1) * bridge.hw * 0.58 + rng.randf_range(-0.3, 0.3), -7.6 - row * 1.9 + rng.randf_range(-0.4, 0.4)), true)
			n.set_meta("protest", "serious")
			n.h = back + rng.randf_range(-0.35, 0.35)
			if k % 3 != 1:
				n.vis.add_child(PuenteS.placard(texts[k % (texts.size() - 1)], boards[k % boards.size()]))
			n.sync()
			protesters.append(n)
			k += 1
		if loading and _split_groups:
			await _boot_breath()
	for i in range(4):                               # the ones who came to look: on the pavement, a step back
		var sx: float = bridge.open
		var n2 = spawn_neighbour(bridge.spot(sx * (bridge.kerb() - 0.1 + (i % 2) * 0.5), -8.5 - i * 1.4), true)
		n2.set_meta("protest", "gossip")
		n2.h = back + PI - sx * 0.6
		if i == 0:
			n2.vis.add_child(PuenteS.placard(texts[-1], 0xf4f1e8))
		n2.sync()
		protesters.append(n2)

## Slogans while it lasts; and once the mission is over, the first time you are far away and not looking, they all
## go home (Alberto and La Chiki stay: you know them now).
func _protest_tick(dt: float, pp: Vector2) -> void:
	if bridge == null:
		return
	if not _protest_over and si > _idx("alberto_back") and phase != "title" and phase != "prologue":
		_protest_over = true
	if _protest_over:
		if (not protesters.is_empty() or bridge.dressing != null) and pp.distance_to(bridge.p) > 140.0 and not sees(bridge.p, 400.0):
			for n in protesters:
				npcs.erase(n)
				if is_instance_valid(n):
					n.queue_free()
			protesters.clear()
			bridge.dress(false)
		return
	if protesters.is_empty():                        # (a new game after an old one: they are back)
		_protest_spawn()
	_chant_t -= dt
	if _chant_t <= 0.0 and pp.distance_to(bridge.p) < 45.0 and dlg == null:
		_chant_t = randf_range(3.5, 7.0)
		var loud: Array = protesters.filter(func(n): return n.get_meta("protest") == "serious" and not n.is_barking() and n.voice != "goat")
		if not loud.is_empty():
			loud.pick_random().bark(Loc.t("protest_chant").pick_random(), 2.6)

# ---------------- signatures ----------------
## the hour of the game counted from its first midnight (so "before nightfall" is a number to compare with)
func _now_h() -> float:
	return day_n * 24.0 + clock

## the next time the clock says `hour` after `after`
func _next_time(hour: float, after: float) -> float:
	var t := floorf(after / 24.0) * 24.0 + hour
	return t if t > after else t + 24.0

## Alberto's errand: `need` signatures before the light changes -- before nightfall if it is day, before dawn if it
## is night. (With hardly any of that light left, less than five hours of the game's clock, you get the next
## stretch as well.) Each one you ask signs with a chance of FIRMA_CHANCE (the user, 30 Nov 2026: "en la mision de
## firmas pondría que tienes un 30% de probabilidades de conseguir que te firmen"; until then a drawn plan of three noes
## among the first seven). ("plan" stays, empty, for the old saves that read it.)
var firma_chance := 0.3                  # (a var: the test sets it)

func _firma_yes() -> bool:
	return randf() < firma_chance

func _firmas_begin(s: Dictionary) -> void:
	var need := int(s.get("need", 5))
	var plan: Array = []
	var when: Array = firmas_deadline()
	firmas = {"got": 0, "need": need, "asked": {}, "plan": plan, "until": when[1], "dawn": when[0]}
	_firmas_show()

## [before dawn?, until when] if the signatures were asked for now: the same for Alberto's words and the errand itself
func firmas_deadline() -> Array:
	var dawn: bool = moment_of(clock) == "night"
	var until := _next_time(DAWN_AT if dawn else NIGHT_AT, _now_h())
	if until - _now_h() < 5.0:
		dawn = not dawn
		until = _next_time(DAWN_AT if dawn else NIGHT_AT, until)
	return [dawn, until]

## Alberto says only the one that holds now -- "antes de que anochezca" or "antes de que amanezca" -- not the rule for
## both (the user, 17 Nov 2026: "Esto es una mecánica del juego, no debería ser un diálogo")
func firmas_plazo(lines: Array) -> Array:
	var said: String = Loc.t("firmas_plazo_dawn" if firmas_deadline()[0] else "firmas_plazo_dusk")
	return lines.map(func(l): return String(l).replace("{plazo}", said))

func _firmas_show() -> void:
	if firmas != null:
		hud.set_objective(_tag(), Loc.t("obj_firmas_night" if firmas["dawn"] else "obj_firmas_day") % [firmas["got"], firmas["need"]])

## Only offer a shortcut if there is someone the player can actually find and ask.
func _firmas_agenda_hint() -> void:
	if stats.get("agenda_vecinos_guia", false) or hud.card_box.active or hud._toast_t > 0.0:
		return
	stats["agenda_vecinos_guia"] = true
	if not comunidad.has_agenda() or track_pick.begins_with("npc:"):
		return
	for id in comunidad.cards():
		if id in ["alberto", "chiki"] or not comunidad.met(id):
			continue
		var n = named.get(id)
		if not is_instance_valid(n) or n.away or n.has_meta("protest") or firmas.asked.has(n.get_instance_id()):
			continue
		_agenda_follow_hint()
		break

func _agenda_follow_hint() -> void:
	hud.toast("%s\n%s → %s → %s" % [Loc.t("t_firmas_agenda"), Loc.t("m_comunidad"), Loc.t("com_folk").capitalize(), Loc.t("ag_follow")], 5.0)

## Only release a neighbour picked during this errand. Leave other destinations alone.
func _firmas_release_guide() -> void:
	if track_pick == firmas.get("contact", ""):
		select_mission("auto", false, true)

func _firmas_late() -> void:
	_firmas_release_guide()
	firmas = null
	stats["firmas_fail"] = int(stats.get("firmas_fail", 0)) + 1
	Sfx.beep(196.0, 0.5, 3, -10.0, -80.0)
	begin_step(_idx("alberto"))
	hud.toast_warning(Loc.t("t_firmas_late"), 5.0)

## You ask somebody to sign. Those at the demonstration signed long ago and say so; anybody else answers once, yes
## or no as the plan has it, in their own words if they are somebody and from the common stock if they are not.
func _ask_signature(n) -> void:
	if track_pick == "npc:" + n.id:
		_firmas_release_guide()
	var who: String = generic_name(n)
	var fem: bool = n.voice.ends_with("_f")
	if n.id == "alberto" or n.id == "chiki":
		say(who, Loc.t("firma_" + n.id), n.voice)
		return
	if n.has_meta("protest"):
		say(who, Loc.speaker(Loc.t("firma_protest_" + String(n.get_meta("protest"))).pick_random(), fem), n.voice)
		return
	var key: int = n.get_instance_id()
	var asked: Dictionary = firmas["asked"]
	if asked.has(key):
		say(who, Loc.speaker(Loc.t(Loc.street_voice(n.id, "firma_again_si" if asked[key] else "firma_again_no")).pick_random(), fem), n.voice)
		return
	var yes: bool = _firma_yes()
	var nth: int = asked.values().count(yes)             # how many have said the same before (so the stock lines do not repeat)
	asked[key] = yes
	var line
	if n.id != "":
		line = Loc.t(("firma_si_" if yes else "firma_no_") + n.id)
	elif n.voice == "kid":
		line = Loc.t("firma_si_kid" if yes else "firma_no_kid")
	else:
		var stock: Array = Loc.t("firma_si" if yes else "firma_no")
		line = stock[nth % stock.size()]
	say(who, Loc.speaker(line, fem), n.voice, _signed.bind(yes))

func _signed(yes: bool) -> void:
	if firmas == null:
		return
	if not yes:
		Sfx.beep(233.0, 0.18, 1, -14.0, -40.0)
		return
	firmas["got"] += 1
	Sfx.jingle([659, 880], 0.08)
	_firmas_show()
	if firmas["got"] >= firmas["need"]:
		_firmas_release_guide()
		hud.toast(Loc.t("t_firmas_all"), 4.0, false, &"done")
		firmas = null
		_complete_step()
	else:
		hud.toast(Loc.t("t_firma") % [firmas["got"], firmas["need"]], 2.4, false, &"signature")

## the signatures are handed over: the mission is done, and from now on Alberto and La Chiki are people you know
## ...and Alberto pays you in something new: Puntos Cívicos. One for each signature and five more for the ones he has
## collected himself: ten, which is what it costs to make the bridge the town's (the next step). Whatever side
## missions you had already done are paid now as well.
func firmas_done() -> void:
	folk.meet("chiki")
	_protest_over = true
	money += 10                                  # (the ten euros out of his mother's tin)
	var need: int = int(steps[_idx("firmas")].get("need", 5))
	var owed: int = int(stats.get("pc_owed", 0))
	stats.erase("pc_owed")
	stats["pc_on"] = true
	pc += need + 5 + owed
	_refresh_counts()
	Sfx.jingle([659, 784, 1047, 1319], 0.1)
	var a = named["alberto"]
	var lines: Array = (Loc.t("alberto_pc") as Array).duplicate()
	if owed > 0:
		lines.append(Loc.t("alberto_pc_owed") % owed)
	lines.append(Loc.t("alberto_pc_go"))
	say(a.shown_name(), lines, a.voice, func():
		_complete_step()
		get_tree().create_timer(4.0).timeout.connect(func(): hud.toast(Loc.t("t_unlocked"), 4.5)))

## Every saffron flower -- the town's, and those hidden in special places by the hand-built sets -- floats, turns and
## has the halo of all that is picked up (pickups.gd dress; the user, 21 Nov 2026)
## The saffron of the streets. There are two kinds of saffron (the user, 23 Nov 2026, through Pretil: "Y internamente vamos
## a tener dos azafranes. Los escondidos que solo aparecen una vez por juego. Y los públicos que aparecerán
## aleatoriamente como hasta ahora y se regenerán cada 24 horas in-game en sitios diferentes"):
##   - the hidden ones are those with "hidden" (the special places'): one each per game, kept in stats.saffron_hidden
##     (_take_flower), and left alone here;
##   - the public ones are SAFFRON_N about the pavements and the residential streets. Each new day of the game
##     (day_n: at midnight, waking up, or a game loaded) all of them are spread again, those nobody picked too, and
##     somewhere else (SAFFRON_AWAY m or more from yesterday's).
const SAFFRON_N := 20            # (40 until 8 Dec 2026: the economy's review, «Vale a todo»)
const SAFFRON_AWAY := 15.0
var saffron_day := -1           # the day the public ones were last spread
var _saffron_at: Array = []     # where they were laid that day, the picked ones too (taken out of flowers, but still to be kept away from)

func _spread_saffron() -> void:          # (in the Modo Chavisca: the old ones taken away, no new ones)
	saffron_day = day_n
	var before: Array = _saffron_at.duplicate()
	_saffron_at.clear()
	for i in range(flowers.size() - 1, -1, -1):
		if flowers[i].get("hidden", false):
			continue
		before.append(flowers[i]["p"])
		if is_instance_valid(flowers[i]["node"]):
			flowers[i]["node"].queue_free()
		flowers.remove_at(i)
	near_flower = -1
	if chavisca:
		return
	var spots := MapData.segs.filter(func(s): return s.road["k"] != 0 or s.road["h"] == "residential")
	var made := 0
	var tries := 0
	while made < SAFFRON_N and tries < SAFFRON_N * 30:
		tries += 1
		var s = spots.pick_random()
		var u: Vector2 = (s.b - s.a).normalized()
		var fp: Vector2 = s.a + _perp(u) * minf(s.hw + 1.0, maxf(0.8, float(MapData.clr[s.na]) - 0.6)) * (1.0 if randf() < 0.5 else -1.0)
		if before.any(func(q): return (q as Vector2).distance_squared_to(fp) < SAFFRON_AWAY * SAFFRON_AWAY):
			continue
		var g := Node3D.new()
		g.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
		for k in range(5):
			g.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
		g.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
		g.position = Vector3(fp.x, MapData.foot(fp) + 0.15, fp.y) if AcerasAltasS.on(fp) else MapData.at(fp, 0.15)      # (on a high pavement, aceras_altas.gd: on its floor, not sunk under it)
		add_child(g)
		if pickups != null:
			pickups.dress(g)
		flowers.append({"node": g, "p": fp})
		_saffron_at.append(fp)
		made += 1

func _dress_flowers() -> void:
	if pickups == null:
		return
	for f in flowers:
		if is_instance_valid(f["node"]):
			pickups.dress(f["node"])

## the inherited house: a real street on the south-east edge of town, with a building right beside it
## The house you inherit is Calle de Alemania, 5 (casas.gd builds it: Catastro has the plot as bare ground, so it is
## ours to invent); Josefa lives across the street, at no. 12.
const HOME_DOOR := Vector2(36.7, -208.4)        # in front of its door
const JOSEFA_DOOR := Vector2(43.4, -204.6)      # in front of hers
func _pick_home() -> Dictionary:
	if MapData.houses.any(func(hd): return hd["id"] == "alemania_5"):
		return MapData.nearest_road(HOME_DOOR)
	var want := Vector2(640, 686)
	var best = null
	var bd := 1e12
	for s in MapData.segs:
		if s.road["h"] != "residential" or not MapData.drivable(s) or s.a.distance_to(s.b) < 18.0:
			continue
		var r: float = s.a.length()
		var room: float = float(MapData.clr[s.na])
		if r < 800.0 or r > 1150.0 or room < 3.0 or room > 7.0:
			continue
		var d: float = s.a.distance_squared_to(want)
		if d < bd:
			bd = d
			best = s
	if best == null:
		return MapData.nearest_road(MapData.poi("Divino Salvador"))
	return MapData.nearest_road((best.a + best.b) / 2.0)

## The door of your house takes you in (the user, 16 November 2026: "La puerta de nuestra casa pasará a ser un acceso a
## interiores"): its room is a set of its own (casa_dentro.gd), with the green arrow at the door (entradas.gd). Where
## the door is comes from the house as it is built (casas.gd: the front runs from its "o" along "u", the door a fifth of
## the way along; outwards is to the street).
func _build_casa() -> void:
	var hd = null
	for h in MapData.houses:
		if h["id"] == "alemania_5":
			hd = h
	if hd == null:
		return
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	var n := Vector2(-u.y, u.x)                                  # (to the street: where the road in front of it is)
	if n.dot((_start["p"] as Vector2) - o) < 0.0:
		n = -n
	var door: Vector2 = o + u * float(hd["len"]) * 0.2
	casa = _actor_code.scripts().CasaS.new()
	casa.build(self, world, door - n * 0.3, door + n * 1.4, atan2(n.x, n.y))

func _setup_places_and_actors() -> void:
	viaje = ViajeS.new()         # (the gates to the other towns, in whichever this is: viaje.gd)
	add_child(viaje)
	viaje.setup(self)
	if MapData.town != "":       # (a town to travel to: its streets, cars and neighbours, none of Madridejos's people or places: pueblo.gd)
		await preload("res://scripts/pueblo.gd").actors(self)
		return
	RecressS.prefetch()
	var church := MapData.poi("Divino Salvador")
	var coop: Vector2 = MapData.coop_point(MapData.coop.get("gate", 114.0), 0.0)        # on the avenue, in front of the cooperative's green gate
	var kiosk := MapData.poi("Kiosko")
	var plaza := MapData.poi("Plaza del Ayuntamiento")
	var townhall := MapData.poi("Ayuntamiento de")
	var tanatorio := MapData.poi("Tanatorio")
	var ferial := MapData.poi("Recinto Ferial")
	var mill := MapData.poi("Molino")
	_title_center = church
	_start = _pick_home()
	var su: Vector2 = _start["u"]
	places = {"coop": MapData.nearest_road(coop), "kiosk": MapData.nearest_road(kiosk), "tanatorio": MapData.nearest_road(tanatorio), "home": _start}
	# the wake's stop, its own place (the street one stays for the jobs and the rest): before the garden of the
	# Tanatorio's main door (fiambre.gd)
	places["tanatorio_puerta"] = places["tanatorio"].duplicate()
	var tan_stop: Vector2 = FiambreS.tan_door()[0]
	if tan_stop.distance_to(tanatorio) < 40.0:
		places["tanatorio_puerta"]["p"] = tan_stop
	var yard: Dictionary = places["coop"].duplicate()          # the pallet just inside the cooperative's gate
	var cu := Vector2(MapData.coop["u"][0], MapData.coop["u"][1]) if not MapData.coop.is_empty() else Vector2(0, -1)
	yard["p"] = MapData.coop_point(float(MapData.coop.get("gate", 114.0)), 17.5)
	yard["u"] = Vector2(-cu.y, cu.x)
	places["coop_yard"] = yard

	player = Chara.new()
	foot_cam = clampi(int(Settings.data.get("foot_cam", 0)), 0, 1)       # (through your own eyes on foot, if you left it so)
	player.set_down = true               # (out in the street: on a pavement the figure goes down to it, chara.gd _sink)
	add_child(player)
	player.setup(Creator.look(look_sel))
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	player.car_floor = car_floor_at              # (the player can stand on a car: chara.gd _stand)
	var home_side := -1.0 if (HOME_DOOR - (_start["p"] as Vector2)).dot(_perp(su)) < 0.0 else 1.0       # on the pavement in front of your own door
	player.p = _start["p"] + _perp(su) * home_side * minf(_start["seg"].hw + 1.0, maxf(1.0, MapData.side_room(_start) - 0.7))
	_home_pavement = player.p
	home_spot = player.p
	cam_yaw = atan2(su.x, su.y)
	_face = atan2(su.x, su.y)          # character creation looks along the street, where there is always room

	paca_car = _park_near(_start["p"], 9.0, "z15", 0xf4f4f0)
	_paca_boot = [paca_car.p, paca_car.h]        # (where it is put back when you go back to the title: _leave_game)
	_park_near(church, 9.0, "panda", 0x6fb7e6)
	_park_near(coop, -12.0, "panda", 0xf3e2b3)
	_park_near(mill, 6.0, "tractor", 0x3f8fd0)
	_park_near(ferial, 4.0, "tunero", 0x7d3fc4)
	_park_near(plaza, 14.0, "panda", 0x6fb7e6)
	_park_near(tanatorio, 10.0, "z15", 0xf4f4f0)
	var car_cols := [0x6fb7e6, 0x6fb7e6, 0xd9643a, 0x7fb069, 0xe6c229, 0xf4f4f0, 0xb23a3a, 0x8d99ae]
	var res := MapData.segs.filter(func(s): return s.hw >= PARK_HALF_ROAD and MapData.drivable(s) and s.a.length() < 1150.0)
	_park_near(coop, 16.0, "yondir", 0)
	_park_near(townhall, -9.0, "edison", 0xf4f4f0)
	_park_near(plaza, -22.0, "julietta", 0xd42027)
	# A single unattended local car. Reserve its bay before random parking.
	toti_movil = TotiMovilS.new()
	add_child(toti_movil)
	toti_movil.build()
	cars.append(toti_movil)
	# Give the loading board one chance after the first collision profiles.
	await _boot_breath(0.05)
	# Keep the former town density (about 52 random cars plus the named
	# ones). Retry rejected bays within the original 68 x 8 search budget.
	var parked := 0
	for i in range(68):
		if parked >= 52 or res.is_empty():
			break
		if i > 0 and i % 12 == 0:
			await _boot_breath(0.05 + 0.06 * i / 68.0)
		for attempt in 8:
			var edge = res.pick_random()
			var at: Vector2 = edge.a.lerp(edge.b, 0.5) if MapData.degree(edge.na) >= 3 else edge.a
			if not _ambient_parking_clear(at):
				continue
			if cars.any(func(c): return c.p.distance_to(at) < 9.0):
				continue
			if at.distance_to(_start["p"]) < 40.0:   # not on the doorstep of the house: that is where the story starts
				continue
			if MapData.garages.any(func(d): return Vector2(d["m"][0], d["m"][1]).distance_to(at) < 20.0):      # nor across a garage door
				continue
			if at.distance_to(PuenteS.AT) < 50.0:        # nor in the middle of the demonstration
				continue
			if world.sin_muebles.any(func(r): return r is Rect2 and (r as Rect2).has_point(at)):      # nor in a hand-built car park (world.sin_muebles: its own cars in its bays)
				continue
			if _ramp_lane(at):
				continue
			if _park_near(at, 2.0, _park_make(), 0, true) != null:
				parked += 1
				break

	var paca = _add_npc("paca", {"glasses": 2, "top": 7, "earrings": 5, "shirt": 0x7b5ea7, "hair": 0xd9d9de, "hat": "bun", "scale": 0.92}, "old_f", player.p)
	paca.p = player.p + su * 3.5
	paca.home = paca.p
	paca.still = true
	await _boot_breath(0.12)
	var loli = _make_npc("loli", {"top": 5, "hair_style": 15, "earrings": 1, "shirt": 0x7d8f3a, "hair": 0x2a1c14, "hat": "cap", "hat_color": 0x1f8a55, "emblem": 0xf2c230}, "adult_f", MapData.coop_point(float(MapData.coop.get("gate", 114.0)) - 4.9, 8.2))      # on the pavement, by the gate
	loli.still = true
	await _boot_breath()
	var eus = _add_npc("eusebio", {"face": 4, "top": 1, "build": 1.2, "shirt": 0xffffff, "hair": 0x2a1c14, "skin": 0xe9b58c}, "adult_m", places["kiosk"]["p"], -5.0)
	eus.still = true
	_add_npc("anselmo", {"glasses": 12, "hair_style": 10, "head_shape": 1, "brows": 14, "nose": 3, "ears": 3,
		"shirt": 0x222226, "hair": 0xcfcfd4, "hat": "collar"}, "priest", church, -8.0)
	_add_npc("ramirez", {"face": 1, "top": 1, "build": 1.12, "shirt": 0x3f6b45, "hair": 0x2a1c14, "hat": "tricorn"}, "adult_m", townhall)
	await _boot_breath()
	var maruja = _add_npc("maruja", {"earrings": 2, "pendant": 4, "top": 1, "shirt": 0xef8fa9, "hair": 0xb5651d, "hat": "bun"}, "adult_f", plaza, 7.0)
	maruja.still = true
	await _boot_breath()
	# Venancio at the Tanatorio's main door, at the garden's way in, facing out (the user, 9 Dec 2026: «junto con
	# Venancio dando vueltas por ahí»: his outings round the door, the bench and the hearse are in paseos.gd)
	var ven_post: Vector2 = FiambreS.tan_door()[1]
	var ven = _make_npc("venancio", {"glasses": 4, "build": 0.86, "shirt": 0x2b2b33, "hair": 0x111111, "hat": "tophat", "skin": 0xeadfd6}, "undertaker", ven_post) if ven_post.distance_to(tanatorio) < 40.0 \
		else _add_npc("venancio", {"glasses": 4, "build": 0.86, "shirt": 0x2b2b33, "hair": 0x111111, "hat": "tophat", "skin": 0xeadfd6}, "undertaker", places["tanatorio"]["p"], 5.0)
	if ven_post.distance_to(tanatorio) < 40.0:
		var ven_out: Vector2 = FiambreS.tan_out()
		ven.h = atan2(ven_out.x, ven_out.y)
	ven.still = true
	venancio = preload("res://scripts/venancio.gd").new(self,ven)
	await _boot_breath()
	_add_dolores()
	await _boot_breath()
	var heredia = preload("res://scripts/heredia.gd").new()
	add_child(heredia)
	heredia.setup(self)
	var julito = preload("res://scripts/julito.gd").new()
	add_child(julito)
	julito.setup(self,heredia)
	if world.parque_patos!=null:
		vecinos_patos = preload("res://scripts/vecinos_patos.gd").new()
		add_child(vecinos_patos)
		vecinos_patos.setup(self)
		gachitas = preload("res://scripts/gachitas.gd").new()
		add_child(gachitas)
		gachitas.setup(self)
	if world.climatizada!=null:
		var regulars = preload("res://scripts/gymbros.gd").new()
		add_child(regulars)
		regulars.setup(self)
		var swimmers = preload("res://scripts/natacion.gd").new()
		add_child(swimmers)
		swimmers.setup(self)
	verano = preload("res://scripts/historias_verano.gd").new()
	verano.setup(self)
	_add_nino_negro()
	await _boot_breath(0.19)
	feliciano = _actor_code.scripts().FelicianoS.new()
	feliciano.setup(self)
	await _boot_breath()
	foski = _actor_code.scripts().FoskiS.new()
	foski.setup(self)
	await _boot_breath()
	pochi = _actor_code.scripts().PochiS.new()
	pochi.setup(self)
	edut = _actor_code.scripts().EdutS.new()
	edut.setup(self)
	await _boot_breath()
	paseos.setup(self)
	mapa_vistas.setup(self)
	comunidad.setup(self)
	aceite_saltos.setup(self)
	apartes.setup(self)
	vasile = _actor_code.scripts().VasileS.new()
	vasile.setup(self)
	await _boot_breath()
	rufiano = _actor_code.scripts().RufianoS.new()
	rufiano.setup(self)
	ruta = _actor_code.scripts().RutaS.new()
	ruta.setup(self)
	await _boot_breath(0.25)
	perros = PerrosS.new()
	perros.setup(self)
	if MapData.town == "":
		preload("res://scripts/palmos.gd").spawn(self)
	var genaro_look :={"face": 6, "top": 6, "brows": 1, "shirt": 0x8a6a48, "hair": 0xe0e0e0, "hat": "beret", "skin": 0xe2ab80}
	if world != null and world.molino != null:      # (the mill built by hand: in its yard, where the curved path ends, facing the red door; Pretil)
		var miller = _make_npc("genaro", genaro_look, "old_m", MILLER_AT)
		var to_door: Vector2 = world.molino.door - MILLER_AT
		miller.h = atan2(to_door.x, to_door.y)
		miller.still = true
	else:                                            # (an old map: by the wall, on the street)
		_add_npc("genaro", genaro_look, "old_m", mill + Vector2(0, 9), 3.0)
	_add_npc("kevin", {"top": 4, "hair_style": 6, "shirt": 0xf2b632, "hair": 0x2a1c14, "scale": 0.68}, "kid", ferial)
	_add_npc("goat", {"shirt": 0xf4f1e8, "skin": 0xf4f1e8, "hair": null, "hat": "horns", "shoes": 0x3a3a3a, "scale": 0.8}, "goat", mill + Vector2(30, 20), -6.0)

	# day 2: Josefa lives a few doors along from Tía Paca; the V.I.P. shop is at Calle de Santa Ana 14
	await _boot_breath()
	var josefa = _add_npc("josefa", {"glasses": 1, "top": 7, "pendant": 3, "earrings": 5, "shirt": 0x4f7d8f, "hair": 0xe8e8ea, "hair_style": 1, "scale": 0.9, "brows": 0, "hat": "panoleta", "hat_color": 0x1b1b1f}, "old_f", JOSEFA_DOOR if _start["p"].distance_to(HOME_DOOR) < 12.0 else _start["p"] - su * 16.0, 0.0)
	josefa.still = true
	await _boot_breath()
	vip = _actor_code.scripts().VipShopS.new()
	add_child(vip)
	vip.build()
	_build_casa()
	places["vip"] = MapData.nearest_road(vip.out_spawn)
	await _boot_breath(0.30)
	var fonsi = _make_npc("vip", {"glasses": 2, "top": 2, "shirt": 0x2f6bb5, "hair": 0x2a1c14, "face": 1, "brows": 1, "hat": "cap", "hat_color": 0x26262b}, "adult_m", vip.keeper_spot)
	fonsi.still = true
	fonsi.h = PI
	_actor_mark()
	await _setup_bridge()
	_actor_mark("bridge")
	var henry = HenryS.new()                     # La Cocina de Henry, on the Calle de la Palma
	add_child(henry)
	henry.build()
	places["henry"] = MapData.nearest_road(henry.door)
	await _boot_breath(0.39)
	var cook = _make_npc("henry", {"shirt": 0xf4f1e8, "hair": 0x2a1c14, "face": 2, "brows": 1, "hat": "chef", "top": 1, "build": 1.14}, "adult_m", henry.spot)
	cook.still = true
	await _boot_breath()
	kebab = _actor_code.scripts().KebabS.new()                         # Kebab Luis, and Don Luis at his stove in an apron
	add_child(kebab)
	kebab.build(world, self)
	places["kebab"] = MapData.nearest_road(kebab.spot((kebab.GATE.x + kebab.GATE.y) / 2.0, 1.0))
	GachaSitiosS.add(self)                       # more gumball machines, the Tele Dürum's own, round the town (gacha_sitios.gd)
	# Don Luis, after a friend of the user's: stout ("hermoso"), dark hair pulled into a man bun going grey at the sides, a full beard,
	# black rectangular glasses, a black T-shirt under the red apron
	await _boot_breath()
	var luis = _make_npc("luis", {"shirt": 0x1c1b1f, "hair": 0x3a2c22, "canas": 4, "hair_style": 41, "face": 2, "brows": 2, "beard": 2, "glasses": 7, "top": 0, "build": 1.3, "skin": 0xf0c4a0}, "adult_m", kebab.keeper)
	luis.still = true
	luis.h = kebab.facing
	dress_luis(luis)
	luis.sync()
	await _boot_breath()
	clientes = _actor_code.scripts().ClientesS.new()
	clientes.setup(self, kebab)
	await _boot_breath()
	sabotaje = _actor_code.scripts().SabotajeS.new()
	add_child(sabotaje)
	sabotaje.setup(self)
	await _boot_breath()
	pintadas = _actor_code.scripts().PintadasS.new()
	add_child(pintadas)
	pintadas.setup(self)
	await _boot_breath()
	gacha = GachaS.new()
	add_child(gacha)
	gacha.setup(self)
	await _boot_breath()
	cuartel_coche = _actor_code.scripts().CuartelCocheS.new()
	add_child(cuartel_coche)
	cuartel_coche.setup(self)
	fiambre = FiambreS.new()
	add_child(fiambre)
	fiambre.setup(self)
	multiusos = _actor_code.scripts().MultiusosS.new()
	add_child(multiusos)
	multiusos.setup(self)
	await _boot_breath()
	ninos = _actor_code.scripts().NinosS.new()
	add_child(ninos)
	ninos.setup(self)
	await _boot_breath()
	chismes = _actor_code.scripts().ChismesS.new()
	add_child(chismes)
	chismes.setup(self)
	await _boot_breath()
	padron = _actor_code.scripts().PadronS.new()                       # (it goes into the HUD when its sheet comes up: padron.open)
	padron.setup(self)
	await _boot_breath()
	cartas = CartasS.new()                       # (the same: into the HUD when a letter's sheet comes up)
	cartas.setup(self)
	cartas.add_clerks()                          # Diurno and Nocturno Correa behind the post office's first window
	await _boot_breath()
	motin = _actor_code.scripts().MotinS.new()
	add_child(motin)
	motin.setup(self)
	await _boot_breath()
	derrape = _actor_code.scripts().DerrapeS.new()
	add_child(derrape)
	derrape.setup(self)
	await _boot_breath()
	limite = _actor_code.scripts().LimiteS.new()
	add_child(limite)
	limite.setup(self)
	await _boot_breath()
	llamadas = _actor_code.scripts().LlamadasS.new()
	add_child(llamadas)
	llamadas.setup(self)
	await _boot_breath()
	marcas = _actor_code.scripts().MarcasS.new()
	add_child(marcas)
	marcas.setup(self)
	await _boot_breath()
	entradas = _actor_code.scripts().EntradasS.new()
	add_child(entradas)
	entradas.setup(self)
	await _boot_breath(0.48)
	zonas = _actor_code.scripts().ZonasS.new()
	add_child(zonas)
	_actor_mark()
	await zonas.setup(self)
	_actor_mark("zonas")
	if _late_floor:
		# MapData watches the child count. A lazy audio node would invalidate the entire floor.
		zonas.prepare_wind()
	else:
		MapData.built_roots = [world, zonas]
	await _boot_breath(0.59)
	_actor_mark()
	recress = RecressS.new()
	add_child(recress)
	recress.setup(self)
	_actor_mark("recress")
	await _boot_breath()
	_actor_mark()
	luto = _actor_code.scripts().LutoS.new()                           # (before the rounds: the cemetery's spots for the unique ones are its)
	luto.setup(self)
	_actor_mark("luto")
	await _boot_breath()
	_actor_mark()
	fiesta = _actor_code.scripts().FiestaS.new()                       # (the party hall's night crowd; the rounds send the unique ones there too)
	fiesta.setup(self)
	_actor_mark("fiesta")
	if _split_groups:
		await _boot_breath()
		_actor_mark()
	eventos = _actor_code.scripts().EventosS.new()                     # (the Events and their clock: El Mercao' on Tuesdays; eventos.gd)
	eventos.setup(self)
	_actor_mark("events")
	await _boot_breath(0.68)
	arreglos = ArreglosS.new()
	arreglos.setup(self)
	await _boot_breath()
	rondas = _actor_code.scripts().RondasS.new()                       # (after recress and all places/named NPCs are built so every leisure zone exists)
	rondas.setup(self)
	await _boot_breath()
	pickups = _actor_code.scripts().PickupsS.new()
	add_child(pickups)
	pickups.setup(self)
	if perros != null:
		perros.spawn_vet_pickups()
	await _boot_breath()
	tomasa = _actor_code.scripts().TomasaS.new()
	tomasa.setup(self)
	await _boot_breath()
	pili = _actor_code.scripts().PiliS.new()
	pili.setup(self)
	await _boot_breath()
	fondo_casa = FondoCasaS.new()
	fondo_casa.setup(self)
	await _boot_breath()
	trabajos = _actor_code.scripts().TrabajosS.new()
	trabajos.setup(self)
	gasolina = _actor_code.scripts().GasolinaS.new()
	gasolina.setup(self)
	add_child(gasolina)
	autobuses = _actor_code.scripts().AutobusesS.new()
	autobuses.setup(self)
	add_child(autobuses)
	perchos = _actor_code.scripts().PerchosS.new()
	perchos.setup(self)
	add_child(perchos)
	petanca = preload("res://scripts/petanca.gd").new()
	petanca.setup(self)
	if world.paseo!=null and world.centro_dia!=null:
		maximiliano = preload("res://scripts/maximiliano.gd").new()
		maximiliano.setup(self)
	inaug = _actor_code.scripts().InaugS.new()
	inaug.setup(self)
	add_child(inaug)
	await _boot_breath()
	javi = _actor_code.scripts().JaviS.new()
	javi.setup(self)
	await _boot_breath()
	maxi = _actor_code.scripts().MaxiS.new()
	maxi.setup(self)
	lucia = _actor_code.scripts().LuciaS.new()
	lucia.setup(self)
	estanquera = _actor_code.scripts().EstanqueraS.new()
	estanquera.setup(self)
	mostrador = _actor_code.scripts().MostradorS.new()                 # (after the chinos', the Merkocarry's and the estanco's people)
	add_child(mostrador)
	mostrador.setup(self)
	await _boot_breath()
	manuela = _actor_code.scripts().ManuelaS.new()
	manuela.setup(self)
	await _boot_breath()
	fatima = _actor_code.scripts().FatimaS.new()
	fatima.setup(self)
	dalia = _actor_code.scripts().DaliaS.new()
	dalia.setup(self)
	kiko = _actor_code.scripts().KikoS.new()
	kiko.setup(self)
	await _boot_breath()
	taquilla = _actor_code.scripts().TaquillaS.new()
	taquilla.setup(self)
	await _boot_breath()
	tiendas_ropa = _actor_code.scripts().TiendasRopaS.new()
	tiendas_ropa.setup(self)
	await _boot_breath()
	koke = _actor_code.scripts().KokeS.new()
	koke.setup(self)
	await _boot_breath()
	marciano = _actor_code.scripts().MarcianoS.new()
	marciano.setup(self)
	if world.salud!=null and world.salud.dentro!=null:
		tiburcia = preload("res://scripts/tiburcia.gd").new()
		tiburcia.setup(self)
	await _boot_breath()
	sopiss_gente = _actor_code.scripts().SopissGenteS.new()
	sopiss_gente.setup(self)
	await _boot_breath()
	azafran = _actor_code.scripts().AzafranS.new()
	azafran.setup(self)
	await _boot_breath()
	semaforos = _actor_code.scripts().SemaforosS.new()
	semaforos.setup(self)
	await _boot_breath(0.76)
	fumar = _actor_code.scripts().FumarS.new()
	fumar.setup(self)
	await _boot_breath()
	rally = _actor_code.scripts().RallyS.new()
	add_child(rally)
	rally.setup(self)
	await _boot_breath()
	tokken = _actor_code.scripts().TokkenS.new()
	add_child(tokken)
	tokken.setup(self)
	ladrillazo = _actor_code.scripts().LadrillazoS.new()
	add_child(ladrillazo)
	ladrillazo.setup(self)
	canaston = _actor_code.scripts().CanastonS.new()
	add_child(canaston)
	canaston.setup(self)
	await _boot_breath()
	ajedrez = _actor_code.scripts().AjedrezS.new()
	add_child(ajedrez)
	ajedrez.setup(self)
	if not OS.get_cmdline_user_args().has("--tirones"):      # the hitch log (tirones.gd); the self-test's own hitch hunt times the parts itself
		tirones = _actor_code.scripts().TironesS.new()
		add_child(tirones)
		tirones.setup(self)
	for def in MapData.garages:                  # Talleres Valdeacero on the Paseo del Cristo, Errejota Taller on the Villacañas road
		var gar = GarageS.new()
		add_child(gar)
		gar.build(def)
		garages.append(gar)
		if gar.id == "valdeacero":
			taller = gar
	await _boot_breath()
	xandro = _actor_code.scripts().XandroS.new()
	xandro.setup(self)
	await _boot_breath()
	eco = _actor_code.scripts().EcoS.new()
	eco.setup(self)
	plataforma = _actor_code.scripts().PlataformaS.new()
	plataforma.setup(self)
	camara = _actor_code.scripts().CamaraS.new()
	camara.setup(self)
	dron = _actor_code.scripts().DronS.new()
	dron.setup(self)
	recadera.setup(self)
	juani = _actor_code.scripts().JuaniS.new()
	juani.setup(self)
	careta = CaretaS.new()
	careta.setup(self)
	trapos = _actor_code.scripts().TraposS.new(self)
	universidad = preload("res://scripts/universidad.gd").new(self)
	await _boot_breath()
	cacas = _actor_code.scripts().CacasS.new()
	cacas.setup(self)
	await _boot_breath()
	escenas = _actor_code.scripts().EscenasS.new()
	escenas.setup(self)
	await _boot_breath()
	rescate = _actor_code.scripts().RescateS.new()
	rescate.setup(self)
	add_child(rescate)
	await _boot_breath()
	apuestas = _actor_code.scripts().ApuestasS.new()
	apuestas.setup(self)
	tenis = _actor_code.scripts().TenisS.new()
	tenis.setup(self)
	hipoteca = preload("res://scripts/hipoteca.gd").new(self)
	asuntos = preload("res://scripts/asuntos.gd").new(self)
	nadie = preload("res://scripts/no_somos.gd").new(self)
	sencillo = preload("res://scripts/sencillo.gd").new(self)
	palmos = preload("res://scripts/por_dos_palmos.gd").new(self)
	ultima = preload("res://scripts/ultima.gd").new(self)
	_actor_mark()
	for spot in vip.crowd_spots:                  # the neighbours who turn up whenever there is a fight
		var fan = spawn_neighbour(spot, true, {}, true)
		fan.away = true
		fan.visible = false
		vip_crowd.append(fan)
		if vip_crowd.size() % 6 == 0:
			await _boot_breath()
	_actor_mark("vip")
	_boot_part(0.84)

	# anonymous neighbours, each with one of the standard voices and a look to match
	var walk := MapData.segs.filter(func(s): return (s.road["h"] == "residential" or s.road["h"] == "tertiary") and (s.a + Vector2(50, 0)).length() < 850.0)
	var walkers := NEIGHBOURS_LITE if Settings.lean() else NEIGHBOURS
	for i in range(walkers):
		var kind: int = NEIGHBOUR_MIX[i % NEIGHBOUR_MIX.size()]
		var n = _add_npc("", street_look(i), NEIGHBOUR_VOICES[kind], walk.pick_random().a, randf_range(-4.0, 4.0))
		n.lines_key = "generic"
		n.line_i = randi() % 1000
		n.display_name = str(kind)       # index into Loc "generic_names"
		n.set_meta("street_index",i)
		n.walker = i % 6 != 0            # most of them are out for a walk; a few just stand about
		n.wside = 1.0 if randf() < 0.5 else -1.0
		n.wspeed = randf_range(1.05, 1.5) * (0.8 if NEIGHBOUR_VOICES[kind].begins_with("old") else 1.0)
		if i % 6 == 5:
			await _boot_breath(0.84 + 0.15 * (i + 1) / walkers)
	_actor_mark("walkers")
	if MapData.town=="" and world.ies and world.paseo and world.plaza:
		pandillas = preload("res://scripts/pandillas.gd").new()
		pandillas.setup(self)

	# saffron flowers (the collectible): only on foot
	_spread_saffron()
	_actor_mark("saffron")
	call_deferred("_dress_flowers")

func _setup_markers() -> void:
	beacon = Node3D.new()
	beacon.add_child(Parts.holo_beacon(Color(0.32, 0.95, 0.16, 0.44), 4.5, 68.0, 1.0))         # green: what you are after is always green (the user, 16 Nov 2026; against the sky a bluer one went teal)
	beacon.visible = false
	add_child(beacon)
	# The guide: a great fat arrow over your head that cannot keep still, pointing the way down the street, and tipping
	# down to point AT the place when you are nearly on it. Under it, how far there is to go.
	arrow = Node3D.new()
	arrow_body = Node3D.new()
	arrow.add_child(arrow_body)
	var shape := PackedVector2Array([Vector2(-0.34, -1.0), Vector2(0.34, -1.0), Vector2(0.34, 0.1), Vector2(0.86, 0.1), Vector2(0.0, 1.15), Vector2(-0.86, 0.1), Vector2(-0.34, 0.1)])      # (x across, z along: it points +z)
	var thick := 0.42
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in [1.0, -1.0]:                     # top and bottom
		st.set_normal(Vector3(0, face, 0))
		for tri in [[0, 1, 2], [0, 2, 6], [5, 3, 4]]:
			var order: Array = tri if face > 0.0 else [tri[0], tri[2], tri[1]]
			for k in order:
				st.set_uv(Vector2(0.5 + shape[k].x * 0.5, (shape[k].y + 1.0) / 2.15))
				st.add_vertex(Vector3(shape[k].x, face * thick / 2.0, shape[k].y))
	for k in range(shape.size()):                # the sides
		var p0: Vector2 = shape[k]
		var p1: Vector2 = shape[(k + 1) % shape.size()]
		var out := Vector2(p1.y - p0.y, -(p1.x - p0.x)).normalized()
		st.set_normal(Vector3(out.x, 0, out.y))
		for v in [[p0, 0.5], [p1, -0.5], [p1, 0.5], [p0, 0.5], [p0, -0.5], [p1, -0.5]]:
			st.set_uv(Vector2(0.5 + (v[0] as Vector2).x * 0.5, ((v[0] as Vector2).y + 1.0) / 2.15))
			st.add_vertex(Vector3((v[0] as Vector2).x, float(v[1]) * thick, (v[0] as Vector2).y))
	var amesh := st.commit()
	var ash := Shader.new()
	ash.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform vec3 hot : source_color = vec3(0.62, 1.0, 0.42);\nuniform vec3 cool : source_color = vec3(0.08, 0.58, 0.2);\nuniform float hurry = 0.0;\nuniform float see = 1.0;\nvoid fragment() {\n\tfloat run = fract(UV.y * 2.0 - TIME * (1.6 + hurry * 2.4));\n\tfloat band = smoothstep(0.0, 0.12, run) * smoothstep(0.55, 0.43, run);\n\tvec3 c = mix(cool, hot, UV.y);\n\tc = mix(c, vec3(0.9, 1.0, 0.86), band * 0.55);\n\tc *= 0.86 + 0.14 * abs(NORMAL.y);\n\tALBEDO = c;\n\tALPHA = see;\n}\n"
	arrow_mat = ShaderMaterial.new()
	arrow_mat.shader = ash
	arrow_mat.render_priority = 1                # (drawn after its black rim, always: both are see-through, and in the wrong order the arrow came out black)
	var amain := MeshInstance3D.new()
	amain.mesh = amesh
	amain.material_override = arrow_mat
	amain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow_body.add_child(amain)
	var rim := StandardMaterial3D.new()          # its black outline: the same arrow a size bigger, seen from inside
	rim.albedo_color = Color(0.12, 0.08, 0.05)
	rim.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim.cull_mode = BaseMaterial3D.CULL_FRONT
	rim.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arrow_rim = rim
	var ahull := MeshInstance3D.new()
	ahull.mesh = amesh
	ahull.material_override = rim
	ahull.scale = Vector3(1.14, 1.3, 1.09)
	ahull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow_body.add_child(ahull)
	arrow_far = Label3D.new()
	arrow_far.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	arrow_far.font_size = 64
	arrow_far.pixel_size = 0.0075
	arrow_far.outline_size = 20
	arrow_far.modulate = Color(1.0, 0.95, 0.7)
	arrow_far.outline_modulate = Color(0.12, 0.08, 0.05)
	arrow_far.no_depth_test = true
	arrow_far.position = Vector3(0, -1.25, 0)
	arrow.add_child(arrow_far)
	arrow.visible = false
	add_child(arrow)

# ================= menus / flow =================
# ---------- menus ----------
func _goto(id: String) -> void:
	_active_menu().open(id)

func _open_settings(from: String) -> void:
	_menu_root = from
	menu.open("settings")

func _set_lang(to: String) -> void:
	Settings.data["lang"] = to
	Settings.apply()
	Settings.save()
	if si >= 0 and si < steps.size() and steps[si].has("obj") and phase != "title":
		hud.set_objective(_tag(), _coop_obj_text() if coop else Loc.t(_obj_free() if chavisca else ("gp_obj" if porton.pending() else steps[si]["obj"])))
		_refresh_counts()

## the next (or previous) way of scaling the 3D up, of those there are here
func _step_upscale(by: int) -> void:
	var n: int = Settings.upscalers()
	Settings.data["upscale"] = (mini(int(Settings.data["upscale"]), n - 1) + by + n) % n
	Settings.apply()
	Settings.save()

func _do_rebind(keycode: int, action: String) -> void:
	Controls.rebind(action, keycode)
	Settings.save()

func _start_rebind(action: String) -> void:
	menu.capture = _do_rebind.bind(action)

func _reset_keys() -> void:
	Controls.reset()
	Settings.save()

## the same picture of a button once, not once for each way it goes (a pad's stick stands for all four directions)
func _one_each(bb: String) -> String:
	var re := RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\]")
	var seen := {}
	var out := ""
	var at := 0
	for m in re.search_all(bb):
		var s := m.get_string()
		if not seen.has(s):
			out += bb.substr(at, m.get_start() - at) + s
			seen[s] = true
		at = m.get_end()
	out += bb.substr(at)
	return out.strip_edges()

func _plain(text: String, size := 17) -> Dictionary:
	return {"text": text, "plain": true, "size": size}

## everything the menu shows, page by page (see menu.gd)
func _menu_page(id: String) -> Dictionary:
	var items: Array = []
	var back := {"text": Loc.t("m_back"), "do": _goto.bind("main")}
	match id:
		"main":                                  # the two ways to play, each with its own saves (the user, 23 Nov 2026: "en vez de
			# Continuar y Nueva partida estas dos opciones estarán dentro de Modo Historia. Debajo de modo historia estará
			# Modo Chavisca")
			if actualiza != null and actualiza.available():      # (a newer version is out: its line stays here, whatever you answered)
				if actualiza.dl_state == "ready":
					items.append({"text": Loc.t("menu_update_ready") % actualiza.latest, "do": _goto.bind("update_dl")})
				else:
					items.append({"text": Loc.t("menu_update") % actualiza.latest, "do": _goto.bind("update")})
			if MapData.town == "":               # (a town to travel to is only for walking about, for now: no story, no co-op)
				items.append({"text": Loc.t("menu_story"), "do": _open_mode.bind(false)})
			items.append({"text": Loc.t("menu_chavisca"), "do": _open_mode.bind(true)})
			if MapData.town == "":
				items.append({"text": Loc.t("menu_coop"), "do": _goto.bind("coop")})
			items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("main")})
			items.append({"text": Loc.t("m_howto"), "do": _goto.bind("howto")})
			items.append({"text": Loc.t("m_credits"), "do": _goto.bind("credits")})
			items.append({"text": Loc.t("m_quit"), "do": _quit_app})
			return {"title": "", "sub": Loc.t("m_place"), "crest": true, "items": items, "foot": Loc.t("m_foot")}      # (no name on its plaque: it has just faded in and out over the town, the user, 14 Nov 2026)
		"lang_pick":                             # a new install: which language (_pick_language)
			for code in PICK_LANGUAGES:
				items.append({"text": PICK_LANGUAGES[code], "size": 37, "do": _lang_chosen.bind(code)})
			# (over the list, only the word of the one it is on, and it changes as you move: the user, 24 Dec 2026)
			var words := {"en": "Language", "ja": "言語", "it": "Lingua", "fr": "Langue"}
			var current := clampi(_active_menu().sel, 0, items.size() - 1)
			return {"title": words.get(PICK_LANGUAGES.keys()[current], "Idioma"), "items": items,
				"back": items[current]["do"]}
		"update":                                # a newer version is out (actualiza.gd)
			var sub_txt: String = Loc.t("upd_sub") % [actualiza.latest, actualiza.mine]
			if actualiza.asset_size > 0:
				sub_txt += "  (%d MB)" % maxi(1, int(round(actualiza.asset_size / 1048576.0)))
			if actualiza.can_auto_update():
				if actualiza.dl_state == "ready":
					items.append({"text": Loc.t("upd_install"), "do": _update_install})
					items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
				else:
					items.append({"text": Loc.t("upd_now"), "do": _update_now})
					items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
			else:
				items.append({"text": Loc.t("upd_store" if actualiza.by_store() and not actualiza.play else "upd_yes"), "do": _update_go})
				items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
			return {"title": Loc.t("upd_title"), "sub": sub_txt, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
		"update_dl":                             # downloading, verifying, ready to install, or failed
			if actualiza.dl_state == "ready":
				items.append({"text": Loc.t("upd_install"), "do": _update_install})
				items.append({"text": Loc.t("upd_later"), "do": _update_dismiss})
				return {"title": Loc.t("upd_ready_title"), "sub": Loc.t("upd_ready_sub") % actualiza.latest, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
			if actualiza.dl_state == "error":
				items.append({"text": Loc.t("upd_retry"), "do": _update_now})
				items.append({"text": Loc.t("upd_browser"), "do": _update_go})
				items.append({"text": Loc.t("m_back"), "do": _update_dismiss})
				return {"title": Loc.t("upd_err_title"), "sub": actualiza.dl_error, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
			items.append({"progress": actualiza.progress_ratio(), "text": actualiza.progress_text()})
			items.append({"text": Loc.t("upd_cancel"), "do": _update_cancel})
			return {"title": Loc.t("upd_dl_title") % actualiza.latest, "sub": Loc.t("upd_dl_sub"), "items": items, "back": _update_cancel, "foot": Loc.t("m_foot")}
		"update_go":                             # its download is open in the browser
			items.append({"text": Loc.t("upd_quit"), "do": _quit_app})
			items.append({"text": Loc.t("upd_stay"), "do": _update_dismiss})
			return {"title": Loc.t("upd_go_title"), "sub": Loc.t("upd_go_sub") % actualiza.latest, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
		"story", "chavisca":                     # Continuar (with a save of that mode) and Nueva partida
			if _any_save():
				items.append({"text": Loc.t("menu_continue"), "do": _goto.bind("slots")})
			items.append({"text": Loc.t("menu_new"), "do": _menu_new})
			items.append(back)
			return {"title": Loc.t("menu_story_t" if id == "story" else "menu_chavisca_t"), "sub": Loc.t("menu_story_sub" if id == "story" else "menu_chavisca_sub"),
				"items": items, "back": "main", "foot": Loc.t("m_foot")}
		"slots":
			for i in 3:
				items.append(_book_slot(i))
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(_mode_page())})
			return {"skin": "saves", "title": Loc.t("m_saves"), "items": items, "back": _mode_page(), "foot": Loc.t("m_foot")}
		"newslot":
			for i in range(3):
				items.append({"text": _slot_label(i), "do": _new_game.bind(i)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(_mode_page())})
			return {"title": Loc.t("m_overwrite"), "sub": Loc.t("m_overwrite_sub"), "items": items, "back": _mode_page(), "foot": Loc.t("m_foot")}
		"graphics", "graphics_adv":                  # everything that costs frames, one row each: the five everybody touches on
			# "graphics", the rest under Avanzados (the user, 23 Nov 2026: "Vamos a dejar Calidad, Resolución, Ventana,
			# Brillo y Filtro. Las demás opciones dentro de \"Avanzados\"")
			var adv: bool = id == "graphics_adv"
			var d: Dictionary = Settings.data
			var res: Vector2i = Settings.RESOLUTIONS[int(d["res"])]
			var cap: int = Settings.FPS_CAPS[int(d["fps"])]
			var row := func(label: String, value: String, key: String, count: int) -> Dictionary:
				return {"text": Loc.t(label), "value": value, "size": 19, "left": Settings.step.bind(key, -1, count), "right": Settings.step.bind(key, 1, count)}
			var pick := func(key: String, names: String) -> String:
				return (Loc.t(names) as Array)[int(d[key])]
			var flip := func(label: String, key: String) -> Dictionary:
				return {"text": Loc.t(label), "value": Loc.t("s_yes") if d[key] else Loc.t("s_no"), "size": 19, "left": Settings.toggle.bind(key), "right": Settings.toggle.bind(key)}
			if not adv:
				var now: int = Settings.preset()
				if Settings.lite:                  # (Matritellus Lite: Muy baja, always -- nothing to turn)
					items.append({"text": Loc.t("s_preset"), "value": "Lite", "size": 26})
				else:
					items.append({"text": Loc.t("s_preset"), "value": (Loc.t("s_presets") as Array)[now] if now >= 0 else Loc.t("s_custom"), "size": 26,
						"left": Settings.step_preset.bind(-1), "right": Settings.step_preset.bind(1)})
				if OS.has_feature("mobile") or Settings.phone_flag:
					# Only the vertical limit affects the 3D scale. The surface keeps the phone's aspect.
					items.append(row.call("s_res", "%dp" % res.y, "res", Settings.RESOLUTIONS.size()))
				else:
					items.append(row.call("s_res", "%d × %d" % [res.x, res.y], "res", Settings.RESOLUTIONS.size()))
					items.append(row.call("s_screen", pick.call("window", "s_windows"), "window", 3))
				items.append(row.call("s_bright", "%d %%" % roundi(Settings.BRIGHT[int(d.get("bright", 6))] * 100.0), "bright", Settings.BRIGHT.size()))
				items.append(row.call("s_filtro", pick.call("filtro", "s_filtro_v"), "filtro", 4))
				if not Settings.lite:              # the 3D drawn at 67..100 % of the chosen resolution (the user, 11 Dec 2026:
					# «Escala de render 3D debería estar en opciones gráficas antes de avanzado ... tipo Nitidez de imagen muy alta, alta, media»)
					items.append(row.call("s_nitidez", pick.call("scale", "s_nitidez_v"), "scale", Settings.SCALES.size()))
				for it in items:
					it["size"] = 26                  # (five rows: the big painted letters, like the other pages)
				if Settings.phone_pick >= 0:       # (a phone: the set its chip and memory call for, settings.gd phone_tier)
					items.append({"text": Loc.t("s_recomendado") % (Loc.t("s_presets") as Array)[Settings.phone_pick], "size": 19})
				items.append({"text": Loc.t("s_advanced"), "do": _goto.bind("graphics_adv")})
				items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
				return {"title": Loc.t("s_graphics").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
			if Settings.lite:                      # (Matritellus Lite: only what is not the graphics' own, which stay Muy baja)
				items.append(flip.call("s_vsync", "vsync"))
				items.append(row.call("s_fps", Loc.t("s_nolimit") if cap == 0 else str(cap), "fps", Settings.FPS_CAPS.size()))
				items.append(row.call("s_fisica", pick.call("fisica", "s_fisica_v"), "fisica", 2))
				items.append(flip.call("s_medidor", "medidor"))
				items.append({"text": Loc.t("m_back"), "do": _goto.bind("graphics"), "size": 21})
				return {"title": Loc.t("s_advanced").to_upper(), "items": items, "back": "graphics", "foot": Loc.t("m_foot_set")}
			items.append(flip.call("s_vsync", "vsync"))
			items.append(row.call("s_fps", Loc.t("s_nolimit") if cap == 0 else str(cap), "fps", Settings.FPS_CAPS.size()))
			items.append(row.call("s_shadows", pick.call("shadows", "s_shadow_v"), "shadows", 4))
			items.append(row.call("s_textures", pick.call("textures", "s_low_high"), "textures", 3))
			items.append(row.call("s_draw", pick.call("draw", "s_draw_v"), "draw", 4))
			items.append(row.call("s_fx", pick.call("fx", "s_fx_v"), "fx", 3))
			items.append(row.call("s_aa", pick.call("aa", "s_aa_v"), "aa", 3))
			items.append(flip.call("s_ssao", "ssao"))
			items.append(flip.call("s_glow", "glow"))
			items.append(row.call("s_luz", pick.call("luz", "s_luz_v"), "luz", 3))
			if foco_fx != null and foco_fx.can():      # (a phone has no such thing: desenfoque.gd)
				items.append(flip.call("s_foco", "foco"))
			items.append(flip.call("s_dynres", "dynres"))
			var ups: int = mini(int(d["upscale"]), Settings.upscalers() - 1)
			if Settings.upscalers() > 1:                  # (a phone has bilinear alone: no row to turn)
				items.append({"text": Loc.t("s_upscale"), "value": (Loc.t("s_upscale_v") as Array)[ups], "size": 19,
					"left": _step_upscale.bind(-1), "right": _step_upscale.bind(1)})
			items.append(flip.call("s_lod", "lod"))
			items.append(flip.call("s_occlusion", "occlusion"))
			items.append(flip.call("s_silent", "silent"))
			items.append(row.call("s_traffic", pick.call("traffic", "s_traffic_v"), "traffic", 2))
			items.append(row.call("s_gente", pick.call("gente", "s_gente_v"), "gente", 2))
			items.append(row.call("s_fisica", pick.call("fisica", "s_fisica_v"), "fisica", 2))
			items.append(flip.call("s_medidor", "medidor"))
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("graphics"), "size": 21})
			return {"title": Loc.t("s_advanced").to_upper(), "items": items, "back": "graphics", "foot": Loc.t("m_foot_set"), "window": 14}
		"settings":                                  # three pages: the graphics, the sound, and the playing itself (the user, 14 November 2026)
			items.append({"text": Loc.t("s_graphics"), "do": _goto.bind("graphics")})
			items.append({"text": Loc.t("s_sound"), "do": _goto.bind("sound")})
			items.append({"text": Loc.t("s_gameplay"), "do": _goto.bind("gameplay")})
			if actualiza != null and actualiza.by_store():
				items.append({"text": Loc.t("upd_store"), "do": actualiza.open_store})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(_menu_root)})
			return {"title": Loc.t("m_settings").to_upper(), "items": items, "back": _menu_root, "foot": Loc.t("m_foot_set")}
		"sound":
			var d: Dictionary = Settings.data
			for vol in [["s_master", "master"], ["s_music", "music"], ["s_sfx", "sfx"]]:
				items.append({"text": Loc.t(vol[0]), "value": "%d / 10" % int(d[vol[1]]), "volume": vol[1],
					"left": Settings.step.bind(vol[1], -1, 11), "right": Settings.step.bind(vol[1], 1, 11)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
			return {"title": Loc.t("s_sound").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
		"gameplay":
			var d: Dictionary = Settings.data
			var li: int = maxi(0, Loc.LANGS.find(String(d["lang"])))    # (es → en → ja, round and round)
			var nl: int = Loc.LANGS.size()
			items.append({"text": Loc.t("s_lang"), "value": Loc.t("s_lang_" + String(d["lang"])),
				"left": _set_lang.bind(Loc.LANGS[(li - 1 + nl) % nl]), "right": _set_lang.bind(Loc.LANGS[(li + 1) % nl])})
			items.append({"text": Loc.t("s_fov"), "value": "%d°" % int(d["fov"]),
				"left": Settings.nudge.bind("fov", -5, Settings.FOV[0], Settings.FOV[1]), "right": Settings.nudge.bind("fov", 5, Settings.FOV[0], Settings.FOV[1])})
			items.append({"text": Loc.t("s_temblor"), "value": Loc.t("s_yes") if d.get("temblor", true) else Loc.t("s_no"),
				"left": Settings.toggle.bind("temblor"), "right": Settings.toggle.bind("temblor")})      # (the video camera's hand: camara.gd)
			items.append({"text": Loc.t("s_autoguardado"), "value": Loc.t("s_yes") if d.get("autoguardado", true) else Loc.t("s_no"),
				"left": Settings.toggle.bind("autoguardado"), "right": Settings.toggle.bind("autoguardado")})      # (every two of the game's hours: _autosave_tick)
			items.append({"text": Loc.t("s_controls"), "do": _goto.bind("controls")})
			items.append({"text": Loc.t("s_dev"), "value": Loc.t("s_yes") if d.get("dev", false) else Loc.t("s_no"),
				"left": Settings.toggle.bind("dev"), "right": Settings.toggle.bind("dev")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
			return {"title": Loc.t("s_gameplay").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
		"dev":                                       # the developer's tools (dev_* below)
			var yes := func(on: bool) -> String: return Loc.t("s_yes") if on else Loc.t("s_no")
			items.append({"text": Loc.t("dev_fps"), "value": yes.call(hud.fps_label.visible), "left": _dev_fps, "right": _dev_fps, "size": 21})
			items.append({"text": Loc.t("dev_hud"), "value": yes.call(dev_hud_key), "left": _dev_hud_key, "right": _dev_hud_key, "size": 21})
			items.append({"text": Loc.t("dev_money"), "do": _dev_money, "size": 21})
			items.append({"text": Loc.t("dev_pc"), "do": _dev_pc, "size": 21})
			if anuncios != null and anuncios.on():      # (the phone's ads of today, three again: anuncios.gd)
				items.append({"text": Loc.t("dev_ads_reset"), "do": anuncios.dev_reset, "size": 21})
			items.append({"text": Loc.t("dev_minigames"), "do": _dev_minigames, "size": 21})
			items.append({"text": Loc.t("dev_heat"), "value": yes.call(not dev_no_heat), "left": _dev_heat, "right": _dev_heat, "size": 21})
			items.append({"text": Loc.t("dev_trust"), "value": yes.call(dev_trust), "left": _dev_trust_toggle, "right": _dev_trust_toggle, "size": 21})
			items.append({"text": Loc.t("dev_hour"), "do": _dev_hour, "size": 21})
			items.append({"text": Loc.t("dev_dia"), "do": _dev_go_open, "size": 21})
			items.append({"text": Loc.t("dev_mission"), "do": _goto.bind("dev_missions"), "size": 21})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause"), "size": 21})
			return {"title": Loc.t("m_dev").to_upper(), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"dev_dia":                                   # «Ir a día y hora»: the weekday, the hour, and go (dev_go)
			items.append({"text": Loc.t("dev_dia_dia"), "value": _dev_go_day_text(), "left": _dev_go_step_wd.bind(-1), "right": _dev_go_step_wd.bind(1), "size": 21})
			items.append({"text": Loc.t("dev_dia_hora"), "value": "%02d:00" % dev_go_h, "left": _dev_go_step_h.bind(-1), "right": _dev_go_step_h.bind(1), "size": 21})
			items.append({"text": Loc.t("dev_dia_ir"), "do": dev_go, "size": 21})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("dev"), "size": 21})
			return {"title": Loc.t("dev_dia").to_upper(), "items": items, "back": "dev", "foot": Loc.t("m_foot")}
		"dev_missions":
			items.append(_plain(Loc.t("dev_sec_main"), 15))
			for m in Missions.main_missions():
				items.append({"text": Loc.t(m["title"]), "do": _dev_jump.bind(int(m["first"])), "size": 19})
			for group in DEV_OTHERS:                 # every other mission (the user, 21 Nov 2026: "que incluya todas las misiones")
				items.append(_plain(Loc.t(group[0]), 15))
				for e in group[1]:
					items.append({"text": Loc.t(e[1]), "do": _dev_side.bind(e[0]), "size": 19})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("dev"), "size": 19})
			return {"title": Loc.t("dev_mission").to_upper(), "items": items, "back": "dev", "foot": Loc.t("m_foot"), "window": 14}
		"controls":
			for a in Controls.REBINDABLE:
				items.append({"text": Loc.t("k_" + a), "value": Controls.key_name(a), "do": _start_rebind.bind(a), "size": 22})
			items.append({"text": Loc.t("k_reset"), "do": _reset_keys, "size": 22})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("gameplay"), "size": 22})
			items.append(_plain(Controls.pad_text(Loc.t("k_pad")), 14))
			return {"title": Loc.t("k_title"), "sub": Loc.t("k_sub"), "items": items, "back": "gameplay", "foot": ""}
		"howto":                                  # (the user, 7 Dec 2026: "ahora mismo solo hay botones y texto tirados por ahí")
			var lines: Array = []
			var parts: Array = Loc.t("howto")
			if Touch.on:
				lines.append({"gestures": Loc.t("howto_touch")})
				lines.append_array(parts)
			else:
				if not parts.is_empty():
					lines.append(parts[0])
				lines.append("")
				lines.append({"head": Loc.t("howto_controls"), "sub": Loc.t("howto_dev_pad" if Controls.pad else "howto_dev_kb")})
				var rows: Array = []
				for r in Loc.t("howto_keys"):
					rows.append([_one_each(String(r[1] if Controls.pad else r[0])), String(r[3] if Controls.pad and r.size() > 3 else r[2])])      # (a 4th text: the pad's own words)
				lines.append({"table": rows})
				for k in range(1, parts.size()):
					lines.append("")
					lines.append(parts[k])
			items.append({"scroll": lines, "plain": true, "width": 820, "height": 470})      # (in a box that scrolls, as the credits: menu.gd _scroll_text)
			items.append(back)
			return {"title": Loc.t("howto_title"), "items": items, "back": "main"}
		"credits":                                # (one box that scrolls, headings over their text: menu.gd _scroll_text)
			items.append({"scroll": Loc.credits(), "plain": true, "width": 800, "height": 390})
			items.append(back)
			return {"title": Loc.t("credits_title"), "crest": true, "items": items, "back": "main"}
		"choice":
			var opts: Array = _choice.get("options", [])
			for k in range(opts.size()):
				if (opts[k][1] as Callable).is_valid():
					items.append({"text": opts[k][0], "do": _choose.bind(k)})
				else:
					items.append(_plain(opts[k][0], 20))
			if _choice.get("by_phone",false) and hud.phone_panel != null and hud.phone_panel.active:
				return {"title":_choice.title,"items":items,"skin":"barrudo","handset":hud.phone_panel}
			return {"title": _choice.get("title", ""), "items": items, "foot": Loc.t("m_foot")}
		"log", "log_side", "log_bg", "log_games":
			var book := _agenda_page(id)
			book.news = NovedadesS.new(self, MISIONES, book)
			return book
		"com_folk", "com_places", "log_gacha", "log_radio", "com_eventos", "com_motes", "com_diario", "com_misc", "log_folk":
			var book := _comunidad_page("com_folk" if id == "log_folk" else id)
			book.news = NovedadesS.new(self, AGENDA)
			return book
		"premium":                              # the ads and the ad-free version, in a window of their own (anuncios.gd)
			if anuncios != null and anuncios.on():
				return anuncios.page()
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": "", "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"minijuegos":
			var games := []
			items.append_array(_minigame_items(games))
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title":Loc.t("m_minigames"),"items":items,"games":games,"back":"pause","foot":Loc.t("mg_help")}
		"pause":
			items.append({"text": Loc.t("m_resume"), "do": _close_pause})
			if coop:
				var is_split: bool = coop_local != null and coop_local.active
				items.append({"text": Loc.t("m_minigames"), "do": _goto.bind("minijuegos")})
				if not is_split:
					var p_cnt: int = 1 + (coop_mgr.peers.size() if coop_mgr != null else 0)
					items.append({"text": Loc.t("coop_players_btn") % [p_cnt, CoopNetS.MAX_PEERS], "do": _goto.bind("coop_players")})
					items.append({"text": Loc.t("coop_chat_btn"), "do": _goto.bind("coop_chat")})
				items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
				if comunidad.has_agenda():
					items.append({"text": Loc.t("m_comunidad"), "do": _goto.bind("com_folk"), "unread": not NovedadesS.new(self, AGENDA).pending.is_empty()})
				var prem_c: Dictionary = anuncios.pause_item() if anuncios != null else {}      # («Premium»: anuncios.gd)
				if not prem_c.is_empty():
					items.append(prem_c)
				items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("pause")})
				if Settings.data.get("dev", false):
					items.append({"text": Loc.t("m_dev"), "do": _goto.bind("dev")})
				if rescate != null and rescate.can():
					items.append({"text": Loc.t("m_stuck"), "do": _stuck})
				items.append({"text": Loc.t("m_bug"), "do": report_bug})
				items.append({"text": Loc.t("coop_leave"), "do": _goto.bind("quit_confirm")})
				var csub := ""
				if is_split:
					csub = Loc.t("coop_split_badge") % coop_local.player_count
				elif coop_mgr != null:
					csub = "%s: %s" % [Loc.t("coop_room_code"), coop_mgr.room_code if coop_mgr.room_code != "" else Loc.t("coop_offline")]
				return _pause_page(items,csub)
			if chavisca:                         # (no Agenda in the Modo Chavisca: its minigames, on a page of their own)
				if MapData.town == "":           # (Madridejos's: none in a town to travel to)
					items.append({"text": Loc.t("m_minigames"), "do": _goto.bind("minijuegos")})
			else:
				items.append({"text": Loc.t("m_log"), "do": _goto.bind("log"), "unread": not NovedadesS.new(self, MISIONES).pending.is_empty()})
			if comunidad.has_agenda():               # (Tía Paca's, from the first talk; in the Golismeo from the start: comunidad.gd)
				items.append({"text": Loc.t("m_comunidad"), "do": _goto.bind("com_folk"), "unread": not NovedadesS.new(self, AGENDA).pending.is_empty()})
			items.append({"text": Loc.t("m_save"), "do": _pause_save})
			var prem: Dictionary = anuncios.pause_item() if anuncios != null else {}          # («Premium»: anuncios.gd)
			if not prem.is_empty():
				items.append(prem)
			items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("pause")})
			if Settings.data.get("dev", false):
				items.append({"text": Loc.t("m_dev"), "do": _goto.bind("dev")})
			if rescate != null and rescate.can():     # (stuck somewhere: 112 and the helicopter, rescate.gd)
				items.append({"text": Loc.t("m_stuck"), "do": _stuck})
			items.append({"text": Loc.t("m_bug"), "do": report_bug})
			items.append({"text": Loc.t("m_quit"), "do": _goto.bind("quit_confirm")})
			return _pause_page(items,"")
		"coop":
			var csub := ""
			if coop_mgr.status == "connecting":
				csub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				csub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_create_btn"), "do": _coop_enter_create})
			items.append({"text": Loc.t("coop_join_btn"), "do": _coop_enter_join})
			items.append({"text": Loc.t("coop_split_btn"), "do": _coop_open_local_lobby})
			items.append({"text": Loc.t("m_settings"), "do": _goto.bind("coop_settings")})
			items.append(back)
			return {"title": Loc.t("menu_coop_t"), "sub": csub, "items": items, "back": "main", "foot": Loc.t("m_foot")}
		"coop_split":
			var sp_n: int = coop_mgr.split_players
			if OS.get_name() == "Android":
				items.append(_plain(Loc.t("coop_split_android_warn"), 16))
			items.append({"text": Loc.t("coop_split_start") % sp_n, "do": _coop_start_split})
			items.append({"text": Loc.t("coop_split_count") % sp_n, "do": func():
				coop_mgr.split_players = 2 if coop_mgr.split_players >= 4 else (coop_mgr.split_players + 1)
				coop_mgr.save_profile()
				menu.rebuild()})
			items.append({"text": Loc.t("coop_p1_char_btn") % coop_mgr.profile_name, "do": _goto.bind("coop_char")})
			for s in range(2, sp_n + 1):
				var lbl: String = (Loc.t("coop_p2_char_btn") % coop_mgr.local_name(2)) if s == 2 else (Loc.t("coop_px_char_btn") % [s, coop_mgr.local_name(s)])
				items.append({"text": lbl, "do": (func(slot_i: int):
					_coop_char_slot = slot_i
					_goto("coop_char_p2" if slot_i == 2 else "coop_char_local")).bind(s)})
			items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			var sp_sub: String = coop_local.devices_summary(sp_n) if coop_local != null else ""
			return {"title": Loc.t("coop_split_t"), "sub": sp_sub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_host":
			var hsub: String = Loc.t("coop_create_sub")
			if coop_mgr.status == "connecting":
				hsub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				hsub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_host_relay"), "do": _coop_host_relay_flow})
			items.append({"text": Loc.t("coop_host_lan"), "do": _coop_host_lan_flow})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_create_t"), "sub": hsub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_join":
			var jsub: String = Loc.t("coop_join_sub")
			if coop_mgr.status == "connecting":
				jsub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				jsub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_join_code"), "do": _coop_join_code})
			items.append({"text": Loc.t("coop_join_lan"), "do": func():
				coop_mgr.start_lan_scan()
				_goto("coop_lan")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_join_t"), "sub": jsub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_lan":
			var found: Array = coop_mgr.scan_lan_rooms()
			if found.is_empty():
				items.append(_plain(Loc.t("coop_lan_none"), 18))
			else:
				for rm in found:
					var lbl := "%s (%s · %d/%d)" % [rm["name"], rm["addr"], rm["players"], rm["max"]]
					items.append({"text": lbl, "do": _coop_join_direct.bind(rm["addr"])})
			items.append({"text": Loc.t("coop_refresh"), "do": func(): menu.rebuild()})
			items.append({"text": Loc.t("coop_direct_ip"), "do": _coop_join_ip_prompt})
			items.append({"text": Loc.t("m_back"), "do": func():
				coop_mgr.stop_lan_scan()
				_goto("coop_join")})
			var lan_sub: String = Loc.t("coop_lan_sub")
			if coop_mgr.status == "connecting":
				lan_sub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				lan_sub = coop_mgr.status_msg
			return {"title": Loc.t("coop_join_lan").to_upper(), "sub": lan_sub, "items": items, "back": func():
				coop_mgr.stop_lan_scan()
				_goto("coop_join"), "foot": Loc.t("m_foot")}
		"coop_char":
			items.append({"text": Loc.t("coop_char_edit"), "do": func():
				_coop_after_char = "coop"
				_coop_edit_character(1)})
			var imports: Array = coop_mgr.import_slots()
			for imp in imports:
				items.append({"text": Loc.t("coop_char_import") % imp["label"], "do": _coop_import_char.bind(imp, 1)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_char_t"), "sub": "%s: %s" % [Loc.t("coop_you"), coop_mgr.profile_name], "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_char_p2", "coop_char_local":
			if id == "coop_char_p2":
				_coop_char_slot = 2
			var edit_slot: int = clampi(_coop_char_slot, 2, 4)
			items.append({"text": Loc.t("coop_char_edit"), "do": func():
				_coop_after_char = "coop_split"
				_coop_edit_character(edit_slot)})
			var imports2: Array = coop_mgr.import_slots()
			for imp2 in imports2:
				items.append({"text": Loc.t("coop_char_import") % imp2["label"], "do": _coop_import_char.bind(imp2, edit_slot)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop_split")})
			var c_title: String = Loc.t("coop_char_p2_t") if edit_slot == 2 else (Loc.t("coop_char_px_t") % edit_slot)
			return {"title": c_title, "sub": "%s: %s" % [Loc.t("coop_you"), coop_mgr.local_name(edit_slot)], "items": items, "back": "coop_split", "foot": Loc.t("m_foot")}
		"coop_settings":
			items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
			items.append({"text": Loc.t("coop_relay_btn"), "do": _coop_edit_relay})
			items.append({"text": Loc.t("coop_relay_reset_btn"), "do": _coop_reset_relay})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_settings_t"), "sub": "Relay: %s" % coop_mgr.relay_url, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_cfg":
			var can_edit: bool = (not coop) or (coop_local != null and coop_local.active) or (coop_mgr != null and coop_mgr.is_host)
			var c: Dictionary = coop_mgr.cfg
			var hr_vals := [9.5, 13.0, 17.5, 22.5]
			var hr_names := ["coop_hr_0", "coop_hr_1", "coop_hr_2", "coop_hr_3"]
			var cur_hr := 0
			var best_hd := INF
			for hi in range(hr_vals.size()):
				var d := absf(float(c.get("hour", 10.0)) - float(hr_vals[hi]))
				if d < best_hd:
					best_hd = d
					cur_hr = hi
			if can_edit:
				items.append({"text": Loc.t("coop_cfg_police"), "value": Loc.t("s_on" if bool(c.get("police", false)) else "s_off"),
					"left": func(): _coop_toggle_cfg("police"), "right": func(): _coop_toggle_cfg("police")})
				items.append({"text": Loc.t("coop_cfg_ff"), "value": Loc.t("s_on" if bool(c.get("friendly_fire", true)) else "s_off"),
					"left": func(): _coop_toggle_cfg("friendly_fire"), "right": func(): _coop_toggle_cfg("friendly_fire")})
				items.append({"text": Loc.t("coop_cfg_clock"), "value": Loc.t("coop_clk_run" if int(c.get("clock_speed", 1)) == 1 else "coop_clk_stop"),
					"left": func(): _coop_cycle_clock(), "right": func(): _coop_cycle_clock()})
				items.append({"text": Loc.t("coop_cfg_hour"), "value": Loc.t(hr_names[cur_hr]),
					"left": func(): _coop_cycle_hour(hr_vals, -1), "right": func(): _coop_cycle_hour(hr_vals, 1)})
				items.append({"text": Loc.t("coop_cfg_rain"), "value": Loc.t("s_on" if bool(c.get("rain", false)) else "s_off"),
					"left": func(): _coop_toggle_cfg("rain"), "right": func(): _coop_toggle_cfg("rain")})
				items.append({"text": Loc.t("coop_cfg_money"), "value": Loc.t("s_on" if bool(c.get("free_money", true)) else "s_off"),
					"left": func(): _coop_toggle_cfg("free_money"), "right": func(): _coop_toggle_cfg("free_money")})
			else:
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_police"), Loc.t("s_on" if bool(c.get("police", false)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_ff"), Loc.t("s_on" if bool(c.get("friendly_fire", true)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_clock"), Loc.t("coop_clk_run" if int(c.get("clock_speed", 1)) == 1 else "coop_clk_stop")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_hour"), Loc.t(hr_names[cur_hr])], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_rain"), Loc.t("s_on" if bool(c.get("rain", false)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_money"), Loc.t("s_on" if bool(c.get("free_money", true)) else "s_off")], 20))
			var cfg_back := "pause" if coop else "coop_settings"
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(cfg_back)})
			return {"title": Loc.t("coop_cfg_t"), "sub": Loc.t("coop_cfg_host_only" if not can_edit else "coop_cfg_sub"), "items": items, "back": cfg_back, "foot": Loc.t("m_foot")}
		"coop_players":
			items.append(_plain("%s (%s)" % [coop_mgr.profile_name, Loc.t("coop_you")], 20))
			if coop_mgr.peers.is_empty():
				items.append(_plain(Loc.t("coop_no_peers"), 17))
			else:
				for pid in coop_mgr.peers:
					var pd: Dictionary = coop_mgr.peers[pid]
					var where_lbl := ""
					var pset := String(pd.get("set", ""))
					if pset != "":
						where_lbl = " (" + Loc.t(pset) + ")"
					items.append({"text": "%s%s — %s" % [pd["name"], where_lbl, Loc.t("coop_track_peer")], "do": func():
						select_mission("coop:" + str(pid), false)
						_close_pause()})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": Loc.t("coop_players_t"), "sub": "%s: %s" % [Loc.t("coop_room_code"), coop_mgr.room_code], "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"coop_chat":
			for ck in CoopNetS.CHAT_KEYS:
				var line := String(Loc.t(ck))
				items.append({"text": line, "do": func():
					coop_mgr.send_chat(ck)                 # (the key: each game says it in its own language)
					_close_pause()})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": Loc.t("coop_chat_t"), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"quit_confirm":                          # (going on first, the main menu next, quitting last: the user, 28 Nov 2026, "Volver al menú principal cierra el juego" -- the rows overlap, and the one over it was "Salir del juego")
			items.append({"text": Loc.t("m_quit_stay"), "do": _goto.bind("pause")})
			items.append({"text": Loc.t("m_quit_menu"), "do": _quit_to_menu})
			items.append({"text": Loc.t("m_quit_game"), "do": _quit_app})
			return {"title": Loc.t("coop_leave" if coop else "m_quit"), "sub": Loc.t("m_quit_confirm"), "items": items, "back": "pause", "foot": Loc.t("m_foot"), "skin": "tablon"}
	return {"title": "", "items": [back]}

## the story or the Modo Chavisca: from here on the saves are that mode's
func _open_mode(free: bool) -> void:
	chavisca = free
	menu.open(_mode_page())

func _mode_page() -> String:
	return "chavisca" if chavisca else "story"

func _coop_toggle_cfg(key: String) -> void:
	var nc: Dictionary = coop_mgr.cfg.duplicate()
	nc[key] = not bool(nc.get(key, false))
	coop_mgr.apply_cfg(nc, true)

func _coop_cycle_clock() -> void:
	var nc: Dictionary = coop_mgr.cfg.duplicate()
	nc["clock_speed"] = 0 if int(nc.get("clock_speed", 1)) == 1 else 1
	coop_mgr.apply_cfg(nc, true)

func _coop_cycle_hour(vals: Array, step: int) -> void:
	var cur := float(coop_mgr.cfg.get("hour", 10.0))
	var best := 0
	var bd := INF
	for i in range(vals.size()):
		var d := absf(cur - float(vals[i]))
		if d < bd:
			bd = d
			best = i
	var nxt: float = float(vals[posmod(best + step, vals.size())])
	coop_mgr.apply_hour_now(nxt)

## Co-op: where each player starts, spread along the pavement of your street instead of all on one spot (the user,
## 5 Dec 2026: «quitamos el ajuste de Alemania 5, que los jugadores spawneen en distintos puntos de la calle»):
## 0 is in front of your door, then COOP_SPREAD m one way, as far the other, twice as far one way...
const COOP_SPREAD := 9.0
func coop_street_spot(k: int) -> Vector2:
	if k <= 0:
		return _home_pavement
	var r := MapData.nearest_road(_home_pavement, true)
	if r.is_empty():
		return _home_pavement
	var u: Vector2 = r["u"]
	var off: float = COOP_SPREAD * float((k + 1) >> 1) * (1.0 if k % 2 == 1 else -1.0)
	return _pavement(_home_pavement + u * off)

func _coop_return_to_menu(page: String) -> void:
	_leave_game()
	_cancel_title_seq(true)
	phase = "title"
	_title_pan = 0.0
	hud.fade.modulate.a = 0.0
	menu.open(page)

func _coop_enter_create() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_after_char = ""
	_coop_pending_arg = ""
	if coop_mgr != null and coop_mgr.status == "error":
		coop_mgr.status = ""
		coop_mgr.status_msg = ""
	menu.open("coop_host")

func _coop_enter_join() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_after_char = ""
	_coop_pending_arg = ""
	if coop_mgr != null and coop_mgr.status == "error":
		coop_mgr.status = ""
		coop_mgr.status_msg = ""
	menu.open("coop_join")

func _coop_host_relay_flow() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	_coop_after_char = "__host_relay__"
	_coop_edit_character(1)

func _coop_host_lan_flow() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	_coop_after_char = "__host_lan__"
	_coop_edit_character(1)

func _coop_open_local_lobby() -> void:
	_cancel_title_seq(true)
	menu.close()
	coop_lobby.open(Controls.last_input_dev, _coop_lobby_start, _coop_lobby_cancel)

func _coop_lobby_start(devs: Array) -> void:
	if coop_mgr != null:
		coop_mgr.split_players = clampi(devs.size(), 2, 4)
	_coop_split_devs = devs.duplicate()
	_coop_split_total = devs.size()
	_coop_pending_arg = ""
	_coop_after_char = "__split_launch__"
	_coop_edit_character(1)

func _coop_lobby_cancel() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	menu.open("coop")

func _coop_cancel_creator() -> void:
	var prev_after := _coop_after_char
	var was_split := _coop_split_total > 1
	_coop_editing_char = false
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_editing_slot = 1
	_coop_after_char = ""
	_coop_pending_arg = ""
	hud.hide_creator()
	_hide_easel()
	if was_split:
		_leave_game()
		_cancel_title_seq(true)
		phase = "title"
		_title_pan = 0.0
		hud.fade.modulate.a = 0.0
		_coop_open_local_lobby()
		return
	var back_page := "coop"
	if prev_after in ["__host_relay__", "__host_lan__"]:
		back_page = "coop_host"
	elif prev_after == "__join_code__":
		back_page = "coop_join"
	elif prev_after == "__join_direct__":
		back_page = "coop_lan"
	_coop_return_to_menu(back_page)

func _coop_host_relay() -> void:
	coop_mgr.host_relay(coop_mgr.relay_url, _coop_start_world)
	menu.rebuild()

func _coop_host_lan() -> void:
	var p: int = coop_mgr.host_direct(CoopNetS.DEFAULT_PORT, _coop_start_world)
	if p < 0:
		menu.rebuild()

func _coop_join_code() -> void:
	coop_ui.open(Loc.t("coop_join_t"), Loc.t("coop_code_hint"), coop_mgr.last_code, 8, true, func(code: String):
		if code == "":
			return
		_coop_split_total = 0
		_coop_split_devs = []
		_coop_pending_arg = code
		_coop_after_char = "__join_code__"
		_coop_edit_character(1))

func _coop_join_code_now(code: String) -> void:
	coop_mgr.join_relay(coop_mgr.relay_url, code, _coop_start_world)
	menu.rebuild()

func _coop_join_direct(addr: String) -> void:
	coop_mgr.stop_lan_scan()
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = addr
	_coop_after_char = "__join_direct__"
	_coop_edit_character(1)

func _coop_join_direct_now(addr: String) -> void:
	coop_mgr.stop_lan_scan()
	coop_mgr.join_direct(addr, _coop_start_world)
	menu.rebuild()

func _coop_join_ip_prompt() -> void:
	coop_ui.open(Loc.t("coop_direct_ip"), Loc.t("coop_ip_hint"), coop_mgr.direct_ip, 64, false, func(addr: String):
		if addr == "":
			return
		_coop_join_direct(addr))

func _coop_edit_relay() -> void:
	coop_ui.open(Loc.t("coop_relay_btn"), Loc.t("coop_relay_hint"), coop_mgr.relay_url, 128, false, func(url: String):
		if url.strip_edges() == "":
			_coop_reset_relay()
			return
		coop_mgr.relay_url = CoopNetS._normalize_ws_url(url)
		coop_mgr.save_profile()
		menu.rebuild())

func _coop_reset_relay() -> void:
	coop_mgr.relay_url = CoopNetS.DEFAULT_RELAY_URL
	coop_mgr.save_profile()
	if hud != null:
		hud.toast(Loc.t("coop_relay_reset_ok"), 2.5, true)
	menu.rebuild()

func _coop_start_split(assigned_devs: Array = []) -> void:
	coop_mgr.disconnect_net()
	coop_mgr.is_host = true
	var use_devs: Array = assigned_devs if not assigned_devs.is_empty() else _coop_split_devs
	var cnt: int = clampi(use_devs.size() if not use_devs.is_empty() else coop_mgr.split_players, 2, 4)
	coop_mgr.split_players = cnt
	_coop_start_world()
	if coop_local != null:
		coop_local.start(cnt, use_devs)
	hud.set_objective(_tag(), _coop_obj_text())

func _coop_edit_character(slot := 1) -> void:
	_cancel_title_seq(true)
	_coop_editing_char = true
	_coop_editing_slot = slot
	menu.close()
	hud.ov_logo.visible = false
	hud.hide_overlay()
	hud.fade.modulate.a = 0.0
	look_sel = coop_mgr.local_look_sel(slot)
	_apply_look()
	_start_creator()

func _coop_import_char(slot_info: Dictionary, slot := 1) -> void:
	var nm := String(slot_info["name"]).substr(0, 16)
	var lk: Array = (slot_info["look"] as Array).duplicate()
	coop_mgr.set_local_profile(slot, nm, lk)
	hud.toast(Loc.t("coop_char_imported") % coop_mgr.local_name(slot), 3.0, true)
	menu.open("coop_split" if slot >= 2 else "coop")

func _coop_obj_text() -> String:
	if coop_local != null and coop_local.active:
		return "%s\n%s" % [(Loc.t("coop_split_badge") % coop_local.player_count), Loc.t("obj_coop_mode")]
	if coop_mgr != null and coop_mgr.room_code != "":
		return "%s: %s\n%s" % [Loc.t("coop_room_code"), coop_mgr.room_code, Loc.t("obj_coop_mode")]
	return Loc.t("obj_coop_mode")

func _coop_start_world() -> void:
	entreno_moto.close(self, false, false)
	if pandillas:
		pandillas.reset()
	_cancel_title_seq(true)
	coop = true
	recadera.reset()
	chavisca = true
	coop_mgr.active = true
	menu.close()
	hud.ov_logo.visible = false
	hud.hide_overlay()
	weekday = 0
	unlocked = {}
	stats = {}
	stats["nombre"] = coop_mgr.profile_name
	look_sel = coop_mgr.profile_look_sel.duplicate()
	_apply_look()
	padron.plaque()
	stats.erase("tintes")
	stats["armario"] = Creator.wardrobe_from(look_sel)
	day_n = 0
	folk.reset()
	comunidad.fresh(false)
	recalls = []
	comida.reset()
	set_time(float(coop_mgr.cfg.get("hour", 10.0)))
	start_game(_idx("tbc"))
	if coop_mgr.my_id > 1:                   # (online: each one who joins on their own spot of the street; the host at the door)
		player.p = coop_street_spot(((coop_mgr.my_id - 2) % 7) + 1)
		player.sync()
		player.reset_physics_interpolation()
	coop_mgr.register_cars()
	coop_mgr.apply_cfg(coop_mgr.cfg, false)
	coop_mgr.apply_house_state(5)            # (the house always as it ends up: no setting for it any more)
	coop_mgr.ensure_peer_avatars()
	if coop_mgr.is_host:
		coop_mgr.send_env(true)
	if coop_mgr.room_code != "":
		hud.toast(Loc.t("coop_room_ready") % coop_mgr.room_code, 5.0)
	else:
		hud.toast(Loc.t("coop_room_joined"), 4.0)

func _menu_new() -> void:
	for i in range(3):
		if not SaveStore.occupied(_slot_path(i)):
			_new_game(i)
			return
	menu.open("newslot")           # all three taken: ask which one to overwrite

## The big map: the game stands still while it is open, and it is moved about and zoomed with the sticks -- the left
## moves it, the right zooms it (or WASD and the wheel; on a phone the stick and a drag on the right). The photos of who
## has a mission for you stay the same size however close it is (the user, 15 November 2026).
const MAP_ZOOM_MAX := 8.0
var map_pin = null              # your own marker on the big map (Vector2), or null
var track_pick := "auto"        # "auto" | "none" | "giver:<id>" | "npc:<id>" — mission (or neighbour) selected from the big map
var map_view := 0               # the big map's view: 0 misiones, 1 vecinos (mapa_vistas.gd); kept from one opening to the next
var _raw_beacon := false
var _map_mouse_was := Input.MOUSE_MODE_CAPTURED
var _map_press := Vector2.INF
var _map_press_pan := Vector2.ZERO
var _map_dragged := false
var _track_off_at := ""         # the step the guide was switched off on (_step_key): the next one turns it back on
## The big map's list goes by the row picked: whatever is lit is what the arrow takes you to. "Poner marcador en la cruz"
## lets go of the list and leaves you free to move the cross where you like: Aceptar puts the marker there, Atrás goes
## back to the list (the user, 30 Nov 2026: "Yo haría que vaya solo por selección y si usar Poner marcador en cruz te
## quite la selección y te deje libre para poner el marcador donde quieras. Saldríamos de este modo con 'atrás'").
var map_marking := false

## which step of what you are doing now: the story's step and the errand's stage. The user (30 Nov 2026): "Si quitas del
## mapa el seguimiento de una misión, pasar al siguiente paso no la reactiva (Ej: quité el seguimiento de Maruja antes de
## aceptar su misión y luego el mapa no me mostraba el camino al tanatorio)": "Ninguna" lasts as long as the step does.
func _step_key() -> String:
	var k := "%d" % si
	if side != null:
		k += "|%s|%s|%s" % [side.get("id", ""), side.get("kind", ""), side.get("stage", "")]
	elif cierre!=null and cierre.active():
		k += "|cierre|"+cierre.stage()
	elif descansemos!=null and descansemos.active():
		k += "|descansemos|"+descansemos.stage()
	elif rosco!=null and rosco.available():
		k += "|rosco|"+rosco.stage()
	elif coartadas!=null and coartadas.available():
		k += "|coartadas|"+coartadas.stage()+str(coartadas.seen().size())
	elif autos!=null and autos.active():
		k += "|autos|"+autos.stage()
	elif olivas!=null and olivas.available():
		k += "|olivas|"+olivas.stage()
	elif archivo!=null and archivo.available():
		k += "|archivo|"+archivo.stage()
	elif sintrom!=null and sintrom.available():
		k += "|sintrom|"+sintrom.stage()
	elif mazo!=null and mazo.available():
		k += "|mazo|"+mazo.stage()
	elif stats.has("trapos"):
		k += "|trapos|"+String(stats.trapos)
	return k

func _track_wake() -> void:
	if track_pick == "none" and _step_key() != _track_off_at:
		track_pick = "auto"
		if hud != null:
			hud.bigmap.tracked_id = track_pick

func _guide_target():
	guide_door = false
	if entreno_moto.active:
		return null
	if track_pick == "none":
		return null
	if track_pick == "pin":                      # (your own marker on the big map)
		if map_pin != null:
			return map_pin
		track_pick = "auto"
	if track_pick.begins_with("giver:"):
		var gid := track_pick.substr(6)
		var n = named.get(gid)
		if n != null and is_instance_valid(n) and marcas != null and (n in marcas._list):
			var point: Vector2 = marcas.source(n)
			var r = _reach(point)
			guide_door = r != point
			return r
		track_pick = "auto"
	if track_pick.begins_with("mg:"):             # (a game picked in the Minijuegos view: where it is played)
		var gp = mapa_vistas.open_game(track_pick.substr(3))
		if gp != null:
			return gp
		track_pick = "auto"
	if track_pick.begins_with("npc:"):            # (somebody picked in the Vecinos view: wherever they are now)
		var nb = named.get(track_pick.substr(4))
		if nb != null and is_instance_valid(nb) and not nb.away:
			var rn: Vector2 = mapa_vistas.where(nb)
			guide_door = rn != nb.p
			return rn
		track_pick = "auto"
	if track_pick.begins_with("coop:") and coop and coop_mgr != null:
		var cpid := int(track_pick.substr(5))
		if coop_mgr.peers.has(cpid):
			var pd: Dictionary = coop_mgr.peers[cpid]
			var pset := String(pd.get("set", ""))
			var cp: Vector2 = pd["p"] if pset == coop_mgr.my_set_id() else coop_mgr.set_pos_of(pset, pd["p"])
			guide_door = pset != "" and pset != coop_mgr.my_set_id()
			return cp
		track_pick = "auto"
	if track_pick.begins_with("arreglo:") and inaug != null:      # (a place to restore with P.C., picked on the big map)
		var aid := track_pick.substr(8)
		if inaug.on_offer(aid):
			return inaug.spot(aid)
		track_pick = "auto"
	if track_pick == "palmos":
		var stop = palmos.stop_at() if palmos!=null else null
		if stop!=null: return _reach(stop)
		track_pick = "auto"
	if track_pick == "casa":                      # (La herencia de la Eufrasia: the nearest cash machine, as you go)
		var atm = fondo_casa.nearest_atm(player.p if in_car == null else in_car.p) if fondo_casa != null and fondo_casa.trackable() else null
		if atm != null:
			var ra = _reach(atm)
			guide_door = ra != atm
			return ra
		track_pick = "auto"
	var r = _reach(target)
	guide_door = target != null and r != target
	return r

## A place inside a shop's set, off the map, seen from the town: the shop's door in the street (entradas.gd way_to;
## the Thursday ham for Edmundo at the bank sent you 2 km out into the fields). Indoors, the place itself.
func _reach(p):
	if p == null or indoors or entradas == null:
		return p
	return entradas.way_to(p)

func _follow_casa() -> void:
	select_mission("casa", false)
	hud.toast(Loc.t("t_casa_follow"), 3.0)

func _story_card() -> String:
	if cierre!=null and cierre.active(): return "fin_title"
	if descansemos!=null and descansemos.active(): return "qp_title"
	if rosco!=null and rosco.active(): return "ro_title"
	if coartadas!=null and coartadas.active(): return "co_title"
	if autos!=null and autos.active(): return "au_title"
	if olivas!=null and olivas.active():
		return "ol_title"
	if archivo!=null and archivo.active():
		return "ar_title"
	if sintrom!=null and sintrom.active():
		return "sin_title"
	if mazo!=null and mazo.available() and not mazo.done():
		return "mazo_title"
	if trapos != null and trapos.stage() in ["maruja","josefa","paca","tienda","casa"]:
		return "trapos_title"
	for i in range(mini(si,steps.size()-1),-1,-1):
		if steps[i].has("card"):
			return steps[i]["card"]
	return ""

func _map_missions() -> Array:
	if map_view > 0:                             # (the Vecinos view: its people, mapa_vistas.gd)
		return mapa_vistas.rows(map_view)
	var out: Array = [{"id": "none", "label": Loc.t("map_track_none"), "p": null}]
	if side != null:
		var lbl := String(hud.obj_text.text) if hud != null and hud.obj_text.text != "" else String(Loc.t("map_track_active"))
		out.append({"id": "auto", "label": lbl, "p": _reach(target)})
	elif phase == "play" and target != null:
		var s: Dictionary = steps[si] if si >= 0 and si < steps.size() else {}
		var lbl := String(Loc.t(s["card"])) if s.has("card") else (String(hud.obj_text.text) if hud != null and hud.obj_text.text != "" else String(Loc.t("map_track_active")))
		var active := {"id": "auto", "label": lbl, "p": _reach(target)}
		if hud != null and hud.obj_text.text != "":
			active["note"] = hud.obj_text.text
		var card := _story_card()
		if card != "":
			active["title"] = Loc.t(card)
		var who := String(s.get("passenger",s.get("npc","")))
		if named.has(who) and marcas != null:
			active["sub"] = named[who].shown_name()
			active["who"] = who
			active["photo"] = marcas.photo(named[who]) if map_open else marcas.photos.get(who)
		out.append(active)
	if marcas != null:
		for n in marcas.givers():
			var np: Vector2 = _reach(marcas.source(n))
			out.append({"id": "giver:" + n.id, "label": n.shown_name(), "p": np})
	if palmos!=null:
		var stop = palmos.stop_at()
		if stop!=null:
			out.append({"id":"palmos","label":Loc.t("palmos_titulo"),"note":palmos.objective(),"p":_reach(stop)})
	if fondo_casa != null and fondo_casa.trackable():
		var atm = fondo_casa.nearest_atm(player.p if in_car == null else in_car.p)
		if atm != null:
			out.append({"id": "casa", "label": Loc.t("casa_title"), "p": _reach(atm)})
	if inaug != null:                            # (the places waiting for their works, once the P.C. mean something: inauguracion.gd)
		out.append_array(inaug.map_rows())
	if map_pin != null:
		out.append({"id": "pin", "label": Loc.t("map_pin"), "p": map_pin})
	if coop and coop_mgr != null:
		for pid in coop_mgr.peers:
			var pd: Dictionary = coop_mgr.peers[pid]
			var pset := String(pd.get("set", ""))
			var cp: Vector2 = pd["p"] if pset == coop_mgr.my_set_id() else coop_mgr.set_pos_of(pset, pd["p"])
			out.append({"id": "coop:" + str(pid), "label": String(pd["name"]), "p": cp})
	out.append({"id": "pin_here", "label": Loc.t("map_pin_here"), "p": null})
	return out

## your marker, where the big map's cross is (or where you clicked on it), and the arrow to it
func put_pin(at: Vector2) -> void:
	map_pin = at
	track_pick = ""                              # (so that select_mission takes it, not drops it)
	select_mission("pin")
	if map_open:
		hud.bigmap.missions = _map_missions()
		for i in range(hud.bigmap.missions.size()):
			if String(hud.bigmap.missions[i]["id"]) == "pin":
				hud.bigmap.map_sel = i
		hud.bigmap.queue_redraw()
	Sfx.beep(700.0, 0.05, 2, -16.0)

func select_mission(id: String, toggle := true, quiet := false) -> void:
	if id == "pin_here":
		if map_open:
			_map_mark(true)
		else:
			put_pin(hud.bigmap.cross())
		return
	if toggle and id == track_pick and id != "none":
		track_pick = "none"
	else:
		track_pick = id
	if track_pick == "none":
		_track_off_at = _step_key()
	var gt = _guide_target()
	if track_pick.begins_with("npc:"):
		stats["agenda_vecinos_guia"] = true
		stats["agenda_vecinos_senalado"] = true
		if firmas != null:
			firmas["contact"] = track_pick
	beacon.visible = track_pick == "auto" and target != null and _raw_beacon
	if gt == null:
		MapData.clear_route()
	else:
		MapData.set_route_target(gt)
		if map_open:                             # (the town is held while the map is open: the line at once, not on closing it --
			MapData.update_route(hud.bigmap.center)      # the user, 9 Dec 2026: «hay que cerrarlo y volverlo a abrir para que se actualice»)
		_route_t = 0.5
	if hud != null:
		hud.minimap.target = gt
		hud.bigmap.target = gt
		hud.minimap.target_door = guide_door
		hud.bigmap.target_door = guide_door
		hud.bigmap.tracked_id = track_pick
		var ms := _map_missions()
		hud.bigmap.missions = ms
		for i in range(ms.size()):
			if String(ms[i]["id"]) == track_pick:
				hud.bigmap.map_sel = i
				break
		hud.bigmap.queue_redraw()
		hud.minimap.queue_redraw()
		if quiet:
			pass
		elif track_pick == "none":
			hud.toast(Loc.t("t_track_off"), 2.2)
		else:
			var picked_lbl := ""
			for m in ms:
				if String(m["id"]) == track_pick:
					picked_lbl = String(m["label"])
					break
			if picked_lbl != "":
				hud.toast(Loc.t("t_track_on") % picked_lbl, 2.2)
	if not quiet:
		Sfx.beep(680.0 if track_pick != "none" else 420.0, 0.06, 1, -16.0)

## the marker's mode on the big map: the list let go, the cross yours to move (the stick or WASD; at any zoom)
func _map_mark(on: bool) -> void:
	map_marking = on
	var mm = hud.bigmap
	mm.marking = on
	if on:
		mm.map_sel = -1
		mm.zoom = maxf(mm.zoom, 2.0)             # (a closer look, to put it on the right street)
	else:
		mm.map_sel = 0
		for i in range(mm.missions.size()):
			if String(mm.missions[i]["id"]) == track_pick:
				mm.map_sel = i
				break
	mm.queue_redraw()
	Sfx.beep(560.0 if on else 440.0, 0.05, 1, -18.0)

## the keys while you move the cross: Aceptar puts the marker, Atrás (Esc, B) goes back to the list; the map's own key
## and Pausa still close the map. Everything else is the cross's.
func _map_mark_input(e: InputEvent) -> bool:
	if e.is_action_pressed("m_back"):
		_map_mark(false)
		return true
	if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		_map_mark(false)
		put_pin(hud.bigmap.cross())
		return true
	var click_at = null
	if e is InputEventScreenTouch and e.pressed:
		click_at = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		click_at = e.position
	if click_at != null and Touch.on and Touch.blocks_tap(click_at):
		click_at = null
	if click_at != null:
		var ri: int = hud.bigmap.row_at(click_at)    # (a row of the list: back to it, and that row taken)
		if ri >= 0 and ri < hud.bigmap.missions.size():
			var rid := String(hud.bigmap.missions[ri]["id"])
			if rid != "pin_here":
				_map_mark(false)
				hud.bigmap.map_sel = ri
				select_mission(rid, false)
			return true
		var w = hud.bigmap.world_at(click_at)
		if w != null:
			_map_mark(false)
			put_pin(w)
		return true
	if e.is_action_pressed("map") or e.is_action_pressed("pause"):
		return false
	return e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion

func _set_map(open: bool) -> void:
	if open == map_open:
		return
	map_open = open
	_map_press = Vector2.INF
	dragging = false
	hud.bigmap.visible = open
	if map_marking:
		map_marking = false
		hud.bigmap.marking = false
	if open:                                     # (the shops' marks at once: the map's tick may not run while it is open)
		hud.bigmap.saffron_shops = azafran.marks() if azafran != null else []
		hud.bigmap.clothes_shops = (tiendas_ropa.marks() if tiendas_ropa != null else []) + (eventos.marks() if eventos != null else []) + ([] if coop else garaje_casa.marks)
	if not _coop_live_net():
		_hold_world(open)
	if open:
		Controls.menu_stick_on = true
		_map_mouse_was = Input.mouse_mode
		if not Touch.on:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var mm = hud.bigmap
		for key in ["center", "heading", "target", "cars", "cops", "repairs", "ramps", "givers", "blink", "spray", "race_route", "race_cars", "coop_players"]:
			mm.set(key, hud.minimap.get(key))
		mm.target = _guide_target()
		mm.target_door = guide_door
		mm.missions = _map_missions()
		mm.tracked_id = track_pick
		mm.map_sel = 0
		for i in range(mm.missions.size()):
			if String(mm.missions[i]["id"]) == track_pick:
				mm.map_sel = i
				break
		mm.zoom = 1.0
		mm.pan = Vector2.ZERO
		mm.view = map_view
		mm.people = mapa_vistas.marks(map_view) if map_view > 0 else []
		_trig_down = [Input.get_joy_axis(Controls.active_pad(), JOY_AXIS_TRIGGER_LEFT) > 0.3, Input.get_joy_axis(Controls.active_pad(), JOY_AXIS_TRIGGER_RIGHT) > 0.3]      # (opened with the pedal down: not a press)
		mm.queue_redraw()
	else:
		if not paused and not Touch.on:
			Input.mouse_mode = _map_mouse_was
	Touch._context_tick()

## the big map's view, one way or the other round them (mapa_vistas.gd); the list on the left is the view's
func set_map_view(v: int) -> void:
	map_view = posmod(v, MapaVistasS.VIEWS)
	var mm = hud.bigmap
	mm.view = map_view
	mm.people = mapa_vistas.marks(map_view) if map_view > 0 else []
	mm.missions = _map_missions()
	mm.map_sel = 0
	for i in range(mm.missions.size()):
		if String(mm.missions[i]["id"]) == track_pick:
			mm.map_sel = i
			break
	mm.queue_redraw()
	Sfx.beep(600.0 + 90.0 * map_view, 0.04, 1, -18.0)

func _map_zoom(by: float) -> void:
	var mm = hud.bigmap
	mm.zoom = clampf(mm.zoom * by, 1.0, MAP_ZOOM_MAX)
	if mm.zoom <= 1.001 and not map_marking:     # (moving the cross: it stays where you have put it)
		mm.pan = Vector2.ZERO                    # (all of it on the screen again: in the middle)
	mm.queue_redraw()

## Zoom to the current route without changing the followed mission. With no
## route, centre the view on the player. The usual minimum zoom shows all.
func _map_center() -> void:
	var mm = hud.bigmap
	var frame: Array = mm._frame()
	var field: Rect2 = frame[3]
	var bounds := Rect2(mm.center,Vector2.ZERO)
	if mm.target != null:
		for point in MapData.route_pts:
			bounds = bounds.expand(point)
		bounds = bounds.expand(mm.target)
		var available := field.size - Vector2(260,188)
		var k: float = minf(available.x/maxf(1.0,bounds.size.x),available.y/maxf(1.0,bounds.size.y))
		mm.zoom = clampf(k * mm.zoom / float(frame[0]),1.0,MAP_ZOOM_MAX)
	else:
		mm.zoom = maxf(2.5,mm.zoom)
	mm.pan = bounds.get_center() - Vector2(MapData.xmin+MapData.xmax,MapData.zmin+MapData.zmax)*0.5
	mm.queue_redraw()

func _map_tools(e: InputEvent) -> bool:
	var mm = hud.bigmap
	if e is InputEventMouseMotion and _map_press != Vector2.INF:
		if e.position.distance_to(_map_press) > 5.0:
			_map_dragged = true
		if _map_dragged:
			var limit := Vector2(MapData.xmax-MapData.xmin,MapData.zmax-MapData.zmin)*0.5
			var offset: Vector2 = (e.position - _map_press) / float(mm._frame()[0])
			mm.pan = (_map_press_pan - offset).clamp(-limit,limit)
			mm.queue_redraw()
		return true
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and _map_press != Vector2.INF:
		var point = mm.world_at(_map_press)
		_map_press = Vector2.INF
		if not _map_dragged and not e.canceled and point != null:
			put_pin(point)
		return true
	if not ((e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed and not e.canceled)):
		return false
	var at: Vector2 = e.position
	if Touch.on and Touch.blocks_tap(at):
		return false
	var action: String = mm.control_at(at)
	match action:
		"plus": _map_zoom(1.35)
		"minus": _map_zoom(1.0/1.35)
		"center": _map_center()
		"remove":
			map_pin = null
			select_mission("none",false)
		"up","down":
			if map_marking:
				_map_mark(false)
			mm.map_sel = clampi(mm._row_first + (-1 if action == "up" else mm._row_rects.size()),0,mm.missions.size()-1)
			var picked := String(mm.missions[mm.map_sel].id)
			if picked != "pin_here":
				select_mission(picked,false,true)
			mm.queue_redraw()
		"paper": pass
		_:
			if map_marking and mm.tab_at(at) >= 0:
				_map_mark(false)
				set_map_view(mm.tab_at(at))
				return true
			return false
	return true

## the stick (and WASD) moves the map now: zoomed in, or moving the cross
func map_pans() -> bool:
	return hud.bigmap.zoom > 1.001 or map_marking

func _map_nav(dt: float) -> void:
	var mm = hud.bigmap
	var move := Input.get_vector("left", "right", "forward", "back", 0.25)
	if map_marking:
		var cross_move := Touch.map_cross()
		if cross_move != Vector2.ZERO:
			move = cross_move
	var stick := Controls.look_stick()
	var drag: Vector2 = Touch.take_look() if Touch.on else Vector2.ZERO
	var zoom_by := -stick.y * dt * 2.2 - drag.y * 0.006
	if absf(zoom_by) > 0.0001:
		_map_zoom(exp(zoom_by))
	if move.length() > 0.05 and map_pans():
		var half := Vector2(MapData.xmax - MapData.xmin, MapData.zmax - MapData.zmin) / 2.0
		mm.pan = (mm.pan + move * dt * 900.0 / mm.zoom).clamp(-half, half)
		mm.queue_redraw()

# ---------- developer mode (the user, 15 November 2026): off unless switched on in Ajustes > Gameplay; its page is in
# the pause menu. Tools for trying the game out from inside it.
var dev_no_heat := false                # the police take no notice of anything
var dev_trust := false                  # +100 trust with whoever you talk to
var dev_hud_key := false                # developer option: Select (pad) / ºª (keyboard) toggles HUD
var hud_hidden := false
var _fps_was_on := false
const CAR_IDLE_SECS := 5.0
var _car_idle_t := 0.0
var _car_idle_on := false        # standing by: in a car (CAR_IDLE_SECS) or, with standby_on, on foot (FOOT_IDLE_SECS)
# Standing by on foot as in a car, and a camera of its own for both (the user, 28 Nov 2026: "estar quieto con el
# personaje también ... que la cámara se ponga en modo cinemático y cambie cada x segundos hasta que vuelvas a moverte")
const FOOT_IDLE_SECS := 6.0
const IDLE_CUT := 6.0            # how long a standby shot lasts before the next
var standby_on := not OS.get_cmdline_user_args().has("--selftest")     # (off in the self-test, which stands still a lot, but where it tests them)
var _idle_shot: Array = []       # [from_a, from_b]: the standby shot on screen, a slow glide from one to the other
var _idle_shot_t := 0.0
var _idle_style := 0

func _reset_car_idle() -> void:
	_car_idle_t = 0.0
	_idle_shot = []
	if _car_idle_on:
		_car_idle_on = false
		hud.set_car_idle(false)

## nothing on screen you have to keep an eye on (a clock running, the kebab man's temper, the speed limit): only then
## does standing still put you on standby
func _standby_calm() -> bool:
	return not hud.timer_slot.visible and not hud.harvest_slot.visible and not hud.suspicion_slot.visible and not hud.limit_slot.visible

## on foot: standing still for FOOT_IDLE_SECS, with nothing going on, does what sitting still in a car does
func _foot_idle_tick(dt: float, moving: bool, frozen: bool) -> void:
	_look_idle += dt
	var still: bool = standby_on and not moving and not frozen and not hud_hidden and (phase == "play" or phase == "free") and phone_call == null \
		and not indoors and _ask == null and comida.faint == null and not (motin != null and motin.busy()) and player.on_car == null and _look_idle > 0.3 and not foot_fp() \
		and not Input.is_action_pressed("handbrake") and not Input.is_action_pressed("punch") and _standby_calm()
	if still:
		_car_idle_t += dt
		if not _car_idle_on and _car_idle_t >= FOOT_IDLE_SECS:
			_car_idle_on = true
			hud.set_car_idle(true, false, false, true, _on_bench())
	else:
		_reset_car_idle()

## the standby camera: a shot of you (or of the car) from round about, gliding slowly, and every IDLE_CUT seconds a
## cut to another, until you move
func _idle_camera(dt: float, pp: Vector2) -> void:
	cam.near = 0.3
	if in_car != null:
		in_car.set_driver_head_visible(true)
	var focus: Vector3 = (in_car.global_position + Vector3(0.0, 1.0, 0.0)) if in_car != null else Vector3(pp.x, _feet_y() + 1.35, pp.y)
	if _on_bench():
		focus.y = float(sitting.y) + 0.6
	_idle_shot_t += dt
	if _idle_shot.is_empty() or _idle_shot_t >= IDLE_CUT:
		_idle_shot = _pick_idle_shot(focus, in_car.h if in_car != null else player.h)
		_idle_shot_t = 0.0
		cam_look = focus
	var k := smoothstep(0.0, 1.0, _idle_shot_t / IDLE_CUT)
	cam_pos = (_idle_shot[0] as Vector3).lerp(_idle_shot[1], k)
	cam_look = cam_look.lerp(focus, 1.0 - exp(-6.0 * dt))
	shake = maxf(0.0, shake - dt * 2.2)
	cam.position = cam_pos
	if cam.position.distance_to(cam_look) > 0.1:
		cam.look_at(cam_look)
	comida.tilt(cam)

## the next standby shot round `focus`, facing `h`: [from_a, from_b], kept clear of walls (scene_shot)
func _pick_idle_shot(focus: Vector3, h: float) -> Array:
	var f := Vector2(sin(h), cos(h))
	var r := Vector2(-f.y, f.x)
	var k := 2.3 if in_car != null else 1.0      # (a car is a bigger thing to frame)
	var gp := Vector2(focus.x, focus.z)
	var shots: Array = [                         # [ahead, to the side, height] where the glide starts and where it ends
		[[3.4, 1.8, 0.9], [2.8, 2.7, 1.1]],      # in front, low, a little to one side, turning slowly round
		[[-7.0, 6.0, 6.5], [-5.0, 7.5, 6.0]],    # high and wide, over the shoulder
		[[0.6, -4.6, 1.5], [-0.6, -4.2, 1.6]],   # side on
		[[-12.0, -7.0, 3.2], [-10.5, -8.5, 3.6]],    # far off: the street round you
		[[-2.6, 1.0, 0.45], [-3.1, 1.5, 0.55]],  # from the ground behind, looking up
	]
	_idle_style = (_idle_style + 1) % shots.size()
	var ends: Array = []
	for e in shots[_idle_style]:
		var q: Vector2 = gp + f * float(e[0]) * k + r * float(e[1]) * k
		ends.append(Vector3(q.x, MapData.height(q) + float(e[2]) + (k - 1.0) * 0.8, q.y))
	return scene_shot(focus, ends[0], ends[1], 0.45)
func _dev_fps() -> void:
	hud.fps_label.visible = not hud.fps_label.visible
	_fps_was_on = hud.fps_label.visible

func _dev_hud_key() -> void:
	dev_hud_key = not dev_hud_key
	if not dev_hud_key and hud_hidden:
		set_hud_hidden(false)

func _is_hud_toggle_event(e: InputEvent) -> bool:
	if not Settings.data.get("dev", false):
		return false
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_QUOTELEFT or e.keycode in [KEY_QUOTELEFT, KEY_SECTION, 0xBA] or e.unicode in [0xBA, 0xAA]:
			return true
	if dev_hud_key and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_BACK:
		return true
	return false

func set_hud_hidden(on: bool) -> void:
	if on == hud_hidden:
		return
	hud_hidden = on
	if on:
		_reset_car_idle()
		_fps_was_on = hud.fps_label.visible
		hud.play_ui.visible = false
		hud.fps_label.visible = false
		arrow.visible = false
		beacon.visible = false
	else:
		if phase in ["play", "free", "talking", "boxing"]:
			hud.play_ui.visible = true
		hud.fps_label.visible = _fps_was_on
		beacon.visible = track_pick == "auto" and target != null and _raw_beacon
	if Touch.on:
		Touch._context_tick()

func _dev_money() -> void:
	money += 10000                               # (10.000 since 21 Nov 2026: the house costs tens of thousands)
	comunidad.rebase()                           # (not earned)
	_refresh_counts()

## +50 P.C. (the user, 28 Nov 2026: "Añadir +50 P.C. en el modo desarrollador"); before Alberto has told you about them
## they are kept on account, as a side mission's are, and paid when he does
func _dev_pc() -> void:
	add_pc(50, true)
	Sfx.jingle([659, 880], 0.06)

func _dev_minigames() -> void:
	for id in Missions.MINIGAMES:
		_unlock(id)

func _dev_heat() -> void:
	dev_no_heat = not dev_no_heat
	if dev_no_heat:
		police.reset()

func _dev_trust_toggle() -> void:
	dev_trust = not dev_trust

func _dev_hour() -> void:
	set_time(fmod(clock + 3.0, 24.0))

## «Ir a día y hora» (the user, 6 Dec 2026: «En modo desarrollo necesito un "ir a día" que además haga fundido a negro
## para "no ver nada" y que pueda cargarse todo lo que se carga cuando no miras»; «Tengo que poder poner dia y hora»).
## A weekday and an hour are picked on the developer's page "dev_dia", always forward (the same weekday at an hour
## already gone is next week's). The screen goes black, the days go by one after another (the kebab's tables, the
## saffron and whatever counts days see each), the clock is put at that hour, and while it is black you see nothing:
## sees() says no to everything (dev_blind) and the camera looks up at the sky (cam_fixed), so whatever waits for you
## to look away -- the neighbours back at their posts, the parked cars, what was knocked down, the kids in the yards --
## is done in those DEV_GO_BLACK seconds. Some of it also waits for you to be away (the kids in the yards, the
## neighbours' walks near you): so in the dark you are taken to the known place furthest from you (DEV_GO_FAR or more;
## in your car if you are in one; not from indoors), and brought back after it (the user, 6 Dec 2026: «aprovechamos el
## fundido a negro para transportar al jugador bien lejos ... y luego le traemos de vuelta antes de regresar del
## negro»). Back home, DEV_GO_SETTLE seconds more in the dark, still unseen, so that the traffic and the people that
## went with your going away fill the streets round you again. Then the clock at that hour again, the camera where it
## was, and the picture back.
const DEV_GO_BLACK := 3.0        # seconds the town goes on in the dark, you far away
const DEV_GO_SETTLE := 2.0       # ...and back where you were, still in the dark
const DEV_GO_FAR := 400.0        # how far away at the least
var _dev_go_home: Array = []     # [where you stood] or [where your car was, its heading]
var dev_blind := false           # nobody is seen (sees() is false): the dark of «Ir a día y hora»
var dev_go_wd := 0               # the page's choice: the weekday (0 Monday)...
var dev_go_h := 8                # ...and the hour
var dev_going := false           # it is going on (black)
var _dev_go_cam: Array = []

func _dev_go_open() -> void:
	dev_go_wd = weekday
	dev_go_h = (int(floor(clock)) + 1) % 24
	_goto("dev_dia")

## how many days on that choice is (0: later today)
func dev_go_days() -> int:
	var d := posmod(dev_go_wd - weekday, 7)
	if d == 0 and float(dev_go_h) <= clock:
		d = 7
	return d

func _dev_go_step_wd(by: int) -> void:
	dev_go_wd = posmod(dev_go_wd + by, 7)

func _dev_go_step_h(by: int) -> void:
	dev_go_h = posmod(dev_go_h + by, 24)

func _dev_go_day_text() -> String:
	var d := dev_go_days()
	var when: String = Loc.t("dev_dia_hoy") if d == 0 else (Loc.t("dev_dia_manana") if d == 1 else Loc.t("dev_dia_en") % d)
	return "%s · %s" % [Loc.t("wd_%d" % dev_go_wd), when]

func dev_go() -> void:
	if dev_going:
		return
	var days := dev_go_days()
	var h := float(dev_go_h)
	_close_pause()
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
	dev_going = true
	cine_lock = true
	var tw := create_tween()
	tw.tween_property(hud.fade, "modulate:a", 1.0, 0.6)
	tw.tween_callback(_dev_go_dark.bind(days, h))
	tw.tween_interval(DEV_GO_BLACK)
	tw.tween_callback(_dev_go_return)
	tw.tween_interval(DEV_GO_SETTLE)
	tw.tween_callback(_dev_go_light.bind(h))
	tw.tween_property(hud.fade, "modulate:a", 0.0, 0.8)
	tw.tween_callback(func(): dev_going = false)

func _dev_go_dark(days: int, h: float) -> void:
	dev_blind = true
	_dev_go_cam = [cam_pos, cam_look]
	cam_fixed = [cam_pos, cam_pos + Vector3(0.05, 60.0, 0.0)]      # (straight up: nothing of the town in the picture)
	cam_look = cam_fixed[1]
	for _d in range(days):
		weekday = (weekday + 1) % 7
		day_n += 1
		if kebab != null:
			kebab.seat_day(day_n)
	set_time(h)
	police.reset()
	if props != null:
		props.mend(false)                        # (what was knocked down on an earlier day: up again, unseen)
	hud.obj_tag.text = _tag()
	_dev_go_home = []
	var far := _dev_go_far()
	if far != Vector2.INF:
		if in_car != null:
			_dev_go_home = [in_car.p, in_car.h]
			in_car.set_speed(Vector2.ZERO)
			in_car.place(far, in_car.h)
		else:
			_dev_go_home = [player.p]
			player.p = far
			player.sync()

## the known place furthest from you, on its pavement (Vector2.INF: none DEV_GO_FAR off, or you are indoors)
func _dev_go_far() -> Vector2:
	if indoors:
		return Vector2.INF
	var here: Vector2 = in_car.p if in_car != null else player.p
	var best := Vector2.INF
	var bd := DEV_GO_FAR
	for k in places:
		var q = (places[k] as Dictionary).get("p")
		if q is Vector2 and (q as Vector2).distance_to(here) > bd:
			bd = (q as Vector2).distance_to(here)
			best = q
	return best if best == Vector2.INF else _pavement(best)

## back where you were, still in the dark
func _dev_go_return() -> void:
	if _dev_go_home.size() == 2 and in_car != null:
		in_car.set_speed(Vector2.ZERO)
		in_car.place(_dev_go_home[0], _dev_go_home[1])
	elif _dev_go_home.size() == 1:
		player.p = _dev_go_home[0]
		player.sync()
	_dev_go_home = []

func _dev_go_light(h: float) -> void:
	set_time(h)                                  # (on the hour, as asked)
	cam_fixed = null
	if _dev_go_cam.size() == 2:
		cam_pos = _dev_go_cam[0]
		cam_look = _dev_go_cam[1]
	dev_blind = false
	cine_lock = false
	hud.obj_tag.text = _tag()

## straight to the start of a mission of the story (from the developer's page)
func _dev_jump(first: int) -> void:
	_close_pause()
	_save(first)
	start_game(first)

## The developer's page lists every mission, not only the story's: [section, [[id, title key], ...]]
const DEV_OTHERS := [
	["dev_sec_side", [["menu", "josefa_menu_title"], ["luis", "luis_title"], ["jueves", "ham_title"], ["chiki", "chiki_title"],
		["recress", "rec_title"], ["ajedrez", "aj_title"], ["tomasa", "tomasa_title"], ["pili", "pili_title"], ["pili_diaria", "pili_diaria"], ["javi", "reg_javi"], ["bragas", "bragas_title"], ["recao", "recao_title"]]],
	["dev_sec_after", [["vizum", "reg_vizum"], ["koke", "mg_kokas"], ["xandro", "xandro_story_title"], ["universidad", "uc_title"], ["eco", "eco_title"], ["estacion", "est_title"], ["juani", "ju_title"], ["careta", "careta_title"], ["trapos", "trapos_title"], ["mazo", "mazo_title"], ["sintrom", "sin_title"], ["archivo", "ar_title"], ["olivas", "ol_title"], ["autos", "au_title"], ["coartadas", "co_title"], ["rosco", "ro_title"], ["descansemos", "qp_title"], ["cierre", "fin_title"], ["cuartos", "mg_apuestas"]]],      # (the user, 28 Nov 2026: "Faltan misiones ... como la de el Cuartos o Koke")
	["dev_sec_bg", [["casa", "casa_title"], ["obras", "dev_obras"], ["azafran", "log_saffron_title"], ["cacas", "reg_cacas"]]],      # (every entry of the register has its jump: data/misiones.json "dev", tools/misiones.py checks it)
	["dev_sec_jobs", [["faenas", "n_faenas"], ["pedido", "faena_title_pedido"]]],
]

## Who has Josefa's errands for you (marcas.gd asks it, in the register's order: data/misiones.json "menu", script
## "game"): Josefa, while her menu is to be had; while hers or the Thursday ham is under way, whoever it has you see
## (Henry for the ham, then whoever it is for)
func givers(free_hands: bool) -> Array:
	var out: Array = []
	if free_hands and not stats.has("menu_done") and negocio("informatica") and named.has("josefa"):
		out.append(named["josefa"])
	if side != null and side.get("id", "") in ["menu", "ham"]:
		var stage: String = String(side.get("stage", ""))
		var who = named.get("henry") if stage == "fetch" else (null if stage == "bat" else named.get(String(side.get("who", ""))))
		if who != null:
			out.append(who)
	return out

## the stats of the story after the bridge (Koke, Xandro, El Ecoletas), cleared before a jump into it
const DEV_AFTER_KEYS := ["koke", "koke_ok", "koke_done_h", "koke_dia", "xandro_intro", "xandro_called", "xandro_paid", "xandro_won", "xandro_dia",
	"uc_call", "uc_open", "uc_done", "uc_day", "uc_pc", "uc_donados", "uc_padre_jersey", "uc_tapete", "uc_abrigo", "uc_gorro", "uc_bufanda", "uc_manta",
	"eco_seen", "eco_called", "eco_met", "eco_on", "eco_masks", "eco_done", "cuartos",
	"est_seen", "est_called", "est_met", "est_on", "est_felipe", "est_eco", "est_alcalde", "est_tres", "est_tres_rung", "est_listo", "est_open_h",
	"est_done", "est_done_h", "est_koke", "est_taquilla", "ju_seen", "ju_met", "ju_cree", "ju_on", "camara", "ju_done", "ju_done_h", "ju_vistas",
	"careta_called", "careta_on", "careta_tarde", "careta_visto", "careta_cual", "careta_done", "careta_done_h", "careta_dia", "trapos", "mazo", "mazo_previa", "mazo_sol", "mazo_dia", "sintrom", "sin_dia", "sin_turnos", "sin_apoyos", "sin_bego", "archivo_maruja", "ar_best", "ar_prize", "olivas", "ol_turno", "ol_hato", "ol_historial", "ol_logros", "autos", "autos_dia", "coartadas", "co_vistos", "co_quien", "co_base", "co_dia", "rosco", "ro_oido", "ro_best", "ro_fichas", "ro_dia", "descansemos", "qp_base", "qp_justi", "qp_dia", "cierre"]

## Straight to a mission off the story: the story done (free roam after the bridge), whatever that mission needs
## opened and not yet done, the time it wants, and you beside whoever gives it. Saved as it is, like a jump in the story.
func _dev_side(id: String) -> void:
	if asuntos!=null: asuntos.abort()
	if nadie!=null: nadie.abort()
	if sencillo!=null: sencillo.abort()
	if palmos!=null: palmos.abort()
	_close_pause()
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	if indoors:
		entradas.leave()
	side = null
	stats["puente"] = true
	if not stats.has("puente_h"):
		stats["puente_h"] = llamadas.now() - 3.0
	if not stats.has("casa"):                    # (the house's own line stays quiet unless it is the one asked for)
		stats["casa"] = {"st": "propia", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1, "offered": true}
	var rec: Dictionary = stats.get("recress", {"stage": "", "posters": []})
	var who := ""
	var day := 1                                 # a Tuesday: no ham, the shops and the bank open
	var hour := 11.0
	match id:
		"menu":
			stats.erase("menu_done")
			stats.erase("menu_seen")
			who = "josefa"
		"luis":
			stats["menu_done"] = true
			stats.erase("luis_done")
			who = "luis"
			hour = 13.0
		"jueves":
			stats["menu_done"] = true
			stats.erase("thu")
			day = 3
			hour = 8.5
		"chiki":
			for k in ["chiki_tags", "tags_done", "tag_hints", "tag_hint_day", "painted"]:
				stats.erase(k)
			who = "chiki"
		"recress":
			rec["stage"] = ""
			who = "alberto"
		"ajedrez":
			rec["stage"] = "hecho"
			stats.erase("ajedrez")
			who = "alcalde"
		"tomasa":
			stats["tomasa"] = ""
			who = "tomasa"
		"pili_diaria":
			stats["pili"] = "done"
			stats["curro"] = true
			if stats.has("pili_cotilleos"):
				stats.pili_cotilleos.erase("day")
			who = "pili"
		"pili":
			stats["pili"] = ""
			stats["curro"] = true
			who = "pili"
		"casa":
			stats["casa"] = {"st": "paca", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1}
			who = "paca"
		"obras":
			stats["casa"] = {"st": "propia", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1, "offered": true}
			hour = 10.0
		"vizum":                                 # (the debt told and how to earn: Josefa rings with the Vizum as soon as you are in)
			for k in DEV_AFTER_KEYS + ["vizum", "vizum_h"]:
				stats.erase(k)
			stats["curro"] = true
			stats["casa"] = {"st": "deuda", "debe": fondo_casa.DEBT, "estado": 0, "obra": -1, "obra_dia": -1}
		"javi":                                  # (known, on a Tuesday, his shop open: an order of chicken behind his counter)
			stats["menu_done"] = true
			stats["javi"] = int(day_n)
			folk.meet("javi")
			who = "javi"
			hour = 13.0
		"bragas":                                # (Josefa's Vizum long had, Koke's call heard: a Tuesday at nine with El Mercao' selling, and she rings; bragas.gd)
			for k in ["bragas", "bragas_pagado", "bragas_dia", "bragas_done"]:
				stats.erase(k)
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["vizum_h"] = 0.0
			stats["koke"] = int(day_n)
			folk.meet("koke")
			who = "josefa"
			hour = 9.0
		"recao":                                # (Josefa's knickers done last week: a Tuesday at nine with El Mercao' selling, and a neighbour rings; recao.gd)
			for k in ["recao", "recao_quien", "recao_cosa", "recao_elegido", "recao_dia", "recao_hasta", "recao_hecho", "recao_bronca", "recao_bronca_cosa"]:
				stats.erase(k)
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["vizum_h"] = 0.0
			stats["koke"] = int(day_n)
			folk.meet("koke")
			folk.meet("josefa")
			stats["bragas"] = "done"
			stats["bragas_pagado"] = true
			stats["bragas_done"] = int(day_n) - 7
			who = "josefa"
			hour = 9.0
		"azafran":                               # (beside the nearest saffron of the streets)
			pass
		"cacas":                                 # (El Ecoletas's masks done and his bags given: the day's dog muck out)
			for k in DEV_AFTER_KEYS + ["cacas_dia", "cacas_hoy"]:
				stats.erase(k)
			for k in ["koke_ok", "xandro_called", "xandro_intro", "xandro_won", "eco_called", "eco_met", "eco_done", "bolsas"]:
				stats[k] = true
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["koke"] = int(day_n)
			stats["koke_done_h"] = llamadas.now() - 5.0
			stats["eco_seen"] = llamadas.now() - 3.0
			unlocked["kokas"] = maxi(1, int(unlocked.get("kokas", 0)))
		"koke", "xandro", "universidad", "eco", "cuartos", "estacion", "juani", "careta", "trapos", "mazo", "sintrom", "archivo", "olivas", "autos", "coartadas", "rosco", "descansemos", "cierre":     # (after the bridge, one after the other: Josefa's Vizum, Koke's call, his taxi, Xandro's race, the Ecoletas)
			for k in DEV_AFTER_KEYS:
				stats.erase(k)
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["vizum_h"] = llamadas.now() - 2.0
			stats["koke"] = int(day_n)                       # (his call heard: the taxi is yours to take)
			folk.meet("koke")
			who = "koke"
			if id != "koke":                                 # (his run passed, and Xandro's number given)
				stats["koke_ok"] = true
				stats["koke_done_h"] = llamadas.now() - 5.0
				unlocked["kokas"] = maxi(1, int(unlocked.get("kokas", 0)))
				stats["xandro_called"] = true
				folk.meet("xandro")
				who = "xandro"
				hour = 13.0
			if id == "universidad":
				stats.xandro_intro = true
				stats.xandro_won = true
				stats.pc_on = true
				pc = maxi(pc,universidad.COST)
			elif id not in ["koke","xandro","cuartos"]:
				stats.uc_done = true
			if id == "eco":                                  # (the first race won, his call heard)
				stats["xandro_intro"] = true
				stats["xandro_won"] = true
				stats["eco_seen"] = llamadas.now() - 3.0
				stats["eco_called"] = true
				folk.meet("ecoletas")
				who = "ecoletas"
				hour = 11.0
			if id in ["estacion", "juani", "careta", "trapos", "mazo", "sintrom", "archivo","olivas","autos","coartadas","rosco","descansemos","cierre"]:            # (El Ecoletas's masks done, Alberto's call heard: he waits at the station's door; plataforma.gd)
				stats["xandro_intro"] = true
				stats["xandro_won"] = true
				stats["eco_seen"] = llamadas.now() - 30.0
				stats["eco_called"] = true
				stats["eco_met"] = true
				stats["eco_done"] = true
				stats["bolsas"] = true
				stats.erase("estacion")
				stats["est_seen"] = llamadas.now() - 3.0
				stats["est_called"] = true
				folk.meet("ecoletas")
				folk.meet("alberto")
				who = "alberto"
				hour = 11.0
			if id in ["careta", "trapos", "mazo", "sintrom", "archivo","olivas","autos","coartadas","rosco","descansemos","cierre"]:                    # (the station open and the Juani's night over: Eusebio's call heard, Maruja at her place in the square, in the morning; careta.gd)
				for k in ["est_on", "est_felipe", "est_eco", "est_alcalde", "est_tres", "est_tres_rung", "est_listo", "est_done", "est_koke", "estacion", "ju_met", "ju_done", "camara"]:
					stats[k] = true
				stats["est_done_h"] = llamadas.now() - 40.0
				stats["ju_seen"] = llamadas.now() - 30.0
				stats["ju_done_h"] = llamadas.now() - 12.0
				stats["careta_called"] = true
				if id in ["trapos","mazo","sintrom", "archivo","olivas","autos","coartadas","rosco","descansemos","cierre"]:
					stats["careta_done"] = true
					stats["careta_dia"] = day_n-1
					stats["trapos"] = "done" if id in ["mazo","sintrom", "archivo","olivas","autos","coartadas","rosco","descansemos","cierre"] else "maruja"
					if stats.casa.get("st","") in ["","paca"]:
						stats.casa.st = "deuda"
						stats.casa.debe = FondoCasaS.DEBT
					stats["pc_on"] = true
					stats["curro"] = true
				unlocked["apuestas"] = maxi(1, int(unlocked.get("apuestas", 0)))      # (Koke's word of El Cuartos heard long ago: he does not ring with it now)
				folk.meet("cuartos")
				folk.meet("juani")
				who = "josefa" if id=="mazo" else "maruja"
				if id=="mazo":
					pc = maxi(pc,15)
				if id in ["sintrom","archivo","olivas","autos","coartadas","rosco","descansemos","cierre"]:
					stats.mazo = "done"
					stats.mazo_dia = day_n-1
					pc = maxi(pc,30)
					who = "paca"
				if id in ["archivo","olivas","autos","coartadas","rosco","descansemos","cierre"]:
					stats.sintrom = "done"
					stats.sin_dia = day_n-2
					day = 1
					who = ""
				if id in ["olivas","autos","coartadas","rosco","descansemos","cierre"]:
					stats.archivo_maruja = "done"
					money = maxi(money,120)
					who = "eusebio"
					folk.meet("eusebio")
				if id in ["autos","coartadas","rosco","descansemos","cierre"]:
					stats.olivas = "done"
					stats.ol_hato = true
					stats.toros_arreglada = true
					stats.cavernas = true
					who = "koke"
				if id in ["coartadas","rosco","descansemos","cierre"]:
					stats.autos = "done"
					stats.co_base = day_n-1
					who = "alcalde"
				if id in ["rosco","descansemos","cierre"]:
					stats.coartadas = "done"
					who = "paca"
				if id in ["descansemos","cierre"]:              # (the tape seen whole the day before: the Maruja, in the square)
					stats.rosco = "done"
					stats.ro_dia = day_n-1
					stats.qp_base = day_n-1
					who = "maruja"
				if id=="cierre":                      # (the square emptied yesterday: to bed, in your own house)
					stats.descansemos = "done"
					stats.cierre = "duerme"
					who = ""
				hour = 10.5 if id in ["sintrom","archivo","olivas","autos","coartadas","rosco","descansemos","cierre"] else 8.5
			if id == "juani":                                # (the station opened and Alberto's thanks heard: the Juani at the cemetery, at night; juani.gd)
				for k in ["est_on", "est_felipe", "est_eco", "est_alcalde", "est_tres", "est_tres_rung", "est_listo", "est_done", "est_koke"]:
					stats[k] = true
				stats["est_done_h"] = llamadas.now() - 10.0
				stats["ju_seen"] = llamadas.now() - 6.0
				who = "juani"
				hour = 22.5
			if id == "cuartos":                              # (Koke's word of him heard: the bets open, a match at noon)
				unlocked["apuestas"] = maxi(1, int(unlocked.get("apuestas", 0)))
				folk.meet("cuartos")
				who = "cuartos"
				hour = 12.0
		"faenas":
			who = "faenas"
		"pedido":
			stats["menu_done"] = true
			who = "henry"
			hour = 13.0                                      # (his orders only with the kitchen open, 12:30-16:30: paseos.gd)
	stats["recress"] = rec
	weekday = day
	set_time(hour)
	var at := _idx("tbc")
	_save(at)
	start_game(at)
	_protest_over = true
	if rondas != null:                           # (everybody at their own spot at once: whoever gives it would go back to it from their rounds after you were put beside them -- Tía Paca, 633 m off)
		rondas.home_all()
	var spot: Vector2 = home_spot
	if id == "obras":                            # (Edmundo is in the bank: you at its arrow, outside)
		var bs = world.get("bancosancho")
		if bs != null:
			spot = entradas.spot(bs.banco, false) if bs.get("banco") != null else bs.bank_door
	elif id == "javi" and world.get("asador") != null and world.asador.get("dentro") != null:      # (Javi behind his counter, inside: you at the shop's arrow)
		spot = entradas.spot(world.asador.dentro, false)
		if javi != null:
			javi.tick(1.0)                           # (in behind his counter now, not at his next half-second)
	elif id == "juani" and juani != null and juani.n != null:      # (the Juani among the graves: you a step from her)
		spot = juani.n.p + Vector2(1.4, 0.0)
	elif id == "universidad":
		spot = world.comunal.spot(7.11,5.37)
		player.h = world.comunal.aula.out_h+PI
		cam_yaw = player.h
	elif id == "estacion" and plataforma != null and plataforma.alberto() != null:      # (Alberto at the station's boarded door: you before him)
		plataforma._put_alberto(true)
		var at_a: Array = plataforma.meet_spot()
		spot = (at_a[0] as Vector2) + Vector2(sin(at_a[1]), cos(at_a[1])) * 1.6
	elif id == "azafran" or id == "cacas":
		var near = _dev_nearest(id)
		if near != null:
			var off2: Vector2 = (_pavement(near) - near)
			var gap: float = 2.0 if id == "cacas" else 1.4      # (the muck is picked up within cacas.PICK, 1 m: not at once, under your feet)
			spot = near + (off2.normalized() * gap if off2.length() > 0.3 else Vector2(gap, 0.0))
	elif who != "" and named.has(who):
		var n = named[who]
		var off: Vector2 = (_pavement(n.p) - n.p)
		spot = n.p + (off.normalized() * 1.4 if off.length() > 0.3 else Vector2(1.4, 0.0))
	if in_car != null:                           # (continuing a game puts you in Paca's car: out, and on foot where it starts)
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	player.p = spot
	player.sync()
	cam_pos = MapData.at(spot - Vector2(sin(player.h), cos(player.h)) * 4.0, 2.2)
	if id == "jueves":
		_weekly_call()                           # (it rings now)
	if id == "vizum" and fondo_casa != null:
		fondo_casa.ring_vizum()                  # (it rings now)
	hud.toast(Loc.t("dev_side_done") % Loc.t(_dev_title(id)), 3.0)

## (the developer's jumps) the nearest saffron of the streets, or dog muck, to the house: where it is, or null
func _dev_nearest(id: String):
	var at: Array = []
	if id == "cacas" and cacas != null:
		if cacas.list.is_empty() or cacas.day != int(day_n):      # (a game just loaded marks them to be laid again, start_game:
			cacas.spread()                       #  beside one of the old ones, it was gone the next tick)
		at = cacas.list.map(func(c): return c["p"])
	elif id == "azafran":
		if flowers.filter(func(f): return not f.get("hidden", false)).is_empty():
			_spread_saffron()
		at = flowers.filter(func(f): return not f.get("hidden", false)).map(func(f): return f["p"])
	var best = null
	for p in at:
		if best == null or (p as Vector2).distance_to(home_spot) < (best as Vector2).distance_to(home_spot):
			best = p
	return best

func _dev_title(id: String) -> String:
	for group in DEV_OTHERS:
		for e in group[1]:
			if e[0] == id:
				return e[1]
	return id

## (--timing) a release build counts no memory of its own (MEMORY_STATIC is 0 there): on Linux and Android the
## process's own figures, from /proc/self/status: what it has in RAM (rss) and what the phone put out to swap
static func proc_mem() -> String:
	if Performance.get_monitor(Performance.MEMORY_STATIC) > 0.0 or OS.get_name() not in ["Android", "Linux"]:
		return ""
	var out: Array = []                           # (read by cat: Android's FileAccess will not open /proc)
	if OS.execute("cat", ["/proc/%d/status" % OS.get_process_id()], out) != 0 or out.is_empty():
		return ""
	var got := {}
	for line in String(out[0]).split("\n"):
		for k in ["VmRSS", "VmSwap", "RssAnon", "RssFile"]:
			if line.begins_with(k + ":"):
				got[k] = int(line.split(":")[1].strip_edges().split(" ")[0]) / 1024
	return "   rss %d MB (anon %d, files %d)   swap %d MB" % [got.get("VmRSS", 0), got.get("RssAnon", 0), got.get("RssFile", 0), got.get("VmSwap", 0)]

func _coop_live_net() -> bool:
	return coop and coop_mgr != null and coop_mgr.connected

func _pause_page(items: Array, room: String) -> Dictionary:
	var live := _coop_live_net()
	var sub := room
	if live:
		sub += " · " + Loc.t("board_live")
	var town := "Camuñas" if MapData.town == "camunas" else "Madridejos"
	var task := String(hud.obj_text.text) if hud != null else ""
	# Deliveries and fares can put a road name in the HUD. The notice
	# points at the mark instead, leaving the actual route untouched.
	if side != null and side.get("to") is Vector2 and task != "":
		var road: Dictionary = MapData.nearest_road(side["to"])
		if road.has("seg"):
			var street := String(road["seg"].road.get("n",""))
			if not street.is_empty():
				task = task.replace(street,Loc.t("board_target"))
	var title := String(Loc.t("board_walk"))
	var tag := String(Loc.t("menu_chavisca" if chavisca else "menu_story"))
	var photo := "plaza"
	var caption := String(Loc.t("board_square"))
	if coop:
		tag = Loc.t("menu_coop")
		title = room
		task = Loc.t("obj_coop_mode")
	elif side != null or (not chavisca and si >= 0 and si < steps.size() and steps[si]["type"] != "tbc"):
		tag = Loc.t("board_task")
		var card := _story_card() if side == null else ""
		title = Loc.t(card) if card != "" else Loc.t("m_log")
		if card == "m1":
			photo = "almuerzo"
			caption = Loc.t("board_kiosk")
		elif card == "m2":
			photo = "camposanto"
			caption = Loc.t("board_field")
		elif card == "m3":
			photo = "casa"
			caption = town
	elif MapData.town != "":
		title = town
		photo = "estacion"
		caption = town
	var counts := []
	if hud != null:
		for i in 4:
			counts.append(hud.tally.value_text(i))
	var data := {"town":town,"clock":Loc.t("wd_%d" % weekday).to_upper()+" · "+clock_text(),
		"live":live,"sub":sub,"report":_bug_note,"tag":tag,"title":title,"task":task,
		"photo":photo,"caption":caption,"counts":counts}
	if not _bug_note.is_empty():
		sub = _bug_note if sub.is_empty() else sub + "  ·  " + _bug_note
	return {"title":Loc.t("m_pause"),"sub":sub,"items":items,"back":_close_pause,
		"foot":Loc.t("m_foot"),"skin":"tablon","board":data}

func _open_pause() -> void:
	_bug_note = ""
	_pause_shot = null                          # the frame before the menu: a bug report's picture (informe.gd). Not on a
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":      # phone (it could not be reached there) nor headless
		_pause_shot = get_viewport().get_texture().get_image()
	paused = true
	Controls.menu_stick_on = true
	if not _coop_live_net():
		_hold_world(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.next_flyer()
	menu.open("pause")
	# Android may reclaim the game before Godot can process the pause notification.
	if OS.has_feature("android") or autosave_test:
		_save_on_background()

func _close_pause() -> void:
	paused = false
	_backgrounded = false
	_pause_shot = null
	if not _coop_live_net():
		_hold_world(false)
	menu.close()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## The pause stops the world, not just the game's own clock: the physics (the cars rolled on with whatever speed they
## had) and every sound of it, the radio and the engine included (the user, 14 November 2026). The menu's beeps sound.
func _hold_world(on: bool) -> void:
	if on:
		_stop_air_cine(true)
	PhysicsServer3D.set_active(not on)
	CarS.held = on                             # (nor do the cars push themselves meanwhile: car.gd held)
	Sfx.hold(on)
	Ambience.hold(on)
	if pecados != null and pecados.son != null:      # (Camuñas's fiesta has its own players: its drum, its howls)
		pecados.son.hold(on)

## "Informar de un fallo": the pause's line or F12 anywhere (informe.gd writes it; the text also goes to the clipboard)
func report_bug() -> void:
	var shot: Image = null                       # (none on a phone: the tester's own screenshot goes with the text)
	if paused and _pause_shot != null:
		shot = _pause_shot
	elif not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		shot = get_viewport().get_texture().get_image()
	var r: Dictionary = Informe.make(self, shot)
	if paused and menu.visible:                  # (a toast would be under the menu: the words go under PAUSA instead)
		_bug_note = Informe.where_words(r)
		_goto("pause")
	else:
		hud.toast(Informe.where_words(r), 7.0)
	Sfx.jingle([659, 523], 0.08)

## "Estoy atascado": out of the pause, and the phone out (rescate.gd)
func _stuck() -> void:
	_close_pause()
	if rescate != null:
		rescate.start()

## Autosave (the user, 10 Dec 2026: «auto guardado cada hora in-game que venga activado por defecto y se pueda desactivar
## en las opciones», then «mejor cada 2 horas in-game. Para no estar guardando todo el rato»): every two of the game's
## hours (four minutes), into the game's own slot as the pause's «Guardar» does, at a calm moment: not in a talk, a scene,
## a call, a menu, a timed run, the rescue or a faint; if it falls in one, as soon as it is over. Never in the co-op.
## Ajustes > Juego > Autoguardado (on unless turned off). The self-tests leave it alone unless they ask (autosave_test).
const AUTOSAVE_HOURS := 2
var _auto_mark := -1                 # which two hours of the game it was at the last look (-1: count from now)
var _auto_due := false               # two hours have gone by: save at the next calm moment
var autosaves := 0                   # how many it has made (the self-test)
var autosave_test := false
var _backgrounded := false
func autosave_calm(allow_pause := false) -> bool:
	return (phase == "play" or phase == "free") and dlg == null and (not menu.visible or (allow_pause and paused and menu.page == "pause")) and not cine_lock and _ask == null \
		and phone_call == null and comida.faint == null and not (motin != null and motin.busy()) and not (juani != null and juani.hunting()) \
		and not (rescate != null and rescate.on) and not tobogan.riding() and _standby_calm()

# The pause menu, loss of focus and suspension can follow each other in one
# transition. Write the active slot just once, using the periodic save's rules.
func _save_on_background() -> void:
	if _backgrounded:
		return
	if not bool(Settings.data.get("autoguardado", true)) or coop or (Settings.testing and not autosave_test):
		return
	if not autosave_calm(true) or (viaje != null and viaje.save_locked()):
		return
	if _save(save_si):
		_backgrounded = true
		_auto_due = false
		autosaves += 1
		print("autosave: background checkpoint written")

func _autosave_tick() -> void:
	if not _auto_due:
		return
	if not bool(Settings.data.get("autoguardado", true)) or coop or (Settings.testing and not autosave_test):
		_auto_due = false
		return
	if not autosave_calm() or (viaje != null and viaje.save_locked()):
		return
	_auto_due = false
	if _save(save_si):
		autosaves += 1
		hud.saved_mark(Loc.t("t_autosaved"))

func _pause_save() -> void:
	if not _save(save_si):
		return
	hud.toast(Loc.t("t_saved"), 2.5, menu.visible, &"done")
	Sfx.jingle([523, 784], 0.1)

## Back to the main menu with the town as it is, not loaded again (the user, 28 Nov 2026: "si ya está el juego cargado,
## porqué necesita 30 segundos para volver?"; and on the Steam Machine the reload closed the game). Under black,
## everything a game leaves about is put away (_leave_game) and the title comes up as it does after the logo: the town
## from the air, the name, "press any button". Continuar and Nueva partida set all the rest, as they do after a boot.
func _quit_to_menu() -> void:
	if viaje != null and viaje.quit_menu():      # (from a town travelled to: the title is Madridejos's)
		return
	_leave_game()
	_after_intro()

var game_run := 0                    # +1 each time a game is left for the title: a callback of the one before can see it
var _paca_boot: Array = []           # [where, heading] of Tía Paca's car when the town was built
var _boot_stats := {}
## `--preparar` (the installers, the user 29 Nov 2026: "No se puede descomprimir o algo el juego al instalar/actualizar
## para que no tenga que cargar todo cada vez que se abre?"): the game opens once, builds the town as any first start
## does -- the houses' meshes, the cut ground, the dry plants and the graphics card's shaders all kept on the disk --
## and closes before its title, without asking GitHub for a newer version and without touching a save. The first
## real start after installing then reads all that as every other start does.
var preparing := OS.get_cmdline_user_args().has("--preparar")
var _boot_unlocked := {}
## what the scene's reload used to undo: no scene, side job, chase, call, talk or riot going on; out of any car and any
## shop; the counters, the day and the clock as a boot leaves them; the HUD bare. Nothing is saved here.
func _leave_game() -> void:
	porton.reset()
	diario.clear()
	if autos!=null: autos.reset()
	if coartadas!=null: coartadas.reset()
	if rosco!=null: rosco.reset()
	if descansemos!=null: descansemos.reset()
	if cierre!=null: cierre.reset()
	if epilogo!=null: epilogo.reset()
	if sintrom!=null:
		sintrom.reset()
	if archivo!=null:
		archivo.reset()
	if recuerdos!=null:
		recuerdos.reset()
	if olivas!=null:
		olivas.reset()
	if mazo!=null:
		mazo.reset()
	game_run += 1
	paused = false
	_pause_shot = null
	_bug_note = ""
	if coop_lobby != null and coop_lobby.active:
		coop_lobby.close()
	if coop_local != null and coop_local.active:
		coop_local.stop()
	if player != null:
		player.knock_clear()
	if coop_mgr != null and coop_mgr.active:
		coop_mgr.leave_room()
	coop = false
	chavisca = false
	_hold_world(false)
	menu.close()
	hud.fade.modulate.a = 1.0
	if map_open:
		_set_map(false)
	if inventario != null and inventario.open:
		inventario.close()
	if escenas != null:
		escenas.reset()
	if rescate != null:
		rescate.stop()
	if motin != null:
		motin.stop()
	entreno_moto.close(self, false, false)
	if maximiliano!=null and maximiliano.panel!=null and maximiliano.panel.visible:
		maximiliano.panel.close()
	if xandro != null:
		xandro.abort(true)
	if asuntos!=null: asuntos.abort()
	if nadie!=null: nadie.abort()
	if sencillo!=null: sencillo.abort()
	if palmos!=null and palmos.inspection: palmos.abort()
	if side != null:
		_side_drop()
	side = null
	if sabotaje != null and sabotaje.active():
		sabotaje.abort(true)
	if trabajos != null and trabajos.active():
		trabajos.abort()
	side = null
	dlg = null
	_ask = null
	_choice = {}
	phone_call = null
	player.phone = false
	cine_lock = false
	cam_fixed = null
	_mg = {}
	if mending:
		mending.garage.busy = false
	mending = null
	taller_panel.close()
	if autopilot != null:
		_autopilot_off("")
	_stop_air_cine(true)
	police.reset()
	police.muted = false
	limite.reset()
	llamadas.reset()
	comida.reset()
	tow.clear()
	derrape.clear()
	if cacas != null:
		cacas.clear()
	set_target(null, false)
	_drop_car()
	traffic.brofost.reset()
	traffic.primo.reset()
	traffic.gaseosas.reset()
	garaje_casa.clear()
	if paca_car != null and is_instance_valid(paca_car) and not _paca_boot.is_empty():
		paca_car.repair()
		paca_car.place(_paca_boot[0], _paca_boot[1])
		paca_car.park()
	if is_instance_valid(toti_movil):
		toti_movil.return_to_plaza()
	indoors = false
	player.visible = true
	player.p = _home_pavement
	player.sync()
	player.reset_physics_interpolation()
	if rondas != null:
		rondas.home_all()
	# the game's own counters, as a boot leaves them (Continuar and Nueva partida set them again)
	stats = _boot_stats.duplicate(true)
	if asuntos!=null: asuntos.restore()
	if nadie!=null: nadie.restore()
	if palmos!=null: palmos.restore()
	unlocked = _boot_unlocked.duplicate(true)
	money = 0; saffron = 0; bumped = 0; retries = 0; pc = 0; delivered = 0; delivery_time = 0.0
	day_n = 0
	weekday = 0
	recalls = []
	folk.reset()
	_tags_done = false                           # (the walls go back to their peñas for the next game: start_game)
	_step_flag = ""
	si = -1
	save_si = 0
	_protest_over = false
	firmas = null
	set_rain(false, 0.0)
	_dry_up()
	set_time(9.0)
	hud.quiet()
	hud.play_ui.visible = false
	hud.bare = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

## out of the car you are in, wherever it is (it is parked there, its engine off), on foot beside it
func _drop_car() -> void:
	recadera.dismount(false)
	if in_car == null:
		return
	_reset_car_idle()
	in_car.set_speed(Vector2.ZERO)
	in_car.set_rosary(false)
	in_car.seat({})
	in_car.park()
	in_car = null
	player.visible = true
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	hud.speed_slot.visible = false

func _stop_exit_audio() -> void:
	set_process(false)   # A quit requested before _process must not restart the town on the last frame.
	Ambience.stop_all()
	Sfx.stop_all()
	# Movie Maker needs the scene's own sounds (e.g. the delivery van) stopped before its final mix too.
	if OS.has_feature("movie"):
		for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
			for player_node in find_children("*", kind, true, false):
				player_node.stop()

func _quit_app(exit_code := 0) -> void:
	Settings.boot_mark(false)
	_hold_world(false)
	_stop_exit_audio()
	get_tree().quit(exit_code)

# ---------- saving: three slots ----------
const SaveStore = preload("res://scripts/guardado_seguro.gd")

func _slot_path(i: int) -> String:
	return "%s%s%s%d.json" % [save_prefix, MapData.save_tag(), "chavisca_" if chavisca else "", i + 1]      # (the Modo Chavisca's saves apart; and those of a game opened on a town to travel to, --pueblo=)

func _load_slot(i: int):
	return SaveStore.read_slot(_slot_path(i))

func _any_save() -> bool:
	for i in range(3):
		if SaveStore.occupied(_slot_path(i)):
			return true
	return false

func _slot_label(i: int) -> String:
	var d = _load_slot(i)
	if d == null:
		return "%s %d — %s" % [Loc.t("m_slot"), i + 1, Loc.t("m_damaged" if SaveStore.occupied(_slot_path(i)) else "m_empty")]
	if SaveStore.from_backup(_slot_path(i)):
		return "%s %d — %s" % [Loc.t("m_slot"), i + 1, Loc.t("m_backup")]
	if chavisca:                                 # (no missions to name)
		return "%s %d — %s · %d €" % [Loc.t("m_slot"), i + 1, Loc.t("wd_%d" % (int(d.get("weekday", 0)) % 7)), int(d.get("money", 0))]
	var mission := _chapter(_saved_step(d))
	return "%s %d — %s · %s · %d €" % [Loc.t("m_slot"), i + 1, Loc.t("wd_%d" % (int(d.get("weekday", 0)) % 7)), mission, int(d.get("money", 0))]

func _chapter(step: int) -> String:
	for k in range(step, -1, -1):
		if steps[k].has("card"):
			return Loc.t(steps[k]["card"])
	return ""

## Read the checkpoint, never the active world's current objective or neighbours.
func _book_slot(i: int) -> Dictionary:
	var d = _load_slot(i)
	if d == null:
		var unavailable: String = Loc.t("m_damaged" if SaveStore.occupied(_slot_path(i)) else "m_empty")
		return {"text": unavailable, "mission": unavailable, "plain": true}
	var step := _saved_step(d)
	var s: Dictionary = steps[step]
	var st: Dictionary = d.get("stats", {})
	var at_clock := String(d.get("town", MapData.town)) == "camunas" and ViajeS.has_town("camunas") and ViajeS.died != "camunas"
	var mission := _chapter(step)
	var who := String(s.get("passenger", s.get("npc", "")))
	var task := "book_task"
	var obj := String(s.get("obj", "obj_free"))
	var args := []
	if s["type"] == "sign":
		obj = "book_sign"
		who = "alberto"
	elif s["id"] == "sleep":
		obj = "obj_sleep"
	elif s["id"] == "puente":
		who = "alberto"
	elif s["id"] == "load":
		who = "loli"
	elif s.id=="loli" and st.get("gar_paca","")=="porton":
		who = "paca"
		obj = "gp_obj"
	if chavisca or at_clock or s["type"] == "tbc":
		task = "book_free"
		who = ""
		mission = Loc.t("menu_chavisca" if chavisca else "book_free")
		obj = "obj_chavisca" if chavisca else ("obj_visita_camunas" if at_clock else "obj_free")
		if not chavisca and st.get("careta_called", false) and not st.get("careta_done", false):
			mission = Loc.t("careta_title")
			task = "book_task"
			who = "maruja"
			obj = "obj_careta_pick"
			if st.get("careta_on", false):
				obj = "obj_careta_ver" if at_clock else "obj_careta_ir"
				if int(st.get("careta_cual", 0)) > 0:
					obj = "obj_careta_volver_c" if at_clock else "obj_careta_volver"
				elif at_clock and st.get("careta_visto", false):
					obj = "obj_careta_careta"
				elif at_clock and float(d.get("clock", 9.0)) >= 13.5:
					obj = "obj_careta_manana"
		elif not chavisca and not at_clock:
			var next := BookS.after_bridge(st, int(d.get("pc", 0)), int(ArreglosS.PLACES["estacion"]["cost"]))
			if not next.is_empty():
				task = "book_task"
				mission = Loc.t(next[0])
				who = next[1]
				obj = next[2]
				if obj in ["obj_est_tres", "obj_est_pc", "uc_obj"]:
					args.append(next[3])
	if SaveStore.from_backup(_slot_path(i)):
		mission = Loc.t("m_backup")
	var mins := posmod(floori(float(d.get("clock", 9.0)) * 60), 1440)
	var detail := "%s · %02d:%02d · %d €" % [Loc.t("wd_%d" % posmod(int(d.get("weekday", 0)), 7)), mins / 60, mins % 60, int(d.get("money", 0))]
	var objective: String = Loc.t(obj)
	if not args.is_empty():
		objective = objective % args
	return {"text": mission + " · " + detail, "mission": mission, "summary": detail, "task": Loc.t(task), "objective": objective,
		"camunas": at_clock, "who": who, "face": Creator.look(Creator.clean(d.get("look"))), "do": _open_saved.bind(i)}

func _open_saved(i: int) -> void:
	if menu.book != null:
		if menu.book.loading:
			return
		menu.book.show_slots(menu._items, i, true)
		# Display the selected page before synchronous restoration, with no fixed delay.
		if DisplayServer.get_name() != "headless":
			await get_tree().process_frame
			await get_tree().process_frame
	_continue(i)
	if menu.visible and menu.book != null:   # slot removed or recovery write failed
		menu.close()
		menu.open("slots")

## Keep only the 2D sheet alive across the scene change. The new game picks it up in _ready.
func keep_book(i: int) -> void:
	var layer := CanvasLayer.new()
	layer.name = BookS.BOOK_LAYER
	layer.layer = 95
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(layer)
	if menu.book != null and menu.book.loading:
		menu.book.reparent(layer, false)
		menu.book = null
	else:
		var b := BookS.new()
		layer.add_child(b)
		b.show_slots(_menu_page("slots")["items"], i, true)

## the step a save resumes from. Saves from before the missions were one chain counted steps per day: map those.
func _saved_step(d: Dictionary) -> int:
	var step := 0
	if not d.has("day"):
		step = clampi(int(d["si"]), 0, steps.size() - 1)
	else:
		var old: int = int(d["si"])
		var id := "paca"
		if int(d["day"]) == 0:
			id = "paca" if old < 3 else ("maruja" if old < 5 else "home")
		else:
			id = "call" if old < 4 else "alberto"
		step = Missions.index_of(id)
	var st = d.get("stats")
	if st is Dictionary:
		if st.has("puente") and step <= Missions.index_of("puente"):
			step = Missions.index_of("tbc")
		elif st.has("pc_on") and step <= Missions.index_of("alberto_back"):
			step = Missions.index_of("puente")
	return step

func _slot_data(step: int) -> Dictionary:
	garaje_casa.snapshot()
	return {"day_n": day_n, "folk": folk.data, "weekday": weekday, "clock": clock, "unlocked": unlocked, "stats": stats, "si": step, "look": look_sel, "money": money, "saffron": saffron, "bumped": bumped, "retries": retries,
		"delivered": delivered, "delivery_time": delivery_time, "meals": [comida.day, comida.meals], "pc": pc, "chavisca": chavisca}

func _save_error() -> void:
	if hud != null:
		hud.toast_warning(Loc.t("t_save_error"), 6.0, menu != null and menu.visible)

func _save(step: int) -> bool:
	if coop or (viaje != null and viaje.save_locked()):
		return false
	if viaje != null and viaje.visiting():
		return viaje.save()
	save_si = step   # the in-memory checkpoint remains the one to retry if the disk is full
	if SaveStore.write_slot(_slot_path(slot), _slot_data(step)):
		return true
	_save_error()
	return false

func _continue(from_slot: int) -> void:
	var d = _load_slot(from_slot)
	if d == null:
		return
	if viaje != null and viaje.takes(d, from_slot):      # (a save that is in another town, or a visit to this one: viaje.gd)
		return
	slot = from_slot
	clock_hold = false                          # (a hold left by a scene a game was quit in)
	weekday = int(d.get("weekday", 0)) % 7
	unlocked = d.get("unlocked", {})
	stats = d.get("stats", {})
	# Older saves can have completed the errand before the bags existed.
	if stats.get("eco_done", false):
		stats["bolsas"] = true
	chismes.restore_local_news()
	day_n = int(d.get("day_n", 0))
	folk.restore(d.get("folk", {}))
	folk.meet("paca")
	comunidad.loaded()                           # (a game from before the Comunidad: whoever it knew, met)
	menu.close()
	look_sel = Creator.clean(d.get("look"))
	if look_sel[ROPA] == Creator.manchega_index and not (anuncios != null and anuncios.premium):
		look_sel[ROPA] = Creator.OPTIONS[ROPA].values.find(Creator.PENA_TEE)
	_apply_look()
	padron.plaque()                              # ("Casa de ..." over your door, if the save has your name)
	money = int(d.get("money", 0))
	saffron = int(d.get("saffron", 0))
	bumped = int(d.get("bumped", 0))
	retries = int(d.get("retries", 0))
	delivered = int(d.get("delivered", 0))
	delivery_time = float(d.get("delivery_time", 0.0))
	pc = int(d.get("pc", 0))
	comida.reset()
	var ate = d.get("meals")
	if ate is Array and ate.size() == 2:
		comida.day = int(ate[0])
		comida.meals = int(ate[1])
	set_time(float(d.get("clock", 9.0)))
	start_game(_saved_step(d))
	NovedadesS.migrate(self)

# ---------- new game: prologue -> character creation -> cutscene ----------
func _new_game(into_slot := -1) -> void:
	slot = maxi(into_slot, 0)
	menu.close()
	phase = "prologue"
	hud.ov_logo.visible = false
	hud.hide_overlay()
	hud.fade.modulate.a = 1.0
	story_i = -1                                 # the sealed envelope
	if chavisca:                                 # (no story: straight to your character)
		_start_creator()
		return
	hud.show_story(story_i)

func _story_next(step := 1) -> void:
	if step < 0 and story_i <= 0:
		return
	story_i += step
	if story_i < Loc.t("prologue").size():
		hud.show_story(story_i)
		Sfx.beep(330.0, 0.06, 1, -18.0)
	else:
		hud.hide_story()
		_start_creator()

func _start_creator() -> void:
	_cancel_title_seq(true)
	phase = "creator"
	stats.erase("nombre")                        # (a new game: nobody on the Padrón yet, and no name over the door)
	padron.plaque()
	set_time(9.0)                                # (the light the story starts in: Monday morning, as the first mission will be)
	creator_row = 1
	creator_tab = 0
	_creator_first = 0
	var fo := get_viewport().gui_get_focus_owner()
	if fo != null:
		fo.release_focus()
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 0.8)
	if named.has("paca"):
		named["paca"].visible = false
	_refresh_creator()

## something that keeps your feet on the ground (a talk, a minigame)
func indoors_busy() -> bool:
	return dlg != null or frozen_now()

func frozen_now() -> bool:
	return phase != "play" and phase != "free"

## makes it rain, or stop, for a while (the weather itself decides once a day: _rain_today)
func set_rain(on: bool, for_seconds := 240.0) -> void:
	raining = on
	_rain_left = for_seconds

## the hours one day's shower comes and goes, or Vector2.ZERO on the nine days in ten with none
static func rain_of(dice: RandomNumberGenerator) -> Vector2:
	if dice.randf() >= RAIN_DAY:
		return Vector2.ZERO
	var from := dice.randf_range(7.0, 18.0)
	return Vector2(from, from + dice.randf_range(3.0, 6.0))

const ParadeS = preload("res://scripts/cabalgata.gd")
func _parade_day() -> bool:
	return recuerdos != null and recuerdos.parade != null and recuerdos.parade.scheduled(recuerdos.today, stats.get(recuerdos.KEY, {}))

## Is it time for today's shower? The dice are thrown once for each day and kept with the game (stats), so that loading
## it again brings the same weather. The first day is always dry.
func _rain_today() -> bool:
	if not rain_rolls:
		return false
	var plan = stats.get("lluvia")
	if not (plan is Array) or plan.size() != 3 or int(plan[0]) != day_n:
		var dice := RandomNumberGenerator.new()
		dice.randomize()
		var hours := rain_of(dice) if day_n > 0 else Vector2.ZERO
		var kept = stats.get("lluvia_mañana")
		if kept is Array and kept.size() == 3 and int(kept[0]) == day_n:      # (yesterday's, put off for the parade)
			hours = Vector2(float(kept[1]), float(kept[2]))
		stats.erase("lluvia_mañana")
		plan = [day_n, hours.x, hours.y]
		stats["lluvia"] = plan
	# It never rains on the parade (the user, 25 Dec 2026: «Que no llueva durante la cabalgata, como excepción», «Si toca
	# lluvia durante la cabalgata la pasamos al día siguiente»): a shower that would reach it falls the day after instead.
	# (An hour before it sets off, too: the clouds have to clear.)
	if float(plan[2]) > ParadeS.START - 1.0 and float(plan[1]) < ParadeS.END and _parade_day():
		stats["lluvia_mañana"] = [day_n + 1, plan[1], plan[2]]
		plan = [day_n, 0.0, 0.0]
		stats["lluvia"] = plan
	return clock >= float(plan[1]) and clock < float(plan[2])

## not a drop left, nor a wet road, nor the bridge across: back at the title
func _dry_up() -> void:
	rain = 0.0
	road_wet = 0.0
	tormenta.reset()
	if _rain_fx != null:
		_no_drops()
	if pasarela != null:
		pasarela.reset()

## somewhere the rain does not reach (the sets, but for those open to the sky: the football ground, the summer pool)
func under_roof() -> bool:
	return indoors and not (inside_of != null and inside_of.get("al_aire") == true)

## the same, and what has a roof out in the town: the rain stops and is heard on it (the sky stays as it is)
func sheltered() -> bool:
	if under_roof():
		return true
	var cam := get_viewport().get_camera_3d()
	return cam != null and not indoors and world.mercamona != null and world.mercamona.covered(cam.global_position)

func _no_drops() -> void:
	_rain_fx.emitting = false
	_rain_fx.restart()
	_rain_fx.emitting = false
	Parts.still(_rain_fx)

func _make_drops() -> void:
	_rain_fx = CPUParticles3D.new()
	var drop := BoxMesh.new()
	drop.size = Vector3(0.013, 0.62, 0.013)
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.78, 0.86, 0.95, 0.5)
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wet.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # (none across your face like a pole)
	wet.distance_fade_min_distance = 1.8
	wet.distance_fade_max_distance = 5.0
	drop.material = wet
	_rain_fx.mesh = drop
	_rain_fx.amount = 1500
	_rain_fx.lifetime = 0.9
	_rain_fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain_fx.emission_box_extents = Vector3(22.0, 0.5, 22.0)
	_rain_fx.direction = Vector3(0.08, -1.0, 0.0)
	_rain_fx.spread = 2.0
	_rain_fx.gravity = Vector3.ZERO
	_rain_fx.initial_velocity_min = 24.0
	_rain_fx.initial_velocity_max = 28.0
	_rain_fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_fx.emitting = false
	add_child(_rain_fx)
	_rain_fx.set_meta("least", 0.2)
	Parts.thin(_rain_fx)                     # (as many drops as the particles option allows)

## All that the rain brings -- the drops, the water of the streets and of the river, its splashes, the bolt -- drawn for
## three frames behind the loading board. A phone's graphics card works out how to draw each new thing the moment it is
## first seen, and with the first drops everything is new (Optimización, 25 Dec 2026).
func _ensaya_lluvia() -> void:
	if _rain_fx == null:
		_make_drops()
	var bits: Array = crecida.ensaya(cam) if crecida != null else []
	tormenta.ensaya(cam)
	_rain_fx.global_position = cam.global_position + Vector3(0.0, 14.0, 0.0)
	_rain_fx.preprocess = _rain_fx.lifetime          # (all the way down already in the first frame)
	Parts.puff(_rain_fx, true)
	for i in 3:
		await get_tree().process_frame
	for n: Node in bits:
		n.queue_free()
	_rain_fx.preprocess = 0.0
	_no_drops()

## The day's weather: one day in ten it rains for three to six hours (six to twelve minutes). While it rains the drops come down round the camera and the steel bridge of the Arroyuelo Medio is let down across the street.
func _weather_tick(dt: float) -> void:
	if coop and coop_mgr != null:
		raining = bool(coop_mgr.cfg.get("rain", raining))
	else:
		_rain_left -= dt
		if _rain_left <= 0.0:
			raining = _rain_today()
	if recuerdos != null and recuerdos.parade != null and recuerdos.parade.active:      # (asked for by hand, or in the co-op room: not on the parade either)
		raining = false
	rain = move_toward(rain, 1.0 if raining else 0.0, dt / 5.0)
	road_wet = move_toward(road_wet, rain, dt / (10.0 if rain > road_wet else 60.0))
	tormenta.tick(dt, stats.get("lluvia") if rain_rolls and _rain_left <= 0.0 and not coop else null)
	if _rain_fx == null:
		_make_drops()
	Parts.puff(_rain_fx, rain > 0.05 and not sheltered())
	var pelt := lerpf(1.0, 1.35, tormenta.hard)       # (longer, faster drops at the hardest of it: no more of them)
	_rain_fx.scale_amount_min = pelt
	_rain_fx.scale_amount_max = pelt * 1.15
	_rain_fx.initial_velocity_min = 24.0 * pelt
	_rain_fx.initial_velocity_max = 28.0 * pelt
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_rain_fx.global_position = cam.global_position + Vector3(0.0, 14.0, 0.0)
	if pasarela != null:
		pasarela.tick(dt, raining or (crecida != null and crecida.hondo(pasarela.p, true) > 0.03))      # (and until the street has drained)

## Whoever you are taking somewhere (a step's "passenger") follows you about on foot, a couple of paces behind, and
## rides beside you when you drive (_enter_car seats them; _exit_car lets them out).
func _passenger_tick(dt: float) -> void:
	if phase != "play" or si >= steps.size() or not steps[si].has("passenger") or dlg != null:
		return
	var n = named[steps[si]["passenger"]]
	if n.away or n.state == "fly" or n.state == "down":
		return
	if in_car != null and (in_car.vel.length() > 2.0 or n.p.distance_to(in_car.p) < 3.6):       # they get in beside you (and if you drove off first, they were quicker than they look)
		n.away = true
		n.visible = false
		in_car.seat(n.look, 1)
		return
	var to: Vector2 = (in_car.p if in_car != null else player.p) - n.p          # on foot they come after you; if you are waiting in the car, to the car
	var d := to.length()
	if d > 40.0 and in_car == null:                           # left far behind (a door, a fence): they turn up again
		n.p = player.p - Vector2(sin(player.h), cos(player.h)) * 1.8
		n.sync()
	elif d > 2.4:
		var sp := clampf(1.6 + (d - 2.4) * 1.4, 1.6, 7.5)
		n.walk(to / d, sp)
		n.h = lerp_angle(n.h, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
		n.anim(true, dt, sp)
		n.sync()
	else:
		n.h = lerp_angle(n.h, atan2(to.x, to.y), 1.0 - exp(-6.0 * dt))
		n.anim(false, dt, 0.0)
		n.sync()
	n.home = n.p

## applies look_sel to the player model and to how people address them
func _apply_look() -> void:
	look_sel = Creator.clean(look_sel)
	if phase!="creator" and fisico.shape()!="":
		var worn := Creator.look(look_sel)
		worn.physique = fisico.shape()
		player.set_look(worn)
		Loc.fem = look_sel[9] == 1
		return
	player.set_look(Creator.look(look_sel))
	Loc.fem = look_sel[9] == 1

var _creator_first := 0             # the first of a page's rows the creator's panel shows
func _refresh_creator() -> void:
	_apply_look()
	var names: Array = Loc.t("c_names")
	var values: Array = Loc.t("c_values")
	var rows: Array = Creator.TABS[creator_tab]
	# (a page longer than the panel's rows -- Lustre, since La Pili's canas, eyebrow colour and nose, 25 Nov 2026 --
	# shows the rows round the cursor, moving only when the cursor goes past the top or the bottom)
	var room: int = hud.CREATOR_ROWS
	_creator_first = clampi(_creator_first, creator_row - room, creator_row - 1)
	_creator_first = clampi(_creator_first, 0, maxi(rows.size() - room, 0))
	var shown: Array = []
	for row in range(_creator_first, mini(rows.size(), _creator_first + room)):
		var i: int = rows[row]
		var off: bool = Creator.not_used(look_sel, i)       # (a cap's colour with no cap, a hairstyle with no hair...)
		shown.append({"name": names[i], "value": "—" if off else String(values[i][look_sel[i]]), "colour": Creator.swatch(i, look_sel[i]), "off": off})
	var more_up: int = _creator_first
	var more_dn: int = maxi(0, rows.size() - (_creator_first + room))
	var cr_title: String = ("%s · J%d/%d" % [Loc.t("c_title"), _coop_editing_slot, _coop_split_total]) if (_coop_editing_char and _coop_split_total > 1) else String(Loc.t("c_title"))
	hud.show_creator(cr_title, shown, Loc.t("c_tabs"), creator_tab, creator_row - 1 - _creator_first, more_up, more_dn, int(look_sel[11]))
	if hud.ficha!=null: hud.ficha.fit_model(player)

## In the creator, the easel with the peña's graffiti (the user, 16 November 2026: "El grafiti debe salir también durante
## el selector de personaje. Quizás en un cuadro en un caballete al lado del personaje"): a step behind you and to the
## side the camera leaves free, its canvas turned to the camera. `at` is where you stand, `f` the way you face, `eye`
## the camera.
## No longer (the same day, it went into the wall behind you: "Que tal si ponemos el grafiti en la fachada de la casa,
## encima de la puerta"): the peña's logo is sprayed over your door for good (casa_dentro.gd _front_tag), and it is in
## sight in the creator. caballete.gd stays, unused. Here the front's logo only follows the peña being chosen, at once.
func _creator_easel(_at: Vector2, _f: Vector2, _eye: Vector2) -> void:
	if casa != null and casa.pena != int(look_sel[11]):
		casa.set_pena(int(look_sel[11]))

func _hide_easel() -> void:
	if caballete != null:
		caballete.visible = false

## puts the cursor of the character creator on this option, whichever page it is on
func creator_goto(option: int) -> void:
	var at: Array = Creator.where(option)
	creator_tab = at[0]
	creator_row = at[1]

## what: up | down | left | right | random | tab | tab_prev | accept | back
## The page turns only with the shoulder buttons or Tab ("tab", "tab_prev"), or going on and back (Siguiente, Volver);
## the arrows only ever go up and down the options and change them (the user, 16 November 2026: "solo quiero cambiar
## de pestaña con los gatillos de mando o las teclas asignadas del teclado o avanzando/retrocediendo en la creación").
## Rows count from 1.
func _creator_input(what: String) -> void:
	if what in ["rotate_left","rotate_right"]:
		_face_turn += PI / 6.0 if what == "rotate_right" else -PI / 6.0
		return
	var rows: Array = Creator.TABS[creator_tab]
	var n := rows.size()
	creator_row = clampi(creator_row, 1, n)
	match what:
		"up":
			creator_row = (creator_row + n - 2) % n + 1
		"down":
			creator_row = creator_row % n + 1
		"scroll_up":
			if _creator_first <= 0:
				return
			_creator_first = maxi(0, _creator_first - 1)
			creator_row = clampi(creator_row, _creator_first + 1, _creator_first + hud.CREATOR_ROWS)
		"scroll_down":
			var max_first := maxi(0, n - hud.CREATOR_ROWS)
			if _creator_first >= max_first:
				return
			_creator_first = mini(max_first, _creator_first + 1)
			creator_row = clampi(creator_row, _creator_first + 1, mini(n, _creator_first + hud.CREATOR_ROWS))
		"left", "right":
			var opt: int = rows[creator_row - 1]
			var count: int = Creator.OPTIONS[opt]["values"].size()
			look_sel[opt] = (look_sel[opt] + (1 if what == "right" else count - 1)) % count
			while Creator.skipped(opt, look_sel[opt]):              # (what only the wardrobe has, or what is now an option of its own: not here)
				look_sel[opt] = (look_sel[opt] + (1 if what == "right" else count - 1)) % count
		"random":
			look_sel = Creator.random_tab(look_sel, creator_tab)
		"tab", "tab_prev":                       # the next page (or the one before), wherever the cursor is
			creator_tab = (creator_tab + (1 if what == "tab" else Creator.TABS.size() - 1)) % Creator.TABS.size()
			creator_row = clampi(creator_row, 1, Creator.TABS[creator_tab].size())
		"tab_0", "tab_1":                        # a finger on a tab (a touch screen has no shoulder buttons nor Tab: hud.gd)
			creator_tab = clampi(int(what.substr(4)), 0, Creator.TABS.size() - 1)
			creator_row = clampi(creator_row, 1, Creator.TABS[creator_tab].size())
		"accept":                                # Lustre: on to Pintas; Pintas: done
			if creator_tab == 0:
				creator_tab = 1
				creator_row = clampi(creator_row, 1, Creator.TABS[1].size())
			else:
				_finish_creator()
				return
		"back":                                  # Pintas: back to Lustre (or cancel back to co-op menu on Lustre)
			if creator_tab == 0:
				if _coop_editing_char:
					_coop_cancel_creator()
				return
			creator_tab = 0
			creator_row = clampi(creator_row, 1, Creator.TABS[0].size())
		_:
			if what.begins_with("row_prev_") or what.begins_with("row_next_") or what.begins_with("row_val_"):
				var next := what.begins_with("row_next_") or what.begins_with("row_val_")
				var prefix_len := 8 if what.begins_with("row_val_") else 9
				var target := _creator_first + int(what.substr(prefix_len)) + 1
				if target < 1 or target > n:
					return
				creator_row = target
				var opt: int = rows[creator_row - 1]
				if not Creator.not_used(look_sel, opt):
					var count: int = Creator.OPTIONS[opt]["values"].size()
					look_sel[opt] = (look_sel[opt] + (1 if next else count - 1)) % count
					while Creator.skipped(opt, look_sel[opt]):
						look_sel[opt] = (look_sel[opt] + (1 if next else count - 1)) % count
			elif what.begins_with("row_"):
				var target := _creator_first + int(what.substr(4)) + 1
				if target < 1 or target > n:
					return
				creator_row = target
			else:
				return
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_refresh_creator()

func _finish_creator() -> void:
	hud.hide_creator(true)
	_hide_easel()
	money = 0; saffron = 0; bumped = 0; retries = 0; pc = 0
	padron.open(func():                          # (the town hall puts you on its roll first: your name. padron.gd)
		hud.close_ficha()
		if _coop_editing_char:
			var slot_done := _coop_editing_slot
			coop_mgr.set_local_profile(slot_done, String(stats.get("nombre", coop_mgr.local_name(slot_done))).substr(0, 16), look_sel.duplicate())
			if _coop_after_char == "__split_launch__" and slot_done < _coop_split_total:
				_coop_edit_character(slot_done + 1)
				return
			var after := _coop_after_char
			var arg := _coop_pending_arg
			_coop_editing_char = false
			_coop_editing_slot = 1
			_coop_after_char = ""
			_coop_pending_arg = ""
			if after == "__split_launch__":
				var devs := _coop_split_devs.duplicate()
				_coop_split_total = 0
				_coop_start_split(devs)
				return
			_coop_split_total = 0
			if after == "__host_relay__":
				_coop_return_to_menu("coop_host")
				_coop_host_relay()
				return
			if after == "__host_lan__":
				_coop_return_to_menu("coop_host")
				_coop_host_lan()
				return
			if after == "__join_code__":
				_coop_return_to_menu("coop_join")
				_coop_join_code_now(arg)
				return
			if after == "__join_direct__":
				_coop_return_to_menu("coop_lan")
				_coop_join_direct_now(arg)
				return
			var next_page := after if after != "" else ("coop_split" if slot_done >= 2 else "coop")
			_coop_return_to_menu(next_page)
			return
		if chavisca:
			_start_chavisca_flyover()
			return
		_save(0)
		_start_flyover())

## every minigame open in the Modo Chavisca (the user, 23 Nov 2026: "Todos los minijuegos deberán estar desbloqueados,
## Recress, Ajedrez"): the boxing, the ham riot and the mayor's chess, the Galaxy Recress open with its Tokken 9, the
## chess mission done
func _chavisca_unlock() -> void:
	if MapData.town != "":                       # (a town to travel to has none of Madridejos's minigames, machines or boards)
		return
	for mg in Missions.MINIGAMES:
		if int(unlocked.get(mg, 0)) < 1 and (coop or not Missions.MINIGAMES[mg].get("run", false)):      # (Koke's taxi: open in Co-op, never rings in Golismeo)
			unlocked[mg] = 1
	if String((stats.get("recress", {}) as Dictionary).get("stage", "")) != "hecho":
		stats["recress"] = {"stage": "hecho", "posters": []}
	if not stats.has("ajedrez"):
		stats["ajedrez"] = day_n
	if coop:
		stats["koke_ok"] = true
		stats["xandro_won"] = true
		stats["vizum"] = true
		if coop_mgr != null and bool(coop_mgr.cfg.get("free_money", true)):
			money = maxi(money, 9999)

## The Modo Chavisca's opening (the user, 23 Nov 2026: "una nueva cinemática introductoria para el modo Chavisca. Que
## hable de que hoy parece un día tranquilo. De que deberías ir a tomar el fresco, hablar con los vecinos. Que se
## encuadren varios de los edificios más complejos que hemos hecho"): the town crier over the hand-built places, one
## camera move a line, and down to your own door. CHAVISCA_SHOTS: [the world's field, the bearing the camera starts
## from and the one it ends at (degrees round the place, 0 = from the north... as atan2(x, z)), how far out (x its size)].
const CHAVISCA_SHOTS := [["petril", 200.0, 150.0, 2.2], ["plaza", 30.0, -20.0, 1.2], ["toros", 120.0, 70.0, 1.7],
	["molino", 250.0, 200.0, 2.4], ["almazara", 160.0, 110.0, 1.6], ["caridad", 300.0, 250.0, 1.2]]
func _start_chavisca_flyover() -> void:
	if MapData.town != "":                       # (a town to travel to: no tour of Madridejos's places; straight out on its street)
		player.p = _home_pavement
		player.sync()
		_chavisca_begin()
		return
	phase = "flyover"
	set_time(9.0)
	player.p = _home_pavement
	player.sync()
	named["paca"].visible = false
	hud.cine(true)
	_fly_shots = []
	for c in CHAVISCA_SHOTS:
		_fly_shots.append(_place_shot(world.get(c[0]) if world != null else null, deg_to_rad(c[1]), deg_to_rad(c[2]), c[3]))
	var u: Vector2 = _start["u"]                  # down the street to your door, as the story's fly-over ends
	var to_door: Vector2 = HOME_DOOR - (_start["p"] as Vector2)
	to_door = (to_door - u * to_door.dot(u)).normalized()
	var road_mid: Vector2 = _start["p"]
	var stand: Vector2 = road_mid - to_door * minf(1.9, MapData.room_at(road_mid - to_door * 2.0) + 1.0) - u * 6.0
	var high: Vector2 = road_mid - to_door * 16.0 - u * 85.0
	var aim: Vector2 = player.p + to_door * 0.6
	var gy: float = MapData.height(player.p)
	_fly_shots.append([Vector3(high.x, gy + 55.0, high.y), Vector3(stand.x, gy + 2.3, stand.y), Vector3(aim.x, gy + 1.5, aim.y)])
	_fly_in_reach()
	_fly_i = -1
	say(Loc.t("n_narrator"), Loc.t("flyover_chavisca"), "old_m", func():
		hud.cine(false)
		_chavisca_begin())

## a camera move round one of the hand-built places: from bearing a0 to a1, coming in and down; over the church if
## the place is not there
func _place_shot(node, a0: float, a1: float, out: float) -> Array:
	var mid := Vector3(_title_center.x, MapData.height(_title_center), _title_center.y)
	var r := 40.0
	var tall := 12.0
	if node != null:
		var box := AABB()
		var first := true
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var local: AABB = mi.get_meta(&"sitio_aabb") if mi.has_meta(&"sitio_aabb") else (mi as MeshInstance3D).get_aabb()
			var b: AABB = (mi as MeshInstance3D).global_transform * local
			if b.size.x > 250.0 or b.size.z > 250.0:
				continue                         # (a ground under it all)
			box = b if first else box.merge(b)
			first = false
		if not first:
			var c := box.get_center()
			mid = Vector3(c.x, MapData.height(Vector2(c.x, c.z)), c.z)
			r = clampf(maxf(box.size.x, box.size.z) / 2.0, 10.0, 70.0)
			tall = clampf(box.end.y - mid.y, 4.0, 40.0)
	var d0 := Vector3(sin(a0), 0.0, cos(a0))
	var d1 := Vector3(sin(a1), 0.0, cos(a1))
	return [mid + d0 * r * out * 1.25 + Vector3.UP * (tall + r * 0.9), mid + d1 * r * out + Vector3.UP * (tall * 0.7 + r * 0.45),
		mid + Vector3.UP * tall * 0.4]

## The Modo Chavisca's start, after the Padrón: no fly-over, no Tía Paca; a clean game as the cutscene's end makes it,
## out on your own pavement at the end of the story (the "tbc" step: nothing to do), saved there.
func _chavisca_begin() -> void:
	if world.lotes != null and world.lotes.districts != null:
		world.lotes.districts.anticipate()
	weekday = 0
	unlocked = {}
	var nombre = stats.get("nombre")
	stats = {}
	if nombre != null:
		stats["nombre"] = nombre
	stats.erase("tintes")
	stats["armario"] = Creator.wardrobe_from(look_sel)
	day_n = 0
	folk.reset()
	comunidad.fresh(false)                       # (the Golismeo: everyone locked, the talks open them)
	recalls = []
	comida.reset()
	set_time(9.0)
	start_game(_idx("tbc"))
	_save(si)

## Before meeting Tía Paca: the camera drifts over the town while the town crier explains the place.
## One camera move per line; the last one comes down to the street where she is waiting.
func _start_flyover() -> void:
	porton.park()
	phase = "flyover"
	var paca = named["paca"]
	paca.visible = true
	paca.p = player.p + (_start["u"] as Vector2) * 2.3
	paca.home = paca.p
	hud.cine(true)
	var church := _title_center
	var plaza := MapData.poi("Plaza del Ayuntamiento")
	var mill := MapData.poi("Molino")
	var bar: Vector2 = props.terrazas[1]["p"] if props.terrazas.size() > 1 else plaza
	var home: Vector2 = (player.p + paca.p) / 2.0
	var shot := func(c: Vector2, from: Vector2, h0: float, to: Vector2, h1: float, look_h: float) -> Array:
		var gy: float = MapData.height(c)
		return [Vector3(c.x + from.x, gy + h0, c.y + from.y), Vector3(c.x + to.x, gy + h1, c.y + to.y), Vector3(c.x, gy + look_h, c.y)]
	_fly_shots = [
		shot.call(church, Vector2(-150, 110), 95.0, Vector2(40, 90), 60.0, 8.0),
		shot.call(plaza, Vector2(45, 40), 26.0, Vector2(-30, 30), 15.0, 5.0),
		_terraza_shot(bar, shot),
		shot.call(mill, Vector2(60, 40), 22.0, Vector2(-45, 40), 14.0, 7.0),
		shot.call(home, Vector2(-70, -80), 55.0, Vector2(-7, -8), 4.5, 1.4),
	]
	if MapData.houses.any(func(hd): return hd["id"] == "alemania_5"):
		# The last one comes down the Calle de Alemania and stops across the street from the house you inherit: the two
		# of you on its pavement, its front behind you. (It used to end behind the houses, looking at a neighbour's back.)
		var along: Vector2 = _start["u"]
		var to_door: Vector2 = (HOME_DOOR - (_start["p"] as Vector2))
		to_door = (to_door - along * to_door.dot(along)).normalized()        # straight across the street, towards your door
		var road_mid: Vector2 = _start["p"]
		var across: float = minf(1.9, MapData.room_at(road_mid - to_door * 2.0) + 1.0)     # (not so far over that the neighbour at her door opposite gets into the picture)
		var stand: Vector2 = road_mid - to_door * across - along * 6.0
		var high: Vector2 = road_mid - to_door * 16.0 - along * 85.0
		var aim: Vector2 = home + to_door * 1.2
		_fly_shots[_fly_shots.size() - 1] = [Vector3(high.x, MapData.height(home) + 55.0, high.y), Vector3(stand.x, MapData.height(home) + 2.3, stand.y),
			Vector3(aim.x, MapData.height(home) + 1.7, aim.y)]
	_fly_in_reach()
	_fly_i = -1
	say(Loc.t("n_narrator"), Loc.t("flyover"), "old_m", _start_cutscene)

## The opening's look at a bar's tables, with no house in the way: the camera went by a fixed path round whichever terrace
## came second in the list, and since the one by the church is built by hand that was through a wall (the user, 24 Dec
## 2026: «graba una terraza cerca de la iglesia del Salvador, el problema es que clippea por dentro y se ve rara»). The
## same move is tried turned round the tables, then round the other terraces, nearest first.
func _terraza_shot(bar: Vector2, shot: Callable) -> Array:
	var space := get_world_3d().direct_space_state
	var spots: Array = [bar]
	for t in props.terrazas:
		if not spots.has(t["p"]):
			spots.append(t["p"])
	spots.sort_custom(func(a, b): return a.distance_squared_to(bar) < b.distance_squared_to(bar))
	for c: Vector2 in spots:
		for turn in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
			var sh: Array = shot.call(c, Vector2(13, 9).rotated(turn), 6.5, Vector2(-9, 11).rotated(turn), 4.0, 1.2)
			if _path_clear(space, sh):
				return sh
	return shot.call(bar, Vector2(13, 9), 6.5, Vector2(-9, 11), 4.0, 1.2)

## a camera's glide [from, to, what it looks at] keeps a metre off every wall and sees what it looks at all along
func _path_clear(space: PhysicsDirectSpaceState3D, sh: Array) -> bool:
	var ball := SphereShape3D.new()
	ball.radius = 1.0
	var near := PhysicsShapeQueryParameters3D.new()
	near.shape = ball
	near.collision_mask = 1
	if not _shot_open(space, sh[0], sh[1]):
		return false
	for i in 9:
		var eye: Vector3 = (sh[0] as Vector3).lerp(sh[1], i / 8.0)
		near.transform = Transform3D(Basis(), eye)
		if not space.intersect_shape(near, 1).is_empty() or _shot_clear(space, sh[2], eye) < 0.8:
			return false
	return true

## A phone draws the town 175 or 300 m out, in a fog that is whole there (apply_graphics): seen from farther off, the
## opening's first shot was nearly white (0.6.2 on a Realme, 23 Dec 2026). There, each shot comes in along its own line
## towards what it looks at, to where the fog begins. A computer's flight stays as it was.
func _fly_in_reach() -> void:
	if env.fog_mode != Environment.FOG_MODE_DEPTH:
		return
	for sh in _fly_shots:
		for i in 2:
			var out: Vector3 = sh[i] - sh[2]
			if out.length() > env.fog_depth_begin:
				sh[i] = sh[2] + out.normalized() * env.fog_depth_begin

func _start_cutscene() -> void:
	if world.lotes != null and world.lotes.districts != null:
		world.lotes.districts.anticipate()
	phase = "cutscene"
	var paca = named["paca"]
	for c in cars.duplicate():                   # nobody has left a car on the spot where you are standing
		if c != paca_car and c != toti_movil and (c.p.distance_to(player.p) < 13.0 or c.p.distance_to(paca.p) < 13.0):
			cars.erase(c)
			c.queue_free()
	for e in traffic.list.duplicate():
		if e["car"].p.distance_to(player.p) < 45.0:
			traffic.list.erase(e)
			e["car"].queue_free()
	hud.cine(true)
	say(paca.shown_name(), Loc.t("paca_cutscene"), paca.voice, _end_cutscene)

func _end_cutscene() -> void:
	hud.cine(false)
	weekday = 0
	unlocked = {}
	var nombre = stats.get("nombre")             # (your name, from the Padrón a moment ago: padron.gd)
	stats = {}
	if nombre != null:
		stats["nombre"] = nombre
	stats.erase("tintes")
	stats["armario"] = Creator.wardrobe_from(look_sel)      # (your wardrobe at home: what you chose in the creator, and your peña's neckerchief)
	day_n = 0
	folk.reset()
	folk.meet("paca")
	comunidad.fresh(true)
	recalls = []
	comida.reset()
	if azafran != null:                          # (the saffron sellers and the jobs: not until Tía Paca tells you)
		azafran.show()
	if trabajos != null:
		trabajos.place_giver()
	if escenas != null:                          # (a game started or loaded from the pause menu in the middle of a scene)
		escenas.reset()
	if xandro != null:
		xandro.restore()
	if eco != null:
		eco.restore()
	if plataforma != null:
		plataforma.restore()
	if careta != null:
		careta.restore()
	if juani != null:
		juani.restore()
		cacas.day = -1                           # (laid again for the game loaded)
	if apuestas != null:
		apuestas.restore()
	set_time(9.0)
	start_game(0)

## A talk with one of the town's own characters (the user, 23 Nov 2026: "las conversaciones con NPCs únicos deben ser
## cinemáticas [...] Salvo que sea una cinemática especial (recress galaxy, misión de Henry, ...)"). Since 25 Nov 2026 it
## is one steady shot of the two of you, not the over-the-shoulder cuts it began with (the user: "tapa un poco a los
## personajes y no deja ver bien el tuyo, creo que sería mejor un plano en el que ambos se viesen claramente"): the
## camera stands well off to one side of the two of you, almost square to the line between you (people here are a metre
## across: from further round one covers the other) and a little to your end of it, above your heads, so that both are
## seen whole and apart, side on, in the top of the picture over the bubble. It eases in from where the camera was and
## stays put for the whole talk. It is set for the 55 degrees the game opens with: with a wider view asked for in the
## settings it stands nearer, and with a wall behind it it stands nearer still and opens the view instead (_talk_fov). A special scene has its own camera (cam_fixed, cine_lock, the riot) and
## wins; so does a place with a set of its own (entradas.gd), and the car. Out to whichever side of the two has room.
const TALK_SIDE := 4.0           # how far out to the side of the two of you the camera stands, for two people 1.6 m apart or less
const TALK_BACK := 1.3           # ...and how far back towards your side
const TALK_UP := 2.6             # its height over the ground
const TALK_AIM := 0.65           # the height it looks at, between the two (low: the two of you sit high in the picture)
const TALK_FOV_MAX := 84.0       # how far the view opens when a wall keeps the camera near
var _talk_fov := 0.0             # the view the talk's shot asks for while it lasts (0: the one in the settings)
var cine_fov := 0.0              # a scene's own lens while it lasts (0: the settings'; the coach coming in, autobuses.gd)
const TALK_EASE := 0.45          # seconds from the camera you had to this one
## People here are a metre across and you can walk up to 0.85 m from one: side on, one head would cover the other. So a
## talk begun nearer than TALK_APART opens with a step back from them, facing them, with the walk's own collisions (a
## wall behind you: you stay where you are, and after TALK_STEP_SECS you stop trying).
const TALK_APART := 1.65         # how far apart the two of you stand in the shot, at least
const TALK_STEP_SPEED := 2.6
const TALK_STEP_SECS := 0.6
var _talk_step_t := 0.0
func _talk_step(dt: float) -> Vector2:
	if _talk_with == null or _talk_with != talk_npc or not is_instance_valid(talk_npc) or _talk_step_t >= TALK_STEP_SECS:
		return Vector2.ZERO
	var away: Vector2 = player.p - talk_npc.p
	if dlg!=null and dlg.has("offering") and away.length()>TALK_APART+0.12:
		_talk_step_t += dt
		return -away.normalized()
	if away == Vector2.ZERO or away.length() >= TALK_APART:
		return Vector2.ZERO
	_talk_step_t += dt
	return away.normalized()

var _talk_t := 0.0
var _talk_from := Vector3.ZERO
var _talk_look0 := Vector3.ZERO
var _talk_lower := 0.0  # keep a prop above the answers for the whole conversation
func _talk_camera() -> bool:
	_talk_fov = 0.0
	if talk_npc == null:
		_talk_with = null
		return false
	if not is_instance_valid(talk_npc) or (dlg == null and _ask == null):
		talk_npc = null
		_talk_with = null
		return false
	var n = talk_npc
	if n.id == "" or indoors or in_car != null or cine_lock or cam_fixed != null or not (phase == "play" or phase == "free" or phase == "talking") 			or (recress != null and recress.cine) or n.p.distance_to(player.p) > 6.0:
		return false
	var a: Vector2 = player.p
	var b: Vector2 = n.p
	var dir := (b - a).normalized()
	if dir == Vector2.ZERO:
		return false
	var right := Vector2(-dir.y, dir.x)
	var mid := (a + b) / 2.0
	var base_fov: float = float(Settings.data.get("fov", 55.0))
	var k: float = clampf(lerpf(1.0, a.distance_to(b) / 1.6, 0.6), 1.0, 2.2) * tan(deg_to_rad(27.5)) / tan(deg_to_rad(base_fov * 0.5))      # (further apart: the camera further off; a wider view: nearer)
	if _talk_with != n:                          # the talk begins: you turn to them, and the side with room is chosen once
		_talk_with = n
		_talk_lower = float(_ask.get("lower_aim",0.0)) if _ask != null else 0.0
		_talk_t = 0.0
		_talk_step_t = 0.0
		_talk_from = cam.position
		_talk_look0 = cam.position - cam.global_transform.basis.z * maxf(2.0, cam.position.distance_to(MapData.at(mid, 1.0)))
		player.h = atan2(dir.x, dir.y)
		player.sync()
		var best := -1.0
		for sd in [1.0, -1.0]:
			var off: Vector2 = (right * sd * TALK_SIDE - dir * TALK_BACK) * k
			var free := _clear_to(mid, atan2(-off.x, -off.y), off.length(), TALK_UP * k)
			var near_now: float = 0.02 if (Vector2(cam.position.x, cam.position.z) - mid).dot(right * sd) > 0.0 else 0.0      # (as good both ways: the side the camera is on)
			if free + near_now > best:
				best = free + near_now
				_talk_side = sd
				_talk_room = free
				_talk_room_to = free
		_talk_check = 0.3
	_talk_check -= get_process_delta_time()
	if _talk_check <= 0.0:                       # (looked at again as the talk goes on: someone walking, or the first look
		_talk_check = 0.3                        # wrong; a wall now in the way: the other side, or nearer)
		var mine: float = _talk_free(mid, right, dir, k, _talk_side)
		if mine < 0.35:
			var other: float = _talk_free(mid, right, dir, k, -_talk_side)
			if other > mine + 0.25:
				_talk_side = -_talk_side
				mine = other
				_talk_t = 0.0
				_talk_from = cam.position
				_talk_look0 = cam_look
		_talk_room_to = mine
	_talk_room = move_toward(_talk_room, _talk_room_to, get_process_delta_time() * 3.0)      # (in and out smoothly, not in jumps)
	var room: float = maxf(_talk_room, 0.15)     # (was 0.4 at least: that put it behind the wall it had found)
	var out: Vector2 = (right * _talk_side * TALK_SIDE - dir * TALK_BACK) * k * room
	var gy: float = maxf(MapData.foot(a), MapData.foot(b))      # (the higher of the two: from the street below a pavement the shot looked up at a wall)
	var from := Vector3(mid.x + out.x, gy + TALK_AIM + (TALK_UP - TALK_AIM) * k * room, mid.y + out.y)
	if room < 0.98:                               # (a wall behind it: nearer, and the view opened by as much)
		_talk_fov = minf(TALK_FOV_MAX, rad_to_deg(2.0 * atan(tan(deg_to_rad(base_fov * 0.5)) / room)))
	var look := Vector3(mid.x, gy + TALK_AIM - _talk_lower * k, mid.y)
	_talk_t = minf(1.0, _talk_t + get_process_delta_time() / TALK_EASE)
	var e: float = smoothstep(0.0, 1.0, _talk_t)
	cam.near = 0.1
	cam.position = _talk_from.lerp(from, e)
	cam_look = _talk_look0.lerp(look, e)
	cam.look_at(cam_look)
	cam_pos = cam.position
	return true

## close over-the-shoulder shots that swap sides with every line, Hit & Run style
func _cine_camera() -> void:
	var paca = named["paca"]
	var a: Vector2 = player.p
	var b: Vector2 = paca.p
	var dir := (b - a).normalized()
	var right := Vector2(-dir.y, dir.x)
	player.h = atan2(dir.x, dir.y)
	paca.h = player.h + PI
	player.sync()
	paca.sync()
	var line: int = dlg["i"] if dlg != null else 0
	var from: Vector2
	var look: Vector3
	# The camera stands well out to one side, level with the nearer character, and aims at a point between the two:
	# the listener sits on one side of the frame and the speaker on the other, instead of both stacked in the middle.
	var height := 1.62
	if line % 2 == 0:           # past the player (left of frame) to Paca (right of frame)
		from = a - dir * 0.6 + right * 1.75
		look = MapData.at(a + dir * 0.95, 1.2)
	else:                       # past Paca (right of frame) to the player (left of frame)
		from = b + dir * 0.6 + right * 1.75
		look = MapData.at(b - dir * 0.95, 1.2)
	cam.position = Vector3(from.x, MapData.height(a) + height, from.y)
	cam.look_at(look)
	cam_pos = cam.position
	cam_look = look

## a saffron flower picked by walking over it (the user, 23 Nov 2026: the one thing taken that way, and it no longer
## pays: it is sold to the saffron sellers, azafran.gd); one hidden in a special place counts once, and is kept
var near_flower := -1
func _take_flower(i: int) -> void:
	if i < 0 or i >= flowers.size():
		return
	if chavisca and not (viaje != null and viaje.story_visit() and flowers[i].get("hidden", false)):      # (a story's game visiting another town runs as the Modo Golismeo, but the saffron hidden there is its own to find: viaje.gd)
		return
	if flowers[i].get("hidden", false):          # (the user, 21 Nov 2026: it counts once, saved)
		flowers[i]["gone"] = true
		flowers[i]["node"].visible = false
		var found: Array = stats.get("saffron_hidden", [])
		if not (String(flowers[i].get("id", "")) in found):
			found.append(String(flowers[i].get("id", "")))
		stats["saffron_hidden"] = found
		hud.toast(Loc.t("t_saffron_hidden") % [hidden_saffron()[0], hidden_saffron()[1]], 4.0, false, &"saffron")
	else:
		flowers[i]["node"].queue_free()
		flowers.remove_at(i)
		hud.toast(Loc.t("t_saffron").pick_random(), 2.0, false, &"saffron")
	near_flower = -1
	saffron += 1
	if azafran != null:
		azafran.picked()
	_refresh_counts()
	Sfx.jingle([880, 1175], 0.07)

## a flower that can be picked: shown where it is (one hidden in a state of a place, as under the rusty bus of the
## abandoned bus station, Pretil's, is not there while the place is in its other state: its node out of the tree's view)
func _flower_there(i: int) -> bool:
	if flowers[i].get("air_only",false):
		return false # Tested in 3D by the jump, never by walking underneath.
	var nd = flowers[i].get("node")
	return not is_instance_valid(nd) or (nd as Node3D).is_visible_in_tree()

## [found, all] of the saffron hidden in special places (flowers with "hidden": the silo's, Pretil's...)
func hidden_saffron() -> Array:
	var all: Array = flowers.filter(func(f): return f.get("hidden", false))
	var found: Array = stats.get("saffron_hidden", [])
	return [all.filter(func(f): return String(f.get("id", "")) in found).size(), all.size()]

## What the calendar leaf calls this time of day. The night runs to midnight; from midnight to dawn it is the
## madrugada, already of the next day -- with no clock on the screen, "night" alone after midnight left you not knowing
## which night it was (the user, 15 November 2026). Only the words: the game itself still calls it all "night".
func moment_name() -> String:
	return "late" if moment == "night" and clock < 12.0 else moment

## The calendar leaf: the day of the week and the clock, hours and minutes (the user, 21 Nov 2026: "En vez de
## mañana/tarde y tal vamos a mostrar el reloj in-game tal cual, solo horas y minutos"). The leaf still comes out by
## itself only when the part of the day changes (hud.day_key), not every minute.
func _tag() -> String:
	if hud != null:
		hud.day_key = "%d %s" % [weekday, moment_name()]
	return Loc.t("wd_%d" % weekday).to_upper() + " · " + clock_text()

## what the slate says with nothing to do but walk about: the Modo Golismeo's, or a story game's visit to another town (viaje.gd)
func _obj_free() -> String:
	return viaje.obj() if viaje != null and viaje.visiting() else "obj_chavisca"

func rest_target(hours: int) -> String:
	var minutes := floori(clock * 60.0) + hours * 60
	var day := (weekday + minutes / 1440) % 7
	return Loc.t("wd_%d" % day) + " · %02d:%02d" % [minutes / 60 % 24, minutes % 60]

func clock_text() -> String:
	var mins := int(floor(clock * 60.0)) % (24 * 60)
	return "%02d:%02d" % [mins / 60, mins % 60]

func start_game(from_step := 0) -> void:
	porton.reset()
	garaje_casa.clear()
	entreno_moto.close(self, false, false)
	if pandillas:
		pandillas.reset()
	recadera.reset()
	_cancel_title_seq(true)
	clock_hold = false                           # (a hold left by a scene a game was quit in)
	hud.ov_logo.visible = false
	hud.bare = chavisca and not coop             # (no calendar, slate or minimap in the Modo Chavisca; Co-op keeps minimap & clock)
	if chavisca:
		_chavisca_unlock()
	if not _tags_done:
		_tags_done = true
		if pintadas != null:
			pintadas.assign(look_sel[11])     # every wall back to the peña that painted it (not yours: pintadas.gd)
	limite.reset()
	llamadas.reset()
	if gacha != null:
		gacha.close()                     # (a ball half out of a machine when another game is loaded: put away)
	if recress != null:
		recress.load_state()
	if tomasa != null:
		tomasa.restore()
	if pili != null:
		pili.restore()
	if fondo_casa != null:
		fondo_casa.restore()
	if asuntos!=null: asuntos.restore()
	if nadie!=null: nadie.restore()
	if palmos!=null: palmos.restore()
	if muebles != null:
		muebles.restore()
	if azafran != null:
		azafran.show()
	if trabajos != null:
		trabajos.place_giver()
	if escenas != null:                          # (a game started or loaded from the pause menu in the middle of a scene)
		escenas.reset()
	if xandro != null:
		xandro.restore()
	if eco != null:
		eco.restore()
	if plataforma != null:
		plataforma.restore()
	if careta != null:
		careta.restore()
	if juani != null:
		juani.restore()
		cacas.day = -1                           # (laid again for the game loaded)
	if apuestas != null:
		apuestas.restore()
	for f in flowers:                            # the saffron hidden in special places: gone if this game has had it
		if f.get("hidden", false):
			f["gone"] = String(f.get("id", "")) in stats.get("saffron_hidden", []) or chavisca      # (none at all in the Modo Chavisca)
			if is_instance_valid(f["node"]):
				f["node"].visible = not f["gone"]
	if chavisca:
		_spread_saffron()                        # (the street's taken away)
	if stats.has("puente") and not stats.has("puente_h"):
		stats["puente_h"] = llamadas.now()        # (a game saved before this was kept: Alberto's call counts from now)
	hud.hide_overlay()
	hud.play_ui.visible = not hud_hidden
	hud.fade.modulate.a = 0.0
	phase = "play"
	if anuncios != null:
		anuncios.daily()                         # (the ad-free version: its euros of the day, the first game played each day)
	indoors = false
	firmas = null
	_protest_over = from_step > _idx("alberto_back")
	if bridge != null:
		if from_step > _idx("alberto_back") and stats.has("obra_fuera"):
			bridge.set_works(false)
		elif from_step <= _idx("alberto_back") and not chavisca and bridge.auto:
			bridge.set_works(true)
	if bridge != null:
		bridge.close_off(not stats.has("puente") and not chavisca)    # (fenced off until you unlock it; open in the Modo Chavisca)
	if eventos != null:
		eventos.begin()                          # (the Events as this hour has them: the Tuesday market up or not)
	if fiesta != null:
		fiesta.begin()                           # (the Sala Cavernas: restored if this game paid for it, and always in the Modo Chavisca)
	if koke != null and paseos.on:
		koke.sync_routine(true)
	if petanca != null:
		petanca.restore()
	if universidad!=null:
		universidad.restore()
	if arreglos != null:
		arreglos.begin()                         # (and the old bullring the same)
	if inaug != null:
		inaug.begin()                            # (their works signs, or the stones with your name: inauguracion.gd)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED        # the mouse looks around from here on
	if named.has("paca"):
		named["paca"].visible = true
	_refresh_counts()
	Sfx.jingle([523, 659, 784])
	if chavisca:                    # the Modo Chavisca: on foot, on your own pavement
		if in_car != null:
			in_car.set_speed(Vector2.ZERO)
			_exit_car()
		player.p = _home_pavement
		player.sync()
		checkpoint = places["home"]
	elif from_step == 0 or (steps[from_step].id=="loli" and stats.get("gar_paca","")=="porton"):
		if from_step==0:
			named["paca"].bark(Loc.t("paca_call"), 6.0)
		if from_step>0 or in_car!=null:
			_drop_car()
			player.p = _home_pavement
			player.sync()
			checkpoint = places.home
		if stats.get("gar_paca","")!="hecho": porton.park()
	else:                           # continuing: pick up in the car at the last place the story took you
		var at: Dictionary = places[steps[from_step - 1].get("place", "home")]
		checkpoint = at
		var along: Vector2 = at.u
		if steps[from_step].id=="loli":
			along = porton.coop_direction(at.p,along)
		paca_car.place(at.p, atan2(along.x, along.y))
		_enter_car(paca_car)
		cam_yaw = paca_car.h
	garaje_casa.restore()
	begin_step(from_step)
	if recuerdos!=null:
		recuerdos.refresh()

## The column of light is for where you have to get to with the car: something or somebody to drop, a run against the
## clock, a load to pick up. Going to see somebody, to be given something or hand it over is the green arrow over
## their head (marcas.gd), and no light (the user, 15 November 2026). Both green, as the guide arrow and the target on
## the map: green is what you are after (the user, 16 November 2026: "Así siempre el jugador sabrá que verde = objetivo").
func _by_car(s: Dictionary) -> bool:
	return s.get("type", "") == "deliver" or s.has("passenger") or s.get("by_car", false) or String(s.get("place", "")) == "coop_yard"

func set_target(p, with_beacon: bool) -> void:
	target = p
	target_follow = null
	_raw_beacon = with_beacon
	_track_wake()                                # (a new step: the guide back on, if you had switched it off on the last)
	var gt = _guide_target()
	beacon.visible = track_pick == "auto" and p != null and with_beacon and not hud_hidden
	if p != null:
		beacon.position = MapData.at(_reach(p))
	if gt == null:
		MapData.clear_route()
	else:
		MapData.set_route_target(gt)

func begin_step(i: int) -> void:
	si = i
	var s: Dictionary = steps[si]
	if porton.parked and s.id!="paca" and not porton.pending(): porton.unpark()
	if s["type"] == "unlock" and stats.has("puente"):
		if i + 1 < steps.size():
			begin_step(i + 1)
		return
	target_npc = null
	_step_flag = ""
	_forget_call(String(s.get("npc", "")), "step")
	if s.has("card") or i == 0 or s["type"] in ["unlock", "tbc"]:      # the start of each mission, after handing in signatures, and post-bridge free roam are save points (and what the pause menu's Save writes)
		_save(i)
	if s.has("card") and not _is_offer(s):       # (a mission that is offered shows its card when you take it: _accept)
		hud.show_card(Loc.t(s["card"]), "")          # (the day is on the calendar leaf in the corner, and nowhere else)
	if s.has("obj"):
		hud.set_objective(_tag(), _coop_obj_text() if coop else Loc.t(_obj_free() if chavisca else s["obj"]))
	match s["type"]:
		"talk":
			if porton.pending():
				_step_flag = "porton"
				hud.set_objective(_tag(),Loc.t("gp_obj"))
			else:
				target_npc = named[s["npc"]]
			set_target(_talk_target(s), false)
		"goto":
			set_target(vip.door_out if s.get("inside", false) else places[s["place"]]["p"], _by_car(s))
			if s["place"] == "coop_yard":
				checkpoint = places["coop"]
			# (whoever you are taking -- s["passenger"] -- walks at your heels and gets in when you do: _passenger_tick)
		"deliver":
			timer = s["time"]
			bottles = 6
			_show_bottles()
			hud.timer_slot.countdown(int(timer), timer < 20.0, HudS.Indicator.Kind.OIL, bottles)
			set_target(places[s["place"]]["p"], true)
			Sfx.jingle([392, 523, 659, 784])
			if in_car == null:
				hud.toast(Loc.t("t_onfoot"))
		"unlock":                        # the bridge, and what it costs
			set_target(bridge.p, false)
		"sign":                          # out collecting signatures: nowhere in particular to go
			set_target(null, false)
			_firmas_begin(s)
		"call":                          # the phone rings (llamadas.gd: if you do not pick up, they try again in an hour)
			set_target(null, false)
			llamadas.ring({"npc": s["npc"], "lines": s["lines"], "ring_first": 1.2, "valid": func(): return phase == "play" and si >= 0 and steps[si]["type"] == "call" and steps[si]["npc"] == s["npc"]})
		"tbc":                           # the end of the story built so far: no screen to say so any more, the side missions go on
			set_target(null, false)      # (the user, 21 Nov 2026: unlocking the bridge "ya no dé un aviso de todo hecho")
		"sleep":
			set_target(null, false)
			hud.set_objective(_tag(), Loc.t("obj_sleep"))
			var n2 = named[s["npc"]]
			if rondas != null and rondas.base.has(n2.id) and n2.p.distance_to(rondas.base[n2.id][0]) > 6.0:
				rondas.bring_home(n2)            # (still on her rounds: at your door to say goodnight, not talking from the church)
			say(n2.shown_name(), Loc.t(s["lines"]), n2.voice, _to_bed)
	if side != null:
		if in_mission():
			_side_drop()
		else:
			_side_show()

## the step's own dialogue has finished: move on, or hand over to the step's "then" hook
## where a step that has you talk to somebody sends you: to them -- or, if they are inside a shop of its own ("inside":
## Fonsi, in the V.I.P.), to its door until you are in
func _talk_target(s: Dictionary) -> Vector2:
	if _step_flag=="porton": return garaje_casa.gate
	if s.get("inside", false) and not indoors:
		return vip.door_out
	return named[s["npc"]].p

func _after_step_talk() -> void:
	var s: Dictionary = steps[si]
	if s.has("then"):
		_step_flag = "busy"
		call(s["then"])
	else:
		_complete_step()

func _answer_call() -> void:
	phone_call["on"] = true
	player.phone = true
	var who = llamadas.contact(phone_call)
	var side_call: bool = phone_call.get("side", false)
	var after = phone_call.get("after")
	if not phone_call.get("plain", false):
		folk.meet(phone_call["npc"])
	hud.phone(true, who.shown_name(), Loc.t("ph_talking"), who.look_data)
	Sfx.beep(880.0, 0.08, 1, -14.0)
	var said = phone_call["say"] if phone_call.has("say") else Loc.t(phone_call["lines"])
	var first: Array = llamadas.opening(phone_call)          # (kept waiting by an engaged line: they say so first)
	if not first.is_empty():
		said = first + (said if said is Array else [said])
	var kind: String = "ham" if side_call else "step"
	say(who.shown_name(), said, who.voice, func():
		if phone_call != null and phone_call.has("question"):
			phone_call.question.call()
		elif phone_call != null and phone_call.get("late", false):       # (you rang back about something that is over)
			_hang_up()
		elif phone_call != null and phone_call.get("plain", false):    # a call that asks nothing of you: they say it and hang up
			_hang_up()
			if after != null:
				after.call()
		elif side_call:                          # an errand asked over the phone: yes or no
			_offer(who, Loc.t("ham_title"), func():
				_hang_up()
				_forget_call(who.id, kind)
				if after != null:
					after.call(), true, kind)
		elif _is_offer(steps[si]):
			_offer(who, Loc.t(steps[si]["card"]), func():
				_hang_up()
				_forget_call(who.id, kind)
				_accept(_complete_step), true, kind)
		else:
			_hang_up()
			_complete_step())

## You have taken the mission of the step you are at: up goes its card, and on with it
func _accept(then: Callable) -> void:
	if steps[si].id=="paca":
		porton.accept()
		return
	hud.show_card(Loc.t(steps[si]["card"]), "")
	then.call()

func _hang_up() -> void:
	player.phone = false
	phone_call = null
	hud.phone(false)
	Sfx.beep(440.0, 0.12, 1, -16.0)

# ---------------- every mission can be taken or turned down ----------------
## Is this step somebody offering you a mission? (the first step of one, given face to face or over the phone)
func _is_offer(s: Dictionary) -> bool:
	return s.has("card") and s.get("log", true) and s.get("type", "") in ["talk", "call"]

## They have said their piece: do you take it? Face to face it is Accept / Turn down; over the phone, Yes / No.
## Saying no gets you a nasty remark and "talk to me later" -- or, on the phone, another call once you have finished
## some other mission (or whenever you ring them yourself, from the Agenda).
func _offer(n, title: String, on_yes: Callable, by_phone := false, kind := "step", on_no = null) -> void:
	if chavisca:                                 # (no missions in the Modo Chavisca)
		return
	var back := "play" if phase == "talking" else phase
	var heading: String = Loc.t("ph_offer") % title if by_phone else title.to_upper()
	_choice = {"offer": true, "by_phone":by_phone, "title": heading, "options": [
		[Loc.t("offer_si" if by_phone else "offer_accept"), func():
			phase = back
			on_yes.call()],
		[Loc.t("offer_no" if by_phone else "offer_reject"), _offer_no.bind(n, back, by_phone, kind, on_no)]]}
	phase = "talking"
	menu.open("choice")

func _offer_no(n, back: String, by_phone: bool, kind: String, on_no = null) -> void:
	phase = back
	var key: String = ("reject_call_" if by_phone else "reject_") + String(n.id)
	var lines = Loc.t(key) if Loc.TX.has(key) else Loc.t("reject_call" if by_phone else "reject").pick_random()
	Sfx.beep(196.0, 0.3, 3, -12.0, -60.0)
	say(n.shown_name(), Loc.speaker(lines, n.voice.ends_with("_f")), n.voice, func():
		if by_phone:
			_hang_up()
			_forget_call(n.id, kind)
			recalls.append({"npc": n.id, "kind": kind})
			if kind == "step":
				_step_flag = "declined"
				hud.set_objective(_tag(), Loc.t("obj_call_declined") % n.shown_name())
		elif on_no != null:                      # (a side mission: it keeps its own account of having been turned down)
			on_no.call()
		else:
			_step_flag = "declined"
			hud.set_objective(_tag(), Loc.t("obj_declined") % n.shown_name()))

func _forget_call(id: String, kind: String) -> void:
	recalls = recalls.filter(func(r): return not (r["npc"] == id and r["kind"] == kind))

## the ham is only wanted on a Thursday morning
func _ham_hours() -> bool:
	return weekday == 3 and clock >= 8.0 and clock < 12.0

## Somebody you said no to on the phone tries again (`dialled`: it is you ringing them).
func _recall(r: Dictionary, dialled := false) -> void:
	var who = named[r["npc"]]
	var fem: bool = who.voice.ends_with("_f")
	var ham: bool = r["kind"] == "ham"
	var call := {"npc": r["npc"], "lines": "", "say": [Loc.speaker(Loc.t("call_back" if dialled else "call_again").pick_random(), fem)]}
	if ham:
		call["side"] = true
		call["after"] = _ham_start.bind(r["npc"])
		if not _ham_hours() or side != null or in_mission():      # too late for that: they have eaten
			call["say"] = [Loc.speaker(Loc.t("call_late").pick_random(), fem)]
			call["late"] = true
			_forget_call(r["npc"], "ham")
	if not dialled:                              # they ring you: through the switchboard, like everybody (llamadas.gd)
		llamadas.ring(call)
		return
	call["ring"] = 0.4
	call["on"] = false
	phone_call = call
	hud.phone(true, who.shown_name(), Loc.t("ph_talking"), who.look_data)
	_answer_call()

## You have finished a mission: whoever is waiting for an answer rings again in a little while
func _mission_done() -> void:
	if not recalls.is_empty():
		_recall_t = 7.0

func _recall_tick(dt: float) -> void:
	if _recall_t <= 0.0:
		return
	_recall_t -= dt
	if _recall_t > 0.0:
		return
	if phone_call != null or dlg != null or menu.visible or indoors or not (phase == "play" or phase == "free"):
		_recall_t = 2.0                          # (not now: in a moment)
		return
	for r in recalls:
		if r["kind"] == "ham" and (not _ham_hours() or side != null or in_mission()):
			continue
		if r["kind"] == "step" and (in_mission() or side != null or steps[si].get("type", "") != "call"):
			continue
		_recall(r)
		return
	recalls = recalls.filter(func(r): return r["kind"] != "ham" or _ham_hours())

## A return call from the Agenda or a public telephone.
func _call_back(r: Dictionary, from_booth := false) -> void:
	if paused:
		_close_pause()
	menu.close()
	if phone_call != null or dlg != null or not (phase == "play" or phase == "free") or (r["kind"] == "step" and side != null):
		hud.toast(Loc.t("log_not_now"), 3.0)
		return
	if not from_booth:
		stats["agenda_llamada"] = true
	_recall(r, true)

## With a mission under way Los Pitufos count everything at half (so that nobody has to drive like a saint in the
## middle of one), unless that mission says otherwise: a step's or a side mission's "heat" is what they count instead.
func heat_scale() -> float:
	if side != null:
		return float(side.get("heat", 0.5))
	if si < 0 or si >= steps.size() or not (phase == "play" or phase == "talking" or phase == "failed"):
		return 1.0
	if not in_mission():
		return 1.0
	return float(steps[si].get("heat", 0.5))

# ---------- day 1 hooks ----------
func _choose(i: int) -> void:
	if _ask != null:                             # (an answer in a talk's bubble, not the card: ask)
		_ask_pick(i)
		return
	var opt: Array = _choice["options"][i]
	menu.close()
	(opt[1] as Callable).call()

# ---------------- answers in a talk (the user, 16 Nov 2026) ----------------
## Somebody asks you something in a talk and you answer: what they say stays in the dialogue box and the answers come
## up in a small bubble over its right-hand corner, a hand at the one picked (the user, 16 November 2026, with a
## picture of Animal Crossing: "Las opciones de diálogo (no las de misión, sino como las del alcalde que sirven para
## distintos resultados según lo que escojas) no necesitan poner todo el zócalo para sacarlas. Basta con una burbuja
## encima del diálogo"). Up and down move the hand, accept takes the answer; a finger or the mouse on one takes it. An
## answer with no Callable is there but cannot be taken (not enough money for it). Mission offers keep the card
## (_offer: menu "choice"). `n`: whoever asks (the bubble's tail points at them), or null.
var _ask = null                  # {"options": [[text, Callable], ...], "sel": the one the hand is at}
func ask(n, who: String, line: String, options: Array) -> void:
	dlg = null
	hud.set_dlg_name(who, _speaker_colour(n if n != null else _speaker(who)))
	_point_dialog(n)
	hud.dlg_text.text = Loc.rich(line)
	hud.dlg_text.visible_characters = -1
	hud.dlg_slot.visible = true
	hud.dlg_ready = false
	hud.set_prompt("")
	var first := 0
	while first < options.size() - 1 and not (options[first][1] as Callable).is_valid():
		first += 1
	# A thought can still turn the camera to a neighbour (rollos_chiki.gd).
	# Keep the actual speaker separate from the actor facing the player.
	_ask = {"options": options, "sel": first, "from": n, "speaker": n, "mouse": Input.mouse_mode}
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE      # (the answers can be clicked; back as it was after)
	phase = "talking"
	hud.show_answers(options.map(func(o): return String(o[0])), options.map(func(o): return (o[1] as Callable).is_valid()), first, _ask_pick,
		func(k: int):
			if _ask != null:
				_ask["sel"] = k
				hud.set_answer(k))

## A phone that goes slow (the user, 8 Dec 2026: "1 y 2", Optimización's proposals): its frames counted over twenty
## seconds of play at a time, after the first ten (the shaders being made), for its first five minutes in a start;
## under SLOW_FPS, the game asks once -- on foot, nothing else going on -- whether to go to Muy baja. Never again after
## it asked (Settings "aviso_lento"), nor once in Muy baja. --aviso-lento: on a computer too.
const SLOW_FPS := 24.0
var _slow := {"wait": 10.0, "t0": -1, "f0": 0, "spent": 0.0, "done": false, "due": -1.0}
func _slow_check(dt: float) -> void:
	if _slow["done"] or not (OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--aviso-lento")) or Settings.testing:
		return
	if Settings.preset() == 0 or bool(Settings.data.get("aviso_lento", false)):
		_slow["done"] = true
		return
	if phase != "play" or paused or menu.visible:
		_slow["t0"] = -1
		return
	if float(_slow["due"]) >= 0.0:               # (slow: asked once on foot, with nothing else on the screen)
		if in_car == null and dlg == null and _ask == null:
			_slow_ask(float(_slow["due"]))
		return
	if float(_slow["wait"]) > 0.0:
		_slow["wait"] = float(_slow["wait"]) - dt
		return
	var now := Time.get_ticks_msec()
	if int(_slow["t0"]) < 0:
		_slow["t0"] = now
		_slow["f0"] = Engine.get_frames_drawn()
		return
	var secs: float = (now - int(_slow["t0"])) / 1000.0
	if secs < 20.0:
		return
	var fps: float = float(Engine.get_frames_drawn() - int(_slow["f0"])) / secs
	_slow["spent"] = float(_slow["spent"]) + secs
	_slow["t0"] = -1
	if fps < SLOW_FPS:
		_slow["due"] = fps
	elif float(_slow["spent"]) >= 300.0:
		_slow["done"] = true

func _slow_ask(fps: float) -> void:
	_slow["done"] = true
	Settings.data["aviso_lento"] = true
	Settings.save()
	ask(null, "", Loc.t("movil_lento") % roundi(fps), [[Loc.t("movil_lento_si"), _slow_yes], [Loc.t("movil_lento_no"), func(): phase = "play"]])

func _slow_yes() -> void:
	phase = "play"
	for key in Settings.GRAPHICS:
		Settings.data[key] = Settings.PRESETS[0][key]
	Settings.apply()
	Settings.save()
	hud.toast(Loc.t("movil_lento_hecho"), 9.0)

func _ask_move(by: int) -> void:
	var opts: Array = _ask["options"]
	var k: int = _ask["sel"]
	for i in range(opts.size()):
		k = (k + by + opts.size()) % opts.size()
		if (opts[k][1] as Callable).is_valid():
			break
	_ask["sel"] = k
	hud.set_answer(k)
	Sfx.beep(520.0, 0.03, 1, -20.0)

func _ask_pick(k: int) -> void:
	if _ask == null:
		return
	var opt: Array = _ask["options"][k]
	if not (opt[1] as Callable).is_valid():
		Sfx.beep(196.0, 0.12, 1, -16.0)
		return
	if not paused:
		Input.mouse_mode = _ask["mouse"]
	_ask = null
	hud.hide_answers()
	hud.dlg_slot.visible = false
	Sfx.beep(660.0, 0.05, 1, -16.0)
	(opt[1] as Callable).call()

## Fonsi has named his price
func vip_bill() -> void:
	_vip_choice(false)

func _vip_choice(again: bool) -> void:
	var can_pay := money >= VIP_PRICE
	var options: Array = [[Loc.t("vip_pay") if can_pay else Loc.t("vip_pay_no") % money, _vip_pay if can_pay else Callable()],
		[Loc.t("vip_rematch") if again else Loc.t("vip_fight"), _vip_fight.bind(again)]]
	if again:
		options.append([Loc.t("vip_leave"), func(): phase = "play"])
	var fonsi = named.get("vip")
	ask(fonsi, fonsi.shown_name() if fonsi != null else "", Loc.t("ask_vip_again" if again else "ask_vip"), options)

func _vip_pay() -> void:
	money -= VIP_PRICE
	_refresh_counts()
	Sfx.jingle([784, 659, 523], 0.1)
	var f = named["vip"]
	say(f.shown_name(), Loc.t("vip_paid"), f.voice, func():
		phase = "play"
		_complete_step())

func _vip_fight(again: bool) -> void:
	var f = named["vip"]
	say(f.shown_name(), Loc.t("vip_again") if again else Loc.t("vip_challenge"), f.voice, _start_boxing)

func _blink() -> void:
	hud.fade.modulate.a = 1.0
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 0.6)

## through the shop door, one way or the other (`place`: V.I.P. or the Recress, whichever's door it is)
func _dining_here():
	if inside_of is RestaurantRoom:
		return inside_of
	if not indoors and not sitting.is_empty():
		for restaurant in [world.reencuentro,world.trasgo,world.cerveceria_terradas]:
			if restaurant!=null and restaurant.table_for(player.p)>=0:
				return restaurant.dentro
	return null

func _use_door(into: bool, place = null) -> void:
	recadera.dismount(false)
	if sitting.has("return_to"):
		stand_up()
	if place == null:
		place = inside_of if inside_of != null else vip
	if place.has_method("prepare_visit"):
		place.prepare_visit(into)
	_blink()
	if into and paseos != null:
		paseos.entering(place)
	indoors = into
	inside_of = place if into else null
	_door_cool = 1.0
	Sfx.jingle([1319, 1047], 0.16)
	player.p = place.in_spawn if into else place.out_spawn
	player.h = 0.0 if into else place.out_h
	if into and place.get("in_h") != null:
		player.h = place.in_h
	player.sync()
	if into and muebles!=null:
		muebles.entered(place)
	cam_yaw = player.h
	var at: Vector2 = player.p
	cam_pos = Vector3(at.x - sin(cam_yaw) * 1.6, MapData.height(at) + 2.2, at.y - cos(cam_yaw) * 1.6)
	cam_look = MapData.at(at, 1.6)
	pull = 0.3
	if into and taquilla != null:
		taquilla.entered(place)
	if universidad!=null and universidad.active() and place==world.comunal.aula and side==null:
		_show_step()

## into the back room: there is a ring, and the neighbours are already there
var _vip_before_ring := {}

func _start_boxing(on_end = null) -> void:
	phase = "boxing"
	hud.set_prompt("")
	_blink()
	var f = named["vip"]
	# Fonsi may be off duty and walking when playing from the arcade.
	_vip_before_ring = {"p":f.p, "h":f.h, "away":f.away, "visible":f.visible, "aparte":f.aparte, "state":f.state}
	player.p = vip.ring_me
	f.prepare_appearance()
	f.away = false
	f.visible = true
	f.aparte = null
	f.state = "busy"
	f.p = vip.ring_foe
	f.sync()
	f.reset_physics_interpolation()
	for n in vip_crowd:
		n.prepare_appearance()
		n.away = false
		n.visible = true
		n.p = n.home
	boxing.start(f, on_end if on_end != null else _box_over, vip.RING_H, vip_crowd)
	cam_pos = Vector3(player.p.x + 3.0, MapData.height(player.p) + 3.9, player.p.y - 2.5)

## a fight is over: keep the best score, and Fonsi thinks the better of you for turning up
func _fight_done(won: bool) -> void:
	if won:
		diario.publish("box")
	var score: int = boxing.wins * 100 - boxing.losses * 40 + (int(boxing.hp) if won else 0)
	stats["box_best"] = maxi(int(stats.get("box_best", 0)), maxi(0, score))
	stats["box_fights"] = int(stats.get("box_fights", 0)) + 1
	folk.played("vip")
	if won and int(stats.get("box_pc", -1)) != day_n:        # a minigame: one Punto Cívico, the first win of each day
		stats["box_pc"] = day_n
		add_pc(1)

func _box_over(won: bool) -> void:
	var f = named["vip"]
	_fight_done(won)
	_leave_ring()
	player.p = vip.counter_front
	player.h = 0.0
	player.sync()
	cam_yaw = 0.0
	cam_pos = Vector3(player.p.x, MapData.height(player.p) + 2.4, player.p.y - 2.5)
	phase = "talking"
	if won:
		stats["box_wins"] = int(stats.get("box_wins", 0)) + 1
		say(f.shown_name(), Loc.t("vip_win"), f.voice, func():
			phase = "play"
			_unlock("box")
			_complete_step())
	else:
		say(f.shown_name(), Loc.t("vip_lose"), f.voice, func():
			phase = "play"
			_step_flag = "vip_retry")       # talk to him again to pay or ask for a rematch

func _unlock(id: String) -> void:
	if int(unlocked.get(id, 0)) < 1:
		unlocked[id] = 1
		hud.toast(Loc.t("mg_unlocked") % Loc.t(Missions.MINIGAMES[id]["title"]), 6.0)
		Sfx.jingle([659, 784, 1047, 1319], 0.1)

## Fonsi, once the phone business is settled: fancy a fight? (this is also how you open the minigame if you paid him)
func _vip_spar() -> void:
	var fonsi = named.get("vip")
	ask(fonsi, fonsi.shown_name() if fonsi != null else "", Loc.t("ask_vip_spar"), [[Loc.t("vip_spar"), func(): _vip_spar_go()], [Loc.t("vip_spar_no"), func(): phase = "play" if steps[si]["type"] != "tbc" else "free"]])

func _vip_spar_go() -> void:
	_mg = {"p": vip.counter_front, "indoors": true, "phase": "free" if steps[si]["type"] == "tbc" else "play"}
	phase = "play"
	_start_boxing(_minigame_over.bind(true))

## Josefa pays up: two thousand five hundred... pesetas
func josefa_reward() -> void:
	money += 2500
	_refresh_counts()
	hud.toast("+2500", 2.6)
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.09)
	get_tree().create_timer(2.8).timeout.connect(func():
		money -= 2485
		_refresh_counts()
		hud.toast(Loc.t("t_pesetas"), 5.0)
		Sfx.beep(196.0, 0.5, 3, -12.0, -60.0)
		var j = named["josefa"]                 # ...and while she is at it, she has another errand for you
		say(j.shown_name(), Loc.t("josefa_bridge"), j.voice, func():
			_complete_step()
			get_tree().create_timer(5.0).timeout.connect(_negocio_new.bind("informatica"))))

## sleep is over: on to the next day
## the cooperative: Loli has the gate rolled open (the step that follows keeps it open, see "gate" in missions.gd)
func coop_open() -> void:
	hud.toast(Loc.t("t_gate"), 3.5)
	Sfx.noise(1.2, -14.0)
	Sfx.beep(70.0, 1.2, 3, -16.0, 25.0)
	_complete_step()

## which step of the chain has this id
func _idx(id: String) -> int:
	return Missions.index_of(id)

## a talk step may only be open on some days of the week, or between some hours
func _step_open(s: Dictionary) -> bool:
	if s.has("days") and not (weekday in s["days"]):
		return false
	if s.has("hours"):
		var h: Array = s["hours"]
		return (clock >= h[0] and clock < h[1]) if h[0] <= h[1] else (clock >= h[0] or clock < h[1])
	return true

func _complete_step() -> void:
	var s: Dictionary = steps[si]
	chismes.step_done(String(s["id"]))           # (the last step of a mission: the town will talk about it)
	match s["id"]:
		"deliver": diario.publish("aceite", delivered)
		"wake": diario.publish("velatorio")
		"josefa_back": diario.publish("movil")
		"puente": diario.publish("puente")
	if s.has("thanks"):
		folk.add(s["thanks"], 10)
	if s.has("toast"):
		hud.toast(Loc.t(s["toast"]))
	elif s.get("done", false):
		var pay: int = int(s.get("pay", 0)) + (delivered * 5 if s["type"] == "deliver" else 0)
		money += pay
		_refresh_counts()
	if s.get("done", false):
		add_pc(int(s.get("pc", 5)))              # (a main mission: five, from Alberto's on)
		_mission_done()
	begin_step(si + 1)

func _arrive() -> void:
	var s: Dictionary = steps[si]
	checkpoint = places[s["place"]]
	phase = "talking"
	if s.has("npc"):
		folk.meet(s["npc"])
	if s.get("inside", false):          # up to the counter
		player.p = vip.counter_front
		player.h = 0.0
		player.sync()
	if in_car != null:
		in_car.set_speed(in_car.vel * 0.2)
	if s.has("passenger"):
		var n = named[s["passenger"]]
		if in_car != null:
			in_car.seat({}, 1)
		if not n.away and n.p.distance_to(player.p) < 6.0:        # (walked here with you: stays where they are)
			n.home = n.p
		n.away = false
		n.visible = true
		n.p = (_free_side(in_car) if in_car != null else player.p + Vector2(1.2, 0.6)) if n.p.distance_to(player.p) >= 6.0 or in_car != null else n.p
		n.home = n.p
		n.sync()
	var after := func():
		phase = "play"
		_after_step_talk()
	if s["type"] == "deliver":
		hud.timer_slot.visible = false
		delivery_time = s["time"] - timer
		delivered = bottles
		var keep := bottles
		bottles = 0
		_show_bottles()
		set_target(null, false)
		var first: String = Loc.t("eusebio_6") if keep == 6 else (Loc.t("eusebio_mid") % keep if keep >= 3 else Loc.t("eusebio_low") % keep)
		var e = named[s["npc"]]
		say(e.shown_name(), [first, Loc.t("eusebio_thanks")] + Loc.t("eusebio_maruja"), e.voice, after)      # (and he hands you his wife for the wake)
	elif s.has("lines"):
		var n3 = named[s["npc"]]
		var talk := func(): say(n3.shown_name(), Loc.t(s["lines"]), n3.voice, after)
		if s.has("pre") and named.has(s["pre"]):           # (somebody else first: the Maruja on arriving at the wake)
			var p0 = named[s["pre"]]
			say(p0.shown_name(), Loc.t(s["pre_lines"]), p0.voice, talk)
		else:
			talk.call()
	else:
		after.call()

func _fail(why: String) -> void:
	if phase == "failed":
		return
	phase = "failed"
	retries += 1
	diario.publish(why)

func _retry() -> void:
	diario.drop()
	hud.hide_overlay()
	var c = in_car if in_car != null else paca_car
	if in_car == null:
		_enter_car(c)
	var a: Dictionary = places["coop_yard"]       # back to the pallet, nose to the gate
	c.repair()
	police.reset()
	c.place(a["p"], atan2(-a["u"].x, -a["u"].y))
	cam_yaw = c.h
	phase = "play"
	begin_step(si)

## Sleep has a cooldown of 24 game hours (the user, 21 Nov 2026), counted from when you went to bed: sleep at ten one
## night and you can again at ten the next. The story's bedtime is never held back.
const SLEEP_EVERY := 24.0

func _nap_ready() -> bool:
	if steps[si]["type"] == "sleep":
		return true
	return not stats.has("slept_h") or llamadas.now() - float(stats["slept_h"]) >= SLEEP_EVERY

## when you can sleep again, as the calendar leaf would say it ("LUNES · 22:00")
func _nap_when() -> String:
	var at: float = float(stats.get("slept_h", 0.0)) + SLEEP_EVERY
	var mins := int(floor(fmod(at, 24.0) * 60.0))
	var days_on := int(floor(at / 24.0)) - int(day_n)
	return Loc.t("wd_%d" % posmod(weekday + days_on, 7)).to_upper() + " · %02d:%02d" % [mins / 60, mins % 60]

func _tick_shopkeepers(dt: float) -> void:
	if javi != null:
		javi.tick(dt)
		_sub("javi")
	if tiendas_ropa != null:
		tiendas_ropa.tick(dt)
	if muebles!=null:
		muebles.tick()
	if maxi != null:
		maxi.tick(dt)
		_sub("maxi")
	if lucia != null:
		lucia.tick(dt)
		_sub("lucia")
	if estanquera != null:
		estanquera.tick(dt)
		_sub("estanquera")
	if manuela != null:
		manuela.tick(dt)
		_sub("manuela")
	if fatima != null:
		fatima.tick(dt)
		_sub("fatima")
	if dalia != null:
		dalia.tick(dt)
		_sub("dalia")
	if kiko != null:
		kiko.tick(dt)
		_sub("kiko")
	if taquilla != null:
		taquilla.tick(dt)
		_sub("taquilla")

## The street is out of shot during a rest. Update only the systems that own
## places and opening hours. Do not start calls, autosave or play a normal
## gameplay frame with the controls still locked.
func refresh_after_rest() -> void:
	if MapData.town != "":
		if pecados != null:
			pecados.tick(0.0)
		return
	paseos.horarios.reset()
	if venancio!=null: venancio.reset()
	if eventos != null:
		eventos.sync_hours()
	if fiesta != null:
		fiesta.sync()
	if recress != null:
		recress._keep_hours()
	if cartas != null:
		cartas._shifts()
	if mostrador != null:
		mostrador._clerks_tick()
	# Each shop polls its opening hours at most half a second apart.
	_tick_shopkeepers(0.55)
	if tomasa != null:
		tomasa._sync_presence()
	if pili != null:
		pili._sync_presence()
	if luto != null:
		luto._sync_day()
	if perchos != null and is_instance_valid(perchos.n):
		perchos._sync(false)
	if ninos != null:
		ninos._street(ninos.street_time())
	if petanca != null:
		petanca.sync_hours()
	# Remove expired offers before they can pin a neighbour to the old post.
	if marcas != null:
		marcas.sync_hours()
	paseos.sync_hours()
	if pandillas:
		pandillas.sync()
	if world.climatizada != null and world.climatizada.dentro != null:
		var pool = world.climatizada.dentro
		if pool.crew != null:
			pool.crew.schedule()
		if pool.swimmers != null:
			pool.swimmers.sync()
	if verano != null and verano.pool != null:
		verano._schedule()
		if verano.pool.visitors.G != null:
			verano.pool.visitors._sync()
	if paseos.on:
		for neighbour in [koke, xandro, eco, apuestas, juani]:
			if neighbour != null:
				neighbour.sync_routine()
	if rondas != null:
		rondas.sync()
	if eventos != null:
		eventos.guests_sync()
		eventos.keepers_sync()
	if marcas != null:
		marcas.sync_hours()
	if entradas != null:
		entradas.tick(0.0) # door arrows and rings follow the storefront, independently of offers
	_npc_lists_t = 0
	_npc_jump_t = 4

## to bed: the screen goes dark and it is the next morning
func _go_to_sleep(rest: Dictionary = {}) -> void:
	stats["slept_h"] = llamadas.now()
	phase = "ending"
	set_target(null, false)
	var advance := clock >= 5.0
	if rest.get("bed",false):
		muebles.lie_down(rest)
		create_tween().tween_interval(1.25).finished.connect(_sleep_fade.bind(advance))
	else:
		_sleep_fade(advance)

func _sleep_fade(advance: bool) -> void:
	var calendar := AlmanaqueS.new()
	hud.fade.add_sibling(calendar)
	calendar.play(weekday,clock_text(),advance)
	var tw := create_tween()
	tw.tween_property(hud.fade, "modulate:a", 1.0, 1.4)
	tw.tween_interval(0.5)
	tw.tween_callback(_wake_up.bind(advance))

func _wake_up(advance: bool) -> void:
	if muebles!=null:
		muebles.rise()
	if advance:                      # (after midnight it is already tomorrow)
		weekday = (weekday + 1) % 7
		day_n += 1
	set_time(8.0)
	police.reset()
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
	phase = "play" if steps[si]["type"] != "tbc" else "free"
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.6)
	hud.obj_tag.text = _tag()
	Sfx.jingle([523, 659, 784, 1047], 0.12)
	if cierre!=null: cierre.woke()               # (the night after the square: cierre.gd)
	if epilogo!=null: epilogo.woke()             # (the morning after the epilogue: the patio and the sty)
	if steps[si]["type"] == "sleep":
		_complete_step()
	else:
		_save(save_si)

## The story's bedtime: once Tía Paca has said her piece you go into the house and lie down in your bed (the user, 16
## November 2026, asked whether that should be so: "Sí"). The arrow leads to your door; inside it does not show.
## With no house to go into (an old map), the screen goes dark straight away as it did before.
func _to_bed() -> void:
	if casa == null:
		_go_to_sleep()
		return
	_step_flag = "bed"
	set_target(entradas.spot(casa, false), false)

## a nap at home whenever you like (not with a delivery on the roof): in your bed, inside the house (casa_dentro.gd;
## before 16 November 2026 it was anywhere in the street by your door). At bedtime in the story, the same bed.
func _can_nap(rest = null) -> bool:
	if MapData.town != "":                       # (no house of yours in a town to travel to)
		return false
	if casa == null:
		return (phase == "play" or phase == "free") and in_car == null and not indoors and dlg == null and steps[si]["type"] != "deliver" and side == null \
			and steps[si]["type"] != "sleep" and player.p.distance_to(places["home"]["p"]) < 7.0 and comida.faint == null
	if not (phase == "play" or phase == "free") or in_car!=null or not indoors or inside_of!=casa or dlg!=null or not sitting.is_empty():
		return false
	if muebles!=null and muebles.at_editor():
		return false
	if steps[si]["type"]=="deliver" or side!=null or (steps[si]["type"]=="sleep" and _step_flag!="bed") or comida.faint!=null:
		return false
	if rest==null:
		rest = _rest_near()
	return rest.get("bed",false) if not rest.is_empty() else casa.bed_near(player.p)

func _rest_near() -> Dictionary:
	if indoors and tiendas_ropa != null and is_instance_of(inside_of, preload("res://scripts/moda_sala.gd")) and not inside_of.chairs.is_empty() and sitting.is_empty() and phase in ["play","free"]:
		return tiendas_ropa.salon_chair()
	if not indoors:
		return seat_here
	if inside_of != null and world.piscina_verano != null and inside_of == world.piscina_verano.dentro:
		return Asientos.near(player.p, self, 1.16) if sitting.is_empty() and phase in ["play", "free"] else {}
	if inside_of is RestaurantRoom:
		return Asientos.near(player.p,self,1.12) if sitting.is_empty() and phase in ["play","free"] else {}
	if inside_of != null and world.centro_dia != null and inside_of == world.centro_dia.dentro:
		return Asientos.near(player.p, self, 1.16) if sitting.is_empty() and (phase == "play" or phase == "free") else {}
	if muebles==null or casa==null or inside_of!=casa or not (phase=="play" or phase=="free"):
		return {}
	if steps[si]["type"]=="sleep" and _step_flag=="bed" and casa.bed_near(player.p):
		return {}
	return muebles.rest_near()

## in front of your wardrobe, at home
func _can_dress() -> bool:
	return casa != null and (phase == "play" or phase == "free") and in_car == null and indoors and inside_of == casa and dlg == null \
		and (muebles==null or not muebles.at_editor()) and casa.wardrobe_near(player.p)

# ---------------- the wardrobe (the user, 16 November 2026) ----------------
func _honor_wardrobe() -> void:
	# A restore can finish while the player is already browsing their clothes.
	if phase == "armario" and shop_ropa == null:
		_refresh_armario()

## "El armario solo tendrá el lustre que selecciona el jugador en el creador de personaje + el pañuelo de la peña":
## what you chose in the creator's Pintas, each with taking it off where that can be done, and your peña's neckerchief
## (Creator.WARDROBE). What you own is stats["armario"]: option -> the values you have (clothes shops will add to it).
func armario_owned() -> Dictionary:
	if not stats.has("armario") or not (stats["armario"] is Dictionary):
		stats.erase("tintes")
		stats["armario"] = Creator.wardrobe_from(look_sel)
	var own: Dictionary = stats["armario"]
	for k in own.keys():                         # (whole numbers again, after a save: JSON keeps them as decimals)
		var vals: Array = []
		for v in own[k]:
			vals.append(int(v))
		own[k] = vals
	for opt in Creator.WARDROBE:                 # (something new in the wardrobe since this game was saved)
		if not own.has(str(opt)):
			own[str(opt)] = Creator.wardrobe_from(look_sel)[str(opt)]
		for v in Creator.WARDROBE_ONLY_VALUES.get(opt, []):      # (the peña's T-shirt, in a wardrobe from before it)
			var at: int = Creator.OPTIONS[opt]["values"].find(v)
			if at >= 0 and not ((own[str(opt)] as Array).has(at)):
				own[str(opt)].append(at)
	# Honor is attached to the purchase, not to an individual save or its dye list.
	var tops: Array = own[str(ROPA)]
	# Gold is permanent. This also covers old slots whose final confidence was already heard.
	if folk.golden("edmundo") and Creator.edmundo_index not in tops:
		tops.append(Creator.edmundo_index)
	if anuncios != null and anuncios.premium:
		if Creator.manchega_index not in tops:
			tops.append(Creator.manchega_index)
	else:
		while Creator.manchega_index in tops:
			tops.erase(Creator.manchega_index)
	# Old saves only know a list of models and a shared palette per slot.
	# Snapshot those combinations once, before the next purchase changes either.
	if not (stats.get("tintes") is Dictionary):
		var pairs := {}
		for opt in Probador.COLOURS:
			var col: int = Probador.COLOURS[opt]
			for model in own[str(opt)]:
				pairs[_dye_key(opt, model)] = own[str(col)].duplicate()
		stats["tintes"] = pairs
	return own

static func _dye_key(opt: int, model: int) -> String:
	return "%d/%d" % [opt,model]

func _owned_dyes(opt: int, model: int) -> Array:
	var result := []
	for value in stats["tintes"].get(_dye_key(opt,model), []):
		result.append(int(value))
	return result

const Yarn = preload("res://scripts/lana.gd")

func _knits(opt: int) -> Array:
	if shop_ropa!=null or not Yarn.equipped(look_sel,opt): return []
	return stats.get(Yarn.COLLECTIONS[opt],[])

func _fit_owned_dyes() -> void:
	for opt in Yarn.COLLECTIONS:
		var pieces := _knits(opt)
		if not pieces.is_empty() and Yarn.match_recipe(look_sel,pieces,opt)<0:
			Yarn.dress(look_sel,int(pieces[0]),opt)
	for opt in Probador.COLOURS:
		var col: int = Probador.COLOURS[opt]
		if Yarn.equipped(look_sel,opt) or Creator.not_used(look_sel,col):
			continue
		var choices := _owned_dyes(opt,look_sel[opt])
		if not choices.is_empty() and not look_sel[col] in choices:
			look_sel[col] = choices[0]

func _open_armario() -> void:
	_armario_back = phase
	phase = "armario"
	_armario_was = look_sel.duplicate()
	armario_row = Creator.WARDROBE.find(ROPA) + 1
	_trig_down.fill(false)
	dragging = false
	_face_turn = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE      # (its buttons can be clicked)
	player.p = casa.wardrobe_spot                    # (in front of it)
	entradas.visible = false                         # (the way out and the rest of the screen: not in the picture)
	hud.play_ui.visible = false
	hud.set_prompt("")
	Sfx.beep(392.0, 0.06, 2, -16.0)
	_refresh_armario()

## The fitting room uses the shop's stock. MaxiPrecio supplies the default garment and colour options.
## Only a purchase changes the wardrobe. The preview is discarded on leaving the shop.
const ROPA := 15                 # the creator's option for clothes (Creator.OPTIONS "top")
const ROPA_COLOUR := 2           # ...and for their colour ("shirt"): changed in the shop with LT / RT, Z / X or the row's arrows
var _outfits_changed := false
var shop_ropa = null             # {"face", "side", "price", "who", "bought"} while it is open

## What the open shop sells, and the option for its colour: the clothes (the MaxiPrecio's Maxi) or the shoes (the
## Pisacastaña's Manuela, manuela.gd: the user, 23 Nov 2026, "Las dos opciones me gustan").
func _so() -> int:
	return int(shop_ropa.get("opt", ROPA)) if shop_ropa != null else ROPA

func _sc() -> int:
	return int(shop_ropa.get("col", ROPA_COLOUR)) if shop_ropa != null else ROPA_COLOUR

## no colour to choose: what the shop sells comes in its own (the optician's glasses: col -1), or this one takes none
func _col_off() -> bool:
	return _sc() < 0 or Creator.not_used(look_sel, _sc())

const GLASSES := 12              # the creator's option for glasses (Creator.OPTIONS "glasses"): the opticians' (fatima.gd)
const EARRINGS := 13             # ...and for earrings: Kiko el Tatus's (kiko.gd)

## the garments a shop has: every one the creator offers (the peña's T-shirt only at home; no going barefoot)
func ropa_for_sale() -> Array:
	var out: Array = []
	var opt := _so()
	# Both the fitting room and checkout consult this list. The home wardrobe uses ownership instead.
	if opt == Creator.CARETA:
		if careta == null or not careta.sells_masks(shop_ropa.get("who")):
			return []
		return CaretaS.PRICES.keys()
	var featured := []
	var weekly := []
	for i in range((Creator.OPTIONS[opt]["values"] as Array).size()):
		if opt==0 and Creator.OPTIONS[opt]["values"][i] in ["invierno","duende"]: continue
		if opt==29 and Creator.OPTIONS[opt].values[i]==Creator.CharaS.GACHITAS: continue
		if (not Creator.skipped(opt, i) or Creator.shop_only(opt, i)) and not (Creator.NOTHING.has(opt) and i == int(Creator.NOTHING[opt])) 				and not (shop_ropa != null and (shop_ropa.get("skip", []) as Array).has(i)):
			if shop_ropa != null and i in shop_ropa.get("weekly", []):
				weekly.append(i)
			elif opt == ROPA and shop_ropa != null and shop_ropa.get("prices") is Dictionary and i >= Creator.FIRST_SHOP[ROPA]:
				featured.append(i)
			else:
				out.append(i)
	return weekly + featured + out

## `spot` where you stand to try things on, `face` the way you look (the camera comes from there), `side` where it
## leans to; `who` the shop's clerk; `kind` what it sells if not the clothes: {opt, col, title, poor, bought, have, have_btn}
## (the creator's options for it and its colour, the screen's title, the clerk's lines when you cannot pay and when you
## buy, the words for one that is yours already)
func open_shop_ropa(spot: Vector2, face: float, side: Vector2, price: int, who, kind := {}) -> void:
	if who!=null and tiendas_ropa.SHOPS.get(kind.get("store",""))=="ropa":
		var comment: Array = fisico.fitting()
		if not comment.is_empty():
			say(who.shown_name(),comment,who.voice,_enter_fitting.bind(spot,face,side,price,who,kind),who)
			return
	_enter_fitting(spot,face,side,price,who,kind)

func _enter_fitting(spot: Vector2, face: float, side: Vector2, price: int, who, kind: Dictionary) -> void:
	shop_ropa = {"weekly": kind.get("weekly", []), "store": kind.get("store", ""), "sections": kind.get("sections", []), "face": face, "side": side.normalized() if side.length() > 0.01 else Vector2(-cos(face), sin(face)), "price": price, "who": who, "bought": 0,
		"opt": int(kind.get("opt", ROPA)), "col": int(kind.get("col", ROPA_COLOUR)), "title": String(kind.get("title", "arm_shop_title")),
		"poor": String(kind.get("poor", "maxi_poor")), "bought_line": String(kind.get("bought", "maxi_bought")),
		"have": String(kind.get("have", "arm_have")), "have_btn": String(kind.get("have_btn", "arm_have_btn")), "skip": kind.get("skip", []),
		"bye": String(kind.get("bye", "maxi_bye")),      # (the keeper's goodbye as you leave: each shop its own)
		"free": kind.get("free"),      # (a first one given: {stat, then, line}; Fátima's first pair)
		"tatu": bool(kind.get("tatu", false)), "wear": bool(kind.get("wear", false)), "prices": kind.get("prices")}      # (a tattoo: on you, not in the wardrobe; worn out of the shop: kiko.gd)
	_armario_back = phase if phase != "talking" else "play"
	phase = "armario"
	_armario_was = look_sel.duplicate()
	armario_owned()
	var sale := ropa_for_sale()
	if sale.is_empty():
		phase = _armario_back
		shop_ropa = null
		return
	if not sale.has(look_sel[_so()]) or not shop_ropa.weekly.is_empty():
		look_sel[_so()] = sale[0]
	if _so() in Probador.FACE:
		look_sel[Creator.CARETA] = 0
	_trig_down.fill(false)
	dragging = false
	_face_turn = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.p = spot
	entradas.visible = false
	hud.play_ui.visible = false
	hud.set_prompt("")
	Sfx.beep(392.0, 0.06, 2, -16.0)
	_refresh_armario()

## what this one costs: the shop's price, or its own in a shop whose things are not all at one (careta.gd's stall: "prices")
func _shop_price(g: int) -> int:
	if shop_ropa != null and shop_ropa.get("free") != null:
		return 0
	var each = shop_ropa.get("prices") if shop_ropa != null else null
	return int(each[g]) if each is Dictionary and (each as Dictionary).has(g) else int(shop_ropa["price"])

## is this garment yours, in the colour you have on now? (the user, 23 Nov 2026: "así solo compras la del color que
## quieres": you buy it in that colour, and the colour goes into your wardrobe with it)
func _shop_owns(g: int) -> bool:
	if shop_ropa != null and bool(shop_ropa.get("tatu", false)):      # (a tattoo: the one you have on)
		return g == int(_armario_was[_so()])
	var own: Dictionary = armario_owned()
	var sel := look_sel.duplicate()
	sel[_so()] = g
	var col_ok: bool = _sc() < 0 or Creator.not_used(sel, _sc()) or _owned_dyes(_so(), g).has(int(look_sel[_sc()]))
	return (own.get(str(_so()), []) as Array).has(g) and col_ok

var _trig_down := [false, false]

func _wardrobe_option() -> int:
	return _so() if shop_ropa != null else Creator.WARDROBE[armario_row - 1]

func _wardrobe_colour(opt: int) -> int:
	var col: int = _sc() if shop_ropa != null else Probador.COLOURS.get(opt, -1)
	return -1 if col < 0 or Creator.not_used(look_sel, col) else col

func _wardrobe_choices(opt: int) -> Array:
	if shop_ropa == null:
		var own := armario_owned()
		var model = Probador.COLOURS.find_key(opt)
		if model != null:
			return _owned_dyes(model, look_sel[model])
		return own.get(str(opt), [look_sel[opt]])
	if opt == _so():
		return ropa_for_sale()
	return range(Creator.OPTIONS[opt]["values"].size())

func _shop_input(what: String) -> void:
	_armario_input(what)

func _shop_buy() -> void:
	var sel: int = int(look_sel[_so()])
	if not ropa_for_sale().has(sel):
		return
	var own: Dictionary = armario_owned()
	var have: Array = own.get(str(_so()), [])
	var who = shop_ropa["who"]
	if _shop_owns(sel):
		Sfx.beep(330.0, 0.05, 1, -18.0)
		return
	var price: int = _shop_price(sel)
	if money < price:
		Sfx.beep(196.0, 0.12, 1, -16.0)
		hud.probador.receipt(Loc.t("t_ropa_poor") % price, true)
		if who != null and is_instance_valid(who):
			who.bark(Loc.t(String(shop_ropa["poor"])).pick_random(), 3.0)
		return
	money -= price
	_refresh_counts()
	if bool(shop_ropa.get("tatu", false)):       # (a tattoo: on you from now on, not in the wardrobe: Kiko el Tatus, kiko.gd)
		_armario_was[_so()] = sel
		stats["tatuajes"] = int(stats.get("tatuajes", 0)) + 1
		shop_ropa["bought"] = int(shop_ropa["bought"]) + 1
		Sfx.jingle([659, 784, 988], 0.07)
		hud.probador.receipt(Loc.t("t_tatu_hecho") % String(Loc.t("c_values")[_so()][sel]))
		if who != null and is_instance_valid(who):
			who.bark(Loc.t(String(shop_ropa["bought_line"])).pick_random(), 3.5)
		_refresh_armario()
		return
	if bool(shop_ropa.get("wear", false)):       # (earrings at Kiko's: to your wardrobe, and on you out of the shop)
		_armario_was[_so()] = sel
	if not have.has(sel):
		have.append(sel)
	own[str(_so())] = have
	if not _col_off():
		var dyes := _owned_dyes(_so(),sel)
		var dye := int(look_sel[_sc()])
		if not dyes.has(dye):
			dyes.append(dye)
		stats["tintes"][_dye_key(_so(),sel)] = dyes
		var cols_have: Array = own.get(str(_sc()), [])
		if not cols_have.has(int(look_sel[_sc()])):
			cols_have.append(int(look_sel[_sc()]))    # (the colour too: yours from now on, in the wardrobe)
		own[str(_sc())] = cols_have
	shop_ropa["bought"] = int(shop_ropa["bought"]) + 1
	stats["ropa_comprada"] = int(stats.get("ropa_comprada", 0)) + 1
	Sfx.jingle([659, 784, 988], 0.07)
	hud.probador.receipt(Loc.t("t_ropa_armario") % String(Loc.t("c_values")[_so()][sel]))
	var line := String(shop_ropa["bought_line"])
	var free = shop_ropa.get("free")
	if free != null:                             # the one given: taken, the rest at their price
		stats[String(free["stat"])] = day_n
		shop_ropa["price"] = int(free["then"])
		shop_ropa["free"] = null
		line = String(free["line"])
	if who != null and is_instance_valid(who):
		who.bark(Loc.t(line).pick_random(), 3.5)
	_refresh_armario()

func _refresh_armario() -> void:
	Creator.match_bottom(look_sel, _wardrobe_option())
	_apply_look()
	var opt := _wardrobe_option()
	var col := _wardrobe_colour(opt)
	var knits := _knits(opt)
	var items := _wardrobe_choices(opt)
	var at := maxi(0, items.find(look_sel[opt]))
	var page := at - at % Probador.PAGE
	var tags := []
	var action: String = Loc.t("arm_wear")
	var owned_dyes := {}
	for g in items.slice(page, page + Probador.PAGE):
		if shop_ropa == null:
			if Probador.COLOURS.has(opt):
				owned_dyes[g] = _owned_dyes(opt,g)
			var same: bool = col < 0 or look_sel[col] == _armario_was[col]
			if not knits.is_empty():
				same = Yarn.match_recipe(look_sel,knits,opt)==Yarn.match_recipe(_armario_was,knits,opt)
			var worn: bool = g == _armario_was[opt] and same
			tags.append(Loc.t("fit_worn") if worn else Loc.t("fit_home"))
		else:
			tags.append(Loc.t(shop_ropa.have) if _shop_owns(g) else Loc.t("arm_price") % _shop_price(g))
	if shop_ropa != null:
		action = Loc.t(shop_ropa.have_btn) if _shop_owns(items[at]) else Loc.t("arm_buy") % _shop_price(items[at])
	hud.show_probador(Probador)
	hud.probador.sets = stats.get("conjuntos", {})
	hud.probador.owned_dyes = owned_dyes
	hud.probador.wool = stats.get(Yarn.COLLECTIONS.get(opt,""),[])
	hud.probador.physique = fisico.shape()
	hud.probador.present(look_sel, _armario_was, opt, items, col, knits if not knits.is_empty() else (_wardrobe_choices(col) if col >= 0 else []),
		tags, action, money, shop_ropa)

# Share the controls and exit/save path with the wardrobe. The cut is previewed only
# on the seated model, leaving the player's saved appearance alone until confirmed.
func open_haircut(store: String, chair: Node3D) -> void:
	if not sitting.is_empty() or in_car != null or phase == "armario":
		return
	_armario_back = phase if phase != "talking" else "play"
	_armario_was = look_sel.duplicate()
	var stylist = tiendas_ropa.stylist_for(store,chair)
	var rates: Dictionary = CatalogModa.SERVICES[store]
	shop_ropa = {"store":store,"who":stylist,"face":player.h,"price":rates.cut,"bought":0,"bye":store+"_bye"}
	phase = "armario"
	if store=="gruta":
		tiendas_ropa.duo.start(world.gruta.dentro,tiendas_ropa.clerks.gruta,stylist)
		shop_ropa.bye = stylist.id.trim_prefix("moda_")+"_bye"
	_face_turn = 0.0
	_trig_down.fill(false)
	dragging = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	entradas.visible = false
	hud.play_ui.visible = false
	hud.set_prompt("")
	hud.show_probador(Corte)
	hud.probador.begin(self,chair,stylist,rates)

func _armario_input(what: String) -> void:
	if phase != "armario":
		return
	if hud.probador is Corte:
		hud.probador.choose(what)
		return
	var home := shop_ropa == null
	if what == "back" or what == "accept":
		if home or what == "back":
			_close_armario(what == "accept")
		else:
			_shop_buy()
		return
	if what in ["turn_left", "turn_right"]:
		_face_turn += PI / 3.0 if what == "turn_right" else -PI / 3.0
		return
	var opt := _wardrobe_option()
	if home and (what.begins_with("save_") or what.begins_with("load_")):
		var slot := what.get_slice("_", 1)
		if not slot in ["1", "2", "3"]:
			return
		var sets: Dictionary = stats.get("conjuntos", {})
		if what.begins_with("save_"):
			var outfit := {}
			for item in Creator.WARDROBE:
				outfit[str(item)] = look_sel[item]
			for part in Yarn.COLLECTIONS:
				var knits := _knits(part)
				if not knits.is_empty():
					outfit["wool" if part==ROPA else Yarn.COLLECTIONS[part]] = Yarn.match_recipe(look_sel,knits,part)
			sets[slot] = outfit
			stats["conjuntos"] = sets
			_outfits_changed = true
			hud.probador.receipt(Loc.t("fit_saved_set"))
		elif sets.has(slot):
			var have := armario_owned()
			for item in Creator.WARDROBE:
				var value := int(sets[slot].get(str(item), -1))
				if value in have[str(item)]:
					look_sel[item] = value
			for part in Yarn.COLLECTIONS:
				var knits := _knits(part)
				var recipe := int(sets[slot].get("wool" if part==ROPA else Yarn.COLLECTIONS[part],-1))
				if recipe>=0 and recipe<knits.size():
					Yarn.dress(look_sel,int(knits[recipe]),part)
			Creator.match_bottom(look_sel, ROPA) # A saved one-piece takes precedence, even on the trousers tab.
	elif not home and what.begins_with("section_"):
		opt = int(what.substr(8))
		if opt not in shop_ropa.sections:
			return
		look_sel = _armario_was.duplicate()
		shop_ropa.merge(CatalogModa.shop(shop_ropa.store, opt, day_n), true)
		shop_ropa.opt = opt
		shop_ropa.col = Probador.COLOURS.get(opt, -1)
		var choices := ropa_for_sale()
		if not look_sel[opt] in choices or not shop_ropa.weekly.is_empty():
			look_sel[opt] = choices[0]
		if opt in Probador.FACE:
			look_sel[Creator.CARETA] = 0
		_face_turn = 0.0
	elif home and what == "undo":
		look_sel = _armario_was.duplicate()
		_face_turn = 0.0
		hud.probador.zoom = false
	elif home and what.begins_with("section_"):
		opt = int(what.substr(8))
		if not opt in Probador.SECTIONS:
			return
		armario_row = Creator.WARDROBE.find(opt) + 1
		_face_turn = 0.0
		if opt in Probador.FACE:
			look_sel[Creator.CARETA] = 0
	else:
		var dye := what.begins_with("col_") or what.begins_with("dye_")
		var slot := _wardrobe_colour(opt) if dye else opt
		var knits := _knits(opt) if dye else []
		var wool := not knits.is_empty()
		if slot < 0 and not wool:
			return
		var choices := knits if wool else _wardrobe_choices(slot)
		var count := choices.size()
		if count == 0:
			return
		var at := maxi(0,Yarn.match_recipe(look_sel,choices,opt) if wool else choices.find(look_sel[slot]))
		match what:
			"left", "col_prev":
				at = posmod(at - 1, count)
			"right", "col_next":
				at = (at + 1) % count
			"up":
				at = at - Probador.COLS if at >= Probador.COLS else at
			"down":
				if at - at % Probador.COLS + Probador.COLS < count:
					at = mini(count - 1, at + Probador.COLS)
			_:
				if not what.begins_with("pick_") and not what.begins_with("dye_"):
					return
				at = int(what.get_slice("_", 1))
				if at < 0 or at >= count:
					return
		if wool:
			Yarn.dress(look_sel,int(choices[at]),opt)
		else:
			look_sel[slot] = choices[at]
		if opt in Probador.FACE:
			look_sel[Creator.CARETA] = 0
		if opt == Creator.CARETA:
			_face_turn = 0.0
	if home:
		if look_sel[ROPA]!=Creator.wool_index:
			look_sel[21] = _armario_was[21] if _armario_was[ROPA]!=Creator.wool_index else int(stats.get("uc_trim2",0))
			look_sel[22] = _armario_was[22] if _armario_was[ROPA]!=Creator.wool_index else int(stats.get("uc_trim3",0))
		_fit_owned_dyes()
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_refresh_armario()

func _close_armario(keep: bool) -> void:
	if keep and not _knits(ROPA).is_empty() and _armario_was[ROPA]!=Creator.wool_index:
		stats.uc_trim2 = _armario_was[21]
		stats.uc_trim3 = _armario_was[22]
	var shop = shop_ropa
	shop_ropa = null
	if shop != null:
		keep = false                             # (out of the shop as you came in: what you bought waits in your wardrobe)
	if not keep:
		look_sel = _armario_was.duplicate()
	_apply_look()
	hud.hide_creator()
	phase = _armario_back
	entradas.visible = true
	hud.play_ui.visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.h = atan2(casa.wardrobe_front.x,casa.wardrobe_front.y) if shop == null else float(shop["face"])
	player.sync()
	_door_cool = 0.4
	Sfx.beep(660.0 if keep else 330.0, 0.06, 2, -16.0)
	if keep or _outfits_changed or (shop != null and int(shop["bought"]) > 0):
		_outfits_changed = false
		_save(save_si)                           # (what you have on is kept; what you bought, too)
	if shop != null and shop["who"] != null and is_instance_valid(shop["who"]):
		shop["who"].bark(Loc.t(String(shop.get("bye", "maxi_bye"))).pick_random(), 3.5)

func _stat_lines() -> Array:
	return ["%s:  %d" % [Loc.t("st_bumped"), bumped], "%s:  %d" % [Loc.t("st_saffron"), int(stats.get("azafran_cogido", saffron))], "%s:  %d" % [Loc.t("st_retries"), retries],
		"%s:  %d" % [Loc.t("st_broken"), props.broken_count], "%s:  %d €" % [Loc.t("st_money"), money]]

# ---------- the log, and the minigames you open along the way ----------
## The Agenda: six pages (main missions, side missions, minigames, neighbours, the figures out of the gumball machines,
## the radio). The first row turns the page.
## Misiones (the old Agenda's first four pages; the user, 30 Nov 2026: "que la Agenda se llame Misiones y solo dejamos
## eso ... Que Misiones tenga la interfaz del resto de opciones"): on the wall, like the rest of the menu
const MISIONES := ["log", "log_side", "log_bg", "log_games"]

## the minigames, each level a row to play it (the Agenda's page, and the Modo Chavisca's own page in the pause menu)
func _minigame_items(cards: Array = []) -> Array:
	var items: Array = []
	for mg in Missions.MINIGAMES:
		var info: Dictionary = Missions.MINIGAMES[mg]
		var open: int = int(unlocked.get(mg, 0))
		var first := items.size()
		if open <= 0:
			cards.append({"id":"","title":"???","state":"locked","note":Loc.t(info["unlock"])})
			items.append(_plain("???  ·  %s" % Loc.t("log_closed"), 17))
			items.append(_plain(Loc.t(info["unlock"]), 14))
			continue
		if in_mission() or side != null:
			items.append(_plain(Loc.t("log_not_now"), 14))
		if info.get("bets", false):              # (El Cuartos's bets: no levels; the count, and the next match)
			items.append({"text": Loc.t(info["title"]), "do": _play_minigame.bind(mg, 0), "size": 19})
			items.append(_plain(apuestas.record_line() if apuestas != null else "", 15))
			_game_cards(cards,items,first,mg)
			continue
		if info.get("run", false):               # (Koke's taxi: one run, no levels; its best shift)
			var best: Array = stats.get("kokas_best", [0, 0])
			items.append({"text": Loc.t(info["title"]), "do": _play_minigame.bind(mg, 0), "size": 19})
			items.append(_plain(Loc.t("log_kokas_best") % [int(best[0]), trabajos._eur(int(best[1]))], 15))
			_game_cards(cards,items,first,mg)
			continue
		var levels: Array = info["levels"]
		for lv in range(levels.size() if info.get("all_open", false) else mini(open, levels.size())):     # (ajedrez: every level at once, each with its own name)
			var foe: String = Loc.t(levels[lv]["name"]) if levels[lv].has("name") else named[levels[lv]["npc"]].shown_name()
			items.append({"text": Loc.t("log_level") % [Loc.t(info["title"]), lv + 1, foe], "do": _play_minigame.bind(mg, lv), "size": 19, "foe":foe, "level":lv})
		items.append(_plain(Loc.t("log_best") % [int(stats.get(mg + "_wins", 0)), int(stats.get(mg + "_fights", 0)), int(stats.get(mg + "_best", 0))], 15))
		if not chavisca:
			items.append(_plain(Loc.t("log_opened") % Loc.t(info["unlock"]), 13))
		_game_cards(cards,items,first,mg)
	if coop and xandro != null:
		items.append({"text": Loc.t("xandro_coop_menu"), "do": _play_minigame.bind("xandro", 0), "size": 19})
		_game_cards(cards,items,items.size()-1,"xandro")
	return items

# Share the actual actions and records with the stand-alone games menu.
func _game_cards(cards: Array, items: Array, first: int, mg: String) -> void:
	var rows := items.slice(first)
	var notes := PackedStringArray()
	var record := ""
	for row in rows:
		if row.has("do") or row.text == "":
			continue
		if row.text != Loc.t("log_not_now") and record == "":
			record = row.text
		else:
			notes.append(row.text)
	for row in rows:
		if row.has("do"):
			var card := {"id":"mg_"+mg,"title":row.text,"state":"play","note":"\n".join(notes),
				"game":mg,"name":Loc.t(Missions.MINIGAMES[mg].title) if mg in Missions.MINIGAMES else row.text,
				"foe":row.get("foe",""), "level":row.get("level",0)}
			if row.has("foe"):
				card.scores = [int(stats.get(mg+"_wins",0)),int(stats.get(mg+"_fights",0)),int(stats.get(mg+"_best",0))]
			elif mg == "apuestas" and apuestas != null:
				card.match_data = apuestas.record_data()
			elif mg == "kokas":
				var best: Array = stats.get("kokas_best",[0,0])
				card.shift_data = [str(best[0]),trabajos._eur(int(best[1]))]
			if record != "":
				card.record = record
			if not in_mission() and side == null:
				card["do"] = row["do"]
			elif notes.is_empty():
				card.note = Loc.t("log_not_now")
			cards.append(card)

## the missions' register (registro.gd, data/misiones.json): where each mission stands, for the Agenda
var _registro = null
func registro():
	if _registro == null:
		_registro = RegistroS.new(self)
	return _registro

func _agenda_page(id: String) -> Dictionary:
	var n: int = MISIONES.find(id)
	var cards := []
	var tips := []
	var titles := ["log_main", "log_side", "log_bg_title", "log_games"]
	var items: Array = [{"text": Loc.t("log_page") % [n + 1, MISIONES.size()], "value": Loc.t(titles[n]), "size": 20,
		"left": _goto.bind(MISIONES[(n + MISIONES.size() - 1) % MISIONES.size()]), "right": _goto.bind(MISIONES[(n + 1) % MISIONES.size()])}]
	match n:
		0:                                           # the story: the chain's missions as ever, then the rest of the register's (registro.gd)
			var future := false
			for m in RegistroS.de_tipo("historia"):
				var state: String = registro().estado(m)
				if m.has("cadena"):
					var mm = RegistroS._chain(String(m["cadena"]))
					if mm == null:
						continue
					state = "hecha" if si > mm.last else ("ahora" if si >= mm.first else "")
				if state == "":
					items.append(_plain("???",17))
					future = true
					continue
				var title: String = Loc.t(m.titulo)
				var done := state == "hecha"
				items.append(_plain("%s  ·  %s" % [title, Loc.t("log_done" if done else "log_now")],17))
				var card := {"id":m.id,"title":title,"state":"done" if done else "active","note":""}
				if done and m.id in ["aceite","velatorio","movil","puente"]:
					card.note = Loc.t("booklet_"+m.id)
				elif done and m.id=="descansemos":
					card.note = Loc.t("qp_clue")
				elif done and m.id=="rosco":
					card.note = Loc.t("ro_clue")
				elif done and m.id=="coartadas":
					card.note = Loc.t("co_clue")
				elif done and m.id=="autos":
					card.note = Loc.t("au_clue")
				elif done and m.id=="olivas":
					card.note = Loc.t("ol_clue")
				elif done and m.id=="archivo":
					card.note = Loc.t("ar_clue")
				elif done and m.id=="sintrom":
					card.note = Loc.t("sin_clue")
				elif done and m.id=="universidad":
					card.note = Loc.t("uc_clue")
				elif done and m.id=="mazo":
					card.note = Loc.t("mazo_clue")
				elif not done and m.has("cadena"):
					var step: Dictionary = steps[si]
					if step.has("obj"):
						card.note = Loc.t("gp_obj" if porton.pending() else step.obj)
					if step.id == "firmas" and firmas != null:
						card.signed_count = firmas.got
						card.need = firmas.need
						card.deadline = Loc.t("firmas_plazo_dawn" if firmas.dawn else "firmas_plazo_dusk")
						card.note = Loc.t("obj_firmas_night" if firmas.dawn else "obj_firmas_day") % [firmas.got,firmas.need]
					elif step.id == "alberto_back":
						card.need = steps[Missions.index_of("firmas")].need
						card.signed_count = card.need
					if card.note != "":
						items.append(_plain("      " + card.note,14))
				elif not done and m.id in ["herencia","vizum","koke","xandro","eco"]:
					var next_note := {"herencia":"obj_casa_paca","vizum":"booklet_vizum","koke":"obj_ver_koke","xandro":"booklet_xandro","eco":"obj_ver_eco"}
					card.note = Loc.t(next_note[m.id])
					if m.id == "koke" and stats.has("koke_brief"):
						card.note = Loc.t("obj_koke_coche")
				elif not done and m.has("detalle"):
					var detail: Array = registro().linea(m)
					if not detail.is_empty():
						card.note = detail[1]
				cards.append(card)
			if future:
				cards.append({"id":"","title":"???","state":"locked","note":Loc.t("booklet_future")})
		1, 2:                                        # the errands; and "de fondo": what runs alongside the game all the time (the user, 21 Nov 2026)
			var tipos: Array = ["encargo", "trabajo"] if n == 1 else ["fondo"]
			var any := false
			for m in RegistroS.todas():
				if not (String(m["tipo"]) in tipos) or m.get("sinagenda", false):
					continue
				var line: Array = registro().linea(m)
				if not line.is_empty():
					var state := "done" if line[1] == Loc.t("log_done") else ("active" if line[1] == Loc.t("log_now") else ("ongoing" if n == 2 else "open"))
					var card := {"id":m.id,"title":line[0],"state":state,"note":line[1]}
					if m.get("repite",false) and registro().estado(m) != "ahora":
						card.state = "again"
					if state != "done":
						match m.id:
							"pili_diaria":
								card.photo = pili.book_photo
								card.progress = Loc.t("pili_diaria_count") % [pili.daily.progress(),pili.daily.TOTAL]
								card.note = pili.daily.note(false)
							"recao":
								card.note = Loc.t("booklet_recao")
							"jamon":
								card.progress = line[1]
								card.note = Loc.t("log_thu")
							"trabajos":
								card.title = Loc.t("booklet_jobs")
								card.progress = line[1]
								card.note = line[0]
							"azafran","pintadas":
								card.progress = line[1]
								card.note = Loc.t("booklet_"+m.id)
					# The visit and the payable debt share a card. Only the new action merits a second dot.
					if m.id == "casa" and fondo_casa.stage() == "paca":
						card.stamp = "casa_visita"
					cards.append(card)
					if String(m["id"]) == "casa" and fondo_casa != null and fondo_casa.trackable():      # (to follow: the arrow to the nearest cash machine; the user, 5 Dec 2026)
						card["do"] = _follow_casa
						card.debt = fondo_casa._eur(fondo_casa.owed())
						items.append({"text": "%s  ·  %s" % [line[0], line[1]], "do": _follow_casa})
					else:
						items.append(_plain("%s  ·  %s" % [line[0], line[1]], 17))
					any = true
			var tip_start := items.size()
			if n == 1:
				if not any:
					items.append(_plain(Loc.t("log_none"), 15))
				if negocio("restaurantes"):
					items.append(_plain(Loc.t("log_thu"), 14))
				var known: Array = Missions.BUSINESSES.keys().filter(func(b): return negocio(b)).map(func(b): return Loc.t(Missions.BUSINESSES[b]))
				if not known.is_empty():
					items.append(_plain(Loc.t("log_negocios") % " · ".join(known), 14))
				if pc_on():
					items.append(_plain(Loc.t("log_pc") % pc, 14))
			else:
				if not any:
					items.append(_plain(Loc.t("log_bg_none"), 15))
				items.append(_plain(Loc.t("log_bg_how"), 12))
			for row in items.slice(tip_start):
				tips.append(row.text)
		3:
			items.append_array(_minigame_items(cards))
	items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
	return {"title": Loc.t("m_log").to_upper(), "sub": _tag(), "items": items, "back": "pause", "foot": Loc.t("booklet_foot"), "skin":"libreta",
		"tab":n, "sections":MISIONES, "cards":cards, "tips":tips}

# ---------- the Agenda (comunidad.gd; "la Comunidad" until the user renamed it, 30 Nov 2026): a key item Tía Paca gives
# you, in the notebook: Vecinos, Ubicaciones, Colección, Radio, Miscelánea ----------
const AGENDA := ["com_folk", "com_places", "log_gacha", "log_radio", "com_eventos", "com_motes", "com_diario", "com_misc"]
const COMUNIDAD := AGENDA
const AGENDA_TABS := [Color("3b5fa8"), Color("d9643a"), Color("c94f7c"), Color("8a4fb8"), Color("d1a531"), Color("8c5a3c"), Color("af3026"), Color("5aa84f")]

## the Agenda, from the bag (inventario.gd, "Usar"): the pause menu on its first page
func open_agenda() -> void:
	if not menu.visible:
		_open_pause()
	menu.open("com_folk")
## Both the street phone and the Agenda use the same outgoing calls.
func outgoing_calls(from_booth := false) -> Array:
	var rows := []
	if olivas!=null and olivas.available():
		rows.append({"caller":"eusebio","text":Loc.t("ol_call"),"do":olivas.dial.bind("booth" if from_booth else "agenda"),
			"call_tag":"ag_olivas","call_label":"ag_dial_olivas"})
	for r in recalls:
		if named.has(r.npc):
			rows.append({"caller":r.npc,"text":Loc.t("log_call_back")%named[r.npc].shown_name(),"do":_call_back.bind(r, from_booth)})
	return rows

func _comunidad_page(id: String) -> Dictionary:
	var n: int = COMUNIDAD.find(id)
	var turn_l: Callable = _goto.bind(COMUNIDAD[(n + COMUNIDAD.size() - 1) % COMUNIDAD.size()])
	var turn_r: Callable = _goto.bind(COMUNIDAD[(n + 1) % COMUNIDAD.size()])
	var items: Array = [{"text": Loc.t("log_page") % [n + 1, COMUNIDAD.size()], "value": Loc.t(COMUNIDAD[n]), "size": 20, "left": turn_l, "right": turn_r}]
	var points: Dictionary = comunidad.landmarks() if n in [0,1] else {}
	match COMUNIDAD[n]:
		"com_folk":                                  # the neighbours: a card each, "???" and a black shape until you have talked to them
			for row in outgoing_calls():
				row.merge({"size":19,"left":turn_l,"right":turn_r})
				items.append(row)
			items.append(_plain(Loc.t("com_folk_count") % [comunidad.count_met(), ComunidadS.roster().size()], 15))
			if gacha != null:
				gacha._take_photos(comunidad.cards())    # (their photos: the gumball figures', taken the first time either page is opened)
			for who in comunidad.cards():
				items.append(_folk_card(who, turn_l, turn_r,points))
			items.append(_plain(Loc.t("log_folk_how"), 12))
		"com_places":                                # the places: found on passing by
			var all: Array = comunidad.places()
			items.append(_plain(Loc.t("com_places_count") % [comunidad.count_places(), all.size()] + "  ·  " + Loc.t("com_place_how"), 15))
			var found: Array = all.filter(func(r): return comunidad.place_open(r[0]))      # (those found first; the rest "???")
			for row in found + all.filter(func(r): return not comunidad.place_open(r[0])):
				var open: bool = comunidad.place_open(row[0])
				items.append({"card": true, "text": comunidad.place_name(row) if open else "???", "locked": not open, "pic": false,
					"field":row[0], "lines":[comunidad.nearby(points[row[0]][0],points,row[0]) if open and points.has(row[0]) else ""], "left": turn_l, "right": turn_r})
		"log_gacha":                                 # the figures: everyone who can come out of a ball, in black until they have
			if gacha != null:
				var collected := int(gacha.owned())
				items.append(_plain(Loc.t("gacha_count") % [collected, gacha.total()], 17))
				items.append({"text": "", "grid": gacha.cells(), "cols": 8, "plain": true})
				if collected == 0:
					items.append(_plain(Loc.t("log_gacha_how") % GachaS.PRICE, 12))
		"log_radio":                                 # the dial: every station, what it says it is and what it plays
			for k in range(Ambience.stations.size()):
				var st: Dictionary = Ambience.stations[k]
				var tunes: Array = []
				for path in st["tracks"]:
					var parts: Array = Ambience.song_parts(path)
					if parts[1] != "":
						tunes.append((String(parts[0]) + " — " if parts[0] != "" else "") + String(parts[1]))
				items.append({"text": st["name"], "logo": st["logo"], "sub": st["about"], "plain": true, "on": Ambience.station == k + 1, "on_text": Loc.t("log_radio_on"),
					"songs": "  ·  ".join(tunes) if not tunes.is_empty() else Loc.t("log_radio_none")})
			items.append(_plain(Loc.t("log_radio_how") % (Loc.t("log_radio").capitalize() if Touch.on else Controls.glyph("radio")), 12))
		"com_eventos":                               # the Events: when each comes round, where, and whether it is on now (eventos.gd)
			items.append(_plain(Loc.t("com_eventos_how"), 15))
			for row in (eventos.agenda() if eventos != null else []):
				var mark: String = {"now": "ev_ahora", "today": "ev_hoy"}.get(String(row["state"]), "")
				items.append({"card": true, "text": String(row["name"]) + ("  ·  " + Loc.t(mark) if mark != "" else ""), "locked": false, "pic": false,
					"lines": row["lines"], "left": turn_l, "right": turn_r})
		"com_motes":                                 # the nicknames whose story a neighbour has told you (motes.gd), "???" the rest
			var all_m: Array = MotesS.all()
			var heard_m: Dictionary = stats.get("motes", {})
			var known_m: Array = all_m.filter(func(r): return heard_m.has(MotesS.id(r[0], r[1])))
			items.append(_plain(Loc.t("com_motes_count") % [known_m.size(), all_m.size()] + "  ·  " + Loc.t("com_motes_how"), 15))
			for r in known_m + all_m.filter(func(r): return not heard_m.has(MotesS.id(r[0], r[1]))):
				var open_m: bool = heard_m.has(MotesS.id(r[0], r[1]))
				var names_m: Array = Loc.t("nombres_" + String(r[0]))
				items.append({"card": true, "text": String(names_m[r[1]]) if open_m and r[1] < names_m.size() else "???", "locked": not open_m, "pic": false,
					"mote": MotesS.id(r[0], r[1]), "lines": [" ".join(MotesS.story(r[0], r[1])[0]) if open_m else ""], "left": turn_l, "right": turn_r})
		"com_diario":
			diario.agenda(items, turn_l, turn_r)
		"com_misc":                                  # the counters
			var pairs: Array = []
			for c in comunidad.counters():
				pairs.append([Loc.t(c[0]), c[1]])
			items.append({"text": "", "pairs": pairs, "plain": true})
	items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause"), "left": turn_l, "right": turn_r})
	return {"title":Loc.t("m_comunidad").to_upper(),"sub":_tag(),"items":items,"back":"pause",
		"foot":Loc.t("booklet_foot"),"skin":"notebook","tab":n,"tabs":AGENDA_TABS,"sections":AGENDA}

func _folk_card(who: String, turn_l: Callable, turn_r: Callable, points: Dictionary = {}) -> Dictionary:
	var known: bool = comunidad.met(who)
	var it := {"who":who,"card": true, "tex": (gacha.thumbs.get(who) if gacha != null else null), "locked": not known, "left": turn_l, "right": turn_r}
	var lines: Array = []
	if known:
		it["text"] = comunidad.name_of(who)
		if pintadas!=null and pintadas.expo.can_dial(who):
			it["invite"] = pintadas.expo.dial.bind(who)
		var where: String = comunidad.neighbour_area(who,true,points)
		it["area"] = where
		if where != "":
			lines.append(Loc.t("com_haunt") % where)
		it["kin"] = comunidad.kin(who)
		lines.append_array(it.kin)      # (their family, as the relationship tree has it: among those you have met)
		var t: int = folk.trust(who)
		it["trust"] = t / 100.0
		it["gold"] = folk.golden(who)
		it["bond"] = folk.amistad.level(who)
		it["confidence_note"] = folk.amistad.note(who)
		if who in regalos.PEOPLE:
			it["tastes"] = regalos.notes(who)
			it["gift_today"] = regalos.today(who)
		if who=="angelus" and fiesta!=null and fiesta.pensador!=null:
			it["questions"] = fiesta.pensador.questions.note()
		it["value_text"] = str(t)
		var nb = named.get(who)
		if nb != null and is_instance_valid(nb) and not nb.away:
			it["do"] = select_mission.bind("npc:" + who)
			if track_pick == "npc:" + who:
				it["following"] = true
				lines.append(Loc.t("com_following"))
	else:
		it["text"] = "???"
		var h: String = comunidad.neighbour_area(who,false,points)
		lines.append(Loc.t("com_hint") % h if h != "" else Loc.t("com_no_hint"))
	it["lines"] = lines
	return it

## a fight from the log (or from asking Fonsi): you are taken to the ring and put back where you were afterwards
func _play_minigame(id: String, _level: int) -> void:
	if paused:
		_close_pause()
	menu.close()
	if not (id in ["box", "jamon", "ajedrez", "kokas", "apuestas", "xandro"]) or dlg != null or not (phase == "play" or phase == "free" or phase == "talking") or steps[si]["type"] == "deliver" or in_mission() or side != null \
			or motin.busy() or comida.faint != null:
		hud.toast(Loc.t("log_not_now"), 3.0)
		if phase == "talking":
			phase = "play"
		return
	if id == "xandro":
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		if xandro != null:
			xandro.open_coop_menu()
		return
	if id == "apuestas":                         # (El Cuartos: where he is, and the arrow to him if there is a match to bet on)
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		apuestas.from_agenda()
		return
	if id == "kokas":                            # (Koke's taxi: to the yellow one, and in)
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		_reset_car_idle()
		koke.start_shift()
		return
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	if id == "jamon":                            # the riot outside Henry's, there and then (no Puntos Cívicos this way)
		indoors = false
		motin.replay()
		return
	if id == "ajedrez":                          # (ajedrez) taken to the square's board, and the side asked
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		indoors = false
		ajedrez.from_agenda(_level)
		return
	_mg = {"p": player.p, "indoors": indoors, "phase": "free" if steps[si]["type"] == "tbc" else "play"}
	indoors = true
	_start_boxing(_minigame_over)

func _minigame_over(won: bool, unlock_box := false) -> void:
	_fight_done(won)
	_leave_ring()
	indoors = _mg["indoors"]
	player.p = _mg["p"]
	if _mg.has("heading"):     # Return facing the arcade cabinet, with the hall already in view.
		player.h = _mg.heading
		cam_yaw = _mg.yaw
		cam_pos = _mg.eye
		cam_look = _mg.look
		cam.position = cam_pos
		cam.look_at(cam_look)
	else:
		cam_pos = Vector3(player.p.x, MapData.height(player.p) + 3.0, player.p.y - 3.0)
	player.sync()
	phase = _mg["phase"]
	if won:
		stats["box_wins"] = int(stats.get("box_wins", 0)) + 1
	hud.toast(Loc.t("mg_won") if won else Loc.t("mg_lost"), 4.0)
	if won and unlock_box:
		_unlock("box")                          # include a first win at the counter in this same save
	_save(save_si)

## everybody out of the ring: the neighbours go home and Fonsi back behind his counter
func _leave_ring() -> void:
	_blink()
	for n in vip_crowd:
		n.away = true
		n.visible = false
	var f = named["vip"]
	if not _vip_before_ring.is_empty():
		for k in _vip_before_ring:
			f.set(k, _vip_before_ring[k])
		_vip_before_ring.clear()
	f.sync()
	f.reset_physics_interpolation()

func _free_roam() -> void:
	hud.hide_overlay()
	hud.play_ui.visible = true
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.0)
	phase = "free"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.set_objective(_tag(), Loc.t("obj_free"))

# ================= dialogue =================
## whoever goes by that name: somebody you know, or the neighbour you have just stopped (null if nobody is there)
func _speaker(who: String):
	for n in named.values():
		if n.shown_name() == who:
			return n
	if near_npc != null and is_instance_valid(near_npc) and near_npc.id == "" and generic_name(near_npc) == who:
		return near_npc
	return null

## the colour for a speaker's name tab: what they wear (hud.gd set_dlg_name); null for a voice with no figure
func _speaker_colour(n):
	if n == null or not is_instance_valid(n) or n.get("look_data") == null or not (n.look_data is Dictionary) or not n.look_data.has("shirt"):
		return null
	return Parts.col(int(n.look_data["shirt"]))

func say(who: String, lines, voice: String, on_done = null, speaker = null) -> void:
	var arr: Array = lines if lines is Array else [lines]
	arr = padron.by_name(arr, who)               # (your name instead of "hijo" or "hermosa", if they know it: padron.gd)
	dlg = {"lines": arr, "i": 0, "shown": 0.0, "voice": voice, "on_done": on_done, "cool": 0.25}
	# A walker can share a name with somebody else. Proximity can also
	# change between selecting a neighbour and the first line of dialogue.
	dlg["from"] = speaker if is_instance_valid(speaker) else _speaker(who)
	comunidad.said(dlg["from"])                  # (somebody beside you, not on the phone: in the Comunidad when it is over)
	hud.set_dlg_name(who, _speaker_colour(dlg["from"]))
	_point_dialog(dlg["from"])
	hud.dlg_text.text = Loc.rich(arr[0])
	hud.dlg_text.visible_characters = 0
	hud.dlg_slot.visible = true
	hud.dlg_ready = false
	hud.set_prompt("")

func dialog_advance() -> void:
	if dlg == null or dlg["cool"] > 0.0:
		return
	var line: String = dlg["lines"][dlg["i"]]
	if dlg["shown"] < line.length():
		dlg["shown"] = float(line.length())
		hud.dlg_text.visible_characters = -1
		return
	dlg["i"] += 1
	dlg["shown"] = 0.0
	dlg["cool"] = 0.12
	if dlg["i"] >= dlg["lines"].size():
		if dlg.has("delivery"): dlg.delivery.finish()
		var cb = dlg["on_done"]
		dlg = null
		hud.dlg_slot.visible = false
		comunidad.talk_over()
		if cb != null:
			cb.call()
	else:
		hud.dlg_text.text = Loc.rich(dlg["lines"][dlg["i"]])
		hud.dlg_text.visible_characters = 0

# Only the caller speaks through the handset. The 112 operator and some
# phone questions have no actor in the world, just a name on the display.
func _is_caller(speaker) -> bool:
	if not hud.phone_talking():
		return false
	if phone_call != null and is_instance_valid(speaker):
		return speaker == named.get(phone_call.get("npc", ""))
	return hud.phone_panel.caller == hud.dlg_name.text

# Reproject after the camera moves, including while the answers are on screen.
func _point_dialog(speaker) -> void:
	if hud.dlg_name.text.is_empty():
		hud.set_dlg_point(null)
	elif _is_caller(speaker):
		hud.set_dlg_point(hud.phone_point() if hud.phone_panel.is_visible_in_tree() else null)
	elif is_instance_valid(speaker) and speaker.is_visible_in_tree():
		var head: Vector3 = speaker.global_position + Vector3.UP * 1.55 * float(speaker.look_data.get("scale", 1.0))
		hud.set_dlg_point(null if cam.is_position_behind(head) else cam.unproject_position(head))
	else:
		hud.set_dlg_point(null)

func _update_dialog(dt: float) -> void:
	if dlg == null or dlg.has("offering"):
		return
	dlg["cool"] -= dt
	var line: String = dlg["lines"][dlg["i"]]
	hud.dlg_ready = dlg["shown"] >= line.length()
	if dlg["shown"] >= line.length():
		return
	var before := int(dlg["shown"])
	var prof: String = dlg["voice"]
	var hush: bool = line.begins_with("~~")      # (a silence, not something said: no voice, and it takes its time -- Loc.rich)
	dlg["shown"] = minf(line.length(), dlg["shown"] + dt * Sfx.voice_speed(prof) * (0.3 if hush else 1.0))
	var now := int(dlg["shown"])
	if now != before:
		hud.dlg_text.visible_characters = now
		# the speaker "pronounces" the vowels; the last stretch of a question goes up
		var question := line.contains("?")
		for i in range(before, now):
			var ch := line.substr(i, 1)
			if hush or not Sfx.is_vowel(ch):
				continue
			var lift := 1.0
			if question and i > line.rfind("?") - 9 and i < line.rfind("?"):
				lift = 1.22
			var left := 0                      # vowels still to come: lets a voice shape the end of the line
			for j in range(i + 1, line.length()):
				if Sfx.is_vowel(line.substr(j, 1)):
					left += 1
					if left > 1:
						break
			Sfx.voice(ch, prof, lift, left + 1 if left < 2 else 0)

func _greet_neighbour(n) -> void:
	# hello: they know your face now, and it counts once a day (Alberto and La Chiki only once their mission is done)
	if n.id != "" and not ((n.id == "alberto" or n.id == "chiki") and si <= _idx("alberto_back") and phase == "play") and not (n.id == "luis" and not sabotaje.done()):
		folk.greet(n.id, day_n)
	if dev_trust and n.id != "":
		folk.add(n.id, 100)                      # (developer mode)

func _interrupt_neighbour(n) -> void:
	paseos.interrupt(n)
	if n.id=="venancio" and venancio!=null: venancio.interrupt()
	if n.id=="juani" and juani!=null: juani.presagios.interrupt()
	if n.id=="angelus" and fiesta!=null and fiesta.pensador!=null:
		fiesta.pensador.interrupt()
	if tiburcia!=null and (n==tiburcia.n or n==tiburcia.last_person):
		tiburcia.interrupt()
	if n.wave_left>0 or n.id=="tiburcia":
		n.tick_bark(30.0)

func talk_to(n, chat_only := false) -> void:
	_interrupt_neighbour(n)
	comunidad.talked(n)                          # (in person: in the Comunidad once the talk is over, comunidad.gd)
	if traffic.basuras!=null and n in traffic.basuras.crew:
		traffic.basuras.chat(n)
		return
	if archivo != null and n.id in ["salva", "chechu"] and archivo.post.chat(n):
		return
	if not chat_only and asuntos!=null and asuntos.offer(n): return
	if not chat_only and sencillo!=null and sencillo.offer(n): return
	# "Hablar" at the counter resumes the same conversation.
	if not chat_only and phase in ["play","free"] and (mostrador==null or mostrador._through!=n) \
			and pintadas!=null and pintadas.expo.invite(n):
		return
	_talk_business(n,chat_only)

# Continue the same interaction without counting a second conversation or skipping the NPC's job.
func _talk_business(n,chat_only: bool) -> void:
	if n.has_meta("food_courier"):
		n.get_meta("food_courier").chat()
		return
	if n.has_meta("courier_rest"):
		n.get_meta("courier_rest").chat()
		return
	if n==traffic.brofost.driver:
		traffic.brofost.chat()
		return
	if n==traffic.primo.driver:
		traffic.primo.chat()
		return
	if n==traffic.gaseosas.driver:
		traffic.gaseosas.chat()
		return
	if vasile != null and vasile.asleep_talk(n):      # (Vasile asleep on his bench: a mumble, nothing more; vasile.gd)
		return
	var face := atan2(player.p.x - n.p.x, player.p.y - n.p.y)
	n.h = face
	talk_npc = n                                 # (one of the town's own: the talk is shot over the shoulder, _talk_camera)
	_greet_neighbour(n)
	if ultima!=null and ultima.talk(n): return
	if side != null and side["stage"] == "bring" and n.id == side["who"]:
		_side_over(true)
		return
	if trabajos != null and trabajos.hand_over(n):    # (an order of Henry's or Javi's, for them: before anything of their own)
		return
	if eventos != null and not chavisca and not chat_only and (phase == "play" or phase == "free") and eventos.hand_over(n):      # (and what an event's errand sent you for: the market's recao, recao.gd)
		return
	if sopiss_gente != null and sopiss_gente.talk(n):     # (through the glass of the insurance office: an answer from inside)
		return
	if azafran != null and azafran.talk(n):          # (a saffron seller: what you have on you, sold)
		return
	player.h = face + PI
	if plataforma != null and not chat_only and (phase == "play" or phase == "free") and plataforma.talk(n):      # (plataforma.gd: Alberto at the station, and the three to win over)
		return
	if juani != null and not chat_only and (phase == "play" or phase == "free") and juani.talk(n):      # (juani.gd: her story, her favour, the night)
		return
	if verano!=null and not chat_only and phase in ["play","free"] and verano.talk(n):
		return
	if gachitas!=null and n==gachitas.n and not chat_only and phase in ["play","free"]:
		if phase=="play" and si>=0 and steps[si].get("type","")=="sign":
			_ask_signature(n)
		else:
			gachitas.talk()
		return
	if vecinos_patos!=null and n==vecinos_patos.hunter and not chat_only and not coop and phase in ["play","free"] \
			and not indoors and not in_car and not recadera.riding and not police.chasing and phone_call==null:
		if phase=="play" and si>=0 and steps[si].get("type","")=="sign":
			_ask_signature(n)
		else:
			vecinos_patos.talk()
		return
	if n.id == "jonathan" and not chat_only and phase in ["play","free"]:
		if phase == "play" and si >= 0 and steps[si].get("type","") == "sign":
			_ask_signature(n)
			return
		if entreno_moto.offer(self,n):
			return
	if maximiliano!=null and n==maximiliano.n and not chat_only and phase in ["play","free"]:
		if phase=="play" and si>=0 and steps[si].get("type","")=="sign":
			_ask_signature(n)
			return
		if maximiliano.talk(n):
			return
	if recuerdos!=null and n==recuerdos.chema and phase in ["play","free"]:
		if not chat_only and phase=="play" and si>=0 and steps[si].get("type","")=="sign":
			_ask_signature(n)
		else:
			recuerdos.meet(chat_only)
		return
	if descansemos!=null and not chat_only and descansemos.talk(n): return
	if rosco!=null and not chat_only and rosco.talk(n): return
	if epilogo!=null and not chat_only and epilogo.talk(n): return
	if cierre!=null and not chat_only and cierre.talk(n): return
	if coartadas!=null and not chat_only and coartadas.talk(n): return
	if autos!=null and not chat_only and n.id=="koke" and autos.meet(): return
	if olivas!=null and n.id=="eusebio" and not chat_only and olivas.ready():
		olivas.meet(n)
		return
	if petanca!=null and not chat_only and phase in ["play","free"] and petanca.talk(n):
		return
	if mazo!=null and not chat_only and phase in ["play","free"] and mazo.talk(n):
		return
	if trapos != null and not chat_only and phase in ["play", "free"] and trapos.talk(n):
		return
	if careta != null and not chat_only and (phase == "play" or phase == "free") and careta.talk(n):      # (careta.gd: Maruja, Eusebio, the stall of masks)
		return
	var s: Dictionary = steps[si] if phase == "play" and si >= 0 else {}
	if n.id=="edmundo" and not chat_only and firmas==null and recuerdos.tape.menu(n):
		return
	if chavisca:                                 # (the Modo Chavisca: only their talk; no errands, offers, sales, letters)
		if _event_word(n, chat_only):                # (an event's day: their word about it first, once; eventos.gd)
			return
		if n.id == "vip" and not chat_only and vip != null and int(unlocked.get("box", 0)) > 0:
			_vip_spar()                          # (but Fonsi's ring: every minigame is open here)
			return
		if n.id == "cuartos" and not chat_only and apuestas != null and apuestas.talk(n):      # (and El Cuartos's bets)
			return
		if not chat_only and vasile != null and vasile.talk(n):      # (and Vasile's brick of wine)
			return
		if edut != null and edut.talk(n):         # (and Eduț's talks in turn, the truth at 100 of trust: edut.gd)
			return
		if eco != null and eco.talk(n):
			return
		if xandro != null and xandro.talk(n):
			return
		if koke != null and koke.talk(n):
			return
		if marciano != null and marciano.talk(n):
			return
		if not chat_only and perchos != null and perchos.talk(n):      # (and Felipe's perchos: perchos.gd)
			return
		_chat(n, {})
		return
	if s.get("type", "") == "sign" and firmas != null:
		_ask_signature(n)
		return
	if not chat_only and palmos!=null and palmos.offer(n): return
	if not chat_only and n.id=="angelus" and phase in ["play","free"] and not coop and fiesta!=null and n==fiesta.angelus:
		var a = fiesta.pensador
		a.questions.menu(a.activity if a._arrived else "")
		return
	if n.id=="solteron" and not chat_only and phase in ["play","free"] and ultima!=null and ultima.offer(n):
		return
	if n.id=="viuda" and not chat_only and phase in ["play","free"] and tenis.viuda.offer(self):
		return
	if paseos.out(n) and not (marcas != null and n in marcas._list):      # (after the signatures: out for a walk, their shop shut: only their talk, no shop in the street)
		var own: String = n.lines_key
		if Loc.t(own) is String:
			n.lines_key = "paseo_cerrao" if paseos.keeper(n) else "generic"      # (no talk of their own: "tengo cerrao", or a neighbour's)
		elif Loc.t(own + "_calle") is Array:
			n.lines_key = own + "_calle"           # (a talk of their own for the street: the Sala Cavernas's three, Loc "<id>_calle")
		_chat(n, {})
		n.lines_key = own
		return
	if _step_flag=="porton" and n.id in ["loli","paca"]:
		say(n.shown_name(),Loc.t("gp_reminder" if n.id=="paca" else "gp_loli"),n.voice,null,n)
		return
	if s.get("type", "") == "talk" and named[s["npc"]] == n and (_step_flag == "" or _step_flag == "declined"):
		if _step_open(s):
			if s.id=="paca": n.tick_bark(6.0)   # Finish her street call before the conversation.
			var lines_key: String = s["lines"]
			if s["id"] == "alberto" and int(stats.get("firmas_fail", 0)) > 0:
				lines_key = "alberto_again"      # (not the whole speech again)
			var pitch = Loc.t(lines_key)
			if s.id == "maruja" and diario.has_issue("aceite"):
				# The clipping sets up her last line, «Yo archivo».
				pitch.insert(pitch.size() - 1, Loc.t("maruja_recorte"))
			if s["id"] == "alberto" and pitch is Array:
				pitch = firmas_plazo(pitch)
			if _step_flag == "declined":             # you said no before: no speech this time, only the question
				pitch = [Loc.t("offer_again").pick_random()]
				_step_flag = ""
			say(n.shown_name(), pitch, n.voice, _offer.bind(n, Loc.t(s["card"]), _accept.bind(_after_step_talk)) if _is_offer(s) else _after_step_talk)
		else:
			say(n.shown_name(), Loc.t("not_now"), n.voice)
		return
	if n.id == "vip" and _step_flag == "vip_retry":
		_vip_choice(true)
		return
	if n.id == "vip" and si > _idx("vip") and (phase == "play" or phase == "free"):
		if in_mission() or side != null:
			hud.toast(Loc.t("log_not_now"), 3.5)      # (and he gets on with his usual patter)
		else:
			_vip_spar()
			return
	if n.id == "alcalde" and not chat_only and (phase == "play" or phase == "free") and ajedrez.talk(n):      # (ajedrez) after the Recress, his chess
		return
	if _event_word(n, chat_only):                    # (an event's day: those with a script of their own say their word about it first, once; eventos.gd)
		return
	if n.id in ["alberto", "alcalde", "copista", "katakumba"] and not chat_only and (phase == "play" or phase == "free") and recress.talk(n):
		return
	if n.id == "repartidor":
		if sabotaje != null:
			sabotaje.spoken(n)
		return
	if n.id in CartasS.CLERKS and not chat_only and (phase == "play" or phase == "free") and cartas.talk(n):      # Correa's clerks: talk, send a letter, leave
		return
	if n.id == "dolores" and folk.trust("dolores") >= 100 and not stats.has("dolores_delanno") and (phase == "play" or phase == "free") and not (eventos != null and eventos.guest_at("dolores")):      # (not at an event: there, only what she says of it)
		stats["dolores_delanno"] = int(day_n)    # at a hundred of trust, once: where her surname came from (the user, 16 Nov 2026)
		say(n.shown_name(), Loc.t("dolores_delanno"), n.voice)
		return
	if eventos != null and not chat_only and (phase == "play" or phase == "free") and eventos.side_talk(n):      # (an event's errand handed over: Josefa's knickers from El Mercao', bragas.gd)
		return
	if n.id == "josefa" and not chat_only and (phase == "play" or phase == "free") and _josefa_job(n):
		return
	var eats: bool = negocio("restaurantes")     # (until Josefa has sent you to one, the restaurants are closed to you: they only chat)
	if n.id == "chiki" and not chat_only and (phase == "play" or phase == "free") and pintadas.talk(n):
		return
	if n.id == "luis" and eats and not chat_only and (phase == "play" or phase == "free") and sabotaje.talk(n):
		return
	if n.id in FOOD_SELLERS and eats and not chat_only and (phase == "play" or phase == "free"):
		_food_offer(n)
		return
	if eventos != null and (phase == "play" or phase == "free") and eventos.guest_talk(n, chat_only):      # (at an event, what they say there and nothing of their own street: eventos.gd)
		return
	if n.id == "feliciano" and feliciano != null:   # (his Thursday, how far off it is, or the convent's bell: feliciano.gd)
		feliciano.talk(n)
		return
	if marciano != null and (phase == "play" or phase == "free") and marciano.talk(n):
		return
	if tiendas_ropa != null and phase in ["play", "free"] and tiendas_ropa.talk(n):
		return
	if maxi != null and (phase == "play" or phase == "free") and maxi.talk(n):      # (maxi.gd: the MaxiPrecio's clerk)
		return
	if manuela != null and (phase == "play" or phase == "free") and manuela.talk(n):      # (manuela.gd: the Pisacastaña's clerk)
		return
	if fatima != null and (phase == "play" or phase == "free") and fatima.talk(n):        # (fatima.gd: the Óptica Corsa's optician)
		return
	if dron != null and (phase == "play" or phase == "free") and dron.talk(n):            # (dron.gd: El del dron gives the drone)
		return
	if dalia != null and (phase == "play" or phase == "free") and dalia.talk(n):          # (dalia.gd: the Óptica Calia's optician)
		return
	if kiko != null and (phase == "play" or phase == "free") and kiko.talk(n):            # (kiko.gd: Tatuajes Veneno's tattooist)
		return
	if eventos != null and (phase == "play" or phase == "free") and eventos.talk(n):      # (eventos.gd: somebody of an event, El Mercao's sellers)
		return
	if taquilla != null and (phase == "play" or phase == "free") and taquilla.talk(n):    # (taquilla.gd: the bus station's ticket seller)
		return
	if perchos != null and not chat_only and (phase == "play" or phase == "free") and perchos.talk(n):    # (perchos.gd: Felipe El Perchos, a game)
		return
	if koke != null and (phase == "play" or phase == "free") and koke.talk(n):      # (koke.gd: Koke el Kokas, by his taxis)
		return
	if xandro != null and (phase == "play" or phase == "free") and xandro.talk(n):  # (xandro.gd: street races at Talleres Xandro)
		return
	if eco != null and (phase == "play" or phase == "free") and eco.talk(n):        # (eco.gd: El Ecoletas, and the masks for the old)
		return
	if apuestas != null and (phase == "play" or phase == "free") and apuestas.talk(n):      # (apuestas.gd: El Cuartos and his bets)
		return
	if tenis != null and (phase == "play" or phase == "free") and tenis.talk(n,chat_only):            # (tenis.gd: the two on the tennis court)
		return
	if vasile != null and not chat_only and (phase == "play" or phase == "free") and vasile.talk(n):      # (vasile.gd: who he is, his brick of wine)
		return
	if edut != null and (phase == "play" or phase == "free") and edut.talk(n):     # (edut.gd: his talks in turn, the truth at 100 of trust)
		return
	if javi != null and (phase == "play" or phase == "free") and javi.talk(n,chat_only):      # (javi.gd: Javi himself, and Josefa telling you about him)
		return
	if trabajos != null and (phase == "play" or phase == "free") and trabajos.talk(n):      # (trabajos.gd: El de las faenas, Henry's orders, handing one over)
		return
	if n.id in ["paca", "edmundo"] and fondo_casa != null and (phase == "play" or phase == "free") and fondo_casa.talk(n):
		return
	if mostrador != null and not chat_only and (phase == "play" or phase == "free") and mostrador.talk(n):      # (mostrador.gd: a clerk asks what it will be)
		return
	if n.id in ["tomasa", "chino"] and tomasa != null and (phase == "play" or phase == "free") and tomasa.talk(n):
		return
	if n.id in ["pili", "pescadera"] and pili != null and (phase == "play" or phase == "free") and pili.talk(n):
		return
	_chat(n, s)

## On an event's day those with a script of their own, or who never go to it, say their word about it once, and then
## what they always say: the talk starts again when it is said (eventos.gd word_of). Not in the middle of a mission.
func _event_word(n, chat_only: bool) -> bool:
	if eventos == null or not (phase == "play" or phase == "free") or in_mission():
		return false
	var word: Array = eventos.word_of(n)
	if word.is_empty():
		return false
	say(n.shown_name(), word, n.voice, func(): talk_to(n, chat_only))
	return true

## what they say when there is nothing else to it: their own lines (a step's, a mission's after it) or the common stock
func _chat(n, s: Dictionary) -> void:
	var who: String = generic_name(n)
	var key: String = n.lines_key
	match n.id:
		"paca": key = "paca_coop" if s.get("id", "") in ["loli", "load"] else ("paca_kiosk" if s.get("type", "") == "deliver" else "paca_idle")
		"angelus":
			if fiesta!=null and fiesta.pensador!=null: key = fiesta.pensador.chat_key(key)
		"solteron","divorciado","viuda": key = tenis.chat_key(n)
		"edmundo": key = fondo_casa.monedero.street_key()
		"loli": key = "loli_busy" if s.get("type", "") == "deliver" else paseos.loli.chat_key(self,n)
		"eusebio": key = "eusebio_wait" if (si <= _idx("deliver") and phase == "play") or chavisca else "eusebio_done"
		"josefa": key = "josefa_no_more" if stats.has("menu_done") else "josefa_idle"
		"henry": key = "henry_idle"
		"luis": key = "luis_idle"
		"alberto": key = "alberto_after" if _protest_over and not chavisca else "alberto_idle"
		"chiki": key = "chiki_after" if _protest_over and not chavisca else "chiki_idle"
		"vip": key = "vip_idle"
		"multiusos":                                   # his errands, his strike, what he saw at night (multiusos.gd)
			var own: Array = multiusos.talk() if multiusos != null else []
			if not own.is_empty():
				say(who, Loc.speaker(own, false), n.voice)
				return
	if key == "generic" and n.voice == "kid":
		key = "generic_kid"
	if n.has_meta("protest"):
		key = "protest_" + String(n.get_meta("protest"))
	var said = Loc.t(key)
	if key == "luis_idle" and said is Array and not said.is_empty() and said[0] is String:
		# Each joke is one conversation. Use the same rotation as other neighbours.
		said = said.map(func(line): return [line])
	var at_event: Array = eventos.line_of(n) if eventos != null and not n.has_meta("protest") else []
	if at_event.is_empty() and key=="generic" and recuerdos!=null and recuerdos.chatter<=2 and recuerdos.near_lights(n.p) and not n.is_minor():
		at_event = [[recuerdos.next_joke()]]
	if not at_event.is_empty():                        # (standing at an event: their word about it, every other talk; eventos.gd)
		said = at_event
		key = "evento"
	elif n.id in ["paca","angelus","venancio"] and stats.has("sencillo_fin") and not stats.has("sencillo_"+n.id) and not n.has_meta("protest"):
		stats["sencillo_"+n.id] = true
		said = chismes.said("sencillo",n)
	elif folk.amistad.chat(n):
		return
	elif n.id=="angelus" and (key in ["angelus","angelus_calle"] or key.begins_with("angelus_charla_")) and fiesta!=null and fiesta.pensador!=null:
		said = fiesta.pensador.next_line(key,said)
	elif n.id=="juani" and key in ["juani","juani_despues"] and juani!=null:
		said = juani.presagios.chat(key,juani.venue)
	elif n.id=="venancio" and key=="venancio" and venancio!=null:
		said = venancio.chat(said)
	elif n.id=="tiburcia" and key=="tiburcia" and tiburcia!=null:
		said = tiburcia.conversations(said)
	elif key == "loli_indicio":
		stats["loli_albaran"] = true
	elif key == "loli_turno":
		said = [Loc.t("loli_idle")] + said
	if key == "generic":
		var v: String = String(n.voice)
		var sex_key := "generic_f" if v.ends_with("_f") else "generic_m"
		if n.age_group=="young":
			said = Loc.t("generic_young")+Loc.t("generic_teen" if n.is_minor() else "generic_young_adult")
		elif v.begins_with("old"):
			var old_sex_key := "generic_old_f" if v.ends_with("_f") else "generic_old_m"
			said = Loc.t("generic_old") + Loc.t(old_sex_key) + said + Loc.t(sex_key)
		else:
			said = Loc.t(sex_key) + said
	var plain = said
	if key == "generic" and eventos != null:
		said = eventos.gossip(said, n)                 # (an event that is on or coming: eventos.gd)
	if key == "generic" or key == "generic_kid":
		said = chismes.talk(said, n)                   # (what they say about the missions you have finished: chismes.gd)
		if key == "generic" and n.id == "" and said == plain and randf() < 0.2:
			var tip: String = regalos.hint()
			if tip != "": said = [tip]
		if said == plain and _mote_talk(n):            # (nothing else to tell: a nickname's story, or its owner snapping back; motes.gd)
			return
	if said is String:                                 # (one loose line, as an event's word can be: one dialogue of one line)
		said = [said]
	if (said as Array).is_empty():
		return
	var data = Loc.speaker(said, n.voice.ends_with("_f"))      # men talk about their wives, women about their husbands
	if data[0] is Array:      # several dialogues: cycle through them, skipping lines heard recently
		if (key == "generic" or key == "generic_kid") and data.size() > 1:
			for _skip in range(data.size()):
				if not _recent_generic.has(String(data[n.line_i % data.size()][0])):
					break
				n.line_i += 1
		var chosen: Array = data[n.line_i % data.size()]
		n.line_i += 1
		if key == "generic" or key == "generic_kid":
			_recent_generic.append(String(chosen[0]))
			if _recent_generic.size() > 20:
				_recent_generic.pop_front()
		data = chosen
	say(who, data, n.voice, null, n)

## Motes con historia (motes.gd; the user, 12 Dec 2026): one with a nickname of those snaps back at it now and then; a
## neighbour with one of them close by tells you where it comes from (a child, a child's), and the Agenda keeps it.
## `force`: "snap" or "tell" (the self-test). Says it and returns true, or false for the common talk.
func _mote_talk(n, force := "") -> bool:
	if n.id != "" or not String(n.display_name).is_valid_int():
		return false
	generic_name(n)                                    # (their name dealt, if it was not yet)
	var mine: Array = MotesS.story(name_voice(n), n.name_i)
	if not mine.is_empty() and (force == "snap" or (force == "" and randf() < MotesS.SNAP)):
		say(generic_name(n), Loc.speaker(mine[1], n.voice.ends_with("_f")), n.voice, null, n)
		return true
	if force == "snap" or (force == "" and randf() >= MotesS.TELL):
		return false
	var kid: bool = n.voice == "kid"
	var heard: Dictionary = stats.get("motes", {})
	var best = null
	var best_d := MotesS.NEAR
	var best_new := false
	for o in npcs:
		if o == n or not is_instance_valid(o) or o.id != "" or o.away or o.name_i < 0 or not String(o.display_name).is_valid_int() or (o.voice == "kid") != kid:
			continue
		var d: float = o.p.distance_to(n.p)
		var ov := name_voice(o)
		if d > MotesS.NEAR or MotesS.story(ov, o.name_i).is_empty():
			continue
		var fresh: bool = not heard.has(MotesS.id(ov, o.name_i))
		if best == null or (fresh and not best_new) or (fresh == best_new and d < best_d):
			best = o
			best_d = d
			best_new = fresh
	if best == null or (not best_new and force == "" and randf() >= MotesS.RETELL):
		return false
	var bv := name_voice(best)
	say(generic_name(n), Loc.speaker(MotesS.story(bv, best.name_i)[0], n.voice.ends_with("_f")), n.voice, null, n)
	if best_new:
		heard[MotesS.id(bv, best.name_i)] = true
		stats["motes"] = heard
		hud.toast(Loc.t("t_mote") % generic_name(best), 5.0)
	return true

# ---------------- Puntos Cívicos, and the businesses you get to know ----------------
## Has Alberto told you about Puntos Cívicos yet? (Until he has, none are counted and none are shown.)
func pc_on() -> bool:
	return stats.has("pc_on")

## Puntos Cívicos earned: 5 for a main mission, 3 for a side one (`errand`), 1 for a minigame. A side mission done
## before Alberto's explanation is not lost: it is kept on account and paid when he gives it.
func add_pc(n: int, errand := false) -> void:
	if n <= 0:
		return
	if not pc_on():
		if errand:
			stats["pc_owed"] = int(stats.get("pc_owed", 0)) + n
		return
	pc += n
	_refresh_counts()

## Do you know this kind of business yet? Until you do it is closed to you: nothing to buy there, no errands from it.
##   informatica    after the main mission of Josefa's phone (so far: V.I.P.)
##   restaurantes   after Josefa's first errand (La Cocina de Henry and the four kebab houses)
func negocio(id: String) -> bool:
	match id:
		"informatica":
			return phase == "free" or si > _idx("josefa_back")
		"restaurantes":
			return stats.has("menu_done")
	return false

func _negocio_new(id: String) -> void:
	hud.toast(Loc.t("t_negocio") % Loc.t(Missions.BUSINESSES[id]), 6.0)
	Sfx.jingle([659, 784, 1047, 1319], 0.1)

## Josefa's own line of errands (she knows every business in the town). The first: fetch her the day's menu from La
## Cocina de Henry -- for now, a roast ham to carry back to her. True if she had something to say about it.
func _josefa_job(n) -> bool:
	if stats.has("menu_done") or not negocio("informatica") or side != null or in_mission() or comida.faint != null:
		return false
	var pitch = [Loc.t("offer_again").pick_random()] if _josefa_no else Loc.t("josefa_menu")
	stats["menu_seen"] = true
	say(n.shown_name(), pitch, n.voice, func():
		_offer(n, Loc.t("josefa_menu_title"), _menu_start, false, "step", func(): _josefa_no = true))
	return true

func _menu_start() -> void:
	_josefa_no = false
	side = {"id": "menu", "who": "josefa", "stage": "fetch", "t": 0.0}
	hud.show_card(Loc.t("josefa_menu_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	if pickups != null and named.has("josefa"):
		var jp: Vector2 = named["josefa"].p
		var dir: Vector2 = (player.p - jp).normalized() if player.p.distance_to(jp) > 0.2 else Vector2(0, 1)
		var bat: Dictionary = pickups.spawn("bate", jp + dir * 1.4, {"tag": "bate", "on_take": _bat_taken})      # (yours to swing from now on: has_bat)
		if not stats.has("bate"):                # first the bat off the ground, then to Henry's (the user, 29 Nov 2026)
			side["stage"] = "bat"
			side["bat_p"] = bat.get("p", jp)
	_side_show()

## Henry's bat picked up off the ground by Josefa: yours to swing, and the errand goes on to Henry's
func _bat_taken() -> void:
	stats["bate"] = true
	if side != null and side["id"] == "menu" and side["stage"] == "bat":
		side["stage"] = "fetch"
		side.erase("bat_p")
		_side_show()

# ---------------- the old bridge: yours for ten Puntos Cívicos ----------------
func _can_unlock() -> bool:
	return phase == "play" and si >= 0 and steps[si]["type"] == "unlock" and in_car == null and dlg == null and bridge.closed() and player.p.distance_to(bridge.p) < bridge.half + 3.5

func _unlock_bridge(quiet := false) -> void:
	var cost: int = int(steps[si].get("cost", 10))
	if pc < cost:
		hud.toast_warning(Loc.t("t_puente_short") % [cost, pc], 4.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	pc -= cost
	stats["puente"] = true
	stats["puente_h"] = llamadas.now()
	_refresh_counts()
	bridge.close_off(false)
	if quiet:                                    # (its opening says the rest, and ends the step: inauguracion.gd)
		return
	Sfx.noise(0.5, -12.0)
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.1)
	shake = 0.25
	hud.toast(Loc.t("t_puente_open"), 6.0)
	_complete_step()

## How fast you go on foot for how far the stick is pushed (0..1), on a pad or on a phone's stick: a stroll at the
## start of it, a brisk walk further out, and a run only with it pushed all the way (it ran at the slightest push:
## the user, 14 November 2026).
const RUN_TILT := 0.93
## A foot coming down at a run on bare earth kicks up a little dust (chara.gd, the run; the user, 30 Nov 2026). Not on
## a road, a pavement, a floor of a place or indoors. Two puffs that take turns, one for each foot.
var _dust: Array = []
var dust_puffs := 0                     # (how many have gone up: the self-test)
func on_earth(q: Vector2) -> bool:
	if indoors or absf(MapData.foot(q) - MapData.height(q)) > 0.03:
		return false
	return MapData.road_edge_dist(q) > 2.6 and MapData.sunk(q) <= 0.0

func _dust_make() -> void:
	if not _dust.is_empty():
		return
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	mesh.material = m
	for k in range(4):                           # (two for the feet at a run, two for somebody landing: bigger)
		var e := CPUParticles3D.new()
		e.mesh = mesh
		e.amount = 6 if k < 2 else 12
		e.lifetime = 0.7
		e.one_shot = true
		e.explosiveness = 0.9
		e.local_coords = false
		e.direction = Vector3(0, 1, 0)
		e.spread = 70.0
		e.gravity = Vector3(0, 0.4, 0)
		e.initial_velocity_min = 0.5
		e.initial_velocity_max = 1.1 if k < 2 else 1.9
		e.scale_amount_min = 0.12
		e.scale_amount_max = 0.22 if k < 2 else 0.42
		var swell := Curve.new()
		swell.add_point(Vector2(0.0, 0.4))
		swell.add_point(Vector2(1.0, 1.0))
		e.scale_amount_curve = swell
		var fade := Gradient.new()
		fade.set_color(0, Color(0.74, 0.56, 0.38, 0.55))
		fade.set_color(1, Color(0.74, 0.56, 0.38, 0.0))
		e.color_ramp = fade
		e.emitting = false
		add_child(e)
		Parts.still(e)
		_dust.append(e)

## Somebody knocked over hitting the ground, on bare earth: a puff of dust (my idea 2, the user's yes, 30 Nov 2026).
## Only near enough to be seen.
var land_puffs := 0                     # (how many have gone up: the self-test)
func land_dust(q: Vector2, hard := true) -> void:
	if q.distance_squared_to(MapData.sunk_eye) > 70.0 * 70.0 or not on_earth(q):
		return
	_dust_make()
	var e: CPUParticles3D = _dust[2 + land_puffs % 2]
	e.amount = 12 if hard else 7
	Parts.still(e)
	e.global_position = Vector3(q.x, MapData.foot(q) + 0.05, q.y)
	e.restart()
	land_puffs += 1

func _run_dust(foot: int) -> void:
	if not on_earth(player.p):
		return
	_dust_make()
	var e: CPUParticles3D = _dust[0 if foot < 0 else 1]
	var side := Vector2(cos(player.h), -sin(player.h)) * 0.12 * float(foot)
	var at: Vector2 = player.p + Vector2(sin(player.h), cos(player.h)) * 0.25 + side
	e.global_position = Vector3(at.x, MapData.foot(at) + 0.05, at.y)
	e.restart()
	dust_puffs += 1

func stick_speed(tilt: float) -> float:
	if tilt >= RUN_TILT:
		return 9.0
	return lerpf(1.1, 3.8, clampf((tilt - 0.12) / (RUN_TILT - 0.17), 0.0, 1.0))

## Are you at the place a mission wants you at? Only once you have been inside its circle for `dwell` seconds on end.
func _stayed(inside: bool, dt: float) -> bool:
	if not inside:
		_inside_t = 0.0
		return false
	_inside_t += dt
	if _inside_t < dwell:
		return false
	_inside_t = 0.0
	return true

# ---------------- food ----------------
## Who sells you something to eat when you talk to them (for now; the price is comida.gd's PRICE, a provisional one)
const FOOD_SELLERS := ["luis", "henry"]
const MENU_PAY := 20            # what a roast ham delivered is worth, Josefa's menu or anybody's on a Thursday

func meal_choice(n, back: String) -> Array:
	var can: bool = money >= ComidaS.PRICE
	var buy: String = Loc.t("food_buy_" + n.id) % ComidaS.PRICE if can else Loc.t("food_buy_no_" + n.id) % [ComidaS.PRICE, money]
	return [buy, _food_buy.bind(n, back) if can else Callable()]

func _food_offer(n) -> void:
	var back := phase
	var options: Array = [meal_choice(n,back)]
	if n.id == "luis" and not sabotaje.done() and not sabotaje.active() and side == null and not in_mission() and paseos.on_duty("luis"):      # (his errand, if you have not done it, with the kebab open)
		options.append([Loc.t("food_job"), func():
			phase = back
			sabotaje.talk(n, true)])
	if n.id == "henry" and trabajos != null and trabajos.henry_can():      # (any day but Thursday: an order to take to somebody, trabajos.gd)
		options.append([Loc.t("food_pedido"), func():
			phase = back
			trabajos.henry_offer(n)])
	options.append([Loc.t("food_talk"), _food_chat.bind(n, back)])
	ask(n, n.shown_name(), Loc.t("ask_food_" + n.id) if Loc.TX.has("ask_food_" + n.id) else Loc.t("food_q_" + n.id), options)

func _food_buy(n, back: String) -> void:
	phase = back
	money -= ComidaS.PRICE
	_refresh_counts()
	Sfx.jingle([784, 659], 0.09)
	say(n.shown_name(), Loc.t("food_sold_" + n.id).pick_random(), n.voice, comida.eat.bind(n.id))

func _food_chat(n, back: String) -> void:
	phase = back
	talk_to(n, true)

## where you come to after fainting: at the door of the health centre (salud.gd) -- or, in a town without one, in
## front of your own house, as it was until the centre was built
func faint_spot() -> Vector2:
	var centre = world.get("salud")
	if centre != null and centre.get("door") != null and (centre.door as Vector2) != Vector2.ZERO:
		return centre.door
	return home_spot

## the faint is over: you come to at the health centre, where they have brought you
func faint_wake(told := "") -> void:
	if inside_of is RestaurantRoom or (tiburcia!=null and inside_of==tiburcia.hall):
		stand_up()
		inside_of.prepare_visit(false)
		inside_of = null
	_drop_car()
	indoors = false
	var at: Vector2 = faint_spot()
	var out: Vector2 = (MapData.nearest_road(at)["p"] as Vector2) - at       # (facing the street, your back to the door)
	player.p = at
	player.h = atan2(out.x, out.y) if out.length() > 0.5 else atan2(_start["u"].x, _start["u"].y)
	player.sync()
	player.reset_physics_interpolation()
	cam_yaw = player.h
	cam_pos = Vector3(player.p.x - sin(cam_yaw) * 5.0, MapData.height(player.p) + 3.0, player.p.y - cos(cam_yaw) * 5.0)
	cam_look = MapData.at(player.p, 1.6)
	if told == "":                               # (the faint's own word; the helicopter's says its own: rescate.gd)
		hud.toast(Loc.t("t_faint_wake" if at == home_spot else "t_faint_salud"), 6.0)
		Sfx.jingle([392, 523, 659], 0.14)
	elif told != "-":
		hud.toast(told, 6.0)

# ================= cars =================
func _show_bottles() -> void:
	if hud.timer_slot.visible and hud.timer_slot.mode == HudS.Indicator.Kind.OIL:
		hud.timer_slot.countdown(maxi(0, int(timer)), timer < 20.0, HudS.Indicator.Kind.OIL, bottles)
	for c in cars:
		c.show_bottles(bottles if c == in_car else 0)

func _refresh_counts() -> void:
	if inventario != null and inventario.open:
		inventario.queue_redraw()
	hud.counts.text = "%d €      %s  %d      %s  %d      %s  %d/%d" % [money, Loc.t("saffron"), saffron, Loc.t("bumped"), bumped,
		Loc.t("pintadas"), props.tags_owned(look_sel[11]), props.tags.size()]
	hud.set_counts(money, -1 if chavisca else saffron, pc if pc_on() else -1, props.tags_owned(look_sel[11]) if pintadas != null and pintadas.unlocked() else -1, props.tags.size())

## The police's cars do not break down while they chase you (car.gd SPECS hp 9999), but one of theirs that you drive does,
## like any other (the user, 30 Nov 2026: "que el coche de los tricornios/pitufos se estropee igual si lo conduce el
## jugador"): its own spec, with the hp of a car of its size. And no garage will touch it (_can_garage).
const COP_DRIVEN_HP := {"tricornio": 150.0, "pitufo": 100.0}

static func cop_car(c) -> bool:
	return c != null and COP_DRIVEN_HP.has(c.kind)

func _trace_first_car_frames() -> void:
	_graphics_mark("car_seated")
	for i in 3:
		await get_tree().process_frame
		_graphics_mark("car_frame_%d" % (i + 1))

func _enter_car(c) -> void:
	if c==paca_car and porton.parked: porton.unpark()
	recadera.dismount(false)
	var trace_first := _gfx_stats and _first_car_pending
	if trace_first:
		_first_car_pending = false
		_graphics_mark("car_start")
	stand_up()
	if player != null:
		player.knock_clear()
	_reset_car_idle()
	if cop_car(c) and float(c.spec["hp"]) > float(COP_DRIVEN_HP[c.kind]):
		var was: float = clampf(c.hp / float(c.spec["hp"]), 0.0, 1.0)
		c.spec = (c.spec as Dictionary).duplicate()
		c.spec["hp"] = COP_DRIVEN_HP[c.kind]
		c.hp = float(c.spec["hp"]) * was
	in_car = c
	c.doze(false)
	c.set_soap(true)                             # (it slides off walls it only grazes: car.gd _soap)
	if traffic != null:
		traffic.brofost.entered(c)
		traffic.primo.entered(c)
		traffic.gaseosas.entered(c)
	if cuartel_coche != null:
		cuartel_coche.entered(c)                     # (the Tricornios' own, from their door: stealing it, as in _steal)
	if fiambre != null:
		fiambre.entered(c)                       # (a hearse from its spot: fiambre.gd)
	c.seat(Creator.look(look_sel))               # you, at the wheel
	if player.physique!="":
		c.seat(player.look)
	c.set_driver_head_visible(car_cam != 1)
	c.set_rosary(true)                           # silver rosary hanging from the Z15 mirror while you ride
	_fp_yaw = 0.0
	_fp_pitch = 0.0
	_cine_ready = false
	_cine_t = 0.0
	_cine_blocked_t = 0.0
	cam.near = 0.05 if car_cam == 1 else 0.3
	if phase == "play" and si < steps.size() and steps[si].has("passenger"):
		var with_you = named[steps[si]["passenger"]]
		if with_you.visible and with_you.p.distance_to(c.p) < 14.0:       # ...and whoever you are taking, beside you
			with_you.away = true
			with_you.visible = false
			c.seat(with_you.look, 1)
	player.visible = false
	player.collision_layer = 0
	player.collision_mask = 0
	hud.speed_slot.visible = true
	hud.car_name.text = c.spec["name"]
	_autopilot_off("")
	hud.gauge.setup(c.spec, c.kind)
	Sfx.beep(180.0, 0.08)
	_show_bottles()
	_vehicle_context_changed()
	_first_drive(c)
	if coop and coop_mgr != null:
		coop_mgr._send_state_now()
	if trace_first:
		_trace_first_car_frames()

## The first time you drive each make, a line about it (the user, 25 Nov 2026). Stats "conducidos": the makes driven.
func _first_drive(c) -> void:
	var kind: String = "z15" if c.kind == "kokas" else String(c.kind)
	var done: Array = stats.get("conducidos", [])
	if done.has(kind) or not Loc.TX.has("car_first_" + kind):
		return
	done.append(kind)
	stats["conducidos"] = done
	hud.toast(Loc.t("car_first_" + kind), 3.4)

func _vehicle_context_changed() -> void:
	_find_interaction()
	hud.set_prompt("")
	if Touch.on:
		Touch._context_tick()

func _exit_car() -> void:
	var c = in_car
	if c == null or mending != null:
		return
	if c.vel.length() > 3.0:
		hud.toast_warning(Loc.t("t_stopfirst"), 1.6)
		return
	# Only a successful exit changes the driver, passengers and controls.
	_reset_car_idle()
	_stop_air_cine(true)
	_nitro_latch = false
	_autopilot_off("")
	c.set_driver_head_visible(true)
	c.set_rosary(false)
	cam.near = 0.3
	cam.fov = float(Settings.data["fov"])
	c.seat({})
	if coop and coop_local != null and coop_local.active:
		coop_local.exit_passengers_of(c)
	if not c.riders[1].is_empty() and not (coop and coop_mgr != null and coop_mgr.car_has_remote_passenger(c)):               # whoever came with you gets out too, on the other side
		c.seat({}, 1)
		if phase == "play" and si < steps.size() and steps[si].has("passenger"):
			var with_you = named[steps[si]["passenger"]]
			with_you.away = false
			with_you.visible = true
			with_you.p = c.p - Vector2(cos(c.h), -sin(c.h)) * 1.7
			with_you.home = with_you.p
			with_you.sync()
	at_garage = false
	player.p = _free_side(c)
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	player.h = c.h
	player.visible = true
	in_car = null
	c.park()
	c.set_soap(false)
	hud.speed_slot.visible = false
	_show_bottles()
	_vehicle_context_changed()
	Sfx.beep(140.0, 0.08)
	if coop and coop_mgr != null:
		coop_mgr._send_state_now()

func _crash(c, impact: float) -> void:
	if sencillo!=null and sencillo.active(): sencillo.crash(c,impact)
	shake = minf(1.0, impact / 14.0)
	Sfx.noise(0.25 + impact / 60.0, -14.0 + minf(8.0, impact * 0.5))
	if c == in_car and impact >= 3.5:
		Touch.unlock_gas()
	if c == in_car:
		_damage(c, (impact - 3.0) * 2.4)
	if c == in_car and phase == "play" and steps[si]["type"] == "deliver" and impact > 7.0:
		bottles -= mini(bottles, 2 if impact > 15.0 else 1)
		_show_bottles()
		Sfx.beep(1400.0, 0.2, 1, -10.0, -900.0)
		if bottles > 0:
			hud.toast(Loc.t("t_bottle").pick_random() % bottles)
		else:
			_fail("oil")
	if cierre != null: cierre.crashed(c, impact)      # (the bottles of the errand of the close: cierre_recao.gd)

func _damage(c, amount: float) -> void:
	var was_ok: bool = not c.broken()
	c.damage(amount)
	if was_ok and c.broken():
		hud.toast_warning(Loc.t("t_broken"), 4.0)
		Sfx.beep(160.0, 0.7, 3, -8.0, -100.0)

## caught by Los Pitufos: a tenth of your money gone (50 at least, 1000 at most, never more than you have), back to the last
## control point (half under 200 and a flat 100 above until the economy's review, the user, 8 Dec 2026, «Vale a todo»)
static func fine_for(m: int) -> int:
	return mini(maxi(m, 0), clampi(roundi(m * 0.1), 50, 1000))

func busted() -> void:
	if sencillo!=null and sencillo.active(): sencillo.abort()
	_stop_air_cine(true)
	var lost := fine_for(money)
	money -= lost
	_refresh_counts()
	var was_elite: bool = police.elite
	police.reset()
	Sfx.noise(0.4, -8.0)
	Sfx.beep(200.0, 0.6, 3, -10.0, -120.0)
	var told: String = Loc.t("t_busted") % [Loc.t("who_tricornios") if was_elite else Loc.t("who_pitufos"), lost]
	if escenas != null and escenas.on:           # (caught again while a scene plays, the arrest's own among them: the money, no second scene)
		hud.toast(told, 5.0)
		return
	hud.fade.modulate.a = 1.0
	if not (phase == "play" and steps[si]["type"] == "deliver") and world != null and world.get("cuartel") != null \
			and is_instance_valid(world.cuartel) and escenas != null and not indoors:
		_arrest_scene(told)
		return
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.4)
	hud.toast(told, 5.0)
	if phase == "play" and steps[si]["type"] == "deliver":
		retries += 1
		_retry()
	else:
		var c = viaje.own_car() if viaje != null and viaje.visiting() else paca_car      # (on a visit: the car you came in, viaje.gd)
		c.repair()
		if in_car != null and in_car != c:
			in_car.set_rosary(false)
			in_car.park()
			in_car = null
		c.place(checkpoint["p"], atan2(checkpoint["u"].x, checkpoint["u"].y))
		_enter_car(c)
		cam_yaw = c.h

## Caught, out of a delivery (the user, 28 Nov 2026: "cuando te detenga la policía fundido a negro y mejor reaparecer en
## la puerta del cuartel de los tricornios, con una pequeña cinemática de tu personaje saliendo y el tricornio mirándote
## y girando la cabeza en negación con desaprobación"). On black: out of whatever you were driving, Tía Paca's car
## parked before the barracks (as if they had brought it round), a Tricornio at the head of its steps. Then you come
## out of its glass doors and down the steps while he watches you go and shakes his head; black again, and you are on
## the pavement before it with your hands back. A delivery's catch still sends you back to its control point (_retry).
const CUARTEL_FLOOR := 0.77           # its ground floor over the avenue: the landing at the head of its steps (cuartel.gd FLOOR)
const ARREST_PATH := [[17.0, -1.3, "top"], [15.3, 0.6, "top"], [15.3, 1.3, "top"], [15.3, 2.5, 0.154], [15.3, 2.9, null], [15.3, 5.6, null]]
func _arrest_scene(told: String) -> void:
	comunidad.add("com_arrests")
	var q = world.cuartel
	escenas.hold()
	if in_car != null:
		in_car.set_speed(Vector2.ZERO)
		var was = in_car
		_exit_car()
		if in_car != null:                       # (it would not let you out: out you come all the same)
			in_car = null
			was.park()
		was.set_rosary(false)
	var c = paca_car
	c.repair()
	var spot = _arrest_bay(q)
	if spot != null:
		c.place(spot[0], spot[1])
		c.park()
	var top: float = float(q.level) + CUARTEL_FLOOR
	var pts: Array = []
	for a in ARREST_PATH:
		pts.append([q.spot(a[0], a[1]), top if a[2] is String else (float(q.level) + float(a[2]) if a[2] != null else null)])
	player.p = pts[0][0]
	var out_v: Vector2 = q.spot(15.3, 5.0) - q.spot(15.3, 0.0)
	out_v = out_v.normalized()
	player.h = atan2(out_v.x, out_v.y)
	player.sync()
	player.global_position.y = top
	var guard_at: Vector2 = q.spot(14.5, 0.55)
	var watch: Vector2 = q.spot(15.3, 3.4) - guard_at
	var guard = escenas.extra(officer_look("tricornio"), "adult_m", guard_at, atan2(watch.x, watch.y))
	escenas.pin_y(guard, top)
	pts.pop_front()
	var gy: float = MapData.foot(q.spot(15.3, 6.0))
	var at3 := func(x: float, z: float, y: float) -> Vector3:
		var m: Vector2 = q.spot(x, z)
		return Vector3(m.x, y, m.y)
	var shots: Array = [
		[at3.call(15.6, 11.5, gy + 1.7), at3.call(15.4, 9.5, gy + 1.6), at3.call(16.4, -0.5, top + 1.1), at3.call(15.4, 1.6, top + 0.8), 3.6],
		[at3.call(12.9, 3.6, gy + 1.5), at3.call(13.3, 3.1, gy + 1.6), at3.call(14.5, 0.55, top + 1.45), at3.call(14.5, 0.55, top + 1.5), 2.6],
		[at3.call(15.2, 13.5, gy + 2.2), at3.call(15.2, 12.0, gy + 2.0), at3.call(15.0, 2.0, gy + 1.2), at3.call(15.2, 3.4, gy + 1.0), 2.2],
	]
	escenas.fade(0.0, 0.7)
	escenas.walk_you(pts)
	escenas.play(shots, func():
		escenas.fade(1.0, 0.5, func():
			escenas.end()
			player.p = pts[pts.size() - 1][0]
			player.sync()
			cam_yaw = player.h
			escenas.fade(0.0, 0.8)
			hud.toast(told, 5.0)
			_show_step()))
	# A skipped or accelerated scene can free its extras before the timer fires.
	var guard_ref: WeakRef = weakref(guard)
	get_tree().create_timer(3.4).timeout.connect(func():
		var officer = guard_ref.get_ref()
		if escenas.on and officer != null and not officer.is_queued_for_deletion():
			escenas.shake(officer, 2.0))

## where her car is left before the barracks: a free parking bay before it, or the street's kerb nearest its steps
func _arrest_bay(q):
	for b in q.bays:
		var at: Vector2 = b["at"]
		if not cars.any(func(o): return o != paca_car and is_instance_valid(o) and o.p.distance_to(at) < 3.0):
			var to: Vector2 = b["to"]
			return [at, atan2(to.x, to.y)]
	var r: Dictionary = MapData.nearest_road(q.spot(15.3, 9.0))
	var u: Vector2 = r["u"]
	var side: float = maxf(0.0, float(r["seg"].hw) - 1.25)
	var near: Vector2 = r["p"] + _perp(u) * side * (1.0 if (q.door - r["p"]).dot(_perp(u)) >= 0.0 else -1.0)
	return [near, atan2(u.x, u.y)]

## a free spot beside the car (left if possible) for someone to step out onto
func _free_side(c) -> Vector2:
	var space := get_world_3d().direct_space_state
	for side in [1.0, -1.0]:
		var q: Vector2 = c.p + Vector2(cos(c.h), -sin(c.h)) * 1.7 * side
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(c.p, 1.0), MapData.at(q, 1.0), 1 | 8)
		ray.exclude = [c.get_rid()]
		if space.intersect_ray(ray).is_empty():
			return q
	return c.p - Vector2(sin(c.h), cos(c.h)) * (c.off + 1.6)      # boxed in on both sides: get out behind

# ---------------- the Edison's autopilot ----------------
func _has_autopilot(c) -> bool:
	return c != null and c.spec.get("sound", "") == "electric"

## the same key as the nitro on other cars: on, and off again
func _toggle_autopilot() -> void:
	if autopilot != null:
		_autopilot_off("t_auto_off")
		return
	if police.chasing:
		hud.toast_warning(Loc.t("t_auto_chase"), 3.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	var e: Dictionary = traffic.adopt(in_car, target)
	if e.is_empty():
		hud.toast_warning(Loc.t("t_auto_lost"), 3.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	autopilot = e
	_auto_t = 0.0
	Sfx.jingle([784, 988, 1175], 0.07)
	hud.toast(Loc.t("t_auto_on") if target != null else Loc.t("t_auto_stroll"), 3.5)

func _autopilot_off(why: String) -> void:
	if autopilot == null:
		return
	traffic.release(autopilot)
	autopilot = null
	if why != "":
		Sfx.jingle([988, 784], 0.07)
		hud.toast(Loc.t(why), 3.0, false, &"warning" if why in ["t_auto_chase", "t_auto_stuck"] else &"info")

## (12 s until 26 Dec 2026: it gave up half way through turning round in a narrow street, behind a stopped scooter)
const AUTO_PATIENCE := 25.0

## hands on anything and it lets go; at the door of where you were going, it stops and says so
func _autopilot_tick(dt: float, hands: bool) -> void:
	if autopilot == null:
		return
	var c = autopilot["car"]
	if in_car != c or not traffic.list.has(autopilot):
		_autopilot_off("")
	elif hands:
		_autopilot_off("t_auto_off")
	elif police.chasing:
		_autopilot_off("t_auto_chase")
	elif c.flipped() or float(autopilot.get("idle", 0.0)) > AUTO_PATIENCE or int(autopilot["tries"]) >= 5:
		_autopilot_off("t_auto_stuck")
	elif target != null and (target as Vector2).distance_to(c.p) < 13.0:
		_autopilot_off("t_auto_here")
		c.set_speed(c.vel * 0.3)
	elif target != null:
		_auto_t -= dt
		if _auto_t <= 0.0 and (autopilot.get("route", []) as Array).size() < 2:      # keep it pointed at wherever the errand is now
			_auto_t = 2.0
			autopilot["route"] = traffic.route_nodes(MapData.nodes[autopilot["b"]], target, true).slice(1)

## the station has gone on to its next tune: say what it is, if you are in the car listening
func _song_changed(st: Dictionary) -> void:
	if in_car != null and not police.chasing and (phase == "play" or phase == "free"):
		hud.radio_card(st)
		var note: String = eventos.radio_note() if eventos != null else ""      # (an event today or tomorrow: once a day, eventos.gd)
		if note != "":
			hud.toast(note, 6.0)

## The horn. At a garage it is how you say "mend it": you have seen the price, and it is only charged now.
func honk() -> void:
	if in_car == null or _horn_cool > 0.0:
		return
	_horn_cool = 0.06                            # (press it again and it starts again: sfx.gd horn cuts the last one short)
	if coop and coop_mgr != null:
		coop_mgr.send_horn(in_car)
	var deep: bool = in_car.spec.get("tractor", false) or in_car.kind == "grua"
	if in_car==garaje_casa.live and garaje_casa.live_id=="fiambre":
		fiambre.march()
	elif not Sfx.horn(in_car.kind):                # (each make its own recorded horn; the old beeps only if there is none)
		Sfx.beep(300.0 if deep else 415.0, 0.34, 0, -11.0)
		Sfx.beep(240.0 if deep else 330.0, 0.34, 0, -11.0)
	for n in npcs:                               # whoever is in front of the bonnet jumps
		if n.visible and not n.away and n.state == "idle" and not n.is_barking() and n.voice != "goat":
			var to: Vector2 = n.p - in_car.p
			if to.length() < 9.0 and to.normalized().dot(Vector2(sin(in_car.h), cos(in_car.h))) > 0.6:
				n.bark(Loc.t(Loc.street_voice(n.id, "honked")).pick_random(), 2.2)
				break
	if gasolina != null and gasolina.honk(in_car):           # (at a pump: the horn fills the tank, gasolina.gd)
		return
	if at_garage and mending == null and _can_garage(in_car, at_shop):
		_service_horn(in_car,at_shop)

func _bike_bay():
	if entreno_moto.active or not recadera.on_motorbike() or absf(recadera.speed)>=0.4 or recadera.jump.active() or mending!=null:
		return null
	for shop in props.repairs:
		if shop.has("garage") and shop.garage.holds(player.p,2.1):
			return shop
	if zonas:
		for edge in zonas.afueras.values():
			var bay = edge.bike_bay(player.p)
			if bay!=null:
				return bay
	return null

func _service_horn(v,where: Dictionary) -> void:
	var cycle: bool = v is TallerPanel.Bike
	if mending!=null or not is_instance_valid(v) or (not cycle and (cop_car(v) or v.gold_edition)):
		return
	if police.chasing:
		# No picker, no delay behind the shutter. Keep the existing pay-
		# what-you-have rule for a getaway even with an empty wallet.
		var bill: int = mini(money,10 if cycle else _service_price(v))
		_mended(v,bill)
		at_garage = false
	elif not where.has("garage"):
		# Kerbside repairs at petrol stations have no paint booth.
		_just_mended_shop = where
		at_garage = false
		_mended(v,mini(money,_service_price(v)),{"key":"repair"})
	elif phase in ["play","free"] and dlg==null and not cine_lock:
		Sfx.horn_up()
		taller_panel.inspect(v,where)

func _work_order(v,where: Dictionary,job: Dictionary) -> void:
	if not is_instance_valid(v) or mending!=null or money<job.cost:
		return
	if v is TallerPanel.Bike:
		if v!=recadera.riding or _bike_bay()!=where:
			return
	elif v!=in_car or cop_car(v) or v.gold_edition or not where.garage.holds(v.p,v.spec.len):
		return
	at_garage = false
	mending = {"garage":where.garage,"car":v,"cost":job.cost,"job":job,"t":0.0,"clank":0.3}
	where.garage.busy = true
	cam_fixed = where.garage.view()
	Sfx.noise(0.6,-15.0)

var _just_mended_shop = null
const CAR_FLOWER_R := 2.2          # a flower this near the car's middle is under it
var _cop_refused = null          # the garage that has just said no to a police car (once each time you pull in)

var jump_money := 0                              # what the jumps have paid (for the tests)
func _pay_jump(metres: float) -> void:
	var prize := jump_prize(metres)
	money += prize
	jump_money += prize
	_refresh_counts()
	hud.toast(Loc.t("t_jump_paid") % [int(metres), prize], 3.0)
	Sfx.jingle([659, 784, 1047], 0.08)
	shake = 0.3

func _flowers_under(at: Vector2, reach: float) -> void:
	if not (phase == "play" or phase == "free") or dlg != null or chavisca:
		return
	for i in range(flowers.size()):
		var flower: Dictionary = flowers[i]
		if not flower.get("gone", false) and (flower["p"] as Vector2).distance_squared_to(at) < reach * reach and _flower_there(i):
			_take_flower(i)
			break

## On two wheels the town answers as it does to a car (a tester, 23 Dec 2026): saffron under the wheels, money for a
## jump, and whoever is in the way of a motorbike goes flying.
const BIKE_FLOWER_R := 1.5
func _ride_town() -> void:
	if recadera.riding == null:
		return
	if recadera.jump.flown > 0.0:
		if recadera.jump.flown > 4.0:
			_pay_jump(recadera.jump.flown)
		recadera.jump.flown = 0.0
	if recadera.jump.active():
		return
	_flowers_under(player.p, BIKE_FLOWER_R)
	if recadera.runs_people_over() and recadera.speed > 0.5:
		var before := bumped
		_run_into(recadera)
		if bumped > before:
			recadera.speed *= 0.7
		if perros != null:
			perros.check_car(recadera, true)

static func jump_prize(metres: float) -> int:
	return ceili(metres * 0.5 - 0.0001)

## people in front of what you drive: a car, or a motorbike (recadera.gd has the same p, h, vel, off and r)
func _run_into(c) -> void:
	# villagers: fast = they fly, slow = they get nudged aside
	var v: float = c.vel.length()
	# Check the back while reading positions for the front. Any contact at
	# either end keeps the full second pass, including changes made by the first.
	var axis := Vector2(sin(c.h), cos(c.h))
	var back: Vector2 = c.p + axis * -c.off
	var check_back := false
	var hit_d2: float = (c.r + 0.5) * (c.r + 0.5)
	for end in 2:
		if end == 1 and not check_back:
			break
		var q: Vector2 = c.p + axis * c.off if end == 0 else c.p + Vector2(sin(c.h), cos(c.h)) * -c.off
		for n: NpcS in npcs:
			if n.away or n.state == "fly" or n.state == "down":
				continue
			var here := n.p
			var nv := here - q
			if nv.length_squared() > hit_d2:
				if not check_back and here.distance_squared_to(back) <= hit_d2:
					check_back = true
				continue
			check_back = true
			if v > 4.5:
				n.state = "fly"
				n.vel = c.vel * 0.9 + nv
				n.vy = 5.0 + v * 0.35
				n.spin = randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0)
				bumped += 1
				folk.hurt(n.id, day_n)
				side_bump()
				police.add_heat(22.0)
				_refresh_counts()
				shake = 0.35
				if phase == "play" and steps[si].has("passenger"):
					hud.toast(Loc.t("t_maruja_bump").pick_random(), 3.5)
				Sfx.noise(0.15, -14.0)
				Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
				n.bark(_hit_line("car", n), 3.5)
			else:
				n.p = q + nv.normalized() * (c.r + 0.55)
				if v > 1.0 and not n.is_barking():
					n.bark(Loc.t(Loc.street_voice(n.id, "shove")).pick_random(), 1.8)
	if v > 4.5 and recadera != null:             # (whoever goes by on two wheels, or on an electric chair: recados.gd)
		var errand = recadera.hit_rider(c)
		if errand != null:
			bumped += 1
			side_bump()
			police.add_heat(22.0)
			_refresh_counts()
			shake = 0.35
			Sfx.noise(0.2, -12.0)
			Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
			if errand.rider.has_method("bark"):
				errand.rider.bark(_hit_line("car", errand.rider), 3.5)

func _can_garage(c, shop) -> bool:
	if shop == null or mending != null or (shop == _just_mended_shop and not police.chasing) or cop_car(c) or c.gold_edition:
		return false
	return c.hp < c.spec["hp"] or police.chasing or shop.has("garage")

func _service_price(c) -> int:
	var p := repair_price(c)
	return p if c.hp < c.spec["hp"] else maxi(p, 10)

func _mended(c,cost: int,job := {}) -> void:
	var cycle: bool = c is TallerPanel.Bike
	if not cycle and (cop_car(c) or c.gold_edition):
		return
	var quick := job.is_empty()
	var respray: bool = quick or job.key!="repair"
	var gift: bool = not quick and job.key=="paint" and cost==0
	if gift and not taller_panel.gift(c):
		return
	if money<cost:
		hud.toast_warning(Loc.t("gar_funds")%str(cost-money),3.0)
		return
	money -= cost
	if not cycle and (quick or not respray):
		c.repair()
	if respray:
		c.repaint(TallerPanel.random_paint(c) if quick else int(job.paint),false if quick else bool(job.metal))
		if c==in_car:
			# The cab has paint-coloured trim of its own.
			c.set_rosary(true)
	# Only a finished job counts. A getaway is automatic, never a lesson or a free colour.
	if not quick and not coop and not chavisca:
		stats["taller_pintado" if respray else "taller_reparado"] = true
		if gift:
			stats.taller_regalo_usado = true
		if respray and xandro.met() and not stats.has("taller_aviso"):
			stats.taller_aviso = true
			llamadas.ring({"npc":"xandro","lines":"xandro_discreto","plain":true,"once":true,"free_hands":true})
	garaje_casa.snapshot()
	var cleared: bool = respray and (police.heat>0.0 or police.chasing)
	if cleared:
		police.reset()
	_refresh_counts()
	if cleared:
		hud.toast(Loc.t("t_repair_heat") % cost if cost > 0 else Loc.t("t_repair_heat_free"),3.8)
	elif respray:
		hud.toast(Loc.t("paint_gift") if gift else Loc.t("paint_done")%cost,3.5)
	else:
		hud.toast(Loc.t("t_repair") % cost if cost > 0 else Loc.t("t_repair_free"),3.5)

## The garages you drive into: the shutter goes up when you come, and comes down while they mend the car.
func _garages_tick(dt: float, pp: Vector2) -> void:
	for gar in garages:
		if pp.distance_squared_to(gar.mouth) > 120.0 * 120.0 and gar.open <= 0.0 and not gar.busy:
			continue
		gar.want_open = pp.distance_to(gar.mouth) < (26.0 if in_car != null else 12.0) or gar.holds(pp, 0.0)
		var blocked := false
		for c in cars:
			if gar.in_doorway(c.p, c.spec["len"]):
				blocked = true
		if in_car != null and gar.in_doorway(in_car.p, in_car.spec["len"]):
			blocked = true
		gar.tick(dt, blocked)
	if mending == null:
		return
	var at = mending["garage"]
	if (in_car if in_car!=null else recadera.riding) != mending["car"]:                 # (a checkpoint, a fight, anything that takes you out of the car)
		at.busy = false
		mending = null
		cam_fixed = null
		return
	if at.open > 0.0:                            # still coming down
		return
	mending["t"] += dt
	mending["clank"] -= dt
	if mending["clank"] <= 0.0:                  # hammering, a rattle gun, somebody swearing at a nut
		mending["clank"] = randf_range(0.16, 0.42)
		if randf() < 0.3:
			Sfx.noise(0.22, -15.0)
		else:
			Sfx.beep(randf_range(620.0, 1150.0), 0.05, 1, -15.0)
	if mending["t"] >= 2.6:
		_mended(mending.car,mending.cost,mending.job)
		at.busy = false
		mending = null
		cam_fixed = null
		Sfx.noise(0.6, -15.0)

## The turbo: flames, a shaking camera, a dial that goes much further round... and if one of Los Pitufos on its beat
## sees you with it lit, that is a chase.
func _turbo(c, dt: float) -> void:
	# the key for the car's party trick shows beside the dial while it can be used: nitro in the bottle, or an autopilot
	hud.gauge.key = Controls.glyph("run")
	hud.gauge.key_show = (c.spec.has("turbo") and not c.burnt and not c.boosting and c.nitro > 0.2) or (_has_autopilot(c) and autopilot == null and not police.chasing)
	hud.gauge.key_hot = c.spec.has("turbo") and c.nitro >= 0.999
	hud.gauge.auto = 0 if autopilot == null else (1 if target != null else 2)
	hud.gauge.fuel = c.fuel if gasolina != null and gasolina.spends(c) else -1.0
	if c.spec.has("turbo"):
		hud.gauge.nitro = c.nitro
		hud.gauge.boost = c.boosting
		if c.burnt and not hud.gauge.burnt:          # burnt out: a cough, a word, and wait
			Sfx.noise(0.5, -9.0)
			Sfx.beep(220.0, 0.4, 3, -12.0, -120.0)
			hud.toast_warning(Loc.t("t_nitro_burnt").pick_random(), 3.0)
		elif hud.gauge.burnt and not c.burnt:
			Sfx.jingle([660, 880], 0.07)
			hud.toast(Loc.t("t_nitro_back"), 2.2)
		hud.gauge.burnt = c.burnt
	if not c.boosting:
		_turbo_on = false
		return
	if not _turbo_on:
		_turbo_on = true
		Sfx.beep(300.0, 0.5, 3, -11.0, 900.0)
		Sfx.noise(0.3, -12.0)
	shake = maxf(shake, 0.07)
	_turbo_look -= dt
	if _turbo_look <= 0.0:
		_turbo_look = 0.2
		for e in traffic.list:
			if e["car"].kind == "pitufo" and not police.muted and not police_off() and police._can_see(e["car"], c.p):
				traffic.list.erase(e)
				police.spotted(e["car"], c.p)
				break

## After a rise in the heat for knocking things over with the car (street furniture, a terrace, a tree), KNOCK_GRACE
## seconds in which knocking over more adds none: one slip at the wheel through a row of things is one offence, not a
## call to the Pitufos (the user, 30 Nov 2026: «El Heat-level sube muy rápido si atropeyas varios objetos muy seguido
## por un despiste. Yo pondría 0.5 segundos de gracia entre subida y subida»). The damage, the noise and the toasts stay.
const KNOCK_GRACE := 0.5
var _knock_grace := 0.0

## hit = props.sweep(): [things knocked over, trees felled, their heat, a terrace]
func _knock_heat(hit: Array, dt: float) -> void:
	_knock_grace = maxf(0.0, _knock_grace - dt)
	if (int(hit[0]) > 0 or int(hit[1]) > 0) and _knock_grace <= 0.0:
		police.add_heat(float(hit[2]) + 9.0 * int(hit[1]))
		_knock_grace = KNOCK_GRACE

## whether the road MapData.road_edge_dist last found (road_hit) is a dirt track: kind 1 in the map (the tracks Street
## View shows asphalted are kind 0 there). Cars keep 90 % of their top speed on it (car.gd top_share).
func _dirt_hit() -> bool:
	var s = MapData.road_hit
	return s != null and int(s.road["k"]) == 1

## whether the spot p is on a dirt track (the same as the car is told)
func on_dirt(p: Vector2) -> bool:
	return MapData.road_edge_dist(p) < 1.6 and _dirt_hit()

func _drive_car(c, dt: float, thr: float, steer: float, hand: bool) -> void:
	if xandro != null and xandro.countdown_hold(c, thr):
		c.drive(0.0, steer, true, true, dt)
		return
	if autopilot == null:                        # (on autopilot the car is driven from traffic.gd, like the neighbours')
		var on_road: bool = MapData.road_edge_dist(c.p) < 1.6
		if gasolina != null:                     # (an empty tank: no push; gasolina.gd)
			thr = gasolina.drive(c, thr, dt)
		c.wet = road_wet
		c.drive(thr, steer, hand, on_road, dt, on_road and _dirt_hit())
		if world.atajo_sopiss != null and not hand:
			world.atajo_sopiss.guide(c, dt, steer)
	# street furniture and trees give way (and the neighbours notice)
	var hit: Array = props.sweep(c)
	_knock_heat(hit, dt)
	if hit[0] > 0:
		_damage(c, 0.7 * hit[0])
		Sfx.noise(0.18, -12.0)
		if hit[3]:
			hud.toast(Loc.t("t_terraza").pick_random(), 2.6)
		elif randf() < 0.5:
			hud.toast(Loc.t("t_prop").pick_random(), 2.2)
	if hit[1] > 0:
		_damage(c, 6.0 * hit[1])
		shake = 0.4
		Sfx.noise(0.35, -8.0)
		hud.toast(Loc.t("t_tree").pick_random(), 2.5)
	# landed a jump? Half a euro a metre, rounded up (the user, 30 Nov 2026: "que los saltos den dinero, a 0.5€ por metro
	# redondeado a la alta")
	if c.last_air > 0.0:
		var flown: float = c.air_from.distance_to(c.p)
		if c.last_air > 0.45 and flown > 4.0:
			_pay_jump(flown)
		c.last_air = 0.0
	# a saffron flower under the wheels: taken as you drive over it (the user, 30 Nov 2026: "que los azafranes cuando vas
	# en coche y pases por encima se recogan automáticamente")
	_flowers_under(c.p, CAR_FLOWER_R)
	if gasolina != null:                         # the pump the car is stopped at (gasolina.gd)
		gasolina.check(c)
	# taller / gasolinera
	var shop = props.repair_at(c, dt)
	if shop == null:
		_just_mended_shop = null
		_cop_refused = null
	elif c.gold_edition and shop != _cop_refused:
		_cop_refused = shop
		hud.toast(Loc.t("oro_taller"),3.5)
	elif cop_car(c) and shop != _cop_refused:    # a police car at the garage: not on your life
		_cop_refused = shop
		hud.toast_warning(Loc.t("t_garage_cop").pick_random(), 3.8)
		Sfx.beep(260.0, 0.12, 2, -14.0)
	var at_shop_prior = at_shop
	at_shop = shop
	var could: bool = _can_garage(c, shop)
	if could and not at_garage and shop!=at_shop_prior:
		if not shop.has("garage"):
			hud.toast(Loc.t("t_garage_ask") % _service_price(c), 4.5)
		Sfx.beep(660.0, 0.07, 1, -16.0)
	at_garage = could
	if c.last_impact > 0.0:
		if c.crash_cool <= 0.0:
			_crash(c, c.last_impact)
			c.crash_cool = 0.35
		c.last_impact = 0.0
	_run_into(c)
	var v: float = c.vel.length()
	if coop and coop_mgr != null and bool(coop_mgr.cfg.get("friendly_fire", true)) and not indoors:
		var local_set := String(coop_mgr.my_set_id())
		for o in [c.off, -c.off]:
			var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * o
			for pid in coop_mgr.peers:
				var pd: Dictionary = coop_mgr.peers[pid]
				if String(pd.get("set", "")) != local_set or int(pd.get("seat", -1)) >= 0:
					continue
				var pv: Vector2 = (pd["p"] as Vector2) - q
				if pv.length_squared() <= (c.r + 0.5) * (c.r + 0.5) and v > 4.5:
					coop_mgr.send_player_hit(int(pid), c.vel * 0.9 + pv, 5.0 + v * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0), "car")
					shake = maxf(shake, 0.3)
					Sfx.noise(0.15, -14.0)
					Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
		if coop_local != null and coop_local.active:
			coop_local.check_car_hits(c, v, 1)
	if perros != null:
		perros.check_car(c, true)

## A car of the town's traffic that has waited traffic.FED_UP s for somebody stood in its way goes, and whoever is
## still there is run over (the user, 10 Dec 2026: «si tanto el vecino como el jugador no se mueve en 6 segundos, yo lo
## haría atropellar, más gracioso»). Not your doing, nor the neighbour's grudge. Never while you are busy: talking, in a
## scene, a menu, on the phone, asked something, indoors; nor a neighbour busy with something or talking to you (those
## it drives round).
func can_run_over(n) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	if n == player:
		return in_car == null and (phase == "play" or phase == "free") and dlg == null and talk_npc == null and not menu.visible 			and not cine_lock and _ask == null and phone_call == null and not indoors and not player.is_knocked() and player.knock_cool <= 0.0
	if n in npcs:
		return not n.away and n.visible and not (n.state in ["fly", "down", "busy", "kebab"]) and n != talk_npc and n != _talk_with and not cine_lock
	return coop and coop_mgr != null and bool(coop_mgr.cfg.get("friendly_fire", true))      # (players 2..4 on the split screen)
var run_over := 0                                # how many times you have been run over so (for the tests)

## Vehicles on a job (the tow truck called out, Los Pitufos and the Tricornios after you, one day the ambulance) stop
## for nobody: whoever is in the road goes flying, or is shoved aside if it is going slowly. Not your doing: no heat,
## no grudge (the user's idea, 13 November 2026). The neighbour has a word to say about it all the same.
var duty_flung := 0                              # how many they have sent flying (for the tests)

## you, or players 2..4, in front of a car that has run out of patience: down you go (as in the split screen's hits)
func _barge_hits(c) -> void:
	if c == null or not is_instance_valid(c):
		return
	var v: float = c.vel.length()
	if v < 1.0:
		return
	if coop_local != null and coop_local.active:
		coop_local.check_car_hits(c, v, 0)
		return
	if not can_run_over(player) or recadera.jump.active(): # the motorcycle sweeps against the car in 3D
		return
	for o in [c.off, -c.off]:
		var pv: Vector2 = player.p - (c.p + Vector2(sin(c.h), cos(c.h)) * o)
		if pv.length_squared() <= (c.r + 0.5) * (c.r + 0.5):
			if v > 3.0:
				_coop_knocked(c.vel * 0.9 + pv, 5.0 + v * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0), "car")
				run_over += 1
			elif pv.length_squared() > 0.0001:
				player.p = c.p + Vector2(sin(c.h), cos(c.h)) * o + pv.normalized() * (c.r + 0.55)
			return

func _duty_hits() -> void:
	var duty: Array = []
	var barging: Array = []
	for e in traffic.list:
		if traffic.on_duty(e) or e.get("barge", false):      # (or out of patience: can_run_over)
			duty.append(e["car"])
		if e.get("barge", false) and not traffic.on_duty(e):
			barging.append(e["car"])
			_barge_hits(e["car"])
	if police.chasing:
		for e in police.cops:
			duty.append(e["car"])
	for c in duty:
		if not is_instance_valid(c) or c == in_car:
			continue
		var v: float = c.vel.length()
		if v < 0.5:
			continue
		for o in [c.off, -c.off]:
			var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * o
			for n in npcs:
				if n.away or not n.visible or n.state == "fly" or n.state == "down" or n.state == "busy" or n.state == "kebab":
					continue
				var nv: Vector2 = n.p - q
				if nv.length_squared() > (c.r + 0.5) * (c.r + 0.5):
					continue
				# A service vehicle may already be too close to brake when a scene starts.
				if not can_run_over(n):
					continue
				if v > 4.5:
					n.state = "fly"
					n.vel = c.vel * 0.9 + nv
					n.vy = 5.0 + v * 0.35
					n.spin = randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0)
					duty_flung += 1
					if n.p.distance_squared_to(player.p) < 60.0 * 60.0:
						Sfx.noise(0.15, -16.0)
						Sfx.beep(500.0, 0.25, 2, -14.0, 500.0)
					n.bark(_hit_line("car", n) if c in barging else Loc.speaker(Loc.t("ouch_duty").pick_random(), n.voice.ends_with("_f")), 3.5)      # (the tow truck's lines are about the tow truck)
				else:
					n.p = q + nv.normalized() * (c.r + 0.55)
		if perros != null:
			perros.check_car(c, false)

# ================= input =================
func _unhandled_input(e: InputEvent) -> void:
	if _booted and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F12:
		report_bug()                             # (any time, the menus too: informe.gd)
		get_viewport().set_input_as_handled()
		return
	if not _booted or menu.visible or _input_lock > 0.0:
		return
	if nadie!=null and nadie.scene!=null and not e.is_action_pressed("pause"):
		var tap: bool = (e is InputEventScreenTouch and e.pressed and not e.canceled) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT)
		if tap or e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			nadie.advance()
		get_viewport().set_input_as_handled()
		return
	if phase=="paseitos":
		maximiliano.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="perdices":
		vecinos_patos.hunt.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="padel":
		tenis.viuda.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="tenis":
		tenis.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="petanca":
		petanca.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="concierto":
		recuerdos.performance().input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="roscon":
		recuerdos.breakfast.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="recuerdos":
		recuerdos.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="olivas":
		olivas.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="coartadas":
		coartadas.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="descansemos":
		descansemos.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="rosco":
		rosco.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="archivo":
		archivo.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="sintrom":
		sintrom.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="mazo":
		mazo.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="recreo":
		inside_of.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="pleita":
		universidad.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="sobremesa":
		sobremesa.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="taller":
		taller_panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="garaje_casa":
		garaje_casa.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase=="muebles":
		muebles.panel.input(e)
		get_viewport().set_input_as_handled()
		return
	if phase == "prologue":
		var step: int = hud.story_box.navigation(e)
		if step != 0:
			get_viewport().set_input_as_handled()
			_story_next(step)
		return
	# A fresh press can skip the rest of the title once the fade has finished.
	# Never cancel the fade mid-tween or intercept the language/update gates.
	if phase == "press" or (phase == "title_in" and OS.get_name() in ["Windows", "Linux", "Android"]
			and hud.fade.modulate.a <= 0.0 and not MapData.built_holding):
		if (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed) \
				or (e is InputEventJoypadButton and e.pressed) or (e is InputEventScreenTouch and e.pressed and not e.canceled):
			_title_go()
		return
	if phase == "title_out":
		return
	if padron != null and padron.active and phase != "creator":      # the Padrón's sheet over a game (a letter's signature: cartas.gd)
		padron.input(e)
		return
	if cartas != null and cartas.writing:        # writing a letter at Correa: the sheet's keys (cartas.gd)
		cartas.input(e)
		return
	if inventario != null and inventario.open:   # Animal Crossing-style pocket inventory (inventario.gd)
		inventario.input(e)
		return
	if _ask != null:                             # answering somebody in a talk: the bubble's keys (ask)
		if e.is_action_pressed("m_up", true):
			_ask_move(-1)
		elif e.is_action_pressed("m_down", true):
			_ask_move(1)
		elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			_ask_pick(int(_ask["sel"]))
		return
	if phase == "rally" or phase == "ladrillazo" or phase == "canaston":      # (LADRILLAZO and CANASTÓN read their own keys: their _input)
		return
	if phase == "boxing":                        # the ring receives its controls before the HUD (boxing._input)
		return
	if phase == "ajedrez":                       # (ajedrez) a game of chess on the square: its own keys, mouse and fingers
		if ajedrez != null:
			ajedrez.input(e)
		return
	if phase == "perchos":                       # a game of perchos with Felipe: one button, and back (perchos.gd)
		if perchos != null:
			perchos.input(e)
		return
	if dron != null and dron.on and not map_open and not e.is_action_pressed("pause") and not e.is_action_pressed("map"):
		dron.input(e)                             # (the drone up: its own keys; the pause, the map and F12 still work: dron.gd)
		return
	if camara != null and camara.handle_input(e):
		get_viewport().set_input_as_handled()
		return
	if map_open and _map_tools(e):
		return
	if phase == "compra" and mostrador != null and mostrador.till != null:
		mostrador.till.input_event(e)
		get_viewport().set_input_as_handled()
		return
	if not map_open and hud.phone_panel != null and hud.phone_panel.active:
		var tap: bool = (e is InputEventScreenTouch and e.pressed and not e.canceled) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED)
		if tap and hud.phone_hit(e.position):
			if dlg != null:
				dialog_advance()
			elif phone_call != null and not phone_call.on:
				if hud.phone_panel.key_at(e.position) == 2:
					phone_call.left = 0.0  # same missed call and retry as letting it ring out
				else:
					interact()
			get_viewport().set_input_as_handled()
			return
	if phase == "armario" and hud.probador != null and hud.probador.input_event(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			dragging = e.pressed and not map_open
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			if map_open:
				_map_zoom(1.18)
			elif phase == "creator":
				_creator_input("scroll_up")
			else:
				cam_zoom = maxf(0.55, cam_zoom - 0.08)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if map_open:
				_map_zoom(1.0 / 1.18)
			elif phase == "creator":
				_creator_input("scroll_down")
			else:
				cam_zoom = minf(1.7, cam_zoom + 0.08)
	elif e is InputEventMouseMotion:
		if (phase == "creator" or phase == "armario") and dragging:
			_face_turn += e.relative.x * 0.012
		elif (phase == "play" or phase == "free" or phase == "talking") and not paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if in_car != null and car_cam == 1 and not air_cine:
				_fp_yaw = clampf(_fp_yaw - e.relative.x * 0.0035, -1.25, 1.25)
				_fp_pitch = clampf(_fp_pitch - e.relative.y * 0.003, -0.35, 0.45)
			elif foot_fp():                      # (through your own eyes: you turn, and look up and down)
				cam_yaw -= e.relative.x * 0.0035
				_fp_pitch = clampf(_fp_pitch - e.relative.y * 0.003, -1.2, 1.1)
			else:
				# free look: the mouse orbits the camera in any direction
				cam_yaw -= e.relative.x * 0.004
				cam_pitch = clampf(cam_pitch + e.relative.y * 0.004, -0.3, 1.5)
			_look_idle = 0.0
		return
	var accept: bool = e.is_action_pressed("m_accept") or e.is_action_pressed("interact")
	match phase:
		"intro", "title", "title_in", "press", "title_out", "ending", "smoke":
			return
		"creator":
			if padron.active:                        # (the Padrón's sheet is up: its own keys)
				padron.input(e)
				return
			for dir in ["up", "down", "left", "right"]:
				if e.is_action_pressed("m_" + dir, true):
					_creator_input(dir)
					return
			if e is InputEventKey:
				if e.is_action_pressed("left", true):
					_creator_input("left")
					return
				elif e.is_action_pressed("right", true):
					_creator_input("right")
					return
			if e.is_action_pressed("radio") or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y):
				_creator_input("random")
			elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_TAB:
				_creator_input("tab_prev" if e.shift_pressed else "tab")
			elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
				_creator_input("tab_prev" if e.button_index == JOY_BUTTON_LEFT_SHOULDER else "tab")
			elif e.is_action_pressed("m_accept"):
				_creator_input("accept")
			elif e.is_action_pressed("m_back"):
				_creator_input("back")
			return
		"armario":
			if e is InputEventJoypadMotion and (e.axis == JOY_AXIS_TRIGGER_LEFT or e.axis == JOY_AXIS_TRIGGER_RIGHT):
				var right: bool = e.axis == JOY_AXIS_TRIGGER_RIGHT
				if e.axis_value > 0.6 and not _trig_down[int(right)]:
					_trig_down[int(right)] = true
					_armario_input("col_next" if right else "col_prev")
				elif e.axis_value < 0.3:
					_trig_down[int(right)] = false
				return
			if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_Z or e.physical_keycode == KEY_X):
				_armario_input("col_next" if e.physical_keycode == KEY_X else "col_prev")
				return
			for dir in ["up", "down", "left", "right"]:
				if e.is_action_pressed("m_" + dir, true):
					_armario_input(dir)
					return
			if e is InputEventKey:
				if e.is_action_pressed("left", true):
					_armario_input("left")
					return
				elif e.is_action_pressed("right", true):
					_armario_input("right")
					return
			if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
				_armario_input("accept")
			elif e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
				_armario_input("back")
			return
		"flyover", "cutscene":
			if accept:
				dialog_advance()
			return
		"failed":
			if accept:
				_retry()
			return
		"end":
			if e.is_action_pressed("handbrake") or e.is_action_pressed("m_back") or e.is_action_pressed("m_accept"):
				_free_roam()
			return
		"tokken":
			if tokken != null:
				tokken.input(e)
			return
	if map_open and map_marking and _map_mark_input(e):
		return
	if e.is_action_pressed("pause"):
		if map_open:
			_set_map(false)
		else:
			_open_pause()
		return
	if _is_hud_toggle_event(e) and not map_open and (phase == "play" or phase == "free" or phase == "talking"):
		set_hud_hidden(not hud_hidden)
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("map"):
		_set_map(not map_open)
		return
	if recadera.riding and not map_open and dlg == null:
		if e.is_action_pressed("horn"):
			if archivo!=null and archivo.post.can_skip():
				archivo.post.deliver(true)
			else:
				recadera.ring()
				var bay = _bike_bay()
				if bay!=null:
					_service_horn(recadera.riding,bay)
		elif e.is_action_pressed("interact"):
			recadera.interact()
		elif e.is_action_pressed("cam_mode"):
			set_foot_cam(1 - foot_cam, true)
		return
	if e.is_action_pressed("cam_mode") and in_car != null and not map_open and dlg == null and not cine_lock and (phase == "play" or phase == "free"):
		cycle_car_cam()
		return
	if e.is_action_pressed("cam_mode") and in_car == null and not indoors and not map_open and dlg == null and not cine_lock and (phase == "play" or phase == "free"):
		set_foot_cam(1 - foot_cam, true)
		return
	if e.is_action_pressed("inventory") and in_car == null and not map_open and dlg == null and not cine_lock and not (motin != null and motin.busy()) and (phase == "play" or phase == "free"):
		inventario.toggle()
		return
	if map_open:
		var mm = hud.bigmap
		if e.is_action_pressed("m_back"):
			_set_map(false)
			return
		# the views: the triggers (one press each), Z / X, or the arrows left and right (mapa_vistas.gd)
		if e is InputEventJoypadMotion and (e.axis == JOY_AXIS_TRIGGER_LEFT or e.axis == JOY_AXIS_TRIGGER_RIGHT):
			var right: bool = e.axis == JOY_AXIS_TRIGGER_RIGHT
			if e.axis_value > 0.6 and not _trig_down[int(right)]:
				_trig_down[int(right)] = true
				set_map_view(map_view + (1 if right else -1))
			elif e.axis_value < 0.3:
				_trig_down[int(right)] = false
			return
		if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_Z or e.physical_keycode == KEY_X):
			set_map_view(map_view + (1 if e.physical_keycode == KEY_X else -1))
			return
		var pad_step := e.has_meta("touch_dpad")
		if pad_step and map_marking:
			return  # _map_nav moves the cross continuously while held.
		if (e is InputEventKey or e is InputEventJoypadButton or pad_step) and (e.is_action_pressed("m_left") or e.is_action_pressed("m_right")):
			set_map_view(map_view + (1 if e.is_action_pressed("m_right") else -1))
			return
		var step := -1 if e.is_action_pressed("m_up", true) else (1 if e.is_action_pressed("m_down", true) else 0)
		# (the stick's own steps -- InputEventAction, from controls.gd -- while it is moving the map, zoomed in: the map's,
		# not the list's; the D-pad still goes up and down the list. The user, 30 Nov 2026: "el joystick izquierdo en mando
		# mueve el mapa y cambia la 'seguir misión' a la vez cuando usas arriba o abajo")
		if step != 0 and e is InputEventAction and not pad_step and map_pans():
			return
		if step != 0 and not mm.missions.is_empty():     # (the row lit is the one followed: no Aceptar needed)
			mm.map_sel = posmod(mm.map_sel + step, mm.missions.size())
			Sfx.beep(520.0, 0.03, 1, -20.0)
			var sid := String(mm.missions[mm.map_sel]["id"])
			if sid != "pin_here":
				select_mission(sid, false, true)
			mm.queue_redraw()
			return
		if (e.is_action_pressed("m_accept") or e.is_action_pressed("interact")) and mm.map_sel >= 0 and mm.map_sel < mm.missions.size():
			select_mission(String(mm.missions[mm.map_sel]["id"]), false)
			return
		var click_at = null
		if e is InputEventScreenTouch and e.pressed:
			click_at = e.position
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			click_at = e.position
		if click_at != null and Touch.on and Touch.blocks_tap(click_at):
			click_at = null                       # (a finger on Seleccionar or Cerrar is the button's: no marker under it)
		if click_at != null:
			var ti: int = mm.tab_at(click_at)      # (a view's tab)
			if ti >= 0:
				set_map_view(ti)
				return
			var ri: int = mm.row_at(click_at)
			if ri >= 0 and ri < mm.missions.size():
				mm.map_sel = ri
				select_mission(String(mm.missions[ri]["id"]), false)
				return
			var gid: String = mm.giver_at(click_at)
			if gid != "":
				select_mission(gid if gid.begins_with("npc:") or gid.begins_with("mg:") else "giver:" + gid, false)
				return
			var w = mm.world_at(click_at)        # anywhere else on the town: your marker there
			if w != null:
				if e is InputEventMouseButton:
					_map_press = click_at
					_map_press_pan = mm.pan
					_map_dragged = false
				else:
					put_pin(w)
				return
		return
	if dlg != null:
		if accept:
			dialog_advance()
		return
	if pool_visit != null and not indoors_busy() and pool_visit.input(e):
		return
	if e.is_action_pressed("punch"):
		if in_car == null and (phase == "play" or phase == "free"):
			_punch()
	elif e.is_action_pressed("interact"):
		interact()
	elif e.is_action_pressed("horn") and in_car != null:
		honk()
	elif e.is_action_released("horn"):
		Sfx.horn_up()                            # (let go: the horn stops, once it has sounded a moment: sfx.gd)
	elif e.is_action_pressed("handbrake") and in_car == null and not e.is_echo() and (phase == "play" or phase == "free") and not indoors_busy():
		if player.hop():
			Sfx.beep(330.0, 0.07, 1, -20.0, 520.0)
	elif e.is_action_pressed("run") and Touch.on and in_car != null and in_car.spec.has("turbo") and not e.is_echo():
		_nitro_latch = not _nitro_latch          # on a phone a tap lights it, and it burns till the bottle is empty (a thumb cannot hold it and the pedal)
	elif e.is_action_pressed("run") and _has_autopilot(in_car) and not e.is_echo() and (phase == "play" or phase == "free") and mending == null:
		_toggle_autopilot()
	elif e.is_action_pressed("radio") and in_car != null:
		var organ = fiambre.radio_press() if fiambre != null else null       # (the hearse: its organ, on or off: fiambre.gd)
		var flip = koke.radio_flip() if koke != null and organ == null else null       # (Koke's cars: Koka y Ná or Traktor, koke.gd)
		var tuned: Dictionary = organ if organ != null else (flip if flip != null else Ambience.next_station())
		if not Ambience.song_changed.is_connected(_song_changed):
			Ambience.song_changed.connect(_song_changed)
		hud.radio_card(tuned)
		if tuned.is_empty():
			hud.toast(Loc.t("t_radio_off"), 2.2)
		Sfx.beep(900.0, 0.04, 4, -18.0)

## a cutscene on screen: the black bars down, a scene of escenas.gd, or the camera taken (cine_lock)
func in_cutscene() -> bool:
	return cine_lock or (escenas != null and escenas.on) or (hud != null and hud.cine_on)      # (not while the bars slide away)

## One hit test for the prompt and the action. Repairs still use the horn in the garage.
func _activity_here():
	if in_car != null or phone_call != null or dlg != null or _ask != null or not sitting.is_empty() or phase not in ["play","free"]:
		return null
	if indoors:
		return apuestas if apuestas != null and apuestas.zone.contains(player.p) and apuestas.available() else null
	if recuerdos!=null and recuerdos.zone.contains(player.p) and recuerdos.can_call():
		return recuerdos
	if petanca!=null and petanca.zone.contains(player.p) and petanca.can_call():
		return petanca
	if vecinos_patos!=null and vecinos_patos.zone.contains(player.p) and vecinos_patos.post_open():
		return vecinos_patos
	if olivas!=null and olivas.zone!=null and olivas.zone.contains(player.p) and olivas.ready():
		return olivas
	if koke != null and koke.zone.contains(player.p) and koke.available() and koke.stop_open():
		return koke
	if xandro != null and xandro.zone.contains(player.p) and xandro.available():
		return xandro
	return null

func interact() -> void:
	if motin != null and motin.busy():                             # (nothing else to do until it is over)
		return
	if apuestas != null and apuestas.futbol != null and apuestas.futbol.film and apuestas.futbol.skip():
		return                                   # (a match being filmed: straight to the result)
	if in_cutscene():                            # (the user, 30 Nov 2026: "hay que bloquear el botón de acción durante las
		return                                   #  cinemáticas, puedo hablar con personajes que tengo cerca mientras duran")
	if world.avenida_terradas!=null and world.avenida_terradas.booth.near(self):
		world.avenida_terradas.booth.use(self)
		return
	if recuerdos!=null and recuerdos.breakfast.near():
		recuerdos.breakfast.open()
		return
	if recuerdos!=null and recuerdos.street!=null and recuerdos.street.watching:
		recuerdos.street.toggle()
		return
	if recuerdos!=null and recuerdos.concert.at_door():
		recuerdos.concert.enter()
		return
	if recuerdos!=null and recuerdos.round_kids!=null and recuerdos.round_kids.near():
		recuerdos.round_kids.ask()
		return
	if recuerdos!=null and recuerdos.market!=null and recuerdos.market.near_index()>=0:
		recuerdos.market.talk()
		return
	if recuerdos!=null and recuerdos.balcony!=null and recuerdos.balcony.can_watch():
		recuerdos.balcony.toggle()
		return
	if recuerdos!=null and recuerdos.parade!=null and not recuerdos.parade.sweet().is_empty():
		recuerdos.parade.pick()
		return
	if recuerdos!=null and recuerdos.street!=null and recuerdos.street.can_watch():
		recuerdos.street.toggle()
		return
	if recuerdos!=null and recuerdos.at_post():
		recuerdos.letter()
		return
	if asuntos!=null and asuntos.here():
		asuntos.interact()
		return
	if palmos!=null and palmos.here():
		palmos.interact()
		return
	if universidad!=null and universidad.here():
		universidad.interact()
		return
	if autos!=null and autos.here()!="":
		autos.interact()
		return
	if olivas!=null and olivas.at_shop():
		olivas.shop()
		return
	if cierre!=null and cierre.here()!="":
		cierre.interact()
		return
	if epilogo!=null and epilogo.here()!="":
		epilogo.interact()
		return
	if archivo!=null and archivo.here()!="":
		archivo.interact()
		return
	if sintrom!=null and sintrom.here()!="":
		sintrom.interact()
		return
	var activity = _activity_here()
	var rest := _rest_near()
	var machines = inside_of.get("maquinas_bar") if inside_of!=null else null
	if machines!=null and machines.interact():
		return
	var restaurant = _dining_here()
	if restaurant!=null and restaurant.order():
		return
	if sobremesa!=null and sobremesa.seated():
		sobremesa.offer()
		return
	if tobogan.riding():
		return
	if not sitting.is_empty():                   # on a bench: up first (asientos.gd)
		stand_up()
	elif phone_call != null and not phone_call["on"]:
		_answer_call()
	elif tobogan.can():
		tobogan.start()
	elif garaje_casa.here():
		garaje_casa.panel.open()
	elif recadera.interact():
		return
	elif inside_of!=null and world.juventud!=null and inside_of==world.juventud.dentro and inside_of.interact():
		return
	elif pool_visit != null and pool_visit.interact():
		return
	elif zonas != null and zonas.here() != null:                 # (zonas) before a zone's gate, on foot or stopped in a car: to the other gate
		zonas.go()
	elif viaje != null and viaje.here() != null:                 # (viaje) before a gate to another town, or at a shelter its bus stops at
		viaje.go()
	elif in_car != null:
		_exit_car()
	elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
		coop_mgr.exit_passenger()
	elif sabotaje != null and sabotaje.can_act():
		sabotaje.act()
	elif tomasa != null and tomasa.can_buy():
		tomasa.buy()
	elif eventos != null and eventos.can_buy():       # something an event sells on the spot (Josefa's knickers at El Mercao': bragas.gd)
		eventos.buy()
	elif perros != null and perros.can_buy():
		perros.buy()
	elif mostrador != null and mostrador.can_take():   # a mission's thing in a shop's slot: bought there (mostrador.gd)
		mostrador.take()
	elif perros != null and perros.rodolfo_near():      # Rodolfo, the clinic's cocker: hello, a biscuit (perros.gd)
		perros.rodolfo_act()
	elif recress != null and recress.shop_near(player.p) != null:
		recress.stick(recress.shop_near(player.p))
	elif recress != null and recress.can_play(player.p):
		recress.play()
	elif recress != null and recress.at_hit_vip(player.p):
		_mg = {"p": player.p, "indoors": indoors, "phase": phase, "heading": player.h,
			"yaw": cam_yaw, "eye": cam_pos, "look": cam_look}
		_start_boxing(_minigame_over)
	elif recress != null and recress.at_ladrillazo(player.p):
		ladrillazo.start()
	elif recress != null and recress.at_canaston(player.p):
		canaston.start()
	elif recress != null and recress.at_rally(player.p):
		rally.start()
	elif recress != null and recress.at_machine(player.p):
		recress.free_play(player.p)
	elif pickups != null and pickups.near(player.p) != null:      # something to pick up: only with the action button (21 Nov 2026)
		pickups.take(pickups.near(player.p))
	elif near_flower >= 0 and in_car == null and (phase == "play" or phase == "free") and dlg == null:
		_take_flower(near_flower)
	elif fondo_casa != null and fondo_casa.atm_near(player.p) != null:      # (a cash machine: fondo_casa.gd)
		fondo_casa.use_atm(fondo_casa.atm_near(player.p))
	elif gacha != null and gacha.near(player.p) != null:
		gacha.play(gacha.near(player.p))
	elif entradas.exit_here() != null:           # on the green arrow by a set's door, inside: out (entradas.gd)
		entradas.leave()
	elif entradas.enter_here() != null:          # on the green arrow by a set's door, outside: in (entradas.gd)
		entradas.enter()
	elif garaje_casa.buying()!="":
		garaje_casa.panel.open(inside_of)
	elif _can_dress():                           # at home, in front of the wardrobe
		_open_armario()
	elif mazo!=null and mazo.near():
		mazo.interact()
	elif trapos != null and trapos.near():
		trapos.inspect()
	elif muebles!=null and muebles.near>=0:
		muebles.inspect_item()
	elif ajedrez != null and ajedrez.on_board(player.p):             # (ajedrez) on one of the square's chessboards: a game
		ajedrez.offer()
	elif _can_unlock():                          # the old bridge, the Sala Cavernas, the bullring, the bus station: the button held a
		if inaug != null:
			inaug.press("puente")                    # second pays, and the place has its opening (inauguracion.gd)
	elif fiesta != null and fiesta.can_fix():    # before the worn Sala Cavernas: have it restored with Puntos Cívicos (fiesta.gd)
		if inaug != null:
			inaug.press("cavernas")
	elif arreglos != null and arreglos.can_fix():      # ...or before the ruined bullring (arreglos.gd)
		if inaug != null:
			inaug.press(arreglos.here())
	elif activity != null:
		activity.use_stop()
	elif near_npc != null:
		if not regalos.offer(near_npc):
			talk_to(near_npc)
	elif vecinos_patos!=null and vecinos_patos.can_feed():
		vecinos_patos.feed()
	elif near_dog != null and perros != null:
		if gachitas!=null and near_dog.root==gachitas.dog:
			gachitas.pet()
		elif perros.can_feed(near_dog):
			perros.feed(near_dog)
		else:
			perros.pet(near_dog)
	elif near_car != null:
		if comida.faint != null:
			hud.toast_warning(Loc.t("t_faint_car"), 2.5)
		elif coop and coop_mgr != null and coop_mgr.car_has_remote_driver(near_car):
			coop_mgr.enter_passenger(near_car)
		elif near_steal != null:
			_steal(near_steal)
		elif near_car.flipped():
			_push_car(near_car)
		else:
			if near_car == toti_movil and not toti_movil.taken:
				# Nobody to pull out of an empty car. Count the theft once.
				toti_movil.taken = true
				comunidad.add("com_steals")
			_enter_car(near_car)
	elif near_tag != null:
		_paint(near_tag)
	elif not rest.is_empty() and not rest.get("bed",false) and (phase == "play" or phase == "free"):
		if rest.has("salon"):
			open_haircut(rest.store,rest.salon)
		else:
			sit_down(rest)
	elif _can_nap(rest):
		if _nap_ready():
			_go_to_sleep(rest)
		else:
			hud.toast(Loc.t("t_nap_wait") % _nap_when(), 3.5)
			Sfx.beep(196.0, 0.12, 1, -14.0)
	elif muebles!=null and muebles.can_decorate():
		muebles.panel.decorate()

## Sit down on a bench (the user, 10 Dec 2026: «deberíamos dar al jugador la opción de sentarse también si tiene cerca un
## banco/silla, aunque no valga para nada, queda guay»): your figure as it is, sat (chara.gd sit, its feet on the ground),
## in place of the one that walks, facing the way the seat does. Up again with the button or as soon as you move.
func _on_bench() -> bool:
	return not sitting.is_empty() and not indoors and not sitting.has("return_to")

func sit_down(s: Dictionary) -> void:
	if s.is_empty() or in_car != null or not sitting.is_empty():
		return
	var approach: Vector2 = player.p
	var at: Vector2 = s["p"]
	player.p = at
	player.h = float(s["h"])
	player.sync()
	var up: float = float(s["y"]) - (0.27 if indoors else 0.38) - player.global_position.y
	var who = Chara.new()
	var fig: Node3D = who.sit(player.look, false)
	who.free()
	var hold := Node3D.new()
	hold.name = "sentado"
	hold.add_child(fig)
	player.add_child(hold)
	hold.position = Vector3(0.0, up, 0.0)
	player.vis.visible = false
	sitting = {"p": at, "h": float(s["h"]), "y": float(s["y"]), "fig": hold}
	if not indoors and _dining_here()!=null:
		sitting["return_to"] = approach
	if indoors:
		# A wall or another piece may be directly in front of this chair.
		sitting["return_to"] = approach
	if _on_bench():
		# Start the first shot on sitting down. Manual camera input still
		# cancels it and uses the ordinary idle delay before resuming.
		_reset_car_idle()
		_car_idle_t = FOOT_IDLE_SECS
		_look_idle = 1.0
	seat_here = {}

func stand_up() -> void:
	if sitting.is_empty():
		return
	if _on_bench():
		_reset_car_idle()
	var hold = sitting["fig"]
	if is_instance_valid(hold):
		hold.queue_free()
	var h: float = float(sitting["h"])
	var approach: Vector2 = sitting.get("return_to",Vector2.INF)
	sitting = {}
	if player != null:
		player.vis.visible = true
		player.p = approach if approach.is_finite() else player.p + Vector2(sin(h), cos(h)) * 0.6
		player.sync()

## Take a car off a neighbour who is driving it: the driver ends up on the ground, anybody watching has
## something to say, and Los Pitufos take a very dim view (three quarters of the bar in one go).
func _steal(e: Dictionary) -> void:
	comunidad.add("com_steals")
	var c = e["car"]
	if traffic.basuras != null and traffic.basuras.truck == c:
		traffic.basuras.stolen()
	traffic.list.erase(e)
	police.cops.erase(e)                # (it may be one of theirs, in the middle of chasing you)
	cars.append(c)
	if c.kind == "pitufo" or c.kind == "tricornio":      # of all the cars to take: that is a chase, there and then
		police.add_heat(100.0, true)             # (all of it, mission or not)
	var driver = spawn_neighbour(_free_side(c), false, c.riders[0])
	c.seat({})
	driver.robbed()
	driver.bark(Loc.speaker(Loc.t(Loc.street_voice(driver.id, "robbed")).pick_random(), driver.voice.ends_with("_f")), 3.5)
	police.add_heat(75.0)
	Sfx.noise(0.2, -10.0)
	var shouted := 0
	for n in npcs:
		if shouted >= 3:
			break
		if n == driver or n.away or not n.visible or n.state == "fly" or n.state == "down" or n.voice == "goat":
			continue
		if n.p.distance_to(player.p) < 26.0:
			var witness := Loc.street_voice(n.id, "witness")
			n.bark(Loc.t("witness_rare") if witness == "witness" and randf() < 0.06 else Loc.t(witness).pick_random(), 3.6 + shouted * 0.6)
			shouted += 1
	_enter_car(c)

func _paint(t: Dictionary) -> void:
	var mine: int = look_sel[11]
	var was: int = t["owner"]
	props.paint(t, mine)
	if pintadas != null:
		pintadas.on_paint(props.tags.find(t), was)
	player.punch = 0.28
	Sfx.noise(0.6, -14.0)
	Sfx.beep(2400.0, 0.5, 4, -22.0)
	police.add_heat(4.0)
	_refresh_counts()
	hud.toast(Loc.t("t_paint").pick_random() % Creator.PENAS[mine], 3.0)

## three shoves put a flipped car back on its wheels
func _push_car(c) -> void:
	c.pushes += 1
	player.punch = 0.28
	var to: Vector2 = (c.p - player.p).normalized()
	player.h = atan2(to.x, to.y)
	Sfx.noise(0.12, -10.0)
	Sfx.beep(110.0, 0.12, 2, -8.0, -30.0)
	c.apply_torque_impulse(Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * c.mass * 0.8)
	if c.pushes >= 3:
		c.place(c.p, c.h)
		c.pushes = 0
		hud.toast(Loc.t("t_righted"), 3.0)
		Sfx.jingle([392, 523], 0.1)

## left click on foot: a swing that knocks street furniture loose, shoves neighbours and thumps cars
func _punch() -> void:
	if motin != null and motin.busy():                             # (in the riot the swing is the bat's, and it is counted there)
		return                                  # motin._input watches both edges of punch
	if has_bat():
		_bat_swing()
		return
	if _punch_cool > 0.0:
		return
	_punch_cool = 0.38
	player.punch = 0.28
	var dir := Vector2(sin(player.h), cos(player.h))
	if gacha != null and gacha.jam_target(dir)!=null:
		Sfx.beep(180.0,0.12,2,-14.0,-80.0)
		return
	var at: Vector2 = player.p + dir * 0.9
	Sfx.beep(190.0, 0.07, 4, -16.0)
	var hit: Array = props.punch(at, dir)
	if hit[0] > 0:
		police.add_heat(hit[1])
		Sfx.noise(0.15, -11.0)
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down" or not n.visible:
			continue
		if n.p.distance_to(at) < 1.05:
			n.shove(dir * 0.7)
			folk.hurt(n.id, day_n)
			n.home = n.p if not n.still else n.home
			n.bark(Loc.t(Loc.street_voice(n.id, "shove")).pick_random(), 1.8)
			police.add_heat(6.0)
			Sfx.noise(0.1, -12.0)
	for c in cars:
		if c.p.distance_to(at) < c.off + 1.3:
			c.apply_central_impulse(Vector3(dir.x, 0.15, dir.y) * c.mass * 0.5)
			Sfx.beep(90.0, 0.15, 2, -8.0, -25.0)

## At first a hit is a little shove; once Josefa's errand is done (the roast ham, won from Henry's riot) you keep the
## bat he gave you, and the hit is the bat's: out it comes, a swing, and whoever is in front of you goes to the
## ground (the user, 14 November 2026). They get up again in a moment, as from a car.
const BAT_REACH := 1.8
const BAT_LANDS := 0.4                           # seconds into the swing that it gets there (chara.gd BAT_SWING: across the front)
## (the user, 21 Nov 2026: "El golpe con bate estará disponible desde que lo recoges del suelo": from when you pick it
## up at Josefa's, not only once her errand is done)
func has_bat() -> bool:
	return coop or stats.has("bate") or bool(stats.get("menu_done", false))

func _bat_swing() -> void:
	if _punch_cool > 0.0:
		return
	_punch_cool = 0.8
	player.swing_bat()
	if coop and coop_mgr != null:
		coop_mgr.send_bat_swing()
	Sfx.noise(0.2, -17.0)                        # (the whoosh)
	get_tree().create_timer(BAT_LANDS).timeout.connect(_bat_lands)

## Up again after a fall (my idea 3, the user's yes, 30 Nov 2026): with you near, half of them turn round and give
## you a mouthful; the rest put a hand to the small of the back (chara.gd rub_t).
func _after_fall(n) -> void:
	if n.voice == "goat":
		return
	if n.p.distance_to(player.p) < 22.0 and randf() < 0.5:
		var to: Vector2 = player.p - n.p
		n.h = atan2(to.x, to.y)
		n.bark(Loc.speaker(Loc.t(Loc.street_voice(n.id, "risen")).pick_random(), n.voice.ends_with("_f")), 3.2)
	else:
		n.rub_t = n.RUB_FOR

func _hit_line(kind: String, n) -> String:
	var reaction := Loc.street_voice(n.id, "hit")
	if reaction != "hit":
		return Loc.t(reaction).pick_random()
	var key := "hit_both"
	if kind == "car":
		if n.voice.begins_with("old") and randf() < 0.45:
			key = "ouch_old"
		else:
			key = "hit_car" if randf() < 0.55 else "hit_both"
	elif kind == "bat":
		key = "hit_bat" if randf() < 0.55 else "hit_both"
	return Loc.speaker(Loc.t(key).pick_random(), n.voice.ends_with("_f"))

func _bat_lands() -> void:
	if in_car != null or not (phase == "play" or phase == "free"):
		return
	var dir := Vector2(sin(player.h), cos(player.h))
	if gacha != null and gacha.strike(dir):
		return
	var at: Vector2 = player.p + dir * 1.0
	var hit: Array = props.punch(at, dir)
	if hit[0] > 0:
		police.add_heat(hit[1])
		Sfx.noise(0.15, -10.0)
	var floored := 0
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down" or not n.visible:
			continue
		var to: Vector2 = n.p - player.p
		if to.length() > BAT_REACH or to.length() < 0.01 or to.normalized().dot(dir) < 0.25:
			continue
		n.state = "fly"                          # a short flight, and down (the falling is the npc tick's, as for a car)
		n.vel = dir * 3.2 + to.normalized() * 1.2
		n.vy = 3.4
		n.spin = randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0)
		folk.hurt(n.id, day_n)
		if not n.still:
			n.home = n.p
		n.bark(_hit_line("bat", n), 2.2)
		police.add_heat(12.0)
		floored += 1
	if floored > 0:
		Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)    # (the thwack)
		Sfx.noise(0.12, -9.0)
		shake = 0.2
	for c in cars:
		if c.p.distance_to(at) < c.off + 1.5:
			c.apply_central_impulse(Vector3(dir.x, 0.15, dir.y) * c.mass * 0.8)
			Sfx.beep(90.0, 0.18, 2, -6.0, -25.0)
	if coop and coop_mgr != null and bool(coop_mgr.cfg.get("friendly_fire", true)):
		for pid in coop_mgr.peers:
			var pd: Dictionary = coop_mgr.peers[pid]
			if String(pd.get("set", "")) != coop_mgr.my_set_id() or int(pd.get("seat", -1)) >= 0:
				continue
			var p_to: Vector2 = (pd["p"] as Vector2) - player.p
			if p_to.length() <= BAT_REACH and p_to.length() >= 0.01 and p_to.normalized().dot(dir) >= 0.25:
				coop_mgr.send_player_hit(int(pid), dir * 3.2 + p_to.normalized() * 1.2, 3.4, randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0), "bat")
				Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)
				shake = 0.2
		if coop_local != null and coop_local.active:
			if coop_local.hit_from_bat(player.p, dir, 1):
				shake = maxf(shake, 0.2)

const CAR_FIRST := 3.0                           # metres: a car this close is got into, whoever is standing by
var _near_was = null                      # (whom the last look chose: kept while two are as handy as each other)
## how handy somebody at `at` is to talk to: metres away, and up to 1.2 more the further they are from where you face
func _talk_rank(at: Vector2) -> float:
	var to: Vector2 = at - player.p
	var d := to.length()
	if d < 0.05:
		return d
	return d + 0.6 * (1.0 - (to / d).dot(Vector2(sin(player.h), cos(player.h))))

## (the user, 9 Dec 2026: «Todo», Optimización: on foot it went through the town's ~300 neighbours, its cars and the
## painted tags every tick, 0.34 ms of a computer's and ~1.7 of a phone's.) Done one tick in FIND_EVERY (in three on
## a phone): what it found the tick before is still what is near, a 60th of a second later. Done at once when you get
## in or out of a car, or what it found is gone.
const FIND_EVERY := 2
var _find_n := 0
var _find_car := false
func _find_interaction() -> void:
	_find_n += 1
	if _find_n % (3 if OS.has_feature("mobile") else FIND_EVERY) != 0 and (in_car != null) == _find_car 			and (near_npc == null or is_instance_valid(near_npc)) and (near_car == null or is_instance_valid(near_car)) 			and (near_steal == null or is_instance_valid(near_steal.get("car"))):
		return
	_find_car = in_car != null
	near_npc = null
	near_dog = null
	near_car = null
	near_tag = null
	near_steal = null
	if in_car != null:
		return
	if perros != null and not indoors:
		near_dog = perros.near(player.p)
	var bd := 3.2 * 3.2
	var best := INF
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down" or n.has_meta("deluxe_diner") or n.has_meta("gc_guest"):
			continue
		var d: float = n.p.distance_squared_to(player.p)
		if d < 3.2 * 3.2:                # (of several within reach, the one you are turned to: a tester, 26 Dec 2026)
			var rank := _talk_rank(n.p) - (0.25 if n == _near_was else 0.0)
			if rank < best:
				best = rank; bd = d; near_npc = n
	# Traffic moves riders outside npcs. Off duty they're ordinary pedestrians.
	if not indoors and not coop and sitting.is_empty() and not recadera.riding:
		var postman = archivo.post.salva if archivo != null else null
		var contacts := [postman]
		for delivery in recadera.couriers:
			if delivery.rider != null and delivery.spill <= 0.0:
				contacts.append(delivery.rider)
		for person in contacts:
			if not is_instance_valid(person) or not person.visible:
				continue
			var d: float = person.p.distance_squared_to(player.p)
			if d < (3.2 * 3.2 if person == postman else 4.0 * 4.0):
				var rank := _talk_rank(person.p) - (0.25 if person == _near_was else 0.0)
				if rank < best:
					best = rank; bd = d; near_npc = person
	_near_was = near_npc
	if target_npc != null and target_npc.p.distance_squared_to(player.p) < 4.5 * 4.5:
		near_npc = target_npc           # the quest giver wins ties
	if near_npc != null and near_npc != target_npc and eventos != null:
		near_npc = eventos.prefer(near_npc)      # (a shopper beside you at a market stall: its seller; eventos.gd prefer)
	if near_npc != null and near_npc != target_npc:
		# a car right beside you wins over a neighbour to talk to: with somebody close by you could not get in at all
		# (the user, 15 November 2026). Not over the one the story wants you to talk to.
		for c in cars:
			if c.p.distance_squared_to(player.p) < CAR_FIRST * CAR_FIRST:
				near_npc = null
				break
	if gachitas!=null and gachitas.dog_near(player.p) and (near_npc==null or (near_npc!=target_npc and player.p.distance_squared_to(gachitas.dog.p)<bd
			and _talk_rank(gachitas.dog.p)+0.4<_talk_rank(near_npc.p))):      # (not over somebody right in front of you)
		near_npc = null
		near_dog = gachitas.dog.d
	if near_npc==null and not indoors and sitting.is_empty():
		if traffic.brofost.can_chat(player.p):
			near_npc = traffic.brofost.driver
		elif traffic.primo.can_chat(player.p):
			near_npc = traffic.primo.driver
		elif traffic.gaseosas.can_chat(player.p):
			near_npc = traffic.gaseosas.driver
		elif traffic.basuras!=null:
			near_npc = traffic.basuras.nearby(player.p)
	if near_npc == null:
		bd = 16.0
		for c in cars:
			var d2: float = minf(c.p.distance_squared_to(player.p), pow(car_gap(c, player.p) + 2.2, 2.0))      # (by its middle, or right by its body: car_gap)
			if d2 < bd:
				bd = d2; near_car = c
	if near_npc == null and near_car == null:      # a neighbour's car, stopped or crawling, right beside you
		for e in traffic.list + police.cops:
			var tc = e["car"]
			if sabotaje != null and sabotaje.is_lorry(tc):      # (Don Luis's delivery lorry: not to be taken, sabotaje.gd)
				continue
			if stealable(tc, player.p, tc.vel.length()) and not tc.flipped():
				near_car = tc
				near_steal = e
				break
	if near_npc == null and near_car == null:
		near_tag = props.tag_near(player.p, look_sel[11]) if pintadas != null and pintadas.unlocked() else null
	seat_here = {}
	if indoors and world.gruta!=null and inside_of==world.gruta.dentro and not _rest_near().is_empty():
		near_npc = null
		return
	if near_npc!=null and near_npc!=target_npc and near_npc.has_meta("trasgo_guest") and sitting.is_empty():
		var seat := _rest_near() if indoors else Asientos.near(player.p,self,1.14)
		if not seat.is_empty():
			near_npc = null
			seat_here = seat
		return
	# At the day centre a passing neighbour's talk reaches across the tables.
	# Keep the nearby seat available, both in the prompt and on interact.
	if near_npc != null and near_npc != target_npc and sitting.is_empty() \
			and (near_npc.has_meta("centro_dia") or (rondas != null and rondas.at_centre(near_npc))):
		var seat := _rest_near() if indoors else Asientos.near(player.p, self)
		if not seat.is_empty():
			near_npc = null
			seat_here = seat
		return
	if vecinos_patos!=null and vecinos_patos.can_feed() and (near_npc==null or (near_npc!=target_npc and near_npc.has_meta("park_guest") and near_npc.p.distance_to(player.p)>1.3)):
		near_npc = null
		near_dog = null
		near_car = null
		return
	if near_npc == null and near_car == null and near_tag == null and sitting.is_empty() and not indoors and (phase == "play" or phase == "free"):
		seat_here = Asientos.near(player.p, self)     # (seen, but not to be painted until La Chiki has told you)

## How far `at` is from a car's body (0: touching it), by its own outline (car.gd profile: [z0, z1, top, half width] along
## it), not its middle. A tractor's middle is far from its back wheels: from behind it you could not get on (the user,
## 10 Dec 2026: «Por detrás es muy difícil robar un tractor, tienes que poner muy cerca y/o por delante/al lado de él»).
## A car of the traffic close and slow enough to take from where you stand: its body within reach on any side (by its
## outline, car_gap: from behind a tractor as from its side), slowed down below 5 m/s -- a tractor, which never goes
## much faster than you run, even on its way (the user, 10 Dec 2026, «Por detrás es muy difícil robar un tractor»).
const STEAL_GAP := 2.5
func stealable(c, at: Vector2, speed: float) -> bool:
	var slow: float = 7.5 if bool(c.spec.get("tractor", false)) else 5.0
	return speed < slow and (c.p.distance_to(at) < 3.6 or car_gap(c, at) < STEAL_GAP)

func car_gap(c, at: Vector2) -> float:
	var f := Vector2(sin(c.h), cos(c.h))
	var d: Vector2 = at - c.p
	var z := d.dot(f)
	var x := absf(d.dot(Vector2(f.y, -f.x)))
	var z0 := -float(c.spec.get("len", 4.0)) / 2.0
	var z1 := -z0
	var hw := float(c.spec.get("wid", 1.8)) / 2.0
	var prof = c.get("profile")
	if prof is Array and not (prof as Array).is_empty():
		z0 = INF
		z1 = -INF
		hw = 0.0
		for s in prof:
			z0 = minf(z0, float(s[0]))
			z1 = maxf(z1, float(s[1]))
			hw = maxf(hw, float(s[3]))
	return Vector2(maxf(0.0, x - hw), maxf(0.0, maxf(z0 - z, z - z1))).length()

func _key(k: int) -> bool:
	return Input.is_physical_key_pressed(k)

# ================= main loop =================
## which music should be playing, and the sounds of the town
func _update_audio(dt: float) -> void:
	var track := ""
	var db := -10.0
	var fade_out := 0.8
	match phase:
		"intro":
			pass
		"title_in", "press", "title_out", "title":
			track = "entrada"; db = -9.0             # (one of the radio's tunes, a different one each time: ambience.gd)
		"prologue", "creator":                  # (the entry tune is the title's: it stops the moment you choose New game or Continue)
			track = "lofi"; db = -22.0
		"flyover", "cutscene":
			track = "lofi"; db = -20.0
		"boxing":
			track = "fight"; db = -8.0
		"tokken":
			track = "fight"; db = -12.0
		_:
			if police.chasing:                      # the chase track drowns out the radio for as long as it lasts
				track = "chase"; db = -8.0
			elif in_car != null and (dlg != null or _ask != null or phase == "talking"):
				# Keep the dial tuned through the whole exchange, including replies.
				fade_out = 0.1
			elif in_car != null:
				var organ = fiambre.music() if fiambre != null else null      # (the hearse plays organ only: fiambre.gd)
				if organ != null:
					track = organ; db = -14.0
				elif Ambience.station > 0:
					track = "radio_%d" % Ambience.station; db = -14.0
			else:
				track = "lofi"; db = -23.0          # on foot: there to keep you company, not to be listened to
				if zonas != null and zonas.hush():  # (at night in the cemetery, none: only the wind now and then, zonas.gd)
					track = ""
	if recress != null and recress.music()[0] != "" and (phase == "play" or phase == "free" or phase == "talking"):
		track = recress.music()[0] if recress.music()[0] != "none" else ""
		db = recress.music()[1]
	if indoors and inside_of != null and inside_of.get("own_music") == true and (phase == "play" or phase == "free" or phase == "talking"):
		track = ""                              # (a set with loudspeakers of its own plays its own music: the Sala Cavernas, cuevas_dentro.gd)
	if not paused and not map_open:              # (paused, what was playing waits where it was: a new station waits for the end of the pause)
		Ambience.music(track, db, fade_out)
	_terraza_t -= dt
	if _terraza_t <= 0.0:
		_terraza_t = 0.5
		_terraza_d = 999.0
		var ear: Vector2 = player.p
		for t in props.terrazas:
			_terraza_d = minf(_terraza_d, (t["p"] as Vector2).distance_to(ear))
	var in_world: bool = phase in ["play", "free", "talking", "failed", "flyover", "cutscene", "boxing", "ajedrez", "perchos"] and not paused and not map_open
	Ambience.fall(dt, rain, tormenta.hard if tormenta != null else 0.0, sheltered() or (in_car != null and car_cam == 1),
		(in_world or phase == "smoke") and not (indoors and inside_of != null and inside_of.get("own_music") == true))
	Ambience.town(dt, moment, _terraza_d, in_world and not (zonas != null and zonas.hush()))      # (no crickets nor dogs there either)

## The game's tick, timed as a whole while something is timing it (the hitch log, the meter, selftest --tirones):
## tick_us adds up its microseconds, for those that read it.
var tick_us := 0
# Include Android so the first wheel query cannot invalidate a partial town.
# Keep --suelo-temprano as the control for startup and driving tests.
var _late_floor := OS.get_name() in ["Windows", "Linux", "Android"] and not OS.get_cmdline_user_args().has("--suelo-temprano")
var _floor_watch := OS.get_cmdline_user_args().has("--perfil-picos")
var _floor_pass := 0
var _sky_dt := 0.0
func _prime_house_views() -> void:
	if _start.has("p") and world != null and world.lotes != null and world.lotes.districts != null:
		# Before showing the title, use the 3D-disabled loading frames to
		# unpack the area around the church. The worker queue is bounded.
		world.lotes.districts.prime(_title_center)

func _house_views() -> void:
	if world == null:
		return
	var districts = world.lotes.districts if world.lotes != null else null
	var fine: bool = _booted and world.lotes != null and world.lotes.fine_stream
	if districts == null and world.sitios_visuales == null and not fine:
		return
	var current := get_viewport().get_camera_3d()
	# In local co-op the full window stops drawing. Its covering frustum
	# would otherwise force cells outside both of the smaller views.
	if get_viewport().disable_3d and coop and coop_local != null and coop_local.active and is_instance_valid(coop_local._cam1):
		current = coop_local._cam1
	if current == null:
		current = cam
	if current == null:
		return
	# Cuts and vehicle camera changes can happen after the physics tick.
	# Use the same rendered pose for the bars and the rest of the building.
	if fine:
		world.lotes.stream(current.global_position, false, other_cams)
	# Mirrors share the driver's position but face away from the street
	# ahead. Do not register them as players for collision or traffic.
	var views := other_cams
	if (world.sitios_visuales != null or (districts != null and districts._visual)) and is_instance_valid(in_car) and in_car._fp_hide_head:
		views = other_cams.duplicate()
		for mirror in [in_car._mirror_vp, in_car._side_mirror_vp]:
			if is_instance_valid(mirror) and mirror.render_target_update_mode == SubViewport.UPDATE_ALWAYS:
				views.append(mirror.get_camera_3d())
	if world.sitios_visuales != null:
		world.sitios_visuales.follow(current, views,
			districts.destination if districts != null else Vector3.INF, sun)
	if districts == null:
		return
	if not world.lotes._sectors and (not Settings.lean() or sun.shadow_enabled):
		# A shadow caster can be out of shot. Restore every mesh in that case.
		districts.update([Vector3(0, 1000000.0, 0)])
	else:
		districts.follow(current, views)

## The first terrain pass affects only the visual height of feet and tyres. Service it once per
## displayed frame even if multiple physics ticks catch up. Starting early must never drain it.
func _process(_delta: float) -> void:
	if _floor_watch and _floor_pass != MapData.built_runs:
		_floor_pass = MapData.built_runs
		print("floor-pass: ", _floor_pass, " at ", Time.get_ticks_msec(), " ms phase ", phase,
			" roots ", MapData._built_n, " scan_ms ", MapData.built_ms, " cells ", MapData._built.size())
	if _booted:
		# Use the camera for this displayed frame, including interpolation between physics ticks.
		if dlg != null:
			_point_dialog(dlg.get("from"))
		elif _ask != null:
			_point_dialog(_ask.get("speaker"))
		subir.frame()
		# The pool and other open-air sets still see the sun after a door transition.
		Chara.FigureLight.set_outside(phase != "concierto" and sun.shadow_enabled and clock >= SUNRISE and clock < SUNSET
			and (not indoors or (inside_of != null and inside_of.get("al_aire") == true)))
		_house_views()
		if _event_models and _next_fan < vip_crowd.size() and phase in ["play", "free"] and player.p.distance_squared_to(vip.door_out) < 70.0 * 70.0:
			vip_crowd[_next_fan].prepare_appearance()
			_next_fan += 1
	elif not _warming:
		_prime_house_views()
	if not _booted or not MapData.built_holding:
		return
	# Finish the walkable grid under the Android title so an early tap can open the menu.
	var title_budget := 28.0 if OS.get_name() == "Android" else MapData.BUILT_TITLE_MS
	MapData.built_step(title_budget if phase in TITLE_PHASES else MapData.BUILT_PLAY_MS)
	if phase == "title_in" and _title_named and not MapData.built_holding and OS.get_name() == "Android":
		_title_prompt()
	if _breath_log and not MapData.built_holding:
		print("boot: the built squares done under the title (%s): %.0f ms going over the faces, %d squares" % [phase, MapData.built_work_ms, MapData._built.size()])
		print("boot: ground slices %d, longest %.2f ms" % [MapData.built_slices, MapData.built_max_ms])

func _physics_process(delta: float) -> void:
	if prof == null and prof_sum == null:
		_tick_game(delta)
		return
	var t0 := Time.get_ticks_usec()
	_tick_game(delta)
	tick_us += Time.get_ticks_usec() - t0

const OWN_SCREEN := ["taller", "trailer", "paseitos", "perdices", "tenis", "padel", "petanca", "concierto", "roscon", "recuerdos", "olivas", "archivo", "sintrom", "mazo", "coartadas", "rosco", "descansemos",
	"recreo", "muebles", "sobremesa", "pleita", "garaje_casa", "rally", "ladrillazo", "canaston"]

func _tick_game(delta: float) -> void:
	if not _booted:
		return
	if phase in OWN_SCREEN:                      # (a game or a page of its own: the town's rain is not heard there)
		Ambience.fall(minf(delta, 0.05), 0.0, 0.0, false, false)
	if phase=="taller":
		return
	if recadera.riding and not recadera.available():
		recadera.dismount(false)
	if phase == "trailer":
		return
	if diario.tick():
		return
	var dt := minf(delta, 0.05)
	_slow_check(dt)
	_refresh_others()
	if coop_mgr != null and (coop or coop_mgr.is_busy()):
		coop_mgr.tick(dt)
	if phase=="paseitos":
		maximiliano.panel.tick(dt)
		return
	if phase=="perdices":
		vecinos_patos.hunt.tick(dt)
		return
	if phase=="padel":
		tenis.viuda.panel.tick(dt)
		return
	if phase=="tenis":
		tenis.panel.tick(dt)
		return
	if phase=="petanca":
		petanca.panel.tick(dt)
		return
	if phase=="concierto":
		recuerdos.performance().tick(dt)
		return
	if phase=="roscon":
		return
	if phase=="recuerdos":
		recuerdos.panel.tick(dt)
		return
	if phase=="olivas":
		olivas.panel.tick(dt)
		return
	if phase=="coartadas":
		coartadas.panel.tick(dt)
		return
	if phase=="descansemos":
		descansemos.screen_tick(dt)
		return
	if phase=="rosco":
		rosco.screen_tick(dt)
		return
	if phase=="archivo":
		archivo.panel.tick(dt)
		return
	if phase=="sintrom":
		sintrom.panel.tick(dt)
		return
	if phase=="mazo":
		mazo.panel.tick(dt)
		return
	if phase=="recreo":
		inside_of.panel.tick(dt)
		return
	if phase in ["muebles","sobremesa","pleita","garaje_casa"]:
		return
	apartes.tick(dt)                 # (every phase: a scene or a picture may put you or the camera in a set)
	_prof_t = Time.get_ticks_usec()
	hud.tally_pin("pause", paused and menu.visible and menu._skin != "tablon")  # the board has its own slate
	if phase == "rally":
		if rally != null:
			rally.tick(dt)
		return
	if phase == "ladrillazo":       # at LADRILLAZO in the Recress: the town waits, the clock too (ladrillazo.gd)
		if ladrillazo != null:
			ladrillazo.tick(dt)
		return
	if phase == "canaston":         # at CANASTÓN in the Recress: the same (canaston.gd)
		if canaston != null:
			canaston.tick(dt)
		return
	_update_audio(dt)
	if phase == "tokken":           # at a machine in the Recress: the town waits (nothing of it is drawn meanwhile)
		if tokken != null:
			tokken.tick(dt)
		return
	if phase == "ajedrez" or phase == "perchos":          # (ajedrez) a game on the square's board, or of perchos (perchos.gd): the town waits, drawn as it was (each runs itself)
		_weather_tick(dt)
		_advance_clock(dt)          # ...but not the clock: a game of chess is a long one, and can take a whole day (the user, 16 Nov 2026)
		sky_fx.tick(dt, cam.global_position, player.p)
		if lights != null:
			lights.tick(dt, Vector2(cam.global_position.x, cam.global_position.z).lerp(player.p, 0.7))
		return
	_mark("audio")
	_sky_dt += dt
	if not OS.has_feature("mobile") or Engine.get_physics_frames() % 2 == 0:      # (a phone: the clouds and the birds one tick in two)
		sky_fx.tick(_sky_dt, cam.global_position, player.p)
		_sky_dt = 0.0
	_mark("sky")
	if lights != null:
		lights.tick(dt, Vector2(cam.global_position.x, cam.global_position.z).lerp(player.p, 0.7))
	_mark("lights")
	_input_lock = maxf(0.0, _input_lock - dt)
	_dynres()
	if map_open:
		_reset_car_idle()
		_map_nav(dt)
		if not _coop_live_net():
			return
	if paused:
		_reset_car_idle()
		if not _coop_live_net():
			return
	if nadie!=null and nadie.scene!=null:
		# Hold the street while the stand-ins have the camera. The ordinary
		# crowd update would show the real speakers over them every frame.
		_update_camera(dt,player.p,0.0,0.0)
		nadie.animate(dt)
		return
	time += dt
	if world.mill_blades != null:                # (none in a town whose mill is not built)
		world.mill_blades.rotation.z += dt * 0.6
	if phase in TITLE_PHASES:
		if phase != "intro":
			_title_pan = minf(1.0, _title_pan + dt / 3.0)
		var k := smoothstep(0.0, 1.0, _title_pan)       # glide in from high and far to the slow orbit
		var c0: Vector2 = _title_center
		var a := time * 0.12
		# (Matritellus Lite: much closer, inside its fog, which starts at 90 m -- the user, 5 Dec 2026: "se podría hacer
		# más zoom? Que un poco feo ver tanta niebla nada más abrir el juego")
		var radius := lerpf(170.0, 52.0, k) if Settings.lean() else lerpf(430.0, 120.0, k)
		var gy0: float = MapData.height(c0)
		var up := lerpf(90.0, 24.0, k) if Settings.lean() else lerpf(230.0, 55.0, k)
		cam.position = Vector3(c0.x + sin(a) * radius, gy0 + up, c0.y + cos(a) * radius)
		cam.look_at(Vector3(c0.x, gy0 + lerpf(30.0, 6.0, k), c0.y))
		return
	if phase == "flyover":
		_update_dialog(dt)
		var line: int = dlg["i"] if dlg != null else _fly_shots.size() - 1
		if world.lotes != null and world.lotes.districts != null:
			var next_eye: Vector3 = _fly_shots[line + 1][0] if phase == "flyover" and line + 1 < _fly_shots.size() else Vector3.INF
			var next_focus: Vector3 = _fly_shots[line + 1][2] if next_eye.is_finite() else Vector3.INF
			world.lotes.districts.anticipate(next_eye, next_focus)
		if line != _fly_i:
			_fly_i = line
			_fly_t = 0.0
		_fly_t += dt
		var sh: Array = _fly_shots[mini(line, _fly_shots.size() - 1)]
		var g := 1.0 - pow(1.0 - minf(1.0, _fly_t / 9.0), 2.0)
		cam.position = (sh[0] as Vector3).lerp(sh[1], g)
		cam.look_at(sh[2])
		cam_pos = cam.position
		cam_look = sh[2]
		var under := Vector2(cam.position.x, cam.position.z)      # the town carries on underneath
		_update_npcs(dt, Vector2(sh[2].x, sh[2].z))
		traffic.tick(dt, under, false)
		return
	if phase == "prologue" or phase == "selfshot":      # (selfshot: the test run is holding the camera still for a picture)
		return
	if phase == "creator" or phase == "armario":          # the character stands in the street, turning slowly, camera close in front
		# (at the wardrobe, the same: you in front of it, turned to the room, the camera a few steps off towards the door)
		var face: float = _face if phase == "creator" else (float(shop_ropa["face"]) if shop_ropa != null else atan2(casa.wardrobe_front.x,casa.wardrobe_front.y))
		var f := Vector2(sin(face), cos(face))
		var at: Vector2 = player.p
		var side: Vector2 = ((_start["p"] as Vector2) - at).normalized() if phase == "creator" else (shop_ropa.get("side",f.orthogonal()) if shop_ropa != null else f.orthogonal())
		# Q / E, the pad's lower triggers (LT / RT), the right stick, dragging the mouse, or a finger dragged across the
		# character or the right of a touch screen (touch.gd) turn the character
		var turn := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
		if phase == "creator":
			turn += Input.get_joy_axis(Controls.active_pad(), JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(Controls.active_pad(), JOY_AXIS_TRIGGER_LEFT)
		turn += Controls.look_stick().x
		_face_turn += clampf(turn, -1.0, 1.0) * 2.6 * dt
		_face_turn += Touch.take_look().x * 0.012
		if phase == "armario" and hud.probador is Corte:
			hud.probador.frame(dt)
			return
		player.h = face + _face_turn
		MapData.sunk_hold_at = Engine.get_process_frames()      # (on the room's own floor, or a shop's: nobody is set down to a pavement here)
		player.sync()
		player.anim(false, dt, 0.0)
		var eye := at + f * 3.6 + side * 1.1
		var aim := at + Vector2(f.y, -f.x) * 1.75            # aim to the character's screen-right: they stand left of centre, clear of the panel (bigger since 16 Nov 2026)
		if phase=="armario" and shop_ropa==null:
			var room: Dictionary = casa.room_at(at)
			eye = entradas._inside(room,eye)
			if eye.distance_to(at)<2.2:
				var left: Vector2 = entradas._inside(room,at+side*3.4+f*0.45)
				var right: Vector2 = entradas._inside(room,at-side*3.4+f*0.45)
				eye = left if left.distance_to(at)>right.distance_to(at) else right
			aim = at+(eye-at).orthogonal()*0.46
		var floor_y: float = MapData.height(at) if phase == "creator" else (player.global_position.y if shop_ropa != null else MapData.foot(at))
		cam.position = Vector3(eye.x, floor_y + 1.45, eye.y)
		cam.look_at(Vector3(aim.x, floor_y + 1.0, aim.y))
		var feet_at: Vector3 = player.global_position
		if phase == "creator" and hud.ficha != null:
			hud.ficha.frame_camera(cam, feet_at)
		if phase == "armario" and hud.probador != null:
			hud.probador.turn(_face_turn)
		elif not cam.is_position_behind(feet_at):
			hud.creator_turn_at(cam.unproject_position(feet_at), cam.unproject_position(feet_at + Vector3.UP * 1.75))
		if phase == "creator" and not padron.active:     # (not behind the Padrón's sheet: it went with the creator)
			_creator_easel(at, f, eye)
		return
	if phase == "smoke":            # a pitillo: the camera up at the sky while the hours go by (fumar.gd)
		fumar.tick(dt)
		_weather_tick(dt)
		return
	if phase == "cutscene":
		_update_dialog(dt)
		traffic.tick(dt, player.p, false)        # the town goes on behind you (and drives round the two of you)
		player.anim(false, dt, 0.0)
		named["paca"].anim(false, dt, 0.0)
		_cine_camera()
		return
	if phase == "boxing":           # the fight has its own rules and its own camera
		_update_npcs(dt, player.p)
		_weather_tick(dt)
		boxing.tick(dt, Input.is_action_pressed("back") or Input.is_action_pressed("box_guard"))
		if phase != "boxing":       # the result has already restored the camera and player position
			return
		var bd: Vector2 = boxing.direction()
		# behind and above your left shoulder, so you see your own back low in the frame and all of him over it
		var eye: Vector2 = player.p - bd * 2.5 + Vector2(-bd.y, bd.x) * -3.0
		var ring_y: float = MapData.height(player.p)
		var want_pos := Vector3(eye.x, ring_y + 3.5 + boxing.lift, eye.y)
		cam_pos = cam_pos.lerp(want_pos, 1.0 - exp(-6.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
		cam_look = Vector3(player.p.x + bd.x * 1.6, ring_y + 1.2 + boxing.lift, player.p.y + bd.y * 1.6)
		cam.look_at(cam_look)
		cam_yaw = atan2(bd.x, bd.y)
		return
	var frozen: bool = dlg != null or _ask != null or (cartas != null and cartas.writing) or (padron != null and padron.active) or (inventario != null and inventario.open) or phase == "failed" or phase == "ending" or phase == "end" or menu.visible or paused or map_open or (player != null and player.is_knocked()) or comida.blackout or cine_lock or (dron != null and dron.on)      # (the drone up: you stand where you were: dron.gd)
	_mark("start of the tick")
	comida.tick(dt)
	if phase == "play" or phase == "free" or phase == "talking":
		_advance_clock(dt)
	_mark("food and clock")
	if not frozen and phase in ["play","free"] and stats.has("fisico") and int(stats.fisico.day)!=day_n:
		fisico.new_day()
	_sub("")
	if world.coop != null:                       # (the cooperative's gate: Madridejos's)
		world.coop.gate_open = coop or ((phase == "play" or phase == "talking" or phase == "failed") and steps[si].get("gate", false)) or (cierre != null and cierre.gate())      # (the errand of the close: cierre_recao.gd)
		world.coop.tick(dt)
	_sub("coop")
	if phone_call != null and not phone_call["on"] and not frozen:      # how long they will put up with you not answering
		if phone_call.has("left"):
			phone_call["left"] -= dt
			if phone_call["left"] <= 0.0:        # they give up, and try again in an hour (llamadas.gd)
				folk.missed_call(phone_call["npc"])
				hud.toast_warning(Loc.t("t_missed") % llamadas.contact(phone_call).shown_name(), 4.0)
				hud.phone(false)
				var gone: Dictionary = phone_call
				phone_call = null
				if not gone.get("late", false):
					llamadas.missed(gone)
	if phone_call != null and not phone_call["on"]:        # ring ring
		phone_call["ring"] -= dt
		if phone_call["ring"] <= 0.0:
			phone_call["ring"] = 2.4
			if hud.phone_panel != null:
				hud.phone_panel.vibrate()
	_sub("phone")
	var ix := 0.0 if frozen else Input.get_axis("left", "right")
	var iy := 0.0 if frozen else Input.get_axis("back", "forward")
	if (in_car != null or recadera.riding) and not frozen: # gamepad triggers accelerate and brake
		iy = clampf(iy + Input.get_action_strength("accel") - Input.get_action_strength("brake"), -1.0, 1.0)
	var cl := 0.0 if frozen else Input.get_axis("cam_right", "cam_left")
	var swipe: Vector2 = Touch.take_look()          # a finger dragged on the right of a touch screen turns the camera as a mouse does
	if dron != null and dron.on and swipe != Vector2.ZERO:
		dron.look(swipe * Touch.LOOK_PER_PX * Vector2(0.85, 0.7))
	if swipe != Vector2.ZERO and not frozen:
		if in_car != null and car_cam == 1 and not air_cine:
			_fp_yaw = clampf(_fp_yaw - swipe.x * Touch.LOOK_PER_PX * 0.85, -1.25, 1.25)
			_fp_pitch = clampf(_fp_pitch - swipe.y * Touch.LOOK_PER_PX * 0.7, -0.35, 0.45)
		elif foot_fp():
			cam_yaw -= swipe.x * Touch.LOOK_PER_PX * 0.85
			_fp_pitch = clampf(_fp_pitch - swipe.y * Touch.LOOK_PER_PX * 0.7, -1.2, 1.1)
		else:
			cam_yaw -= swipe.x * Touch.LOOK_PER_PX
			cam_pitch = clampf(cam_pitch + swipe.y * Touch.LOOK_PER_PX * 0.8, -0.3, 1.5)
		_look_idle = 0.0
	var stick := Controls.look_stick()
	if stick != Vector2.ZERO and not frozen:        # right stick: look around
		if in_car != null and car_cam == 1 and not air_cine:
			_fp_yaw = clampf(_fp_yaw - stick.x * 2.4 * dt, -1.25, 1.25)
			_fp_pitch = clampf(_fp_pitch - stick.y * 1.5 * dt, -0.35, 0.45)
		elif foot_fp():
			cam_yaw -= stick.x * 2.6 * dt
			_fp_pitch = clampf(_fp_pitch - stick.y * 1.6 * dt, -1.2, 1.1)
		else:
			cam_yaw -= stick.x * 2.8 * dt
			cam_pitch = clampf(cam_pitch + stick.y * 1.8 * dt, -0.3, 1.5)
		_look_idle = 0.0

	# --- player / car ---
	var speed := 0.0
	var ph := 0.0
	_sub("input")
	if recadera.riding:
		if entreno_moto.countdown>0 or mending!=null:
			recadera.tick(dt,0.0,0.0,true)
		else:
			recadera.tick(dt, iy, -ix, frozen or Input.is_action_pressed("handbrake"))
			_ride_town()
		speed = recadera.speed
		if recadera.riding and recadera.riding.motor:
			hud.speed_slot.visible = not foot_fp() and not hud._split_hud
			hud.gauge.value = speed * 3.6
			hud.gauge.refresh()
		ph = player.h
		_fp_moving = false
		_look_idle += dt
		if _look_idle > 1.2:
			cam_yaw = lerp_angle(cam_yaw, ph, 1.0 - exp(-4.0 * dt))
	elif in_car != null:
		var c = in_car
		if _nitro_latch and (c.burnt or c.nitro <= 0.0 or not c.spec.has("turbo")):
			_nitro_latch = false                     # (a tap on a phone's Turbo lasts till the bottle is empty)
		c.turbo = not frozen and c.spec.has("turbo") and (Input.is_action_pressed("run") or _nitro_latch)
		if mending != null:                      # up on the jack: hands off
			iy = 0.0
			ix = 0.0
			cl = 0.0
		_autopilot_tick(dt, iy != 0.0 or ix != 0.0 or Input.is_action_pressed("handbrake"))
		_drive_car(c, dt, iy, -ix + cl, frozen or mending != null or Input.is_action_pressed("handbrake"))
		_turbo(c, dt)
		hud.speed_slot.visible = (car_cam == 0) and not hud._split_hud     # the dial only with the camera behind the car: not from the driver's seat (the dashboard has its own) nor with the cinematic one (the user, 29 Nov 2026)
		player.p = c.p
		ph = c.h
		speed = c.vel.length()
		var rev: bool = c.vel.dot(Vector2(sin(c.h), cos(c.h))) < -1.5
		if _look_idle > 1.2:       # the chase camera swings back behind the car once you stop looking around
			cam_yaw = lerp_angle(cam_yaw, c.h + (PI if rev else 0.0), 1.0 - exp(-(2.0 if rev else 4.0) * dt))
		hud.gauge.value = speed * 3.6
		hud.gauge.refresh()
		if c.flipped() and not c.flip_told:
			c.flip_told = true
			hud.toast_warning(Loc.t("t_flipped"), 4.0)
		_look_idle += dt
		# stationary in vehicle > 5 s: hide gameplay HUD, and on non-touch show all vehicle controls
		var car_parked: bool = not frozen and not hud_hidden and (phase == "play" or phase == "free") and mending == null and autopilot == null and phone_call == null and _standby_calm() and absf(iy) < 0.05 and absf(ix) < 0.05 and not Input.is_action_pressed("handbrake") and not c.turbo and speed < 0.35
		if car_parked:
			_car_idle_t += dt
			if not _car_idle_on and _car_idle_t >= CAR_IDLE_SECS:
				_car_idle_on = true
				hud.set_car_idle(true, c.spec.has("turbo"), _has_autopilot(c))
		else:
			_reset_car_idle()
	elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
		var rc = coop_mgr.riding_as_passenger
		if not is_instance_valid(rc):
			coop_mgr.exit_passenger()
		else:
			player.p = rc.p
			ph = rc.h
			speed = rc.vel.length()
			if _look_idle > 1.2:
				cam_yaw = lerp_angle(cam_yaw, rc.h, 1.0 - exp(-4.0 * dt))
			_look_idle += dt
	elif escenas != null and escenas.walks_you():      # a scene walking you somewhere (escenas.gd): its legs, not yours
		escenas.lead(dt)
		ph = player.h
	elif tobogan.riding() and not player.is_knocked():      # up a park's slide and down it (tobogan.gd)
		if frozen:                               # (the pause, a talk: by its foot already, so that a game saved there is not left inside the tower)
			tobogan.stop()
		else:
			tobogan.lead(dt)
		ph = player.h
	elif player.is_knocked():
		if tobogan.riding():
			tobogan.stop()
		player.knock_tick(dt, land_dust)
		ph = player.h
	else:
		cam_yaw += cl * 2.2 * dt
		var move_in := Vector2.ZERO if frozen else Input.get_vector("left", "right", "back", "forward", 0.25)
		var walk_yaw := cam_yaw
		if view_fixed:                           # a camera of its own: the screen's up, down and sides (see view_fixed)
			if move_in.length() < 0.2 or _walk_in.dot(move_in.normalized()) < 0.5:
				_walk_yaw = view_yaw()
				_walk_in = move_in.normalized() if move_in.length() >= 0.2 else Vector2.ZERO
			walk_yaw = _walk_yaw
		var f := Vector2(sin(walk_yaw), cos(walk_yaw))
		var mv := f * move_in.y + Vector2(-f.y, f.x) * move_in.x      # (-f.y, f.x) is screen-right
		var moving := mv.length() > 0.0
		if not sitting.is_empty():               # on a bench (asientos.gd): the stick or a key gets you up, nothing else moves you
			if moving or not (phase == "play" or phase == "free" or phase == "talking"):
				stand_up()
			else:
				mv = Vector2.ZERO
		if moving:
			if Controls.pad:                     # on a pad the stick says how fast: a little is a stroll, all the way is a run (no button)
				speed = stick_speed(minf(1.0, mv.length()))
			else:                                # (a key is all or nothing: there, running is its own key)
				speed = 9.0 if Input.is_action_pressed("run") else 5.2
			speed = fisico.pace(speed)           # (stamina: up to a tenth faster at a run, fisico.gd)
			if mostrador != null:
				speed *= mostrador.speed()       # (a coffee in you: a quarter faster for a day, mostrador.gd)
			mv = mv.normalized()
		var step_back := _talk_step(dt)          # a talk begun nose to nose: a step back from them (_talk_camera)
		if step_back != Vector2.ZERO:
			mv = step_back
			speed = TALK_STEP_SPEED
			moving = true
		if comida.faint != null:                 # stuffed to fainting: the legs go where they like, and now and then from under you
			var reel: Array = comida.stagger(mv, speed, dt)
			mv = reel[0]
			speed = reel[1]
			moving = mv != Vector2.ZERO and not comida.down()
		if motin != null and motin.floored():                      # knocked down in the riot: nowhere to go until you are up
			mv = Vector2.ZERO
			speed = 0.0
			moving = false
		if moving and step_back == Vector2.ZERO:     # (the step back in a talk is taken facing them)
			player.h = lerp_angle(player.h, atan2(mv.x, mv.y), 1.0 - exp(-14.0 * dt))
		if pool_visit != null and pool_visit.travel(mv, speed, dt):
			moving = false
			speed = 0.0
		elif sitting.is_empty():
			_ride_car()                          # standing on a car that moves: it carries you
			var run_start: Vector2 = player.p
			player.walk(mv, speed)               # real collisions: slides along walls, cars and trees
			if moving and speed>=8.0 and step_back==Vector2.ZERO and not frozen:
				fisico.distance(run_start.distance_to(player.p),fisico.RUN)
			_ride_keep()
		else:
			player.p = sitting["p"]
			player.h = float(sitting["h"])
		if Input.is_action_pressed("handbrake") and not frozen:
			player.hop_more(dt)                  # (held: the jump goes higher)
		if lean_push:                            # (only those within 12 m, listed every 8 ticks: all 309 every tick were a phone's 1 ms)
			_push_t -= 1
			if _push_t <= 0:
				_push_t = 8
				var at_p: Vector2 = player.p
				_push_near = npcs.filter(func(o): return not o.away and o.p.distance_squared_to(at_p) < 144.0)
		for n in (_push_near if lean_push else npcs):
			if not is_instance_valid(n) or n.away or n.state == "fly" or not sitting.is_empty():      # (one on the list may have gone since)
				continue
			var dv2: Vector2 = player.p - n.p
			var d3 := dv2.length()
			if d3 < 0.85 and d3 > 0.0:
				if pool_visit!=null and n.has_meta("natacion"):
					continue # Water traffic yields without pushing the player through lane ropes.
				player.p = n.p + dv2 / d3 * 0.85
		ph = player.h
		player.sync()
		player.anim(moving, dt, speed)
		if pool_visit != null:
			pool_visit.pose(dt)
		_fp_moving = moving
		if player.step_foot != 0:
			_run_dust(player.step_foot)
		_foot_idle_tick(dt, moving, frozen)      # (standing still: standby, as in a car)
		comida.pose(player)
		if motin != null:
			motin.pose(player)
		near_flower = -1                         # (a saffron flower underfoot: taken just by walking over it, the one thing that is)
		if lean_flores and (_flower_t <= 0 or _flower_n != flowers.size()):      # (those within 15 m, listed every 8 ticks)
			_flower_t = 8
			_flower_n = flowers.size()
			_flower_near.clear()
			for i in range(flowers.size()):
				if flowers[i]["p"].distance_squared_to(player.p) < 225.0:
					_flower_near.append(i)
		_flower_t -= 1
		for i in (_flower_near if lean_flores else range(flowers.size())):      # (the distance first: whether it is there, for every flower every tick, was dear)
			if flowers[i]["p"].distance_squared_to(player.p) < 1.6 and not flowers[i].get("gone", false) and _flower_there(i):
				near_flower = i
				break
		if near_flower >= 0 and (phase == "play" or phase == "free") and dlg == null and _ask == null:
			_take_flower(near_flower)
	# --- the doors into a place with a set of its own (the V.I.P., the Recress, the Papelería Rocas): a green arrow
	# before each, and stepping on it takes you in, or back out (entradas.gd). (The V.I.P.'s door still swings open.)
	_sub("player move")
	_mark("player and car")
	_sub("")
	_door_cool -= dt
	if vip != null:
		vip.tick(dt, in_car == null and not indoors and player.p.distance_to(vip.door_out) < 5.5)
	_sub("vip")
	entradas.tick(dt)
	_sub("entradas")
	if zonas != null:
		zonas.tick(dt)
	_sub("zonas")
	if viaje != null:
		viaje.tick(dt)
	_sub("viaje")
	_mark("doors and arrows")
	_sub("")
	var pp: Vector2 = player.p
	var map_p: Vector2 = ((inside_of if inside_of != null else vip).out_spawn) if indoors else pp      # where you are as far as the map is concerned
	_update_npcs(dt, pp)
	if prof_sub != null:
		_cat_to("")
	_sub("_update_npcs")
	_mark("neighbours")
	_sub("")
	if (phase == "play" or phase == "talking" or phase == "free") and not indoors:
		var stopped: bool = (recress != null and recress.cine) or mending != null or (frozen and not (cine_lock and dlg == null and not menu.visible))      # (in a scene the town goes on, except the Recress street scenes and inside a garage)
		police.tick(dt, pp, in_car.vel if in_car != null else Vector2.ZERO, in_car, stopped, iy != 0.0)
		_sub("police")
		traffic.tick(dt, pp, stopped)
		_sub("traffic")
		_mark("traffic")
		_sub("")
		_mark("police")
		_sub("")
		tow.tick(dt, pp, stopped)
		_sub("tow")
		_duty_hits()
		_sub("_duty_hits")
		_weekly_call()
		_sub("_weekly_call")
		_mark("tow")
		_sub("")
	_garages_tick(dt, pp)
	_sub("_garages_tick")
	_protest_tick(dt, pp)
	_sub("_protest_tick")
	_recall_tick(dt)
	_sub("_recall_tick")
	if asuntos!=null: asuntos.phone()
	llamadas.tick(dlg == null and not menu.visible and (not indoors or (casa != null and inside_of == casa)) and not cine_lock and (phase == "play" or phase == "free") and comida.faint == null and not (motin != null and motin.busy()) and not (juani != null and juani.hunting()))      # (at home the phone rings too: you wake up in your room, and Tía Paca rings)
	_sub("llamadas")
	if cartas != null:
		cartas.tick(dt)                          # (letters: the clerks' shifts, and the calls of the ones that have arrived)
		_sub("cartas")
	_autosave_tick()
	_sub("_autosave_tick")
	_mark("garages, calls")
	_sub("")
	marcas.tick(dt, pp)
	_sub("marcas")
	_mark("mission markers")
	_sub("")
	if pickups != null:
		pickups.tick(dt, pp)
		_sub("pickups")
	if tomasa != null:
		tomasa.tick(dt, pp)
		_sub("tomasa")
	if pili != null:
		pili.tick(dt, pp)
		_sub("pili")
	if luto != null:
		luto.tick(dt)
		_sub("luto")
	if fiesta != null:
		fiesta.tick(dt)
		_sub("fiesta")
	if pecados != null:
		pecados.tick(dt)
	if eventos != null:
		eventos.tick(dt)
		_sub("eventos")
	if fondo_casa != null:
		fondo_casa.tick(dt)
		_sub("fondo_casa")
	if trabajos != null:
		trabajos.tick(dt, pp)
		_sub("trabajos")
	_tick_shopkeepers(dt)
	if koke != null:
		koke.tick(dt)
		_sub("koke")
	if xandro != null:
		xandro.tick(dt)
		_sub("xandro")
	if eco != null:
		eco.tick(dt)
		_sub("eco")
	if plataforma != null:
		plataforma.tick(dt)
		_sub("plataforma")
	if juani != null:
		juani.tick(dt)
		_sub("juani")
	if careta != null:
		careta.tick(dt)
		_sub("careta")
	if trapos != null:
		trapos.tick()
	if universidad!=null:
		universidad.tick(dt)
	if mazo!=null:
		mazo.tick(dt)
	if sintrom!=null:
		sintrom.tick(dt)
	if archivo!=null:
		archivo.tick(dt)
	if vecinos_patos!=null:
		vecinos_patos.update_post()
	if olivas!=null:
		olivas.tick()
	if autos!=null: autos.tick()
	if coartadas!=null: coartadas.tick(dt)
	if rosco!=null: rosco.tick(dt)
	if descansemos!=null: descansemos.tick(dt)
	if cierre!=null: cierre.tick(dt)
	if epilogo!=null: epilogo.tick(dt)
	if recuerdos!=null:
		recuerdos.tick(dt)
	if camara != null:
		camara.tick(dt)
		_sub("camara")
	if dron != null:
		dron.tick(dt)
		_sub("dron")
	if apuestas != null:
		apuestas.tick(dt)
		_sub("apuestas")
	if tenis != null:
		tenis.tick(dt)
		_sub("tenis")
	if tiburcia!=null:
		tiburcia.tick(dt)
	if sopiss_gente != null:
		sopiss_gente.tick(dt, pp)
		_sub("sopiss_gente")
	if azafran != null:
		azafran.tick(dt, pp)
		_sub("azafran")
	if semaforos != null:
		semaforos.tick(dt)
		_sub("semaforos")
	if recress != null:
		recress.tick(dt, pp)
	_sub("recress")
	_mark("side lines")
	_sub("")
	if sabotaje != null:
		sabotaje.tick(dt, pp)
	_sub("sabotaje")
	_mark("sabotage")
	_sub("")
	if cacas != null:
		cacas.tick(dt, pp)
		_sub("cacas")
	if motin != null:
		motin.tick(dt, pp)
	_sub("motin")
	if feliciano != null:
		feliciano.tick(dt)
		_sub("feliciano")
	if foski != null:
		foski.tick(dt)
		_sub("foski")
	if pochi != null:
		pochi.tick(dt)
		_sub("pochi")
	if vasile != null:
		vasile.tick(dt)
		_sub("vasile")
	if rufiano != null:
		rufiano.tick(dt)
		_sub("rufiano")
	paseos.tick(dt)
	if venancio!=null: venancio.tick(dt)
	if fondo_casa!=null: fondo_casa.monedero.tick(dt)
	if mostrador!=null and mostrador.chelo!=null: mostrador.chelo.tick(dt)
	_sub("paseos")
	if entreno_moto.active:
		entreno_moto.tick(self, dt, frozen)
	if pandillas:
		pandillas.tick(dt)
		_sub("pandillas")
	if ruta != null:
		ruta.tick(dt)
		_sub("ruta")
	if perros != null:
		perros.tick(dt)
		_sub("perros")
	if rondas != null:
		rondas.tick(dt)
		_sub("rondas")
	derrape.tick(dt, pp)
	_sub("derrape")
	limite.tick(dt, pp, frozen or indoors or not (phase == "play" or phase == "free"))
	_sub("limite")
	_mark("garages, missions")

	# --- day steps ---
	if side != null and (phase == "play" or phase == "free") and not frozen:
		_side_tick(dt, pp)

	if target_follow != null:
		if is_instance_valid(target_follow) and target != null:
			target = target_follow.p
		else:
			target_follow = null
	if phase == "play" and side == null:
		var s: Dictionary = steps[si]
		if s["type"] == "talk":
			target = _talk_target(s)
		elif s["type"] == "goto" and _step_flag == "" and (indoors if s.get("inside", false) else _stayed(target != null and pp.distance_to(target) < 7.5, dt)):      # (through a shop's door is arriving; a circle in the street wants two seconds)
			_arrive()
		elif s["type"] == "sign" and firmas != null and dlg == null:
			if _now_h() >= float(firmas["until"]):
				_firmas_late()
			else:
				_firmas_agenda_hint()
		elif s["type"] == "deliver":
			timer -= dt
			var t := maxf(0.0, timer)
			hud.timer_slot.countdown(int(t), t < 20.0, HudS.Indicator.Kind.OIL, bottles)
			if t < 10.0 and int(t) != int(t + dt):
				Sfx.beep(880.0, 0.07)
			if _stayed(pp.distance_to(target) < 8.0, dt):
				_arrive()
			elif timer <= 0.0:
				_fail("time")

	_mark("story step")
	_passenger_tick(dt)
	_weather_tick(dt)
	_mark("weather")
	# --- GPS + guide arrow ---
	var guide = _guide_target()
	_route_t -= dt
	if _route_t <= 0.0:
		_route_t = 0.5
		if guide != null:
			MapData.set_route_target(guide)
			MapData.update_route(map_p)
		else:
			MapData.clear_route()
	if track_pick == "pin" and guide != null and (guide as Vector2).distance_to(pp) < 7.0:
		map_pin = null                           # (there: the marker is taken away)
		track_pick = "none"
		select_mission("none")
		hud.toast(Loc.t("t_pin_there"), 3.0)
		guide = null
	arrow.visible = guide != null and (phase == "play" or side != null or track_pick.begins_with("giver:") or track_pick in ["pin","casa","palmos"]) and not indoors and dlg == null and not cine_lock and not hud_hidden and not _car_idle_on and not foot_fp()      # (not while somebody is talking, nor in a scene, nor when deselected on map, nor when HUD hidden / parked idle)
	if palmos!=null and palmos.inspection:
		arrow.hide()    # The guide floats between the camera and the archive sign during choices.
	if porton.farewell>0.0:
		porton.farewell = maxf(0.0,porton.farewell-dt)
		if in_car==paca_car and named.paca.is_barking() and pp.distance_to(named.paca.p)<10.0:
			arrow.hide()    # Leave the line over her head readable from the van.
	if guide != null:
		# Straight at the place itself, walls or no walls: the minimap already shows the streets (the user, 15 November
		# 2026; it used to point down the next street of the route, nose up to the sky)
		var aim: Vector2 = guide
		var left: float = (guide as Vector2).distance_to(pp)
		var close: float = clampf(1.0 - (left - 8.0) / 30.0, 0.0, 1.0)       # 0 a street away .. 1 on top of it
		var beat: float = 4.2 + close * 5.0                                  # it gets excited as you arrive
		_arrow_beat += dt * beat                 # (sin(time * beat) jumped about whenever `beat` changed, that is, whenever you moved)
		arrow.position = Vector3(pp.x, _feet_y() + (4.1 if in_car != null else 2.75) + absf(sin(_arrow_beat)) * (0.22 + close * 0.2) * (1.0 if in_car != null else 0.5), pp.y)
		arrow_body.rotation.y = lerp_angle(arrow_body.rotation.y, atan2(aim.x - pp.x, aim.y - pp.y), 1.0 - exp(-8.0 * dt))
		# Its nose at a point a metre above the place, from where the arrow floats: nearly level a street away, and never
		# at the ground in front of you (it tipped 54 degrees down from 8 m off, at a spot two metres ahead; the user,
		# 25 Nov 2026: "que apunte como un metro más arriba del objetivo, a veces sale mirando hacia el suelo")
		var nose: float = clampf(atan2(_feet_y() + (4.1 if in_car != null else 2.75) - (MapData.height(aim) + 1.0), maxf(left, 0.5)), -0.6, 1.1)
		arrow_body.rotation.x = lerpf(arrow_body.rotation.x, nose + sin(_arrow_beat) * 0.05, 1.0 - exp(-6.0 * dt))
		arrow_body.rotation.z = sin(_arrow_beat * 0.5) * 0.1
		var pulse: float = 1.0 + 0.1 * sin(_arrow_beat * 2.0)
		arrow_body.scale = Vector3(1.5 / pulse, 1.5, 1.5 * pulse) * (0.72 if in_car != null else 0.34)        # (at the wheel: smaller and half seen through, out of the way of the road)
		arrow_far.scale = Vector3.ONE * (1.0 if in_car != null else 0.55)       # (its distance, in proportion)
		arrow_far.position.y = -1.25 if in_car != null else -0.62
		arrow_mat.set_shader_parameter("hurry", close)
		arrow_mat.set_shader_parameter("see", 0.5 if in_car != null else 1.0)
		arrow_rim.albedo_color.a = 0.45 if in_car != null else 1.0
		arrow_far.text = ("%d m" % int(round(left / 5.0) * 5.0)) if left >= 12.0 and not (autos!=null and autos.driving and koke.said()!="") and not (sencillo!=null and sencillo.speaking()) else ""      # (on top of it: the arrow pointing down says enough)

	_mark("route and arrow")
	var real_dt: float = minf(delta / maxf(Engine.time_scale, 0.05), 0.05)
	if escenas != null:
		escenas.tick(real_dt)                    # (after everybody has moved: its camera, and who stands where it says)
		if porton.van!=null: porton.animate()
	_update_air_cine(real_dt)
	_update_camera(real_dt if (air_cine or car_cam == 2) else dt, pp, speed, cl)
	if coop and coop_local != null and coop_local.active:
		coop_local.tick(dt)
	_fp_body(_fp_drawn)
	_fp_ui(_fp_drawn, dt)
	_mark("camera")

	# --- HUD ---
	_find_interaction()
	_mark("what is near")
	var rest := _rest_near()
	var pr := ""
	var activity = _activity_here() if not frozen else null
	var activity_prompt := false
	var seat_prompt := false
	var bed_prompt := false
	if not frozen:
		if in_car != null:
			pr = Loc.t("p_out") if speed < 3.0 else ""
			if zonas != null and zonas.here() != null:             # (zonas) stopped before a zone's gate: the button takes you through, and the
				pr = zonas.prompt()              #  prompt does not fade with the parked car's HUD
				_reset_car_idle()
			elif viaje != null and viaje.here() != null:           # (viaje) and before a gate to another town
				pr = viaje.prompt()
				_reset_car_idle()
			if mending != null:
				pr = Loc.t("p_mending")
			elif gasolina != null and gasolina.at != null:
				pr = gasolina.prompt(in_car)
			elif at_garage:
				var sp := _service_price(in_car)
				if police.chasing:
					pr = Loc.t("paint_escape")
				elif at_shop.has("garage"):
					pr = Loc.t("paint_here")%sp if in_car.hp<in_car.spec.hp else Loc.t("paint_bike")
				else:
					pr = Loc.t("p_repair") % sp if money >= sp else Loc.t("p_repair_tab") % [sp, money]
			elif in_car.hp < in_car.spec["hp"] or police.heat > 0.0 or police.chasing:
				for gar in garages:              # at the door with a dented or wanted car: they do not work in the street
					if pp.distance_to(gar.mouth) < 16.0 and not gar.holds(pp, 0.0):
						pr = Loc.t("p_garage_in")
		elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
			pr = Loc.t("coop_exit_car")
		elif not sitting.is_empty():             # sat on a bench: up
			pr = sobremesa.prompt() if sobremesa!=null and sobremesa.seated() else Loc.t("p_levantarse")
		elif tobogan.riding():
			pr = ""
		elif tobogan.can():
			pr = Loc.t("p_tobogan")
		elif recuerdos!=null and recuerdos.breakfast.near():
			pr = Loc.t("na_cake")[0]
		elif recuerdos!=null and recuerdos.street!=null and recuerdos.street.watching:
			pr = Loc.t("na_leave")
		elif recuerdos!=null and recuerdos.concert.at_door():
			pr = recuerdos.concert.prompt()
		elif recuerdos!=null and recuerdos.round_kids!=null and recuerdos.round_kids.near():
			pr = Loc.t("nc_kids")
		elif recuerdos!=null and recuerdos.market!=null and recuerdos.market.near_index()>=0:
			pr = recuerdos.market.prompt()
		elif recuerdos!=null and recuerdos.balcony!=null and recuerdos.balcony.can_watch():
			pr = Loc.t("na_leave" if recuerdos.balcony.watching else "na_watch")
		elif recuerdos!=null and recuerdos.parade!=null and not recuerdos.parade.sweet().is_empty():
			pr = Loc.t("na_sweet")
		elif recuerdos!=null and recuerdos.street!=null and recuerdos.street.can_watch():
			pr = Loc.t("na_watch_street")
		elif recuerdos!=null and recuerdos.at_post():
			pr = Loc.t("na_post")
		elif asuntos!=null and asuntos.here():
			pr = asuntos.prompt()
		elif palmos!=null and palmos.here():
			pr = palmos.prompt()
		elif universidad!=null and universidad.here():
			pr = universidad.prompt()
		elif autos!=null and autos.here()!="":
			pr = autos.prompt()
		elif olivas!=null and olivas.at_shop():
			pr = Loc.t("ol_shop")
		elif cierre!=null and cierre.here()!="":      # (a piece of the Eufrasia's left at your door: cierre_muebles.gd)
			pr = cierre.prompt()
		elif epilogo!=null and epilogo.here()!="":      # (the sign on your back wall, and the two pigs: epilogo.gd)
			pr = epilogo.prompt()
		elif archivo!=null and archivo.here()!="":
			pr = archivo.prompt()
		elif sintrom!=null and sintrom.here()!="":
			pr = sintrom.prompt()
		elif zonas != null and zonas.here() != null:               # (zonas) before a zone's gate on foot
			pr = zonas.prompt()
		elif viaje != null and viaje.here() != null:               # (viaje) before a gate to another town, or at a shelter its bus stops at
			pr = viaje.prompt()
		elif recress != null and recress.shop_near(pp) != null:
			pr = Loc.t("p_rec_poster")
		elif recress != null and recress.at_hit_vip(pp):
			pr = Loc.t("p_hit_vip")
		elif recress != null and recress.at_ladrillazo(pp):
			pr = Loc.t("p_ladrillazo")
		elif recress != null and recress.at_canaston(pp):
			pr = Loc.t("p_canaston")
		elif recress != null and recress.at_rally(pp):
			pr = Loc.t("r9_play")
		elif recress != null and (recress.can_play(pp) or recress.at_machine(pp)):
			pr = Loc.t("p_rec_play")
		elif pickups != null and pickups.near(pp) != null:
			pr = pickups.prompt(pickups.near(pp))
		elif near_flower >= 0 and in_car == null:
			pr = Loc.t("p_coger") % Loc.t("inv_n_azafran")
		elif fondo_casa != null and fondo_casa.atm_near(pp) != null:
			pr = fondo_casa.atm_prompt()
		elif gacha != null and gacha.near(pp) != null:
			pr = gacha.prompt()
		elif entradas.exit_here() != null:
			pr = Loc.t("p_salir")
		elif entradas.enter_here() != null:
			pr = entradas.enter_text()           # ("Entrar", or the place's own word: «Entrar a misa»; Pretil, entradas.gd)
		elif entradas.shut_here() != null:     # (entradas) at the door of a shut shop: "Cerrao. Vuelve más tarde"
			pr = entradas.shut_text()
		elif garaje_casa.buying()!="":
			pr = Loc.t("gar_view")%garaje_casa.title(garaje_casa.buying())
		elif _can_dress():
			pr = Loc.t("p_armario")
		elif mazo!=null and mazo.near():
			pr = mazo.prompt()
		elif trapos != null and trapos.near():
			pr = Loc.t("trapos_inspect")
		elif muebles!=null and muebles.near>=0:
			pr = muebles.prompt()
		elif ajedrez != null and ajedrez.on_board(pp):               # (ajedrez) on the square's chessboard: a game
			pr = Loc.t("p_aj_play")
		elif activity != null:
			activity_prompt = true
			if activity==vecinos_patos:
				pr = Loc.t("caza_puesto")
			elif activity==recuerdos:
				pr = Loc.t("chema_llamar")
			elif activity==petanca:
				pr = Loc.t("arturito_llamar")
			elif activity==apuestas:
				pr = Loc.t("cuartos_join" if apuestas.at_ground() else "cuartos_phone")
			elif activity==xandro:
				pr = Loc.t("race_join" if xandro.at_garage() else "race_phone")
			else:
				pr = Loc.t("ol_game" if activity==olivas else "rank_start")
		elif near_npc != null:
			pr = Loc.t("p_talk")                 # (who it is you can see: the tag hangs over their head)
		elif vecinos_patos!=null and vecinos_patos.can_feed():
			pr = Loc.t("p_patos")
		elif near_dog != null:
			if gachitas!=null and near_dog.root==gachitas.dog:
				pr = Loc.t("gc_pat")
			else:
				pr = Loc.t("p_feed") if (perros != null and perros.can_feed(near_dog)) else Loc.t("p_pet")
		elif near_car != null:
			if coop and coop_mgr != null and coop_mgr.car_has_remote_driver(near_car):
				pr = Loc.t("coop_ride_along")
			elif near_steal != null or (cuartel_coche != null and near_car == cuartel_coche.car) \
					or ((traffic.brofost.parked(near_car) or traffic.primo.parked(near_car) or traffic.gaseosas.parked(near_car) or (near_car == toti_movil and not toti_movil.taken)) and not near_car.flipped()):
				pr = Loc.t("p_steal")
			else:
				pr = Loc.t("p_push") % (near_car.pushes + 1) if near_car.flipped() else Loc.t("p_drive")
		elif near_tag != null:
			pr = Loc.t("p_paint")
		elif not rest.is_empty() and not rest.get("bed",false):
			pr = Loc.t("pelu_silla" if rest.has("salon") else "p_sentarse")
			if indoors and inside_of!=null and inside_of.has_method("table_index"):
				pr = Loc.t("mesa_sit")%Loc.t(["mesa_cartas","mesa_domino","mesa_bingo"][inside_of.table_index(rest.p)])
			seat_prompt = true
		elif _can_nap(rest):
			pr = Loc.t("p_nap") if _nap_ready() else Loc.t("p_nap_wait") % _nap_when()
			bed_prompt = rest.get("bed",false)
		elif muebles!=null and muebles.can_decorate():
			pr = Loc.t("mob_decor_prompt")
	var about = null                             # who or what the prompt is about: a neighbour, a car... or nobody but you
	if not frozen and in_car == null and (gacha == null or gacha.near(pp) == null) and not (ajedrez != null and ajedrez.on_board(pp)) and entradas.enter_here() == null and entradas.exit_here() == null and entradas.shut_here() == null:     # (at a door or gumball machine or chessboard, prompt is about that)
		if near_npc != null:
			about = near_npc
		elif near_dog != null:
			about = near_dog["root"]
		elif near_car != null:
			about = near_car
	if asuntos!=null and asuntos.here():
		pr = asuntos.prompt()
		about = null
	if palmos!=null and palmos.here():
		about = null # Cord action under the player, never across a neighbour's aside.
	if motin != null and motin.busy():                             # (in the riot there is nothing to press but the bat)
		pr = ""
		about = null
	if not frozen and sabotaje != null and sabotaje.can_act():
		pr = sabotaje.prompt()
		about = null
	var buy_tab: bool = not frozen and in_car == null and tomasa != null and tomasa.can_buy()
	if buy_tab:
		pr = tomasa.buy_prompt()
		about = null
	var buy_ev: bool = not frozen and in_car == null and not buy_tab and eventos != null and eventos.can_buy()      # (an event's thing for sale: eventos.gd)
	if buy_ev:
		pr = eventos.buy_prompt()
		about = null
	var buy_vet: bool = not frozen and in_car == null and not buy_tab and perros != null and perros.can_buy()
	if buy_vet:
		pr = perros.buy_prompt()
		about = null
	var buy_mis: bool = not frozen and in_car == null and not buy_tab and not buy_vet and mostrador != null and mostrador.can_take()
	if buy_mis:
		pr = mostrador.take_prompt()
		about = null
	var by_rodolfo: bool = not frozen and in_car == null and not buy_tab and not buy_vet and not buy_mis and perros != null and perros.rodolfo_near()
	if by_rodolfo:
		pr = perros.rodolfo_prompt()
		about = null
	if not frozen and _can_unlock():
		pr = Loc.t("p_puente") % int(steps[si].get("cost", 10))
		about = null
	if not frozen and near_npc == null and fiesta != null and fiesta.can_fix():
		pr = fiesta.fix_prompt()
		about = null
	if not frozen and near_npc == null and arreglos != null and arreglos.can_fix():
		pr = arreglos.prompt()
		about = null
	if not frozen and world.avenida_terradas!=null and world.avenida_terradas.booth.near(self):
		pr = Loc.t("cab_use")
		about = null
	var restaurant = _dining_here() if not frozen else null
	if restaurant!=null:
		var dining: String = restaurant.prompt()
		if not dining.is_empty():
			pr = dining
			about = null
	var machines = inside_of.get("maquinas_bar") if inside_of!=null and not frozen else null
	if machines!=null:
		var machine_text: String = machines.prompt()
		if not machine_text.is_empty():
			pr = machine_text
			about = null
	if inside_of!=null and world.juventud!=null and inside_of==world.juventud.dentro and not frozen:
		var youth_text: String = inside_of.prompt()
		if not youth_text.is_empty():
			pr = youth_text
			about = null
	if pool_visit != null and not frozen and sitting.is_empty():
		var bath_text: String = pool_visit.prompt()
		if not bath_text.is_empty():
			pr = bath_text
			about = null
	if phone_call != null and not phone_call["on"] and not frozen:
		pr = Loc.t("p_answer")
		about = null
	if police.bust_t > 0.4:
		pr = Loc.t("t_bust_count") % int(ceil(police.BUST_SECONDS - police.bust_t))
		about = null
	var by_gate := not frozen and garaje_casa.here()
	var bike = recadera.nearby() if not frozen and not by_gate else null
	if by_gate:
		pr = Loc.t("gar_here")
		about = null
	if recadera.riding:
		pr = Loc.t("moto_stop" if entreno_moto.active else "p_out") if recadera.speed < 0.4 else ""
		if mending!=null:
			pr = Loc.t("p_mending")
		elif not frozen and _bike_bay()!=null:
			pr = Loc.t("paint_escape" if police.chasing else "paint_bike")
		about = null
	elif bike != null:
		pr = recadera.prompt(bike)
		about = bike
	var hang = null
	var under: bool = about == null
	if pr != "":                                 # (indoors too, now that you are seen in there: entradas.gd's camera)
		var spot: Vector3
		if recadera.riding:
			spot = player.global_position
		elif by_gate:
			spot = MapData.at(garaje_casa.gate,2.4)
			under = false
		elif bike != null:
			spot = bike.global_position + Vector3.UP * 1.32
		elif buy_tab:
			spot = tomasa.buy_spot()
			under = false
		elif buy_ev:
			spot = eventos.buy_spot()
			under = false
		elif buy_vet:
			spot = perros.buy_spot()
			under = false
		elif buy_mis:
			spot = mostrador.take_spot()
			under = false
		elif by_rodolfo and perros.rodolfo_head() != null:
			spot = perros.rodolfo_head()
			under = false
		elif seat_prompt and (rest.has("salon") or pr == Loc.t("p_sentarse") or (indoors and inside_of!=null and inside_of.has_method("table_index"))):
			var seat: Vector2 = rest.p
			spot = Vector3(seat.x, rest.y + 0.3, seat.y)
			under = false
		elif bed_prompt and about==null and phone_call==null:
			var pillow: Vector2 = rest.p
			spot = Vector3(pillow.x,rest.y+0.38,pillow.y)
			under = false
		elif activity_prompt:
			spot = activity.zone.prompt_position()
			under = false
		elif about == null:
			spot = in_car.global_position if in_car != null else player.global_position
		elif about == near_npc:
			spot = about.global_position + Vector3(0, 2.3 * float(about.look_data.get("scale", 1.0)), 0)
		elif near_dog != null and about == near_dog["root"]:
			spot = about.global_position + Vector3(0, 1.35, 0)
		else:
			spot = about.global_position + Vector3(0, 2.1, 0)
		if coop_local != null and coop_local.active:
			hud.prompt_bounds = coop_local.cell_rect_px(1)
			hang = coop_local.project_in_cell(1, spot)
		elif not cam.is_position_behind(spot):
			hang = cam.unproject_position(spot)
			if bike != null and not foot_fp():
				# Seen side-on, the rider's head can be right behind the handlebar.
				var crown: Vector3 = player.vis.to_global(Vector3(0, 2.05, 0))
				if not cam.is_position_behind(crown):
					var head_at := cam.unproject_position(crown)
					if absf(head_at.x - hang.x) < (65.0 if Touch.on else 190.0):
						hang.y = minf(hang.y, head_at.y)
	hud.set_prompt(pr.replace("((", "(").replace("))", ")"), hang, under, in_car != null or recadera.riding != null)
	hud.set_heat(police.heat, police.chasing, time, police.elite)
	if in_car != null and not indoors:           # the edges of the screen: speed, fire, and a windscreen that has seen better days
		var kmh: float = in_car.vel.length() * 3.6
		var frail: float = in_car.hp / float(in_car.spec["hp"])
		hud.fx.feed(clampf((kmh - 85.0) / 80.0, 0.0, 1.0), 1.0 if in_car.boosting else 0.0, clampf((0.4 - frail) / 0.4, 0.0, 1.0))
	else:
		hud.fx.feed(0.0, 0.0, 0.0)
	if in_car != null:
		hud.set_hp(in_car.hp / in_car.spec["hp"])
	_street_t -= dt
	if _street_t <= 0.0:
		_street_t = 0.4
		if not indoors and phase in ["play", "free"]:
			hud.show_street(comunidad.area_label(map_p))
	if phase == "play" or phase == "talking" or phase == "free":
		comunidad.tick(dt, map_p)
	aceite_saltos.tick(dt)
	_update_dialog(dt)
	_map_tick += 1
	if _map_tick % 3 == 0:                       # twenty times a second is plenty for a map
		var mm = hud.bigmap if map_open else hud.minimap
		mm.center = map_p
		mm.heading = ph
		mm.spin = cam_yaw
		mm.target = guide
		mm.target_door = guide_door
		mm.cars = cars.map(func(c): return c.p)
		mm.cops = police.cops.map(func(e): return e["car"].p)
		mm.repairs = props.repairs.map(func(e): return e["p"])
		mm.ramps = props.ramps.map(func(e): return e["p"])
		mm.spray = pintadas.hinted() if pintadas != null else []
		mm.saffron_shops = azafran.marks() if azafran != null else []
		mm.clothes_shops = (tiendas_ropa.marks() if tiendas_ropa != null else []) + (eventos.marks() if eventos != null else []) + ([] if coop else garaje_casa.marks)      # (and an event that is on: eventos.gd)
		mm.coop_players = coop_mgr.map_marks() if (coop and coop_mgr != null) else []
		mm.blink = int(time * 5.0) % 2 == 0
		if map_open and map_view > 0:            # (their faces: the photos come a few at a time)
			mm.people = mapa_vistas.marks(map_view)
		mm.queue_redraw()
	_mark("hud and map")
	_sub("")
	if _beat_on and _booted:
		var vp := get_viewport()
		var items := vp.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
		if items > _beat_max:
			_beat_max = items
			_beat_calls = vp.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		_beat_t -= dt
		if _beat_t <= 0.0:
			_beat_t = 1.0                        # (each second: the last line before a crash says what the screen had on it)
			print("latido: %.0f s, at (%.0f, %.0f), 2D items in a frame up to %d (%d draw calls), video %d MB, %d fps | %s %.2f h, car %s, menu %s, standby %s, route %d, stick %d look %d" % [Time.get_ticks_msec() / 1000.0, map_p.x, map_p.y,
				_beat_max, _beat_calls, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, Engine.get_frames_per_second(),
				phase, clock, in_car != null, menu.visible, _car_idle_on, MapData.route_pts.size(), Touch._stick_id, Touch._look_id])
			_beat_max = 0
	_sub("diagnostic heartbeat")
	_doze_t -= dt
	if _doze_t <= 0.0:
		_doze_t = 0.5
		_doze_cars(pp)
	_sub("parked physics")
	_park_t -= dt
	if _park_t <= 0.0:
		_park_t = 3.0
		if not entreno_moto.rival:
			_park_topup(pp)
	_sub("parked population")
	if recadera.riding and recadera.riding.motor:
		recadera.engine(iy)
	else:
		Sfx.engine(in_car != null, speed, absf(iy), String(in_car.spec.get("sound", "car")) if in_car != null else "car", in_car.kind if in_car != null else "")
	_sub("engine sound")
	_mark("dozing cars, engine")
	_punch_cool -= dt
	_horn_cool -= dt

## Standing on something (chara.gd _stand): the first solid thing under a spot of the map, looking down from a little
## over the feet -- a car's roof, bonnet or boot (car.gd _stepped), the stone parapet of the Petril, a low wall, a step
## (the user, 17 Nov 2026: "subirme a un capó de un salto", "saltar ... en la barandilla de piedra del pretil. Pero el
## personaje siempre se cae"). [the car, if it is one (or null), the height of its top there], or null.
## (Looked for under the middle of the feet and four spots round it: on the edge of a narrow wall, or half over it, the
## body is still held up by it.)
const UNDER_FOOT := [Vector2.ZERO, Vector2(0.25, 0.0), Vector2(-0.25, 0.0), Vector2(0.0, 0.25), Vector2(0.0, -0.25)]
func car_floor_at(q: Vector2, feet: float):
	var space := get_world_3d().direct_space_state
	var best = null
	for off in UNDER_FOOT:
		var at: Vector2 = q + off
		var rq := PhysicsRayQueryParameters3D.create(Vector3(at.x, feet + Chara.CAR_STEP + 0.05, at.y), Vector3(at.x, feet - 6.0, at.y), 1 | 2)
		rq.exclude = [player.get_rid()]
		var hit := space.intersect_ray(rq)
		if hit.is_empty():
			continue
		var y: float = float((hit["position"] as Vector3).y)
		if best == null or y > float(best[1]):
			var col = hit["collider"]
			best = [col if col != null and col.has_method("top_at") else null, y]
	return best

## while you stand on a car, it carries you: however far it has moved and turned since the last tick, so do you
var _ride = null                 # [the car, where it was, its heading] while you stand on one
func _ride_car() -> void:
	var c = player.on_car
	if _ride == null or c == null or not is_instance_valid(c) or _ride[0] != c:
		return
	var moved: Transform3D = c.global_transform * (_ride[1] as Transform3D).affine_inverse()
	var to: Vector3 = moved * player.global_position
	player.global_position = Vector3(to.x, player.global_position.y, to.z)
	player.h += angle_difference(float(_ride[2]), c.h)

func _ride_keep() -> void:
	var c = player.on_car
	_ride = [c, c.global_transform, c.h] if c != null and is_instance_valid(c) else null

## keyboard swapped for a pad, or back: everything on screen that names a button is written again
func _on_device() -> void:
	if map_open:
		hud.bigmap.queue_redraw()
	if phase == "boxing":
		hud.box_help()
	if _car_idle_on:
		hud.refresh_car_hints()
	if menu.visible:
		menu.rebuild()
	match phase:
		"talking":
			if cartas != null and cartas.writing:
				cartas.refresh()
			if padron.active:
				padron.refresh()
		"creator":
			if padron.active:
				padron.refresh()
			else:
				_refresh_creator()
		"end":
			hud.rt(hud.ov_foot, Loc.t("end_keys"))

## can the camera see this spot right now? (in frame, not too far, nothing built in the way)
# A ray to the chest can be blocked by a fence, a counter or a car
# even with the head in full view. Be conservative for nearby spawns.
func watching_spawn(p: Vector2) -> bool:
	if dev_blind:
		return false
	var at := MapData.at(p, 1.2)
	for eye in ([cam] if other_cams.is_empty() else other_cams):
		var view: Vector3 = eye.global_transform.affine_inverse() * at
		if view.length_squared() > 36.0*36.0:
			continue
		# The interpolated frustum can still be on the previous frame at a
		# camera cut. Include the current pose and a margin for the body.
		if view.z < 0.0:
			var size_px: Vector2 = eye.get_viewport().get_visible_rect().size
			var edge := -view.z * tan(deg_to_rad(float(eye.fov)) * 0.5)
			var aspect := size_px.x / maxf(size_px.y,1.0)
			if absf(view.x) < edge * aspect + 0.65 and absf(view.y) < edge + 1.2:
				return true
		if eye.is_position_in_frustum(at):
			return true
	return sees(p)

func sees(p: Vector2, reach := 240.0) -> bool:
	if dev_blind:                                # (the dark of «Ir a día y hora»: nothing is seen)
		return false
	var at := MapData.at(p, 1.2)
	if not other_cams.is_empty():                # (split screen: any cell's camera, each with its own frustum)
		for c in other_cams:
			if c.global_position.distance_to(at) <= reach and c.is_position_in_frustum(at) \
					and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position, at, 1)).is_empty():
				return true
		return false
	if cam.global_position.distance_to(at) > reach or not cam.is_position_in_frustum(at):
		return false
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, at, 1)).is_empty()

## a neighbour's trust has moved: say so
func trust_changed(id: String, by: int, now: int, gold: bool) -> void:
	var who: String = folk_name(id)
	if gold:
		if id=="solteron":
			hud.toast(Loc.t("una_gift"),6.0)
			Sfx.jingle([784,988,1175,1568],0.1)
			return
		if id=="edmundo":
			armario_owned()
			hud.toast(Loc.t("ed_camiseta_armario"),6.0)
			Sfx.jingle([784,988,1175,1568],0.1)
			return
		if id=="gachitas" and gachitas!=null:
			gachitas.award()
			Sfx.jingle([784,988,1175,1568],0.1)
			return
		hud.toast(Loc.t("t_trust_gold") % who, 6.0)
		Sfx.jingle([784, 988, 1175, 1568, 1976], 0.1)
		return
	# How much more (or less) they trust you: a number that rises from over their head, green or red, and is gone.
	# (If they are not there to hang it on -- somebody on the phone, somebody streets away -- the old line of text.)
	var n = named.get(id)
	var head = perros.rodolfo_head() if id == PerrosS.RODOLFO and perros != null and perros.rodolfo_near() else null
	if id == "croqueta" and gachitas != null and gachitas.dog.visible:
		head = gachitas.dog.head.global_position + Vector3.UP*0.68
	if head == null and epilogo != null:
		head = epilogo.pig_head(id)      # (one of your two pigs, over his back)
	if head != null:
		float_number_at(head, by)                # (Rodolfo, over his head on the counter)
	elif n != null and is_instance_valid(n) and n.visible and not n.away and n.p.distance_to(player.p) < 40.0:
		float_number(n, by)
	else:
		hud.toast(Loc.t("t_trust") % [who, ("+%d" % by) if by > 0 else str(by), now], 3.0)

var floats: Array = []          # the numbers in the air just now (Label3D)

## the name a neighbour you know goes by (Rodolfo, the clinic's cocker, is in folk.gd with no NPC of his own)
func folk_name(id: String) -> String:
	if named.has(id):
		return named[id].shown_name()
	if id == PerrosS.RODOLFO:
		return Loc.t("rodolfo_name")
	if epilogo != null and epilogo.is_pig(id):
		return epilogo.pig_name(id)
	if comunidad!=null and comunidad.in_guide(id):
		return comunidad.name_of(id)
	return id

func float_number(n, by: int) -> void:
	# In a conversation the normal rise would carry the number out of the close-up.
	var close_up: bool = n==talk_npc and not indoors and not n.is_barking()
	var height := 2.28 if close_up else (3.15 if n.is_barking() else 2.45)
	float_number_at(n.global_position + Vector3.UP*height*float(n.look_data.get("scale", 1.0)), by, close_up)

func float_number_at(at: Vector3, by: int, close_up := false) -> void:
	var l := Label3D.new()
	l.text = ("+%d" % by) if by > 0 else ("−%d" % -by)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 96
	l.pixel_size = 0.0044 if close_up else 0.006
	l.outline_size = 22
	l.modulate = Color("35f06a") if by > 0 else Color("ff3b30")
	l.outline_modulate = Color("1a120c")
	l.position = at
	add_child(l)
	floats.append(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y + (0.25 if close_up else 0.9), 1.5).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(1.0)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(1.0)
	tw.tween_callback(func():
		floats.erase(l)
		l.queue_free())

## Are you in the middle of a main mission (started and not yet finished)? The main story comes first: while this
## is true there are no side missions, no events and no minigames.
func in_mission() -> bool:
	if phase == "free" or steps[si]["type"] == "tbc":
		return false
	for m in Missions.main_missions():
		if si >= m["first"] and si <= m["last"]:
			return si > m["first"]
	return false

## The story after the main chain (Koke, Xandro, El Ecoletas: data/misiones.json) when its next step is to go and see somebody: ["Ve a ver a ...",
## where they are]; once they have rung you, for those who ring (Koke and Xandro: their call is what opens it; El
## Ecoletas rings if you have not been to him two hours after he turns up, or you have found him first). The user, 28
## Nov 2026: "que salga el objetivo 've a ver a...' cuando el próximo objetivo de historia sea ver a alguien. Pero solo
## después de la llamada si tienen llamada de activación". [] otherwise: the day's leaf as before.
func _story_visit() -> Array:
	if chavisca or si < Missions.index_of("tbc"):
		return []
	if koke != null and not koke.passed():
		if koke.stop_open():
			return [Loc.t("obj_koke_coche"), koke.zone.p]
		return [Loc.t("obj_ver_koke"), koke.n.p, koke.n] if koke.called() and koke.n != null and is_instance_valid(koke.n) else []
	if xandro != null and not xandro.mission_won():
		var rung_x: bool = bool(stats.get("xandro_called", false)) or bool(stats.get("xandro_intro", false))      # (rung, or met already)
		return [Loc.t("obj_ver_xandro"), xandro.n.p] if rung_x and xandro.n != null and is_instance_valid(xandro.n) else []
	if universidad!=null and universidad.guides():
		return universidad.visit()
	if eco != null and not eco.done():
		var rung_e: bool = bool(stats.get("eco_called", false)) or eco.met()
		var off: bool = not eco.unlocked() or bool(stats.get("eco_on", false)) or eco.n == null or not is_instance_valid(eco.n)
		return [] if off or not rung_e else [Loc.t("obj_ver_eco"), eco.n.p]
	if plataforma != null and plataforma.unlocked() and not plataforma.done():      # (Alberto at the station's door; the P.C. to gather; its sign)
		return plataforma.visit()
	if juani != null and juani.unlocked() and not juani.done():      # (the Juani at the cemetery; at night, with her camera)
		return juani.visit()
	if careta != null and careta.unlocked() and not careta.done():      # (Maruja at her place in the square, once Eusebio has rung)
		return careta.visit()
	if cierre!=null and cierre.guides(): return cierre.visit()
	if descansemos!=null and descansemos.active(): return descansemos.visit()
	if rosco!=null and rosco.available(): return rosco.visit()
	if coartadas!=null and coartadas.available(): return coartadas.visit()
	if autos!=null and autos.active(): return autos.visit()
	if olivas!=null and olivas.available():
		return olivas.visit()
	if archivo!=null and archivo.available():
		return archivo.visit()
	if sintrom!=null and sintrom.available():
		return sintrom.visit()
	if mazo!=null and mazo.available():
		return mazo.visit()
	return trapos.visit() if trapos != null else []

## The story is not over, and nobody is there to go and see yet: its next step is a call still to come (after the bridge:
## Josefa's Vizum, Koke's taxi, Xandro's race, El Ecoletas; each rings by itself). The sheet said "Hay más gente en el
## pueblo que te necesita" there as if the story were done (the user, 2 Dec 2026, second pass of the register).
func _story_waits() -> bool:
	if si < Missions.index_of("tbc"):
		return false
	for m in RegistroS.de_tipo("historia"):
		if m.id=="universidad" and universidad.legacy(): continue
		if not registro().hecha(m):
			return true
	return false

## the main story has started up again: whatever else you were doing is dropped
func _side_drop() -> void:
	if nadie!=null and nadie.active():
		nadie.abort()
		return
	if sencillo!=null and sencillo.active():
		sencillo.abort()
		return
	if asuntos!=null and asuntos.active():
		asuntos.abort()
		return
	if palmos!=null and palmos.active():
		palmos.abort()
		return
	if ultima!=null and ultima.active():
		ultima.abort()
		return
	if hipoteca!=null and hipoteca.active():
		hipoteca.abort()
		return
	if side["id"]=="autos":
		autos.abort()
		return
	if side["id"] == "luis":
		sabotaje.abort(true)
		return
	if side["id"] == "recress":
		recress.abort()
		return
	if side["id"] == "tomasa":
		tomasa.abort()
		return
	if eventos != null and eventos.side_drop(String(side["id"])):      # (an event's errand: Josefa's knickers, bragas.gd)
		return
	if side["id"] == "pili":
		pili.abort()
		return
	if side["id"] == "trabajo":
		trabajos.abort()
		return
	if side["id"] == "eco":
		eco.abort()
		return
	if side["id"] == "estacion":
		plataforma.abort()
		return
	if side["id"] == "juani":
		juani.abort()
		return
	if side["id"] == "careta":
		careta.abort()
		return
	var what: String = side["id"]
	side = null
	police.muted = false
	hud.timer_slot.visible = false
	hud.toast(Loc.t("t_side_dropped" if what == "ham" else "t_side_dropped_menu"), 4.0)

## Every Thursday morning one of the neighbours you know rings you: they are starving, and there is a roast ham waiting
## at La Cocina de Henry. Three minutes to fetch it and bring it to them. Every neighbour you run over on the way adds
## three seconds, and Los Pitufos take no notice of anything until it is over.
func _weekly_call() -> void:
	if chavisca:
		return
	if weekday != 3 or clock < 8.0 or clock >= 12.0 or int(stats.get("thu", -1)) == day_n or side != null or police.chasing or in_mission() or not negocio("restaurantes"):
		return
	if phone_call != null or indoors or dlg != null or menu.visible or not (phase == "play" or phase == "free") or (steps[si]["type"] in ["call", "deliver", "sleep"] and _step_flag != "declined") \
			or (phase == "play" and steps[si]["type"] == "tbc"):
		return
	var who: Array = folk.ids().filter(func(id): return id != "goat" and id != "henry" and named.has(id))
	if who.is_empty():
		return
	stats["thu"] = day_n
	var id: String = who.pick_random()
	llamadas.ring({"npc": id, "lines": "ham_call", "side": true, "after": _ham_start.bind(id),
		"valid": func(): return _ham_hours() and side == null and not in_mission() and int(stats.get("thu", -1)) == day_n})

func _ham_start(who: String) -> void:
	side = {"id": "ham", "who": who, "stage": "fetch", "t": 0.0}
	stats["ham_seen"] = true
	police.muted = true
	hud.show_card(Loc.t("ham_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	_side_show()

## what the side mission wants of you right now: objective and GPS
func _side_show() -> void:
	if nadie!=null and nadie.active():
		nadie.show()
		return
	if sencillo!=null and sencillo.active():
		sencillo.show()
		return
	if asuntos!=null and asuntos.active():
		asuntos.show()
		return
	if palmos!=null and palmos.active():
		palmos.show()
		return
	if ultima!=null and ultima.active():
		ultima.show()
		return
	if hipoteca!=null and hipoteca.active():
		hipoteca.show()
		return
	if side == null:
		return
	if side["id"]=="autos":
		autos.guide()
		return
	if side["id"] == "luis":
		sabotaje.show()
		return
	if side["id"] == "recress":
		recress.show()
		return
	if side["id"] == "tomasa":
		tomasa.show()
		return
	if eventos != null and eventos.side_show(String(side["id"])):      # (an event's errand: Josefa's knickers, bragas.gd)
		return
	if side["id"] == "pili":
		pili.show()
		return
	if side["id"] == "trabajo":
		trabajos.show()
		return
	if side["id"] == "eco":
		eco.show()
		return
	if side["id"] == "estacion":
		plataforma.show()
		return
	if side["id"] == "juani":
		juani.show()
		return
	if side["id"] == "careta":
		careta.show()
		return
	var menu_job: bool = side["id"] == "menu"
	if side["stage"] == "bat":                   # (Josefa's errand: the bat at her feet first)
		hud.set_objective(_tag(), Loc.t("obj_menu_bat"))
		set_target(side.get("bat_p", named["josefa"].p), false)
		return
	if side["stage"] == "fetch":
		hud.set_objective(_tag(), Loc.t("obj_menu_fetch" if menu_job else "obj_ham_fetch"))
		set_target(places["henry"]["p"], false)          # (the ham is handed to you: the green arrow over Henry, marcas.gd)
	else:
		var who = named[side["who"]]
		hud.set_objective(_tag(), Loc.t("obj_menu_bring" if menu_job else "obj_ham_bring") % entradas.name_where(who))      # (and in which shop: entradas.gd)
		set_target(vip.door_out if side["who"] == "vip" else who.p, false)
		if side["who"] != "vip":
			target_follow = who

## The calendar leaf written again, when what it says at the end of the story's steps has changed (fondo_casa.gd: the
## inheritance beginning). Nothing while an errand or a step of the story has the leaf.
func leaf_refresh() -> void:
	if side == null and si >= 0 and (phase == "play" or phase == "free") and (phase == "free" or steps[si]["type"] == "tbc"):
		_show_step()

## ...and what the main story wants, once the side mission is out of the way
func _show_step() -> void:
	if nadie!=null and nadie.active():
		nadie.show()
		return
	if sencillo!=null and sencillo.active():
		sencillo.show()
		return
	if asuntos!=null and asuntos.active():
		asuntos.show()
		return
	if palmos!=null and palmos.active():
		palmos.show()
		return
	if ultima!=null and ultima.active():
		ultima.show()
		return
	if hipoteca!=null and hipoteca.active():
		hipoteca.show()
		return
	if autos!=null and autos.driving and side!=null and side.id=="autos":
		autos.guide()
		return
	var s: Dictionary = steps[si]
	if phase == "free" or s["type"] == "tbc":
		var casa_leaf: String = fondo_casa.leaf() if fondo_casa != null and not chavisca else ""      # (the bridge leads on to the inheritance: fondo_casa.gd)
		var visit: Array = _story_visit() if casa_leaf == "" and side == null else []
		if not visit.is_empty():                 # the story's next step is to go and see somebody: who, and the arrow to them
			set_target(visit[1], visit.size() > 3 and visit[3])      # (the column of light, for what is done with the car: cierre_recao.gd)
			if visit.size() > 2 and visit[2] != null:
				target_follow = visit[2]         # (Koke on his way back: _story_visit)
			hud.set_objective(_tag(), visit[0])
			return
		set_target(named["paca"].p if casa_leaf != "" and fondo_casa.stage() == "paca" and named.has("paca") else null, false)
		if casa_leaf != "" and fondo_casa.stage() == "paca" and named.has("paca"):
			target_follow = named["paca"]        # (the target goes with her as the rounds take her home: _process)
		var waits: bool = casa_leaf == "" and side == null and not chavisca and _story_waits()      # (a call still to come: "estate al teléfono")
		hud.set_objective(_tag(), _coop_obj_text() if coop else (Loc.t(_obj_free()) if chavisca else (casa_leaf if casa_leaf != "" else Loc.t("obj_espera" if waits else "obj_free"))))
		return
	if s.has("obj"):
		hud.set_objective(_tag(), Loc.t("gp_obj" if porton.pending() else s["obj"]))
	match s["type"]:
		"talk":
			set_target(_talk_target(s), false)
		"goto":
			set_target(vip.door_out if s.get("inside", false) else places[s["place"]]["p"], _by_car(s))
		"unlock":
			set_target(bridge.p, false)
		"sign":
			set_target(null, false)
			_firmas_show()
		_:
			set_target(null, false)

## somebody got in the way of the ham: three more seconds
## (the Thursday ham used to be against the clock, and this bought three seconds: it has no clock now)
func side_bump() -> void:
	pass

func _side_tick(dt: float, pp: Vector2) -> void:
	if nadie!=null and nadie.active():
		nadie.tick(pp)
		return
	if sencillo!=null and sencillo.active():
		sencillo.tick(dt,pp)
		return
	if asuntos!=null and asuntos.active():
		asuntos.tick(pp)
		return
	if palmos!=null and palmos.active():
		palmos.tick(pp)
		return
	if ultima!=null and ultima.active():
		ultima.tick(dt,pp)
		return
	if hipoteca!=null and hipoteca.active():
		hipoteca.tick(dt,pp)
		return
	if side["id"]=="autos":
		autos.drive(dt)
		return
	if side["id"] == "careta" or side["id"] == "luis" or side["id"] == "recress" or side["id"] == "tomasa" or side["id"] == "pili" or side["id"] == "trabajo" or side["id"] == "eco" or side["id"] == "bragas" or side["id"] == "recao" or side["id"] == "estacion" or side["id"] == "juani":
		return
	if side["stage"] == "bat":                   # (nothing at Henry's until you have the bat: _bat_taken)
		return
	if side["stage"] == "fetch":
		if motin.in_the_way():                   # there is a crowd after the same ham: it has to be fought for (motin.gd)
			return
		if _stayed(pp.distance_to(places["henry"]["p"]) < 8.0, dt):
			ham_loaded()
	else:
		var there: bool = indoors if side["who"] == "vip" else _stayed(pp.distance_to(named[side["who"]].p) < 6.5, dt)
		if there:
			_side_over(true)

## the ham is yours: now to whoever is waiting for it
func ham_loaded() -> void:
	if side == null or side["stage"] != "fetch":
		return
	side["stage"] = "bring"
	folk.meet("henry")
	if in_car != null:
		in_car.set_speed(in_car.vel * 0.3)
	named["henry"].bark(Loc.t("henry_ham").pick_random(), 4.0)
	hud.toast(Loc.t("t_ham_loaded"), 3.0)
	Sfx.jingle([659, 784, 1047], 0.09)
	_side_show()

func _side_over(won: bool) -> void:
	var who: String = side["who"]
	var n = named[who]
	var menu_job: bool = side["id"] == "menu"
	side = null
	police.muted = false
	hud.timer_slot.visible = false
	if won and menu_job:                         # Josefa's errand: now you know the restaurants of the town
		if in_car != null:
			in_car.set_speed(in_car.vel * 0.2)
		stats["menu_done"] = true
		chismes.mission_over("menu")
		money += MENU_PAY
		_refresh_counts()
		diario.publish("menu")
		folk.add(who, 10)
		add_pc(3, true)
		_mission_done()
		say(n.shown_name(), Loc.t("josefa_menu_done"), n.voice, func():      # (the bat is yours, she says: no toast, the user 29 Nov 2026)
			_negocio_new("restaurantes"))
	elif won:
		stats["ham_done"] = int(stats.get("ham_done", 0)) + 1
		if in_car != null:
			in_car.set_speed(in_car.vel * 0.2)
		money += MENU_PAY                        # (twenty euros for a ham delivered)
		_refresh_counts()
		chismes.mission_over("jamon")
		diario.publish("jamon")
		Sfx.jingle([523, 659, 784, 1047], 0.12)
		folk.add(who, 10)
		add_pc(3, true)                          # (a side mission: three)
		_mission_done()
		say(n.shown_name(), Loc.speaker(Loc.t("ham_thanks"), n.voice.ends_with("_f")), n.voice)
	else:
		stats["ham_cold"] = int(stats.get("ham_cold", 0)) + 1
		hud.toast_warning(Loc.t("t_ham_cold") % n.shown_name(), 5.0)
		Sfx.beep(220.0, 0.5, 3, -10.0, -150.0)
	_show_step()

## a spot on the pavement beside the street nearest to pos
func _pavement(pos: Vector2) -> Vector2:
	# (the street right there, found through the map's grid; only if there is none within reach, the slow search of
	# every street in town -- which, done each time a neighbour was moved nearer to you, was a hitch four times a second)
	if MapData.road_edge_dist(pos) < 20.0 and MapData.road_hit != null:
		var sg = MapData.road_hit
		var su: Vector2 = (sg.b - sg.a).normalized()
		var on: Vector2 = MapData.seg_point(sg, pos)
		var sd := 1.0 if (pos - on).dot(_perp(su)) >= 0.0 else -1.0
		var room: float = minf(float(MapData.clr[sg.na]), float(MapData.clr[sg.nb]))
		return MapData.off_paso(on + _perp(su) * minf(sg.hw + 1.1, maxf(1.0, room - 0.7)) * sd, on)
	var r := MapData.nearest_road(pos, true)
	var u: Vector2 = r["u"]
	var side := 1.0 if (pos - r["p"]).dot(_perp(u)) >= 0.0 else -1.0
	return MapData.off_paso(r["p"] + _perp(u) * minf(r["seg"].hw + 1.1, maxf(1.0, MapData.side_room(r) - 0.7)) * side, r["p"])

## The streets around you are never empty: a neighbour out for a walk who has been left far behind turns up again
## a couple of streets away from wherever you are now. Returns how many were moved.
func _keep_crowd_near(pp: Vector2, at_most := 1) -> int:
	var moved := 0
	for n in npcs:
		if n.id != "" or not n.walker or n.away or n.still or (n.state != "idle" and n.state != "walk") or not n.beat.is_empty():
			continue                             # (one who keeps to a street keeps to it: the walkers of the ruta del colesterol, ruta.gd)
		if n.p.distance_squared_to(pp) < 210.0 * 210.0 or others_d2(n.p) < 210.0 * 210.0:
			continue
		var centre: Vector2 = pp if others.is_empty() else ([pp] + others)[randi() % (others.size() + 1)]      # (round whichever player)
		var spot = MapData.random_node_near(centre, 95.0, 180.0)
		if spot == null:
			return moved
		if (spot as Vector2).distance_squared_to(pp) < 95.0 * 95.0 or others_d2(spot as Vector2) < 95.0 * 95.0:
			continue                             # (not under another player's nose)
		n.p = _pavement((spot as Vector2) + Vector2(randf() - 0.5, randf() - 0.5) * 8.0)
		n.home = n.p
		n.wpts = []
		n.wa = -1
		n.wb = -1
		n.wi = 0
		n.wstuck = 0.0
		n.reset_physics_interpolation()
		moved += 1
		if moved >= at_most:
			break
	return moved

## Pieces fade out far off only in Forward+: the Mobile and Compatibility renderers draw them whole up to the end of
## their range and then not at all. So a reach of a neighbour's own (npc.gd fade_own) is kept only where it fades:
## on a phone the market's sellers would pop off at 50 m, which the user did not want (Optimización, 7 Dec 2026).
var fade_works: bool = RenderingServer.get_current_rendering_method() == "forward_plus"
var apart_shoves := 0                    # (how many pairs were eased apart: the self-test's count, --npcprof)
## People do not walk through each other: any two standing in the same spot are eased apart (those who have a
## place to be, like the ones the story needs, stay put and the other steps aside).
func _keep_apart(pp: Vector2) -> void:
	# (each one is put in a square of 0.78 m and looks only in its own and the eight round it: two nearer than that are
	# always there. It was everyone against everyone within 55 m, 2.5 ms a time with the Tuesday market at the bend at
	# noon; Optimización, 7 Dec 2026)
	var cells := {}
	# (lean_tick: only those moved every tick, which are those within npc_far_d2 -- 55 m, or nearer on a low setting --
	# and those in a scene: the far ones are not walked into one another anyway)
	for k in (_npc_every if lean_vueltas else range(npcs.size())):
		if k >= npcs.size():                     # (the list is made again after this, when there are fewer of them)
			continue
		var n: NpcS = npcs[k]
		if not (n.visible and not n.away and (n.state == "idle" or n.state == "walk"
				or (n.state == "busy" and paseos != null and paseos.corrillo_with(n)))):      # (two having a word: walked round, not through)
			continue
		# A shove may move either neighbour. Reuse this position only
		# until the first pair is evaluated, never across shoves.
		var before_pair := n.p
		if before_pair.distance_squared_to(pp) >= 55.0 * 55.0:
			continue
		var c: int = floori(before_pair.x / 0.78) * 8192 + floori(before_pair.y / 0.78)
		for dc in [-8193, -8192, -8191, -1, 0, 1, 8191, 8192, 8193]:
			var round_c = cells.get(c + dc)
			if round_c != null:
				for a in round_c:
					_part(a, n)
		var own = cells.get(c)
		if own == null:
			cells[c] = [n]
		else:
			own.append(n)

func _part(a, b) -> void:
	var a_set: bool = a.still or a.state == "busy"
	var b_set: bool = b.still or b.state == "busy"
	if a_set and b_set:
		return
	var gap: Vector2 = b.p - a.p
	var d2 := gap.length_squared()
	if d2 > 0.6084:                      # 0.78 m apart is enough
		return
	if d2 < 0.0001:                      # (on the very same spot: any way will do, but always the same one)
		gap = Vector2.from_angle(float(b.get_instance_id() % 628) * 0.01) * 0.02
		d2 = gap.length_squared()
	var d := sqrt(d2)
	var push: Vector2 = gap / d * (0.78 - d)
	apart_shoves += 1
	if a_set:
		b.shove(push)
	elif b_set:
		a.shove(-push)
	else:
		a.shove(-push * 0.5)
		b.shove(push * 0.5)

## The other players on this screen (local split-screen, players 2..4) and the cameras of every cell: refreshed once a
## tick, empty when you play alone, so it costs nothing then. The town was alive only round player 1 -- neighbours hidden
## or moved in jumps, walkers whisked off, parked cars asleep, "nobody is looking" -- whatever player 2 was in front
## of (the review of 0.4.0, 5 Dec 2026; the user: «poneos con los demás avisos»).
var others: Array = []
var other_cams: Array = []
func _refresh_others() -> void:
	if others.is_empty() and other_cams.is_empty() and not (coop and coop_local != null and coop_local.active):
		return
	others.clear()
	other_cams.clear()
	if not (coop and coop_local != null and coop_local.active):
		return
	if coop_local._cam1 != null and is_instance_valid(coop_local._cam1):
		other_cams.append(coop_local._cam1)
	for s in coop_local.slots:
		var q: Vector2 = coop_local._slot_pos(s)
		if q != Vector2.ZERO:                    # (a slot with nobody in it)
			others.append(q)
		var sc = s.get("cam")
		if sc != null and is_instance_valid(sc):
			other_cams.append(sc)

## the nearest of the other players to this spot, squared (INF alone)
func others_d2(p: Vector2) -> float:
	var best := INF
	for q in others:
		best = minf(best, p.distance_squared_to(q))
	return best

## is this in the picture of any cell of the split screen?
func in_other_view(at: Vector3) -> bool:
	for c in other_cams:
		if c.is_position_in_frustum(at):
			return true
	return false

## (profiling, the self-test's --tick-partes) the time since the last call goes down against what the neighbours'
## update was doing (_cat), and from now on against `c`
var _cat := ""
var _cat_t := 0
func _cat_to(c: String) -> void:
	var now := Time.get_ticks_usec()
	if _cat != "":
		prof_sub["npc " + _cat] = int(prof_sub.get("npc " + _cat, 0)) + now - _cat_t
		prof_sub["#" + _cat] = int(prof_sub.get("#" + _cat, 0)) + 1
	_cat_t = now
	_cat = c

func _update_npcs(dt: float, pp: Vector2) -> void:
	if prof_sub != null:
		_cat = ""
		_cat_to("apart")
	_apart_t -= 1
	if _apart_t <= 0:
		_apart_t = 2
		_keep_apart(pp)
	if prof_sub != null:
		_cat_to("crowd")
	_crowd_t -= dt
	if _crowd_t <= 0.0:
		_crowd_t = 0.25
		_keep_crowd_near(pp)
	if prof_sub != null:
		_cat_to("clientes")
	if clientes != null:
		clientes.tick(dt, pp)                        # (the ones having a kebab at Don Luis's are walked about from there)
	if prof_sub != null:
		_cat_to("whisper")
	# now and then somebody you have just walked past mutters about you
	_whisper_t -= dt
	if folk.amistad.passing(dt,pp):
		_whisper_t = maxf(_whisper_t,4.0)
	if _whisper_t <= 0.0 and in_car != null and in_car.gold_edition and dlg == null and not police.chasing:
		_whisper_t = 0.35
		if absf(in_car.forward_speed()) > 1.0 and garaje_casa.gold_remark(in_car.p):
			_whisper_t = 12.0
	if _whisper_t<=0 and in_car==null and dlg==null and ultima!=null and ultima.remark():
		_whisper_t = 10.0
	if _whisper_t <= 0.0 and in_car == null and dlg == null:
		_whisper_t = 1.0
		var facing := Vector2(sin(player.h), cos(player.h))
		for n in npcs:
			if n.has_meta("natacion"):
				continue # No street gossip in the middle of a length.
			if (n.state == "busy" and paseos.corrillo_with(n)) or (eco != null and n == eco.n and eco.occupied()):
				continue
			if n.has_meta("park_guest") or n.has_meta("gc_guest") or n.id in ["saturnino","maximiliano","gachitas","tiburcia"]:
				continue
			if ultima!=null and ultima.active() and (n==ultima.n or n==ultima.lady): continue
			if n.id=="boyo": continue # Sus apartes dependen de si alguien está mirando.
			if n.has_meta("trasgo_guest"):
				continue # Diners have their own table talk.
			if n.has_meta("pandilla"):
				continue # Wait for the others to reply.
			if n.has_meta("gym_regular"):
				continue # The gym has its own exchanges.
			if n.state == "busy" and n.id == "julito":
				continue # The lifeguard has his own warnings and asides.
			if n.state == "busy" and n.has_meta("heredia_pool"):
				continue # Keep the sleeping father and the others out of street gossip here.
			if n.away or not n.visible or n.state == "fly" or n.state == "down" or n.is_barking() or n.voice == "goat":
				continue
			var to: Vector2 = n.p - pp
			if to.length() < 7.0 and to.length() > 1.5 and to.normalized().dot(facing) < -0.35:
				var pool: Array = whisper_pool(n)
				var fresh: Array = pool.filter(func(w): return not _recent_whispers.has(w))
				var line: String = String((fresh if not fresh.is_empty() else pool).pick_random())
				_recent_whispers.append(line)
				if _recent_whispers.size() > 15:
					_recent_whispers.pop_front()
				n.bark(line, 3.0)
				_whisper_t = randf_range(9.0, 17.0)
				break
	# Neighbours a long way off are moved a quarter as often (in bigger steps), without the leg-work and without
	# bumping into things: at that distance nobody can tell, and there are a lot of them.
	_npc_tick += 1
	var eye_cam := get_viewport().get_camera_3d()       # (whose feet on a pavement are worth setting down on it: chara.gd _sink)
	MapData.sunk_eye = Vector2(eye_cam.global_position.x, eye_cam.global_position.z) if eye_cam != null else pp
	MapData.sunk_eye_at = Engine.get_process_frames()
	# In a scene (a side mission's, the story's cutscenes, a talk), whoever is in its picture is never hidden nor moved in
	# jumps, however far from you and from the camera: proposal 3 of 28 Nov 2026 ("Venga y 2 y 3 también"), after the
	# mayor and his wife went missing from the Recress's night scene. Up to SCENE_REACH from the camera; the two you
	# talk with always (in a plain talk only those two: the rest of the town keeps its savings). Their distance stays
	# their own -- who turns the head to you goes by it -- only what is hidden and how often they move does not.
	var scene_on: bool = cine_lock or phase == "cutscene" or phase == "flyover"
	scene_cast = 0
	var fade_at := sqrt(npc_hide_d2)
	# (lean_tick: only those this tick moves are gone through -- those moved every tick, and the quarter of the far ones
	# whose turn it is -- from lists made again every 8 ticks, or as soon as one of them comes near; going through all
	# 300 to pass over the ones away and the far ones not due was a phone's 1 ms a tick. Optimización, 11 Dec 2026)
	if lean_vueltas:
		_npc_lists_t -= 1
		if _npc_lists_t <= 0 or _npc_lists_n != npcs.size():
			_npc_lists()
	# (the hidden ones -- further than npc_hide_d2 -- only stand there until they are near enough to be shown: whether
	# they are is looked at one tick in 16 rather than 4, half a second on a phone; in a scene one in 4 as before, as
	# the camera may be anywhere)
	var visit
	if lean_vueltas:
		_npc_jump_t -= 1
		var q4 := posmod(-_npc_tick, 4)
		visit = _npc_every + _npc_quarter[q4]
		if pp.distance_squared_to(_npc_was_at) > 20.0 * 20.0:      # (put somewhere else at once -- out of a door, after a
			_npc_jump_t = 4                                         #  scene --: those hidden round the new spot are looked
		_npc_was_at = pp                                            #  at within 4 ticks, as before, not 16; givers() too)
		if _npc_hid16.size() == 16:
			if scene_on or _npc_jump_t > 0:
				for k in range(4):
					visit.append_array(_npc_hid16[q4 + 4 * k])
			else:
				visit.append_array(_npc_hid16[posmod(-_npc_tick, 16)])
	else:
		visit = range(npcs.size())
	for i in visit:
		var n: NpcS = npcs[i]                    # (typed: its members read straight, not looked up by name; 11 Dec 2026)
		if prof_sub != null:
			_cat_to("away")
		if n.away or (phase == "boxing" and n == boxing.foe):
			continue # the ring owns both fighters, including their visibility
		if prof_sub != null:
			_cat = "skipped"
		if n._bark_t > 0.0:
			n.tick_bark(dt * 4.0 if (lean_vueltas and n.far_skip) else dt)
		if n.far_skip and (i + _npc_tick) % 4 != 0:
			continue
		var was_skip: bool = n.far_skip
		if prof_sub != null:
			_cat = "hidden"
		# (from you, or from the camera when it is nearer: in a scene you may be parked in a set 2 km off while the camera
		# films somebody in the town, the mayor and his wife outside the Recress, who were hidden; a tester, 28 Nov 2026)
		# Capture the transform once for this visibility decision. All movement
		# and the collision queries below still read the live position.
		var at_start := n.global_position
		var here_2d := Vector2(at_start.x, at_start.z)
		var eye_d2 := here_2d.distance_squared_to(MapData.sunk_eye)
		var d2: float = minf(here_2d.distance_squared_to(pp), eye_d2)
		if not others.is_empty():                # (or from another player on this screen)
			d2 = minf(d2, others_d2(here_2d))
		var pinned: bool = d2 > 25.0 and ((talk_npc != null and (n == talk_npc or n == _talk_with)) or (scene_on and eye_cam != null
				and eye_d2 < SCENE_REACH * SCENE_REACH and eye_cam.is_position_in_frustum(Vector3(here_2d.x, MapData.height(here_2d) + 1.0, here_2d.y))))
		if pinned:                               # (in the scene's picture: drawn, every frame, arms and legs too)
			scene_cast += 1
		n.far_skip = lean_npcs and not pinned and d2 > npc_far_d2 and n.state != "fly" and n.state != "down"
		if was_skip and not n.far_skip:
			_npc_lists_t = 0                     # (come near: on the every-tick list from the next)
		var own: float = n.fade_own if fade_works else 0.0      # (a reach of its own: the market's sellers, npc.gd)
		var cap: float = 0.0 if pinned else (own if own > 0.0 else fade_at)      # (fading in far off, not popping on: chara.gd fade_far)
		if n.fade_cap != cap:
			n.fade_far(cap)
		smooth(n, pinned or d2 < SMOOTH_NPC * SMOOTH_NPC)
		if (d2 > npc_hide_d2 or (own > 0.0 and d2 > own * own)) and n.state != "fly" and not pinned:
			if n.visible:
				n.visible = false
			continue
		if n.id == "koke" and koke.venue == "kueva" and not fiesta._down:
			n.visible = false
			continue
		if n.aparte != null and not bool(n.aparte["shown"]):      # (in a set off the map that you are not in: away, and still; apartes.gd)
			if n.visible:
				n.visible = false
			continue
		if not n.visible:
			n.visible = true
		if prof_sub != null:
			_cat = "far waiting"
		var far: bool = d2 > npc_far_d2 and n.state != "fly" and n.state != "down" and not pinned
		if far and (i + _npc_tick) % 4 != 0:
			continue
		if prof_sub != null:
			_cat = "far step" if far else "near"
		var ndt: float = dt * 4.0 if far else dt
		# How much of them moves (the user's 2K at 30-odd fps, 16 Nov 2026): arms, legs and head only for those in the
		# picture (or right by you); past 30 m one tick in three, in bigger steps; the standing bob only within 15 m.
		var shown: bool = not far and (pinned or d2 < 64.0 or cam.is_position_in_frustum(at_start + Vector3.UP)
				or (not other_cams.is_empty() and in_other_view(at_start + Vector3.UP)))
		var mid: bool = d2 > 30.0 * 30.0 and not pinned
		var limbs: bool = shown and (not mid or (i + _npc_tick) % 3 == 0)
		var adt: float = ndt * (3.0 if mid else 1.0)
		var bob: bool = d2 < 15.0 * 15.0 or cine_lock      # (in a scene the camera may be anywhere: everyone breathes)
		var focused: bool = n.id == "cuartos" and apuestas.focused()
		if n.state == "fly":                     # (turning about the waist, and a bounce or two: npc.gd, the user, 30 Nov 2026)
			n.vy -= 22.0 * ndt
			n.y += n.vy * ndt
			n.fly_tick(ndt)
			if n.shove(n.vel * ndt):          # bounced off a wall
				n.vel *= -0.3
			if n.y <= 0.0 and n.vy < 0.0:
				n.y = 0.0
				land_dust(n.p, n.vy < -3.0)
				if n.vy < -3.0:
					n.vy *= -0.4
					n.vel *= 0.55
					n.spin *= 0.6
					Sfx.noise(0.08, -20.0)
				else:
					n.lie_down()
					n.t = n.down_for(n.fall_up)
		elif n.state == "kebab" or n.state == "busy":
			if n.scene_idle and limbs:          # (posed by a scene, and alive: chara.gd idle_tick)
				n.idle_tick(adt)
		elif n.state == "down":                  # (on the ground, then rolled over, a push up on the hands, and up: npc.gd)
			n.t -= ndt
			if n.down_tick(ndt):
				n.state = "idle"
				n.t = 1.0
				_after_fall(n)
				n.wpts = []                 # walkers work out a new route from wherever they landed
				n.wa = -1
				n.wb = -1
				if not n.still:
					n.home = n.p
		else:
			var d_p: float = pp.distance_to(n.p)
			var talking: bool = (dlg != null and dlg.get("from") == n) or (_ask != null and _ask.get("from") == n)
			if talking:                          # (whoever you are talking to stands and faces you, even mid-walk or away from their spot: the user, 5 Dec 2026; the walk carries on afterwards)
				n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * ndt))
				if limbs:
					n.anim(false, adt, 0.0, bob)
			elif n.id=="venancio" and venancio!=null and venancio.action!="":
				var active_step: bool = venancio.move(ndt,far)
				if limbs: n.anim(active_step,adt,0.0,bob)
			elif n.still and n.p.distance_to(n.home) > 0.6:      # mission people walk back to their spot
				var back: Vector2 = (n.home - n.p).normalized()
				var was_at: Vector2 = n.p
				var pace := 1.6
				if n.id=="angelus" and nadie.active():
					pace = clampf(d_p*0.9,1.9,5.25)
				if n.id=="solteron" and ultima!=null and ultima.active() and side.stage=="calle":
					pace = clampf(d_p*0.68,1.9,5.25)
				_step(n, back, pace, far, ndt)
				n.h = lerp_angle(n.h, atan2(back.x, back.y), 1.0 - exp(-8.0 * ndt))
				n.wstuck = n.wstuck + ndt if n.p.distance_to(was_at) < 1.6 * ndt * 0.3 else 0.0
				if n.wstuck > 1.5:            # (their spot is closer to a wall or a counter than the head lets them walk: put there)
					n.wstuck = 0.0
					n.p = n.home
					n.reset_physics_interpolation()
				if limbs:
					n.anim(true, adt*1.25 if n.id=="tiburcia" else adt, 0.0, bob)
			elif n.still or (dlg != null and dlg.get("from") == n):      # those with a place to keep, and whoever you are talking to, stand
				if focused:
					n.h = lerp_angle(n.h, apuestas.idle_heading, 1.0 - exp(-6.0 * ndt))
				elif indoors and mostrador!=null and (n==mostrador.watching or n.id.begins_with("moda_")):
					# Orientar primero la cabeza. El cuerpo acompaña sólo al salir del ángulo cómodo.
					var turn_to := angle_difference(n.h,atan2(pp.x-n.p.x,pp.y-n.p.y))
					n.h += (turn_to-clampf(turn_to,-.55,.55))*(1.0-exp(-4.5*ndt))
				elif n.id=="tiburcia" and n.wave_left>0:
					var direction: Vector2 = tiburcia.facing-n.p
					n.h = lerp_angle(n.h,atan2(direction.x,direction.y),1.0-exp(-12.0*ndt))
				elif d_p < 9.0 and not (n.id=="chiki" and pintadas!=null and pintadas.painting_now()) \
						and not (gachitas!=null and ((n.id=="chiki" and gachitas.tarde.sketching) or (n==gachitas.n and gachitas.tarde.together))):
					n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * ndt))
				if limbs:
					n.anim(false, adt, 0.0, bob)
			elif n.walker:
				if n.wpts.is_empty():
					_walker_plan(n)
				if n.walker and not n.wpts.is_empty():
					var goal: Vector2 = n.wpts[n.wi]
					var gv: Vector2 = goal - n.p
					if gv.length() < 0.7:
						n.wi += 1
						n.wtries = 0
						if n.wi >= n.wpts.size():
							if paseos.horarios.walking(n):
								n.home = goal
								n.still = true
								paseos.settle(n)
							else:
								_walker_plan(n)
					else:
						var gd := gv.normalized()
						var was: Vector2 = n.p
						_step(n, gd, n.wspeed, far, ndt)
						n.h = lerp_angle(n.h, atan2(gd.x, gd.y), 1.0 - exp(-8.0 * ndt))
						n.wstuck = n.wstuck + ndt if n.p.distance_to(was) < n.wspeed * ndt * 0.3 else 0.0
						if n.wstuck > 1.5:          # walked into something and going nowhere
							n.wstuck = 0.0
							n.wtries += 1
							if n.wtries == 1:       # forget this corner, make for the next point
								n.wi += 1
								if n.wi >= n.wpts.size():
									_walker_plan(n)
							elif n.wtries == 2:     # no good either: turn round and go back along the other pavement
								var back: int = n.wa
								n.wa = n.wb
								n.wb = back
								n.wside = -n.wside
								_walker_plan(n)
							else:                   # boxed in: out onto the pavement of the nearest street, and start again
								n.wtries = 0
								n.p = _pavement(n.p)
								n.wpts = []
								n.wa = -1
								n.wb = -1
					if limbs:
						n.anim(true, adt, n.wspeed if n.id == "juani" or n.id == "gaseosas" else 0.0, bob)
			elif n.state == "walk":
				var dv: Vector2 = n.tgt - n.p
				n.t -= ndt
				if dv.length() < 0.3 or n.t <= 0.0:
					n.state = "idle"
					n.t = randf_range(1.5, 5.0)
					n.wstuck = 0.0
				elif not far:              # (far off, moved with nothing to stop them, they ended up inside the houses: they wait)
					var dir := dv.normalized()
					var was_at: Vector2 = n.p
					_step(n, dir, 1.3, far, ndt)
					n.h = lerp_angle(n.h, atan2(dir.x, dir.y), 1.0 - exp(-8.0 * ndt))
					n.wstuck = n.wstuck + ndt if n.p.distance_to(was_at) < 1.3 * ndt * 0.3 else 0.0
					if n.wstuck > 0.5:     # up against something: off somewhere else, not stood looking at it
						n.wstuck = 0.0
						n.tgt = _potter_goal(n, true)
						n.t = 6.0
				if limbs:
					n.anim(true, adt, 0.0, bob)
			else:
				n.t -= ndt
				if limbs:
					n.anim(false, adt, 0.0, bob)
				if n.t <= 0.0:
					n.state = "walk"
					n.t = 6.0
					n.wstuck = 0.0
					n.tgt = _potter_goal(n)
		# Whoever you go by turns their head to look at you, and goes on with what they were doing: nobody stops in the
		# street (or in the middle of the road) to stare. The head turns as far as a neck does; the body is its own affair.
		if n.wave_left>0 and limbs:
			n.wave_pose()
		var serving: bool = indoors and n.still and mostrador!=null and (n==mostrador.watching or n.id.begins_with("moda_"))
		if shown and (not mid or serving) and n.voice != "goat":
			if n.id=="tiburcia" and n.wave_left>0:
				n.look_at_spot(tiburcia.facing,ndt)
			else:
				n.look_at_spot(pp if not focused and (d2 < 81.0 or serving) and (n.state == "idle" or n.state == "walk") else null, ndt)
		if n.id=="venancio" and shown and venancio!=null: venancio.pose()
		if n.id=="juani" and shown and juani!=null: juani.presagios.pose()
		if n.id=="angelus" and shown and fiesta!=null and fiesta.pensador!=null:
			fiesta.pensador.pose(fiesta._down)
		n.sync()

## Where a neighbour pottering about one spot goes next: a few steps from it, with nothing in the way there and for a
## metre past it (they walked straight at walls and stood facing them a good while; the user, 3 Dec 2026: «los NPCs
## muchas veces caminan directos a paredes y se quedan de cara a ellos un buen rato»). `turn`: they have just walked
## into something; failing all else they go back the way they came.
const POTTER_MASK := 1 | 8 | 16
func _potter_goal(n, turn := false) -> Vector2:
	if prof_sub != null:
		prof_sub["#potter_goal"] = int(prof_sub.get("#potter_goal", 0)) + 1
	var space := get_world_3d().direct_space_state
	var from := Vector3(n.p.x, MapData.foot(n.p) + 1.0, n.p.y)
	var best := Vector2.INF
	var best_d := 0.0
	for k in range(6):
		var q: Vector2 = n.home + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 9.0)
		var way: Vector2 = q - n.p
		var d: float = way.length()
		if d < 1.0:
			continue
		var u: Vector2 = way / d
		var to := Vector3(q.x + u.x, MapData.foot(q) + 1.0, q.y + u.y)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, POTTER_MASK))
		if hit.is_empty():
			return q
		var free: float = from.distance_to(hit["position"]) - 1.4       # (stopping short of it, the head clear)
		if free > best_d:
			best_d = free
			best = n.p + u * free
	if best_d >= 1.5:
		return best
	for k in range(6):                       # (home is past a wall -- a house front between: somewhere free round where it
		var u2 := Vector2.from_angle(randf() * TAU)          # stands, not "home" into the wall, 5 Dec 2026, `choques`)
		var q2: Vector2 = n.p + u2 * randf_range(2.0, 5.0)
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(from, Vector3(q2.x + u2.x, MapData.foot(q2) + 1.0, q2.y + u2.y), POTTER_MASK)).is_empty():
			return q2
	var back: Vector2 = Vector2(-sin(n.h), -cos(n.h)) if turn else (n.home - n.p)
	if back.length() < 0.1:
		back = Vector2.from_angle(randf() * TAU)
	return n.p + back.normalized() * 1.5

## one step for a neighbour: properly, sliding along walls, or (far away) just moved
func _step(n, dir: Vector2, speed: float, far: bool, ndt: float) -> void:
	if far:
		if not probe_far_still:
			n.p = n.p + dir * speed * ndt
	else:
		n.walk(dir, speed)

## Parked cars far from you are taken out of the physics (see car.gd doze): there are dozens of them and each one
## costs four wheels' worth of work sixty times a second.
func _doze_cars(pp: Vector2) -> void:
	for c in cars:
		if porton.parked and c==paca_car: continue
		if coop and coop_mgr != null and (coop_mgr.is_car_remote_controlled(c) or coop_mgr.riding_as_passenger == c):
			continue
		if coop and coop_local != null and coop_local.active and coop_local.owns_car(c):
			if c.dozing:
				c.doze(false)
			smooth(c, true)
			continue
		if c == in_car:
			if c.dozing:
				c.doze(false)
			smooth(c, true)
			continue
		var d2: float = minf(c.p.distance_squared_to(pp), others_d2(c.p))      # (or from another player on this screen)
		smooth(c, minf(d2, c.p.distance_squared_to(MapData.sunk_eye)) < SMOOTH_CAR * SMOOTH_CAR)
		if c.dozing:
			if d2 < 62.0 * 62.0:
				c.doze(false)
		elif d2 > 75.0 * 75.0 and not c.running:
			c.rest_parked()

## how high whoever the camera follows is standing: the car you drive, or your own feet
func _feet_y() -> float:
	if in_car != null:
		return in_car.global_position.y
	if coop and coop_mgr != null and coop_mgr.riding_as_passenger != null and is_instance_valid(coop_mgr.riding_as_passenger):
		return coop_mgr.riding_as_passenger.global_position.y
	return player.global_position.y

## how much of the way back to its ideal spot the camera can go before a building blocks the view (0..1)
var _talk_check := 0.0
var _talk_room_to := 1.0
## how much of the way out to the talk camera's place on side `sd` is clear (as at the start of a talk)
func _talk_free(mid: Vector2, right: Vector2, dir: Vector2, k: float, sd: float) -> float:
	var off: Vector2 = (right * sd * TALK_SIDE - dir * TALK_BACK) * k
	return _clear_to(mid, atan2(-off.x, -off.y), off.length(), TALK_UP * k)

func _clear_to(pp: Vector2, yaw: float, dist: float, height: float) -> float:
	var gy := _feet_y()
	var from := Vector3(pp.x, gy + 1.6, pp.y)
	var to := Vector3(pp.x - sin(yaw) * dist, gy + height, pp.y - cos(yaw) * dist)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		return 1.0
	return clampf((from.distance_to(hit["position"]) - 0.7) / from.distance_to(to), 0.0, 1.0)

## In a scene (a camera put somewhere), whoever the camera ends up too close to is not drawn: the heads here are a metre
## across, and from inside one, or a hand's breadth from it, you see nothing else (the user's idea, 13 November 2026).
## Only the model goes (they are still there for everything else), and only those hidden here are shown again.
const CAM_TOO_CLOSE := 0.85                  # metres from the middle of a head (half a metre of head, and a bit)
var _cam_hid: Array = []

## In the riot, those between the camera and you are not hidden but seen through (the user, 21 Nov 2026: "Que durante
## la riña del jamón los NPCs detrás de ti salgan transparentes, no invisibles"): their figure at GHOST of the way to clear.
const GHOST := 0.68
var _cam_ghost: Array = []

func _ghost(n, on: bool) -> void:
	if not is_instance_valid(n) or n.get("vis") == null:
		return
	if not n.has_meta("ghost_meshes"):
		n.set_meta("ghost_meshes", n.vis.find_children("*", "GeometryInstance3D", true, false))
	for m in n.get_meta("ghost_meshes"):
		if is_instance_valid(m):
			(m as GeometryInstance3D).transparency = GHOST if on else 0.0

func _clear_lens(on: bool, hide_player := true, reverse_shot := false) -> void:
	if not hide_player or not on:                # (the riot's see-through ones: cleared whenever the riot's camera is not on)
		_ghost_lens(on and not hide_player)
	if not hide_player:
		for n in _cam_hid:                       # (anyone a scene before had hidden: back, the riot sees through instead)
			if is_instance_valid(n):
				n.vis.visible = true
		_cam_hid = []
		return
	if not on and _cam_hid.is_empty():
		return
	var close: Array = []
	if on:
		var c: Vector3 = cam.global_position
		var eye := Vector2(c.x, c.z)
		var to_player: Vector2 = player.p - eye
		var direction := to_player.normalized()
		var distance := to_player.length()
		var scan := 2.0 if hide_player and not reverse_shot else 5.0
		for n in (npcs + [player] if hide_player else npcs):
			if not is_instance_valid(n) or not n.visible:
				continue
			var ld = n.get("look_data")
			var tall: float = float(ld.get("scale", 1.0)) if ld is Dictionary else 1.0
			var at: Vector3 = n.global_position
			if absf(c.x - at.x) > scan or absf(c.z - at.z) > scan:
				continue
			if reverse_shot:
				# Dejar libre la vista del chiquillo aunque alguien cruce el pasillo.
				var point := cam.to_local(at+Vector3.UP)
				if point.z<0 and point.z>-3.3 and absf(point.x)<1.17:
					close.append(n)
					continue
			if not hide_player:
				# Big hats can cover the whole avatar even when the lens is outside the head.
				var offset := Vector2(at.x, at.z) - eye
				var depth := offset.dot(direction)
				if depth >= -0.55 and depth < distance - 0.25 and absf(offset.cross(direction)) < tall * 0.95:
					close.append(n)
					continue
			if c.distance_to(at + Vector3(0.0, 1.38 * tall, 0.0)) < CAM_TOO_CLOSE * tall or c.distance_to(at + Vector3(0.0, 0.62 * tall, 0.0)) < 0.75 * tall:
				close.append(n)
	var still: Array = []
	for n in _cam_hid:                           # those hidden here: still too close, or shown again
		if not is_instance_valid(n):
			continue
		if n in close:
			still.append(n)
		else:
			n.vis.visible = true
	for n in close:
		if not (n in still) and n.vis.visible:
			n.vis.visible = false
			still.append(n)
	_cam_hid = still

## the riot's camera over your shoulder: whoever stands between it and you, seen through
func _ghost_lens(on: bool) -> void:
	var close: Array = []
	if on:
		var c: Vector3 = cam.global_position
		var eye := Vector2(c.x, c.z)
		var to_player: Vector2 = player.p - eye
		var direction := to_player.normalized()
		var distance := to_player.length()
		for n in npcs:
			if not is_instance_valid(n) or not n.visible:
				continue
			var at: Vector3 = n.global_position
			if absf(c.x - at.x) > 5.0 or absf(c.z - at.z) > 5.0:
				continue
			var ld = n.get("look_data")
			var tall: float = float(ld.get("scale", 1.0)) if ld is Dictionary else 1.0
			var offset := Vector2(at.x, at.z) - eye
			var depth := offset.dot(direction)
			if depth >= -0.55 and depth < distance - 0.25 and absf(offset.cross(direction)) < tall * 0.95:
				close.append(n)
	for n in _cam_ghost:
		if not (n in close):
			_ghost(n, false)
	for n in close:
		if not (n in _cam_ghost):
			_ghost(n, true)
	_cam_ghost = close

const CINE_MAX_DIST := 36.0             # GTA cinematic cam jumps if car gets further than this
const CINE_MIN_TIME := 5.0              # ...or at least 5 seconds have elapsed on the current shot
const AIR_SLOW_SCALE := 0.38            # slow-motion factor during airborne car jumps

## on foot: 0 behind you, 1 through your own eyes (see foot_cam)
func set_foot_cam(mode: int, notify := false) -> void:
	foot_cam = posmod(mode, 2)
	_fp_pitch = 0.0
	if foot_cam == 1 and player != null:
		cam_yaw = player.h                       # (looking the way you face)
		_fp_eye_y = -1000.0
	if notify:
		Settings.data["foot_cam"] = foot_cam
		Settings.save()
		Sfx.beep(720.0 + foot_cam * 120.0, 0.04, 1, -18.0)
		if not hud_hidden:
			hud.toast(Loc.t("cam_mode_%d" % foot_cam), 2.0)

## through your own eyes right now: on foot, outside, and nothing that wants you seen
func foot_fp() -> bool:
	return foot_cam == 1 and not air_cine and not _on_bench() and in_car == null and not (coop and coop_mgr != null and coop_mgr.riding_as_passenger != null) and not indoors and player != null and not player.is_knocked() and not (motin != null and motin.fighting()) \
		and not (motin != null and motin.floored()) and comida.faint == null and phone_call == null and _ask == null

## through your own eyes: the HUD and the objective's marks away, and the line at the foot once you stand still
func _fp_ui(on: bool, dt: float) -> void:
	if on:
		if not _fp_ui_off:
			_fp_ui_off = true
			beacon.visible = false
		if hud.play_ui.visible:                  # (kept away: other things put it back as they finish)
			hud.play_ui.visible = false
		var calm: bool = _look_idle > 0.3 and not _fp_moving and not paused and not menu.visible and not map_open \
			and dlg == null and (phase == "play" or phase == "free") and not Input.is_action_pressed("handbrake")
		_fp_still = (_fp_still + dt) if calm else 0.0
		hud.fp_hint(_fp_still >= FP_HINT_SECS and not (camara != null and camara.on), Loc.t("fp_salir"))
		return
	_fp_still = 0.0
	hud.fp_hint(false)
	if _fp_ui_off:
		_fp_ui_off = false
		if not hud_hidden:
			if phase in ["play", "free", "talking", "boxing"]:
				hud.play_ui.visible = true
			beacon.visible = track_pick == "auto" and target != null and _raw_beacon

## your body drawn only in its shadow (through your own eyes), or back as it was
func _fp_body(hide: bool) -> void:
	if hide == _fp_hidden or player == null:
		return
	_fp_hidden = hide
	_fp_shadow_only(player.vis, hide)

func _fp_shadow_only(n: Node, on: bool) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D:
			if on:
				c.set_meta("fp_cs", c.cast_shadow)
				if c.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				else:
					c.visible = false
					c.set_meta("fp_hid", true)
			else:
				if c.has_meta("fp_cs"):
					c.cast_shadow = c.get_meta("fp_cs")
					c.remove_meta("fp_cs")
				if c.has_meta("fp_hid"):
					c.visible = true
					c.remove_meta("fp_hid")
		_fp_shadow_only(c, on)

func cycle_car_cam() -> void:
	set_car_cam((car_cam + 1) % 3, true)

func set_car_cam(mode: int, notify := false) -> void:
	car_cam = posmod(mode, 3)
	_fp_yaw = 0.0
	_fp_pitch = 0.0
	_cine_ready = false
	_cine_t = 0.0
	_cine_blocked_t = 0.0
	if in_car != null:
		in_car.set_driver_head_visible(car_cam != 1 or air_cine)
	cam.near = 0.05 if (car_cam == 1 and in_car != null and not air_cine) else 0.3
	if notify:
		Sfx.beep(720.0 + car_cam * 120.0, 0.04, 1, -18.0)
		if not hud_hidden:
			hud.toast(Loc.t("cam_mode_%d" % car_cam), 2.0)

func _stop_air_cine(instant := false) -> void:
	air_cine = false
	_air_land_t = 0.0
	if instant:
		Engine.time_scale = 1.0
		if cam != null:
			cam.fov = float(Settings.data.get("fov", 55.0))
	if in_car != null and is_instance_valid(in_car):
		in_car.set_driver_head_visible(car_cam != 1)
		if cam != null:
			cam.near = 0.05 if car_cam == 1 else 0.3

func _update_air_cine(real_dt: float) -> void:
	var bike: bool = in_car == null and (recadera.on_motorbike() or (air_cine and player != null and player.is_knocked()))
	var can_air: bool = (in_car != null or bike) and not indoors and not paused and not menu.visible and not map_open \
		and mending == null and dlg == null and not cine_lock and cam_fixed == null and (phase == "play" or phase == "free")
	if not can_air:
		if air_cine or Engine.time_scale < 0.999:
			_stop_air_cine(true)
		return
	if bike:
		_bike_air_cine(real_dt)
		_ease_air_cine(real_dt)
		return
	var c = in_car
	var ground_y: float = MapData.foot(c.p)
	var air_h: float = c.global_position.y - ground_y
	var launched: bool = c.airborne() and not c.flipped() and (
		(c._ramp_cool > 0.0 and c.air_time >= 0.12 and air_h >= 0.65) or
		(c.air_time >= 0.22 and air_h >= 1.15 and (c.vel.length() >= 7.0 or c.linear_velocity.y > 1.8)))
	if not air_cine:
		if launched:
			air_cine = true
			_air_land_t = 0.0
			_air_side = -_air_side
			_air_cine_pos = _pick_air_cine_spot(c)
			c.set_driver_head_visible(true)
			cam.near = 0.3
	else:
		if not c.airborne() or c.vel.length() < 2.0:
			_air_land_t += real_dt
			if _air_land_t >= 0.22 or c.vel.length() < 1.5:
				air_cine = false
				c.set_driver_head_visible(car_cam != 1)
				cam.near = 0.05 if car_cam == 1 else 0.3
		else:
			_air_land_t = 0.0
			if _air_cine_pos.distance_to(c.global_position) > 36.0:
				_air_cine_pos = _pick_air_cine_spot(c)
	_ease_air_cine(real_dt)

## the same shot for a motorbike off a ramp (recadera.gd, salto_moto.gd): from the take-off till it lands or throws you
func _bike_air_cine(real_dt: float) -> void:
	var up: bool = recadera.jump.flying
	if not air_cine:
		if up and recadera.jump.air_time >= 0.06 and recadera.speed > 4.5:
			air_cine = true
			_air_land_t = 0.0
			_air_side = -_air_side
			_air_cine_pos = _pick_air_cine_spot(recadera)
			cam.near = 0.3
	elif up:
		_air_land_t = 0.0
	else:
		_air_land_t += real_dt
		if _air_land_t >= (0.7 if player.is_knocked() else 0.22):
			air_cine = false

func _ease_air_cine(real_dt: float) -> void:
	var want_scale: float = AIR_SLOW_SCALE if air_cine else 1.0
	if absf(Engine.time_scale - want_scale) > 0.002:
		Engine.time_scale = move_toward(Engine.time_scale, want_scale, real_dt * (3.5 if air_cine else 4.8))
	else:
		Engine.time_scale = want_scale
	var base_fov: float = float(Settings.data.get("fov", 55.0))
	var want_fov: float = base_fov - 8.0 if air_cine else (_talk_fov if _talk_fov > 0.0 else (cine_fov if cine_fov > 0.0 else base_fov))
	if absf(cam.fov - want_fov) > 0.05:
		cam.fov = lerpf(cam.fov, want_fov, 1.0 - exp(-6.0 * real_dt))
	else:
		cam.fov = want_fov

func _cam_spot_clear(from: Vector3, to: Vector3) -> Vector3:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		return to
	var dist := from.distance_to(to)
	if dist < 0.1:
		return to
	var frac := clampf((from.distance_to(hit["position"]) - 0.8) / dist, 0.22, 1.0)
	return from.lerp(to, frac)

## A scene's camera that glides from about `want_a` to about `want_b` looking at `at`, with no house between it and what
## it shows (the user, 21 Nov 2026: "La cámara de la Chiki cuando te enseña los grafitis y la de Alberto cuando enseña el
## pueblo muchas veces acaba clippeada entre edificios y no se ve el objetivo"). The two places are tried as they are,
## then turned round `at` a little either way, and a little higher; each end is pulled in short of the first wall
## between it and `at`. The first pair, in that order, that keeps at least `keep` of the distance at both ends and has
## nothing across the glide is the one: straight on from closer beats from the side further off, which in a narrow
## street looked along the wall and hardly showed the painting on it. If none does, the pair that stands furthest out.
## Each place keeps its height over its own ground. [from_a, from_b]
func scene_shot(at: Vector3, want_a: Vector3, want_b: Vector3, keep := 0.45) -> Array:
	var space := get_world_3d().direct_space_state
	var best: Array = [want_a, want_b]
	var best_m := -1.0
	for pass_keep in [keep, keep * 0.6]:         # (a second pass a little closer, higher up, before settling for the furthest)
		for turn in ([0.0, 0.4, -0.4, 0.8, -0.8] if pass_keep == keep else [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]):      # (side-on only as a last resort)
			for lift in ([0.0, 3.0] if pass_keep == keep else [0.0, 3.0, 6.0]):
				var a := _shot_turned(at, want_a, turn, lift)
				var b := _shot_turned(at, want_b, turn, lift)
				var fa := _shot_clear(space, at, a)
				var fb := _shot_clear(space, at, b)
				var a2 := _shot_room(space, at.lerp(a, fa), at)
				var b2 := _shot_room(space, at.lerp(b, fb), at)
				var glide := _shot_open(space, a2, b2)
				if fa >= pass_keep and fb >= pass_keep and glide:
					return [a2, b2]
				if not glide:
					b2 = a2.lerp(at, 0.12)               # (the glide would cross a corner: a slow push in instead)
				var m := minf(at.distance_to(a2), at.distance_to(b2))
				if m > best_m + 0.5:
					best_m = m
					best = [a2, b2]
	return best

func _shot_turned(at: Vector3, want: Vector3, turn: float, lift: float) -> Vector3:
	var flat := Vector2(want.x - at.x, want.z - at.z).rotated(turn)
	var p := Vector2(at.x, at.z) + flat
	return Vector3(p.x, MapData.height(p) + (want.y - MapData.height(Vector2(want.x, want.z))) + lift, p.y)

## how much of the way from `at` out to `to` is clear of houses and walls (1 = all of it; short of a wall, 0.6 m off it)
func _shot_clear(space: PhysicsDirectSpaceState3D, at: Vector3, to: Vector3) -> float:
	var d := at.distance_to(to)
	if d < 0.5:
		return 1.0
	var dir := (to - at) / d
	var start := at + dir * 0.4                  # (off the wall the thing shown is painted on)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start, to, 1))
	if hit.is_empty():                           # (and back the other way: a face turned only to the camera, a board, a
		hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(to, start, 1))      # rail, is not hit from the wall's side)
	if hit.is_empty():
		return 1.0
	return clampf((at.distance_to(hit["position"]) - 0.6) / d, 0.0, 1.0)

## a camera place moved off a wall right beside it (in an alley, a wall filled half the picture), if from there it
## still sees `at`
func _shot_room(space: PhysicsDirectSpaceState3D, p: Vector3, at: Vector3) -> Vector3:
	var look := Vector2(at.x - p.x, at.z - p.z)
	if look.length() < 0.5:
		return p
	var right := Vector2(-look.y, look.x).normalized()
	var q := p
	for side in [1.0, -1.0]:
		var to: Vector3 = q + Vector3(right.x, 0.0, right.y) * float(side) * 1.8
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(q, to, 1))
		if not hit.is_empty():
			q -= Vector3(right.x, 0.0, right.y) * float(side) * (1.8 - q.distance_to(hit["position"]))
	if q != p and _shot_clear(space, at, q) < 1.0:
		return p
	return q

## nothing between two camera places, looked at both ways (a ray that starts inside a house does not see its walls)
func _shot_open(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	if a.distance_to(b) < 0.05:
		return true
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty() \
		and space.intersect_ray(PhysicsRayQueryParameters3D.create(b, a, 1)).is_empty()

func _pick_air_cine_spot(c) -> Vector3:
	var dir2: Vector2 = c.vel.normalized() if c.vel.length() > 1.5 else Vector2(sin(c.h), cos(c.h))
	var right2 := Vector2(-dir2.y, dir2.x) * _air_side
	var at: Vector3 = c.global_position if c != recadera else player.global_position
	var focus: Vector3 = at + Vector3(0.0, 0.9, 0.0)
	for mult in [1.0, -1.0]:
		var cand2: Vector2 = c.p + dir2 * 11.5 + right2 * (7.5 * mult)
		var gy: float = MapData.height(cand2)
		var cand := Vector3(cand2.x, maxf(gy + 1.5, at.y - 0.4), cand2.y)
		var cleared := _cam_spot_clear(focus, cand)
		if cleared.distance_to(focus) >= 4.5:
			cleared.y = maxf(cleared.y, MapData.height(Vector2(cleared.x, cleared.z)) + 0.8)
			return cleared
	var fallback: Vector3 = at - Vector3(dir2.x * 9.0, -2.2, dir2.y * 9.0)
	fallback.y = maxf(fallback.y, MapData.height(Vector2(fallback.x, fallback.z)) + 1.0)
	return fallback

func _pick_cine_spot(c) -> Vector3:
	var spd: float = c.vel.length()
	var dir2: Vector2 = c.vel.normalized() if spd > 2.0 else Vector2(sin(c.h), cos(c.h))
	var right2 := Vector2(-dir2.y, dir2.x)
	var focus: Vector3 = c.global_position + Vector3(0.0, 1.1, 0.0)
	var lead: float = clampf(spd * 1.45, 11.0, 26.0)
	# Strategic GTA-style roadside/corner/low/high camera angles
	var presets: Array = [
		[lead, 5.4, 2.0],               # roadside ahead-right: car rockets past
		[lead * 0.92, -5.4, 2.2],       # roadside ahead-left
		[lead * 0.85, 8.2, 7.2],        # high sweeping street corner
		[lead * 0.68, -4.2, 0.95],      # dramatic low-angle kerbside
	]
	for tries in range(presets.size()):
		var p_idx: int = (_cine_style + tries) % presets.size()
		var pr: Array = presets[p_idx]
		var cand2: Vector2 = c.p + dir2 * float(pr[0]) + right2 * float(pr[1])
		var gy: float = MapData.height(cand2)
		var cand := Vector3(cand2.x, gy + float(pr[2]), cand2.y)
		var cleared := _cam_spot_clear(focus, cand)
		if cleared.distance_to(focus) >= 4.2:
			cleared.y = maxf(cleared.y, MapData.height(Vector2(cleared.x, cleared.z)) + 0.65)
			_cine_style = (p_idx + 1) % presets.size()
			return cleared
	_cine_style = (_cine_style + 1) % presets.size()
	var fb2: Vector2 = c.p - dir2 * 10.5 + right2 * 4.5
	return Vector3(fb2.x, MapData.height(fb2) + 3.2, fb2.y)

func _update_camera(dt: float, pp: Vector2, speed: float, _cl: float) -> void:
	_fp_drawn = false
	if dron != null and dron.on:                 # the drone up: the camera where you fly it (dron.gd)
		view_fixed = false
		dron.camera(dt)
		return
	if recuerdos!=null and recuerdos.street!=null and recuerdos.street.watching:
		view_fixed = true
		recuerdos.street.camera()
		_clear_lens(true,true,true)
		return
	if recuerdos!=null and recuerdos.balcony!=null and recuerdos.balcony.watching:
		view_fixed = true
		recuerdos.balcony.camera()
		_clear_lens(true,true,recuerdos.balcony.reverse_shot())
		return
	view_fixed = cam_fixed != null
	if cam_fixed != null:                        # standing outside, watching the shutter
		cam.near = 0.3
		cam_pos = cam_pos.lerp(cam_fixed[0], 1.0 - exp(-3.5 * dt))
		cam_look = cam_look.lerp(cam_fixed[1], 1.0 - exp(-6.0 * dt))
		cam.position = cam_pos
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		_clear_lens(true)
		return
	if motin != null and motin.fighting():                         # the riot: close in over your right shoulder
		cam.near = 0.3
		var mf := Vector2(sin(cam_yaw), cos(cam_yaw))
		var hand_side := Vector2(mf.y, -mf.x)
		var over: Vector2 = pp - mf * 3.8 + hand_side * 1.35
		var my := _feet_y()
		var pivot := Vector3(pp.x, my + 1.6, pp.y)
		var arm := pp - over
		var room := _clear_to(pp, atan2(arm.x, arm.y), arm.length(), 2.55)
		var desired := pivot.lerp(Vector3(over.x, my + 2.55, over.y), room)
		var candidate := cam_pos.lerp(desired, 1.0 - exp(-9.0 * dt))
		var behind := pp - Vector2(candidate.x, candidate.z)
		var clear := _clear_to(pp, atan2(behind.x, behind.y), behind.length(), candidate.y - my)
		cam_pos = pivot.lerp(candidate, clear)
		cam_look = cam_look.lerp(Vector3(pp.x + mf.x * 3.5, my + 1.25, pp.y + mf.y * 3.5), 1.0 - exp(-12.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
		cam.look_at(cam_look)
		_clear_lens(true, false)
		motin.face_bars(cam)
		return
	_clear_lens(false)
	# Inside anywhere enclosed (a set of its own -- the V.I.P., the Recress, the Papelería Rocas -- or Kebab Luis's
	# house): a fixed camera, high in a corner and at an angle, closer when you talk to somebody (entradas.gd; the user,
	# 16 November 2026: better than seeing through your own eyes, which it was from 13 November: the whole place is in
	# sight). `first_person` stays false.
	if first_person:
		first_person = false
		player.vis.visible = true
	if pool_visit != null and pool_visit.camera(dt, pp):
		view_fixed = false
		return
	if entradas.camera(dt, pp):
		view_fixed = true
		cam.near = 0.3
		shake = maxf(0.0, shake - dt * 2.2)
		comida.tilt(cam)
		return
	if _talk_camera():
		return
	if _car_idle_on and standby_on:              # standing by (in a car or on foot): shots of you from round about
		_idle_camera(dt, pp)
		return
	# --- Stunt-jump airborne slow-motion cinematic camera ---
	if air_cine:
		cam.near = 0.3
		var flyer: Vector3 = in_car.linear_velocity if in_car != null else recadera.linear_velocity
		var car_focus: Vector3 = (in_car if in_car != null else player).global_position + Vector3(0.0, 0.75, 0.0)
		var drift: Vector3 = Vector3(flyer.x, 0.0, flyer.z) * (dt * 0.14)
		_air_cine_pos += drift
		_air_cine_pos.y = maxf(_air_cine_pos.y, MapData.height(Vector2(_air_cine_pos.x, _air_cine_pos.z)) + 0.85)
		cam_pos = _air_cine_pos
		cam_look = cam_look.lerp(car_focus, 1.0 - exp(-14.0 * dt)) if cam_look.distance_to(car_focus) < 30.0 else car_focus
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.4)
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		comida.tilt(cam)
		return
	# --- Driving Mode 1: First-person POV (inside car, driver's head hidden, view from above shoulders) ---
	if in_car != null and car_cam == 1:
		cam.near = 0.05
		in_car.set_driver_head_visible(false)
		if _look_idle > 1.4:
			var rec := 1.0 - exp(-4.5 * dt)
			_fp_yaw = lerpf(_fp_yaw, 0.0, rec)
			_fp_pitch = lerpf(_fp_pitch, 0.0, rec)
		var pov: Transform3D = in_car.driver_pov()
		var look_b := Basis(Vector3.UP, _fp_yaw) * Basis(Vector3.RIGHT, _fp_pitch)
		var fp_b := (pov.basis * look_b).orthonormalized()
		shake = maxf(0.0, shake - dt * 2.2)
		var jitter := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.09)
		cam.global_transform = Transform3D(fp_b, pov.origin + jitter)
		cam_pos = pov.origin
		cam_look = pov.origin - fp_b.z * 8.0
		comida.tilt(cam)
		return
	# --- Driving Mode 2: GTA-style strategic cinematic camera ---
	if in_car != null and car_cam == 2:
		cam.near = 0.3
		in_car.set_driver_head_visible(true)
		var car_3d: Vector3 = in_car.global_position + Vector3(0.0, 0.95, 0.0)
		_cine_t += dt
		if _cine_ready:
			var los := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_cine_pos, car_3d, 1))
			_cine_blocked_t = (_cine_blocked_t + dt) if not los.is_empty() else 0.0
		if not _cine_ready or _cine_pos.distance_to(car_3d) > CINE_MAX_DIST or _cine_t >= CINE_MIN_TIME or _cine_blocked_t > 0.4:
			_cine_pos = _pick_cine_spot(in_car)
			_cine_ready = true
			_cine_t = 0.0
			_cine_blocked_t = 0.0
			cam_pos = _cine_pos
			cam_look = car_3d
		else:
			cam_pos = _cine_pos
			var vel_lead: Vector3 = Vector3(in_car.linear_velocity.x, 0.0, in_car.linear_velocity.z) * 0.14
			cam_look = cam_look.lerp(car_3d + vel_lead, 1.0 - exp(-10.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.25)
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		comida.tilt(cam)
		return
	# --- On foot through your own eyes (foot_cam 1) ---
	if foot_fp():
		_fp_drawn = true
		cam.near = 0.05
		var head: Vector3 = player.vis.global_transform * Vector3(0.0, 1.42, 0.0)      # (the head at rest: the sway is ours, below)
		var fwd := Vector3(sin(cam_yaw), 0.0, cos(cam_yaw))
		var eye: Vector3 = head + fwd * 0.14       # (the eyes, a little before the middle of the head)
		_fp_eye_y = eye.y if absf(_fp_eye_y - eye.y) > 0.8 else lerpf(_fp_eye_y, eye.y, 1.0 - exp(-16.0 * dt))      # (kerbs and steps, softened)
		eye.y = _fp_eye_y
		var walking: bool = _fp_moving and speed > 0.5 and player._hop <= 0.0 and player._drop <= 0.0     # (not in the air; is_on_floor never says yes here: walk() puts the feet down itself)
		_fp_sway = lerpf(_fp_sway, 1.0 if walking else 0.0, 1.0 - exp(-(7.0 if walking else 4.0) * dt))
		if walking:
			_fp_step = fmod(_fp_step + dt * speed * 1.2, TAU * 64.0)
		elif _fp_sway < 0.02:
			_fp_step = 0.0
		var amp: float = _fp_sway * clampf(speed / 5.2, 0.6, 1.45) if walking else _fp_sway
		var side := Vector3(fwd.z, 0.0, -fwd.x)
		eye += Vector3.UP * (-absf(sin(_fp_step)) * 0.06 + 0.03) * amp + side * sin(_fp_step) * 0.026 * amp
		var b := (Basis(Vector3.UP, cam_yaw + PI) * Basis(Vector3.RIGHT, _fp_pitch + sin(_fp_step * 2.0) * 0.006 * amp)
			* Basis(Vector3.FORWARD, sin(_fp_step) * 0.014 * amp)).orthonormalized()
		if camara != null and camara.on:              # (the Juani's camera up: held in the hand, and the breath: camara.gd)
			b = (b * camara.hand(dt, walking, speed)).orthonormalized()
		shake = maxf(0.0, shake - dt * 2.2)
		cam.global_transform = Transform3D(b, eye + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.08))
		cam_pos = eye
		cam_look = eye - b.z * 8.0
		comida.tilt(cam)
		return
	# --- Default Mode 0: Third-person orbit camera ---
	cam.near = 0.3
	var cam_car = in_car if in_car != null else (coop_mgr.riding_as_passenger if (coop and coop_mgr != null and coop_mgr.riding_as_passenger != null and is_instance_valid(coop_mgr.riding_as_passenger)) else null)
	if in_car != null:
		in_car.set_driver_head_visible(true)
	var dist := ((10.5 + speed * 0.12) if cam_car != null else (4.4 if indoors else 7.5)) * cam_zoom
	var flat := dist * cos(cam_pitch)
	var height := maxf(0.45, 1.6 + dist * sin(cam_pitch))
	# Ease under the silos shed before the chase camera meets the first rib.
	if pp.y < -1124 and pp.y > -1190 and absf(pp.x-82)<7 and MapData.town=="" and not indoors:
		var low := preload("res://scripts/ruta_bascula.gd").under_roof(pp,_feet_y(),cam_yaw)
		flat = lerpf(flat,minf(flat,5.6),low)
		height = lerpf(height,minf(height,2.14),low)
	elif cam_car!=null and not indoors and MapData.town=="" and pp.x>552 and pp.x<634 and pp.y> -519 and pp.y< -462:
		var low := preload("res://scripts/atajo_placas.gd").clearance(pp,cam_yaw)
		flat = lerpf(flat,minf(flat,5.3),low)
		height = lerpf(height,minf(height,1.96),low)
	elif cam_car!=null and not indoors and MapData.town=="" and (
			(pp.x>498 and pp.x<552 and pp.y> -519 and pp.y< -481) or
			(pp.x>344 and pp.x<369 and pp.y> -591 and pp.y< -566)):
		var low := preload("res://scripts/salto_vendimia.gd").camera_clearance(pp,cam_yaw)
		flat = lerpf(flat,minf(flat,5.75),low)
		height = lerpf(height,minf(height,2.14),low)
	# if a building is in the way, slide in along the same line rather than jumping somewhere else
	var clear := _clear_to(pp, cam_yaw, flat, height)
	pull += (maxf(0.12, clear) - pull) * (1.0 - exp(-8.0 * dt))
	var gy := _feet_y()
	var want := Vector3(pp.x - sin(cam_yaw) * flat * pull, gy + 1.6 + (height - 1.6) * pull, pp.y - cos(cam_yaw) * flat * pull)
	if not indoors:                              # never under the hill behind you
		want.y = maxf(want.y, MapData.height(Vector2(want.x, want.z)) + 0.5)
	cam_pos = cam_pos.lerp(want, 1.0 - exp(-(9.0 if cam_car != null else 7.0) * dt))
	cam_look = cam_look.lerp(Vector3(pp.x, gy + 1.6, pp.y), 1.0 - exp(-14.0 * dt))
	shake = maxf(0.0, shake - dt * 2.2)
	cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
	if cam.position.distance_to(cam_look) > 0.1:
		cam.look_at(cam_look)
	comida.tilt(cam)

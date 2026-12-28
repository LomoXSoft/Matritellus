extends RefCounted
## The sun on a phone (Optimización, 26 Dec 2026). Its renderer draws a light with shadows apart, and adds it on top of a
## picture already turned into the screen's colours: the same sun that is right on a computer burnt white the faces, the
## walls and the pavements. SHARE of it gives, within a few levels, the picture there is without shadows (measured in nine
## places). The computer's renderer, and a phone at Muy baja (no shadows), keep the whole of it.
## Whoever wants the whole sun divides its strength by its meta "share".
const SHARE := 0.27
# in a room only the figures take it, on top of the lamps. Where there are more of these the skin came out pale and yellow
# (measured in all of them, 27 Dec 2026: with these three it is as in the street)
const ROOF := 0.1
const BRIGHT := {"casa_dentro": 0.03, "super_dentro": 0.06, "merkocarry_dentro": 0.06, "cuevas_dentro": 0.06, "recress_sala": 0.06,
	"rocas": LAMPS, "noche_dentro": LAMPS, "copisteria_dentro": LAMPS, "correos_dentro": LAMPS, "aseos_dentro": LAMPS,
	"boyo_dentro": LAMPS, "chinos_dentro": LAMPS, "vet2_dentro": LAMPS, "vipshop": LAMPS}
const LAMPS := 0.005                             # next to none (not 0: a light less is other shaders to make)

const RALLY := 0.2                               # (Rally Tunero's own sun, with more light all round: rally_pista.gd)

static func burns(sun: DirectionalLight3D) -> bool:
	return sun.shadow_enabled and RenderingServer.get_current_rendering_method() == "gl_compatibility"

## the share for the room you are in
static func roof(room) -> float:
	return ROOF if room == null else float(BRIGHT.get(String(room.get_script().resource_path).get_file().get_basename(), ROOF))

## the sun left at `share` of the strength it has now
static func weaken(sun: DirectionalLight3D, share: float) -> void:
	sun.light_energy *= share
	sun.set_meta("share", share)

## The sun seen in the sky is drawn with the light's own strength, and a weakened one came out grey: another light, that only
## the sky takes, keeps the whole of it. Made the first time it is needed (never on a computer's renderer).
static func in_sky(sun: DirectionalLight3D, shown: bool) -> void:
	var share := float(sun.get_meta("share", 1.0))
	var disc := sun.get_node_or_null("SkySun") as DirectionalLight3D
	if disc == null:
		if share >= 1.0:
			return
		disc = DirectionalLight3D.new()
		disc.name = "SkySun"
		disc.sky_mode = DirectionalLight3D.SKY_MODE_SKY_ONLY
		sun.add_child(disc)
	disc.visible = shown
	disc.light_color = sun.light_color
	disc.light_energy = sun.light_energy / share
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY

## whether it is meant to be seen in the sky
static func seen(sun: DirectionalLight3D) -> bool:
	var disc := sun.get_node_or_null("SkySun") as DirectionalLight3D
	return disc.visible if disc != null else sun.sky_mode == DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY

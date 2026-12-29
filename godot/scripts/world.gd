extends Node3D
## Builds the static town from MapData: ground, land use, streets, real building footprints (Catastro),
## trees, landmarks — and the static physics colliders for all of it.

const Parts = preload("res://scripts/parts.gd")
const Tex = preload("res://scripts/texturas.gd")
const Tela = preload("res://scripts/tela.gd")
const PlazaS = preload("res://scripts/plaza.gd")
const CoopS = preload("res://scripts/coop.gd")
const IglesiaS = preload("res://scripts/iglesia.gd")
const SaludS = preload("res://scripts/salud.gd")
const PetrilS = preload("res://scripts/petril.gd")
const MolinoS = preload("res://scripts/molino.gd")
const TorosS = preload("res://scripts/toros.gd")
const CalasanzS = preload("res://scripts/calasanz.gd")
const FarmaciaS = preload("res://scripts/farmacia.gd")
const CaridadS = preload("res://scripts/caridad.gd")
const SantaAnaS = preload("res://scripts/santaana.gd")
const ColegioS = preload("res://scripts/colegio.gd")
const CuartelS = preload("res://scripts/cuartel.gd")
const ComunalS = preload("res://scripts/comunal.gd")
const ToledanoS = preload("res://scripts/toledano.gd")
const KebabDeluxeS = preload("res://scripts/kebabdeluxe.gd")
const RotondaS = preload("res://scripts/rotonda.gd")
const IesS = preload("res://scripts/ies.gd")
const MasAhorroS = preload("res://scripts/masahorro.gd")
const NocheS = preload("res://scripts/noche.gd")
const MerkocarryS = preload("res://scripts/merkocarry.gd")
const CorreosS = preload("res://scripts/correos.gd")
const FerialS = preload("res://scripts/ferial.gd")
const BancoSanchoS = preload("res://scripts/bancosancho.gd")
const MercamonaS = preload("res://scripts/mercamona.gd")
const TodopizzaS = preload("res://scripts/todopizza.gd")
const TeleDurumS = preload("res://scripts/teledurum.gd")
const ChinosS = preload("res://scripts/chinos.gd")
const TotiS = preload("res://scripts/toti.gd")
const Salvador2S = preload("res://scripts/salvador2.gd")
const CulturaS = preload("res://scripts/cultura.gd")
const SebastianS = preload("res://scripts/sebastian.gd")
const CristobalS = preload("res://scripts/cristobal.gd")
const AlmazaraS = preload("res://scripts/almazara.gd")
const AsadorS = preload("res://scripts/asador.gd")
const RizeS = preload("res://scripts/rize.gd")
const CuevasS = preload("res://scripts/cuevas.gd")
const TravesiaS = preload("res://scripts/travesia.gd")
const MatiasS = preload("res://scripts/matias.gd")
const Ctol20S = preload("res://scripts/ctol20.gd")
const RotondaEstacionS = preload("res://scripts/rotonda_estacion.gd")
const CristopradoS = preload("res://scripts/cristoprado.gd")
const ResidenciaS = preload("res://scripts/residencia.gd")
const PaseoS = preload("res://scripts/paseo.gd")
const SiloS = preload("res://scripts/silo.gd")
const CasaFueraS = preload("res://scripts/casa_fuera.gd")
const SopissS = preload("res://scripts/sopiss.gd")
const ClinicaS = preload("res://scripts/clinica.gd")
const Stana2S = preload("res://scripts/stana2.gd")
const MiradorS = preload("res://scripts/mirador.gd")
const BeigeS = preload("res://scripts/beige.gd")
const MaxiprecioS = preload("res://scripts/maxiprecio.gd")
const TetoqaS = preload("res://scripts/tetoqa.gd")
const PisacastanaS = preload("res://scripts/pisacastana.gd")
const OpticaS = preload("res://scripts/optica.gd")
const EntradaS = preload("res://scripts/entrada.gd")
const RotondaNorteS = preload("res://scripts/rotonda_norte.gd")
const CementerioS = preload("res://scripts/cementerio.gd")
const RequejoS = preload("res://scripts/requejo.gd")
const CruceS = preload("res://scripts/cruce.gd")
const ColegioPubS = preload("res://scripts/colegiopub.gd")
const LapizS = preload("res://scripts/lapiz.gd")
const MiguelAngelS = preload("res://scripts/miguelangel.gd")
const ViveroS = preload("res://scripts/vivero.gd")
const ParquePatos = preload("res://scripts/parque_patos.gd")
var parque_patos: ParquePatos
const PiscinaVerano = preload("res://scripts/piscina_verano.gd")
var piscina_verano: PiscinaVerano
const Climatizada := preload("res://scripts/climatizada.gd")
var climatizada: Climatizada
const PolideportivoS = preload("res://scripts/polideportivo.gd")
const CampoNuevoS = preload("res://scripts/camponuevo.gd")
const EstacionS = preload("res://scripts/estacion.gd")
const EstacionParqueS = preload("res://scripts/estacion_parque.gd")
const VeterinarioS = preload("res://scripts/veterinario.gd")
const SorpassoS = preload("res://scripts/sorpasso.gd")
const TorreAguaS = preload("res://scripts/torreagua.gd")
const RealBancoS = preload("res://scripts/real_banco.gd")
const RealEntradaS = preload("res://scripts/real_entrada.gd")
const RealJoyaS = preload("res://scripts/real_joya.gd")
const RealChuchesS = preload("res://scripts/real_chuches.gd")
const RealBarS = preload("res://scripts/real_bar.gd")
const RealGrisS = preload("res://scripts/real_gris.gd")
const RealPasoS = preload("res://scripts/real_paso.gd")
const RealMiradorS = preload("res://scripts/real_mirador.gd")
const RealEsquinaS = preload("res://scripts/real_esquina.gd")
const RealParroquiaS = preload("res://scripts/real_parroquia.gd")
const RealCruceS = preload("res://scripts/real_cruce.gd")
const RealLadrilloS = preload("res://scripts/real_ladrillo.gd")
const RealGarraS = preload("res://scripts/real_garra.gd")
const RealPortonS = preload("res://scripts/real_porton.gd")
const RealPalmaS = preload("res://scripts/real_palma.gd")
const PalmaEstancoS = preload("res://scripts/palma_estanco.gd")
const Vet2S = preload("res://scripts/vet2.gd")
const RealOcreS = preload("res://scripts/real_ocre.gd")
const RealGradosS = preload("res://scripts/real_grados.gd")
const RealLargoS = preload("res://scripts/real_largo.gd")
const RealBlancaS = preload("res://scripts/real_blanca.gd")
const RealSalvadorS = preload("res://scripts/real_salvador.gd")
const RealCasonaS = preload("res://scripts/real_casona.gd")
const RealCorralS = preload("res://scripts/real_corral.gd")
const RealMarcosS = preload("res://scripts/real_marcos.gd")
const RealDanyS = preload("res://scripts/real_dany.gd")
const RealTorreS = preload("res://scripts/real_torre.gd")
const SalvViejaS = preload("res://scripts/salv_vieja.gd")
const SalvSolarS = preload("res://scripts/salv_solar.gd")
const SalvCuatroS = preload("res://scripts/salv_cuatro.gd")
const SalvBarS = preload("res://scripts/salv_bar.gd")
const SalvEsquinaS = preload("res://scripts/salv_esquina.gd")
const SalvBazarS = preload("res://scripts/salv_bazar.gd")
const SalvTreceS = preload("res://scripts/salv_trece.gd")
const SalvQuinceS = preload("res://scripts/salv_quince.gd")
const SalvDiecisieteS = preload("res://scripts/salv_diecisiete.gd")
const SalvDiecinueveS = preload("res://scripts/salv_diecinueve.gd")
const SalvVeintiunoS = preload("res://scripts/salv_veintiuno.gd")
const SalvLaborS = preload("res://scripts/salv_labor.gd")
const SalvCervantesS = preload("res://scripts/salv_cervantes.gd")
const TinfTreceS = preload("res://scripts/tinf_trece.gd")
const TinfBarberiaS = preload("res://scripts/tinf_barberia.gd")
const TinfCatorceS = preload("res://scripts/tinf_catorce.gd")
const TinfSolarS = preload("res://scripts/tinf_solar.gd")
const TinfDieciseisS = preload("res://scripts/tinf_dieciseis.gd")
const TinfC18S = preload("res://scripts/tinf_c18.gd")
const TinfC20S = preload("res://scripts/tinf_c20.gd")
const TinfC22S = preload("res://scripts/tinf_c22.gd")
const TinfC7S = preload("res://scripts/tinf_c7.gd")
const PlasticosS = preload("res://scripts/plasticos.gd")
const HostalS = preload("res://scripts/hostal.gd")
const TinfOpticaS = preload("res://scripts/tinf_optica.gd")
const TinfFarmaciaS = preload("res://scripts/tinf_farmacia.gd")
const TinfMuralS = preload("res://scripts/tinf_mural.gd")
const VinasParqueS = preload("res://scripts/vinas_parque.gd")
const VinX2S = preload("res://scripts/vin_x2.gd")
const PaloMuroS = preload("res://scripts/palo_muro.gd")
const PaloIsletaS = preload("res://scripts/palo_isleta.gd")
const RealVallaS = preload("res://scripts/real_valla.gd")
const RealPaloS = preload("res://scripts/real_palo.gd")
const SalvAtrioS = preload("res://scripts/salv_atrio.gd")
const ArcosPiedraS = preload("res://scripts/arcos_piedra.gd")
const PancartaS = preload("res://scripts/pancarta.gd")
const Detalles = preload("res://scripts/detalles.gd")
const Toro = preload("res://scripts/toro.gd")
const Empedrado = preload("res://scripts/empedrado.gd")
const CamEmpedrado = preload("res://scripts/camunas_empedrado.gd")      # Camuñas (a town to travel to, MapData.town): its paving,
const CamRelojS = preload("res://scripts/camunas_reloj.gd")             # its town clock,
const CamPlazaS = preload("res://scripts/camunas_plaza.gd")             # the clock's square
const CamIglesiaS = preload("res://scripts/camunas_iglesia.gd")         # and its church
const CamParadasS = preload("res://scripts/camunas_paradas.gd")         # its bus shelters
const Matojos = preload("res://scripts/matojos.gd")
const Campo = preload("res://scripts/campo.gd")
const Fachadas = preload("res://scripts/fachadas.gd")
const CasasS = preload("res://scripts/casas.gd")
const LotesS = preload("res://scripts/lotes.gd")

const L_WORLD := 1      # physics layers: 1 world, 2 cars, 4 characters
const ROAD_Y := -0.18   # flat layers are stacked just below the ground you drive on, so the top of the asphalt is the physics ground

var mill_blades: Node3D
## Rect2s on the map (x, z) where the street gets no random furniture (props.gd _place_furniture) and no car parked at
## random when a game begins (game.gd): a hand-built car park or square of its own (the Polideportivo's car park; Pretil
## and Sistemas, 28 Nov 2026). Filled by the hand-built places while the town is built, before props.gd places things.
var sin_muebles: Array = []
var extra_props: Array = []       # [kind, where (Vector2), heading, variant]: street furniture that hand-built places saw in their photos (props.gd stands it there, to be knocked over like the rest)
var hand_tags: Array = []         # [where (Vector2, on the wall), outwards (Vector2), room (m), ground y]: walls a house built by hand saw graffiti on in its photo (casas.gd "pintada"; props.gd gives them a peña's tag before any other)
var extra_ramps: Array = []       # [where (Vector2), heading]: builders' skips with boards against them (props.gd makes ramps of them)
var extra_terrazas: Array = []    # [centre, direction] of terrazas that hand-built places want (props.gd furnishes them)
var _hands: Array = []           # [hour hand, minute hand] for each face of the plaza clock
var tree_info: Array = []       # per tree: {p, kind, s, leaf_i, shape, down}
var _trunk_mm: MultiMesh
var _leaf_mm: Array = [null, null, null, null]
var body: StaticBody3D          # ground, buildings, landmarks, map edge (layer 1)
var tree_body: Node3D           # trees: what holds their bodies (layer 8: solid, but the camera looks past them), one for each TREE_CELL square (_tree_solid)

const FACADE_SHADER := "
shader_type spatial;
uniform sampler2D tex : source_color, filter_linear, repeat_enable;
uniform sampler2D glass : filter_linear, repeat_enable;      // white where the texture has window glass
uniform float night = 0.0;                                   // 0 by day .. 1 at night
uniform float awake = 0.5;                                   // share of the windows with somebody still up
// UV.x = repeats along the wall, UV.y = 0 at the eaves .. number of floors at the ground, UV2.x = number of floors,
// UV2.y = a number of its own for each wall. The texture's top half is an upper floor, its bottom half the ground floor.
void fragment() {
	float fl = min(UV.y, UV2.x - 0.004);        // where the street falls away, the foot of the wall just carries on down
	bool ground = fl > UV2.x - 1.0;
	vec2 uv = vec2(UV.x, (ground ? 0.5 : 0.0) + clamp(fract(fl), 0.01, 0.99) * 0.5);
	if (UV.y > UV2.x) {
		uv.x = 0.02;                            // ...as plain skirting (the left edge of every facade is blank wall), not stretched doors
	}
	vec3 wall = texture(tex, uv).rgb * COLOR.rgb;
	// each window (left or right half of a repeat, on each floor) makes up its own mind about staying up. Whole numbers
	// only, and a hash of whole numbers: the old fract(sin(...) * 43758) turned the last bit of a number interpolated
	// across the wall into a different answer pixel by pixel, and a window came out lit in dots (the user, 1 Dec 2026).
	// UV2.y is put in the middle of one of 4096 steps (world.gd), so its step is the same all over the wall.
	uvec3 k = uvec3(uint(max(floor(UV.x * 2.0), 0.0)), uint(max(floor(fl), 0.0)), uint(floor(UV2.y * 4096.0)));
	uint hsh = (k.x * 73856093u) ^ (k.y * 19349663u) ^ (k.z * 83492791u);
	hsh ^= hsh >> 16u; hsh *= 0x7feb352du; hsh ^= hsh >> 15u; hsh *= 0x846ca68bu; hsh ^= hsh >> 16u;
	float who = float(hsh & 65535u) / 65535.0;
	float lit = step(1.0 - awake, who) * texture(glass, uv).r * night;
	vec3 lamp = mix(vec3(1.0, 0.74, 0.38), vec3(1.0, 0.86, 0.6), fract(who * 7.0));
	ALBEDO = mix(wall, lamp * 0.4, lit * 0.85);
	EMISSION = lamp * lit * 1.5;
	ROUGHNESS = 1.0;
}
"

# What the self-test wants to know about how the town sits on the relief (only measured when it is running).
var audit := false
var audit_sheets: Array = []    # per sheet laid on the ground: [area in, area out, worst distance from the ground of the middle of a piece]
var audit_walls := {"fronts": 0, "odd": 0, "n": 0, "gap": -99.0, "gap_at": Vector2.ZERO, "high": 0.0, "high_at": Vector2.ZERO, "deep": 0.0, "deep_at": Vector2.ZERO}
var _a_in := 0.0
var _a_out := 0.0
var _a_off := 0.0

var coop                        # the cooperative (its gate opens and shuts)
var church                      # the parish church (iglesia.gd)
var reloj                       # Camuñas: the town clock's tower, built by hand (camunas_reloj.gd); null where there is none
var cam_plaza                   # Camuñas: the square the clock stands in (camunas_plaza.gd)
var cam_iglesia                 # Camuñas: the church at the square's west end (camunas_iglesia.gd)
var cam_paradas: Array = []     # Camuñas: its bus shelters, two on the Calle Veracruz and the one the bus sets you down at (camunas_paradas.gd)
var cam_empedrado := {}         # Camuñas: the streets paved in setts and brick, as camunas_empedrado.gd laid them: {"streets", "metres", "bollards"}
var salud                       # the health centre (salud.gd)
var petril                      # the Petril: the old convent, its church and their little square (petril.gd)
var plaza                       # the Plaza del Ayuntamiento (plaza.gd), for the self-test
var molino                      # the windmill and its yard, when built by hand (molino.gd)
var toros                       # the old bullring, when built by hand (toros.gd): the ruin, or restored (toros.set_restored)
var calasanz                    # the nursery school of the Calle del Palo, when built by hand (calasanz.gd)
var farmacia                    # the pharmacy of the Calle Real and its neighbours, built by hand (farmacia.gd)
var caridad                     # the hermitage of the Caridad with its square, park and nursery, built by hand (caridad.gd)
var santaana                    # the convent of Santa Ana, built by hand (santaana.gd)
var colegio                     # the old school of the Avenida de Juan Carlos I, built by hand (colegio.gd)
var cuartel                     # the Tricornios' barracks of the Avenida de la Constitución, built by hand (cuartel.gd)
var comunal                     # the people's university of the Calle de los Arcos and the stationer's beside it, built by hand (comunal.gd)
var rotonda                     # the roundabout before the Tricornios' barracks: its flag, its monolith, its island, built by hand (rotonda.gd)
var ies                         # the secondary school by the Camino Viejo de Tembleque, "IES Valdeacero", built by hand (ies.gd)
var masahorro                   # the supermarket of the Calle de las Viñas, "MasAhorro", built by hand (masahorro.gd)
var noche                       # the little supermarket of the Calle del Teniente Infante, "Noche", built by hand (noche.gd), and its inside (noche_dentro.gd)
var merkocarry                  # the supermarket of the Calle de Santa Ana, "Merkocarry", built by hand (merkocarry.gd), with its car park
var correos                     # the post office of the Calle de Zaragoza, by the plaza, built by hand (correos.gd)
var ferial                      # the fairground and market, its fountain, its pergola of ivy, its market's square (ferial.gd)
var bancosancho                 # the corner house of the bank and the copy shop, "Banco Cantabria" and "Copistería Sancho Panza", built by hand (bancosancho.gd), and the copy shop's inside (copisteria_dentro.gd)
var kebabdeluxe                 # the kebab house of the Avenida de Castilla-La Mancha, "Kebab Deluxe", built by hand (kebabdeluxe.gd)
var toledano                    # the Plazuela del Toledano: its islet, trees, benches and pencil, built by hand (toledano.gd)
var mercamona                   # the supermarket and its car park, built by hand (mercamona.gd)
var todopizza                   # the pizza house beside it, built by hand (todopizza.gd)
var teledurum                   # the kebab house of the Calle de Santa Ana, built by hand (teledurum.gd)
var boyo
var chinos                      # the grocer's at the point between San José and Santo Domingo, built by hand (chinos.gd)
var toti                        # the pizzeria of the Calle de Ramón y Cajal, "Pizzería Toti", with its terrace, built by hand (toti.gd)
var salvador2                   # the house on the corner of the Salvador and Ramón y Cajal, beside the Toti, built by hand (salvador2.gd)
var cultura                     # the block of the Casa Grande, the library and the music school, built by hand (cultura.gd)
var sebastian                   # the hermitage of San Sebastián and its park, built by hand (sebastian.gd)
var cristobal                   # the little hermitage of San Cristóbal, built by hand (cristobal.gd)
var almazara                    # the oil mill of the road to Villacañas, "González de la Ruz", built by hand (almazara.gd)
var asador                      # the roast chicken shop "Javi" of the Calle de los Arcos, built by hand on its house of the map (asador.gd), with its inside
var rize                        # the Cafetería Rize and its alley, off the Avenida de Juan Carlos I, built by hand (rize.gd)
var cuevas                      # the dance hall of the old Madrid-Cádiz road, built by hand worn and restored (cuevas.gd: set_restored)
var travesia                    # the Travesía del Clavel, a raised walk between San Rafael and the Clavel, built by hand (travesia.gd)
var matias                      # the house of the Calle de Matías Pérez, built by hand on its house of the map (matias.gd)
var ctol20                      # the white house with blue trim of the Camino de Toledo, its garage and its front yard, built by hand on its two houses of the map (ctol20.gd)
var rotonda_estacion            # the roundabout of the bus station: its lawn, its kerb, its lamps' mast, its blue signs, built by hand (rotonda_estacion.gd)
var cristoprado                 # the hermitage of the Cristo del Prado, built by hand (cristoprado.gd)
var residencia                  # the old people's home beside it, built by hand (residencia.gd)
var paseo                       # the long park of the Paseo del Cristo, from the Calle de los Arcos to the hermitage (paseo.gd)
var cruce                       # the traffic lights, the mirror and the signs of the crossroads of the traffic lights (cruce.gd): its `heads`, `walk`, set_light() and set_walk() are what the traffic drives them by
var beige                       # the two-storey house north of the Salvador, on its corner with the avenue at the crossroads of the traffic lights, built by hand on its house of the map (beige.gd)
const ModaLocal = preload("res://scripts/moda_local.gd")
const CentroDia = preload("res://scripts/centro_dia.gd")
var centro_dia: CentroDia
const Juventud = preload("res://scripts/juventud.gd")
var juventud: Juventud
const Trasgo = preload("res://scripts/trasgo.gd")
var trasgo: Trasgo
const Reencuentro = preload("res://scripts/reencuentro.gd")
var reencuentro: Reencuentro
const Taperia = preload("res://scripts/la_partida.gd")
var taperia: Taperia
var _taperia_ready := false
const Muebleria = preload("res://scripts/muebleria.gd")
var cash_mover
var alameda_decoracion
var aldonza
var koketa
var amv
var disfraces
var romeral
var maxiprecio                  # the clothes shop "MaxiPrecio" of the Calle de los Arcos (the HiperTextil Miniprecio), built by hand on its house of the map (maxiprecio.gd), with its hours and its inside
var tetoqa                      # the accessories shop "Tetoqa" at the corner of Santa Ana and the Cristo (the real Tutoq), built by hand on its house of the map (tetoqa.gd), with its hours and its inside
var rotonda_norte               # the roundabout at the north entrance: its brick gate, its board MADRIDEJOS, its jar, its island, built by hand (rotonda_norte.gd)
var cementerio                  # the town's cemetery, past the map's north end in the zone of zonas.gd: its wall, its gatehouse, its graves (cementerio.gd)
var entrada                     # the two signs at the north entrance by the old road: the whitewashed wall with Don Quixote and the twinning sign (entrada.gd; entrada.cartel the sign)
var optica                      # the optician "Óptica Corsa" of the Calle del Salvador (the real Centro Óptico Corts), built by hand on its house of the map (optica.gd), with its hours and its inside
var pisacastana                 # the shoe shop "Pisacastaña" at the corner of the Arcos and the Calle Argentina (the real Pisamorena), built by hand on its house of the map (pisacastana.gd), with its hours and its inside
var requejo                     # the Red Cross's block (its name in the game: requejo.gd's NAME) and the park behind it, the Plaza de Jesús Requejo, built by hand on its house of the map (requejo.gd)
var colegiopub                  # the primary school of the Calle del Socorro, "Colegio Público" (the Garcilaso de la Vega), built by hand on the empty block of the map, over the old cemetery's bones (colegiopub.gd)
var miguelangel                 # the Burger Pizzería Miguel Ángel of the Calle de Tembleque, built by hand on its house of the map (miguelangel.gd)
var polideportivo               # the Polideportivo Municipal east of the Calle de Federico Martín Bahamontes, built by hand; its inside a set by the green arrow (polideportivo.gd, polideportivo_dentro.gd)
var estacion                    # the bus station inside the loop east of the Calle del Cristo, built by hand: its roof on columns, the building under it, the paving; walked under and round, in its place (estacion.gd)
var veterinario                 # the Clínica Veterinaria Matritellus on the little street off the Arroyuelo Medio, built by hand on Catastro's plot: its two floors, its boards, the pavement before it and its two trees (veterinario.gd)
var sorpasso                    # the pizzeria of the Paseo del Cristo, "Los Sorpasso": its cream house, its raised terrace, open and shut by its hours, built by hand on Catastro's plot (sorpasso.gd)
var torre_agua                  # the water tower south-west of the town, "la torre del depósito del agua": eight-sided, white and terracotta, at its real place past the map's south edge, as the Osborne bull (torreagua.gd)
var real_banco                  # the west corner of the pedestrian Calle Real with the Teniente Infante: the block of flats with the bank (Ahorros Rurales), the coupon kiosk and the planter before it, built by hand on its house of the map (real_banco.gd; Edificios Especiales)
var real_entrada                # the way into the pedestrian Calle Real from the Teniente Infante: its floor out to a yellow kerb across its mouth, the chequered pavement along the beer hall with its bollards, the sign that shuts it to traffic (real_entrada.gd; Edificios Especiales)
var real_joya                   # the beer hall of the corner of the pedestrian Calle Real with the Teniente Infante, "La Antigua Joya": its awning, its terrace (real_joya.gd; Edificios Especiales)
var real_chuches                # the house of the sweet shop of the pedestrian Calle Real: its two shops, the flats' door, its long balcony of wood (real_chuches.gd; Edificios Especiales)
var real_bar                    # the bar of the pedestrian Calle Real: its wooden front, the flats' door, its two balconies of iron (real_bar.gd; Edificios Especiales)
var real_gris                   # the grey house of the pedestrian Calle Real: a shut office, a balcony of glass, its side on the Paseo (real_gris.gd; Edificios Especiales)
var real_paso                   # the brick house of the pedestrian Calle Real: a draper, two floors of brick over the mouth of the Paseo (real_paso.gd; Edificios Especiales)
var real_mirador                # the house of the two glazed bays of the pedestrian Calle Real: a shut shop, a garage, the insurance agency Seguros Santamaría, brick above (real_mirador.gd; Edificios Especiales)
var real_esquina                # the bank's corner of the pedestrian Calle Real with the Calle del Salvador: a little shop, the bank and its cash machine, the flats' door and a garage, brick and glazed bays above (real_esquina.gd; Edificios Especiales)
var real_parroquia              # the white corner of the pedestrian Calle Real with the Calle del Salvador, across from the bank: the parish house, the charity office, the food store and the chapel (real_parroquia.gd)
var real_cruce                  # the crossing of the pedestrian Calle Real with the Calle del Salvador: its rounded corners of brick, their pale rows, its iron and its bins (real_cruce.gd)
var real_ladrillo               # the brick house of the pedestrian Calle Real next after the white corner: three roller shutters, three wide windows above (real_ladrillo.gd)
var real_garra                  # the drugstore "Garra" of the pedestrian Calle Real: its recess, its awning, its hours (real_garra.gd)
var real_porton                 # the tall house of the pedestrian Calle Real next after the drugstore: its gate, its tower, its balconies (real_porton.gd)
var real_palma                  # the corner house of the pedestrian Calle Real with the Palma: its door on the chamfer, its bay, its parapet (real_palma.gd)
var vet2                        # the other veterinary clinic, of the Avenida de la Constitución: its way in, hours and inside (vet2.gd)
var palma_estanco               # the tobacconist's of the Calle de la Palma: its shop front and shutters, the floors that stand out (palma_estanco.gd)
var real_ocre                   # the old ochre house of the pedestrian Calle Real, east side, next to La Antigua Joya: a shut shop, three balconies (real_ocre.gd)
var real_grados                 # the brick house with the porch of the pedestrian Calle Real, east side: the shops 50 Grados and Clara (real_grados.gd)
var real_largo                  # the long new block of the pedestrian Calle Real, east side: six businesses and two portals (real_largo.gd)
var real_blanca                 # the white house of the pedestrian Calle Real, east side (real_blanca.gd)
var real_salvador               # the brick corner of the pedestrian Calle Real and the Salvador, east side (real_salvador.gd)
var real_casona                 # the big old house on the north-east corner of the Calle Real and the Salvador (real_casona.gd)
var real_corral                 # the yard walls of the Calle Real 14 A and 14 B, between the big old house and the ochre house (real_corral.gd)
var real_marcos                 # the ochre house of the brown frames on the Calle Real, north of the yard walls (real_marcos.gd)
var real_dany                   # the pastry shop «Pastelería Dany» on the Calle Real and the Calle de Colón (real_dany.gd)
var real_torre                  # the brick tower on the corner of the Calle Real and the Calle de Colón (real_torre.gd)
var salv_vieja                  # the old empty house of the pedestrian Calle del Salvador (salv_vieja.gd)
var salv_solar                  # the walled plot of the pedestrian Calle del Salvador, «VIVA LOS KINTOS» (salv_solar.gd)
var salv_cuatro                 # house 4 of the pedestrian Calle del Salvador (salv_cuatro.gd)
var salv_bar                    # house 6, the café-bar's (salv_bar.gd)
var salv_esquina                # the corner house of the Calle del Salvador and the Zaragoza (salv_esquina.gd)
var salv_bazar                  # house 11 of the Calle del Salvador, the Super Bazar, and its building on the Colón (salv_bazar.gd)
var salv_trece                  # house 13 of the Calle del Salvador (salv_trece.gd)
var salv_quince                 # house 15 of the Calle del Salvador, on the Callejón del Parto (salv_quince.gd)
var salv_diecisiete                 # house 17 of the Calle del Salvador, on the Callejón del Parto (salv_diecisiete.gd)
var salv_diecinueve                 # house 19 of the Calle del Salvador, with its piece on the Calle de Colón (salv_diecinueve.gd)
var salv_veintiuno                 # house 21 of the Calle del Salvador, the brick floor over the street (salv_veintiuno.gd)
var salv_labor                 # the farmhouse block of the Salvador and the Cervantes, cervantes_1 (salv_labor.gd)
var tinf_trece                 # house 13 of the Calle del Teniente Infante with the churros bar, tinf_13 (tinf_trece.gd)
var tinf_barberia              # the barber's shop and its pole on house 15 of the Calle del Teniente Infante, tin_15 (tinf_barberia.gd)
var tinf_catorce               # house 14 of the Calle del Teniente Infante, the social club's casino, tinf_14 (tinf_catorce.gd)
var tinf_solar                 # the walled plot of the Calle del Teniente Infante beside the casino (tinf_solar.gd)
var tinf_dieciseis             # house 16 of the Calle del Teniente Infante, the long cream house with its gateway, tin_16 (tinf_dieciseis.gd)
var tinf_c18                   # house 18 of the Calle del Teniente Infante, by the mural's plot, tinf_c18 (tinf_c18.gd)
var tinf_c20                   # house 20 of the Calle del Teniente Infante, the long one with the black gate, tinf_c20 (tinf_c20.gd)
var hostal                     # the old hostal of the Carretera Antigua with its chimney and porch (hostal.gd)
var pedroprix: Array = []      # the petrol station of the Carretera Antigua: canopy, car wash, totem, forecourt (pedroprix.gd)
var tanatorio: Array = []      # the Tanatorio of the Carretera Antigua: body, office «Acceso a salones», forecourt (tanatorio.gd)
var labradores: Array = []     # the farmers' co-op beside it: block, shed, canopies, car wash, hut, yard (labradores.gd)
var gasolinera: Array = []     # the south petrol station of the Carretera Antigua: shop row, canopy, car wash, forecourt (gasolinera.gd)
var cafebar: Array = []        # its cafe-bar: bar, porch and board, street walls and sign, solar carport, car park (cafebar.gd)
var tanatorio_sur: Array = []  # the second funeral home: building, garden and lane, car park, the silos behind (tanatorio_sur.gd)
var autolavado: Array = []     # the car wash's petrol station of the Carretera de Villacañas: canopy, shop, car wash, vacuum shelter, forecourt (autolavado.gd)
var gasolinera_europa: Array = []   # the petrol station by the roundabout of the Carretera Antigua: canopy and mast, shop, forecourt (gasolinera_europa.gd)
var cpsana: Array = []         # the public school of Santa Ana by the Calle del Ruiseñor: main block, wings, yard, fences (cpsana.gd)
var plasticos: Array = []      # «Plásticos Gaspar» of the Viñas: its house, office and nave (plasticos.gd)
var tinf_c22                   # house 22 of the Calle del Teniente Infante, the corner with the tattoo shop, tinf_c22 (tinf_c22.gd)
var tinf_c7                    # the old corner house of the Teniente Infante with the Salvador, tinf_c7 (tinf_c7.gd)
var tinf_c7b                   # the long old house east of it, tinf_c7b (tinf_c7.gd)
var atajo_clavel               # the first shortcut: the yard behind the Avenida de la Constitución and the Clavel, its wall and two rusted gates (atajo_clavel.gd, atajo.gd)
var atajo_sanfrancisco        # the second: from the Travesía de San Francisco through a house's passage and the yards to Ramón y Cajal (atajo_sanfrancisco.gd)
var atajo_pinta               # the third: from the Calle de la Pinta through a garage and the yards to the Calle de los Remedios (atajo_pinta.gd)
var atajo_plata               # the fourth: across the building site from San Cristóbal to the Calle de la Plata (atajo_plata.gd)
var atajo_sopiss              # the fifth: through Seguros Sopiss's front, its office and the yard behind, out by tinf_c7's garage (atajo_sopiss.gd)
var atajo_sol                 # the sixth: from the end of the Calle del Sol through the yards, out on a curve up the Camino Hondo (atajo_sol.gd)
var atajo_gallinero
var atajo_bienvenida          # the seventh: from the Travesía del Cristo on one S through a block into the Calle de Bienvenida (atajo_bienvenida.gd)
var esqueleto                  # the abandoned skeleton of flats on the Calle de Don Pedro de Castilla (dpc_esqueleto.gd)
var travesia_obra              # the concrete frame nobody finished on the corner of the Travesía de Santa Ana with the Batalla del Salado (travesia_obra.gd, on esqueleto.gd)
var toledo_15                  # the concrete frame nobody finished on the south side of the Calle de Toledo (toledo_15.gd, on esqueleto.gd)
var arroyuelo_55               # the one across the street, on the Arroyuelo's corner (arroyuelo_55.gd)
var cajal_5                    # the brick block of Ramón y Cajal over the west mouth of the Paseo de Sancho Álvarez (cajal_5.gd; Edificios Especiales)
var sancho_lados := {}         # the two sides of the Paseo de Sancho Álvarez, by the id of their house of the map: "sancho_n", "sancho_s" (sancho_lado.gd)
var sancho_suelo               # its floor of red and cream squares, and the garage ramp's under the block (sancho_suelo.gd)
var iglesia_dentro             # the inside of the parish church, a set in the fields for the Sunday mass (iglesia_dentro.gd)
var tinf_optica
var tinf_farmacia
var tinf_mural                 # the walled corner of the Teniente Infante and the avenue, painted (tinf_mural.gd)
var empanada
var vinas_parque               # the playground of the Calle de las Viñas, across from the MasAhorro (vinas_parque.gd)
var vin_x2                     # the block of flats on the corner of the Viñas and the Requejo, vin_x2 (vin_x2.gd)
var palo_muro                  # the wall of the empty plot across the Calle del Palo from the nursery school (palo_muro.gd)
var palo_isleta                # the traffic island painted across the Arroyuelo Medio from it (palo_isleta.gd)
var real_valla                 # the sheet-metal fence of the empty plot on the Calle Real between real_44 and real_38 (real_valla.gd)
var real_palo                  # the houses of the corner of the Calle Real and the Calle del Palo, west side (real_palo.gd)
var salv_cervantes             # the corner block of the Salvador and the Cervantes, south side, cervantes_2 (salv_cervantes.gd)
var salv_atrio                 # the brick between the Calle del Salvador and the parish church, and its three stone posts (salv_atrio.gd)
var arcos_piedra               # the old stone building of the Calle de los Arcos, arcos_133a + arcos_133b (arcos_piedra.gd)
var vallas_juan_carlos
var rotonda_terradas
var acceso_sur                      # the roundabout of the old road (acceso_sur.gd): its mast is lit at night
var cerveceria_terradas
var avenida_terradas
const PaseoSurS := preload("res://scripts/paseo_sur.gd")
var paseo_sur: Array = []           # the end of the Paseo del Cristo, past the sports ground of Oasis: its two sides and the way out to the fields (paseo_sur.gd)
const ZurbaranS := preload("res://scripts/zurbaran.gd")
var zurbaran                    # the flats of the Calle de Zurbarán round their yard (zurbaran.gd)
var avenida_norte               # the trees, shrubs and lamps of the north of the Avenida de la Constitución (avenida_norte.gd)
const CaminoHondoS := preload("res://scripts/camino_hondo.gd")
var camino_hondo                # the walls of the Camino Hondo (camino_hondo.gd)
var frentes_n4: Array = []       # the fronts of the old Madrid–Cádiz road at Pedro Salinas (frentes_n4.gd)
var explanadas_n4: Array = []   # the forecourts by the Mercamona (explanadas_n4.gd)
var resto_n4: Array = []   # the rest of the old Madrid–Cádiz road and the corner of the Cipreses (resto_n4.gd)
var suspiro                 # the walls, the white house and the garden of Villa La Mancha, Calle del Suspiro (suspiro.gd)
var tinf_bolardos           # the pavements of the Teniente Infante west of the Calle Real, their yellow kerbs and their bollards (tinf_bolardos.gd)
var rosa                    # the passage of the Calle de la Rosa, its walls, garden and lane (rosa.gd)
var prolongacion := []              # the Prolongación de Santa Ana, its east side: the walls, the public branch up to the track, the naves (prolongacion.gd, one node a part)
var rosa_sur := []                  # the south end of the Calle de la Rosa del Azafrán: the street laid on, the grey wall, the nave's blue gates (rosa_sur.gd, one node a part)
var cantarranas := []               # the Carretera de Villacañas at the Paraje Carril de Cantarranas: the band where the cars stand, the fence, the workshop on the corner (cantarranas.gd, one node a part)
var reina_sofia                     # the Avenida de la Reina Sofía: its trees, painted bays, bins and cars (reina_sofia.gd)
var recambios                       # the forecourt of the Reyes Católicos before the Errejota, and the spare parts shop beside it (recambios.gd)
var valdehierro                     # the road to the hermitage of Valdehierro and the bypass: verges, rails, trees (valdehierro.gd)
const AlmacenMonjasS := preload("res://scripts/almacen_monjas.gd")
var almacen_monjas                  # the builders' yard of the Calle de las Monjas (almacen_monjas.gd)
var solar_ugena                     # the empty plot of Tembleque and Ugena (solar_ugena.gd)
const SanRafaelS := preload("res://scripts/san_rafael.gd")
var san_rafael := []                # San Rafael by Fray Petronilo Cobo and the Clavel: the walled plots (san_rafael.gd, one node a part)
const CalleLabradoresS := preload("res://scripts/calle_labradores.gd")
var calle_labradores := []          # the Calle de los Labradores (calle_labradores.gd, one node a part)
const ClavelNorteS := preload("res://scripts/clavel_norte.gd")
var clavel_norte := []           # the old Madrid road north of the Clavel (clavel_norte.gd, one node a part)
const SolaresMariaS := preload("res://scripts/solares_maria.gd")
var solares_maria := []          # the empty plots of the Calle de la Santa María (solares_maria.gd, one node a part)
const AngelesFinS := preload("res://scripts/angeles_fin.gd")
var angeles_fin := []             # the end of the Calle de los Ángeles (angeles_fin.gd, one node a part)
const SegadoresFinS := preload("res://scripts/segadores_fin.gd")
var segadores_fin := []           # the end of the Calle de los Segadores (segadores_fin.gd, one node a part)
const SenorioS := preload("res://scripts/senorio.gd")
var senorio := []                 # the old Madrid road by the north inn (senorio.gd, one node a part)
const ClavelCruceS := preload("res://scripts/clavel_cruce.gd")
var clavel_cruce := []            # the crossing of the Clavel with the old Madrid road (clavel_cruce.gd, one node a part)
const SantaMargaritaS := preload("res://scripts/santa_margarita.gd")
var santa_margarita := []         # the Calle de Santa Margarita and the bare ground at its end (santa_margarita.gd, one node a part)
const CurtidoresCallesS := preload("res://scripts/curtidores_calles.gd")
var curtidores_calles := []         # the empty streets of the Curtidores estate (curtidores_calles.gd, one node a part)
const SolaresAmarS := preload("res://scripts/solares_amar.gd")
var solares_amar := []         # the two empty plots of the Calle del Amarguillo (solares_amar.gd, one node a part)
const SalinasS := preload("res://scripts/salinas.gd")
var salinas := []              # the Calle de Pedro Salinas: the walls of the bend, its two plots, the edge of the grove (salinas.gd, one node a part)
const AntiguaBuenS := preload("res://scripts/antigua_buen.gd")
var antigua_buen := []              # the old Madrid road by the Calle del Buen Suceso: fences, the inn's asphalt, the stream's parapet, the furniture works' yard (antigua_buen.gd, one node a part)
const MartinS := preload("res://scripts/martin.gd")
var martin := []                    # the Avenida de Martín Descalzo: the little park, the open plot, the Calle de Camilo José Cela, the lanes (martin.gd, one node a part)
const DulcineaS := preload("res://scripts/dulcinea.gd")
var dulcinea := []                  # the Calle de Dulcinea del Toboso between its houses: walls, gates, plots, the fork, the low store (dulcinea.gd, one node a part)
const SilosS := preload("res://scripts/silos.gd")
var silos := []                     # the way out by the Constitución: the yard of the silos, the stone house, the brick wall, the field's fence (silos.gd, one node a part)
const OrtegaS := preload("res://scripts/ortega.gd")
var ortega := []                    # Ortega y Gasset by the old road: the fences, the yard of the big stores, the lorry ground (ortega.gd, one node a part)
const JuanBuenS := preload("res://scripts/juan_buen.gd")
var juan_buen := []                 # Juan XXIII and Buen Suceso: the walls, the winery's heap, the bakery's yard (juan_buen.gd, one node a part)
const TraserasS := preload("res://scripts/traseras_bodega.gd")
const CorralesS := preload("res://scripts/corrales.gd")
const TemblequeNorteS := preload("res://scripts/tembleque_norte.gd")
const PaseoEsteS := preload("res://scripts/paseo_este.gd")
var paseo_este := []                # the east side of the Paseo del Cristo, from the fork to the sports courts (paseo_este.gd, one node a part)
var tembleque_norte := []           # the west side of the Camino Viejo de Tembleque, one node a part (tembleque_norte.gd)
var villacanas_norte := []          # the north side of the Carretera de Villacañas, from the oil mill to the dirt lane (villacanas_norte.gd, one node a part)
var corrales := []                  # the yards along the road to the hermitage, one node a part (corrales.gd)
var traseras_bodega := []           # behind the depot of Villacañas: the yard and its tanks, the walls of the back street (traseras_bodega.gd, one node a part)
var industrial_antigua := []        # the west side of the old Madrid road: walls, the round tank, the peat yard (industrial_antigua.gd, one node a part)
var salida_villacanas := []         # the way out to Villacañas past the petrol station: trees, yard, the grey nave (salida_villacanas.gd, one node a part)
var pancartas                   # the fair banners hung across the streets, all saying one thing (pancarta.gd, data/pancarta.json)
var estacion_parque             # the park behind the bus station, between the Calle del Cristo and the Travesía del Cristo, laid by hand over the map's ground: no rebake (estacion_parque.gd)
var camponuevo                  # the football ground north of it, "el campo nuevo", built by hand; the one you walk in is a set of its own by the green arrow at its gate (camponuevo.gd, camponuevo_dentro.gd)
var vivero                      # the Vivero de Empresas of the Avenida de la Reina Sofía, built by hand on its house of the map; its inside a set by the green arrow (vivero.gd, vivero_dentro.gd)
var lapiz                       # the car electrician's "Taller Lápiz" and the sweet maker's "Dulces San Paquito" of the Avenida de Martín Descalzo, built by hand on their three houses of the map (lapiz.gd)
var mirador                     # the cream house with the bay window, on the corner of the avenue and Santa Ana at the crossroads of the traffic lights, built by hand on its house of the map (mirador.gd)
var stana2                      # the white house with indigo frames of the Calle de Santa Ana 2, at the crossroads of the traffic lights, built by hand on its house of the map (stana2.gd)
var clinica                     # the dental clinic "Clínica Dental" of the crossroads of the traffic lights, built by hand on its house of the map (clinica.gd)
var sopiss                      # "Seguros Sopiss", the red corner building of the crossroads of the traffic lights, built by hand on its house of the map (sopiss.gd)
var casa_fuera                  # the house you inherit, Calle de Alemania 5, in its six states (casa_fuera.gd: set_state)
var silo                        # the Silo del Tío Anaranjao, its wall and gate on the Calle de San Agustín (silo.gd; its inside: silo_dentro.gd)
var facade_mats: Array = []     # the house fronts' materials (their windows light up at night)
var lamp_spots: Array = []      # Vector3: lamp posts built by hand (the plaza), for lights.gd to switch on
var lamp_glow_up := {}          # one of lamp_spots -> metres over it where its far glow is drawn (a tall mast whose light hangs lower than its lamps)
## street lamps that can be knocked down (the user, 1 Dec 2026: "destructibles y que se apaguen al romperlas"):
## {at: Vector3 where the light hangs, body: a frozen RigidBody3D with its own shapes, glass: [MeshInstance3D] lit at
## night, optional rad, heat}. game._setup_lights hands the body to props.gd (adopt: cars and fists knock it over, put
## back the next day) and the spot to lights.gd, which leaves it dark, glass and all, while it is down.
var lamp_bodies: Array = []
var barrio_farola
var _glass_img: Image           # while a facade is being painted: where its window glass is

func build() -> void:
	for step in build_steps():
		while step[1].call() == true:            # (a step that does its work a slice at a time says true until it is done)
			pass

## The same, a piece at a time: [what it is, the call]. The game draws a frame between one and the next when it
## opens, so that the window goes on answering (and showing the studio's logo) instead of freezing until it is all up.
func build_steps() -> Array:
	if MapData.town != "":      # (a town to travel to: what its map brings, and none of the places Madridejos has built by hand)
		return [["bodies", _build_begin], ["ground", _ground_timed], ["buildings", _buildings], ["houses", _houses],
			["the town clock", _cam_reloj], ["the church", _cam_iglesia], ["the clock's square", _cam_plaza], ["the bus shelters", _cam_paradas], ["trees", _trees],
			["details", _build_details], ["dry plants", _build_matojos], ["vines", _build_campo], ["bounds", _bounds]]
	return _fuera_wrap([["bodies", _build_begin], ["ground", _ground_timed], ["buildings", _buildings], ["houses", _houses], ["trees", _trees], ["windmill", _windmill],
		["cooperative", _build_coop], ["plaza", _build_plaza], ["church", _build_church], ["health centre", _build_salud], ["the Petril", _build_petril], ["the old bullring", _build_toros], ["the nursery school", _build_calasanz], ["the pharmacy's row", _build_farmacia], ["the hermitage of the Caridad", _build_caridad], ["the convent of Santa Ana", _build_santaana], ["the old school", _build_colegio], ["the Tricornios' barracks", _build_cuartel], ["the people's university and the stationer's", _build_comunal], ["the Plazuela del Toledano", _build_toledano], ["Kebab Deluxe", _build_kebabdeluxe], ["the Tricornios' roundabout", _build_rotonda], ["the IES Valdeacero", _build_ies], ["the MasAhorro", _build_masahorro], ["the Noche", _build_noche], ["the bank and the copy shop", _build_bancosancho], ["the Merkocarry", _build_merkocarry], ["the post office", _build_correos], ["the fairground", _build_ferial],["the supermarket", _build_mercamona], ["the pizza house", _build_todopizza], ["the kebab house of Santa Ana", _build_teledurum], ["Boyo", _build_boyo], ["the grocer's at the point", _build_chinos], ["the pizzeria Toti", _build_toti], ["the corner house of the Salvador", _build_salvador2], ["the Casa Grande's block", _build_cultura], ["the hermitage of San Sebastián", _build_sebastian], ["the hermitage of San Cristóbal", _build_cristobal], ["the house of Matías Pérez", _build_matias], ["the house of the Camino de Toledo", _build_ctol20], ["the hermitage of the Cristo del Prado", _build_cristoprado], ["the old people's home of the Cristo", _build_residencia], ["the park of the Paseo del Cristo", _build_paseo], ["the Silo del Tío Anaranjao", _build_silo], ["the house you inherit", _build_casa_fuera], ["the oil mill", _build_almazara], ["the roast chicken shop", _build_asador], ["the Cafetería Rize", _build_rize], ["the dance hall of the old road", _build_cuevas], ["the Travesía del Clavel", _build_travesia], ["Seguros Sopiss", _build_sopiss], ["the dental clinic", _build_clinica], ["the white house of Santa Ana", _build_stana2], ["the house with the bay window", _build_mirador], ["the house north of the Salvador", _build_beige], ["the shop MaxiPrecio", _build_maxiprecio], ["the shop Tetoqa", _build_tetoqa], ["the shop Pisacastaña", _build_pisacastana], ["the optician Óptica Corsa", _build_optica], ["the signs at the north entrance", _build_entrada], ["the roundabout at the north entrance", _build_rotonda_norte], ["the cemetery", _build_cementerio], ["the Plaza de Jesús Requejo", _build_requejo], ["the crossroads' traffic lights", _build_cruce], ["San Agustin lamp", _build_barrio_farola], ["the Colegio Público", _build_colegiopub], ["the Taller Lápiz and Dulces San Paquito", _build_lapiz], ["the Burger Pizzería Miguel Ángel", _build_miguelangel], ["the Vivero de Empresas", _build_vivero], ["the duck park", _build_patos], ["the Polideportivo Municipal", _build_polideportivo], ["the football ground", _build_camponuevo], ["the bus station", _build_estacion], ["the veterinary clinic", _build_veterinario], ["the park behind the bus station", _build_estacion_parque], ["the bus station's roundabout", _build_rotonda_estacion], ["the pizzeria Los Sorpasso", _build_sorpasso], ["the water tower", _build_torre_agua], ["the bank's corner of the Calle Real", _build_real_banco], ["the way into the Calle Real", _build_real_entrada], ["the beer hall La Antigua Joya", _build_real_joya], ["the sweet shop's house of the Calle Real", _build_real_chuches], ["the bar of the Calle Real", _build_real_bar], ["the grey house of the Calle Real", _build_real_gris], ["the brick house of the Calle Real", _build_real_paso], ["the house of the glazed bays of the Calle Real", _build_real_mirador], ["the bank's corner of the Calle Real", _build_real_esquina], ["the white corner of the Calle Real", _build_real_parroquia], ["the crossing of the Calle Real with the Salvador", _build_real_cruce], ["the brick house of the Calle Real", _build_real_ladrillo], ["the drugstore Garra of the Calle Real", _build_real_garra], ["the tall house of the Calle Real", _build_real_porton], ["the corner house of the Calle Real with the Palma", _build_real_palma], ["the tobacconist's of the Calle de la Palma", _build_palma_estanco], ["the other vet", _build_vet2], ["the old ochre house of the Calle Real", _build_real_ocre], ["the brick house with the porch of the Calle Real", _build_real_grados], ["the long block of the Calle Real", _build_real_largo], ["the white house of the Calle Real", _build_real_blanca], ["the brick corner of the Salvador", _build_real_salvador], ["the big old house of the Calle Real", _build_real_casona], ["the yard walls of the Calle Real", _build_real_corral], ["the ochre house of the Calle Real", _build_real_marcos], ["the pastry shop of the Calle Real", _build_real_dany], ["the brick tower of the Calle Real", _build_real_torre], ["the old house of the Calle del Salvador", _build_salv_vieja], ["the walled plot of the Calle del Salvador", _build_salv_solar], ["houses 4 and 6 of the Calle del Salvador", _build_salv46], ["the corner house of the Calle del Salvador", _build_salv1], ["the Super Bazar's house of the Calle del Salvador", _build_salv11], ["house 13 of the Calle del Salvador", _build_salv13], ["house 15 of the Calle del Salvador", _build_salv15], ["house 17 of the Calle del Salvador", _build_salv17], ["house 19 of the Calle del Salvador", _build_salv19], ["house 21 of the Calle del Salvador", _build_salv21], ["the farmhouse block of the Salvador", _build_salvlabor], ["the corner block of the Salvador and the Cervantes", _build_salvcervantes], ["house 13 of the Teniente Infante", _build_tinftrece], ["house 14 of the Teniente Infante", _build_tinfcatorce], ["the walled plot of the Teniente Infante", _build_tinfsolar], ["the barber's shop of the Teniente Infante", _build_tinfbarberia], ["house 16 of the Teniente Infante", _build_tinfdieciseis], ["the optician's corner of the Teniente Infante", _build_tinfoptica], ["the chemist's corner of the Teniente Infante", _build_tinffarmacia], ["the mural corner of the Teniente Infante", _build_tinfmural], ["house 18 of the Teniente Infante", _build_tinfc18], ["house 20 of the Teniente Infante", _build_tinfc20], ["house 22 of the Teniente Infante", _build_tinfc22], ["the old houses on the corner of the Salvador", _build_tinfc7], ["the abandoned skeleton of the Calle de Don Pedro", _build_esqueleto], ["the two frames of the Calle de Toledo", _build_esqueletos_toledo], ["the Paseo de Sancho Álvarez", _build_sancho], ["the plastics works of the Viñas", _build_plasticos], ["the old hostal of the Carretera Antigua", _build_hostal], ["the petrol station of the Carretera Antigua", _build_pedroprix], ["the Tanatorio of the Carretera Antigua", _build_tanatorio], ["the co-op of the Carretera Antigua", _build_labradores], ["the south petrol station", _build_gasolinera], ["the cafe-bar of the south petrol station", _build_cafebar], ["the second funeral home", _build_tanatorio_sur], ["the car wash's petrol station", _build_autolavado], ["the petrol station by the roundabout", _build_gasolinera_europa], ["the public school of Santa Ana", _build_cpsana], ["the playground of the Calle de las Viñas", _build_vinasparque], ["the block of flats of the Viñas", _build_vinx2], ["the wall across from the nursery school", _build_palomuro], ["the traffic island of the Arroyuelo Medio", _build_paloisleta], ["the fenced plot of the Calle Real", _build_real_valla], ["the corner of the Calle Real and the Palo", _build_real_palo], ["the brick by the parish church", _build_salvatrio], ["the old stone building of the Arcos", _build_arcospiedra], ["the shortcut of the Clavel", _build_atajo_clavel], ["the shortcut of San Francisco", _build_atajo_sanfrancisco], ["the shortcut of the Pinta", _build_atajo_pinta], ["the shortcut of the Plata", _build_atajo_plata], ["the shortcut through Sopiss", _build_atajo_sopiss], ["the shortcut of the Sol", _build_atajo_sol], ["the shortcut to Bienvenida", _build_atajo_bienvenida], ["the hen yard off the Rollo", _build_atajo_gallinero], ["the fair banners", _build_pancartas], ["details", _build_details], ["dry plants", _build_matojos], ["vines", _build_campo], ["bounds", _bounds]])

## SOLO MEDIDA (Optimización, Z1 of guion/plan_zonas.md, 13 Dec 2026): --sitios-fuera prints what each of Madridejos's
## places leaves outside its own node -- the walls of MapData.outlines, the decks, the lamps, the props, the terraces,
## the tags, the blocked streets, the world's own children, the cars, the solids and the seats -- to see which far places
## leave nothing anywhere else, and could be built whole later on. Nothing changes without it.
static var _fuera: bool = OS.get_cmdline_user_args().has("--sitios-fuera")
## SOLO MEDIDA (Optimización, Z1, 14 Dec 2026, the user: «Sí, mídelo»): --sitios-medida times four places read back from a
## file against being built (sitios_medida.gd). Without it the script is not even loaded.
static var _medida: bool = OS.get_cmdline_user_args().has("--sitios-medida")
## A desktop installer (--preparar) and the game must agree on what to keep.
## Editor runs, tests and mobile packages retain explicit opt-in. The negative
## switch also wins over options baked into a package, for direct comparisons.
static func _use_place_cache(args: PackedStringArray, platform: String, editor: bool) -> bool:
	if args.has("--sin-sitios-cache"):
		return false
	if args.has("--sitios-cache"):
		return true
	return platform in ["Windows", "Linux"] and not editor and not args.has("--selftest") and not args.has("--cache-envio") and not args.has("--sitios-medida")

static var _cache_sitios: bool = _use_place_cache(OS.get_cmdline_user_args(), OS.get_name(), OS.has_feature("editor"))
static var _huella_sitios: bool = OS.get_cmdline_user_args().has("--sitios-huella")
const _FUERA_NAMES := ["outlines", "decks", "lamps", "props", "sin_muebles", "terrazas", "tags", "blocked", "world nodes", "cars", "solids", "seats"]
func _fuera_counts() -> Array:
	var g = get_parent()
	return [MapData.outlines.size(), MapData.decks.size(), lamp_spots.size(), extra_props.size(), sin_muebles.size(),
		extra_terrazas.size(), hand_tags.size(), MapData._blocked.size(), get_child_count(),
		(g.cars as Array).size() if g != null and g.get("cars") is Array else 0,
		int(load("res://scripts/obra.gd").n_solids), (load("res://scripts/asientos.gd").list as Array).size()]

func _fuera_wrap(l: Array) -> Array:
	if _cache_sitios or _huella_sitios:
		l = load("res://scripts/sitios_cache.gd").wrap(self, l, _cache_sitios, _huella_sitios)
	if _medida:
		l = load("res://scripts/sitios_medida.gd").wrap(self, l)
	if not _fuera:
		return l
	var out := []
	for st in l:
		var nm: String = st[0]
		var f: Callable = st[1]
		if nm in ["bodies", "ground", "buildings", "houses", "trees", "details", "dry plants", "vines", "bounds"]:
			out.append(st)
			continue
		out.append([nm, func():
			var a := _fuera_counts()
			var r = await f.call()
			var b := _fuera_counts()
			var parts := PackedStringArray()
			for k in range(a.size()):
				if b[k] != a[k]:
					parts.append("%s %+d" % [_FUERA_NAMES[k], b[k] - a[k]])
			print("fuera: %s: %s" % [nm, ", ".join(parts) if not parts.is_empty() else "nothing"])
			return r])
	return out

## Camuñas's places built by hand (each asks the map for where it stands: none in a town whose map brings none)
func _cam_reloj() -> void:
	if CamRelojS.place().is_empty():
		return
	reloj = CamRelojS.new()         # the Reloj Municipal, at the east end of its square: you arrive at its foot
	reloj.build(self)

func _cam_plaza() -> void:
	if CamPlazaS.start(self) == Vector2.INF:
		return
	cam_plaza = CamPlazaS.new()     # the Plaza Ramón y Cajal: its floor, its benches, its trees in their boxes, its lamps
	cam_plaza.build(self)

func _cam_iglesia() -> void:
	if not MapData.church.has("o"):
		return
	cam_iglesia = CamIglesiaS.new() # the church of the Asunción, from outside: its nave, its two towers, its three doors, its terrace
	cam_iglesia.build(self)

func _cam_paradas() -> void:
	cam_paradas = CamParadasS.build_all(self)      # (none in a town without the road they stand on)

## Camuñas's streets paved in setts and brick, with their bollards, and its streets of concrete (camunas_empedrado.gd)
func _cam_setts() -> void:
	cam_empedrado = CamEmpedrado.add(self)

func _notification(what: int) -> void:
	# reserve() runs before the first loading frame. The former institute only
	# joins the scene in _build_ferial(), so cancellation can leave it unowned.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(juventud) and juventud.get_parent() == null:
		juventud.free()

func _build_begin() -> void:
	CentroDia.reserve()
	_taperia_ready = Taperia.reserve()
	preload("res://scripts/fachadas_farola.gd").reserve()
	if MapData.town=="":
		juventud = Juventud.new()
		juventud.reserve()
	audit = Settings.testing and not Settings.testing_boot
	body = StaticBody3D.new()
	body.collision_layer = L_WORLD
	body.collision_mask = 0
	add_child(body)
	tree_body = Node3D.new()
	_tree_solids = {}
	add_child(tree_body)

## The ground, a job at a time (the user, 17 Nov 2026: "Solo el suelo"): true while there are jobs left, a frame for the
## loading screen between them. The jobs go in the order they always went: the ground cache keeps the sheets by it.
var _ground_jobs: Array = []
var _ground_t0 := 0
var _ground_begun := false
func _ground_timed() -> bool:
	if not _ground_begun:
		_ground_begun = true
		_ground_t0 = Time.get_ticks_msec()
		_ground_jobs = _ground_list()
	var t0 := Time.get_ticks_msec()
	var timing := OS.get_cmdline_user_args().has("--timing")
	while not _ground_jobs.is_empty():
		var job: Array = _ground_jobs.pop_front()
		var tj := Time.get_ticks_msec()
		(job[1] as Callable).call()
		if timing and Time.get_ticks_msec() - tj > 150:
			print("ground: %-16s %5d ms" % [job[0], Time.get_ticks_msec() - tj])
		if Time.get_ticks_msec() - t0 >= HOUSES_SLICE_MS and not _ground_jobs.is_empty():
			return true
	if timing:
		print("ground built in %d ms (%s)" % [Time.get_ticks_msec() - _ground_t0, "cut afresh" if _sheets_new else "from the cache"])
	return false

func _build_coop() -> void:
	coop = CoopS.new()              # the cooperative on the Avenida de la Constitución, hand-built too
	coop.build(self)

func _build_plaza() -> void:
	plaza = PlazaS.new()            # the Plaza del Ayuntamiento and the town hall, hand-built (it also owns the town clock)
	plaza.build(self)

func _build_church() -> void:
	church = IglesiaS.new()         # the parish church, hand-built: "Paroecia Divini Salvatoris" over its door
	church.build(self)
	iglesia_dentro = load("res://scripts/iglesia_dentro.gd").new()      # its inside: nave, columns, vaults and apse (Eventos's mass reads its spots)
	iglesia_dentro.build(self)

func _build_salud() -> void:
	salud = SaludS.new()            # the health centre, hand-built from the user's photos
	salud.build(self)

func _build_petril() -> void:
	petril = PetrilS.new()          # the old convent of San Francisco, its church and the raised square: the "Iglesia del Petril"
	petril.build(self)

func _build_toros() -> void:
	if MapData.toros.is_empty():    # (a map baked before it: Catastro's round block stands there)
		return
	toros = TorosS.new()            # the old bullring between Prensa, San Agustín and Vista Alegre, in its two states
	toros.build(self)

func _build_boyo() -> void:
	for hd in MapData.houses:
		if hd.id=="zaragoza_t1":
			boyo = preload("res://scripts/boyo.gd").new()
			boyo.build(self,hd)
			return

func _build_chinos() -> void:
	for hd in MapData.houses:        # (the grocer's at the point between San José and Santo Domingo: chinos.gd, on its house of the map)
		if String(hd["id"]) == ChinosS.HOUSE:
			chinos = ChinosS.new()
			chinos.build(self, hd)
			return

func _build_toti() -> void:
	for hd in MapData.houses:        # (the pizzeria of the Calle de Ramón y Cajal, "Pizzería Toti": toti.gd, on its house of the map)
		if String(hd["id"]) == TotiS.HOUSE:
			toti = TotiS.new()
			toti.build(self, hd)
			return

func _build_cultura() -> void:
	if MapData.cultura.is_empty():   # (a map baked before it: Catastro's parcel still stands there)
		return
	cultura = CulturaS.new()         # (the Casa Grande, the library and the music school: cultura.gd)
	cultura.build(self)

func _build_sebastian() -> void:
	if MapData.sebastian.is_empty(): # (a map baked before it: Catastro's parcel still stands there)
		return
	sebastian = SebastianS.new()     # (the hermitage of San Sebastián and its park: sebastian.gd)
	sebastian.build(self)

func _build_cristobal() -> void:
	if MapData.cristobal.is_empty(): # (a map baked before it: Catastro's building still stands there)
		return
	cristobal = CristobalS.new()     # (the little hermitage of San Cristóbal: cristobal.gd)
	cristobal.build(self)

func _build_almazara() -> void:
	if MapData.almazara.is_empty():  # (a map baked before it: Catastro's sheds still stand there)
		return
	almazara = AlmazaraS.new()       # (the oil mill of the road to Villacañas, "González de la Ruz": almazara.gd)
	almazara.build(self)

func _build_rize() -> void:
	if MapData.rize.is_empty():      # (a map baked before it: Catastro's buildings still stand there)
		return
	rize = RizeS.new()               # (the Cafetería Rize and its alley, off the Avenida de Juan Carlos I: rize.gd)
	rize.build(self)

func _build_cuevas() -> void:
	if MapData.cuevas.is_empty():    # (a map baked before it: Catastro's building still stands there)
		return
	cuevas = CuevasS.new()           # (the dance hall of the old Madrid-Cádiz road, worn and restored: cuevas.gd)
	cuevas.build(self)

func _build_travesia() -> void:
	if MapData.travesia.is_empty():  # (a map baked before it: the alley is still a street for cars)
		return
	travesia = TravesiaS.new()       # (the Travesía del Clavel, a raised walk between San Rafael and the Clavel: travesia.gd)
	travesia.build(self)

func _build_asador() -> void:
	for hd in MapData.houses:        # (the roast chicken shop "Javi" of the Calle de los Arcos: asador.gd, on its house of the map)
		if String(hd["id"]) == AsadorS.HOUSE:
			asador = AsadorS.new()
			asador.build(self, hd)
			return

func _build_residencia() -> void:
	if MapData.residencia.is_empty(): # (a map baked before it: Catastro's block of it still stands there)
		return
	residencia = ResidenciaS.new()     # (the old people's home of the Cristo del Prado: residencia.gd)
	residencia.build(self)

func _build_casa_fuera() -> void:
	for hd in MapData.houses:        # (the house you inherit, in its six states: casa_fuera.gd, on its house of the map)
		if String(hd["id"]) == CasaFueraS.HOUSE:
			casa_fuera = CasaFueraS.new()
			casa_fuera.build(self, hd)
			return

func _build_silo() -> void:
	silo = SiloS.new()               # (the Silo del Tío Anaranjao: silo.gd, its wall found at load along the pavement; no rebake)
	silo.build(self)

func _build_paseo() -> void:
	paseo = PaseoS.new()             # (the park of the Paseo del Cristo: paseo.gd, laid over the map's ground, grass and footway; no rebake)
	paseo.build(self)

func _build_cristoprado() -> void:
	if MapData.cristoprado.is_empty(): # (a map baked before it: Catastro's building still stands there whole)
		return
	cristoprado = CristopradoS.new()     # (the hermitage of the Cristo del Prado: cristoprado.gd)
	cristoprado.build(self)

func _build_barrio_farola() -> void:
	barrio_farola = preload("res://scripts/barrio_farola.gd").new()
	barrio_farola.build(self)

func _build_cruce() -> void:
	if CruceS.there():               # (the traffic lights, the mirror and the signs of the crossroads of the traffic lights: cruce.gd, on the map's own streets)
		cruce = CruceS.new()
		cruce.build(self)

func _build_beige() -> void:
	for hd in MapData.houses:        # (the house north of the Salvador, at the crossroads of the traffic lights: beige.gd, on its house of the map)
		if String(hd["id"]) == BeigeS.HOUSE:
			beige = BeigeS.new()
			beige.build(self, hd)
			return

func _build_maxiprecio() -> void:
	for hd in MapData.houses:        # (the clothes shop "MaxiPrecio" of the Calle de los Arcos: maxiprecio.gd, on its house of the map)
		if String(hd["id"]) == MaxiprecioS.HOUSE:
			maxiprecio = MaxiprecioS.new()
			maxiprecio.build(self, hd)
			return

func _build_tetoqa() -> void:
	for hd in MapData.houses:        # (the accessories shop "Tetoqa" of the Calle de Santa Ana: tetoqa.gd, on its house of the map)
		if String(hd["id"]) == TetoqaS.HOUSE:
			tetoqa = TetoqaS.new()
			tetoqa.build(self, hd)
			return

func _build_pisacastana() -> void:
	for hd in MapData.houses:        # (the shoe shop "Pisacastaña" of the Arcos and the Calle Argentina: pisacastana.gd, on its house of the map)
		if String(hd["id"]) == PisacastanaS.HOUSE:
			pisacastana = PisacastanaS.new()
			pisacastana.build(self, hd)
			return

func _build_cementerio() -> void:
	cementerio = CementerioS.new()      # (the cemetery, off the map: reached through the gate of zonas.gd at the end of the old road)
	if not cementerio.build(self):
		cementerio.free()
		cementerio = null

func _build_rotonda_norte() -> void:
	rotonda_norte = RotondaNorteS.new()   # (the roundabout where the old road comes into the town from the north: rotonda_norte.gd, on the island of the ring road the map has there)
	if not rotonda_norte.build(self):
		rotonda_norte.free()
		rotonda_norte = null

func _build_entrada() -> void:
	entrada = EntradaS.new()         # (the welcome wall with Don Quixote and the twinning sign, by the old road at the north entrance: entrada.gd, on bare ground)
	entrada.build(self)

func _build_optica() -> void:
	for hd in MapData.houses:        # (the optician "Óptica Corsa" of the Calle del Salvador: optica.gd, on its house of the map)
		if String(hd["id"]) == OpticaS.HOUSE:
			optica = OpticaS.new()
			optica.build(self, hd)
			return

func _build_requejo() -> void:
	for hd in MapData.houses:        # (the Red Cross's block and the park behind it, the Plaza de Jesús Requejo: requejo.gd, on its house of the map)
		if String(hd["id"]) == RequejoS.HOUSE:
			requejo = RequejoS.new()
			requejo.build(self, hd)
			return

func _build_colegiopub() -> void:
	colegiopub = ColegioPubS.new()     # (the primary school of the Calle del Socorro: colegiopub.gd, on a block the map leaves empty)
	colegiopub.build(self)

func _build_lapiz() -> void:
	var hds: Array = LapizS.handed_over(OS.get_cmdline_user_args().has("--lapiz"))     # (the workshop and the sweet maker's: lapiz.gd, once Texturas has handed its three houses over)
	if hds.is_empty():
		return
	lapiz = LapizS.new()
	lapiz.build(self, hds)

func _build_miguelangel() -> void:
	var hd: Dictionary = MiguelAngelS.handed_over(OS.get_cmdline_user_args().has("--miguelangel"))     # (the pizzeria of the Calle de Tembleque: miguelangel.gd, once Texturas has handed its house over)
	if hd.is_empty():
		return
	miguelangel = MiguelAngelS.new()
	miguelangel.build(self, hd)

func _build_vivero() -> void:
	var hd: Dictionary = ViveroS.handed_over(OS.get_cmdline_user_args().has("--vivero"))     # (the Vivero de Empresas of the Avenida de la Reina Sofía: vivero.gd, once Texturas has handed its house over)
	if hd.is_empty():
		return
	vivero = ViveroS.new()
	vivero.build(self, hd)

func _build_patos() -> void:
	parque_patos = ParquePatos.new()
	parque_patos.build(self)

func _build_polideportivo() -> void:
	piscina_verano = PiscinaVerano.new()
	piscina_verano.build(self)
	climatizada = Climatizada.new()
	climatizada.build(self)
	if MapData.polideportivo.is_empty(): # (a map baked before it: Catastro's box still stands there)
		return
	polideportivo = PolideportivoS.new() # (the Polideportivo Municipal: polideportivo.gd, and its inside polideportivo_dentro.gd)
	polideportivo.build(self)

func _build_estacion() -> void:
	if MapData.estacion.is_empty():      # (a map baked before it: Catastro's block still stands there)
		return
	estacion = EstacionS.new()           # (the bus station: estacion.gd)
	estacion.build(self)

func _build_torre_agua() -> void:
	torre_agua = TorreAguaS.new()        # (the water tower past the south edge: torreagua.gd)
	torre_agua.build(self)

func _build_real_banco() -> void:
	for hd in MapData.houses:        # (the bank's corner of the pedestrian Calle Real: real_banco.gd, on its house of the map)
		if String(hd["id"]) == RealBancoS.HOUSE:
			real_banco = RealBancoS.new()
			real_banco.build(self, hd)
			return

func _build_real_entrada() -> void:
	real_entrada = RealEntradaS.new()        # (the way into the pedestrian Calle Real, after the bank's corner: real_entrada.gd)
	if not real_entrada.build(self):
		real_entrada.free()
		real_entrada = null

func _build_real_joya() -> void:
	for hd in MapData.houses:        # (the beer hall "La Antigua Joya" of the pedestrian Calle Real: real_joya.gd, on its house of the map)
		if String(hd["id"]) == RealJoyaS.HOUSE:
			real_joya = RealJoyaS.new()
			real_joya.build(self, hd)
			return

func _build_real_chuches() -> void:
	for hd in MapData.houses:        # (the house of the sweet shop of the pedestrian Calle Real: real_chuches.gd, on its house of the map)
		if String(hd["id"]) == RealChuchesS.HOUSE:
			real_chuches = RealChuchesS.new()
			real_chuches.build(self, hd)
			return

func _build_real_bar() -> void:
	for hd in MapData.houses:        # (the bar of the pedestrian Calle Real: real_bar.gd, on its house of the map)
		if String(hd["id"]) == RealBarS.HOUSE:
			real_bar = RealBarS.new()
			real_bar.build(self, hd)
			return

func _build_real_gris() -> void:
	for hd in MapData.houses:        # (the grey house of the pedestrian Calle Real: real_gris.gd, on its house of the map)
		if String(hd["id"]) == RealGrisS.HOUSE:
			real_gris = RealGrisS.new()
			real_gris.build(self, hd)
			return

func _build_real_paso() -> void:
	for hd in MapData.houses:        # (the brick house of the pedestrian Calle Real: real_paso.gd, on its house of the map)
		if String(hd["id"]) == RealPasoS.HOUSE:
			real_paso = RealPasoS.new()
			real_paso.build(self, hd)
			return

func _build_real_mirador() -> void:
	for hd in MapData.houses:        # (the house of the glazed bays of the pedestrian Calle Real: real_mirador.gd, on its house of the map)
		if String(hd["id"]) == RealMiradorS.HOUSE:
			real_mirador = RealMiradorS.new()
			real_mirador.build(self, hd)
			return

func _build_real_esquina() -> void:
	for hd in MapData.houses:        # (the bank's corner of the pedestrian Calle Real: real_esquina.gd, on its house of the map)
		if String(hd["id"]) == RealEsquinaS.HOUSE:
			real_esquina = RealEsquinaS.new()
			real_esquina.build(self, hd)
			return

func _build_real_parroquia() -> void:
	for hd in MapData.houses:        # (the white corner of the pedestrian Calle Real: real_parroquia.gd, on its house of the map)
		if String(hd["id"]) == RealParroquiaS.HOUSE:
			real_parroquia = RealParroquiaS.new()
			real_parroquia.build(self, hd)
			return

func _build_real_cruce() -> void:
	real_cruce = RealCruceS.new()        # (the crossing of the pedestrian Calle Real with the Calle del Salvador: real_cruce.gd, read from the map)
	if not real_cruce.build(self):
		real_cruce.free()
		real_cruce = null

func _build_real_ladrillo() -> void:
	for hd in MapData.houses:        # (the brick house of the pedestrian Calle Real: real_ladrillo.gd, on its house of the map)
		if String(hd["id"]) == RealLadrilloS.HOUSE:
			real_ladrillo = RealLadrilloS.new()
			real_ladrillo.build(self, hd)
			return

func _build_real_garra() -> void:
	for hd in MapData.houses:        # (the drugstore "Garra" of the pedestrian Calle Real: real_garra.gd, on its house of the map)
		if String(hd["id"]) == RealGarraS.HOUSE:
			real_garra = RealGarraS.new()
			real_garra.build(self, hd)
			return

func _build_real_porton() -> void:
	for hd in MapData.houses:        # (the tall house of the pedestrian Calle Real: real_porton.gd, on its house of the map)
		if String(hd["id"]) == RealPortonS.HOUSE:
			real_porton = RealPortonS.new()
			real_porton.build(self, hd)
			return

func _build_real_palma() -> void:
	for hd in MapData.houses:        # (the corner house of the Calle Real with the Palma: real_palma.gd, on its house of the map)
		if String(hd["id"]) == RealPalmaS.HOUSE:
			real_palma = RealPalmaS.new()
			real_palma.build(self, hd)
			return

func _build_vet2() -> void:
	for hd in MapData.houses:        # (the vet of the Avenida de la Constitución: vet2.gd, its way in on its house of the map)
		if String(hd["id"]) == Vet2S.HOUSE:
			vet2 = Vet2S.new()
			vet2.build(self, hd)
			return

func _build_palma_estanco() -> void:
	for hd in MapData.houses:        # (the tobacconist's of the Calle de la Palma: palma_estanco.gd, on its house of the map)
		if String(hd["id"]) == PalmaEstancoS.HOUSE:
			palma_estanco = PalmaEstancoS.new()
			palma_estanco.build(self, hd)
			return

func _build_real_ocre() -> void:
	for hd in MapData.houses:        # (the old ochre house of the pedestrian Calle Real: real_ocre.gd, on its house of the map)
		if String(hd["id"]) == RealOcreS.HOUSE:
			real_ocre = RealOcreS.new()
			real_ocre.build(self, hd)
			return

func _build_real_grados() -> void:
	for hd in MapData.houses:        # (the brick house with the porch of the pedestrian Calle Real: real_grados.gd, on its house of the map)
		if String(hd["id"]) == RealGradosS.HOUSE:
			real_grados = RealGradosS.new()
			real_grados.build(self, hd)
			return

func _build_real_largo() -> void:
	for hd in MapData.houses:        # (the long new block of the pedestrian Calle Real: real_largo.gd, on its house of the map)
		if String(hd["id"]) == RealLargoS.HOUSE:
			real_largo = RealLargoS.new()
			real_largo.build(self, hd)
			return

func _build_real_blanca() -> void:
	for hd in MapData.houses:        # (the white house of the pedestrian Calle Real: real_blanca.gd, on its house of the map)
		if String(hd["id"]) == RealBlancaS.HOUSE:
			real_blanca = RealBlancaS.new()
			real_blanca.build(self, hd)
			return

func _build_real_salvador() -> void:
	for hd in MapData.houses:        # (the brick corner of the Calle Real and the Salvador: real_salvador.gd, on its house of the map)
		if String(hd["id"]) == RealSalvadorS.HOUSE:
			real_salvador = RealSalvadorS.new()
			real_salvador.build(self, hd)
			return

func _build_real_casona() -> void:
	for hd in MapData.houses:        # (the big old house on the corner of the Calle Real and the Salvador: real_casona.gd, on its house of the map)
		if String(hd["id"]) == RealCasonaS.HOUSE:
			real_casona = RealCasonaS.new()
			real_casona.build(self, hd)
			return

func _build_real_corral() -> void:
	real_corral = RealCorralS.new()        # (the yard walls of the Calle Real between real_14 and real_16: real_corral.gd, no house of the map)
	real_corral.build(self)

func _build_real_marcos() -> void:
	for hd in MapData.houses:        # (the ochre house of the brown frames on the Calle Real: real_marcos.gd, on its house of the map)
		if String(hd["id"]) == RealMarcosS.HOUSE:
			real_marcos = RealMarcosS.new()
			real_marcos.build(self, hd)
			return

func _build_real_dany() -> void:
	for hd in MapData.houses:        # (the pastry shop of the Calle Real: real_dany.gd, on its house of the map)
		if String(hd["id"]) == RealDanyS.HOUSE:
			real_dany = RealDanyS.new()
			real_dany.build(self, hd)
			return

func _build_real_torre() -> void:
	for hd in MapData.houses:        # (the brick tower of the Calle Real: real_torre.gd, on its house of the map)
		if String(hd["id"]) == RealTorreS.HOUSE:
			real_torre = RealTorreS.new()
			real_torre.build(self, hd)
			return

func _build_salv_vieja() -> void:
	for hd in MapData.houses:        # (the old house of the Calle del Salvador: salv_vieja.gd, on its house of the map)
		if String(hd["id"]) == SalvViejaS.HOUSE:
			salv_vieja = SalvViejaS.new()
			salv_vieja.build(self, hd)
			return

func _build_salv_solar() -> void:
	salv_solar = SalvSolarS.new()        # (the walled plot of the Calle del Salvador: salv_solar.gd, between two houses of the map)
	salv_solar.build(self)

func _build_salv46() -> void:
	for hd in MapData.houses:        # (houses 4 and 6 of the Calle del Salvador: salv_cuatro.gd, salv_bar.gd, on their houses of the map)
		if String(hd["id"]) == SalvCuatroS.HOUSE:
			salv_cuatro = SalvCuatroS.new()
			salv_cuatro.build(self, hd)
		elif String(hd["id"]) == SalvBarS.HOUSE:
			salv_bar = SalvBarS.new()
			salv_bar.build(self, hd)

func _build_salv1() -> void:
	for hd in MapData.houses:        # (the corner house of the Calle del Salvador: salv_esquina.gd, on its house of the map)
		if String(hd["id"]) == SalvEsquinaS.HOUSE:
			salv_esquina = SalvEsquinaS.new()
			salv_esquina.build(self, hd)

func _build_salv11() -> void:
	for hd in MapData.houses:        # (house 11 of the Calle del Salvador, the Super Bazar: salv_bazar.gd, on its house of the map)
		if String(hd["id"]) == SalvBazarS.HOUSE:
			salv_bazar = SalvBazarS.new()
			salv_bazar.build(self, hd)

func _build_salv13() -> void:
	for hd in MapData.houses:        # (house 13 of the Calle del Salvador: salv_trece.gd, on its house of the map)
		if String(hd["id"]) == SalvTreceS.HOUSE:
			salv_trece = SalvTreceS.new()
			salv_trece.build(self, hd)

func _build_salv15() -> void:
	for hd in MapData.houses:        # (house 15 of the Calle del Salvador: salv_quince.gd, on its house of the map)
		if String(hd["id"]) == SalvQuinceS.HOUSE:
			salv_quince = SalvQuinceS.new()
			salv_quince.build(self, hd)

func _build_salv17() -> void:
	for hd in MapData.houses:        # (house 17 of the Calle del Salvador: salv_diecisiete.gd, on its house of the map)
		if String(hd["id"]) == SalvDiecisieteS.HOUSE:
			salv_diecisiete = SalvDiecisieteS.new()
			salv_diecisiete.build(self, hd)

func _build_salv19() -> void:
	for hd in MapData.houses:        # (house 19 of the Calle del Salvador: salv_diecinueve.gd, on its house of the map)
		if String(hd["id"]) == SalvDiecinueveS.HOUSE:
			salv_diecinueve = SalvDiecinueveS.new()
			salv_diecinueve.build(self, hd)

func _build_salv21() -> void:
	for hd in MapData.houses:        # (house 21 of the Calle del Salvador: salv_veintiuno.gd, on its house of the map)
		if String(hd["id"]) == SalvVeintiunoS.HOUSE:
			salv_veintiuno = SalvVeintiunoS.new()
			salv_veintiuno.build(self, hd)

func _build_salvlabor() -> void:
	for hd in MapData.houses:        # (the farmhouse block of the Salvador and the Cervantes: salv_labor.gd, on cervantes_1)
		if String(hd["id"]) == SalvLaborS.HOUSE:
			salv_labor = SalvLaborS.new()
			salv_labor.build(self, hd)

func _build_salvcervantes() -> void:
	for hd in MapData.houses:        # (the corner block of the Salvador and the Cervantes, south side: salv_cervantes.gd, on cervantes_2)
		if String(hd["id"]) == SalvCervantesS.HOUSE:
			salv_cervantes = SalvCervantesS.new()
			salv_cervantes.build(self, hd)
			if salv_cervantes.fits:
				aldonza = ModaLocal.new()
				var axis: Vector2 = salv_cervantes._m.direction_to(salv_cervantes._w)
				aldonza.build(self, "aldonza", salv_cervantes._m, axis, SalvCervantesS.SHOP_A[1]-SalvCervantesS.SHOP_DOOR/2, Vector2(2150,-1040))
		elif ModaLocal.PARCELS.has(hd.id):
			var store = ModaLocal.new()
			store.build_parcel(self, hd)
			set(store.id, store)
		elif Muebleria.PARCELS.has(hd.id):
			var furniture = Muebleria.new()
			furniture.build(self, hd)
			set(furniture.id, furniture)

func _build_tinftrece() -> void:
	for hd in MapData.houses:        # (house 13 of the Calle del Teniente Infante and the churros bar, north side: tinf_trece.gd, on tinf_13)
		if String(hd["id"]) == TinfTreceS.HOUSE:
			tinf_trece = TinfTreceS.new()
			tinf_trece.build(self, hd)

func _build_tinfbarberia() -> void:
	for hd in MapData.houses:        # (the barber's shop and its pole on house 15 of the Calle del Teniente Infante, in the generic house's hole: tinf_barberia.gd)
		if String(hd["id"]) == TinfBarberiaS.HOUSE:
			tinf_barberia = TinfBarberiaS.new()
			tinf_barberia.build(self, hd)

func _build_tinfcatorce() -> void:
	for hd in MapData.houses:        # (house 14 of the Calle del Teniente Infante, the casino, south side: tinf_catorce.gd, on tinf_14)
		if String(hd["id"]) == TinfCatorceS.HOUSE:
			tinf_catorce = TinfCatorceS.new()
			tinf_catorce.build(self, hd)

func _build_tinfoptica() -> void:
	for hd in MapData.houses:        # (the corner block of the Teniente Infante with the Cervantes, the optician's: tinf_optica.gd, on cerv_b709)
		if String(hd["id"]) == TinfOpticaS.HOUSE:
			tinf_optica = TinfOpticaS.new()
			tinf_optica.build(self, hd)

func _build_tinffarmacia() -> void:
	for hd in MapData.houses:        # (the corner block of the Teniente Infante with the Av. de Castilla-La Mancha, the chemist's: tinf_farmacia.gd, on castilla_b007)
		if String(hd["id"]) == TinfFarmaciaS.HOUSE:
			tinf_farmacia = TinfFarmaciaS.new()
			tinf_farmacia.build(self, hd)

func _build_tinfdieciseis() -> void:
	for hd in MapData.houses:        # (house 16 of the Calle del Teniente Infante, the long cream house, south side: tinf_dieciseis.gd, on tin_16)
		if String(hd["id"]) == TinfDieciseisS.HOUSE:
			tinf_dieciseis = TinfDieciseisS.new()
			tinf_dieciseis.build(self, hd)

func _build_tinfc18() -> void:
	for hd in MapData.houses:        # (house 18 of the Calle del Teniente Infante, by the mural's plot: tinf_c18.gd, on tinf_c18)
		if String(hd["id"]) == TinfC18S.HOUSE:
			tinf_c18 = TinfC18S.new()
			tinf_c18.build(self, hd)

func _build_tinfc20() -> void:
	for hd in MapData.houses:        # (house 20 of the Calle del Teniente Infante, the long one with the black gate: tinf_c20.gd, on tinf_c20)
		if String(hd["id"]) == TinfC20S.HOUSE:
			tinf_c20 = TinfC20S.new()
			tinf_c20.build(self, hd)

func _build_tinfc22() -> void:
	for hd in MapData.houses:        # (house 22 of the Calle del Teniente Infante, the corner with the tattoo shop: tinf_c22.gd, on tinf_c22)
		if String(hd["id"]) == TinfC22S.HOUSE:
			tinf_c22 = TinfC22S.new()
			tinf_c22.build(self, hd)

func _build_tinfc7() -> void:
	for hd in MapData.houses:        # (the two old houses on the corner of the Teniente Infante with the Salvador: tinf_c7.gd, on tinf_c7 and tinf_c7b)
		var hid := String(hd["id"])
		if hid == TinfC7S.HOUSE or hid == TinfC7S.HOUSE_B:
			var t = TinfC7S.new()
			t.build(self, hd)
			if hid == TinfC7S.HOUSE:
				tinf_c7 = t
			else:
				tinf_c7b = t

func _build_atajo_clavel() -> void:   # (the first shortcut, the user 12 Dec 2026: the yard behind the corner of the Avenida de la Constitución and the Clavel, shut, with a gate at each end that bursts: atajo_clavel.gd)
	atajo_clavel = load("res://scripts/atajo_clavel.gd").levantar(self)

func _build_atajo_sanfrancisco() -> void:   # (the second shortcut, the user 12 Dec 2026: straight on from the Travesía de San Francisco into a house's gate, through the yards behind, out by a plot's gate onto Ramón y Cajal: atajo_sanfrancisco.gd)
	atajo_sanfrancisco = load("res://scripts/atajo_sanfrancisco.gd").levantar(self)

func _build_atajo_pinta() -> void:   # (the third shortcut, the user 12 Dec 2026, curved: from the Calle de la Pinta straight into a garage, through the yards, out onto the Remedios: atajo_pinta.gd)
	atajo_pinta = load("res://scripts/atajo_pinta.gd").levantar(self)

func _build_atajo_plata() -> void:   # (the fourth, the user 12 Dec 2026, an S across the building site from San Cristóbal to the Plata: atajo_plata.gd)
	atajo_plata = load("res://scripts/atajo_plata.gd").levantar(self)

func _build_atajo_sopiss() -> void:   # (the fifth, the user 13 Dec 2026: down the Calle de Santa Ana straight into Seguros Sopiss's glass front, through the office and the yard behind, out by tinf_c7's garage onto the Teniente Infante: atajo_sopiss.gd)
	atajo_sopiss = load("res://scripts/atajo_sopiss.gd").levantar(self)

func _build_atajo_sol() -> void:   # (the sixth, the user 13 Dec 2026: straight on from the Calle del Sol through a gate between two houses of Juan XXIII, along the yards, out on one open curve up the Camino Hondo: atajo_sol.gd)
	atajo_sol = load("res://scripts/atajo_sol.gd").levantar(self)

func _build_atajo_gallinero() -> void:
	atajo_gallinero = load("res://scripts/atajo_gallinero.gd").levantar(self)

func _build_atajo_bienvenida() -> void:   # (the seventh, the user 13 Dec 2026: «bien hecho haría que pasases de una calle recta a otra»: the Travesía del Cristo into a garage across the Silos del Toledillo, an S down the yards, out by the Prensa's brick wall along the Calle de Bienvenida: atajo_bienvenida.gd)
	atajo_bienvenida = load("res://scripts/atajo_bienvenida.gd").levantar(self)

func _build_esqueleto() -> void:   # (the abandoned skeleton of flats on the Calle de Don Pedro de Castilla, on an empty plot of the map: dpc_esqueleto.gd)
	esqueleto = load("res://scripts/dpc_esqueleto.gd").levantar(self)

func _build_esqueletos_toledo() -> void:   # (the two concrete frames at the foot of the Calle de Toledo, each on a house's plot: built only once casas_calles.gd hands that house over)
	var handed: Dictionary = preload("res://scripts/casas_calles.gd").HOUSES
	if str(handed.get("toledo_15", [])) == str(["obra"]):
		toledo_15 = load("res://scripts/toledo_15.gd").levantar(self)
	if str(handed.get("bds_sa96", [])) == str(["obra"]):
		travesia_obra = load("res://scripts/travesia_obra.gd").levantar(self)
	if str(handed.get("arroyuelo_55", [])) == str(["obra"]):
		arroyuelo_55 = load("res://scripts/arroyuelo_55.gd").levantar(self)

func _build_sancho() -> void:   # (the Paseo de Sancho Álvarez: the block over its mouth on Ramón y Cajal and its two sides, each on its house of the map, built only once casas_calles.gd hands that house over)
	var handed: Dictionary = preload("res://scripts/casas_calles.gd").HOUSES
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id != "cajal_5" and id != "sancho_n" and id != "sancho_s":
			continue
		if str(handed.get(id, [])) != str(["obra"]):
			continue
		if id == "cajal_5":
			cajal_5 = load("res://scripts/cajal_5.gd").new()
			cajal_5.build(self, hd)
		else:
			var side = load("res://scripts/sancho_lado.gd").new()
			side.build(self, hd)
			sancho_lados[id] = side
	if cajal_5 != null and sancho_lados.has("sancho_n") and sancho_lados.has("sancho_s"):
		sancho_suelo = load("res://scripts/sancho_suelo.gd").new()
		sancho_suelo.build(self)

func _build_plasticos() -> void:  # (Plásticos Gaspar: the house vin_43, the office sie_pl_of and the nave sie_pl_p, by hand: plasticos.gd)
	for what: String in ["casa", "oficina", "nave"]:
		var p = PlasticosS.new()
		p.build(self, what)
		if p.fits:
			plasticos.append(p)

func _build_hostal() -> void:  # (the old hostal, ate_10 and its porch ate_10c, by hand: hostal.gd)
	var h = HostalS.new()
	h.build(self)
	if h.fits:
		hostal = h

func _build_pedroprix() -> void:   # (Pedroprix, Catastro 5087002, by hand: pedroprix.gd; each piece a place of its own)
	pedroprix = load("res://scripts/pedroprix.gd").levantar(self)

func _build_tanatorio() -> void:   # (the Tanatorio, Catastro 4898006, by hand: tanatorio.gd; each piece a place of its own)
	tanatorio = load("res://scripts/tanatorio.gd").levantar(self)

func _build_labradores() -> void:   # (the co-op beside it, Catastro 4898004, with its petrol station: labradores.gd)
	labradores = load("res://scripts/labradores.gd").levantar(self)

func _build_gasolinera() -> void:   # (the south petrol station, Catastro 4602002, by hand: gasolinera.gd; each piece a place of its own)
	gasolinera = load("res://scripts/gasolinera.gd").levantar(self)

func _build_cafebar() -> void:   # (its cafe-bar, Catastro 4602020: cafebar.gd)
	cafebar = load("res://scripts/cafebar.gd").levantar(self)

func _build_tanatorio_sur() -> void:   # (the second funeral home, Catastro 4402072, and the silos behind it: tanatorio_sur.gd)
	tanatorio_sur = load("res://scripts/tanatorio_sur.gd").levantar(self)

func _build_autolavado() -> void:   # (the car wash's petrol station, Catastro 4697038, by hand: autolavado.gd; each piece a place of its own)
	autolavado = load("res://scripts/autolavado.gd").levantar(self)

func _build_gasolinera_europa() -> void:   # (the petrol station by the roundabout, Catastro 4800011: gasolinera_europa.gd)
	gasolinera_europa = load("res://scripts/gasolinera_europa.gd").levantar(self)

func _build_cpsana() -> void:   # (the public school of Santa Ana, Catastro 5087001, by hand: cpsana.gd; each piece a place of its own)
	cpsana = load("res://scripts/cpsana.gd").levantar(self)

func _build_tinfsolar() -> void:   # (the walled plot between the casino and the corner of the San Francisco: tinf_solar.gd, no house of the map)
	tinf_solar = TinfSolarS.new()
	tinf_solar.build(self)

func _build_real_palo() -> void:   # (the houses of the Real's corner with the Palo, west side: no house of the map there, built by hand: real_palo.gd)
	real_palo = RealPaloS.new()
	real_palo.build(self)

func _build_real_valla() -> void:   # (the empty plot on the Calle Real up from the Palo, shut by corrugated sheet; no house of the map: real_valla.gd)
	real_valla = RealVallaS.new()
	real_valla.build(self)

func _build_paloisleta() -> void:   # (the triangle between the Arroyuelo Medio's branches and the link road: asphalt and a painted island, palo_isleta.gd)
	palo_isleta = PaloIsletaS.new()
	palo_isleta.build(self)

func _build_palomuro() -> void:   # (the empty plot across the Calle del Palo from the nursery school, round the corner of the Arroyuelo Medio: palo_muro.gd, no house of the map)
	palo_muro = PaloMuroS.new()
	palo_muro.build(self)

func _build_vinx2() -> void:
	for hd in MapData.houses:        # (the block of flats on the corner of the Calle de las Viñas and the Requejo: vin_x2.gd, on vin_x2)
		if String(hd["id"]) == VinX2S.HOUSE:
			vin_x2 = VinX2S.new()
			vin_x2.build(self, hd)

func _build_vinasparque() -> void:   # (the playground across from the MasAhorro, on the map's lawn: vinas_parque.gd, no house of the map)
	vinas_parque = VinasParqueS.new()
	vinas_parque.build(self)
	empanada = preload("res://scripts/empanada.gd").new()
	empanada.build(self)

func _build_tinfmural() -> void:   # (the painted wall round the yard at the corner of the Teniente Infante and the avenue: tinf_mural.gd, no house of the map)
	tinf_mural = TinfMuralS.new()
	tinf_mural.build(self)

func _build_salvatrio() -> void:   # (the brick by the parish church and its three stone posts: salv_atrio.gd, after the farmhouse block, whose outline it follows)
	salv_atrio = SalvAtrioS.new()
	salv_atrio.build(self)

func _build_arcospiedra() -> void:
	for hd in MapData.houses:        # (the old stone building of the Calle de los Arcos: arcos_piedra.gd, on arcos_133a and arcos_133b)
		if String(hd["id"]) == ArcosPiedraS.HOUSE:
			arcos_piedra = ArcosPiedraS.new()
			arcos_piedra.build(self, hd)

func _build_pancartas() -> void:   # (the fair banners over the streets: pancarta.gd; what they say, data/pancarta.json)
	pancartas = PancartaS.new()
	pancartas.build(self)
	vallas_juan_carlos = preload("res://scripts/vallas_juan_carlos.gd").new()
	vallas_juan_carlos.build(self)
	rotonda_terradas = preload("res://scripts/rotonda_terradas.gd").new()
	rotonda_terradas.build(self)
	cerveceria_terradas = preload("res://scripts/cerveceria_terradas.gd").new()
	cerveceria_terradas.build(self)
	avenida_terradas = preload("res://scripts/avenida_terradas.gd").new()
	avenida_terradas.build(self)
	if MapData.town == "":
		paseo_sur = PaseoSurS.build_all(self)
		zurbaran = ZurbaranS.new()
		zurbaran.build(self)
		avenida_norte = preload("res://scripts/avenida_norte.gd").new()
		avenida_norte.build(self)
		camino_hondo = CaminoHondoS.new()
		camino_hondo.build(self)
		frentes_n4 = preload("res://scripts/frentes_n4.gd").build_all(self)
		explanadas_n4 = preload("res://scripts/explanadas_n4.gd").build_all(self)
		resto_n4 = preload("res://scripts/resto_n4.gd").build_all(self)
		suspiro = preload("res://scripts/suspiro.gd").new()
		suspiro.build(self)
		rosa = preload("res://scripts/rosa.gd").new()
		rosa.build(self)
		tinf_bolardos = preload("res://scripts/tinf_bolardos.gd").new()
		tinf_bolardos.build(self)
		prolongacion = preload("res://scripts/prolongacion.gd").build_all(self)
		rosa_sur = preload("res://scripts/rosa_sur.gd").build_all(self)
		cantarranas = preload("res://scripts/cantarranas.gd").build_all(self)
		reina_sofia = ReinaSofiaS.new()
		reina_sofia.build(self)
		recambios = preload("res://scripts/recambios.gd").new()
		recambios.build(self)
		valdehierro = preload("res://scripts/valdehierro.gd").new()
		valdehierro.levanta(self)
		almacen_monjas = AlmacenMonjasS.new()
		almacen_monjas.levanta(self)
		solar_ugena = preload("res://scripts/solar_ugena.gd").new()
		solar_ugena.levanta(self)
		traseras_bodega = TraserasS.build_all(self)
		juan_buen = JuanBuenS.build_all(self)
		ortega = OrtegaS.build_all(self)
		silos = SilosS.build_all(self)
		dulcinea = DulcineaS.build_all(self)
		martin = MartinS.build_all(self)
		antigua_buen = AntiguaBuenS.build_all(self)
		salinas = SalinasS.build_all(self)
		solares_amar = SolaresAmarS.build_all(self)
		curtidores_calles = CurtidoresCallesS.build_all(self)
		santa_margarita = SantaMargaritaS.build_all(self)
		clavel_cruce = ClavelCruceS.build_all(self)
		senorio = SenorioS.build_all(self)
		segadores_fin = SegadoresFinS.build_all(self)
		angeles_fin = AngelesFinS.build_all(self)
		solares_maria = SolaresMariaS.build_all(self)
		clavel_norte = ClavelNorteS.build_all(self)
		calle_labradores = CalleLabradoresS.build_all(self)
		san_rafael = SanRafaelS.build_all(self)
		industrial_antigua = preload("res://scripts/industrial_antigua.gd").build_all(self)
		salida_villacanas = preload("res://scripts/salida_villacanas.gd").build_all(self)
		corrales = CorralesS.build_all(self)
		tembleque_norte = TemblequeNorteS.build_all(self)
		villacanas_norte = preload("res://scripts/villacanas_norte.gd").build_all(self)
		paseo_este = PaseoEsteS.build_all(self)

func _build_sorpasso() -> void:
	if MapData.sorpasso.is_empty():      # (a map baked before it: Catastro's block still stands there)
		return
	sorpasso = SorpassoS.new()           # (the pizzeria of the Paseo del Cristo: sorpasso.gd)
	sorpasso.build(self)

func _build_veterinario() -> void:
	if MapData.veterinario.is_empty():   # (a map baked before it: Catastro's block still stands there)
		return
	veterinario = VeterinarioS.new()     # (the veterinary clinic: veterinario.gd)
	veterinario.build(self)

func _build_estacion_parque() -> void:
	estacion_parque = EstacionParqueS.new()      # (the park behind the bus station: estacion_parque.gd)
	estacion_parque.build(self)

func _build_camponuevo() -> void:
	camponuevo = CampoNuevoS.new()       # (the football ground: camponuevo.gd, and the one you walk in, camponuevo_dentro.gd)
	camponuevo.build(self)

func _build_mirador() -> void:
	for hd in MapData.houses:        # (the cream house with the bay window, at the crossroads of the traffic lights: mirador.gd, on its house of the map)
		if String(hd["id"]) == MiradorS.HOUSE:
			mirador = MiradorS.new()
			mirador.build(self, hd)
			return

func _build_stana2() -> void:
	for hd in MapData.houses:        # (the white house of the Calle de Santa Ana 2, at the crossroads of the traffic lights: stana2.gd, on its house of the map)
		if String(hd["id"]) == Stana2S.HOUSE:
			stana2 = Stana2S.new()
			stana2.build(self, hd)
			return

func _build_clinica() -> void:
	for hd in MapData.houses:        # (the dental clinic of the crossroads of the traffic lights: clinica.gd, on its house of the map)
		if String(hd["id"]) == ClinicaS.HOUSE:
			clinica = ClinicaS.new()
			clinica.build(self, hd)
			return

func _build_sopiss() -> void:
	for hd in MapData.houses:        # ("Seguros Sopiss", the red corner building of the crossroads of the traffic lights: sopiss.gd, on its house of the map)
		if String(hd["id"]) == SopissS.HOUSE:
			sopiss = SopissS.new()
			sopiss.build(self, hd)
			return

func _build_matias() -> void:
	for hd in MapData.houses:        # (the house of the Calle de Matías Pérez: matias.gd, on its house of the map)
		if String(hd["id"]) == MatiasS.HOUSE:
			matias = MatiasS.new()
			matias.build(self, hd)
			return

func _build_rotonda_estacion() -> void:
	rotonda_estacion = RotondaEstacionS.new()   # (the roundabout south of the bus station: rotonda_estacion.gd, on the island of the ring the map has there in two stretches)
	if not rotonda_estacion.build(self):
		rotonda_estacion.free()
		rotonda_estacion = null

func _build_ctol20() -> void:
	var house = null                 # (the house of the Camino de Toledo with its yard: ctol20.gd, on its two houses of the map)
	var garage = null
	for hd in MapData.houses:
		if String(hd["id"]) == Ctol20S.HOUSE:
			house = hd
		elif String(hd["id"]) == Ctol20S.GARAGE:
			garage = hd
	if house != null and garage != null:
		ctol20 = Ctol20S.new()
		ctol20.build(self, house, garage)

func _build_salvador2() -> void:
	for hd in MapData.houses:        # (the house on the corner of the Salvador and Ramón y Cajal: salvador2.gd, on its house of the map)
		if String(hd["id"]) == Salvador2S.HOUSE:
			salvador2 = Salvador2S.new()
			salvador2.build(self, hd)
			return

func _build_teledurum() -> void:
	for hd in MapData.houses:        # (the kebab house of the Calle de Santa Ana, "Tele Dürum": teledurum.gd, on its house of the map)
		if String(hd["id"]) == TeleDurumS.HOUSE:
			teledurum = TeleDurumS.new()
			teledurum.build(self, hd)
			return

func _build_todopizza() -> void:
	if MapData.mercamona.is_empty():  # (its parcel is left unraised with the supermarket's: on a map baked before it, Catastro's block stands there)
		return
	todopizza = TodopizzaS.new()    # the pizza house beside the supermarket
	todopizza.build(self)

func _build_mercamona() -> void:
	if MapData.mercamona.is_empty():  # (a map baked before it: Catastro's block stands there)
		return
	mercamona = MercamonaS.new()    # the supermarket by the old road, and its car park a floor below
	mercamona.build(self)

func _build_comunal() -> void:
	var found := {}                  # (the people's university of the Calle de los Arcos and the stationer's beside it: comunal.gd, on their houses of the map)
	for hd in MapData.houses:
		if String(hd["id"]) == ComunalS.HOUSE or String(hd["id"]) == ComunalS.SHOP:
			found[String(hd["id"])] = hd
	if found.has(ComunalS.HOUSE):
		comunal = ComunalS.new()
		comunal.build(self, found[ComunalS.HOUSE], found.get(ComunalS.SHOP, {}))

func _build_bancosancho() -> void:
	var spec = preload("res://scripts/casas_calles.gd").HOUSES.get(BancoSanchoS.HOUSE, [])
	if not (spec is Array and (spec as Array).size() == 1 and String(spec[0]) == "obra"):
		return                        # (its house of the map is still drawn by casas.gd: not handed over)
	bancosancho = BancoSanchoS.new()  # the corner house of the bank and the copy shop, and the copy shop's inside apart
	bancosancho.build(self)

func _build_noche() -> void:
	if MapData.noche.is_empty():      # (a map baked before it: Catastro's block stands there)
		return
	noche = NocheS.new()             # the little supermarket of the Calle del Teniente Infante, and its inside apart
	noche.build(self)

func _build_ferial() -> void:
	ferial = FerialS.new()           # (the fairground and market: on the paths, roundabout and ground the map has; no rebake)
	ferial.build(self)
	centro_dia = CentroDia.new()
	centro_dia.build(self)
	if juventud!=null:
		juventud.build(self)
	if MapData.town=="":
		reencuentro = Reencuentro.new()
		reencuentro.build(self)
		if _taperia_ready:
			taperia = Taperia.new()
			taperia.build(self)
	for hd in MapData.houses:
		if hd.id=="cons_164" and MapData.town=="":
			trasgo = Trasgo.new()
			trasgo.build(self,hd)
			break

func _build_correos() -> void:
	if MapData.correos.is_empty():     # (a map baked before it: Catastro's block, or Texturas's house, stands there)
		return
	correos = CorreosS.new()         # the post office of the Calle de Zaragoza, by the plaza
	correos.build(self)

func _build_merkocarry() -> void:
	if MapData.merkocarry.is_empty():  # (a map baked before it: Catastro's block stands there)
		return
	merkocarry = MerkocarryS.new()   # the supermarket of the Calle de Santa Ana, its car park down to Magallanes
	merkocarry.build(self)

func _build_masahorro() -> void:
	if MapData.masahorro.is_empty():  # (a map baked before it: Catastro's block stands there)
		return
	masahorro = MasAhorroS.new()     # the supermarket of the Calle de las Viñas, its car park, its loading yard
	masahorro.build(self)

func _build_ies() -> void:
	ies = IesS.new()                 # (the secondary school by the Camino Viejo de Tembleque: ies.gd, on fields the map leaves empty)
	ies.build(self)

func _build_rotonda() -> void:
	rotonda = RotondaS.new()         # (the roundabout before the barracks: rotonda.gd, on the island of the ring road the map has there)
	if not rotonda.build(self):
		rotonda.free()
		rotonda = null

func _build_kebabdeluxe() -> void:
	for hd in MapData.houses:        # (the kebab house of the Avenida de Castilla-La Mancha, "Kebab Deluxe": kebabdeluxe.gd, on its house of the map)
		if String(hd["id"]) == KebabDeluxeS.HOUSE:
			kebabdeluxe = KebabDeluxeS.new()
			kebabdeluxe.build(self, hd)
			return

func _build_toledano() -> void:
	toledano = ToledanoS.new()       # (the islet of the Plazuela del Toledano: toledano.gd, on the pedestrian ring the map has there)
	if not toledano.build(self):
		toledano.free()
		toledano = null

func _build_cuartel() -> void:
	if MapData.cuartel.is_empty():    # (a map baked before it: Catastro's block stands there)
		return
	cuartel = CuartelS.new()        # the Guardia Civil's barracks of the Avenida de la Constitución: its four blocks, its way in, its yard
	cuartel.build(self)

func _build_colegio() -> void:
	if MapData.colegio.is_empty():    # (a map baked before it: Catastro's block stands there)
		return
	colegio = ColegioS.new()        # the old school of the Avenida de Juan Carlos I: its front, its two towers, its court
	colegio.build(self)

func _build_santaana() -> void:
	if MapData.santaana.is_empty():   # (a map baked before it: Catastro's block stands there)
		return
	santaana = SantaAnaS.new()      # the convent of Santa Ana: its front, its tower, its church
	santaana.build(self)

func _build_caridad() -> void:
	if MapData.caridad.is_empty():    # (a map baked before it: Catastro's blocks stand there)
		return
	caridad = CaridadS.new()        # the hermitage of the Caridad, its square, the park of the fountain and the nursery
	caridad.build(self)

func _build_farmacia() -> void:
	for hd in MapData.houses:        # (the pharmacy of the Calle Real, the chemist's on the corner and the brick house: farmacia.gd)
		if String(hd["id"]) == "real_26":
			farmacia = FarmaciaS.new()
			farmacia.build(self)
			return

func _build_calasanz() -> void:
	if MapData.calasanz.is_empty():   # (a map baked before it: Catastro's block stands there)
		return
	calasanz = CalasanzS.new()      # the nursery school "S. José de Calasanz", its yard and what is played on in it
	calasanz.build(self)

## the dry plants on the bare ground (matojos.gd), a slice at a time: true while there are more to place
var matojos
var sitios_visuales = null
func _build_matojos() -> bool:
	if OS.get_cmdline_user_args().has("--sin-matojos"):     # (without them: to compare what they cost)
		return false
	if matojos == null:
		matojos = Matojos.start(self)
	return matojos.step()

## the vines on the vineyards (campo.gd, Texturas, 6 Dec 2026): only the node here; it builds the squares near the
## camera in its own _process and drops the far ones (none on Lite nor on "Muy baja")
var campo
func _build_campo() -> void:
	if campo == null and not OS.get_cmdline_user_args().has("--sin-campo"):     # (without them: to compare what they cost)
		campo = Campo.start(self)

var senales_urbanas
var glorieta_santa_ana
var salida_santa_ana
var tramo_este                  # the beds, trees and steps of the row at the east end (tramo_este.gd)
var curtidores                  # the yards of the naves behind the north end of the old road (curtidores.gd)
var fleming                     # the front yards and terraces of the lanes behind the Calle del Doctor Fleming (fleming.gd)
var santo                       # the trees and the bed of the Calle del Santo (santo.gd)
var crecida                     # the river's rise and the water of the Arroyuelos when it rains (crecida.gd)
var bulevar                     # the median, lamps and trees of the Calle de Santa Ana (bulevar.gd)

func _build_details() -> void:
	if load("res://scripts/obra.gd").no_write:      # (SOLO MEDIDA, T1: the places were built without their geometry -- stop here, before the dry plants write their cache)
		print("boot: --obra-sin-escribir: the places are done; stopping before the details")
		get_tree().quit()
		return
	Detalles.add(self)              # the small things of each street, from the street photos
	if MapData.town == "":
		Toro.add(self)              # the Osborne bull on the A-4, past the south edge (toro.gd)
	if MapData.town == "":
		glorieta_santa_ana = preload("res://scripts/quijote_sancho.gd").new()
		glorieta_santa_ana.build(self)
		salida_santa_ana = preload("res://scripts/salida_santa_ana.gd").new()
		salida_santa_ana.build(self)
		bulevar = preload("res://scripts/bulevar.gd").new()
		bulevar.build(self)         # (after it and before the crossings are let go: its median is open at them)
		senales_urbanas = preload("res://scripts/senales_urbanas.gd").new()
		if pasos!=null:
			senales_urbanas.layout = pasos.crossings
			pasos = null
		senales_urbanas.build(self)
		Empedrado.add(self)         # the setts and brick of the pedestrian Calle Real (empedrado.gd); Camuñas's are laid with its ground (_cam_setts)
		crecida = preload("res://scripts/crecida.gd").new(get_parent())
		add_child(crecida)          # (nothing of it is made until it rains)
		santo = preload("res://scripts/santo.gd").new()
		santo.build(self)           # (after them: its trees stand on the bake's high pavements)
		fleming = preload("res://scripts/fleming.gd").new()
		fleming.build(self)
		tramo_este = preload("res://scripts/tramo_este.gd").new()
		tramo_este.build(self)
		curtidores = preload("res://scripts/curtidores.gd").new()
		curtidores.build(self)

func _shape(shape: Shape3D, pos: Vector3, on: StaticBody3D = null) -> void:
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = pos
	(on if on != null else body).add_child(cs)

# ---------------- hand-made detail textures ----------------
var _tex_cache := {}
const PaintedPC = preload("res://scripts/texturas_pc.gd")
var _paint_cache: PaintedPC
var _glass_tex := {}            # facade kind -> the mask of its window glass
var _plaster_img: Image = null
var _noise := PackedByteArray()        # 256 x 256 seamless noise, shared by every texture

func _n(x: int, y: int, zoom := 1) -> float:
	return _noise[(((y * zoom) & 255) << 8) + ((x * zoom) & 255)] / 255.0

## Detail textures painted in code. Most are near-white so the material colour tints them.
func _tex(kind: String) -> ImageTexture:
	if _tex_cache.has(kind):
		return _tex_cache[kind]
	if _noise.is_empty():
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX
		fn.frequency = 0.03
		fn.fractal_octaves = 4
		_noise = fn.get_seamless_image(256, 256).get_data()
		if _cache_sitios and PaintedPC.enabled():
			_paint_cache = PaintedPC.new(_noise)
	var data := _paint_texture(kind) if _paint_cache == null else _paint_cache.pixels(kind, _paint_texture.bind(kind))
	var img := Image.create_from_data(256, 256, false, Image.FORMAT_RGB8, data)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex_cache[kind] = t
	return t

func _paint_texture(kind: String) -> PackedByteArray:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var tile_shade := PackedFloat32Array()
	for i in range(64):
		tile_shade.append(rng.randf_range(-0.06, 0.06))
	var data := PackedByteArray()
	data.resize(256 * 256 * 3)
	for y in range(256):
		for x in range(256):
			var r := 1.0
			var g := 1.0
			var b := 1.0
			var v := 1.0
			match kind:
				"asphalt":          # fine grit with the odd light stone
					v = 0.8 + _n(x, y, 4) * 0.2 + (0.12 if rng.randf() < 0.012 else 0.0) - (0.1 if rng.randf() < 0.01 else 0.0)
				"pavement":         # square slabs with grout
					v = 0.93 + tile_shade[((x >> 6) + (y >> 6) * 4) & 63] + _n(x, y, 2) * 0.06
					if (x & 63) < 2 or (y & 63) < 2:
						v = 0.7
				"earth":            # dry Manchego ground: big soft blotches and pebbles
					v = 0.84 + _n(x, y) * 0.2 - (0.12 if rng.randf() < 0.006 else 0.0)
				"tierra":           # the bare earth of the town (the user, 21 Nov 2026): grit, soft blotches redder where darker, pebbles
					var blot := _n(x, y)
					v = 0.83 + blot * 0.17 + _n(x, y, 4) * 0.07 + rng.randf_range(-0.05, 0.05)
					r = 1.0 + (0.5 - blot) * 0.06
					b = 1.0 - (0.5 - blot) * 0.14
					var pk := (hash(Vector2i(x >> 1, y >> 1)) & 1023)      # (pebbles of two by two: seamless, 256 is even)
					if pk < 4:
						v += 0.2 if (x & 1) == 0 and (y & 1) == 0 else 0.14
					elif pk < 9:
						v -= 0.2 if (y & 1) == 1 else 0.12
				"grass":
					v = 0.78 + _n(x, y, 2) * 0.24 + (0.1 if rng.randf() < 0.05 else 0.0) - (0.1 if rng.randf() < 0.05 else 0.0)
				"furrow":           # ploughed lines
					v = 0.9 + 0.1 * sin(y * TAU / 16.0) + _n(x, y, 2) * 0.08 - 0.04
				"rows":             # vines in rows on bare earth (a coloured texture: used untinted)
					var row := 0.5 + 0.5 * sin(y * TAU / 32.0)
					var leaf := clampf((row - 0.55) * 4.0 + (_n(x, y, 4) - 0.5) * 1.2, 0.0, 1.0)
					r = lerpf(0.80, 0.42, leaf) + _n(x, y) * 0.06
					g = lerpf(0.70, 0.60, leaf) + _n(x, y) * 0.06
					b = lerpf(0.47, 0.27, leaf)
				"tiles":            # curved clay roof tiles: rounded columns, staggered ends
					var colx := x & 31
					v = 0.66 + 0.34 * sin(PI * colx / 32.0) + _n(x, y, 2) * 0.08 - 0.04
					if ((y + (24 if ((x >> 5) & 1) == 1 else 0)) % 48) < 3:
						v *= 0.62
				"brick":            # hand-made wall brick: reds and tans mixed, pale mortar (coloured: used untinted)
					var brow := y / 20
					var bx := x + (32 if brow % 2 == 1 else 0)
					var shade := tile_shade[((bx >> 6) * 7 + brow * 3) & 63]
					var warm := 0.5 + shade * 7.0
					r = lerpf(0.69, 0.80, warm) + _n(x, y, 3) * 0.08
					g = lerpf(0.40, 0.60, warm) + _n(x, y, 3) * 0.06
					b = lerpf(0.28, 0.42, warm)
					if (y % 20) < 3 or (bx & 63) < 3:
						r = 0.86; g = 0.82; b = 0.74
				"brickpave":        # red paving bricks laid in bond
					var prow := y >> 4
					var px2 := x + (16 if prow % 2 == 1 else 0)
					var pshade := tile_shade[((px2 >> 5) * 5 + prow * 11) & 63]
					r = 0.74 + pshade * 1.6 + _n(x, y, 2) * 0.06
					g = 0.40 + pshade * 1.2 + _n(x, y, 2) * 0.04
					b = 0.31 + pshade
					if (y & 15) < 1 or (px2 & 31) < 1:
						r *= 0.72; g *= 0.72; b *= 0.72
				"damero_r", "damero_m":          # (Camuñas) pavement tiles laid as a chessboard, cream and red or cream and brown (coloured: used untinted)
					var dark := (((x >> 6) + (y >> 6)) & 1) == 1
					v = 0.97 + tile_shade[((x >> 6) * 3 + (y >> 6) * 7) & 63] * 0.7 + _n(x, y, 2) * 0.06
					r = 0.90; g = 0.85; b = 0.72
					if dark and kind == "damero_r":
						r = 0.71; g = 0.40; b = 0.34
					elif dark:
						r = 0.50; g = 0.37; b = 0.27
					if (x & 63) < 2 or (y & 63) < 2:
						r = 0.60; g = 0.57; b = 0.52
				"pintura":          # (Camuñas) white paint on a concrete roadway, worn: the grey shows through in blotches and specks
					var worn := clampf((_n(x, y) - 0.55) * 4.0, 0.0, 1.0) * 0.5 + _n(x, y, 4) * 0.25 + (0.5 if rng.randf() < 0.04 else 0.0)
					v = lerpf(0.98, 0.74, clampf(worn, 0.0, 1.0))
				"plaster":          # painted render: nearly even, the faintest of blotches (near-white: the material colours it)
					v = 0.93 + _n(x, y) * 0.09
				"leaf":             # clumps of foliage
					v = 0.72 + _n(x, y, 2) * 0.34 + (0.08 if rng.randf() < 0.06 else 0.0)
			var o := (y * 256 + x) * 3
			data[o] = int(clampf(r * v, 0.0, 1.0) * 255.0)
			data[o + 1] = int(clampf(g * v, 0.0, 1.0) * 255.0)
			data[o + 2] = int(clampf(b * v, 0.0, 1.0) * 255.0)
	return data

## a material that projects one of those textures in world space (so no UVs are needed anywhere)
## The colour of the bare earth (the user, 21 Nov 2026: the old pale sand "tiene poco y nada que ver con la realidad"):
## the orange-brown of the dirt in Catastro's photos of the Calle del Triunfo (hue about 32, as #cf9a5c in the sun).
const EARTH := 0xc4905c
## The ground's own material: the "tierra" texture at two sizes laid over each other (5 m and 61 m, with a third at 23 m)
## so that its repeat does not show over a whole empty lot, as a single 9 m one did. Matt, and seen from below too.
## Dry grass in patches over it (the user, 6 Dec 2026: «Más en todo el campo», the colour from afar; their bulk close
## by is hierba_cerca.gd): one more read at 37 m with the 61 m one; the global "hierba_suelo" (0 or 1) puts it off at
## Muy baja and on the Lite, set by hierba_cerca.gd when the setting changes.
func _earth_mat() -> ShaderMaterial:
	if not Engine.has_meta(&"hierba_suelo"):           # (added once a run; the engine's own list is for the editor only)
		var off: bool = Settings.lite or int(Settings.data.get("gente", 1)) == 0      # (right from the start even without hierba_cerca.gd)
		RenderingServer.global_shader_parameter_add(&"hierba_suelo", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0 if off else 1.0)
		Engine.set_meta(&"hierba_suelo", true)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color;
global uniform float hierba_suelo;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 a = texture(grit, wp.xz / 5.0).rgb;
	float big = texture(grit, wp.xz / 61.0 + vec2(0.31, 0.17)).r - 0.95;
	float mid = texture(grit, wp.xz / 23.0 + vec2(0.71, 0.53)).g - 0.95;
	vec3 warm = vec3(1.0 - big * 0.25, 1.0, 1.0 + big * 0.5);        // the darker patches redder, the paler yellower
	vec3 col = tint.rgb * a * warm * (1.0 + big * 1.5) * (1.0 + mid * 0.6);
	if (hierba_suelo > 0.0) {
		float g = texture(grit, wp.xz / 37.0 + vec2(0.13, 0.89)).b - 0.95 + big * 0.5;
		float seca = smoothstep(-0.21, -0.11, g) * hierba_suelo;      // dry grass in patches, thinner at their edges
		vec3 straw = vec3(0.40, 0.36, 0.15) * a * (1.0 + mid * 0.6);    // (linear: a straw olive, about #aaa06a)
		col = mix(col, straw, seca * clamp(0.6 + (a.g - 0.85) * 3.0, 0.35, 0.9));
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("grit", _tex("tierra"))
	m.set_shader_parameter("tint", Parts.col(EARTH))
	return m

func _tmat(hex: int, kind: String, metres: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(hex)
	m.albedo_texture = _tex(kind)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / metres
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 1.0
	AspectoS.dress(m, hex, kind, metres)
	return m

# ---------------- flat stuff ----------------
## A sheet of flat geometry. Without colours it is something on the ground (a street, a field, paint on the road) and is
## laid on the relief, `y` above it; with colours it is roofs, which already know how high they are.
## how light or dark a roof was painted, without its colour (for roofs that wear the photographed tiles)
func _roof_shade(c: Color) -> Color:
	var v := clampf(c.get_luminance() / 0.42, 0.82, 1.12)
	return Color(v, v, v)

func _flat(verts: PackedVector3Array, idx: PackedInt32Array, hex: int, y: float, colors = null, tex := "", metres := 2.0, photo: StandardMaterial3D = null) -> void:
	if idx.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	# A local overlay like the bed of Arroyuelo Medio is not part of
	# the road ribbons. Register its clipped footprint, not its bounds.
	var over_asphalt := tex == "asphalt" and y > 0.001 and y <= 0.15
	if colors == null:
		var laid := _laid_sheet(verts, idx, y)
		if laid[0].is_empty():
			return
		arr[Mesh.ARRAY_VERTEX] = laid[0]
		arr[Mesh.ARRAY_NORMAL] = laid[1]
		y = 0.0
	else:
		var normals := PackedVector3Array()
		normals.resize(verts.size())
		normals.fill(Vector3.UP)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_NORMAL] = normals
		arr[Mesh.ARRAY_INDEX] = idx
		arr[Mesh.ARRAY_COLOR] = colors
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := photo if photo != null else (_tmat(hex, tex, metres) if tex != "" else StandardMaterial3D.new())
	mat.albedo_color = Parts.col(hex)
	mat.vertex_color_use_as_albedo = colors != null
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = AspectoS.paving(mat) if tex == "pavement" and hex == 0xdcd5c8 and photo == null else mat
	mi.position.y = y
	if colors == null:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if over_asphalt:
		MapData.slabs_add(m, mi.transform)

# Cutting every street and field to the ground takes a few seconds, and the answer only changes when the map does: so
# it is kept from one run to the next in user://ground.cache, under the fingerprint of the map it was made for.
const CACHE := "user://ground.cache"
const Envio = preload("res://scripts/envio.gd")      # (the package may bring it made: envio.gd)
var _sheets: Array = []          # [how many indices went in, how many vertices, lift, vertices out, normals out] per sheet, in order
var _sheet_i := 0
var _sheets_new := false

func _cache_key() -> String:
	if MapData.town != "":      # (a town to travel to: its own count -- 2: Camuñas's setts and concrete have their sheets)
		return "3|%s2|" % MapData.town + FileAccess.get_md5(MapData.data_file("map.json"))
	return "4|" + FileAccess.get_md5(MapData.data_file("map.json")) + FileAccess.get_md5("res://data/asfalto_bordillos.json")

func _load_sheets() -> void:
	_sheets = []
	_sheet_i = 0
	_sheets_new = false
	if audit:            # (the self-test always measures the real thing)
		return
	_sheets = _read_sheets()
	if _sheets.is_empty() and Envio.fetch("ground.cache"):
		_sheets = _read_sheets()

func _read_sheets() -> Array:
	var path := Envio.user_path("ground.cache")
	if not FileAccess.file_exists(path):
		return []
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return []
	var kept = f.get_var()
	if kept is Dictionary and kept.get("key", "") == _cache_key():
		return kept.get("sheets", [])
	return []

func _save_sheets() -> void:
	if _sheets_new and not audit:
		var f := FileAccess.open_compressed(Envio.user_path("ground.cache"), FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
		if f != null:
			f.store_var({"key": _cache_key(), "sheets": _sheets})
	_sheets.clear()

func _laid_sheet(verts: PackedVector3Array, idx: PackedInt32Array, lift: float) -> Array:
	var k := _sheet_i
	_sheet_i += 1
	if k < _sheets.size() and not _sheets_new:
		var s: Array = _sheets[k]
		if s[0] == idx.size() and s[1] == verts.size() and is_equal_approx(s[2], lift):
			return [s[3], s[4]]
	if k < _sheets.size() and not _sheets_new and OS.get_cmdline_user_args().has("--timing"):
		var s0: Array = _sheets[k]
		print("ground: sheet %d of %d differs from the cache: indices %d/%d, vertices %d/%d, lift %f/%f" % [k, _sheets.size(), idx.size(), s0[0], verts.size(), s0[1], lift, s0[2]])
	var laid := _drape(verts, idx, lift)
	_sheets.resize(k)                            # (anything kept from here on belonged to another map)
	_sheets.append([idx.size(), verts.size(), lift, laid[0], laid[1]])
	_sheets_new = true
	return laid

## Lays triangles (their x and z; y is ignored) on the relief. Each is cut along the edges of the ground's own
## triangles, so every piece lies in one facet of it and sits exactly `lift` above: no street floating over a dip or
## sinking into a rise. Returns [vertices, normals], three to a triangle.
func _drape(verts: PackedVector3Array, idx: PackedInt32Array, lift: float) -> Array:
	var g: float = MapData.rg
	var x0: float = MapData.rx0
	var z0: float = MapData.rz0
	var last_i: int = MapData.rnx - 2
	var last_j: int = MapData.rnz - 2
	var ov := PackedVector3Array()
	var on := PackedVector3Array()
	var pts := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for t in range(0, idx.size(), 3):
		var a := Vector2(verts[idx[t]].x, verts[idx[t]].z)
		var b := Vector2(verts[idx[t + 1]].x, verts[idx[t + 1]].z)
		var c := Vector2(verts[idx[t + 2]].x, verts[idx[t + 2]].z)
		var turn := (b - a).cross(c - a)
		if absf(turn) < 0.00002:
			continue
		_a_in += absf(turn) * 0.5
		var i0 := clampi(floori((minf(a.x, minf(b.x, c.x)) - x0) / g), 0, last_i)
		var i1 := clampi(floori((maxf(a.x, maxf(b.x, c.x)) - x0) / g), 0, last_i)
		var j0 := clampi(floori((minf(a.y, minf(b.y, c.y)) - z0) / g), 0, last_j)
		var j1 := clampi(floori((maxf(a.y, maxf(b.y, c.y)) - z0) / g), 0, last_j)
		if i0 == i1 and j0 == j1:                  # all in one square: on one side of its diagonal?
			var ox := x0 + i0 * g
			var oz := z0 + j0 * g
			var sa := (a.x - ox) - (a.y - oz)
			var sb := (b.x - ox) - (b.y - oz)
			var sc := (c.x - ox) - (c.y - oz)
			if (sa >= -0.0005 and sb >= -0.0005 and sc >= -0.0005) or (sa <= 0.0005 and sb <= 0.0005 and sc <= 0.0005):
				_lay(ov, on, a, b, c, lift)
				continue
		var tri := PackedVector2Array([a, b, c])
		var s := signf(turn)
		pts[0] = a; pts[1] = b; pts[2] = c; pts[3] = a
		for j in range(j0, j1 + 1):
			var zl := z0 + j * g
			var zh := zl + g
			var lo := INF                           # the stretch of this row of squares the triangle reaches
			var hi := -INF
			for k in range(3):
				var p := pts[k]
				var q := pts[k + 1]
				if p.y >= zl and p.y <= zh:
					lo = minf(lo, p.x); hi = maxf(hi, p.x)
				if (p.y - zl) * (q.y - zl) < 0.0:
					var x := p.x + (q.x - p.x) * (zl - p.y) / (q.y - p.y)
					lo = minf(lo, x); hi = maxf(hi, x)
				if (p.y - zh) * (q.y - zh) < 0.0:
					var x2 := p.x + (q.x - p.x) * (zh - p.y) / (q.y - p.y)
					lo = minf(lo, x2); hi = maxf(hi, x2)
			if lo > hi:
				continue
			var ia := clampi(floori((lo - x0) / g), i0, i1)
			var ib := clampi(floori((hi - x0) / g), i0, i1)
			for i in range(ia, ib + 1):
				var c00 := Vector2(x0 + i * g, zl)
				var c10 := Vector2(c00.x + g, zl)
				var c11 := Vector2(c00.x + g, zh)
				var c01 := Vector2(c00.x, zh)
				var whole := true                   # is the square right inside the triangle? then it is just its two facets
				for corner in [c00, c10, c11, c01]:
					if (b - a).cross(corner - a) * s < 0.0 or (c - b).cross(corner - b) * s < 0.0 or (a - c).cross(corner - c) * s < 0.0:
						whole = false
						break
				if whole:
					_lay(ov, on, c00, c10, c11, lift)
					_lay(ov, on, c00, c11, c01, lift)
					continue
				for facet in [PackedVector2Array([c00, c10, c11]), PackedVector2Array([c00, c11, c01])]:
					for piece in Geometry2D.intersect_polygons(tri, facet):
						for k in range(1, piece.size() - 1):
							if absf((piece[k] - piece[0]).cross(piece[k + 1] - piece[0])) > 0.00002:
								_lay(ov, on, piece[0], piece[k], piece[k + 1], lift)
	if audit:
		audit_sheets.append([_a_in, _a_out, _a_off])
	_a_in = 0.0
	_a_out = 0.0
	_a_off = 0.0
	return [ov, on]

func _lay(ov: PackedVector3Array, on: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2, lift: float) -> void:
	var n := MapData.normal((a + b + c) / 3.0)
	ov.append(Vector3(a.x, MapData.height(a) + lift, a.y))
	ov.append(Vector3(b.x, MapData.height(b) + lift, b.y))
	ov.append(Vector3(c.x, MapData.height(c) + lift, c.y))
	on.append(n); on.append(n); on.append(n)
	if audit:                                    # is this piece really all in one facet of the ground? then its middle is on it too
		var k := ov.size()
		_a_out += absf((b - a).cross(c - a)) * 0.5
		_a_off = maxf(_a_off, absf((ov[k - 3].y + ov[k - 2].y + ov[k - 1].y) / 3.0 - lift - MapData.height((a + b + c) / 3.0)))

## a strip along every road of one kind. fit = true narrows it where real buildings stand closer than the nominal width.
func _ribbon(kind: int, extra: float, hex: int, y: float, fit := false, tex := "", metres := 2.0) -> void:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for r in MapData.roads:
		if r["k"] != kind:
			continue
		var p: PackedInt32Array = r["p"]
		var hws := PackedFloat32Array()
		for i in range(p.size()):
			var hw: float = (r["w"] + extra) / 2.0
			if fit:
				hw = minf(hw, maxf(1.8, float(MapData.clr[p[i]]) - 0.5))
			hws.append(hw)
		for i in range(p.size()):
			var a: Vector2 = MapData.nodes[p[i]]
			var b0 := v.size()
			v.append(Vector3(a.x, 0, a.y))
			for k in range(8):
				var ang := k * PI / 4.0
				v.append(Vector3(a.x + cos(ang) * hws[i], 0, a.y + sin(ang) * hws[i]))
				idx.append(b0); idx.append(b0 + 1 + k); idx.append(b0 + 1 + (k + 1) % 8)
			if i + 1 == p.size():
				break
			var b: Vector2 = MapData.nodes[p[i + 1]]
			var d := b - a
			if d.length() < 0.01:
				continue
			var n := Vector2(-d.y, d.x).normalized()
			var q := v.size()
			v.append(Vector3(a.x + n.x * hws[i], 0, a.y + n.y * hws[i])); v.append(Vector3(a.x - n.x * hws[i], 0, a.y - n.y * hws[i]))
			v.append(Vector3(b.x - n.x * hws[i + 1], 0, b.y - n.y * hws[i + 1])); v.append(Vector3(b.x + n.x * hws[i + 1], 0, b.y + n.y * hws[i + 1]))
			for o in [0, 1, 2, 0, 2, 3]:
				idx.append(q + o)
	_flat(v, idx, hex, y, null, tex, metres)

## The map paints a flat pavement 1.6 m wide along every street; where a real one, with its kerb, begins a little further
## back, there were two, and the line of the first was nobody's kerb (the user, 25 Dec 2026: «la línea de la acera no
## corresponde con la verdadera acera»). There the asphalt goes on up to the kerb. Measured from the finished town: rows of
## [the road's edge x, z, the kerb x, z] in data/asfalto_bordillos.json (`run_tests.py "calzada perfiles"` writes the floors).
func _to_the_kerbs() -> void:
	var path := MapData.data_file("asfalto_bordillos.json")
	if not FileAccess.file_exists(path):
		return
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for strip in JSON.parse_string(FileAccess.get_file_as_string(path)):
		for i in range(strip.size()):
			var q: Array = strip[i]
			var n := v.size()
			v.append(Vector3(q[0], 0, q[1]))
			v.append(Vector3(q[2], 0, q[3]))
			if i > 0:                    # (each triangle turning the way the streets' do: the other way it is seen from behind, dark)
				for t in [[n - 2, n - 1, n], [n, n - 1, n + 1]]:
					var a: Vector3 = v[t[0]]
					if (v[t[1]].x - a.x) * (v[t[2]].z - a.z) - (v[t[1]].z - a.z) * (v[t[2]].x - a.x) < 0.0:
						t.reverse()
					idx.append_array(t)
	_flat(v, idx, 0x77727a, 0.002, null, "asphalt", 3.0)

func _ground() -> void:
	for job in _ground_list():
		(job[1] as Callable).call()

## what laying the ground is, in order: [what it is, the call]
func _ground_list() -> Array:
	var jobs: Array = [["terrain", _terrain], ["cache", _load_sheets]]
	for k in range(6):
		jobs.append(["fields %d" % k, _ground_areas.bind(k)])
	jobs.append_array([["dirt tracks", _ribbon.bind(1, 0.0, 0xcaa170, ROAD_Y + 0.09, false, "tierra", 4.0)],      # (trodden: paler and greyer than the lots beside them)
		["pavements", _ribbon.bind(0, 3.2, 0xdcd5c8, ROAD_Y + 0.12, false, "pavement", 2.0)],              # (run under the buildings where streets are tight)
		["footpaths", _ribbon.bind(2, 0.0, 0xe8dcc0, ROAD_Y + 0.15, false, "pavement", 2.4)],             # footpaths / plazas
		["asphalt", _ribbon.bind(0, 0.0, 0x77727a, ROAD_Y + 0.18, true, "asphalt", 3.0)],                # fitted between the real facades
		["asphalt to the kerbs", _to_the_kerbs], ["lane marks", _lane_marks], ["zebras", _zebras]])
	if MapData.town != "":
		jobs.append(["setts", _cam_setts])
	jobs.append(["cache saved", _save_sheets])
	return jobs

## the fields of one kind (grass, park, vineyard, earth, furrows, water), in one sheet. The vineyards campo.json knows
## (tools/campo/rejillas.py) are drawn apart, each with its rows along its own planting grid (_vine_rows); the ones the
## aerial photo shows are olive trees or bare ground go with the earth (kind 3).
func _ground_areas(k: int) -> void:
	var area_col := [0x9ccf6e, 0x74b98c, 0xb3bd62, 0xc99c66, 0xc39266, 0x6fc3e0]      # (bare and ploughed fields in the earth's browns since 21 Nov 2026)
	if true:
		var v := PackedVector3Array()
		var idx := PackedInt32Array()
		var plots := _vine_plots()
		var rows := []                                 # [outline, plot] of each vineyard laid along its own grid
		var i2 := -1
		for a in MapData.areas:
			var ak := int(a["k"])
			var e = null
			if ak == 2:
				i2 += 1
				e = plots[i2]
			if ak != k and not (k == 3 and e != null and str(e.get("planta", "cepa")) != "cepa"):
				continue
			var pts := PackedVector2Array()
			var ap: Array = a["p"]
			for i in range(0, ap.size(), 2):
				pts.append(Vector2(ap[i], ap[i + 1]))
			if k == 2 and e != null:
				if str(e.get("planta", "cepa")) == "cepa":
					rows.append([pts, e])
				continue
			var tri := Geometry2D.triangulate_polygon(pts)
			var base := v.size()
			for q in pts:
				v.append(Vector3(q.x, 0, q.y))
			for t in tri:
				idx.append(base + t)
		var area_tex: String = ["grass", "grass", "rows", "tierra", "furrow", ""][k]
		var tint: int = 0xffffff if k == 2 else area_col[k]            # the vineyard texture brings its own colours
		_flat(v, idx, tint, ROAD_Y + (0.06 if (k < 2 or k == 5) else 0.03), null, area_tex, [3.0, 3.0, 21.0, 8.0, 5.0, 2.0][k])      # (vineyards campo.json has not got: one green row every 2.625 m)
		if not rows.is_empty():
			_vine_rows(rows, ROAD_Y + 0.03)

## campo.json's plot for each vineyard (k 2) of the map, in the map's order; null where it has none or it does not fit
var _k2_plots = null
func _vine_plots() -> Array:
	if _k2_plots != null:
		return _k2_plots
	_k2_plots = []
	var by_i := {}
	var f := FileAccess.open(MapData.data_file("campo.json"), FileAccess.READ)
	if f != null:
		for e in (JSON.parse_string(f.get_as_text()) as Dictionary).get("parcelas", []):
			if int(e["k"]) == 2:
				by_i[int(e["i"])] = e
	var i := -1
	for a in MapData.areas:
		if int(a["k"]) != 2:
			continue
		i += 1
		var e = by_i.get(i)
		if e != null:
			var pts := PackedVector2Array()
			var ap: Array = a["p"]
			for j in range(0, ap.size(), 2):
				pts.append(Vector2(ap[j], ap[j + 1]))
			if not Geometry2D.is_point_in_polygon(Vector2(e["c"][0], e["c"][1]), pts):
				e = null
		_k2_plots.append(e)
	return _k2_plots

## The vineyards' rows along each plot's own planting grid (the user, 6 Dec 2026: «Los olivares y las viñas tienen las
## plantaciones en cuadrículas ... entre un terreno y otro solo cambia la inclinación de esta cuadrícula»): each plot
## laid on the relief as any other field, the "rows" texture turned and stretched so that its green rows run along b2
## through o + i·b1, under campo.gd's stocks. All of them in one sheet: the turn is in each vertex's uv.
func _vine_rows(plots: Array, lift: float) -> void:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	for pe in plots:
		var pts: PackedVector2Array = pe[0]
		var e: Dictionary = pe[1]
		var tri := Geometry2D.triangulate_polygon(pts)
		if tri.is_empty():
			continue
		var v := PackedVector3Array()
		for q in pts:
			v.append(Vector3(q.x, 0, q.y))
		var laid := _laid_sheet(v, tri, lift)
		if (laid[0] as PackedVector3Array).is_empty():
			continue
		var o := Vector2(e["o"][0], e["o"][1])
		var b1 := Vector2(e["b1"][0], e["b1"][1])
		var b2 := Vector2(e["b2"][0], e["b2"][1])
		for p in (laid[0] as PackedVector3Array):
			var r := Vector2(p.x, p.z) - o
			# (the texture: 8 green rows a tile across its v, each at its darkest a quarter of the way through)
			U.append(Vector2(r.dot(b2) / b2.length_squared() / 8.0, (r.dot(b1) / b1.length_squared() + 0.25) / 8.0))
		V.append_array(laid[0])
		N.append_array(laid[1])
	if V.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _tex("rows")
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

## The ground itself: the relief as one sheet of earth, and the same triangles as the thing everybody stands on.
func _terrain() -> void:
	var nx: int = MapData.rnx
	var nz: int = MapData.rnz
	var g: float = MapData.rg
	var rh: PackedFloat32Array = MapData.rh
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	verts.resize(nx * nz)
	norms.resize(nx * nz)
	for j in range(nz):
		for i in range(nx):
			var o := j * nx + i
			verts[o] = Vector3(MapData.rx0 + i * g, rh[o], MapData.rz0 + j * g)
			norms[o] = Vector3(rh[o - 1 if i > 0 else o] - rh[o + 1 if i < nx - 1 else o], 2.0 * g, rh[o - nx if j > 0 else o] - rh[o + nx if j < nz - 1 else o]).normalized()
	var idx := PackedInt32Array()
	var faces := PackedVector3Array()
	idx.resize((nx - 1) * (nz - 1) * 6)
	faces.resize((nx - 1) * (nz - 1) * 6)
	var q := 0
	for j in range(nz - 1):
		for i in range(nx - 1):
			var a := j * nx + i
			var c := a + nx + 1
			idx[q] = a; idx[q + 1] = a + 1; idx[q + 2] = c; idx[q + 3] = a; idx[q + 4] = c; idx[q + 5] = a + nx
			faces[q] = verts[a]; faces[q + 1] = verts[a + 1]; faces[q + 2] = verts[c]; faces[q + 3] = verts[a]; faces[q + 4] = verts[c]; faces[q + 5] = verts[a + nx]
			q += 6
	preload("res://scripts/variante_cauce.gd").carve(verts,norms,idx,faces)      # (first: it takes triangles out)
	preload("res://scripts/portal_parto.gd").lower_drive(verts,norms,idx,faces)
	# beyond the map the land just carries on level to the horizon
	var far := 9000.0
	var rim: Array = []                 # [grid vertex, direction outwards] round the edge, in order
	for i in range(nx):
		rim.append([i, Vector3(0, 0, -1)])
	for j in range(nz):
		rim.append([j * nx + nx - 1, Vector3(1, 0, 0)])
	for i in range(nx - 1, -1, -1):
		rim.append([(nz - 1) * nx + i, Vector3(0, 0, 1)])
	for j in range(nz - 1, -1, -1):
		rim.append([j * nx, Vector3(-1, 0, 0)])
	for k in range(rim.size()):
		var e0: Array = rim[k]
		var e1: Array = rim[(k + 1) % rim.size()]
		var p0: Vector3 = verts[e0[0]]
		var p1: Vector3 = verts[e1[0]]
		var d0: Vector3 = e0[1]
		var d1: Vector3 = e1[1]
		var base := verts.size()
		if e0[0] == e1[0]:                       # a corner of the map
			verts.append(p0); verts.append(p0 + d1 * far); verts.append(p0 + (d0 + d1) * far); verts.append(p0 + d0 * far)
		else:
			verts.append(p0); verts.append(p1); verts.append(p1 + d0 * far); verts.append(p0 + d0 * far)
		for n in range(4):
			norms.append(Vector3.UP)
		for o in [0, 1, 2, 0, 2, 3]:
			idx.append(base + o)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _earth_mat()
	mi.position.y = ROAD_Y
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var ground := ConcavePolygonShape3D.new()
	ground.backface_collision = true
	ground.set_faces(faces)
	_shape(ground, Vector3.ZERO)

const ReinaSofiaS := preload("res://scripts/reina_sofia.gd")
var pasos   # the final paint layout, also used to keep parking bays clear

## a broken white line down the middle of the streets wide enough for two lanes
func _lane_marks() -> void:
	if MapData.town == "":
		pasos = preload("res://scripts/pasos_cebra.gd").new()
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for s in MapData.segs:
		var h: String = s.road["h"]
		if MapData.town=="" and s.na==296 and s.nb==297:
			continue # STOP and turning arrows take the place of the centre dashes.
		if s.road["k"] != 0 or h.begins_with("motorway") or h == "service" or MapData.fitted_hw(s) < 3.3:
			continue
		if MapData.town != "" and int(s.road.get("paved", 0)) != 0:      # (Camuñas: no line down a street paved in setts or of concrete)
			continue
		var d: Vector2 = s.b - s.a
		var length := d.length()
		if length < 9.0:
			continue
		var u := d / length
		var n := Vector2(-u.y, u.x) * 0.07
		var at := 7.0 if MapData.degree(s.na) >= 3 else 1.5          # leave the crossings clear
		var stop := length - (7.0 if MapData.degree(s.nb) >= 3 else 1.5)
		while at + 2.0 <= stop:
			var a: Vector2 = s.a + u * at
			var b: Vector2 = a + u * 2.0
			if MapData.town == "" and StreetFaces.Entradas.AccesoSur.sin_rayas((a + b) * 0.5):      # (it paints its own: acceso_sur.gd)
				at += 5.0
				continue
			if MapData.town == "" and ReinaSofiaS.sin_raya((a + b) * 0.5):      # (one-way, with bays along both kerbs: reina_sofia.gd)
				at += 5.0
				continue
			if pasos != null and pasos.blocks_dash(a, b):
				at += 5.0
				continue
			var q := v.size()
			for w in [a + n, a - n, b - n, b + n]:
				v.append(Vector3(w.x, 0, w.y))
			for o in [0, 1, 2, 0, 2, 3]:
				idx.append(q + o)
			at += 5.0
	_flat(v, idx, 0xf4f1e8, ROAD_Y + 0.2)

## zebra crossings across the mouth of every street that meets a junction
func _zebras() -> void:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	if pasos != null:
		pasos.paint(v, idx)
		_flat(v, idx, 0xf4f1e8, ROAD_Y + 0.2)
		return
	# Camuñas keeps its own rules for the streets with coloured paving.
	for s in MapData.segs:
		var h: String = s.road["h"]
		if s.road["k"] != 0 or h.begins_with("motorway") or h == "service":
			continue
		var d: Vector2 = s.b - s.a
		var length := d.length()
		var hw := MapData.fitted_hw(s)
		if length < 14.0 or hw < 2.4 or (MapData.town != "" and int(s.road.get("paved", 0)) == 4):      # (Camuñas: none on the street painted down its middle)
			continue
		var u := d / length
		var n := Vector2(-u.y, u.x)
		for end in [[s.na, s.a, 1.0], [s.nb, s.b, -1.0]]:
			if MapData.degree(end[0]) < 3:
				continue
			var c: Vector2 = end[1] + u * end[2] * 4.6
			var x := -hw + 0.35
			while x + 0.5 <= hw - 0.3:
				var m: Vector2 = c + n * (x + 0.25)
				var q := v.size()
				for corner in [[-1.3, -0.25], [1.3, -0.25], [1.3, 0.25], [-1.3, 0.25]]:
					var w: Vector2 = m + u * corner[0] + n * corner[1]
					v.append(Vector3(w.x, 0, w.y))
				for o in [0, 1, 2, 0, 2, 3]:
					idx.append(q + o)
				x += 1.0
	_flat(v, idx, 0xf4f1e8, ROAD_Y + 0.2)

# ---------------- buildings ----------------
## facade drawing works on a 256 grid but paints at 512, so the fine helper _px can add detail in between
func _rect(img: Image, x: int, y: int, w: int, h: int, hex: int) -> void:
	img.fill_rect(Rect2i(x * 2, y * 2, w * 2, h * 2), Parts.col(hex))

func _px(img: Image, x: int, y: int, w: int, h: int, hex: int) -> void:
	img.fill_rect(Rect2i(x, y, w, h), Parts.col(hex))

func _window(img: Image, x: int, y: int, w: int, h: int, frame: int, grille: bool, shutters := -1) -> void:
	_px(img, x * 2 - 10, y * 2 - 12, w * 2 + 20, 5, 0xd9d2c2)            # lintel
	_rect(img, x - 5, y + h + 3, w + 10, 3, 0xe4ddcd)                     # stone sill...
	_px(img, x * 2 - 10, (y + h + 6) * 2, w * 2 + 20, 3, 0xb9b0a0)        # ...and its shadow
	_rect(img, x - 3, y - 3, w + 6, h + 6, frame)
	_rect(img, x, y, w, h, 0x2f4a6b)
	if _glass_img != null:
		_glass_img.fill_rect(Rect2i(x * 2, y * 2 + 10, w * 2, h * 2 - 10), Color.WHITE)
		_glass_img.fill_rect(Rect2i((x + w / 2 - 1) * 2, y * 2, 6, h * 2), Color.BLACK)             # (the glazing bars stay dark)
		_glass_img.fill_rect(Rect2i(x * 2, (y + h / 2) * 2, w * 2, 3), Color.BLACK)
	_rect(img, x, y, w, 5, 0xe9e2d2)                                      # net curtain pelmet
	_px(img, x * 2 + 4, y * 2 + 14, w - 8, h * 2 / 3, 0x46688f)           # sky in the glass
	_px(img, x * 2 + 8, y * 2 + 18, 5, h * 2 / 3 - 10, 0x6f8fb3)
	_px(img, x * 2 + w + 6, y * 2 + h, w - 12, h - 6, 0x3a587c)
	_rect(img, x + w / 2 - 1, y, 3, h, frame)
	_px(img, x * 2, (y + h / 2) * 2, w * 2, 3, frame)                     # glazing bar
	if shutters >= 0:
		_rect(img, x - 14, y - 3, 11, h + 6, shutters)
		_rect(img, x + w + 3, y - 3, 11, h + 6, shutters)
	if grille:
		for i in range(0, w + 4, 9):
			_rect(img, x - 2 + i, y + h / 2, 2, h / 2 + 3, 0x2b2b2b)
		_rect(img, x - 3, y + h / 2, w + 6, 2, 0x2b2b2b)

## a window of a block of flats: aluminium frame, the blind part of the way down, bars if it is on the street
func _blind(img: Image, x: int, y: int, w: int, h: int, bars: bool) -> void:
	_rect(img, x - 3, y - 3, w + 6, h + 6, 0x8c4230)                      # the reveal, in shadow
	_rect(img, x - 2, y + h, w + 4, 3, 0xd9d2c2)                          # the sill
	_rect(img, x, y, w, h, 0xf1eee6)
	var drop := h * (0.45 + 0.35 * fposmod(x * 0.37 + y * 0.11, 1.0))
	_rect(img, x + 2, y + int(drop), w - 4, h - int(drop) - 2, 0x2f4a6b)
	if _glass_img != null:
		_glass_img.fill_rect(Rect2i((x + 2) * 2, (y + int(drop)) * 2, (w - 4) * 2, (h - int(drop) - 2) * 2), Color.WHITE)
	_rect(img, x + w / 2 - 1, y + int(drop), 2, h - int(drop) - 2, 0xf1eee6)
	for i in range(3, int(drop), 4):
		_px(img, x * 2, (y + i) * 2, w * 2, 1, 0xcfcbc0)
	if bars:
		for i in range(0, w + 6, 6):
			_rect(img, x - 3 + i, y - 4, 1, h + 9, 0x93a5c6)
		for i in [-4, h / 2, h + 4]:
			_rect(img, x - 4, y + i, w + 8, 1, 0x93a5c6)

func _balcony(img: Image, x: int, y: int, w: int) -> void:
	_rect(img, x, y, w, 3, 0x2b2b2b)
	for i in range(0, w, 8):
		_rect(img, x + i, y, 2, 22, 0x2b2b2b)
	_rect(img, x - 3, y + 22, w + 6, 5, 0x555555)
	for i in range(14, w - 10, 44):              # geraniums, as is only proper
		_px(img, (x + i) * 2, (y + 13) * 2, 22, 16, 0xb5562f)
		_px(img, (x + i) * 2 - 6, (y + 6) * 2, 34, 16, 0x4f8f45)
		_px(img, (x + i) * 2 + 2, (y + 5) * 2, 8, 8, 0xd8342c)
		_px(img, (x + i) * 2 + 16, (y + 8) * 2, 8, 8, 0xe85a4f)

## Facade textures: top half (y 0..127) is an upper floor, bottom half the ground floor.
## Walls stay white so each building's tint colours them; x < 24 is left blank for very short walls.
## a see-through layer of blotchy plaster, damp near the ground, laid over every facade
func _plaster() -> Image:
	if _plaster_img != null:
		return _plaster_img
	_tex("earth")                              # makes sure the shared noise exists
	var data := _paint_plaster() if _paint_cache == null else _paint_cache.pixels(PaintedPC.OVERLAY, _paint_plaster)
	_plaster_img = Image.create_from_data(512, 512, false, Image.FORMAT_RGBA8, data)
	return _plaster_img

func _paint_plaster() -> PackedByteArray:
	var data := PackedByteArray()
	data.resize(512 * 512 * 4)
	for y in range(512):
		var damp := clampf((y - 470) / 42.0, 0.0, 1.0)
		for x in range(512):
			var o := (y * 512 + x) * 4
			var blot := _n(x >> 1, y >> 1)
			data[o] = 92; data[o + 1] = 74; data[o + 2] = 52
			data[o + 3] = int(clampf((blot - 0.45) * 70.0 + damp * 46.0 + (_n(x, y, 3) - 0.5) * 16.0, 0.0, 90.0))
	return data

func _facade(kind: int) -> ImageTexture:
	var img := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_glass_img = Image.create(512, 512, false, Image.FORMAT_L8)
	_glass_img.fill(Color.BLACK)
	_px(img, 0, 0, 512, 6, 0xe6dfd0)          # shadow line under the eaves / floor band
	_px(img, 0, 250, 512, 8, 0xe9e2d4)        # string course between the floors
	match kind:
		0:  # añil skirting, door + barred window
			_window(img, 60, 34, 46, 64, 0x7a5230, false); _window(img, 160, 34, 46, 64, 0x7a5230, false)
			_rect(img, 0, 234, 256, 22, 0x4667b5)
			_rect(img, 50, 166, 50, 90, 0x6b4424); _rect(img, 74, 166, 3, 90, 0x4d2f16); _rect(img, 66, 214, 5, 5, 0xe8c04a)
			_window(img, 156, 166, 50, 56, 0x7a5230, true)
		1:  # ochre skirting, garage door
			_window(img, 110, 38, 60, 56, 0x4d3a2a, false)
			_rect(img, 0, 238, 256, 18, 0xc99a4a)
			_rect(img, 34, 158, 110, 98, 0x5d6b52)
			for i in range(5):
				_rect(img, 34, 158 + i * 20, 110, 2, 0x45503d)
			_window(img, 182, 172, 36, 44, 0x4d3a2a, false)
		2:  # balconies above, añil skirting
			_window(img, 52, 24, 48, 76, 0x7a5230, false); _window(img, 158, 24, 48, 76, 0x7a5230, false)
			_balcony(img, 36, 78, 184)
			_rect(img, 0, 236, 256, 20, 0x4667b5)
			_rect(img, 52, 164, 50, 92, 0x6b4424); _rect(img, 76, 164, 3, 92, 0x4d2f16)
			_window(img, 158, 168, 48, 54, 0x7a5230, true)
		3:  # green shutters, stone skirting
			_window(img, 62, 34, 40, 62, 0x3f5d3a, false, 0x4d7a46); _window(img, 164, 34, 40, 62, 0x3f5d3a, false, 0x4d7a46)
			_rect(img, 0, 232, 256, 24, 0x9a938a)
			_rect(img, 54, 162, 50, 94, 0x3f5d3a); _rect(img, 78, 162, 3, 94, 0x2c422a)
			_window(img, 164, 168, 40, 54, 0x3f5d3a, false, 0x4d7a46)
		4:  # warehouse: corrugated sheet, big gate
			for i in range(0, 256, 16):
				_rect(img, i, 0, 3, 256, 0xc4c8cc)
			_rect(img, 0, 242, 256, 14, 0x8a8f94)
			_rect(img, 76, 150, 104, 106, 0x6f7f8c)
			for i in range(4):
				_rect(img, 76, 150 + i * 26, 104, 3, 0x56636e)
		6:  # a block of flats in bare red brick: white roller blinds, bars on the ground floor, a grey foot
			img.fill(Parts.col(0xb65a3e))
			for row in range(0, 256, 4):
				_px(img, 0, row * 2, 512, 1, 0x9a4a32)
				for col in range(0, 256, 12):
					_px(img, (col + (6 if (row / 4) % 2 == 1 else 0)) * 2, row * 2, 1, 8, 0x9a4a32)
			for band in [0, 122]:                    # a course of bricks on end where each floor begins
				_rect(img, 0, band, 256, 6, 0xa65038)
				for col in range(0, 256, 4):
					_px(img, col * 2, band * 2, 1, 12, 0x8c4230)
			for wx in [58, 160]:
				_blind(img, wx, 34, 44, 58, false)
				_blind(img, wx, 160, 44, 52, true)
			_rect(img, 0, 232, 256, 24, 0x6f6b66)
		5:  # landmark: stone blocks, arched door, tall windows
			for row in range(8):
				_rect(img, 0, row * 32, 256, 2, 0xcbb991)
				for c in range(5):
					_rect(img, c * 64 + (32 if row % 2 == 1 else 0), row * 32, 2, 32, 0xcbb991)
			_window(img, 64, 22, 30, 84, 0x8a7a5a, false); _window(img, 162, 22, 30, 84, 0x8a7a5a, false)
			_rect(img, 100, 172, 56, 84, 0x5a3a22); _rect(img, 108, 160, 40, 14, 0x5a3a22)
	if kind != 6:                              # (brick is not rendered)
		img.blend_rect(_plaster(), Rect2i(0, 0, 512, 512), Vector2i.ZERO)
	_glass_tex[kind] = ImageTexture.create_from_image(_glass_img)
	_glass_img = null
	return ImageTexture.create_from_image(img)

const ROOF_SHADER := "
shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float repeat = 1.5;
varying vec2 metres;
void vertex() {
	// tile the roof by its real size: about 1.5 m of texture per repeat, whatever the building
	metres = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz) * 0.6) / repeat;
}
void fragment() {
	ALBEDO = texture(tex, UV * metres).rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
}
"

func _roof_mesh() -> ArrayMesh:      # gable roof, ridge along x, base at y=0, 1 high; UVs run along the ridge and down the slope
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var A := Vector3(-.5, 0, -.5); var B := Vector3(.5, 0, -.5); var C := Vector3(.5, 0, .5); var D := Vector3(-.5, 0, .5)
	var E := Vector3(-.5, 1, 0); var F := Vector3(.5, 1, 0)
	var uv := {A: Vector2(0, 1), B: Vector2(1, 1), C: Vector2(1, 1), D: Vector2(0, 1), E: Vector2(0, 0), F: Vector2(1, 0)}
	for t in [[A, E, F, Vector3(0, 0.45, -1)], [A, F, B, Vector3(0, 0.45, -1)], [D, C, F, Vector3(0, 0.45, 1)], [D, F, E, Vector3(0, 0.45, 1)],
			[A, D, E, Vector3(-1, 0, 0)], [B, F, C, Vector3(1, 0, 0)]]:
		var a: Vector3 = t[0]; var b: Vector3 = t[1]; var c: Vector3 = t[2]
		var n: Vector3 = (t[3] as Vector3).normalized()
		if (b - a).cross(c - a).dot(n) > 0.0:     # Godot wants clockwise front faces
			var tmp := b; b = c; c = tmp
		for q in [a, b, c]:
			st.set_normal(n)
			st.set_uv(uv[q] if absf(n.x) < 0.5 else Vector2(0.02, 0.02))      # gable ends stay plain
			st.add_vertex(q)
	return st.commit()

var _t_buildings := 0
var _blocks_ready := false
func _buildings() -> bool:
	if not _blocks_ready:
		_build_blocks()
		if Time.get_ticks_msec() - _t_buildings >= HOUSES_SLICE_MS:
			# Opening the houses may also have to install their cache on first launch.
			_blocks_ready = true
			return true
	_blocks_ready = false
	_plan_houses()
	return false

const StreetFaces := preload("res://scripts/frentes_urbanos.gd")
var street_faces := {}
var street_plots := []

func _build_blocks() -> void:
	street_faces.clear()
	var roof_walls := StreetFaces.roof_walls()
	var revised_roofs := {}
	StreetFaces.prepare_retrofits(roof_walls,revised_roofs)
	_t_buildings = Time.get_ticks_msec()
	var tints := [0xfffaf0, 0xfffaf0, 0xfff3dc, 0xf7ead0, 0xffe9d6, 0xfdf0c8, 0xeaf2f5, 0xf9e0c0, 0xf3f3ee]
	var roof_cols := [0xc9603a, 0xb9552f, 0xd4744a, 0xa84e2e, 0xbe6a45, 0x9aa3a8]
	var tint_c := tints.map(func(h): return Parts.col(h))
	var roof_c := roof_cols.map(func(h): return Parts.col(h))
	var shader := Shader.new()
	shader.code = FACADE_SHADER

	# --- walls: one quad per visible facade stretch, one mesh per facade style ---
	for style in range(MapData.walls.size()):
		var w: Array = MapData.walls[style]
		var count := w.size() / 7
		if count == 0:
			continue
		var verts := PackedVector3Array(); verts.resize(count * 4)
		var norms := PackedVector3Array(); norms.resize(count * 4)
		var uvs := PackedVector2Array(); uvs.resize(count * 4)
		var uv2 := PackedVector2Array(); uv2.resize(count * 4)
		var cols := PackedColorArray(); cols.resize(count * 4)
		var idx := PackedInt32Array(); idx.resize(count * 6)
		var tint_fixed = Parts.col(0xd6d9dc) if style == 4 else (Parts.col(0xecd9ae) if style == 5 else (Color.WHITE if style >= 6 else null))
		# styles from 7 on are houses drawn after the real ones: each has a front of its own, as wide as its house
		var look: String = MapData.looks[style - 7] if style >= 7 and style - 7 < MapData.looks.size() else ""
		var per := Fachadas.metres(look) if look != "" else 7.0
		var wy: Array = MapData.wall_y[style] if style < MapData.wall_y.size() else []
		for i in range(count):
			var o := i * 7
			var x1: float = w[o]; var z1: float = w[o + 1]; var x2: float = w[o + 2]; var z2: float = w[o + 3]
			var h: float = w[o + 4]; var floors: float = w[o + 5]
			var dx := x2 - x1
			var dz := z2 - z1
			var length := sqrt(dx * dx + dz * dz)
			var n := Vector3(dz / length, 0, -dx / length)          # rings are baked counter-clockwise, so this points outwards
			var reps := maxf(1.0, roundf(length / per))
			var u1 := reps if length >= (3.0 if look == "" else minf(3.0, per * 0.8)) else 0.08       # short stubs just get blank wall
			var c: Color = tint_fixed if tint_fixed != null else tint_c[int(w[o + 6])]
			var b := i * 4
			# the building stands level at `base`; each end of the wall goes on down to the ground there, and a little into it
			var base: float = wy[i] if i < wy.size() else 0.0
			var top := base + h
			var f1 := minf(base, MapData.height(Vector2(x1, z1))) - 0.7
			var f2 := minf(base, MapData.height(Vector2(x2, z2))) - 0.7
			var sag := 0.0                          # (the ground can dip between the two ends: the foot follows it down)
			for s in range(1, 6):
				sag = maxf(sag, lerpf(f1, f2, s / 6.0) - (MapData.height(Vector2(x1, z1).lerp(Vector2(x2, z2), s / 6.0)) - 0.7))
			f1 -= sag
			f2 -= sag
			verts[b] = Vector3(x1, f1, z1); verts[b + 1] = Vector3(x2, f2, z2); verts[b + 2] = Vector3(x2, top, z2); verts[b + 3] = Vector3(x1, top, z1)
			if audit:                               # along the wall: does its foot stay under the ground? how far is the floor from the street?
				audit_walls["n"] += 1
				for s in range(7):
					var at := Vector2(x1, z1).lerp(Vector2(x2, z2), s / 6.0)
					var gh := MapData.height(at)
					var foot := lerpf(f1, f2, s / 6.0)
					if foot - gh > audit_walls["gap"]:
						audit_walls["gap"] = foot - gh; audit_walls["gap_at"] = at
					if s == 3 and length > 3.0 and MapData.road_edge_dist(at + Vector2(n.x, n.z) * 2.5) < 4.0:      # a front on a street
						audit_walls["fronts"] += 1
						if base - gh > 1.6 or gh - base > 0.4:
							audit_walls["odd"] += 1
						if base - gh > audit_walls["high"]:
							audit_walls["high"] = base - gh; audit_walls["high_at"] = at
						if gh - base > audit_walls["deep"]:
							audit_walls["deep"] = gh - base; audit_walls["deep_at"] = at
			uvs[b] = Vector2(0, floors * (top - f1) / h); uvs[b + 1] = Vector2(u1, floors * (top - f2) / h); uvs[b + 2] = Vector2(u1, 0); uvs[b + 3] = Vector2(0, 0)
			for k in range(4):
				norms[b + k] = n; cols[b + k] = c; uv2[b + k] = Vector2(floors, (floorf(fposmod(x1 * 0.37 + z1 * 0.73, 1.0) * 4096.0) + 0.5) / 4096.0)
			# Leave these six indices at zero. Only the automatic paint is
			# omitted. The actual wall remains available to other systems.
			var ends := Vector4(x1,z1,x2,z2)
			var roof_end := ends==StreetFaces.CIP_END or ends==StreetFaces.NAVE_END
			if StreetFaces.FACES.has(ends) and StreetFaces.RETROFITS.has(StreetFaces.FACES[ends][0]):
				roof_end = true
			if roof_walls.has(ends) and not roof_end:
				continue
			if ZurbaranS.hides(ends):         # (the generic block of the Calle de Zurbarán: zurbaran.gd)
				continue
			if PaseoEsteS.quita_pe(ends):      # (two blocks of the Paseo del Cristo: paseo_este.gd)
				continue
			if TemblequeNorteS.quita_tb(ends): # (the yards of the way out to the north: tembleque_norte.gd)
				continue
			if CorralesS.quita_o(ends):        # (the sheds along the road to the hermitage: corrales.gd)
				continue
			if AlmacenMonjasS.quita(ends):   # (the store and the shed of the builders' yard: almacen_monjas.gd)
				continue
			if DulcineaS.quita_du(ends):      # (the low store by Dulcinea's fork: dulcinea.gd)
				continue
			if SilosS.quita_si(ends):         # (the store and the house of the silos' yard: silos.gd)
				continue
			if JuanBuenS.quita_jb(ends):      # (three naves by Juan XXIII and Buen Suceso: juan_buen.gd)
				continue
			if TraserasS.quita(ends):          # (two sheds of the back street of Villacañas: traseras_bodega.gd)
				continue
			if CaminoHondoS.hides(ends):       # (two sheds of the Camino Hondo: camino_hondo.gd)
				continue
			if PaseoSurS.hides(ends):          # (the sheds at the end of the Paseo del Cristo: paseo_sur.gd stands there)
				continue
			if MapData.town == "" and (not roof_end or roof_walls.has(ends)) and StreetFaces.select_face(street_faces,ends,h,base):
				continue
			var q := i * 6
			idx[q] = b; idx[q + 1] = b + 1; idx[q + 2] = b + 2; idx[q + 3] = b; idx[q + 4] = b + 2; idx[q + 5] = b + 3
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = norms; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_COLOR] = cols; arr[Mesh.ARRAY_INDEX] = idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var sm := ShaderMaterial.new()
		sm.shader = shader
		if look != "":
			var painted: Array = Fachadas.new().paint(look, _plaster())
			sm.set_shader_parameter("tex", ImageTexture.create_from_image(painted[0]))
			sm.set_shader_parameter("glass", ImageTexture.create_from_image(painted[1]))
		else:
			sm.set_shader_parameter("tex", _facade(style))
			sm.set_shader_parameter("glass", _glass_tex[style])
		facade_mats.append(sm)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = sm
		add_child(mi)

	# --- flat roofs: the real footprint, tiled colour ---
	var fv := PackedVector3Array()
	var fi := PackedInt32Array()
	var fc := PackedColorArray()
	for r in MapData.roofs_flat:
		if StreetFaces.replaces(revised_roofs,street_faces,r,2) or PaseoSurS.hides_roof(r) or CaminoHondoS.hides_roof(r) or TraserasS.quita_techo(r) or CorralesS.quita_techo_o(r) or SilosS.quita_techo_si(r) or DulcineaS.quita_techo_du(r) or TemblequeNorteS.quita_techo_tb(r) or PaseoEsteS.quita_techo_pe(r):
			continue
		if street_faces.has("cipreses_ochre") and r==StreetFaces.CIP_FLAT:
			continue
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		var tri := Geometry2D.triangulate_polygon(pts)
		if tri.is_empty():
			continue
		var base := fv.size()
		var c: Color = roof_c[int(r[1])]
		for q in pts:
			fv.append(Vector3(q.x, r[0], q.y))
			fc.append(c)
		for t in tri:
			fi.append(base + t)
	var photo := Tex.pick("tiles")              # the photographed tiles, where one is chosen (texturas.gd)
	if photo != "":
		for i in range(fc.size()):              # (each roof keeps only how light or dark it was: the tiles bring the colour)
			fc[i] = _roof_shade(fc[i])
	var flat_m: StandardMaterial3D = Tex.mat(photo, Color.WHITE, false) if photo != "" else null
	_flat(fv, fi, 0xffffff, 0.0, fc, "tiles", 1.5, flat_m)
	if flat_m != null:
		AspectoS.dress_tiles(flat_m)          # (after _flat, which gives the material its own colour)

	# --- gable roofs on the parts that are honest rectangles ---
	var gables := []
	for r in MapData.roofs_gable:
		if StreetFaces.replaces(revised_roofs,street_faces,r,0) or ZurbaranS.hides_gable(r) or CaminoHondoS.hides_gable(r) or CorralesS.quita_aguas_o(r) or SilosS.quita_aguas_si(r) or TemblequeNorteS.quita_aguas_tb(r) or PaseoEsteS.quita_aguas_pe(r):
			continue
		if street_faces.has("dulcinea_nave") and r==StreetFaces.NAVE_GABLE:
			continue
		var basis := Basis(Vector3.UP, -float(r[4])) * Basis.from_scale(Vector3(r[2] + 0.5, minf(3.0, r[3] * 0.3), r[3] + 0.5))
		gables.append([Transform3D(basis, Vector3(r[0], r[5], r[1])), roof_c[int(r[6])] if photo == "" else _roof_shade(roof_c[int(r[6])])])
	var roof_shader := Shader.new()
	roof_shader.code = ROOF_SHADER
	var rm := ShaderMaterial.new()
	rm.shader = roof_shader
	rm.set_shader_parameter("tex", _tex("tiles") if photo == "" else Tex.tex(photo, "color"))
	AspectoS.dress_gables(rm)
	if photo != "":
		rm.set_shader_parameter("repeat", float(Tex.info(photo)["metres"]))
	_multimesh(_roof_mesh(), rm, gables)

	street_plots = StreetFaces.plan_plots()
	# --- collision: a wall around every city block ---
	var cps := ConcavePolygonShape3D.new()
	cps.backface_collision = true
	cps.set_faces(_block_faces(MapData.outlines))
	_shape(cps, Vector3.ZERO)

	for t in MapData.towers:      # bell tower
		var ty: float = MapData.height(Vector2(t[0], t[1]))
		add_child(Parts.part("box", 0xe6cf9f, Vector3(t[0], ty + 12, t[1]), Vector3(6, 28, 6)))
		add_child(Parts.part("cone", 0x5d6470, Vector3(t[0], ty + 29, t[1]), Vector3(4.6, 6, 4.6)))
	_t_casas = Time.get_ticks_msec()
	_brick_blocks()
	_look_extras()
	_t_built = Time.get_ticks_msec()

## The end of one wall is the start of the next. Reuse its height and vertices,
## keeping both triangles per edge and their original winding, including the last edge.
static func _block_faces(outlines: Array) -> PackedVector3Array:
	var faces := PackedVector3Array()
	for ring in outlines:
		if ring.is_empty():
			continue
		var start: Vector2 = ring[0]
		var h := MapData.height(start)
		var first_low := Vector3(start.x, h - 4.0, start.y)
		var first_high := Vector3(start.x, h + 20.0, start.y)
		var low := first_low
		var high := first_high
		for i in range(1, ring.size()):
			var b: Vector2 = ring[i]
			h = MapData.height(b)
			var next_low := Vector3(b.x, h - 4.0, b.y)
			var next_high := Vector3(b.x, h + 20.0, b.y)
			faces.append(low); faces.append(next_low); faces.append(next_high)
			faces.append(low); faces.append(next_high); faces.append(high)
			low = next_low
			high = next_high
		faces.append(low); faces.append(first_low); faces.append(first_high)
		faces.append(low); faces.append(first_high); faces.append(high)
	return faces

func _plan_houses() -> void:
	_house_i = 0
	CasasS.slow = OS.get_cmdline_user_args().has("--casas-lento")
	CasasS.old_boxes = OS.get_cmdline_user_args().has("--cajas-viejas")
	var args := OS.get_cmdline_user_args()
	lotes = null if args.has("--casas-sueltas") or args.has("--casas-suma") or CasasS.slow else LotesS.new(self)
	MapData.slabs_clear()                # (the houses' own pavements, for MapData.sunk: lotes.gd tells of them as it places them)
	MapData.floors_off = lotes == null
	if lotes != null:                               # (the last house of each square: when it is built, its square is made)
		lotes.plan(MapData.houses)
		# kept from one run to the next (lotes.gd): not in the self-test, which builds the real thing; on phones too since
		# 1 Dec 2026 (the user: «Guardar las casas en caché también en el móvil», some 30 s of each boot there)
		lotes.cache_begin(not args.has("--sin-cache-casas") and (args.has("--cache-casas") or not audit))
	for plot in street_plots:
		if plot.has("approach"):
			add_child(StreetFaces.Entradas.new().build(self,plot))
		else:
			add_child(StreetFaces.new().build(self,plot))
	for face in street_faces.values():
		add_child(StreetFaces.new().build(self,face))
	for joint in StreetFaces.joint_specs():
		add_child(StreetFaces.new().build(self,joint))
	for infill in StreetFaces.enclosed_specs():
		add_child(StreetFaces.new().build(self,infill))


## (--timing --mundo-huella) Every mesh made in code in the whole game, by where it hangs in the scene, into
## user://mundo_huella.txt: to tell whether a change to HOW things are built left them as they were (compare the
## file of a run before with one after; what is placed by chance differs from run to run by itself: take two before).
func write_fingerprints(root: Node) -> void:
	var out := PackedStringArray()
	_fingerprint(root, "", out)
	var f := FileAccess.open("user://mundo_huella.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("
".join(out))
	print("boot: %d meshes' fingerprints in %s" % [out.size(), ProjectSettings.globalize_path("user://mundo_huella.txt")])

## (--mundo-huella-donde: each line also says where the mesh stands, to the millimetre, and the multimeshes count too --
## what a change in the loading's order would move without changing a mesh; Optimización, 13 Dec 2026, T0)
static var _huella_donde: bool = OS.get_cmdline_user_args().has("--mundo-huella-donde")
func _fingerprint(n: Node, path: String, out: PackedStringArray) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh is ArrayMesh and not String(n.name).begins_with("lote_"):
		var h := 0
		for s in ((n as MeshInstance3D).mesh.get("_surfaces") as Array):
			h = hash([h, s.get("vertex_count", 0), s.get("vertex_data"), s.get("attribute_data", 0), s.get("index_data", 0)])
		if _huella_donde and (n as Node3D).is_inside_tree():
			var o: Vector3 = (n as Node3D).global_position
			out.append("%s %d %d,%d,%d" % [path, h, roundi(o.x * 1000.0), roundi(o.y * 1000.0), roundi(o.z * 1000.0)])
		else:
			out.append("%s %d" % [path, h])
	elif _huella_donde and n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
		out.append("%s mm %d %d" % [path, mm.instance_count, hash(mm.buffer)])
	var i := 0
	for c in n.get_children():
		var s2: Script = c.get_script()
		_fingerprint(c, "%s/%d%s" % [path, i, ("(" + s2.resource_path.get_file().get_basename() + ")") if s2 != null else ""], out)
		i += 1

func args_has_huella() -> bool:
	return OS.get_cmdline_user_args().has("--lotes-huella")

## The houses built by hand, one by one (casas.gd), a slice of about 30 ms at a time: true while there are more to
## come. Between one slice and the next the loading screen draws a frame and answers the keys (the user, 17 Nov 2026:
## a minigame while it loads; the houses had been 26 s in one go, the window frozen all that time).
const HOUSES_SLICE_MS := 30
var _house_i := 0
var lotes                         # the houses' meshes, merged square by square (lotes.gd; null: each house its own)
var _t_casas := 0
var _t_built := 0
func _houses() -> bool:
	var t0 := Time.get_ticks_msec()
	while _house_i < MapData.houses.size():
		var casa = CasasS.new()
		if MapData.houses[_house_i].get("clavel",false):
			casa.set_script(preload("res://scripts/casas_clavel.gd"))
		elif MapData.houses[_house_i].get("fit_corner",false):
			casa.set_script(StreetFaces.FittedHouse)
		casas.append(casa.build(self, MapData.houses[_house_i]))
		add_child(casa)
		if lotes != null:
			lotes.built(_house_i, casa)
		_house_i += 1
		if Time.get_ticks_msec() - t0 >= HOUSES_SLICE_MS and _house_i < MapData.houses.size():
			return true
	if lotes != null:
		lotes.flush_all()
		if Settings.testing and OS.get_cmdline_user_args().has("--aceras-base"):
			var dump := FileAccess.open("user://aceras_base.bin", FileAccess.WRITE)
			if dump != null:
				dump.store_buffer(MapData._slab_v.to_byte_array())
				dump.close()
				print("ACERAS BASE ", MapData.slab_count())
		if OS.get_cmdline_user_args().has("--timing"):
			print("buildings: the houses' meshes merged square by square: %d meshes; their cache: %s, %d MB, %d ms, %d houses not worked out (%d kept so)" % [lotes.made, lotes.cache_state, lotes.cache_bytes / 1000000, lotes.t_cache / 1000, lotes.replayed, lotes._houses.size()])
			if args_has_huella():
				var mix := 0                              # (the same meshes built and read back? their names, turns, materials and every byte)
				var n_l := 0
				var lines_l := PackedStringArray()
				for c in get_children():
					if c is MeshInstance3D and String(c.name).begins_with("lote_") and (c as MeshInstance3D).mesh != null:
						var mi := c as MeshInstance3D
						var surf: Dictionary = (mi.mesh.get("_surfaces") as Array)[0]
						var mo: Material = mi.material_override
						var what := mo.get_class() + (str((mo as StandardMaterial3D).albedo_color) + str((mo as StandardMaterial3D).uv1_scale) if mo is StandardMaterial3D else "")
						mix = hash([mix, String(mi.name), mi.rotation.y, mi.visibility_range_end, what, surf.get("format", 0), surf.get("vertex_count", 0), surf.get("vertex_data"), surf.get("attribute_data", 0)])
						n_l += 1
						# (27 Nov 2026: and a line a mesh in user://lotes_huella.txt, to see which part differs when two boots do)
						lines_l.append("%s rot %s far %s mat %s fmt %s n %s verts %d attrs %d" % [mi.name, mi.rotation.y, mi.visibility_range_end, what, surf.get("format", 0), surf.get("vertex_count", 0), hash(surf.get("vertex_data")), hash(surf.get("attribute_data", 0))])
				var f_l := FileAccess.open("user://lotes_huella.txt", FileAccess.WRITE)
				if f_l != null:
					f_l.store_string("
".join(lines_l))
					f_l.close()
				print("buildings: the merged meshes' fingerprint: %d of them, %d" % [n_l, mix])
				var own := 0                              # (...and the houses themselves: what each was left with, built or not)
				for c in casas:
					if c is Node and (c as Node).has_method("_state"):
						own = hash([own, String(c.id), (c as Node).get_child_count(), var_to_bytes(c._state())])
				print("buildings: the houses' own fingerprint: %d of them, %d; things left with the world: %d tags, %d outlines" % [casas.size(), own, hand_tags.size(), MapData.outlines.size()])
			var ks: Array = lotes.stats.keys()
			ks.sort_custom(func(a2, b2): return lotes.stats[a2][1] > lotes.stats[b2][1])
			print("buildings: by material: " + ", ".join(ks.map(func(k): return "%s %d meshes %dk tris" % [k, lotes.stats[k][0], lotes.stats[k][1] / 1000])))
	var t_casas := _t_casas
	var t_built := _t_built
	if lotes != null and OS.get_cmdline_user_args().has("--timing"):     # (the houses built afresh although the cache was read: why each is; Optimización, Z1, 13 Dec 2026)
		var why := {}
		for c in casas:
			if not (c is Node) or c.get("replayed") == true or int(c.get("boxes")) == 99:
				continue
			var odd := ""                         # (its own meshes, for the materials lotes.gd does not take, are children too: not those)
			for ch in (c as Node).get_children():
				if not (ch is MeshInstance3D and (ch as MeshInstance3D).material_override != null and (c.get("_mats") as Dictionary).values().has((ch as MeshInstance3D).material_override)):
					odd = ch.get_class()
					break
			var r: String = "own function" if (c as Node).has_method("_" + String(c.id)) else (("children " + odd) if odd != "" else "no odd child (state, tags, outlines, tela)")
			why[r] = int(why.get(r, 0)) + 1
		var wk: Array = why.keys()
		wk.sort_custom(func(a2, b2): return why[a2] > why[b2])
		print("buildings: houses built afresh with the cache read (%s): " % lotes.cache_state + ", ".join(wk.map(func(k): return "%s %d" % [k, why[k]])))
	if OS.get_cmdline_user_args().has("--timing"):      # (where the loading's longest step goes: the user, 17 Nov 2026)
		var inside := 0
		var meshes := 0
		for c in casas:
			if c is Node:
				inside += (c as Node).find_children("*", "", true, false).size()
				meshes += (c as Node).find_children("*", "MeshInstance3D", true, false).size()
		if OS.get_cmdline_user_args().has("--casas-suma"):      # (the same houses, to the vertex? a sum of all their geometry)
			var nv := 0
			var sum := Vector3.ZERO
			var nuv := 0
			var keys := {}
			var mix := 0                              # (the sum cannot tell a triangle turned the other way round, nor a corner a hair off: this can)
			for c in casas:
				for mi in (c as Node).get_children():
					if mi is MeshInstance3D and (mi as MeshInstance3D).mesh != null:
						var mesh: Mesh = (mi as MeshInstance3D).mesh
						for si in range(mesh.get_surface_count()):
							var arr: Array = mesh.surface_get_arrays(si)
							var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
							nv += vv.size()
							for q in vv:
								sum += q
							if arr[Mesh.ARRAY_TEX_UV] != null:
								nuv += (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size()
							var nn = arr[Mesh.ARRAY_NORMAL]
							if nn != null:
								for q in (nn as PackedVector3Array):
									sum += q * 0.001
							mix = hash([mix, vv.to_byte_array(), (nn as PackedVector3Array).to_byte_array() if nn != null else 0,
								(arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).to_byte_array() if arr[Mesh.ARRAY_TEX_UV] != null else 0])
			print("buildings: geometry sum: %d vertices, %d with uv, sum %s, fingerprint %d" % [nv, nuv, str(sum), mix])
		print("buildings: bake's walls and roofs %d ms, bricks and looks %d ms, %d houses by hand %d ms (%.1f ms each; %d nodes in them, %d of them meshes; in them: pieces %d ms, meshes %d ms, of which materials %d ms)" % [t_casas - _t_buildings,
			t_built - t_casas, MapData.houses.size(), Time.get_ticks_msec() - t_built, float(Time.get_ticks_msec() - t_built) / maxi(1, MapData.houses.size()), inside, meshes, CasasS.t_geom / 1000, CasasS.t_commit / 1000, CasasS.t_mats / 1000])
	add_child(Tela.new())           # (it tells the cloth of the town -- curtains, flags -- where the player is)
	return false

## What paint cannot give the houses drawn after the real ones (fachadas.gd): the bay that hangs over the pavement, the
## balcony you see from the side. Each repeat of a look along a front that gives on to a street gets a node at its
## left-hand foot as you face the house: +x along the wall to the right, +z out into the street, in the look's own
## metres (the front is stretched to fit the wall, and so is this).
var look_fronts := {}            # look -> how many fronts of it were dressed (for the self-test)
var casas: Array = []            # the houses built by hand (casas.gd)
func _look_extras() -> void:
	var canopy_at = null         # the corner house's roof terrace: over its longest front
	var canopy_len := 0.0
	for li in range(MapData.looks.size()):
		var look: String = MapData.looks[li]
		var style := 7 + li
		if style >= MapData.walls.size():
			continue
		var w: Array = MapData.walls[style]
		var wy: Array = MapData.wall_y[style] if style < MapData.wall_y.size() else []
		var per := Fachadas.metres(look)
		for i in range(w.size() / 7):
			var o := i * 7
			var a := Vector2(w[o], w[o + 1])
			var b := Vector2(w[o + 2], w[o + 3])
			var length := a.distance_to(b)
			if length < per * 0.6:
				continue
			var along := (b - a) / length
			var out := Vector2(along.y, -along.x)             # (rings are baked counter-clockwise: this points outwards)
			if MapData.road_edge_dist((a + b) / 2.0 + out * 2.5) > 4.0:
				continue                                      # (a back wall, or one on a yard)
			var h: float = w[o + 4]
			var floors := int(w[o + 5])
			var base: float = wy[i] if i < wy.size() else 0.0
			var reps := int(maxf(1.0, roundf(length / per)))
			if look == "ale_esquina" and length > canopy_len:
				canopy_len = length
				canopy_at = [(a + b) / 2.0 - out * 3.4, base + h, atan2(out.x, out.y)]
			for r in range(reps):
				var foot := a + along * ((r + 1.0) * length / reps)       # (the picture runs from b to a: its left is the far end)
				var front := Node3D.new()
				front.position = Vector3(foot.x, base, foot.y)
				front.rotation.y = atan2(out.x, out.y)
				front.scale = Vector3(length / reps / per, h / floors / Fachadas.FLOOR, 1.0)
				add_child(front)
				_look_front(look, front, floors)
				look_fronts[look] = int(look_fronts.get(look, 0)) + 1
	if canopy_at != null:        # the awning of dark sheet over the roof terrace, on its four posts
		var top := Node3D.new()
		top.position = Vector3(canopy_at[0].x, canopy_at[1], canopy_at[0].y)
		top.rotation.y = canopy_at[2]
		add_child(top)
		top.add_child(Parts.part("box", 0x1f2a44, Vector3(0, 2.5, 0), Vector3(5.4, 0.08, 4.2)))
		top.add_child(Parts.part("box", 0x161d30, Vector3(0, 2.42, 2.05), Vector3(5.4, 0.2, 0.06)))
		for sx in [-2.5, 2.5]:
			for sz in [-1.9, 1.9]:
				top.add_child(Parts.part("box", 0x8a8f96, Vector3(sx, 1.25, sz), Vector3(0.08, 2.5, 0.08)))
		top.add_child(Parts.part("box", 0xe0c898, Vector3(0, 0.5, 2.05), Vector3(5.4, 1.0, 0.14)))       # the parapet towards the street

## a box in a front's own metres: x and y of its lower left corner as you face the house, its width and height, how far
## out from the wall it starts and how deep it is
func _fbox(f: Node3D, x: float, y: float, w: float, h: float, z: float, d: float, hex: int, mat: Material = null) -> MeshInstance3D:
	var p := Parts.part("box", hex, Vector3(x + w / 2.0, y + h / 2.0, z + d / 2.0), Vector3(w, h, d))
	if mat != null:
		p.material_override = mat
	f.add_child(p)
	return p

## a window on something built out from the wall: frame, glass, the blind part of the way down
func _fwindow(f: Node3D, x: float, y: float, w: float, h: float, z: float, frame: int, blind := -1) -> void:
	_fbox(f, x - 0.06, y - 0.06, w + 0.12, h + 0.12, z, 0.03, frame)
	_fbox(f, x, y, w, h, z + 0.02, 0.02, 0x2f4a6b)
	if blind >= 0:
		_fbox(f, x, y + h * 0.45, w, h * 0.55, z + 0.03, 0.02, blind)

## a balcony: its slab, and a railing of bars round three sides
func _fbalcony(f: Node3D, x: float, y: float, w: float, d: float, hex: int) -> void:
	_fbox(f, x, y - 0.14, w, 0.14, 0.0, d, 0xd9cdb8)
	for rail_y in [0.06, 0.98]:
		_fbox(f, x, y + rail_y, w, 0.05, d - 0.05, 0.05, hex)
		for sx in [x, x + w - 0.05]:
			_fbox(f, sx, y + rail_y, 0.05, 0.05, 0.0, d, hex)
	var n := maxi(3, int(round(w / 0.16)))
	for i in range(n + 1):
		_fbox(f, x + (w - 0.03) * i / n, y + 0.06, 0.03, 0.95, d - 0.04, 0.03, hex)
	for i in range(1, 5):
		for sx in [x + 0.01, x + w - 0.04]:
			_fbox(f, sx, y + 0.06, 0.03, 0.95, d * i / 5.0 - 0.03, 0.03, hex)

func _look_front(look: String, f: Node3D, floors: int) -> void:
	var fl := Fachadas.FLOOR
	match look:
		"ale_bloque":                       # a balcony with a white railing at every flat's window door, and the odd air conditioner
			for s in range(1, floors):
				_fbalcony(f, 0.75, s * fl + 0.16, 2.6, 0.8, 0xe8e8e4)
				if fposmod(sin(f.position.x * 3.1 + s * 7.7) * 43758.5, 1.0) < 0.4:
					_fbox(f, 4.35, s * fl + 2.45, 0.8, 0.5, 0.0, 0.32, 0xe4e2dc)
		"ale_bloque_fin":
			for s in range(1, floors):
				_fbalcony(f, 0.7, s * fl + 0.16, 4.2, 0.8, 0xe8e8e4)
			_fbox(f, 4.5, fl + 2.4, 0.8, 0.5, 0.0, 0.32, 0xe4e2dc)
		"ale_11":                           # the bay: every floor above the street stands out over the pavement, brick below the sills
			var up := (floors - 1) * fl
			_fbox(f, 0.7, fl - 0.1, 8.3, up - 0.15, 0.0, 0.75, 0xdccfb2)
			_fbox(f, 0.67, fl - 0.1, 8.36, 1.2, 0.0, 0.79, 0xffffff, _tmat(0xf2d9cf, "brick", 1.1))
			_fbox(f, 0.6, fl - 0.24, 8.5, 0.14, 0.0, 0.86, 0xcbbd9f)
			for s in range(1, floors):
				for wx in [1.7, 2.7]:
					_fwindow(f, wx, s * fl + 1.25, 0.55, 1.45, 0.75, 0x2a2c30)
				_fwindow(f, 5.5, s * fl + 1.25, 1.5, 1.45, 0.75, 0x2a2c30, 0xe9e6de)
			var eye := Parts.part("cyl", 0x2f4a6b, Vector3(8.15, (floors - 1) * fl + 2.25, 0.76), Vector3(0.46, 0.03, 0.46))     # the round window under the eaves
			eye.rotation.x = PI / 2.0
			f.add_child(eye)
			var rim := Parts.part("cyl", 0xb0604a, Vector3(8.15, (floors - 1) * fl + 2.25, 0.75), Vector3(0.6, 0.03, 0.6))
			rim.rotation.x = PI / 2.0
			f.add_child(rim)
		"ale_mirador":                      # a brick box of a bay on the first floor, its window in the middle
			_fbox(f, 0.7, fl - 0.1, 2.5, fl, 0.0, 0.7, 0xffffff, _tmat(0xf2d9cf, "brick", 1.1))
			_fbox(f, 0.62, fl * 2.0 - 0.1, 2.66, 0.1, 0.0, 0.78, 0xb9b0a0)
			_fwindow(f, 1.35, fl + 1.0, 1.2, 1.3, 0.7, 0xf1eee6, 0xf1eee6)

## What a facade texture cannot give the brick blocks of flats: air-conditioning units hung under windows here and
## there, and on the longest front the stair well behind its screen of pierced brick, over the street door.
func _brick_blocks() -> void:
	if MapData.walls.size() < 7:
		return
	var w: Array = MapData.walls[6]
	var wy: Array = MapData.wall_y[6] if MapData.wall_y.size() > 6 else []
	var longest := -1
	var longest_len := 0.0
	for i in range(w.size() / 7):
		var o := i * 7
		var a := Vector2(w[o], w[o + 1])
		var b := Vector2(w[o + 2], w[o + 3])
		var length := a.distance_to(b)
		var h: float = w[o + 4]
		var floors := int(w[o + 5])
		var base: float = wy[i] if i < wy.size() else 0.0
		if length > longest_len and MapData.road_edge_dist((a + b) / 2.0) < 9.0:
			longest_len = length
			longest = i
		if length < 3.0:
			continue
		var along := (b - a) / length
		var out := Vector2(along.y, -along.x)             # (rings are baked counter-clockwise: this points outwards)
		var reps := maxf(1.0, roundf(length / 7.0))
		var fh := h / floors
		for r in range(int(reps)):
			for wx in [0.31, 0.71]:
				for f in range(floors - 1):                # (not on the ground floor)
					if fposmod(sin(float(i * 31 + r * 17 + f * 7) + wx * 40.0) * 43758.5, 1.0) > 0.3:
						continue
					var p: Vector2 = a + along * ((r + float(wx) + 0.08) * length / reps) + out * 0.2
					var unit := Parts.part("box", 0xe4e2dc, Vector3(p.x, base + h - (f + 0.84) * fh, p.y), Vector3(0.8, 0.55, 0.34))
					unit.rotation.y = atan2(out.x, out.y)
					add_child(unit)
					var fan := Parts.part("cyl", 0x8a8f96, Vector3(p.x + out.x * 0.175, base + h - (f + 0.84) * fh, p.y + out.y * 0.175), Vector3(0.2, 0.01, 0.2))
					fan.rotation = Vector3(PI / 2.0, atan2(out.x, out.y), 0.0)
					add_child(fan)
	if longest < 0:
		return
	var o2 := longest * 7
	var a2 := Vector2(w[o2], w[o2 + 1])
	var b2 := Vector2(w[o2 + 2], w[o2 + 3])
	var h2: float = w[o2 + 4]
	var base2: float = wy[longest] if longest < wy.size() else 0.0
	var along2 := (b2 - a2).normalized()
	var out2 := Vector2(along2.y, -along2.x)
	var reps2 := maxf(1.0, roundf(longest_len / 7.0))
	var mid := a2 + along2 * (longest_len * (floorf(reps2 / 2.0) + (0.515 if int(reps2) % 2 == 1 else 0.02)) / reps2)
	var front := Node3D.new()                             # +x along the wall, +z out into the street
	front.position = Vector3(mid.x, base2, mid.y)
	front.rotation.y = atan2(out2.x, out2.y)
	add_child(front)
	var fh2 := h2 / float(int(w[o2 + 5]))
	front.add_child(Parts.part("box", 0xa65038, Vector3(0, fh2 + (h2 - fh2) / 2.0 - 0.3, 0.03), Vector3(1.5, h2 - fh2 - 1.0, 0.06)))
	var rows := int((h2 - fh2 - 1.0) / 0.3)
	for r in range(rows):                                 # the pierced bricks
		for cidx in range(5):
			front.add_child(Parts.part("box", 0x6e3524, Vector3(-0.6 + cidx * 0.3, fh2 + 0.35 + r * 0.3, 0.065), Vector3(0.16, 0.16, 0.01)))
	front.add_child(Parts.part("box", 0x8c4230, Vector3(0, 1.25, 0.03), Vector3(1.7, 2.5, 0.06)))            # the doorway
	front.add_child(Parts.part("box", 0x1d2228, Vector3(0, 1.2, 0.05), Vector3(1.4, 2.4, 0.04)))
	front.add_child(Parts.part("box", 0xe9e6dd, Vector3(0, 1.75, 0.08), Vector3(1.4, 0.06, 0.03)))
	for sx in [-0.7, 0.0, 0.7]:
		front.add_child(Parts.part("box", 0xe9e6dd, Vector3(sx, 0.9, 0.08), Vector3(0.06, 1.75, 0.03)))
	front.add_child(Parts.part("box", 0x26408f, Vector3(0, 2.75, 0.07), Vector3(0.3, 0.2, 0.02)))            # the number plate

func _multimesh(mesh: Mesh, material: Material, list: Array, parent: Node = null) -> MultiMesh:
	if list.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in range(list.size()):
		mm.set_instance_transform(i, list[i][0])
		mm.set_instance_color(i, list[i][1])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = material
	(parent if parent != null else self).add_child(mi)
	return mm

# ---------------- trees ----------------
## kinds: 0 round, 1 olive, 2 cypress (the map's, from OpenStreetMap), 3 umbrella pine (only among those the bare ground
## grows: matojos.gd, the user, 24 Nov 2026: "Las partes sin construir o de tierra son muy vacías, sin árboles ni matojos")
const TREE_COL := [0x6fb24c, 0x93a070, 0x3d7044, 0x3f6a3a, 0x50813b]
var _tree_mis := {}                         # TREE_CELL -> its trunk, crown and fruit instances

## The trunks are given to the trees' body while it is out of the scene, and it is put back where it was: in the
## scene, the physics engine made the body's whole shape anew for every trunk added, each slower than the last (the
## user, 26 Nov 2026, "El juego tarda muchísimo en cargar": 4786 trunks were 4.5 s of it).
func _trees_body_out() -> int:
	var at := tree_body.get_index()
	remove_child(tree_body)
	return at

func _trees_body_back(at: int) -> void:
	add_child(tree_body)
	move_child(tree_body, at)

func _trees() -> void:
	var t0 := Time.get_ticks_msec()
	var at := _trees_body_out()
	for t in MapData.trees:
		if CentroDia.replace_tree(t) or ParquePatos.replace_tree(t) or StreetFaces.Ruisenor.replaces(Vector2(t[0],t[1])):
			randf_range(0.8, 1.25)
			randf()
			continue
		if RotondaEstacionS.no_tree(t):      # (the island of the bus station's roundabout has no tree: rotonda_estacion.gd; the dice are thrown all the same, so every other tree stays as it was)
			randf_range(0.8, 1.25)
			randf()
			continue
		_tree_add(t[0], t[1], int(t[2]), randf_range(0.8, 1.25), randf() * TAU, t.size() > 3 and int(t[3]) == 1)
	preload("res://scripts/aceras_enlaces.gd").build(self)
	preload("res://scripts/aceras_esquinas.gd").build(self)
	_trees_body_back(at)
	var t1 := Time.get_ticks_msec()
	_tree_meshes()
	if OS.get_cmdline_user_args().has("--timing"):
		print("trees: %d of the map's, standing in %d ms, their meshes %d ms" % [MapData.trees.size(), t1 - t0, Time.get_ticks_msec() - t1])

## the trees the bare ground grows (matojos.gd, once it has placed them): [x, z, kind, size, turn] each
## [x, z, kind, size, turn] and, for an olive with fruit, a sixth true (matojos.gd's OLIVAR_TC: «Todas con fruto»)
func add_trees(list: Array) -> void:
	if list.is_empty():
		return
	# After the main stand, even a single new trunk (Vivero, Lápiz) used to
	# detach every solid and rebuild all of the town's MultiMeshes. Each square
	# now has its own body. Keep the others in the physics and on screen.
	var first := tree_info.size()
	for t in list:
		_tree_add(t[0], t[1], int(t[2]), t[3], t[4], t.size() > 5 and bool(t[5]))
	_tree_meshes(first)

## how tall the trunk of a tree of that kind stands (props.gd's falling one too)
const AspectoS = preload("res://scripts/aspecto.gd")      # (the look of 0.6.3, approved 23 Dec 2026; --sin-aspecto to compare)
static func trunk_h(k: int) -> float:
	return [2.4, 1.3, 1.0, 4.2, 2.65][k]

## the crown of a tree of that kind and size, from its foot: [mesh, middle up from the foot, scale]
static func crown(k: int, s: float) -> Array:
	match k:
		0: return ["frondosa" if AspectoS.on("arboles") else "ball", 2.2 + 1.9 * s, Vector3(2.2, 2.1, 2.2) * s]
		1: return ["olive", 1.2 + 1.2 * s, Vector3(2.0, 1.35, 2.0) * s]           # (campo.gd's olive crown, turned at random per tree)
		2: return ["cone", 0.6 + 3.6 * s, Vector3(1.1, 7.2 * s, 1.1)]
		4: return ["pollard", 2.26 + 1.36 * s, Vector3(1.63, 1.36, 1.80) * s]
	return ["pino" if AspectoS.on("arboles") else "ball", 4.0 + 0.75 * s, Vector3(4.2, 1.7, 4.2) * s]          # the umbrella pine: a broad flat crown high on a bare trunk

## The body a trunk there belongs to: one for each TREE_CELL square of the town, under tree_body. With every trunk of
## the town in one body, taking the town down waited on it: each trunk taken off makes the engine go through all those
## left, so 16 238 of them were 1.5 s of Madridejos's 2.4 s and Camuñas's 24 405 were 3.5 s of its 3.7 s -- the black of
## a trip between towns, the way back to the title, the game closed (ImportarCoconia, 13 Dec 2026: viaje.gd
## --viaje-perfil; the same of the engine as _trees_body_out's, the other way round)
var _tree_solids := {}
func _tree_solid(x: float, z: float) -> StaticBody3D:
	var key := Vector2i(floori(x / TREE_CELL), floori(z / TREE_CELL))
	var b: StaticBody3D = _tree_solids.get(key)
	if b == null:
		b = StaticBody3D.new()
		b.collision_layer = 8
		b.collision_mask = 0
		tree_body.add_child(b)
		_tree_solids[key] = b
	return b

var _trunk_shape: CylinderShape3D
func _tree_add(x: float, z: float, k: int, s: float, ang: float, fruit := false) -> void:
	if _trunk_shape == null:
		_trunk_shape = CylinderShape3D.new()
		_trunk_shape.radius = 0.4
		_trunk_shape.height = 4.0
	var gy: float = MapData.foot(Vector2(x, z)) if k == 4 else MapData.height(Vector2(x, z))
	var th := trunk_h(k)
	var cr := crown(k, s)
	var rot := Basis.IDENTITY if k == 2 else Basis(Vector3.UP, ang)
	var cs := CollisionShape3D.new()
	cs.shape = _trunk_shape
	cs.position = Vector3(x, gy + 2.0, z)
	_tree_solid(x, z).add_child(cs)
	tree_info.append({"p": Vector2(x, z), "kind": k, "s": s, "leaf_i": -1, "shape": cs, "down": false, "fruit": fruit and k == 1,
		"xf_t": Transform3D(Basis.from_scale(Vector3(0.28, th + 0.4, 0.28)), Vector3(x, gy + th / 2.0 - 0.2, z)),
		"xf_l": Transform3D(rot * Basis.from_scale(cr[2]), Vector3(x, gy + cr[1], z))})

## (again) the MultiMeshes all the trees are drawn with: one for the trunks, one for the crowns of each kind. On a phone
## (and with --mallas-movil) one of each for every TREE_CELL square, drawn no further than TREE_FAR: the town's ~4800
## trees, out to the fields 3 km off, were some 5 ms of a mid-range phone's frame (the user, 1 Dec 2026: «Aplicalos»).
## Each tree keeps which MultiMesh and which place in it are its trunk ("tm", "ti") and its crown ("lm", "leaf_i"), and
## an olive with fruit its olives ("fm", "fi": campo.gd's olive_fruit, drawn with the crown's own transform).
## Since the olives stand on their groves' grids (6 Dec 2026, ~14,000 of them) the squares are used on a PC too, so
## that what is out of sight is not drawn; only a phone stops drawing them at TREE_FAR.
const TREE_CELL := 128.0
const TREE_FAR := 350.0
const FRUIT_FAR := 120.0
var _fruit_mat: StandardMaterial3D
var _tree_root: Node3D
func _tree_meshes(first := 0) -> void:
	if _tree_root == null:      # (the trees' MultiMeshes hang from a node that is never interpolated: they never move, and an
		_tree_root = Node3D.new()  # interpolated MultiMeshInstance3D costs ~1 ms a square to put in on a phone: Optimización, 6 Dec 2026)
		_tree_root.name = "Arboles"
		_tree_root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_tree_root)
	var trees := tree_info
	if first > 0:
		var changed := {}
		for i in range(first, tree_info.size()):
			changed[Vector2i((tree_info[i]["p"] / TREE_CELL).floor())] = true
		# Include earlier trees in a changed square in their original order.
		# Their instance indices must still agree with fell_tree and unfell_tree.
		trees = []
		for t: Dictionary in tree_info:
			if not t.has("sq") or changed.has(t["sq"]):
				trees.append(t)
	var far := not OS.get_cmdline_user_args().has("--mallas-pc")      # (every platform since 9 Dec 2026, as lotes.gd packed)
	var chunked := true
	var trunks := {}                              # square -> [transform, colour] of each trunk
	var leaves := {}                              # square -> [[...] for each kind]
	var fruits := {}                              # square -> [transform, colour] of each olive tree's fruit
	var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0.0, -50.0, 0.0))
	for t in trees:
		var k: int = t["kind"]
		var sq: Vector2i = Vector2i((t["p"] / TREE_CELL).floor()) if chunked else Vector2i.ZERO
		if not trunks.has(sq):
			trunks[sq] = []
			leaves[sq] = [[], [], [], [], []]
		t["sq"] = sq
		t["ti"] = trunks[sq].size()
		t["leaf_i"] = leaves[sq][k].size()
		trunks[sq].append([gone if t["down"] else t["xf_t"], Color.WHITE])
		leaves[sq][k].append([gone if t["down"] else t["xf_l"], AspectoS.tint(t["p"]) if AspectoS.on("arboles") else Color.WHITE])
		t["fi"] = -1
		if t.get("fruit", false) and not Settings.lite:      # (Matritellus Lite: no olives on the trees, as no grapes on the vines)
			if not fruits.has(sq):
				fruits[sq] = []
			t["fi"] = fruits[sq].size()
			fruits[sq].append([gone if t["down"] else t["xf_l"], Color.WHITE])
	if not fruits.is_empty() and _fruit_mat == null:
		_fruit_mat = StandardMaterial3D.new()
		_fruit_mat.vertex_color_use_as_albedo = true
		_fruit_mat.vertex_color_is_srgb = true
		_fruit_mat.roughness = 0.6
	# The crown material depends on the species only. The texture is mapped
	# in world coordinates, so all squares can use the same materials.
	var canopy := []
	for k in TREE_COL.size():
		canopy.append(_tmat(TREE_COL[k], "leaf", 1.6))
		canopy[k].vertex_color_use_as_albedo = AspectoS.on("arboles")
	var mms := {}
	for sq in trunks:
		for old in _tree_mis.get(sq, []):
			old.queue_free()
		_tree_mis[sq] = []
		var n := _tree_root.get_child_count()
		mms[sq] = [_multimesh(Parts.mesh("tronco" if AspectoS.on("arboles") else "cyl"), Parts.mat(0x695745 if AspectoS.on("arboles") else 0x7a5536), trunks[sq], _tree_root), [null, null, null, null, null]]
		for k in TREE_COL.size():
			if leaves[sq][k].is_empty():
				continue
			mms[sq][1][k] = _multimesh(Parts.mesh(crown(k, 1.0)[0]), canopy[k], leaves[sq][k], _tree_root)
		for i in range(n, _tree_root.get_child_count()):
			var mi := _tree_root.get_child(i) as GeometryInstance3D
			_tree_mis[sq].append(mi)
			if far:
				mi.visibility_range_end = TREE_FAR
				mi.visibility_range_end_margin = 40.0      # (faded out over the last 40 m, not gone at once:
				mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF      # the user, 9 Dec 2026)
	var fms := {}
	for sq in fruits:
		fms[sq] = _multimesh(Parts.mesh("olive_fruit"), _fruit_mat, fruits[sq], _tree_root)
		var mi := _tree_root.get_child(-1) as GeometryInstance3D
		_tree_mis[sq].append(mi)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = FRUIT_FAR * (0.5 if far else 1.0)      # (on a phone: half as far)
		mi.visibility_range_end_margin = 10.0
	for t in trees:
		t["tm"] = mms[t["sq"]][0]
		t["lm"] = mms[t["sq"]][1][t["kind"]]
		t["fm"] = fms.get(t["sq"]) if int(t["fi"]) >= 0 else null
	_trunk_mm = mms[Vector2i.ZERO][0] if mms.has(Vector2i.ZERO) and not chunked else null
	for k in range(4):
		_leaf_mm[k] = mms[Vector2i.ZERO][1][k] if mms.has(Vector2i.ZERO) and not chunked else null

## removes a standing tree (visual + collider) and returns its record so the caller can spawn the falling one
func fell_tree(i: int) -> Dictionary:
	var t: Dictionary = tree_info[i]
	t["down"] = true
	var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(t["p"].x, -50.0, t["p"].y))
	(t["tm"] as MultiMesh).set_instance_transform(int(t["ti"]), gone)
	(t["lm"] as MultiMesh).set_instance_transform(int(t["leaf_i"]), gone)
	if t.get("fm") != null:
		(t["fm"] as MultiMesh).set_instance_transform(int(t["fi"]), gone)
	t["shape"].set_deferred("disabled", true)
	return t

## stands a felled tree up again where it was (props.gd: the next day, while nobody is looking)
func unfell_tree(i: int) -> void:
	var t: Dictionary = tree_info[i]
	if not t["down"]:
		return
	t["down"] = false
	(t["tm"] as MultiMesh).set_instance_transform(int(t["ti"]), t["xf_t"])
	(t["lm"] as MultiMesh).set_instance_transform(int(t["leaf_i"]), t["xf_l"])
	if t.get("fm") != null:
		(t["fm"] as MultiMesh).set_instance_transform(int(t["fi"]), t["xf_l"])
	t["shape"].set_deferred("disabled", false)

# ---------------- the windmill ----------------
## The "Molino del Tío Gerardo", with its yard and its corral: built by hand (molino.gd) when the map was baked with
## that plot left clear; on an older map, a plain white tower with four sails where the map says the mill is.
func _windmill() -> void:
	if not MapData.molino.is_empty():
		molino = MolinoS.new()
		molino.build(self)
		mill_blades = molino.sails          # (game.gd turns them)
		return
	var m := MapData.poi("Molino")
	var g := Node3D.new()
	g.position = MapData.at(m, -0.5)
	add_child(g)
	var tower := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 3.6; cm.bottom_radius = 4.4; cm.height = 9.0
	tower.mesh = cm
	tower.material_override = Parts.mat(0xfffaf0)
	tower.position.y = 4.5
	g.add_child(tower)
	g.add_child(Parts.part("cone", 0x4b4f58, Vector3(0, 10.8, 0), Vector3(4.2, 3.6, 4.2)))
	mill_blades = Node3D.new()
	mill_blades.position = Vector3(0, 8.6, 4.3)
	g.add_child(mill_blades)
	for i in range(4):
		var arm := Node3D.new()
		arm.rotation.z = i * PI / 2.0
		arm.add_child(Parts.part("box", 0x8a6a48, Vector3(0, 4.4, 0), Vector3(1.5, 8, 0.15)))
		mill_blades.add_child(arm)
	var cs := CylinderShape3D.new()
	cs.radius = 4.4
	cs.height = 10.0
	_shape(cs, MapData.at(m, 5.0))

## night 0..1; awake = the share of windows with a light on (most of them in the evening, few in the small hours)
func set_night(night: float, awake: float) -> void:
	if rotonda_terradas != null:
		rotonda_terradas.set_night(night)
	if acceso_sur != null:
		acceso_sur.set_night(night)
	for sm in facade_mats:
		sm.set_shader_parameter("night", night)
		sm.set_shader_parameter("awake", awake)

# ---------------- the town clock (on the town hall pediment, built in plaza.gd) ----------------
## hours as a decimal (17.25 = quarter past five)
func set_clock(hours: float) -> void:
	if cerveceria_terradas != null:
		cerveceria_terradas.set_clock(hours)
	for pair in _hands:
		pair[0].rotation.z = -fmod(hours, 12.0) / 12.0 * TAU
		pair[1].rotation.z = -fmod(hours, 1.0) * TAU

# ---------------- edge of the world ----------------
func _bounds() -> void:
	var cx := (MapData.xmin + MapData.xmax) / 2.0
	var cz := (MapData.zmin + MapData.zmax) / 2.0
	var w := MapData.xmax - MapData.xmin
	var d := MapData.zmax - MapData.zmin
	for e in [[Vector3(MapData.xmin - 5, 0, cz), Vector3(10, 300, d + 40)], [Vector3(MapData.xmax + 5, 0, cz), Vector3(10, 300, d + 40)],
			[Vector3(cx, 0, MapData.zmin - 5), Vector3(w + 40, 300, 10)], [Vector3(cx, 0, MapData.zmax + 5), Vector3(w + 40, 300, 10)]]:
		var bs := BoxShape3D.new()
		bs.size = e[1]
		_shape(bs, e[0])

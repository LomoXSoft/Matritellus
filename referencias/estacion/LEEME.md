# Estación de autobuses y el parque de detrás

La estación de autobuses del pueblo y el parque con aparcamiento que tiene al norte. Luis, 28/11/2026, con una captura
de Maps y una línea roja alrededor de las dos cosas: «Ponte ahora con la estación de autobuses y el parque que hay
detrás … que a la estación se pueda pasar».

**Estado**: **APROBADA por Luis el 28/11 («Visto bueno a ambos»: la estación y su parque)**, tras dos rondas (seis hojas de capturas). La segunda
ronda (abajo) cambia lo que dicen las secciones viejas sobre el interior, el nombre del bar, el tráfico y el azafrán.
No hay commit mío.

## Segunda ronda (28/11/2026)

Luis, a mis cuatro preguntas: «1. Entrar al edificio, que haya una ventanilla con una "vendedora de tickets" como
placeholder hasta que se me ocurra algo. Que diga que a donde quiere viajar en bus? Si los han quitado todos, o
conduces o compartes coche o te jodes. 2. Lo llamaremos El Stop 3. Buena idea, pon un par en las dársenas de detrás.
Uno que sea un Sumar (en vez de un Samara) y otro un Bolsa en vez de un ALSA. 4. Dentro de la estación cuando esté
terminada».

- **Interior** (`godot/scripts/estacion_dentro.gd`): recinto aparte en `INSIDE` = (1750, −485), 12 × 8,5 × 3,3 m
  (`HALF`, `D`, `TALL`), lejos del pueblo (215 m de cualquier calle), con su entrada en `MapData.decks`. Flecha verde
  ante la puerta de cristal (`estacion.gd` lo construye al final de `build()`; `entradas.gd` `shops()` lo lista).
  **Siempre abierto**: Luis no dio horario. Dentro: tabique de la taquilla (`PART` = 6 m) con dos ventanillas
  (`WINDOWS`; la 1 con cristal, rejilla y caja, la 2 con la persiana y «CERRADO»), «VENTA DE BILLETES», puerta
  «PRIVADO»; 20 asientos naranjas; tablón «SALIDAS» (`ROUTES`, todo «SUPRIMIDO»); puerta del bar cerrada, «CAFETERÍA
  EL STOP»; máquina «REFRESCOS»; «ASEOS»; corcho «AVISO … SERVICIOS SUPRIMIDOS HASTA NUEVO AVISO»; «CONSIGNA» de
  6 × 3 taquillas (`LOCKERS`, la de abajo de la columna `AJAR` entreabierta). Capa `1 << 10`, luces sin sombra.
- **La vendedora no es mía**: es de Sistemas (`godot/scripts/taquilla.gd`), en `dentro.clerk_spot` mirando `clerk_h`;
  el jugador en `client_spot`. Al cerrar la ronda le faltaba enchufarla. La línea de `SET_WORDS`
  (`["estacion", "dentro", "set_estacion"]`, en `entradas.gd`) la metí yo a petición suya.
- **Bar**: «CAFETERÍA EL STOP» (testero sur) y «EL STOP» (tambor).
- **Autocares** (`_coaches`, `COACHES`, `BUS`, `BUS_S`): «SUMAR» en la dársena 2 y «BOLSA» en la 4, morro adentro
  por el bordillo sesgado, inclinados como el asfalto. Modelo «Bus» de Poly by Google, **CC-BY 3.0**,
  https://poly.pizza/m/4CPpvEmrMoF (`tools/descargas/polypizza/bus/`, `tools/estacion/autocar.py` con `python -I`,
  `godot/assets/estacion/CREDITOS.txt`). Medidas del modelo: 45 de ancho (50 con espejos), 157,46 de largo, 48,81 de
  alto, frente a +z, ejes a +39,5 y −48, paneles a ±21,1; una textura-paleta de cinco colores (el blanco de la
  carrocería, (238,238,238), es lo que se repinta de azul para el Bolsa). Escala 0,052 → 8,2 m: uno de 10,5 m metía
  la cola más allá del eje del carril de detrás (5 m de asfalto).
- **Lazo cerrado al tráfico** (`_close_loop`, `shut`): `MapData.block` en los 20 tramos `service` de 639/641/642 a
  menos de 0,5 m de `RING`; la 638 (residencial, al este) sigue abierta. El jugador puede meter el coche: quedan
  3,07 m tras las colas.
- **Azafrán** (id `estacion`, escondido): en la taquilla entreabierta de la consigna. En el parque no hay.
- **Capturas**: `guion/fotos/estacion/05_autocares_y_stop.jpg`, `06_dentro.jpg`.
- **Trampas de esta ronda**: una prueba que tira un rayo a `level + 1,3` falla sobre el asfalto en cuesta (usar
  `MapData.height(p) + 1,2`); un marco puesto «a ras» del muro comparte plano con él aunque no se vea (7,73 m² en
  la primera auditoría del interior): los marcos van dentro del hueco y cada pieza acaba en la cara de la siguiente.
- **Pruebas**: `estacion` OK (9); `zfight solo=` de los tres scripts 0,00 m² exactos (interior 1,51 m² cercanos:
  carteles a 4–6 mm y caras tapadas); `aceras-suelos` OK (12) sin reescribir; `relief` OK (19); `dentro` OK (5). Vuelta completa sin dar.

## Cómo lo he entendido (por si hay que cambiarlo)

- **«Que se pueda pasar» = se pisa en su sitio.** La estación real es una marquesina abierta sobre columnas con un
  edificio bajo dentro: en el juego se camina bajo la cubierta, por el andén, entre las columnas y alrededor. El
  edificio (taquillas, sala, bar) es macizo, con las puertas dibujadas y cerradas. **No hay recinto interior.**
  Preguntado a Luis si quería entrar (sala de espera o bar por flecha verde, como las tiendas).
- **El parque, a mano y sin rehorneado**: está sobre el anillo peatonal del mapa (vía 643), así que el mapa ya lo
  deja libre de casas; lo mío pone el suelo y las cosas.
- En el juego pone «ESTACIÓN DE AUTOBUSES» (poste), «CAFETERÍA» en el tambor del bar (**sin nombre propio: pendiente
  de Luis**), «La Mancha» y la pancarta JORNADAS DEL AZAFRÁN / MADRIDEJOS · LA MANCHA en el techo del paso. Ni marcas
  de autobuses, ni teléfonos, ni horarios.

## Archivos

- `godot/scripts/estacion.gd` — la estación (sobre `obra.gd`). `READY := true` es la puerta del rehorneado.
- `godot/scripts/estacion_parque.gd` — el parque (sobre `obra.gd`, coordenadas del mapa).
- `tools/bake_godot.py` — `ESTACION_RC = '4687001VJ5648N'`, `estacion_built` (huella de la marquesina),
  `estacion = {'o': [361.6, 493.2], 'u': [0.8351, 0.5501]}`; el bloque de Catastro no se hornea y la huella entra en
  `block_list`. `map.json` trae la clave `estacion`; `MapData.estacion`; `world._build_estacion` no hace nada si falta.
- `world.gd`: pasos «the bus station» y «the park behind the bus station» tras «the football ground».
- `selftest.gd`: modo `--estacion` (23 vistas de día, 4 de noche, 3 con la cámara del juego:
  `godot/shots/estacion_<nombre>.png`), `_estacion_checks` (cinco comprobaciones), llamada en la completa.
- `tools/ign/estacion.jpg` + `.json` — ortofoto (x 305..435, z 425..575, 0,125 m/px).
- `guion/fotos/estacion/` — `01_estacion_fuera`, `02_estacion_cerca`, `03_parque`, `04_noche_y_juego` (capturas del
  juego). Las capturas de Street View y de Maps no se guardan en el proyecto.

## La estación (`estacion.gd`)

- **Marco**: `A` = (361,6, 493,2), `EU` = (0,8351, 0,5501) a lo largo, `EV` = (−0,5501, 0,8351) a lo ancho;
  `LEN` 28,8 × `WID` 18,45 m; alero `EAVE` 5,0 m, cumbrera +1,3; testeros en media luna (`END` 10 m).
  `map_at(u, v)` / `to_uv(p)` pasan de un marco a otro.
- **Suelos**: la isla es `RING` (los ejes de las calles del lazo, 23 puntos) menos las cápsulas de cada tramo k = 0 con
  su `MapData.fitted_hw`. Baldosa salmón a +0,06, asfalto de los autocares a +0,03 con cinco muescas en diente de
  sierra (`bays`), bordillos, paso de cebra, y la isleta verde (`pad`) al otro lado de la vía de servicio.
  `_lay_map` corta cada polígono por las facetas del relieve (celdas de 12 m de `MapData.rg`, dos triángulos cada una)
  y devuelve los metros cuadrados de triángulos que de verdad ha puesto.
- **Edificio**: cuerpo de ladrillo (3,3 m) con ventanas enrejadas y puerta principal acristalada; tambor blanco del
  bar (diez lados) con «CAFETERÍA»; cuarto de tambor de ladrillo en el testero este; terraza cerrada del bar.
- **Cubierta**: 22 columnas en anillo + 4 del techo del paso (`columns` 26), cerchas de celosía, chapa a dos aguas con
  fascias altas; el **techo del paso** (`PU0..PU1`, a 6,4 m) cruza la vía hasta la isleta y lleva la pancarta.
  Las cubiertas llevan losas de colisión (`solid`) desde el alero: la cámara del juego (`_clear_to` de `game.gd`,
  rayo en la capa 1) entra por debajo en vez de quedarse encima del tejado.
- **Cosas**: bancos, papelera, poste con el cartel, mesas altas y taburetes del bar, bolardos, 8 farolas (encienden de
  noche, sin sombras).
- `_no_furniture(island)`: `world.sin_muebles` recibe la isla en bandas de 2 m de fondo, cada una tan ancha como la
  isla por su mitad (ni muebles al azar ni coches aparcados al azar encima).

## El parque (`estacion_parque.gd`)

- **Suelo**: `PARK` (contorno por los ejes de las calles + su borde este propio) menos las cápsulas de las calles
  (k = 0) y los contornos de casas (`MapData.outlines` crecidos 5 cm) = `floor_poly`. **Una sola lámina** a +0,06: los
  parches se ponen en orden (alcorques de canto rodado, rojos, losa de la mesa, mantillo de la palmera, céspedes,
  isleta blanca, albero, mantillo del macizo, senda de albero, asfalto de las plazas), cada uno recortado de los
  anteriores (`_minus`), y el resto es adoquín. Nada va encima de nada («que no se apilen las capas del suelo»).
  Los bordillos sí van 2,5 cm sobre la lámina (tiras estrechas).
- **Aparcamiento**: el arco `ARC` con 21 rayas perpendiculares = 20 plazas (`bays`).
- **Cosas**: palmera con arbustos en la isleta blanca; banco de lamas oscuras, atril y cartel azul («MADRIDEJOS») en
  el cuadro de albero; seis árboles en alcorques y siete asientos blancos de hormigón; macizo con dos pinos y una mesa
  redonda de piedra con banco corrido; cuatro farolas de 7 m en el arco y dos más.
- **Aproximado**: la mesa redonda y todo el fondo (este) del parque salen solo de la ortofoto; del cartel azul no se
  conoce el contenido. Vendría bien una foto de móvil.

## Trampas (para la próxima vez)

- **Cortador dentro de un polígono**: `Geometry2D.clip_polygons(p, c)` con `c` entero dentro de `p` devuelve el
  contorno y un agujero; si se tira el agujero queda `p` entero y el parche encima (el parque puso 2080 m² sobre
  1641). `_cut` detecta el agujero y parte `p` en dos por la mitad del cortador antes de cortar.
- Un cortador no debe acabar justo en una arista de lo que corta (la senda `PATH` llega un metro más allá del borde).
- **Piezas pellizcadas**: `triangulate_polygon` devuelve vacío sin avisar y la pieza no se dibuja (10,33 m² del
  parque). Orden de los remedios: encoger 2 mm y volver a crecer (`offset_polygon`, callado) y triangular; solo si
  aún falta, `decompose_polygon_in_convex` en abanicos, que escribe «Convex decomposing failed!» en el registro cuando
  no puede (por eso va el último). Los triángulos se juntan primero y se ponen una vez. Lo que aun así no se pone se
  suma en `lost`.
- **Medir por triángulos puestos**, no por el área del polígono pedido: la prueba exige `paved` = área del suelo
  (±0,5 m²) y `lost` < 0,01.
- `MapData.road_edge_dist` cuenta también las sendas (k 2): sobre el anillo peatonal da distancias negativas. Contra
  el asfalto de coches, la prueba mide ella misma con los segmentos k = 0 (`seg_point`, `fitted_hw`).
- `world.sin_muebles` con la caja envolvente se llevaba las calles de alrededor: bandas.
- `Array(CONST)` es de solo lectura («Array is in read-only state»): `CONST.duplicate()`.
- `--check-only --script` no conoce los autoloads («Identifier not found: MapData»): sonda `SceneTree` con
  `load("res://scripts/x.gd").can_instantiate()`.
- `zfight solo=...` dice `ZFIGHT OK` encuentre lo que encuentre: leer la línea `ZFIGHT OBRA AUDIT`.

## Pruebas (28/11/2026)

- `python tools/run_tests.py estacion` → OK (5): 1225 piezas, 26 columnas, 25 huecos, 5 dársenas, 8 farolas;
  suelos 1369,8 m² de 1369,8 (isleta 35,70 de 35,70; 0,00 sin poner); parque 252 piezas, 9 árboles, 8 asientos,
  20 plazas, 6 farolas, 1641,4 m² de 1641,4 (0,00 sin poner); se cruza andando bajo el techo del paso y se rodea el
  testero este; lo más cercano que se levanta, a 0,70 m del asfalto ajustado.
- `zfight solo=estacion.gd`: 0,00 m² exactos (0,03 cercanos). `zfight solo=estacion_parque.gd`: 0,00 m² exactos.
- `aceras-suelos` OK (12) tras `aceras-suelos escribe` (avisado Sistemas).
- `python tools/cache_casas_check.py` → CACHE CASAS OK (3098 mallas, 3566 casas).
- **`relief` 18/19**: falla «houses meet their street» por su umbral (`aw["fronts"] > 2700` en `selftest.gd`; quedan
  2670 fachadas genéricas). No es geometría mía: el rehorneado quitó 22 registros de muro, o sea que ya estaba por
  debajo antes. Avisados Texturas y Sistemas; la línea no es mía. **La completa fallará ahí hasta que se baje.**
- La completa no se ha pasado.

## Abierto

- De Sistemas ya no falta nada: la vendedora (`taquilla.gd`, prueba `taquilla`) está enganchada en `game.gd` y el
  crédito del autocar en los créditos (`loc.gd`).
- **Autocares cortos a propósito** (8,2 m): de tamaño real no caben sin mover el carril de detrás.
- **Parque**: su lado lejano y la mesa redonda salen solo de la ortofoto (una foto de móvil ayudaría); sin azafrán
  (el propuesto en el macizo de arbustos no se puso: Luis solo habló del de dentro de la estación).

# Pizzería «Los Sorpasso»

Luis, 29/11/2026: «Vamos con la pizzería Los Soprano (que llamaremos Los Sorpasso) que está justo enfrente de la
farola. De momento sin poder pasar, pero con el sistema de abierto y cerrado». Y, al ver la primera versión: «Los
matojos están bien ahí, sin azafrán. Y tiene muchas diferencias respecto al original».

**Estado**: APROBADA por Luis el 29/11/2026 («Visto bueno.»), rehecha sobre Street View y con las sillas giradas. Sin azafrán. Commit: lo hace Sistemas.

## Qué es

La pizzería del Paseo del Cristo, frente a la rotonda de la estación de autobuses (la de la farola). En el juego,
hacia (358, 561). Catastro: parcela 4685002VJ5648N, una sola parte de una planta. Horario real (Google Maps): jueves
a sábado 15–24, domingo 15–23:30, lunes a miércoles cerrado.

Street View, noviembre de 2024 (las capturas no salen del navegador). La vista buena es la que se toma casi de frente
desde el otro lado de la calle: 39.4641736, −3.529236, rumbo 188, fov 25. **El `fov` de la URL es vertical**: la
escala en la fachada es (225 / tan(fov/2)) / distancia, con la ventana de 800 × 450. Otras: delante (39.4640579,
−3.5293367), al oeste (39.4641005, −3.5294344), y agosto de 2019 desde la Calle del Amarguillo (39.46392, −3.5291976).

Lo que se ve: casa baja crema, 4,3 m de muro sobre la terraza, tejado de chapa gris; dos ventanas anchas de arco
rebajado con reja y persiana color teja; puerta ancha con reja blanca; cartel rojo grande centrado sobre la puerta
(dos palabras pequeñas arriba, el nombre en letras negras) y rótulo blanco con letras rojas debajo; un farol antiguo
junto a la esquina este; una caja de alarma alta a la derecha. Delante, la acera elevada de hormigón con barandilla
oscura: escalones en el extremo este hacia el Amarguillo, y en el oeste escalones junto a la casa y rampa por el lado
de la calle. Un árbol grande al pie de la rampa. A la derecha de la puerta el muro es liso (no hay ventanita).

## Cómo está hecha

- `godot/scripts/sorpasso.gd` (`world.sorpasso`), sobre `obra.gd`. **Con horneado** (hecho una vez, 29/11): bloque
  `SORPASSO_RC` en `tools/bake_godot.py`, clave `sorpasso` del mapa, `MapData.sorpasso`. Rehacerla no pidió otro.
- Marco: x desde el extremo este hacia el oeste, z hacia la calle (norte), y = 0 el suelo. `F` 0,6 (terraza), `TOP`
  4,9, `OUTER` 4,2 (fondo de la terraza), `DEPTH` 2,6 (carril junto al muro, al lado de la rampa), `STEP` 0,4 (tres
  huellas en cada extremo), `RAMP_X` 10,9, `ARCH` 0,22. Ventanas en x 0,9–3,25 y 4,15–6,7; puerta 8,6–10,4.
- `_arch(r)`: el arco rebajado de una ventana sobre un hueco rectangular de `masonry` (dos piezas en las esquinas
  altas y su intradós).
- Abierto y cerrado (patrón de `kebabdeluxe.gd`): `OPENS`, `SHUTS`, `open_at(day, hour)` (empieza por `golismeo()`),
  `_process`, `set_open`. Cerrado: persianas bajadas, reja en la puerta, sillas apiladas y mesas contra el muro.
  Abierto: cristales encendidos, reja plegada, cuatro mesas con sus sillas. `force(on)` fija el estado para las fotos.
- Se pisa: 5 suelos en `MapData.decks` (terraza, carril, los dos tramos de escalones y la rampa, estos con `grad`).
  El muro de la terraza con su barandilla para. No se entra: sin flecha ni interior.
- Sillas de las mesas (estado abierto): asiento hacia la mesa y respaldo fuera (giro `-a - PI / 2.0`; el respaldo de
  `_chair` está en su -z). Estaban al revés; Luis, 29/11: «Las sillas estaban al revés. Mismo caso que kebab luis».
- Sillas apiladas (estado cerrado): asiento hacia la pared y respaldo hacia la calle, como en Street View (nov. 2024).
  Estaban con el respaldo contra la fachada; Luis, 29/11: «las sillas siguen al revés».

## Lo que no es igual, a propósito

- La calle real baja hacia el este: la terraza real está a un metro sobre la calzada en ese extremo y a ras en el
  oeste. En el juego el suelo es llano y la terraza queda a 0,6 m en todo el frente.
- En el juego hay el doble de distancia entre fachada y calzada: la terraza llena la franja hasta la acera del mapa
  (4,2 m; la real, unos 3 m, con la calzada al pie del muro).
- La casa de la derecha (portal de piedra, tres plantas) es de Texturas; el pavimento ajedrezado de su puerta no está.
- Mesas y sillas sencillas, sin gente. El cartel no se enciende de noche.

## Azafrán

Ninguno: Luis, 29/11/2026, «sin azafrán».

## Pruebas

- `python tools/run_tests.py sorpasso --timeout 600`: 3/3 (476 piezas, 5 suelos, 1 farol; horario y los dos
  aspectos; se sube por los escalones de los dos extremos y por la rampa).
- `zfight solo=sorpasso.gd`: exacto 0,00 m², cerca 0,00 m².
- `aceras-suelos`: 12/12 sin `escribe`.
- Fotos: `python tools/run_tests.py "vistas=..." hora=18 sorpasso-abierto` para el estado abierto. Las cámaras de
  Street View en el juego: enfrente (366.4, 533.7), delante (357.8, 546.5), oeste (349.4, 541.8), a 2,5 m.
- No he pasado la completa; el tráfico no se ha mirado.

## Ficheros

- `godot/scripts/sorpasso.gd`; `tools/bake_godot.py`, `godot/scripts/map_data.gd`, `godot/scripts/world.gd`,
  `godot/scripts/selftest.gd` (líneas insertadas); `godot/data/map.json` (horneado).
- `guion/fotos/sorpasso/01_antes_ahora.jpg` (primera versión) y `02_repaso.jpg` (rehecha; sus vistas de abierto son de antes de girar las sillas) y `03_sillas.jpg` (las sillas de las mesas ya del derecho) y `04_pilas.jpg` (las pilas del cerrado ya del derecho; los paneles de cerrado de `02_repaso.jpg` son de antes); capturas del juego.

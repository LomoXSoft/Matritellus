# La torre del depósito del agua

Luis, 29/11/2026, con una foto suya y el enlace de Google Maps: «La torre ortogonal (que llamaremos la torre del depósito del agua)».

**Estado**: **APROBADA** por Luis el 29/11 («Visto bueno»), con su recinto y el nombre de la compañía. Antes, el
mismo día: «Tiene muy buena pinta, falta el muro de alrededor». **Es decorado**: «De momento es decorado. Ya veré si
extendemos el área de juego». Sin commit (lo hace Sistemas).

## Qué es

La torre octogonal del depósito de agua, al suroeste del pueblo, junto a la carretera de la ermita de Valdehierro.
Catastro (parcela 45088A08300089, parte 1) la dibuja como un círculo de 6,5 m centrado en (−974,0, 2011,05) del
juego: **111 m al sur del borde del mapa**. Se ha puesto en su sitio real, como el toro de Osborne: se ve desde el
pueblo y en una partida normal no se llega hasta ella. Está hecha entera y maciza por si un día se llega con un
cambio de zona.

Fuentes: la foto de Luis (desde el suroeste, lejana: de ahí las proporciones y la cara suroeste) y Street View de
noviembre de 2024 desde tres puntos de la carretera (este, noreste y sur-suroeste). Ni la foto ni las capturas de
Street View están en el proyecto. Las posiciones de los panoramas de Google van unos 5 m desplazadas respecto a
Catastro: manda Catastro.

## Cómo está hecha

- `godot/scripts/torreagua.gd` (`world.torre_agua`), sobre `obra.gd`. **Sin horneado**, sin clave en el mapa.
- Marco: origen en el centro de la torre, a ras del llano; x al este, z al sur. Ocho caras: la 0 mira a 6° (norte),
  la 1 al noreste... la 7 al noroeste (`TURN`, `_n(k)`, `_side(k, a)` pone el marco de una cara, `_corner(k, a, y)`
  la arista entre la cara k y la k+1).
- Medidas: 6 m entre caras (`A` 3,0) hasta 17,4 m (`FLARE`); ensanche hasta 19,6 (`TANK`); depósito de 7,9 m
  (`A_TANK` 3,95) hasta el alero a 24,2 (`EAVES`); tejado a 25,5 (`APEX`); pararrayos 2,4 m más. Cenefas a 3,9, 9,0
  y 13,9 (`BANDS`).
- Bandas teja de 0,2 m a cada lado de cada arista y en cada planta, zócalo teja de 0,9 m. Ventanas con marco teja:
  caras pares (N, E, S, O) en la planta 1 (con reja) y la 3; caras impares en la 2 y la 4. Puerta azul en la cara
  noreste. Óculo con marco lobulado en cada cara del depósito, cornisa con dentellones, tejado de teja de ocho
  aguas con sus limas.
- Parabólicas (caras S y O en la planta 3, SO en la 4), antenas de panel (SO y NE, planta 4) y un látigo en la
  cara sur.
- La compañía de aguas: la marca de verdad no se pone. En el juego se llama **Aguagestión** (Luis, 29/11: «En vez
  de gestagua que la empresa se llame aguagestión»). Va escrito «AGUAGESTIÓN» sobre un emblema propio (tres
  bandas: azul, verde agua y verde) en un tablero claro en las caras SE y SO del depósito, que es donde la real
  lleva el suyo, y en el aviso de la cancela (`COMPANY`).
- El blanco es un material propio («blanco», sin luz propia): el «white» del kit brilla un poco y de noche, en
  mitad del llano, la torre parecía una lámpara.
- Al lado, sencillos: el depósito redondo de hormigón (`TANK_AT`, centro 20,7 m al norte y 2 m al este, radio
  10 m, 3,9 m de alto, con su escalera) y la caseta blanca de la parte 3 de Catastro, con tejado de teja y portón
  azul hacia la carretera.
- Suelo: fuera del mapa el terreno sigue desde la última fila del relieve (solo cambia con la x) y no tiene nada
  sólido. `level = MapData.height(WHERE)` da ese mismo suelo. **Cae hacia el oeste**: 2,2 m entre la torre y el
  borde oeste del recinto. Cada pieza toma su altura con `ground()` en su sitio.

## El recinto (29/11, «falta el muro de alrededor»)

- **El depósito grande** (`_big_tank`): cubierto, redondo, al suroeste de la torre; centro (−995,3, 2027,5) del
  juego, radio 19,3 m (ortofoto). La foto de Luis está hecha desde su techo. Pared blanca con una línea teja bajo
  el borde, techo de tela asfáltica dentro de un reborde blanco. Su techo queda 0,8 m sobre el pie de la torre
  (`BIG_TOP`) y, como el suelo cae, más de 2 m sobre el suelo por el oeste, igual que el de verdad.
- **La caseta de válvulas** (`_pump_house`), en el borde sur del depósito grande (parte 2 de Catastro y lo que se
  ve en la ortofoto): blanca con bandas teja como la torre, techo plano, ventana al sur y puerta azul al techo.
- **El cerramiento** (`_fence_run`, `_post`, `_gate`): murete de ladrillo de 0,5 m que escalona con el terreno, un
  machón de ladrillo en cada quiebro, postes verdes cada 3 m con la cabeza doblada hacia fuera y malla hasta 2 m.
  Cancela azul de dos hojas (chapa abajo, barrotes arriba) entre dos pilares de ladrillo de 2,3 m, mirando a la
  carretera; cerrada. Dos avisos en la cancela: uno en blanco y el de la compañía, con «AGUAGESTIÓN» y su emblema.
- Trazado, en dos tramos (`RUN_N`, `RUN_W`), 204 m: del pilar norte de la cancela al depósito redondo, y del otro
  lado del depósito redondo por el oeste y el sur hasta el pilar sur. El depósito redondo cierra el hueco.
  **Qué está visto y qué no**: el lado de la carretera (cancela, pilares, murete, postes, malla) es de Street
  View; el oeste y el suroeste están calcados de la línea que se ve en la ortofoto del PNOA
  (`tools/ign/torre_agua.jpg`, 0,125 m/px, con `tools/fetch_ortho.py`); el norte, que cierra contra el depósito
  redondo, es supuesto. Todo con la misma factura.
- Los dos depósitos redondos no están en Catastro: sitio y tamaño salen de la ortofoto.
- No rellena `yard`, `decks`, `sin_muebles` ni `lamp_spots`. Sólidos: torre, depósito redondo, caseta, depósito
  grande, caseta de válvulas, un muro fino por cada tramo del cerramiento (nunca un prisma del perímetro: es
  cóncavo) y la cancela.

## Lo que no está

El mástil alto con vientos que hay al oeste, la torre eléctrica, dos casetas pequeñas al oeste del depósito
redondo (una cae donde la escalera del depósito), los árboles de la carretera, la carretera misma y los caminos (en
el juego ahí solo hay campo), la rampa de hormigón de la cancela.

## Azafrán

Ninguno, y no se propone: no se llega hasta la torre.

## Pruebas

- `python tools/run_tests.py torreagua --timeout 600`: 4/4 (construida, 904 piezas; a 111 m pasado el borde sur y
  25,5 m de alto; el pie a la altura del llano y la pared para; el cerramiento mide 204 m y la cancela para a
  quien entra desde la carretera).
- `zfight solo=torreagua.gd`: exacto 0,00 m², cerca 0,00 m² (con el recinto).
- `aceras-suelos` (sin escribir, a petición de Sistemas): 12/12, ninguna entrada de `torreagua.gd` y
  `data/aceras_suelos.json` al día. Sistemas confirma que ninguna comprobación de la completa exige que un lugar
  de `obra.gd` o un sólido esté dentro del mapa; solo `_limite_checks` mide distancias y mira `g.places`, talleres
  y `MapData.pois`: **la torre no debe tener ni lugar ni poi**.
- No he pasado la completa.

## Ficheros

- `godot/scripts/torreagua.gd` (nuevo); `godot/scripts/world.gd` y `godot/scripts/selftest.gd` (líneas insertadas).
- `guion/fotos/torre_agua/01_torre.jpg`, `02_recinto.jpg` y `03_aguagestion.jpg` (capturas del juego).
- `tools/ign/torre_agua.jpg` y `.json` (ortofoto del PNOA de la zona).

# Campo nuevo de fútbol

El campo de fútbol del pueblo, al norte del Polideportivo Municipal (al otro lado de su calle) y al este del Camino
Viejo de Tembleque. Luis, 28/11/2026, con una captura de Maps («campo nuevo»): «Pues aprovechando que tenemos el
Polideportivo podemos hacer el campo nuevo de fútbol, que está al lado. Aunque esté la puerta abierta será mejor
hagamos que se pueda "entrar" y ver el "exterior" como en la plaza de toros. Porque me gustaría poner eventos aquí en
el futuro y será más fácil si dentro del juego es un recinto aparte.» Luego, seis fotos: «Fotos por dentro».
En el juego pone CAMPO DE FÚTBOL (pintado en la tapia, como en la real).

**Estado**: **VISTO BUENO de Luis el 28/11/2026 («Visto bueno»)**, tras el azafrán y la segunda entrada. Azafrán
escondido puesto a petición suya (ver abajo). Este script no pone a nadie dentro; Sistemas cuelga gente del recinto
con su `futbol.gd` (apuestas de fútbol) leyendo estas constantes: avisarle antes de cambiarlas. No hay commit mío.

## Cómo lo he entendido (por si hay que cambiarlo)

- **Dos campos de un mismo script**: el del pueblo, que se ve desde las calles y desde el aire, y **el que se pisa**,
  un recinto aparte lejos del pueblo al que se entra por la flecha verde del portillo de la puerta sur («Entrar»),
  como en las tiendas y el Polideportivo. La plaza de toros no tiene «Entrar» (se pisa en su sitio); aquí Luis pidió
  recinto aparte para los eventos.
- En el pueblo no se entra: tapias, puertas y portillo son sólidos. Por el portillo abierto se ve el césped.
- **Dos entradas** (Luis, 28/11/2026, con dos capturas de Street View: «Solo añadir que se pueda entrar por las dos
  entradas. Una que da a la parte de arriba del campo y otra a la de abajo»): la de abajo es el portillo de la
  puerta sur; la de arriba, la puerta azul del Camino al norte de la grada (v −51,6..−47), con su portillo dibujado
  en la chapa, cerrado como en la foto, en v −48,3 (`CAMINO_V`). Un recinto, dos puertas: la clase `Camino` de
  `camponuevo_dentro.gd` es un lugar más para `entradas.gd` con el mismo `set_id` ("camponuevo", como la trasera
  del Merkocarry); dentro, las dos flechas son salida. Por la del Camino entras 5,6 m dentro, mirando al este, y
  sales a la losa del pie de la tapia. `["camponuevo", "camino", "set_campo"]` ya está en `SET_WORDS` (lo puso Sistemas); `dentro` OK (5).
- Siempre abierto (no se pidió horario).

## Dónde y quién

- Código: `godot/scripts/camponuevo.gd` (todo el campo, sobre el kit `obra.gd`; `plano` = el recinto) y
  `godot/scripts/camponuevo_dentro.gd` (hereda del anterior: suelos, lo que asoma por encima de las tapias, mostrar
  y ocultar). El primero carga el segundo con `load()` en `build` (con `preload` habría un ciclo).
- Dibujos: `tools/camponuevo/dibujos.py` → `godot/assets/camponuevo/` (`campo.png`, `futbol.png`, `bar.png`: Times
  negrita en azul). Los anuncios y el emblema son los del Polideportivo (`godot/assets/polideportivo/`).
- Ortofoto del PNOA: `tools/ign/campo_nuevo.jpg` y `.json` (con `tools/fetch_ortho.py`; x −120..90, z −1215..−1045).
- **Sin rehorneado**. El mapa ya trae el césped y las pistas de tenis como áreas verdes (debajo de lo mío).
- En `world.gd` (`CampoNuevoS`, `camponuevo`, paso «the football ground» tras el del Polideportivo), `entradas.gd`
  (`shops()`) y `selftest.gd` (modo `--camponuevo`, `_camponuevo_checks`, llamada en la completa) solo hay líneas
  añadidas.
- **`polideportivo.gd`** pierde la tapia blanca del campo, sus once cipreses y la losa de su pie: ahora los pone el
  campo (la tapia lleva la entrada y las letras).

## Marco y medidas

- Origen O = (−8,26, −1120,52), el punto central; girado 9,5°: `EU` = (0,98629, 0,16505) (u, al este),
  `EV` = (−0,16505, 0,98629) (v, al sur). El Polideportivo está girado 9,0°: su esquina noroeste cae en (−21,4, 78,8).
- Terreno de juego ±30,8 × ±48; césped ±33 × ±50. Tapias (cara exterior): oeste u −47,2 (ojo: en el Camino el
  cuerpo de la tapia queda 22 cm al oeste de esa línea, por el sentido en que se llaman; la grada sí está en ella),
  norte v −61,8, sur v 66,5;
  este quebrada (`EAST`), a 25 cm de la pared del taller. 3 m de alto, blancas, con albardilla.
- Entrada sur: dos taquillas (u 9,2..14,2 y 20,3..25,8, v 61,5..66,5) y entre ellas la puerta azul de chapa, 2,85 m,
  con el portillo abierto (0,95 × 1,95) en u 16,55. «CAMPO» centrado en u 7,7 y «DE FÚTBOL» en u 29,3, las dos al
  mismo tamaño (`LETTER`, capitales de 1,2 m). De u 46,5 a 58,6 la tapia es de ladrillo, con una puerta gris.
- Camino: puerta azul al norte (v −51,6..−47) y al sur (v 43..46,5); puerta doble azul en la espalda de la grada.
  Losa de 2,4 m al pie de la tapia y olmos cada 11,6 m (u −50,3) en su redondel blanco.
- Grada: v −40,5..36,7, frente en u −36,2, diez filas (huella 0,85, tabica 0,4), paseo arriba a 5,1 m, peto a 6 m.
  Visera sobre v ±12,5 (9,3 m atrás, 10,3 delante), colgada de cinco mástiles de celosía rojo óxido tras la tapia.
  Su espalda al Camino: el muro mismo es blanco hasta 3,03 m y crema encima; banda de ventanitas, puerta azul bajo
  la visera, tablón y dos aparatos de aire. Su marco es `face(norte, sur)` (el extremo izquierdo visto desde el
  Camino primero): al revés, todo eso se construye DENTRO del muro (pasó; lo cazó la línea AUDIT de zfight).
  Asientos: azul grisáceo en los extremos; rojo, amarillo, azul y rojo bajo la visera. En el pueblo, sin asientos:
  una banda de color por fila (se ve desde lejos).
- Cuatro torres de focos de celosía, 17 m. Barandilla galvanizada alrededor del césped con tres huecos. Dos
  banquillos de túnel. Porterías con red. Rayas blancas de fútbol 11 y naranjas de fútbol 7.
- Al este, tras un muro blanco con puerta azul: dos pistas de tenis con valla y un patio de baloncesto (no se pisan).
- Bar en la esquina suroeste, con mesas y sillas (solo en el recinto).
- Anuncios (solo en el recinto): 24, de las tiendas del propio juego; ninguna marca real, teléfono ni dirección.

## El recinto que se pisa

- `INSIDE` = (−180, −1730): el llano más liso del borde del mapa (medio metro de relieve). Sus tapias quedan a 99 m
  de la pista más cercana; los demás recintos, a más de 950 m.
- **Al aire libre**: no usa la capa 11 (le da el sol y la noche del pueblo), `room_at` devuelve `{}` y vale la
  cámara de calle (a 4,4 m por estar «dentro»). Lleva `al_aire = true` por si Sistemas quiere tratarlo distinto.
- **Solo existe mientras estás dentro** (`_show`): fuera queda invisible, sin colisión y con sus suelos apagados
  (pone a 0 `half`/`r2` de sus propios suelos en `MapData.decks` y `MapData._deck_n = -1` para que se rehaga la
  rejilla). Así no se ven torres de 17 m en mitad del campo desde las pistas del norte.
- Suelos: el llano, cinco escaleras al pie de la grada, siete pasillos de escalera y el paseo de arriba. Los bloques
  de asientos son sólidos: se sube por las escaleras y se anda por arriba.
- Al entrar miras al campo (`_face_in` repite lo que hace `_use_door` con el rumbo de este recinto; `_use_door` gira
  a todos hacia +z). Apareces 5,6 m dentro, para que la cámara no se quede fuera de la puerta. Al salir apareces en
  la acera, ante el retranqueo, de espaldas a la puerta.
- Lo que asoma por encima de las tapias es un fondo sencillo: la tierra (35 m alrededor y un talud de 25; no más,
  que una pista del mapa pasa a menos de 100 m), el Camino, la calle del sur, el Polideportivo en
  ladrillo con sus cuatro cubiertas, y dos naves blancas al este (aproximadas).
- Focos: encendidos de 19:45 a medianoche, todos los días, en los dos campos. Sin sombras.

## Aproximado o sin fuente

- Torres del este (su sitio exacto), sitio de los banquillos, colores de los asientos (de una foto antigua), alto
  de las letras, las naves del fondo, el bar por dentro (solo su frente).
- Chopos de dentro de la tapia sur y de detrás de la norte: de la ortofoto, a ojo.

## Para Sistemas (avisado el 28/11)

- `_dentro_checks` exige palabras para cada recinto: Sistemas ya puso `"set_campo"` en `loc.gd` y
  `["camponuevo", "dentro", "set_campo"]` en `SET_WORDS`.
- `SET_NEAR` (60 m) es menor que el recinto: la portería del fondo está a 110 m de `in_door`. `set_at` solo lo usan
  `way_to` y `where_words` (dónde está un personaje para los objetivos); al jugador no le afecta. Para eventos con
  gente al fondo del campo hará falta un alcance propio.
- Dentro no llueve ni entran llamadas (reglas de `indoors`), aunque sea al aire libre.

## Azafrán escondido (puesto)

Luis, 28/11/2026: «Pon el azafrán en lo alto de la grada». En el recinto (`camponuevo_dentro.gd`, `_saffron`): en el
paseo de arriba de la grada, en su final norte (u −46,5, v −39,1), contra el muro de atrás, tras la última fila. Hay
que subir y andar el paseo hasta el fondo. En `game.flowers` con `"id": "camponuevo"` y `"hidden": true`.

- Una flor se coge al pasar a 1,26 m **en planta**, sin mirar la altura: está a 1,6 m del suelo más cercano que se
  pisa abajo (tras el muro del extremo de la grada), así que desde abajo no se alcanza. No acercarla a ese extremo.
- Desde el césped apenas se adivina su halo por encima de los asientos.

## Suelos para los pies (`aceras-suelos`)

- El interior del campo del pueblo no se pisa: sus suelos llevan claves propias (`cn_pav`, `cn_cemento`,
  `cn_cesped_a/b`, `cn_tenis`, `cn_tenis_rojo`, `cn_raya`, `cn_raya7`, `cn_franja`) y están en `SUELO_NO` de
  `selftest.gd`. Sin eso `data/aceras_suelos.json` crecía en 65.778 cuadros.
- El recinto está en `SUELO_FUERA` (dentro te sostienen sus propios suelos de `MapData.decks`).
- `godot/data/aceras_suelos.json` reescrito con `aceras-suelos escribe`: entran las losas de fuera (la del Camino
  y la del pie de la tapia sur) y salen los 28 cuadros de la losa que ponía el Polideportivo.

## Pruebas (28/11)

`camponuevo` OK (6), `polideportivo` OK (10), `aceras-suelos` OK (12) tras `escribe`, `relief` OK (19),
`zfight solo=camponuevo.gd`: 0,05 m² exactos; `zfight solo=camponuevo_dentro.gd` (el modo muestra el recinto para
medirlo): 0,01 m². **El modo dice OK siempre: hay que leer la línea `ZFIGHT OBRA AUDIT`.** El paso «the football
ground» tarda 230 ms al cargar (los dos campos). La completa no se ha pasado.

## Fotos

Capturas del juego en `guion/fotos/campo_nuevo/` (`campo_nuevo_fuera.jpg`, `_dentro.jpg`, `_juego.jpg`, `_azafran.jpg`, `_camino.jpg`). Las fotos
de Luis y las de Street View se quedan fuera del proyecto.

## Paso a las pistas de tenis (29/11/2026)

A petición de Sistemas (dos tenistas encargados por Luis, en `tenis.gd`). Solo en el recinto por dentro: puerta del muro entre el campo y las pistas abierta, puerta abierta en la malla frente a ella (`_fence_gate`), y lo que para (`_courts_solid`: malla, redes, hojas). Se pisa el interior de la malla (u 45,2–62,6, v −54,2–15,8); el patio de las canastas sigue cerrado. Sitio para hablar junto a la red: (u 46,6, v −2,0). Prueba `camponuevo-pistas` (3). Hoja `guion/fotos/campo_nuevo/pistas_paso.jpg`. Luis no lo había visto al escribir esto.

**Visto bueno de Luis, 29/11/2026:** «Está bien así la pista de tenis».

# Clínica Veterinaria Matritellus

El Centro Veterinario Madridejos real, en la calle del Arroyuelo Medio. Luis, 29/11/2026, con una foto de Google Maps:
«Vamos con el centro veterinario madridejos. Lo llamaremos Clínica Veterinaria Matritellus» y «Sin azafrán pero con
galletas para perro en la puerta».

El mismo día, con una foto del interior real y otra de un perro apoyado en el mostrador: «Haz el interior de la
clínica, tenemos una foto en la que se ve la puerta de entrada y el mostrador. Después solo había una pequeña sala de
espera con sillas y dos puertas paralelas (cerradas). Que aparezcan las galletas para perro dentro y que en el
mostrador te reciba un cocker spaniel adulto apoyado en el mostrador como si trabajase allí».

**Estado**: fachada e interior construidos y enseñados a Luis el 29/11/2026 (hojas en `guion/fotos/veterinario/`).
**VISTO BUENO de Luis el 29/11/2026** («Visto bueno»), a la fachada y al interior. Sin commit mío.

## Dónde

- Catastro 4094306VJ5649S: parte 1 (dos plantas, en L), parte 2 (la franja de 0,65 m de la planta alta que vuela
  sobre la acera, que Catastro da como «una planta») y parte 3 (patio cubierto, una planta).
- En el mapa del juego la fachada (12,5 m, de (-153.64, -212.35) a (-150.2, -224.31), con una esquina de 10° en
  (-152.04, -216.32)) da a la carretera 606, sin nombre y de sentido único, que sale del Arroyuelo Medio hacia el norte.
- Era un bloque genérico de Catastro: se quita con **rebake** (`VET_RC` en `tools/bake_godot.py`, con la puerta
  `const READY := true` del script). Sin cambios de relieve ni de calles.

## De dónde salen las medidas

- La planta, de Catastro (`tools/catastro/`), con dos decimales.
- La fachada, de la foto de Luis y de Street View de noviembre de 2024 (dos panoramas de la calle principal, a unos
  20 m): alturas a ojo contra la puerta de madera (2,5 m con su montante).
- La ortofoto del IGN (`tools/ign/vet.jpg`) solo confirma la azotea rojiza y el patio.
- Las capturas de Street View y la foto de Luis se quedan en el borrador de la sesión, no en el proyecto.

## Qué se ve

- Planta baja de losas de arenisca clara (`stone_tile_wall` teñida), zócalo más oscuro hasta 0,95 m. De sur a norte:
  dos plaquitas en blanco, la puerta de aluminio blanco y cristal de la clínica, el escaparate (sacos y latas sin
  marca, un rascador), el toldo recogido y su rótulo; pasada la esquina, ventana con reja blanca y el rótulo grande,
  la puerta de madera oscura tachonada de la casa con su montante de reja, otra ventana con reja y persiana bajada,
  la portezuela gris de los contadores.
- Planta alta de revoco naranja, medio metro en voladizo: tres ventanas de aluminio blanco (persiana a medias,
  bajada, casi subida), cajón de revoco bajo las dos del norte, la farola municipal en su brazo (sin luz propia).
- Peto de la azotea: cuatro tramos altos cuyo remate sube 14 cm hacia el norte, barandilla con malla verde entre
  ellos; la antena.
- Medianeras de cemento, azotea de baldosa roja, techo plano del patio. La tapia de ladrillo con puerta blanca de
  hierro que cierra el hueco hasta la casa del norte (en la realidad es del número 65).
- Delante, la acera alta de su fila (ver más abajo) y los dos árboles recortados sobre ella; el del norte, inclinado
  como el real. Si el mapa no trae esa acera alta, pone la suya propia de antes (de la pared hasta donde acaba la
  acera del mapa, con bordillo).

## Rótulos (palabras de Luis)

- Sobre el escaparate: «CLÍNICA VETERINARIA».
- El grande: «CLÍNICA VETERINARIA», «MATRITELLUS», «ALIMENTACIÓN · ACCESORIOS», con una huella de perro.
- La banderola de la esquina sur de la planta alta: «CLÍNICA / VETERINARIA / MATRITELLUS» por las dos caras.
- Ni el nombre real, ni teléfonos, ni números de casa, ni marcas.

## El interior (`godot/scripts/veterinario_dentro.gd`)

Un decorado aparte en (-1050, 1500), al que lleva la flecha verde de la puerta (`entradas.gd`). 4,6 m de ancho y 7,9
de fondo. De la foto de Luis (tomada desde dentro, mirando a la puerta):

- Azulejo blanco de 20 cm en todas las paredes, suelo de baldosa beige.
- La entrada en un extremo de la pared de la calle: puerta doble de aluminio blanco y cristal bajo un montante de
  medio punto con celosía. Al lado, tras el mostrador, el escaparate visto por detrás. (Por fuera la puerta es de una
  hoja, como en Street View; por dentro sigo la foto.)
- El mostrador, una L de granito gris sobre frente de azulejo: un brazo entra desde la pared de la calle junto a la
  puerta (el monitor viejo, el teclado, y el cocker); el otro cruza hasta la pared (el dispensador de galletas de
  alambre rojo con seis cubetas, su cartel «GALLETAS / PARA PERROS», una caja amarilla, revistas).
- Enfrente, estantes de sacos sin marca sobre base roja y un cuadro con una huella; correas colgadas junto al final
  del mostrador; bolsitas en un expositor de alambre junto a la puerta; paragüero, felpudo; un rótulo luminoso con la
  huella y «MATRITELLUS» sobre el escaparate.
- Tras el mostrador, estantes de cajitas en la pared.
- Pasado un hueco ancho con el rótulo «SALA DE ESPERA»: seis sillas azules, mesita con revistas, báscula de suelo,
  corcho con papeles en blanco, planta, reloj, y al fondo las dos puertas blancas cerradas, «CONSULTA 1» y
  «CONSULTA 2».
- Fuera: todas las marcas de la foto («TIENDA ESPECIALIZADA» es un texto sobreimpreso en la foto, no del local) y la
  persona de la otra foto. Las fotos de Luis no están en el proyecto.

**Horario** (el real, de Google Maps): lunes a viernes 10:00-13:30 y 17:30-20:30, sábados 10:00-13:00, domingos
cerrado. `veterinario.gd` `open_at` empieza por `if golismeo(): return true`. Un cartelito en el cristal de la puerta
dice ABIERTO o CERRADO.

**Cámara**: la entrada no está en el centro de su pared, así que el decorado da su propia `room_at` a `entradas.gd`:
la tienda se ve desde la pared lateral (queda parecido a la foto de Luis: tú, la puerta, el mostrador y la cara del
perro) y la sala de espera igual, desde esa misma pared, para que «adelante» en la palanca no gire al pasar de una
a otra. En el cristal de la puerta de la calle, un cartel que dice ABIERTO o CERRADO según la hora.

## El cocker

«que en el mostrador te reciba un cocker spaniel adulto apoyado en el mostrador como si trabajase allí».

- `godot/assets/veterinario/cocker.glb`, hecho con `tools/make_cocker.py` en Blender a partir del perro que ya tenía
  el proyecto (`assets/ajedrez/perro.glb`, el Shiba Inu CC0 de Quaternius): orejas largas colgantes, cráneo
  abombado, hocico más cuadrado, rabo corto, patas más gruesas, pelo dorado rojizo.
- Una sola animación en bucle de 4 s, «Mostrador»: de pie sobre las patas traseras, las delanteras sobre el granito,
  la cabeza a nivel; ladea la cabeza un rato y mueve el rabo.
- Está subido a un taburete azul detrás del brazo del mostrador que hay junto a la puerta, mirando a quien entra.
- Es un adorno del decorado: no está en las listas de `perros.gd` y no habla. Si Luis quiere que ladre o salude al
  botón de acción, eso es de Sistemas (`dentro.cocker_spot`, `dentro.cocker_h`, `dentro.counter_front`).
- Para regenerarlo: `blender -b --python tools/make_cocker.py` (nunca con un Godot en marcha) y luego
  `Godot --headless --path godot --import`.

## Galletas para perros

Son de `perros.gd` (Sistemas). Se compran **dentro**, ante el dispensador del mostrador: el decorado da el sitio,
`veterinario.dentro.galletas` = (-1050.95, 1503.82). El punto de la acera (`veterinario.galletas`, de antes de haber
interior) se quitó: la flecha verde caía a 0,7 m y «Entrar» y «Comprar» compartían botón. Con la clínica cerrada no
hay galletas aquí; sigue el otro veterinario (Constitución).

## Lo que no tiene, a propósito

- **Azafrán: no.** Palabra de Luis («Sin azafrán»). No proponerlo, tampoco para el interior.
- Personas. Las consultas (las puertas están cerradas, como pidió).
- Las plazas de aparcamiento en batería de delante: en el mapa caen dentro de la calzada.

## Pruebas

- `python tools/run_tests.py veterinario --timeout 600`: 9/9. Fachada: 382 piezas; fachada, árbol y tapia paran; el
  mapa la conoce; nada en la calzada; la acera no pisa la del mapa. Interior: guarda su horario y tiene su flecha en
  la acera, fuera de todo sólido; a las tres de la tarde está cerrada (sin flecha, cartel CERRADO) y a las once
  abierta; decorado propio lejos del pueblo, cerrado, suelo a nivel, 6 sillas, 2 puertas y sus
  rótulos; el cocker en su sitio (zarpas a la altura del granito, cabeza por encima, animación en marcha); se entra,
  el mostrador te separa del perro, se llega a las galletas y a las puertas de las consultas, y se sale.
  Capturas `godot/shots/veterinario_*.png`.
- `zfight solo=veterinario.gd`: exacto 0,00 m² (cerca 0,09). `zfight solo=veterinario_dentro.gd`: exacto 0,00 (cerca 0,01).
- `relief` 19/19. `aceras-suelos` 12/12 **después de `aceras-suelos escribe`** (51 casillas: la mitad de la acera
  junto a la del mapa, donde la gente baja 6 cm).
- La completa y `perros` no las he pasado (Sistemas).

## La acera alta de su fila (29/11/2026; visto bueno de Luis el mismo día)

Luis, 29/11/2026: «Miramos lo de las aceras en este lado de la calle? El otro ya está elevado si no me equivoco».
En su foto de Maps y en Street View (nov. 2024) la acera de esta fila va levantada sobre un murete de mampostería,
con aparcamiento en batería delante.

- Está hecha con el sistema de aceras altas que ya había (`godot/scripts/aceras_altas.gd`, bloque `ACERAS_ALTAS` de
  `tools/bake_godot.py`, clave `aceras` del mapa): un tramo más, el séptimo, en el lado oeste del ramal sin nombre
  del Arroyuelo Medio, de la esquina del bloque de ladrillo (`matias_a67`) a la casa blanca del sur. Suelo de damero
  0,5 m sobre el centro de la calle, murete de mampostería con albardilla en el borde del asfalto, escalones en los
  dos extremos y unos más, de 2,2 m de ancho, que bajan a la calzada entre los dos árboles de la clínica (`'steps'`
  en el tramo: sin ellos el murete cortaba el paso directo a la puerta y había que dar la vuelta por un extremo; en
  la calle real hay una subida a media fila, algo más al sur).
- Lo nuevo del sistema, para tramos como este: la calle se puede dar sin nombre (se coge la que pasa más cerca de
  los dos puntos) y con `'fronts': True` cada punto lleva un noveno número: hasta dónde llega el suelo desde el
  centro de la calle, que es la fachada y medio metro por debajo de ella (aquí las fachadas están a 8,3–13 m, no a
  los 6,95 m de los tramos del Arroyuelo Bajo). Los escalones de los extremos miden lo que se ve. Los seis tramos
  del Arroyuelo Bajo salen idénticos.
- `aceras_altas.gd` `top_at(p)`: la altura del suelo de una acera alta en un punto, sacada de los datos del mapa
  (sirve antes de que las aceras estén construidas). `veterinario.gd` la usa: `on_high`, `level` = ese suelo ante la
  puerta, `ground()` = ese suelo alrededor, y no pone su acera propia (`_apron` solo deja el polígono para las pruebas).
- El horneado sube la base de la casa genérica del sur hasta el suelo de la acera; `matias_a67` ya estaba más alta.
- Lo que no es como en la realidad: allí el murete queda detrás de las plazas de aparcamiento en batería y la acera
  mide unos 3 m; aquí el murete va en el borde del asfalto (como en el Arroyuelo Bajo) y la acera ocupa todo hasta
  las fachadas. Tampoco hay barandilla ni rampa a media fila. La pendiente hacia el sur es la del relieve del juego.
- En el juego ninguno de los dos lados estaba levantado en este tramo: las aceras altas del puente acaban en la
  esquina de Matías Pérez, unos 25 m al norte. El lado de enfrente sigue a ras.
- Pruebas: `veterinario` 9/9 (con acera alta: el suelo ante la puerta 0,56 m sobre la calzada y a nivel con el de la
  clínica; se sube andando por los escalones de cada extremo, junto al bordillo y junto a las fachadas, 4 de 4; el
  murete para ante la puerta y los escalones de entre los árboles suben y dejan llegar a ella), `relief` 19/19, `aceras-suelos` 12/12 tras `aceras-suelos escribe` (sobraban las 53
  casillas de la acera propia), `zfight solo=veterinario.gd` exacto 0,00, `zfight solo=aceras_altas.gd` exacto
  0,04 m² (seis parejas diminutas en los extremos de los tramos, cuatro de ellas de antes).

## Ficheros

- `godot/scripts/veterinario.gd`, `godot/scripts/veterinario_dentro.gd`.
- `godot/assets/veterinario/cocker.glb` (y su `CREDITOS.txt`), `tools/make_cocker.py`.
- Líneas insertadas en `tools/bake_godot.py`, `godot/scripts/map_data.gd`, `godot/scripts/world.gd`,
  `godot/scripts/entradas.gd`, `godot/scripts/selftest.gd`; `godot/data/map.json` y `godot/data/aceras_suelos.json`
  regenerados (el interior no toca el mapa).
- De la acera alta: `tools/bake_godot.py` (bloque `ACERAS_ALTAS`), `godot/scripts/aceras_altas.gd`.
- `guion/fotos/veterinario/` (hojas de capturas del juego: 01–03 la fachada, 04–06 el interior, 07 la acera alta),
  `tools/ign/vet.jpg`.

# Aceras altas (`aceras_altas.gd`)

Las aceras levantadas sobre un murete de mampostería, con suelo de damero y escalones en los extremos, a lo largo del
viejo cauce del arroyo. **Estado (29/11/2026):** los cuatro tramos del Arroyuelo Medio y el de la fila de la clínica
veterinaria tienen el **visto bueno de Luis (29/11/2026: «Visto bueno»)**.

## Cómo funciona

- `tools/bake_godot.py`, bloque `ACERAS_ALTAS`: una tupla por tramo,
  `(calle o None, lado 'E'/'W'/'N'/'S', punto a, punto b, altura sobre el centro de la calzada[, opciones])`.
  El horneado escribe la clave `aceras` del mapa (`street, side, h, w, pts[[x, z, nx, nz, top, nodo a, nodo b, f(, hasta)]]`,
  un punto cada 1,5 m) y sube la base de las casas de la fila hasta el suelo de la acera.
- Opciones (sexto elemento, un diccionario):
  - `'street'`: el nombre que lleva en el mapa cuando la calle no tiene (calle `None` = la que pasa más cerca de los
    dos puntos y de su punto medio).
  - `'fronts': True`: el suelo llega hasta las fachadas, estén donde estén (noveno número por punto: distancia desde
    el centro de la calle, fachada + 0,5 m). Sin ella el suelo mide 3,2 m desde el borde del asfalto y sigue por
    debajo de las casas.
  - `'deep'`: a partir de qué distancia una pared ya no cuenta como fachada (la que se ve al fondo de un hueco entre
    dos casas); ahí el suelo sigue como al lado.
  - `'reach'`: hasta qué distancia del centro de la calle una casa es de la fila y sube con ella (12 m si no se dice).
  - `'steps'`: puntos junto al bordillo donde bajan unos escalones a la calzada, a media fila. **Solo donde no
    circulan coches por ese carril** (salen 0,9 m del bordillo): hoy solo en la fila de la clínica.
- `godot/scripts/aceras_altas.gd` (kit de `obra.gd`; lo añade `empedrado.gd` con `AcerasAltas.add(world)`): suelo
  (`"tiling"`), murete con albardilla en el borde del asfalto, escalones en los dos extremos, cuerpos sólidos y
  `MapData.decks`. `static on(p)` (lo lee `props.gd` para subir bancos, papeleras y señales), `static top_at(p)`
  (altura del suelo en un punto, solo con datos del mapa), `_near_edge`, `_far_edge`, `stretches`, `flights`.
- El borde del asfalto desde el centro de la calle: `min(w/2, max(1.8, clr[nodo] - 0.5))`.

## Los tramos (11)

| Calle | Lado | De | A | Altura | Notas |
|---|---|---|---|---|---|
| Arroyuelo Bajo | E | (-252, 14) | (-268, 50) | 0,35 | nos. 1, 5, 7 |
| Arroyuelo Bajo | E | (-271, 56) | (-276, 114) | 0,70 | solar tapiado (11), 13, 15, 17 |
| Arroyuelo Bajo | E | (-266, 140) | (-268, 208) | 0,45 | 23 a 37 |
| Arroyuelo Bajo | W | (-262, 18) | (-276, 58) | 0,40 | 2, solar del 4, 6, 8 |
| Arroyuelo Bajo | W | (-278, 64) | (-277, 120) | 0,50 | oficinas (10), 14, 16 |
| Arroyuelo Bajo | W | (-266, 136) | (-270, 210) | 0,45 | 20 a 32 |
| ramal de la clínica (sin nombre) | W | (-137, -236,5) | (-149,2, -194) | 0,50 | `fronts`, `reach` 15, `steps`; ver `referencias/veterinario/LEEME.md` |
| Arroyuelo Medio | E | (-160, -168,95) | (-168,4, -154,15) | 0,40 | de Toledo a la Palma: `arroyuelo_16`, `_18`, `_16b`; `fronts` |
| Arroyuelo Medio | E | (-176,9, -137,8) | (-193,4, -98,65) | 0,45 | de la Palma a la plaza: `arroyuelo_12`, `_p15d`, `_6`, el testero de `palma_7`; `fronts` |
| Arroyuelo Medio | W | (-177,1, -137,3) | (-193,4, -98,65) | 0,40 | de la Oliva a la callejuela (nodo 3019): `arroyuelo_47` a `_41`; `fronts`, `deep` 9 |
| Arroyuelo Medio | W | (-197,35, -89,45) | (-210,7, -62,55) | 0,40 | de la callejuela al Mirador: `arroyuelo_17`, `_15`; `fronts` |

## Calle del Arroyuelo Medio (29/11/2026)

Luis: «Crees que podrías elevar las aceras que tocan en arroyuelo medio de la misma manera que están en arroyuelo
bajo?».

Recorrida entera en Street View (noviembre de 2024), tramo a tramo y lado a lado, midiendo contra las ruedas de los
coches aparcados:

- **Sobre murete (~0,4 m) y hechas:** lado par (este) de la calle de Toledo a la de la Palma (16, 18) y de la Palma al
  Ayuntamiento (12 a 6; con escalones y rebajes de cochera); lado impar (oeste) de la Oliva a la callejuela (47 a 41)
  y de la callejuela al Mirador (17, 15).
- **Ya estaban:** del Santo a Matías Pérez, las del puente viejo (`puente.gd`); junto a la plaza, la acera alta de
  `plaza.gd` (0,8 m), que sigue desde el testero del Ayuntamiento hacia abajo.
- **A ras en la realidad, y así se quedan:** todo lo de encima del cruce del Santo (nos. 44, 54); los dos lados entre el
  ramal de la clínica y Toledo (aparcamiento en batería); el lado este junto a la calle del Palo.
- **Bordillo alto, no murete (un palmo, 0,2–0,25 m), sin levantar:** lado impar de Toledo a la Oliva y del Mirador
  hasta el Arroyuelo Bajo (11 a 1). Ofrecido a Luis; el 29/11 dice que no: «Vale, sin tocar las aceras». Se quedan a ras.
- **Altas en la realidad y NO hechas:** el lado par junto a la esquina del Arroyuelo Alto (nº 26): en el juego quedan
  menos de 0,9 m entre el asfalto y las fachadas; y la esquina del bloque de ladrillo (nº 67, `matias_a67`), 7 m,
  donde arranca la fila de la clínica.

Cómo están hechas:

- Cada tramo acaba antes de la boca de la calle siguiente (un tramo que cruza una boca saca suelo interpolado por
  encima de ella). El segundo acaba 3 m antes de la rampa norte de la acera de la plaza: en medio está el paso de
  cebra del propio Arroyuelo (bajas tres escalones, cruzas o sigues, subes la rampa). No se unen: 0,45 contra 0,8 m.
- El cuarto acaba en z ≈ -62,5: el bloque donde apoya la pasarela roja cuando llueve (`pasarela.gd`, de Sistemas)
  está en z ≈ -59,3 y sus tres escalones dan por hecha una acera a ras.
- Sin escalones a media fila: los probé (uno por lado) y salían 0,9 m al carril por el que pasan los coches; fuera,
  como en el Arroyuelo Bajo. Se sube por los extremos o de un salto (el salto se hizo para subir a las aceras).
- En los huecos entre casas (43/41, `p15d`/6, 6/`palma_7`, el retranqueo de `arroyuelo_47`) el suelo sigue a la
  anchura de al lado y detrás queda el solar 0,4 m más bajo. Para que no se vea hueco desde dentro, los tramos con
  `'fronts'` llevan un murete liso por detrás (`_back` en `aceras_altas.gd`, nuevo el 29/11; medio metro dentro de
  las casas no se ve). Se sale de un salto.
- Horneado: por las aceras solo cambian `aceras` (4 entradas más) y la `base` de 11 casas descritas, que suben
  entre 8 y 45 cm: `arroyuelo_18`, `_16b`, `_12`, `_p15d`, `_6`, `_45`, `_43`, `_41`, `_17`, `_15` y `palma_15`.
  `arroyuelo_16`, `arroyuelo_47` y `palma_7` ya estaban más altas que el suelo (sus puertas quedan en alto, como
  antes: es cosa de su base, de Texturas). El segundo horneado (05:43) metió además en el mapa las 13 casas de San
  Agustín norte que Texturas tenía preparadas sin hornear (`sag_*`); avisada.
- La señal de paso de peatones de `detalles.gd` (pk 152) cae en el cuarto tramo y sube sola (`on()`).

## Pruebas

- `python tools/run_tests.py aceras-altas --timeout 600` (modo nuevo, `_aceras_altas_checks` en `selftest.gd`; **no**
  está en la pasada completa): 4/4. Los 11 tramos sobre su calzada y ninguno bajo el terreno; quien está encima pisa
  su suelo en todos los puntos; se sube andando por los escalones de cada extremo, junto al bordillo y junto a las
  fachadas (44 de 44); y por los de media fila de la clínica (1 de 1). Los fallos se listan con `aceras-altas:` en
  el log.
- Con las del Arroyuelo Medio: `relief` 19/19, `aceras-suelos` 12/12 (sin `escribe`), `veterinario` 9/9,
  `zfight solo=aceras_altas.gd` exacto 0,06 m² (10 parejas) (parejas diminutas en los extremos de los tramos; eran 0,04 m² con 7 tramos).
- Sin pasar: la pasada completa y la comprobación de caché de casas (11 bases cambiadas): pedidas a Sistemas.
- Rarezas de los tramos antiguos que la prueba dejó ver y que **no** he tocado: en el primer tramo este del Arroyuelo
  Bajo el terreno junto al bordillo queda a 2–15 cm del suelo de la acera (la calle cae mucho ahí); en el extremo
  norte del tercer tramo oeste hay una esquina de casa a unos 2 m del bordillo.

## Street View sin iniciar sesión

`https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=<lat>,<lon>&heading=<grados>&pitch=-15&fov=90` en el
navegador integrado (lat = 39.4690 − z/110574, lon = −3.5335 + x/85937). La imagen sale borrosa hasta que se toca la
vista: esperar 10 s, **rueda arriba un punto, rueda abajo un punto**, esperar 8 s y capturar. Arrastrar también vale,
pero la herramienta lo da por fallido («Page navigated during drag»). Para juzgar la altura de una acera, una vista
perpendicular a la fachada (rumbo de la calle ± 90°) y comparar con la rueda de un coche (unos 0,6 m).

## Ficheros

- `tools/bake_godot.py` (bloque `ACERAS_ALTAS`, `_first_wall`), `godot/scripts/aceras_altas.gd`,
  `godot/scripts/selftest.gd` (`_aceras_altas_checks`, modo `--aceras-altas`), `godot/data/map.json` (horneado).
- `guion/fotos/aceras_altas/01_arroyuelo_medio_antes_ahora.jpg`, `02_arroyuelo_medio_detalles.jpg` (capturas del juego).

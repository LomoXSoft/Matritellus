# Rotonda de la estación de autobuses

Luis, 29/11/2026: «Vamos ahora con la rotonda de la estación de autobuses». La rotonda al sur de la estación, donde se
juntan la Calle del Cristo, el Paseo del Cristo, la Calle Vista Alegre y la Calle del Amarguillo.

**Estado**: VISTO BUENO de Luis el 29/11 («Visto bueno. Sin azafrán»). Sin commit.

## Qué es

La más sencilla del pueblo (Street View, noviembre de 2024, cámaras al norte, al este y al suroeste; las capturas no
salen del navegador): isleta redonda de césped, bordillo pintado en rojo y blanco, una farola alta de acero con dos
brazos en el centro sobre un dado de hormigón, cuatro señales azules de rotonda bajas junto al bordillo y dos tapas de
hormigón en el césped hacia el suroeste. Sin árbol.

## Cómo está hecha

- `godot/scripts/rotonda_estacion.gd` (`world.rotonda_estacion`), sobre `obra.gd`, con la receta de `rotonda.gd`
  (delantal de asfalto sobre el anillo claro que dibujaba el mundo, suelo cortado por las facetas del relieve,
  `MapData.decks` para pisarla). **Sin horneado.**
- El mapa no trae un anillo cerrado: trae dos vías que comparten los dos extremos (230 y 633). `_ring()` las junta:
  un círculo ajustado a sus nodos (la media se iba 0,75 m: los nodos no están repartidos por igual), centro
  (374,02, 545,23), radio del eje 11,24 m (los nodos, de 11,12 a 11,45), isleta `R` = 7,50 m.
- Farola en el centro, brazos a norte y sur (`W.lamp_spots`, sin sombras). Señales: `SIGNS` = rumbos 350, 110, 190 y
  240 (a ojo desde Street View), disco de 0,6 m a 0,85 m. Tapas: rumbo 215.
- El árbol del mapa en (379,4, 547,4) cae dentro de la isleta y en la calle no existe: `no_tree()` y unas líneas en
  el bucle de `_trees` de `world.gd`, que tiran los dados igual para que los demás árboles no cambien.

## Azafrán

Ninguno: Luis dijo «Sin azafrán» (29/11).

## Pruebas

- `python tools/run_tests.py rotonda-estacion --timeout 600`: 3/3 (158 piezas, 7 suelos, 4 señales, 2 focos; el
  bordillo no invade el carril; el árbol no está; se pisa el césped a 0,15 m; el bordillo y la farola paran).
- `zfight solo=rotonda_estacion.gd`: exacto 0,00 m², cerca 0,00 m².
- `aceras-suelos`: 12/12 sin `--escribe` (con el centro en la media de los nodos fallaba: 28 casillas y 47 sitios).
- No he pasado la completa.

## Ficheros

- `godot/scripts/rotonda_estacion.gd` (nuevo); `godot/scripts/world.gd` y `godot/scripts/selftest.gd` (líneas
  insertadas).
- `guion/fotos/rotonda_estacion/01_antes_ahora.jpg` (capturas del juego).

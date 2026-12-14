# Plan de optimización: los cuatro cimientos (10 dic 2026)

Lo dirige la sesión **Optimización**. Lo pidió quien dirige el proyecto: «Prepara y dirige el plan de optimización de 4 pasos… trataremos de hacer al 100% cada paso antes de pasar al siguiente».

## Por qué por cimientos y no reescribiendo

El juego tiene 363 scripts y unas 288.000 líneas, de las cuales 50.000 son pruebas. El coste no viene del desorden del código, sino de lo que se dibuja y se simula:

- las fotos de las paredes, que leen la textura 9 veces por píxel;
- unas 5.000 casas;
- unos 300 vecinos y 100 coches con física completa;
- el pueblo entero en memoria (unos 2,4 GB en el móvil).

Por eso se rehacen por partes los cuatro cimientos que más cuestan. Se mide antes y después y el juego sigue funcionando entre medias.

## Cómo se da un paso por terminado (al 100 %)

1. **Medido en el móvil real** (RMX5051), en Muy baja, Baja y Media, en tres sitios: plaza, calle y coche. Además se mide en el PC (Baja y Alta), que no debe ir peor.
2. **Mismo aspecto:** fotos antes y después desde los mismos sitios, de cerca y de lejos. Lo que cambie se enseña y se aprueba.
3. **Pruebas en verde:** la tanda completa, más la caché de casas en PC y en móvil.
4. **Visto bueno** de quien dirige el proyecto, y **publicado** en una versión.
5. **Anotado** en este archivo: qué se hizo, los números y lo que queda.

Hasta que un paso no esté cerrado no se empieza el siguiente.

## Objetivo

Que el móvil vuelva a ir fluido:

- **Media:** 30 fps estables conduciendo y 45–60 a pie.
- **Baja:** 60 a pie.

Estas cifras son provisionales: se ajustan con lo que se mida en el paso 1.

Punto de partida (9–10 dic, 0.4.5, RMX5051, conduciendo):

| Calidad | fps | Gráfica |
|---|---|---|
| Media | 19 | 43,6 ms |
| Baja | 24,5 | 34 ms |

A pie en Baja: unos 40 fps, con la gráfica a 21 ms por imagen y muy poco en pantalla (480 llamadas de dibujo).

## Paso 1. Materiales para el móvil (en curso)

**Qué cuesta:** cada píxel de pared con foto hace 3 proyecciones × 3 texturas (color, relieve y sombreado), con filtro anisótropo. Además están las sombras del sol, el cielo, la niebla y el HUD a la resolución completa de la pantalla.

**Cómo se mide:** `--estudio --estudio-pixeles` en `selftest.gd`. Apaga una cosa cada vez y mide los ms de la gráfica. En el móvil se lanza con `MATRI_ARGS="--selftest --estudio --estudio-quieto --estudio-pixeles --estudio-sets 2,1,0"`.

**Remedios previstos, según lo que salga de la medición:**
- Paredes con una sola lectura de la foto: las fachadas son planas, así que se lee desde la cara que toca en vez de mezclar tres.
- Relieve y sombreado solo de cerca (a menos de 20–30 m).
- Sombras del sol más cortas o más baratas en el móvil.
- HUD y cielo, si la medición dice que pesan.

**Archivos:** `texturas.gd` (de Texturas), el `TINT_SHADER` de `lotes.gd` y los materiales de `casas.gd`.

## Paso 2. Vecinos y coches lejanos sin física

**Qué cuesta:** unos 300 vecinos (CharacterBody3D, más de 4.000 mallas) y unos 100 coches (VehicleBody3D) con física y animación completas.

**Remedio:** de lejos, figuras simples que se mueven por su ruta sin física (en MultiMesh o como imagen plana). La física completa solo cerca de quien juega, entrando y saliendo sin que se note.

**Archivos:** `npc.gd`, `chara.gd`, `traffic.gd`, `car.gd`, `paseos.gd`/`rondas.gd` y el suavizado de `game.gd`. Son de Sistemas y se hacen con su acuerdo.

## Paso 3. El pueblo por zonas

**Qué cuesta:** todas las casas y todos los sitios hechos a mano se construyen al arrancar y se quedan en memoria: unos 2,4 GB en el móvil y más de 70 s de carga.

**Remedio:** cargar de cerca y soltar de lejos, por zonas. De lejos quedan las mallas fusionadas.

**Archivos:** `world.gd`, `lotes.gd`, `casas.gd`, `obra.gd` (de Pretil) y `zonas.gd`. Es el paso que más toca y se hace en tandas pequeñas.

## Paso 4. El tick de `game.gd` en sistemas

**Qué cuesta:** el tick son 8–20 ms por imagen en el móvil, sobre todo en `game.gd` (11.000 líneas).

**Remedio:** separarlo en sistemas, cada uno con un tiempo máximo por imagen. Lo que no corre prisa se reparte entre varias imágenes.

**Archivos:** `game.gd` y sus ayudantes, con Sistemas.

## Reglas para todas las sesiones mientras dure el plan

- Avisar a Optimización antes de tocar los archivos del paso en curso.
- **Materiales nuevos:**
  - Con `Texturas.mat()` o el `TINT_SHADER`.
  - Nada de `ShaderMaterial` triplanar nuevo por su cuenta.
- **Sitios hechos a mano nuevos:**
  - Medidos con `run_tests.py estudio estudio-quieto estudio-set 1 --window` antes de darlos por buenos.
  - Que no sumen más de unos 300 draws a la vista.
- Nada de tirones nuevos en el tick: lo que sea caro se reparte entre varias imágenes.

## Registro

- 10 dic: plan aprobado; empieza la medición del paso 1. La prueba en el móvil se cortó porque hacía falta el móvil; se repite en el emulador (APK 0.4.6) y después en el móvil.
- 10 dic: Sistemas, en la 0.4.6, dejó de usar `Mesh.get_faces()` en `MapData._built_faces`: guardaba para siempre un TriangleMesh por malla. Heap nativo en el Realme: 3,9 → 3,2 GB (−435 MB) (ya cuenta para el paso 3).
- 10 dic: Texturas pide conservar en el paso 1: (a) proyección en el espacio de la malla con la normal local, (b) tejados con UV propias sin tocar, (c) fotos con ladrillo a 5–10 m y una esquina, (d) sin costuras en los chaflanes.
- 10 dic, paso 1, el HUD (emulador; sus milisegundos de gráfica no sirven porque usa la tarjeta del PC, pero sí sirve para el procesador):
  - Los botones táctiles se pintaban enteros en cada imagen. Ahora solo cuando cambia algo (`--pad-siempre` = como antes). A pie: 13 → 22 fps en el emulador.
  - El minimapa redibujaba sus calles y manzanas en cada imagen. Ahora van en una capa que solo se mueve y gira, y se redibuja cada 45 m (`--minimapa-viejo` = como antes). Además, las rampas y talleres lejanos ya no se dibujan, y las rampas usan triángulos simples. Su dibujo pasa de 0,72 a 0,15 ms por imagen en el PC. Fotos iguales; mapavistas 10/10.
  - El efecto de pantalla de velocidad, nitro y daño (`ScreenFx`) pasaba su shader por todos los píxeles de la pantalla en cada imagen, aunque no mostrara nada. Ahora se oculta cuando está a cero (`--fx-siempre` = como antes).
  - Pendiente: medirlo en el móvil; la tanda completa de pruebas; los materiales de las paredes.
- 10 dic, paso 1, paredes: las casas fusionadas (lotes.gd) leen su foto una sola vez por píxel en lugar de tres (`--triplanar` = como antes).
  - Se aplica al yeso y la madera (`TINT_SHADER` con `ONE_FACE`) y a las demás fotos fusionadas: ladrillo, piedra… (`_photo_mat`). En estas, solo cambian las que ese shader pinta igual.
  - Visto bueno de Texturas y de Sistemas.
  - Fotos a pie, conduciendo y de cuatro chaflanes desde cuatro lados: paredes idénticas.
  - cache_casas_check (PC y móvil), zfight, casas, tactil y mapavistas: OK.
  - En el PC la gráfica no cambia (va sobrada); la ganancia se medirá en el móvil.
  - Los sitios hechos a mano siguen como estaban hasta ver esa medida.
- 10 dic, paso 1 medido en el RMX5051, en la misma partida: antes y después de todo el paso 1 (logs/movil_paso1_20261210.log).
  - Media a pie: 38 → 43 fps (GPU 23,1 → 19,7 ms).
  - Muy baja: a pie 43 → 46 fps (17,3 → 15,2 ms); en coche 42 → 46 fps (16,2 → 15,0 ms).
  - Baja a pie: GPU 23,4 → 22,0 ms; los fps salieron con ruido.
  - Baja y Media en coche: sin cambio (GPU 41 y 50 ms).
  - Casi toda la ganancia es del HUD (mando, minimapa, efecto de pantalla). Las paredes con una sola lectura apenas cambian nada (≤ 0,8 ms): el móvil no está limitado por leer texturas.
  - Lo que pesa conduciendo en Baja (GPU 41 ms):
    - sin luces de farolas y coches (216, de día): 28,7 ms;
    - sin sombras del sol: 35,2 ms;
    - sin resplandor, ajustes ni tonos: 33,6 ms;
    - todo con un material liso y sin luz: 20,4 ms;
    - sin el pueblo: 8,7 ms;
    - con la mitad de píxeles: 30,9 ms.
- 10 dic, paso 1, luces: unas 215 luces de interiores (*_dentro.gd, casa_estado, garage…) estaban siempre encendidas, de día y lejos.
  - En el móvil, cortarlas a 40 m de la cámara (Light3D distance fade): conduciendo en Baja 36,4 → 29,7 ms (25 → 30 fps); en Media 45–47 → 39 ms. A pie, poco.
  - El cambio está en luces_corte.gd (`--luces-siempre` = como antes). El corte va por sitio (máx(30 m, separación + 20 m)), así que dentro de una sala grande no se apaga ninguna luz de la sala.
- Idea propuesta (10 dic): cuando vaya por encima de 60 fps estables, subir la resolución interna (Muy baja 42 %, Baja 50 %, Media 57 %) con lo que sobre, empezando por Baja y Muy baja.
- 10 dic, paso 1, materiales (medido en el móvil, cada cosa por separado):
  - Fotos de los sitios hechos a mano con una sola lectura (2705 piezas): 0–1 ms.
  - Sin relieve: 0–1 ms.
  - Todo con un material liso: unos 4 ms en coche (Media) y 2 ms a pie.
  - El brillo especular y la luz por vértice no se pudieron medir: al cambiarlos, el móvil recompila los shaders (6 fps).
  - Conclusión: lo que queda en los materiales es poco. Los sitios a mano se quedan como están, sin pedirle nada a Texturas.
  - En coche, ahora pesan la geometría (4–7 Mtris, 1500–2900 draws) y los píxeles. Eso es de los pasos 2 y 3.
  - Con las luces ya cortadas, en coche: Baja unos 29 ms (antes 36–41), Media 28–31 ms (antes 45–50).
- 10 dic, medida para decidir el orden (móvil, logs/movil_paso2_20261210.log; hay ruido, hay saltos sueltos de 11–16 fps):
  - Sin la lógica del juego (tick):
    - Baja a pie: 40 → 54 fps.
    - Muy baja: a pie 42 → 56 fps; en coche 40 → 60 fps.
    - Media en coche: 20 → 26 fps.
    - A pie y en Muy baja, el límite es la CPU.
  - Sin lo propio de cada casa (@node3d de casas.gd: 15.000 mallas sin fusionar, 733 sin distancia de corte, 8.787 con sombra):
    - Gráfica en coche: Baja 29,7 → 24,9 ms; Media 40 → 31,8 ms.
    - Gráfica a pie: 2–3 ms.
    - Es lo que más pesa en la gráfica al conducir.
  - Sin vecinos: 1–2 ms de gráfica. Sin coches: 1–1,5 ms.
- 10 dic, qué pesa al conducir (móvil, logs/movil_lejos_20261210.log): lo lejano. Gráfica en coche:

  | Qué se prueba | Baja | Media |
  |---|---|---|
  | Base | 29,5 ms (27 fps) | 41,8 ms (19 fps) |
  | Nada más allá de 300 m | 19,6 ms (37 fps) | 22,9 ms (31 fps) |
  | Nada más allá de 500 m | 23,5 ms | 27,4 ms |
  | Versiones lejanas antes (mesh_lod_threshold 20) | 26,5 ms | — |
  | Piezas medianas y colores cortados a 300 m | 26,3 ms | — |
  | Interiores cortados a su tamaño | sin cambio | sin cambio |
  | Sin la sombra de lo pequeño | sin cambio | sin cambio |

  Hoy el móvil en Baja y Media dibuja hasta 900 m (cam.far), con una niebla ligera. El mayor arreglo sería un techo de 300–500 m con niebla, pero cambia cómo se ve el horizonte (las sierras). Lo decide la persona que dirige el juego, viendo fotos.
- 11 dic, techo de 300 m elegido y puesto (game.gd apply_graphics, `techo`: solo en el móvil, en Baja y Media; --techo-900 lo quita). Niebla de profundidad de 160 a 290 m, con el cielo a medias (0,5). Medido en el móvil (logs/movil_techo*.log), conduciendo:
  - Baja: de 27 a 36 fps (gráfica de 29,5 a 20,5 ms).
  - Media: de 19 a 32 fps (de 40,4 a 23,5 ms; 2908 → 705 draws). La primera medida dio 20 fps por el arranque en frío; repetida, 32.

  Lo lejano (logs/hito_*.png, --estudio-hitos): las sierras y Consuegra no cambian. La torre del agua, los carteles de entrada, la rotonda norte y el toro se ven enteros hasta unos 160 m, salen de la niebla hasta los 290 m y más lejos no se dibujan.
- 11 dic, siluetas lejanas (siluetas.gd; lo eligió quien dirige el juego: «Pintar siluetas»). Con el techo puesto, la torre del agua y el toro se cambian a más de 175 m por una versión sencilla con su propia bruma, sin niebla. Más allá de 285 m cada vértice se acerca en su línea desde el ojo, así que el techo no la corta y lo que está delante la sigue tapando. En el PC se ve con --techo-300 (fotos logs/hito_*_sil.png). En el móvil (logs/movil_sil.log), conduciendo: Baja 42 fps y Media 38. Las siluetas no cuestan nada medible.
- 11 dic, paso 2 en el PC (--perfil --motor --tick-ab, fps alternando con y sin cada cosa):
  - Sin la lógica del juego: de 112–119 a 217–236 fps. La lógica cuesta unos 4 ms por imagen, casi toda en game.gd.
  - Vecinos a más de 30 m ocultos y quietos: +8 a +17 fps (unos 0,5–1 ms).
  - Vecinos desde 30 m movidos a saltos: +5 a +9 fps.
  - Tráfico sin su tick: +7 a +18 fps.
  - Probado y descartado, sin ganancia medible:
    - quitar las colisiones a los vecinos lejanos;
    - que los que van por su ruta entre 30 y 55 m anden sin física;
    - los pasos de los lejanos, ya sin física desde el 3 dic.
  - El contador TIME_PHYSICS_PROCESS no se actualiza en cada paso: para comparar, solo vale alternar fps (_ab).
  - Falta medirlo en el móvil, donde todo esto pesa unas 3 veces más.
- 11 dic, paso 2 en el móvil (logs/movil_tickab.log; plaza del Ayuntamiento, a pie, fps alternando):
  - Sin la lógica del juego: 31,9 → 39,4 fps (unos 6 ms por imagen).
  - Vecinos a más de 30 m ocultos y quietos: +0,7 ± 2,0 fps.
  - Vecinos desde 30 m a saltos: +0,5 ± 0,3 fps.
  - Pasos de los vecinos lejanos sin dar: +4,5 ± 1,8 fps.
  - Tráfico sin su tick: +2,6 ± 1,3 fps.
  - Conclusión: lo que pedía el paso 2 ya lo hizo Sistemas el 3 dic (lejanos sin física, a saltos y ocultos; coches aparcados fuera de la física; tráfico lejano por su carril). Lo que queda en vecinos y coches es poco. El coste de CPU está repartido por todo el tick de game.gd, que es el paso 4.
- 11 dic, paso 4, el tick de game.gd por partes. Medido con `--perfil --motor --tick-partes` (`_sub` y `_cat_to` en game.gd; no hacen nada sin esa opción). Cinco ahorros, todos bajo `lean_tick`. `--tick-entero` los apaga todos; `--tick-sin-push`, `-flores`, `-vueltas`, `-perros` y `-pickups` apagan uno:
  - Push: el empujón del jugador contra los vecinos solo mira a los que tiene a 12 m o menos, en una lista que se rehace cada 8 ticks. Antes recorría a los 309 en cada tick.
  - Flores: las flores de azafrán bajo los pies, solo las que están a 15 m o menos.
  - Vueltas: el bucle de los vecinos solo pasa por los que se mueven en ese tick (los cercanos y el cuarto de los lejanos al que le toca). A los ocultos, a más de 185 m, se les mira 1 tick de cada 16; en una escena, 1 de cada 4 como antes. `_keep_apart` solo mira a los cercanos.
  - Perros: a más de 60 m, caminando o husmeando, se mueven 1 tick de cada 4.
  - Pickups: lo que gira y brilla (las ~60 flores, los objetos) solo gira si está a 60 m o menos. El brillo late con el reloj del shader y no se fija en cada material en cada tick.
  - Entradas, sin interruptor (mismo resultado que antes): no se crean ni se miran las flechas del otro lado de la puerta, y en las tiendas de ropa cerradas se mira primero la distancia.

  Microsegundos por tick, antes → ahora:

  | Parte | PC | Móvil (logs/movil_partes2.log → movil_partes3.log) |
  |---|---|---|
  | Vecinos (_update_npcs) | 1050–1340 → 660–800 | 3225–3575 → 2035–2130 |
  | Mover al jugador | 460 → 210 | 2360–2670 → 960–1020 |
  | Perros | 220–240 → 80–95 | 410–555 → 245–255 |
  | Pickups | 100 → 20–25 | 390–435 → 75–90 |
  | Entradas | 74 → 45 | 380–400 → 270–280 |

  En el móvil, por bloques del tick:
  - Vecinos: 3,46 → 1,8–1,9 ms.
  - Jugador y coche: 2,59 → 0,9–1,0 ms.
  - Líneas laterales: 0,99 → 0,6 ms.
  - Puertas y flechas: 0,64 → 0,47 ms.
  - En total, unos 3,8 ms menos por tick: a 30 ticks/s, unos 115 ms de CPU por segundo.

  Fps alternando con y sin los ahorros (`--tick-ab-ahorro`, con ventana), a pie en la plaza:
  - PC: +16 ± 8 y +9 ± 6 fps en dos medidas (75,6 → 91,8 y 62,8 → 71,7). Esa tarde el PC daba menos fps de lo normal, así que vale la diferencia, no el número absoluto.
  - Móvil: 29,6 → 32,8 fps (+3,2 ± 1,7). Allí manda la gráfica (unos 26 ms), que tapa casi todo lo ganado en la CPU.

  Pruebas que pasan: azafran, entradas, optica, ropa, perros, choques, grua servicio, rondas, paseo, ninos, luto, fiesta, sentarse, autoguardado y coop-lejos. Fallan también sin los ahorros:
  - mayhem, en las pintadas de las peñas;
  - npcprof, de forma intermitente: coches aparcados, la grúa y el que conduce solo.
  - coop-lejos tenía un error: contaba los coches nuevos por el coche, y el pool de traffic.gd los reutiliza. Ahora se cuentan por su entrada. Su comprobación de tráfico sigue dependiendo del azar (_spawn elige jugador 1 o 2 al 50 %); Sistemas lo tiene apuntado.

  Lo que queda del tick en el móvil, de más a menos:
  - El tráfico: 0,4–2,9 ms según cuántos coches hay cerca; en el PC, 0,1–0,7. Es de Sistemas.
  - Los pasos de los vecinos lejanos: 1,1 ms. Mover a uno cuesta unos 8 µs, la mitad en MapData.foot; cada visita cuesta unos 70 µs.
  - HUD y mapa: 0,7 ms. Lo que está cerca: 0,6–0,8 ms. La ruta y su flecha: 0,5 ms. Zonas: 0,25 ms, repartidos en piezas pequeñas.
- 11 dic, pendiente del paso 4. Lo deja así quien dirige el juego («Vamos con el paso 3 y dejamos lo otro como pendiente»). Queda:
  - los pasos de los vecinos lejanos (1,1 ms por tick en el móvil);
  - lo que calcula el HUD (0,7 ms);
  - lo que está cerca (0,6–0,8 ms) y la ruta (0,5 ms);
  - el tráfico (de Sistemas).

  En el móvil manda la gráfica, así que esto se nota poco en fps. Además, desde la 0.4.7, tras un salto de más de 20 m a los vecinos ocultos se les mira 1 tick de cada 4, como antes, no de cada 16 (`_npc_jump_t`; sin commit).
- 11 dic, paso 3: la carga medida en el PC (renderizador móvil, 1280x720, con la caché de casas hecha): 34,5 s. Los sitios hechos a mano, 13,5 s repartidos en 143 sitios (ninguno pasa de 0,85 s); los actores, 9,1 s; las casas, 5,3–5,7 s (leer la caché 1,8–2 s, y 2,6 s en las piezas sueltas de las casas, que se hacen igual cada vez); el suelo, 1,1 s. Memoria al acabar: 1,42 GB y 1,82 GB de vídeo. Casas y actores son lo que más sube: unos 220 MB cada uno, y 380–400 MB de vídeo cada uno.

  Para ver qué tarda dentro de un paso: `--timing --respiros` (game.gd `_boot_breath`). Apunta cada hueco de más de 100 ms entre un respiro y el siguiente con la línea donde acaba, cada fotograma de la pantalla de carga de más de 150 ms y cuándo se calculan las casillas del suelo dibujado.

  Lo rápido (lo eligió quien dirige el juego: «Primero lo rápido»):
  - Las casillas del suelo dibujado (MapData `_built_check`, para que pies y coches no se hundan en el suelo de los sitios a mano) leían cara a cara 7107 mallas: 2,9 s de los actores. Ahora se salta la malla entera cuando toda ella queda más alta que el punto más alto del terreno bajo su caja, o más baja que el más bajo (`_may_touch_ground`): tejados, carteles, remates. Quedan 1635 mallas y 1,4 s. Salen las mismas 131.167 casillas (mismo hash con el cálculo viejo). Se calcula una sola vez en la carga.
  - Recress buscaba al arrancar las tiendas donde van sus carteles (0,28 s, todas las casas y todas las paredes). Ahora las busca la primera vez que se piden (`_shops_list`).
  - Actores: de 9,1 s a 7,6–8,3 s. La carga entera queda en 34,5–37 s, dentro de lo que varía el PC de una vez a otra.
  - Pruebas: suelo-coche, notas045 (pies en el cementerio) y recress, todas bien.
  - En el móvil (APK de prueba con `--timing`, la versión de antes contra la nueva; logs/movil_antes_3.log y logs/movil_despues_*.log):

    | | Antes | Después (3 arranques) |
    |---|---|---|
    | Actores | 27,5 s | 13,2–15,5 s |
    | Carga entera | 67 s | 52–61 s |
    | La pantalla de carga sin moverse, lo más largo | 17,3 s | 4,4–4,9 s |

    Las casillas del suelo dibujado tardan ahora 4,1 s en el móvil; antes era la mayor parte de esos 17 s. La memoria no cambia: PSS 3,65–3,69 GB, 3,1–3,3 GB de ella en intercambio. El móvil ya usa intercambio desde los primeros sitios: unos 1,9 GB al acabar los sitios hechos a mano y 2,5–2,6 GB al acabar los actores.

  - En paralelo (lo eligió quien dirige el juego: «Calcular en paralelo»). Las caras de las mallas se repasan en otro núcleo (MapData `_faces_all`, con WorkerThreadPool) mientras sigue la carga. Solo la primera vez, durante la carga: si se vuelve a calcular mientras se juega, se hace en el momento, como antes. Así nadie sube y vuelve a bajar. Leer las mallas de la gráfica tiene que hacerse en el hilo del juego. Mientras tanto, `drawn_depth` da 0, como antes de darle el pueblo. Al acabar sube `MapData.built_gen`, y cada figura vuelve a mirar cuánto se hunde (chara.gd `_sunk_gen`). Los coches ya lo miran solos cada 0,25 s. Al final de la carga, `built_refresh` espera al hilo, y al cerrar el juego también (`_exit_tree`). Con `--suelo-sin-hilo` va todo en el hilo del juego, como antes. Salen las mismas 131.167 casillas, con el mismo hash.
    - PC: el hilo del juego pasa de 1,4–1,6 a 0,56–0,71 s; el otro núcleo tarda 0,9 s a la vez. Con la caché de casas hecha, lo más largo sin moverse la pantalla pasa de 1,5 a 0,85 s, y la carga entera es la misma (33–34 s).
    - Móvil (logs/movil_hilo_*.log): el hilo del juego tarda 2,4–3,6 s, casi todo en leer las mallas de la gráfica; el otro núcleo, 1 s. Actores: 11,3–14 s. Carga entera: 51,4–54,6 s. Lo más largo sin moverse la pantalla: 2,5–3,8 s (antes del paso 3 eran 17,3 s).
    - Pruebas: suelo-coche, notas045, aceras, luto, relief, aceras-suelos, sentarse, mercamona, estacion y autoguardado, todas bien.
    - APAGADO por defecto desde el arreglo de esta noche (lo decidió Sistemas para la versión): mientras el otro núcleo trabaja, se guardan a la vez todas las superficies leídas, unos 50–95 MB más justo en mitad de los actores, cuando el móvil está más lleno. `--suelo-hilo` lo enciende. Volverá cuando la lectura y el repaso se solapen. Sin el hilo queda lo de `_may_touch_ground`: de 2,9 a 1,4 s en el PC. Mismas casillas en los dos modos, y suelo-coche bien.
    - Lo que queda en el hilo del juego es leer 1635 superficies de la gráfica: 2,4–3,6 s en el móvil. Eso no puede ir a otro núcleo. Se podría repartir entre los respiros de la carga, unas pocas mallas cada vez: la carga no sería más corta, pero la pantalla no se quedaría quieta.

  Visto y no tocado (no es rápido):
  - Las plantas secas son 5991 nodos MultiMesh, uno por cuadro de 64 m y tipo: unos 66 MB. Sus 2097 árboles, otros 39 MB.
  - La sala de Recress se construye entera al arrancar (0,6 s), y otros interiores también. Construirlos al entrar sería del paso 3 de verdad.
  - Zonas: 0,7 s repartidos (matorral, árboles, autovía). Henry, Kebab Luis, fiesta y eventos: 0,2–0,3 s cada uno.
  - Los fotogramas de la pantalla de carga durante los actores tardan unos 100 ms cada uno (11 fotogramas, 1,4 s): es la gráfica recibiendo lo nuevo, no se ahorra.

  - 13 dic (Optimización): el suelo construido, a trozos y sin guardarlo todo a la vez.
    - Encontrado: en la 0.4.8, con el hilo apagado, se seguían guardando a la vez todas las superficies leídas hasta repasarlas (los 50–95 MB del hilo, también sin hilo). Ahora cada malla se lee, se repasa y se suelta antes de la siguiente: el pico es una malla.
    - La primera vez, detrás del tablero, solo se apuntan las mallas (65 ms en el PC). Los respiros de la carga repasan unas pocas (12 ms cada vez) y lo que falta se termina debajo del logo y del título (16 ms por fotograma; MapData.built_title y game.gd _tick_game). Si empieza una partida antes, se termina de golpe. Las pruebas (--selftest), el tráiler y la llegada de un viaje lo hacen todo al final de la carga, como antes. Mientras falta, drawn_depth da 0 y al acabar sube built_gen. `--suelo-junto` lo hace todo de golpe. El hilo (WorkerThreadPool) se ha quitado.
    - PC: el paso de los objetos baja de 1,7 a 0,4 s (antes el suelo se terminaba de golpe dentro de él). Debajo del título: 1,4 s de trabajo.
    - Móvil (Realme, instalado encima como actualización, Vulkan): lo más largo sin moverse el tablero, 1,4–1,9 s (antes 4,4–4,9 s). El suelo se termina debajo del título en 9,5 s de trabajo. La carga entera, 95 s, no se puede comparar: ese día el móvil iba muy justo (ImportarCoconia midió 103–109 s con lo de antes).
    - Casillas: a trozos salen 4 menos que de golpe. Vienen de una malla que se mueve en una zona (en -496, 2): cuenta donde estaba cuando se leyó.
    - Pruebas: suelo-coche, notas045, aceras, luto, relief, sentarse, mercamona, estacion y autoguardado, bien. aceras-suelos fallaba por el archivo viejo de Sistemas (lo ha rehecho: 12/12).
  - 13 dic (Optimización): los móviles que dibujan con OpenGL rehacían todas las casas tras cada actualización. La clave de la caché que trae el paquete llevaba el modo de dibujo, y la del paquete es de mobile. Las mallas guardadas salen idénticas byte a byte con mobile y con gl_compatibility (medido en el PC). Ahora lotes.gd ship_key cuenta gl_compatibility como mobile; forward_plus sigue aparte.
    - Realme forzado a OpenGL, antes: primer arranque, casas rehechas en 71,6 s con un pico de 2,86 GB de PSS. Después: casas de la caché del paquete en 9,6 s.
    - Pero en el Realme el juego con OpenGL se cae en todos los arranques (SIGSEGV o SIGTRAP en el hilo de OpenGL, en el controlador Adreno o en Godot). No reproduce «el segundo arranque va bien», así que no está probado que esto cure el fallo del primer arranque.
    - El primer arranque de la 0.4.8 espera en el permiso de anuncios y en el idioma antes de escribir nada en godot.log.
  - 13 dic: el usuario pide la carga por zonas para todo el juego (no solo los viajes). Borrador con ImportarCoconia en guion/plan_zonas.md.
  - 13 dic (Optimización): Z0 de la carga por zonas, medido (el usuario: «Sí, medirlo todo»); los números y el orden, en guion/plan_zonas.md.
    - Herramientas: scripts/medir_memoria.gd (--medir-memoria: texturas por carpeta, mallas por quién, interiores; después cierra). En game.gd, «tex/buf» en cada paso de --timing y, con --respiros, el trabajo hasta cada respiro por línea.
    - Realme (un arranque): gráfica 1.661 MB al final (texturas 692, mallas 779), 2,2–2,7 GB en intercambio mientras carga. Los sitios: +409 MB de texturas y +217 de mallas. 349 MB de texturas siguen sin comprimir en Android: letreros y murales sin mipmaps (decisión del 28 nov). Los 27 interiores suman ~94 MB.
    - Inicio a mitad de la carga: AdMob abre el visor web antes del pueblo; Android lo mata por memoria al pasar a segundo plano y Chromium cierra la aplicación. Pasado a Sistemas.

- **13 dic, noche (Optimización): primeras medidas del plan de zonas.** Las cifras están en `guion/plan_zonas.md`.
  - El usuario eligió Z1 entero («Todo, hasta ~35 s»).
  - T0, dibujar menos fotogramas entre sitios: deja el pueblo igual, pero gana menos de 1 s en el Realme. Se quita.
  - Los sitios sin su geometría: 20,3 → 13,9 s en el Realme. Para Z1 hay que dejar para después los sitios enteros. El diseño va con Pretil, que ha señalado siete problemas.
  - Letreros en ASTC: −258 MB de texturas en el Realme, con la misma carga. El usuario lo aprobó el 14 dic: va en todos los paquetes de Android.
  - De otras sesiones:
    - ImportarCoconia: el cuerpo de los troncos por cuadros; la descarga de Camuñas en el PC baja de 3,75 a 0,23 s.
    - Sistemas: AdMob después de la carga (el juego aguanta Inicio a mitad de la carga) y los vecinos empaquetados (−24 MB de mallas).
  - Nada en commit: el usuario quiere todas las pruebas juntas y una mejora real antes.

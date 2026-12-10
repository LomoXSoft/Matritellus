# Estudio: por qué Matritellus pide tantos recursos (9 dic 2026)

Medido en el PC (ventana de 1280×720) con `python tools/run_tests.py estudio estudio-quieto estudio-quesi [mallas-movil] [estudio-fotos] [estudio-set N] [estudio-hora H] --window`.
En el móvil (RMX5051) solo están medidos los ajustes completos (`--movil-conjuntos`), no los remedios de abajo.

Cuento llamadas de dibujo, triángulos y milisegundos de la gráfica. Los fps y el tick del PC variaban mucho de una prueba a otra, porque a ratos había otro Godot abierto. Por eso aquí solo sirven como orientación.

## Lo que hay en el pueblo

| | |
|---|---|
| Nodos | 73.500 |
| Mallas sueltas | 26.000 |
| MultiMesh (matas, árboles) | 9.300 |
| Cuerpos físicos | 1.300 |
| Luces | 271 |
| Memoria de vídeo (PC, Baja) | 3,2 GB: 1,26 GB texturas + 1,76 GB mallas |
| Memoria normal | 1,6 GB (sin desglosar) |

- **Casas fusionadas** (`lote_*`, lotes.gd): 4.180 mallas.
  - En el PC tienen 57 millones de vértices, porque van sin indexar, sin versiones de lejos y sin comprimir. Esa es casi toda la memoria de mallas.
  - Por material, en triángulos:

    | Material | Triángulos |
    |---|---|
    | `colf` (rejas, barras, pomos) | 10,2 M |
    | `col` (colores lisos) | 3,8 M |
    | `r` (yeso pintado) | 3,5 M |
    | ladrillos | 1,1 M |

  - 3.478 de las 4.180 no tienen distancia de corte: se dibujan hasta donde llega la cámara, 900–1.600 m.
- **Lo propio de cada casa** (`casas.gd`, cerca de 5.000 nodos): 15.000 mallas. Unas 3.500 no tienen distancia de corte y 8.900 dan sombra.
- **Vecinos:** 303 personas, con unas 13 mallas cada una. Cada vecino tiene sus propias mallas (2.553 distintas).
- **Coches:** unos 100, con unas 19 mallas cada uno. Medio millar de piezas no tienen distancia de corte.
- **Lo que se ejecuta en cada fotograma por nodo es poco** (maniquíes, coches, algún sitio hecho a mano). El tick del juego está concentrado en `game.gd`:

  | Parte del tick | Peso |
  |---|---|
  | jugador y coche | 22–24 % |
  | vecinos | 19 % |
  | tráfico | 8–15 % |
  | líneas secundarias | 10 % |
  | garajes y misiones | 7–8 % |
  | HUD y mapa | 5–7 % |

## Dónde se va el dibujo

Se mira el mismo sitio de dos maneras: a pie, mirando a una esquina, y desde el coche parado, mirando a lo largo de una calle larga. Desde el coche, la cámara ve el pueblo de lejos.

| Baja, PC | Llamadas | Triángulos | Gráfica |
|---|---|---|---|
| A pie | 600 | 2,4 M | 2,6 ms |
| Calle larga desde el coche | 3.100 | 8,5 M | 8,6 ms |
| … sin ninguna casa fusionada | 1.650 | 2,6 M | 3,1 ms |
| … sin lo propio de cada casa | 2.250 | 7,2 M | 7,3 ms |
| … sin coches | 2.700 | 8,0 M | 8,2 ms |
| … sin las sombras del sol | 2.900 | 7,2 M | 8,0 ms |

En Alta, la calle larga desde el coche llega a 5.600 llamadas y 13,5 M de triángulos.

En el móvil, en Baja y conduciendo, eran 3.100 llamadas, 7 M de triángulos y 43 ms de gráfica. Allí las casas ya van indexadas, con versiones de lejos y comprimidas.

**Conclusión:** lo que dispara el gasto es ver el pueblo de lejos. Las casas lejanas ponen la mayoría de los triángulos y, por tanto, del trabajo de la gráfica. Las piezas pequeñas y medianas sin distancia de corte ponen la mayoría de las llamadas, y con ellas el trabajo del procesador para dibujar.

## Remedios, de más a menos provecho por lo poco que cambian la vista

### 1. Las mallas del móvil también en el PC (indexadas, con versiones de lejos y comprimidas)

Medido en el PC con `--mallas-movil`:

| | Antes | Después |
|---|---|---|
| Memoria de mallas | 1.760 MB | 830 MB |
| Vértices de las casas | 57 M | 15 M |
| Gráfica, calle larga (Baja) | 8,6 ms | 5,8 ms |
| Triángulos, calle larga (Baja) | 8,5 M | 7,3 M |

- **Aspecto:** de lejos las casas se simplifican y los vértices se guardan con pasos de 2 mm. Sistemas ya lo dio por bueno en el móvil.
- **Carga:** la primera vez tras el cambio, rehacer la caché de casas tarda más. Después, la caché lo guarda hecho.
- **Archivos:** lotes.gd y la caché (Sistemas).

### 2. Una distancia de corte para las piezas de 4 a 40 m

Hoy no la tienen: la tabla de `Parts.thin` solo corta lo que mide menos de 4 m. Probado cortándolas a 500 m y a 300 m, con un desvanecido suave:

| Calle larga desde el coche | Llamadas | Dibujo del procesador | Gráfica |
|---|---|---|---|
| Baja | 3.170 → 1.770 | 5,3 → 3,1 ms | 8,6 → 7,5 ms |
| Alta | 5.600 → 2.980 | 10 → 5,4 ms | 16,7 → 11,5 ms |
| Las dos cosas juntas (Baja, mallas del móvil y corte a 500 m) | 1.760 | 3,4 ms | 4,9 ms |

- **Aspecto:** igual en las fotos de día y en las de noche a pie. De noche, la foto desde el coche con el corte salió algo más clara; no he comprobado si fue por el corte o porque pasó el tiempo de juego entre las dos fotos.
- **Sin comprobar:**
  - Monumentos que se ven desde lejos (torre, molino, silo, toro), que habría que dejar fuera de la lista.
  - El móvil.
- **Lo que no se toca:**
  - Las piezas grandes, de más de 40 m: suelo, carreteras y bloques fusionados grandes. Godot mide la distancia desde su centro y desaparecerían estando cerca.
  - «Sin límite» seguiría sin cortar nada.
- **Carga:** no cambia.
- **Archivos:** parts.gd (Sistemas).

### 3. Las rejas y barras (`colf`, 10 M de triángulos)

En el PC están todas en la gráfica. En el móvil solo se suben las cercanas. Se podría hacer igual en el PC, o hacerlas con menos lados. Ya entra en parte en el remedio 1.

### 4. Lo propio de cada casa, fusionado por zonas

Son 15.000 mallas que hoy van sueltas: las que no se mueven se juntarían por zonas, como las paredes. Daría menos llamadas y menos nodos al arrancar, pero es más trabajo y toca casas.gd y lotes.gd.

### 5. Menores

- **Máquinas de bolas:** cada una lleva 60 bolas como mallas sueltas; con una MultiMesh por máquina bastaría.
- **Vecinos:** cada uno tiene sus propias mallas; si compartieran las de cuerpos iguales, ocuparían menos memoria y cargarían antes.
- **Sombras de lo pequeño:** quitárselas no dio ganancia medible. Se descarta.

## Tiempos de carga

No están medidos aquí: las pruebas construyen las casas sin la caché.

- Los remedios 2 y 5 no cambian la carga.
- El remedio 1 alarga solo la primera carga después del cambio.
- El 4 la acortaría, porque al arrancar habría menos nodos y mallas que crear (hoy unos 5.000 nodos de casas y 15.000 mallas).

## Aplicado (9 dic 2026: «aplicar los dos remedios a todas las versiones»; de los árboles, solo desvanecer)

- lotes.gd `packed` y los árboles lejanos de world.gd en todas las plataformas (`--mallas-pc`: como antes). Los árboles se funden en sus últimos 40 m.
- parts.gd: piezas de 4–40 m y menos de 12 m de alto hasta 500 m × distancia de dibujo, con fundido (`--sin-medias`: como antes).
- PC, coche parado mirando una calle larga: Baja 3.154 → 1.618 llamadas, gráfica 8,7 → 5,1 ms; Alta 5.763 → 2.715, 13,4 → 7,2 ms; vídeo 3,2 → 2,3 GB (RAM +125 MB). Fotos antes/después iguales.
- LDPlayer (Android, `--movil-conjuntos --conj-medias`), conduciendo: Baja 3.230 → 1.511 llamadas, dibujo del procesador 10,3 → 6,2 ms; Media 5.132 → 2.447, 14,5 → 8,0 ms. Los fps del emulador (7–14) los manda su procesador traducido (tick 13–17 ms), no sirven para comparar.
- Caché de casas comprobada por Sistemas (PC y móvil, mismas huellas); batería completa 1371 ok.
- Móvil (RMX5051), conduciendo, sin → con el corte: Baja 18,5–19,6 → 24,3 fps (3.270 → 1.530 llamadas, gráfica 44 → 36,5 ms); Media 13,4 → 17,5 fps (5.370 → 2.540, 59 → 46 ms); Muy baja ~40 fps igual (ya corta a 175 m). Plaza y calle, sin cambio.

## Segunda vuelta (9 dic 2026, tarde)

- **Monumentos fuera del corte de 4–40 m** (parts.gd `LANDMARKS`): en la 0.4.4 la iglesia, el Petril, el molino, la plaza de toros, el silo, el cementerio, la entrada, la rotonda norte y la torre del agua perdían sus piezas bajas a 500 m × distancia. Ahora su árbol entero queda fuera.
- **Texturas de fotos comprimidas en el PC** (`tools/texturas_vram.py`; color BC7, normal como mapa de normales, arm BC1; Android sigue en ETC2): texturas en Alta 1.349 → 1.044 MB. Ladrillo y yeso de cerca, iguales.
- **Yeso pintado en trozos de 128 m** (lotes.gd `plaster_small`, `--yeso-grande` = como antes): sus versiones de lejos ya entran.
  - PC, coche parado mirando una calle larga: Baja 6,36 → 4,94 M de triángulos y 4,5 → 3,9 ms; Alta 8,93 → 7,28 M y 6,5 → 5,9 ms. Las llamadas suben poco (Baja +2 %, Alta +7 %). A pie en Baja: 2,09 → 1,40 M.
  - Emulador, conduciendo con el corte: Baja 5,74 → 3,77 M de triángulos (1.511 → 1.398 llamadas); Media 7,20 → 5,08 M; Muy baja 1,88 → 1,49 M.
  - Fotos de cerca y del fondo de la calle, idénticas. Caché de casas comprobada en el PC y en el móvil (se lee en 7,5 s). zfight y casas (solo=stana_8) OK.
  - Móvil (RMX5051), conduciendo con el corte, esta mañana → ahora: Baja 24,3 → 24,5 fps (gráfica 36,5 → 34,0 ms, 4,98 Mtris); Media 17,5 → 19,0 fps (46 → 43,6 ms, 6,80 Mtris). Muy baja no llegó a medirse (se acabó la espera), y ahí no cambia: ya corta a 175 m. En el móvil manda el relleno de píxeles más que los triángulos.

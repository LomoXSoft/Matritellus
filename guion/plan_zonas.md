# Carga por zonas (paso 3 del plan de optimización)

Borrador de Optimización con ImportarCoconia, 13 dic 2026. Es para todo el juego: cada arranque, el primero tras actualizar y los viajes entre pueblos.

El usuario: «los viajes Camuñas -> Madridejos cargan el juego entero desde cero y es inaceptable en tiempo necesario. Quizás podríamos ver la carga por zonas». «Carga por zonas para todo el juego, no solo Madridejos-Camuñas y viceversa».

## Dónde se va el tiempo hoy

Madridejos con todas las cachés hechas:

| Paso | PC | Realme (día normal) | Realme (hoy, muy justo de memoria) |
|---|---|---|---|
| Suelo | 1,1 s | 1,6 s | 1,7 s |
| Casas (de la caché) | 5,4 s | 8,4 s | 9,8 s |
| ~150 sitios hechos a mano | ~15 s | ~16 s | 15,5 s |
| Vecinos y sistemas («actors») | 7,3 s | 13–15 s | 14–26 s |
| Plantas secas, objetos, tráfico | ~1 s | ~2 s | ~2 s |
| Pausas entre pasos y fotogramas del tablero | — | — | ~11 s |
| **Carga entera** | **35 s** | **52–60 s** | **95–109 s** |
| Sombreadores al acabar (pipelines) | 1,2 s | 3 s | 3–3,7 s |

**Volver de Camuñas a Madridejos en el Realme: 73 s** desde el «Sí» del autobús:
- 8–9 s de escena del autobús y fundido;
- 10–11 s en negro: desmontar Camuñas, leer el mapa de Madridejos y empezar la escena;
- 54,7 s montando Madridejos entero, como un arranque.

Ir a Camuñas cuesta 18–30 s. Camuñas es pequeño.

**Memoria en el PC:**

| Parte | RAM | Gráfica |
|---|---|---|
| Juego sin pueblo | ~600 MB | ~130 MB |
| Casas | +230 MB | +400 MB |
| Sitios hechos a mano | +450 MB | +740 MB |
| Vecinos y sistemas | +210 MB | +380 MB |

En el Realme el juego entero en Madridejos ocupa 3,5–3,8 GB de PSS, y en Camuñas 1,8–2,3 GB.

## Lo que hoy da por hecho que el pueblo está entero

Del inventario del código (13 dic):

- **Ningún sitio se puede quitar.**
  - Nada en el juego borra un sitio una vez hecho.
  - Unos 195 scripts añaden piezas directamente al mundo, fuera de su propio nodo.
  - Las colisiones de cada sitio van a un cuerpo aparte, y tres sitios (cooperativa, iglesia y Petril) las ponen en el cuerpo común del mundo.
- **Sistemas que miran los sitios una sola vez al arrancar.** Un sitio que llegue tarde no estaría en ellos:
  - los muebles, árboles y terrazas de la calle (`props.gd`);
  - las farolas (`lights`);
  - los detalles (`detalles.gd`);
  - las plantas secas (`matojos.gd`, que además lanza rayos contra los sitios y guarda en su caché cuántos hay);
  - las máquinas de bolas (`gacha_sitios.gd`);
  - los paseos de algunos vecinos (`rondas.gd`);
  - la distancia de dibujo de las piezas pequeñas (`Parts.thin`).
- **Unos 20 vecinos de tienda** se crean una vez si su sitio existe y, si no existe, no se vuelven a intentar: Javi, Maxi, Lucía, la estanquera, Manuela, Fátima, Kiko, la taquilla y otros.
- **Sitios que necesitan otro hecho antes:** la Calle Real va en cadena (banco → entrada → cruce…), y también el atajo de Sopiss, la estación con su parque y el Paseo con el Cristo del Prado. Se cargarían por grupos.
- **Lo que mira lejos:**
  - el título (vuela alrededor de la iglesia, a 430–120 m);
  - los vuelos de la historia y del Modo Golismeo;
  - el calentado de sombreadores (vuela sobre el pueblo);
  - el dron (hasta 4 km, con la cámara lejos del jugador).

  Las zonas deberían seguir a la cámara, no al jugador.
- **Saltos de sitio:** la detención (al cuartel), el rescate (al centro de salud) y el autobús (cementerio, colegio, estación). El destino tiene que estar hecho antes del fundido de llegada.
- **Estado de cada sitio.** Lo que se guarda (toros y estación arreglados, la casa, la Sala Cavernas, las obras) se vuelve a poner una vez, al empezar la partida. Un sitio hecho más tarde saldría como recién construido. Lo que solo vive en el nodo (el semáforo roto, la grieta del atajo de Sopiss, árboles talados) se perdería al quitarlo.
- **El suelo construido** se vuelve a calcular cuando cambian los hijos del mundo. Con sitios entrando durante el juego habría que calcularlo sitio a sitio.
- **Las pruebas** dan por hecho que está todo. Hace falta un interruptor «todo de golpe», y comprobar que, con todo cargado, las huellas salen iguales.

## Las opciones

### Z1. Lo cercano primero, el resto detrás (sin quitar nada)

Se construye primero lo que hay cerca de donde vas a aparecer: la partida, la estación al volver de Camuñas, la puerta de la A-4 o la iglesia para el título. Eso es el suelo, las casas de esos cuadros y los sitios en unos 300 m con sus vecinos. Después se quita el tablero, y el resto se construye a trozos, de lo más cerca a lo más lejos:
- debajo del título y del menú, como ya hace hoy el suelo construido;
- o durante el juego, sin tirones: cada trozo con tiempo máximo.

Si empiezas a jugar antes de que acabe, un tablero corto termina lo que falte.

- **Gana tiempo:**
  - el tablero de cada arranque pasa de 35 s a unos 10–12 s en el PC, y de 55 s a unos 20–25 s en el móvil;
  - la vuelta de Camuñas, de 73 s a unos 30–40 s (según cuánto del negro sea leer el mapa: ver las notas de ImportarCoconia).

  Son estimaciones: se miden en Z0.
- **No gana memoria:** al final está todo, como ahora. No arregla las caídas por memoria.
- **Coste:**
  - Un registro de sitios en `world.gd`: dónde está cada uno, de qué grupo es, cómo se construye y qué estado guardado le toca. Así los ~150 scripts de los sitios y el `obra.gd` de Pretil no cambian.
  - Un aviso de «sitio llegado» para los sistemas que hoy miran una vez: muebles, farolas, plantas, máquinas, paseos, vecinos de tienda.
  - Los saltos de sitio esperan a su destino.
  - Partir los sitios más pesados para que no den tirones: Paseo del Cristo 0,8 s, MasAhorro 0,7, plaza 0,5, Sala Cavernas 0,4, cementerio 0,4, ferial 0,4 y hostal 0,4 en el PC (el doble o el triple en el móvil).
  - Calculo 2–3 sesiones largas. Toca `world.gd`, `game.gd` (el orden de carga es de Sistemas), `props.gd`, `matojos.gd`, `rondas.gd`, los vecinos de tienda y las pruebas.
- **Riesgo:** medio. Lo peor es un sitio que llega tarde y algo que lo buscaba antes y no lo encuentra (un vecino que no sale, una flecha que falta). Se ve con las pruebas de siempre y con el interruptor «todo de golpe».

### Z2. Zonas que se cargan y se sueltan (con memoria)

Lo de Z1, y además se sueltan los sitios lejos de la cámara, que se vuelven a construir al acercarte. De lejos quedan las mallas fusionadas de las casas.

- **Gana memoria:** con la mitad del pueblo suelta, unos 500–700 MB menos en el móvil (de los ~1,2 GB que suman los sitios). Es lo que ayuda a los móviles que se caen.
- **Coste:** mucho más alto. Cada sitio tiene que poder quitarse entero:
  - sus piezas en un nodo propio (cambia `obra.gd`, de Pretil, y unos 195 scripts);
  - su estado guardado fuera del nodo;
  - los sistemas que lo apuntaron tienen que borrarlo;
  - sus vecinos se van con él;
  - y hay que construirlo a tiempo cuando vas en coche (a 30 m/s).

  Calculo 1–2 semanas de varias sesiones. Toca casi todo.
- **Riesgo:** alto. Referencias a sitios ya borrados y tirones al volver a construir mientras conduces.

### Z3. El viaje sin rehacer lo que no es del pueblo

Lo propone ImportarCoconia.
- **a)** Leer el mapa de Madridejos en otro núcleo durante la escena del autobús. Coste bajo (`viaje.gd`, `map_data.gd`). Gana hasta 10 s de negro en la vuelta. Medido en el PC el 13 dic: leer el mapa son 0,1–0,35 s, así que esto no gana casi nada; el negro es la descarga del pueblo (ver las notas del final).
- **b)** No rehacer la escena entera del juego al viajar (HUD, menús, sistemas): cambiar solo el pueblo. Coste medio. Hay estáticas que se vacían a mano (`_olvida`) y cualquier olvido sería un fallo raro. Gana unos segundos más, sin medir aún.
- **c)** Dejar Madridejos montado y oculto mientras estás en Camuñas. Descartado en el móvil: serían 2 GB más.

## Lo que proponemos

1. **Z0. Medir antes de tocar** (media sesión):
   - el tiempo y la memoria de cada sitio en el móvil;
   - dónde está cada uno y sus grupos;
   - cuánto hay en 300 m alrededor de la estación, de la puerta de la A-4 y de la iglesia;
   - el interruptor «todo de golpe», encendido en el modo de pruebas;
   - el reparto del negro del viaje (las tres marcas de ImportarCoconia en `viaje.gd`);
   - y qué pasa al pulsar Inicio a mitad de la carga de Madridejos (hoy el juego se cierra solo en los viajes).
2. **Z3a**, en paralelo, de ImportarCoconia.
3. **Z1** entera y probada al 100 %, como pide el plan.
4. Con los números de Z1 en la mano, **decidir si se hace Z2**. Es la única que baja memoria, y la más cara.

## Lo que tiene que decidir el usuario

- Si vale que, debajo del título o en los primeros segundos de juego, los sitios lejanos aparezcan de pronto. Las casas lejanas estarían desde el principio; los sitios hechos a mano, no.
- Si después de Z1 se quiere Z2, sabiendo lo que cuesta.

## Quién toca qué

- **Optimización:** el registro de sitios (`world.gd`), el suelo construido, las plantas secas y las pruebas.
- **Sistemas:** el orden de carga en `game.gd` y los vecinos de tienda.
- **ImportarCoconia:** `viaje.gd`, Camuñas y la llegada.
- **Pretil:** `obra.gd`, solo si se hace Z2.

## Notas de Sistemas (13 dic): lo de `game.gd` y los vecinos de tienda

Lo que he visto en el código y no está contado arriba:

- **No solo son los vecinos de tienda.** `_setup_places_and_actors` construye él mismo tres sitios: el V.I.P., La Cocina de Henry y el Kebab Luis. También rellena `places["vip"]`, `["henry"]`, `["kebab"]`, `["tanatorio_puerta"]` y `["coop_yard"]` leyendo esos nodos. El GPS, las misiones y las marcas leen `places[]` sin comprobar si existe. Esos sitios, y los que dan una entrada a `places`, tienen que ir en el primer grupo o entrar en el registro. `game.gd` usa `named["…"]` 23 veces dando por hecho que el vecino está.
- **Los vecinos de tienda ya están casi listos.** En `javi.gd`, `maxi.gd` y los demás, lo que pasa en cada fotograma ya busca su sitio cada vez (`G.world.get("asador")`). Lo único que se hace una sola vez es crear al vecino en `setup`. Propuesta: partir cada `setup` en dos.
  - `setup`: lo de una vez.
  - `spawn()`: no hace nada si el vecino ya existe o su sitio aún no está.

  `setup` llama a `spawn()`, y el aviso de «sitio llegado» también. `mostrador.gd` lo mismo, dependiente a dependiente. Son pocas líneas por script. La lista exacta (javi, maxi, lucia, estanquera, mostrador, manuela, fatima, dalia, kiko, taquilla, tiendas_ropa, marciano, sopiss_gente, tomasa, pili y los que sigan el mismo molde) la saco en Z0.
- **Listas de vecinos hechas al arrancar.** El mapa de Vecinos (`mapa_vistas.gd`), la Agenda (`comunidad.gd`), los paseos (`paseos.gd` y `rondas.gd`) y los chismes toman los vecinos que hay en `setup`. Un vecino que llega tarde tiene que entrar en ellas con el mismo aviso. Si no, sale en la calle pero no en el mapa ni en la Agenda.
- **Dependencias de orden dentro de `setup`.** Por ejemplo, `clientes.setup(self, kebab)` y `perros.spawn_vet_pickups()` después de `pickups`. El coche vacío del cuartel necesita el cuartel. Los grupos de Z1 tienen que respetarlas. Sale en Z0 si se registra qué lee cada `setup`.
- **El arranque seguro (`settings.gd`, mío).** Hoy la marca se quita 12 s después del título (`BOOT_SAFE_AFTER`). Con el resto construyéndose detrás, una caída por memoria en esos trozos no se contaría como muerte, y eso es justo lo que el arranque seguro tiene que pillar. La marca se tiene que quitar 12 s después del último trozo, no del título. Es un cambio pequeño y lo hago yo cuando toque.
- **Guardados.** `_save` saca casi todo de `stats` y no de los nodos de los sitios, así que guardar a medias no pierde lo comprado o arreglado. Lo que vive solo en el nodo ya está apuntado arriba.
- **Las pruebas.** La mayoría dan por hecho el pueblo entero justo después de `setup`. Propongo que el interruptor «todo de golpe» venga encendido en el modo de pruebas, y que solo unas pocas pruebas nuevas usen el orden por zonas.

## Notas de ImportarCoconia (13 dic): la llegada, el viaje y la estimación

- **La lista de llegada, completa.** Volviendo de Camuñas se llega de dos maneras, y cada una pide lo suyo hecho antes del fundido:
  - *En autobús, a la estación:* el suelo y su altura bajo la estación y su calle, `estacion.gd` arreglada con su parque (son un grupo), `autobuses.gd` (el andén donde te deja), el carril de unos 40 m por el que entra el autocar y las colisiones de lo que haya a los lados (la escena recorta su ruta si algo estorba), el jugador, la cámara, el HUD y la partida cargada (`_continue`).
  - *Por carretera, por una puerta (la A-4 es la primera):* el suelo y la carretera de entrada en unos 300 m, tu coche y lo mismo de la partida. Las puertas en sí no dependen de ningún sitio: salen del mapa.
- **Los remolques de salto y las paradas (`props.gd`, cambio del 13 dic).** `coach_stops()` lee una sola vez, al colocar los remolques, dónde están el colegio, el cementerio y la estación para no poner ninguno a menos de 60 m de una parada. Si esos tres sitios llegan tarde, la lista sale vacía y un remolque puede volver a caer delante de una marquesina (pasó en Camuñas). Hay que apuntarlo con lo de «miran una vez»: o esas tres posiciones salen del registro de sitios (que las sabe sin construirlos), o los remolques se colocan después de esos tres.
- **Un viaje que empieza con el pueblo a medio hacer.** Con Z1, «Continuar» sobre una partida que dice Camuñas puede llegar mientras Madridejos aún se construye a trozos debajo del título. El viaje descarga la escena entera en el fotograma siguiente: lo que esté construyéndose tiene que cortarse limpio, sin trozos que sigan llegando a un mundo que ya no existe.
- **La marca del viaje (`viaje.gd`).** Igual que la del arranque seguro: hoy se quita 12 s después de montar el pueblo. Si Madridejos sigue construyéndose detrás, la de un viaje de vuelta no existe (solo se marca la ida a otro pueblo), así que no cambia nada; Camuñas es pequeño y propongo dejarlo «todo de golpe» (10–20 s).
- **Las escenas del autobús pueden tapar trabajo.** Son 8–9 s al subir y otros tantos al bajar, y hoy no se aprovechan. Leer el mapa al subir ya no merece la pena (medido abajo: 0,1–0,35 s); lo que sí puede taparse al bajar, con el jugador sin mando, es construir los trozos siguientes a la estación. Lo mismo vale para el autobús del pueblo (cementerio, colegio).
- **La estimación «vuelta 73 → 30–35 s».** Las cuentas: escena 8–9 s + negro 10–11 s + montaje 54,7 s. Con Z1 el montaje bajaría a 20–25 s en el móvil; con Z3a el negro baja solo en la parte que sea leer el mapa, que aún no está medida (he puesto tres marcas de `--timing` en `viaje.gd`: descargar el pueblo, leer el mapa, leer la escena). Hasta tener ese reparto diría **30–40 s**, no 30–35. Ya medido (abajo): el negro es descargar, así que con Z1 sola la vuelta quedaría en unos 40 s en el móvil, y bajar de ahí pide abaratar la descarga.
- **Z3a queda descartada** (medido abajo): leer el mapa del otro pueblo son 0,1–0,35 s en el PC. No hace falta tocar `map_data.gd` ni leer en un hilo.
- **Inicio a mitad de una carga cierra el juego (visto el 13 dic en el Realme).** Con el hilo principal ocupado en el viaje, pulsar Inicio hace que el proceso se mate a sí mismo a los ~8 s (dos veces de dos); en juego normal no pasa. Ya no se cuenta como muerte (`salida_android.gd`), pero el jugador pierde el juego igualmente. Cargar a trozos con fotogramas entre medias puede quitarlo de paso; merece una prueba en Z0: Inicio a mitad de la carga de Madridejos, hoy y después de Z1.
- **MEDIDO el negro en el PC (13 dic, `camunas viaje timing`, tres idas y tres vueltas).** Casi todo es DESCARGAR el pueblo que se deja, no leer el mapa:

  | Paso del negro | Ida (se deja Madridejos) | Vuelta (se deja Camuñas) |
  |---|---|---|
  | Descargar el pueblo (`unload_current_scene`) | 2,2–3,5 s | 3,4–3,6 s |
  | Leer el mapa del otro (`MapData.load_town`) | 0,10–0,35 s | 0,15 s |
  | Leer la escena y llegar a su primer fotograma | < 0,02 s | < 0,02 s |

  Así que **Z3a (leer el mapa en un hilo) no gana nada que se note**: como mucho 0,15–0,35 s en el PC. Lo que hay que atacar es la descarga: 3,5 s en el PC para soltar Camuñas, que es pequeño (más que Madridejos: sus 23.700 árboles y 1.774 cuadros de matojos, seguramente), y en el Realme sería casi todo el negro de 10–11 s. Remedios posibles, por medir: saber qué nodos cuestan (un perfil de la descarga, parando la física mientras tanto), o sacar la escena vieja del árbol y soltarla a trozos en los fotogramas siguientes mientras el otro pueblo empieza a montarse (unos segundos con algo de los dos en memoria). En el móvil falta medirlo con las mismas marcas (irán en el próximo APK de prueba).
- **T2: ENCONTRADO el culpable de la descarga (13 dic, perfil en ventana con `--viaje-perfil`, tres idas y tres vueltas).** No hace falta trocear nada:

  | | Madridejos (76.725 nodos) | Camuñas (35.192 nodos) |
  |---|---|---|
  | Descarga entera | 2,4–2,6 s | 3,7–3,8 s |
  | Solo `world.tree_body` (un cuerpo con un trozo de colisión por árbol) | 1,5–1,7 s (16.238 trozos) | 3,5–3,6 s (24.405 trozos) |
  | Salir del árbol de escena | 0,09 s | 0,03 s |
  | Todo lo demás | ~0,6 s | ~0,2 s |

  Es cuadrático exacto: al liberar ese cuerpo, cada trozo hijo se da de baja y el motor recorre todos los que quedan para renumerarlos. Es el mismo mal que ya se arregló al añadir los troncos el 26 nov. **Arreglo HECHO el 13 dic** (`world.gd`, `_tree_solid`, con el visto bueno de Sistemas y Optimización): un cuerpo por cada cuadro de 128 m (`TREE_CELL`) en vez de uno para todo el pueblo, colgados de `tree_body`, que ahora solo sujeta. **Medido después en el PC, por el camino que se publica** (`camunas viaje timing --headless`, sin perfil, la misma prueba de antes): la descarga de Camuñas pasa de 3,4–3,6 s a **0,15–0,23 s** y la de Madridejos de 2,2–3,5 s a **0,69–0,82 s**. (Con el perfil, que añade el coste de contar los nodos: 0,22 s y 1,05–1,16 s; los árboles, de 1,5–1,7 s a 0,03 s; lo que queda está repartido en miles de piezas.) Vale también para volver al título y para salir del juego. Pruebas: `camunas viaje` 76/0, `mayhem` 78/0, `arreglos` 4/0, `atajos` 82/0.
- **T2 medido en el Realme, igual con igual** (14 dic, 00:10: paquete de versión de prueba con Camuñas, camino normal, las mismas partidas y los mismos pasos que la medida de la tarde del 13; `logs/movil_viaje_version_arboles.log`. Un viaje de ida y uno de vuelta: una sola muestra de cada).

  | | Antes (13 dic, tarde) | Ahora |
  |---|---|---|
  | **Vuelta**, del «Sí» del autobús a Madridejos montado | 72,8 s | **61 s** |
  | — de ello, montar Madridejos | 54,7 s | 53,5 s |
  | — de ello, lo que no es montaje (escena del autobús + negro) | 18,1 s | **~7,5 s** |
  | — el negro: soltar Camuñas / leer el mapa / escena nueva | 10–11 s (deducido, sin marcas) | 1,4 / 0,34 / 0,15 = **1,9 s** |
  | **Ida**, del toque a Camuñas montado | 17,9–30,2 s | 20 s |
  | — de ello, montar Camuñas | 10,7–20,7 s | 11,4 s |
  | — el negro: soltar Madridejos / leer el mapa / escena nueva | 7,2–9,5 s (deducido) | 6,1 / 0,57 / 1,8 = **8,5 s** |

  - **La vuelta gana unos 10 s** y lo que queda de ella es montar Madridejos (53–58 s): eso es T1 y Z1.
  - **La ida no mejora de forma medible en el móvil** (8,5 s de negro, dentro de lo de antes), aunque en el PC soltar Madridejos bajó de 2,2–3,5 s a 0,7–0,8 s. Con el paquete de depuración y el perfil (13 dic, 23:50, `logs/movil_viaje_perfil_arboles.log`), los 6–7 s de soltar Madridejos salen repartidos: 3,8 s en las 10.526 piezas de `world` (la mayor, los matojos, 0,62 s; los árboles 0,27 s), 1,3 s en los hijos del juego y 0,8 s en salir del árbol. **Hipótesis, sin comprobar:** con 2–3 GB en intercambio, soltar es sobre todo volver a traer esa memoria, y por eso no hay un culpable; si es así, bajaría con menos memoria ocupada (M1, M3, M4). No hay un «antes» con perfil en el móvil para compararlo.
  - Lo deducido de «antes» sale de las horas del registro, con ±2 s; las marcas `viaje:` solo existen desde el 13 por la tarde.
- **El orden.** De acuerdo con Z0 → Z1 → decidir Z2. Con lo medido, Z3a deja de merecer la pena y en su lugar pondría «la descarga del pueblo» (medir y abaratar), que vale para el viaje y para cualquier vuelta al título. A Z0 le añadiría la prueba de Inicio a mitad de carga.

## Otras formas de ganar lo mismo (Optimización, 13 dic, sin medir aún)

El usuario pregunta si las zonas son la mejor manera de ahorrar memoria y tiempo. Para memoria, no: Z1 no ahorra nada y Z2 es la forma más cara. Para tiempo, Z1 no ataca lo que más pesa. Estas palancas no están medidas y entrarían en Z0.

**Memoria**

| Palanca | Qué se sabe | Coste | Riesgo | Quién |
|---|---|---|---|---|
| Comprimir las texturas que hoy van sin comprimir (los botones no) | 467 archivos en modo «sin pérdida»: de sitios (Merkocarry, Requejo, MasAhorro, Sala Cavernas…), coches y las vistas del pueblo de la autovía. Si estuvieran todas cargadas serían unos 560 MB sin comprimir; comprimidas, 4–8 veces menos. No se sabe cuántas hay cargadas a la vez. | bajo (importación) | letras de carteles algo peores | Texturas |
| Mallas de los sitios comprimidas a 16 bits, como las de las casas | las casas bajaron de 1.760 a 830 MB así; los sitios suman +740 MB en la gráfica del PC (sin separar mallas de texturas) | bajo-medio, en `obra.gd` | los milímetros del z-fighting; el suelo construido tiene que dar las mismas casillas | Pretil, con Optimización |
| Interiores al entrar (26 `*_dentro`, hoy se hacen todos al arrancar) | sin medir | medio | bajo: el fundido de la puerta ya lo tapa | Optimización, con Pretil |
| Z2 | 500–700 MB, estimado | 1–2 semanas | alto | todos |

**Tiempo**

| Palanca | Qué se sabe | Coste | Riesgo | Quién |
|---|---|---|---|---|
| Caché de los sitios hechos a mano | las casas pasaron de 72 a 9 s con la suya; los sitios tardan 15–16 s en cada arranque y no tienen caché (`--obra-tiempos` dirá cuánto es geometría) | medio, en `obra.gd` | bajo: no hay sitios que lleguen tarde | Pretil, con Optimización |
| Desglosar «vecinos y sistemas» | 14–26 s en el móvil, la línea más grande, nunca desglosada | Z0 | — | Optimización, con Sistemas |
| Menos memoria en el móvil | el mismo Realme arranca en 52–60 s un día normal y en 95–109 s cuando va justo: menos memoria es también menos espera | lo de la tabla de memoria | — | — |
| Las pausas y fotogramas de la carga en la vuelta (~11 s) | en negro o con la escena del autobús no hace falta que el tablero se mueva | bajo | sin comprobar | Optimización, con ImportarCoconia |
| Z1 | 35 → 10–12 s (PC), 55 → 20–25 s (móvil), estimado | 2–3 sesiones | medio | todos |

**Orden que propongo:** ampliar Z0 para medir todo lo anterior. Después, primero lo barato (texturas, mallas y caché de los sitios, interiores, las pausas de la vuelta). Z1 solo si el tablero sigue siendo largo, y Z2 solo si sigue faltando memoria.

## Lo medido en Z0 (Optimización, 13 dic)

El usuario: «Sí, medirlo todo». Medido en el Realme (un solo arranque) con un paquete de prueba (`MATRI_ARGS="--respiros --medir-memoria"`, instalado encima como actualización, un día sin apuros: carga entera 50,5 s) y en el PC. La sonda es `scripts/medir_memoria.gd`: con `--medir-memoria`, 4 s después de la carga escribe las líneas «mem:» y cierra el juego. La línea de cada paso de `--timing` lleva ahora también «tex» y «buf», la memoria de la gráfica en texturas y en mallas. Registros: `logs/movil_z0_a.log`, `logs/z0_pc.log` y `logs/home_z0_logcat.txt`.

**Memoria en el Realme, por pasos de la carga**

| Paso | Tiempo | Gráfica | Texturas | Mallas |
|---|---|---|---|---|
| Casas (de la caché) | 9,1 s | +401 MB | +13 | +387 |
| ~150 sitios hechos a mano | 18,8 s | +700 MB | **+409** | +217 |
| Vecinos y sistemas | 9,0 s | +275 MB | +169 | +54 |
| Suelo, plantas, objetos | 3,3 s | +60 MB | — | +41 |
| **Al final** | | **1.661 MB** | **692** | **779** |

Mientras carga, el juego ocupa 3,3–3,5 GB, de ellos **2,2–2,7 GB en intercambio** (memoria pasada al almacenamiento). La memoria de la gráfica del móvil es su RAM.

**Lo que más pesa en el móvil**

- **Texturas sin comprimir: 349 MB de los 410 de las mallas** (415 texturas). Desde el 28 nov el paquete de Android comprime las texturas con mipmaps, las de las cosas en 3D. Deja tal cual las que no tienen, que son letreros, rótulos, murales y carteles, porque la compresión ETC2 emborrona las letras.
  - Las más grandes son las dos vistas del tráfico de la autovía, de 4.096 × 1.536 cada una (48 MB entre las dos), y «peleas» del Recress (12 MB).
  - Después van la pista del polideportivo (9,2 MB), el mural de la almazara (7,1), el rótulo del Merkocarry (6,0), los anuncios del polideportivo (5,5) y el logo del Kebab Luis (5,1).
  - Las de las carpetas de los sitios suman unos 250 MB. De los 349 MB, 20 MB son texturas hechas con código: esas no se comprimen al importar.
- **La sonda solo ve 410 de los 692 MB de texturas.** Antes del pueblo ya hay 88 MB: pantallas, menús, cielo y las fotos leídas por adelantado. Quedan ~190 MB sin repartir. Probablemente son texturas que no cuelgan de una malla (guardadas en variables, 2D, letras de los Label3D, otras vistas), pero no está comprobado. El paso de cada sitio sube más que lo que la sonda le da: en la Travesía del Clavel, +30 MB en su paso y 2,2 MB suyos en la sonda. Parte es la primera carga de fotos que comparten varios sitios.
- **Mallas: 725 MB calculados** (la gráfica dice 779 MB de búferes).
  - Las casas, ~390 MB, ya van comprimidas.
  - Los vecinos (`npc.gd`) suman 81,5 MB en 2.624 mallas: cada vecino lleva las suyas.
  - Cada sitio tiene poca malla (de 0,1 a 8 MB); entre todos, +217 MB.
- **Los 27 interiores** (tiendas por dentro, el Recress, el polideportivo…): 1.977 nodos, 44,6 MB de mallas y 49,7 MB de texturas que solo usan ellos. Son **~94 MB**. Los que más pesan son la sala del Recress (25 MB), el polideportivo por dentro (17), el campo nuevo (10) y los dos supermercados (15).

**Tiempo, en el PC** (en el móvil, más o menos ×1,1 los sitios y ×1,3 los vecinos)

- **Sitios: 17,5 s.**
  - 5,5 s en juntar sus mallas (`obra.gd`, `_commit_merged`).
  - 0,4 s en sus sólidos.
  - El resto, ~11,6 s, en hacer las piezas con código.
- **Vecinos y sistemas: 6,8 s.**
  - Los pasos más largos:

    | Paso | Tiempo |
    |---|---|
    | `recress.setup` (la sala) | 0,73 s |
    | `zonas.setup` (cementerio y afueras) | 0,72 s |
    | Kebab Luis | 0,33 s |
    | Henry y el puente | 0,32 s |
    | fiesta y eventos | 0,32 s |
    | luto | 0,17 s |
    | V.I.P. y la casa | 0,14 s |

  - El resto son muchos pasos pequeños: los vecinos uno a uno.
- **La pantalla en negro del viaje** (ImportarCoconia, en sus notas): casi todo es descargar el pueblo que se deja (2,2–3,6 s). Leer el mapa tarda 0,1–0,35 s.

**Inicio a mitad de la carga: encontrada la causa** (Realme, `logs/home_z0_logcat.txt`). No es Godot.
- Los anuncios (`anuncios.gd`, AdMob) se preparan 12 s después de empezar, antes del pueblo, con un anuncio guardado. Eso abre el proceso del visor web (`com.google.android.webview:sandboxed_process0`).
- Al pasar a segundo plano con 1,3 GB en intercambio, Android mata primero ese proceso por memoria.
- El visor web que lo usaba no tiene quien atienda esa muerte, y Chromium cierra la aplicación entera: «Render process … kill (OOM or update) wasn't handed by all associated webviews, killing application».
- Por eso pasa en las cargas y en los viajes, con más memoria ocupada, y no jugando.
- Se lo he pasado a Sistemas (`anuncios.gd` es suyo).

**Lo que cambia respecto a lo de arriba**

- La memoria de los sitios es sobre todo de **texturas sin comprimir**, no de mallas.
  - Comprimir los letreros en el móvil gana más que Z2, por mucho menos.
  - Comprimir las mallas de los sitios ganaría poco: como mucho un tercio de 217 MB.
- **Z2 casi no sale a cuenta.** Con las texturas comprimidas, a los sitios les quedarían ~217 MB de mallas y ~100 de texturas. Lo que Z2 podría soltar es una parte de eso.
- **La caché de los sitios** quitaría los 5,5 s de juntar mallas, que están medidos, y una parte de los 11,6 s de piezas, que no está medida. Los scripts de los sitios tendrían que seguir ejecutándose por los asientos, los sólidos, los suelos y el estado. Entre 5,5 y ~10 s en el PC, sin medir; lo acotaría un contador dentro de las piezas de `obra.gd`, como `t_commit`.
- **Los anuncios:** la causa del cierre está bien apoyada por el registro. Falta probar que una carga sin AdMob preparado sobrevive a Inicio.
- **Comprimir los letreros reabre una decisión del 28 nov** (dejar las letras sin comprimir). Lo de ASTC está sin comprobar en este proyecto. Que `compress/high_quality=true` dé ASTC en el móvil es lo que dice Godot (`android_copia.py` hoy lo pone en false para las fotos). Una gráfica sin ASTC la descomprimiría al cargar: más tiempo y nada de ahorro. Hay que verlo también en la Lite (OpenGL) y con fotos de antes y después.

## Orden que propongo con los números (Optimización, 13 dic)

Son dos vías que pueden ir a la vez, porque tocan cosas distintas.

**Memoria (y menos intercambio, que también alarga las cargas los días justos)**

| # | Qué | Gana (móvil) | Coste | Quién |
|---|---|---|---|---|
| M1 | Comprimir en Android los letreros y murales con ASTC 4×4 (1 byte por píxel, mejor con las letras que ETC2) y dejar las dos vistas del tráfico a la mitad | hasta ~250 MB, estimado | bajo (`android_copia.py`), con fotos de antes y después | Texturas, con Sistemas |
| M2 | Los anuncios, después de la carga | que Inicio no cierre el juego cargando (falta probarlo) | bajo | Sistemas |
| M3 | Interiores al entrar por la puerta | ~94 MB y parte de la carga | medio | Optimización, con Pretil |
| M4 | Vecinos con mallas compartidas | hasta ~60 MB, estimado | medio | Sistemas |
| — | Z2 | ~150–250 MB después de lo anterior | 1–2 semanas, riesgo alto | no lo propongo |

**Tiempo (y la vuelta de Camuñas, hoy 73 s en el Realme un día justo)**

**T0, nuevo (13 dic, tarde): los fotogramas entre pasos.**
- Después de cada uno de los 166 pasos de la carga, `game.gd` espera a que se dibuje un fotograma.
- En el Realme los pasos suman 43,2 s y la carga entera 50,5 s, así que unos 7,2 s se van en esos fotogramas. Los días justos, 31,6 s. En el PC, 3,5 s.
- Esperar el fotograma solo si han pasado 150 ms, como ya hacen los respiros, ganaría unos 5 s por carga y por viaje en el móvil, estimado. Son pocas líneas, y se lo he propuesto a Sistemas.
- **Corrección (13 dic, 22 h): esa estimación no se sostiene.**
  - Los 7,2 s «entre pasos» incluyen lo que hace `_ready` antes del primer paso (el reloj empieza allí), no solo fotogramas.
  - En el PC, saltar los 149 fotogramas ahorra solo 0,4 s (2,7 ms cada uno).
  - Lo decide el Realme, con dos paquetes alternados. Si gana menos de ~2 s, T0 sale del bucle antes de la tanda de pruebas juntas.

| # | Qué | Gana | Vuelta de Camuñas después |
|---|---|---|---|
| T1 | Caché de los sitios hechos a mano (Pretil, con Optimización) | 5,5–10 s por carga, sin medir | ~63–67 s |
| T2 | Soltar el pueblo a trozos en los viajes (ImportarCoconia) | 2–3,5 s de negro (medido en el PC) | ~60–65 s |
| T3 | Z1, lo cercano primero | el montaje a la llegada, de ~45 s a 20–25 s | **~35–40 s** |

**Corrección de la cuenta de Z1** (las cifras de la tabla de arriba daban por hecho que Z1 dejaba el montaje en 20–25 s, y no sale así).
- El montaje de la vuelta, 54,7 s, se reparte así:

  | Parte | Tiempo |
  |---|---|
  | Casas | 9,8 s |
  | Sitios hechos a mano | 15,5 s |
  | Vecinos y sistemas | 13,9 s |
  | Suelo, plantas y objetos | 3,8 s |
  | Pausas y fotogramas | 11,1 s |

- Si Z1 solo deja para después los sitios lejanos, quedan las casas, los vecinos y lo demás: la vuelta quedaría en unos **45–50 s** con T0, T1 y T2.
- Bajar a **~35 s** exige además:
  - leer las casas por cuadros, lo cercano primero (la caché de las casas ya va por cuadros);
  - dejar para después los vecinos y sistemas lejanos.

  Eso es más trabajo que el registro de sitios.
- Antes de Z1 hay que decidir hasta dónde llega.

Con T1 y T2 la vuelta no baja lo bastante: hace falta Z1 para acercarse a lo que el usuario pide. La vía de memoria también ayuda al tiempo en el móvil (hoy 2,2–2,7 GB en intercambio mientras carga), pero no hay forma de saber cuánto sin medirlo.

## Z1 entero, hasta ~35 s (decidido por el usuario, 13 dic)

El usuario eligió «Todo, hasta ~35 s»: casas, sitios y vecinos, lo cercano primero.

**Presupuesto de la vuelta de Camuñas en el Realme**

| Parte | Hoy (día justo) | Tope |
|---|---|---|
| Escena del autobús | 8–9 s | 8 s (no se toca) |
| Negro (descargar Camuñas, T2) | 10–11 s → **1,9 s medido** (T2 hecho, 14 dic) | 3 s ✔ |
| Casas | 9,8 s | 3 s |
| Sitios hechos a mano | 15,5 s | 4 s |
| Vecinos y sistemas | 13,9 s | 7 s |
| Suelo, plantas secas, objetos | 3,8 s | 3,5 s |
| Pausas y fotogramas | 11,1 s | 3 s (sin apoyo de T0: solo bajaría con lo que Z1 deje para después) |
| **Total** | **73 s → ~61 s** (T2, medido por ImportarCoconia el 14 dic: montaje 53,5 s + ~7,5 s del resto) | **~32–35 s** |

Con el negro ya bajo el tope, el resto del camino hasta ~35 s es el montaje (53,5 s en esa medida): casas, sitios, vecinos y pausas.

**Lo que ya sabemos de cada parte**
- **Casas** (Realme, 5001 casas en 10,4 s):
  - 4,1 s son leer la caché;
  - 4,0 s son las piezas de las ~1300 casas que se rehacen en cada arranque aunque la caché esté leída. Solo 3699 salen de ella.
  - Leer por cuadros, lo cercano primero, solo recorta los 4,1 s (`lotes.gd` ya lee por cuadros: `_flush_cached`, `stream`).
  - Para los otros 4 s hay que saber por qué esas casas no se guardan. La medición nueva lo cuenta: función propia, hijos, tela, o marcas y contornos. Si casi todas solo dejan contornos o marcas, guardarlos también gana en cada arranque y sin riesgo de orden.
- **Sitios:**
  - Se aplaza la geometría, no el registro. Los sitios añaden paredes a `MapData.outlines`, y de lo que dejan leen los vecinos, `rondas`, los rayos de las plantas secas, `_bounds` y el suelo construido.
  - Si el script de un sitio sin su geometría es barato (es lo que mide T1), todos los scripts siguen corriendo en la carga y solo las mallas de los lejanos se hacen después. Si no es barato, hay que repasar los ~150 sitios uno a uno.
  - **Por eso la medida de T1 es el primer paso de Z1**, y espera la respuesta de Pretil sobre `obra.gd`.
- **Vecinos y sistemas:** son ~70 `setup` en `game.gd`.
  - En el móvil no sabemos aún cuál pesa, porque la exportación no da la línea. Desde hoy cada respiro se nombra por su paso y su número, igual en el PC y en el móvil.
  - En el PC: Recress 0,73 s, zonas 0,72, kebab 0,33, Henry y el puente 0,32, fiesta y eventos 0,32.
  - Dos recortes posibles:
    - no rehacer en el viaje lo que no depende del pueblo (ImportarCoconia);
    - que los vecinos compartan mallas (M4 de Sistemas, que también ahorra tiempo).

**T2, el negro del viaje: culpable encontrado** (ImportarCoconia, 13 dic, perfil en ventana, `logs/selftest_camunas_viaje_timing_viaje-perfil_20261213_210358.log`):
- Casi toda la descarga es un solo nodo: `world.tree_body`, un StaticBody3D con un CollisionShape3D por árbol.
  - Madridejos: 16.238 troncos, 1,5–1,7 s de 2,4–2,6 s.
  - Camuñas: 24.405 troncos, 3,5 s de 3,75 s.
- Crece con el cuadrado del número de troncos: al soltar cada forma, el cuerpo renumera todas las que quedan.
- El arreglo son unas 12 líneas en `world.gd`: un cuerpo por cuadro de 128 m. Lo aplica ImportarCoconia.
- En el PC se espera la descarga de Camuñas de 3,75 a ~0,2 s y la de Madridejos de 2,4 a ~0,9 s. También vale para volver al título y para salir del juego. En el Realme, medido el 14 dic con un paquete de publicación: el negro de la vuelta baja de 10–11 a 1,9 s; la ida no mejora de forma medible (8,5 s; ver las notas de ImportarCoconia).

**M2 y M4, hechos por Sistemas (13 dic, PC):**
- M2: AdMob arranca después de la carga (`anuncios.start()` en `_boot_done`). Falta probar en el Realme que pulsar Inicio a mitad de la carga ya no cierra el juego.
- M4: las mallas de los vecinos van empaquetadas (`Parts.merge_under`, solo desde `chara.gd`). En el PC, con `--medir-memoria`:
  - mallas de `npc.gd`: 81,2 → 56,6 MB;
  - memoria de la tarjeta: 1971 → 1939 MB.
- `--vecinos-sin-empaquetar` deja los vecinos como antes, para comparar.

**T0 y T1 medidos en el PC (13 dic, 21:45, `logs/t0_*.log`, `logs/t1_sin_escribir.log`)**
- **T0, el pueblo sale igual.** Hubo cinco arranques con caché: dos como antes, uno con T0 y uno sin ningún fotograma entre sitios. Las huellas con posiciones se compararon sin los índices de hijos, porque el orden de los hijos del juego cambia con los fotogramas.
  - Lo que difiere es lo mismo que difiere entre dos arranques normales: vecinos y coches que andan, clientes del kebab, y 454 MultiMesh bajo un hijo de `world` que cambian en cada arranque.
- **T0 no gana en el PC:** 32,0 s → 31,8 s, porque allí un fotograma cuesta poco. En el móvil cada fotograma espera ~33 ms (30 Hz); falta medirlo allí.
  - Con T0 se saltan 93 de los 148 fotogramas entre sitios.
  - Sin ningún fotograma, la espera más larga del tablero sube a 15 s. Por eso T0 dibuja uno cada 150 ms.
- **T1, los sitios sin su geometría** (`--obra-sin-escribir`): los 150 sitios pasan de 14,5 s a 8,3 s. La geometría es el 43 % (6,1 s); el 57 % es el código de los sitios.
  - Más ahorro de geometría: MasAhorro 0,65 → 0,32 s, Sala Cavernas 0,40 → 0,15, Silo 0,32 → 0,14, IES 0,33 → 0,15.
  - Más código sin geometría: Paseo del Cristo 0,74 s, plaza 0,39, hostal 0,36, cementerio 0,33.
  - **Consecuencia para Z1:**
    - Una caché de mallas de los sitios, o hacer después las mallas de los lejanos, quita como mucho unos 6 s en el PC.
    - Para quitar más hay que no correr el código de los sitios lejanos. Es el camino (b), que Pretil quiere ver en diseño antes.
- **Casas:** la primera cuenta salió mal, porque contaba como hijos las mallas propias de la casa. Ya está corregida para la próxima medida.
  - Con Z1, las casas que se rehacen también se dejan para después si están lejos, así que guardarlas en la caché ya no es urgente.
- **Para la prueba de Z1 hay que fijar el azar de los árboles.** El tamaño y el giro de cada árbol salen de `randf` sin semilla en `world.gd` `_trees`. Por eso hay 454 MultiMesh distintos en cada arranque, y la huella no puede salir igual. Basta una semilla por árbol, sacada de su posición.
- **Un hueco en la prueba de T0:** las plantas secas leyeron su caché, así que sus rayos no corrieron sin fotogramas. Falta un arranque `--fotogramas-nunca` en frío, sin `matojos.cache`, comparado con `calentar`.
- **Lo que decide Z1 en los sitios:** la geometría sola baja los 15,5 s del móvil a unos 9 s como mucho, y el tope es 4 s. Hay que dejar para después el sitio entero.
  - Siguiente medida: qué deja cada sitio fuera de sí mismo (paredes en `MapData.outlines`, marcas, farolas, terrazas, asientos, sólidos, `places[]`).
  - Esa tabla es el diseño que pide Pretil, y dice qué sitios lejanos no dejan nada.

**Qué deja cada sitio fuera de sí mismo** (`--sitios-fuera`, PC, 13 dic, `logs/sitios_fuera.txt`, una línea por sitio)
- **49 de 150 no dejan nada fuera** salvo su propio nodo (casi siempre 2: el sitio y su cuerpo de colisiones) y sus sólidos.
  - Son casi todos casas de la Calle Real, del Salvador y del Teniente Infante, el chalé de la cooperativa, los kebabs, la clínica, el esqueleto de Don Pedro, los bloques de las Viñas y las pancartas.
  - Estos se pueden hacer enteros más tarde sin más.
- **Los otros 101 dejan algo**, en este número de sitios:

  | Qué dejan | Sitios |
  |---|---|
  | Pasarelas (`decks`) | 46 |
  | Zonas sin muebles | 32 |
  | Paredes (`outlines`) | 31 |
  | Farolas | 22 |
  | Muebles (`extra_props`) | 20 |
  | Asientos | 8 |
  | Terrazas | 7 |
  | Pintadas | 3 |
  | Una calle cortada | 1 |
- **Lo que impide hacerlos tarde sin más:**
  - las zonas sin muebles y los muebles los lee `props.gd` una vez, al poner los muebles de todo el pueblo;
  - las farolas las lee `lights.gd`;
  - las paredes y las pasarelas sirven para andar, y hacen falta al llegar a ese sitio.
- **Propuesta para el diseño que pide Pretil** (sin escribir nada aún):
  - Lo que cada sitio deja fuera son datos pequeños y siempre iguales. Se guardan por sitio en una caché, cuya clave incluye el guion, el mapa, las banderas y el estado.
  - Al arrancar, los sitios lejanos solo ponen esos datos, sin construirse.
  - Cuando se construyen más tarde, lo que añadan otra vez a esas listas se quita, porque ya estaba.
  - Los sólidos van con el sitio, y la cola de construir sigue a la cámara de lo cercano a lo lejano.

**Notas de Pretil sobre esa propuesta (13 dic, noche)**, de la más seria a la menos:
1. **Otros scripts leen el objeto del sitio, no solo las listas.** Puertas, flechas de tienda, sitios de dependientes y vecinos, azafrán, `cuartel.patrol`, `estacion.set_restored`, `bridge.set_works`, la plaza de toros, los seis estados de la casa, las inauguraciones…
   - Un primer grep da ~45 sitios leídos por ~53 scripts, y es un mínimo: solo busca `world.<sitio>.`.
   - O el objeto existe siempre (sus variables desde la caché, la geometría después y los cambios de estado apuntados y aplicados al construirlo), o hace falta la lista de quién lee qué.
2. **El estado cambia mientras el sitio está lejos** (misiones, inauguraciones, los arreglos de cada noche). Hace falta un registro de estado pendiente por sitio, y la clave de la caché tiene que ser el estado al construir, no al arrancar.
3. **Registros fuera de las listas contadas:**
   - los atajos se apuntan en la lista propia de `atajo.gd` (el contador «7 de 7», la Agenda y el arreglo de cada noche);
   - `atajo_sopiss.gd` abre la pared de la manzana, o sea que cambia el mundo en vez de añadir;
   - los textos, las luces y lo que tiene `_process`;
   - las zonas sin muebles y la calle cortada tienen que salir de la caché antes de sus pasos, en el mismo orden que hoy.
4. **La clave de la caché necesita más cosas:** `obra.gd`, `atajo.gd`, `parts.gd`, `casas_calles.gd`, los JSON y glb que lee cada sitio, el pueblo y la calidad. Además, unos sitios dependen de otros (el garaje de `tinf_c7` y el atajo de Sopiss; `parcela.gd`; `atajo_patio.gd`).
5. **«Lejos» no puede ser lejos del jugador:** la cámara se separa (dron, escenas, autobús, cámara quieta, rescate, vistas) y en el cooperativo hay dos jugadores. Los hitos que se ven desde todo el pueblo (silo, torre del agua, iglesia y Petril, molino, plaza de toros, toro, sierras, carteles de la entrada) tienen que estar siempre hechos o tener su propio nivel lejano.
6. **Construir al acercarse** es una llamada de 50–300 ms en los sitios grandes. Hay que repartirla, un sitio por fotograma con margen, en el hilo principal.
7. **Pruebas:** el autotest debe construir todo por defecto, y hace falta una comprobación por sitio de que la caché y la construcción dejan las mismas listas.

Nuevo: `esqueleto.gd` (con `toledo_15.gd` y `arroyuelo_55.gd`) no deja nada fuera salvo su nodo y sus sólidos.

**Lo que se deduce:** la parte de sitios de Z1 es el trabajo más grande del plan. La pieza central sería algo como la caché de las casas, pero para sitios: el objeto existe siempre y las variables salen de la caché. Eso vive en `obra.gd`, con Pretil, y con excepciones por sitio. Antes de escribirlo hace falta la lista de quién lee qué de cada sitio.

**Medido en el Realme (13 dic, 23:15–23:50, paquetes de prueba del árbol con M2, M4 y el arreglo de los árboles; `logs/movil_tanda.txt`, `logs/movil_*_a.log`)**

| Arranque | Total | Pasos | Entre pasos | Casas | Sitios | Vecinos |
|---|---|---|---|---|---|---|
| Con T0 (`t0_a`) | 53,3 s | 45,5 s | 7,8 s | 8,2 s | 20,3 s | 11,4 s |
| Sin T0 (`todos_a`) | 57,2 s | 49,1 s | 8,1 s | 8,3 s | 22,8 s | 11,6 s |
| Sin T0 (`todos_b`) | 54,7 s | 46,3 s | 8,4 s | 8,2 s | 21,8 s | 10,3 s |
| ASTC (`astc_b`) | 53,9 s | | | | | 10,5 s |

- **T0 sale fuera** (quitado de `game.gd` el 14 dic a las 0:08; falta un arranque completo en la tanda conjunta): el tiempo entre pasos baja menos de 1 s (de 8,1–8,4 a 7,8 s). La diferencia del total está dentro de lo que varía el móvil de un arranque a otro, y no llega a los 2 s fijados.
  - `t0_b` no cuenta: rehízo la caché de las casas (92,8 s) al instalar otro paquete de prueba encima.
- **T1 en el móvil:** los 148 sitios tardan 20,3 s con geometría y 13,9 s sin ella. La geometría es el 31 %; en el móvil pesa aún más el código de los sitios que en el PC.
- **M1, letreros en ASTC** (`MATRI_ASTC=1`):
  - texturas en la tarjeta: 692 → 434 MB (**−258 MB**);
  - texturas sobre mallas: 410 → 157 MB;
  - memoria de vídeo: 1661 → 1361 MB (con M4).
  - La carga dura lo mismo. Un primer arranque tuvo un fotograma de 13 s en `actors#38` que no se repitió en el segundo.
  - **Aprobado por el usuario el 14 dic** («Sí, a ASTC»). Desde entonces va en todos los paquetes de Android: `tools/android_copia.py` ya no pide `MATRI_ASTC=1`. En Lite, los de la lista no se reducen a la mitad: se quedan al tamaño aprobado.
- **M2, Inicio a los 46 s de la carga:** el juego sigue vivo 40 s después y al volver. Durante la carga no arranca nuestro WebView (los únicos del logcat son de otra aplicación). Falta ver la línea `[anuncios] start` en una carga completa.

**Lo que cambia de un arranque a otro** (para la prueba de igualdad de Z1, que compara el pueblo hecho de golpe con el hecho por partes):
- **Los árboles**: `_trees` en `world.gd` saca el tamaño y el giro con el azar global. Salen 454 MultiMesh distintos en cada arranque. Lo fijo yo al empezar Z1, avisando antes.
- **Los remolques con rampa**: Sistemas ya usa la semilla en `props.gd` (14 dic). Aun así se mueven si hay un coche aparcado a menos de 14 m de su sitio.
- **Los coches aparcados**: cambian a propósito y no se tocan. La prueba los deja fuera de la comparación.

**Quién lee cada sitio** (Optimización, 14 dic; solo lectura, sin tocar ningún sitio)
- **Corregido el mismo día.** El primer recuento no veía `world.get("…")`, que es la forma más usada, y además tomaba por lecturas del mundo las de `G.get("…")`. Las cifras de abajo ya están corregidas.
- **152 pasos de sitios en Madridejos**, que en el móvil tardan 23,1 s (`todos_a`). En el juego los leen así:

  | Quién los lee | Sitios | Móvil |
  |---|---|---|
  | Ningún script del juego (a 51 de ellos los lee el autotest) | 59 | 5,8 s |
  | Solo la Agenda (`comunidad.gd`) | 23 | 4,3 s |
  | Otros scripts del juego | 70 | 13,1 s |

- **Lecturas con una lista de claves dentro del script**, que el grep por nombre no ve:
  - `entradas.gd`: `SET_WORDS` y `shops()`, 27 interiores (`.dentro` o `.tienda`);
  - `comunidad.gd` (la Agenda): `PLACES`, 75 sitios;
  - `tiendas_ropa.gd` y `apartes.gd`: las 6 tiendas de ropa;
  - `pili.gd`: `SHOPS`, 13 puertas;
  - `props.gd`: las terrazas (4) y `coach_stops` (`colegio.shelter`, `cementerio.bus_stop`, `estacion.door`);
  - `paseos.gd`: `SHOPS` (`chinos`, `bancosancho`);
  - `game.gd`: `CHAVISCA_SHOTS` (Petril, plaza, toros, molino, almazara, Caridad), que encuadra la cámara con sus mallas;
  - `zonas.gd`: el sitio de cada zona (el cementerio: sus esquinas y `map_at`);
  - `fondo_casa.gd`: recorre todas las variables del mundo buscando `cajero_spot` (`bancosancho`, `real_banco`, `real_esquina`).
- **Sitios que leen a otros sitios**, así que van en grupo (A→B: B lee a A):
  - `real_entrada`→`real_cruce`, `real_gris`→`real_paso`, `real_casona`→`real_corral`→`real_marcos`→`real_dany`→`real_torre`;
  - `real_esquina`→`salv_solar`, `real_banco`→`real_entrada`, `salv_labor`→`salv_atrio`;
  - `sopiss` y `tinf_c7`→`atajo_sopiss`, `estacion_parque`→`estacion`, `cristoprado`→`paseo`, y el Paseo de Sancho (abajo).
- **Lecturas que necesitan la geometría:**
  - la caja de la Agenda (`box()`);
  - el rectángulo de `matojos.gd` (`_place_rect`), que evita poner matojos en el suelo de los sitios;
  - el encuadre de la entrada del Modo Golismeo (`_place_shot`);
  - `siluetas.gd`, que esconde la torre del agua de verdad.
- **Variables fijas de los scripts de los sitios:** casi todas guardan texturas y letras hechas en la primera construcción, y no molestan. Las excepciones son las listas de `pancarta.gd` y el grupo `atajos` de `atajo.gd`.
- **Recorridos de nodos:** `luces_corte.gd` ya sigue los nodos que llegan tarde (`node_added`), y `matojos.gd` tiene `late_places`.
- **Qué leen los scripts del juego** (sin el autotest):
  - **Constantes** (`PLAY`, `PLOT`, `YARD`, `L_N`, `DOOR_X`…): salen del script.
  - **Datos sueltos**:
    - las puertas y los sitios donde se pone la gente: `door`, `spot`, `shelter`, `bus_stop`, `marciano_spot`, `cajero_spot`;
    - `terrace_mid`, `clean_spots`, `desk_spots`.
  - **Nodos, o funciones que tocan nodos**:
    - los interiores (`.dentro`, `.tienda`);
    - `cruce.heads`, `set_light`, `set_walk`;
    - `coop.gate` y `tick`;
    - las aspas del molino;
    - `casa_fuera.set_state`, `estacion.set_restored` y el arreglo de los toros.
- **El primer lote fácil:** 34 sitios que no lee nadie, o solo la Agenda, y que no dejan nada fuera. Se quedan fuera las pancartas y los atajos. **En el móvil suman 1,95 s de 23 s.**
- **Lo que se deduce:** retrasar sitios no basta.
  - El lote fácil son 2 s.
  - Los sitios grandes tienen nodos que leen muchos scripts.
  - Construir un sitio retrasado es una sola llamada: 1,2 s el Paseo y 0,9 s el cementerio en el Realme. Ningún tope por fotograma puede partirla.
  - De ahí el diseño de abajo.
- **Paseo de Sancho Álvarez** (nota de Pretil, 14 dic; aún sin aprobar):
  - son tres scripts sobre `obra.gd`, todos desde `_build_sancho`: `cajal_5.gd`, `sancho_lado.gd` (dos, en `world.sancho_lados`, que el recuento no veía porque se llena como diccionario) y `sancho_suelo.gd`;
  - no dejan nada fuera de su nodo, solo mallas y sólidos. **Corregido el 14 dic a las 4:49:** `sancho_suelo.gd` apunta ahora 3 asientos en el registro fijo de `asientos.gd`, además de sus 6 sólidos;
  - al construirse, `sancho_suelo` lee de `cajal_5` (`paso_at()`, `corners`, `paso_l` y las constantes) y de los dos lados (`spot()`, `long`);
  - el recuento lo pone entre los «otros scripts», pero se leen entre ellos. Fuera de `world.gd` solo los lee el autotest (`--sancho`).
  - Para el diseño es un **grupo**: o se construyen juntos, o esos datos van a la caché. Lo mismo que `tinf_c7` con el atajo de Sopiss (nota 4 de Pretil).

**Diseño de Z1 para los sitios: guardarlos hechos en vez de retrasarlos** (propuesta de Optimización para Pretil, 14 dic; no hay nada escrito)
- **La idea.**
  - Lo que cuesta no es que el sitio esté, sino correr su código: es el 69 % en el móvil (T1: 20,3 s con geometría, 13,9 s sin ella).
  - Con las casas ya se hizo algo parecido: `casas.cache` se lee en el móvil en 4,0 s (174 MB).
    - Pero no es lo mismo: guarda solo las mallas, y el código de las casas sigue corriendo (8,3 s el paso entero).
    - Los 92,8 s de hacerlas desde cero incluyen escribir la caché.
    - Solo las 3701 casas que son nada más que sus piezas (`keep_house` en `lotes.gd`) se saltan su código.
    - Hay que ver con Sistemas si los sitios sencillos caben en ese mismo formato antes de inventar otro.
  - Para los sitios sería un `user://sitios.cache`: cada sitio se guarda una vez hecho y se lee en los arranques siguientes.
- **Qué se guarda de cada sitio**, la vez que se hace de verdad:
  - su nodo y su cuerpo de sólidos, tal cual: mallas, `Label3D`, luces, nodos hijos y `CollisionShape3D`, en una escena binaria;
  - sus variables de script:
    - los datos, tal cual;
    - las que apuntan a nodos suyos, como ruta dentro del sitio;
    - los materiales, por su clave, para volver a usar al leerlos los compartidos de `texturas.gd` y `obra.gd`;
  - lo que deja en las listas del mundo, en el mismo orden: paredes, pasarelas, farolas, muebles, zonas sin muebles, terrazas, pintadas, calles cortadas y asientos. Es lo que ya cuenta `--sitios-fuera`, pero con las entradas en vez de los números.
- **Al arrancar con una caché que encaja**, cada sitio de la lista se lee en vez de construirse. Sale el mismo objeto (un `Node3D` con su script), con los mismos nodos y las mismas listas. Ningún lector cambia, y su `_ready` corre como hoy.
- **Qué sitios entran:** solo aquellos en los que hacerlo y leerlo dan lo mismo. El autotest lo comprueba sitio a sitio: la huella de las mallas con su posición (`--mundo-huella-donde`), las variables y las entradas de las listas.
  - Al principio se quedan fuera:
    - las pancartas, por sus listas fijas;
    - los atajos: el grupo de `atajo.gd` y la pared que abre el de Sopiss;
    - los sitios cuya construcción lee la partida, salvo que ese estado entre en la clave.
  - Los grupos (sitios que leen a otros) entran o salen juntos.
- **La clave**, como la de las casas:
  - la huella de los scripts: `obra`, `parts`, `texturas`, `casas_calles`, `atajo`, el de cada sitio y lo que precarga;
  - el mapa, los JSON y glb que lee, el pueblo, la calidad y la versión.
  - Va hecha dentro del paquete de Android, con `--preparar --cache-envio`, como `casas.cache`.
- **Los cambios de estado después de arrancar** (misiones, inauguraciones, arreglos de cada noche) siguen como hoy: las funciones de siempre sobre el objeto de verdad.
- **Las 7 notas de Pretil:**
  - 1: resuelta, porque el objeto es el de verdad.
  - 2: resuelta para lo que cambia después de arrancar. El estado que lee la construcción va en la clave, o ese sitio se queda fuera.
  - 3: la lista de sitios que entran, más la comprobación del autotest.
  - 4: la clave.
  - 5 y 6: no se dan, porque nada espera a la cámara ni se construye en mitad del juego.
  - 7: la comprobación sitio a sitio.
- **Lo que daría sobre el papel** (Realme, `todos_a`, sin ASTC):
  - Mientras se hacen los sitios:
    - los búferes de mallas suben 214 MB (de 442 a 656);
    - las texturas, 408 MB (de 104 a 512; con ASTC, menos);
    - el intercambio, de 368 a 1435 MB;
    - los sólidos tardan 0,7 s.
  - Sitio a sitio, en el log del Realme (`movil_todos_a.log` y `movil_t1_a.log`), el tiempo de los grandes es código, no texturas:
    - el Paseo, 1183 ms, de ellos 1060 sin geometría y ninguna textura nueva;
    - el cementerio, 928 ms (554 sin geometría, 4 MB de texturas);
    - la plaza, 796 ms (583, 11 MB).
    - Ese código es lo que una caché quita.
  - Lo que queda al leer de la caché:
    - las mallas, a la velocidad de las casas (≈ 5 s para 217 MB);
    - los sólidos, 0,7 s;
    - las texturas, que se cargan igual (sin medir);
    - crear los nodos (sin medir);
    - el intercambio de memoria, que no baja.
  - **Sin medir, sitios 23 s → ~8–11 s y arranque 54 → ~40 s.** Es una estimación, no una promesa: la decide la medida del primer paso.
  - Con las casas por cuadros y los vecinos partidos, que es el resto de Z1, se acercaría a los 35 s.
- **Los 25 sitios más lentos, mirados en su script:**
  - ninguno lee el nivel gráfico ni la partida al construirse;
  - 10 tienen `_process`, que corre igual sobre el objeto leído;
  - 10 hacen texturas en el momento (`ImageTexture`), que irían dentro de la caché o se rehacen;
  - MasAhorro y las Cavernas añaden al mundo un segundo nodo (su interior), que se guarda aparte.
  - **Riesgo sin mirar aún:** los nodos con script de dentro de un sitio (interiores, puertas, aspas) guardan sus variables igual que el sitio, y una escena empaquetada no las guarda. Hay que recorrerlos todos.
  - **Riesgo de los materiales:** si al leer no se vuelven a enlazar los compartidos, cada sitio traería sus copias y se perdería lo ganado en el paso 1.
  - Coste: otro archivo de unos 200 MB sin comprimir en `user://`, y otro tanto en el paquete de Android (mirarlo contra `guion/google_play.md`).
- **Primer paso, SOLO MEDIDA y con el visto bueno de Pretil:**
  - una bandera que guarde y vuelva a leer tres sitios grandes (el Paseo, el cementerio y la plaza), dentro de un arranque completo y en su sitio de la carga, no sueltos;
  - imprime cuánto tarda hacerlos y cuánto leerlos, lo que no sale igual, los dibujos y la memoria de vídeo, en el PC y en el Realme;
  - no se guarda `obra.gd` mientras Pretil esté con sus fachadas o Sistemas con su tanda.
  - Si leer no sale al menos 3 veces más rápido, la idea se deja antes de tocar nada más.
- **Condiciones de Pretil** (14 dic). Está de acuerdo con el enfoque y con el paso SOLO MEDIDA. Lo que se decida después de medir es cosa del usuario: qué sitios entran y en qué versión.
  - **Sobre `obra.gd`:**
    - el gancho no hace nada sin la bandera: ninguna rama nueva que corra en el arranque normal en `box()`, `quad()` o `_commit()`;
    - no se renombra ningún miembro (`W`, `level`, `pieces`, `yard`, `_tools`, `_mats`, `_xf`, `_decks`, `body`, `ridge_hex`) ni se cambian firmas;
    - solo se guarda con el «libre» de Pretil y sin otro Godot abierto, avisando de la hora;
    - Pretil repasa el diff y pasa las pruebas de plaza, Petril, `real_paso`, Sancho, atajos y esqueleto;
    - `atajo.gd` y `esqueleto.gd` no se tocan sin avisar.
  - **Lo que el cotejo tiene que ver además**, porque decide qué sitios entran:
    1. **Las señales conectadas en `build()`.** Una escena guardada las pierde, y las lambdas no se guardan nunca. Se cuentan las conexiones de cada nodo. Los sitios que conectan en `build()` se quedan fuera hasta que separen un `_enlazar()` que se llame en los dos caminos.
    2. **Tweens, `AnimationPlayer` hechos a mano y `set_process(true)`**, que no se guardan. Se coteja `is_processing()`, y las variables de estado y las referencias a nodos de los sitios con `_process` (toldos, rejas, banderas, semáforos, molino).
    3. **Variables que no son datos sueltos:** `Callable`, diccionarios con nodos dentro, o referencias a nodos de fuera del sitio (del mundo, de otro sitio, de `MapData`). El cotejo falla si encuentra un objeto que no sabe volver a enlazar, en vez de guardarlo vacío.
    4. **Registros:**
       - las listas de `asientos.gd`, `pancarta.gd` y `atajo.gd`;
       - `MapData.decks`, que se compara con `is_same`: hay que volver a añadir las entradas, no cambiar la lista;
       - `sin_muebles`, `terrazas` y `lamp_spots`;
       - las variables fijas de `obra.gd` (`_fin`, `_fin_mats`) y de `texturas.gd`.
    5. **Las texturas hechas al construir** (rótulos pintados, el damero de Sancho, carteles). La clave sirve si al leer se llama al `_material(clave)` del propio sitio; si no, la imagen va dentro y el archivo engorda. Se mide el tamaño de cada sitio.
    6. **La clave lleva también:**
       - `casas_calles.gd`, que dice qué casas son `["obra"]`;
       - el relieve, porque casi todos leen `ground()`;
       - `texturas.gd` y sus archivos;
       - los `loc*.gd` si algún rótulo sale de `Loc`;
       - cualquier ajuste que cambie `build()`: la calidad, Lite y el Modo Golismeo (`obra.golismeo()`).
    7. **Lo que depende de la hora o del día al arrancar** (tienda abierta o cerrada, mercadillo, luces) se quedaría guardado con la hora en que se guardó. Esos sitios se quedan fuera o llevan un `_al_leer()`.
    8. **Tamaño:** cuánto suma en el paquete antes de decidir, por Google Play.
  - **La medida:** Paseo, cementerio y plaza, más un sitio con `_process` y señales (`real_paso`, que mueve persianas y toldo por horario) para ver el caso difícil desde el principio.
  - **Antes de medir, no después** (Pretil, 14 dic):
    - los materiales compartidos se vuelven a enlazar al leer; si no, se compararía una lectura con materiales duplicados contra una construcción con los compartidos;
    - los sitios con nodos con script dentro (interiores, puertas, aspas) quedan fuera de la primera tanda si el cotejo no sabe volver a enlazarlos.
  - **El interior de El Salvador** (`iglesia_dentro.gd`, Pretil, 14 dic, en (−970, 30)) se construye en cada arranque desde `_build_church()` y su tiempo no está medido:
    - cumple cuatro de las seis condiciones que le pedí: nadie lo lee al arrancar, 8 luces, ningún PNG nuevo y las texturas salen de `_material(clave)`;
    - no cumple dos: `build()` lee `world.church.spot(...)` y `MapData.height`, y registra los 77 asientos y los 3 `MapData.decks` dentro de `build()`;
    - Pretil los saca a una función que se llama después de `build()` cuando se vaya a meter en la caché o en Z1, y repite sus pruebas. Hasta entonces no se toca, porque está probado y falta que el usuario lo apruebe.
    - Pretil, a las 11:37: 26 superficies, 1 rótulo y 8 luces; ningún PNG ni ShaderMaterial nuevo. Lo de los asientos y los suelos registrados dentro de `build()` sigue igual.
  - **La misa** (`misa_escena.gd`, Eventos, 14 dic) no pesa en el arranque: se crea al entrar en la iglesia y se borra al salir.
    - La gente sentada son figuras quietas fundidas en un solo nodo con `Parts.merge_under`: unas 32 en Ultra.
    - En la foto del sermón en Ultra, con la iglesia entera a la vista, salen 298 llamadas de dibujo en PC (Eventos corrigió las 256 de antes): justo en el tope de ~300 por sitio.
    - En el móvil son menos figuras: 14 sentadas en vez de 25, más los vecinos con nombre y la vecina de al lado. Si el Realme se pasa, Eventos baja la gente sentada.
    - La prueba `misa` da 29 bien y ninguna fallida.
    - Montar a la gente al entrar tarda 125,7 ms en PC, con 32 figuras en Ultra. Pasa en un solo fotograma, con la pantalla ya en negro, así que solo alarga un poco el negro.
      - Con `--timing` se imprime «misa: everybody sat in X ms (N figures)».
      - En el Realme serán unos 0,4 s, si va unas tres veces más lento como los sitios. Se mide allí con la versión terminada.
      - Si se nota, Eventos lo reparte en varios fotogramas antes de quitar gente.
- **Lo medido (14 dic, el usuario: «Sí, mídelo»)** con `--sitios-medida` (`sitios_medida.gd` y cinco líneas en `world.gd`, sin `obra.gd`):
  - **Cómo:**
    - el primer arranque construye los cuatro sitios como siempre y los escribe en `user://medida_sitios`, en el formato de la caché de las casas;
    - el segundo los lee en frío, cada uno en su propio paso y antes de que exista, a un nodo sin script; los materiales los hace de nuevo una copia del script del sitio desde su clave;
    - lo compara con lo construido, lo suelta y construye el sitio como siempre.
  - **El resultado coincide** con lo construido en los cuatro: piezas, sólidos, nodos de cada clase, mallas con material, instancias y posición.
  - **Realme** (construir en el primer arranque, leer en el segundo):

    | Sitio | Construir | Leer | Veces |
    |---|---|---|---|
    | Plaza | 789 ms | 475 ms | 1,7 |
    | Paseo del Cristo | 1022 ms | 20 ms | 50 |
    | Cementerio | 576 ms | 173 ms | 3,3 |
    | `real_paso` | 48 ms | 6 ms | 8 |
    | **Los cuatro** | **2437 ms** | **675 ms** | **3,6** |

  - **PC:** 1904 ms contra 466 ms, 4,1 veces.
  - **Pasa la regla** de 3 veces o más en el Realme.
  - **Dónde se va el tiempo al leer:**
    - **la plaza:** 358 ms son sus 12 materiales de shader. `_shader()` de `plaza.gd` hace un `Shader` nuevo en cada llamada, y solo hay 6 códigos: anillos, agua, surtidor, cresta, losas y varios. Su construcción debería pagar lo mismo (no está medido aparte). Con un `Shader` compartido por código, la plaza ganaría al construir y al leer. Es de Pretil: se propone, no se toca;
    - **el cementerio:** sus 433 nodos (344 sólidos y 50 multimallas) cuestan 67 ms al hacerlos y 30 ms al meterlos en el mundo.
  - **Tamaño:** los cuatro ocupan 2,2 MB comprimidos (14,5 MB sin comprimir), muy por debajo de los ~200 MB que estimé. Para los 152 sitios, sin medir: unos 21 MB comprimidos si se escala por el tiempo de construcción y unos 84 MB si se escala por el número de sitios.
  - **No entra en la cifra:**
    - las variables con objetos: la plaza `_toys`, el Paseo `statue`, el cementerio `_glow_mi`, `_glow_mat` y `_white_mm`, `real_paso` `_abierto` y `_cerrado`;
    - lo que cada sitio apunta en otras listas: asientos, suelos, farolas, la Agenda;
    - los materiales sin clave: la plaza tiene 36 normales y 12 de shader. En la medida van por valor:
      - los que el sitio hace en el momento (los de shader de la plaza; 4 `StandardMaterial3D.new()` en el Paseo y 5 en el cementerio) pueden ir así de verdad;
      - los normales de la plaza no salen de `plaza.gd` (0 `.new()`). Vienen de piezas compartidas, como `Parts` o los modelos `.glb` de los columpios, y ahí la medida usó copias donde la construcción comparte uno. Una caché de verdad tendría que volver a enlazarlos a los compartidos. Cuestan unos 6 ms y no cambian el resultado;
    - el orden al leer los materiales de shader: sus parámetros se ponen antes que el `Shader`. Sin comprobar que se conservan; la huella no lo miraría.
  - **Señales y nodos con script:** ninguno en los cuatro. Tienen `_process` la plaza y `real_paso`.
  - **Límites de la medida:**
    - es una sola pareja de arranques en el Realme;
    - la diferencia entre sitios es grande, de 1,7 a 50 veces. Sin el Paseo, los otros tres van a 2,2 veces;
    - los casos difíciles no han salido: señales, nodos con script dentro, estado según la hora;
    - nadie ha jugado con un sitio leído: la copia se suelta en cuanto se mide;
    - no se han medido las llamadas de dibujo ni los MB de vídeo, que el primer paso prometía. Tampoco lo que se pague después del paso: el primer fotograma o la física.
  - **Arranque completo en el Realme:** 56,3 s en el primero y 57,9 s en el segundo, que lee y además construye.
  - **Lo que queda:** los archivos de la medida, 2,2 MB, siguen en la carpeta privada del juego en el Realme. El paquete no es depurable y no se pueden borrar desde el PC. Sin el interruptor no se leen nunca, y se van al desinstalar o borrar datos. En el PC ya están borrados.
  - **Estimación con esto:** con todos los sitios en la caché, los 23 s de los sitios bajarían a unos 8–11 s y el arranque, de 54 a ~40 s. Se mantiene la de antes: los cuatro van en línea con ella, pero quedan las listas y los sitios que no se puedan guardar.
- **La caché de verdad, empezando por el Paseo** (14 dic, el usuario: «Sí, con el Paseo»): `--sitios-cache`, en `sitios_cache.gd` y diez líneas de `world.gd`. No toca ni `obra.gd` ni `paseo.gd`.
  - **Qué guarda** en `user://sitios/_build_paseo.bin`, 0,7 MB:
    - el nodo del Paseo y el de sus sólidos, con todo lo que cuelga de ellos, y sus mallas;
    - sus materiales por clave: al leer los vuelve a hacer su propio `_material()`;
    - sus variables con datos, y la estatua por el sitio donde cuelga;
    - lo que añadió al final de las listas del mundo: 22 farolas, 14 papeleras y bolardos, 17 asientos; y sus 97 sólidos.
  - **Qué hace al leer:**
    - hace un Paseo de verdad, del mismo script, y lo mete en el mundo en el mismo orden que al construirlo;
    - vuelve a poner esas listas y tala otra vez los árboles del mapa que caen dentro con su propio `_clear_map_trees()`;
    - rellena la tabla de paredes del mapa (`MapData._wall_grid`) en el mismo momento, porque el Paseo es el primero que la pide.
  - **Cuándo no lo guarda:** si al construirse tocó algo más del mundo, de `MapData` o de los asientos, que se comprueba con tamaños y hashes antes y después, y entonces dice qué fue. Tampoco si tiene señales o nodos con script.
  - **Clave:** la de la caché de las casas, más el alcance del dibujo y, en el editor, la fecha de todos los scripts; en un paquete, los scripts compilados que lo hacen. Cualquier script guardado por otra sesión hace que se construya otra vez.
  - **PC:**
    - el paso del Paseo baja de 872 ms a 102 ms. La lectura cuesta unos 95 ms; 32 de ellos son la clave y el archivo;
    - la memoria y la memoria de vídeo quedan igual;
    - la huella de las mallas de todo el pueblo (`--mundo-huella-donde`) solo difiere de un arranque normal donde también difieren dos arranques normales;
    - las pruebas, con el Paseo leído: `paseo` 3/0, `sentarse` 11/0 y `aceras-suelos` 12/0;
    - las 8 fotos de `paseo` salen como las de un arranque normal, salvo las nubes y las flores, que se mueven.
  - **Realme** (14 dic, 13:37–13:43; APK de prueba `dist/Matritellus-prueba-cache.apk` instalado encima; `logs/movil_cache1.log` y `logs/movil_cache2.log`):
    - El paso del Paseo baja de 1548 ms a 149 ms. Construirlo y guardarlo cuesta 1068 ms; leerlo, 140 ms, de ellos 71 de la clave y el archivo y 10 de nodos y mallas.
    - Sale igual que lo guardado («the same as kept: yes»), con la misma memoria de vídeo en ese paso (756 MB), los mismos 7073 sólidos y las mismas casillas del suelo (98.058).
    - La carga entera no sirve para comparar: ese día el móvil iba muy justo, con los actores en 25,6–28,1 s (normalmente 10–14 s) y 2,4–2,6 GB en intercambio. Los pasos sumaron 63,8 y 67,8 s, frente a 48–49 s por la mañana.
    - La estimación sigue igual: los 23 s de los sitios bajarían a unos 8–11 s. El Paseo es el caso que más gana, porque casi todo su tiempo es código. En la medida de los cuatro sitios, la plaza solo bajó 1,7× y el cementerio 3,3×.
    - Después se volvió a instalar `dist/Matritellus.apk` 0.4.8.
  - **Decisión del usuario (14 dic): apagada en la 0.5.0, para la 0.5.1** («Si, apagado, la intentaremos tener en 0.5.1»).
    - En la 0.5.0 va en el paquete, pero no hace nada sin `--sitios-cache`.
    - Para la 0.5.1 se amplía sitio por sitio con Pretil.
    - Se enciende cuando ahorre al menos 5–8 s en el Realme y haya pasado allí una tanda completa de pruebas, incluido el primer arranque tras actualizar.
- **La vuelta de Camuñas en el Realme** (0.5.0, 15 dic; ImportarCoconia; `logs/realme_20261215_vuelta_camunas_arreglo.log` y `…_logcat.log`):
  - Con el arreglo de Sistemas ya no se congela. Antes eran 5,0 s de golpe, con 1726 mallas para el final.
  - Ahora se esperan 13,56 s bajo el mapa del viaje, desde «pipelines» hasta `_boot_done` (bucle de `game.gd` ~953). De ellos, 7611 ms son trabajo («going over the faces», 132.626 casillas), y unos 6 s se van en fotogramas.
  - El motivo: el 3D vuelve en `game.gd:940`, antes de `_settle_pipelines`, y en cada fotograma se dibuja el pueblo entero detrás del mapa, que tapa la pantalla. Son unos 33 ms por fotograma, además de los 40 ms de `VIAJE_BUILT_MS`, a lo largo de ~185 fotogramas.
  - **Para la 0.5.1** (decisión del usuario, que transmitió Sistemas el 15 dic: «Publícala así, el cambio para la 0.5.1»):
    - poner `get_viewport().disable_3d = true` justo antes de `while MapData.built_holding:` y `false` al salir, antes de `_booted = true`;
    - se espera bajar de 13,6 a unos 8 s;
    - `game.gd` es de Sistemas: avisarle antes y probarlo con el viaje en el PC y una vuelta en el Realme.
  - Los 7,6 s de trabajo siguen. Para acercarlos a 0 habría que guardar las casillas entre viajes o calcularlas durante la escena de llegada; eso va con la caché de sitios.
- **La misa en el Realme** (Eventos, 14–15 dic; `logs/movil/misa_realme_2320.log` y `…_0030.log`):
  - todo el mundo se sienta en 135–234 ms, en un fotograma y con la pantalla en negro;
  - los 5 coches salen uno por fotograma, a 4–28 ms cada uno;
  - la prueba `misa` da 43/0 tras corregir la cuenta del gentío en el móvil.
- **Después, si aún faltara:** con los sitios en la caché, retrasar los lejanos sí sale barato. Leer un sitio cuesta lo que pesan sus mallas y se puede repartir malla a malla bajo el menú, sin tirones.
- **Dónde va:**
  - los ganchos para guardar y leer, en `obra.gd`, que es de Pretil y lo decide Pretil;
  - los pasos, en `world.gd`;
  - la caché, en un `sitios_cache.gd` nuevo, mío.

**Orden de trabajo**
1. **Medir** (un solo APK de prueba con todas las marcas): T0, T1 sin geometría, por qué se rehacen las casas, los vecinos por respiro.
2. **Casas por cuadros**, lo cercano primero, y guardar las que hoy se rehacen. Toca `lotes.gd`, `casas.gd` y `world.gd`: se avisa antes a Sistemas.
3. **Sitios:** registro en `world.gd` (dónde está cada uno y su grupo). Los cercanos con todo; los lejanos, sus mallas después. Toca `obra.gd`, con Pretil.
4. **Vecinos:** lo que no depende del pueblo se queda en el viaje, y los lejanos se crean después, según lo medido en el paso 1.
5. **El resto detrás:**
   - una cola de lo cercano a lo lejano, con un tope de milisegundos por fotograma, bajo el título y el menú y durante el juego;
   - los saltos de sitio (cuartel, rescate, autobús) esperan a su destino con un tablero corto.

**La prueba que lo da por bueno**, decidida antes de escribir nada de Z1:
- un interruptor `--todo-de-golpe` que carga como hoy;
- con la cola acabada, la huella del pueblo (mallas y dónde están) y el estado de `MapData` tienen que salir iguales que con todo de golpe: contornos, marcas, objetos, máquinas de bolas, azafrán y casas de los vecinos.
- El autotest corre con los dos.

**Dónde se parte:** cada paso va en su propio commit, para poder echarlo atrás solo.

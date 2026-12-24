# Matritellus

Juego de mundo abierto hecho en **Godot 4.7.2** sobre Madridejos (Toledo). Las calles y casas salen de datos reales (OSM, Catastro, IGN) y de fotos. Los textos van en manchego, con su traducción al inglés en `godot/scripts/loc.gd`.

Repositorio: https://github.com/LomoXSoft/Matritellus

## Pruébalo antes en Google Play

Matritellus va a salir en Google Play y necesita gente que lo pruebe 14 días seguidos (Google lo exige antes de publicarlo).

1. Únete al grupo con la cuenta de Google de tu móvil: https://groups.google.com/g/matritellus-testers
2. Abre https://play.google.com/apps/testing/com.lomoxgames.matritellus con esa misma cuenta y pulsa «Convertirse en tester»; luego instálalo desde https://play.google.com/store/apps/details?id=com.lomoxgames.matritellus
3. No lo desinstales en 14 días. Tu partida de la versión de GitHub se conserva: Play la actualiza encima.

Durante la prueba, actualiza desde Play, no con el APK de GitHub.

### Try it early on Google Play

Matritellus is coming to Google Play and needs testers for 14 days in a row (Google requires it before release).

1. Join the group with your phone's Google account: https://groups.google.com/g/matritellus-testers
2. Open https://play.google.com/apps/testing/com.lomoxgames.matritellus with that same account and tap «Become a tester»; then install it from https://play.google.com/store/apps/details?id=com.lomoxgames.matritellus
3. Keep it installed for 14 days. Your save from the GitHub version is kept: Play updates over it.

During the test, update from Play, not with the GitHub APK.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `godot/` | El proyecto de Godot: `scripts/` (todo el código), `assets/`, `data/map.json` (el pueblo horneado), `radio/` (emisoras) |
| `tools/` | Scripts de Python que construyen el pueblo, las texturas, los sonidos, los iconos y los instaladores |
| `guion/` | Diseño y guion: misiones, Puntos Cívicos, Kebab Luis, palabros, árbol de relaciones (`relaciones.html` / `.json`) |
| `referencias/` | Fotos de los sitios construidos a mano (los vídeos de recorrido no se suben: pasan de 100 MB) |
| `dist/` | Lo que se construye (instaladores). **No se sube al repo**: va como descarga de cada versión |

## Jugar y probar

- Jugar desde el proyecto: `play.bat`. Usa Godot en `C:\Users\luis_\Fable\tools\godot\`.
- **Forma de lanzar las pruebas:** `python tools/run_tests.py [modo …] [--window] [--repeat N] [--timeout S]`. Es una sola llamada que espera al final, guarda el registro completo en `logs/` y saca un resumen corto. Si hay un error de sintaxis, corta enseguida. Estado y normas de trabajo en `PROJECT_STATE.md`.
- **Cuántas pruebas pasar (Luis, 24/12/2026: «Siento que entre todas las sesiones hay muchísimas pruebas y algunas redundantes»):**
  1. Mientras se trabaja, solo la prueba de lo que se ha tocado. Si hacen falta varias, en una sola carga del pueblo: `python tools/run_tests.py lote=frentesn4,explanadasn4`. Los nombres que admite están en `LOTE_TEXTOS` y `LOTE_SITIOS` (`selftest.gd`); un sitio nuevo con su `prueba_*.gd` se añade a `LOTE_SITIOS`. Dos modos sueltos en la misma llamada no valen: solo se pasa uno.
  2. Al instalar en el juego, una única pasada conjunta. Si otra sesión ya ha probado los mismos archivos y no han cambiado, vale su resultado.
  3. Textos e idiomas, juntos y una vez, al terminar la tanda: `python tools/run_tests.py textos`.
  4. Fotos: una tanda de antes y otra de después. Más, solo si hay algo que corregir.
  5. Antes de publicar, la prueba completa, una vez. Ahí se rehace también lo que depende de todos los sitios, como `data/aceras_suelos.json`; lo hace Sistemas.
- Prueba completa: tarda unos 10 minutos; lánzala en segundo plano.

  ```bash
  C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --fixed-fps 60 -- --selftest
  ```

  Debe terminar en `SELFTEST OK (0 failed)`.
- Pruebas parciales: en lugar de la completa se pasa uno de estos modos.
  - Sistemas: `--selftest --derrape` (incluye claxon), `--emisoras` (radio y registro de tirones), `--grua`, `--kebab`, `--comida`, `--sabotaje`, `--motin`, `--civicos`, `--creator`, `--menu`.
  - Recreativos: `--selftest --recress` (la misión entera), `--llamadas`, `--marcas`, `--tokken` (el minijuego; con `--balance`, todos contra todos).
  - Otros: mira `godot/scripts/selftest.gd` (`has("--...")`).
  - Fotos: añade `--shots`, sin `--headless` y con `--window`. Se guardan en `godot/shots/`.
- **Edificios a mano (`obra.gd`) y regla anti-Z-fighting:**
  - Marcos y cercos (`door_frame()`, `stone_frame()`): sacar o embutir `>= 1,5-2 cm` en la jamba/dintel sin que las esquinas se solapen.
  - Carteles y placas sobre caja de fondo (`sign_board()`): levantar el plano de textura `>= 1,2-1,5 cm` sobre la caja (`>= 0.012 m`).
  - Suelos y capas apiladas (`_lay`, `flat`): separar pasos en altura `>= 1,2-1,5 cm` y cortar con la misma rejilla del terreno (`MapData.rg`).
  - Medianeras y bloques pegados: meter las medianeras de Catastro `2,5 cm` hacia dentro (`ring_walls(..., 0.025)`) y embutir anexos `4-6 cm` (u omitir caras ocultas); ojo con materiales `CULL_DISABLED` (chapas y tejas), cuya cara trasera también dibuja.
  - Comprobación obligatoria tras añadir o editar un edificio: `python tools/run_tests.py zfight solo=<edificio> max=1.0 --timeout 180`.
  - Guía completa de la campaña (tandas 1–3, cifras, residuos `.glb` conocidos y checklist de repaso para Pretil y Texturas): [guion/zfighting_repaso.md](guion/zfighting_repaso.md).
- Si añades archivos nuevos (imágenes, OGG…), impórtalos antes de probar:

  ```bash
  C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --import
  ```

## Instaladores (siempre los tres)

| Plataforma | Comando | Sale en |
|---|---|---|
| Windows | `python tools/make_installer.py` | `dist/Matritellus-Instalador.exe` |
| Android | `python tools/make_apk.py X.Y.Z` | `dist/Matritellus.apk`, firmado y con su versión |
| Linux / Steam Machine | `python tools/make_linux.py` | `dist/Matritellus-Linux.tar.gz` |

Para incluir las casas y los 41 emplazamientos comunes de Madridejos en el paquete de escritorio, añade `--casas-pc` al comando de Windows o Linux. La descarga aumenta y el equipo del jugador se ahorra construir esa geometría durante la preparación o al abrir una actualización sin preparar. El juego sigue generando los datos locales que falten. En Windows, `--keep --casas-pc` comprueba que el paquete ya incluya ambos conjuntos. Si procede de una exportación anterior, vuelve a generarlo sin `--keep`.

- **Versión de Android:** `make_apk.py X.Y.Z` (desde la 0.0.4) escribe la versión en `godot/project.godot` (`application/config/version`) y en el preset de Android: el nombre que ve el móvil (`0.0.4`) y el número que le dice qué versión es más nueva (X·10000 + Y·100 + Z: la 0.0.4 es el 4). Sin número, usa el que ya hay en `project.godot`. El número solo puede subir: si baja, el móvil no deja instalar encima.
- **Firma de Android:** la clave está **fuera del repo**, en `C:/Users/luis_/Fable/tools/android`. Su contraseña nunca se escribe en ningún archivo del proyecto.
- **Linux:** el paquete lleva `instalar.sh`, `desinstalar.sh` y un `LEEME.txt`. Para jugar en la Steam Machine: descomprimir, ejecutar `instalar.sh` y en Steam: Añadir un juego que no es de Steam. `instalar.sh` (y el instalador de Windows) abren el juego una vez con `-- --preparar` para dejar escritas las cachés del pueblo y los sombreadores: el primer arranque ya no tarda más que los demás. Al publicar, probar `Matritellus.exe -- --preparar` con el juego exportado (debe cerrarse solo con código 0).

## Cómo se publica una versión

1. **Prueba completa en verde.** Si hay otras sesiones trabajando en la carpeta, avísalas antes: no se lanzan dos pruebas completas a la vez.
   - **Y la caché de las casas:** `python tools/cache_casas_check.py` (unos 4 minutos). El juego real lee de disco las mallas de las casas (`user://casas.cache`, `godot/scripts/lotes.gd`) y la prueba completa no: construye el pueblo de verdad. Esta comprobación arranca tres veces (sin caché, escribiéndola y leyéndola) y exige que el pueblo quede idéntico.
   - **Y los suelos sobre las aceras:** `python tools/run_tests.py aceras-suelos --timeout 900` (algo más de un minuto). El juego baja la figura de la gente hasta la acera del mapa, que se dibuja 6 cm bajo el nivel al que se pisa, salvo donde un sitio hecho a mano tiende su propio suelo encima (`godot/data/aceras_suelos.json`). Si dice que el archivo no está al día, se regenera con `python tools/run_tests.py aceras-suelos escribe --timeout 900` y se vuelve a pasar. Lo mismo tras tocar un suelo a ras de calle en un sitio hecho a mano. **Desde el 24/12/2026 se hace una sola vez, antes de publicar, con todos los sitios dentro (Sistemas).**
2. **Los tres instaladores**, construidos desde ese mismo estado. El de Android, con el número de la versión: `python tools/make_apk.py X.Y.Z`. **Primero el de Android**: es el que escribe la versión en `project.godot`, y los otros dos la llevan dentro (el aviso de versión nueva y la caché de las casas la leen).
3. **Commit y etiqueta.** La versión se numera `X.Y.Z` y la etiqueta es `vX.Y.Z`.

   ```bash
   git add -A
   ```

   ```bash
   git commit -m "Matritellus X.Y.Z"
   ```

   ```bash
   git tag -a vX.Y.Z -m "Matritellus X.Y.Z"
   ```

   ```bash
   git push origin main --tags
   ```

4. **Versión en GitHub con los tres instaladores como descargas.**
   - Se copian a `dist/vX.Y.Z/` con nombres versionados: `Matritellus-X.Y.Z-Windows.exe`, `-Android.apk`, `-Linux.tar.gz`.
   - Después:

     ```bash
     gh release create vX.Y.Z --repo LomoXSoft/Matritellus --title "Matritellus X.Y.Z" --notes "..." Matritellus-X.Y.Z-Windows.exe Matritellus-X.Y.Z-Android.apk Matritellus-X.Y.Z-Linux.tar.gz
     ```

   - Las novedades, en castellano.
   - **Con ellos, `SHA256SUMS.txt`** (ese nombre exacto; una línea por instalador: la suma, dos espacios y el nombre del archivo). Desde la 0.2.5 el juego descarga el instalador de la versión nueva y lo comprueba contra ese archivo antes de instalarlo (`godot/scripts/actualiza.gd`): sin él, o con otro nombre, la actualización desde el juego no puede verificar la descarga.

Reglas:

- **Cuenta:** `gh` tiene la sesión iniciada como **LomoXSoft**. Los commits llevan el correo privado de GitHub de esa cuenta (`git config user.email`), nunca un correo personal.
- **Rama:** se trabaja en `main`. Ninguna sesión hace commit, push ni cambio de rama sin que el usuario lo pida.
- **Archivos grandes:** nada de más de 100 MB en la historia (GitHub lo rechaza). Los instaladores van siempre como descargas de la versión.
- **Tamaño:** la 0.0.1 ocupa unos 375 MB comprimidos.

Versiones:

| Versión | Fecha | Notas |
|---|---|---|
| 0.0.1 | 13/11/2026 | Primera con control de versiones. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.1 |
| 0.0.2 | 13/11/2026 | Grafitis de las seis peñas, dos peñas nuevas, coches que no vuelcan, límite del mapa con persecución, sombreadores precompilados, Galaxy Recress, centralita y marcadores, casas nuevas de la Alameda y Matías Pérez. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.2 |
| 0.0.3 | 14/11/2026 | Tokken 9 (el minijuego de lucha de las máquinas), sala y fachada de los Recress con máquinas de Sketchfab y horario, misión cumplida solo con el sello, seis canciones y logos nuevos en la radio, habla de los mayores, la grúa ya no sale encima de un coche. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.3 |
| 0.0.4 | 14/11/2026 | La pausa para el mundo (coches y sonido), límite del mapa a 1950 m (la Cooperativa de la primera misión quedaba fuera), conductor visible en el Julietta, caja de choque del Z15 a su forma, derrapes que ya no suenan conduciendo normal, pedales en Android, joystick que camina poco a poco, el bate de Henry, título con calma, ajustes en Gráficos/Sonido/Gameplay con resolución dinámica, FSR, LOD y occlusion culling, sexta emisora (Koka y Ná FM) y diez canciones más; el APK lleva su número de versión. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.4 |
| 0.0.5 | 14/11/2026 | Convento de San Francisco («Iglesia del Petril»), toro de Osborne en la A-4, el sol sale por el este (salía por el oeste), sombras de día sin tono azul en el blanco, sabotaje sin falsos «te ha visto» al recular la furgoneta. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.5 |
| 0.0.6 | 15/11/2026 | La Chiki y las pintadas como misión, Plaza del Ayuntamiento, Molino del Tío Gerardo y Antigua Plaza de Toros hechos a mano, calles Real y del Salvador peatonales y empedradas, casas de Colón y del Salvador, mapa grande con joysticks, ajustes en tres páginas con opciones gráficas nuevas y modo desarrollador, título, bate, salto, madrugada, sentido único en calles estrechas, pausa completa. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.6 |
| 0.0.7 | 15/11/2026 | Puente del Arroyuelo Medio rehecho a mano, con obra de demolición hasta salvarlo; escuela infantil José de Calasanz en la calle del Palo; casas nuevas de la Palma, Cervantes y Ramón y Cajal; La Cocina de Henry en su casa real. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.7 |
| 0.0.8 | 15/11/2026 | Farmacia de la calle Real, ermita de la Caridad con su parque y la guardería, convento de Santa Ana con el fraile de bronce y la calle de las Monjas empedrada, supermercado Mercamona con el aparcamiento hundido, pizzería Todopizza; retoque de la escuela Calasanz; casas de la Oliva, Juan Carlos I, la Plaza, San José, Santo Domingo (final adoquinado), Santa Ana entera, Arroyuelo Bajo con aceras altas y el primer tramo de Valencia. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.8 |
| 0.0.9 | 16/11/2026 | Ajedrez humano (misión del alcalde y minijuego), la máquina de bolas con la Colección en la Agenda, sentido único real de las calles, Dolores Fuertes D'Varriga, el Tele Dürum, los chinos del Arroyuelo, el viejo colegio, el cuartel de los Tricornios con su coche en la puerta, la Universidad Comunal y la Papelería Rocas; calles enteras de Valencia, Regidor, Roma, Portugal, Argentina, San Isidro y los Arcos, más la Rosa de Santa María, la Amargura y la Travesía del Santo; «tiés» y «ande». https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.9 |
| 0.0.10 | 16/11/2026 | Android vuelve a arrancar (las casas ocupaban 3,7 GB al cargar); flecha verde para entrar en el V.I.P., los recreativos y la Papelería Rocas (salir con la acción); cámara fija en interiores, también en el Kebab Luis; verde = objetivo; Rocas por dentro, Plazuela del Toledano, Kebab Deluxe, tapia del colegio; calles del Santo, San Rafael, Plaza del Toledano, Santa Clara, Nalda y primer tramo del Arroyuelo Alto. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.10 |
| 0.0.11 | 16/11/2026 | Mucho más fluido (las alturas de los suelos, con rejilla: de 65 a 84 fps en la Plaza en Alto a 2K); Alto, sombras a 100 m y Muy alto, a 140 m; el creador nuevo y tu casa (cama, armario, pañuelo de la peña), pelo, ropa y calzado nuevos; el Padrón Municipal con tu nombre; el pueblo habla de tus misiones; niños jugando y Niño Negro Gordo de Pueblo; el salto que sube a aceras; rotonda de los Tricornios, IES Valdeacero, MasAhorro, Noche, Banco Cantabria y Copistería Sancho Panza; calles de Extremadura, Clavel, Santa María, Toledo, San Francisco, Teniente Infante, Castilla-La Mancha, Cervantes y más. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.11 |
| 0.0.12 | 16/11/2026 | Android vuelve a arrancar (la 0.0.11 se cerraba en la pantalla de carga: el pueblo se dibujaba mientras se construía; ahora no se dibuja hasta acabar, y la carga es algo más rápida en el PC); calles de Jesús y María y del Romero. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.12 |
| 0.0.13 | 17/11/2026 | Cartas desde Correa (Diurno y Nocturno Correa, una al día, y te llaman al día siguiente); las respuestas de las charlas en una burbuja; el recinto ferial con su parque, el Auditorio y los aseos; el Merkocarry; Correa con su interior; peinados nuevos; muchas calles nuevas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.13 |
| 0.0.14 | 17/11/2026 | La carga, de 45 a 32 s, con un tres en raya contra el alcalde; tras cada actualización se preparan los gráficos en la carga; tráfico y noches más ligeros; subirse de un salto a coches y muretes; la Pizzería Toti, la Casa Grande y muchas calles nuevas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.14 |
| 0.0.15 | 17/11/2026 | Escribir con mando, en el móvil y bajo Steam: ya se puede pasar del Padrón (el teclado del móvil, el de Steam, o el del juego, que ahora cabe y marca la tecla en amarillo); la A del mando pulsa; el tres en raya se juega con mando. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.15 |
| 0.0.16 | 17/11/2026 | Mucho más fluido al girar la cámara (las casas fundidas por zonas: la peor dirección de 10 a 53 fps); Feliciano y su jamón de los jueves; armas nuevas y el swing del bate en la riña; teclado QWERTY; la ermita de San Sebastián y su parque; el Buen Suceso y la Travesía de las Cruces. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.16 |
| 0.0.17 | 17/11/2026 | Coches que ya no salen volando tras la pausa, el stick del mando por pasos, niños con horario, colores en los diálogos, rondas de los vecinos con nombre, la ruta del colesterol, el ajedrez con vista de cine, Brillo, la ermita de San Cristóbal y calles nuevas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.17 |
| 0.0.18 | 20/11/2026 | El boxeo de Fonsi rehecho, la riña del jamón con golpe cargado, las recreativas RALLY 9 y Hit The VIP del Galaxy Recress, tres cámaras en el coche y cámara lenta en los saltos, el taller que repinta y quita la búsqueda, la mochila, elegir misión en el mapa, Tomasa Malvora y el interior de los chinos, y el arreglo de «Bajar». https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.18 |
| 0.0.19 | 21/11/2026 | Misiones de fondo: la herencia de la Eufrasia (10.000 € a Hacienda, a plazos en el cajero) y las obras de la casa con Edmundo Monedero, con la casa en seis estados por fuera y por dentro; trabajos (repartos, taxi y jornal con El de las faenas; pedidos de Henry menos los jueves); el interior del Banco Cantabria, el silo del Tío Anaranjao, el parque del Paseo del Cristo; cámaras de las giras sin meterse en las casas; tres pitillos al día y 24 h entre sueño y sueño; más calles con sus casas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.19 |
| 0.0.20 | 21/11/2026 | Coger objetos con el botón de acción (ya no se cogen solos ni aparecen encima de ti); el azafrán que gira con halo, y más escondido en sitios especiales; el bate desde que lo recoges; los pedidos de Henry y de Javi esperan en el mostrador; Javi y sus pollos asaos los martes y domingos; Marciano y sus batallitas de los 80; la persecución del sabotaje sin caída de FPS; en la riña se ve a través de los vecinos; la almazara González de la Ruz, Pollos Asados Javi, la Cafetería Rize y su callejón, la Travesía del Clavel peatonal y elevada; más calles con sus casas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.20 |
| 0.0.21 | 22/11/2026 | El cruce de los semáforos: las cinco esquinas hechas a mano (Seguros Sopiss, la Clínica Dental, Santa Ana 2, la casa del mirador y la beige del Salvador) y semáforos que funcionan: los coches paran en rojo y hacen cola, de madrugada ámbar intermitente con STOP en la avenida y en los Arcos, y si los tiras parpadean en ámbar hasta el día siguiente; el último tramo de Santa Ana, de sentido único hacia el cruce; dentro de Sopiss, la vendedora rubia con americana y un cliente distinto cada vez, que se oyen a través del cristal, y de noche la señora de la limpieza tarareando; lo que tiras (mobiliario, árboles, semáforos) vuelve a su sitio al día siguiente; más calles con sus casas (Tembleque, Delicias, Reina Sofía, Parra, Descanso, Pastora). https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.21 |
| 0.0.22 | 23/11/2026 | Gran repaso completo del Creador de personajes y vecinos: parpadeo orgánico no periódico en todos los personajes (en juego, cinemáticas y creador); botón «Aleatorio» independiente en Lustre y en Pintas (`R` / `Y` / táctil); peinados refinados (−71,5 % triángulos, sin huecos ni viseras) con «Cortito» y «Cuatro pelos»; barbas y cejas curvadas a la cabeza con «Enfadás», «Preocupás» y «De abuelo»; ropa 3D refinada (−61,5 % triángulos, 0 % clipping) más «Traje con corbata», «Vestido», «Camisa hawaiana» y «Bata»; sombreros esculpidos desde cero (pañoleta manchega reservada a ancianas en NPCs) más «Sombrero de cocinero»; los 14 calzados esculpidos desde cero (hilo delantero en chanclas, tacones con arco real) más «Zapatos de misa» y «Zuecos»; complementos pulidos y rehechos desde cero (corbata, pajarita, delantal, bufanda, Wayfarer, aviador, aros bien orientados y ajuste automático sobre ropa gruesa) más 11 nuevos (rectangulares, ojo de gato, corazón, monóculo, parche de pirata, flores, botones negros, cruz colgante, cámara de fotos, collar de flores y gargantilla); 6 estilos nuevos de ojos, 2 colores (grises y violetas) y pestañas «Con rabillo» sin chocar con las cejas; complexiones ajustadas con ropa, manos y pies proporcionales; y reparto coherente por edad y género en los vecinos. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.22 |
| 0.0.23 | 23/11/2026 | Koke el Kokas y su taxi contrarreloj en la Z15 amarilla, con Koka y Ná o Traktor en la radio; el «efecto jabón» al rozar paredes con el coche; las tiendas de ropa, complementos y zapatos, que abre el Vizum de la Josefa, con su icono en el mapa: el MaxiPrecio con Maxi y su probador, la Tetoqa y la Pisacastaña con Manuela Moreno y su banco de zapatos, todo a 20 €; el azafrán se coge al pisarlo y se vende a 50 € la flor a cuatro vendedores, y el de la calle cambia de sitio cada día; la charla del curro de la Tía Paca; cámara al hombro al hablar con los del pueblo; más calles con sus casas (Constitución, Ugena, Nueva, la Flor y los huecos del centro) y las fachadas en línea. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.23 |
| 0.1.0 | 23/11/2026 | La primera con un bucle jugable completo (la 0.2.0 será con las calles del pueblo modeladas casi al 100 %). Filtros de pantalla en Gráficos: Consola de los 90, Tele vieja y Las dos, sin temblor de vértices; mientras juegas filtran también los dibujos del HUD, pero no sus textos. La «Cruz Verde» y el parque de la plaza de Jesús Requejo, con la caseta del transformador y un azafrán escondido al pie del taray; las calles de las Terradas y de Sancho Panza. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.1.0 |
| 0.1.1 | 24/11/2026 | Modo Historia y Modo Chavisca, sierras en el horizonte con el castillo y molinos de Consuegra, carteles de la entrada norte, Óptica Corsa y Fátima Corsa, menú con letra de rotulista y Quijote y Sancho, Gráficos en dos páginas y calles nuevas. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.1.1 |
| 0.1.2 | 24/11/2026 | Rotonda de la entrada norte con su azafrán en la tinaja, ~1500 árboles sueltos y matas en la tierra vacía, y calles del Cristo del Humilladero, Silos de la Magdalena y Valdespino. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.1.2 |
| 0.1.3 | 25/11/2026 | Nuevo vehículo **Renol 4L** (exterior en Blender e interior 1.ª persona con palanca «paraguas», retrovisor cromado de pie y figuritas Chibi de las 5 cofradías de Semana Santa de Madridejos); salpicaderos e interiores propios con retrovisores funcionales en 1.ª persona para **todos los vehículos** (Z15 con rosario y 4 ITV, Súper Hebro 555 con sombrerete, Omega Julietta con GPS real y turbo, Seta Panda con cabezones/casetes/lazo/ITV, Edison Model Y con pantalla de 15" y GPS real, y tractor Yondir con oso, dos retrovisores de cabina, estampita de San Isidro y lazo); 5 perros callejeros de 3 razas (galgo, mastín y chucho) acariciables y «Galletas para Perros» en los veterinarios; árboles en alcorques a lo largo de la Carretera Antigua de Madrid a Cádiz; y ocultado automático del HUD tras 5 s parado en un vehículo con tarjeta de controles en PC y mando (solo oculta HUD en Android). https://github.com/LomoXSoft/Matritellus/releases/tag/v0.1.3 |
| 0.2.0 | 26/11/2026 | Aviso de versión nueva al abrir el juego (Actualizar / Jugar versión actual); el cementerio y las afueras con cambio de zona (A-4, planta agrosolar, taller «Recoveco»); la Sala Cavernas KAE con su noche, su azotea y «La Kueva» (Ángelus Apátrida y sus parroquianos, dos azafranes); la plaza de toros arreglada y visitable; Foski y El Pochi por la calle del Florido; La Pili, los carros de la compra, la llamada de la tía Paca si andas ocioso, toquillas y mandiles; Modo Golismeo; charlas con los dos a la vista y etiqueta de nombre; fachadas dobles corregidas; y calles nuevas (Vázquez de Mella, la Plata, los Remedios, San Cristóbal, Juan XXIII…). https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.0 |
| 0.2.1 | 26/11/2026 | La carga, a la mitad (de 53 a unos 26 s en la prueba): las casas se guardan en disco tras la primera carga (`user://casas.cache`; en móvil aún no), cajas y árboles más rápidos de levantar, y el kit de los sitios a mano algo más ligero. El pueblo es el mismo, malla a malla. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.1 |
| 0.2.2 | 26/11/2026 | Nueva emisora **Radio Patio** (`radio7`, 6 programas con Wences y La Justi); radio arreglada en Android (índice `assets.sparsepck`, `radio/index.json` y carga por búfer, con las 7 emisoras); 10 nuevos peinados cortos/masculinos (`36..45`) y canas «En las sienes» en el creador y vecinos; retrovisores, pegatinas ITV e interiores cerrados visibles solo en 1.ª persona; las 4 ruedas del tractor Yondir recompuestas y centradas al 100 %; y corrección de malla en las baldas del MasAhorro. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.2 |
| 0.2.3 | 26/11/2026 | Arreglado el cierre en Android al abrir el juego por segunda vez tras la pantalla de carga (ahora se aplican los ajustes gráficos del dispositivo y el encuadre inicial de la cámara antes de activar el 3D y preparar pipelines, incluso cuando se salta el precalentado de sombreadores); y liberación de la caché temporal del suelo (`world._sheets`) al terminar de cargarlo para ahorrar RAM durante el arranque y la partida. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.3 |
| 0.2.4 | 26/11/2026 | Nueva misión **Carreras Callejeras** con **Xandro** en Talleres Xandro (atuendo cholo, desbloqueo tras el primer turno de Koke y llamada a las 4 h in-game; parrilla nocturna de 8 Setas Panda de colores distintos con salto automático a las 22:30, entrada de 100 €, premios 500/200/100 €, comisión del 10 % por coche prestado, reintento gratis hasta hacer podio y minijuego diario rotando **Circuito de las Rondas**, **Las Avenidas** y **Sprint al Ferial**, con interfaz en pizarra de tiza y tipografía rotulista); y marcadores de luz holográficos con haces en rotación y difuminado progresivo al cielo tanto en las carreras como en las misiones. https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.4 |
| 0.2.5 | 27/11/2026 | Comprobación de nueva versión **antes** de cargar el pueblo (aviso y descarga directa en pantalla inicial para no esperar a la carga antes de reiniciar, con instalación desatendida en Windows y actualización limpia en Linux/Android); nueva frase de **Ángelus Apátrida** sobre *Metro 20XX*; ampliación de diálogos callejeros y murmullos del pueblo diferenciados por edad y sexo con control anti-repetición; y revisión completa de los diálogos en **inglés** con voces británicas por capas (mayores rurales/norteños, calle/noche en argot británico, vecinos provinciales y niños, manteniendo intactos los menús, el alcalde y los guiños manchegos; guía en `guion/english_style.md`). https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.5 |
| 0.2.6 | 27/11/2026 | Mejoras táctiles y de interfaz (flechas indicadoras de desplazamiento, cruceta virtual y toque directo en el creador de personajes, ajuste de margen en burbujas de diálogo con etiqueta de nombre y bloqueo de acelerador al arrastrar hacia arriba en Android con desbloqueo por toque/freno/golpe); y campaña anti-Z-fighting en 50 edificios e interiores de `obra.gd` (tandas 1–3, de 2826.97 a 110.17 m² exactos, -96,1 %), nuevos helpers constructivos, auditor `--zfight` con cálculo exacto en pendientes y guía de repaso para Pretil y Texturas (`guion/zfighting_repaso.md`). https://github.com/LomoXSoft/Matritellus/releases/tag/v0.2.6 |
| 0.2.7 | 27/11/2026 | Los pies en el suelo: ya no se levita 6 cm sobre las aceras (la figura baja hasta la acera del mapa, salvo donde hay otro suelo encima) ni se hunde uno en los suelos bajos de los sitios hechos a mano (patios, paseos, plazoletas: unos 18.000 m², `godot/data/aceras_suelos.json`, generado); la acera y la plazoleta del cementerio se pisan por encima; repaso de solapes en las casas de calle; arreglos en el cuartel, la Plazuela del Toledano y la Casa Grande. |
| 0.2.8 | 28/11/2026 | El Colegio Público (con niños en el recreo y huesos del cementerio viejo), el Vivero de Empresas con interior, el Taller Lápiz y Dulces San Paquito, la Burger Pizzería Miguel Ángel; las calles Sueños, Ilusión y Santa Margarita y la vía de servicio de la Avenida de la Constitución; frases nuevas y «toavía»/«entoavía» por edad; arreglos: la flecha lleva a la puerta del local cuando el encargo es para alguien de dentro, y el alcalde y su mujer vuelven a verse en la escena de la noche de los Recress. |
| 0.2.9 | 28/11/2026 | El Polideportivo Municipal con interior, su aparcamiento de dos pasillos y la Calle Mariano Haro; la Calle de la Paz entera; «Informar de un fallo» (F12 o desde la pausa: informe y captura en Documentos/Matritellus/Informes); el objetivo dice en qué local está la persona y el mapa dibuja su puerta; la gente de una escena ya no desaparece ni va a saltos; El Pochi pasea por el Calasanz en horario de colegio; «Guasap»; en Android, menos memoria (texturas 3D comprimidas, mallas empaquetadas y las piezas pequeñas de las casas solo cerca de la cámara). |
| 0.2.10 | 28/11/2026 | Las apuestas de fútbol de El Cuartos con el campo nuevo y su partido; El Ecoletas y sus mascarillas, y las mierdas de perro; la primera carrera de Xandro y el primer taxi del Kokas son historia; escenas cortas (normas de Xandro, podio, detenido); la estación de autobuses con su parque, su interior y la de la taquilla; el campo nuevo de fútbol; en el móvil se elige misión en el mapa grande (tocando el nombre o la cara, o Seleccionar), y el mapa ya no se arrastra al hacer zoom o moverlo; el kebab con medidor de enfado; la tarjeta de mandos y la cámara de reposo también a pie; los modelos CC BY en los créditos; calles nuevas (San Blas, San Juan de Dios). |
| 0.2.11 | 29/11/2026 | Rodolfo, el cocker de la clínica (saludo y galleta, una vez al día); siete máquinas de bolas más con los colores de su sitio y 41 figuras (solo únicos con nombre, Rodolfo incluido); el ajedrez fácil más flojo y el tres en raya del alcalde más duro, con más ratos para jugarlo en la carga; las aceras altas del Arroyuelo Medio y de la fila de la clínica; la casa del Camino de Toledo 20 hecha a mano; calles nuevas (Magallanes, Camino de Toledo, San Agustín norte). |
| 0.2.12 | 30/11/2026 | La Calle Real peatonal hecha a mano (la esquina de Ahorros Rurales con el quiosco de la DOCE, la entrada por Teniente Infante, la cervecería «La Antigua Joya» y el hueco de la verja con su máquina de bolas); Vasile «El Rumano» y Rufiano El Cupones; tenis en el campo nuevo; los vecinos con nombre pasean y tiendas y bares tienen horario (sin encargos fuera de él, terrazas vacías con el bar cerrado); el mapa grande con vistas Misiones y Vecinos; ninguna casa colgando en las cuestas; avisos y botones en blanco papel y la hoja del calendario en añil; medio segundo de gracia en la busca al atropellar cosas; la Z15 de serie 5 km/h más rápida; calles nuevas (San Agustín sur, Travesía y Calle del Suspiro, Silos del Toledillo, Úrsula Mayorga). |
| 0.5.2 | 16/12/2026 | [Hotfix de errores](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.5.2). Vuelven Aceptar y Volver a los menús táctiles, se añade una cruceta y se ajustan los fondos panorámicos. Incluye los cambios de carga y simulación y las nuevas interfaces desde la 0.5.0. |
| 0.5.3 | 17/12/2026 | [Los trapos sucios de la Eufrasia](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.5.3). Nueva misión y encargo, muebles para decorar la casa, tiendas de moda y juegos en el centro de día. Cambios en la interfaz, la carga y los controles táctiles. |
| 0.5.4 | 17/12/2026 | [Aquí se viene a descansar](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.5.4). Piscina de verano y visita a la climatizada, la historia de la Josefa, petanca, cartas y secretos de Wenceslao. Renovados el boxeo, los perchos y el visor del dron. En Android se protege el progreso al pausar y cambiar de aplicación. |
| 0.5.5 | 18/12/2026 | [Teclado del padrón](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.5.5). En Android vuelve a abrirse al tocar «Nombre» y conserva lo que llevabas escrito. El botón «ABC» permite escribir y firmar con el teclado del juego. |
| 0.5.6 | 20/12/2026 | [¿Y tú de quién eres?](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.5.6). La ruta del Sintrom, los repartos de Correa y el concurso de Radio Patio. Nuevos vehículos, locales y rutinas de los vecinos. Carga más rápida en PC y mejoras en la recuperación de la caché en Android. |
| 0.6.0 | 22/12/2026 | [Navidad en Madridejos](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.6.0) y el álbum de Chema el Cronista. La parte de la Eufrasia, la Copa Mototrucá, garaje, pintura y nuevos encargos. Mejoras en las calles, el alumbrado, el tráfico y los controles táctiles. |
| 0.6.1 | 23/12/2026 | [La noche de los cochecillos largos](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.6.1). La Mobileta de la Loli, la bici de Ana, el reparto de gaseosas y nuevas rutinas. Más calles, fachadas y pasos entre manzanas. Mejoras en los menús táctiles y en el arranque en PC. |
| 0.6.2 | 23/12/2026 | [Caídas, saltos y azafrán en moto](https://github.com/LomoXSoft/Matritellus/releases/tag/v0.6.2). Cuatro zonas rehechas, los idiomas al día y un cierre corregido en Android. |
| 0.6.3 | 24/12/2026 | El aspecto nuevo de las calles, el río Amarguillo, el acceso sur y la N-IV. Español (castellano). Choques con motos, bicis y sillas eléctricas. Sin manchas de color en Android. |

## Varias sesiones en la misma carpeta

- **Coordinación:** antes y después de una prueba completa se avisa a las demás sesiones. Cada una toca solo sus archivos.
- **Archivos de cada sesión:**
  - Texturas de las casas: `casas.gd`, `casas_calles.gd`, `texturas.gd`, `tela.gd`, `tools/bake_godot.py`, `godot/data/map.json` (y el horneado del mapa).
  - Principal: `touch.gd` (controles táctiles) y el preset 1, Android, de `godot/export_presets.cfg`.
  - Recreativos: `recress.gd`, `recress_sala.gd`, `llamadas.gd` (la centralita), `marcas.gd` (marcadores con foto y flecha), `godot/assets/recress/`, `tools/make_pantallas.py` (las peleas de las pantallas, desde los GIF de `referencias/recress/`) y `tools/make_eureka.py`.
  - Tokken 9 (el minijuego de las máquinas; `guion/tokken9.md`): `tokken.gd`, `tokken_letras.gd`, `tokken_datos.gd` (lo escribe la herramienta: no se edita a mano), `godot/assets/tokken/` y `tools/make_tokken.py` (recorta luchadores y escenarios de los GIF; necesita `opencv-python-headless`).
  - Kebab Luis / sistemas: clientes, comida, sabotaje, motín, derrapes, sonidos, grafitis de las peñas (`props.gd`, `tools/make_penas.py`), límite del mapa (`limite.gd`), precalentado de sombreadores (`calentar.gd`), iconos de botones (`tools/make_botones.py`).
- **Presets de exportación:** el 0 es Windows, el 1 Android y el 2 Linux.

## Datos útiles

- **Sonidos de vehículos:**
  - Grabaciones CC0 de BigSoundBank y Freesound. Créditos en `tools/sonidos_origen/CREDITOS.txt`.
  - Se recortan con `tools/sonidos_vehiculos.py` y quedan en `godot/assets/audio/vehiculos/`.
  - Cada marca tiene motor y cláxones propios (`sfx.gd`: `ENGINES`, `HORNS`).
- **Iconos de botones:**
  - Los dibuja `tools/make_botones.py` en `godot/assets/botones/`: teclado, ratón, Xbox/Steam y PlayStation.
  - En los textos se escriben como `<interact>`, `<ok>`, `<esc>`, `<horn>`… y `Controls.fill` los cambia por el icono del aparato que tengas en la mano.
  - Las etiquetas que los muestran son `RichTextLabel` (`hud.rt`).
  - En pantalla táctil se escriben sin icono.
- **Tirones:**
  - El juego apunta cada fotograma de más de 250 ms en `user://tirones.txt`: qué parte del juego tardó, cuántos sombreadores se compilaban, memoria y fase.
  - En Linux: `~/.local/share/godot/app_userdata/Matritellus/tirones.txt`. En Windows: `%APPDATA%\Godot\app_userdata\Matritellus\`.
  - Pendiente: los tirones a ~1 FPS que se vieron en la Steam Machine. Hay que mirar ese archivo tras jugar allí, y si pasa también en la segunda partida (en la primera los sombreadores aún no están en caché).
- **Vehículos de servicio:**
  - La grúa yendo a un aviso y la policía persiguiendo no frenan por los vecinos: los atropellan, sin culpa para el jugador (`traffic.gd: on_duty`, `game.gd: _duty_hits`).
  - Una futura ambulancia solo necesita `e["duty"] = true`.
- **Radio:** las emisoras suenan siempre de fondo; cada una guarda cuándo empezó su canción (`ambience.gd: _radio_live`).
- **Ajustes (desde la 0.0.4):**
  - Tres páginas: Gráficos, Sonido y Gameplay (idioma, campo de visión, controles).
  - Opciones nuevas de Gráficos:
    - **Resolución dinámica** (`game.gd: _dynres`): baja la escala 3D si caen los FPS.
    - **Escalado espacial:** bilineal, FSR 1 o FSR 2. En Android, que usa el renderizador Mobile, solo hasta FSR 1: `Settings.upscalers()`.
    - **LOD automático:** el umbral de LOD del motor, y los detalles pequeños se dibujan al 70 % de distancia (`Parts.detail`).
    - **Occlusion culling:** los muros del pueblo hacen de oclusores (`game.gd: _make_occluders`).
- **Título:** el nombre en cursiva es una imagen que dibuja `python tools/make_titulo.py`, con Segoe Script Negrita de Windows; se sube la imagen, nunca la fuente. Secuencia en `game.gd: _after_intro` y `_title_go`. Prueba: `--selftest --titulo --shots --window`.
- **El bate:** con el recado del menú de Josefa hecho (`stats.menu_done`, el del jamón), el golpe a pie es de bate y tira al suelo a quien tienes delante (`game.gd: has_bat`, `_bat_swing`; animación en `chara.gd: swing_bat`). Fotos: `--selftest --bate --window`.
- **Android al volante:** «Acelerar» es el botón grande. El freno manda «atrás», que frena si vas hacia delante y da marcha atrás si estás parado, y su texto cambia de Freno a Atrás. El joystick solo gira (`touch.gd`).
- **Fotos de coches:** `--selftest --conductores --window [--solo=edison]` saca cada coche con tu personaje (con gorra) al volante y su caja de choque. `--vidrios=edison` cuenta los colores de la parte alta de la carrocería, para saber de qué color tiene las ventanas.
- **Misión cumplida:**
  - Se avisa solo con el sello ¡APAÑAO! (`hud.stamp(Loc.t("stamp_done"))`) y el dinero que sube en la pizarra (`_refresh_counts`).
  - No lleva cartel naranja: el usuario lo quitó el 14/11/2026.
  - Si la pantalla está en negro (al salir de una escena), el sello espera a que se aclare.
- **Pruebas a la vez:** dos pruebas completas al mismo tiempo comparten `user://` (las partidas de prueba) y pueden pisarse. Se lanzan de una en una, avisando a las demás sesiones.
- **Límite del mapa:** círculo de 1950 m alrededor de (51, −33), y nunca más allá de 80 m antes del borde del mapa construido. La prueba `--limite` comprueba que todos los sitios de las misiones, los talleres y los lugares con nombre quedan 150 m dentro. Fuera, 30 s de aviso en rojo; luego persecución con Pitufos y Tricornios, y cada 30 s fuera un coche más y +5 % de velocidad (`limite.gd`, `police.boost`, `car.speed_boost`).
- **Precalentado de sombreadores:** la primera vez de cada versión en cada gráfica (`calentar.gd`, clave `warm` de los ajustes). Si un día se dibujan cosas nuevas, se sube `VERSION` en `calentar.gd`. Para medirlo: `--selftest --sombreadores --calentar --window` (sin `--headless`).
- **Diseño de Kebab Luis y misiones:** en `guion/kebab_luis_diseno.md` y `guion/misiones_y_puntos_civicos.md`, cada uno con lo construido al final.

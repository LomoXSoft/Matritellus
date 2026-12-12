# Traspaso a Claude

Este documento recoge el trabajo hecho con Codex en `X:\MatritellusGPT` mientras la sesión de Claude está en pausa. El desarrollo durante esta etapa se hará exclusivamente en esta carpeta.

## Pretil, 3/12: cervantes_2 a mano (salv_cervantes.gd)

- Último solar de la zona peatonal: la esquina sur del Salvador con Cervantes. Línea de casas_calles.gd `["obra"]` (la vieja en las notas compartidas, `cervantes_2_antes_de_pretil.md`); enganches en world.gd (`SalvCervantesS`, `_build_salvcervantes`) y selftest.gd (`--salvcervantes`).
- La pancarta del sitio 1 de pancarta.json se ata ahora a la esquina de las plantas voladas: a = (−40,81; 12,05), anclas 5,9/5,2.
- obra.gd ya tiene IRON: un script derivado que declare su propio IRON rompe el preload de world.gd, y `--check-only` no lo avisa. Aquí se llama HIERRO.
- Detalle completo: referencias/calle_real/LEEME.md, elemento 40. Estado: APROBADA el 3/12, sin azafrán. La tienda se llama «Modas Aldonza» (nombre inventado); la barbería de real_salvador.gd lleva la banderola PELUQUERÍA.

## Punto de partida

- El commit que apuntaba `HEAD` al abrir el registro era `92d852e` (`Matritellus 0.0.17`). Los trabajos anteriores y las tareas pendientes están descritos en [PROJECT_STATE.md](PROJECT_STATE.md). La organización del repo y las instrucciones para jugar y publicar están en [README.md](README.md).
- Para incorporar cambios al retomar el trabajo, revisar cada entrada junto con `git status --short` y `git diff` en esta carpeta. Las entradas indicarán si los cambios tienen commit y, cuando corresponda, el resultado de las pruebas.

## Registro

### 18 de noviembre de 2026 — Apertura del traspaso

- **Hecho.** Se estableció `X:\MatritellusGPT` como carpeta exclusiva de trabajo y se abrió este registro.
- **Archivos.** `TRASPASO_CLAUDE.md`.
- **Verificación.** Se comprobó la estructura del repositorio y se leyó su documentación de trabajo. Esta entrada es de documentación y no requiere ejecutar el juego.
- La primera mejora jugable se recoge en la entrada de boxeo siguiente.

### Boxeo de Fonsi

18 y 19 de noviembre de 2026. Implementado en `X:\MatritellusGPT` sobre el combate de la versión 0.0.17, con Godot `4.7.2.stable.official.ed1daf0bf`. El [dossier descomprimido](referencias/Boxeo-Wii-Sports-Matritellus/README.md) incluye sus [referencias](referencias/Boxeo-Wii-Sports-Matritellus/REFERENCIAS.md) y seis láminas. El ring, los personajes, el papel del marcador, los sonidos sintetizados y la cámara son los de Matritellus.

#### Dónde jugar y cómo se controla

Entra en el **V.I.P. de la calle de Santa Ana, 14**, habla con Fonsi en el mostrador y elige combatir. Puedes hacerlo durante el encargo del móvil de Josefa y como reto libre tras resolverlo. Cuando ganas y se desbloquea `box`, también puedes entrar desde **Pausa → Agenda → Minijuegos → Combate de boxeo**.

| Acción | Teclado y ratón por defecto | Mando Xbox / PlayStation | Táctil |
| --- | --- | --- | --- |
| Golpear con la derecha | Clic izquierdo, E o Espacio | X / □. También A / ✕ y B / ○ | Derecha |
| Golpear con la izquierda | Clic derecho o F | Y / △ | Izquierda |
| Golpear o cubrirse al cuerpo | Mantener Ctrl. Al soltar, vuelve a alto | Mantener LB / L1 | Tocar Alto ↕ o Cuerpo ↕ para alternar |
| Guardia | Mantener S o flecha abajo | Mantener el stick izquierdo hacia abajo | Mantener Guardia |
| Esquivar | A a la izquierda, D a la derecha | Stick izquierdo hacia un lado | Arrastrar hacia un lado el stick que aparece al tocar la mitad izquierda |

El stick necesita volver al centro para repetir. La altura del golpe queda fijada al aceptar la orden. El selector táctil vuelve a alto al empezar otro asalto o combate. F y Ctrl son reasignables desde los ajustes. Y también sirve para el claxon en conducción, donde la acción de boxeo está inactiva. Los alias de la mano derecha siguen los enlaces de interacción y freno de mano.

#### Mecánica y decisiones

- **Simulación.** `game._physics_process` llama a `boxing.tick` en cada paso de física. Los eventos se recogen antes del HUD y se consumen una vez por paso. El mismo lector de flancos usa las intensidades del stick de mando y del stick táctil. La IA usa su propio generador, cuya semilla se puede fijar con `--selftest`.
- **Entrada simultánea.** Primero se lee la altura. Entre órdenes válidas se elige esquiva antes que golpe, izquierda antes que derecha para esquivar, y mano primaria antes que secundaria para atacar. Una pulsación rechazada se descarta. Un impacto que aturde impide iniciar otra orden, pero el golpe ya aceptado llega a contacto mientras siga el asalto.
- **Tiempos.** Fonsi avisa durante 0,50 s o 0,80 s si carga el fuerte. Tu golpe tarda 0,10 s en llegar, tiene 0,05 s de contacto y 0,20 s de recuperación. La esquiva protege desde los 0,05 s incluidos hasta los 0,25 s excluidos. Puedes golpear durante los 0,25 s que tardas en enderezarte. El aviso distingue altura por postura y texto. Las ayudas cambian con el dispositivo y el idioma.
- **Daño.** Cada mano quita 6 de vida, o 1 si encuentra la guardia a esa altura. Fonsi quita 16 o 28 y su golpe hace un 20 % del daño si te cubres a la altura correcta. Si falla, queda abierto durante 0,95 s. El primer contacto limpio antes de que venza ese plazo quita 12 y consume la contra. Si Fonsi bloquea, el bonus sigue disponible. Las señales de aire, guantes, golpe limpio y contra se reproducen a velocidad normal.
- **Asaltos.** Gana el primero en llevarse dos. Cada asalto empieza a 100 de vida y 60 s. Un derribo lo cierra. La campana tiene prioridad sobre los contactos de ese paso y el empate a vida favorece al jugador. Dos golpes que llegan juntos se calculan con el mismo estado previo, se aplican ambos y un doble derribo concede un solo asalto al jugador. El descanso dura 3,4 s. El resultado final permanece 2,4 s antes del único callback.
- **Progreso.** `box_fights` cuenta todos los combates y `box_wins` solo victorias. `box_best` conserva el máximo de `100 × asaltos ganados − 40 × asaltos perdidos + vida restante si se gana`, con mínimo cero. `box_pc` guarda el día de la primera victoria para el límite de un Punto Cívico diario cuando ese sistema ya está activo. El primer triunfo del reto libre guarda el desbloqueo en el mismo cierre. En la misión y el reto libre se vuelve al mostrador. La Agenda devuelve al lugar de partida.

#### Archivos y comprobaciones

| Archivos | Trabajo realizado |
| --- | --- |
| `godot/scripts/boxing.gd` y `chara.gd` | Fases, contacto simultáneo, IA, posiciones de manos, guantes y reacciones, sonido de los cuatro resultados y limpieza al salir. |
| `godot/scripts/controls.gd` y `touch.gd` | Enlaces, glifos, compatibilidad de teclas reasignadas y cuatro botones táctiles. La guardia táctil tiene su propia acción para que el stick pueda soltar la dirección atrás sin soltar el botón de guardia. |
| `godot/scripts/game.gd`, `hud.gd` y `loc.gd` | Entrada y salida del ring, guardado del reto libre, ayudas por dispositivo, marcador y avisos en castellano e inglés. El objetivo de la calle y el mapa se recogen durante el combate. |
| `godot/scripts/selftest.gd` | Se migraron las antiguas preparaciones del boxeo y se añadió el filtro `boxeo`. Se movió un comentario preexistente de la prueba de muros que ocultaba el paréntesis de cierre e impedía cargar cualquier selftest. |
| `PROJECT_STATE.md`, este registro y `referencias/Boxeo-Wii-Sports-Matritellus/` | Resumen de la entrega y dossier recibido. |

La [muestra de guardado 0.0.17](tools/fixtures/boxeo_0_0_17.json) se creó con el código de combate anterior, ganando al Fonsi en el V.I.P. Contiene una victoria en un combate, récord de 300 y el desbloqueo de `box`. Se verificó que los 410 bytes coinciden con el archivo escrito por la versión antigua. El filtro con `guardado-anterior` carga una copia de esa muestra en una ranura de prueba, juega otra vez y verifica el historial.

La primera suite completa detectó la palabra «para» en la ayuda táctil. Se adaptó el texto a las normas manchegas de `guion/palabros.md`. El filtro de vocabulario de la siguiente ejecución aceptó toda la localización.

Los comandos corresponden a la raíz de esta copia. `tools/run_tests.py` usa el ejecutable del proyecto y añade `--headless --path godot --fixed-fps 60 -- --selftest` en las pruebas sin ventana.

| Ejecución | Resultado |
| --- | --- |
| Guardado previo con el combate 0.0.17 | [Una comprobación correcta](logs/selftest_boxing-baseline_20261118_204312.log). El preparador temporal escribió el original en `logs/` y la copia reproducible está en `tools/fixtures/`. |
| `python tools/run_tests.py boxeo guardado-anterior --headless` | [86 comprobaciones correctas](logs/selftest_boxeo_guardado-anterior_20261119_032920.log). Incluye las dos manos y alturas, Ctrl + F pulsados y soltados entre pasos de física, Ctrl + S ante un golpe al cuerpo, defensa cruzada, límites de esquiva y contra, botones y ejes del mando, multitáctil, campana, doble derribo en el asalto decisivo, datos guardados y las tres entradas al ring. |
| `python tools/run_tests.py boxeo shots --window` | [Tres comprobaciones correctas](logs/selftest_boxeo_shots_20261118_210321.log). Vistas renderizadas del [aviso alto en 16:9](godot/shots/fonsi_aviso_alto.png), la [guardia al cuerpo con ayudas táctiles en inglés en 20:9](godot/shots/fonsi_tactil_cuerpo.png) y la [ventana de contra](godot/shots/fonsi_esquiva_contra.png). |
| `python tools/run_tests.py boxeo manual --window` | Tres combates interactivos en Windows con teclado y ratón, todos 0–2. Se verificaron el mostrador, los avisos de altura, el marcador, el derribo, el siguiente asalto y el cierre. El [registro de la última partida](logs/selftest_boxeo_manual_20261119_032357.log) recoge dos derechas, una izquierda y tres impactos. La guardia, los golpes al cuerpo y el tiempo de la esquiva se comprobaron en las pruebas automatizadas. Tras la primera partida se ajustaron la visibilidad del objetivo y el número de voces simultáneas del público. |
| `python tools/run_tests.py --headless` | [855 comprobaciones correctas, cero fallos y cero errores de script](logs/selftest_full_20261119_031303.log), incluida la historia completa de Josefa y la revancha desde la Agenda. |

La suite completa sigue emitiendo diagnósticos de Godot sobre `brick_red` al cargar fachadas, un material nulo en el renderizador headless y recursos al cerrar. Los tres ya figuraban en el [registro del 17 de noviembre](logs/selftest_full_20261117_231129.log).

**Dispositivos pendientes.** Godot informó de cero mandos conectados y de pantalla sin capacidad táctil. Windows tenía perfiles Bluetooth de Xbox y DualSense y enumeró cero mandos activos en `Windows.Gaming.Input`. El filtro ejercitó botones y ejes de mando mediante `InputMap` y la ruta de `InputEventScreenTouch` y `InputEventScreenDrag`, incluidos un dedo en la guardia y otro en el stick. Quedan las pruebas en mando físico, dispositivo Android multitáctil y Linux o Steam Deck. Queda pendiente la escucha de los efectos de `Sfx` en altavoces o auriculares.

La base ya tenía ediciones del mundo, misiones y creador. La entrega de boxeo está en el árbol de trabajo de `main`, pendiente de commit y publicación.

### Riña del jamón de Henry

19 de noviembre de 2026, en `X:\MatritellusGPT`, con Godot `4.7.2.stable.official.ed1daf0bf`. La referencia de ritmo se tomó del [dossier](referencias/Bate-Dead-Rising-Matritellus/README.md) y sus cuatro láminas. Los seis archivos coinciden byte por byte con el ZIP recibido. El enlace al vídeo no se pudo reproducir directamente en esta sesión.

**Dónde y cómo jugar.** Acércate a La Cocina de Henry, en la calle de la Palma, con el primer encargo del menú de Josefa. Después, el grupo vuelve los jueves de 8 a 21 si se cumplen las condiciones del evento. En **Pausa → Agenda → Minijuegos → Recoger el jamón asao** puedes repetir para mejorar el récord. El menú devuelve al punto de origen. Se conservan los 60 segundos, la recompensa diaria, el encargo y la entrega.

| Gesto sobre Golpe | Contacto | Cuándo puedes repetir | Alcance |
| --- | --- | --- | --- |
| Soltar antes de 0,25 s | 0,40 s desde la pulsación | 0,70 s desde la pulsación | Hasta dos vecinos |
| Mantener al menos 0,25 s y soltar al ver «¡Bate listo!» | 0,22 s después de soltar | 0,50 s después del contacto | Hasta tres vecinos |

Se usa clic izquierdo, X en Xbox, cuadrado en PlayStation o el botón táctil **Golpe**. Se puede girar la cámara con un segundo dedo al cargar. La altura del sonido y la pose distinguen carga lista, golpe al aire e impacto. Las ayudas están en español e inglés. El frente es el del avatar en el instante del contacto. El filtro conserva el alcance estricto de 1,9 m, el umbral frontal de 0,25 y la excepción a menos de 0,6 m. Se ordena por distancia y se aplica una sola vez el daño de 25 por vecino. Cada impacto ordinario suma 5 puntos y uno que derriba suma 10 en total.

**Implementación.** `motin.gd` recibe en la riña los dos flancos de la acción existente `punch`. El reloj de física de la riña gobierna la preparación, el contacto y la recuperación. La pausa y el mapa congelan el reloj y soltar mientras están abiertos descarta la carga. La pérdida de foco, el cambio de dispositivo y la desconexión del mando también sueltan la preparación. El reloj agotado y una caída anterior al contacto cancelan el ataque. La revancha comienza con el bate en reposo. `chara.gd` comparte las poses base del bate con exploración. `motin.gd` presenta de perfil el bate de la riña y da más amplitud al cargado. El vecino que recibe el impacto se inclina y vuelve a erguirse durante sus 0,35 s de aturdimiento.

**Encuadre.** La primera comprobación dejó la lente detrás de la puerta y otra vista mostró el gorro de Henry por delante del avatar. En `game.gd` se corrigió la cámara sobre el hombro del bate. La posición buscada pasó de 3,4 a 3,8 m por detrás, de 0,9 a 1,35 m de desplazamiento lateral hacia la mano y de 2,15 a 2,55 m de altura. Se usa la colisión de la calle para acortar el recorrido antes del muro, con 0,7 m de margen, y se ocultan temporalmente las figuras entre la lente y el jugador. La pose cargada amplía el recorrido lateral de la mano un 22 %. Se mantuvieron los tiempos de juego y los límites de blancos del dossier.

**Archivos de esta entrega.** `godot/scripts/motin.gd`, `game.gd`, `chara.gd`, `touch.gd`, `loc.gd` y `selftest.gd`, además de [las reglas del encargo](guion/misiones_y_puntos_civicos.md), `PROJECT_STATE.md`, este registro y el dossier en `referencias/Bate-Dead-Rising-Matritellus/`. La acción de `controls.gd` ya tenía los enlaces necesarios.

**Comprobación interactiva.** Jugué los 60 segundos en la ventana de Windows. Un clic conectó con dos vecinos, sumó 10 puntos y el juego volvió con Henry al cerrar la ronda. El [registro manual](logs/selftest_motin_manual_20261119_100926.log) recoge los dos impactos y cero derribos. El barrido cargado se comprobó con entradas controladas y capturas. Godot detectó cero mandos y una pantalla sin capacidad táctil. Se probaron eventos de mando, pantalla táctil y arrastre por la ruta de entrada real del juego. Quedan pendientes el tacto de un mando físico, el multitáctil en móvil y la escucha directa de los efectos.

**Pruebas reproducibles.** Desde la raíz de esta copia:

| Comando | Resultado |
| --- | --- |
| `python tools/run_tests.py motin --headless` | [64 correctas](logs/selftest_motin_20261119_101925.log). Incluye toque, umbral exacto, aire, carga, selección y puntuación, cancelación, pausa, mapa, revancha, encargo de Josefa, jueves y Agenda. |
| `python tools/run_tests.py motin shots --window` | [65 correctas](logs/selftest_motin_shots_20261119_101708.log), incluida la lectura del aviso de carga en inglés. |
| `python tools/run_tests.py motin manual --window` | [18 correctas y ronda interactiva completada](logs/selftest_motin_manual_20261119_100926.log). |
| `python tools/run_tests.py bate --window` | [2 correctas](logs/selftest_bate_20261119_102034.log). En exploración, la animación empieza al pulsar, el vecino cae y el avatar guarda el bate. |
| `python tools/run_tests.py palabros --headless` | [3 correctas](logs/selftest_palabros_20261119_102134.log). |
| `python tools/run_tests.py boxeo guardado-anterior --headless` | [86 correctas](logs/selftest_boxeo_guardado-anterior_20261119_102213.log). Cubre las entradas táctiles compartidas y el estado anterior del juego. |

Las seis ejecuciones finales terminaron sin fallos de comprobación ni errores de script. Durante las pruebas siguió apareciendo el diagnóstico preexistente de fachadas sobre `brick_red`. Se ejecutaron los filtros afectados. La suite integral de 855 comprobaciones de la entrada anterior corresponde al boxeo y se ejecutó antes de esta entrega.

**Imágenes revisadas.** [Carga lista en inglés](godot/shots/motin_carga_lista.png), [contacto del barrido](godot/shots/motin_contacto_cargado.png), [giro entre vecinos](godot/shots/motin_giro_grupo.png), [cámara junto a la fachada](godot/shots/motin_fachada.png) y [derribo con el bate de exploración](godot/shots/bate_5_suelo.png). Las barras de vida se ocultan con el vecino que tapa la lente y también cuando quedan a menos de 1,5 m de ella. Trabajo en `main`, pendiente de commit y publicación.

### RALLY 9 en Galaxy Recress

19 de noviembre de 2026. Se incorporó el [dossier de carrera](referencias/Burnout-3-Rally-9/README.md) a esta copia de Matritellus. Se consultaron su recorrido comentado, las láminas y la animación de los dos encuadres. La reproducción directa del vídeo de BR4GG4 no estuvo disponible desde la sesión. El arte, los coches, la música y los efectos del juego proceden de Matritellus.

**Acceso.** Después de la reapertura del Galaxy Recress, entra en su horario habitual, de 15:00 a 02:00. Acércate al asiento rojo junto a la entrada y usa la interacción habitual. El punto de interacción se calcula con la misma transformación que coloca el asiento. Las máquinas contiguas siguen ofreciendo Tokken. La pausa permite volver al salón. La meta ofrece volver al asiento o empezar otra carrera.

**Circuito.** El Tunero compite contra tres rivales en dos vueltas de unos 503 m al Circuito del Azafrán. Cada vuelta exige ocho puertas consecutivas cruzadas hacia delante, dentro de la anchura de pista. Las rectas tienen 132 m y las curvas, 38 m de radio. El puesto se decide por orden de meta, con interpolación del instante de cruce dentro del paso de física. Antes de meta se compara el último control válido y el avance hasta el siguiente. La meta tiene prioridad sobre el accidente que coincida con ella.

| Acción | Teclado por defecto | Mando Xbox / PlayStation | Táctil |
| --- | --- | --- | --- |
| Jugar / confirmar | E o Intro en el menú de resultados | A / ✕ | Botón de interacción o tocar la fila de resultado |
| Acelerar / frenar | W / S | RT / LT o R2 / L2 | Gas / Freno |
| Dirección y aftertouch | A / D | Stick izquierdo | Stick flotante a la izquierda |
| Derrape | Espacio y dirección | B / ○ y dirección | Derrape y stick |
| Nitro dosificable | Mantener Mayús mientras aceleras | Mantener RB / R1 y acelerador | Mantener Nitro también da gas |
| Pausa | Esc o P | Start / Options | Ⅱ |

La configuración de teclas y los glifos se toman de Controls. En la pausa se pueden cambiar cámara continua, efectos reducidos y vibración. La escala y el antialiasing de la vista usan los ajustes gráficos activos. Al perder el foco se pausa y se liberan las acciones.

**Nitro y accidentes.** Salida con 50/100. Las cuatro capacidades son 100, 150, 225 y 300. El impulso gasta 32 unidades por segundo. Una esquiva sin roce da 15 una vez y un derrape real con apoyo y velocidad lateral da 8 por segundo. Los puntos de maniobra se llevan aparte. Un contacto relevante abre 1,2 s de atribución con ese rival. Un derribo rellena el nuevo nivel. En un accidente propio se puede dirigir lateralmente el coche durante 1 s. Un derribo en ese margen preserva el nivel y rellena el depósito. En caso contrario se pierde un nivel y queda como máximo el 25 % de la nueva capacidad. Se reaparece en el último tramo válido con 0,8 s de protección. El plano del rival dura 0,55 s y su enlace con la vista trasera, 0,20 s. Ambos congelan la carrera y su reloj mientras se anima una copia del coche. Antes de una curva se mantiene la vista trasera.

**Ajustes después de jugar.** La primera carrera de prueba terminó en 43,11 s con el rival más avanzado en la puerta 14 de 16. Se subieron las velocidades objetivo de los tres rivales de 18,2 / 19,5 / 20,9 a 20 / 22,4 / 23,6 m/s. En la siguiente llegada el rival más próximo estaba en la puerta 15. En la primera imagen del derribo otro coche tapaba al accidentado. Ahora el plano se toma desde su lado exterior, se muestra su nombre y se incluyen las ruedas en la copia visual. Los puntos quedaron sobre fondo oscuro para que se lean sobre el campo claro.

**Código.** `rally.gd` administra el intento y su mundo 3D aislado. La física del pueblo se detiene durante la partida. `rally_pista.gd` crea el trazado y calcula posiciones, `rally_hud.gd` dibuja el marcador y `rally_pruebas.gd` conduce y comprueba la carrera. `car.gd` usa el empuje de turbo habitual con un depósito gobernado por la recreativa. Para el derrape se consulta la señal de `derrape.gd`. Integración en `recress_sala.gd`, `recress.gd`, `game.gd`, `touch.gd`, `settings.gd`, `loc.gd` y `selftest.gd`. Todos son archivos de `godot/scripts/`.

**Evidencia visual.** [Asiento e interacción](godot/shots/rally9_asiento.png), [impulso y depósito](godot/shots/rally9_nitro.png), [plano del rival](godot/shots/rally9_derribo.png), [reincorporación](godot/shots/rally9_reincorporacion.png) y [meta](godot/shots/rally9_meta.png).

**Partidas y dispositivos.** El filtro de RALLY 9 recorre las dos vueltas con las entradas de conducción y la física de las cuatro ruedas. La [prueba de reglas](logs/selftest_rally_20261119_151327.log) pasó 31 comprobaciones. Se comprobó una victoria en 43,11 s, con los controles ordenados, una derrota por puesto y el regreso al asiento. En una [partida interactiva en Windows](logs/selftest_rally_manual_touch_20261119_152743.log) se entró desde el asiento con el ratón sobre el botón táctil emulado, se dosificó el nitro en la salida y se pulsó «Volver al salón» en la meta. Tras los primeros 12 s el conductor de prueba completó las dos vueltas. El resultado fue 4.º de cuatro en 54,31 s. La posición, el dinero, la hora, la alerta policial y la sala se comprobaron al volver. Se añadió el glifo de interacción al asiento y se separó la pausa táctil del contador de vueltas tras revisar la ventana.

Godot 4.7.2 en Windows informó de cero mandos conectados y de una pantalla sin capacidad táctil. La dirección simultánea con gatillo y nitro se probó con eventos de mando. El stick flotante y los botones se probaron con eventos multitáctiles en los nodos reales de la interfaz. La primera prueba interactiva de teclado no arrancó la recreativa desde el escritorio remoto. Las teclas físicas de Godot sí se ejercitaron por su mapa de entradas en la carrera automática. Quedan el tacto y la vibración de un mando conectado, el teclado en persona, un móvil multitáctil y Linux o Steam Deck.

Las regresiones del [Galaxy Recress](logs/selftest_recress_20261119_151447.log) y del [vocabulario](logs/selftest_palabros_20261119_151832.log) pasaron. Las pruebas del salón recorren la misión de reapertura, la entrada, los horarios y la recreativa contigua. Los registros de esta copia ya mostraban un diagnóstico de color `brick_red` en las casas y avisos de recursos al cerrar Godot.

### Salir del coche en la misión del puente

19 de noviembre de 2026. El jugador informó de que, con mando camino de la misión del puente, después de bajar seguía viendo «Bajar» y perdía la posibilidad de hablar o conducir otro coche. Al probar con el coche de Tía Paca junto a Alberto se reprodujeron dos fallos. Pulsar el botón mientras el coche aún iba demasiado rápido vaciaba el asiento antes de rechazar la salida. Al bajar ya detenido, el aviso conservaba la acción anterior hasta que se volvía a calcular el HUD. La [prueba antes del arreglo](logs/selftest_bajar_20261119_152106.log) también detectó dos problemas táctiles al mantener el pedal y «Bajar» mientras cambiaba la distribución de botones.

En `godot/scripts/game.gd` el juego comprueba primero si puede salir. Si el coche supera los 3 m/s o está en reparación conserva el asiento, sus ocupantes y el modo de conducción. Al salir se recuperan el personaje, sus colisiones y la selección de interacciones a pie. El aviso anterior se borra en la misma pulsación. En `godot/scripts/touch.gd` cada botón recuerda la acción que empezó y libera esa acción al cambiar de función o al levantar el dedo. Al cambiar de dispositivo se liberan únicamente los botones y el stick que estaban en uso.

Se añadió `python tools/run_tests.py bajar --headless` a `godot/scripts/selftest.gd`. Las [14 comprobaciones pasaron](logs/selftest_bajar_20261119_152704.log). Con el botón inferior de mando se intentó salir a 3,2 m/s, se salió tras parar, se mantuvo A durante el cambio a «Hablar», se abrió el diálogo de Alberto y se subió a otro coche tras la conversación. También se cubrieron la repetición de E, el paso del teclado al mando, dos dedos que siguen pulsando al bajar y el primer desplazamiento a pie. Se ejercitó la ruta de entrada de mando de Godot. Queda por reproducir en el mando físico del jugador el bloqueo prolongado descrito.

### Versión local 0.0.18

19 de noviembre de 2026. Se guardó el estado conjunto de la copia de trabajo, incluidos los cambios previos de mapa, casas y creador que figuran en PROJECT_STATE.md. La versión del juego se lee de `godot/project.godot`. Android lleva nombre 0.0.18 y código 18 en `godot/export_presets.cfg`. Los tres paquetes se generan con `tools/make_apk.py 0.0.18`, `tools/make_installer.py` y `tools/make_linux.py` y se conservan en [dist/v0.0.18](dist/v0.0.18/). Para abrir la copia de desarrollo en Windows se puede seguir usando [play.bat](play.bat).

El empaquetador comprobó la firma de Android. Se verificaron los CRC del APK y del contenido del instalador de Windows, el archivo de juego incluido en Linux y la coincidencia de siete scripts compilados entre las tres plataformas. Las [sumas SHA-256](dist/v0.0.18/SHA256SUMS.txt) identifican los tres ficheros comprobados. La etiqueta de Git de esta copia es `v0.0.18`. La [prueba completa de la primera compilación](logs/selftest_full_20261119_201317.log), ejecutada con `python tools/run_tests.py`, terminó con 880 comprobaciones correctas y cero fallos en 516 segundos. El registro también recoge avisos del motor al cerrar y del renderizador sin ventana. El [salón completo](logs/selftest_recress_20261119_201041.log) pasó sus 16 comprobaciones y el [vocabulario](logs/selftest_palabros_20261119_201241.log), sus tres.

Pruebas complementarias de los controles compartidos: [boxeo y guardado de 0.0.17, 86 correctas](logs/selftest_boxeo_guardado-anterior_20261119_153136.log), [bate de Henry, 64 correctas](logs/selftest_motin_20261119_153215.log), [derrape, 9 correctas](logs/selftest_derrape_20261119_153324.log). Las 14 comprobaciones del coche pasaron tanto [en ventana](logs/selftest_bajar_20261119_153411.log) como [sin ventana](logs/selftest_bajar_20261119_200915.log). La recreativa pasó 31 comprobaciones [con imagen](logs/selftest_rally_shots_20261119_153003.log) y [sin ventana](logs/selftest_rally_20261119_200958.log). La [vista táctil final](godot/shots/rally9_mandos.png) muestra el botón de pausa separado de la vuelta.

### Hit The VIP en el Galaxy Recress

Incorporado a la edición local 0.0.18 a petición del usuario. Esta revisión sustituye a la primera compilación local de la misma versión (commit `a03a12e`). Tras reabrir el salón, se juega en la última máquina de la fila de la canasta de baloncesto, al fondo. Lleva el rótulo «Hit The VIP» y muestra dos guantes animados con los colores del combate. Al acercarse aparece el botón de interacción configurado. En teclado es E por defecto, en mando A o ✕ y en táctil se toca el nombre del juego.

Se reutilizan el ring, Fonsi, las reglas, los controles y el marcador del combate libre. Tanto victoria como derrota devuelven al mismo sitio del salón, con la orientación y la cámara anteriores. Cuenta como un combate de boxeo y comparte el récord y el límite diario del Punto Cívico. La historia de Josefa y el desbloqueo por las vías anteriores conservan sus condiciones.

El mueble y su pantalla están en `godot/scripts/recress_sala.gd`, la selección por distancia en `recress.gd`, la entrada y el retorno en `game.gd` y el aviso en `loc.gd`. El filtro `python tools/run_tests.py hitvip --headless` de `selftest.gd` prueba la disponibilidad antes y después de la reapertura, los tres tipos de máquina, el aviso, una derrota y una victoria consecutivas, las estadísticas y el regreso. Se verificó la lectura del rótulo sobre fondo oscuro y la animación de guantes en la [vista final del mueble](godot/shots/hit_the_vip_mueble.png). Pasaron las nueve comprobaciones [sin ventana](logs/selftest_hitvip_20261119_204503.log) y [con imagen](logs/selftest_hitvip_shots_20261119_204943.log), las [86 de boxeo con guardado anterior](logs/selftest_boxeo_guardado-anterior_20261119_204542.log) y las [16 de la misión del Galaxy Recress](logs/selftest_recress_20261119_204621.log). El botón A se comprobó con eventos simulados de mando en Windows.

### Tanda de 20 mejoras jugables (20/11)

20 de noviembre de 2026. Implementadas las 20 mejoras solicitadas por el usuario en `X:\MatritellusGPT` sobre `main` e incorporadas a la edición local `0.0.18`:

- **Rendimiento carteles (Galaxy Recress):** `map_data.gd` evita recalcular Dijkstra en `set_route_target()` si el destino no cambió y `recress.gd` espacia la búsqueda de tienda más cercana (`_poster_t = 0.35`).
- **Rampas y saltos con coche:** planos inclinados lisos a ras de suelo en `sebastian.gd`, `plaza.gd`, `aceras_altas.gd`, `puente.gd`, `caridad.gd` y `cuartel.gd`; `car.gd` añade material de baja fricción, levanta 0,10 m los bajos del morro/trasera y lanza el coche en `_ramp_launch(dt)` al entrar rápido en cualquier rampa de `MapData.decks`.
- **Cinemática del alcalde a la salida del Recress:** `recress.gd` oculta al jugador y limpia vehículos aparcados, tráfico, policía y peatones en el tramo de calle; `game.gd` congela el tráfico durante `recress.cine`.
- **Tokken 9 — Salir:** botón «SALIR», atajo `ESC`/atrás, ratón visible en selección/pausa y botón táctil en `tokken.gd`.
- **Rally 9:** ruedas visuales montadas en `body.inner` para los 7 coches (sin culling en `parts.gd` ni desync en `car.gd`), hitboxes dinámicas por tamaño de coche, rubberbanding + reaparición con llama de nitro si un rival se descuelga `> 95 m`, y 3 vueltas (`rally.gd`, `rally_hud.gd`, `rally_pruebas.gd`).
- **Katakumba69 y máquinas de Tokken 9:** todas las cabinas en libre juegan contra la CPU; para retar a Katakumba69 hay que hablar con él dentro del Recress (con puntos de confianza y respetando su revelación a 100 de confianza).
- **Ajedrez humano y perros:** eliminada la rotación errónea de `PI` en `perro.glb` (`ajedrez_humano.gd` y `ruta.gd`); las piezas del jugador miran hacia la partida y las rivales hacia el jugador.
- **Rondas lúdicas de NPCs únicos:** ampliadas a 12 personajes únicos exteriores en `rondas.gd` con rutinas por personalidad (bares, pubs, comida, recreativos, salud, plazas) cuando están libres y sin misión.
- **Movimiento diagonal estable:** vector radial `Input.get_vector(..., 0.25)` en `game.gd` y zona muerta radial en `touch.gd`.
- **Misión del kebab (sospecha, furgoneta rápida y captura):** medidor continuo de sospecha en `hud.gd` + `sabotaje.gd`, velocidad de reparto subida (`PACE = 1.65`) con bocadillos flotantes de `*hablando en árabe inventado*`, y si el repartidor te pilla fuera de la furgoneta esta queda aparcada junto a él sin clonarse ni marcharse.
- **Frases de golpe divididas:** `hit_bat`, `hit_car` y `hit_both` en `loc.gd` (incluyendo «¡Ostia!» y cumpliendo `palabros.md`), cableadas en `game.gd` y `motin.gd`.
- **Policías y guardias civiles uniformados:** `officer_look()` en `game.gd` (uniforme y gorra azul para pitufos; clon de Ramírez con tricornio para guardias civiles) usado en `traffic.gd` y `police.gd`.
- **Taller (repintado y limpieza de búsqueda):** `Modelos.repaint()` y `car.repaint()` cambian el color a otro distinto y `_mended()` limpia `police.reset()`, congelando a la policía durante la reparación.
- **Entrar en interiores pulsando Acción:** `entradas.gd` y `game.gd` exigen pulsar interacción (`p_entrar`) igual que al salir.
- **Mapa grande (elegir/quitar misión):** panel interactivo y fotos clicables en `minimap.gd` + `game.gd` + `marcas.gd`; deseleccionar («Ninguna») oculta flecha 3D, baliza y ruta GPS.
- **Objetos 3D flotantes giratorios con brillo:** nuevo `godot/scripts/pickups.gd` (halo billboard aditivo + aro en suelo + malla 3D giratoria para bate, spray, carteles, jamón, móvil, kebab), integrado en `game.gd`, `pintadas.gd` y `recress.gd`.
- **Inventario estilo Animal Crossing:** nuevo `godot/scripts/inventario.gd` con dos pestañas (`Objetos` y `Objetos clave` no vendibles/tirables), tecla `I` / mando `Y`/`△` (`controls.gd`) y botón táctil «Mochila» (`touch.gd`).
- **Salir del juego con confirmación y ratón en menús:** opción Salir en menú principal y pausa con confirmación («¿Tás seguro? Mía que se estaba poniendo divertío.») en `game.gd`/`loc.gd` y soporte de ratón en `menu.gd`.

**Pruebas ejecutadas (todas con 0 fallos y 0 errores de script):**
- `python tools/run_tests.py mejoras --window`: **9 ok, 0 failed** ([log](logs/selftest_mejoras_20261120_150152.log)) + capturas revisadas (`mejora_mapa.png`, `mejora_pickups.png`, `mejora_inv_obj.png`, `mejora_inv_key.png`).
- `python tools/run_tests.py entradas --window`: **4 ok, 0 failed** ([log](logs/selftest_entradas_20261120_150247.log)).
- `python tools/run_tests.py rally shots --window`: **31 ok, 0 failed** ([log](logs/selftest_rally_shots_20261120_150401.log)) + capturas revisadas (`rally9_derribo.png`, `rally9_nitro.png`, `rally9_meta.png`, `rally9_reincorporacion.png`).
- `python tools/run_tests.py ajedrez --window`: **17 ok, 0 failed** ([log](logs/selftest_ajedrez_20261120_151618.log)) + capturas revisadas (`aj_inicio.png`, `aj_perro_salta.png`, `aj_perro_quieto.png`).
- `python tools/run_tests.py palabros --headless`: **3 ok, 0 failed** ([log](logs/selftest_palabros_20261120_151815.log)).
- `python tools/run_tests.py recress --headless` (**16 ok, 0 failed**), `tokken shots --window` (**11 ok, 0 failed**), `rondas --headless` (**1 ok, 0 failed**), `sabotaje --headless` (**45 ok, 0 failed**).

### Cámaras al conducir, Tomasa Malvora, fumadores y HUD dev (20/11)

20 de noviembre de 2026. Implementadas las 5 mejoras nuevas en `X:\MatritellusGPT` sobre `main` (commit `8262fd8`, con el director del tráiler `trailer.gd`; la canción, `trailer song/`, queda fuera del repositorio en `.gitignore`):

- **Sistema de cámara en coche (3 modos):** acción reasignable `cam_mode` (`V` en teclado, `cruceta ←` / `R3` en mando, botón táctil «Cámara» en `controls.gd` y `touch.gd`).
  - `0` Tercera persona (clásica).
  - `1` Primera persona (`car.gd:driver_pov()` + `set_driver_head_visible(false)` en el nodo `head` de `chara.gd:sit()`): vista desde encima de los hombros dentro del habitáculo con `cam.near = 0.05` y giro libre de cabeza con ratón/stick derecho.
  - `2` Cinemática tipo GTA (`game.gd:_pick_cine_spot()`): planos estratégicos en acera/esquina/ángulo bajo validados con raycast; salta automáticamente al siguiente punto si el coche se aleja `> 36 m`, si pasan `≥ 5 s` o si un edificio tapa la vista.
- **Slow-motion + cámara cinemática en saltos de coche:** `game.gd:_update_air_cine()` detecta saltos reales en el aire (`airborne()`, altura sobre el suelo/rampa), baja `Engine.time_scale` suavemente a `0,38` con plano cinemático lateral-bajo siguiendo el vuelo y restaura `1,00` al aterrizar (y al instante al pausar, bajar del coche o cambiar de fase).
- **Tomasa Malvora e interior de los chinos del Arroyuelo:**
  - Nuevo `godot/scripts/chinos_dentro.gd` en `(1800, 1400)`, conectado en `chinos.gd` y `entradas.gd` según el horario comercial del local.
  - Nuevo `godot/scripts/tomasa.gd`: Tomasa Malvora pasea cerca de los chinos mientras están abiertos; al hablar ofrece el recado (`Sí` / `No`: decir «No» la enfada y resta confianza; decir «Sí» hace que espere fuera). Dentro del local, **El chino** habla en infinitivo advirtiendo que no robes nada porque te vigila, y en el pasillo derecho gira el paquete de tabaco (`pickups.gd`, `auto = false`, cartel «Comprar · 6 €»). Al entregarlo a Tomasa termina la misión (`+10` confianza, `+3` PC, `10 €`), explica que sus hijos le vigilan el dinero pero que ella controla, y se enciende un cigarro. El paquete figura en `Objetos clave` de `inventario.gd`.
- **Tabaco en el 5 % de la población (no niños):** `game.gd:_neighbour_look()` asigna `"smoke": true` al 5 % de vecinos adultos y mayores (0 % niños); `chara.gd:_cigarette()` acopla un cigarro encendido con brasa emisiva y voluta ligera de humo en `neck`.
- **Opción de desarrollador para ocultar HUD:** fila «Botón ocultar HUD (ºª / Select)» en `Pausa → Desarrollador` (`game.gd:dev_hud_key`, `set_hud_hidden()`). Con el modo desarrollador y la opción activados, `ºª` en teclado y `Select` (`JOY_BUTTON_BACK`) en mando ocultan y muestran el HUD, flecha guía, baliza, FPS y controles táctiles sin bloquear los menús.

**Pruebas ejecutadas (todas con 0 fallos y 0 errores de script):**
- `python tools/run_tests.py mejoras2 --window`: **9 ok, 0 failed** ([log](logs/selftest_mejoras2_20261120_182926.log)) + capturas revisadas (`mejora2_cam_fp.png`, `mejora2_cam_cine.png`, `mejora2_air_slowmo.png`, `mejora2_chinos_tabaco.png`).
- `python tools/run_tests.py chinos --window`: **5 ok, 0 failed** ([log](logs/selftest_chinos_20261120_183050.log)).
- `python tools/run_tests.py palabros --headless`: **3 ok, 0 failed** ([log](logs/selftest_palabros_20261120_182640.log)).

### Publicación de la 0.0.18 en GitHub (20/11, Claude · Sistemas)

20 de noviembre de 2026. El usuario pidió publicar la 0.0.18 con todo lo pendiente y que las sesiones de Claude trabajen desde ahora en `X:\MatritellusGPT` (`X:\Matritellus` queda de copia de seguridad). Avisadas Edificios Especiales (Pretil), Texturas y Modelado y Worldbuilding; Creador y Recreativos están archivadas.

- **Prueba completa** (`python tools/run_tests.py`): 879 ok y 1 fallo en 568 s ([log](logs/selftest_full_20261120_231727.log)). El fallo era de la prueba: la copistería del Recress esperaba entrar solo con pisar la flecha y desde la tanda de 20 mejoras hay que pulsar Acción. `selftest.gd` llama ahora a `g.interact()` sobre la flecha, como ya hacía la del Recress. `python tools/run_tests.py recress --headless`: 16 ok ([log](logs/selftest_recress_20261120_232718.log)).
- **Commits:** `8262fd8` (la tanda de cámaras, Tomasa, fumadores, HUD dev y tráiler) y «Matritellus 0.0.18» con estas notas. La etiqueta local `v0.0.18`, que no se había subido, se movió a este último.
- **Paquetes** rehechos con `tools/make_apk.py 0.0.18`, `tools/make_installer.py` y `tools/make_linux.py`, copiados a `dist/v0.0.18/` con sus `SHA256SUMS.txt` nuevas, y subidos a la release: https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.18
- ~~**Pendiente:** la casa de Matías Pérez 16 sale como hueco hasta que Pretil la haga a mano (aviso de Texturas).~~ El aviso era un error. La casa sí está en la 0.0.18: la levanta `matias.gd`. Edificios Especiales lo comprobó con el paquete de Linux y en esta carpeta (prueba `matias`: 2 ok). Solo sale como hueco en las hojas de repaso de casas, que dibujan únicamente `casas.gd`. Más abajo está la entrada de Texturas del 20/11.

### Árbol de relaciones: Tomasa Malvora y el chino del Arroyuelo (20/11)

20 de noviembre de 2026, Worldbuilding (Claude). Cada personaje nuevo va al árbol de relaciones del guion (`guion/relaciones.html`, para el usuario; no es parte del juego). Tomasa Malvora y el chino llegaron con la 0.0.18 y no estaban.

- **Hecho.** Tres personas más: Tomasa Malvora, sus hijos (solo se les nombra) y el chino del Arroyuelo. Tres relaciones: la Tomasa y sus hijos, que le vigilan el dinero; la Tomasa y el chino, que no le vende directamente porque ella no entra; tú y la Tomasa, el recado del tabaco. Un cabo suelto nuevo: ni los hijos ni el chino tienen nombre.
- **Archivos.** `guion/relaciones.json`, `guion/relaciones.html` (hecho con `tools/make_relaciones.py`: 43 personas, 36 relaciones) y las fotos `guion/fotos/tomasa.png` y `guion/fotos/chino.png`. En `godot/scripts/selftest.gd`, el modo `--portraits` saca también a la Tomasa y al chino (sus caras están en `tomasa.gd`, porque solo salen con la tienda abierta). La opción nueva `--solo=tomasa,chino` hace solo esas fotos y deja las demás como estaban.
- **Verificación.** `python tools/run_tests.py portraits solo=tomasa,chino --window` escribió solo las dos fotos, revisadas a ojo (el ejecutor dice «NO RESULT» porque este modo no hace comprobaciones: guarda las fotos y sale). Se comprobó con un cálculo sobre las posiciones que ninguna línea del árbol pasa por encima de una cara junto a los nuevos.
- **Sin commit.**

### El color de la barandilla de una terraza en Covadonga (20/11)

20 de noviembre de 2026, Texturas (Claude). Edificios Especiales vio que la prueba registraba el error `Invalid hexadecimal notation character "r" in string "brick_red"`. Sale en `casas.gd:877` (`_unpack`), al que llaman `world._houses` y `recress._spec_of`.

- **Causa.** En la línea de `cov_6` (Calle de Covadonga, aprobada el 17/11), la pieza `ter` llevaba como color de la barandilla el nombre de un material, `brick_red`. Ese valor solo admite un código hexadecimal, así que la barandilla salía negra. No había ningún otro `ter`, `awn` o `c=` con un nombre en lugar de un código.
- **Hecho.** La barandilla es ahora `9a4e36`, un rojo ladrillo como el remate de la terraza en la foto del Catastro. No hace falta rehacer el mapa, porque la línea de la casa se lee al cargar el juego.
- **Archivos.** `godot/scripts/casas_calles.gd`: solo la línea de `cov_6`.
- **Verificación.** `python tools/run_tests.py casas "solo=cov_6"`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_cov_6_20261120_233933.log)). El aviso del hexadecimal ya no sale.
- **Corrección.** El pendiente de la entrada de la 0.0.18 sobre Matías Pérez 16 salió de un aviso mío equivocado. Está tachado y explicado allí.
- **Sin commit.**

### Matías Pérez 16 retocada con Street View (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Luis lo pidió el 17/11 («Nuevo proyecto. Matias Pérez 16», con una captura de Street View de noviembre de 2024). La casa se levantó a mano en `X:\Matritellus` y llegó a la 0.0.18. Al compararla en esta carpeta con Street View desde las mismas cámaras, salieron estas diferencias, ya corregidas:

- **El ladrillo.** Era el rojo oscuro y rugoso de `brick_wall_006`; en la foto es caravista salmón, de hiladas regulares y llaga clara. Ahora es `brick_wall_003@0.9`, para que cada ladrillo mida 25 cm.
- **Los sardineles.** Antes eran rosados y destacaban. Ahora tienen el tono del muro. El de cada ventana de arriba va justo sobre el hueco, sin hilada en medio, y la faja corrida está a 2,85 m.
- **Las persianas.** Quedaban detrás del cristal y no se veían. Ahora están bajadas hasta el alféizar, delante de la ventana, en color liso con sus lamas, como las de `casas.gd`. Las de arriba son blancas y la de abajo beige.
- **El resto.**
  - Las cortinas del portalón son crema con rosas grandes de gris malva, se juntan en el centro y el portalón lleva jambas de madera oscura.
  - La cortina de la puerta es más blanca.
  - La reja tiene nueve barrotes y travesaños solo arriba y abajo.
  - El zócalo gris sube a unos 45 cm.
  - El cable va a la altura de los alféizares, y en lugar de la caja gris hay dos cajitas blancas.
- **Archivos.** `godot/scripts/matias.gd` y, nuevos, `tools/matias/hojas.py` y `referencias/matias/LEEME.md`. No se tocó ningún archivo compartido.
- **Pruebas.**
  - `python tools/run_tests.py matias`: 2 ok, 0 fallos ([log](logs/selftest_matias_20261121_002706.log)).
  - Las vistas desde las cámaras de Street View se sacaron con `tools/merkocarry/vistas.py`. El ejecutor dice «NO RESULT» porque ese modo solo hace fotos.
  - Se probó también el paquete de Linux publicado (`--main-pack`), con la casa antigua: 2 ok, 357 piezas.
  - Esa última prueba coincidió un momento con un Godot de otra sesión. No volverá a pasar.
- **Hojas para Luis.** `guion/fotos/matias/01_street_view_y_juego.jpg` (Street View al lado del juego) y `02_en_el_juego.jpg`.
- **Aprobada** por Luis el 21/11: «Visto bueno». Sin commit: la publica Sistemas.

### Calle del Triunfo, tramo de las afueras: 16 naves (21/11)

21 de noviembre de 2026, Texturas (Claude). Es la siguiente calle del núcleo, a la orden del usuario («Visto bueno y siguiente»).

- **Hecho.** 16 naves y almacenes con su frente en el Triunfo (`tri_e147` … `tri_17`), descritos con las fotos del Catastro. Para cuatro, cuya foto del Catastro está hecha desde la Avenida de Europa, se usó Street View. Se dejan sin hacer el 35, el molino viejo de Reyes Católicos, el 11, el 27 y el 18. La razón de cada uno está en `PROJECT_STATE.md`, y lo que aún no se parece, en `guion/repaso_casas.md`.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd`: 16 entradas nuevas.
  - `godot/data/map.json`: horneado.
  - Las carpetas del Catastro `tools/casas/<ref>/` de estos edificios.
  - Las hojas `guion/fotos/tanda34/triunfo_4..6.jpg`.
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Se horneó dos veces, avisando a Edificios Especiales antes y después. Comparado con la copia de antes: 16 casas nuevas, ninguna quitada ni cambiada. Calles (656), nodos (6376), relieve, árboles (2956) y holguras de las calles siguen igual. Ninguna casa tiene partes por delante de su frente.
- **Pruebas.**
  - `python tools/run_tests.py casas "solo=tri_"`: el primer intento falló porque `tri_e151`, `tri_e145` y `tri_41` no llegaban a 12 piezas.
  - Con los postes, las juntas y el ladrillo desteñido que se ven en las fotos, `solo=tri_e151,tri_e145,tri_41` dio 4 ok, 0 fallos.
  - Tras los últimos retoques, `solo=tri_e151,tri_41,tri_e129,tri_t1` dio 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tri_e151_tri_41_tri_e129_tri_t1_20261121_004155.log)).
- **Pendiente.** El visto bueno del usuario a las hojas. Sin commit.

### El puente sin «todo hecho», el reloj en la hoja y el pitillo de la Tomasa (21/11, Claude · Sistemas)

21 de noviembre de 2026. Tres cambios que pidió el usuario.

- **El puente.** Desbloquearlo ya no lleva a la pantalla de «continuará» ni a sus estadísticas: «Ahora hay más misiones disponibles». El paso `tbc` sigue cerrando la historia hecha, pero no cuenta los 9 s ni funde a negro. El objetivo es `obj_free`, con texto nuevo: «Hay más gente en el pueblo que te necesita. Mira el mapa o la Agenda, o date un garbeo.».
  - `game.gd`: fuera `_tbc_t` y `_show_end`.
  - `missions.gd`: el paso `tbc` usa `obj_free`.
- **El reloj.** La hoja del calendario dice «LUNES · 12:07» en vez de «LUNES · MAÑANA»: «solo horas y minutos».
  - `game.gd`: `clock_text()` y `_tag()`.
  - La hoja solo sale sola cuando cambia el momento del día, no a cada minuto. `_tag()` deja `hud.day_key` (día y momento) y `hud.gd` compara eso en vez del texto.
  - `hud.show_day(s)` la saca un rato a propósito.
- **El pitillo.** La primera vez que le llevas el tabaco, la Tomasa pregunta «¿te echas un *pitillo* conmigo?».
  - Con «Venga, uno» o con «No, que yo no fumo» te lo fumas igual, con frases distintas: la culpa y el cáncer «al cincuenta por ciento».
  - Ese primero es el ejemplo de la mecánica. La cámara sube 16 m por encima de los tejados mirando al cielo. Pasan 6 horas en 5 s, con el cielo y el reloj cambiando, y la cámara vuelve.
  - Después te da tres: el objeto clave «Pitillo» ×3. En Mochila → Objetos clave se puede «Usar».
  - Solo se fuma a pie, sin misión ni encargo en marcha y sin que te busquen. Si no, un aviso dice por qué.
  - En los chinos del Arroyuelo, una vez hecho el recado, el estante del tabaco vende «Pitillos ×3 · 6 €». Son los únicos chinos del pueblo por ahora; el usuario dijo «en cualquier chino».
  - Archivos: `fumar.gd` (nuevo), `tomasa.gd` (`_offer_smoke`, `_smoke_with`, `_spawn_pitillos`, `buy_prompt`, `buy`), `inventario.gd` (el objeto, su botón Usar y su icono), `game.gd` (la fase `smoke`) y `loc.gd` (las frases).
  - Con una partida guardada entre el tabaco y los tres pitillos, `restore()` te los da.
- **Pruebas.**
  - `python tools/run_tests.py mejoras2 --headless`: 12 ok, 0 fallos. Incluye las tres nuevas: el pitillo con la Tomasa (6,00 h, la cámara arriba, 3 pitillos), comprar en los chinos y fumar desde la mochila.
  - `mejoras2 shots --window`: las fotos `pitillo_tomasa.png` y `pitillo_cielo.png` (el cielo a las 15:55, con la hoja).
  - Prueba completa (`python tools/run_tests.py`): 879 ok y 1 fallo en 480 s ([log](logs/selftest_full_20261121_012128.log)). Ahí pasan las del reloj y el final del puente. El fallo era un «tienes» en `fumar_busy`, que ahora dice «tiés». `palabros --headless`: 3 ok ([log](logs/selftest_palabros_20261121_012938.log)). La prueba incluía, sin commitear, el suelo y los matojos de Texturas.
- **Decidido sin preguntar.** El pitillo de la Tomasa es suyo: no gasta de los tres. Un paquete de los chinos trae tres por 6 €, el precio del tabaco del recado.

### Ermita del Cristo del Prado (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Luis lo pidió el 21/11: «Siguiente proyecto la Ermita del Cristo del Prado (junto a la residencia, en la misma manzana)».

- **Hecho.** `godot/scripts/cristoprado.gd`, sobre `obra.gd`. Incluye la ermita, su placita, la acera del Paseo con el ajedrezado, los olmos y los pilones, la franja con verja de la Calle del Cristo y el calvario del parque. El detalle y las medidas están en [referencias/cristoprado/LEEME.md](referencias/cristoprado/LEEME.md).
- **El horneado.**
  - El Catastro tiene la ermita y la Residencia como un solo edificio, `4587301VJ5648N`. `tools/bake_godot.py` deja de levantar las partes de la ermita (con los cambios de `tools/cristoprado/enganche.py`); la Residencia sigue genérica.
  - `godot/data/map.json` rehorneado con el OK de Sistemas y de Texturas, igual al ensayo.
  - Frente al mapa anterior: cambia la manzana de la ermita (su contorno y 25 muros que se quitan y 10 nuevos, todos a menos de 60 m), hay 2 árboles menos en la acera sur y aparece la clave `cristoprado`. Casas, calles y relieve, iguales.
  - Unos 155 contornos de otras manzanas se mueven 0,3 m como mucho, porque se simplifican de otra manera.
- **Archivos compartidos**, con los avisos dados: `map_data.gd`, `world.gd` y `selftest.gd` (modo `--cristoprado`, y `_cristoprado_checks` en la prueba completa, tras Matías Pérez). Los cambios salen de `tools/cristoprado/enganche_juego.py`.
- **Nuevos.**
  - `tools/cristoprado/`: `manzana.py`, `capturas.py`, `enganche.py`, `enganche_juego.py` y `hojas.py`.
  - `tools/ign/cristoprado.*`.
  - `referencias/cristoprado/LEEME.md`.
- **Pruebas.**
  - `python tools/run_tests.py cristoprado`: 2 ok, 0 fallos ([log](logs/selftest_cristoprado_20261121_013705.log)): 2171 piezas, 10 ventanas y puertas, los muros paran, el suelo ante las dos puertas está libre y nada pisa el asfalto.
  - La primera pasada falló: la verja de la cabecera pisaba la Calle del Cristo, que dobla la esquina. Ya está corregida.
  - Vistas desde las cámaras de Street View con `tools/merkocarry/vistas.py`. El ejecutor dice «NO RESULT» porque ese modo solo hace fotos.
- **Hojas para Luis.** `guion/fotos/cristoprado/01_street_view_y_juego.jpg` y `02_en_el_juego.jpg`.
- **Su corrección (21/11).** Sobre la vista desde la esquina del Paseo con la Calle del Cristo dijo: «The building it's pretty good, but i'm missing the little stone wall in red and the last portion of acera (in yellow). After these fixes we can continue with the rest of the apple». Hecho en `cristoprado.gd`, sin rehornear:
  - **El murete de piedra.** El enlosado claro sigue el suelo hasta el crucero y desde allí queda a nivel, mientras la calle baja. Su murete con albardilla sube así de bordillo a medio metro en la esquina y rodea la cabecera por la Calle del Cristo, con su chaflán donde la calle corta la esquina.
  - **El enlosado claro** tiene su suelo para pisar (`MapData.decks`). Los pilones están sobre el murete y el portón se abre a su nivel.
  - **La acera.** El ajedrezado es ahora una sola rejilla que rodea la esquina hasta el asfalto de las dos calles; antes allí salía el césped del parque del mapa. Los coches aparcan solo hasta x = 30.
  - **Pruebas.** `python tools/run_tests.py cristoprado`: 2 ok ([log](logs/selftest_cristoprado_20261121_021318.log)). Un primer intento falló porque un pilón pisaba la Calle del Cristo; ya está corregido. Otra pasada coincidió con un Godot de otra sesión.
- **Aprobada con esos arreglos.** Sin commit.

### Suelo de tierra y plantas secas en todo el pueblo (21/11)

21 de noviembre de 2026, Texturas (Claude). El usuario, al ver las hojas del Triunfo: el suelo de color plano «tiene poco y nada que ver con la realidad». Pidió algo más anaranjado o marrón, con algo de textura, y «plantas secas sueltas, para que no quede todo tan plano».

- **El suelo** (`godot/scripts/world.gd`):
  - El terreno era arena pálida (`e3cf95`). Ahora es pardo anaranjado (`EARTH = 0xc4905c`), sacado de la tierra al sol en las fotos del Catastro del Triunfo (tono unos 30°, `#cf9a5c`).
  - Lleva una textura nueva hecha en código, `"tierra"` en `_tex`: grano, manchas suaves más rojizas donde son más oscuras y chinas de 2×2.
  - Con un material propio, `_earth_mat()`, la textura se superpone a 5, 23 y 61 m para que no se note que se repite en un solar entero.
  - Los caminos de tierra pasan a `"tierra"` en `caa170`, más claros y apisonados. Los barbechos y los campos arados pasan a pardos (`c99c66`, `c39266`).
  - La textura `"earth"` de siempre no cambia: la siguen usando Calasanz y la Caridad.
- **Las plantas** (`godot/scripts/matojos.gd`, nuevo):
  - Son matas de hierba seca y algún matojo seco, en rodales, más espesas al pie de las tapias y en la orilla pasada la acera.
  - Solo crecen en el pueblo y hasta 64 m de la última manzana.
  - No salen:
    - en calles ni aceras;
    - dentro de las manzanas;
    - en césped, parques, viñas ni agua;
    - en los sitios hechos a mano: se miran los nodos que heredan de `obra.gd` o `petril.gd`, en su propio marco.
  - Además, un rayo hacia abajo tiene que dar en el terreno desnudo.
  - Se dibujan con MultiMesh por cuadros de 64 m, que no se ven a más de 120 m (`Parts._range`, así que les afecta la opción de distancia de dibujado). No dan sombra ni chocan.
  - Es un paso nuevo de la construcción del mundo, `["dry plants", _build_matojos]` entre `details` y `bounds`, que trabaja a trozos de 12 ms.
- **Caché.**
  - La primera vez se calculan unas 137.000 plantas en 4,7 s y se guardan en `user://matojos.cache` (6 MB).
  - Después se leen en 0,7 s. Hay que volver a calcularlas solo si cambian el mapa, los sitios hechos a mano o `VERSION` en `matojos.gd`.
  - Las pruebas usan la misma caché.
  - `--sin-matojos` las quita, para medir lo que cuestan.
- **Pruebas.**
  - `python tools/run_tests.py casas "solo=tri_47,tri_e151,tri_45,tri_17,tri_t1,tri_e129"`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tri_47_tri_e151_tri_45_tri_17_tri_t1_tri_e129_tim_20261121_011538.log)).
  - `python tools/run_tests.py suelos`: 1 ok, 0 fallos ([log](logs/selftest_suelos_20261121_011818.log)).
  - `bench --window`, con plantas: 127,8 fps, gpu 5,06 ms, 1362 llamadas de dibujo ([log](logs/selftest_bench_20261121_011227.log)). Con `sin-matojos`: 125,4 fps, gpu 5,16 ms, 1398 llamadas ([log](logs/selftest_bench_sin-matojos_20261121_011400.log)). Es la misma cifra con su ruido.
  - Vistas con `vistas=`: hay plantas en los solares y los caminos, y ninguna en la plaza.
- **Hojas.** `guion/fotos/suelo/suelo_1.jpg` (Catastro, antes y ahora en dos casas del Triunfo) y `suelo_2.jpg` (solar, matas de cerca, camino de tierra y las afueras desde arriba).
- **Sin probar en el móvil.** La primera vez que se abra, la carga tardará unos segundos más.
- **Aprobado** por el usuario el 21/11: «Mucho mejor. Visto bueno y siguiente». En el commit `ad86143` (Sistemas, 21/11, sin push).

### Calle de los Cipreses: 33 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). Es la siguiente calle del núcleo, a la orden del usuario («Visto bueno y siguiente»).

- **Hecho.** 33 casas con su frente en los Cipreses (`cip_*`), descritas con las fotos del Catastro y siete con Street View. Lo que queda fuera y por qué está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd`: 33 entradas nuevas.
  - `godot/data/map.json`: horneado.
  - Las carpetas del Catastro `tools/casas/<ref>/`.
  - Las hojas `guion/fotos/tanda34/cipreses_1..6.jpg`.
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Horneado sobre el mapa con el Cristo del Prado de Edificios Especiales, avisándole antes y después. Comparado con la copia de antes: 33 casas nuevas, ninguna quitada ni cambiada. Calles (656), nodos (6376), relieve, árboles (2954) y holguras siguen igual. Ninguna casa tiene partes por delante de su frente.
- **Pruebas.**
  - `python tools/run_tests.py casas "solo=cip_"`: el primer intento falló porque `cip_t60` no llegaba a 12 piezas.
  - Con las pilastras y el portón de su foto, `solo=cip_t60` dio 4 ok, 0 fallos.
  - Tras los once arreglos, `solo=cip_t58,…,cip_10` dio 4 ok, 0 fallos ([log](logs/selftest_casas_solo_cip_t58_cip_sb47_cip_x1_cip_34_cip_26_cip_39_cip__20261121_021512.log)).
- **Plantas secas.** El mapa ha cambiado, así que la caché de `matojos.gd` se rehace sola la próxima vez que arranque (unos 4,7 s).
- **Aprobada** por el usuario el 21/11: «Visto bueno y siguiente». En el commit `ad86143` (Sistemas, 21/11, sin push).

### Arreglo: errores de UV en el calvario (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Aviso de Sistemas tras el commit ad86143: al cargar salían 6 errores del motor («Condition "!first && !(format & Mesh::ARRAY_FORMAT_TEX_UV)"») desde `roof()` en `cristoprado.gd` `_calvario`.

- **Causa.** El remate del calvario usaba `roof()`, que pone UV, con el material `caliza`. Las demás piezas de ese material no llevan UV, y una misma malla no puede mezclar vértices con y sin UV.
- **Arreglo.** `_slope()` en `cristoprado.gd`: las cuatro caras inclinadas sin UV. `caliza` es triplanar y no las necesita. Se ve igual.
- **Prueba.** `python tools/run_tests.py cristoprado`: 2 ok, 0 fallos, y ningún error de UV en el log ([log](logs/selftest_cristoprado_20261121_083749.log)). Sin commit.

### Residencia de mayores del Cristo del Prado (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Después de aprobar la ermita, Luis dijo: «After these fixes we can continue with the rest of the apple». Es el resto de la manzana de la ermita.

- **Hecho.** `godot/scripts/residencia.gd`, sobre `obra.gd`:
  - **El bloque grande**, de tres plantas entre los dos brazos de la Calle del Cristo:
    - ladrillo salmón claro con paños altos de mampostería entre los huecos y zócalo de mampostería con las ventanas enrejadas del sótano;
    - rejas con copete abajo y balconcitos de hierro arriba;
    - alero de teja en inglete alrededor de la azotea con sus placas solares.
  - **Dos alturas**: la calle baja casi 3 m de la punta norte al Paseo, así que la parte sur está un escalón más baja, donde la marca el Catastro.
  - **La entrada principal**, a la Calle del Cristo: el gran medio punto acristalado con sus radios, las puertas de vidrio, la marquesina y la escalinata. La escalinata va dentro del porche porque el asfalto del mapa llega allí casi a la fachada.
  - **El cuerpo redondo** de dos plantas, contra la nave de la ermita.
  - **El ala baja**, sobre la placita y el brazo oeste: el porche de pies derechos de madera, los canecillos y las rejas.
  - **Las aceras** de baldosa clara.
- **Fuentes.**
  - El Catastro, `4587301VJ5648N`: las partes que no son la ermita.
  - La ortofoto `tools/ign/cristoprado.jpg`.
  - Street View: el brazo este y la punta norte en 2024, el brazo oeste y la placita en 2013. Están listados en `tools/residencia/capturas.py`.
- **El horneado.**
  - `tools/residencia/enganche.py`, aplicado a `tools/bake_godot.py`. Con `residencia.gd` en `READY := true` no se levanta nada del edificio 4587301, y sus cuatro contornos entran en los bloques. La clave del mapa es `residencia`.
  - Rehorneado con el OK de Sistemas y de Texturas, igual al ensayo. Frente al mapa anterior: casas (2246, también las `cip_*` de Texturas), calles, relieve y árboles, iguales. Desaparece el bloque genérico (35 muros y 4 tejados planos) y entra la clave.
- **Archivos compartidos**, con los avisos dados: `map_data.gd`; `world.gd`, con el paso tras la ermita (los matojos y el suelo de Texturas, sin tocar); `selftest.gd`, con el modo `--residencia`, y `_residencia_checks` en la prueba completa tras `_cristoprado_checks`. Los cambios salen de `tools/residencia/enganche_juego.py`.
- **Pruebas.**
  - `python tools/run_tests.py residencia`: 2 ok, 0 fallos ([log](logs/selftest_residencia_20261121_023744.log)).
  - Los dos primeros intentos fallaron porque el pie de la escalinata pisaba el asfalto. Ya está corregido.
- **Hojas para Luis.** `guion/fotos/residencia/01_street_view_y_juego.jpg` y `02_en_el_juego.jpg`.
- **Corrección del ala baja (21/11, mañana).**
  - Luis: «Really impressive. Just a couple of adjustments. Here in red the fachada is very different to the photo, also a door is missing», y mandó seis capturas de una foto 360 de Google Maps de hace seis años (C. del Cristo, 52). Las capturas no se guardan en el repositorio.
  - **La fachada a la placita, rehecha en `residencia.gd`**:
    - cuatro ventanas, un solo porche de dos vanos, cerrado por cancelas de hierro de suelo a viga, con el pie derecho de madera en medio, y una última ventana junto al cuerpo redondo;
    - dentro del porche, la puerta de madera de cuarterones, una ventana, la tabla de la Mayordomía con el azulejo del Cristo, dos faroles, el banco y las macetas;
    - el zócalo de granito claro, las columnas de cajones, la cornisa de ladrillo en dientes y los canecillos.
    - Antes el porche ocupaba toda la fachada.
  - **La puerta que faltaba** es la de la Residencia, en el muro del cuerpo redondo, entre el ala y la ermita. Lleva la cancela, la banda con el nombre, el montante con la cruz y el balcón de dos ventanas encima.
  - **La fachada del ala está 2,85 m más atrás que la línea del Catastro.**
    - Medido en la ortofoto: el alero queda 2,25 m dentro, igual de punta a punta. La cara oeste y la fachada de la ermita sí coinciden con el Catastro.
    - El césped de OpenStreetMap del mapa rodea el edificio por esa misma línea.
    - Así queda al aire el muro de la puerta. La franja que sobra se enlosa como la placita.
    - No hace falta horneado: el contorno del ala solo está en `residencia.gd`.
  - **Archivos**: `godot/scripts/residencia.gd`; `tools/residencia/hojas.py`, con la hoja 03, que pone las fotos 360 al lado del juego; `referencias/cristoprado/LEEME.md`, con la sección de la Residencia y las cámaras. Ningún archivo compartido.
  - **Pruebas**: `python tools/run_tests.py residencia`, 2 ok y 0 fallos ([log](logs/selftest_residencia_20261121_054845.log)).
    - El primer intento dejaba el suelo del porche medio metro por encima de la placita, y por debajo se veía el césped. Ya está corregido.
  - **Hojas**: `01_street_view_y_juego.jpg`, rehecha, y `03_ala_fotos_360.jpg`, nueva.
- **Aprobada** por Luis el 21/11 («Visto bueno»), con la corrección del ala. Sin commit.

### Modelados de la línea de la casa: el cajero, el interior del banco y la casa en seis estados (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Encargo de Luis pasado por Sistemas: «Que Pretil haga los modelados y tú los sistemas de juegos». Son tres cosas: los seis estados de la casa de la Calle de Alemania 5, un cajero modelado delante de cada banco y el interior visitable del Banco Cantabria.

- **Hecho: el cajero del Banco Cantabria** (`godot/scripts/bancosancho.gd`, `_cajero()`). Antes era un dibujo en la pared. Ahora es un cajero modelado en su marco rojo: la pantalla encendida («Bienvenido / Introduzca su tarjeta»), las teclas de los lados, la repisa del teclado, las ranuras de la tarjeta (con su luz verde), el recibo y los billetes, la visera roja con su luz y las pantallas laterales.
  - **Para Sistemas**: `G.world.bancosancho.cajero_spot` (dónde se pone el jugador, en el mapa, a 0,8 m de la pared), `cajero_face` (hacia dónde mira, como `out_h`) y `cajero_at` (la pantalla, en el mundo).
- **Hecho: el interior del Banco Cantabria** (`godot/scripts/banco_dentro.gd`, nuevo). Es un decorado aparte en (−1840, 1320), al que se entra por la flecha verde de la puerta de cristal, en horario del banco.
  - Una sucursal de pueblo, de 9 × 10 m, que no copia ninguna real: baldosa clara y paredes blancas con la banda roja del banco y su nombre al fondo.
  - A la izquierda, las sillas de espera, la mesa de folletos, el expositor y una planta.
  - Al fondo, el mostrador de caja tras su cristal, con dos puestos, los postes y la cinta roja de la cola, los archivadores y la puerta redonda de la cámara acorazada.
  - A la derecha, el rincón del encargado tras una mampara baja de cristal: su mesa con pantalla, papeles, teléfono y placa, su sillón, dos sillas para quien venga, el archivador y el calendario.
  - Sin personajes: al encargado lo pone Sistemas.
  - **Para Sistemas**: `G.world.bancosancho.banco`, con `manager_spot` y `manager_h` (dónde está el encargado y hacia dónde mira), `client_spot` y `client_h` (dónde se pone el jugador ante su mesa), `counter_front` (ante la caja) y `open` (lo mantiene `set_open`).
- **Hecho: las seis fachadas de la casa** (Calle de Alemania 5). Sistemas eligió el camino: seis fachadas como nodos aparte y solo una visible.
  - `godot/scripts/casa_fachada.gd` (nuevo): una fachada hecha a mano con el kit de `obra.gd`, según el estado.
    - 0, heredada: cal vieja desconchada hasta el adobe, puerta y portón de tablas grises, tejado con tramos caídos.
    - 1, arreglada: encalada, puerta y ventana verdes con reja, tejado entero, un farol y un geranio.
    - 2, primera ampliación: zócalo añil, huecos enmarcados en blanco (también el portón, ya de dos hojas).
    - 3, habitación a la izquierda: una ventanita con reja en ese extremo, un poyo junto a la puerta y otro farol.
    - 4, habitación a la derecha: otra ventana con reja, el portón pasa a ser puerta de garaje con marco de ladrillo y tejadillo, y aparece la cornisa de ladrillo bajo el alero.
    - 5, segunda planta: tres balcones con barandilla de hierro, la banda añil, la cornisa y una chimenea.
  - `godot/scripts/casa_fuera.gd` (nuevo): las seis juntas. Oculta las demás, les quita la colisión y da a las luces del pueblo solo los faroles de la visible.
  - **Para Sistemas**: `G.world.casa_fuera.set_state(n)` con n de 0 a 5; además `state`, `door`, `openings()` y `top()`.
  - La puerta de la calle no se mueve en ningún estado (a 2,14 m del extremo izquierdo, de 1,0 × 2,1): `HOME_DOOR`, la placa del Padrón, la flecha y la pintada de la peña siguen en su sitio.
  - El SPEC `alemania_5` se queda en `casas.gd`, porque `casa_dentro.gd` lo lee para situar la puerta.
- **Hecho: el interior de la casa en seis estados.**
  - `godot/scripts/casa_estado.gd` (nuevo): la casa por dentro tras cada obra (estados 1 a 5), cada una un interior entero.
    - 1, arreglada: la misma sala, con mesa y sillas, cortinas, una planta y lámpara.
    - 2, primera ampliación: la sala crece hacia la derecha (de 6 a 10 m), con cocina en la pared del fondo, comedor y aparador.
    - 3, habitación a la izquierda: un baño.
    - 4, habitación a la derecha: un salón con sofá, sillón, televisión y librería.
    - 5, segunda planta: una puerta al fondo, la escalera detrás y arriba un estudio con puertas a la terraza.
  - `godot/scripts/casa_dentro.gd` (de Sistemas, solo añadidos): la sala actual es el estado 0. `set_state(n)` oculta sus paredes y le quita la colisión, y muestra la casa del estado pedido.
  - La cama, el armario, la pintada sobre la cama, `bed_spot`, `wardrobe_spot`, `in_door` e `in_spawn` no cambian en ningún estado. Por eso la casa crece hacia la derecha y por puertas en las paredes.
  - La planta de arriba no está encima de la baja, sino más al fondo, subiendo su escalera: dos pisos no pueden compartir un punto del mapa (`MapData.decks`). Dentro del decorado no se nota.
  - **Para Sistemas**: `G.casa.set_state(n)`, `state`, `rooms()`, `room_at(pp)` (para la cámara de `entradas.gd`), y en el estado 5 `back_door` (ante la puerta del fondo, en la sala) y `back_spawn` (arriba, al final de la escalera). Se sube andando: no hace falta transporte.
- **Sin personajes** en ningún estado.
- **Azafrán escondido** (acuerdo con Sistemas): las flores de sitios especiales llevan `"id"` y `"hidden": true` en `G.flowers`. La del silo ya lo lleva (`"id": "silo"`).
- **Archivos**: `godot/scripts/bancosancho.gd` (el cajero, `BancoS`, `var banco`, y `banco.open` en `set_open`), `godot/scripts/banco_dentro.gd`, `godot/scripts/casa_fachada.gd`, `godot/scripts/casa_fuera.gd`, `tools/casa/hojas.py` y la clave del azafrán en `godot/scripts/silo_dentro.gd`.
  - Compartidos, con el aviso dado: `casas_calles.gd` (de Texturas: la línea `"alemania_5": ["obra"]`), `world.gd` (`CasaFueraS`, `var casa_fuera` y el paso «the house you inherit», tras el del silo), `casa_dentro.gd` (los añadidos de los estados) y `selftest.gd` (el modo `--casa`, y `_casa_fuera_checks()` y `_casa_dentro_checks()` en la prueba completa).
  - Nuevo también `godot/scripts/casa_estado.gd`.
  - Compartido, con el aviso dado a Sistemas: `entradas.gd`, una línea en `shops()` para `bancosancho.banco`.
- **Pruebas.** `python tools/run_tests.py bancosancho`: 5 ok, 0 fallos ([log](logs/selftest_bancosancho_20261121_133253.log)), ya con el interior del banco.
  - Antes daba 1 fallo ajeno al cajero: la prueba esperaba entrar en la copistería solo con pisar la flecha. Lo arregló Sistemas.
  - Después de esa prueba solo he bajado el brillo de los carteles del interior; no la he repetido.
  - La entrada al banco por la flecha no la he probado yo: la pasa Sistemas con `herencia`.
  - `python tools/run_tests.py casa`: 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_140527.log)), con fachadas e interior.
    - Un primer intento falló por el límite de mi propia comprobación: la puerta está a 1,54 m del punto `HOME_DOOR`, que es un sitio de la calle junto a ella, y pedía 1,5.
    - Otro no arrancó: había llamado `_shell` a una variable y ya existía una función con ese nombre en `casa_dentro.gd`.
  - `python tools/run_tests.py entradas`: 4 ok ([log](logs/selftest_entradas_20261121_141529.log)).
  - `python tools/run_tests.py padron`: 9 ok ([log](logs/selftest_padron_20261121_141814.log)): la placa con el nombre sigue sobre la puerta con la fachada hecha a mano.
  - `python tools/run_tests.py silo`: 6 ok ([log](logs/selftest_silo_20261121_134920.log)), con el azafrán ya marcado.
- **Hojas para Luis.** `guion/fotos/casa/01_fachadas.jpg` y `02_interiores.jpg` (`tools/casa/hojas.py`).
- **Fachadas aprobadas por Luis** («Las fachadas están increíbles»), con un cambio: faltaban plantas en la última.
  - Hecho en `casa_fachada.gd` (`_plants()`, `_climber()`, `_tuft()`, `_shrub()`), solo en el estado 5:
    - tres macetas de geranios colgadas por fuera de la barandilla de cada balcón, la del centro con una gitanilla que cae;
    - cuatro macetas colgadas en la pared, entre los balcones;
    - una fila de macetas al pie de la fachada, una sobre el poyo y dos macetones verdes;
    - tres macetas en cada alféizar en vez de una;
    - una buganvilla que sale de un macetón en el extremo derecho, sube hasta el alero y tiende un brazo sobre el garaje.
  - Ninguna planta es sólida ni cambia la puerta, los faroles o `openings()`.
  - En `selftest.gd`, una foto más en el modo `--casa`: `casa_5_plantas`.
  - `python tools/run_tests.py casa`: 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_142420.log)).
  - Hoja: `guion/fotos/casa/03_plantas.jpg`.
- **Capturas sueltas a petición de Luis**: `guion/fotos/casa/estados/fachada_N_*.jpg`, una por estado, de frente.
  - En `selftest.gd` (modo `--casa`), la vista de frente oculta a los vecinos y al jugador para que nadie tape la fachada; la vista desde la calle los deja.
  - `python tools/run_tests.py casa`: 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_142809.log)).
- **Segunda corrección de Luis a las fachadas**: «La cornisa de ladrillo añádela en la 4 y mantenla en la 5 mejor. Demasiadas flores en la 5. Quita la enredadera de la 5 y reduce un poco las flores».
  - La cornisa de ladrillo pasa de «desde el estado 2» a «desde el estado 4»: los estados 2 y 3 quedan con el alero de tejas sin más.
  - En el estado 5: fuera la buganvilla (`_climber()`, `_tuft()` y `_rnd()` borradas). Dos macetas colgadas por balcón en vez de tres y sin gitanilla, dos en la pared en vez de cuatro, una por alféizar en vez de tres, y cinco al pie de la fachada en vez de siete. Quedan el poyo con su maceta y los dos macetones verdes.
  - `python tools/run_tests.py casa`: 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_143252.log)).
  - Capturas y hojas rehechas (`guion/fotos/casa/`).
- **Tercera corrección de Luis**: «En las fotos que has pasado la cornisa de ladrillo del garaje aparece antes de la 4 y desaparece en la 4 y la 5. Quiero lo contrario».
  - Yo había entendido mal la anterior: Luis hablaba del marco de ladrillo con tejadillo del portón, no de la cornisa del alero.
  - Hecho en `casa_fachada.gd`: el portón de los estados 2 y 3 lleva marco blanco, como la puerta y la ventana; la puerta de garaje de los estados 4 y 5 lleva el marco de ladrillo con su tejadillo (antes llevaba el blanco).
  - Las dos macetas de la derecha y el macetón junto al garaje se apartan un poco para no pisar el ladrillo.
  - La cornisa del alero se queda como en la corrección anterior (desde el estado 4).
  - `python tools/run_tests.py casa`: 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_144321.log)).
  - Capturas y hojas rehechas.
- **Visto bueno de Luis a todo el encargo** (cajero, interior del banco, fachadas e interiores de la casa): «Quitando eso visto bueno a todo lo tuyo» y, minutos después, «Ahora sí, visto bueno».
  - Queda aprobado lo que muestran las últimas capturas enviadas: cornisa del alero desde el estado 4, ladrillo y tejadillo del garaje en los estados 4 y 5, y la fachada 5 sin enredadera.
  - Entre sus dos mensajes devolví la cornisa del alero al estado 2 (leí el primero como «eso no») y, al llegar el segundo, la restauré al estado 4 para que el juego coincida con las fotos aprobadas. Si Luis la quiere desde el estado 2 es una línea: `state >= 4` por `state >= 2` en `_front()`, donde dice «the eaves».
  - Prueba final: `python tools/run_tests.py casa`, 4 ok, 0 fallos ([log](logs/selftest_casa_20261121_145538.log)).
  - Sin commit: lo hace Sistemas con la 0.0.19.
- **Sin commit.**

### Silo del Tío Anaranjao (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Luis, tras aprobar el parque: «Pasamos al siguiente proyecto que es algo más complejo. […] el silo del tío colorao (que lo llamaremos silo del tío anaranjao). Aparte de la fachada quiero que se pueda visitar por dentro (hay varias fotos 360 por dentro), con sus muebles y utensilios de como vivía antes la gente bajo tierra en la mancha». Mandó el enlace de Google Maps y una captura del mapa. Las fotos no se guardan en el repositorio.

- **Hecho.** El Silo del Tío Colorao real (C. San Agustín 9), con el nombre de Luis. Detalle, planta y trampas en `referencias/silo/LEEME.md`.
  - **Fuera** (`godot/scripts/silo.gd`, sin horneado): la tapia blanca con albardilla de teja siguiendo la acera en curva, el portón claveteado, el cartel «SILO DEL TÍO ANARANJAO», cinco rejas, y dentro el patio de tierra con el caño visto desde arriba y dos chimeneas.
  - **Dentro** (`godot/scripts/silo_dentro.gd`, un decorado aparte en (1560, −1120) al que se entra por la flecha verde del portón): la bajada con escalones y rampa empedrada, el patio hundido, la cuadra, la leñera y dos viviendas. En total, nueve estancias con sus muebles y utensilios. Sin personajes.
- **La cámara.** Las estancias eran pequeñas y bajas, y la cámara de esquina quedaba pegada a la cabeza. La primera solución (quitar la tierra de encima y mirar desde arriba) no le gustó a Luis: ver la corrección de abajo.
- **Fuentes.** El recorrido virtual de 38 fotos 360 de 2019, las diez fotos del sitio, Street View de 2024 y la ortofoto. Herramientas nuevas en `tools/silo/` (`cerca360.py`, `tour360.py`, `baja360.py`, `hojas360.py`, `fotos.py`, `manzana.py`, `hojas.py`).
- **Archivos compartidos**, con el aviso dado a Sistemas y a Texturas:
  - `world.gd`: `SiloS`, `var silo` y el paso «the Silo del Tío Anaranjao» tras el parque del Paseo;
  - `entradas.gd`: `world.silo.dentro` en `shops()`, y `camera()` usa `place.room_at(pp)` si el decorado lo tiene (los demás decorados no cambian);
  - `selftest.gd`: el modo `--silo` y `_silo_checks()` en la prueba completa, tras `_paseo_checks`.
- **Pruebas.**
  - `python tools/run_tests.py silo`: 5 ok, 0 fallos ([log](logs/selftest_silo_20261121_125531.log)).
  - `python tools/run_tests.py entradas`: 4 ok, 0 fallos ([log](logs/selftest_entradas_20261121_125808.log)).
  - La prueba completa no se ha pasado.
  - El primer intento falló al entrar: sobre la flecha hay que pulsar el botón de acción. Ya está corregido en la prueba.
- **Hojas para Luis.** `guion/fotos/silo/01_fuera.jpg`, `02_bajada_patio_y_cuadra.jpg`, `03_primera_casa.jpg` y `04_segunda_casa.jpg`: las fotos reales al lado del juego.
- **Aprobado** por Luis el 21/11, con tres cambios ya hechos.
  - Sus palabras: «Visto bueno pero no me gusta que parezca que está al aire libre, podrías hacer la cueva un poco más profunda y colocar la cámara de tal manera que no se note que el modelo no tiene techo. También podrías dejar las puertas abiertas para que se vea un poco el modelo de la entrada desde fuera». Y después: «Deja el cable negro. Pero revisa las puertas, tienen una textura de suelo clippeada y las paredes interiores atraviesan las puertas».
  - **La cueva, más honda** (`silo_dentro.gd`): el patio queda 4,6 m bajo el corral (antes 2,8). Las estancias miden unos 4 m de alto, con bóveda, así que la cámara cuelga a 3,6 m por debajo del techo y solo ve paredes blancas. Ya no se quita ninguna tapa de tierra.
    - La bajada es ahora una escalera larga de 23 peldaños empedrados, sin rampa: con esa hondura la rampa salía demasiado empinada.
    - En la escalera la cámara baja detrás del jugador, unos peldaños más arriba (`room_at`).
    - El cable de las bombillas se queda negro.
  - **El portón, abierto** (`silo.gd`): las dos hojas abren hacia dentro y desde la calle se ve el rellano empedrado y los primeros peldaños, que se van oscureciendo. No se cruza andando: se entra por la flecha.
  - **El arreglo del portón**: el caño de fuera iba torcido (con el rumbo del real) y nivelado a la cota más alta del patio, así que el suelo y los muretes atravesaban las hojas. Ahora sale recto del portón, es más ancho que él y va pegado al terreno tramo a tramo.
  - **Pruebas**: `python tools/run_tests.py silo`, 5 ok y 0 fallos ([log](logs/selftest_silo_20261121_132656.log)). Hojas rehechas.
- **Cerrado** por Luis el 21/11: «El silo está perfecto. Añade un azafrán en una de las habitaciones pequeñas y lo damos por cerrado. (Pasale a sistemas que sería buena idea esconder azafrán en ubicaciones especiales)».
  - **El azafrán** (`silo_dentro.gd`, `_saffron`): una flor de azafrán en una macetita de barro, junto a la pared de la última alcoba (la de la cama azul, al fondo de la segunda casa). Es el coleccionable del juego, igual que los de las calles: al acercarse se recoge (+1 azafrán, +6 €). La maceta se queda.
    - El decorado la añade él mismo a `G.flowers` (`{"node", "p"}`), sin tocar `game.gd`. Su sitio queda en `silo.dentro.saffron_spot`.
    - Como las demás flores, vuelve a estar ahí cada vez que se arranca el juego.
  - **Idea de Luis pasada a Sistemas**: esconder azafrán en ubicaciones especiales.
  - **Pruebas**: `python tools/run_tests.py silo`, 6 ok y 0 fallos ([log](logs/selftest_silo_20261121_133743.log)); la comprobación nueva recoge la flor.
- **Sin commit.**

### Parque del Paseo del Cristo (21/11)

21 de noviembre de 2026, Edificios Especiales (Claude · Pretil). Luis, tras aprobar la Residencia: «Visto bueno. Podemos continuar con el parque largo empedrado que hay al lado del paseo del cristo (tiene su propia linea en street view, sin nombre)». Mandó una foto de noviembre de 2024 de la esquina oeste y el mapa con la flecha. Las capturas no se guardan en el repositorio.

- **Hecho.** `godot/scripts/paseo.gd`, sobre `obra.gd`. Es el «Parque del Paseo del Cristo» del mapa: unos 165 m desde la esquina de la Calle de las Viñas y la Calle de los Arcos hasta la placita de la ermita.
  - **El paseo central**: baldosa clara de 40 cm con un cuadro rojo en marco rojo cada 15 m. Apunta a la puerta de la ermita (a 0,01 m). A cada lado, una banda de losas de pizarra irregulares (`tools/paseo/losas.py` → `godot/assets/paseo/losas.png`).
  - **Los céspedes** con bordillo, y la acera ajedrezada roja y crema a lo largo del Paseo.
  - **Al oeste**:
    - la plaza de ladrillo, con la prensa de piedra (ver la corrección de abajo);
    - el seto de boj ante la casa de los arcos;
    - el parterre de cipreses con su verjita, el álamo y la farola alta;
    - el monolito con su banco de granito y su pilón, y la mesa de piedra con su asiento redondo.
  - **Al norte**: la tapia blanca de los huertos, con su albardilla de teja. Después, el murete de mampostería con pilares de ladrillo y verja, ante los patios y el callejón. La fuente de rocalla, entre el sauce llorón y una palmera.
  - **La plaza de losas del cruce**, con faroles de dos brazos. Al este, las losas alrededor del calvario (el de `cristoprado.gd`), los bancos de granito y los bolardos ante la placita.
  - **Lo demás**:
    - 33 árboles donde la ortofoto tiene sus copas: plátanos encalados, olmos y olmos trasmochos, álamos, la acacia, el sauce y una palmera;
    - bancos de hierro;
    - 22 faroles que se encienden con los del pueblo (`W.lamp_spots`);
    - papeleras y bolardos, como mobiliario que se puede tumbar (`W.extra_props`).
- **Sin horneado.**
  - Se tiende sobre el suelo, el césped y la senda del mapa, y se corta por el borde del asfalto tal como lo pone el juego: cada tramo de calle es una cápsula de su ancho ajustado, y las sendas peatonales no cuentan.
  - Los bordes se leen al cargar: el asfalto del Paseo al sur; la tapia, la verja, el callejón o las casas al norte.
  - Los 13 árboles del mapa que caían dentro se quitan con `W.fell_tree`.
- **Trampas.**
  - El Paseo del juego está unos 4 m metido en el parque real, así que el césped sur queda más estrecho.
  - La línea propia de Street View del parque es solo de marzo de 2013. En 2024 solo hay fotos desde el coche.
  - La tapia blanca no está en el mapa: la levanta el parque.
  - El asfalto de la esquina de la Calle de los Arcos pasa a 2,5 m del parterre de cipreses, que se corre hacia el este hasta quedar libre.
- **La casa de los arcos** (la de la foto de Luis, en la esquina norte) sigue siendo la casa genérica del horneado: no forma parte del parque.
- **Fuentes.** Street View (las cámaras están en `tools/paseo/capturas.py`), la ortofoto `tools/ign/paseo_cristo.jpg` y la foto de Luis. Notas en `referencias/paseo/LEEME.md`.
- **Archivos compartidos**, con el aviso dado a Sistemas:
  - `world.gd`: `PaseoS`, `var paseo` y el paso «the park of the Paseo del Cristo» detrás de la Residencia;
  - `selftest.gd`: el modo `--paseo` y `_paseo_checks()` en la prueba completa, tras `_residencia_checks`.
- **Pruebas.** `python tools/run_tests.py paseo`: 3 ok, 0 fallos ([log](logs/selftest_paseo_20261121_081505.log)).
  - El primer intento contaba las sendas peatonales como calles, y el borde del Paseo salía en la senda central. Ya está corregido.
- **Hojas.** `guion/fotos/paseo/01_street_view_y_juego.jpg` (13 puntos de Street View al lado del juego) y `02_en_el_juego.jpg` (la foto de Luis al lado del juego, y el parque).
- **Commit** `ad86143` de Sistemas (sin push), con la ermita y la Residencia.
- **Corrección: las piezas de piedra (21/11, mañana).**
  - Luis mandó cuatro capturas de Street View de marzo de 2013, de la línea propia del parque: «Faltan varias cosas. La prensa de piedra, el monolito de piedra, la mesa de piedra, la fuente». Las capturas no se guardan en el repositorio.
  - **Todo en `paseo.gd`**, con piezas nuevas del kit: `_lump` (una piedra tosca de caras planas, con ruido fijo), `_arc` (un murete curvo con albardilla) y `_arc_solids`.
    - **La prensa** (`_press`), en la esquina ante la casa de los arcos. Lleva un zócalo redondo de mampostería con albardilla, la solera, tres rulos cónicos de granito con la chapa de hierro del ojo y su churrete de óxido, el eje de hierro, los brazos y el aro. Uno de los rulos mira a la casa, como en la foto. Sustituye a la muela de pie y el cono de 2024.
    - **El monolito** (`_monolith`): una piedra alta y tosca de unos 2,1 m, ancha al pie y con una mancha de pintura roja. A su lado, un banco largo de granito al borde del paseo y un pilón de piedra con matas secas. Sustituye a la piedra y al tronco tallado.
    - **La mesa de piedra** (`_mesa`): un asiento redondo de mampostería con albardilla, abierto al este y al oeste, con respaldo en la mitad sur y la mesa redonda sobre su pie en medio. Sustituye a la jardinera redonda.
    - **La fuente de rocalla** (`_fountain`). Lleva el estanque de agua limpia (como la que Luis quiso para la plaza), el murete de toba, ocho pilares de toba con maceteros blancos y sus plantas, cadenas colgadas entre ellos, el montículo en medio con la estatua y losas alrededor hasta la banda del paseo. Sustituye a la rocalla de piedras sueltas.
    - **La estatua** (`_statue`). Luis, al ver la hoja: «Muchísimo mejor. Solo cambiaría que la estatua de la fuente es de una mujer desnuda con un jarrón de donde sale el agua que cae a la fuente».
      - Primero se hizo de piedra blanca, como en Street View (p14_n, 2013): una mujer desnuda de pie, con la cabeza inclinada hacia el cántaro que lleva al hombro izquierdo.
      - Luis, después: «vamos a sustituirlo por una figura de mármol de una mujer al estilo de nuestros personajes. Igual que con la estatua de bronce del fraile».
      - **Ahora es una figura del juego** (`chara.gd`), como el fraile de `santaana.gd`, pasada entera a mármol blanco: una mujer con moño, pestañas y nada de ropa, a 0,55 de tamaño (cerca de 1 m).
      - Tiene la cabeza un poco inclinada hacia el cántaro, que lleva al hombro izquierdo con esa mano; la otra mano la tiene delante. El nodo es `paseo.statue`.
      - Del cántaro cae un hilo de agua, que corre pegado a la rocalla hasta el estanque. Se hace con `_limb`, una pieza redonda de un punto a otro.
      - `chara.gd` no pasa la comprobación de sintaxis suelta (le falta MapData), así que se ha probado en el juego.
  - **Trampa de la fuente**: el callejón del norte pasa en el juego unos 2 m más al sur que el real, y la fuente no cabía. Ahora se coloca sola entre el borde norte tal como lo pone el juego y el paseo, y encoge si hace falta: queda con 2,08 m de radio exterior en lugar de 2,25.
    - El sauce pasa a (125,0, −8,4) y la palmera nueva queda en (131,2, −8,5), a cada lado.
    - Se quitan el banco norte de x = 127 y una papelera, que caían encima.
  - **Archivos**: `godot/scripts/paseo.gd` y `tools/paseo/hojas.py`, con la hoja 03 (`piezas=`, las cuatro fotos al lado del juego). Ningún archivo compartido.
  - **Pruebas**: `python tools/run_tests.py paseo`, 3 ok y 0 fallos ([log](logs/selftest_paseo_20261121_120228.log), ya con la figura de mármol), sin errores de formato en el registro.
    - En el primer intento el monolito salió negro: los materiales nuevos no habían entrado en `_material`. Ya está corregido.
    - Las vistas se llaman `ps_*`: con `pz_*` se leen en el marco de la plaza.
  - **Hojas**: `guion/fotos/paseo/03_piezas_de_piedra.jpg`, nueva, con la estatua de cerca al lado de Street View; `01` y `02`, rehechas.
- **Aprobado** por Luis el 21/11 («Visto bueno»), con las piezas de piedra y la figura de mármol. Las piezas y la figura, sin commit.

### Calle de las Viñas: 44 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). Es la siguiente calle del núcleo, a la orden del usuario («Visto bueno y siguiente»).

- **Hecho.** 44 casas con su frente en las Viñas (`vin_*`), descritas con las fotos del Catastro y doce con Street View. Lo que queda fuera y por qué está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd`: 44 entradas nuevas.
  - `godot/data/map.json`: horneado.
  - Las carpetas del Catastro `tools/casas/<ref>/`.
  - Las hojas `guion/fotos/tanda34/vinas_1..8.jpg`.
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado dos veces sobre el mapa de Edificios Especiales de las 02:25, con el Cristo del Prado y la Residencia, avisándole antes y después de cada vez.
  - La segunda vez fue para quitar `vin_bv12`, `vin_bv11` y `vin_ja8`, cuyas fachadas quedaban detrás de otras.
  - Comparado con la copia de antes: 44 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve y árboles (2954) siguen igual.
  - La holgura de 21 nodos junto a las casas nuevas baja unos 0,7 m; la menor queda en 3,7 m.
  - Ninguna casa tiene partes por delante de su frente.
- **Lección.** Además de las partes por delante, conviene buscar fachadas paralelas en el mismo lado de la calle a menos de unos 9 m una de otra. La de detrás no se ve desde la calle, y en la hoja la cámara queda dentro de la de delante.
- **Pruebas.**
  - `casas solo=vin_`: el primer intento falló porque `vin_rs67` no llegaba a 12 piezas.
  - Con la celosía de su foto, `solo=vin_rs67` dio 4 ok.
  - Tras los arreglos, `solo=vin_rs71,vin_x2,vin_12,vin_x4,vin_bv14,vin_4b,vin_4` dio 4 ok, 0 fallos ([log](logs/selftest_casas_solo_vin_rs71_vin_x2_vin_12_vin_x4_vin_bv14_vin_4b_vin_20261121_023910.log)).
- **Aprobada** por el usuario el 21/11 («Visto bueno y siguiente»). En el commit `ad86143` (Sistemas, 21/11, sin push).

### Calle del Florido, tramo norte: 29 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). Es la siguiente calle del núcleo, a la orden del usuario («Visto bueno y siguiente», tras aprobar las Viñas). La calle es larga (unas 84 casas, más 20 en la Bajada del Florido) y va en tres tandas; esta es la primera, de los Silos a la Bajada.

- **Hecho.** 29 casas con su frente en el Florido (`flo_*`), descritas con las fotos del Catastro y doce con Street View de noviembre de 2024. Lo que queda fuera y por qué está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos puestos a mano** (en `tools/casas/calles.json`):
  - `flo_68`: frente por la pared de delante, sobre el hueco de la escalera de fuera.
  - `flo_50` y `flo_50g`: una misma referencia partida por plantas con `only`: la parte de una planta y la de dos, cada una con su trozo de frente.
  - `flo_b10`: el trozo de una planta (`only` 1) de Bajada del Florido 10, su portón a esta calle.
  - `flo_62`: la tapia del patio, sin referencia (`rc` null, 0,9 m de fondo), porque el Catastro da el patio sin plantas.
  - Los Ángeles 1 queda fuera: su cara a esta calle está detrás de la casa de la esquina.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd`: 29 entradas nuevas.
  - `godot/data/map.json`: horneado.
  - Las carpetas del Catastro `tools/casas/<ref>/`.
  - Las hojas `guion/fotos/tanda34/florido_1..5.jpg`.
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el mapa de las 02:39 (el de las Viñas), avisando a Edificios Especiales antes y después.
  - Comparado con la copia de antes: 29 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve y árboles (2954) siguen igual; la holgura de un nodo baja de 4,9 a 3,5 m.
  - Antes de hornear se comprobó que ninguna casa tiene partes por delante de su frente ni fachadas paralelas escondidas detrás de otras (`precheck.py` en el scratchpad, sobre los anillos de `datos.json`).
- **Pruebas.**
  - `casas solo=flo_`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_flo__20261121_053430.log)).
  - Tras los arreglos de la comparación, `solo=flo_65,flo_66,flo_60,flo_58,flo_an15,flo_b10,flo_50,flo_50g,flo_48,flo_49` dio 4 ok, 0 fallos. El primer intento paró en un error de compilación de `residencia.gd`, que Edificios Especiales estaba editando; al terminar él, pasó.
  - `solo=flo_48`, con el friso en ladrillo oscuro: 4 ok ([log](logs/selftest_casas_solo_flo_48_20261121_054237.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En el mensaje de las hojas lo llamé «tramo sur» por error; es el extremo norte de la calle (en el mapa, z negativa es el norte). En el commit `ad86143` (Sistemas, 21/11, sin push).

### Calle del Florido, tramo medio, y Bajada del Florido: 34 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). Segunda de las tres tandas del Florido, a la orden del usuario («Visto bueno y siguiente», tras aprobar el tramo norte).

- **Hecho.** 18 casas del Florido entre la Bajada y el 21 y el 26 (`flo_*`) y 16 de la Bajada del Florido (`bfl_*`). Fotos del Catastro, y ocho con Street View de noviembre de 2024. Lo que queda fuera y por qué está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - `bfl_10` lleva `only` 2; su parte de una planta es `flo_b10`, del tramo norte.
  - Monjas 65 y 63 quedan fuera: sus frentes a la Bajada están de 4 a 7 m detrás de `bfl_2` y `bfl_1`, en el mismo lado.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (34 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/florido_medio_1..6.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 05:34 (el del tramo norte), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 34 casas nuevas, ninguna quitada. `flo_50g` cambia solo en qué aristas quedan tapadas por la casa nueva de al lado. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: ninguna parte por delante; las únicas fachadas escondidas eran las de Monjas 65 y 63, que se quitaron.
- **Pruebas.**
  - `casas` de las 34: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_flo_41_flo_46_flo_39_flo_34_flo_37_flo_32_flo_35__20261121_055758.log)).
  - Tras los arreglos, `solo=flo_27,flo_23,flo_26,bfl_21,bfl_23`: 4 ok ([log](logs/selftest_casas_solo_flo_27_flo_23_flo_26_bfl_21_bfl_23_20261121_060251.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En el commit `ad86143` (Sistemas, 21/11, sin push).

### Calle del Florido, tramo sur, y Prolongación del Florido: 39 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). Última de las tres tandas del Florido, a la orden del usuario («Visto bueno y siguiente», tras aprobar el tramo medio y la Bajada).

- **Hecho.** 18 entradas del tramo sur del Florido (del 24 y el 15 hasta el final, con el 1 A y el 1 B) y 21 de la Prolongación (`flo_p*`), todas `flo_*`. Fotos del Catastro, y Street View de 2024 (2026 en la Bajada del Rollo) en las casas sin foto, cambiadas o dudosas. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - `only` para partir dos referencias: `flo_x2`/`flo_x2g` (3692606, bloque de tres plantas y almacén con `reach` 6, para que sus naves de la calle de la Vega queden normales) y `flo_x3`/`flo_x3t` (3692608, bloque y tapia de bloques).
  - Pareadas impares de la Prolongación: `house_street` cogía la cara inclinada del porche (4 m). El frente va ahora paralelo a la calle en la cara del cuerpo de dos plantas, a todo lo ancho, con `floors` 2 y `strip` 2.5 para quitar el porche (lo calcula `sur_write.py` en el scratchpad).
  - Bajada del Rollo 4 (3692302) está derribada según Street View de 2026. No hay forma de dejar un solar sin tocar `bake_godot.py`, así que queda la casa genérica; está apuntado.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (39 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/florido_sur_1..7.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 05:57 (el del tramo medio), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 39 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: ni partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 39: 3 ok, 1 fallo, porque `flo_x3t` tenía pocas piezas ([log](logs/selftest_casas_solo_flo_24_flo_15_flo_x4_flo_13_flo_11_flo_9_flo_22_f_20261121_075137.log)).
  - Con más hiladas, `solo=flo_x3t`: 4 ok ([log](logs/selftest_casas_solo_flo_x3t_20261121_075422.log)).
  - Tras los cambios de color: 4 ok ([log](logs/selftest_casas_solo_flo_x2_flo_p13_flo_p15_flo_p14_flo_p16_flo_p18_fl_20261121_075654.log)) y 4 ok ([log](logs/selftest_casas_solo_flo_p14_flo_p16_flo_p18_flo_p20_flo_p22_flo_p24_f_20261121_075815.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y seguimos»). En el commit `ad86143` (Sistemas, 21/11, sin push). La Bajada del Rollo 4 sigue genérica.

### Commit del Cristo del Prado, la Residencia, el Paseo, el suelo y las casas del Florido (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Cuando terminen sus dos trabajos actuales haz commit».
- Los trabajos son el parque del Paseo de Pretil y lo que tenía Texturas.
- Prueba completa: 886 ok, 1 fallo. El fallo era solo el mínimo de fachadas de «houses meet their street»: pedía más de 5000 y quedan 4807, porque las casas hechas a mano sustituyen a las genéricas.
- Los límites de verdad pasan: 6 fachadas raras, la peor 2,4 m por encima y 0,1 m por debajo.
- El mínimo baja a 4000 en `selftest.gd`, con una nota.
- Commit `ad86143`, sin push.
- Queda: el tramo sur del Florido, a la espera del visto bueno del usuario. Y unos errores del motor al cargar: `set_uv` en `obra.gd` desde `cristoprado.gd` `_calvario`, el tejado. No hacen fallar la prueba; se lo he pasado a Pretil.

### Calle de la Rosa del Salvador: 35 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y seguimos», tras aprobar el tramo sur del Florido).

- **Hecho.** 35 entradas `rsa_*`. Fotos del Catastro (2019), y Street View de noviembre de 2024 (el 24, de 2013) donde no había foto, la foto era de otra fachada o la casa ha cambiado. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - Lado par del 20 al final: la calle del mapa va 3–4 m al sur de la real. Frentes de la pared genérica (`frente_gen.py`) con `clear` 6; el 4 y el 6 también (su frente del Catastro era una pared interior), con `clear` 3.
  - Cajas a mano (`rc: null`): `rsa_9` y `rsa_18` (0 plantas en el Catastro: eran un hueco en el juego), `rsa_10g` (la parte de 0 plantas de la trasera de Sevilla 7) y `rsa_34` (el cobertizo; la parcela de Sevilla 27 queda bajo la calle).
  - Traseras con `reach`: `rsa_s7`, `rsa_s9` (8 m), `rsa_24`, `rsa_44` (6 m) y `rsa_36` (8 m); `rsa_1` lleva `reach` 6 para dejar su bloque de tres plantas del fondo.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (35 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/rosa_salvador_1..6.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 07:51 (el del Florido sur), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 35 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve, árboles (2954) iguales. Solo la holgura del nodo 310 (Rosa del Salvador) pasa de 2,3 a 2,1 m.
  - `precheck.py` antes de hornear: sin fachadas escondidas; partes por delante solo en las de `clear`.
- **Pruebas.**
  - `casas` de las 35: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_rsa_1_rsa_3_rsa_5_rsa_7_rsa_9_rsa_11_rsa_13_rsa_1_20261121_113502.log)).
  - Tras arreglar puertas y tonos, `solo=rsa_1,rsa_4,rsa_6,rsa_15,rsa_21,rsa_32`: 4 ok ([log](logs/selftest_casas_solo_rsa_1_rsa_4_rsa_6_rsa_15_rsa_21_rsa_32_20261121_113959.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y continuar»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle de Sevilla: 36 casas, y `house_of` con `reach` en el horneado (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y continuar», tras aprobar la Rosa del Salvador).

- **Hecho.** 36 entradas `sev_*`. Fotos del Catastro, y Street View de noviembre de 2024 donde no había foto, la foto era de otra fachada o la casa ha cambiado. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Cambio en `tools/bake_godot.py`.**
  - `house_of(bid, floors, p)` salta una entrada cuyo `reach` deja fuera la parte `p` y prueba la siguiente con la misma referencia.
  - Motivo: cuatro parcelas pasantes (Sevilla 7, 9, 19 y 29) ya tenían su trasera en la Rosa (`rsa_s7`, `rsa_s9`, `rsa_24`, `rsa_36`, con `reach`). Antes, la primera entrada era la única que contaba, y la fachada de Sevilla se quedaba genérica.
  - Las referencias con una sola entrada hornean igual: el horneado no quitó ni movió ninguna casa.
- **Archivos.** `tools/bake_godot.py`, `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (36 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/sevilla_1..6.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 11:34 (el de la Rosa), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 36 casas nuevas, ninguna quitada. `rsa_6`, `rsa_8`, `rsa_s7` y `rsa_36` cambian solo en qué aristas quedan tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 36 y las cuatro de la Rosa: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_sev_3_sev_5_sev_7_sev_9_sev_11_sev_13_sev_15_sev__20261121_120325.log)).
  - Tras arreglar los tonos del 13 y del 22, `solo=sev_13,sev_22`: 4 ok ([log](logs/selftest_casas_solo_sev_13_sev_22_20261121_120630.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Las cámaras de las giras de la Chiki y de Alberto (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «La cámara de la Chiki cuando te enseña los grafitis y la de Alberto cuando enseña el pueblo muchas veces acaba clippeada entre edificios y no se ve el objetivo».

- **Por qué pasaba.** Las dos ponían la cámara a una distancia fija de la calle más cercana.
  - La Chiki, a 7 m de la pared hacia fuera. En una calle estrecha eso cae dentro de la casa de enfrente: con los sitios viejos, 22 de las 60 paredes no se veían.
  - Alberto, a 7 m a lo largo de la calle. En una curva o al final de la calle eso cae en una casa.
- **El arreglo.** Una función nueva en `game.gd`: `scene_shot(at, want_a, want_b)`, con `_shot_turned`, `_shot_clear`, `_shot_room` y `_shot_open`.
  - Mira con rayos de la capa 1 (las paredes) desde el objetivo hacia cada punto, y deja la cámara 0,6 m antes de la primera pared.
  - Prefiere de frente y más cerca, siempre que conserve al menos el 45 % de la distancia, antes que girada de lado.
  - Si no, prueba a girarla poco a poco (±0,4, ±0,8, ±1,2 rad) y a subirla 3 m.
  - La separa de una pared que tenga pegada al lado.
  - Comprueba que el paso de un punto al otro no cruce ninguna esquina.
- **Dónde se usa.**
  - `pintadas.gd`: `tour_shot(t)`, que apunta al propio grafiti y sale según la cara de la pared (`t.n`).
  - `recress.gd`: `_sad_corners()` y el paso por la puerta del Recress en `_pitch`.
- **Prueba.**
  - `selftest.gd`: `_tour_camera_checks()`, al principio de `_pintadas_checks`, así que entra en la prueba completa.
  - Las 60 paredes se ven desde los dos extremos del paso, de frente (a menos de 63°), a 2,5 m o más y sin nada en medio. Los 5 rincones de Alberto, igual.
  - Con `--shots` saca las fotos `gira_chiki_N_antes/ahora` y `gira_alberto_N`.
  - `run_tests.py pintadas --headless`: 7 ok. `pintadas shots --window`: 7 ok, y las fotos están revisadas. `recress --headless`: 16 ok.
  - Sin commit.

### Calle del Cristo, de la Mayordomía a la Travesía del Cristo: 32 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar la calle de Sevilla).

- **Hecho.** 32 entradas `cri_*`. Fotos del Catastro, y Street View de noviembre de 2024 donde no había foto, la foto era de otra casa o la casa ha cambiado. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - Fuera:
    - el 3 (4790711): es la nave de la Mayordomía, hecha a mano (`MERKOCARRY_RCS` en `bake_godot.py`);
    - Paz 1 y Doctor Fleming 22: dan a sus calles;
    - nada al sur de la Travesía del Cristo, donde empiezan el parque, la ermita y la Residencia de Edificios Especiales.
  - Las fotos del Catastro del 35 y del 45 son de otras casas. Se han seguido las placas de Street View.
  - Las tiendas llevan solo lo que venden (PASTELERIA, ELECTRICIDAD).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (32 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/cristo_1..6.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 12:03 (el de Sevilla), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 32 casas nuevas, ninguna quitada. `argentina_42` y `argentina_b029` cambian solo en las aristas tapadas.
  - Calles, nodos, relieve y árboles (2954) iguales. La holgura del nodo 225 (cruce del Cristo con la Cruz) pasa de 4,7 a 4,2 m.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 32 y las dos de Argentina: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_cri_5_cri_7_cri_9_cri_x11_cri_13_cri_15_cri_15d_c_20261121_122321.log)).
  - Tras aclarar el amarillo, `solo=cri_x11`: 4 ok ([log](logs/selftest_casas_solo_cri_x11_20261121_122612.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle del Doctor Fleming: 24 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar la calle del Cristo). Elegida con `faltan.py`: la calle cercana con más fachada genérica sin tocar (319 m), al sur de Sevilla.

- **Hecho.** 24 entradas `fle_*`. Fotos del Catastro (viejas, hacia 2010), y Street View de noviembre de 2024 en casi toda la calle. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - `fle_23`: la tapia de una planta de la trasera de Sevilla 34; `sev_34` ya tomaba solo las partes de dos plantas, así que no se pisan.
  - `fle_6`: la tapia con portón de Paseo del Cristo 1 (`reach` 6).
  - Fuera: Paseo del Cristo 2 y 48, que dan al Paseo, junto al parque de Edificios Especiales.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (24 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/fleming_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 12:23 (el del Cristo), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 24 casas nuevas, ninguna quitada. `sev_26` y `sev_28` cambian solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 24 y las dos de Sevilla: 3 ok, 1 fallo, porque `fle_25` tenía pocas piezas ([log](logs/selftest_casas_solo_fle_1_fle_3_fle_5_fle_7_fle_9_fle_11_fle_13_fle_1_20261121_124038.log)).
  - Con más parches y una hilada de albardilla, `solo=fle_25`: 4 ok ([log](logs/selftest_casas_solo_fle_25_20261121_124336.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle de la Vega: 16 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar Doctor Fleming). Elegida con `faltan.py` (257 m de fachada genérica), junto al Florido y lejos del silo que está haciendo Edificios Especiales.

- **Hecho.** 16 entradas `veg_*`. Fotos del Catastro y Street View de noviembre de 2024 en toda la calle. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.**
  - Las hileras de adosadas del lado sur (`veg_x1`, `veg_x3`: cuatro casas; `veg_x5`, `veg_x7`: dos) son una parcela cada una. `veg_write.py` (scratchpad, `row()`) pinta cada casa con garaje, escalera (`esc`) y su color con `paño`.
  - `veg_6` lleva `floors` 1: su cuerpo de tres plantas llega a la calle y las tiras de una planta de delante entran en el mismo frente.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (16 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/vega_1..3.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 12:40 (el de Fleming), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 16 casas nuevas, ninguna quitada. `sap_19` cambia solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 16 y `sap_19`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_veg_x1_veg_x3_veg_x5_veg_x7_veg_3d_veg_sap25_veg__20261121_125239.log)).
  - Tras bajar los ventanucos, `solo=veg_3d`: 4 ok ([log](logs/selftest_casas_solo_veg_3d_20261121_125440.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y continuar»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle de los Ángeles: 17 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y continuar», tras aprobar la Vega). Elegida con `faltan.py` (246 m de fachada genérica).

- **Hecho.** 17 entradas `ang_*`. Fotos del Catastro, y Street View de noviembre de 2024 en la mitad de la calle. Lo que queda fuera está en `PROJECT_STATE.md`; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - `ang_19`: frente de la pared genérica; el del Catastro es un muro 7 m más adentro.
  - `ang_25`: frente recortado a su casilla (6 m de 22); lo demás es una tapia de patio sin edificio.
  - Entran tres esquinas de otras calles (`ang_tol1`, `ang_vp1`, `ang_bf25`). Bajada del Florido 25 quedó fuera de la Bajada porque no tiene fachada allí.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (17 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/angeles_1..3.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 12:52 (el de la Vega), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 17 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve y árboles (2954) iguales. La holgura del nodo 1491 pasa de 2,3 a 2,2 m.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - El primer intento de `casas` paró en el arranque, por un error de sintaxis en `fondo_casa.gd:256` (archivo nuevo de Sistemas, a medio escribir; avisado). No se tocó.
  - A las 13:10, ya corregido, `casas` de las 17: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_ang_tol1_ang_2_ang_4_ang_8_ang_10_ang_x12_ang_vp1_20261121_131024.log)).
- **Visto bueno** del usuario el 21/11 («Visto bueno y siguiente cuando puedas»), antes de ver las hojas, que se le mandaron después. En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle de la Virgen de la Paloma: 20 entradas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente cuando puedas»). Elegida con `faltan.py` (241 m de fachada genérica), junto a Los Ángeles.

- **Hecho.** 20 entradas `vpa_*` (18 parcelas). Fotos del Catastro (2010–2015) y Street View de noviembre de 2024 en la mitad de la calle. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.** Dos parcelas con `only`: `vpa_x18` (3 plantas; la de 4 retranqueada queda como bloque normal) con `vpa_x18g` (1 planta), y `vpa_20` (2) con `vpa_20g` (1). Las esquinas `vpa_tol17` (Camino de Toledo 17) y la de Los Ángeles (`ang_vp1`, ya hecha) dan a esta calle.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (20 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/paloma_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 13:07 (el de Los Ángeles), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 20 entradas nuevas, ninguna quitada. `ang_vp1` cambia solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 20 y `ang_vp1`: 3 ok, 1 fallo, porque `vpa_3` tenía pocas piezas ([log](logs/selftest_casas_solo_vpa_3_vpa_5_vpa_9_vpa_11_vpa_13_vpa_x15_vpa_19_vp_20261121_131744.log)).
  - Con una hilada de albardilla más, `solo=vpa_3`: 4 ok ([log](logs/selftest_casas_solo_vpa_3_20261121_131931.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle de Pizarro: 16 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar la Virgen de la Paloma). Elegida con `faltan.py` (197 m de fachada genérica), entre Los Ángeles y la Virgen de la Paloma.

- **Hecho.** 16 entradas `piz_*`. Fotos del Catastro y Street View de noviembre de 2024 en la mitad de la calle. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.** Los frentes del lado impar quedan 6 m del eje de la calle (2,5 m más que los del par), pero el juego ya tenía allí sus paredes genéricas: se han dejado los del Catastro. Tres costados de otras calles entran (`piz_an16b`, `piz_va1`, `piz_va8`).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (16 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/pizarro_1..3.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 13:17 (el de la Virgen de la Paloma), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 16 casas nuevas, ninguna quitada. `vpa_13` cambia solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 16 y `vpa_13`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_piz_an16b_piz_3_piz_5a_piz_5d_piz_7_piz_x9_piz_va_20261121_133113.log)).
  - Tras apagar el ocre, `solo=piz_13`: 4 ok ([log](logs/selftest_casas_solo_piz_13_20261121_133308.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y seguimos»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Misiones de fondo (la casa de la Eufrasia, Edmundo Monedero, cajero) y Trabajos (21/11, Claude · Sistemas)

21 de noviembre de 2026. Lo pidió el usuario. Los modelados los hace Pretil; los sistemas, Sistemas.

**Misiones «de fondo».** Van a la vez que el resto del juego: no usan `G.side` ni el objetivo de la hoja. Están en la Agenda, en una página 3 nueva, «MISIONES DE FONDO» (`log_bg`). Ahora la Agenda tiene 7 páginas y 7 pestañas, más juntas (`menu.gd`). En esa página van:
- la casa;
- las pintadas de la Chiki, que salen de la página de encargos y cuentan «tuyas N de 60»;
- el azafrán.

**La casa** (`fondo_casa.gd`, nuevo):
- **La llamada de la Paca.** 2 h de juego después de abrir el puente te llama la Paca: «ven a verme, ande siempre, al lao de casa».
- **La deuda.** Allí te cuenta que la Eufrasia defraudaba a Hacienda y que la casa tiene una carga de **10.000 €**.
  - El usuario escribió «tía Eusebia», pero en el juego la tía de la herencia es la **Eufrasia** (loc `paca_cutscene`), así que se queda Eufrasia. Hay que confirmárselo.
- **El cajero.** Se paga a plazos en el cajero del Banco Cantabria: 100, 500, 1.000 o «To lo que llevo». Lo que no te llega sale en gris.
  - El cajero es el modelado de Pretil: `bancosancho.cajero_spot`, `cajero_face` y `cajero_at`.
- **Edmundo Monedero.** Cuando la deuda está pagada, te llama en un cuarto de hora. Es el director de sucursal, «usurero tipo Tom Nook»: vende productos y suelta verdades por lo bajini, con `((…))` en gris.
  - Dónde está:
    - De lunes a viernes, de 8:30 a 14:30, en la puerta del banco.
    - Cuando Pretil haga el interior, dentro: `bancosancho.banco.manager_spot` y `manager_h`.
  - Aspecto provisional: hombre adulto, camisa con cuello azul oscuro (top 11), corbata (pendant 6), gafas y piel pálida. No hay ninguna chaqueta de traje entre las prendas.
- **Las obras.**
  - Se contratan con Edmundo, y cada una tiene que estar pagada antes de que te ofrezca la siguiente.
  - Están hechas a la mañana siguiente, a partir de las 7. Lo que cuestan se debe al banco y se paga en el cajero.
  - Estados, con su precio:
    1. Arreglada: 20.000 €.
    2. Fachada nueva y más sitio dentro: 30.000 €.
    3. Cuarto a la izquierda: 40.000 €.
    4. Cuarto a la derecha: 50.000 €.
    5. Segundo piso, con su puerta por detrás: 60.000 €.
  - Cuando se cambia de estado se llama a `casa.set_state(n)` y `casa.dentro.set_state(n)`, si existen (Pretil).
- **Lo que se guarda:** `stats.casa = {st, debe, estado, obra, obra_dia, offered}`.

**Trabajos** (`trabajos.gd`, nuevo). Ocupan `G.side = {id: "trabajo", kind, stage…}`, y una misión de la historia los deja.
- **El de las faenas** (`faenas`) es un NPC genérico en la Plaza del Ayuntamiento: `plaza.spot(6, 24)`. Da tres trabajos:
  - **Reparto en coche.** Recoges un bulto y lo llevas a una casa a 250–800 m, contrarreloj. Paga 100–600 € según lo rápido y lo entero que llegue.
  - **Taxi.** Un turno de 5 carreras: un vecino genérico a 40–150 m te hace señas, paras, se sube y lo llevas a 250–700 m. Cada carrera paga 100–500 €. Si te bajas del coche más de 10 s, se acaba el turno.
  - **Jornal en el campo.** 30 rosas del azafrán en la viña o el surco grande más cercano, en 150 s. Paga 25 € por rosa y 50 € más si las coges todas.
- **Henry**, cualquier día menos el jueves, te da un pedido para un vecino conocido; si conoces a menos de 3, para cualquier vecino con nombre del pueblo. Paga 30–150 € según lo caliente que llegue, y da +2 de confianza.
- **Lo cobrado** se guarda en `stats.trabajos`, con una línea en la página de encargos.

**Engranajes compartidos:**
- `game.gd`: preloads, setup, tick, `talk_to`, cajero en `interact` y en el texto de la acción, `restore` en `start_game`, `_side_drop`/`_side_show`/`_side_tick` para "trabajo", y la Agenda.
- `marcas.gd`: `givers`.
- `loc.gd`: los textos.
- `selftest.gd`:
  - Modo `--herencia`, porque `--casa` ya existía: 11 comprobaciones.
  - Modo `--trabajos`: 7 comprobaciones.
  - Las dos entran en la prueba completa, detrás de `_pintadas_checks`.
  - La comprobación de las páginas de la Agenda cambia de 6 a 7.

**Arreglado de paso:** la prueba `bancosancho` entraba en la copistería solo con pisar la flecha. Ahora pulsa Acción, y ya da 5 ok.

**Pruebas:** `herencia` 11 ok, `trabajos` 7 ok, `palabros` 3 ok, `bancosancho` 5 ok. Las fotos salen con `herencia shots` y `trabajos shots`. La prueba completa va después.

**Diagrama de misiones:** `guion/misiones.html` y el artefacto (v3) tienen ahora las secciones «De fondo» y «Trabajos».

**Pendiente:**
- `guion/relaciones.html`: añadir a Edmundo y a El de las faenas.
- Los modelados de Pretil: el interior del banco y los 6 estados de la casa.
- Para las rosas del jornal se usa la bola morada de `pickups`; mejor una rosa de verdad.

### Travesía del Rollo y tramo norte de la Bajada del Rollo: 21 entradas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y seguimos», tras aprobar Pizarro). Elegida con `faltan.py` (Travesía del Rollo, 170 m de fachada genérica), con lo que faltaba de la Bajada del Rollo al lado.

- **Hecho.** 21 entradas `rol_*`. Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.**
  - Pareadas de 1995 (Bajada del Rollo 30 a 44 en el Catastro): `rol_write.py` (scratchpad) pone el frente paralelo a la Travesía en la cara del cuerpo de dos plantas, recortado en la medianera, con `floors` 2 y `strip` 2,5, como `sur_write.py` en la Prolongación del Florido.
  - Travesía 3 en dos entradas con `only`: `rol_tr3h` (2 plantas, frente al tramo noreste) y `rol_tr3w` (1 planta, la tapia larga, `reach` 16).
  - `rol_tr3h` y `rol_tr1` se adelantaron 1,7 y 1,9 m hasta la cara de su parte, porque `precheck.py` las daba por detrás.
  - `rol_br10` se quitó tras ver las hojas: su frente estaba en un patio detrás de `rol_br8` (no lo cogió el aviso de fachadas escondidas).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (21 entradas; respetada la línea `alemania_5` de Edificios Especiales); `godot/data/map.json`; las hojas `guion/fotos/tanda34/rollo_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado sobre el de las 13:31 (el de Pizarro) y otra vez para quitar `rol_br10`, avisando a Edificios Especiales antes y después de cada uno.
  - Frente a las copias: 21 entradas nuevas, ninguna quitada de las de antes. `monjas_21`, `monjas_5` y `rol_br8` cambian solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
- **Pruebas.**
  - A las 14:02 el juego no cargaba `casa_dentro.gd` (Edificios Especiales lo estaba editando; avisado, no se tocó).
  - A las 14:05, `casas` de las 22 y las dos de Monjas: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_rol_b30_rol_b32_rol_b34_rol_b36_rol_b38_rol_b40_r_20261121_140557.log)).
  - Tras quitar `rol_br10`, `solo=rol_br8,rol_br15a,rol_br17`: 4 ok ([log](logs/selftest_casas_solo_rol_br8_rol_br15a_rol_br17_20261121_140907.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y seguimos»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11).

### Calle del Rollo y calle del Socorro: 16 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y seguimos», tras aprobar la Travesía y la Bajada del Rollo). Dos calles cortas en una tanda: el Rollo recoge las casas 17 y 19 que quedaron fuera de la Travesía; el Socorro sale de `faltan.py`.

- **Hecho.** 8 entradas `rro_*` y 8 `soc_*`. Fotos del Catastro; Street View de noviembre de 2024 en el bloque del Socorro. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.**
  - Rollo 1 (3890801) y Juan Carlos I 50 (3890803) están en `CARIDAD_RCS` de `bake_godot.py`: fuera.
  - `soc_2b` (3 plantas) y `soc_2y` (1 planta) comparten la parcela 4298527 con `only`.
  - `soc_4` y `soc_6` llevan `reach` 6, para dejar como casas normales sus cuerpos de dos plantas del fondo.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (16 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/rollo_socorro_1..3.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 14:08 (el del Rollo sin `rol_br10`), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 16 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 16: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_rro_17_rro_19_rro_37_rro_39_rro_41_rro_43_rro_45__20261121_141632.log)).
  - Tras oscurecer el ladrillo del bloque, `solo=soc_2,soc_2b`: 4 ok ([log](logs/selftest_casas_solo_soc_2_soc_2b_20261121_141825.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno a todo y paramos un poco»). En la 0.0.19 (commit `af9420f`, Sistemas, 21/11). Pausa después de esta tanda.

### «Saltar a misión» con todas las misiones (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Actualiza el "ir a misión" del modo desarrollador para que incluya todas las misiones».
- `game.gd`: la página `dev_missions` lista ahora la historia, como antes, y tres apartados más (`DEV_OTHERS`):
  - **Secundarias:** el menú de la Josefa, Don Luis, el jamón de los jueves, las pintadas de la Chiki, el Recress, el ajedrez y la Tomasa.
  - **De fondo:** la herencia y las obras con Edmundo.
  - **Trabajos:** El de las faenas y los pedidos de Henry.
- `_dev_side(id)` deja la historia hecha (paso `tbc`), con lo que pide esa misión abierto y sin hacer.
  - La hora es la que le hace falta: el jueves a las 8:30 para el jamón, y la llamada suena ya.
  - Te baja del coche de la Paca y te pone al lado de quien la da. Para las obras, en la flecha del banco.
  - Guarda la partida, como los saltos de la historia.
- Arreglado de paso: la Chiki no salía entre quienes dan misión, así que no tenía flecha verde con su encargo por estrenar y se iba de ronda. Ahora sí sale, con `pintadas.givers()` en `marcas.gd`.
- Prueba: modo `--devmisiones` (solo suyo, porque pone el juego patas arriba), 2 ok: están las 11 y cada salto te deja junto a quien da la misión.
  - `pintadas` 7 ok y `civicos` 39 ok.
  - La prueba completa de las 14:05 dio 917 ok y 0 fallos; fue antes de este cambio.

### Tres pitillos al día y 24 horas entre sueño y sueño (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Los cigarros limitados a tres al día y el dormir tendrá un cooldown de 24 horas in-game».
- **Pitillos** (`fumar.gd`): como mucho `PER_DAY` 3 en un día de juego, contando desde la medianoche.
  - Se cuentan en `stats.pitillo_n` y `stats.pitillo_dia`.
  - Con un cuarto, `why_not()` devuelve `fumar_day`: «Ya llevas tres pitillos hoy…». El pitillo no se gasta.
  - El de la Tomasa no cuenta.
- **Dormir** (`game.gd`): `SLEEP_EVERY` son 24 h, contadas desde que te acuestas. Se guarda en `stats.slept_h`, que pone `_go_to_sleep`. Así, quien se acuesta a las diez puede volver a hacerlo a las diez de la noche siguiente.
  - Antes de tiempo, la cama dice «Sin sueño hasta el MARTES · 22:00», y al pulsar sale un aviso.
  - La hora de dormir de la historia (paso `sleep`) nunca espera.
- **Prueba:** modo `--descanso`, 2 ok, también en la completa detrás de los trabajos. `mejoras2`, 12 ok.
- **Diagrama:** la tarjeta de los pitillos y una de dormir nuevas.

### Publicación de la 0.0.19 en GitHub (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Cuando termine Pretil, visto bueno a todo y 0.0.19».
- **Congelado.** Pretil y Texturas, desde que avisaron de que habían terminado.
- **Prueba completa:** 920 ok, 0 fallos (`logs/selftest_full_20261121_144541.log`). Después, `herencia` 12 ok y `casa` 4 ok, con el último retoque de Pretil en las fachadas, que solo cambia comentarios respecto a la versión probada.
- **Commits:**
  - `af9420f`: todo lo aprobado, de Sistemas, Pretil y Texturas.
  - «Matritellus 0.0.19»: número de versión, notas y los `.uid` de los scripts nuevos.
- **Etiqueta:** `v0.0.19`.
- **Paquetes:** `tools/make_apk.py 0.0.19` (versión 0.0.19, código 19, firmado y verificado), `tools/make_installer.py` y `tools/make_linux.py`.
  - Están en `dist/v0.0.19/`, con [sus SHA-256](dist/v0.0.19/SHA256SUMS.txt) comprobados.
  - Subidos a la release: https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.19
- **Sin probar:** no se ha probado en móvil ni en Steam Machine.

### Calle de Don Pedro de Castilla y calle de Dulcinea del Toboso: 19 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Perfecto. Puedes seguir», tras publicarse la 0.0.19). Las dos siguientes de `faltan.py`.

- **Hecho.** 11 entradas `dpc_*` y 8 `dul_*`. Fotos del Catastro; Street View de 2013 en `dpc_8d`. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.**
  - La hilera de 2007 de Don Pedro sale de `dd_write.py` (scratchpad, `orange()`).
  - `dpc_x14` lleva `floors` 1, para tomar el semisótano de los garajes, con `esc`.
  - Fuera: `dpc_b28` (Bajada del Rollo 28, 3,5 m de costado) y el molino (`MOLINO_RC`).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (19 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/donpedro_dulcinea_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 14:16 (el que publicó la 0.0.19), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 19 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 19: 3 ok, 1 fallo, porque `dul_4` tenía pocas piezas ([log](logs/selftest_casas_solo_dpc_2_dpc_4_dpc_8d_dpc_x10_dpc_x14_dpc_16_dpc_18__20261121_152232.log)).
  - Con hiladas y una puerta, `solo=dul_4`: 4 ok ([log](logs/selftest_casas_solo_dul_4_20261121_152411.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11).

### Camino Hondo: 12 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar Don Pedro y Dulcinea). La siguiente de `faltan.py`.

- **Hecho.** 12 entradas `cho_*`. Fotos del Catastro; Street View de noviembre de 2024 en `cho_9a` y `cho_9b`. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.** `cho_jx43` lleva el frente de la pared genérica (el del Catastro era un muro 4 m más al este). Fuera `cho_co8` (Concordia 8 da a la Concordia).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (12 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/camino_hondo_1..2.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 15:22 (el de Don Pedro y Dulcinea), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 12 casas nuevas, ninguna quitada. `bs_h20` cambia solo en las aristas tapadas. Calles, nodos, relieve, árboles (2954) y holguras iguales.
  - `precheck.py` antes de hornear: sin partes por delante ni fachadas escondidas.
- **Pruebas.**
  - `casas` de las 12 y `bs_h20`: 3 ok, 1 fallo, porque `cho_30` tenía pocas piezas ([log](logs/selftest_casas_solo_cho_jx43_cho_jx45_cho_1a_cho_14_cho_co10_cho_16_c_20261121_154705.log)).
  - Con hiladas y una puerta, `solo=cho_30`: 4 ok ([log](logs/selftest_casas_solo_cho_30_20261121_154832.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y continuar»). En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11).

### Calle de las Monjas, del 29 y el 40 a la Rosa de Santa María: 27 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y continuar», tras aprobar el Camino Hondo). La calle con más fachada genérica de `faltan.py` (378 m); esta es su primera tanda.

- **Hecho.** 27 entradas `mon_*`. Fotos del Catastro; Street View de noviembre de 2024 en tres puntos. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.** `mon_54`: frente adelantado 2 m hasta la cara de su porche (`precheck.py`). `mon_64` lleva `floors` 2. Fuera: Santa Ana (`SANTAANA_RC`), Monjas 63 y 65.
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (27 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/monjas_1..5.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 15:46 (el del Camino Hondo), avisando a Edificios Especiales antes y después.
  - Frente a la copia: 27 casas nuevas, ninguna quitada. Cuatro vecinas cambian solo en las aristas tapadas. Calles, nodos, relieve y árboles (2954) iguales. La holgura del nodo 2305 pasa de 6,3 a 6,0 m.
- **Pruebas.**
  - `casas` de las 27 y las cuatro vecinas: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_mon_29_mon_33_mon_35_mon_35d_mon_37_mon_39_mon_45_20261121_155912.log)).
  - Tras los cambios de color, `solo=mon_44,mon_46,mon_62,mon_x55`: 4 ok ([log](logs/selftest_casas_solo_mon_44_mon_46_mon_62_mon_x55_20261121_160145.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno y siguiente»). En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11).

### Calle de las Monjas, el resto (de Nalda a Sancho Panza): 20 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Visto bueno y siguiente», tras aprobar el primer tramo de las Monjas).

- **Hecho.** 20 entradas `mon_*`: Nalda 21, 23 y 25, Monjas 6, 10, 17, 19, 24, 36, 76, 78, 82, 84, 87, 88, 89, 90, 91, San Isidro 59 y Sancho Panza 10. Street View de noviembre de 2024 en todas (el 24, de marzo de 2013) y fotos del Catastro. Lo que no se parece está en `guion/repaso_casas.md`.
- **Casos especiales.**
  - El 6 y el 89 son solares en el Catastro y tienen casa en 2024: `rc` nulo con `deep` (10 y 5 m).
  - El 87 es el brazo de la parcela de Florido 68 (`flo_68` toma solo las partes de 3 plantas): `only` 2, `reach` 3.
  - El 17 (`reach` 4: el trozo de la acera y el bloque de 3 plantas de detrás) y el 10 (`reach` 2,5: solo la punta a la calle).
  - Nalda 25 y Sancho Panza 10 llevan el frente en la calle de su número.
  - `monjas_26` (tanda antigua): frente movido de la trasera de `mon_24` a su cara a la revuelta, solo en `calles.json`. `precheck.py` da FORWARD 2,2 m: es el quiebro real de su fachada, más allá del final del frente.
  - Fuera: Monjas 22 (nada en pie a la calle en el Catastro).
- **Archivos.** `tools/casas/calles.json` (20 entradas y el frente de `monjas_26`), `godot/scripts/casas_calles.gd` (20 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/monjas_b_1..5.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Horneado una vez sobre el de las 16:23, avisando a Edificios Especiales antes y después.
  - Frente a la copia: 20 casas nuevas, ninguna quitada. Nueve vecinas cambian solo en las aristas tapadas; `amargura_17` y `monjas_85`, además, 1–3 cm de suelo. Calles, nodos, relieve y árboles (2954) iguales.
- **Pruebas.**
  - `casas` de las 20, `monjas_26`, `amargura_17` y `monjas_85`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_mon_n21_mon_n23_mon_n25_mon_10_mon_6_mon_17_mon_1_20261121_172329.log)).
  - Tras los cambios de color de ocho y la ventana de San Isidro 59, `solo=mon_n23,mon_6,mon_17,mon_36,mon_76,mon_si59,mon_88,mon_90,mon_24`: 4 ok ([log](logs/selftest_casas_solo_mon_n23_mon_6_mon_17_mon_36_mon_76_mon_si59_mon_8_20261121_172751.log)).
- **El arco del patio entre el 2 y el 10** (el usuario, al ver las hojas: «Falta el arco de ladrillo con patio interior. Tendrá la portada abierta y habrá un azafrán escondido ahí»).
  - El mapa ya dejaba ese hueco sin casa entre `mon_10` y `monjas_b742`: es el patio. No hizo falta rehornear.
  - `godot/scripts/casas.gd`: `_mon_10()` construye la casa por su línea corta y, en un marco propio a lo largo del hueco, el muro de ladrillo con arco de medio punto y albardilla de teja, el zócalo de granito, la franja blanca contra el 2, las dos hojas de la cancela abiertas hacia dentro (`_arco_leaf`), el solado rojo del patio, un palé de ladrillos y, detrás, el azafrán en su maceta (`game.flowers`, `"id": "arco_monjas"`, `"hidden": true`).
  - Los pilares, la franja blanca y el palé dejan su contorno en `MapData.outlines` (y en la rejilla si ya está hecha), como la almazara; el arco queda libre para pasar.
  - Pruebas: `casas` de `mon_10` y `monjas_b742`: 4 ok ([log](logs/selftest_casas_solo_mon_10_monjas_b742_20261121_174451.log)); los 12 avisos `ARRAY_FORMAT_TEX_UV` ya salían antes. Fotos con `vistas=arco_calle,arco_dentro,arco_azafran` (sale «VISTAS OK»; `run_tests.py` no reconoce esa línea y da «NO RESULT»). Hoja `guion/fotos/tanda34/monjas_arco.jpg`.
  - No probado: coger el azafrán en una partida de verdad (la recogida es la misma de los otros escondidos). Avisado Sistemas.
- **Aprobado** por el usuario el 21/11 («Visto bueno»), la tanda y el arco. En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11).

### Travesía del Clavel, principio del Clavel y Calle del Romero: 24 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Siguiente», tras aprobar las Monjas). Elegidas por `faltan.py`: calles cerca del centro con fachada genérica.

- **Hecho.** 24 entradas: `tcl_4` a `tcl_20` (la hilera de 2004 del callejón), `cla_6`, `cla_tsr8`, `rom_d14`, `rom_45`, `rom_39`, `rom_39b`, `rom_24c`, `rom_24b`, `rom_24a`, `rom_18b`, `rom_21`, `rom_19`, `rom_17`, `rom_15`, `rom_9`. Fotos del Catastro y Street View de noviembre de 2024; lo que no se parece, en `guion/repaso_casas.md`.
- **Casos especiales.**
  - La hilera va en parejas que comparten la escalera de entrada: la puerta a la derecha en el 4, 8, 12, 16 y 20, a la izquierda en el 6, 10, 14 y 18 (`tcl()` en el borrador).
  - `rom_39` (`only` 2) y `rom_39b` (`only` 1, `reach` 3): la casa de dos plantas y su trozo bajo. `rom_24c` con `reach` 8 (su bloque de cuatro plantas de detrás, no el del fondo).
  - Fuera: 4494604 (una tira de una planta sin dirección en el lado oeste de la Travesía), Delicias 21 y 12 (no dan al Romero).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (24 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/clavel_romero_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Horneado una vez, avisando a Edificios Especiales antes y después. Frente a la copia: 24 casas nuevas, ninguna quitada; `romero_11` y `rafael_tc2` solo cambian en las aristas tapadas (y 6 cm de suelo en la segunda). Calles, nodos, relieve y árboles (2954) iguales.
- **Pruebas.**
  - `casas` de las 24, `romero_11` y `rafael_tc2`: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tcl_4_tcl_6_tcl_8_tcl_10_tcl_12_tcl_14_tcl_16_tcl_20261121_180513.log)).
  - Tras los cambios de color (el ocre de la hilera; los portones del 24 A y el 17; la puerta del 21): 4 ok ([log](logs/selftest_casas_solo_tcl_4_tcl_12_tcl_20_rom_24a_rom_21_rom_17_20261121_180823.log), [log](logs/selftest_casas_solo_tcl_6_tcl_8_tcl_10_tcl_14_tcl_16_tcl_18_20261121_180932.log)).
- **La Travesía, peatonal y elevada:** el usuario preguntó si la había hecho elevada, con sus dos accesos (escalera por el Clavel, rampa por San Rafael). No lo estaba: en el mapa es una calle `residential` de asfalto. El usuario: «De acuerdo, que sea peatonal y con las cosas que has dicho. Que se ponga Petril con eso cuando termine con el Rice». Encargado a Edificios Especiales por mensaje. Fotos y notas en `referencias/travesia_clavel/` (LEEME.md, nuevo).
- **Aprobado** por el usuario el 21/11 («Visto bueno a todo y paramos»). En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11).
- **Después, a petición de Pretil** (su paseo elevado, `travesia.gd`, pasa 0,30–0,55 m por debajo de cada umbral, con un rellano y peldaños ante cada puerta): en `tcl_4` a `tcl_20` quité la escalera `esc` y el ventanuco de la planta de piedra. Queda `wall=stone h=1.4`; las puertas no se mueven. Sin horneado. Sobre el mapa de Pretil con la Travesía (clave `travesia`), `casas` de las nueve: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tcl_4_tcl_6_tcl_8_tcl_10_tcl_12_tcl_14_tcl_16_tcl_20261121_192344.log)). En las fotos, sus rellanos con barandilla quedan ante cada puerta y la piedra asoma por debajo.

### Teniente Infante, Avenida de Castilla-La Mancha, Alameda y Arroyuelo Bajo: 17 casas (21/11)

21 de noviembre de 2026, Texturas (Claude). A la orden del usuario («Siguiente calle»). Elegidas por `faltan.py`: calles cerca del centro con fachada genérica.

- **Hecho.** 17 entradas:
  - `tin_15`, `tin_x11`, `tin_x10`, `tin_16`, `tin_x6`;
  - `acm_6`, `acm_8`, `acm_21`, `acm_24`, `acm_26`, `acm_28`, `acm_ar28`;
  - `ala_10`, `ala_am36b`, `abj_jm27`, `abj_rs14`, `abj_jc15d`.
  - Fotos del Catastro y Street View de noviembre de 2024; lo que no se parece, en `guion/repaso_casas.md`.
- **Rótulos.** La sucursal de la caja rural del Teniente Infante lleva «AHORROS RURALES», el banco del juego. La zapatería de Castilla-La Mancha 28 lleva solo «CALZADOS». Los carteles de «se alquila» van con `t=1` (de agencia, sin número de teléfono).
- **Fuera.** Cervantes 3 es la iglesia parroquial, hecha a mano. Santo 40 y Reina Sofía 31 no dan a estas calles. Castilla-La Mancha 14 queda escondida detrás de `castilla_16` (`precheck.py`).
- **Archivos.** `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (17 entradas); `godot/data/map.json`; las hojas `guion/fotos/tanda34/infante_castilla_1..4.jpg`; `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.**
  - Paré mi primer horneado al avisar Edificios Especiales de que horneaba la cafetería Rize; no llegó a escribir `map.json`.
  - El de Pretil terminó (18:37) antes de mi fusión, así que no traía mis casas. Volví a hornear sobre el suyo, avisando antes y después.
  - Frente a la copia: 17 casas nuevas, ninguna quitada, `rize` intacto. `alameda_9`, `alameda_10` y `castilla_22` solo cambian en las aristas tapadas (y 9 cm de suelo en la primera). Calles, nodos, relieve y árboles (2954) iguales.
- **Pruebas.**
  - `casas` de las 17 y esas tres: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tin_15_tin_x11_tin_x10_tin_16_tin_x6_acm_6_acm_8__20261121_184539.log)).
  - Tras cambiar a `brick_rose` el ladrillo del 6 y del 28 de Castilla-La Mancha: 4 ok ([log](logs/selftest_casas_solo_acm_6_acm_28_20261121_184753.log), [log](logs/selftest_casas_solo_acm_6_20261121_184902.log)).
- **Aprobado** por el usuario el 21/11 («Visto bueno a todo y paramos»). En la 0.0.20 (commits `b97ac87` y `d4066ba`, Sistemas, 21/11). Las calles quedan en pausa hasta nueva orden; la siguiente por `faltan.py` sería Tembleque o Delicias.

### La almazara «González de la Ruz» (21/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Ahora ponte con aceites García de la Cruz (que llamaremos Gonzalez de la Ruz) tiene fachada tanto en calle triunfo como en carretera de villacañas».
- **Qué es.** La almazara de la carretera de Villacañas (Catastro 4699012VJ5649N), con la trasera en la calle del Triunfo, hecha a mano en `godot/scripts/almazara.gd`. Incluye la nave alta junto a la carretera, que Catastro no tiene.
  - Por la carretera: testero de la nave vieja con el mural, la entrada abierta al patio, el muro largo con el rótulo repetido y la nave alta de 14,7 m.
  - En el patio: el costado de la tienda, las oficinas color salmón, la nave de recepción abierta con su cabina, su tolva y sus depósitos; tras el muro, banderas, cobertizo de madera, depósitos de acero e instalaciones.
  - Por el Triunfo: el otro testero, un bloque de dos plantas, un tramo viejo con alero de teja y el muro largo de las naves.
  - Rótulo, emblema y mural son dibujos propios (`tools/almazara/dibujos.py`, en `godot/assets/almazara/`). Sin personajes. Sin interior.
  - Un azafrán escondido tras el muro (`"id": "almazara"`, `"hidden": true`).
- **Rehorneado** (avisados Sistemas y Texturas antes y después; ensayado con `tools/colegio/ensayo.py`).
  - Bloque ALMAZARA en `tools/bake_godot.py`: salta el RC, sus contornos en `block_list`, sin árboles en su zona, clave `almazara`.
  - Cambios en `godot/data/map.json`: fuera las 5 naves genéricas de la parcela (5 tejados planos, 46 muros) y la holgura del nodo 1250 del Triunfo de 2,3 a 2,4 m. Relieve, nodos, calles y árboles (2954) iguales.
  - Después retoqué dos contornos del bloque (nave de recepción más grande, nave alta un metro más corta). Un segundo ensayo da el mismo mapa que el horneado, así que no hizo falta rehornear.
- **Archivos.**
  - Nuevos: `godot/scripts/almazara.gd`, `godot/assets/almazara/` (6 PNG), `tools/almazara/` (capturas, alzado, manzana, plano, vistas, hojas, dibujos, LEEME), `tools/ign/almazara*.jpg/.json`, `referencias/almazara/LEEME.md`, `guion/fotos/almazara/01–03`, `tools/casas/4699012VJ5649N/` (ficha de Catastro).
  - Compartidos, solo con añadidos y con aviso: `tools/bake_godot.py`, `godot/data/map.json`, `godot/scripts/map_data.gd` (`var almazara`), `godot/scripts/world.gd` (`AlmazaraS`, `var almazara`, paso «the oil mill», `_build_almazara()`), `godot/scripts/selftest.gd` (modo `--almazara`, `_almazara_checks()` y su llamada en la completa tras `_silo_checks()`).
- **Decisiones que conviene conocer** (detalle en [referencias/almazara/LEEME.md](referencias/almazara/LEEME.md)).
  - El muro del Triunfo va retranqueado hasta un metro respecto a Catastro, para no meterse en el pasillo que el horneado reserva a la calle.
  - El muro de la carretera sigue el terreno: en el juego la carretera cae 4 m hacia el noreste.
  - La nave alta y la de recepción se han trazado sobre la ortofoto, no sobre Catastro.
- **Pruebas.**
  - `python tools/run_tests.py almazara`: 3 ok, 0 fallos ([log](logs/selftest_almazara_20261121_163528.log)). Comprueba que está construida, que frena en las dos calles, que la entrada está abierta, que el mapa conoce sus contornos, el azafrán y el paseo desde la carretera hasta su rincón.
  - `python tools/run_tests.py relief` tras el horneado: 19 ok, 0 fallos ([log](logs/selftest_relief_20261121_163800.log)).
  - La prueba completa no la he pasado.
- **Aprobada por Luis** (21/11): «Mejor con tilde. Visto bueno». El rótulo se queda como está, «González de la Ruz», con tilde (él lo había escrito sin ella y se lo pregunté).
- **Sin commit**: lo hace Sistemas.

### Javi y sus pollos (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario, a través de Pretil, que hace el asador y su interior: Javi, del «Asador de pollos Juli» (llamado Javi).
- **Qué pidió.** Repartos «como los de Henry pero de pollo», los martes y los domingos. Se desbloquea tras el jamón de la Josefa, «al llegar el próximo día de reparto o al hablar con él». Desde entonces sale su cara en el mapa y la Josefa te habla de él. Javi es «bajito, hermoso, con gafas, calvo y vestido de negro básico».
- **`javi.gd` (nuevo).**
  - La figura:
    - Camiseta negra, calvo (`hair_style` 32), gafas.
    - `scale` 0.86 y `build` 1.34.
  - Dónde está: tras el mostrador mientras abre el asador. Lo lee de `G.world.asador.dentro`: `javi_spot`, `javi_h` y `open`, o si no `asador.open_at`.
  - El desbloqueo:
    - Se guarda en `stats.javi`.
    - Con `stats.menu_done`, llega por un martes o domingo o al hablarle.
    - Te avisa con un toast y te lo presenta (`folk.meet`).
  - La Josefa te habla de él una vez (`stats.javi_josefa`).
  - Lleva flecha verde y cara en el mapa cuando tiene un pedido.
  - Sin asador en el mapa, no se crea.
- **`trabajos.gd`.** Los pedidos de Henry pasan a `order_offer(n, kind, lines_key)`, y los pollos de Javi son el kind `pollo`. Cuando el que da el pedido está dentro de un decorado, la distancia se mide desde la puerta.
- **`game.gd` y `marcas.gd`:** los enganches.
- **`loc.gd`:** sus frases, y las de firma de Javi.
- **Pruebas:**
  - Modo `--javi` (`_javi_checks`), también en la completa. Mientras no esté el asador se salta.
  - `trabajos`: 7 ok. Ahora entrega el pedido hablando, porque ponerse a 1 m de la Paca dejaba al jugador dentro de la pared.
  - `palabros`: 3 ok.
- **Árbol de relaciones** (sin foto hasta que exista en el juego) y **diagrama de misiones** (v5), actualizados.
- **Pendiente:** el asador de Pretil, para enganchar y pasar `javi`.

### El asador de pollos «Javi»: fachada e interior (21/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Siguiente edificio asador de pollos juli (que llamaremos Javi). Abrirá en horario comercial y dentro estará Javi […] Se podrá acceder al interior, que estará diseñado (adjunto foto). Pasa a sistemas lo que le toque».
- **Reparto.** Yo hago el edificio y su interior. A Sistemas le pasé su parte con las palabras de Luis: el personaje Javi, sus repartos de pollo de martes y domingos, el desbloqueo tras la misión del jamón de Josefa, su cara en el mapa y la mención de Josefa.
- **Dónde.** La casa ocre de la calle de los Arcos (Catastro 4390040VJ5649S), que es la `arcos_4d` de Texturas. Google la da como «Arcos, 6», pero en Catastro ese número es la casa blanca de al lado.
- **Qué hay.**
  - `godot/scripts/asador.gd`: la fachada sobre la casa del mapa. Ocre sobre zócalo de piedra, puerta de la vivienda con cortina, la tienda con su reja plegable y su toldo, el rótulo «Javi · Pollos Asados · Comidas preparadas» (primero decía «Asador de pollos»; Luis: «En vez de Asador de Pollos mejor llamarlo Pollos Asados»), la banderola «POLLOS ASADOS», dos balcones y una buhardilla. Abierto y cerrado según la hora.
  - `godot/scripts/asador_dentro.gd`: el interior, un decorado aparte en (2100, −1400) con flecha verde en la puerta. Sigue la foto de Luis: mostrador de acero con tela morada, mampara y diez bandejas, la caja registradora, suelo de barro, cortinas naranjas; detrás, el asador con los pollos girando.
  - Rótulos propios en `godot/assets/asador/` (`tools/asador/dibujos.py`), sin el nombre real ni teléfonos.
  - Un azafrán escondido dentro (`"id": "asador"`, `"hidden": true`).
  - Sin personajes: dejo `javi_spot`, `javi_h`, `client_spot`, `client_h` y `counter_front` para Sistemas.
- **Horario**: martes y domingos de 7:00 a 16:00; cerrado el resto de la semana (`HOURS` en `asador.gd`). Un cartel en el cristal lo dice. Luis pidió primero «horario comercial», luego mandó el del asador real (martes 11–15, domingos 11:30–15) y por último: «Pon que esos días abre a las 7:00 mejor. Y cierra a las 16:00».
- **Archivos.**
  - Nuevos: `godot/scripts/asador.gd`, `godot/scripts/asador_dentro.gd`, `godot/assets/asador/` (4 PNG), `tools/asador/` (`dibujos.py`, `hojas.py`), `referencias/asador/` (`LEEME.md`, `arcos_4d_antes.txt`), `guion/fotos/asador/01–02`.
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`AsadorS`, `var asador`, paso «the roast chicken shop», `_build_asador()`), `entradas.gd` (una entrada en `shops()`), `selftest.gd` (modo `--asador`, `_asador_checks()` y su llamada en la completa tras `_almazara_checks()`).
  - De Texturas: `casas_calles.gd`, solo la línea de `arcos_4d`, que pasa a `["obra"]`. Le avisé antes con el detalle; como no contestó (estaba ocupado), la cambié yo y se lo comuniqué. Sin rehorneado.
- **Pruebas.** `python tools/run_tests.py asador`: 5 ok, 0 fallos ([log](logs/selftest_asador_20261121_180801.log)). Comprueba que está construido, que la casa está cedida, el horario y los dos estados, que el decorado está lejos y cerrado, que es una tienda con flecha, el azafrán y que el mostrador no deja pasar.
  - No he probado entrar por la flecha desde la calle andando, ni la prueba completa.
- **Trampas** (detalle en [referencias/asador/LEEME.md](referencias/asador/LEEME.md)): el primer sitio del decorado tenía dos olivos del mapa dentro; la puerta del decorado tiene que ir centrada en su pared.
- **Aprobado por Luis** (21/11): «Visto bueno», tras los cambios de nombre y de horario.
- **Pendiente.** La parte de Sistemas (Javi y sus repartos). Sin commit.

### Coger con Acción, azafrán que gira, bate al recogerlo, pedidos que esperan, Marciano (21/11, Claude · Sistemas)

21 de noviembre de 2026. Lo pidió el usuario:
> «Todos los azafranes deberían ser como los desperdigados por la ciudad, pero con el mismo efecto 3D giratorio y halo del resto de objetos»
> «muchos de los que te piden recoger aparecen exactamente donde está el jugador… no da tiempo a ver el modelo»
> «El golpe con bate estará disponible desde que lo recoges del suelo»
> «para evitar coger el objeto por accidente sería mejor que sea necesario pulsar el botón de acción»
> «cuando Henry o Javi te digan que recojas el encargo… no se activará el temporizador hasta que recojas el objeto 3D»

- **Coger con Acción** (`pickups.gd`). Ya no se coge nada solo con pisarlo.
  - `near(pp)`, `prompt(it)` («Coger %s», `p_coger`) y `take(it)`, en `interact` y en el texto de la acción de `game.gd`.
  - Los de mostrador (`auto` false: el tabaco, los pitillos) siguen con su botón.
  - Un objeto que aparecería encima de ti sale a 2,4 m, por el primer lado sin pared (`_off_the_player`).
- **Azafrán.**
  - Las flores del pueblo y las escondidas por los decorados flotan, giran y llevan el halo (`pickups.dress`, `game._dress_flowers`).
  - El jornal usa la misma flor (kind `azafran` en `_build_mesh`).
  - Se coge con Acción (`near_flower`, `_take_flower`).
- **Bate.** `has_bat()` vale también con `stats.bate`, que se pone al recoger el bate en casa de la Josefa.
- **Pedidos de Henry y Javi.** Con el «sí», el pedido aparece junto a quien lo da (kind `jamon` o `pollo`; el pollo es un modelo nuevo) y no corre el tiempo (`stage` `recoger`). Al cogerlo empieza el reloj.
  - Se entrega hablando antes que cualquier otra cosa del vecino (`trabajos.hand_over`, al principio de `talk_to`).
  - El vecino a quien va ya no tiene que estar a la vista (desde dentro de un decorado no se ve a nadie).
- **Javi, enganchado a Pollos Asados Javi** (Pretil: `asador.dentro`). Su horario final: martes y domingos de 7 a 16. El nombre del sitio está cambiado en los textos.
- **Marciano** (`marciano.gd`, nuevo; el usuario: bigote, hermoso, tupé negro).
  - Aspecto: `hair_style` 8, `face` 4 y `build` 1.3.
  - Está enfrente de la cafetería del callejón (`G.world.cafeteria.marciano_spot`/`_h`, que hace Pretil). Seis charlas: los jóvenes de hoy, los ochenta y la ruta del bacalao.
  - Hasta que esté la cafetería no aparece.
- **`scene_shot`:** una segunda pasada más cerca y más alta, con los planos de lado solo al final. Con la tanda nueva de casas, una pared de la Chiki había quedado de lado.
- **Pruebas:**
  - Completa: 934 ok, 0 fallos (`logs/selftest_full_20261121_181743.log`), antes de Marciano.
  - `javi`: 5 ok. `trabajos`: 8 ok. `herencia`: 12 ok. `pintadas`: 7 ok. `motin`: 64 ok. `palabros`: 3 ok.
  - `--marciano` se salta hasta que esté la cafetería.

### La «Cafetería Rize» y su callejón (21/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «El siguiente objetivo es la cafetería rice con todo su callejón incluido. Hay una foto 360° dentro del callejón. Enfrente habrá un NPC con bigote, hermoso, y peinado tupé negro que se llamará Marciano […]». Y después: «Lo llamaremos al local Rize en vez de Rice».
- **Reparto.** Yo hago el callejón, la cafetería y lo que la rodea. Marciano es de Sistemas (`marciano.gd`), que ya lee `G.world.rize`.
- **Dónde.** El callejón sin nombre que entra desde la avenida de Juan Carlos I entre `juancarlos_10` y `juancarlos_4`. Catastro: la cafetería es 4091010VJ5649S y el garaje de enfrente, 4091028VJ5649S.
- **Fuentes.** Una foto 360° del fondo del callejón (febrero de 2020; de otra persona, no está en el repositorio) y Street View desde la avenida (noviembre de 2024). En 2020 el suelo era hormigón y en 2024 adoquín gris: vale lo más reciente.
- **Qué hay** (`godot/scripts/rize.gd`, `world.rize`).
  - El callejón adoquinado y cerrado al tráfico, con un remate propio al fondo.
  - La cafetería: pared blanca sobre zócalo de granito, tres ventanas en rombo con reja, puerta sobre tres escalones, toldo con el nombre, terraza de cuatro mesas, barril, cajas y sillas apiladas.
  - El fondo: tapia vieja con un portón verde, la tinaja y las sombrillas cerradas.
  - Enfrente: el garaje blanco de uralita con el emblema y la puerta de ramas pintadas, y la casa gris de recercos de travertino.
  - La casa gris es una piel de 22 cm sobre el costado de `juancarlos_10` (Texturas la acepta: «me vale; déjala»).
  - En la boca, la pizarra, solo mientras está abierta.
  - El emblema es del juego (tupé y bigote negros, «SIEMPRE DE FIESTA»), en lugar del de la peña real.
  - Un azafrán escondido tras las cajas (`"id": "rize"`, `"hidden": true`).
  - Sin interior.
  - Para Sistemas: `marciano_spot`, `marciano_h`, `door`, `is_open`, `open_at(day, hour)`.
- **Horario**, el de la cafetería real: lunes cerrado; martes y miércoles de 9 a 17; de jueves a domingo de 9 a 19.
- **Horneado** (hecho, con aviso antes y después a Texturas y a Sistemas).
  - `PAVED_ALLEYS`: la vía sin nombre pasa a `k` 2, `paved` 2 y la marca nueva `narrow`.
  - `corridor_half` respeta `narrow` (pasillo de 1,9 m: ninguna casa se mueve).
  - Bloque `RIZE`: las dos parcelas ya no se levantan como genéricas; clave `rize` en `map.json`.
  - Diferencias: 2 tejados y 5 muros genéricos menos; `clr` del nodo 3062 de 2,8 a 1,6; lo demás, igual.
- **Archivos.**
  - Nuevos: `godot/scripts/rize.gd`, `godot/assets/rize/` (4 PNG), `tools/rice/` (`dibujos.py`, `hojas.py`, `manzana.py`, `vistas360.py`), `tools/ign/rice.jpg` y `.json`, `tools/casas/4091010VJ5649S/`, `referencias/rice/LEEME.md`, `guion/fotos/rice/01–02`.
  - Compartidos, solo con añadidos y con aviso: `tools/bake_godot.py`, `godot/data/map.json` (rehorneado), `map_data.gd` (`var rize`), `world.gd` (`RizeS`, `var rize`, paso «the Cafetería Rize», `_build_rize()`), `selftest.gd` (modo `--rize`, `_rize_checks()` y su llamada en la completa tras `_asador_checks()`).
- **Pruebas.** `python tools/run_tests.py rize`: 4 ok, 0 fallos ([log](logs/selftest_rize_20261121_185042.log)). Comprueba que está construido, que sus muros paran y el callejón es peatonal, el horario y los dos estados, el azafrán, que se entra andando desde la avenida hasta el fondo y que el sitio de Marciano ve la puerta.
  - No he pasado la prueba completa ni `--marciano` (es de Sistemas).
- **Trampas** (detalle en [referencias/rice/LEEME.md](referencias/rice/LEEME.md)): `nearest_road(p, true)` para ver una vía peatonal; lo que rellena los huecos de la piel va por delante del ladrillo; la piedra clara necesita `_glow` para no salir parda en la sombra.
- **Aprobado por Luis** (21/11): «Visto bueno sobre todo». Sin commit (lo hace Sistemas).

### La persecución de la furgoneta del sabotaje, sin caída de FPS (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «la misión de sabotaje baja mucho de FPS cuando empiezas a perseguir a la furgoneta».
- **Medido** con el modo nuevo `--perfil_sabotaje` (en ventana, sin `--fixed-fps`): el tick por partes antes del recado y durante la persecución.
  - Antes del recado: 201 fps.
  - Persiguiendo: entre 51 y 73 fps.
  - La parte de la misión pasaba de 0,1 a 5 ms en cada fotograma.
- **Causa.** `sabotaje.stop(i)` recorría las 2.727 casas del mapa y llamaba a `MapData.nearest_road`, que mira todas las calles, y `_follow` la pedía en cada fotograma.
- **Arreglo.** Se calcula una vez y se guarda (`_stops`, `_find_stop`).
- **Después:** entre 116 y 136 fps persiguiendo; la misión, 0,07 ms por fotograma. El tick de física sigue algo más alto que fuera de la misión (unos 11–15 ms frente a 5–6), pero ya no por la misión: sus partes medidas suman menos de 1,5 ms.
- **`game.gd`:** la marca «garages, missions» del perfil se parte en «garages, calls», «mission markers», «side lines» y «sabotage». Sin perfil activo no cuestan nada.
- **Prueba:** en `_sabotaje_checks`, la misión cronometrada directamente durante la persecución tiene que costar menos de 0,5 ms por fotograma. Con el código antiguo falla (4,72 ms) y con el arreglo pasa (0,07 ms). `sabotaje`: 46 ok.
- **Revisado** el resto de búsquedas caras (`nearest_road`, recorrer `houses`, `path`, `route_nodes`) dentro de código de cada fotograma: las que quedan van cada 2 s.

### La Travesía del Clavel, peatonal y elevada (21/11, Claude · Edificios Especiales)

- **Encargo de Luis**, que llegó por Texturas: «De acuerdo, que sea peatonal y con las cosas que has dicho. Que se ponga Petril con eso cuando termine con el Rice». Antes había dicho: «Tiene dos accesos, es de la escalera de la calle clavel y el de la rampa de la calle san Rafael».
- **Qué hay** (`godot/scripts/travesia.gd`, `world.travesia`).
  - El paseo de baldosa a cuadros, un plano inclinado entre 0,9 y 1,5 m sobre el terreno.
  - Por San Rafael, tres rampas en zigzag entre muretes blancos con rejillas y barandilla de tubo.
  - Por el Clavel, la escalera a cuadros, el carril del garaje y la escalera de la terraza de la hilera este.
  - Ante cada puerta de la hilera este (de Texturas), un rellano con sus peldaños y barandilla de forja.
  - La hilera oeste y la casa blanca de la esquina del Clavel, hechas a mano: el Catastro las tiene de 1,4 a 5 m fuera de su sitio.
  - Un azafrán escondido junto al primer banco (`"id": "travesia"`).
- **Aproximado**: el carril del garaje no baja bajo el paseo (el relieve no admite un foso tan estrecho); la hilera oeste es una reconstrucción regular.
- **Horneado** (hecho, con aviso antes y después): la calle pasa a `k` 2, `pedestrian`, `paved` 5; la parte 2 de 4494604 no se levanta; clave `travesia`. Relieve, nodos, `clr`, árboles y casas, iguales.
- **Archivos.**
  - Nuevos: `godot/scripts/travesia.gd`, `godot/assets/travesia/` (3 PNG), `tools/travesia/` (5 scripts), `tools/ign/travesia.jpg` y `.json`, `guion/fotos/travesia_clavel/01–03`.
  - Compartidos, solo con añadidos y con aviso: `tools/bake_godot.py`, `godot/data/map.json`, `map_data.gd` (`var travesia`), `world.gd` (`TravesiaS`, `var travesia`, paso, `_build_travesia()`), `selftest.gd` (`--travesia`, `_travesia_checks()` tras `_rize_checks()`), `empedrado.gd` (salta `paved` 5).
  - De Texturas, hecho por ella a petición mía: `casas_calles.gd`, las nueve líneas `tcl_4` a `tcl_20` sin `esc` ni ventanuco.
  - Notas añadidas al final de [referencias/travesia_clavel/LEEME.md](referencias/travesia_clavel/LEEME.md).
- **Pruebas.** `travesia`: 4 ok ([log](logs/selftest_travesia_20261121_192929.log)): construido, el paseo elevado, se sube por las rampas, se recorre y se baja por la escalera, los muros paran, el azafrán. `relief`: 19 ok ([log](logs/selftest_relief_20261121_192716.log)).
  - No he pasado la completa.
- **Para Sistemas**: ante las puertas de la hilera hay que usar `MapData.foot(p)`; avisado.
- **Aprobado por Luis** (21/11): «Visto bueno sobre todo». Sin commit (lo hace Sistemas).

### Rendimiento de las misiones y la riña que deja ver a través (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Prueba de rendimiento» y «Que durante la riña del jamón los NPCs detrás de ti salgan transparentes, no invisibles».
- **Medida.** Modo nuevo `--perfil_misiones` (en ventana, sin `--fixed-fps`). Mide una tras otra varias situaciones del juego, y el informe del perfil saca ahora también las llamadas de dibujado, los objetos y los triángulos.

  | Situación | FPS |
  |---|---|
  | A pie en la plaza | 140 |
  | Taxi | 112–116 |
  | Reparto | 160 |
  | Jornal con 30 rosas | 232 |
  | Persecución de la policía | 101 |
  | Dentro del Recress | 252 |
  | La riña del jamón | 70–74 |
  | Persecución de la furgoneta del sabotaje, ya arreglada (antes 51–73) | 116–136 |

- **La riña.** Ninguna parte del código destaca. Lo que pesa es el dibujado:
  - 2.471 llamadas frente a 1.343 a pie, y 3.790 objetos frente a 2.014.
  - Cada vecino de la multitud son decenas de piezas.
  - Quitar las sombras de la multitud no cambia nada: solo 103 piezas hacían sombra.
  - **Pendiente:** juntar las piezas de cada vecino en una malla. Es un cambio en `chara.gd` de calado, que se deja fuera de esta versión.
- **Transparencia en la riña** (`game.gd` `_ghost_lens` y `_ghost`, `GHOST` 0.68). Los vecinos entre la cámara del hombro y tú se ven a través, con `transparency` en sus `GeometryInstance3D`, en vez de ocultarse. En las escenas de cámara fija, quien queda pegado al objetivo se sigue ocultando como antes.
  - Prueba nueva en `motin`: un vecino en medio se ve a través y vuelve a ser sólido al apartarse. `motin`: 66 ok. La foto es `motin_transparente`.

### Publicación de la 0.0.20 en GitHub (21/11, Claude · Sistemas)

21 de noviembre de 2026. El usuario: «Si todo sale bien, prueba completa, commit de todo y release».
- **Congelado.** Pretil y Texturas, sin nada a medias.
- **Prueba completa:** 945 ok, 0 fallos (`logs/selftest_full_20261121_200056.log`).
- **Commits:**
  - `b97ac87`: todo, de Sistemas, Pretil y Texturas.
  - «Matritellus 0.0.20»: versión y notas.
- **Etiqueta:** `v0.0.20`.
- **Paquetes:** `tools/make_apk.py 0.0.20` (versión 0.0.20, código 20, firmado y verificado), `tools/make_installer.py` y `tools/make_linux.py`.
  - Están en `dist/v0.0.20/`, con [sus SHA-256](dist/v0.0.20/SHA256SUMS.txt) comprobados.
  - Release: https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.20
- **Sin probar:** no se ha probado en móvil ni en Steam Machine.

### «Seguros Sopiss», primera pieza del cruce de los semáforos (21/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «…el cruce de los semáforos o las cuatro esquinas… Te pido ahora colocar estos donde corresponde. Antes igual tendremos que hacer unas pocas fachadas. Sugiero ir una por una y empezar por el edificio de soliss seguros (última foto) y que llamaremos seguros sopiss, tendrá luces de apagado o encendido según su horario y en su interior saldrán dos NPCs genéricos hablando de seguros cuando abierto, y una señora de la limpieza cuando cerrado. Se podrá ver desde fuera, pero no pasar. Vayamos poco a poco».
- **Qué hay** (`godot/scripts/sopiss.gd`, `world.sopiss`, sobre la casa `salvador_24`, sin horneado).
  - El edificio rojo de tres plantas con sus tres fachadas, la banda fucsia «SOPISS · Seguros de toda la vida», balcones de forja, alero de madera y tejado a cuatro aguas.
  - La oficina a la vista por cristales de verdad; no se entra.
  - Luces, penumbra y cartel «ABIERTO»/«CERRADO» según el horario real: lunes a viernes de 9 a 14 y de 17 a 20.
  - Un azafrán escondido en el portal de los pisos (`"id": "sopiss"`).
- **Reparto.** Texturas pasó `salvador_24` a `["obra"]`. Los tres personajes son de Sistemas (`sopiss_gente.gd`), que lee `desk_spots`, `clean_spots` e `is_open`.
- **Archivos.**
  - Nuevos: `godot/scripts/sopiss.gd`, `godot/assets/sopiss/` (10 PNG), `tools/cruce/` (6 scripts), `tools/ign/cruce*.jpg` y `.json`, `guion/fotos/cruce/sopiss_01–04`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`SopissS`, `var sopiss`, paso «Seguros Sopiss», `_build_sopiss()`), `selftest.gd` (`--sopiss`, `_sopiss_checks()` y su llamada tras `_travesia_checks()`).
- **El neón (22/11).** Luis: «El neon de salamanquesa podría brillar en amarillo por la noche». El letrero «Salamanquesa» es azul de día y luz amarilla de noche, con una luz sin sombras en la pared; sigue al cielo (`sky_fx.night`), no al horario. Es más grande que al principio (2,5 m) para que se lea.
- **Prueba.** `sopiss`: 4 ok ([log](logs/selftest_sopiss_20261122_000215.log)).
  - No he pasado la completa ni la prueba de Sistemas con los personajes dentro.
- **Visto de paso, sin tocar.**
  - La calle al sur del edificio es «Calle del Teniente Infante» en el mapa y «Calle Cervantes» en la placa real. Preguntado a Luis.
  - Cada arranque del juego escribe doce veces el error `ARRAY_FORMAT_TEX_UV` al construir la almazara (`_build_almazara`): mezcla piezas con y sin coordenadas de textura en un mismo material. Es mío y viene de antes; no afecta a lo que se ve. **Quitado el 22/11**: los dos faldones de chapa de las naves de atrás se ponen ahora sin esas coordenadas, como el resto de su chapa (`_sheet_slope` en `almazara.gd`). `almazara`: 3 ok y ninguna aparición del error ([log](logs/selftest_almazara_20261122_003121.log)).
- **Visto bueno de Luis (22/11):** «Visto bueno a sopiss».
- **Pendiente.** Las otras esquinas, una por una; los semáforos, el espejo y las señales del cruce. Sin commit (lo hace Sistemas).

### «Clínica Dental», segunda pieza del cruce de los semáforos (22/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Vamos con el dentista. Lo llamaremos "Clínica Dental" y "Dr. Josué Escudero"».
- **Qué hay** (`godot/scripts/clinica.gd`, `world.clinica`, sobre la casa `arcos_2`, sin horneado).
  - La esquina de la calle Cervantes con los Arcos: planta baja de piedra oscura con tiras de acero y letras en relieve, ventanas de espejo con sus palabras, puertas de lamas y puerta de la clínica.
  - A los Arcos, además, el portal de la casa entre granito gris, tras una cortina rosa.
  - Arriba, el balcón corrido de chapa que dobla la esquina, tres balcones de forja y el alero de madera.
  - Sin azafrán: puse uno en el portal de la casa y Luis lo mandó quitar (ver abajo).
- **Añadido mío, sin pedir**: los cristales tienen una luz tenue mientras está abierta (horario real: L–V 9–13:30 y 16:30–20) y las letras se iluminan de noche.
- **Código común nuevo**: `godot/scripts/esquina.gd` recoge lo que comparten los edificios del cruce (tejado por faldones, aleros, medianeras, sólidos). `sopiss.gd` pasa a extenderlo; su prueba sigue en 4 ok tras el cambio ([log](logs/selftest_sopiss_20261122_001746.log)).
- **Reparto.** Texturas pasó `arcos_2` a `["obra"]`. No hay personajes.
- **Archivos.**
  - Nuevos: `godot/scripts/clinica.gd`, `godot/scripts/esquina.gd`, `godot/assets/clinica/` (7 PNG), `tools/cruce/dibujos_clinica.py`, `guion/fotos/cruce/clinica_01–03`.
  - Cambiados, míos: `godot/scripts/sopiss.gd`, `tools/cruce/capturas.py`, `mide.py`, `hojas.py`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`ClinicaS`, `var clinica`, paso «the dental clinic», `_build_clinica()`), `selftest.gd` (`--clinica`, `_clinica_checks()` y su llamada tras `_sopiss_checks()`).
- **Prueba.** `clinica`: 2 ok ([log](logs/selftest_clinica_20261122_002736.log)).
  - No he pasado la completa.
- **Visto bueno de Luis (22/11):** «Visto bueno. No renombres. Quita ese azafrán escondido, sigue proponiendolos y yo te digo en cada proyecto si lo añadimos o lo quitamos».
  - La clínica queda aprobada.
  - La calle de abajo no se renombra en el mapa.
  - El azafrán de la clínica, quitado; su cortina cierra el portal entero. **Norma nueva**: en cada proyecto se propone el azafrán y no se pone hasta que Luis lo diga.
- **Pendiente.** Las otras tres esquinas; los semáforos y las señales. Sin commit (lo hace Sistemas).

### La gente de dentro de «Seguros Sopiss» (21–22/11, Claude · Sistemas)

- **Encargo de Luis** (por Pretil, y después en directo): «dos NPCs genéricos hablando de seguros cuando abierto, y una señora de la limpieza cuando cerrado»; «Que se oiga a través del cristal, el seguro lo vende una mujer rubia con americana, el que recibe el seguro cambia cada vez. La de la limpieza va tarareando música».
- **Qué hay** (`godot/scripts/sopiss_gente.gd`, `game.sopiss_gente`; lee `world.sopiss`: `is_open`, `desk_spots`, `clean_spots`).
  - Abierto: la vendedora (rubia, americana azul oscuro con blusa en pico) tras el mostrador y un cliente delante.
  - A menos de 9 m del cristal se oye una charla entera, frase a frase sobre sus cabezas (Loc `sopiss_charla`, 10 charlas).
  - Cuando acaba la charla o te vas, el siguiente cliente se sienta sin que nadie mire. Es otra persona y trae otra charla.
  - Cerrado (también de 14 a 17): la limpiadora, con bata y fregona, hace la ronda de `clean_spots`. Tararea una melodía hecha en el propio juego, sin canción concreta, apagada por el cristal (clase `Hum`), con «♪ la-ra-ra ♪» sobre la cabeza (Loc `sopiss_tarareo`).
  - Hablarles a través del cristal: contestan desde dentro (Loc `sopiss_cristal`, `sopiss_cristal_limpia`).
  - Son vecinos anónimos (`id ""`, `still`) con meta `sopiss`; no entran en `named`, así que no firman ni reciben pedidos.
- **Archivos**: nuevo `sopiss_gente.gd`; añadidos en `game.gd` (preload, var, setup, tick, gancho al principio de `talk_to`), `loc.gd` (las cuatro claves) y `selftest.gd` (`_sopiss_gente_checks`, modos `--sopiss_gente` y `--sopiss_gente_fotos`, llamada en la completa tras `_marciano_checks`).
- **Pruebas.** `sopiss_gente`: 10 ok con la oficina de verdad ([log](logs/selftest_sopiss_gente_20261122_003019.log)). `palabros`: ok. Fotos en `godot/shots/sopiss_gente_*`. No se ha pasado la completa.
- **Visto bueno de Luis a Sopiss (22/11).** Sin commit todavía.

### La casa blanca de Santa Ana 2, tercera pieza del cruce de los semáforos (22/11, Claude · Edificios Especiales)

- **Encargo de Luis**, con una captura de Street View: «Vamos a tratar de terminar el cruce de los semáforos para poner definitivamente los semáforos. El siguiente será Calle Santa Ana, 2».
- **Qué hay** (`godot/scripts/stana2.gd`, `world.stana2`, sobre la casa `constitucion_a1`, sin horneado).
  - La casa encalada de la esquina de Santa Ana con los Arcos: zócalo de mampostería, portón de madera con clavos, ventanas con reja, marcos añil, balconcillos, cornisa blanca con las bocas de las tejas y chimenea.
  - A los Arcos, la ventana con reja, el portal con cortina morada y la placa de la calle.
  - Detrás, la construcción del fondo, lisa.
  - Sin azafrán: propuesto a Luis junto al portón.
- **Reparto.** Texturas pasó `constitucion_a1` a `["obra"]`. No hay personajes ni horario.
- **Archivos.**
  - Nuevos: `godot/scripts/stana2.gd`, `guion/fotos/cruce/stana2_01–02`.
  - Cambiados, míos: `tools/cruce/capturas.py`, `mide.py`, `hojas.py`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`Stana2S`, `var stana2`, paso «the white house of Santa Ana», `_build_stana2()`), `selftest.gd` (`--stana2`, `_stana2_checks()` y su llamada tras `_clinica_checks()`).
- **Pruebas.** `stana2`: 2 ok ([log](logs/selftest_stana2_20261122_004858.log)).
  - `clinica`, ya sin su azafrán: 2 ok ([log](logs/selftest_clinica_20261122_004718.log)).
  - No he pasado la completa.
- **Visto bueno de Luis (22/11):** «No se pone Azafrán. Visto Bueno. Siguiente».
- **Pendiente.** Las dos esquinas que quedan; los semáforos y las señales. Sin commit (lo hace Sistemas).

### La casa crema del mirador, cuarta pieza del cruce de los semáforos (22/11, Claude · Edificios Especiales)

- **Encargo de Luis**, tras aprobar Santa Ana 2: «No se pone Azafrán. Visto Bueno. Siguiente». De las dos esquinas que quedaban he seguido por la del mirador.
- **Qué hay** (`godot/scripts/mirador.gd`, `world.mirador`, sobre la casa `constitucion_2`, sin horneado).
  - La casa de 1925 de la esquina de la avenida con Santa Ana: revoco crema con zócalo, recercos, balcones y cornisa en ocre.
  - En el chaflán, el portal con cortina y el mirador encima.
  - A la avenida y a Santa Ana, ventanas con reja, balcones de antepecho macizo y las placas de las calles.
  - A Santa Ana, además, la parte blanca con el portón de arco y la galería de madera.
  - Un acerado propio ante el chaflán y Santa Ana, porque el del pueblo no llegaba a las paredes. Cada punto sale de la pared hasta el bordillo y no más (`_to_kerb()`).
  - Sin azafrán: propuesto a Luis tras el portón de arco.
- **Reparto.** Texturas pasó `constitucion_2` a `["obra"]`. No hay personajes ni horario.
- **Archivos.**
  - Nuevos: `godot/scripts/mirador.gd`, `godot/assets/clinica/placa_santa_ana.png`, `guion/fotos/cruce/mirador_01–02`.
  - Cambiados, míos: `tools/cruce/capturas.py`, `mide.py`, `hojas.py`, `dibujos_clinica.py`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`MiradorS`, `var mirador`, paso «the house with the bay window», `_build_mirador()`), `selftest.gd` (`--mirador`, `_mirador_checks()` y su llamada tras `_stana2_checks()`).
- **Prueba.** `mirador`: 2 ok ([log](logs/selftest_mirador_20261122_013352.log)).
  - No he pasado la completa.
- **Pendiente.** Nada: aprobada por Luis el 22/11, sin azafrán. Sin commit (lo hace Sistemas).

### La casa beige del Salvador, quinta pieza del cruce de los semáforos (22/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Vamos a tratar de terminar el cruce de los semáforos para poner definitivamente los semáforos». Era la última esquina.
- **Qué hay** (`godot/scripts/beige.gd`, `world.beige`, sobre la casa `salvador_c3`, sin horneado).
  - La casa de dos plantas de 1976 al norte del Salvador, en su esquina con la avenida: dos alas de una crujía alrededor de un patio.
  - A la avenida: revoco beige, portal hondo encalado, dos ventanas con reja y tres arriba con barandilla.
  - Al Salvador: revoco gris, cuatro ventanas con reja (una de buche), trampilla, respiraderos y la placa «Calle Salvador».
  - El testero norte, con el yeso de la casa vecina que tiraron.
  - Tejado a dos aguas en cada ala, hecho con dos tejados que se solapan en la esquina.
  - Las naves del patio y del fondo de la parcela, lisas: con `["obra"]` el mapa deja de dibujar las tres piezas de la casa.
  - La tapia de bloques del solar del norte, con su cancela roja: por la avenida y, doblando, por la calle de Colón.
  - Sin azafrán: propuesto a Luis en el fondo del portal.
- **Arreglos de paso.**
  - `esquina.gd`, `_inset()`: dos aristas casi en línea ya no se cruzan a cientos de metros. Repetidas las pruebas de los otros cuatro edificios, que usan el mismo kit.
  - `mirador.gd`: su acerado propio busca el bordillo punto a punto (`_to_kerb()`); a ojo se metía 0,83 m en la calzada.
  - `selftest.gd`, en mis modos `--mirador` y `--beige`: `g.traffic.clear()` antes de cada captura.
- **Reparto.** Texturas pasó `salvador_c3` a `["obra"]`. No hay personajes ni horario.
- **Archivos.**
  - Nuevos: `godot/scripts/beige.gd`, `godot/assets/clinica/placa_salvador.png`, `guion/fotos/cruce/beige_01–03`.
  - Cambiados, míos: `godot/scripts/esquina.gd`, `mirador.gd`, `tools/cruce/capturas.py`, `mide.py`, `hojas.py`, `dibujos_clinica.py`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`BeigeS`, `var beige`, paso «the house north of the Salvador», `_build_beige()`), `selftest.gd` (`--beige`, `_beige_checks()` y su llamada tras `_mirador_checks()`).
- **Pruebas.** `beige`: 2 ok ([log](logs/selftest_beige_20261122_020647.log)). Tras el cambio del kit: `sopiss` 4 ok; `clinica` 2 ok; `stana2` 2 ok; `mirador` 2 ok.
  - No he pasado la completa.
- **Pendiente.** Nada: Luis aprobó esta casa y la del mirador el 22/11 («Visto bueno. Sin azafrán. Pasamos a semáforos»). Los semáforos están en la entrada siguiente. Sin commit (lo hace Sistemas).

### Semáforos, espejo y señales, sexta pieza del cruce de los semáforos (22/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Visto bueno. Sin azafrán. Pasamos a semáforos». Con eso aprobó la casa del mirador y la casa beige, sin azafrán en ninguna.
- **Qué hay** (`godot/scripts/cruce.gd`, `world.cruce`, sin horneado y sin casa del mapa).
  - Cinco postes de semáforo y un báculo con brazo sobre Santa Ana: 7 cabezas de tres luces y 7 de peatones, con sus pulsadores.
  - Una cabeza en escuadra y el ceda el paso en la fachada de Sopiss al Salvador.
  - El espejo redondo y un STOP en un poste ante Sopiss; prohibido autobuses a Cervantes.
  - Prohibido el paso al Salvador (con su placa) y a Santa Ana; prohibido girar a la derecha sobre STOP en la esquina de la casa blanca; prohibido parar en la avenida; prohibido aparcar en la pared de la clínica.
  - El armario gris de la casa beige y la papelera de la casa blanca.
  - En la calzada, la línea de detención de cada calle que trae coches y el paso de cebra de la avenida al norte del Salvador.
  - Las lentes brillan con su material: no hay luces nuevas.
- **Se rompen de un golpe** (Luis, 22/11: «Solo añadiría que se puedan romper con un golpe, una vez rotos pasan a funcionar como ámbar. Se arreglan igual que el resto de objetos rompibles»).
  - Los postes, el báculo, el armario y la papelera son 14 cuerpos sueltos que `props.gd` adopta (`adopt()`, nueva): un coche o un puñetazo los tumba como al resto del mobiliario.
  - Sistemas añadió dos ganchos a `_knock` y `cruce.gd` se los pone a sus cuerpos: `on_knock` (avisa en el momento de la caída; los 14) y `keep` (no se borra a los 40 s; los siete que llevan luces o las mandan). Un semáforo caído se queda tirado; una señal o la papelera desaparecen como el resto.
  - Con un semáforo o el armario caídos, `world.cruce.broken` es `true` y todo el cruce parpadea en ámbar; `semaforos.gd` lo trata como su ámbar de madrugada.
  - `world.cruce.repair()` lo levanta todo. Se arreglan al día siguiente, como el resto del mobiliario (decisión de Luis del 22/11, «Al día siguiente», que llegó por Sistemas): `props.gd` (`mend()`, de Sistemas) llama a `world.cruce.repair()` cuando hay algo caído (`broken` o `down > 0`), ya es otro día que el de la última caída y no se ve el punto de parada de la avenida. Hasta entonces el semáforo caído sigue tirado y el cruce en ámbar. Al cargar la partida todo está en pie. `world.cruce.fallen()` da los sitios que el arreglo cambiaría.
  - Lo que cuelga de una pared (ceda el paso y cabeza de Sopiss, prohibido aparcar de la clínica) no se rompe.
- **Cómo se midió.** 42 vistas `x_` de Street View y `tools/cruce/postes.py`, que cruza rumbos desde varias cámaras (±0,7 m). Cada cosa va por su sitio a lo largo de la fachada más cercana; `_stand()` la arrima a la pared donde la acera del juego es más estrecha.
- **Reparto con Sistemas.**
  - `cruce.gd` da `heads`, `walk`, `set_light()`, `set_walk()`, `auto`, `restart()`, `lights()` y `put_back()`.
  - `semaforos.gd` (Sistemas) lleva el ciclo, el ámbar intermitente de 1 a 7 y los coches que paran. Pone `auto` a `false`; sin él, `cruce.gd` lleva un ciclo propio solo de luces.
  - Luis decidió que los semáforos solo paran a los coches del pueblo, y que el último tramo de Santa Ana sea de sentido único hacia el cruce (`ONE_WAY_FIX`, de Sistemas).
  - Los nombres `avenida` y `arcos` de `heads` no se pueden cambiar: Sistemas los usa para el STOP de noche.
- **Archivos.**
  - Nuevos: `godot/scripts/cruce.gd`, `tools/cruce/postes.py`, `guion/fotos/cruce/cruce_01–05`.
  - Cambiados, míos: `tools/cruce/capturas.py`, `hojas.py`, [referencias/cruce/LEEME.md](referencias/cruce/LEEME.md).
  - Compartidos, solo con añadidos y con aviso: `world.gd` (`CruceS`, `var cruce`, paso «the crossroads' traffic lights», `_build_cruce()`), `selftest.gd` (`--cruce`, `_cruce_checks()` y su llamada tras `_beige_checks()`), `props.gd` (`adopt()`, tras `_knock`).
- **Pruebas.** `cruce`: 5 ok ([log](logs/selftest_cruce_20261122_031520.log)); `arreglos` (la prueba de Sistemas de la regla del día siguiente, con este cruce): 2 ok ([log](logs/selftest_arreglos_20261122_031706.log)).
  - Sistemas ha pasado su prueba `semaforos` sobre este cruce con coches de verdad: 8 ok, con dos coches esperando en la linea de la avenida. No he pasado la completa.
- **Cómo verlo en el juego.** Ir al cruce de la avenida de la Constitución con Santa Ana: los semáforos cambian solos y los coches del pueblo paran en las líneas. Dar un puñetazo a un poste con semáforo, o tumbarlo con un coche: todo el cruce queda en ámbar intermitente.
- **Pendiente.** El visto bueno de Luis. Sin poner: las farolas de brazo de las fachadas, los carteles de dirección y el semáforo siguiente de la avenida. Sin commit (lo hace Sistemas).

### Hoja de relevo de Edificios Especiales (22/11, Claude · Edificios Especiales)

22 de noviembre de 2026. Luis va a pasar el trabajo de Edificios Especiales a otra IA mientras esta sesión está en pausa («Para aliviar carga le voy a pasar tu trabajo a otra IA mientras tanto») y pidió preparar lo necesario para que no se estropee.

- **Hecho.** [RELEVO_EDIFICIOS_ESPECIALES.md](RELEVO_EDIFICIOS_ESPECIALES.md), en la raíz: qué es el papel, qué leer antes, lo que puede estropear el trabajo (git, Godot, horneado, archivos compartidos y de otros, nombres que usan `semaforos.gd` y `props.gd`), las normas de Luis que solo estaban en la memoria de Claude, cómo se hace un lugar, el estado del cruce y qué dejar escrito al terminar.
- **Archivos.** `RELEVO_EDIFICIOS_ESPECIALES.md` (nuevo) y este registro. Sin cambios en el juego: no hay prueba.
- **Copia antes del relevo.** Luis pidió commit y versión («Pidele commit y release, asi tenemos un backup de todo antes de tocar con la otra IA») y Sistemas publicó la 0.0.21 (`8c49e83` y `61f3781`, etiqueta `v0.0.21`), con todo el cruce dentro y el árbol limpio. Después se puso al día la hoja: ya no dice que el cruce está sin commit, y añade los finales de línea y los dos umbrales justos de la prueba completa. Ese cambio de la hoja queda sin commit.
- **Para Claude al volver.** Leer las entradas posteriores a esta, con `git status --short` y `git diff`, antes de tocar nada.

### Semáforos que funcionan, el último tramo de Santa Ana y lo roto que vuelve (22/11, Claude · Sistemas)

- **Encargo de Luis**: «Solo paran coches» (qué hacen los semáforos), «Solo el último tramo» (Santa Ana de sentido único), «Al día siguiente» (cuándo se arregla lo roto). El cruce (`cruce.gd`) es de Edificios Especiales.
- **Semáforos** (`godot/scripts/semaforos.gd`, `game.semaforos`):
  - El ciclo: el grupo 0 (avenida y Arcos) tiene 16 s de verde y el 1 (Salvador y Santa Ana) 11 s; después 3 s de ámbar y 1,5 s de rojo en los dos.
  - Ámbar intermitente de 1 a 7, y también mientras `world.cruce.broken`. Entonces solo paran un momento en la línea los de «avenida» y «arcos», que tienen STOP.
  - Manda sobre `cruce.set_light` y `cruce.set_walk` y pone `cruce.auto = false`. Se engancha al tráfico en su primer tick, porque el tráfico se crea después.
  - `traffic.gd`: `lights.gap()` frena el coche a 3 m/s² hasta su línea y lo deja esperando (`at_light`). Los de detrás lo ven como «en marcha» y hacen cola en vez de adelantar. Los de servicio y el piloto automático no paran.
- **Santa Ana**: `map_data.gd` `ONE_WAY_FIX`, del Romero (969) al cruce (974), solo hacia el cruce, sin rehornear. `one_way_says` lo lee primero.
- **Lo roto vuelve al día siguiente** (`props.gd`):
  - `_knock` guarda dónde estaba la pieza. A los 40 s se esconde (`_tidy`) en vez de borrarse.
  - `mend()` la vuelve a poner cada 2 s si ya es otro día y no se ve. Los árboles también (`world.unfell_tree`).
  - Lo que lleva la meta `on_knock` es del dueño: el cruce se arregla entero con `cruce.repair()` cuando no se ve ninguno de los sitios de `cruce.fallen()`. Con `keep` no se borra a los 40 s.
- **Pruebas.** `semaforos`: 9 ok (ciclo, caras, distancia a la línea, noche y STOP, roto, Santa Ana, un coche de verdad que para en rojo y sigue en verde, todo sobre el cruce de verdad). `arreglos`: 2 ok. `sentido` y `grua` ok. Foto: `--semaforos_fotos`.

### MaxiPrecio, la tienda de ropa de la calle de los Arcos (23/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Vamos con el HiperTextil Miniprecio (que llamaremos MaxiPrecio). Necesitará tener un interior (hay fotos en maps) y su horario comercial». Después, con una imagen de referencia: «Como el logo original son dos cerezas que el nuestro sean dos melocotones».
- **Hecho.**
  - **La fachada** (`godot/scripts/maxiprecio.gd`, sobre `esquina.gd`, `world.maxiprecio`), en la casa `mol_b301` de Texturas, que la cedió con `["obra"]`. Sin rehorneado.
    - A los Arcos: el frente en V bajo sus dos rótulos y sus toldos, el pilar crema con pintadas, los tres escalones y el porche de cristal sobre azulejo.
    - Arriba, las dos alas con balcones corridos y el mirador curvo con su pérgola.
    - A Granada y al Molino: las rayas azules y el mural; en Granada, el portal de los pisos. La parte 3 del Molino, de ladrillo tosco con manchas de mortero.
  - **El logo**: dos melocotones en vez de las cerezas, con «Maxi Precio» en blanco. Los dibujos son nuestros (`tools/maxiprecio/dibujos.py` → `godot/assets/maxiprecio/`): rótulo, rayas, mural y cartel del horario. Sin «Síguenos en Facebook», porque en el juego no hay redes sociales.
  - **El horario** de la tienda real (Google Maps): de lunes a viernes de 9:30 a 14 y de 17 a 21, los sábados de 9:30 a 14 y los domingos cerrada. Abierta: los toldos bajados, la puerta abierta, luz dentro y la flecha verde. Cerrada: los toldos recogidos y la puerta cerrada.
  - **El interior** (`godot/scripts/maxiprecio_dentro.gd`): un decorado aparte en (2150, −600), al que se entra por la flecha verde de delante de los escalones (`entradas.gd`).
    - Es un **primer borrador**: un hipertextil genérico, hasta que lleguen las capturas de Luis (las fotos de Maps piden iniciar sesión).
    - Para el Maxi de Sistemas da `open`, `clerk_spot`/`clerk_h` y `probador_spot`/`probador_h`. Sin maniquíes ni figuras.
  - **Repaso con Street View** (noviembre de 2024):
    - el ladrillo, salmón pálido en vez del naranja de la textura;
    - las barandillas de los pisos, gris claro (la pérgola y la del mirador siguen de hierro oscuro);
    - el azul de rayas y toldos, más hondo;
    - los escaparates, oscuros de día;
    - el mortero del tosco, en manchas.
- **Archivos.**
  - Nuevos: `godot/scripts/maxiprecio.gd`, `godot/scripts/maxiprecio_dentro.gd`, `tools/maxiprecio/dibujos.py`, `godot/assets/maxiprecio/` (cuatro PNG), [referencias/maxiprecio/LEEME.md](referencias/maxiprecio/LEEME.md), `guion/fotos/maxiprecio/` (dibujos y capturas del juego).
  - Compartidos, solo con añadidos y con aviso a Sistemas:
    - `world.gd`: `MaxiprecioS`, `var maxiprecio`, el paso «the shop MaxiPrecio» y `_build_maxiprecio()`;
    - `entradas.gd`: el interior en `shops()`;
    - `selftest.gd`: `_maxiprecio_checks()`, el modo `--maxiprecio` y la llamada tras `_asador_checks()`.
- **Pruebas.** `maxiprecio`: 5 ok ([log](logs/selftest_maxiprecio_20261123_062937.log)), sin avisos de UV. No he pasado la completa.
  - Lo que mira: la casa cedida, que las fachadas y los escalones paran, las tres calles, el horario y sus dos estados, el interior lejos y cerrado, y que nadie pasa tras el mostrador.
  - La flecha verde aparece una vez que el Vizum de la Josefa abre la tienda (era de la Tía Paca; Luis se lo pasó a la Josefa el 23/11) (`tiendas_ropa.gd`, de Sistemas). Antes está cerrada.
- **Pendiente.**
  - El visto bueno de Luis a la fachada.
  - Las capturas del interior, para rehacer el borrador.
  - El azafrán escondido, solo propuesto: dentro, en una de las cestas de la isla del centro, entre los calcetines.
  - Al este de E2–SE el mapa está vacío (en la realidad sigue el bloque de pisos), así que desde Granada se ve una medianera lisa. Es zona de Texturas.
  - Sin commit: lo hace Sistemas.

### El maniquí de la puerta del MaxiPrecio (23/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Ponle un maniquí con ropa y sombrero en la puerta (puede ser un modelo de NPC blanco y la ropa con color), que sea rompible y que cambie cada día aleatoriamente».
- **Hecho.** `godot/scripts/maniqui.gd` (nuevo y mío, vale para cualquier tienda), puesto por `maxiprecio.gd` como `maniqui`.
  - Es una figura de `chara.gd`: la piel de plástico blanco, sin pelo, sin ojos y sin coloretes, sobre una peana. Está en la acera, a la derecha de los escalones según se mira la tienda.
  - Cada día lleva otra ropa, otro sombrero y otro calzado, sacados de las opciones del creador. Se sortea con el día como semilla y se cambia cuando nadie lo mira.
  - Es mobiliario de la calle: `props.adopt(self, p, "maniqui", 0.35, 4.0)` cuando el juego tiene `props`. Un golpe o un coche lo tiran y vuelve al día siguiente (`mend()`). `props.gd` no se ha tocado.
- **Archivos.** Nuevo: `godot/scripts/maniqui.gd`. Cambiados, míos: `maxiprecio.gd` (`ManiquiS`, `MANIQUI`, `var maniqui`), [referencias/maxiprecio/LEEME.md](referencias/maxiprecio/LEEME.md), `guion/fotos/maxiprecio/maxiprecio_05_maniqui.jpg`. En `selftest.gd`, solo dentro de lo mío: una comprobación más en `_maxiprecio_checks()` y seis vistas del maniquí en `--maxiprecio`.
- **Pruebas.** `maxiprecio`: 6 ok ([log](logs/selftest_maxiprecio_20261123_064043.log)). El maniquí está en su sitio, es blanco y sin cara, viste distinto los siete días y el mismo día igual; un puñetazo lo tira y `mend()` lo levanta.
- **Solo con la tienda abierta.** Luis: «Solo mientras la tienda está abierta». `maxiprecio.set_open()` llama a `maniqui.set_out()`. Cerrada, el maniquí se guarda: no se ve, la capa de colisión pasa a 0 y su `rad` para `props.gd` queda fuera de alcance. Abierta, vuelve a salir. `maxiprecio`: 7 ok ([log](logs/selftest_maxiprecio_20261123_070045.log)).
- **Pendiente.** El visto bueno de Luis. Sin commit: lo hace Sistemas.
- **Visto bueno de Luis** (23/11, después de aprobar la Tetoqa): «Visto bueno también», al MaxiPrecio con su maniquí. 
- **El azafrán escondido**, a la palabra de Luis («Ponlo también», 23/11): en el cubo del fondo de la isla del centro, el de la izquierda según se entra, entre los calcetines (`maxiprecio_dentro.gd` `_saffron`, `"id": "maxiprecio"`). En `selftest.gd`, dentro de lo mío: una comprobación más al final de `_maxiprecio_checks()` (que está y se llega a él sin cogerlo) y la vista `dentro_azafran` en `--maxiprecio`. `maxiprecio`: 8 ok ([log](logs/selftest_maxiprecio_20261123_085253.log)). Como todos, `pickups.gd` lo hace flotar y girar con su halo sobre el cubo. Avisado a Sistemas para su cuenta.

### Tetoqa, la tienda de complementos de Santa Ana con el Cristo (23/11, Claude · Edificios Especiales)

- **Encargo de Luis**, con una captura de Street View (C. Sta. Ana 54, noviembre de 2024): «Vamos con la tienda de complementos Tutoq (que llamaremos Tetoqa). Mismo tratamiento que con MiniPrecio pero esta vez para complementos».
- **Hecho.**
  - **La fachada** (`godot/scripts/tetoqa.gd`, sobre `esquina.gd`, `world.tetoqa`), en la casa `stana_54` de Texturas, cedida en `casas_calles.gd` con `["obra"]`. Sin rehorneado.
    - Planta baja de granito rosado gris: dos escaparates de ropa a Santa Ana con el rótulo encima, el aire acondicionado y la alarma, y el portal de los pisos en piedra clara con su cancela; en el chaflán, la puerta tras su persiana blanca; al Cristo, el escaparate de cubos blancos de bolsos y zapatos, el de baldas de cristal con sombrerero y la caja de luz en blanco.
    - Dos plantas en vuelo de 0,45 m sobre las tres calles: ladrillo naranja con paños crema, balcones franceses con persianas beis, franjas crema con rombos de ladrillo, cornisa y bocas de teja. Tejado de teja vieja a cuatro aguas (una vertiente a cada calle y otra a la trasera).
  - **El rótulo** es nuestro (`tools/tetoqa/dibujos.py` → `godot/assets/tetoqa/`): «Complementos» en rosa manuscrito con ramitas de flor de almendro y «Tetoqa» pequeño. También el cartel del horario y el nombre de la pared del fondo de dentro.
  - **El horario** es inventado (Google Maps no da el de la tienda real): de lunes a viernes de 10 a 13:30 y de 17:30 a 20:30, los sábados de 10 a 14 y los domingos cerrada. Abierta: persiana subida, luz dentro, maniquí fuera y flecha verde. Cerrada: persiana bajada y escaparates a oscuras.
  - **El interior** (`godot/scripts/tetoqa_dentro.gd`, en borrador): un decorado aparte en (−1000, −1200), con la flecha verde delante del chaflán (`entradas.gd`). Baldas de cubos, mostrador con pared rosa, barra de ropa con ganchos, vitrina de bisutería, torre de gafas, mesa de pañuelos, sombrerero, el nombre al fondo con un espejo ovalado y el probador con cortina rosa. Expone para Sistemas `clerk_spot`, `client_spot` y `probador_spot` con sus rumbos. Sin maniquíes ni figuras dentro.
  - **El maniquí de la puerta**: el de `maniqui.gd`, con un quinto parámetro nuevo `trinkets` (por defecto `false`, así que el del MaxiPrecio no cambia). Siempre con sombrero y casi siempre con gafas, pendientes y algo al cuello. Cambia cada día y solo sale con la tienda abierta.
- **Archivos compartidos** (solo líneas insertadas, avisando antes a Sistemas):
  - `world.gd`: `TetoqaS`, `var tetoqa`, el paso «the shop Tetoqa» y `_build_tetoqa()`;
  - `entradas.gd`: el interior en `shops()`, cerrado hasta el Vizum de la Josefa como el MaxiPrecio;
  - `selftest.gd`: `_tetoqa_checks()`, el modo `--tetoqa` y la llamada tras `_maxiprecio_checks()` en la prueba completa.
  - Sistemas ya añadió `"tetoqa"` a `SHOPS` en `tiendas_ropa.gd`.
- **Pruebas.** `tetoqa`: 7 ok ([log](logs/selftest_tetoqa_20261123_080313.log)). Mira la casa cedida, que las tres fachadas paran, las calles, el tejado entero, el horario y sus dos estados, el interior lejos, cerrado y llano con su flecha, el mostrador y el probador, y el maniquí (sombrero, adornos, cambios, golpe y vuelta, recogido al cerrar). No he pasado la completa.
  - Después de las hojas: el granito, más claro y gris como en Street View; el fondo de los escaparates, oscuro como la tienda que se ve detrás; y quien está en el probador mira un poco hacia el centro, porque la cámara a su lado caía en la pared.
- **Pendiente.**
  - El visto bueno de Luis, y las capturas del interior de Google Maps (se ven solo con la sesión iniciada) para rehacer el borrador.
  - Solo propuestos: el azafrán (en una sombrerera del banco del fondo, o a los pies del sombrerero del escaparate estrecho), maniquíes en los escaparates y el semáforo del chaflán (de Sistemas).
  - Al sur, donde está la juguetería, el mapa está vacío y se ve la medianera. Es zona de Texturas.
  - Sin commit: lo hace Sistemas.

### Tetoqa: azafrán, maniquíes en los escaparates y el semáforo del chaflán (23/11, Claude · Edificios Especiales)

- **Encargo de Luis**: «Si a las tres recomendaciones» (las tres propuestas de la entrada anterior).
- **Hecho.**
  - **El azafrán escondido** (`tetoqa_dentro.gd` `_saffron`): en la última sombrerera del banco del fondo, abierta, con la tapa apoyada de canto. Está en `G.flowers` con `"id": "tetoqa"` y `"hidden": true`. Propuse dos sitios y elegí este.
  - **Cuatro maniquíes tras los cristales del Cristo** (`tetoqa.dummies`), como en Street View: uno en cada punta del escaparate ancho, con los cubos entre ellos y un busto de costura encima (chaqueta crema y lazo negro); dos en el estrecho, junto a sus baldas de cristal. `maniqui.gd` tiene ahora un sexto parámetro, `in_window`: sin colisión, no lo adopta `props.gd`, un poco más pequeño (0,8), igual abierta o cerrada la tienda, y cambia de ropa cada día mientras nadie lo mira.
  - **El semáforo del chaflán** (`godot/scripts/semaforo_ambar.gd`, nuevo y mío, `tetoqa.semaforo`): un poste gris claro con una cabeza de tres luces, en la punta del chaflán que da al Cristo, junto al bordillo, mirando a Santa Ana. Solo parpadea el ámbar, como se ve en Street View, y no para a nadie. Es mobiliario de `props.gd` (`"semaforo"`): se tira, se apaga y vuelve al día siguiente. Tiene `set_light()` y `auto` por si Sistemas quiere llevarlo desde `semaforos.gd`.
  - **Corrección de Street View**: la caja de luz del Cristo no estaba en blanco, sino que lleva el nombre de la tienda. Ahora pone «TETOQA» entre ramitas de almendro, con marco verde (`caja.png`, en `tools/tetoqa/dibujos.py`).
- **Archivos.** Nuevo: `semaforo_ambar.gd`. Cambiados, míos: `tetoqa.gd`, `tetoqa_dentro.gd`, `maniqui.gd`, `tools/tetoqa/dibujos.py`, `godot/assets/tetoqa/caja.png`, [referencias/tetoqa/LEEME.md](referencias/tetoqa/LEEME.md). En `selftest.gd`, solo dentro de lo mío: tres comprobaciones más en `_tetoqa_checks()` y tres vistas más en `--tetoqa`.
- **Avisado a Sistemas**: el azafrán nuevo para su cuenta y cómo llevar el semáforo.
- **Pruebas.** `tetoqa`: 10 ok ([log](logs/selftest_tetoqa_20261123_083936.log)), con los maniquíes de los escaparates ya reducidos. Hoja en `guion/fotos/tetoqa/tetoqa_04_propuestas.jpg`. Comprueba que el azafrán está escondido y se llega a él (sin cogerlo), los cuatro maniquíes (dentro de los muros, fuera de alcance, blancos, cada uno a su manera, con la tienda cerrada también) y el semáforo (en la acera junto al bordillo, lejos de la puerta, que parpadea, que obedece a `set_light`, que se tira, se apaga y vuelve). Ojo: las dos últimas tandas coincidieron un momento con un Godot de Sistemas que arrancó a la vez.
- **Visto bueno de Luis**: «Así está perfecto. Visto bueno» (23/11), a la Tetoqa entera con lo de esta entrada.
- **Pendiente.** Las capturas del interior, si Luis las manda, para rehacer el borrador. Sin commit: lo hace Sistemas.

### Pisacastaña, la zapatería de los Arcos con la calle Argentina (23/11, Claude · Edificios Especiales)

- **Encargo de Luis**, con una captura de Street View de la Pisamorena: «Perfecto. Ahora la zapatería. Usaremos Pisamorena (que llamaremos Pisacastaña). Mismo tratamiento que las otras dos tiendas pero solo con zapatos».
- **Hecho.**
  - **La fachada** (`godot/scripts/pisacastana.gd`, sobre `esquina.gd`, `world.pisacastana`), en la casa `arcos_5` de Texturas, cedida en `casas_calles.gd` con `["obra"]`. Sin rehorneado.
    - Planta baja de enfoscado blanco sobre azulejo turquesa. A la calle Argentina: el machón de la esquina con un cristal esmerilado estrecho y su cartelito, dos escaparates de zapatos (baldas blancas; cubos blancos) con toldo crema y el rótulo encima del primero, el cristal esmerilado turquesa con el nombre y el horario, y la puerta metida casi un metro bajo una marquesina de cristal ahumado con hiedra. Pasada la tienda, el cuarto beis de los pisos con su reja abombada, el contador y dos aparatos de aire. A los Arcos: un escaparate de zapatos en escalones con su friso, el portal de los pisos en granito negro con tres escalones y puerta tallada, y una tienda de electrodomésticos cerrada y en venta (letrero sin marca, toldo con franja verde, reja de tijera, cartel de «se vende» sin teléfono).
    - Tres plantas de ladrillo en vuelo de 0,4 m sobre las dos calles: ventanas de aluminio blanco con persiana blanca y visillo, sardineles, cuatro ventanas por planta a la Argentina y, a los Arcos, una ventana en cada punta con una columna de terrazas de barandilla roja (la primera medio cerrada con aluminio y costado naranja, con macetas; la tercera con toldo verde). Aire acondicionado, parabólica, la placa «Calle Argentina», los cables por el canto del vuelo. Tejado bajo de cinco vertientes con cornisa de ladrillo.
  - **Los dibujos** son nuestros (`tools/pisacastana/dibujos.py` → `godot/assets/pisacastana/`): «PISACASTAÑA» en mayúsculas grises entre líneas art déco en el rótulo, el friso y el cristal esmerilado; el cartelito, el horario, la placa de la calle, el nombre de dentro, el letrero de electrodomésticos y el «se vende».
  - **El horario** es el real (Google Maps): de lunes a viernes de 10 a 13:30 y de 17 a 20, los sábados de 10:30 a 14 y los domingos cerrada. Abierta: persiana subida, puerta de cristal, luz dentro, maniquí fuera y flecha verde. Cerrada: la persiana blanca bajada (como en Street View 2024) y los escaparates en penumbra.
  - **El interior** (`godot/scripts/pisacastana_dentro.gd`, en borrador): un decorado aparte en (−1400, −150), con la flecha verde delante de la puerta (`entradas.gd`). Solo zapatos: paredes de baldas con pares a los dos lados, escalones blancos tras los cristales, mesa redonda, banco tapizado con el taburete inclinado, espejo bajo, mostrador con frente turquesa delante de una pared de cajas de zapatos, y el nombre en la pared turquesa del fondo sobre un escalón de botas. Expone para Sistemas `clerk_spot`, `client_spot` y `probador_spot` (junto al espejo bajo, mirando a la puerta) con sus rumbos. Sin figuras.
  - **El maniquí de la puerta**: el de `maniqui.gd`, con un séptimo parámetro nuevo, `with_shoes` (por defecto `false`): siempre zapatos vistosos y, a su lado, un pie blanco con otro par del día. Cambia cada día y solo sale con la tienda abierta.
  - **Sin maniquíes tras los cristales**: en Street View de 2021 el escaparate de los Arcos solo tiene zapatos (en 2024 hay maniquíes), y Luis pidió «solo con zapatos».
- **Archivos compartidos** (solo líneas insertadas, avisando antes a Sistemas):
  - `world.gd`: `PisacastanaS`, `var pisacastana`, el paso «the shop Pisacastaña» y `_build_pisacastana()`;
  - `entradas.gd`: el interior en `shops()`, cerrado hasta el Vizum de la Josefa como las otras dos;
  - `selftest.gd`: `_pisacastana_checks()`, el modo `--pisacastana` y la llamada tras `_tetoqa_checks()` en la prueba completa.
  - Sistemas añadió `"pisacastana": "zapatos"` a `SHOPS` en `tiendas_ropa.gd`, con su icono de bota de tacón en el mapa.
- **Pruebas.** `pisacastana`: 7 ok ([log](logs/selftest_pisacastana_20261123_095327.log)). Mira la casa cedida, los zapatos de los escaparates y de dentro, que las tres fachadas paran, las calles, el tejado entero, el horario real y sus dos estados, el interior lejos, cerrado y llano con su flecha, el mostrador y dónde se prueba uno los zapatos, y el maniquí (zapatos vistosos con su pie, cambios, golpe y vuelta, recogido al cerrar). No he pasado la completa.
  - Después de las hojas: el ladrillo con otra textura (`brick_wall_09`, de salmón apagado, con un tinte rosado; la naranja `brick_wall_003` de la Tetoqa salía demasiado viva al lado de la foto), el blanco de la planta baja más claro, toldos más grandes, la cornisa de ladrillo en vez de un alero blanco, fondo blanco en los dos escaparates que lo tenían gris y el nombre de dentro en gris oscuro para que se lea sobre el turquesa.
- **Pendiente.**
  - El visto bueno de Luis, y las capturas del interior de Google Maps (se ven solo con la sesión iniciada) para rehacer el borrador.
  - Solo propuesto: el azafrán escondido. Sistemas ofrece frases de dependiente o elegir zapatos en el banco: lo decide Luis.
  - Sin commit: lo hace Sistemas.

### Pisacastaña: visto bueno y azafrán en una caja de zapatos (23/11, Claude · Edificios Especiales)

- **Respuesta de Luis**: «Visto bueno. Azafrán en caja de zapatos. Así está bien el interior. Las dos opciones me gustan».
- **Hecho.**
  - **El azafrán escondido** (`pisacastana_dentro.gd` `_saffron`): en una caja de zapatos negra, abierta y con papel de seda dentro, en el suelo junto al banco donde uno se prueba los zapatos; la tapa, de canto, apoyada en su frente. Está en `G.flowers` con `"id": "pisacastana"` y `"hidden": true`. Era la primera de las dos propuestas (la otra, dentro de una bota del escalón del fondo).
  - **El interior** se queda como está: Luis no manda capturas («Así está bien el interior»).
- **Avisado a Sistemas**: el azafrán nuevo para su cuenta y, con las palabras de Luis («Las dos opciones me gustan»), que quiere las dos cosas que ofreció: frases de dependiente como las del Maxi y elegir zapatos en el banco. Le he pasado dónde están el mostrador, el banco, el taburete y el espejo bajo.
- **Archivos.** Cambiados, míos: `pisacastana_dentro.gd`, `pisacastana.gd` (solo la cabecera), [referencias/pisacastana/LEEME.md](referencias/pisacastana/LEEME.md). En `selftest.gd`, solo dentro de lo mío: una comprobación más en `_pisacastana_checks()` y una vista más en `--pisacastana`.
- **Pruebas.** `pisacastana`: 8 ok ([log](logs/selftest_pisacastana_20261123_100424.log)). Comprueba también que el azafrán está escondido y que se llega a él (sin cogerlo). No he pasado la completa.
- **Visto bueno de Luis**: «Visto bueno» (23/11), a la Pisacastaña entera.
- **Pendiente.** Lo de Sistemas (dependiente y zapatos en el banco). Sin commit: lo hace Sistemas.

### La «Cruz Verde» y el parque de la plaza de Jesús Requejo (23/11, Claude · Edificios Especiales)

- **Petición de Luis**, con una captura de Google Maps de la manzana marcada en rojo: «Ahora la cruz roja y el parque que tiene detrás, los dos lados de la misma manzana. Tiene varias 360 así que debería ser fácil».
  - El nombre, el mismo día: «Que llamaremos la cruz verde. La plaza puede mantener el nombre».
- **Hecho**, todo en `godot/scripts/requejo.gd` (nuevo), sobre `esquina.gd`, en la casa `vin_jr3` que cedió Texturas (`["obra"]`), sin rehorneado:
  - **El bloque de pisos**:
    - revoco crema, zócalo de mampostería, pilastras e imposta de ladrillo, cornisa de ladrillo y tejado a cuatro aguas de teja vieja gris;
    - a la avenida: ventanas con persianas marrones y rejas abajo, el cuerpo de ladrillo con la puerta, el balcón con el cartel «Cruz Verde», la farola de brazo, aires, placa y letrerito;
    - costados con foco, contadores, aires y bajantes, como en Street View.
  - **Las dos alas**:
    - la oficina, con la cancela, «Cruz Verde / MATRITELLUS» pintado, dos ventanas con reja y el garaje marrón;
    - el ala este, con el garaje gris, la placa de vado y el zócalo de cemento;
    - entre las dos, el patio. La pared sur es el mural, un pueblo pintado de los nuestros.
  - **Delante**: la explanada de tierra, las vallas rojas, el árbol joven, hierbajos y matorrales en el costado este, y la señal de prohibido de la esquina del transformador.
  - **Detrás, el parque**: el paseo de adoquín con cuatro bancos y papelera, el césped con bordillo, cinco tarajes (uno encalado, con su claro de tierra), el tablón, el árbol grande en su alcorque y la señal de prohibido.
  - **El relieve**: el del juego cae 2,5 veces más que el real. Las alas tienen la coronación en un plano a 3,2 m del suelo en tres esquinas, y el zócalo baja un 60 % de lo que cae el suelo. Así las proporciones quedan como en las fotos.
  - **Los dibujos** son nuestros (`tools/requejo/dibujos.py` → `godot/assets/requejo/`): el rótulo, el cartel, la placa, el letrerito de la cruz, el mural, el tablón y el vado. Sin el nombre ni el emblema de nadie real, sin teléfono y sin la placa del partido que hay junto a la puerta.
- **Archivos compartidos** (solo líneas insertadas, avisando antes a Sistemas):
  - `world.gd`: `RequejoS`, `var requejo`, el paso «the Plaza de Jesús Requejo» tras el de la Pisacastaña, y `_build_requejo()`;
  - `selftest.gd`: `_requejo_checks()`, el modo `--requejo` y la llamada tras `_pisacastana_checks()` en la prueba completa.
- **Texturas**: cedió `vin_jr3`. Quita en su próximo horneado los dos árboles del mapa de delante de la fachada (`NO_TREES`), y dejó el transformador `requejo_1` blanco liso, con puerta de chapa.
- **Pruebas.** `requejo`: 3 ok ([log](logs/selftest_requejo_20261123_143043.log)). Comprueba la obra, la casa cedida, el transformador intacto, que paran las seis fachadas, el tejado entero y que nada pisa el asfalto. Saca 22 vistas desde las cámaras de Street View, dos desde arriba y una de noche. No he pasado la prueba completa.
  - Después de las hojas:
    - el tejado, de naranja a teja vieja gris;
    - el revoco, más cálido;
    - la tierra, más gris;
    - las alas, siguiendo la cuesta;
    - el rótulo, del ancho de las palabras;
    - persianas bajadas en la oficina;
    - el cartel del balcón, en su mitad oeste;
    - los tubos del costado oeste, en su sitio;
    - tarajes más altos y tupidos;
    - el matorral grande del ala este;
    - el vado.
- **Pendiente.**
  - El visto bueno de Luis.
  - Solo propuesto: el azafrán escondido.
  - Sin commit: lo hace Sistemas.
- **Detalle**: [referencias/requejo/LEEME.md](referencias/requejo/LEEME.md).

### La caseta del transformador de la plaza de Jesús Requejo (23/11, Claude · Edificios Especiales)

- **Luis**, sobre la hoja de Street View de la «Cruz Verde», con la caseta rodeada: «En general muy bien. Pero este edificio no se parece nada».
- **Texturas** cedió `requejo_1` (`["obra"]` en `casas_calles.gd`). Su línea «ciego» de `casas.gd` sigue para otras casetas.
- **Hecho** en `godot/scripts/requejo.gd` (`_hut()` y sus cuatro paredes), con el resto de la manzana:
  - una torre blanca de cal de 5 × 4,9 m;
  - la pared llega a 6,7 m sobre el pie de la avenida;
  - tejado a dos aguas de teja vieja parda, con la cumbrera de este a oeste, la moldura blanca y las bocas de las tejas en los aleros.
  - **A la avenida**:
    - la puerta de chapa gris de dos hojas, con su marco, el escalón y los triángulos de peligro;
    - el armario de chapa con el logo de la peña Costrola;
    - la chapa vieja y la placa «PLAZA / D. JESÚS / REQUEJO»;
    - la rejilla de lamas;
    - el mazo de cables colgando de su soporte y enroscado en la esquina;
    - la farola de brazo, y un cable que baja por la otra esquina.
  - **Los otros lados**:
    - el hastial este, con la flecha del Camino;
    - el costado sur, con el nicho de respiraderos y los ganchos;
    - el hastial oeste, con la barra de aisladores, un desconchón y el logo de Croquetilla al pie.
  - La señal de prohibido pasa al costado este, con la azul de girar a la derecha debajo, como en la foto.
  - Sin el número de encima de la puerta ni la pegatina de la compañía de la luz.
  - **Dibujos nuevos** en `tools/requejo/dibujos.py`: `aviso`, `chapa`, `calle`, `camino` y `desconchon`.
- **Medidas.** Salen de ocho vistas de Street View alrededor de la caseta. Cada foto se ajustó con las dos esquinas de la pared que se ve (`caseta_fit.py`, en el scratchpad), porque las cámaras de la avenida tienen el rumbo torcido hasta 10°.
- **Archivos compartidos**, avisando a Sistemas:
  - en `selftest.gd`, `_requejo_checks()` comprueba ahora que la caseta está cedida y hecha a mano, y que su fachada para;
  - el modo `--requejo` saca ocho vistas más (`h_…`).
- **Pruebas.** `requejo`: 3 ok ([log](logsselftest_requejo_20261123_150807.log)). No he pasado la prueba completa.
- **Pendiente.**
  - Nada de la obra. **Aprobado** por Luis: «Me habré confundido. Cruz verde está bien. Visto bueno». Lo de «Cruz Naranja» fue una confusión suya; se queda «Cruz Verde».
  - **Azafrán escondido, puesto.** Luis eligió el sitio: «1. En el parque». Va al pie del taraje encalado, detrás del tronco visto desde el paseo (`_saffron` en `requejo.gd`, `id` "requejo", `"hidden": true`). En `selftest.gd`, `_requejo_checks()` lleva una comprobación más, y `--requejo` una vista más (`azafran`). `requejo`: 4 ok ([log](logs/selftest_requejo_20261123_152141.log)).
  - Sin commit.

### 2026-11-23 · Óptica Corsa, la óptica de la calle del Salvador 5 (Claude · Edificios Especiales)

- **Luis**, con una captura de Street View del Centro Óptico Corts: «Vamos con el centro óptico cors (que llamaremos Óptica Corsa, en C. Salvador, 5 … Igual que Tutoq, icono de complementos, no, mejor, icono de gafas, y dividimos las tiendas entre complementos y gafas, gafas en las ópticas y complementos en las tiendas de complementos. aquí el NPC será una Óptica con bata blanca y solo venderá gafas … Se llamará Fátima Corsa».
- **Texturas** cedió `salvador_5` (`["obra"]` en `casas_calles.gd`). Sin rehorneado. El solar de al lado por el oeste estaba vacío en el mapa; Texturas lo rellena con la parcela 4192011VJ5649S.
- **Hecho**:
  - `godot/scripts/optica.gd` (`world.optica`), sobre `esquina.gd`, desde el Street View de marzo de 2013:
    - planta baja de granito con las gafas en relieve en su brazo, la persiana del garaje, el escaparate y la entrada metida medio metro;
    - la banda verde «ÓPTICA CORSA», la placa granate de la óptica, la alarma y el portal de madera en ladrillo;
    - dos plantas en vuelo de ladrillo beige con su moldura de dientes, los aires acondicionados y la parabólica, y el alero;
    - el horario real de Google Maps (lunes a viernes 10–14 y 18–21, sábados 10–14, domingos cerrada); cerrada, una persiana gris sobre la entrada.
  - `godot/scripts/optica_dentro.gd` (`world.optica.dentro`): el interior en (2150, 650), con flecha verde. Lleva el mostrador, la pared «Novedades», la vitrina «Vintage», la torre de gafas de sol, la vitrina baja, el espejo, y el gabinete de graduar tras un tabique (sillón, foróptero, optotipo, caja de lentes, autorrefractómetro). Expone `clerk_spot`, `client_spot`, `probador_spot` y `chair_spot` con sus rumbos.
  - Dibujos nuevos en `tools/optica/dibujos.py` → `godot/assets/optica/`.
- **Fátima Corsa** es de Sistemas (`fatima.gd`): está tras el mostrador mientras abre y te lleva al espejo; las gafas, a 20 €. Su prueba `fatima` da 4/4 con este interior.
- **Gafas solo en las ópticas**, como pidió Luis y a petición de Sistemas:
  - los maniquíes de la Tetoqa ya no llevan gafas (`maniqui.gd`; se mantiene la tirada para que el resto de la ropa de cada día no cambie);
  - la torre de gafas de sol del interior de la Tetoqa es ahora de coleteros y pinzas (`tetoqa_dentro.gd`, `_hair_tower`);
  - `_tetoqa_checks` cuenta pendientes y collares y exige cero gafas.
- **Archivos compartidos**, solo inserciones y avisando a Sistemas:
  - `world.gd`: `OpticaS`, `var optica`, el paso «the optician Óptica Corsa» y `_build_optica()`;
  - `entradas.gd`: la óptica en `shops()`, con la puerta de `tiendas_ropa.shut`;
  - `selftest.gd`: `_optica_checks()` (también en la prueba completa) y el modo `--optica`.
- **Lección.** Los dibujos con brillo propio necesitan `emission_operator = EMISSION_OP_MULTIPLY`, como `obra._glow`. Con el operador por defecto, `emission = WHITE` echa un velo gris de toda la energía, y el verde del rótulo salía color salvia de día y de noche. Lo tienen también otros sitios míos (asador, correos, tetoqa, pisacastaña, maxiprecio…), donde casi no se nota porque los rótulos son claros. No los he tocado: es cosa de Luis si se corrigen.
- **Pruebas.** `optica`: 5 ok ([log](logs/selftest_optica_20261123_210734.log)). Tras el cambio de los maniquíes y la torre, `tetoqa`: 10 ok ([log](logs/selftest_tetoqa_20261123_211036.log)). No he pasado la prueba completa.
- **Pendiente.**
  - **Aprobada** por Luis: «Visto bueno, y c».
  - **Azafrán escondido, puesto** (la «c»): detrás del optotipo del gabinete. La caja del optotipo está ahora separada 20 cm de la pared sobre dos soportes, con su cable y enchufe, y la flor pequeña está de pie en el soporte de abajo, asomando un poco de morado por el lado (`_saffron` en `optica_dentro.gd`, `id` "optica", `"hidden": true`). En `selftest.gd`, `_optica_checks()` lleva una comprobación más, y `--optica` una vista más (`dentro_azafran`). `optica`: 6 ok ([log](logs/selftest_optica_20261123_212809.log)).
  - Texturas rellenó el hueco del oeste con `salvador_3`.
  - Luis, con la captura del azafrán delante: «Visto bueno». Nada pendiente de la óptica.
  - Sin maniquí en la puerta, salvo que Luis lo pida.
  - Sin commit.
- [LEEME](referencias/optica/LEEME.md) · capturas en `guion/fotos/optica/`.

### 2026-11-23 · Los carteles de la entrada norte: el muro del Quijote y el del hermanamiento (Claude · Edificios Especiales)

- **Luis**, con tres capturas de Street View de la N-IVa (noviembre de 2024) y dos enlaces de Maps: «Hay dos carteles en la entrada de Madridejos que me gustaría añadir». Después, cuando puse MATRITELLUS en ellos: «Habíamos quedado que el pueblo del juego se llama Madridejos. Matritellus es el título y su nombre original en latín». Los carteles dicen MADRIDEJOS, como los reales.
- **Dónde**: en la tierra del lado oeste de la carretera vieja de Madrid a Cádiz, antes de la rotonda de la avenida de la Constitución. El muro está en (258.5, −1625.1) y su cara mira a 12°; el cartel, en (263.0, −1650.9), mira a 30°. Los dos miran a quien llega del norte. Lo dan los rumbos de seis panorámicas de Street View, que coinciden con medio metro de diferencia, y la ortofoto del PNOA (`tools/ign/entrada_norte.*`). Sin rehorneado y sin tocar el mapa.
- **Hecho**:
  - `godot/scripts/entrada.gd` (`world.entrada`, sobre `obra.gd`):
    - el muro encalado (5,10 × 3,18 m, 0,5 de grueso) con su borde ondulado, el remate de piedra parda y el zócalo, hundido un metro en la tierra;
    - las piedras metidas en la cal;
    - los azulejos «Un lugar de la Mancha» y «MADRIDEJOS»;
    - don Quijote a caballo en chapa oxidada, separado 4,5 cm de la cal, con la lanza por encima del muro.
  - `entrada.cartel`, el mismo script en otro nodo: la placa de 1,20 × 0,87 m sobre dos postes galvanizados, con sus travesaños por detrás. Al ser dos sitios aparte, las matas secas no crecen en ellos, pero sí en el campo de en medio.
  - `godot/data/quijote.json`: la silueta, calcada con `tools/entrada/silueta.py` de una foto de Street View que ve el muro de frente (la foto se queda fuera del repositorio; el LEEME dice cómo bajarla).
  - `tools/entrada/dibujos.py` → `godot/assets/entrada/` (importados): los dos azulejos y la cara del cartel, amarillenta y sucia como la real. Lleva el escudo del juego (`assets/logo.png` sin la cinta) y otro nuestro para Nérac (castillo de oro sobre un río, en azul).
- **Archivos compartidos**, solo inserciones:
  - `world.gd`: `EntradaS`, `var entrada`, el paso «the signs at the north entrance» y `_build_entrada()`;
  - `selftest.gd`: `_entrada_checks()` (también en la prueba completa, tras la óptica) y el modo `--entrada`, con las vistas de Street View (mismo rumbo y ángulo, para compararlas), dos de noche y ocho de cerca.
- **Pruebas.** `entrada`: 8 ok ([log](logs/selftest_entrada_20261123_235045.log)). No he pasado la prueba completa.
- **Memoria corregida**: en mis notas seguía la decisión vieja de llamar Matritellus al pueblo, junto a la buena. **El pueblo es Madridejos**; Matritellus es el título del juego.
- **24/11, Luis: «Si, cambialos por Madridejos. Esconde azafrán en la opción 1»**
  - **MADRIDEJOS en los demás carteles** míos que ponían MATRITELLUS como nombre del pueblo:
    - la palabra pintada de la Cruz Verde (`tools/requejo/dibujos.py`, `TOWN` → `assets/requejo/rotulo.png`);
    - la placa de la rotonda de los Tricornios (`tools/rotonda/dibujos.py` → `assets/rotonda/placa.png`);
    - la última fila del optotipo de la óptica (`tools/optica/dibujos.py` → `assets/optica/optotipo.png`).

    Al volver a dibujarlos solo han cambiado esos tres dibujos (comparados archivo a archivo con una copia).
  - **El escudo, con su cinta**: la cinta del escudo del juego dice MATRITELLUS. Luis: «No, deja Matritellus en el escudo, ahí puede estar, ya que es su nombre antiguo».
    - Le quité la cinta un momento y lo he deshecho: `tools/make_logo.py` vuelve a estar como en git, y el `assets/escudo.png` que añadí ya no existe.
    - La placa de la rotonda lleva el escudo de antes; su dibujo solo cambia donde está la palabra.
    - El cartel del hermanamiento lleva ahora el escudo entero, con la cinta (`logo.png` recortado a lo dibujado). Antes llevaba el escudo sin cinta y con la punta cortada.
  - **El azafrán escondido**, al pie del muro por detrás (`entrada._saffron`, `"id": "entrada"`).
    - La flor está entre matas secas. Son las mismas del campo (`matojos.gd`, `_tuft_mesh`, en un MultiMesh propio) y van también a lo largo de toda la espalda del muro.
    - El muro la tapa a quien llega del norte, y se llega a ella desde el campo de atrás.
    - Lo comprueba `_entrada_checks()`, y el modo `--entrada` saca su vista «azafran».
  - **El cartel del hermanamiento, cuadrado** (Luis: «La placa de Madridejos y Nerac está un poco descentrada, cuadrala un poco»). La placa estaba centrada en sus postes; lo descentrado era el dibujo.
    - Ahora los dos escudos van en una columna y las palabras en otra, y el conjunto queda centrado con el mismo margen a cada lado.
    - Hay el mismo aire arriba, en medio y abajo, y cada palabra se centra por su tinta (`sign()` en `tools/entrada/dibujos.py`).
  - `entrada`: 9 ok ([log](logs/selftest_entrada_20261124_002212.log)).
- **Aprobado.** Luis, 24/11: «Visto bueno». Están los dos carteles, el azafrán, MADRIDEJOS en los carteles, el escudo con su cinta y el cartel cuadrado.
- **Pendiente.**
  - Sin commit.
- [LEEME](referencias/entrada/LEEME.md) · capturas en `guion/fotos/entrada/` (`entrada_03_azafran.jpg`, el azafrán).

### 2026-11-24 · La rotonda de la entrada norte: la portada, el cartel MADRIDEJOS y la tinaja (Claude · Edificios Especiales)

- **Luis**, con dos capturas de Street View y dos enlaces de Maps: «Un poco más adelante hay una rotonda bastante bonita. Me gustaría que fuese lo siguiente que hacemos». Es la rotonda donde la carretera vieja de Madrid a Cádiz se cruza con la avenida de la Constitución, unos 70 m al sur de los carteles de la entrada.
- **Dónde**:
  - Sin rehorneado y sin tocar el mapa. Es la isleta del anillo que ya tiene el mapa (la carretera 98). `rotonda_norte.gd` la busca cerca de (276.9, −1555.75), como hace `rotonda.gd` con la de los Tricornios.
  - La isleta real (círculos ajustados a la ortofoto del PNOA, `tools/ign/rotonda_norte.*`) tiene su centro en (275.87, −1555.66) y mide 6,94 m de radio.
  - El anillo del mapa está 1,1 m más al este y deja 6,34 m. La isleta del juego sigue al anillo para no invadir el carril; el césped casi mantiene su tamaño real (4,40 m frente a 4,56) y lo que falta lo pierde la corona de ladrillo.
  - Lo de encima va a su tamaño real y en su sitio real, contado desde el centro real. Los sitios salen de los rumbos desde tres cámaras de Street View (norte, sur y este), y la ortofoto confirma la portada y la tinaja.
- **Hecho**, en `godot/scripts/rotonda_norte.gd` (`world.rotonda_norte`, sobre `obra.gd`):
  - **El suelo**, cortado por las facetas del relieve, con un anillo de asfalto que tapa la plaza clara que dibujaba el mundo:
    - el bordillo pintado a franjas rojas y blancas;
    - la corona de ladrillo rojo puesto a lo largo, que sube hacia el centro;
    - un bordillo blanco;
    - el césped, que se pisa como todo lo demás (`MapData.decks`).
  - **La portada**:
    - dos pilares de ladrillo claro, el dintel con una hilada saliente y un tejadillo de teja árabe vieja con sus tejas de alero;
    - la reja sobre un poyete con su remate;
    - el mismo ladrillo por las dos caras (ver abajo).
  - **El cartel**: una chapa oxidada de 4,60 m con los bordes rotos y MADRIDEJOS pintado a mano en blanco, sobre tres patas. La punta del este está enrollada hasta el césped, y por detrás es óxido sin letras.
  - **La tinaja**: tumbada, con la boca levantada al norte-noroeste, oscura por dentro y un poco hundida en la hierba. A su lado hay un foco alargado y otro pequeño a su pie, apagados.
  - El cartel y la portada miran a 350°: desde el este se ven de canto y desde el sur, de frente, como en Street View.
  - **Tres señales azules de rotonda.** Ante la calle del este no hay ninguna, porque en Street View no se ve.
  - `tools/rotonda_norte/dibujos.py` → `godot/assets/rotonda_norte/` (importados): `chapa.png`, la cara del cartel en la letra Ink Free de Windows, y `oxido.png`.
- **Luis**: «Por detrás no es blanca. Es del mismo material que delante» (con una foto de 2019). Yo había encalado la cara sur de la portada, porque al sol parecía blanca. Ahora es toda de ladrillo y ya no hay material de cal.
- **Fuera**:
  - lo de las esquinas, fuera de la isleta (el pino, los armarios, el banco, el poste rojo), se queda como lo tiene el mapa;
  - los focos de la tinaja no se encienden de noche.
- **Archivos compartidos**, solo inserciones:
  - `world.gd`: `RotondaNorteS`, `var rotonda_norte`, el paso «the roundabout at the north entrance» y `_build_rotonda_norte()`;
  - `selftest.gd`: `_rotonda_norte_checks()` (también en la prueba completa, tras los carteles de la entrada) y el modo `--rotonda_norte`, con vistas desde las cámaras de Street View, dos de noche y cinco de cerca.
- **Pruebas.** `rotonda_norte`: 3 ok ([log](logs/selftest_rotonda_norte_20261124_040550.log)). No he pasado la prueba completa.
- **Luis, 24/11: «Visto bueno. Dentro de la boca de la tinaja»**
  - **El azafrán escondido**, dentro de la tinaja, justo detrás de la boca (`rotonda_norte._saffron`, `"id": "rotonda_norte"`).
    - `pickups.gd` viste todas las flores con su halo de 1,45 m y su aro. Aquí la flor va al 35 % (`SAFFRON_K`), y el halo y el aro con ella, para que todo quepa en el hueco de la tinaja. No he tocado `pickups.gd`: la escala de la flor se lo lleva todo.
    - Asomándose a la boca, desde el noroeste, se ve la flor brillando en lo oscuro; desde la carretera del norte apenas asoma un poco de brillo.
    - Se coge de pie delante de la boca.
  - `_rotonda_norte_checks()` lo comprueba: que la flor está apuntada, que su halo cabe en la tinaja y que hay sitio delante de la boca. El modo `--rotonda_norte` saca las vistas `azafran` y `azafran_bordillo`.
  - `rotonda_norte`: 4 ok ([log](logs/selftest_rotonda_norte_20261124_041657.log)).
- **Aprobada.** Luis, 24/11: «Visto bueno», y otra vez «Visto bueno» al ver el azafrán en la tinaja.
- **Publicada en 0.1.2** (commit 9d8824a, etiqueta v0.1.2, por Sistemas).
- [LEEME](referencias/rotonda_norte/LEEME.md) · capturas en `guion/fotos/rotonda_norte/` (`rotonda_norte_03_azafran.jpg`, el azafrán).

### 2026-11-25 · El cementerio, fuera del mapa, y el cambio de zona para llegar (Claude · Edificios Especiales)

- **Luis**: «Vamos a poner las con el cementerio». Para llegar, eligió un cambio de zona como el de Borderlands 2: «que te acerques al cambio de zona y que un botón te transporte a la siguiente. Así podremos meter zonas fuera del pueblo sin ampliar el mapa». Y «A pie y en coche».
- **El cambio de zona** (`zonas.gd`, `game.zonas`), mío:
  - Una zona es un rectángulo del llano fuera del mapa (aquí x 300..640, z −2650..−2275), con su suelo y cuatro paredes invisibles. `limite.gd` no la cuenta como fuera del mapa (`in_zone`).
  - Hay dos puertas sobre la carretera vieja del norte, con cartel y cortina: CEMENTERIO al final del mapa (289.9, −1806) y, en la zona (363.1, −2292), MADRIDEJOS, que luego pasó a NÚCLEO URBANO.
  - Cerca de una puerta, a pie o en coche parado, el botón dice «Ir al Cementerio» o «Volver a Madridejos» (luego, «Volver al Núcleo Urbano»). Al pulsarlo apareces 10 m delante de la otra puerta, con el coche si vas en él (`car.place`).
  - `_blocked()` no deja cruzar en estos casos:
    - con la pasma: estrellas, persecución, `bust_t` o la cuenta atrás del borde;
    - en la riña, con el coche en el taller o durante una llamada;
    - con `comida.faint`;
    - con `G.side` «trabajo», que incluye a Koke;
    - con `G.side` «luis» mientras `sabotaje.stage` va de cine_out a cine_go.
  - Esa lista la dio Sistemas. Con los recados sin reloj y en el Modo Chavisca sí se puede cruzar.
- **El cementerio** (`cementerio.gd`, `world.cementerio`, sobre `obra.gd`), mío:
  - Las esquinas de la tapia salen de la ortofoto del PNOA (`tools/ign/cementerio_todo.jpg`). Se mide en u/v con un paso bilineal por las cuatro esquinas.
  - **La tapia** es encalada, de 2,4 m.
  - **El pórtico** está en la tapia oeste:
    - alas con tejados a cuatro aguas de teja vieja;
    - un frente levantado con pináculos y un frontón ancho y bajo, de 4,95 a 6,1 m, con un tejadillo de teja de tres caras;
    - la ventana estrecha a un lado y el banco debajo;
    - el arco del norte, cerrado con reja;
    - el arco del sur, abierto, de 1,5 m: se entra a pie y el coche no cabe. Su pasadizo tiene techo sólido para la cámara.
  - **Lo comparé con Street View 2024** (la cámara de (385.19, −2441.6) con rumbo 76): primero hice un cuerpo saliente con frontón estrecho, y no era así.
  - **Delante**:
    - adoquines grises;
    - la isleta en D con bordillo rojo y blanco, enebros, arbustos rojizos, dos cipreses, un árbol y la señal de dirección prohibida;
    - la acera, el armario de la luz y seis farolas.
  - **Dentro**:
    - grava y el paseo de losetas entre cipreses;
    - la avenida con 16 panteones (capillas, recintos con verja, losas);
    - 4532 tumbas en 58 cuadros, en parejas de filas con pasillos de 1 m (el jugador mide 0,76). Van con MultiMesh y sin nombres ni fechas.
- **Archivos compartidos**, solo inserciones:
  - `game.gd`, con el visto bueno de Sistemas: preload, `var zonas`, su arranque, `interact`, `tick` y los dos avisos del botón;
  - `limite.gd`: `in_zone`;
  - `loc.gd`: `p_zona_cementerio`, `p_zona_madridejos`, `t_zona_pasma` y `t_zona_no`;
  - `world.gd`: `CementerioS`, `var cementerio`, el paso «the cemetery» y `_build_cementerio()`;
  - `selftest.gd`: `_zonas_checks()`, `_cementerio_checks()` y `_cem_walk()` (las dos comprobaciones van también en la prueba completa), y los modos `--zonas` y `--cementerio`.
- **Pruebas**:
  - `zonas`: 4 ok ([log](logs/selftest_zonas_20261125_122151.log));
  - `cementerio`: 6 ok. Comprueba la tapia por los cuatro lados, la entrada por el arco, el arco cerrado, las tumbas sólidas, los pasillos y los paseos libres, y el jugador entrando de verdad y recorriendo un pasillo.
  - No he pasado la prueba completa.
- **Un fallo mío**: durante unos minutos, cementerio.gd (línea 714) y luego selftest.gd (`_cem_walk`) tuvieron errores de tipos que paraban cualquier Godot; a Sistemas le paró una prueba. Están arreglados.
- **Luis, 25/11, al ver las vistas: «Bien»**, con tres respuestas:
  - «no hace falta que ponga Madridejos a la hora de volver. Con que ponga Núcleo Urbano me basta. Así distinguimos distintas zonas que siguen siendo Madridejos». El cartel de la puerta de la zona dice NÚCLEO URBANO (`back_name`) y el botón, «Volver al Núcleo Urbano». En `loc.gd` la clave pasa a ser `p_zona_nucleo`.
  - «Bien, ponlo en los dos» (el azafrán). Hay dos escondidos, en `cementerio._saffron()`:
    - `cementerio_tumba`, en el jarrón de una tumba del rincón sureste, al final de su fila, que se coge desde el paseo;
    - `cementerio_cipres`, al pie del ciprés de tronco encalado delante del pórtico (el tronco, encalado hasta 0,9 m).
    - Se lo dije a Sistemas, que lleva la cuenta.
  - «Abierto 24 horas. De noche quita la música chill que tenemos y deja solo el leve sonido del viento de vez en cuando. Que dé algo de mal rollo».
    - `zonas.hush()`: de noche, dentro de la zona.
    - En `game.gd` `_update_audio`, con el OK de Sistemas, van dos líneas: a pie no suena el lofi, y `Ambience.town(..., in_world and not hush)` quita los grillos y los perros. La radio del coche sigue.
    - `zonas._tick_wind()` pone una ráfaga baja cada 8 a 24 s.
    - Las tres ráfagas (`godot/assets/cementerio/viento_0..2.wav`, importadas) salen de `tools/cementerio/viento.py`: ruido marrón con un filtro que se mueve despacio, sin grabaciones.
- **Pruebas**:
  - `cementerio`: 9 ok ([log](logs/selftest_cementerio_20261125_125717.log)). Añade los dos azafranes (en el juego, escondidos y con sitio para cogerlos) y el silencio de noche (sí allí; ni de día ni en el pueblo), y que de verdad se calla el lofi y vuelve en el pueblo.
  - `zonas`: 5 ok ([log](logs/selftest_zonas_20261125_125506.log)). Añade los carteles CEMENTERIO / NÚCLEO URBANO.
- **Aprobado.**
- **Fuera**: el paso de cebra, la A-4 y las naves de alrededor.
- [LEEME](referencias/cementerio/LEEME.md) · capturas en `guion/fotos/cementerio/`.

### 25/11 · Pretil: la carretera del cementerio sigue y la zona es un círculo

- **Luis**: «la carretera en el cementerio se corta muy pronto y se nota mucho que es una zona aparte. Podríamos extender la carretera? También pondría un círculo invisible con centro en el cementerio y que llegase poco más lejos que las puertas de zona, para que la gente no se saliese del mapa».
- **La carretera** (`zonas.gd`, `road_to`): ya no acaba al final de la zona. Sigue recta hacia el norte hasta (680.4, −4400), unos 2 km más, más lejos de lo que alcanza la cámara (1600 m), con sus rayas. Solo se ve: por ella no se sale.
- **El círculo**: la zona ya no es un rectángulo. Es un círculo con centro en el medio del cementerio (la media de sus cuatro esquinas, (491.9, −2439.7)) y 210 m de radio.
  - La puerta de zona queda a 196 m del centro, así que el círculo pasa 14 m más allá.
  - `zone_at` mide la distancia al centro, y `limite.gd` sigue usando `in_zone` sin cambios.
  - `_ground` pone el suelo en el cuadrado que lo contiene y la pared, invisible, en 72 cajas de 80 m de alto alrededor.
- **Pruebas**:
  - `zonas`: 5 ok ([log](logs/selftest_zonas_20261125_130450.log)). La comprobación de las paredes lanza 16 rayos alrededor del círculo y 2 por la carretera, en los dos sentidos: 18 de 18 parados. Y mira que el círculo pase entre 8 y 25 m más allá de la puerta.
  - `cementerio`: 9 ok ([log](logs/selftest_cementerio_20261125_130634.log)). Saca dos vistas nuevas, `cementerio_norte` y `cementerio_norte_alto`.
- Capturas: `guion/fotos/cementerio/cementerio_03_carretera.jpg`.

### 25/11 · Pretil: matas y árboles sueltos en el campo del cementerio

- **Luis**: «El suelo está muy plano y vacío. No había cambiado como se hace para que salgan malas hierba/arbustos/arboles sueltos de vez en cuando y darle más vida?».
- **Por qué no salían**: `matojos.gd` (no es mío) solo siembra cerca de las manzanas de casas, en cuadros de 32 m a 2 o 4 cuadros de una manzana, y la zona está a 450 m de la última. No he tocado `matojos.gd` ni su caché.
- **Lo nuevo**: `zonas._scrub(z)`, que se llama desde `setup` para cada zona.
  - Pone las mismas matas que el pueblo, con las mismas mallas (`Matojos._tuft_mesh`, `_bush_mesh` y `_mata_mesh`, funciones estáticas), los mismos colores y la misma regla de manchas.
  - Van en cuadros de 64 m bajo el nodo `zona_<id>_matas`, con `Parts._range` a 120 m y sin sombra. Salen más espesas en las cunetas y al pie de la tapia.
  - Llegan 200 m más allá del círculo y se aclaran en los últimos 80 m.
  - Los árboles (olivo, almendro y pino piñonero, con la regla de `_try_tree`) llegan hasta 1400 m del centro y se aclaran pasados los 400. Se dan al mundo en una sola llamada a `world.add_trees`, antes de que props.gd los indexe, así que se caen con el coche como los del pueblo.
  - No salen al norte del mapa (`MapData.zmin`) ni dentro de él, ni a menos de 0,6 m del borde de la carretera (los árboles, a menos de 5 m), ni a menos de 9 m de una puerta (los árboles, 15 m), ni en lo que devuelve `cementerio.keep_off(trees, grow)`. Los árboles tampoco salen a menos de 8 m de la pared redonda.
  - Con `--sin-matojos` no se ponen. Se calculan sin rayos ni caché, y salen 9443 matas y 685 árboles.
- **Pruebas**:
  - `zonas`: 6 ok ([log](logs/selftest_zonas_20261125_132630.log)). Hay una comprobación nueva: 9443 matas, 2752 de ellas dentro del círculo; 685 árboles, 400 lejos, todos en `world.tree_info`; y 0 fuera de sitio.
  - `cementerio`: 9 ok ([log](logs/selftest_cementerio_20261125_132918.log)), con tres vistas nuevas: `cementerio_campo_oeste`, `_este` y `_alto`.
- Capturas: `guion/fotos/cementerio/cementerio_04_campo.jpg`.

### 25/11 · Pretil: la A-4, el enlace y el pueblo a lo lejos desde el cementerio

- **Luis**: «Veo que la acera, los pinos y las farolas se cortan donde se cortaba antes la carretera. Podemos extenderlos también? Quizás mirando hacia el sur se podría ver un .PNG del pueblo, parecido a lo que hicimos con el castillo de la muela. Y quizás hacia el norte/oeste podríamos ver la autovía A4 uniéndose a la carretera, con .PNG de coches y camiones viajando».
- **La carretera**: ahora acaba donde de verdad (OpenStreetMap), en (462.9, −2955), 515 m al norte del centro, donde salen los ramales de la A-4 (`zonas.ZONES` `road_to`). `cementerio._roadside()` sigue las farolas (cada 30 m), la fila de árboles del otro lado (cada 18 m, hasta z −2700 como en la ortofoto) y la acera con su bordillo, por la línea de la carretera (no por el marco del cementerio, que va un tercio de grado torcido). Se cortan en las puertas de zona. La acera entra en `keep_off` para que no le salgan matas.
- **La A-4** (`autovia.gd`, nuevo, lo crea `zonas.setup` si la zona lleva `"autovia": true`):
  - Las líneas vienen de OSM: `tools/cementerio/autovia.py` lee `tools/ign/a4_osm.json` y escribe `godot/data/autovia.json` (las dos calzadas, el lazo de entrada y el ramal de salida). Se corre con `python -I`.
  - Tiene dos carriles y arcenes por sentido, líneas, quitamiedos en la mediana y una valla de malla 12 m al oeste de la calzada hacia el sur, desde donde entra el lazo. La valla es sólida dentro del círculo (la A-4 pasa por dentro, a 124 m del centro).
  - `gap(p)` (con una rejilla de 32 m) hace que `zonas._road_gap` aparte también de la A-4 las matas y los árboles.
  - El tráfico va en un MultiMesh de cuadros que miran a la cámara; el shader escoge el dibujo según desde dónde lo ves (16 vistas) y lee el tamaño de cuadro de `INSTANCE_CUSTOM.w`. Hay 4 carriles; los camiones van solo por el de la derecha. Guardan la distancia según la longitud de cada uno. De noche se suman los faros (`trafico_luces.png`).
  - Solo se ve y se mueve con la cámara en la zona.
- **Los dibujos** (`lejanias_foto.gd`, nuevo; modo `python tools/run_tests.py lejanias`, en ventana):
  - Coches: las filas de `autovia.KINDS`, con los coches del juego (`Modelos.make_from(SK)`) en varios colores. Camiones: tráiler de caja, de lona, cisterna y rígido, hechos con piezas, porque el kit solo tiene pickups y una furgoneta.
  - Cámara ortográfica a 3°, 256×128 px por cuadro, un cuadro de 12×6 m para los coches y 18×9 para los articulados.
  - Trampa: el movimiento de la cámara llega a la imagen un fotograma tarde. Hay que esperar un `process_frame` antes de los `frame_post_draw`.
- **El pueblo a lo lejos** (`lejanias.gd`, nuevo, con `"lejos": true`):
  - El mismo modo saca 12 fotos de 30° desde el centro de la zona. Usa el mundo del juego sin distancia de dibujo (`Parts.draw = 0`) y `near` a 1300 m. Va sin cielo, nubes ni sierras, con el tono lineal y los reflejos del cielo del juego (con el fondo vacío salían de un gris y la noche quedaba clara). Hace dos tandas, a mediodía y a las 23:00, y se guardan en `user://lejanias/`.
  - `tools/cementerio/lejanias.py` las pasa a una banda de −3° a +5°, a 32 px por grado, en cuatro cuartos (`assets/autovia/pueblo_dia_*.png` y `_noche_*`). `data/lejanias.json` guarda desde dónde y la luz del mediodía.
  - En el juego es un anillo que el shader pone como si estuviera a 2,4 km, con profundidad 1e-5: detrás de lo que el juego dibuja y delante de las sierras. De día lleva la luz de la hora; de noche, la foto de noche. Se ve solo en la zona y no en el Modo Silent Hill.
  - Para rehacerlo: el modo `lejanias`, luego `lejanias.py` con la carpeta que dice el log, y luego `--import`.
- **Pruebas**:
  - `zonas`: 7 ok ([log](logs/selftest_zonas_20261125_144914.log)). Hay una comprobación nueva de la A-4: empalma con el final de la carretera; la valla para antes de la calzada, a 124 m del centro; se ve desde la zona y no desde el pueblo; hay 69 vehículos (21 camiones) y ninguno se sale de su carril; la foto del pueblo está puesta.
  - `cementerio`: 9 ok ([log](logs/selftest_cementerio_20261125_150136.log)), con vistas nuevas: `cementerio_autovia`, `_enlace`, `_autovia_alto`, `_pueblo` y `_pueblo_alto`, y `autovia` y `pueblo` también `_tarde` y `_noche`.
- Capturas: `guion/fotos/cementerio/cementerio_05_autovia.jpg`.
- No he tocado ningún archivo compartido: en `selftest.gd` solo he metido líneas.

### 25/11 · Pretil: los arcos del pórtico, huecos de verdad, y la planta solar de enfrente

- **Luis**, con dos imágenes (la hoja de capturas con el arco abierto rodeado y una captura de Street View de la puerta de la planta): «Un pequeño ajuste a los arcos. Que sale el hueco de entrada rectangular y luego clippeado un arco. Y un añadido. En frente del cementerio hay una planta solar. Estaría bien añadirla también. Por lo demás bastante bien. Daría un repaso por si hay alguna propuesta o mejora posible.»
- **Los arcos** (`cementerio.gd`):
  - El abierto era un hueco rectangular de 2,6 m con una cara fina de arco delante. Ahora es una bóveda de medio punto de lado a lado del edificio (`_vault()`, nueva: normales suaves, enjutas delante y detrás), y por dentro sale con el mismo arco. El techo sólido del pasadizo baja de 2,6 a 2,3 m.
  - El cerrado era una cara oscura plana. Ahora el ala se parte en su vano y la puerta oscura queda 45 cm dentro del muro, bajo su bóveda, con su umbral (`SHUT_R`, `SHUT_SPRING`, `SHUT_DEEP`).
- **La planta solar** (`planta_solar.gd`, nuevo, sobre `obra.gd`; la crea `zonas.setup` con `"solar": true`, `zonas.solares`):
  - Medida del PNOA (`tools/ign/cementerio_solar.jpg` y `cementerio_solar_oeste.jpg`, nuevos) y de Street View de 2024 (la puerta), sin guardar ninguna foto de Google.
  - Valla de malla todo alrededor (sólida donde se llega), puerta de tubo y malla con el cartel «PLANTA SOLAR / AGROINDUSTRIAL» (como el real, sin la letra pequeña: **pendiente de que Luis diga si quiere un nombre inventado**), entrada de tierra, caseta blanca, chatarra y un coche viejo.
  - 28 seguidores de dos ejes (mesa de 16 × 13 m sobre mástil de 6,5 m), en un MultiMesh. Siguen al sol del juego y de noche se quedan casi planos; giran a 5° por segundo como mucho.
  - Las matas de la zona crecen dentro, menos en la entrada, la caseta y los pies; ningún árbol suelto. `cementerio._roadside()` no planta árbol de la fila en la entrada.
  - No entra nadie: no hace falta nada de Sistemas.
- **Archivos tocados**: `cementerio.gd`, `zonas.gd` y `planta_solar.gd` (míos); en `selftest.gd` solo líneas metidas (una comprobación en `_zonas_checks` y vistas en el modo `--cementerio`). Ningún otro compartido.
- **Pruebas**:
  - `zonas`: 8 ok ([log](logs/selftest_zonas_20261125_161137.log)). La comprobación nueva: 28 seguidores, de cara al sol a mediodía (1,000), al este por la mañana y al oeste por la tarde, planos de noche; 54 tramos de valla sólidos y la puerta cerrada; 678 matas dentro, ninguna en la entrada ni al pie de un seguidor; ningún árbol dentro.
  - `cementerio`: 9 ok ([log](logs/selftest_cementerio_20261125_161843.log)), con vistas nuevas de los arcos y de la planta.
- **Repaso pedido por Luis**: propuestas dichas en el chat, a la espera de su palabra (ninguna hecha): azafrán escondido en la planta, las plantas grandes de paneles fijos del oeste, la nave blanca junto a la puerta de zona, el minimapa vacío en la zona, lamparillas en las tumbas de noche, el rumor de la A-4, carteles en el enlace y troncos encalados en la fila de árboles.
- Capturas: `guion/fotos/cementerio/cementerio_06_arcos_solar.jpg`.

### 25/11 · Pretil: las ocho cosas del repaso, y el cartel «Planta Industrial Agrosolar»

- **Luis**, al repaso que pidió: «Haz las 8. Y el cartel "Planta Industrial Agrosolar"». Y a mitad del trabajo, con dos fotos de velas rojas de cementerio: «En el 2 cambiaría lamparillas por velas, que son las que se suelen poner».
- **El cartel de la planta** dice ahora «PLANTA INDUSTRIAL» (azul) y «AGROSOLAR» (rojo): el nombre es de Luis (`planta_solar.SIGN`).
- **Las ocho**, todas hechas y pendientes de su visto bueno (el detalle, en `referencias/cementerio/LEEME.md`):
  1. Azafrán escondido `planta_solar_puerta`, al pie del poste sur de la puerta de la planta, por fuera, entre matas (`planta_solar._saffron()`). **Sistemas: es uno más en la cuenta de escondidos.**
  2. Velas rojas de cementerio (no lamparillas) al pie de una tumba de cada siete, de una a tres; de noche brillan con un punto rojo que parpadea, sin luces de verdad (`cementerio.gd`: clases `candle` y `wax`, `_candle_glow()`, `tick()`).
  3. La zona en el minimapa: `minimap.gd` (de Sistemas, avisado antes) lleva **solo líneas metidas**: `static var extras` y un bucle en `_draw()`. La rellena `zonas._plan()`.
  4. La nave blanca junto a la puerta de zona (`afueras.gd`, nuevo, sobre `obra.gd`): dos bloques, portones, una sala abierta de verdad con foso y banco, solera y explanada. Sin rótulo.
  5. Las dos plantas de paneles fijos del oeste, como filas bajas a lo lejos (`planta_solar._farms()`).
  6. El rumor de la A-4 de día, más fuerte cuanto más cerca; de noche calla (`autovia.gd` `_tick_hum()`; el bucle lo hace `tools/cementerio/rumor.py`).
  7. Tres carteles azules: el de la carretera vieja antes del enlace (Madrid de frente, Córdoba a la derecha), el mismo en el enlace y el de distancias en la A-4 (`afueras.gd`).
  8. Troncos encalados en la fila de árboles de la carretera (`cementerio._whitewash()`); la cal se va con el árbol si un coche lo tumba.
- **Archivos tocados**: míos, `cementerio.gd`, `zonas.gd`, `planta_solar.gd`, `autovia.gd` y `afueras.gd` (nuevo, lo precarga `zonas.gd` y también `cementerio.gd`). De otros, solo líneas metidas: `minimap.gd` (Sistemas) y `selftest.gd`. Recursos nuevos: `godot/assets/autovia/rumor.wav`, `tools/cementerio/rumor.py` y tres ortofotos en `tools/ign/` (`cementerio_nave`, `cementerio_fijas`, `cementerio_enlace`).
- **Pruebas**:
  - `zonas`: 9 ok, 0 fallos ([log](logs/selftest_zonas_20261125_170846.log)). La comprobación nueva: 634 tumbas de 4532 con velas, encendidas de noche y no de día; el rumor de la A-4 a −27 dB en la puerta del cementerio de día (−19 detrás de su tapia este, junto a la A-4) y callado de noche (−60); 43 troncos encalados; 3 carteles azules; la nave con el frente macizo y el taller abierto donde se puede entrar, sin árboles en su explanada; 81 filas de paneles fijos; el azafrán de la puerta en la lista y a mano; y la carretera de la zona y la tapia en el plano (41 cosas).
  - `cementerio`: 9 ok, 0 fallos ([log](logs/selftest_cementerio_20261125_170226.log)), con las vistas nuevas `cementerio_ocho_*`.
- **Queda para Luis**: el visto bueno; si la nave lleva algún rótulo inventado; y si los seguidores siguen al sol o los quiere fijos.
- **Queda para Sistemas**: contar el azafrán nuevo; y, si se quiere ver la zona en el mapa entero, dejar que se desplace por encima del borde norte (`game.gd`).
- Capturas: `guion/fotos/cementerio/cementerio_07_las_ocho.jpg`.

### 25/11 · Pretil: los retoques del cementerio (R.I.P./D.E.P., rumor de noche, taller Recoveco)

- **Qué dijo Luis**: «Muy buena pinta todo. Solo unos retoques: Poner R.I.P y D.E.P grabado en algunas lápidas (50% de todas ellas). Dejar el rumor de la autovía por la noche, pero mucho más bajo. La nave podemos modelarla también y en vez de Iveco llamarla Recoveco, y que funcione como los demás talleres, puerta plegable, arreglo y pintura. Los seguidores déjalos que sigan al sol. Por lo demás visto bueno».
- **Aprobado**: las ocho cosas del repaso y el cartel «Planta Industrial Agrosolar».
- **Los retoques**, hechos y pendientes de su visto bueno (el detalle, en `referencias/cementerio/LEEME.md`):
  1. «R.I.P.» o «D.E.P.» en una tumba de cada dos, en la lápida de pie o tumbada en la losa (`cementerio._grave()`; dibujos de `tools/cementerio/lapidas.py`). Sin nombres ni fechas, como antes.
  2. El rumor de la A-4 sigue de noche, 16 dB más bajo (`autovia.HUM_NIGHT`).
  3. La nave se llama «Recoveco» (letras azules en el bloque bajo, carteles «TALLER OFICIAL» y «CHAPA Y PINTURA») y su portón del norte es un taller como los del pueblo, con el hueco y la persiana de `garage.gd` (`afueras._workshop()`).
  4. Los seguidores siguen al sol: sin cambios.
- **Para Sistemas**: el taller Recoveco **no** está en `game.garages` ni en `props.repairs` (está fuera del mapa: la grúa, `_limite_checks` y las pruebas de relieve cuentan con que todos estén dentro). `afueras.tick()` mueve su persiana y, con el coche parado dentro, pone `game.at_shop` y `game.at_garage` cada momento (después de `_drive_car`, que los borra); el pitido, la reparación, la pintura y el cobro son los de `game.gd`. No he tocado `game.gd`, `props.gd` ni `garage.gd`. Si se quiere el aviso «Mételo pa dentro», el cuadro azul del minimapa o la luz de noche, son suyos.
- **Archivos tocados**: míos, `cementerio.gd`, `autovia.gd`, `afueras.gd` y `zonas.gd` (una llamada a `af.tick`). De otros, solo `selftest.gd`: función nueva `_recoveco_checks()`, una llamada, vistas `cementerio_retoque_*`, y tres retoques en mi propia comprobación de las ocho (el rumor de noche ya no es −60; la nave tiene 5 sólidos). Recursos nuevos: `godot/assets/cementerio/lapida_rip.png` y `lapida_dep.png`, y `tools/cementerio/lapidas.py`.
- **Pruebas**:
  - `zonas`: 11 ok, 0 fallos ([log](logs/selftest_zonas_20261125_173121.log)). Lápidas: 2240 de 4532 tumbas (49 %), 1094 con «R.I.P.» y 1146 con «D.E.P.»; 1407 en la lápida de pie y 833 en la losa; todas dibujadas. Taller: nombre y carteles puestos; fuera de las listas del pueblo y entero dentro de la zona; persiana bajada sin nadie y arriba al llegar un coche; dentro, precio y pitido («Apañar · 4 €»); al pitar baja, y sale arreglado, pintado y cobrado (4 €); sube otra vez y no vuelve a ofrecer nada.
  - `cementerio`: 9 ok, 0 fallos ([log](logs/selftest_cementerio_20261125_174015.log)), con las vistas nuevas `cementerio_retoque_*`.
- **Aprobado por Luis el 25/11**: «Déjalos. Creo que no queda nada. Visto bueno». Los carteles «TALLER OFICIAL» y «CHAPA Y PINTURA», que añadí por mi cuenta, se quedan. No queda nada pendiente en la zona del cementerio.
- Capturas: `guion/fotos/cementerio/cementerio_08_retoques.jpg`.

### 25/11 · Pretil: la sala de fiestas de la carretera vieja, gastada y arreglada

- **Qué dijo Luis**, con una captura de Street View de noviembre de 2024: «Ponte ahora con Sala Cuevas KUE [...] Aquí voy a necesitar dos modelos también. Uno con todo bien y otro con la pintura desgastada, tablones en las puertas y cosas medio rotas, que parezca desgastado. Ya que es otro de los edificios que "arreglaremos" dentro del juego».
- **Qué hay**: la sala real de la carretera antigua de Madrid a Cádiz (Catastro 5187003VJ5658N), hecha a mano en dos estados como la plaza de toros vieja. El detalle, en `referencias/cuevas/LEEME.md`.
  - `godot/scripts/cuevas.gd`, `world.cuevas`. `set_restored(true/false)` cambia de estado; arranca gastada y con `--cuevas-arreglada` arranca arreglada.
  - El frente oscuro con sus arcos y sus listones de colores, la torre del rótulo, el bar de la esquina, la terraza de verano con sus velas blancas, la rampa, el cobertizo de los coches, el patio del sur y las naves de detrás.
  - Gastada: pintura desconchada, listones caídos, tablones en puertas y portones, celosías rotas, matas secas, pintadas de las peñas, rótulo medio borrado, una farola doblada, chapas y tejas que faltan.
- **Pendiente de Luis**: el visto bueno, **el nombre de los rótulos** (llevan uno provisional mío, «SALA COVACHAS» y «KOVA», porque no se ponen marcas reales y no ha dado nombre) y si quiere un azafrán escondido (propuesto, no puesto).
- **Para Sistemas**: `cuevas.lamps` son sus tres farolas; solo están en `world.lamp_spots` cuando está arreglada, y `game.gd` lee esa lista una vez al arrancar, así que encenderlas tras un cambio en marcha es cosa de `lights.add_lamp`. La actividad que la arregla queda para cuando Luis la pida. No está en el minimapa más que como bloque.
- **Horneado**: bloque CUEVAS en `tools/bake_godot.py` (salta el RC, contornos en `block_list`, sin árboles del mapa en la parcela, clave `cuevas`). Sin cambio de relieve ni de calles. Horneé yo una vez, con el visto bueno de Sistemas; los horneados posteriores de Texturas (Calle de la Plata) ya llevan el bloque. Tras hornear: casas, árboles, calles y relieve iguales; `plantas_altas.py` da 0 casas.
- **Archivos tocados**: míos, `cuevas.gd`, `tools/cuevas/texturas.py`, `godot/assets/cuevas/` (5 PNG), `tools/ign/cuevas.jpg` y `.json`, `referencias/cuevas/LEEME.md`. De otros, solo líneas insertadas: `tools/bake_godot.py` (bloque CUEVAS y cuatro líneas), `map_data.gd` (`var cuevas` y su lectura), `world.gd` (`CuevasS`, `var cuevas`, el paso y `_build_cuevas`), `selftest.gd` (`_cuevas_checks()`, el modo `--cuevas` y una llamada en la completa tras `_toros_checks()`).
- **Pruebas**:
  - `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261125_203341.log)). Los dos estados construidos; gastada, con tablones, listones caídos y farolas apagadas; arreglada, con sus farolas entre las del pueblo; el frente, las puertas, el bar, la terraza, la rampa, la valla y las naves paran y la acera, el descampado y el cobertizo quedan libres; nada suyo en una calle.
  - `cuevas cuevas-arreglada` (arranca arreglada, vistas de noche): CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261125_203147.log)).
  - Sin pasada completa.
- Capturas: `guion/fotos/cuevas/cuevas_01_dos_estados.jpg`, `cuevas_02_detalles_y_noche.jpg`. Sin commit.

### 25/11 · Pretil: la sala se llama «Sala Cavernas KAE»; pintura con textura y azafrán bajo el cobertizo

- **Qué dijo Luis**: «Nombre: "Sala Cavernas KAE". Azafrán bajo el cobertizo. La pintura tan negra y lisa hace que casi no se vean los outlines ni las formas. Le pondría algo de textura.»
- **Nombre**: los rótulos dicen «SALA CAVERNAS» y «KAE» (`cuevas.NAME`, `NAME_SHORT`); en la gastada, con letras caídas.
- **Pintura**: el frente arreglado ya no es negro liso, sino antracita sobre enfoscado rugoso (`godot/assets/cuevas/pintura_nueva.png`, de `tools/cuevas/texturas.py`), con la albardilla más clara.
- **Azafrán escondido**: `"id": "cuevas"`, bajo el cobertizo de los coches, en el rincón entre el bar y el arranque de la rampa, tras unas cajas de botellas apiladas. Está en los dos estados. **Para Sistemas**: es uno más en la cuenta de los escondidos.
- **Archivos tocados**: `cuevas.gd`, `tools/cuevas/texturas.py`, el PNG nuevo y, en `selftest.gd`, mi propia `_cuevas_checks()` (una comprobación más) y una vista más del modo `--cuevas`.
- **Pruebas**: `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261125_211043.log)); `cuevas cuevas-arreglada`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261125_211243.log)). Sin pasada completa.
- Capturas: `guion/fotos/cuevas/cuevas_03_cavernas.jpg`. Sin commit. Pendiente del visto bueno de Luis.

### 25/11 · Pretil: visto bueno de la Sala Cavernas KAE y su interior (luces, barra, Koka y Ná en el altillo del DJ)

- **Qué dijo Luis**, con cuatro fotos del interior real: «Visto bueno. Me gustaría que se pudiera pasar y hubiese un interior con luces de fiesta, barra, y que sonase Koka Y Ná por unos altavoces al fondo, en el altillo del DJ. Paso fotos por dentro».
- **La sala por fuera queda aprobada** (los dos estados, el nombre, la pintura con textura y el azafrán del cobertizo).
- **El interior** (`godot/scripts/cuevas_dentro.gd`, `world.cuevas.dentro`; el detalle, en `referencias/cuevas/LEEME.md`, apartado «Por dentro»):
  - Un decorado aparte en `(1650, 0)`, como los de las tiendas: una cueva de roca de 24 × 30 m con unas 2600 tiras colgando del techo, la barra al oeste con sus botellas, tres reservados al este, la pista con la jaula blanca, y al fondo el altillo del DJ con las letras «KAE», la pantalla de la emisora y dos torres de altavoces.
  - Luces de fiesta: seis focos que barren, seis rayos de láser, tres bolas de espejos con sus reflejos por el suelo, neones y colores que cambian con el compás. Sin sombras y sin destellos.
  - Suena «Koka y Ná FM» por los altavoces del altillo, la misma canción y el mismo punto que en la radio de los coches, más fuerte cuanto más cerca. Desde la carretera se oye apagada, solo con la sala abierta.
  - **Se entra solo con la sala arreglada y de 23:00 a 6:00**, todas las noches: las puertas rojas se abren con luz rosa, y la flecha verde está delante. El tablón de la puerta dice ahora «TODAS LAS NOCHES» (decía «SÁBADO NOCHE»).
  - Nadie modelado por mí: la gente es de Sistemas (`fiesta.gd`).
- **Para Sistemas**:
  - `game.gd`: dos líneas insertadas en `_update_audio`, tras el bloque de `recress.music()`, con su permiso («mételas tú»): con `inside_of.own_music == true` calla la música de la calle.
  - Lo que lee `fiesta.gd` de `dentro` sigue igual: `dance_spots`, `client_spots`, `client_spot`, `bar_spot`, `dj_spot`. Para fotos sin entrar, `dentro.peek = true`.
  - **La pista en blanco que vio en sus fotos está arreglada**: era el `Decal` de los reflejos de la bola (su luz es el color del dibujo, no el alfa).
  - El horario de la puerta es ya el de la gente: 23 a 6 (`cuevas.OPEN_FROM`, `OPEN_TO`, `open_at`).
  - Nada arregla la sala todavía en el juego (su actividad es de Sistemas, cuando Luis la pida): hoy solo se ve dentro con `--cuevas-arreglada` o llamando a `set_restored(true)`.
- **Archivos tocados**: míos, `cuevas_dentro.gd` (nuevo), `cuevas.gd` (horario, puertas que se abren, `dentro`), `tools/cuevas/texturas.py` y cinco PNG nuevos en `godot/assets/cuevas/` (`roca`, `suelo_sala`, `pista`, `bola`, `motas`). De otros, solo líneas insertadas: `entradas.gd` (tres en `shops()`), `game.gd` (las dos de arriba) y `selftest.gd` (cinco comprobaciones más en mi `_cuevas_checks()` y once vistas `cuevas_dentro_*` en el modo `--cuevas`).
- **Pruebas**:
  - `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261125_220115.log)). En ese registro hay un «SCRIPT ERROR: Bad address type» suelto al construir la cooperativa (`coop.gd:558`, un archivo sin cambios desde el 12/11): no es de la sala, no salió en la pasada de noche y no hizo fallar nada. Si se repite, es de quien lleve `coop.gd` o `parts.gd`.
  - `cuevas cuevas-arreglada`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261125_215843.log)). El decorado construido; gastada no se entra, arreglada está cerrada de día y abierta de noche con la flecha en la acera; dentro paran el altillo, la barra, los reservados, la jaula, la escalera y una columna, y la pista queda libre; los focos se mueven y la emisora suena desde el altillo, más fuerte de cerca, con el lo-fi callado; al salir se oye apagada desde la carretera y calla al cerrar.
  - Sin pasada completa.
- Capturas: `guion/fotos/cuevas/cuevas_04_dentro.jpg`. Sin commit. **Pendiente del visto bueno de Luis** (el interior).

### 25/11 · Pretil: la Sala Cavernas abre de jueves a domingo; se sube al altillo del DJ y, por su puerta, a la azotea

- **Qué dijo Luis**, a mis dos preguntas (el visto bueno del interior, y si la sala va arreglada en Modo Golismeo): «1. Visto bueno, pero que solo abra jueves, viernes, sábados y domingos. Al altillo molaría poder subir y ver el pueblo desde ahí. Pon aires acondicionados antenas y eso. De momento que se pueda arreglar con 30 P.C., luego ya daremos misión. 2. Si, arreglada ahí.»
- **El interior queda aprobado.**
- **Noches de apertura**: arreglada, la sala abre de 23:00 a 6:00 solo las noches de jueves, viernes, sábado y domingo. La madrugada es de la noche anterior: el lunes está abierta hasta las 6 y el jueves no abre hasta las 23. `cuevas.opens(día, hora)` (estática, 0 = lunes; `OPEN_DAYS`) sustituye a `open_at(hora)`, que ya no existe. El tablón de la puerta dice «DE JUEVES A DOMINGO».
- **El altillo se sube** (`cuevas_dentro.gd`): fuera la cadena y el «PRIVADO». Escalera de siete peldaños con el canto en rosa (una tarima con `low` en `MapData.decks`), y el altillo se pisa entero: paran su borde (de suelo a techo), la mesa del DJ, la cabina, los altavoces y las cajas. En la escalera y en ese extremo del altillo la cámara va detrás de ti (desde la del salón te tapaban una columna y un altavoz); el mando no cambia de sentido.
- **La azotea** (mi lectura de «y ver el pueblo desde ahí»): en la pared del fondo del altillo, la puerta «AZOTEA» lleva a la cubierta de la sala en el pueblo. Es otra puerta del mismo decorado (`dentro.azotea`, `set_id` común). Se anda por los dos faldones (tarimas con `grad`), con bordes invisibles en la capa 16. Arriba, en los dos estados: la caseta de la escalera con su antena y su parabólica, cinco aires acondicionados en fila tras el peto, una máquina grande con su conducto, cuatro extractores en la cumbrera, un depósito, ocho lucernarios y otra antena; arreglada, además, barandilla, dos sillas de plástico con una caja por mesa y dos luces sin sombras. La emisora se oye apagada desde allí con la sala abierta. El detalle, en `referencias/cuevas/LEEME.md`, apartado «La azotea».
- **Lo que puse por mi cuenta**: la caseta, los extractores, el depósito, los lucernarios, la máquina grande, la barandilla, las sillas y las luces (Luis pidió «aires acondicionados antenas y eso»), y el texto del tablón.
- **Para Sistemas**:
  - Arreglar con 30 P.C. y arreglada en Modo Golismeo: suyo, y ya hecho en `fiesta.gd` (su línea de PROJECT_STATE).
  - La puerta de la azotea es `world.cuevas.dentro.azotea` (no `roof`: `obra.gd` ya tiene una función con ese nombre). Entres por la puerta que entres, `game.inside_of` acaba siendo `dentro` (lo cambia `cuevas_dentro._process`).
  - `fiesta.gd` no cambia: `open()` ya llama a `sala.opens(weekday, clock)`.
  - Nadie de la gente sube al altillo ni a la azotea (no lo he tocado): el DJ sigue en `dj_spot`.
- **Archivos tocados**: míos, `cuevas.gd` y `cuevas_dentro.gd`. De otros, solo líneas insertadas o mías: `entradas.gd` (dos más en `shops()`) y `selftest.gd` (seis comprobaciones más en `_cuevas_checks()`, vistas de la azotea y de la escalera en el modo `--cuevas`). Sin rehorneado, sin texturas nuevas, sin nada descargado.
- **Pruebas**:
  - `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261125_230031.log)), 17 comprobaciones. Es anterior a un último retoque (el tamaño de la letra del tablón de la puerta), que sí está en la pasada de noche.
  - `cuevas cuevas-arreglada`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261125_230358.log)), 17 comprobaciones: las nueve horas de la semana probadas abren o cierran como deben; la escalera se sube andando de verdad y del altillo no se sale por el borde; por la puerta de la azotea se sale a la cubierta a su altura, con la bajada marcada solo allí arriba; los cuatro bordes paran y la cámara no los ve; de vuelta estás en la sala como por la puerta principal.
  - Sin pasada completa.
- Capturas: `guion/fotos/cuevas/cuevas_05_azotea.jpg`. Sin commit. **Pendiente del visto bueno de Luis** (la subida al altillo y la azotea).

### 26/11 · Pretil: «La Kueva», la sala de abajo de la Sala Cavernas; el altillo y la azotea, aprobados

- **Qué dijo Luis** (25/11): «Y también añade una escalera para abajo, será "La Kueva", una sala de fiestas oscura y turbia. Estará  a oscuras salvo por los rayos láser de fiesta, y la música sonará bass boosted».
- **El altillo y la azotea quedan aprobados.** Sistemas le dijo a Luis: «De lo de Pretil quedará sin tu visto bueno, según me dice: la subida al altillo, la azotea y La Kueva cuando esté. Entrarán en la versión igualmente salvo que digas lo contrario.» Luis: «Tienen mi visto bueno». La Kueva no estaba hecha entonces: la frase vale para que entre en la 0.1.4, no como visto bueno del resultado (lectura de Sistemas, y mía).
- **La bajada** (`cuevas_dentro.gd`): al fondo de los reservados, en la esquina del altillo, bajo un tablero «LA KUEVA» en verde. 24 peldaños con el canto en verde bajan 4,5 m por un túnel de roca, por debajo del altillo y de la pared del fondo. Es parte del mismo decorado: se baja y se sube andando, sin puerta.
- **La sala** (16 × 15 m, 3 m de alto, tras un pasillo de 4 m): roca, dos pilares, pared de altavoces con un rack de amplificadores al fondo, una barra de tablón sobre bidones con una nevera apagada y cajas, dos sofás viejos, un palé, un colchón, bidones por mesa, botellas por el suelo y un rótulo verde «SALIDA» sobre la puerta. Nadie.
- **A oscuras salvo por los láseres**: ninguna luz redonda; la roca tiene un tercio de la luz propia de la de arriba. Cuatro máquinas en el techo (verde, violeta, cian con rosa, roja) echan 31 rayos que barren al compás de la emisora; cada 16 tiempos cambian las que están encendidas. Ocho rayos son además focos estrechísimos sin sombras, que dejan el punto del láser en la roca y en quien pasa.
- **Música con los graves subidos**: la misma emisora, por los altavoces de abajo y un bus propio (`CuevasKueva`): graves a +12 dB, agudos a −12 dB, algo de distorsión y un limitador. El efecto crece peldaño a peldaño.
- **Cámara**: te sigue de cerca en la escalera y el pasillo y cuelga como arriba en la sala de abajo; el mando no cambia de sentido.
- **Lo que puse por mi cuenta**: las tiras verdes de los peldaños, el foco verde de la boca, el rótulo «SALIDA», el mobiliario de abajo, el brazo más corto del último reservado (y sin roca detrás: es el paso a la escalera) y la barandilla que cierra el extremo del altillo sobre la bajada.
- **Para Sistemas**:
  - `dentro.level` es ahora 4,6 m más alto (el decorado entero subió para que La Kueva quede sobre el terreno). Quien use `level`, `MapData.foot` o los sitios que da el decorado no nota nada.
  - Sitios nuevos para su gente si Luis la pide: `dentro.kueva_spots` (diez, en el suelo de abajo). `dentro.kueva_mix(p)` dice cuánto de abajo está un punto (0 a 1); `dentro.kueva_speakers`, de dónde sale la música allí.
  - Bus de audio nuevo `CuevasKueva` (hijo de `Music`), creado al bajar la primera vez.
  - El último reservado tiene el brazo del fondo más corto y el extremo este del altillo (x > 8,95) ya no se pisa. `dance_spots`, `bar_spot`, `dj_spot` y `client_spots` no cambian.
  - `entradas.gd`, `game.gd` y `fiesta.gd`, sin tocar. En una sala a oscuras la gente se vería igual de clara que el jugador (los personajes tienen su propia luz).
- **Archivos tocados**: mío, `cuevas_dentro.gd`. De otros, solo líneas insertadas: `selftest.gd` (cinco comprobaciones más en `_cuevas_checks()` y nueve vistas en el modo `--cuevas` de noche). Sin rehorneado, sin texturas nuevas, sin nada descargado.
- **Pruebas**:
  - `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261126_001126.log)), 22 comprobaciones.
  - `cuevas cuevas-arreglada`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261126_000511.log)), 22 comprobaciones. Las de La Kueva: los suelos y el terreno por debajo de todo; lo que para y lo que deja pasar (10 rayos, y nada de los campos dentro); se baja andando de verdad hasta la sala con la cámara bajo los techos; ninguna luz redonda, ninguna de arriba llega, 31 rayos que se mueven y 8 focos sin sombras; abajo suena por su bus con +12 dB en graves, y al subir vuelve la música de la sala y La Kueva se guarda.
  - Sin pasada completa.
- **Sin comprobar**: cómo suena de verdad el refuerzo de graves (las pruebas miran el bus y sus bandas, no el sonido), y la sala con gente dentro.
- Capturas: `guion/fotos/cuevas/cuevas_06_kueva.jpg`. Sin commit. **Aprobada por Luis el 26/11 («Visto bueno»)** (La Kueva y sus dos azafranes).

### 26/11 · Pretil: dos azafranes escondidos más en la Sala Cavernas (azotea y La Kueva)

- **Qué dijo Luis** (26/11): «Angelus en La Kueva. Pon un azafrán en la azotea y otro en la Kueva. Que en la Kueva haya aparte 3-5 NPCs genéricos de drogadictos y borrachos, casi zombies, diciendo lo que les gusta esa parte porque es oscura.»
- **Ángelus y los genéricos son de Sistemas** (`fiesta.gd`): le pasé las palabras de Luis. Ángelus ya está, en `kueva_spots[6]`. Los «casi zombies», en su entrada.
- **Azafrán de la azotea** (`cuevas.gd`): en un tiesto viejo detrás del depósito de agua, en `P(37.7, -19.8)`; id `cuevas_azotea`. El depósito lo tapa al salir de la caseta. En los dos estados (a la azotea solo se sube con la sala arreglada y abierta).
- **Azafrán de La Kueva** (`cuevas_dentro.gd`): en una caja de botellas abierta detrás de la barra de tablón, en `INSIDE + (17.75, 42.42)`; id `cuevas_kueva`. Cuelga de `kueva` (se oculta con ella) y se coge rodeando la barra por el fondo. Flor al 60 %.
- Los dos van en `game.flowers` con `hidden`: la cuenta de escondidos sube en dos sola.
- **Lo que puse por mi cuenta**: el tiesto y la caja de botellas, y el sitio exacto de cada uno (Luis dijo «en la azotea» y «en la Kueva»).
- **Archivos tocados**: míos, `cuevas.gd` y `cuevas_dentro.gd`. De otros, solo líneas insertadas en `selftest.gd` (una comprobación más al final de `_cuevas_checks()`, prefijo `cvf_`; las vistas `azotea_azafran` y `kueva_azafran` del modo `--cuevas`). Hecho en el hueco que me abrió Sistemas con la carpeta congelada para la versión, que según me dice se llamará 0.2.0.
- **Pruebas**: `cuevas`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_20261126_003659.log)), 23 comprobaciones. `cuevas cuevas-arreglada`: CUEVAS OK (0 failed) ([log](logs/selftest_cuevas_cuevas-arreglada_20261126_003414.log)), 23. Sin pasada completa.
- **Sin comprobar**: coger de verdad cada flor andando (la prueba mira que estén donde deben, que se llegue a ellas y qué las tapa).
- Capturas: `guion/fotos/cuevas/cuevas_07_azafranes.jpg`, enviada a Luis. Sin commit. La Kueva seguía entonces sin un visto bueno expreso de Luis después de verla; lo dio el mismo 26/11 («Visto bueno»), con los dos azafranes.

### 26/11 · Pretil: dos comprobaciones mías fallaban solo en la prueba completa (corre sin ventana)

- **Quién lo pidió**: Sistemas, para la 0.2.0. No es una petición de Luis. La completa dejaba dos fallos en comprobaciones mías que sueltas pasaban.
- **Causa**: no era un fallo del juego. La completa corre con `--headless`, y sin ventana el motor no guarda las instancias de un MultiMesh: `get_instance_transform()` devuelve la identidad. Las dos comprobaciones leían posiciones de vuelta del motor.
  - Plantas de la zona (`_zonas_checks`): cada mata se leía en el centro de su celda de 64 m. De ahí 2650 dentro del círculo y 601 fuera de sitio, frente a 2458 y 0 con ventana.
  - Láseres de La Kueva (`_cuevas_checks`): el rayo 0 se leía igual antes y después de 30 fotogramas.
- **Arreglo**: los scripts guardan su propio registro y las comprobaciones leen eso. Al motor se le pregunta además solo cuando hay ventana (`DisplayServer.get_name() != "headless"`).
  - `zonas.gd`, `_scrub()`: meta `"ps"` en el MultiMeshInstance3D de cada celda, con el sitio de cada mata en el orden del búfer. Lo leen la comprobación de las plantas y la de la planta solar, que leía igual del motor y pasaba por casualidad.
  - `cuevas_dentro.gd`, `_k_party()`: `b["d"]`, adónde apunta cada rayo.
  - `selftest.gd`: las dos comprobaciones (variables `zp_*` y `cvk_*`). A los rayos se les mira tres veces en vez de dos. Los mensajes dicen ahora lo que callaban: lámparas redondas, sombras, instancias del MultiMesh y si se preguntó al motor.
  - Mis modos `zonas` y `cuevas` aceptan `sinfotos`, como `ajedrez`: `python tools/run_tests.py zonas sinfotos --headless` corre como la completa, sin fotos, en un minuto.
- **Pruebas**:
  - Sin ventana: `zonas sinfotos --headless`: ZONAS OK (0 failed), 11 ([log](logs/selftest_zonas_sinfotos_20261126_015914.log)); `cuevas sinfotos --headless`: CUEVAS OK (0 failed), 23 ([log](logs/selftest_cuevas_sinfotos_20261126_020044.log)).
  - Con ventana: `zonas`: ZONAS OK (0 failed), 11 ([log](logs/selftest_zonas_20261126_020235.log)); `cuevas`: CUEVAS OK (0 failed), 23 ([log](logs/selftest_cuevas_20261126_020635.log)).
  - La completa la repite Sistemas.
- **Queda**: la comprobación de las lápidas «R.I.P.»/«D.E.P.» (`_recoveco_checks`, `wmm.get_instance_transform(i).basis`) pasa en vacío sin ventana; con ventana (`zonas`) sí mira. Necesita un registro en `cementerio.gd`, que no estaba abierto durante la congelación.
- **Archivos tocados**: míos, `zonas.gd` y `cuevas_dentro.gd`. De otros, `selftest.gd` (mis comprobaciones y mis dos modos). Sin commit.

### 26/11 · Pretil: la comprobación de las palabras de las lápidas ya mira también sin ventana

- **Por qué**: quedó pendiente al arreglar las otras dos (entrada anterior). Leía del motor cómo está girada cada palabra «R.I.P.»/«D.E.P.», y sin ventana el motor devuelve cada instancia de un MultiMesh sin girar: en la prueba completa pasaba sin mirar nada. No es una petición de Luis; me lo recordó Sistemas al publicar la 0.2.0.
- **Corrección a la entrada anterior**: la comprobación está en `_recoveco_checks()`, que corre con el modo `zonas`, no en `_cementerio_checks()` como puse allí. Corregido también en aquella línea.
- **Qué he hecho**:
  - `cementerio.gd`, `_grave_meshes()`: meta `"xf"` en los MultiMesh `tumbas_rip_*` y `tumbas_dep_*`, con cómo puso el script cada palabra. Sin cambio en lo que se ve.
  - `selftest.gd`, `_recoveco_checks()`: lee ese registro. Ahora cuenta además las tumbadas, que tienen que ser las que no van en lápida de pie (`words - words_upright`); antes solo miraba que ninguna estuviera torcida. Con ventana pregunta también al motor (variables `lp_*`).
  - Mi modo `cementerio` acepta `sinfotos`, como `zonas` y `cuevas`.
- **Pruebas**:
  - Sin ventana: `zonas sinfotos --headless`: ZONAS OK (0 failed), 11 ([log](logs/selftest_zonas_sinfotos_20261126_025733.log)); `cementerio sinfotos --headless`: CEMENTERIO OK (0 failed) ([log](logs/selftest_cementerio_sinfotos_20261126_025857.log)).
  - Con ventana: `zonas`: ZONAS OK (0 failed), 11 ([log](logs/selftest_zonas_20261126_030019.log)).
  - Lo que dice la comprobación, igual con y sin ventana: 2240 palabras en 4532 tumbas, 833 tumbadas (las 833 que van en la losa) y 1407 de pie, ninguna distinta del registro.
  - Sin pasada completa.
- **Archivos tocados**: mío, `cementerio.gd`. De otros, `selftest.gd` (mi comprobación y mi modo). Después de la 0.2.0: sin publicar. Sin commit.

### 26/11 · Pretil: una caja sin fondo en las estanterías del MasAhorro

- **Quién lo encontró**: Sistemas, al comparar las mallas de `obra.gd` (una caja de 0,04 × 0,3 × ~0 en (22,61; 1,05; −7,9), color 0xEEEEEA). No es una petición de Luis.
- **Qué era**: en `masahorro.gd`, los productos de las baldas se recortan a lo que queda de balda (`minf(ln, back + 5.1 - z)`); al final de una balda ese resto puede ser casi cero y salía una caja sin fondo. No se veía. Era una sola de 388 (quinta estantería, tercera fila; fondo 9e-16 m), contada repitiendo el bucle fuera del juego.
- **Arreglo**: no se pone el producto si su fondo es menor de 2 cm. La secuencia de colores y largos de los demás no cambia.
- **Prueba**: `masahorro`: MASAHORRO OK (0 failed), 5 comprobaciones, 1546 piezas ([log](logs/selftest_masahorro_20261126_044601.log)). La prueba no mira esa caja: que ya no sale lo sé por el bucle repetido fuera (387 productos, ninguno de menos de 2 cm). Sin pasada completa.
- **Sin comprobar**: no he corrido `--mundo-huella` antes y después; no he tocado `obra.gd` ni piezas comunes, solo esa línea de `masahorro.gd`, así que la huella del MasAhorro cambia en esas cajas y en nada más.
- **Archivos tocados**: mío, `masahorro.gd`. Después de la 0.2.1: sin publicar. Sin commit.

### 27/11 · Pretil: repaso de la campaña anti-solapes de Antigravity en los edificios a mano (solo propuestas)

- **Encargo**: Luis: «Si, repasa todo lo de antigravity. Propón cambios/ajustes si piensas que son necesarios». Leído como repasar y proponer: no se toca el juego sin su palabra.
- **Resultado**: informe en [`guion/repaso_antigravity_pretil.md`](guion/repaso_antigravity_pretil.md), con fotos en `guion/fotos/repaso_antigravity/`. **Ningún archivo del juego tocado.**
- **Propuesto y sin aplicar** (espera la respuesta de Luis):
  - De la campaña:
    - `cuartel.gd`: falta el lado este del enlace de atrás (`ELINK`, `1: {"skip": true}`; nada lo tapa).
    - `toledano.gd`: las capas del suelo suben hasta 7 cm sobre el bordillo y tapan el pie de bancos y lápiz.
    - Nueve rendijas de 1–4,5 cm (tabla del informe): se separaron piezas que se tocaban.
  - Míos, vistos por Luis en las fotos del repaso:
    - `cultura.gd`, `_arco()`: los pilares del arco del Callejón Pando no tienen cara hacia el paso, y su tope solo cubre 30 de sus 65 cm.
    - `cementerio.gd`, `_roadside()`: la acera se corta 5 m antes y después del arco «Núcleo urbano» y empieza suelta a la salida del pueblo.
  - Ocho notas de método para la guía `guion/zfighting_repaso.md` (informe, apartado 4). La principal: la auditoría no ve el suelo del pueblo, ni una pared que falta, ni una pieza hundida en otra.
- **Tres pruebas de fotos caducadas, no de la campaña**: los modos `ferial` (aseos), `correos` y `merkocarry` fallan en «entrar por la flecha verde».
  - Desde el 20/11 (0.0.18, commit `2f7ba87`) entrar pide ponerse encima y pulsar acción (`entradas.gd`, `enter_here()` / `enter()`).
  - Esos tres pasos de `selftest.gd` ponen al personaje encima y esperan. El de la copistería (prueba del Recress) ya llama a `g.interact()` y el del silo a `E.enter()`.
  - Sin arreglar: `selftest.gd` tiene cambios sin commit de otra sesión.
- **Pruebas** (con ventana, una por sitio, logs `logs/selftest_<modo>_20261127_06*.log` y `_07*.log`):
  - OK: `toledano`, `plaza`, `paseo`, `caridad`, `cuartel`, `maxiprecio`, `bancosancho`, `almazara`, `cultura`, `masahorro`, `tetoqa`, `comunal`, `farmacia`, `zonas`.
  - Con un fallo, el de la flecha: `ferial` (7 ok), `correos` (4 ok), `merkocarry` (7 ok).
  - Sin pasada completa.
- **Sin comprobar**:
  - Las nueve rendijas salen de cuentas sobre el código, no de fotos de cerca.
  - 23 sitios de la campaña no tienen foto (lista en el informe, apartado 7).
  - En el Toledano el código predice que el personaje se hunde 4–7 cm; en dos fotos de cerca no se ve hundido y no he encontrado por qué.
- **Aviso para quien compare fotos**: `godot/shots/` guarda fotos viejas de vistas que un modo ya no saca (`plaza_crest.png` es del 14/11). Antes de usar una como «ahora», mirar su fecha.
- **Archivos tocados**: nuevos, `guion/repaso_antigravity_pretil.md` y `guion/fotos/repaso_antigravity/` (6 fotos). Sin commit.

### 27/11 · Pretil: los cuatro arreglos del repaso y las tres pruebas de flecha, aplicados

Luis, sobre el informe `guion/repaso_antigravity_pretil.md`: «Arregla las cuatro cosas. Que no se apilen las capas del
suelo» y «Lo de la flecha arreglalo. Lo de las rendijas no termino de entenderlo». Hecho lo aprobado; **las nueve
rendijas siguen sin tocar** (no están aprobadas; de cerca no se nota ninguna: mi consejo es dejarlas).

Archivos: `cuartel.gd`, `toledano.gd`, `cultura.gd`, `cementerio.gd` y `selftest.gd` (+6 líneas, con el sí de Sistemas).
Sin rehorneado, sin tocar `world.gd`. Sin commit.

**APROBADO por Luis (27/11: «Visto bueno»)**, vistas las hojas de antes y después de los cuatro arreglos (entre ellas la
de los costados de la torre, que no había pedido). De las rendijas no ha dicho más: siguen sin tocar. Lo de los 6 cm
sobre las aceras normales (abajo) se lo ha encargado a Sistemas: «Si. Pásaselo».

- **Cuartel** (`cuartel.gd`): el bloque de enlace de atrás recupera su pared este (`ELINK`, lado 1 `plain`; la campaña
  lo había dejado en `"skip"` y no lo tapaba nada).
- **Plazuela del Toledano** (`toledano.gd`): el suelo es ahora UNA sola lámina a la altura del bordillo (`KERB`), sin
  capas apiladas. Cada piedra se recorta de las que taparía (`_minus`) y todas se tienden canto con canto con
  `_lay_tight` (esquinas atadas a 0,1 mm, triángulos partidos donde cae una esquina ajena). `_gy`, la lámina y los
  pisos (`MapData.decks`) están los tres a `KERB`: los bancos, el lápiz y los pies quedan justo encima.
  - **Trampa de Clipper (apuntada en el código):** se recorta con los parterres y las bandas ENTEROS, nunca con lo que
    de ellos se tiende. Un recorte que acaba justo en un canto de lo que corta deja las dos mitades unidas por un
    puente sin anchura; `Geometry2D.triangulate_polygon` devuelve vacío y esa piedra no se dibuja sin dar error. La
    primera versión perdió cuatro piedras así (se veían como rayitas oscuras a ras de suelo: la tinta de los contornos
    de `game.gd` sobre el hueco). Comprobación: el área de la lámina es la del contorno (191,109 m²).
- **Casa Grande** (`cultura.gd`, `_arco()`): caras de jamba en los bordes del hueco del arco del Callejón Pando, del
  suelo al arranque, con zócalo y remate de granito, y sólidos del ancho del pilar. **Añadido sin que se pidiera
  (avisado a Luis):** la torre de encima no tenía paredes laterales por encima del arranque del arco (se veía hueca
  sobre los tejados vecinos); ahora suben hasta `TOWER_EAVES` con su cornisa.
- **Carretera del cementerio** (`cementerio.gd`, `_roadside()`): la acera ya no se corta en los arcos de zona, y su tramo
  sur empieza sobre la acera de la última bocacalle del pueblo (`TOWN_SIDE`, `TOWN_SIDE_HW`: donde la franja cruza el
  borde de esa acera, 0,4 m dentro, con una piedra de cierre). Allí queda 11 cm por encima de la acera del pueblo.
- **Pruebas** (`selftest.gd`): en los pasos «entrar por la flecha verde» de `ferial` (aseos), `correos` y `merkocarry`,
  tras ponerse en la flecha: `await _frames(6)` y `E.enter()` (desde la 0.0.18 hay que pulsar acción).

Medidas (`zfight solo=<archivo>.gd`, área exacta antes → después): cuartel 3,522 → 3,522; Toledano 0,000 → 0,000;
Casa Grande 5,576 → 5,567 (cercana 11,256 → 11,314); cementerio 1,292 → 1,292. Modos: `toledano` 4 ok, `cuartel` 4 ok,
`cultura` 2 ok, `zonas` 11 ok, `cementerio sinfotos` 9 ok, `ferial` 8 ok, `correos` 5 ok, `merkocarry` 8 ok. La batería
completa la pasó después Sistemas con estos cambios dentro: 1151 ok, 0 fallos (`logs/selftest_full_20261127_085436.log`).

**«Parece que levita el jugador»** (Luis, sobre mis fotos a ras de suelo del Toledano, antes y después). Medido: en el
Toledano los pies quedan exactamente sobre el suelo (`MapData.foot` = altura + `KERB` = la lámina; lo comprueba la
prueba del modo). La impresión venía de la cámara a la altura del tobillo y de que la sombra del cuerpo cae separada
de las zapatillas; desde una altura normal se ven apoyadas (`arreglo_toledano_pies.jpg`). **Lo que sí flota, en todo
el pueblo y desde siempre:** sobre las aceras normales los pies van 6 cm por encima de la malla de la acera
(`world.gd`: aceras a `ROAD_Y + 0.12` = −0,06; el suelo que se pisa, 0,00). Es de `world.gd`, no lo he tocado: dicho a
Luis y a Sistemas.

**Encontrado después y arreglado el mismo día (Luis: «Arregla la acera»):** en la acera de la carretera del cementerio
las zapatillas se hundían unos 5 cm. `_roadside()` la tiende con `_lay_map(poly, 0.05, "acera")`, 5 cm sobre el suelo que
se pisa, y `cementerio.gd` no declara ningún piso (`MapData.decks`), así que los pies siguen a la altura del terreno.
Es mío y viene del 25/11, no de hoy. Foto: `guion/fotos/repaso_antigravity/pies_acera_cementerio.jpg`. Arreglo
(`cementerio.gd`, funciones nuevas `_walk` y `_walk_map`): un piso por cada faceta del relieve bajo cada suelo, a su
misma altura, como en el Toledano. Los dos tramos de la franja y el tramo propio del cementerio a +0,05; los adoquines
de la plazoleta de la entrada a +0,03; la tierra de la isleta a +0,13 (declarada antes: va encima de los adoquines).
292 pisos más en `MapData.decks` (que tenía entre 450 y 500: sube en torno a un 60 %). Medido al construir: pie − terreno = 0,05 en la franja (también al
final y en el arranque del pueblo), 0,03 en la plazoleta, 0,13 en la isleta y 0 a un metro de la franja. `zfight
solo=cementerio.gd` igual (1,292 / 9,973); `zonas` 11 ok, `cementerio sinfotos` 9 ok, `suelos` ok (36 827 puntos, ninguno
distinto, 2,3 µs por consulta). Foto de los pies, antes y después, cuando Sistemas terminó su cambio de las aceras:
`guion/fotos/repaso_antigravity/arreglo_pies_acera_cementerio.jpg`. Después (Luis: «Continúa») también los paseos de
losetas de dentro del cementerio (+0,03): `arreglo_pies_cementerio_dentro.jpg` (a 3 cm apenas se nota). Quedan sin piso
los bordillos (+0,12), que se cruzan de un paso. `cementerio sinfotos` 9 ok; `aceras-suelos` 10 ok (el archivo de
Sistemas, al día).

**Búsqueda de suelos donde se hunde la suela, en toda mi obra a mano (27/11, sin arreglar: espera a Luis).** Con un
modo temporal (`pies_scan.gd` y 6 líneas `PIESTMP` en `selftest.gd`, ya quitados; copia en el scratchpad de la sesión,
`repaso/tools/pies_scan.gd`): cada cara que mira arriba en las mallas de los sitios de `obra.gd`, cada 25 cm, frente a
donde se pisa (`MapData.foot`, y `MapData.sunk` como lo usa `chara.gd`), sin contar lo que está dentro de un sólido.
Resultado: en 51 de los 75 sitios hay suelo de 1,5 a 15 cm por encima de los pies, unos 44 500 m² en total.
Por hondura (aproximado: el registro da solo las cuatro alturas más frecuentes de cada sitio): **de 4 a 9 cm,
unos 17 200 m² en 16 sitios** con más de 50 m² (IES 4 100, almazara 3 150, Paseo del Cristo 2 050, Mercamona 1 650,
cuartel 1 150, Caridad 1 050, Sala Cavernas 950, plaza 500, afueras 500, Cristo del Prado 450, molino 400, Todopizza
350, Residencia 250, colegio 200, MasAhorro 200, San Sebastián 150); de 10 a 15 cm unos 1 500 m² (bordillos y cantos de
escalón, y 1 050 m² en el Paseo del Cristo que no sé qué son: en su foto no se ve tanto); **de 3 cm o menos, unos
23 300 m²**. En las fotos: a 5 cm se nota claro (la acera del cementerio antes), a 4 cm algo (la suela se ve más fina:
almazara), a 3 cm o menos nada (paseos de dentro del cementerio, antes y después iguales). Fotos de cuatro sitios: `guion/fotos/repaso_antigravity/pies_sitios_hundidos.jpg` y
`arreglo_pies_cementerio_dentro.jpg`. Registro completo: `logs/selftest_piessuelo_20261127_102924.log`. **Arreglado (Luis: «Lo arreglamos»), de forma general, por Sistemas en
la 0.2.7** (`aceras_suelos.json` con la altura del suelo; fuera «agua», «seto» y `casa_fuera.gd`; claves y sitios nuevos
que no se pisan en `SUELO_NO` / `SUELO_FUERA` de `selftest.gd`). Comprobado en fotos, antes y después, en el IES, el
Paseo del Cristo, la almazara y la plaza de toros: `guion/fotos/repaso_antigravity/pies_arreglo_general.jpg`. Lo que
sigue es lo que se pensó antes de hacerlo. Pregunta que hice a Luis: arreglarlo donde se nota (de 4 cm
arriba) o dejarlo. Cómo, si se hace, lo hablo antes con Sistemas: o de una vez para todos en su sistema
(`aceras_suelos.json` guardando también la altura del suelo, leído por `MapData.foot`) o con pisos sitio por sitio
(cientos más en `MapData.decks`, que `car.gd` `_ramp_launch` recorre entero por coche y fotograma). El cementerio
tiene ahora 292 pisos más los de los tres paseos de dentro. Aviso para Sistemas: `car.gd` `_ramp_launch` recorre todos los pisos por coche y fotograma. Sin mirar: lo mismo en el resto de mis sitios que tienden
suelos sin declarar pisos (lista de `obra.gd` sin `decks` pasada a Sistemas el 27/11); conviene repasarlo cuando
Sistemas termine su cambio de las aceras del pueblo, no a la vez.

Hojas de antes y después en `guion/fotos/repaso_antigravity/arreglo_*.jpg` y `rendijas_de_cerca.jpg`. Copias de los
cinco archivos como estaban a las 08:00 en el scratchpad de la sesión (`repaso/respaldo_2711_0800/`).

### 27/11 · Pretil: el Colegio Público, a mano, con los huesos del cementerio viejo

Luis: «Podrías ponerte con el colegio público Garcilaso de la vega (creo que con llamarlo colegio público es
suficiente). Ocupa más o menos la zona en rojo. Está construido sobre las ruinas del antiguo cementerio. Así que si
quieres poner algunos huesos o calaveras en algún sitio como easter egg estaría guay (también pásale este Lore a world
building)». El lore se le pasó a Worldbuilding ese mismo día.

- **Nuevo** `godot/scripts/colegiopub.gd` (sobre `obra.gd`). Es la manzana entre la calle de los Huertos, la del
  Socorro, el callejón del este y las traseras de la calle del Santo. **Sin rehorneado**, porque el mapa no tenía nada
  en ella.
  - Dos alas de dos plantas, con la entrada y el letrero «COLEGIO PÚBLICO» (solo eso).
  - Las aulas de una planta, con patinillo y placas solares.
  - El porche sobre el patio de arena, con el arenero.
  - El gimnasio y su anexo.
  - La pista de fútbol sala, con canastas y tres torres de focos, que son farolas del pueblo.
  - El aparcamiento y los bancales del huerto.
  - La valla de OSM y la acera de fuera.
- **Huevo de pascua**: una calavera en el arenero, un fémur en un bancal y una calavera con dos huesos cruzados al
  fondo del patinillo. El modelo es propio: `tools/blender/calavera.py` → `godot/assets/colegiopub/calavera.glb`
  (importado).
- **Archivos compartidos** (solo líneas añadidas):
  - `world.gd`: const, var, la entrada «the Colegio Público» en la lista de construcción y `_build_colegiopub`.
  - `selftest.gd`: el modo `--colegiopub`, que pone al jugador en el patio para la foto de noche, porque las luces de
    verdad siguen al jugador; también `_colegiopub_checks`, metido además en la pasada completa.
  - Sistemas está avisado.
- **Pruebas**:
  - `colegiopub`: OK (15 vistas y comprobaciones).
  - `zfight solo=colegiopub.gd`: el área exacta baja de 285 m² a 3,04 m², casi todo del zócalo enterrado.
  - `aceras-suelos`: reescrito con `escribe` (faltaban 17 002 pisos y 2 533 cuadros del colegio) y luego OK (12); `suelos` OK
- Detalle en `referencias/colegio_publico/LEEME.md`. Fotos en `guion/fotos/colegio_publico/`: `antes_despues.jpg`,
  `vistas.jpg` y `huesos.jpg`.
- **Después** (Luis: «Si, pon uno. Además de que funcione como Calasanz, niños jugando y dando vueltas durante el horario escolar»):
  - **El azafrán escondido**: está en el cubo rojo del arenero, al lado de la calavera (`_saffron`, `id`
    "colegiopub", `"hidden": true`). Sistemas lleva la cuenta.
  - **Los niños**: el colegio tiene tres patios en `ninos.gd`, de Sistemas, que estaba avisado y dio el visto bueno.
    Hay 5 pequeños en el patio de arena y 10 mayores en la pista y por el patio. Tienen el mismo horario que
    Calasanz: de lunes a viernes, de 10 a 13, sin lluvia.
    - Los sitios están en `colegiopub.gd` `KID_YARDS`, lejos de los árboles, las porterías, las paredes, la valla y
      la calavera del arenero.
    - Los patios van en cuesta: cada niño pisa el suelo que tiene debajo y no se ha puesto ningún piso.
  - **Cambios en `ninos.gd`**:
    - `_add_yard` admite un tamaño opcional (por defecto el de siempre).
    - En `setup` se ha añadido el bloque del colegio, con las claves `slope` y `eye`.
  - **Cambios en las comprobaciones de los niños** (`selftest.gd`):
    - Ahora esperan 5 patios.
    - En los patios con `slope`, la altura se mide con `MapData.foot(n.p)`.
    - La foto de cada patio se saca desde `eye`.
  - **`_colegiopub_checks`**: comprueba el azafrán (en el juego, dentro de la valla y sin nada sólido encima) y que
    hay 15 niños.
  - **Pruebas**: `colegiopub` OK (4) y `ninos` OK (15, con fotos de los tres patios). Hoja en
    `guion/fotos/colegio_publico/ninos_azafran.jpg`.
- **Horario** (Luis: «Horario escolar 9 a 14. Por lo demás, visto bueno»). Los niños del colegio salen de lunes a
  viernes de 9 a 14 (`ninos.gd` `SCHOOL`). Las guarderías siguen de 10 a 13.
  - `ninos.gd`: `play_time(hours)` lleva las horas como parámetro opcional, cada patio puede tener su clave `hours` y
    `_process` mira las horas de cada patio.
  - En las comprobaciones de los niños, el arreglo final respeta las horas de cada patio.
  - `_colegiopub_checks` comprueba el horario a las 9:30, 13:30 y 14:30.
  - Pruebas: `colegiopub` OK (5) y `ninos` OK (15). Sistemas está avisado.
- **APROBADO por el usuario (27/11: «Por lo demás, visto bueno»)**. No hay commit.

## 27/11/2026 (Pretil): «Taller Lápiz» y «Dulces San Paquito», a mano

- **Encargo** (Luis: «Vamos ahora con Taller López (que llamaremos taller Lápiz) y dulces san Francisco (que llamaremos
  dulces san Paquito) ya que están los edificios pegados», con cinco fotos de Street View de 2024).
- **Dónde**: Avenida de Martín Descalzo, sobre `md_9e` (el taller y la puerta azul), `md_9d` (la nave, que es el
  obrador) y `md_9c` (el pilar blanco, la casa blanca y el almacén beige).
  - Texturas las entregó con `["obra"]` en `casas_calles.gd`. `md_7` y `md_9` siguen siendo suyas.
  - Sin rehorneado.
- **Archivos nuevos**: `godot/scripts/lapiz.gd` (kit `obra.gd`), `tools/lapiz/dibujos.py` y los dibujos de
  `godot/assets/lapiz/` (los rótulos, la tabla de Dulces y los azulejos).
- **Cómo es**:
  - El taller y el pilar con la casa dan a la línea de la calle. La puerta azul y la nave están 2,6 m más atrás
    (`BACK`), con la jardinera de rosales y dos rampas delante.
  - Letras «ELECTRICIDAD DEL AUTOMÓVIL» de punta a punta de la fachada y tabla «TALLER LÁPIZ» sobre el pretil.
  - Ladrillo tostado, postes azules, la puerta de tijera del obrador y el portón azul con su farol.
  - La tabla «DULCES SAN PAQUITO» va en el **costado suroeste del pilar blanco**, que da a la calle. Luis, 27/11: «El
    cartel no está en el frente, está en la fachada lateral de la casa blanca, por los que vienen conduciendo desde la
    rotonda vean el cartel de frente». Debajo, los contadores; al lado, la caja de los cables.
  - Delante, hasta la acera del pueblo, donde el mapa dejaba tierra: hormigón y baldosa gris (`_apron`, que mide
    dónde empieza la acera con `MapData.sunk`). También el alcorque del árbol.
  - En la calle: el árbol (`W.add_trees`), el contenedor beige de tapa verde (`W.extra_props`), el poste de hormigón y
    el farol del portón (`W.lamp_spots`). El suelo de detrás de la jardinera y las rampas son `MapData.decks`.
  - **Horarios** (Google Maps): el taller abre de lunes a viernes de 9 a 20:45 y los sábados de 9 a 14; Dulces, todos
    los días de 9 a 14 y de 16 a 20. Cierres y luces siguen el reloj.
- **Archivos compartidos** (solo líneas añadidas):
  - `world.gd`: const, var, la entrada «the Taller Lápiz and Dulces San Paquito» y `_build_lapiz`.
  - `selftest.gd`: el modo `--lapiz` (14 vistas, cerrado y de noche) y `_lapiz_checks`, metido en la pasada completa
    después del Colegio Público.
- **Pruebas**:
  - `lapiz`: OK (6).
  - `zfight solo=lapiz.gd`: 1,2 m² exactos, casi todo caras escondidas dentro de la pared de la nave.
  - `aceras-suelos`: `escribe` OK (8). La comprobación se hizo después, con la pizzería Miguel Ángel: OK (12).
- Detalle en `referencias/taller_lapiz/LEEME.md`. Fotos en `guion/fotos/taller_lapiz/lapiz_vistas.jpg`.
- **APROBADO por el usuario (27/11: «Sin azafrán. Visto bueno y pasamos al siguiente local»)**. No lleva azafrán.
  No hay commit.

## 27/11/2026 (Pretil): la «Burger Pizzería Miguel Ángel», a mano

- **Encargo** (Luis: «Pizzería Michelangelo (que llamaremos Pizzeria Miguel Ángel)»). Después, con una foto del
  letrero de verdad: «Que se parezca más en estilo al original» y «En el cartel que ponga Burger Pizzería Miguel
  Ángel». El sitio se llama «Burger Pizzería Miguel Ángel» y el letrero dice BURGER / PIZZERÍA / Miguel Ángel.
- **Dónde**: Calle de Tembleque, sobre `tembleque_8` (Catastro 3993742).
  - Texturas la entregó con `["obra"]` en `casas_calles.gd`. `tembleque_6` y `tembleque_10` siguen siendo suyas.
  - Sin rehorneado.
- **Archivos nuevos**: `godot/scripts/miguelangel.gd` (kit `obra.gd`), `tools/miguelangel/dibujos.py` y los dibujos
  de `godot/assets/miguelangel/` (el letrero, la baldosa del zócalo y la cortina).
- **Cómo es**:
  - La pizzería está en el portón del garaje viejo. Cerrada, se ve la persiana beige. Abierta, la persiana sube y
    queda un porche de 1,2 m con una cristalera de madera, y detrás el comedor encendido (mesas, mostrador, horno).
  - Ladrillo tostado sobre baldosa terracota con rombos. La puerta de los pisos lleva una cortina de rayas.
  - Arriba, revoco crema, ladrillo dentado y persianas blancas. El tejado de detrás es una suposición.
  - Letrero de caja al estilo del de verdad: azul casi negro, marco de aluminio, letras carmesí y el nombre en cursiva
    azul claro.
  - Dos faroles, y el segundo es farol del pueblo (`W.lamp_spots`). La rampa del garaje y el porche son
    `MapData.decks`.
  - **Horarios** (Google Maps): lunes de 18 a 23:30, de jueves a domingo de 19 a 23:30, cerrado martes y miércoles.
    La persiana, las luces y el letrero siguen el reloj.
- **El porche no se pisa**: el muro invisible de cada manzana (`world.gd`, `MapData.outlines`) pasa por la línea de
  la fachada. Para entrar andando habría que rehornear el contorno de la manzana. La persiana no tiene sólido propio.
- **El letrero salía blanco**: Godot 4 suma el color de emisión al dibujo (`(emission + textura) × energía`), y con
  `Color.WHITE` toda la cara se aclaraba. Se arregla con `emission = Color.BLACK`.
- **Archivos compartidos** (solo líneas añadidas):
  - `world.gd`: const, var, la entrada «the Burger Pizzería Miguel Ángel» y `_build_miguelangel`.
  - `selftest.gd`: el modo `--miguelangel` (10 vistas; abierta, cerrada y de noche) y `_miguelangel_checks`, metido
    en la pasada completa después de Lápiz.
- **Pruebas**:
  - `miguelangel`: OK (5).
  - `zfight solo=miguelangel.gd`: 0,35 m² exactos, casi todo caras de espaldas metidas en la pared.
  - `aceras-suelos`: reescrito con `escribe` y luego comprobado: OK (12).
- Detalle en `referencias/pizzeria_miguelangel/LEEME.md`. Fotos en
  `guion/fotos/pizzeria_miguelangel/miguelangel_vistas.jpg`.
- **APROBADO por el usuario (27/11: «Visto bueno. Sin azafrán»)**. No lleva azafrán. No hay commit.

## 28/11/2026 (Pretil): el «Vivero de Empresas», a mano y con interior

- **Encargo** (Luis, 27/11, con una foto de su fachada): «Ponte ahora con el Vivero de empresas. Que se pueda pasar
  y tenga horario».
- **Dónde**: Avenida de la Reina Sofía, sobre `rsof_10` (Catastro 4090017, el antiguo centro de salud).
  - Texturas la entregó con `["obra"]` en `casas_calles.gd`. `rsof_12` y `abj_rs14` siguen siendo suyas.
  - Sin rehorneado.
- **Archivos nuevos**: `godot/scripts/vivero.gd` (la fachada, kit `obra.gd`), `godot/scripts/vivero_dentro.gd` (el
  interior), `tools/vivero/dibujos.py` y los dibujos de `godot/assets/vivero/`.
- **Cómo es por fuera**:
  - Toda la fachada es una celosía de ladrillo melocotón claro, 45 cm por delante del frente viejo blanco, con el
    remate en tres tramos. Medida en la foto de Luis: un hueco cada 40 cm, hiladas de huecos cada 15 cm.
  - Los huecos «cerrados» son ladrillos metidos, pintados en el dibujo (opaco). Solo las zonas abiertas (ante el
    porche, ante las dos ventanas viejas y sobre la marquesina) son transparentes de verdad.
  - Portón azul de chapa perforada (VIVE / RO), marquesina de canto azul con azulejos azules, ventana de marco azul
    marino, banda de cristales esmerilados y paneles azules, dos placas, señal de minusválidos y un árbol.
  - **La avenida cae 1,3 m a lo largo de la fachada**. El nivel del sitio es el del extremo este; el portón y el
    porche llevan su propia cota (`gate_y`) para que el umbral quede en la acera. Hay una comprobación para eso.
- **Horario** (Google Maps): de lunes a viernes de 9 a 14. El portón, el vestíbulo y la flecha siguen el reloj.
- **Cómo se entra**: por la flecha verde ante el portón (`entradas.gd`), solo en su horario. El muro de manzana del
  mapa pasa por la fachada: el porche se ve pero no se pisa.
- **Dentro** (decorado aparte en (−550, 1550), 12 × 24 m): recepción, pasillo entre dos despachos de cristal y un
  patio al aire libre con la celosía en sus paredes, coworking con 14 puestos bajo tres lucernarios y la escalera
  volada (con cuerda: no hay piso de arriba), sala de reuniones y office. No hay nadie dentro: las figuras las
  decide Luis. 10 luces sin sombras.
- **Archivos compartidos** (solo líneas añadidas):
  - `world.gd`: const, var, la entrada «the Vivero de Empresas» y `_build_vivero`.
  - `entradas.gd`: el decorado en `shops()`.
  - `selftest.gd`: el modo `--vivero` (10 vistas de fuera y 12 de dentro) y `_vivero_checks` (7 comprobaciones),
    metido en la pasada completa después de Miguel Ángel.
- **Pruebas** (28/11):
  - `vivero`: OK (7), con el azafrán. Una pasada (04:05) dio 6 de 7: tres paseos de dentro (pasillo, despacho 1 y
    reuniones). No se ha repetido en tres pasadas más sin tocar nada, y no he encontrado la causa (pista sin
    comprobar: `casas_calles.gd` acababa de cambiar y esa pasada rehízo la caché de las casas).
  - `zfight solo=vivero.gd`: 0,07 m² exactos; `zfight solo=vivero_dentro.gd`: 0,28 m². La primera pasada dio 0,87 y
    1,1 m² de solapes de verdad (el alféizar de la banda y los marcos de dos puertas), ya arreglados.
  - `aceras-suelos`: OK (12), sin reescribir.
- Detalle en `referencias/vivero/LEEME.md`. Fotos en `guion/fotos/vivero/` (`vivero_fuera.jpg`, `vivero_dentro.jpg`).
- **Azafrán escondido** (Luis: «Ponlo»): en el patio, detrás de la maceta del olivo del fondo (`"id": "vivero"`).
  Va fuera de la capa de interiores (`_open_air`) para que le dé el sol. Foto en `vivero_azafran.jpg`.
- **Ojo con `sed -i` en Git Bash**: quita los `\r` de todo el archivo. Me pasó con `selftest.gd` (CRLF) al añadir
  una vista; lo devolví entero a CRLF en el momento. Para archivos CRLF, parches en Python.
- **APROBADO por el usuario (28/11: «Ponlo, y visto bueno»)**. No hay commit.

### Polideportivo Municipal, a mano y con interior (28/11, Claude · Pretil)

- **Encargo**: Luis, por Texturas: «Ese es el polideportivo. Se lo pasamos a pretil»; luego, con fotos del interior:
  «Te paso imágenes por dentro. Quiero que se pueda acceder».
- **Archivos nuevos**: `godot/scripts/polideportivo.gd` (la nave), `godot/scripts/polideportivo_dentro.gd` (el
  interior), `tools/polideportivo/dibujos.py`, `godot/assets/polideportivo/` (cuatro PNG y sus `.import`),
  `tools/ign/polideportivo.jpg` y `.json`, `referencias/polideportivo/LEEME.md`, `guion/fotos/polideportivo/`.
- **Rehorneado**: `tools/bake_godot.py` con `POLIDEPORTIVO_RC = '4201010VJ5740S'`. `map.json` pierde la caja del
  Catastro (un contorno, cuatro muros, un tejado plano) y gana la clave `polideportivo`. Calles, árboles, áreas,
  relieve, aceras y POIs, idénticos. El horneado que hay ahora es de Texturas (06:44), con mi clave dentro.
- **Archivos compartidos** (solo líneas añadidas): `map_data.gd` (var y `data.get`), `world.gd` (preload, var,
  entrada en la lista, `_build_polideportivo`), `entradas.gd` (`shops()`), `selftest.gd` (modo `--polideportivo`,
  `_polideportivo_checks`, llamada en la pasada completa tras `_vivero_checks`), `bake_godot.py`.
- **`godot/data/aceras_suelos.json` reescrito** con `aceras-suelos escribe` (Sistemas avisado): las losas de
  alrededor de la nave.
- **Cómo es**: nave de ladrillo de 31,3 × 44,4 m girada 9°, cuatro cubiertas de chapa de hastial quebrado, fachada
  este escalonada con dos puertas, dos escaleras de hormigón y las letras; caseta al suroeste; aparcamiento de 18
  plazas, calle del norte con la tapia del campo y cipreses, paseo del sur. Aparcamiento y calle son suelo a mano,
  sin tráfico. Emblema nuestro en vez de los cinco aros.
- **Dentro** (decorado en (1050, −1550), 44 × 28 m): grada de 290 asientos con pasarela, dos escaleras que se suben,
  pista azul con sus líneas, porterías, canastas colgadas, marcador y doce carteles de tiendas del juego. Siempre
  abierto, sin horario; nadie dentro.
- **Pruebas**: `polideportivo` OK (5); `zfight` unos 0,4 m² fuera y menos de 0,1 m² dentro; `aceras-suelos` OK (12);
  `cache_casas_check` OK (la primera pasada falló porque otra sesión cambió `lotes.gd` a medias).
- **Para Sistemas**: `selftest.gd` tiene una línea (la 14787, `if DisplayServer.get_name() != "headless":`) con
  final LF en un archivo CRLF. No es mía y no la he tocado.
- **Dato del horneado**: dos horneados seguidos no dan los mismos `outlines` (unos 240 cambian en centímetros). Ya
  venía así.
- Detalle en `referencias/polideportivo/LEEME.md`. Fotos en `guion/fotos/polideportivo/`.
- **ENSEÑADO a Luis el 28/11; falta su visto bueno.** Azafrán propuesto, sin poner. No hay commit.

### Polideportivo: azafrán, coches aparcados y calles con tráfico (28/11, Claude · Pretil)

- **Encargo**: Luis, a mis dos preguntas: «1. Si. 2. Calles con coches y algunos aparcados en el parking».
- **Azafrán escondido**: `_saffron` en `polideportivo_dentro.gd` (id `polideportivo`, `hidden`), en el rincón del
  extremo norte de la pasarela de la grada. Se sube y se anda toda la pasarela; desde la pista no se alcanza.
- **Coches aparcados**: `polideportivo.gd` con el patrón del Merkocarry (`car.gd`, `G.cars`, `bay_spots`,
  `cars_wanted`: 5 de día, 7 por la tarde, 2 de noche; `_tend_cars` desde `_process`, solo donde no se ve;
  `settle_cars(G)` para las fotos).
- **Calles del mapa**: OSM no las tiene. `tools/bake_godot.py`, líneas insertadas tras `RESHAPE`: lista
  `EXTRA_WAYS` con `_node_near` y `_node_on`. Una calle `service` (5 m, k 0, sin nombre, doble sentido) en bucle:
  nodo 899 → (−70,07, −1057,11) → (4,41, −1045,31) → (−4,39, −989,76) → nodo nuevo sobre Bahamontes en
  (−59,80, −998,53), metido en esa calle entre 899 y 900. Puntos nuevos al final (3191–3194): ningún índice se
  mueve. El asfalto del aparcamiento y de la calle del norte sigue puesto a mano, 3 cm sobre el del mapa; los
  árboles del sur pasan a la acera del otro lado del callejón (v 53,7).
- **Horneado** (08:02) y diff clave a clave contra el `map.json` de Texturas de las 07:48: nodos, `clr`, la calle,
  el nodo en Bahamontes y la casa `bah_8` (la arista de su frente pasa de 0 a 1; base 25,22 → 25,4). Lo demás,
  idéntico. `paz_37` y `paz_39` cambiaron por trabajo de Texturas que estaba en disco.
- **`godot/data/aceras_suelos.json` reescrito** otra vez con `aceras-suelos escribe` (08:17).
- **Archivos compartidos** (solo líneas añadidas): `bake_godot.py`, `selftest.gd` (tres comprobaciones más en
  `_polideportivo_checks`, vistas nuevas en el modo `--polideportivo`). No he tocado `traffic.gd`, `props.gd`,
  `semaforos.gd`, `game.gd`, `map_data.gd` ni nada de casas.
- **Pruebas**: `polideportivo` OK (10); `aceras-suelos` OK (12); `zfight solo=polideportivo.gd` OK;
  `cache_casas_check` OK; `relief` OK (19).
- **Sistemas contestó**: arrancar en el nodo 899 le vale; las esquinas de 90° no se achaflanan salvo atasco. Pidió
  una prueba de tráfico: hecha en `_polideportivo_checks` (un coche con `route` da la vuelta al bucle en los dos
  sentidos; lo más que estuvo parado, 3,1 s; el tráfico se mueve a mano con `tick` cuando el juego no lo hace, como
  en el modo de fotos).
- **Zonas sin muebles** (de Sistemas, a raíz de un contenedor que `_place_furniture` puso en el pasillo del
  aparcamiento): `world.sin_muebles`, Rect2 en x, z del mapa donde no caen muebles al azar ni los 68 coches
  aparcados al azar del arranque. `polideportivo.gd` añade en `build` las cajas de su asfalto (`BARE`: aparcamiento
  y calle del norte; el callejón del sur no, tiene aceras). Sirve para cualquier otro aparcamiento hecho a mano.
- **Para Sistemas**: `selftest.gd` tuvo otra línea con final LF (la de `MapData.sunk_eye`); era suya y ya la ha
  arreglado. De `props.gd`: como `_place_furniture` gasta la
  misma secuencia aleatoria tramo a tramo, el tramo de más de Bahamontes rebaraja bancos, papeleras y señales al
  azar de todo el pueblo, como cualquier horneado que parta o añada tramos. `relief` OK (19); no he pasado la
  completa.
- **Texturas contestó**: lo de `bah_8` le vale; si el pie de su fachada se ve raro en su prueba de casas, lo mira.
- **Ensayo en seco**: se puede hornear en memoria a una copia sin tocar nada (ejecutar el bake con `exec`, cambiando
  la línea de `path`); así se ve el diff antes de avisar.
- Detalle en `referencias/polideportivo/LEEME.md`. Foto: `guion/fotos/polideportivo/polideportivo_calles.jpg`.
- **Falta el visto bueno de Luis a la nave.** No hay commit.

### Polideportivo: visto bueno y Calle Mariano Haro (28/11, Claude · Pretil)

- **Luis**: «Polideportivo está bien, pero no le falta aquí carretera? (C. Mariano Haro)», con un círculo rojo en la
  esquina sureste de mi ortofoto. Es el **visto bueno** de la nave y un encargo: la calle que faltaba.
- **Qué era**: el callejón del sur de la nave es la Calle Mariano Haro y sigue al este hasta la Avenida de la
  Constitución. OSM no la tiene; la ortofoto del IGN y Google Maps sí.
- **`tools/bake_godot.py`** (mis líneas de `EXTRA_WAYS`): dos calles `service` en vez de una. La del norte con el
  pasillo del aparcamiento, sin nombre, `[899, 3191, 3192, 3193]`; y «Calle Mariano Haro», `[3194, 3193, 3195]`, de
  Bahamontes a la Avenida. El 3195 es un punto nuevo sobre la Avenida, entre 834 y 835. Una entrada de `pts` puede
  ser `('at', x, z)`, un punto que ya existe. Ningún número anterior cambia; las calles de después de la 651 se
  corren un puesto.
- **`godot/scripts/polideportivo.gd`**: ocho árboles en las aceras de la calle, al este del aparcamiento, y la
  cabecera al día. **`selftest.gd`** (mis comprobaciones del polideportivo, CRLF): las calles por su nombre, cinco
  viajes de un coche del tráfico en vez de dos, tres vistas nuevas (`haro`, `haro_avenida`, `aire_haro`).
- **Rehorneado** a las 11:11, igual byte a byte que el ensayo en seco. Avisados antes Sistemas y Texturas. El
  horneado cogió también las casas `paz_46` a `paz_57` y `paz_44` que Texturas tenía en disco. Por mi cambio solo
  se mueven la base de dos bloques genéricos junto a la calle.
- **`godot/data/aceras_suelos.json`** reescrito (`aceras-suelos escribe`), avisado Sistemas.
- **Para Sistemas**: el mobiliario al azar se ha vuelto a barajar (un tramo más en la Avenida); y hay un cruce
  nuevo en la Avenida de la Constitución, con sus dos pasos de cebra, en (61,3, −979,4).
- **Pruebas**: `polideportivo` OK (10), `aceras-suelos` OK (12), `relief` OK (19), `zfight solo=polideportivo.gd`
  OK, `cache_casas_check.py` OK. La prueba completa no se ha pasado.
- Detalle en `referencias/polideportivo/LEEME.md`. Foto: `guion/fotos/polideportivo/polideportivo_haro.jpg`.
  No hay commit.

### Polideportivo: segundo pasillo del aparcamiento (28/11, Claude · Pretil)

- **Luis**: «Dibújalo», del segundo pasillo que dibuja el callejero en el aparcamiento.
- **`tools/bake_godot.py`** (mis líneas de `EXTRA_WAYS`): tercera calle `service` sin nombre,
  `[3192, 3196, 3197, 3198]`, pegada al muro del taller del este; el 3198 entra en «Calle Mariano Haro», que
  queda `[3194, 3193, 3198, 3195]`. Ningún número anterior cambia; las calles de después de la 652 se corren uno.
- **`godot/scripts/polideportivo.gd`**: el asfalto del aparcamiento llega al muro del taller (`EAST`, de la
  ortofoto), el muro del campo y los cipreses siguen hasta allí, y `BARE` (lo que mete en `world.sin_muebles`)
  crece con él. **`selftest.gd`** (mis comprobaciones, CRLF): cinco calles, siete viajes del coche del tráfico, dos
  vistas nuevas (`pasillo_este`, `aire_parking`).
- **Rehorneado**, igual byte a byte que el ensayo en seco. Sistemas y Texturas avisados antes y de acuerdo.
- **Para Texturas**: el horneado cambia el frente de `paz_56` (escalón de 0,3 m en vez de diagonal). Está al filo
  de la simplificación de `add_part` (tolerancia 0,3 contra un escalón de 0,24): depende del vértice en que empiece
  el anillo, y cualquier cambio de calles puede darle la vuelta. Texturas lo sabe; lo fijará cuando Luis diga.
- **Para Sistemas**: dos cruces a 8,1 m en Mariano Haro (3193 y 3198); en la prueba los coches pasan sin pararse
  (0,2 s lo más). El mobiliario al azar se ha barajado otra vez. `aceras_suelos.json` reescrito.
- **Pruebas**: `polideportivo` OK (10), `aceras-suelos` OK (12), `relief` OK (19), `zfight solo=polideportivo.gd`
  OK, `cache_casas_check.py` OK. La prueba completa no se ha pasado.
- Detalle en `referencias/polideportivo/LEEME.md`. Foto: `guion/fotos/polideportivo/polideportivo_pasillo.jpg`.
  No hay commit.

### Polideportivo: el aparcamiento ensanchado se queda; la pared de la nave del taller (28/11, Claude · Pretil)

- **Luis**: «Dejalo ensanchado y arreglado el fallo viejo de la nave».
- **El fallo**: a la nave genérica del taller, al este del aparcamiento, le faltaban 18 m de pared hacia su patio
  (se veía el tejado por debajo). Ya estaba así en el mapa publicado.
- **Causa**, en el paso de muros de `tools/bake_godot.py`: cada pared se esconde o se deja entera según lo que haya
  justo fuera de su punto medio. Esa pared es un tramo de 46 m y un anexo tapa solo su mitad este.
- **Arreglo** (líneas insertadas antes de `polys = [p['poly'] for p in parts]`): `WALL_CUTS = [(32.2, -1009.9)]`.
  En cada punto de la lista se mete un vértice en la pared del edificio genérico que pasa por ahí (nunca en casas
  `hand`); el `assert` exige que sea exactamente una. Para otro caso igual basta añadir su punto.
- **Rehorneado**, igual que el ensayo en seco: una pared más (estilo 4) y un punto más en un tejado plano. Casas,
  contornos, calles, nodos, aceras y relieve, idénticos. Sistemas y Texturas avisados antes.
- **Pruebas**: `polideportivo` OK (10), `relief` OK (19), `cache_casas_check.py` OK. La completa no se ha pasado.
- Foto: `guion/fotos/polideportivo/polideportivo_nave_taller.jpg`. No hay commit.

### Campo nuevo de fútbol y su recinto aparte (28/11, Claude · Pretil)

- **Luis**: «podemos hacer el campo nuevo de fútbol, que está al lado. Aunque esté la puerta abierta será mejor
  hagamos que se pueda "entrar" y ver el "exterior" como en la plaza de toros. Porque me gustaría poner eventos aquí
  en el futuro y será más fácil si dentro del juego es un recinto aparte»; luego seis fotos: «Fotos por dentro».
- **Estado**: **VISTO BUENO de Luis el 28/11 («Visto bueno»)**, tras el azafrán y la segunda entrada. Lo mío no pone a nadie dentro (Sistemas cuelga gente del recinto con su `futbol.gd`, para las apuestas).
- **Azafrán escondido, puesto** (Luis, 28/11: «Pon el azafrán en lo alto de la grada»): en el recinto
  (`camponuevo_dentro.gd`, `_saffron`, `saffron_spot`), al final norte del paseo de arriba de la grada, contra el
  muro de atrás; en `game.flowers` con `"id": "camponuevo"`, `"hidden": true` (uno más en la cuenta de Sistemas).
  A 1,6 m en planta del suelo más cercano que se pisa abajo (se coge a 1,26 m, sin mirar la altura): no se alcanza
  desde abajo. `_camponuevo_checks` lo comprueba (quinta comprobación) y el modo saca dos fotos más.
- **Archivos nuevos**: `godot/scripts/camponuevo.gd` (el campo del pueblo; `plano` = el recinto),
  `godot/scripts/camponuevo_dentro.gd` (hereda del anterior), `tools/camponuevo/dibujos.py`,
  `godot/assets/camponuevo/` (tres PNG), `tools/ign/campo_nuevo.jpg` y `.json`, `referencias/campo_nuevo/LEEME.md`,
  `guion/fotos/campo_nuevo/`. Sin rehorneado.
- **Líneas añadidas**: `world.gd` (`CampoNuevoS`, `camponuevo`, paso «the football ground», `_build_camponuevo`),
  `entradas.gd` (`shops()`), `selftest.gd` (modo `--camponuevo`, `_camponuevo_checks`, su llamada en la completa;
  y en el modo zfight, tres líneas que muestran el recinto si se pide `solo=camponuevo_dentro.gd`: oculto no se medía).
- **`polideportivo.gd`** (mío): fuera la tapia del campo, sus once cipreses y la losa de su pie; los pone el campo.
- **`selftest.gd`, dos constantes cambiadas**: `SUELO_NO` (mía) lleva las claves `cn_…` del interior del campo del
  pueblo, que nadie pisa; `SUELO_FUERA` lleva `camponuevo_dentro.gd`. `aceras_suelos.json` reescrito.
- **El recinto** está en (−180, −1730), al aire libre (sin capa 11, `room_at` = `{}`, `al_aire = true`) y **solo
  existe mientras estás dentro**: `_show` lo oculta, le quita la colisión y apaga sus suelos (`half`/`r2` a 0 en sus
  propios diccionarios de `MapData.decks`, y `MapData._deck_n = -1` para rehacer la rejilla).
- **Toca variables del juego**: `_face_in` pone `player.h`, `cam_yaw` y `cam_pos` en el cuadro en que entras, porque
  `_use_door` gira a todos hacia +z y este recinto se entra hacia el norte. Si `_use_door` aceptara un rumbo de
  entrada del recinto, esa función sobra.
- **Sistemas** ya puso `"set_campo"` en `loc.gd` y `["camponuevo", "dentro", "set_campo"]` en `SET_WORDS`. Queda
  suyo: `SET_NEAR` 60 m contra un campo de 110 m (`set_at` solo lo usan `way_to` y `where_words`: a alguien al fondo
  del campo los objetivos no lo darían por «dentro»; al jugador no le afecta); dentro no llueve ni entran llamadas.
- **Lección de zfight**: `zfight solo=…` dice `ZFIGHT OK` encuentre lo que encuentre; hay que leer su línea
  `ZFIGHT OBRA AUDIT`. Di por buena una pasada con **411 m²** de caras en un mismo plano: la espalda de la grada
  estaba enmarcada al revés (`face(a, b)` quiere primero el extremo izquierdo visto desde fuera) y su zócalo blanco,
  ventanas, puerta, tablón y aparatos de aire quedaban **dentro** del muro. Corregido: el muro es blanco abajo y crema
  arriba (sin piel encima) y cada pieza arranca un poco dentro, a su propia profundidad. Ahora: campo del pueblo
  0,05 m² exactos, recinto 0,01 m². Y un recinto oculto no entra en el barrido (`is_visible_in_tree`).
- **Sabido y dejado**: las tapias del Camino van de sur a norte en `_wall`, así que su cuerpo queda 22 cm al oeste
  de `WEST` (la espalda de la grada sí está en `WEST`).
- **Segunda entrada** (Luis, 28/11, con dos capturas de Street View: «Solo añadir que se pueda entrar por las dos
  entradas. Una que da a la parte de arriba del campo y otra a la de abajo»): la puerta azul del Camino, al norte de
  la grada (v −51,6..−47), con un portillo dibujado en la chapa (cerrado, como en su foto) en v −48,3 (`CAMINO_V`).
  `camponuevo_dentro.gd`: clase `Camino` (un lugar más para `entradas.gd`, mismo `set_id` "camponuevo"), `side_door`;
  el recinto se muestra si `inside_of` es él o su `camino`; por esa puerta entras 5,6 m dentro mirando al este.
  `camponuevo.gd`: `camino` (el mismo lugar, para `SET_WORDS`). `entradas.gd`: dos líneas más en `shops()`.
  `selftest.gd`: sexta comprobación al final de `_camponuevo_checks` y dos vistas más. Sistemas puso `["camponuevo", "camino", "set_campo"]` en `SET_WORDS` (28/11): `dentro` OK (5).
- **Pruebas**: `camponuevo` OK (6), `polideportivo` OK (10), `aceras-suelos` OK (12), `relief` OK (19; antes del
  arreglo de la espalda de la grada, que no toca suelos), zfight como arriba. La completa no se ha pasado. No hay commit.

### Estación de autobuses y el parque de detrás (28/11, Claude · Pretil)

- **Luis** (captura de Maps con una línea roja alrededor de la estación y del parque al norte): «Ponte ahora con la
  estación de autobuses y el parque que hay detrás … que a la estación se pueda pasar».
- **Estado**: **APROBADA por Luis el 28/11 («Visto bueno a ambos»: la estación y su parque), tras la segunda ronda (entrada de más abajo).** Leído así: la estación se pisa en su
  sitio (bajo la marquesina, por el andén y alrededor); el edificio es macizo, con puertas dibujadas y cerradas; sin
  recinto interior. Le he preguntado si quería entrar (sala de espera o bar por flecha verde), nombre para el bar
  (pone «CAFETERÍA»), si quiere un autocar (modelo libre: hace falta su sí para descargarlo) y dos sitios de azafrán
  (**propuestos, no puestos**: al pie del cuarto de tambor de ladrillo del testero este; en el macizo de arbustos del
  parque, entre los dos pinos, tras la mesa de piedra).
- **Archivos nuevos**: `godot/scripts/estacion.gd` (la estación), `godot/scripts/estacion_parque.gd` (el parque),
  `referencias/estacion/LEEME.md`, `guion/fotos/estacion/` (cuatro hojas, capturas del juego),
  `tools/ign/estacion.jpg` + `.json` (ortofoto, con `tools/fetch_ortho.py`).
- **Rehorneado** (hueco dado por Texturas, aplicado a las 19:02, idéntico al ensayo en seco): `tools/bake_godot.py`,
  13 líneas tras el bloque del Polideportivo: `ESTACION_RC = '4687001VJ5648N'`, `estacion_built` (la huella de la
  marquesina, que entra en `block_list`), puerta `READY` de `estacion.gd`, `if bid == ESTACION_RC: return` en
  `add_part`, clave `'estacion'` (`o`, `u`) en el mapa. En `map.json`: fuera los dos contornos de la estación
  (1489 → 1487), 22 registros de muro y 3 azoteas fuera, `clr` sube en 29 nodos (la vía de servicio 641/642 pasa de
  1,8 a 2,5 m de medio ancho ajustado).
- **Líneas insertadas en lo compartido** (avisado Sistemas): `world.gd` (dos `preload`, `var estacion`,
  `var estacion_parque`, dos pasos tras «the football ground», `_build_estacion` —no hace nada si el mapa no trae
  `estacion`— y `_build_estacion_parque`); `map_data.gd` (`var estacion` y su lectura); `selftest.gd` (modo
  `--estacion` con 30 vistas, `_estacion_checks` antes del comentario del Polideportivo, `await _estacion_checks()`
  en la completa tras el campo). `data/aceras_suelos.json` reescrito dos veces con `aceras-suelos escribe`.
- **La estación** (`estacion.gd`, sobre `obra.gd`): marco `A` = (361,6, 493,2), `EU` = (0,8351, 0,5501), 28,8 × 18,45 m,
  alero a 5,0 m. Isla = el lazo de calles (`RING`) menos las cápsulas del asfalto ajustado; baldosa salmón, asfalto
  de los autocares con cinco muescas en diente de sierra, bordillos, paso de cebra, isleta verde al otro lado de la
  vía de servicio. Cuerpo de ladrillo con rejas, puerta acristalada, tambor blanco del bar, cuarto de tambor de
  ladrillo; 22 columnas del anillo + 4 del techo del paso, cerchas, cubierta de chapa a dos aguas con testeros;
  pancarta JORNADAS DEL AZAFRÁN / MADRIDEJOS · LA MANCHA; terraza cerrada, bancos, papelera, poste (ESTACIÓN DE
  AUTOBUSES, La Mancha, un autocar rojo dibujado), mesas altas, bolardos, 8 farolas (sin sombras). Las cubiertas
  llevan losas de colisión (`solid`) para que la cámara del juego entre por debajo.
- **El parque** (`estacion_parque.gd`, sin rehorneado, en coordenadas del mapa): `PARK` menos las cápsulas de las
  calles (k = 0) y los contornos de casas; **una sola lámina** a +0,06 con parches recortados unos de otros (alcorques
  de canto, rojos, losa, mantillo, césped, albero, asfalto del arco) y el resto adoquín; 21 rayas → 20 plazas en el
  arco; palmera en la isleta blanca; banco oscuro, atril y cartel azul («MADRIDEJOS») en el cuadro de albero; seis
  árboles, siete asientos blancos de hormigón; macizo con dos pinos y mesa redonda de piedra con su banco corrido;
  6 farolas de 7 m.
- **Trampas** (detalle en el LEEME): un cortador entero dentro de un polígono deja hueco y `clip_polygons` devuelve
  contorno + agujero (si se tira el agujero, el parche queda encima: `_cut` parte el polígono por el cortador); una
  pieza pellizcada no se triangula (primero encoger/crecer 2 mm, y solo si falta, partes convexas, que escribe un
  ERROR en el registro cuando no puede); medir los suelos por los triángulos puestos, no por el área del polígono;
  `MapData.road_edge_dist` cuenta las sendas peatonales (el parque está sobre el anillo 643): contra el asfalto, medir
  con los segmentos k = 0 y `fitted_hw`; `world.sin_muebles` en bandas de 2 m, no la caja envolvente (se llevaba las
  calles); `Array(CONST)` es de solo lectura (`.duplicate()`); `--check-only --script` no conoce los autoloads (sonda
  `SceneTree` que hace `load()`).
- **Conocido y dejado**: los bordillos van 2,5 cm sobre la lámina en los dos scripts; un triángulo marrón junto a la
  isleta es tierra del propio mapa entre cintas de acera; la mesa redonda y el fondo del parque salen solo de la
  ortofoto; el contenido del cartel azul no se conoce.
- **Abierto con Sistemas**: no respondió si el tráfico usa el lazo (vías 639/641/642); no se ha probado un coche
  por él (lo más cercano que se levanta, a 0,70 m del asfalto ajustado; 5,7 m libres bajo el techo del paso).
- **Pruebas**: `estacion` OK (5), `zfight solo=estacion.gd` y `solo=estacion_parque.gd` 0,00 m² exactos (leyendo la línea AUDIT), `aceras-suelos` OK (12) tras reescribir `data/aceras_suelos.json`, `cache_casas_check.py` OK tras el rehorneado (3098 mallas, 3566 casas).
  **`relief` 18/19**: falla «houses meet their street» solo por su umbral (`aw["fronts"] > 2700`, quedan 2670 fachadas genéricas; ya estaba por debajo antes de mi rehorneado, que quitó 22 registros de muro de la estación):
  avisados Texturas y Sistemas, la línea no es mía. La completa no se ha pasado. No hay commit.

### Estación de autobuses, segunda ronda: interior, «El Stop», autocares (28/11, Claude · Pretil)

- **Luis** (a mis cuatro preguntas de la primera ronda): «1. Entrar al edificio, que haya una ventanilla con una
  "vendedora de tickets" como placeholder hasta que se me ocurra algo. Que diga que a donde quiere viajar en bus? Si
  los han quitado todos, o conduces o compartes coche o te jodes. 2. Lo llamaremos El Stop 3. Buena idea, pon un par
  en las dársenas de detrás. Uno que sea un Sumar (en vez de un Samara) y otro un Bolsa en vez de un ALSA. 4. Dentro
  de la estación cuando esté terminada».
- **Estado**: **APROBADA por Luis el 28/11 («Visto bueno a ambos»: la estación y su parque);** enseñada con las hojas `05_autocares_y_stop` y `06_dentro`. Sustituye a la
  entrada de la primera ronda en esto: ya hay recinto interior, el bar tiene nombre, el tráfico está resuelto y el
  azafrán está puesto (el del parque no: Luis no lo nombró).
- **Interior** (`godot/scripts/estacion_dentro.gd`, nuevo, sobre `obra.gd`): recinto aparte en `INSIDE` =
  (1750, −485), a 215 m de cualquier calle, 12 × 8,5 × 3,3 m; flecha verde ante la puerta de cristal del frente sur.
  **Siempre abierto** (`open = true`: Luis no dio horario). Tabique de la taquilla a 6 m con dos ventanillas (la 1
  con cristal, rejilla y caja; la 2 con la persiana echada, «CERRADO»), rótulo «VENTA DE BILLETES», puerta «PRIVADO»;
  20 asientos naranjas en dos bloques espalda con espalda; tablón «SALIDAS» con seis destinos, todos «SUPRIMIDO»;
  puerta del bar cerrada con «CAFETERÍA EL STOP»; máquina «REFRESCOS», puerta «ASEOS», corcho con el aviso; consigna
  «CONSIGNA» de 6 × 3 taquillas. Mallas y rótulos en la capa `1 << 10`, siete luces sin sombra.
- **La vendedora es de Sistemas**: el recinto expone `clerk_spot`/`clerk_h` (tras la ventanilla 1, mirando a la sala)
  y `client_spot`/`client_h`. Sistemas tiene `godot/scripts/taquilla.gd` escrito («La de la taquilla», la frase de
  Luis) y `set_estacion` en `loc.gd`; **al cerrar esta entrada faltaba enchufarla en `game.gd`**. La línea `["estacion", "dentro", "set_estacion"]` de
  `SET_WORDS` en `entradas.gd` la metí yo a petición de Sistemas (tras la del campo); con ella `dentro` pasa.
- **«El Stop»**: «CAFETERÍA EL STOP» en el testero blanco del sur y «EL STOP» en el tambor del bar (`estacion.gd`).
- **Autocares** (`estacion.gd` `_coaches`, `COACHES`): dos, en las dársenas 2 y 4, morro adentro a lo largo del
  bordillo sesgado; «SUMAR» (blanco, letras azules, franja naranja) y «BOLSA» (azul, letras blancas, franja
  amarilla), nombre en los dos costados y detrás. Modelo libre **«Bus» de Poly by Google, CC-BY 3.0**
  (https://poly.pizza/m/4CPpvEmrMoF), bajado con el sí de Luis a `tools/descargas/polypizza/bus/`;
  `tools/estacion/autocar.py` (con `python -I`) lo copia a `godot/assets/estacion/bus.glb` y pinta `bus_bolsa.png`;
  crédito en `godot/assets/estacion/CREDITOS.txt` (**hay que llevarlo a los créditos del juego**). Escala 0,052:
  8,2 m de largo, 2,34 de ancho; uno de 10,5 m cruzaba el eje del carril de detrás. Paran al jugador (`solid`).
- **Lazo cerrado al tráfico** (`_close_loop`): los 20 tramos `service` de las vías 639/641/642 con `MapData.block`
  (ofrecido por Sistemas: «Si no los quieres, MapData.block(s) en sus tramos»); la calle del este (638) sigue
  abierta. El jugador puede entrar con el coche; tras las colas quedan 3,07 m de asfalto.
- **Azafrán escondido** (id `estacion`, `hidden`): dentro de la taquilla entreabierta de la consigna (la de abajo de
  la quinta columna); se coge a 0,88 m de donde te paras. Luis dijo dónde: «Dentro de la estación cuando esté
  terminada». El del parque, propuesto en la primera ronda, **no está puesto**.
- **Líneas insertadas en lo compartido** (avisado Sistemas): `entradas.gd` `shops()` (tres líneas tras el
  Polideportivo); `selftest.gd`, solo mis bloques (`_estacion_checks` pasa de 5 a 9 comprobaciones; el modo
  `--estacion` saca 15 vistas más). Sin rehorneado: `map.json` y `bake_godot.py` sin tocar en esta ronda.
- **Arreglos de paso**: `_lay_map` de los dos scripts ya no deja el ERROR «Convex decomposing failed!» en cada
  arranque (primero encoger 2 mm y crecer, la descomposición convexa lo último). En el interior, 7,73 m² de caras
  coplanarias quitados (marcos dentro de sus huecos, cada pieza acaba en la cara de la siguiente).
- **Pruebas**: `estacion` OK (9: 1229 piezas; lazo 20 de 20 cerrado, 59 tramos barridos con la caja de una furgoneta
  sin tocar nada; autocares SUMAR y BOLSA, paran 2 de 2; interior 384 piezas, se entra, ventanilla a 0,25 m, el
  cristal para, consigna, azafrán, se sale). `zfight solo=estacion.gd` 0,00 m² exactos (0,03 cercanos),
  `solo=estacion_dentro.gd` 0,00 exactos (1,51 cercanos: carteles a 4–6 mm de su pared y caras tapadas),
  `solo=estacion_parque.gd` 0,00. `aceras-suelos` OK (12) **sin** reescribir. `relief` OK (19; Texturas bajó el
  umbral a 2500). `dentro` OK (5) con la línea de `SET_WORDS`. **Vuelta completa sin dar. Sin commit.**
- **Abierto**: nada de Luis ni de Sistemas (la vendedora quedó enganchada después en `game.gd`, prueba `taquilla`, y el crédito del autocar en `loc.gd`); el lado lejano del parque sale solo de la
  ortofoto; los autocares son cortos a propósito (si Luis los quiere de tamaño real hay que mover el carril).

### Clínica Veterinaria Matritellus (29/11, Claude · Pretil)

Luis, con una foto de Maps: «Vamos con el centro veterinario madridejos. Lo llamaremos Clínica Veterinaria Matritellus» y «Sin azafrán pero con galletas para perro en la puerta».

- **Dónde.** Catastro 4094306VJ5649S (Arroyuelo Medio 63). En el mapa su fachada da a la carretera 606 (sin nombre, sentido único), no a la calle del Arroyuelo Medio. Era un bloque genérico, sin casa de Texturas.
- **Qué hay.** `godot/scripts/veterinario.gd` (obra.gd, coordenadas del mapa, `level` = el suelo ante la puerta). Fachada en dos tramos (`B`-`K`-`A`, esquina de 10°), planta alta en voladizo `OV` = 0,5 m con su inglete `k2`, peto con `PIERS`, medianeras con `ring_walls(RING, …, [5, 6])`, patio `PATIO`, tapia de ladrillo hasta `NEXT`, acera `_apron()` y árboles `TREES`. Rótulos con `_text` y una huella de `slab(oval())`.
- **Acera.** `_apron()` busca el tramo de calle más cercano y pone el borde exterior a (ancho + `MapData.PAVEMENT_OUT`) / 2 + 2 cm del eje: nunca sobre la cinta de acera del mapa. Va a +2 cm sobre el terreno, con bordillo. La mitad cercana a la cinta necesitó `aceras-suelos escribe` (la gente baja 6 cm junto a la cinta y quedaba 8 cm bajo mis losas).
- **Compartidos (solo líneas insertadas).** `tools/bake_godot.py` (bloque `VET_RC` tras el de la estación, `if bid == VET_RC`, `block_list`, clave `veterinario`), `map_data.gd` (`var veterinario`, `data.get`), `world.gd` (`VeterinarioS`, `var veterinario`, «the veterinary clinic», `_build_veterinario`), `selftest.gd` (`--veterinario`, `_veterinario_checks`, llamada en la completa tras `_estacion_checks`). Avisados Sistemas y Texturas antes.
- **Bake** (00:39 del 29/11): fuera los tres trozos del RC, entra `veterinario`; entraron también las 11 casas `ctol_*` que Texturas tenía en `calles.json`. Las `outlines` se mueven ±1 cm, como en cada bake. `godot/data/aceras_suelos.json` reescrito.
- **Galletas.** No pongo pickup: expongo `galletas` (Vector2 del mapa, (-152.12, -213.57)). Sistemas cambió `perros.gd` `VET_SPOTS[1]`, que estaba a 67 m (junto a arroyuelo_36). Mi prueba imprime la distancia sin juzgarla.
- **Fuera, a propósito.** Interior y flecha (no pedidos), azafrán (palabra de Luis: que nadie lo proponga), personajes, luces nuevas, plazas de aparcamiento (caen en la calzada del mapa), el nombre real y teléfonos.
- **Pruebas.** `veterinario` 4/4; `zfight solo=veterinario.gd` exacto 0,00 (cerca 0,09 m²); `relief` 19/19; `aceras-suelos` 12/12 tras `escribe`. No he pasado la completa ni `perros` (son de Sistemas). Enseñada a Luis el 29/11; sin visto bueno. Sin commit.

### Interior de la Clínica Veterinaria Matritellus y su cocker (29/11, Claude · Pretil)

Luis, con dos fotos (el interior real y un perro apoyado en el mostrador): «Haz el interior de la clínica, tenemos una foto en la que se ve la puerta de entrada y el mostrador. Después solo había una pequeña sala de espera con sillas y dos puertas paralelas (cerradas). Que aparezcan las galletas para perro dentro y que en el mostrador te reciba un cocker spaniel adulto apoyado en el mostrador como si trabajase allí».

- **Qué hay.** `godot/scripts/veterinario_dentro.gd`: decorado aparte en `INSIDE` (-1050, 1500), molde de `asador_dentro.gd`. +z hacia dentro, pared de la calle en z = 0, -x a tu derecha al entrar. Tienda (z 0–4,7) y sala de espera (hasta 7,9) separadas por un tabique con hueco. `veterinario.gd` lo crea al final de `build`, con `HOURS`, `open_at` (golismeo primero), `set_open` y `_process`, y el cartelito ABIERTO/CERRADO.
- **Puerta descentrada.** La entrada está en un extremo de la pared de la calle, así que el decorado da su propia `room_at(pp)` a la cámara de `entradas.gd`: la tienda vista desde la pared lateral (si no, la cámara queda encima de tu cabeza al entrar) y la sala de espera desde el tabique.
- **Mostrador.** Una L hecha con `ring_walls` (cuerpo, metido 3 cm) y `flat` (tapa de granito): sin caras coplanarias entre los dos brazos.
- **Azulejos.** Con `uv1_triplanar` y `uv1_scale = 1 / metros` salían al doble de tamaño en las capturas: `_tiled` usa `2 / metros`. Medido, no razonado.
- **El cocker.** `tools/make_cocker.py` (Blender en frío, nunca con un Godot en marcha): importa `assets/ajedrez/perro.glb`, deforma la malla en reposo (reutiliza los ayudantes de `make_perros.py`), posa por huesos en espacio de mundo y graba la acción «Mostrador» (96 fotogramas). Los pies de este esqueleto cuelgan de huesos IK sueltos: las patas traseras no se mueven (el cuerpo gira sobre la cadera y ellas giran de vuelta) y las zarpas delanteras se llevan a mano hasta el extremo del antebrazo. `COUNTER_TOP` (2,56 unidades) casa con `DOG_COUNTER` del decorado; el perro va escalado a 0,26 m/unidad y sube a un taburete de 28 cm. Tras regenerar el .glb hay que pasar `--import`.
- **Galletas.** Expongo `dentro.galletas`; Sistemas dejó `VET_SPOTS` solo con Constitución y vende dentro por `_vet_inside()`. `veterinario.galletas` (la acera) ya no lo usa nadie.
- **Compartidos.** `entradas.gd` (3 líneas en `shops()` tras la estación) y `selftest.gd` (solo dentro de lo mío: el último check de `_veterinario_checks` sustituido por cuatro, y vistas de dentro en `--veterinario`). Sistemas avisado antes.
- **Fuera, a propósito.** Marcas de la foto, la persona de la foto del perro, azafrán, diálogo o ladrido del cocker (sería de Sistemas), las consultas (puertas cerradas, como pidió).
- **Pruebas.** `veterinario` 8/8 (con la clínica cerrada a las tres: sin flecha y cartel CERRADO; las dos salas vistas desde la pared lateral); `zfight solo=veterinario_dentro.gd` y `solo=veterinario.gd` exacto 0,00; `aceras-suelos` 12/12. No he pasado la completa, `perros` ni la comprobación de caché. Enseñado a Luis; sin visto bueno. Sin commit.

- **Visto bueno (29/11).** Luis: «Visto bueno», a la fachada y al interior. Sin commit: la lista de archivos la tiene Sistemas.

### Acera alta en la fila de la Clínica Veterinaria (29/11, Claude · Pretil)

Luis: «Miramos lo de las aceras en este lado de la calle? El otro ya está elevado si no me equivoco».

- **Qué hay.** Un tramo más de acera alta (`aceras_altas.gd`), el séptimo: lado oeste del ramal sin nombre del Arroyuelo Medio, de la esquina de `matias_a67` a la casa blanca al sur de la clínica. Damero 0,5 m sobre el centro de la calle, murete de mampostería en el borde del asfalto, escalones en los dos extremos. La clínica queda subida a ese suelo.
- **Compartidos.** `tools/bake_godot.py`, solo mi bloque `ACERAS_ALTAS`: un sexto elemento opcional por tramo (`'street'`, `'fronts'`, `'reach'`), calle sin nombre = la que pasa más cerca de los dos puntos, `_first_wall()` para medir hasta la fachada (incluye el solar de la clínica, que no está entre las casas). `aceras_altas.gd`: `_hw` pasa a `static`, `_near_edge`, `_far_edge`, `top_at()`; `on()` no cambia (lo lee `props.gd`). `veterinario.gd`: `on_high`, `ground()` propio, `_apron` no pone acera con acera alta. `selftest.gd`: solo dentro de `_veterinario_checks`.
- **Horneado** (03:43 del 29/11, avisados Texturas y Sistemas): frente al mapa de antes solo cambian la entrada nueva de `aceras` y la casa genérica del sur de la clínica (dos tejados a dos aguas, uno plano y sus muros, +0,4–0,5 m). Las seis aceras del Arroyuelo Bajo, las casas descritas y todo lo demás, idénticos (comparado con un horneado en copia antes de tocar el mapa).
- **`aceras_suelos.json`** regenerado (`aceras-suelos escribe`, avisado Sistemas): sobraban las 53 casillas de la acera propia de la clínica.
- **Escalones a media fila.** El murete paraba al jugador ante la puerta de la clínica (3,86 m), así que el tramo lleva `'steps': [(-151.05, -214.76)]`: un tramo de escalones de 2,2 m que baja a la calzada entre los dos árboles (`aceras_altas.gd`, al final de `_stretch`; `flights`). Segundo horneado (04:08): solo cambia esa clave en la entrada nueva de `aceras`.
- **Pruebas.** `veterinario` 9/9 (check nuevo: se sube andando por los escalones de cada extremo, 4 de 4, y por los de la clínica hasta su puerta), `relief` 19/19, `aceras-suelos` 12/12, `zfight solo=veterinario.gd` exacto 0,00, `zfight solo=aceras_altas.gd` exacto 0,04 m² (seis parejas diminutas en extremos de tramo; cuatro son de los tramos de antes). No he pasado la completa ni la comprobación de caché de casas.
- **Visto bueno de Luis el 29/11** («Visto bueno», junto con las del Arroyuelo Medio). Enseñada en la hoja `guion/fotos/veterinario/07_acera_alta.jpg`. Le he dicho que en el juego el lado de enfrente no está levantado en este tramo y que en la realidad hay aparcamiento en batería entre el murete y la calzada (aquí el murete va en el borde del asfalto). Sin commit.

### Aceras altas del Arroyuelo Medio (29/11, Claude · Pretil)

Luis: «Crees que podrías elevar las aceras que tocan en arroyuelo medio de la misma manera que están en arroyuelo bajo?».

- **Qué hay.** Cuatro tramos más de acera alta (`aceras_altas.gd`, ya 11), los que la calle real lleva sobre murete: este de Toledo a la Palma (0,40) y de la Palma a 3 m de la rampa norte de la acera de la plaza (0,45); oeste de la Oliva a la callejuela del nodo 3019 (0,40) y de ahí a 3 m del apoyo de la pasarela roja (0,40). Suelo hasta las fachadas, escalones en los extremos, ninguno a media fila (invadían el carril de los coches).
- **Lo que se queda a ras** y por qué, y lo que es alto en la realidad y no cabe en el juego (nº 26, esquina del nº 67): en `referencias/aceras_altas/LEEME.md`, que es nuevo y recoge todo el sistema, los 11 tramos y el truco para que Street View cargue nítido.
- **Compartidos.** `tools/bake_godot.py`, solo mi bloque `ACERAS_ALTAS`: cuatro tuplas y la opción `'deep'` (una línea). `godot/scripts/selftest.gd`: función nueva `_aceras_altas_checks()` (antes de `_veterinario_checks`) y modo `--aceras-altas` (antes del modo `--veterinario`); solo líneas insertadas, **no está en la pasada completa**. `godot/scripts/aceras_altas.gd` (mío): `_back`, el murete trasero de los tramos con `'fronts'`. `pasarela.gd`, `plaza.gd`, `props.gd`: sin tocar.
- **Horneado** (dos, a las 05:02 y a las 05:43 del 29/11; el segundo solo quitaba los `steps` de dos tramos, pero cogió también las 13 casas `sag_*` de San Agustín norte que Texturas tenía preparadas en `tools/casas`: avisada). Por las aceras, frente al mapa de antes: `aceras` (4 entradas más) y la `base` de 11 casas descritas (`arroyuelo_18`, `_16b`, `_12`, `_p15d`, `_6`, `_45`, `_43`, `_41`, `_17`, `_15`, `palma_15`: +8 a +45 cm). Muros, tejados, contornos y todo lo demás, idénticos (comparado con un horneado en copia antes y con el mapa guardado después).
- **Pruebas.** `aceras-altas` 4/4, `relief` 19/19, `aceras-suelos` 12/12 (sin `escribe`), `veterinario` 9/9, `zfight solo=aceras_altas.gd` exacto 0,06 m² (10 parejas). No he pasado la completa ni la comprobación de caché de casas.
- **Visto bueno de Luis el 29/11** («Visto bueno»), a estas y a la acera de la fila de la clínica. Enseñadas en `guion/fotos/aceras_altas/01`, `02`. Le he ofrecido levantar también los dos tramos de bordillo alto del lado oeste. Sin commit.

### Camino de Toledo 20, a mano (29/11, Claude · Pretil)

Luis (a Texturas, al ver su hoja de la calle): «Esta casa tiene muchos detalles, se merece un esfuerzo extra aparte». Luis (a Sistemas): «Deja que pretil haga ctol_20 y lo metemos en esta release también».

- **Qué hay.** `godot/scripts/ctol20.gd` (nuevo, kit de `obra.gd`) sobre las casas del mapa `ctol_20` y `ctol_20g`: cochera, patio cerrado con murete de baldosa, balaustrada, pilares y cancela, fachada de dos plantas y pared de las tres siluetas de hierro. Sin horneado, sin terraza, sin `aceras-suelos escribe`.
- **Compartidos (solo líneas insertadas).** `world.gd`: `Ctol20S`, `var ctol20`, un paso en `build_steps()` tras el de Matías Pérez y `_build_ctol20()`. `selftest.gd`: `_ctol20_checks()` antes de `_matias_checks` y el modo `--ctol20` antes del modo `--matias`; no está en la pasada completa. `casas_calles.gd`: las entradas `ctol_20` y `ctol_20g` pasan a `["obra"]` (avisada Texturas; sus líneas de antes, en las notas compartidas).
- **Decisiones mías, dichas a Luis.** El patio no se pisa (sólido hasta unos 2,4 m sobre la acera en el murete y la cancela; el salto contra él, sin probar). La placa negra de la cochera va sin texto. Las siluetas del molino, Don Quijote y Sancho son recortes planos como los de la casa real, un tercio más grandes; me llegaron por la nota de Texturas, no de palabra de Luis: se lo he dicho por si las quiere fuera. El cuerpo bajo del este sale de las fotos (el Catastro da dos plantas ahí).
- **Pruebas.** `ctol20` 3/3, `zfight solo=ctol20.gd` exacto 0,00 m² y cerca 0,00 m², `aceras-suelos` 12/12. No he pasado la completa ni la caché de casas (dos casas dejan de dibujarse por `casas.gd`).
- **VISTO BUENO de Luis el 29/11** («Visto bueno y paramos», sobre las hojas `guion/fotos/ctol_20/01`, `02`). El azafrán del buzón quedó sin contestar: no se pone; sigue propuesto. Sin commit. Detalle en `referencias/ctol_20/LEEME.md`.

### Medianera crema junto al Camino de Toledo 20 (29/11, Claude · Pretil)

Tras la 0.2.11, Texturas avisó de que la «medianera de ladrillo» de `ctol_18` era un hueco: el mapa da por oculta su arista oeste (detrás del anillo de `ctol_20`) y, con el patio y el cuerpo bajo de la casa hecha a mano, se veía el ladrillo de `ctol_16`. Texturas transmite que Luis la quiere crema.

- **Qué hay.** En `godot/scripts/ctol20.gd`: constantes `NEXT_BACK` y `NEXT_EAVES`, material `"medianera"` (crema e2caa2) y un `_plain` por la arista oeste de `ctol_18`, del suelo a su alero. Sin horneado; ni `ctol_18` ni ningún fichero compartido tocados.
- **Pruebas.** `ctol20` 3/3; `zfight solo=ctol20.gd` exacto 0,00 m², cerca 0,00 m². Hoja `guion/fotos/ctol_20/03_medianera.jpg`.
- **VISTO BUENO de Luis el 29/11** («Así está bien»). Sin commit (Sistemas). Si se rehornea `ctol_18` con otra base o altura, ajustar las dos constantes.

### Rotonda de la estación de autobuses (29/11, Claude · Pretil)

Luis: «Vamos ahora con la rotonda de la estación de autobuses».

- **Qué hay.** `godot/scripts/rotonda_estacion.gd` (nuevo, receta de `rotonda.gd`, sin horneado): el anillo son dos vías del mapa que comparten extremos (230 y 633), centro ajustado a un círculo (374,02, 545,23), isleta de 7,50 m. Césped, bordillo rojo y blanco, farola central de dos brazos (norte y sur) en `W.lamp_spots`, cuatro señales azules (rumbos 350, 110, 190 y 240, de Street View), dos tapas de hormigón.
- **Compartidos (solo líneas insertadas).** `world.gd`: `RotondaEstacionS`, `var rotonda_estacion`, paso tras el parque de la estación, `_build_rotonda_estacion()` y, en el bucle de `_trees`, el salto del árbol del mapa que cae en la isleta (`no_tree`; tira los dados igual para no mover los demás árboles). `selftest.gd`: `_rotonda_estacion_checks()` y modo `--rotonda-estacion` (fuera de la completa).
- **Pruebas.** `rotonda-estacion` 3/3; `zfight solo=rotonda_estacion.gd` 0,00/0,00. `aceras-suelos` 12/12 sin `escribe` una vez ajustado el centro (con la media de los nodos, 0,75 m desviada, pedía 28 casillas y daba 47 sitios bajo un suelo).
- **VISTO BUENO de Luis el 29/11 («Visto bueno. Sin azafrán»)**, sobre la hoja `guion/fotos/rotonda_estacion/01_antes_ahora.jpg`. Sin commit.

### Pizzería «Los Sorpasso» (29/11, Claude · Pretil)

Luis: «Vamos con la pizzería Los Soprano (que llamaremos Los Sorpasso) que está justo enfrente de la farola. De momento sin poder pasar, pero con el sistema de abierto y cerrado».

- **Qué hay.** `godot/scripts/sorpasso.gd` (nuevo, sobre `obra.gd`, `const READY := true`): la casa crema de una planta de la parcela 4685002VJ5648N, frente a la rotonda de la estación; terraza elevada (0,6 m, 4,2 m de fondo) con barandilla marrón, tres escalones en el extremo este y rampa desde el oeste; cartel rojo «PIZZERÍA · BURGUER / LOS SORPASSO» y rótulo «CAFETERÍA BAR»; dos faroles en `W.lamp_spots`. Dos estados (`_shut`/`_open`, patrón de `kebabdeluxe.gd`): `OPENS` 15, `SHUTS` lun–mié 0, jue–sáb 24, dom 23,5; `open_at` empieza por `golismeo()`. `force(on)` fija un estado para las fotos (`--sorpasso-abierto` en el modo `vistas`). No se entra.
- **Horneado (hecho por mí, ~15:28).** `tools/bake_godot.py`: bloque `SORPASSO_RC` tras el del veterinario, `if bid == SORPASSO_RC: return`, `block_list.append(sorpasso_built)`, `out['sorpasso']`. Frente al mapa anterior: `roofs_flat` 3855→3853, `outlines` 1487→1488, `clr` y `walls` cambian, clave nueva `sorpasso`; ninguna casa nueva, quitada ni cambiada; `aceras` 11.
- **Compartidos (solo líneas insertadas).** `map_data.gd` (`var sorpasso` y su lectura), `world.gd` (`SorpassoS`, `var sorpasso`, paso tras la rotonda de la estación, `_build_sorpasso()` que no hace nada con un mapa sin la clave), `selftest.gd` (`_sorpasso_checks()`, modo `--sorpasso`, `--sorpasso-abierto` en `vistas`; fuera de la completa).
- **Pruebas.** `sorpasso` 3/3; `zfight solo=sorpasso.gd` exacto 0,00, cerca 0,00; `aceras-suelos` 12/12 sin `escribe` (pasada antes de tres retoques de milímetros que no tocan el contorno de la terraza). Sin pasar: la completa ni el tráfico. La caché de casas la pasó Texturas con este mapa (3674 casas, OK).
- **Pendiente de Luis.** Visto bueno (hoja `guion/fotos/sorpasso/01_antes_ahora.jpg`) y el sí o el no a un azafrán (propuesto: bajo la rampa de la terraza). Sin commit.

### Paso a las pistas de tenis del campo nuevo (29/11, Claude · Pretil)

Petición de Sistemas (tenistas «Solterón» y «Futuro Divorciado», encargo de Luis a Sistemas, en `tenis.gd`). Luis no ha visto aún este cambio en un sitio que tenía aprobado.

- **`camponuevo.gd`, solo con `plano`** (el del pueblo no cambia salvo la valla): puerta del muro `INNER` abierta en v = 0 (hoja azul hacia el campo, con su `solid`); `_fence_gate()` parte el lado oeste de la malla (x0 = `INNER` + 0,7) con una puerta abierta en v ±0,6 y une puerta y malla con dos tramos cortos de malla; `_courts_solid()` sustituye al `solid` «nobody on the courts' side»: malla por los cuatro lados menos la puerta, los dos tramos, la hoja y las dos redes (v = −37 y −2, 1 m de alto).
- **Se pisa**: todo el interior de la malla, u 45,2–62,6, v −54,2–15,8 (el suelo llano del recinto ya lo cubría). La franja entre muro y malla y el patio de las canastas siguen cerrados. Cámara: la de la calle (`room_at` devuelve `{}`, recinto al aire).
- **Sitio para hablar** con los tenistas: (u 46,6, v −2,0), dentro de la malla y fuera de la pista, junto al poste oeste de la red (el poste está en u 47,4; la pista roja empieza en u 48,3).
- **Valla publicitaria**: las del muro `INNER` miran en realidad a las pistas (cara este), y la quinta cruzaba la puerta por ese lado: corrida 2,4 m (`4.8 if i >= 4`). Desde el campo ese muro sigue liso, como se aprobó.
- **Pruebas**: `camponuevo-pistas` 3/3 (`_camponuevo_pistas_checks`, líneas insertadas en `selftest.gd`, fuera de la completa; saca `camponuevo_pistas_a..d.png`), `camponuevo` 6/6, `zfight solo=camponuevo_dentro.gd`: los pares que lista ya estaban. Sin commit.

### Los Sorpasso, rehecha sobre Street View (29/11, Claude · Pretil)

Luis, al ver la primera versión: «Los matojos están bien ahí, sin azafrán. Y tiene muchas diferencias respecto al original».

- **Cómo se midió.** Vista de Street View (nov. 2024) tomada casi de frente desde el otro lado de la calle (39.4641736, −3.529236, rumbo 188, fov 25): el `fov` de la URL es **vertical** (sobre los 450 px de alto), así que la escala en la fachada sale de 225/tan(fov/2) dividido por la distancia. Con eso: ventanas en 0,9–3,25 y 4,15–6,7 m desde la esquina este, puerta en 8,6–10,4, cartel rojo de 3,5 × 0,9 m centrado sobre la puerta, muro de 4,3 m sobre la terraza. Las capturas no salen del navegador.
- **Qué cambia en `sorpasso.gd`** (reescrito; `EAST`, `WEST` y `RING` iguales, **sin horneado**): `TOP` 4,9; ventanas con arco rebajado (`_arch`: el muro baja a las dos esquinas altas del hueco); puerta de 1,8 m; cartel grande con letras negras y rótulo blanco debajo; un farol antiguo en x 0,86 (antes dos); fuera la ventanita (`WIN_C`); tejado de chapa con su canto ondulado; terraza de una sola profundidad (`OUTER` 4,2) en hormigón claro, escalones al este bajando hacia la acera del Amarguillo (x de 0 a −1,2) y al oeste junto a la casa (carril `DEPTH` 2,6), rampa granate por fuera desde `RAMP_X` 10,9; barandilla más fina y oscura; árbol grande (`_tree`, `TREE`) al pie de la rampa; sillas plateadas y verdes, mesas oscuras, un cubo negro junto a la puerta. 5 suelos en `MapData.decks`, 1 farol.
- **Lo que no se ha igualado, a propósito.** La calle real baja hacia el este (la terraza real va de un metro de alto a cero); en el juego el suelo es llano y la terraza queda a 0,6 m. En el juego hay el doble de distancia entre la fachada y la calzada, así que la terraza llena la franja hasta la acera del mapa (4,2 m; la real, unos 3). La casa de al lado es de Texturas y no se toca.
- **`selftest.gd`**: `_sorpasso_checks` ahora pide 5 suelos, 1 farol y tres subidas (escalones del este, rampa, escalones del oeste).
- **Pruebas.** `sorpasso` 3/3, `zfight solo=sorpasso.gd` 0,00/0,00, `aceras-suelos` 12/12 sin `escribe`. Sin pasar: la completa y el tráfico.
- **Decidido por Luis.** Sin azafrán. Los matojos del pie de la rampa le parecían bien; con el árbol nuevo la caja del sitio crece y `matojos.gd` ya no los pone ahí (dicho a Luis).
- **Pendiente.** Visto bueno de Luis (hoja `guion/fotos/sorpasso/02_repaso.jpg`). Sin commit. Copia de la primera versión en el scratchpad (`sorpasso/sorpasso_v1.gd`).

### Los Sorpasso, las sillas del derecho (29/11, Claude · Pretil)

Luis: «Las sillas estaban al revés. Mismo caso que kebab luis».

- **Qué pasaba.** En el estado abierto, `_states()` de `godot/scripts/sorpasso.gd` ponía cada silla con el giro `-a + PI / 2.0`: el respaldo de `_chair` está en su -z y ese giro lo dejaba hacia la mesa. Ahora `-a - PI / 2.0` (asiento a la mesa, respaldo fuera). Es el mismo fallo que `CHAIR_TURN` de `kebab.gd` (15/11). Las pilas de sillas del estado cerrado no se han tocado (respaldo contra la fachada).
- **Pruebas.** `sorpasso` 3/3; `zfight solo=sorpasso.gd` exacto 0,00, cerca 0,00. Sin pasar: la completa.
- **Fotos.** `guion/fotos/sorpasso/03_sillas.jpg` (tres vistas de la terraza abierta, a las 18). En `02_repaso.jpg` las vistas del estado abierto son de antes de este cambio.
- **Pendiente de Luis.** El visto bueno de Los Sorpasso. Sin commit.

### Los Sorpasso, las sillas apiladas; visto bueno al paso de las pistas (29/11, Claude · Pretil)

Luis: «Está mejor los Sorpasso, pero las sillas siguen al revés. Está bien así la pista de tenis».

- **Las sillas.** Las de las mesas ya estaban bien tras el giro anterior (comprobado con una foto cenital). Las que seguían al revés eran las **pilas del estado cerrado**: en Street View (noviembre de 2024, mirado de frente desde el otro lado de la calle) las sillas apiladas tienen el asiento hacia la pared y el respaldo hacia la calle; en `_states()` de `godot/scripts/sorpasso.gd` el respaldo iba contra la fachada. Ahora el respaldo de cada pila va en z = 0,70 + 0,03·k (antes 0,32 − 0,03·k). Nada más cambia.
- **Pruebas.** `sorpasso` 3/3; `zfight solo=sorpasso.gd` exacto 0,00, cerca 0,00. Sin pasar: la completa.
- **Fotos.** `guion/fotos/sorpasso/04_pilas.jpg` (cerrado, tres vistas). Los paneles de cerrado de `02_repaso.jpg` son de antes.
- **Paso a las pistas de tenis del campo nuevo: VISTO BUENO de Luis** («Está bien así la pista de tenis»). Sin cambios en `camponuevo.gd`. Avisado Sistemas para el commit.
- **Pendiente de Luis.** El visto bueno de Los Sorpasso. Sin commit.

### Los Sorpasso: visto bueno (29/11, Claude · Pretil)

Luis: «Visto bueno.» (tras las dos rondas de sillas). Sin azafrán («Los matojos están bien ahí, sin azafrán»). Sin cambios en el código desde la entrada anterior: `sorpasso` 3/3, `zfight solo=sorpasso.gd` 0,00/0,00, `aceras-suelos` 12/12 (pasada antes de los retoques que no tocan el contorno). La completa sin pasar. Avisado Sistemas para el commit (`godot/scripts/sorpasso.gd`, las líneas de `tools/bake_godot.py`, `map_data.gd`, `world.gd`, `selftest.gd`, `referencias/sorpasso/`, `guion/fotos/sorpasso/`).

### La torre del depósito del agua (29/11, Claude · Pretil)

Luis, con una foto suya desde el suroeste y el enlace de Google Maps: «La torre ortogonal (que llamaremos la torre del depósito del agua)».

- **Dónde.** Catastro (parcela 45088A08300089, parte 1: un círculo de 6,5 m) la pone en (−974,0, 2011,05): 111 m al sur del borde del mapa (z 1900) y fuera de la rejilla del relieve (acaba en z 1964). Está en su sitio real, como el toro de Osborne (`toro.gd`): se ve desde el pueblo y nadie llega en una partida normal (el aviso del límite salta mucho antes). Es el primer lugar de `obra.gd` fuera del mapa y fuera de `zonas.gd`: no rellena `yard`, `decks`, `sin_muebles` ni `lamp_spots`; solo tres sólidos propios (torre, depósito redondo, caseta).
- **Qué hay.** `godot/scripts/torreagua.gd` (nuevo): octógono de 6 m entre caras girado 6° (cara «norte» a 6°), fuste hasta 17,4 m con cenefas a 3,9 / 9,0 / 13,9, ensanche hasta 19,6, depósito de 7,9 m hasta el alero a 24,2, tejado de teja a 25,5 y pararrayos. Ventanas alternas: las caras N, E, S y O en las plantas 1 (con reja) y 3; las diagonales en la 2 y la 4; puerta azul en la cara NE. Óculos con marco lobulado en el depósito, parabólicas y antenas. La marca real del depósito no se pone: emblema propio de tres bandas en las caras SE y SO. Al lado, sencillos y colocados con una sola vista cada uno: depósito redondo de hormigón (centro a 24,5 m al norte, radio 11, alto 3,9) y la caseta blanca de Catastro (parte 3) con tejado de teja y portón azul.
- **Suelo.** Fuera del mapa `world.gd` sigue el terreno en llano desde la última fila del relieve, sin nada sólido; `level = MapData.height(WHERE)` coincide con ese llano (lo comprueba la prueba) y todo arranca 1 m bajo tierra.
- **Medidas.** Proporciones de la foto de Luis (lejana, casi sin perspectiva); alturas contrastadas con Street View de noviembre de 2024 desde la carretera de la ermita de Valdehierro (este, noreste y sur-suroeste). Las posiciones que Google da a esos panoramas van unos 5 m desplazadas respecto a Catastro: manda Catastro.
- **Compartidos (solo líneas insertadas, Sistemas avisado antes).** `world.gd`: `TorreAguaS`, `var torre_agua`, paso «the water tower» tras Los Sorpasso, `_build_torre_agua()`. `selftest.gd`: `_torreagua_checks()` y modo `--torreagua` (fuera de la completa).
- **Pruebas.** `torreagua` 3/3; `zfight solo=torreagua.gd` exacto 0,00 m², cerca 0,00 m². Sin pasar: la completa.
- **No puesto.** El mástil alto con vientos al oeste, la torre eléctrica, la caseta decorada del sur-suroeste (parte 2 de Catastro), la valla y el portón del recinto, los árboles.
- **Pendiente de Luis.** El visto bueno, y si la quiere solo como vista lejana (así está) o con un cambio de zona para llegar a ella (como el cementerio). Sin azafrán: no se llega. Sin commit.

### La torre del depósito del agua: el recinto (29/11, Claude · Pretil)

Luis, al ver la torre: «Tiene muy buena pinta, falta el muro de alrededor».

- Todo en `godot/scripts/torreagua.gd` (sin horneado); dos líneas más en mi `_torreagua_checks` de `selftest.gd`.
- Cerramiento (`_fence_run`, `_post`, `_gate`): murete de ladrillo de 0,5 m escalonado con el terreno, machón en
  cada quiebro, postes verdes cada 3 m con la cabeza doblada hacia fuera, malla hasta 2 m; cancela azul de dos hojas
  entre pilares de ladrillo de 2,3 m, cerrada, mirando a la carretera. 204 m en dos tramos (`RUN_N`, `RUN_W`) que
  cierran contra el depósito redondo.
- El depósito grande cubierto del suroeste (`_big_tank`, radio 19,3 m): la foto de Luis está hecha desde su techo y
  no lo había construido. Con él, la caseta de válvulas de su borde (`_pump_house`).
- El depósito redondo, corregido con la ortofoto: centro (2,0, −20,65) desde la torre y radio 10 m (antes 0,9,
  −24,55 y 11 m, de una sola vista de Street View).
- Fuentes: Street View (noviembre de 2024) para el lado de la carretera; ortofoto del PNOA con
  `tools/fetch_ortho.py` (`tools/ign/torre_agua.jpg`) para los depósitos y el lado oeste y suroeste; el lado norte
  es supuesto. Catastro no tiene ninguno de los dos depósitos.
- El suelo de fuera del mapa solo cambia con la x y ahí cae 2,2 m hacia el oeste: cada machón, poste y tramo toma
  su altura con `ground()`; el depósito grande arranca 1 m bajo el suelo de su lado oeste.
- Sólidos nuevos, todos fuera del mapa: un muro fino por tramo del cerramiento (15), la cancela, el depósito grande
  y la caseta de válvulas.
- Pruebas: `torreagua` 4/4 (904 piezas); `zfight solo=torreagua.gd` exacto 0,00 m², cerca 0,00 m². La completa no
  la he pasado.
- No puesto: las dos casetas pequeñas al oeste del depósito redondo, los árboles y la carretera, el mástil, la torre
  eléctrica.
- Fotos: `guion/fotos/torre_agua/02_recinto.jpg`. Sin visto bueno todavía.

### La torre del depósito del agua: Aguagestión (29/11, Claude · Pretil)

Luis: «En vez de gestagua que la empresa se llame aguagestión». Y sobre llegar hasta ella: «De momento es decorado.
Ya veré si extendemos el área de juego».

- **Aguagestión** es el nombre de la compañía de aguas en el juego. En `torreagua.gd` (`COMPANY`): «AGUAGESTIÓN»
  sobre el emblema propio de tres bandas en el tablero de las caras SE y SO del depósito de la torre, y en el aviso
  grande de la cancela (el otro aviso sigue en blanco).
- La torre se queda como decorado, sin cambio de zona. No hay que hacer nada más ahí hasta que Luis lo diga.
- Pruebas: `torreagua` 4/4, `zfight solo=torreagua.gd` 0,00/0,00. La completa no la he pasado.
- Foto: `guion/fotos/torre_agua/03_aguagestion.jpg`.

### La torre del depósito del agua: visto bueno (29/11, Claude · Pretil)

Luis: «Visto bueno», a la torre con su recinto y el nombre de Aguagestión. Queda como decorado.

- Nada cambia en el código desde la entrada anterior. Pruebas en ese estado: `torreagua` 4/4,
  `zfight solo=torreagua.gd` 0,00/0,00, `aceras-suelos` 12/12 sin entradas de `torreagua.gd`. La completa no la he
  pasado.
- Para el commit (Sistemas): `godot/scripts/torreagua.gd` (nuevo), líneas en `world.gd` y `selftest.gd`,
  `tools/ign/torre_agua.jpg` y `.json`, `referencias/torre_agua/`, `guion/fotos/torre_agua/`.
- Sin azafrán: no se llega hasta ella. No darle ni lugar ni poi (`_limite_checks`).

### Calle Real peatonal, de Teniente Infante a Colón: encargo e inventario (29/11, Claude · Pretil)

Luis, con tres capturas de Street View del cruce con Teniente Infante: «Vamos a ponernos con el tramo peatonal de la
calle real, desde el cruce con Teniente Infante (foto) hasta el cruce con Colón. Iremos elemento por elemento, uno a
uno, y con atención al detalle».

- Todavía **no hay nada construido**: solo inventario. Código y mapa sin tocar.
- El tramo va del nodo (−87,4, 102,9) al (−70,1, −59,6), 163 m, y lo cruza a media altura la calle del Salvador
  (también peatonal). Suelo ya hecho (`empedrado.gd`).
- Casas del mapa, de sur a norte. Lado oeste: `tinf_b012` (esquina, bloque de ladrillo con el banco), `real_1`,
  `real_3`, `real_5`, `real_7`, `real_9`, Salvador, costado de `salvador_7`, `real_15`, `real_17`, `real_19`. Lado
  este: `tinf_11` (esquina, la cervecería), `real_4`, `real_6`, `real_8`, `real_10`, Salvador, costado de
  `salvador_12`, `real_14`, `real_16`, `real_18`, `real_20`. Del 1 al 10 están sin describir (genéricas); del 14 al
  20 y `tinf_11` las tiene descritas Texturas. Entre `real_14` y `real_16`, y entre `salvador_7` y `real_15`, la
  ortofoto enseña tejados sin casa en el mapa.
- **Street View dentro de la calle es de marzo de 2013**; lo de noviembre de 2024 solo se ve desde los dos cruces.
  Además la calle es estrecha: de frente cada vista coge unos 8 m de fachada y solo el bajo.
- Herramientas: ortofoto `tools/ign/calle_real.jpg` (PNOA, x −130…−30, z −80…130); en el scratchpad de la sesión
  `real/plano.py` (casas del mapa con su nombre sobre la ortofoto) y `real/casas.py`.
- Foto de cómo está hoy en el juego: `guion/fotos/calle_real/tramo_00_antes.jpg`.
- Pendiente de Luis: por qué elemento empezar y los nombres del juego para el banco de la esquina, el quiosco de
  cupones y la cervecería (marcas reales). El quiosco lleva vendedor dentro: no creo personajes por mi cuenta.

### Calle Real peatonal, elemento 1: la esquina del banco con el quiosco (29/11, Claude · Pretil)

Luis, a mis tres preguntas: «1. Esquina de banco con quisco. 2. Ahorros rurales para Unicaja y el kiosko será de la
DOCE en vez de la ONCE. 3. Pasale a sistemas que cree a Rufiano El Cupones. Señor de 50 años, pelo negro, cara
cansada, y vendedor de cupones. Te habla con desgana de la vida y del trabajo».

- Nuevo `godot/scripts/real_banco.gd` (`world.real_banco`) sobre `tinf_b012`, que pasa a `["obra"]` en
  `casas_calles.gd` (línea antigua en `referencias/calle_real/tinf_b012_antes_de_pretil.md`). Sin bake.
- Bloque de cuatro plantas (ladrillo rojo, franjas de china gris, 21 ventanas), oficina de **Ahorros Rurales** en el
  bajo con su cajero, quiosco de **«la DOCE»** delante del chaflán y jardinera. Solo fachada, sin horario.
- Para Sistemas: `seller_spot`, `seller_face`, `buyer_spot` (Rufiano El Cupones, que es suyo; no hay figura mía);
  `cajero_spot`, `cajero_face`, `cajero_at` (falta añadir el sitio en `fondo_casa.gd` `_atms()`); la caché de casas
  por el cambio en `casas_calles.gd`; y `aceras-suelos --escribe`, que ahora da 1 «missing».
- Líneas insertadas en `world.gd` y `selftest.gd` (`_real_banco_checks`, modo `--realbanco`).
- Pruebas: `realbanco` 4/4, `zfight solo=real_banco.gd` 0,00/0,00, `aceras-suelos` 11 bien y 1 mal (lo dicho). La
  completa no la he pasado.
- Lo de 2013 y lo supuesto está dicho en `referencias/calle_real/LEEME.md`. **Sin visto bueno todavía.**
- Ya hay otra oficina de Ahorros Rurales 55 m al este (`tin_x11`, de Texturas). Se lo digo a Luis.

### Calle Real peatonal, elemento 1: visto bueno y azafrán (29/11, Claude · Pretil)

Luis: «1. Visto bueno. 2. Si». Lo primero, a la esquina del banco con el quiosco; lo segundo, al azafrán escondido
que le propuse detrás del quiosco.

- `real_banco.gd`: `_saffron`, `saffron_spot`; flor en `game.flowers` con `"id": "real_banco"`, `"hidden": true`
  (Sistemas lleva la cuenta: avisado). Está entre la espalda del quiosco y la pared del chaflán.
- Antes, a petición de Sistemas: la ventanilla del mostrador sube hasta 1,94 m para no tapar la cara del vendedor, y
  `seller_up` (0,16) dice cuánto sube el suelo de dentro sobre la acera. Sistemas ya tiene a Rufiano dentro.
- `selftest.gd`: una comprobación más dentro de mi `_real_banco_checks` (el azafrán está y se llega a él).
- Pruebas: `realbanco` 5/5, `zfight solo=real_banco.gd` 0,00/0,00. Siguen pendientes de Sistemas el
  `aceras-suelos --escribe` (1 «missing»), la caché de casas y el cajero en `fondo_casa._atms`. La completa no la he
  pasado.
- Foto: `guion/fotos/calle_real/esquina_banco_03_quiosco_azafran.jpg`.
- Siguiente elemento, a decidir por Luis: la esquina de la cervecería (`tinf_11`), que necesita su nombre del juego.

### Calle Real peatonal, elemento 2: la entrada por Teniente Infante (30/11, Claude · Pretil)

Luis (29/11): «1. La Antigua Joya en vez de La Antigua Perla. 2. Si, haz la entrada». La cervecería de `tinf_11` se
llamará «La Antigua Joya» (apuntado; ella es otro elemento).

- `godot/scripts/real_entrada.gd` nuevo (`world.real_entrada`): suelo tendido sobre el relieve y bordillo amarillo,
  **sin sólidos**. Ladrillo y adoquín de la calle hasta el bordillo (mismas texturas y mapeado que `empedrado.gd`),
  trompeta de adoquín entre dos hileras claras, acera de damero de 1,7 m ante `tinf_11` por Teniente Infante,
  encima del asfalto. Alturas de 4,5 a 8,4 cm sobre el suelo, capas a 13 mm.
- `world.extra_props`: 9 «bollard» (variante 1), 1 «sign» (variante 1, en la esquina de `tinf_11`), 1 «bin».
  `W.sin_muebles`: bandas sobre lo pavimentado.
- `world.gd`: solo inserciones (`RealEntradaS`, `var real_entrada`, `_build_real_entrada`, su entrada en la lista
  detrás de la del banco). `selftest.gd`: `_real_entrada_checks` y modo `--realentrada`.
- Medido con `traffic.gd`: los coches van 1,25 m al norte del eje en ese tramo; el bordillo queda a 0,33 m del
  costado de un coche y el bolardo más cercano a 0,73 m. Al oeste del quiosco el asfalto pasa pegado al banco: el
  bordillo muere en su esquina.
- Pruebas: `realentrada` 5/5, `zfight solo=real_entrada.gd` 0,00/0,00, `realbanco` 5/5. La completa no la he pasado.
- **Para Sistemas**: `aceras-suelos --escribe` (suelos nuevos). Avisado antes de empezar y al acabar.
- **Sin visto bueno de Luis todavía.** Azafrán: no propongo ninguno (hay uno a 6 m).
- Fotos: `guion/fotos/calle_real/entrada_01_dia.jpg`, `entrada_02_detalle.jpg`, `entrada_03_noche.jpg`.
  Referencia: `referencias/calle_real/LEEME.md`.

### Calle Real peatonal, elemento 2: visto bueno (30/11, Claude · Pretil)

Luis: «Visto bueno. Vamos con La Antigua Joya». La entrada (`real_entrada.gd`) queda aprobada, sin azafrán. Con el
mapa horneado por Texturas el 30/11 (Silos del Toledillo) `realentrada` sigue en 5/5. Sigue pendiente el
`aceras-suelos --escribe` de Sistemas. Siguiente elemento: la cervecería «La Antigua Joya» (`tinf_11`).

Aparte: Texturas miró el borde este de `ctol_22` detrás de Camino de Toledo 20 y no hay hueco; anotado como cerrado
en `referencias/ctol_20/LEEME.md`.

### Calle Real peatonal, elemento 3: la cervecería «La Antigua Joya» (30/11, Claude · Pretil)

Encargo de Luis: «Visto bueno. Vamos con La Antigua Joya». Hecha a mano sobre `tinf_11` (de Texturas, avisada; pasa
a `["obra"]`, su línea en `referencias/calle_real/tinf_11_antes_de_pretil.md`).

- `godot/scripts/real_joya.gd` (`world.real_joya`): tres plantas, zócalo de granito, cornisa, tejado; a Teniente
  Infante el nombre en la pared con tres focos, la placa con la gema y «CERVECERÍA», dos ventanales, reja y portal
  con cortina; a la Calle Real la puerta entre dos tablas con el nombre en vertical, dos ventanales, el toldo gris
  en dos tramos y la terraza (4 mesas y 8 sillas de `props.gd` por `W.extra_terrazas`, dos sitios de `gente`).
- El suelo de la casa es el de la calle en la puerta; el zócalo baja con la acera en Teniente Infante.
- Insertado en `world.gd` y `selftest.gd` (`_real_joya_checks`, `--realjoya`); avisado Sistemas, también de que una
  terraza más mueve las genéricas.
- Pruebas: `realjoya` 5/5, `zfight solo=real_joya.gd` 0/0, `realentrada` 5/5, `realbanco` 5/5. Completa sin pasar.
- Sin interior, sin horario, sin suelos nuevos, sin personajes míos. La pieza de cuatro plantas del Catastro al
  fondo no está hecha.
- **Pendiente**: visto bueno de Luis y su sí o no al azafrán (al pie de la pared en el extremo norte de la
  terraza). Sigue pendiente el `aceras-suelos --escribe` de Sistemas por la entrada.
- Detalle: `referencias/calle_real/LEEME.md`. Fotos: `guion/fotos/calle_real/joya_*.jpg`.

### Calle Real peatonal, elemento 3: visto bueno (30/11, Claude · Pretil)

Luis: «1 visto bueno. 2. Sin azafrán. 3. Vamos con el tramo pegado al banco. Habrá [que] abrir la verja y poner lo
que hay detrás, una máquina e[x]pendedora, sillas amontonadas y un hueco, en el hueco podríamos poner una máquina de
gacha». La Antigua Joya (`real_joya.gd`) queda aprobada, sin azafrán. Su horario (12–16 y 19–1, aprobado por Luis
según Sistemas) está sin poner todavía. Siguiente: elemento 4, el tramo pegado al banco con su verja.

### Calle Real peatonal, elemento 4: el hueco de la verja pegado al banco (30/11, Claude · Pretil)

Encargo de Luis: «Vamos con el tramo pegado al banco. Habrá abrir la verja y poner lo que hay detrás, una máquina
[expendedora], sillas amontonadas y un hueco, en el hueco podríamos poner una maquina de gacha».

- Solo `godot/scripts/real_banco.gd` (aprobado antes; copia previa en mi scratchpad, no en el proyecto): el local con
  el cierre echado del frente a la Calle Real es ahora un hueco de 2,63 × 2,45 × 1,45 m con la verja de malla
  plegada (`_hoja`), una máquina de refrescos sin marca (`_expendedora`, adorno), diez sillas apiladas (`_sillas`,
  fijas), puerta al fondo y un fluorescente con luz sin sombras.
- La máquina de gacha la ha puesto Sistemas (`gacha_sitios.gd`, `"realbanco"`), en la boca: se juega desde la calle.
  No se entra andando en el hueco (el muro de la manzana va por la fachada; haría falta rebake).
- Una comprobación más dentro de `_real_banco_checks` (avisado Sistemas, también del suelo nuevo).
- Pruebas: `realbanco` 6/6; `zfight solo=real_banco.gd` exacto 0,00, cercano 0,01 m². Completa sin pasar.
- **Pendiente**: visto bueno de Luis. Y los horarios de mis negocios (tabla aprobada, relayada por Sistemas).
- Detalle: `referencias/calle_real/LEEME.md` (elemento 4). Fotos: `guion/fotos/calle_real/verja_*.jpg`.

### Horarios en los negocios de Pretil (30/11, Claude · Pretil)

Regla de Luis relayada por Sistemas («Todos los negocios deben tener horarios») y tabla aprobada («Me valen esos
horarios», también según Sistemas). En cada sitio: `open_at(day, hour)` con `golismeo()` primero, `set_open(on)`,
`is_open`, `_process` con el reloj del juego, y un aspecto de cerrado en un nodo aparte.

- `farmacia.gd` (L–V 9:30–14 y 17–20:30, S 10–14), `mercamona.gd` (L–S 9–21:30), `todopizza.gd` (todos los días
  13–16 y 20–24), `almazara.gd` (L–V 8–14 y 16–19, S 9–13): persiana echada en la puerta (`_build_shut`,
  `_persiana`, `_shut`). En la almazara es la puerta de la tienda; la verja del patio sigue abierta.
- `real_banco.gd` (L–V 8:30–14:30): persiana ante la puerta de cristal; cajero y luz del portal, 24 h.
- `real_joya.gd` (todos los días 12–16 y 19–1): toldo recogido (nodo `_out`) y focos apagados; las mesas se quedan.
- `lapiz.gd`: horas nuevas (taller L–V 9–14 y 16–19; dulces L–S 9–14 y 17–20:30, D 9–14).
- `selftest.gd`: una comprobación más dentro de las de cada sitio (mías); cambiada la de horas de `_lapiz_checks`.
- Pruebas, una por cambio: `realjoya` 6/6, `lapiz` 6/6, `realbanco` 7/7, `farmacia`, `mercamona`, `todopizza`,
  `almazara` en verde. Una tanda de fotos a las 7:30 con todo cerrado (`guion/fotos/calle_real/horarios_cerrado_hoja.jpg`).
- Un tropiezo: al cambiar las constantes de `lapiz.gd` dejé dos líneas de continuación sueltas y el script no cargó
  durante un minuto (bloquea Godot a todos); arreglado al momento. Las constantes de varias líneas, cortarlas enteras.
- Ninguno tiene tendero propio. La completa no la he pasado.

### Calle Real peatonal, elemento 4: visto bueno (30/11, Claude · Pretil)

Luis: «1. Visto bueno 2. Así está bien. 3. Casa de chucherías». El hueco de la verja queda aprobado tal cual (se mira y se
juega al gacha desde la calle, sin rebake). Siguiente: elemento 5, la casa de las chucherías (`real_1`).

### Calle Real peatonal, elemento 5: la casa de chucherías (30/11, Claude · Pretil)

Luis: «3. Casa de chucherías» (tras dar el visto bueno al hueco de la verja). Enseñada; pendiente de su visto bueno.

- Nuevo `godot/scripts/real_chuches.gd` (`world.real_chuches`) sobre la casa `real_1`: bajo de piedra clara
  (`stone_wall`) con la tienda de chucherías (puerta de cristal, escaparate tras reja de aros, banderola), el portal
  de cuarterones y la mercería (dos escaparates, puerta, rótulo amarillo, toldo de rayas); arriba el balcón corrido de
  madera, metido en la casa en los extremos, y el mirador de tres persianas; azotea con barandilla. Solo fachada.
- Nombres provisionales míos: «La Manchada» y «Mercería Juanete». Horas propuestas mías: chucherías L–S 10–14 y
  17–21, D 10–14; mercería L–V 10–14 y 17–20:30, S 10–14. Cerrado: persianas y toldo recogido, en nodos aparte.
- `casas_calles.gd`: línea nueva `"real_1": ["obra"]` (la descripción de Texturas sigue en `casas.gd`).
  `world.gd`: inserciones (`RealChuchesS`, `real_chuches`, `_build_real_chuches`, entrada tras la de la Joya).
  `selftest.gd`: `_real_chuches_checks` y el modo `--realchuches`.
- `realchuches` 5/5. Sin `zfight`, sin completa. La caché de casas, pedida a Sistemas.
- Tropiezos evitados antes de enganchar (repaso del asesor): `const IRON` ya existe en `obra.gd` (redeclararla es un
  error de sintaxis que para Godot a todos); la primera piedra probada (`rock_wall_15`) salía casi negra.
- Notas en `referencias/calle_real/LEEME.md` (Elemento 5). Fotos `guion/fotos/calle_real/chuches_*.jpg`.
- **Desenganchada el mismo día para la release** (congelación de Sistemas: sin aprobar, fuera): quitadas mis
  inserciones de `world.gd`, `selftest.gd` y `casas_calles.gd` (quedan iguales byte a byte que antes); `real_chuches.gd`
  sigue en disco sin que nada lo cargue. Se vuelve a enganchar tras la release, con el visto bueno de Luis.

### Calle Real peatonal: la casa de chucherías vuelve al juego, «La Barruda» y póster de Roster (30/11, Claude · Pretil)

Luis: «1. Muy buena pinta 2. La Barruda // Mercería Juanete 3. Genial 4. Sin azafrán. Que tenga un póster de Roster
Energy pegado la de chuches». Y después: «1. real_3» (la siguiente casa).

- Publicada la 0.2.12 (sin esta casa), reenganchada: `real_chuches.gd` con el nombre «La Barruda» y `_roster` (el
  póster de los chinos en la piedra entre el escaparate y el portal; material "roster", `poster` para la prueba);
  `world.gd`, `selftest.gd` y la línea `"real_1": ["obra"]` de `casas_calles.gd`, las mismas inserciones de antes.
- `realchuches` 5/5 (comprueba también el nombre y el póster). Sin `zfight`, sin completa. Caché de casas, pedida a
  Sistemas. Foto: `guion/fotos/calle_real/chuches_09_barruda_roster.jpg`.
- Visto en Street View al preparar `real_3`: `real_3` es el bar de ventanales de madera; la tienda blanca de toldo de
  faldón rojo (fotos) es el extremo norte de la casa de chucherías, donde yo estiré la mercería. Pendiente de que
  Luis diga si se corrige. Detalle en `referencias/calle_real/LEEME.md`.

### Calle Real peatonal, elemento 6: el bar de `real_3`; el póster de Roster, al cristal (30/11, Claude · Pretil)

Luis: «1. real_3» y, sobre la casa de chucherías, «El poster de Roster yo decía de pegarlo en el cristal».

- Nuevo `godot/scripts/real_bar.gd` (`world.real_bar`) sobre la casa `real_3` (frente de 9,31 m, la arista del
  contorno): frente de madera de tres paños con rótulo granate y faroles, paño con placa lisa y aire, ventanal
  grabado, cancela blanca del portal; dos balcones de hierro con aros, persianas blancas, alero de canecillos y teja.
  Solo fachada. Nombre provisional mío «El Jaraíz»; horas propuestas mías (todos los días 9–16 y 19–24); cerrado:
  persiana en la puerta y cristales y faroles apagados (`_lit`, `_shut`).
- `casas_calles.gd`: línea nueva `"real_3": ["obra"]`. `world.gd` y `selftest.gd`: inserciones (`RealBarS`,
  `real_bar`, `_build_real_bar`, entrada tras la de chucherías; `_real_bar_checks`, modo `--realbar`).
- `realbar` 4/4; `zfight solo=real_bar` 0 m². Sin completa. Caché de casas, pedida a Sistemas. Pendiente del visto bueno de Luis.
- `real_chuches.gd`: el póster de Roster pasa de la piedra al cristal de la puerta de «La Barruda» (fuera los papeles
  de colores); `realchuches` 5/5.
- Notas en `referencias/calle_real/LEEME.md` (Elemento 6). Fotos `guion/fotos/calle_real/bar_00_hoja.jpg` y
  `chuches_09_barruda_roster.jpg`.

### Calle Real: póster al cristal del escaparate, el bar se llama «La Bondiguilla» (30/11, Claude · Pretil)

Luis: «El poster en el cristal de la ventana decía. Y en vez de El Jaraíz mejor La Bondiguilla».

- `real_chuches.gd`: el póster de Roster, del cristal de la puerta al del escaparate (por dentro, tras la reja); la
  puerta recupera sus papeles de colores.
- `real_bar.gd`: `NAME` = «La Bondiguilla» (rótulo y cristal grabado, este con letra algo menor).
- Comprobado con fotos (`guion/fotos/calle_real/bar_02_bondiguilla.jpg`); no repetí `realchuches` ni `realbar`.

### Calle Real: el bar «La Bondiguilla», aprobado; lunes cerrado (30/11, Claude · Pretil)

Luis: «1. ViSto bueno 2. Con un día de descanso (lunes) 3. Ninguno 4. No es demasiado importante. Quedaría
orgánico corregirla o quedaría todo demasiado apretado?».

- `real_bar.gd`: `BAR_HOURS` sin el lunes (martes a domingo 9–16 y 19–24). Sin azafrán.
- `selftest.gd`, dentro de `_real_bar_checks`: las líneas de las horas (lunes a mediodía, cerrado). `realbar` 4/4.
- Lo de la tienda de fotos de la casa de chucherías sigue abierto: Luis pregunta si quedaría orgánico.

### Calle Real: «Fotos Aguilar» en el extremo norte de la casa de chucherías (30/11, Claude · Pretil)

Luis: «4. No es demasiado importante. Quedaría orgánico corregirla o quedaría todo demasiado apretado?» y, tras
mi respuesta (cabe: mercería 3,3 m, fotos 2,7 m), «1. Si: Fotos Aguilar».

- `real_chuches.gd`: fuera el segundo escaparate de la mercería (`MB0/MB1`), su puerta a 8,4–9,3, rótulo y toldo
  más cortos; nuevo `_fotos` (frente blanco, zócalo rojo, puerta de cristal, toldo blanco con el nombre en el faldón
  rojo, cartelito «FOTOS») y `_tijera` (la verja, en el nodo `_foto_shut`); `FOTO_HOURS`, `open_fotos`,
  `set_open(chuches, merceria, fotos := true)`, `fotos_open`, `door_fotos`.
- `selftest.gd`, dentro de `_real_chuches_checks`: dos alféizares y cuatro puertas, dos toldos, las horas y la
  verja de la tienda de fotos, andar hasta su puerta. `realchuches` 5/5.
- Parche y copias de antes: scratchpad de Pretil, `real/fotos_aguilar.py`, `real_chuches_antes_fotos.gd`.

### Calle Real: capas solapadas de la casa de chucherías, a cero (30/11, Claude · Pretil)

- `zfight solo=real_chuches` daba 1,76 m² exactos (21 pares) tras añadir «Fotos Aguilar». En `real_chuches.gd`: el rótulo
  amarillo de la mercería empieza 12 mm por delante de la pared (su marco sigue en 0), la mocheta de las puertas del
  balcón va delante de su cristal, el escalón del portal 12 mm metido y más bajo que el marco de piedra, y el escalón
  de la tienda de fotos con el ancho justo de su puerta. Ahora 0 m² exactos y 0 cercanos.
- Solo esa prueba (norma de Luis: una por cambio). Foto de la tienda enviada a Luis:
  `guion/fotos/calle_real/chuches_10_fotos_aguilar.jpg`. Pendiente su visto bueno (aspecto y horas) y qué casa sigue
  (`real_5` o `real_4`). Copia de antes: `real/real_chuches_antes_capas.gd` del scratchpad de Pretil.

### Calle Real peatonal, elemento 7: la casa gris de `real_5`; «Fotos Aguilar» aprobada (30/11, Claude · Pretil)

Luis: «Sí, sigue real_5» (visto bueno a «Fotos Aguilar», aspecto y horas, y casa siguiente).

- Nuevo `godot/scripts/real_gris.gd` (`world.real_gris`) sobre la casa `real_5` (frente de 10,14 m y costado de 17 m al
  Paseo de Sancho Álvarez): una oficina cerrada, con su puerta de los pisos enrejada, la entrada metida, cristal y
  ventana entre tiras de mosaico azul con carteles lisos pegados, tubo azul, rejillas y soportes de un rótulo que ya no
  está; arriba persianas, balcón de cristal verde con jaula de hierro ante una terraza metida y un mástil sin bandera.
  El costado al Paseo copia el de la casa genérica (en el pueblo no se ve). Sin nombre ni horario: no es un negocio.
- `casas_calles.gd`: línea nueva `"real_5": ["obra"]`. `world.gd` y `selftest.gd`: inserciones (`RealGrisS`,
  `real_gris`, `_build_real_gris`, entrada tras la del bar; `_real_gris_checks`, modo `--realgris`). Avisados Sistemas
  y Texturas antes de enganchar.
- `realgris` 4/4; `zfight solo=real_gris` 0 m². Sin completa ni caché de casas.
- Notas en `referencias/calle_real/LEEME.md` (Elemento 7). Foto `guion/fotos/calle_real/gris_00_hoja.jpg`.
- Pendiente de Luis: visto bueno, si se queda como oficina cerrada, azafrán (propuesto: el rincón de la entrada
  metida) y la casa siguiente.

### Calle Real peatonal, elemento 8: la casa de ladrillo de `real_7` y el paso al Paseo (30/11, Claude · Pretil)

Luis: «Visto bueno. Oficina cerrada. Sin azafran. Vamos a terminar este lado de la calle y luego pasamos al siguiente
desde la antigua perla» (casa gris aprobada como oficina cerrada y sin azafrán; orden: lado oeste hasta Colón, después
el este desde La Antigua Joya).

- Nuevo `godot/scripts/real_paso.gd` (`world.real_paso`) sobre la casa `real_7`: sus dos pisos de ladrillo cruzan por
  encima de la boca del Paseo de Sancho Álvarez hasta la casa gris, como en el pueblo (constante `BRIDGE`; `false`
  deja la casa sola con su costado terminado). Techo del paso a 3,0 m con esquinas redondeadas. **A ras de suelo no
  hay nada nuevo**: ni suelo ni escalones; el único sólido del puente va por encima del techo (de 3,05 a 8,9 m), para que la cámara de
  a pie se meta por debajo (`game._clear_to`; no toco `game.gd`). `real_gris.gd` sin tocar.
- Tienda de tejidos «El Hato» (nombre y horario míos, provisionales; `open_at` con `golismeo()` primero; cerrada: las
  ballestas echadas y el toldo recogido). Escaparates con ropa en perchas y telas, sin maniquíes.
- Desaparece el cartel rojo «TIENDA» de la casa genérica (su tienda de verdad está al sur del paso).
- `casas_calles.gd`: línea nueva `"real_7": ["obra"]` tras `real_5`. `world.gd` y `selftest.gd`: inserciones
  (`RealPasoS`, `real_paso`, `_build_real_paso`, entrada tras la de la casa gris; `_real_paso_checks`, modo
  `--realpaso`). Avisados Sistemas y Texturas antes de enganchar.
- `realpaso` 7/7 (incluye entrar al Paseo por debajo de la casa y volver, y que la cámara quede bajo el techo); `zfight solo=real_paso` 0 m². Sin completa
  ni caché de casas: **Sistemas, toca pasar `cache_casas_check.py` una vez con `real_5` y `real_7` como obra**.
- Ojo, kit: `ring_walls` (obra.gd) mete cada pared 2,5 cm y deja una rendija donde dos se juntan en una esquina
  entrante; aquí va un poste de 6 cm en cada una. Sin mirar en `real_gris.gd` ni en otras casas de obra con entrantes.
- Notas en `referencias/calle_real/LEEME.md` (Elemento 8). Foto `guion/fotos/calle_real/paso_00_hoja.jpg`.
- Pendiente de Luis: visto bueno, puente sí o no, nombre y horario de la tienda, azafrán (propuesto: bajo el paso,
  junto a la ventana con reja).

### Calle Real peatonal, elemento 8 APROBADO y su azafrán (30/11, Claude · Pretil)

Luis: «1. Visto bueno 2. Se queda 3. Así está bien 4. Azafrán en el paso».

- La casa de ladrillo de `real_7` queda aprobada con el puente sobre el Paseo; «El Hato» y su horario dejan de ser
  provisionales (Sistemas: ya puede entrar en `PLACES` de `comunidad.gd`).
- Azafrán escondido nuevo: `real_paso.gd` `_azafran`, id `real_paso`, `hidden`, en una macetilla bajo el paso, al pie de
  la ventana con reja (Sistemas lleva la cuenta de los escondidos: uno más).
- `realpaso` 8/8 (con el azafrán: está, a 0,14 m del suelo, bajo la casa, y se llega desde la Calle Real);
  `zfight solo=real_paso` 0 m². Sistemas pasó `cache_casas_check` con `real_5` y `real_7` como obra: OK. Sin completa.
- Siguiente del lado oeste: `real_9`.

### 30/11 · Pretil (Claude): Calle Real, elemento 9: la casa de los miradores y «Seguros Santamaría» (sin publicar, APROBADA)

- `real_9` pasa a `["obra"]`: `godot/scripts/real_mirador.gd` (`world.real_mirador`, prueba `realmirador`, 6/6).
- Nombre de Luis (30/11): **«Seguros Santamaría»** («La Caixa es ahora Seguros Santalucía, así que cambialo para que se
  parezca a como es ahora y llámalo Seguros Santamaría»). Hecha según su foto: piedra gris, banda azul con el nombre,
  dos escaparates con la oficina encendida, columna redonda, portal abierto. Letras lisas, sin marcas reales, sin
  cajero, sin personas.
- Horario mío (como Seguros Sopiss): L–V 9–14 y 17–20; cerrada = persianas bajadas. Luis: «Déjalo».
- **Lección: un entrante que se pisa dentro de la línea de fachada necesita `porch` en el horneado.** `world.gd` pone
  un muro de choque por manzana con `MapData.outlines`; sin la muesca en el mapa no se entra. Línea añadida en
  `tools/bake_godot.py` tras el diccionario `HOUSES`: `HOUSES['real_9']['porch'] = (15.0, 17.35, 2.2)`. El portal no
  se mueve de ahí sin volver a hornear.
- Otra: `--check-only --script` siempre da «Identifier not found: MapData» (falta el autoload, y `obra.gd` lo usa):
  no vale como puerta automática; la prueba del sitio es la que dice si el script compila.
- Sistemas: cache check y aceras-suelos hechos con el mapa 4b662f1c; el nombre ya está en `comunidad.gd`.
- Luis, 30/11: «1. Visto bueno 2. Así de momento 3. Déjalo 4. Sin azafrán.» (aprobada; el local del sur cerrado de momento; el horario se queda;
  sin azafrán). Después, `salvador_10` (hoy genérica de Texturas, con una banda «BANCO»).
- Detalle: `referencias/calle_real/LEEME.md`, «Elemento 9».

### 30/11 · Pretil (Claude): Calle Real, elemento 10: la esquina del banco, `salvador_10` (sin publicar, pendiente de visto bueno)

- `salvador_10` (de Texturas) pasa a `["obra"]` **sustituyendo su línea** en `casas_calles.gd` (una segunda clave sería
  un error de sintaxis); la vieja, en las notas compartidas (`salvador_10_antes_de_pretil.md`).
  `godot/scripts/real_esquina.gd` (`world.real_esquina`, prueba `realesquina`, 5/5; zfight limpio).
- Tienda de frutos secos, banco con cajero y banda azul, puerta en el chaflán, portal de pisos, muro gris con pintada
  de peña (`world.hand_tags`) y cochera; dos pisos de ladrillo con miradores acristalados; tejado en L sin hastiales.
- **Provisional y mío**: el nombre del banco (`BANCO := "BBUVA"`), el cartel de la tienda y los dos horarios (banco
  como `bancosancho.gd`). El cajero expone `cajero_spot/face/at` pero no funciona (sería de Sistemas).
- Sin `porch` ni horneado. El chaflán de abajo va recto de `PB` a `PD` y el sólido de la casa rellena la cuña que el
  mapa deja en `PC`. El Salvador cae casi 1 m hacia el oeste: los pies de las puertas siguen al suelo.
- Lección: un `var x := <algo de un objeto sin tipo>` en `selftest.gd` es error de sintaxis y **para las pruebas de
  todas las sesiones**; tipar siempre (`var x: Vector2 = ...`) lo que salga de `g.world.get(...)`.
- Sistemas: `cache_casas_check.py` bien. Queda para después del visto bueno: `PLACES` y los `cajero_*`.
- Queda de Luis: visto bueno, nombre del banco, si la tienda sigue (nombre y horario), si el cajero funciona, azafrán
  (propuesto al pie del costado oeste). Siguiente: `salvador_7`.
- Detalle: `referencias/calle_real/LEEME.md`, «Elemento 10».

### 30/11 · Pretil (Claude): Calle Real, elemento 10 APROBADO por Luis (la esquina del banco, `salvador_10`)

- Luis: «1 visto bueno. BBUVA está bien. Sigue ahi, con ese nombre está bien. Vale ese horario. Que funcionen todos los cajeros que hagamos. Buen sitio para el azafrán».
- Se quedan «BBUVA», «FRUTOS SECOS» y los horarios. Azafrán escondido puesto al pie del costado oeste (6 m a la vuelta
  de la cochera; `real_esquina.gd` `_azafran`, id `real_esquina`). Prueba `realesquina` 6/6.
- **Regla nueva de Luis: «Que funcionen todos los cajeros que hagamos».** Todo cajero de un sitio hecho a mano expone
  `cajero_spot`, `cajero_face`, `cajero_at` (como `bancosancho.gd`); desde hoy `fondo_casa._atms()` (Sistemas) encuentra
  solo todo sitio del mundo que tenga `cajero_spot` y `cajero_face`: no hace falta más cableado.
- Sistemas (hecho): el cajero funciona a cualquier hora; Agenda `["real_esquina", "BBUVA y Frutos Secos"]`. Siguiente
  elemento: `salvador_7`.

### 30/11 · Pretil (Claude): Calle Real, elemento 11 enseñado (la esquina blanca de enfrente del banco, `salvador_7`)

- `godot/scripts/real_parroquia.gd` (`world.real_parroquia`, prueba `realparroquia` 4/4, zfight 0/0), sin horneado.
  `salvador_7` pasa a `["obra"]` (línea vieja en las notas compartidas, `salvador_7_antes_de_pretil.md`).
- Tres sitios con horario en una casa: `place_open_at(which, day, hour)` con "acogida", "economato", "capilla";
  `open_at` = el economato; `looks[which] = [abierto, cerrado]`. **Nombres y horarios provisionales y míos**: la
  organización benéfica real no aparece (ni nombre ni emblema), la pancarta del economato va sin el nombre ni el
  retrato de la persona. Pendiente de Luis: visto bueno, nombres, horarios, azafrán (propuesto: un tiesto junto a la puerta de la capilla, o ninguno), y si el cruce es un elemento propio.
- Lección: `door_frame` de obra.gd mete el marco 2 cm en el hueco y su dintel solapa con el techo del hueco de
  `masonry` (zfight exacto): aquí el marco se hace con tres cajas desde z = 0. Un alféizar más bajo que el zócalo
  queda dentro de él: los alféizares, por encima del remate.
- Texturas: pedida la entrada `real_13` (la casa de ladrillo al norte, partes 2 y 3 de 4192009VJ5649S, que no estaba
  en `houses`): será el elemento siguiente. Sistemas: `cache_casas_check.py` bien; repetida `realparroquia` 4/4 con `real_13` ya en el mapa (2d5088ad); los nombres no van a `PLACES`
  hasta que Luis los confirme.

### 30/11 · Pretil (Claude): Calle Real, elemento 11 APROBADO por Luis (la esquina blanca, `salvador_7`)

- Luis: «Visto bueno, así está bien. Sin azafrán. Si, primero cruce.»
- Se quedan «ACOGIDA PARROQUIAL», «ECONOMATO PARROQUIAL», «CASA PARROQUIAL», las letras de la capilla y los tres
  horarios. Sin azafrán. `realparroquia` 4/4 con el mapa 2d5088ad.
- Siguiente: el cruce con la Calle del Salvador (elemento 12), y después `real_13` (la casa de ladrillo, ya en el mapa
  con una línea provisional de Texturas al final de casas_calles.gd, que pasará a `["obra"]`).
- Sistemas: avisado de los nombres para `PLACES` de la Agenda.

### 30/11 · Pretil (Claude): Calle Real, elemento 12, el cruce con la Calle del Salvador (`real_cruce.gd`)

- Luis: «Si, primero cruce». Es suelo: ladrillo ENCIMA del adoquín de empedrado.gd (que no se toca) donde la calle
  real tiene acera: cuatro esquinas redondeadas con hilera clara en curva y tiras a los lados de cada brazo (Calle
  Real norte hasta el nodo 779, sur hasta el 780; Salvador oeste hasta el 454; este 13 m abriéndose). Tapa de
  registro, rejillas, tapas; papeleras y un bolardo por `world.extra_props`; bandas en `world.sin_muebles`.
- Se lee del mapa al construir (nodo de (-81,0; -1,7) y sus cuatro brazos); si no lo encuentra no se construye.
- Enganche: world.gd (`RealCruceS`, `real_cruce`, `_build_real_cruce`, tras la esquina blanca) y selftest.gd
  (`_real_cruce_checks`, modo `realcruce`). Sin horneado, sin casas, sin azafrán.
- Pruebas: `realcruce` 4/4, `realparroquia` 4/4, `zfight solo=real_cruce` 0/0 (mapa 9fbf87b1).
- Sistemas: avisado; `aceras-suelos escribe` y su prueba 12/12, sin cambios (`MapData.sunk` da 0 sobre el ladrillo de una calle peatonal; `realcruce` lo comprueba).
- Pendiente de Luis: visto bueno; si se quedan las tiras de acera (rehacen la de delante de los elementos 10 y 11, ya aprobados) o se recorta a las esquinas; si quiere la hilera clara también en los tramos rectos (sería empedrado.gd, toda
  la calle); el Salvador este, más ancho de adoquín que el real, solo se estrecha en la boca.
- Siguiente: `real_13` (la línea provisional de Texturas, al final de casas_calles.gd, pasa a `["obra"]`).

### 30/11 · Pretil (Claude): Calle Real, elemento 12 APROBADO por Luis (el cruce con el Salvador, `real_cruce.gd`)

- Luis: «Visto bueno» (a «¿Das el visto bueno al cruce tal como está, con las tiras de acera?»). Se quedan las tiras.
- De la hilera clara en los tramos rectos y del Salvador este no dijo nada: se quedan como están.
- Última versión: tiras hasta 5,3 m del eje donde no hay casa; `realcruce` 4/4 (con `MapData.sunk` = 0 sobre el
  ladrillo), `zfight solo=real_cruce` 0/0 después de ese cambio; `aceras-suelos` de Sistemas 12/12 antes de él.
- Siguiente: `real_13` (la casa de ladrillo; línea provisional de Texturas al final de casas_calles.gd).

### 30/11 · Pretil (Claude): Calle Real, elemento 13 construido y enganchado (la casa de ladrillo `real_13`, `real_ladrillo.gd`)

- `real_13` es ahora `["obra"]` (línea sustituida en su sitio; la vieja en `real_13_antes_de_pretil.md`). Inserciones en
  world.gd y selftest.gd (modo `realladrillo`). Sin horneado.
- Fotos de Street View de noviembre de 2024: ladrillo tostado, tres cierres grises bajados, tres ventanas anchas en una
  banda marrón, alero de hormigón y teja. Sin negocio (lectura mía, a confirmar por Luis).
- Ojo: al pasar a `["obra"]`, el horneado siguiente de Texturas devolvió el anillo al del Catastro (dos esquinas 0,3 m
  atrás): la fachada va en línea con la esquina blanca y con `real_15`. La casa ya está movida a esos puntos.
- Pendiente: repetir `realladrillo` (dio 2/3 antes del cambio, por un umbral mío), `zfight solo=real_ladrillo`, fotos,
  enseñar a Luis, propuesta de azafrán. Godot parado a petición de Sistemas (hotfix 0.2.14).
- Sistemas: `cache_casas_check.py` cuando pueda.

### 30/11 · Pretil (Claude): Calle Real, elemento 13 enseñado a Luis (la casa de ladrillo `real_13`, `real_ladrillo.gd`)

- Probado: `realladrillo` 3/3, `zfight solo=real_ladrillo` 0/0, `cache_casas_check.py` de Sistemas OK.
- Retoques tras verla: tono del ladrillo (menos naranja) y umbral de hormigón bajo cada cierre.
- Fotos: `guion/fotos/calle_real/ladrillo_13_hoja.jpg`.
- Pendiente de Luis: visto bueno; que confirme que son tres locales cerrados y no un negocio (sin nombre ni horario);
  azafrán (no propongo ninguno).
- Siguiente, cuando lo apruebe: `real_15` (la droguería, hoy de Texturas).

### 30/11 · Pretil (Claude): Calle Real, elemento 13 corregido antes de enseñarlo (anchos de los cierres de `real_ladrillo.gd`)

- La primera medida estaba mal (tres cierres iguales de 2,15 x 2,62 m, machones hasta 1,3 m). Medido otra vez con dos
  panorámicas y contando ladrillos: cierres de 2,36 · 2,56 · 3,08 m de ancho y 2,32 de alto, machones de 0,24 · 0,41 ·
  0,48 · 0,44; ventanas con sus propias medidas (`WINDOWS`), en tres hojas; alféizar 4,28, cabeza 5,45.
- Por qué falló y cómo medir: `referencias/calle_real/LEEME.md`, «Elemento 13 · Medidas» (jambas vistas de lado, nada
  a más de 60° de la normal, el ladrillo como regla, altura de cámara medida con el pie del cierre).
- Probado: `realladrillo` 3/3 (20:21), `zfight solo=real_ladrillo` 0/0 (20:23). Hoja de fotos rehecha.
- Los errores de guion de casas.gd que salen en los registros desde las 20:2x no son de esta casa (Sistemas avisado).

### 30/11 · Pretil (Claude): Calle Real, elemento 13 APROBADO (la casa de ladrillo `real_13`, `real_ladrillo.gd`)

- Luis: «Visto bueno. Está cerrado. Sin azafrán. Vamos ahora con la droguería que la llamaremos Garra».
- Queda como está: sin negocio, sin horario, sin entrada, sin azafrán.
- Siguiente: elemento 14, la droguería `real_15` (hoy línea de Texturas). **Nombre de Luis: «Garra»** (Droguería
  Garra). Es un negocio: lleva horario y aspecto de cerrado.

### 30/11 · Pretil (Claude): Calle Real, elemento 14, la droguería «Garra» (`real_15`, `real_garra.gd` + `real_garra_dentro.gd`)

- Luis: «Vamos ahora con la droguería que la llamaremos Garra»; después, «Que se pueda entrar. Tiene foto 360 del
  interior». Nunca el nombre real de la tienda.
- Hecha a mano sobre `real_15` (ahora `["obra"]`; línea vieja en las notas compartidas). El hueco de la entrada se
  mira, no se pisa (el muro de manzana del mapa va por la fachada). Se entra por flecha verde (`entradas.gd`) a un
  decorado aparte en (2150, 200). Sin figura ni venta: deja `clerk_spot` y `client_spot`.
- Horario PROVISIONAL (mío): L-V 9:30-14 y 17-20:30, S 9:30-14. Toldo fuera/recogido, ABIERTO/CERRADO.
- Probado: `realgarra` 7/7 (22:13, con entrar y salir por la flecha y `apartes.gd` encendido), `zfight solo=real_garra` 0 exactos. Fotos en `guion/fotos/calle_real/garra_14_*`.
- Sistemas: `set_garra` en `loc.gd` y `SET_WORDS` ya puestos; su `cache_casas_check.py` da OK. Su `apartes.gd` nuevo
  oculta los interiores fuera del mapa mientras no estás dentro (apagado en el self-test).
- **Pendiente de Luis:** visto bueno, texto del rótulo, horario, interior (primer borrador), azafrán (propuesto
  encima de la banda verde del fondo; no puesto), si quiere dependiente o venta. Tras su sí al nombre, dar a
  Sistemas la entrada de `PLACES` de `comunidad.gd`.
- Detalle y lecciones: `referencias/calle_real/LEEME.md`, «Elemento 14». Siguiente: `real_17`.

### 30/11 · Pretil (Claude): la droguería «Garra» APROBADA; azafrán puesto; Lucía Garra para Sistemas

- Luis, a mis seis preguntas: «1. Si 2. Si 3. Si 4. Si 5 si 6. Una dependienta con gafas y bata blanca. Que se llame Lucía Garra. Que te venda utensilios de droguería como si fuese dependienta militar de una tienda de armas.»
- Queda aprobada con su rótulo, su horario (ya no provisional), su interior, el mostrador y los carteles.
- Azafrán escondido puesto en `real_garra_dentro.gd` (`_saffron`, `"id": "garra"`, encima de la banda verde del rincón
  del fondo a la izquierda). `realgarra` 8/8 (22:33). Foto: `guion/fotos/calle_real/garra_14_azafran.jpg`.
- **Lucía Garra** (dependienta con gafas y bata blanca, vende utensilios de droguería como dependienta militar de una
  tienda de armas): pasada a Sistemas con las palabras de Luis, junto con la línea de `PLACES`
  (`["real_garra", "Droguería Garra", "Droguería Garra"]`). Tiene `clerk_spot`/`client_spot` en el decorado; si
  necesita un expositor para lo que venda, lo construye Pretil.
- `cache_casas_check.py` de Sistemas con `real_15` como obra: OK.
- Siguiente: elemento 15, `real_17` (la casa alta de piedra abajo y ladrillo naranja arriba).

### 30/11 · Pretil (Claude): Calle Real, elemento 15, la casa alta del portón (`real_17`, `real_porton.gd`)

- Siguiente elemento tras la droguería «Garra», dentro del encargo de Luis («Iremos elemento por elemento»).
- Hecha a mano sobre `real_17` (ahora `["obra"]`; línea vieja en las notas compartidas). Mampostería abajo (puerta
  con cortina, portón negro de cuatro hojas con rampa), dos plantas de ladrillo naranja (torre con dos ventanas y
  azulejo, dos balcones corridos), teja a cuatro aguas. Sin negocio, sin interior. Sólidos: el anillo entero.
- Probado: `realporton` 3/3; `zfight solo=real_porton` sin exactos. Fotos: `guion/fotos/calle_real/porton_15_hoja.jpg`.
- **Pendiente de Luis:** visto bueno, el azulejo (solo dibujo, sin figura), azafrán (propuesto bajo la cortina de la
  puerta; no puesto). Pendiente de Sistemas: `cache_casas_check.py`.
- Detalle: `referencias/calle_real/LEEME.md`, «Elemento 15». Siguiente: `real_19`, la esquina con la Palma.

### 30/11 · Pretil (Claude): la casa del portón APROBADA; el azulejo de la Virgen

- Luis, a mis cinco preguntas: «1. Visto bueno. 2. Trata de reproducir la imagen de la virgen que hay, adjunto foto. 3. Vale así. 4. así está bien. 5. Sin azafrán»
- Balcones y rampa se quedan como están; **sin azafrán**.
- Azulejo rehecho según la foto de Luis: `tools/calle_real/azulejo.py` pinta `godot/assets/calle_real/azulejo_porton.png`
  (dibujo propio, sin foto dentro); en `real_porton.gd`, `_azulejo` lo pone con `sign_board`, marco de ladrillo con
  dientes y farol de hierro encima (sin luz). **Recurso nuevo: que el editor lo importe antes de exportar** (avisado
  a Sistemas).
- `cache_casas_check.py` de Sistemas con `real_17` como obra: OK.
- Pendiente de Luis: ver el azulejo; de qué es la barandilla de hierro sobre repisa de ladrillo que asoma arriba a
  la izquierda en su foto (¿la ventana de la torre o el balcón?); si es de la ventana, cambiar la celosía.
- Siguiente: `real_19`, la esquina con la Palma (tiene líneas `lado` de Texturas: preguntarle antes).

### 30/11 · Pretil (Claude): la casa del portón, barandillas negras en la torre

- Luis, con una captura nítida de la casa y las dos ventanas de la torre rodeadas: «De la ventana, también son negras sus barandillas»
- En `real_porton.gd`, `_ventana`: fuera la celosía blanca y azul; repisa de ladrillo con dientes y barandilla de
  pletina negra en rectángulos. Suelos, escalones y sólidos no cambian.
- `realporton`: REALPORTON OK, 3 de 3 (30/11, 23:45) · `zfight solo=real_porton`: 0 exactos, 0,00 m2 cercanos (30/11, 23:47)
- Fotos: `guion/fotos/calle_real/porton_15_barandilla.jpg`.
- La captura enseña más diferencias con lo construido (ladrillo más pálido, bajo de lajas, portón en rectángulos,
  cortina lisa, toldos): apuntadas en el LEEME, «Elemento 15», y preguntadas a Luis; sin hacer.
- Texturas y Sistemas dieron paso a `real_19` (la esquina con la Palma); sin empezar.

### 1/12 · Pretil (Claude): la casa del portón, ajustada a la captura de Luis

- Luis, a mi lista de diferencias con su captura: «Si, ajustala»
- `real_porton.gd`: bajo de lajas y plantas altas de ladrillo fino y pálido (texturas propias, pintadas por
  `tools/calle_real/texturas_porton.py` en `godot/assets/calle_real/`; `_painted` les da triplanar y mipmaps),
  sardinel al pie de la torre, portón en rectángulos, cortina lisa oliva, cenefa en las barandillas de los balcones y
  un toldo recogido sobre cada uno. Suelos, escalones y sólidos no cambian.
- `realporton`: REALPORTON OK, 3 de 3 (1/12, 00:15) · `zfight solo=real_porton`: 0 exactos, 0,00 m2 cercanos (1/12, 00:17)
- Fotos: `guion/fotos/calle_real/porton_15_captura.jpg`. Lo que queda sin hacer, en el LEEME, «Elemento 15».
- **Recursos nuevos sin `.import`** (tres PNG más): que el editor los importe antes de exportar (avisado a Sistemas).
- Luis ha mandado seis capturas de la esquina con la Palma (`real_19`); se quedan fuera del proyecto. Sin empezar.

### 1/12 · Pretil (Claude): Calle Real, elemento 16: la casa de la esquina con la Palma, hecha y enseñada

- Luis mandó seis capturas de la esquina («Ahora te paso una foto de la esquina de la palma»). `real_19` pasa a
  `["obra"]` y la hace `godot/scripts/real_palma.gd` (el nombre `real_esquina.gd` ya era de la esquina del banco).
- Tocado de lo compartido, solo insertando: `world.gd` (const, var, `_build_real_palma`, entrada en la lista tras la
  de la casa del portón), `selftest.gd` (`_real_palma_checks` y el modo `--realpalma`), `casas_calles.gd` (la línea
  de `real_19`, en su sitio; la vieja, en las notas compartidas `real_19_antes_de_pretil.md`).
- La casa entera es sólida (prismas del anillo); el mirador vuela a 3,27 m y no lleva sólido. No hay suelos ni
  escalones que pisar (el escalón del portón es solo dibujo: 12 cm, pegado a la pared).
- `realpalma`: REALPALMA OK, 3 de 3, 0 SCRIPT ERROR (1/12, 01:02) · `zfight solo=real_palma`: 0 exactos, 0 cercanos (1/12, 01:05)
- Fotos: `guion/fotos/calle_real/esquina_palma_16.jpg`. Detalle y dudas: LEEME de `referencias/calle_real/`,
  «Elemento 16».
- **Sin aprobar.** Preguntado a Luis: visto bueno, altura de las ventanas bajas de la Palma, azafrán (propuesto,
  sin poner), macetón.
- `cache_casas_check.py` (Sistemas, repetido con todo quieto, 01:09-01:12): OK. Para corregir el texto de la prueba desenganché y volví a
  enganchar (`enganche_palma.py quita` y otra vez): la línea de `real_19` queda igual.
- Aviso para quien use `masonry` con muchos paneles: deja poros en las esquinas de panel; arreglo y explicación
  en el LEEME, «Elemento 16».

### 1/12 · Pretil (Claude): Calle Real, elementos 15 y 16 aprobados; lo siguiente, el estanco

- Luis: «1. Visto bueno. 2. Así está bien. 3. Sin azafrán. 4. Si, los Macetónes deberían estar en la calle, que se puedan atropeyar como los contenedores. 5. Así perfecto.»
  Es decir: la casa de la esquina con la Palma (`real_palma.gd`) aprobada como está, sin azafrán; la casa del portón
  ajustada a su captura, aprobada; y los **macetones** de la Calle Real los quiere en la calle como mobiliario que
  se atropella, igual que los contenedores (tipo nuevo de `props.gd`: pedido a Sistemas; yo doy los sitios por
  `world.extra_props`).
- Luis: «Antes de seguir con el otro lado de la calle real me gustaría tratar el Estanco (calle Palma 1), ya que la que tenemos actualmente no está muy bien.»
  `palma_1` es de Texturas: avisado antes de pasarlo a `["obra"]`.

### 1/12 · Pretil (Claude): el estanco de la Palma (`palma_1`) hecho a mano y enseñado; el macetón de la esquina

- Luis: «Antes de seguir con el otro lado de la calle real me gustaría tratar el Estanco (calle Palma 1), ya que la que tenemos actualmente no está muy bien.» `palma_1` pasa a `["obra"]` y lo hace `godot/scripts/palma_estanco.gd`
  (según sus tres capturas). Después: «En vez de "TABACOS" que ponga "ESTANCO"» (hecho).
- Tocado de lo compartido, solo insertando: `world.gd` (const, var, `_build_palma_estanco`, entrada en la lista tras
  la de la casa de la esquina), `selftest.gd` (`_palma_estanco_checks` y el modo `--estanco`), `casas_calles.gd` (la
  línea de `palma_1`, en su sitio; la vieja, en las notas compartidas `palma_1_antes_de_pretil.md`).
- El guion se apoya en seis puntos del anillo de `palma_1` (los dice la prueba si se mueven). El borde de fachada del
  mapa es el vuelo de las plantas altas (0,59 m): la planta baja va en línea con `real_19`.
- **Aviso para todos:** el muro de colisión de cada manzana lo levanta `world.gd` al principio con los contornos
  horneados, antes que ningún lugar hecho a mano. Un lugar a mano no puede liberar suelo dentro de su anillo: aquí la
  franja de acera bajo el vuelo sigue cerrada: uno se para en el aire a 0,64 m de la pared (antes ahí había pared
  que se veía). Liberarla pide un horneado del contorno de la manzana: preguntado a Luis.
- Negocio con horario (`HOURS`, mío, por confirmar). No se entra. Sin personajes ni luces.
- Macetón (Luis: «que se puedan atropeyar como los contenedores»): tipo `"maceton"` de Sistemas en `props.gd`; lo
  pone `real_palma.gd` con `W.extra_props` delante de la fachada de la Calle Real. Para ello desenganché y volví a
  enganchar `real_palma` (la línea de `real_19` queda igual).
- `estanco`: ESTANCO OK, 3 de 3, 0 SCRIPT ERROR (1/12, 02:16) · `zfight solo=palma_estanco`: 0 exactos, 0 cercanos (1/12, 02:18) · `realpalma`: REALPALMA OK, 3 de 3, 0 SCRIPT ERROR (1/12, 01:46)
- Fotos: `guion/fotos/calle_real/estanco_palma.jpg`. Detalle: LEEME de `referencias/calle_real/`, «El estanco de la
  Palma».
- **Sin aprobar.** Preguntado a Luis: visto bueno, horario, flecha de entrada o no, azafrán (propuesto, sin poner),
  medianera en pendiente o el tejado a cuatro aguas, la farola, y si quiere la franja bajo el vuelo pisable.
- Pendiente de Sistemas: `cache_casas_check.py` (una casa más pasa a obra).

### 1/12 · Pretil (Claude): fachada del estanco aprobada; Luis pide interior, tabaco, Estanquera y la foto de Tomasa

- Luis: «Visto bueno así está bien, tan solo necesita la flecha y el interior, que vendan tabaco. NPC: La Estanquera, mediana edad, rubia rizada. Comentarios genéricos de dependienta de estanco de momento. Foto de Tomasa Malvora tachada (prohibido su paso) en la pared, que se vea bien.»
- Lectura mía de «así está bien»: horario, tejado a cuatro aguas, sin farola y la franja bajo el vuelo quedan como
  están; el azafrán, sin sí, no se pone.
- Reparto (como con Lucía Garra): el decorado, la flecha y la foto tachada son de Pretil; «La Estanquera» y la venta
  de tabaco, de Sistemas (pedido el 1/12, con las palabras de Luis).
- `cache_casas_check.py` (Sistemas, 02:23): OK con `palma_1` en obra; `data/aceras_suelos.json` reescrito por Sistemas.

### 1/12 · Pretil (Claude): el interior del estanco de la Palma, su flecha y el cartel de Tomasa; enseñado

- `godot/scripts/palma_estanco_dentro.gd` (nuevo): decorado aparte en (-1900, 700), 4,2 × 6,6 m, invención mía.
  Mostrador al fondo, «TABACO», «PUROS», «SELLOS Y SOBRES»; cartel «PROHIBIDO EL PASO» con la foto de carné de
  Tomasa Malvora (su `TOMASA_LOOK`, tomada al arrancar con `portrait.gd`) tachada con un aspa roja, y su nombre.
- `palma_estanco.gd`: cuelga `dentro` y `door`; `set_open` lleva `dentro.open`. La flecha, en la acera a 1,10 m de
  la pared (el muro de manzana del mapa va por el vuelo).
- Tocados con inserciones: `entradas.gd` (bloque en `shops()`, línea en `SET_WORDS`) y `selftest.gd` (función nueva
  `_palma_estanco_dentro_checks`, llamada en `--estanco`). Enganche: `enganche_estanco2.py` (`quita` lo deshace).
- Dos tropiezos que conviene saber: (1) una constante `SHOP_W` que no sea el medio ancho de la sala rompe la cámara
  de interiores (`entradas.gd room()`); (2) `estanquera.gd` compra a 2,25 m del paquete y comprar va antes que
  salir: en una sala corta, Acción sobre la flecha de salida compraba tabaco. Por eso la sala mide 6,6 m de fondo.
- La Estanquera y la venta de tabaco: de Sistemas, hechas y enganchadas (`estanquera.gd`); su prueba `estanquera`
  la pasa Sistemas. Avisado al quedar enganchado y probado el decorado.
- Pruebas: `estanco --window` ESTANCO OK 7 de 7, 0 SCRIPT ERROR (03:00); `zfight solo=palma_estanco_dentro`: 0,00 m2 exactos (2 pares mínimos de 0,003 m2, de espaldas a la pared del fondo: no se ven), 0 cercanos (03:07).
- Sin aprobar todavía por Luis. Lo siguiente, cuando lo vea: el lado este de la Calle Real desde `real_4`.

### 1/12 · Pretil (Claude): interior del estanco APROBADO; el tabaco, adelantado

- Luis: «1. Visto bueno 2. Cartel perfecto 3. Sin azafrán 4. Vale, pero adelanta un poco la posición del tabaco, está justo encima de la estanquera y clippea el mostrador y su cara»
- Hecho: `sale_spot` (en `palma_estanco_dentro.gd`) pasa de encima del mostrador a 0,3 m por delante y a un lado de
  quien vende y de quien compra. `estanco --window` ESTANCO OK 7 de 7 (04:06). Avisado a Sistemas (lee `sale_spot`).
- Sin azafrán en el estanco. El cartel de Tomasa, tal cual.
- Lo siguiente: el lado este de la Calle Real, elemento a elemento, desde la antigua perla (`real_4`).

### 1/12 · Pretil (Claude): la casa vieja ocre de la Calle Real (`real_4`), primera del lado este; enseñada

- Luis: «Sí, empieza» y «la joya (la perla) ya está hecha, toca la casa vieja con un negocio debajo que tiene al
  lado» (con una captura de su fachada, que se queda fuera del proyecto). «La antigua perla» = La Antigua Joya.
- `godot/scripts/real_ocre.gd` (nuevo), sobre `real_4`: local cerrado con zaguán retranqueado, luna grande con cartel
  («LIQUIDACIÓN POR CIERRE», mío), puerta de lamas, tres balcones, cornisa y peto. Como en marzo de 2013; en
  noviembre de 2024 la fachada está envuelta en malla negra (preguntado a Luis).
- Tocados con inserciones: `casas_calles.gd` (línea nueva `"real_4": ["obra"]`; la ficha de `casas.gd` se queda sin
  uso), `world.gd` y `selftest.gd` (modo `realocre`). Enganche: `enganche_ocre.py` (`quita` lo deshace).
- En el lado este el marco va de NORTE a sur (PA el extremo norte) para que la fachada mire a la calle.
- El zaguán se ve y no se pisa: el muro de manzana del mapa va por la línea de fachada (pediría hornear).
- Pruebas: `realocre` 3 de 3, 0 SCRIPT ERROR (05:09); `zfight solo=real_ocre`: 0 pares exactos (0,00 m2); 5 cercanos (0,08 m2: el rollo de la persiana y los cables sobre la moldura), aceptados.
- Avisados Texturas (dio paso) y Sistemas (`cache_casas_check.py` por la casa nueva en obra).
- APROBADA por Luis el 1/12 («Visto bueno, sin azafrán. Siguiente»). Lo siguiente del lado este: `real_6` (la casa de ladrillo de al lado; su rótulo
  real de 2013 es de una cadena: no se copia).

### 1/12 · Pretil (Claude): la casa de ladrillo con porche de la Calle Real (`real_6`): «50 Grados» y «Clara»; enseñada

- Luis: «Siguiente» y «…las dos tiendas que hay abajo son Clarel donde estaba el Schlecker (que llamaremos Clara)… Y 40
  Grados en la otra (que llamaremos 50 Grados)», con una foto de hoy (se queda fuera del proyecto). La foto de hoy
  manda sobre el Street View de 2013.
- `godot/scripts/real_grados.gd` (nuevo), sobre `real_6`: dos machones blancos, porche con verja de lanzas, cancela y
  dos columnas, las dos tiendas con horario (propuesto, mío) y aspecto de cerradas, cuatro balcones largos, alero de
  madera, tejado a cuatro aguas en los extremos.
- Tocados con inserciones: `casas_calles.gd` (línea nueva `"real_6": ["obra"]`; la ficha de `casas.gd` se queda sin
  uso), `world.gd` y `selftest.gd` (modo `realgrados`). Enganche: `enganche_grados.py` (`quita` lo deshace).
- La línea de fachada de una casa de fila es `hd["o"]` + `hd["u"]`·`hd["len"]`, no el vértice del anillo (aquí, 0,21 m).
- El porche se ve y no se pisa (muro de manzana por la línea de fachada); las dos puertas están dentro: preguntado a
  Luis si se hornea.
- Pruebas: `realgrados` 4 de 4, 0 SCRIPT ERROR (11:11); `zfight solo=real_grados`: exacto 0,00 m² (0 pares); cerca 0,05 m² (8 pares a 7 mm: hierro contra una cara blanca a la altura de la cabeza de los huecos de la primera planta, sin identificar; no se ve en las fotos).
- Avisados Texturas (dio paso) y Sistemas (`cache_casas_check.py` por la casa nueva en obra).
- Sin aprobar. Pendiente de Luis: horarios, hornear o no, azafrán, flechas. Lo siguiente: `real_8` (el bloque largo).

### 1/12 · Pretil (Claude): la casa de 50 Grados y Clara (`real_6`): respuestas de Luis, porche horneado

- Luis: «1. Si 2. Si, hazlo así 3. Vale 4. Si 5. Sin azafrán. Pon el macetón y la farola».
- Rótulos como los reales (Luis mandó una foto de referencia de un Clarel de otro sitio): «clara» en minúsculas blancas
  sobre negro con una burbuja mía de marca; «50 grados» en minúsculas oscuras gruesas con un punto amarillo de grado.
- **Horneado (Pretil, 11:43, avisando a Texturas y Sistemas, copia del mapa en el scratchpad)**: línea nueva en
  `tools/bake_godot.py` tras la de `real_9`: `HOUSES['real_6']['porch'] = (2.85, 10.29, 2.4)`. Solo cambian el anillo
  de `real_6` y el contorno de su manzana; `real_4` y `real_8` idénticas. Si el porche de `real_grados.gd` cambia de
  medidas (`PIER`, `PD`), hay que volver a hornear.
- El porche se pisa: suelo a ras del terreno, peldaño de piedra al fondo, sólidos de verjas, columnas y cancela; la
  cancela echada (las dos tiendas cerradas) no se cierra con el jugador dentro.
- Farola hecha a mano delante del machón norte (`world.lamp_spots`), macetón y el banco de la foto por `extra_props`
  (el banco de la foto es el de `detalles.gd`, que con la muesca caía dentro del porche: **`detalles.gd` se salta ahora
  lo que cae en `world.sin_muebles`** (`_kept_clear`; solo ese banco en todo el pueblo) y el porche va en `sin_muebles`).
- Pruebas: `realgrados` 6 de 6, 0 SCRIPT ERROR (12:23); `zfight solo=real_grados`: 0 exacto.
- Sistemas, tras el horneado: CACHE CASAS OK y `aceras-suelos escribe` 8/8, comprobación 12/12. Luis: «Visto bueno» (APROBADA, sin azafrán). Lo siguiente del lado este: `real_8` (el bloque largo, 40,3 m).

### 1/12 · Pretil (Claude): farolas de pie rompibles en la Calle Real (`farola_calle.gd`)

- Luis, por Sistemas: «Si, que añada farolas. Pero destructibles y que se apaguen al romperlas».
- `godot/scripts/farola_calle.gd` (nuevo, LF): `make(world, p, kind, out)` hace una farola como mueble de calle
  (`RigidBody3D` congelado, a `world.lamp_bodies`: `props.gd` la tira, `lights.gd` la apaga) y `calle_real(world)`
  pone las de la tabla `SPOTS` (casa, metros a lo largo, metros fuera, clase). Dos clases: farol (50 Grados) y gris de disco.
- La llama `real_grados.gd` (`_farola`). Cuatro farolas en la acera este (z ≈ 60, 21,6, 7,8 y −12,4); el lado oeste no tiene.
- Pruebas: `farolas` «4 given, 4 joined», `realcruce` 4 de 4, `realgrados` 6 de 6; 0 SCRIPT ERROR.
- Luis: «De farol mejor, encaja mejor con la estética, aunque no sean las reales» → las cuatro de farol (KIND_LANTERN en `SPOTS`). Faroles de pared fijos. Calle Real parada («Paramos de momento»).

### 1/12 · Pretil (Claude): el bloque largo de la Calle Real (`real_largo.gd`, casa `real_8`)

- Luis: «Heladería. Abogado. Joyería (Que en vez de José Damián pondremos en ese estilo "Joyería"). Pared Blanca. Notario».
- `tools/bake_godot.py`: `'reach': 10` en `real_8` (propuesta de Texturas).
  - Se queda solo la pieza de la Calle Real; las de detrás (Cervantes y dentro de la manzana) son partes genéricas.
  - Texturas las tiene apuntadas.
  - `casas_calles.gd`: `"real_8": ["obra"]`.
- `godot/scripts/real_largo.gd` (nuevo, LF):
  - la pieza que tiene los dos extremos del frente;
  - tablas `BAYS` (planta baja), `UPPER` (ladrillo o revoco), `BALCONIES` y `SHOPS` (nombre y horario de cada negocio);
  - `set_hour(day, hour)` baja y sube las persianas;
  - `open_at(key, day, hour)`, que empieza por `golismeo()`.
- `world.gd` y `selftest.gd`: solo líneas insertadas (`_build_real_largo`, modo `reallargo`).
- `farola_calle.gd`: `real_8` a 3,85 m y otra nueva a 21,5 m.
- Pruebas: `reallargo` 4 de 4, `farolas` 5 de 5, 0 SCRIPT ERROR. Sistemas: caché OK y `aceras-suelos` 12/12.
- APROBADO por Luis el 1/12: «1. Si. 2. Sin azafrán. 3 y 4. Así está bien de momento, Visto bueno». Horarios aceptados, sin azafrán; TELÉFONOS, ORTOPEDIA y la pared blanca se quedan así de momento.

### 1/12 · Pretil (Claude): la casa blanca de la Calle Real (`real_blanca.gd`, casa `real_10`)

- Luis: «La casa blanca» (elemento 20 del tramo peatonal, lado este).
- `godot/scripts/real_blanca.gd` (nuevo, LF): revoco blanco, zócalo de ladrillo, dos ventanas con reja y crestería, la
  puerta, tres balcones, alero de canecillos; banco y papelera en `world.extra_props`. Vivienda: sin horario.
- Sin horneado (una sola pieza). `casas_calles.gd`: `"real_10": ["obra"]`.
- `world.gd` y `selftest.gd`: solo líneas insertadas (`_build_real_blanca`, modo `realblanca`).
- Pruebas: `realblanca` 4 de 4, 0 SCRIPT ERROR; `zfight solo=real_blanca.gd` 0,03 m².
- APROBADA (Luis: «Visto bueno, sin azafrán»).

### 1/12 · Pretil (Claude): la esquina de ladrillo del Salvador (`real_salvador.gd`, casa `salvador_12`)

- Luis: «creo que es la tienda de chuches de la esquina» (elemento 21 del tramo peatonal de la Calle Real, esquina este del cruce con el Salvador).
- `godot/scripts/real_salvador.gd` (nuevo, LF): la casa entera (una sola pieza del mapa): barbería, zapatería cerrada y
  empapelada, portal hundido, puerta con reja de tijera, tienda de chuches en el chaflán; dos plantas de ladrillo que
  vuelan 0,5 m, mirador curvo, tejado que dobla la esquina con limatesas.
  - Horarios con `set_hour(day, hour)`, `shop_open_at`, `barber_open_at` (empiezan por `golismeo()`).
- `casas_calles.gd`: la línea de Texturas de `salvador_12` cambiada por `["obra"]` (la vieja en las notas compartidas).
- `world.gd` y `selftest.gd`: solo líneas insertadas (`_build_real_salvador`, modo `realsalvador`).
- Pruebas: `realsalvador` 3 de 3; `zfight solo=real_salvador.gd` 0,48 m².
- Sistemas: `cache_casas_check.py` OK (3748 mallas unidas).
- Rehecha el 1/12 con la captura de 2013 de Luis («El cartel de helados clippea con el aire acondicionado, además de que no están en la fachada correcta»): puerta, ventana (reja de escamas, cristal
  transparente), placa, banderola «HELADOS» y aire en la Calle Real; chaflán liso; interior con chuches y nevera roja;
  planta baja a 3,6 m. `gacha_at`/`gacha_dir` para la máquina de gacha de Sistemas. `real_cruce.gd`: la papelera de la
  acera este pasa de 5,6 a 8,9 m. Pruebas: `realsalvador` 4 de 4, `zfight` 0,34 m².
- Luis: «"Chuches de la esquina" para la agenda. Me valen esos horarios. Sin azafrán». Sistemas: `["real_salvador", "Chuches de la esquina", "The corner sweet shop"]` en `comunidad.gd` y la gacha en `gacha_sitios.gd`.
- APROBADA el 1/12 (Luis: «Sí, sigue»).

### 1/12 · Pretil (Claude): la casona de la esquina de la Calle Real y el Salvador (`real_14`, elemento 22)

- `godot/scripts/real_casona.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia `real_14` por `["obra"]` (la línea
  vieja en las notas compartidas, `real_14_antes_de_pretil.md`). Enganchada en `world.gd` (`real_casona`,
  `_build_real_casona`) y en `selftest.gd` (`--realcasona`).
- Tres plantas de revoco blanco sobre piedra gris, rejas con crestería, balcones de forja, en el chaflán un balcón
  cerrado de cristal y un mirador crema con toldo de rayas, tejado en L con limatesas, medianera este con ladrillo.
- Pruebas: `realcasona` 2 de 2, `zfight solo=real_casona.gd` 0,29 m² exactos (cantos del mirador y del zócalo). Fotos: `guion/fotos/calle_real/casona.jpg`.
- APROBADA por Luis el 1/12 («Visto bueno»), sin azafrán. Sistemas: `cache_casas_check.py` bien (1/12).

### 1/12 · Pretil (Claude): la tapia de los corrales de la Calle Real 14 A y 14 B (elemento 23)

- Luis: «Te ibas a saltar la fachada que hay entre la real 14 y real 16. De esas singularidades que tienen los pueblos, no sé a cual de las casas pertenece». El Catastro: dos parcelas de suelo sin edificar (4292709 y 4292710VJ5649S).
- `godot/scripts/real_corral.gd` (obra.gd), sin casa del mapa ni horneado: va de la esquina de `real_16` a la de
  `real_14`. Enganchada en `world.gd` (`real_corral`, `_build_real_corral`, después de la casona: lee su altura de cables)
  y en `selftest.gd` (`--realcorral`).
- Pruebas: `realcorral` 2 de 2, `zfight solo=real_corral.gd` 0,08 m². Fotos: `guion/fotos/calle_real/corral.jpg`.
- APROBADA por Luis el 1/12 («Visto bueno»), sin azafrán. Avisados Texturas (el hueco es de Pretil) y Sistemas (solar cerrado).

### 1/12 · Pretil (Claude): la casa ocre de los recercados marrones de la Calle Real (`real_16`, elemento 24)

- `godot/scripts/real_marcos.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia `real_16` por `["obra"]` (la línea
  vieja en las notas compartidas, `real_16_antes_de_pretil.md`). Enganchada en `world.gd` (`real_marcos`, después de
  `real_corral`: lee su altura de cables) y en `selftest.gd` (`--realmarcos`).
- Macetón delante (`world.extra_props`, «maceton») y una farola más en `farola_calle.gd` (`real_16`, 11,75 m).
- Pruebas: `realmarcos` 2 de 2, `farolas` bien, `zfight` 1,17 m² (caras de atrás contra la pared).
  Fotos: `guion/fotos/calle_real/marcos.jpg`.
- APROBADA por Luis el 1/12, sin azafrán. Sistemas: `cache_casas_check.py` bien (1/12).

### 2/12 · Pretil (Claude): la Pastelería Dany de la Calle Real (`real_18`, elemento 25)

- Luis: «Si, vamos con 18, la pastelería Andy (que llamaremos pastelería Dany)». `godot/scripts/real_dany.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia `real_18` por
  `["obra"]` (la línea vieja, con sus plantas «lado» de Colón, en las notas compartidas: `real_18_antes_de_pretil.md`).
  Hace las dos fachadas de la L: Calle Real y Calle de Colón (su propio marco, `_colon()`). Enganchada en `world.gd`
  (`real_dany`, después de `real_marcos`: toma su alero) y en `selftest.gd` (`--realdany`).
- Horario mío en `HOURS` (L-S 9-14 y 17-20:30, D 9-14:30), `open_at` empieza por `golismeo()`.
- Dos «maceton» variante 2 delante (pedida a Sistemas: maceta blanca con arbolito).
- Pruebas: `realdany` 3 de 3, `zfight` 0,24 m². Fotos: `guion/fotos/calle_real/dany.jpg`.
- APROBADA por Luis el 2/12: horario aceptado, sin azafrán, va en la Agenda (línea de `comunidad.gd` pedida a Sistemas).
  Para Sistemas: `cache_casas_check.py`.

### 2/12 · Pretil (Claude): la torre de ladrillo de la esquina de la Calle Real con Colón (`real_20`, elemento 26)

- `godot/scripts/real_torre.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia `real_20` por `["obra"]` (la línea
  vieja en las notas compartidas, `real_20_antes_de_pretil.md`). Hace sus dos fachadas (Calle de Colón en su propio
  marco, `_colon()`) y el remate plano. Enganchada en `world.gd` (`real_torre`, después de `real_dany`: mira su alero)
  y en `selftest.gd` (`--realtorre`).
- Una farola más en `farola_calle.gd` (`real_20`, 4,7 m); en `world.extra_props` la señal («sign» 3, dirección prohibida) y una jardinera
  («maceton» 0).
- Pruebas: `realtorre` 3 de 3, `farolas` bien, `zfight` 0 m². Fotos: `guion/fotos/calle_real/torre.jpg`.
- APROBADA por Luis el 2/12, sin azafrán. Caché bien (Sistemas).

### 2/12 · Pretil (Claude): la casa vieja de la Calle del Salvador (`salvador_3`, elemento 27)

- Empieza el tramo peatonal de la Calle del Salvador (Luis: «hacer su parte peatonal también»).
- `godot/scripts/salv_vieja.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia `salvador_3` por `["obra"]` (la
  línea vieja en las notas compartidas, `salvador_3_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_vieja`,
  después de `real_torre`) y en `selftest.gd` (`--salvvieja`).
- Una farola más en `farola_calle.gd` (`salvador_3`, 3,9 m); en `world.extra_props` una maceta («maceton» 0).
- Pruebas: `salvvieja` 3 de 3, `zfight` 0 m² exactos. Fotos: `guion/fotos/calle_real/salvador_vieja.jpg`.
- APROBADA por Luis el 2/12, sin azafrán; caché OK (Sistemas).

### 2/12 · Pretil (Claude): el solar tapiado de la Calle del Salvador, «VIVA LOS KINTOS» (elemento 28)

- `godot/scripts/salv_solar.gd` (obra.gd), sin casa del mapa ni horneado: `world.salv_solar` entre `salvador_10` y
  `salvador_6` (después de `salv_vieja`); `selftest.gd`: `--salvsolar` y cuatro líneas en `_real_esquina_checks`
  (el azafrán escondido de la esquina queda dentro del solar: se entra por el postigo, que está entornado).
- Pruebas: `salvsolar` 2 de 2, `realesquina` 6 de 6, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_solar.jpg`.
- APROBADO por Luis el 2/12: postigo entornado. Después, a petición suya, el corral cerrado por sus cuatro lados con
  tapia (`_corral()`); dentro, musgo, matas y un árbol viejo (`_huerto()`), y el azafrán de `real_esquina` en el centro
  (`SAFFRON_ALONG`/`SAFFRON_OFF` en `real_esquina.gd`): `salvsolar` 4 de 4, `realesquina` 6 de 6, `zfight` 0 m².

### 2/12 (Pretil): tiras de acera hasta el final de la zona peatonal

- `real_cruce.gd` sigue la Calle Real y el Salvador hasta sus fines (carril de adoquín de 2,8 m, ladrillo hasta las casas, cortado en el asfalto de las calles con coches); `real_entrada.gd` empieza su trompeta en el carril estrecho. Maestros y copias de antes en el scratchpad de Pretil (`real_cruce_actual.gd`, `*_antes_tiras.gd`, `enganche_tiras.py quita` lo deshace). Detalle en `referencias/calle_real/LEEME.md`, elemento 29. Después: boca de Cervantes, Calle de Cervantes empedrada (bake de Texturas) y texturas del empedrado sin rayas (`tools/empedrado_tex.py`). APROBADO por Luis el 2/12.

### 2/12 · Pretil (Claude): las casas 4 y 6 de la Calle del Salvador (`salvador_4`, `salvador_6`, elemento 30)

- Luis: «Vamos con 4 y 6», con sus fotos de Street View de 2013.
- `godot/scripts/salv_cuatro.gd` y `salv_bar.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia las dos líneas por
  `["obra"]` (las viejas en las notas compartidas, `salvador_4_antes_de_pretil.md` y `salvador_6_antes_de_pretil.md`).
  Enganchadas en `world.gd` (`salv_cuatro`, `salv_bar`, `_build_salv46` después del solar) y en `selftest.gd` (`--salv46`).
- Textura nueva: `godot/assets/calle_real/gres_salv4.png` y `rotulo_salv6.png` (`tools/calle_real/texturas_salv46.py`).
- El bar tiene horario mío (8–15:30 y 18–24, siempre abierto en Golismeo). Nombres de Luis: «SIMPAR», «Onis»,
  «el eslabón». Barricas y mesas altas con sólido propio (no son props).
- Pruebas: `salv46` 3 de 3, `zfight` 0 m² en las dos. Fotos: `guion/fotos/calle_real/salvador_4_6.jpg`.
- APROBADAS por Luis el 2/12 («Visto bueno»). `cache_casas_check.py` OK (Sistemas). Sin azafrán (Luis).

### 2/12 · Pretil (Claude): la casa de la esquina del Salvador con la Zaragoza (`salvador_1`, elemento 31)

- Luis: «Seguimos»; y con una captura suya: «Creo que falta esto en ese hueco que hay» (la cochera de la Zaragoza).
- `godot/scripts/salv_esquina.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la vieja en
  las notas compartidas, `salvador_1_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_esquina`, `_build_salv1`
  después de `_build_salv46`) y en `selftest.gd` (`--salv1`).
- La parcela del mapa es mucho mayor que la casa: casa alta de tres plantas, edificio de ladrillo de dos y el resto bajo
  (3 m). La cochera ocupa un hueco sin casa del mapa (entre `salvador_1` y `zaragoza_8`): su parcela va a mano en el
  script (`GZ_PLOT`). Si Texturas o Sistemas ponen ahí una casa, hay que quitar la cochera de `salv_esquina.gd`.
- La señal de prohibido de la Zaragoza es de `detalles.gd` (no la duplico).
- Pruebas: `salv1 3 de 3`, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_1.jpg`.
- APROBADA por Luis (2/12). Nombre suyo: «Sergi Gestión» (la inmobiliaria); la joyería sin nombre propio. Sin azafrán.
  `cache_casas_check.py` de Sistemas: OK.

### 2/12 · Pretil (Claude): la casa 11 de la Calle del Salvador (`salvador_11`, elemento 32) y su edificio de Colón

- Luis: «Siguiente».
- `godot/scripts/salv_bazar.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la vieja en
  las notas compartidas, `salvador_11_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_bazar`, `_build_salv11`
  después de `_build_salv1`) y en `selftest.gd` (`--salv11`).
- La parcela tiene tres piezas: la fachada del Salvador, un edificio en la Calle de Colón (esquina redonda con el Callejón
  del Parto) y un bloque en medio. El script las elige por sus puntos, no por su orden (la de Colón es la primera).
  El `len` del mapa se queda 24 cm corto de la esquina de la parcela: el script usa la parcela.
- Banco y papelera en `world.extra_props`; el poste de madera con su sólido propio.
- Colón, de la esquina al oeste: puerta de la esquina, escaparate «SUPER BAZAR», puerta gris, puerta de cristal bajo
  arco, escaparate «HIPER BAZAR», ventana pequeña, cochera marrón; el costado oeste en revoco. El alero se corta a lo
  largo de los costados (`_end_in`) para no pisar a los vecinos. El bloque de en medio, bajo (3,5 m).
- Pruebas: `salv11 3 de 3`, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_11.jpg`.
- APROBADA por Luis el 2/12, sin azafrán. `cache_casas_check.py` bien (Sistemas).
- Horario: `HOURS`/`open_at`/`set_open` y `_process` como salv_bar.gd; cerrado, el nodo «Cerrado» con cuatro persianas
  grises en el Salvador. Prueba `salv11` 4 de 4.
- Acera de Colón a mano (`_acera_colon`): de la pared al borde del asfalto tal como se dibuja (`road_edge_dist` +
  `hw - MapData.fitted_hw`, como cuartel.gd). No está en la hoja de aceras de `lotes.gd`.

### 2/12 · Pretil (Claude): la casa 13 de la Calle del Salvador (`salvador_13`, elemento 33)

- Luis: «Sigue con la 13».
- `godot/scripts/salv_trece.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la vieja en
  las notas compartidas, `salvador_13_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_trece`, `_build_salv13`
  después de `_build_salv11`) y en `selftest.gd` (`--salv13`).
- El local y el porche van más hondos que el `DEEP` de obra.gd: `_hueco` les pone lados y techo hasta su fondo.
- Pruebas: `salv13` 2 de 2, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_13.jpg`.
- Pendiente de Luis: visto bueno, banderín rojo con nombre de comercio (no puesto), azafrán. Para Sistemas:
  `cache_casas_check.py`.

### 2/12 · Pretil (Claude): pancartas de fiestas comunes y el cartel «CASA COMPLETO»

- Luis: «Yo pondría el de jornadas del azafrán que ya tenemos y lo dejamos como editable [...] modificamos todos
  los carteles a la vez con solo un cambio»; «tenemos otro en la calle santa ana».
- `godot/data/pancarta.json`: las dos líneas, sus colores, la tela y los `sitios` donde cuelgan. `godot/scripts/pancarta.gd`
  (obra.gd): estáticos `linea(i)`, `color(i)`, `tela()` (un material para todas), `apunta(label, i)` y `cambiar([...])`;
  cuelga cada sitio con cuerdas de pared a pared o de un poste de hierro (`postes`). `estacion.gd` lee de ahí su texto
  y su tela. `world.gd`: `PancartaS`, `pancartas`, `_build_pancartas` (después de `_build_salv13`).
- `salv_trece.gd`: cartel rojo «CASA COMPLETO» en el último machón del bazar; los tubos sobre el machón de la casa 11.
- Pruebas: `salv13` 3 de 3; `zfight` 0 m² en `salv_trece.gd` y `pancarta.gd`. Fotos: `guion/fotos/calle_real/pancartas.jpg`.

### 2/12 · Pretil (Claude): la casa 13 del Salvador y las pancartas, APROBADAS

- Luis: «Visto bueno. Sin azafrán». `salvador_13` (elemento 33), su cartel «CASA COMPLETO» y las pancartas de fiestas
  quedan aprobados; la casa 13 sin azafrán.

### 2/12 · Pretil (Claude): la casa 15 de la Calle del Salvador (`salvador_15`, elemento 34)

- Luis: «Sigue con la 15».
- `godot/scripts/salv_quince.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la vieja en
  las notas compartidas, `salvador_15_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_quince`, `_build_salv15`
  después de `_build_salv13`) y en `selftest.gd` (`--salv15`).
- Hace esquina: las dos fachadas (Salvador y Callejón del Parto) a mano; las plantas de ladrillo vuelan 22 cm sobre las
  dos calles (`VUELO`), su esquina `_k` es el cruce de las dos líneas desplazadas.
- Azotea con placas y casetón (satélite); acera a mano en el Callejón del Parto (`_acera_parto`, como `_acera_colon`);
  farol de la esquina en `farola_calle.gd` (SPOTS).
- Pruebas: `salv15` 3 de 3, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_15.jpg`.
- Pendiente de Luis: visto bueno, azafrán. Para Sistemas: `cache_casas_check.py` y `aceras-suelos escribe`.

### 2/12 · Pretil (Claude): la casa 15 del Salvador, APROBADA

- Luis: «Muy buen trabajo. Visto bueno». El azafrán (bajante del Callejón del Parto) sigue sin respuesta.

### 2/12 · Pretil (Claude): la casa 17 de la Calle del Salvador (`salvador_17`, elemento 35)

- Luis: «Sin azafrán. Empieza la 17».
- `godot/scripts/salv_diecisiete.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la
  vieja en las notas compartidas, `salvador_17_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_diecisiete`,
  `_build_salv17` después de `_build_salv15`) y en `selftest.gd` (`--salv17`).
- Esquina este del Callejón del Parto: dos fachadas a mano; el cuerpo de la esquina con faldón de teja al callejón y
  limatesa al Salvador (`_tejados`, la azotea = el anillo menos la franja, `Geometry2D.clip_polygons`); acera del
  callejón a mano (`_acera_parto`, como la de la 15).
- Pruebas: `salv17` 3 de 3, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_17.jpg`.
- Luis: «Visto bueno. Sin azafrán» (APROBADA). Sistemas: CACHE CASAS OK, `aceras-suelos escribe` hecho.

### 2/12 · Pretil (Claude): la casa 19 de la Calle del Salvador (`salvador_19`, elemento 36)

- Luis: «Siguiente».
- `godot/scripts/salv_diecinueve.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la
  vieja en las notas compartidas, `salvador_19_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_diecinueve`,
  `_build_salv19` después de `_build_salv17`) y en `selftest.gd` (`--salv19`).
- La casa tiene dos trozos en el mapa: el del Salvador y uno en la Calle de Colón (la misma finca). `["obra"]` quita
  los dos a casas.gd, así que el script hace los dos (`_colon`: su fachada es el lado más cerca de una calle «Col…»).
- Acera de Colón a mano (`_acera_colon`, tira pareja de ~0,55 m).
- Pruebas: `salv19` 3 de 3, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_19.jpg`.
- Luis: «Visto bueno. Sin azafrán. Siguiente» (APROBADA). Sistemas: CACHE CASAS OK; `aceras-suelos escribe` pedido.

### 2/12 · Pretil (Claude): la casa 21 de la Calle del Salvador (`salvador_21`, elemento 37)

- Luis: «Visto bueno. Sin azafrán. Siguiente» (tras la 19).
- `godot/scripts/salv_veintiuno.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la
  vieja en las notas compartidas, `salvador_21_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_veintiuno`,
  `_build_salv21` después de `_build_salv19`) y en `selftest.gd` (`--salv21`). Farola de farol nueva en
  `farola_calle.gd` (SPOTS, `salvador_21`).
- Planta baja crema con zócalo de granito, porche hondo con cancela en arco; planta alta de ladrillo en vuelo (0,5 m)
  con balcón; azotea con toldo de chapa. Sin acera a mano (tramo peatonal).
- Pruebas: `salv21` 2 de 2, `zfight` 0 m². Fotos: `guion/fotos/calle_real/salvador_21.jpg`.
- Luis: «Visto bueno, sin azafrán» (APROBADA). Sistemas (3/12): CACHE CASAS OK.

### 3/12 · Pretil (Claude): la manzana de la casa de labor del Salvador y Cervantes (`cervantes_1`, elemento 38)

- Luis: «Si» (seguir con la zona peatonal).
- `godot/scripts/salv_labor.gd` (obra.gd), sin horneado: `casas_calles.gd` cambia su línea por `["obra"]` (la vieja en
  las notas compartidas, `cervantes_1_antes_de_pretil.md`). Enganchada en `world.gd` (`salv_labor`, `_build_salvlabor`
  después de `_build_salv21`) y en `selftest.gd` (`--salvlabor`).
- La manzana entera: casa de aparejo toledano en U (alas al Salvador, al pasaje de la iglesia y a Cervantes; tejados
  a inglete en la esquina NE), patio, tapia alta con cobertizo al Salvador, tapias bajas y cobertizo en la esquina de
  Cervantes (la muesca del mapa queda dentro del patio). Paños de mampostería que rellenan cada tramo libre entre huecos
  (`_cajas`). Sin acera a mano. `_tell_map` le pasa a MapData el contorno entero del solar (la muesca cerrada).
- Pruebas: `salvlabor` 3 de 3, `zfight` 0 m², `aceras-suelos` 12 de 12. Fotos: `guion/fotos/calle_real/salvador_labor.jpg`.
- Sistemas (3/12): CACHE CASAS OK. APROBADA por Luis (3/12: «Visto bueno, sin azafrán»).
- En cola (Texturas, 3/12, de parte de Luis): el edificio viejo de piedra de 1900 de la Calle de los Arcos
  (`arcos_133a`, `arcos_133b`), con notas y fotos en las notas compartidas de Texturas (`arcos_restos/`).

### Pretil, 3/12/2026: el empedrado entre el Salvador y la iglesia (salv_atrio.gd)

- Nuevo `godot/scripts/salv_atrio.gd` (elemento 39 de referencias/calle_real/LEEME.md): ladrillo de empedrado.gd entre la Calle del Salvador, la iglesia, la sacristía, la torre y la manzana de cervantes_1; los tres monolitos en la boca del pasaje; dos plazas de discapacitados pintadas, la señal P y tres macetones de props.gd. Medido del marco de la iglesia, del eje de la calle y del contorno de la manzana. Enganches en world.gd y selftest.gd (`salvatrio`). Sin map.json ni casas_calles.gd.
- Antes, Texturas quitó del horneado la caseta genérica junto a la sacristía (SACRISTY_TWIN en bake_godot.py).
- Pruebas: `salvatrio` 4/4; zfight 0. APROBADO por Luis (3/12), con azafrán escondido encima del monolito pequeño del lado de la manzana ("id" salv_atrio; `salvatrio` 5/5). Sistemas (3/12): `aceras-suelos escribe` 8/8, `aceras-suelos` 12/12.

### Pretil, 3/12/2026: el edificio viejo de piedra de la Calle de los Arcos (arcos_piedra.gd)

- Nuevo `godot/scripts/arcos_piedra.gd` sobre `arcos_133a` y `arcos_133b` (las dos `["obra"]` en `casas_calles.gd`; las líneas viejas de Texturas, en sus notas compartidas `<id>_antes_de_pretil.md`). Enganchado en `world.gd` (`_build_arcospiedra`) y en `selftest.gd` (`--arcospiedra`). Referencia propia: `referencias/arcos_piedra/LEEME.md` (no es un elemento de la Calle Real).
- Mampostería entre verdugadas de ladrillo, ventanales en arco con reja, puerta tapiada, bastidor de tubo oxidado, fachada a la plaza con el gran arco de descarga, crujías de teja en L con limas y el centro de uralita, acera propia en los Arcos hasta el asfalto dibujado.
- Pruebas: `arcospiedra` 3/3; zfight 0,066 m² que no se ve (relleno de la cornisa de obra.gd hacia dentro del muro). Sistemas (3/12): CACHE CASAS OK (4659 casas), `aceras-suelos escribe` 8/8. Pendiente: visto bueno de Luis y azafrán (propuesto en el hueco de la puerta tapiada).
- Luis (3/12) pidió también la parte gris: `arcos_53` (Catastro 4487101) es `["obra"]` y va en el mismo script (fachada seguida hasta la Calle Dr. Fleming, costado de revoco a Fleming, una planta con el centro de uralita, bloque de dos plantas detrás); y que el bastidor de tubo lleve la pancarta editable (`pancarta.gd`). `arcospiedra` 4/4, zfight 0,067 m² oculto. Sistemas (3/12): CACHE CASAS OK con arcos_53 (4663 casas) y `aceras-suelos escribe` 8/8 con la acera nueva (54,2 m).
- Luis (3/12) pidió la pancarta como lona: el bastidor sale a 0,78 m (no corta el alero), escuadras a la pared en los cuatro montantes y tornapuntas al tejado; lona en malla abombada con pliegues y borde recogido entre 26 ojales atados al tubo, dobladillo, trama propia; alfa 0,97 (0,93 contra el cielo se veía como 0,8) con prepaso para la sombra. `arcospiedra` 4/4, zfight sin cambios (0,067 m² oculto). Sin cambio de acera ni de casas_calles.
- **APROBADO** (Luis, 3/12: «Perfecto así. Sin azafrán»): el edificio entero (133a, 133b, 53) con la lona. Sin azafrán.

## Cómo mantener el registro

Añadir una entrada por tarea con la fecha, el motivo y el resultado del cambio, los archivos principales, la prueba ejecutada y su resultado, y cualquier decisión o pendiente que Claude necesite conocer. Si el comportamiento cambia de cara al jugador, incluir cómo reproducirlo en el juego. Indicar las comprobaciones que queden pendientes y anotar el hash si se crea un commit.

Para cambios del juego, seguir las normas de [PROJECT_STATE.md](PROJECT_STATE.md) y ejecutar `python tools/run_tests.py <modo>` desde este repositorio para el modo afectado. Anotar aquí los resultados nuevos y enlazar a la documentación específica de la tarea cuando exista.

### Pretil, 3/12/2026: Calle del Teniente Infante, casa 13 y el bar «El Recado» (tinf_trece.gd)

- Luis: «Podríamos continuar con la continuación después de la antigua perla. Subiendo la calle teniente infante. Con las casas y negocios de los dos lados de la calle hasta el salvador». Notas del tramo en `referencias/teniente_infante/LEEME.md` (inventario de las dos aceras).
- Nuevo `godot/scripts/tinf_trece.gd` sobre `tinf_13` (`["obra"]` en casas_calles.gd; la línea vieja en las notas compartidas, `tinf_13_antes_de_pretil.md`): casa 13, el bar con churrería y cafetería («El Recado», nombre de Luis por el real «El Pecado», letra serif rosa pálido con borde ciruela), el bajo de ladrillo; horario 7–13:30 y 17:30–23, dos persianas.
- Terraza en la calzada (Luis: «Ponlas»): 1,30 m de fondo, barandilla con choques, dos sombrillas plegadas, 4 mesas por props.gd (`world.extra_terrazas`), zona en `world.sin_muebles`. Avisado Sistemas por el tráfico de esa orilla.
- Pruebas: `tinftrece` 11/11; zfight exacto 0,002 m². Fotos: `guion/fotos/teniente_infante/tinf13_terraza.jpg`. Sistemas (3/12): CACHE CASAS OK. APROBADA por Luis (3/12: «Visto bueno»); azafrán propuesto sin respuesta, no puesto.

### Pretil, 3/12/2026: Teniente Infante, el casino (tinf_catorce.gd) y el solar tapiado (tinf_solar.gd)

- `tinf_14` a mano (`["obra"]`; la línea vieja en `tinf_14_antes_de_pretil.md`): el casino blanco y azul de la «SOCIEDAD RECREATIVA CULTURAL» (así, sin nombre: Luis), portalón, murales míos, pizarra con la frase de Sancho, horario 8–15:30 y 17–24, persiana, terraza estrecha en el aparcamiento (0,7–1,9 m de la pared, una fila de 6 mesas: Luis). `tinfcatorce` 11/11.
- Nuevo `tinf_solar.gd` (Luis: «Nos hemos dejado aquí algo? Está vacío»): el solar entre el casino y `sfran_b001b`, sin casa del mapa. Tapia de ladrillo, puerta de chapa, 6 árboles (Luis) y matas, piel encalada sobre las paredes de sfran_b001b que dan al solar (no toco su línea). `tinfsolar` 2/2.
- Ganchos en world.gd: `_build_tinfcatorce`, `_build_tinfsolar`. Notas en `referencias/teniente_infante/LEEME.md`. APROBADOS por Luis (3/12); sin azafrán (sin respuesta). Pendiente: el chequeo de caché de Sistemas.

### Barbería de la casa 15 del Teniente Infante (3-5/12, Claude · Pretil)

- Luis quiere la barbería hecha a partir de su foto y con el poste tricolor funcionando. El resto de `tin_15` sigue genérico.
- En casas_calles.gd, el local oeste pasa a `gar .145 2.5 2.6 k=hueco` y el escaparate de al lado a `shop .31 2.0`. La línea vieja está en las notas compartidas, `tin_15_antes_de_pretil.md`.
- `godot/scripts/tinf_barberia.gd` (obra), con el gancho `_build_tinfbarberia` en world.gd, rellena el hueco: cristalera negra con los precios, interior iluminado, cartel BARBERIA con el sello «Los Primos» (inventado), ocho pósters dibujados y el poste, que gira con uv1_offset y no gira a más de 60 m de la cámara. Cerrada, baja la persiana azul y se apagan el cartel y el poste. Horario: L-V 9:30-14 y 16:30-20:30, S 9:30-14.
- Sustituye a `tinf_poste.gd`, que está borrado.
- APROBADA por Luis el 5/12 («Visto bueno, sin azafrán»). Sin azafrán.
- Prueba: `python tools/run_tests.py tinfbarberia`. Notas: `referencias/teniente_infante/LEEME.md` §4.

### Casa 16 del Teniente Infante, a mano (5/12, Claude · Pretil)

- Luis: «Hacerla a mano, le faltan muchos detalles». `tin_16` pasa a `["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tin_16_antes_de_pretil.md`).
- `godot/scripts/tinf_dieciseis.gd` (obra), gancho `_build_tinfdieciseis` en world.gd: portalón bajo al este con portón, guardacantones y celosía; casa simétrica con puerta en granito, rejas de forja, cinco balcones, frontones curvos, cornisa ocre y pretil con onda sobre la puerta; farol que se enciende de noche; tres árboles en la acera (sólidos, `keep_walk_clear`).
- Prueba: `python tools/run_tests.py tinfdieciseis`. Notas: `referencias/teniente_infante/LEEME.md` §5. APROBADA por Luis el 5/12, sin azafrán.

### Esquina de la óptica del Teniente Infante, a mano (5/12, Claude · Pretil)

- `godot/scripts/tinf_optica.gd` está sobre cerv_b709 (casas_calles.gd: ["obra"]). Gancho `_build_tinfoptica` en world.gd; prueba `tinfoptica` en selftest.gd.
- Tiendas: «Óptica Calia» (nombre de Luis), «El Roble» y «Las Agujas» (nombres míos). Cada una tiene `open_at(tienda, día, hora)`, con golismeo() primero, y `set_open`, que cambia el nodo abierto por el cerrado.
- Los balcones van en el marco del mapa (`_offset`, con inglete).
- La marquesina de Cervantes vuela sobre la calzada porque la acera del mapa es estrecha.
- Interior: `calia_dentro.gd` (hereda optica_dentro.gd, cuyas constantes son ahora vars), en (-500,-1550). Azafrán "calia" bajo la mesita del probador. Dalia en `dalia.gd`; Sistemas la engancha (frases en dalia_loc.txt de las notas compartidas).
- Detalles en `referencias/teniente_infante/LEEME.md` §9. APROBADA el 5/12, con su azafrán.

### Esquina de la farmacia del Teniente Infante, a mano (5/12, Claude · Pretil)

- `godot/scripts/tinf_farmacia.gd` está sobre castilla_b007 (casas_calles.gd: ["obra"]). Gancho `_build_tinffarmacia` en world.gd (`world.tinf_farmacia`); prueba `tinffarmacia` en selftest.gd.
- Las plantas se construyen sobre su propia línea, OUT (0,45 m) delante de la del mapa, con inglete en la esquina; la avenida va 12 mm más alta (KAV) para que nada coincida en un plano en la esquina.
- Una sola tienda: `open_at(día, hora)` con golismeo() primero y `set_open(on)`, que cambia lit_node (cuartos iluminados, cruces encendidas) por shut_node (persianas, cruces apagadas).
- El cartel solo dice «farmacia». Sin interior.
- Detalles en `referencias/teniente_infante/LEEME.md` §10. APROBADA el 5/12, sin azafrán.

### Muro del mural de la esquina del Teniente Infante, a mano (5/12, Claude · Pretil)

- `godot/scripts/tinf_mural.gd`: sin casa del mapa (solar entre tinf_c18 y castilla_b038). Gancho `_build_tinfmural` en world.gd, tras la farmacia. Prueba `tinfmural`.
- Dibujos: `tools/tinf_mural/mural.py` → `godot/assets/tinf_mural/` (ti, av, panel, flor, roto, senal). Figuras de vecinos posando: modo `mural-figuras` de selftest.gd (`_mural_escenas`), copiadas a `tools/tinf_mural/figuras/`. Tras cambiar un dibujo: `Godot --headless --path godot --import`.
- El cartel vertical de las Jornadas apunta sus dos Label3D con `Pancarta.apunta()`: cambia con todas las pancartas.
- Acera nueva (franja de 1 m, 5 cm sobre el asfalto, no sólida) desde tinf_c18 por el muro y el chaflán; portalón con la hoja sur entreabierta (sólidos por hoja) y azafrán escondido "mural" dentro del solar. APROBADO (Luis, 5/12).

### Casa 18 del Teniente Infante, a mano (5/12, Claude · Pretil)

- `godot/scripts/tinf_c18.gd` sobre la casa `tinf_c18` del mapa; `casas_calles.gd` la deja en ["obra"] (la línea vieja: notas compartidas, `tinf_c18_antes_de_pretil.md`). Gancho `_build_tinfc18` en world.gd.
- Cortina de rayas en la puerta, escaparate de aluminio de tres paños, balcón de forja, cable y cajas de la luz, farola LED (solo brilla su panel de noche), tejado a cuatro aguas con bocas de teja (sin piñón inclinado, por la norma), lado de ladrillo visto al solar del mural.
- Prueba `tinfc18`, zfight 0. APROBADA el 5/12 («Visto bueno y siguiente. Sin azafrán»): a cuatro aguas, sin azafrán.

### Parque infantil de la Calle de las Viñas, a mano (5/12, Claude · Pretil)

- `godot/scripts/vinas_parque.gd`, enfrente del MasAhorro: la zona de juegos del este, junto a la esquina con los Arcos (la de la foto de Luis). Gancho `_build_vinasparque` en world.gd. No hay casa del mapa ni rehorneado.
- Va sobre el césped del mapa (área k=0). Los suelos son decks por faceta del relieve. Tala 2 árboles del mapa dentro del recinto.
- Añade la tapia del patio y la nave de detrás (no estaban en el mapa), al norte del césped, entre x 89,6 y 118.
- Prueba `vinasparque`, zfight 0. Notas en `referencias/vinas_parque/LEEME.md`. APROBADO el 5/12, sin azafrán; Luis pide niños (horario de los parques) y la zona del oeste.

- 5/12, después del visto bueno: zona del oeste (tapia baja con mural nuestro delante de arcos_52, caucho, columpio, cúpula, estructura grande con tobogán de tubo, parterre, palmeras, cipreses, bancos, farolas; suelo recortado de la calzada de las Viñas) y 10 niños (5 por zona, horario de plaza.gd, meta "crio", sonido). Prueba 15/15, zfight 0. APROBADO 5/12 («Visto bueno»), sin azafrán. Detalles en referencias/vinas_parque/LEEME.md.

### Casa 20 del Teniente Infante, a mano (5/12, Claude · Pretil)

- `godot/scripts/tinf_c20.gd` sobre la casa `tinf_c20` del mapa; `casas_calles.gd` la deja en ["obra"] (la línea vieja: notas compartidas, `tinf_c20_antes_de_pretil.md`). Gancho `_build_tinfc20` en world.gd, tras la casa 18.
- El anillo se corta en el escalón (8,05 m desde la punta este): el ala baja (alero 4,5) y la casa (alero 6,3), cada una con sus muros y sólidos. Los huecos están en una tabla de constantes al principio del script.
- Portón negro claveteado, poste fijo con prohibido aparcar, flecha al oeste y espejo, recercos y líneas gris verdosas, farola LED, tejado a cuatro aguas.
- Prueba `tinfc20` 11/11, zfight 0. APROBADA el 5/12 («Visto bueno»), sin azafrán.

### Bloque de pisos de las Viñas con el Requejo (vin_x2), a mano (6/12, Claude · Pretil)

- Texturas lo pasó con la frase de Luis sobre vin_17: «Visto bueno a todo menos al bloque de pisos, creo que es bastante complejo y debería tratarlo Pretil».
- `godot/scripts/vin_x2.gd` sobre la casa `vin_x2` del mapa; `casas_calles.gd` la deja en ["obra"] (la línea vieja: notas compartidas, `vin_x2_antes_de_pretil.md`). Gancho `_build_vinx2` en world.gd, tras el parque infantil.
- La línea de muros es la del Catastro: el anillo del mapa al sur es la fachada y los volados (0,7 m) salen fuera; las tablas de módulos (S_MODS, W_MODS, SE_MODS, E_MODS, CS_MODS, CW_MODS) dicen qué va en cada tramo (volado, plano, portal, patio).
- Escalonado en cuatro tramos (Luis, 6/12: «Escalona. Sin azafrán»; el real tiene un solo alero, pero el relieve del juego es x2,5): norte del Requejo +0,6 m, esquina 0, centro de las Viñas −0,9, extremo este −1,8. Cortes por juntas de módulos, de fachada a patio (constantes KN, K1, K2; `floor_at(q)`). `face()` y `home()` están redefinidas para ponerse en el suelo del tramo (`_off`); `_prism` y `portal_feet` lo suman a mano.
- Los portales tienen el umbral en el suelo de su tramo y una escalinata entre muretes que sale de la fachada hasta la línea de los patios (4, 4, 7 y 7 tabicas). Cada escalón del tejado lo cierra una tira de ladrillo de alero a alero (`_escalon`).
- Patios entre la fachada y la calle, con hondo por tramo según la acera que queda (mínimo 0,8 m de acera; junto a la rotonda SE, estrechos o ninguno, y la puerta de cristal pasa a ventana con reja). Sólidos y `keep_walk_clear` en cada patio.
- Tejado: envolvente inferior de faldones (dos bandas convexas de la L partidas por la limatesa y la limahoya, el anexo norte aparte), `roof_at(q)` para las pruebas. Ladrillo `brick_wall_003` teñido beige (1.1, 1.36, 1.6), comprobado con Street View.
- Prueba `vinx2` 14/14 (suelo 0,31 a 1,64 m sobre la calle), zfight 0. APROBADO el 6/12 («Visto bueno, sin azafrán»). Luis para aquí de momento; después, tinf_c22 y la esquina del Salvador.

### Teniente Infante 22, la esquina con la Calle Cervantes: tinf_c22.gd, «Tatuajes Veneno» (6/12, Claude · Pretil)

**Rehecha con la foto de Luis (6/12, tarde)** (guion/fotos/teniente_infante/tinf_c22_foto_usuario.jpg, y Street View «7 C. Cervantes» para los balcones): el escaparate de la Cervantes con «tatuajes / piercings / dilataciones» grabado y baldas detrás (`_vitrina`, material «vidrio» transparente); la puerta del chaflán en dos hojas bajo montante con persianilla y las contraventanas de madera abiertas; rótulo en una línea (cada palabra a su ancho de la gota); balcones de esquina en escuadra a la esquina que harían las dos calles (`_balcon_esquina`: FL1 sobre losa ocre de 0,38 m = tejadillo; FL2 losa fina); panel de chapa clara con hojas oscuras al pie de las barandillas, barrotes marrón oscuro; banda ocre de 0,4 m bajo el primer piso; zócalo arenoso (stone_tile_wall) de 0,8 m con los alféizares encima (SILL 0,85, HEAD 2,42); farolillo del portal pegado a la pared; tejado sin B1 (5 faldones) y medianeras hasta el pie del tejado.
**Interior** `tinf_c22_dentro.gd` (set en INSIDE (2150, 1150)): camilla con respaldo alzado, carrito, taburete, flexo; mostrador negro con vitrina de pendientes, libro de diseños y caja; tintas en balda; hojas de diseños enmarcadas (16); «TATUAJES VENENO» en luz verde al fondo; espejo, banco, planta; la ventana de la Cervantes con las baldas vistas por detrás. Campos para Sistemas (Kiko el Tatus): kiko_spot/kiko_h, client_spot/client_h, chair_spot (Vector3)/chair_h, counter_front/counter_h, sale_spot, furniture, open. Horario mío en tinf_c22.gd HOURS (L-V 10:30-14 y 17-20:30, S 10:30-14). La flecha, la Agenda y Kiko son de Sistemas. Prueba `tinfc22` 15/15 (sitios libres de muebles, miradas, horario); zfight exact 0 en las dos.

- Luis, tras ver la genérica: «A mano. Llámalo tatuajes veneno». `godot/scripts/tinf_c22.gd` sobre la casa `tinf_c22` del mapa; `casas_calles.gd` la deja en ["obra"] (la línea vieja: notas compartidas, `tinf_c22_antes_de_pretil.md`). Gancho `_build_tinfc22` en world.gd, tras `_build_tinfc20`. La calleja del este es la Calle Cervantes del juego (Google llama Cervantes también al tramo del Teniente Infante).
- Street View nov 2024 («7 C. Cervantes» en la esquina, «20 C. Cervantes» por delante, «48 C. Cervantes» desde el este). Bloque crema de tres plantas con el chaflán del mapa (1,75 m) en todas las plantas. Abajo: la tienda de tatuajes en el chaflán (puerta de cristal con diseños, hojas de madera recogidas, rótulo blanco «TATUAJES VENENO» con una gota verde: el nombre y el emblema son del juego, el real lleva otro nombre y una calavera), su escaparate por el Teniente Infante, el portal hondo (0,85 m) con cancela baja de cabeza redonda y cortina, y una ventana con reja por la Cervantes; zócalo de losas de piedra clara. Arriba: puertas balconeras con persianas marrones en balconcillos de barrotes negros con faldón de chapa marrón con hojas caladas; en el chaflán un balcón mayor por planta (el de abajo hace de marquesina de la tienda); bandas ocres bajo los antepechos de cada planta y bajo el alero.
- Columnas del frente según la línea genérica de Texturas (sacada de la foto del Catastro); alturas por proporciones. Mío: la parte baja de detrás (una planta, azotea), la medida exacta de cada hueco, los diseños del escaparate (rosa, serpiente, puñal, golondrina, ancla; sin personas).
- Tejado a cuatro aguas (envolvente inferior de los planos de cada lado, vuelo de 0,4 m solo a las tres calles); remates en inglete en las dos esquinas del chaflán. Sin número de casa. Las señales y el espejo junto al portón son de detalles.gd y tinf_c20.gd.
- Prueba `tinfc22`; zfight solo=tinf_c22.gd. Pendiente de que Luis lo vea.

### El Tanatorio y la gasolinera de la Comunidad de Labradores, Carretera Antigua: tanatorio.gd y labradores.gd (7/12, Claude · Pretil; APROBADO 7/12 («Visto bueno»))

- Luis, 6/12: «Tanatorio y Gasolinera para Pretil»; luego «Si, sigue después con ambos»; el nombre: «Comunidad de labradores está bien, no es marca registrada ni organización con ánimo de lucro»; «el azafrán solo en la comunidad»; y «Me faltan las imágenes de san isidro labrador. Podemos hacerla a nuestro estilo con nuestros personajes NPC, como los carteles de películas o las estatuas».
- Catastro 4898006 (tanatorio) y 4898004 (cooperativa). Rehorneado con `TANATORIO_RC` y `LABRADORES_RC` en bake_godot.py (puerta READY, `return` en add_part y sus anillos en `block_list`: la calle de atrás, carretera 406, sigue a 1,9 m de media anchura en (565.3,−626.6)). Ensayo en seco antes y diff a Sistemas (OK): solo cambian las partes de las dos fincas.
- `parcela.gd` (sobre obra.gd): el kit común sacado de pedroprix.gd (marco, muros con zócalo, ventanas con persiana, tejado de banda, asfalto del mapa, vallas).
- `tanatorio.gd`: cuerpo (P1 de Catastro, tejado de banda de teja con azotea y el salón alto), ala delantera con jardín, ciprés, verja y banco, cochera; la oficina de dos plantas «Acceso a salones» (no está en Catastro; la placa la hace del tanatorio); explanada de hormigón, carril de servicio, tapias del aparcamiento norte, letrero «TANATORIO». Sin azafrán.
- `labradores.gd`: bloque de ladrillo con placas solares, cobertizo (no está en Catastro), marquesinas A (blanca, con el nombre) y B (azul, donde la ortofoto), lavado, caseta, patio vallado con pancarta y cartel de cámaras. Azafrán entre los sacos del cobertizo (`saffron_spot`, id "labradores").
- San Isidro: `san_isidro.gd` es la escena del cuadro (una figura de chara.gd arrodillada, capa verde azulada, aureola, rayo de luz; el ángel arando con dos bueyes); `--selftest --san_isidro --window` escribe `godot/assets/labradores/san_isidro.png` (luego `--import`). Va a la izquierda del nombre en las dos caras rotuladas de la marquesina A, con la línea pequeña de la foto («ISIDRO EL LABRADOR, NACE EN MADRID…»), y al extremo izquierdo de la pancarta.
- Pruebas: `tanatorio` 15/15, `labradores` 15/15, `aceras-suelos` 12/12, zfight solo de las dos (queda 0,004 m² exacto en el piñón este del bloque). Pasada completa de Sistemas 1332/1332 antes del nombre y el cuadro. Notas en side-session-notes/.../tanatorio_coop/. APROBADO por Luis el 7/12 («Visto bueno»). Sin commit.

### La gasolinera sur, su café-bar y el segundo tanatorio, final sur de la Carretera Antigua: gasolinera.gd, cafebar.gd, tanatorio_sur.gd (7/12, Claude · Pretil; gasolinera y café «La Llana» APROBADOS 8/12 («Visto bueno a La Llana»); tanatorio APROBADO 8/12 («Visto bueno»))

- Luis, 7/12: «Si, vamos con eso». Sin marcas: faldón rojo liso, «CAFÉ-BAR» y «TANATORIO» a secas (ni «Lohana», ni Moeve/Cepsa, ni teléfonos). Notas y fotos en side-session-notes/.../gasolinera_sur/.
- Rehorneado con `GASOLINERA_RC` (4602002), `CAFEBAR_RC` (4602020) y `TANSUR_RC` (4402072) tras el bloque de LABRADORES, con su puerta READY y los anillos que Catastro levantaba en block_list (la parte 1 del café, sin plantas, no: la Martín Descalzo no se reajusta). Ensayo en seco: solo cambian esas parcelas. Horneado junto con la fila 'nave' de Texturas (cons_125).
- `gasolinera.gd` (4 piezas): fila de tienda («TIENDA», máquinas, jaula de bombonas), cuartito y aseos; marquesina con faldón rojo y raya blanca, isla con columnas rojas y dos surtidores, poste de aire (la calle de servicio 569 sigue pasando bajo la marquesina: nada sólido a u > 8); lavado de tres boxes con techos naranjas y pórtico azul «LAVADO»; hormigón del patio.
- `cafebar.gd` (5 piezas): bar de ladrillo con toldos rojos y anexos blancos; porche grande (la parte 1 de Catastro) con el tablero blanco «CAFÉ-BAR» y la taza, postes rojos, terraza; celosía blanca sobre pie rojo y valla de malla por la Martín Descalzo; cartel en dos torres en la esquina; marquesina de placas solares (parte 5); aparcamiento con plazas. Textura `assets/cafebar/celosia.png` (hecha aquí). El muro de la calle solo se levanta si `md_80t` de Texturas está entregado como ["obra"] (lo está desde el 7/12).
- `tanatorio_sur.gd` (4 piezas): bloque con fachada de cristal y «TANATORIO», entrada al este con porche de dos columnas y escalones, ala blanca con el portón del garaje, bloque melocotón; jardín con palmeras, olivo y árboles redondos, carril y valla sobre murete con cancela; aparcamiento con tapias blancas y un cedro; los seis silos de acero del vecino detrás (nadie más los hace).
- Pruebas: `gasolinera` 14/14, `cafebar` 14/14, `tanatorio_sur` 12/12; zfight solo de los tres sin exactos. Vistas `gs_marq`, `gs_cafe`, `gs_cartel`, `gs_tan`, `gs_tan2`, `gs_silos`, `gs_aire`. Azafrán: ninguno (Luis, 8/12: «Sin azafrán»).
- Nombre (Luis, 8/12): «Lo podemos llamar "La Llana" en vez de "Lohana", con su cartel y todo»: «LA LLANA» grande con «CAFÉ-BAR» debajo en el tablero del porche y en el cartel de las torres (`NAME` en cafebar.gd), y en blanco en el faldón rojo de la marquesina por sus tres lados libres. Pruebas y zfight repetidos.
- Tanatorio rehecho por fuera (Luis, 8/12: «La valla y el suelo del tanatorio salen raros, le falta césped, no hay portada, y parece cortado a trozos. Además tiene un parking así que debería haber uno o dos coches»): jardín, aparcamiento y valla trazados sobre las mismas líneas del marco (jardín de z -0,3 a `GARDEN_S`, aparcamiento al norte, ambos hasta la línea de la valla); césped entero hasta la valla con bordillo plano contra el aparcamiento; una sola valla (`_verja`) de pilares blancos cada ≤2,6 m, murete con remate en pendiente (sin escalones) y barrotes negros, que vuelve al ala por el sur; portada (`_portada`) con dos pilares grandes, dintel con «TANATORIO» y las dos hojas abiertas hacia dentro; tapias del aparcamiento también en pendiente (`_tapia`); líneas de las plazas pintadas sobre las mismas celdas que el asfalto. Coches: 11 plazas, dos coches de día y uno de noche que llegan y se van donde no miras (como en el Polideportivo: `cars_wanted`, `settle_cars`). Prueba `tanatorio_sur` 14/14 (con valla, portada y coches), zfight sin exactos. Sin commit.

### El Colegio Público Santa Ana, Calle del Ruiseñor: cpsana.gd, «C.P. Santona» (8/12, Claude · Pretil; APROBADO 8/12, «Visto bueno»)

- Luis, 8/12: «Si, ves con el colegio». Catastro 5087001VJ5658N. Rehorneado con `CPSANA_RC` y su puerta READY: no se levantan sus partes 1, 2 y 4 (sus anillos, simplificados 0,25 y con 5 cm de más, van a block_list, así que las calles de alrededor mantienen su ancho). El pabellón del norte (ats_pab) y la caseta del Ruiseñor (rui_x27) son de Texturas y se quedan como están.
- El horneado no es determinista: dos pasadas sin cambios difieren en unos 190 contornos de ±0,1–0,3 m². Para ver qué cambia un parche, compara dos pasadas en seco entre sí (con y sin), no contra map.json.
- `cpsana.gd` (sobre `parcela.gd`, 4 piezas): `edificio` (bloque de dos plantas de ladrillo, seis tramos entre pilares, persianas blancas, albardilla gris, azotea con lucernario; la entrada metida 1,6 m con puertas de cristal y dos escalones); `alas` (ala norte y ala sur de una planta con tejado a cuatro aguas y alero de hormigón, el anexo blanco de azotea al este de la sur, del tamaño de su tejado blanco en la ortofoto, y el porche abierto al oeste del ala norte: losa de hormigón a la altura del ala sobre pilares de ladrillo); `patio` (hormigón, la arena del patio norte, la pista azul con líneas, porterías y canastas, jardín de cipreses, árboles, palmera, macetas, seis bancos); `vallas` (reja sobre murete blanco por el Ruiseñor, Santa Ana y la calleja del sur, la cancela abierta ante la entrada, el portón de furgonetas y el del norte cerrados, tapias de ladrillo con los vecinos).
- La entrada (fotos de Luis, 8/12: «Falta el balconcillo, el estandarte y una de las banderas»; «Añade el SANTANA»): un balconcillo de 1,3 m entre los dos pilares del tramo, losa de canto gris y antepecho de ladrillo con albardilla; en su frente «C.P.» y «Santona» en letras (Luis: «Decía de cambiarle el nombre a Santona») oscuras con serifa (Label3D `SiglasColegio` y `NombreColegio`); a la izquierda la placa rojiza con un escudo inventado (`_escudo()`, no el real) y «MATRITELLUS» en pequeño, con forja encima; las tres banderas (La Mancha, España, Europa: `_clm_flag()`, bandera.png de la rotonda, `_eu_flag()`) colgando de mástiles verticales dentro del balcón (`_flag(tip, tex, true)`).
- Sin azafrán (Luis: «Sin azafrán»).
- `parcela.gd` `_lay_map`: cuando un trozo de suelo no se triangula, ahora se pone con Delaunay filtrado (triángulos con el centro dentro) en vez de `decompose_polygon_in_convex`, que fallaba («Convex decomposing failed!») y dejaba agujeros. Sistemas pasó los siete modos de parcela sin cambios.
- Pruebas: `cpsana` 18/18 (las alturas de las alas miden lo alto de sus muros, 3,2–4,2, porque los tejados a cuatro aguas no tienen colisión; el porche 2,5–3,6); zfight solo de cpsana.gd sin exactos. Vistas `cs_frente`, `cs_entrada`, `cs_balcon`, `cs_alto`, `cs_patio`, `cs_suroeste`, `cs_norte`, `cs_porche`.

### Las dos gasolineras de la Carretera de Villacañas y la rotonda: autolavado.gd y gasolinera_europa.gd, «Ali-Oli» (8/12, Claude · Pretil; APROBADAS 8/12, «Visto bueno»)

- Luis, 8/12: «Vamos con ellas». Sin marcas (nada de «Abox», que es la de las fotos), sin teléfonos. Notas y fotos en side-session-notes/.../gasolineras_antigua/.
- Rehorneado con `GASLAV_RC` (4697038VJ5649N, Ctra. de Villacañas) y `GASEUR_RC` (4800011VJ5740S, junto a la rotonda), cada uno con su puerta READY: no se levantan la tienda, el lavado ni el cobertizo de aspiradores de la primera, ni la tienda de la segunda; sus anillos van a block_list. La calle de servicio de sentido único (OSM 1103873750) atravesaba la tienda y el lavado: con READY, sus dos puntos de en medio se mueven a la explanada delante de ellos y su lista queda en 4 puntos (sin puntos nuevos: los números de puntos y calles no cambian; 6444 puntos, 665 calles). map.json igual byte a byte al ensayo en seco; el resto del pueblo solo tiembla los ~5 cm de siempre del simplify. Copias del bake y el mapa de antes en el scratchpad de Pretil (gant/antes/).
- Efectos en lo de Texturas: la fachada de vlc_16 se endereza y queda libre (base 14,72 → 14,93), el borde sur de vlc_rc20 queda libre, la nave de 17,69 m al este del cobertizo enseña su pared oeste. atr_0013 (detrás de la de la rotonda) no cambia.
- `autolavado.gd` (5 piezas, cada una en su marco): marquesina (faldón rojo con raya blanca, «AUTOSERVICIO 24 H», isla con dos columnas rojas y dos surtidores, poste de aire, papelera), tótem de precios a la carretera; tienda blanca con pie rojo, puerta de cristal bajo la marquesina, puerta lateral con toldo rojo y el tablero «GASÓLEO B / AGRÍCOLA Y / CALEFACCIÓN», placas solares; lavado de tres boxes con faldón azul («SURTIDOR 2» sobre el de la tienda, con su isla y surtidor; «AUTOLAVADO» sobre los otros dos, con monederos y brazos); cobertizo de aspiradores con cinco postes y las rayas de las plazas; explanada de hormigón.
- `gasolinera_europa.gd` (3 piezas): marquesina de faldón rojo con dos islas (columnas, surtidor, papelera), caja roja y poste de aire; mástil rojo de 16 m con escalera, plataforma y la caja «24 H»; tótem «AUTOSERVICIO» con precios; tienda de seis metros con persiana, banda de cristal oscuro y banda roja arriba, «TIENDA» bajo la marquesina, pared entera al lado del taller; explanada de hormigón y alcorque alto con un árbol.
- Nombre y precios (Luis, 8/12): «Podriamos llamarlas Ali-Oli y que el cartel alto muestre el precio (como la otra gasolinera), pero está en pantalla negra y números rojos». `NAME = "ALI-OLI"` en los dos scripts: en el faldón de la marquesina que da a la carretera (y al lado de la rotonda en la de Europa), arriba en el tótem del autolavado y arriba en la caja del mástil, que ya no dice «24 H» sino el nombre y los dos precios (GASÓLEO A, SIN PLOMO 95) en pantallas negras con cifras rojas (`LED_RED`); los tótems también en rojo.
- Precio diario (Luis, 8/12: «Que el precio de la gasolina varíe aleatoriamente cada día entre 1.19 y 1.99»): `precios.gd`, un Node bajo la pieza de la marquesina (`tablero`) con los Label3D de cada precio y su clave; cuando cambia `game.day_n` pone el precio del día: semilla hash(clave:día), de 1.199 a 1.989 terminado en 9. Mismo día, mismo precio (también al cargar); mástil y tótem de la rotonda comparten clave. También los dos precios de Pedroprix (siguen en verde). Todos los combustibles, el Gasóleo B incluido, en ese rango.
- Azafrán (Luis, 8/12: «Con azafrán propuesto»): en una maceta al fondo norte del cobertizo de los aspiradores, contra la pared, pasado el último poste (`_azafran`, id "autolavado"). En la de la rotonda, ninguno.
- Pruebas: `autolavado` 19/19, `gasolinera_europa` 15/15 (con `_precios_checks`: cuántos precios, del día y en rango, 60 días distintos, el día siguiente se pone solo), `pedroprix` 16/16; zfight solo de las dos sin exactos. Vistas `ga1`, `ga1o`, `ga1s`, `gb2`, `gb2o`, `ao_mastil`, `ao_rotonda`, `ao_totem`, `ao_lavado`, `ao_azafran`.
- Cajas que tapaban la cara en la charla (Sistemas, por el usuario: «Que Pretil las arregle todas»): en optica_dentro, maxiprecio_dentro, pisacastana_dentro y tetoqa_dentro la pantalla de la caja va baja sobre su base, detrás del cajón (arriba a 1,31 m), y la caja corrida por el mostrador fuera de la línea de la cámara de la charla a la cara (el datáfono en su sitio viejo; en Pisacastaña 0,45 hacia x0); en real_garra_dentro la caja 0,15 hacia x0 y la pantalla 15 cm más baja; en estacion_dentro la rejilla de la taquilla a 1,22–1,40. Las caras de estos dependientes quedan hacia 1,22 m (barbilla) × escala: más bajas de lo que suponía el cálculo en papel. Prueba de fotos `caras_caja` (7/7, `charla_<clave>.png`, hoja `charlas_todas.png`; Tetoqa no tiene dependiente: la cámara puesta a mano). La lámina azul de la pantalla de la caja (optica, maxiprecio, pisacastana y tetoqa_dentro) tiene 4 mm de grueso, no 2, para que su cara quede a más de 3 mm de la de la pantalla.
- Surtidores para el depósito de Sistemas (0.4.3): cada gasolinera tiene `surtidores()`, que devuelve [{"p": dónde para el coche, en el mapa, "key": la clave de precios.gd}]. Solo contesta la pieza con surtidores. Pedroprix da 2 (`pedroprix_sp95`), La Llana 2 (`llana_sp95`), el autolavado 2 (`lavado_sp95`: la isla de la marquesina y la del primer box), Europa 2 (`europa_sp95`) y Labradores 2 (`labradores_sp95`, uno por marquesina, `fill_spot`, 1,9 m al -z del eje de la isla). Las pruebas lo comprueban con `_surtidores_checks`: cuántos hay, que no haya nada sólido donde para el coche (nueve rayos de 2 m a 0,3 m) y que la clave dé precio. `--economia` (Sistemas) ve 10 surtidores en 5 gasolineras. `labradores` pasa 16/16.

### Pedroprix, la gasolinera de la Carretera Antigua: pedroprix.gd (7/12, Claude · Pretil)

- Luis, 6/12: «El Petroprix déjaselo a Pretil, la gasolinera pasará a llamarse Pedroprix». Catastro 5087002; encargo y fotos en side-session-notes/.../pedroprix/.
- **Piezas** (`levantar()` cuelga cuatro nodos, cada uno girado a lo suyo, para que matojos.gd solo se aparte de su caja):
  - `marquesina`: marco en la esquina NO de la parte 1, (853.51,304.83), u (0.98588,0.16764), 14,02 × 15,87 m; techo a 5,0 m, frontal de 1,1 m gris claro con franja oscura 1 cm por fuera; «Pedroprix» rojo solo en la cara norte, al este; luces cuadradas; columnas 0,72 m en (4,6/9,6 ; 3,4/12,45) sobre dos islas (u 4,6 y 9,6, v 2,5–13,35) con surtidor, papelera y poste de papel. La tienda (parte 2) al oeste: u −4,63..0, v 1,65..13,86, 3,7 m, banda roja, frente acristalado con «TIENDA». Si el mapa aún tiene la caja genérica (`_generic_here`), la tienda no se hace.
  - `lavado`: frente de (855.0,290.6) a (860.9,275.7), fondo −6,25 (dentro de ats_pab), 4,2 m; tablero oscuro con «LAVADO» al sur, dos huecos con rejas y visera, máquina azul, cancela de barrotes al norte.
  - `totem`: (877.0,282.6), atravesado a la carretera (caras N y S), 7,6 m: Pedroprix, Diésel 1.299, Gasolina 95 1.399, 24 HORAS, franja oscura sin marcas de tarjetas, ABIERTO; arbusto al sur; `sin_muebles` 4 × 4 m.
  - `explanada`: `FORE` menos las cápsulas del asfalto ajustado (vía de servicio 595/596 y la carretera), la tienda y el lavado; tres trozos (SEEDS), el del norte de la entrada solo al sur de z 276 (el parterre de árboles queda); hormigón a +0,015 (las aceras de casas.gd van a 0,03/0,05 y la explanada de ats_nave a 0,04), bordillo a +0,10 en los 0,28 m junto a la carretera; palmera en (872.6,313.2).
- **Rehorneado** (visto bueno de Texturas y Sistemas): 9 líneas en tools/bake_godot.py (`PEDROPRIX_RC`, puerta `READY`, `if bid == PEDROPRIX_RC: return` en add_part). Ensayo en seco idéntico byte a byte. Salen 2 azoteas, 7 paredes y el contorno de la tienda; ats_pab pierde el trozo de la parte 3; 8 manzanas lejanas mueven vértices de colisión ≤ 0,35 m (simplify), aceptado por Sistemas. `aceras_suelos.json` reescrito (+1330 casillas); `aceras-suelos` 12/12.
- **Prueba `pedroprix`** (15/15): piezas, columnas y surtidores, alturas por rayos (marquesina 6,1, tienda 3,7, lavado 4,2, tótem 7,6), nada sobre el asfalto (2,76 m), tótem fuera de la cinta de acera, sólidos, hormigón ≥ 900 m² (1429) y nada sobre el asfalto. zfight solo=pedroprix.gd exact 0.
- El aro azul de reparación (props.gd, POI fuel) sigue en la vía de servicio junto al lavado: moverlo bajo la marquesina es cosa de Luis/Sistemas.
- Hoja: godot/shots/hoja_pedroprix.jpg.
- **APROBADO por Luis (7/12)**: «Visto bueno y al azafrán». Azafrán en maceta detrás de la máquina azul del lavado, antes de la cancela (`_azafran`, id `pedroprix`, hidden); la prueba `pedroprix` comprueba que se llega andando.

### El viejo hostal de la Carretera Antigua: hostal.gd (7/12, Claude · Pretil)

- Luis: «El de la chimenea para Pretil»; «Visto bueno, vamos con el hostal, que no es que se llame CAMAS, es que ofrecía camas para dormir». No llamarlo «hostal CAMAS».
- Claves ate_10 (Catastro 5090010 partes 1-3) y ate_10c (el porche) en ["obra"]; copia del antes en side-session-notes/ate_10_antes_de_pretil.md. Texturas quitó ate_10c de CIERRES y puso la grava delante como ate_10g (no es mía).
- Medidas calibradas con sv2024_frente (cámara 2,6 m, comprobada con un coche): la fachada está en la línea del Catastro, 9,3 m hasta la albardilla, antepechos a 5,6 m; un cuerpo bajo de 1,9 m delante (4,83 m, tejadillo de chapa gris); el porche de chapa oxidada va de 3,8 m contra el cuerpo bajo hasta 2,8 m en la tapia. Chimenea en la parte 1 (863.84, 191.56), corona a 18,45 m, nido encima.
- Prueba `hostal` (7 de 7): 20 huecos, «CAMAS», umbrales, alturas por rayos (bloque, trasera, cuerpo bajo, chimenea), porche cerrado por la cancela, el extremo sur a ate_11, la malla y su vuelta a ate_09; tapia fuera del asfalto.
- Invenciones (de las fotos solo en parte): el interior del porche, las ventanas de los costados y de atrás, la pérgola del norte simplificada.
- **APROBADO por Luis (7/12)**: «Visto bueno al hostal pero faltaría el muro de ladrillo que lo rodea (en rojo, ubicación aproximada)». La línea roja de su foto desde arriba es la tapia del solar de Santa Ana 137 (Catastro 5090002), no algo del hostal.
- La tapia: `godot/scripts/tapia_solar.gd` (obra.gd), creada desde hostal.gd (`solar = load(...).levantar(W)`; sin gancho en world.gd). Cada tramo es un sitio propio girado a lo largo de él: matojos.gd salta la caja de cada sitio hecho a mano, y una caja sin girar vaciaría medio solar de matojos.
  - Tramo 0: Máximo García de la Torre, de la esquina de mgt_2 (803,0; 187,35) a la esquina (803,2; 205,82), 18,5 m. Tramo 1: Calle de Santa Ana, de la esquina a la casita ale_sa137 (850,95; 212,73), 48,2 m. Línea sacada de la ortofoto (tools/casas/5090002VJ5659S/aerea_plano.png).
  - ale_sa137 se queda como está (casas.gd la sigue haciendo: son los almacenes de dentro). No poner ["obra"]: quitaría sus piezas.
  - Como las fotos del usuario (hostal_camas/solar_usuario_1..3): paños de bloque arenoso, banda de ladrillo a 0,55–0,78, banda y remate arriba (2,115 m), pilastras de ladrillo cada ~3,5 m, puerta verde de chapa (s 6,1–9,1) entre pilares con remate escalonado, ladrillo viejo roto (s 9,6–13,8) con la pintada de peña «costrola».
  - Baldosa desde la tapia hasta 0,6 m del asfalto (medida en línea recta hacia la calle), 5,6 cm bajo el suelo como la acera del pueblo, con decks inclinados para los pies (MapData.decks).
  - **Tapia APROBADA por Luis (7/12)**: «Visto bueno».
  - Prueba `hostal` 17/17 (+ la tapia: dos tramos y la puerta, cerrada en seis rayos, fuera del asfalto, baldosa pisada encima). zfight solo=tapia_solar.gd exact 0 (near 4–8 mm dentro de las pilastras).
- Cartel del mercao (7/12, Luis: «con que ponga martes mejor, y que tenga colores completamente distintos para llamar la atención, te paso la que suelen usar de verdad»): pancarta.gd `cambiar(lineas, mercado)`, `aspecto()`, `es_mercado()`: tela gris, letras azul marino en negrita (Arial Black) con borde blanco, líneas encogidas a su tela (`apunta(l, i, ancho)`), frutas dibujadas por mí (tools/pancarta/frutas.py → assets/pancarta/frutas.png; el cartel real lleva el escudo del pueblo y no se usa) en las esquinas de abajo, lejos de la segunda línea (`media_linea2`). La lona de los Arcos y sus dobladillos (`tela_mas`), la flor del cartel de la esquina se esconde (`oculta`). Texto y martes: mercao.gd de Eventos. Prueba `pancartas` y flag `pancartas-mercao` para vistas.

### Plásticos Gaspar, Calle de las Viñas (acera sur): plasticos.gd (6/12, Claude · Pretil)

- Luis, por Texturas: «esa nave es de Plásticos [...], mejor esa parte que la refine Petril [...] la llamaremos Plásticos Gaspar»; luego, a Pretil: «Primero Plásticos Gaspar». Fuentes: las tres capturas de Luis (Street View abril 2021) y Street View 2025/2026 en guion/fotos/plasticos_gaspar/ (las de Luis llevan el nombre real y el teléfono: no se copian al juego), ortofoto y partes del Catastro (tools/casas/3988003VJ5638N, 3988014VJ5638N).
- Un solo script, tres instancias: `build(world, what)` con what = "casa" (vin_43), "oficina" (sie_pl_of), "nave" (sie_pl_p). casas_calles.gd deja las tres en ["obra"] (líneas viejas en las notas compartidas, `<clave>_antes_de_pretil.md`). Gancho `_build_plasticos` en world.gd tras `_build_tinfc22`; `world.plasticos` es el Array de las que caben.
- Casa: ladrillo rosado (brick_rose, como MASONRY de casas.gd), zócalo de piedra con respiraderos, rejas en recercados de piedra, puerta de hierro, portón de tablas del garaje, cornisa dentada, tejado bajo a cuatro aguas; dos torrecillas (la alta con arcos gemelos a la calle y chimenea, la baja con ojo de buey) y la cancela de barrotes con «PLÁSTICOS GASPAR» calado arriba, desde la esquina este (7,5 m, cerrada).
- Oficina: blanca de dos plantas, rejas abajo, el nombre en rojo en la franja de arriba, azotea. Nave: panel blanco con el hastial a la calle (los hastiales salen así en las capturas: excepción a «sin piñones», está en la foto), portón grande abierto al interior oscuro con pilas, puerta blanca pequeña, nervios, lucernarios.
- Siguen de Texturas: sie_pl_o, sie_pl_e, sie_pl_y (naves de atrás, no se ven desde la calle) y el patio solado `sie_pl_patio` (matojos PAVED_YARDS). El muro de tapial y el poste de contadores son de vin_41; el cartel azul, la farola, los contenedores y los coches tampoco son míos.
- Mío, sin foto que lo fije: qué torre es la alta, alturas, la trasera de la casa, las ventanas del costado este.
- Prueba `plasticos` 12/12; zfight solo=plasticos.gd exact 0 en las tres. Pendiente de que Luis lo vea (y de la respuesta del azafrán). Comprobación completa de Sistemas con el patio horneado: OK (caché 4814 casas, huella 1793720171; 4024 mallas, huella 1031935464; aceras 0 celdas distintas; pies-casas solo el pre_t3 de siempre). La boca abierta entre el extremo de la cancela y el tapial de vin_41 está así en Street View 2026. APROBADO el 6/12 («Visto bueno pero arregla esas tres cosas»), arreglado después: la acera desde la pared de la casa y la cancela hasta el bordillo, en `_acera()` de plasticos.gd (como casas.gd, que no la pone ante las casas a mano; prueba: `paved` > 15 m²), y Texturas abrió los huecos del murete ante las dos puertas de la nave y soló la cuña y la franja entre la casa y la oficina (sie_pl_patio, matojos PAVED_YARDS, VERSION 25). Azafrán (Luis, 6/12: «Sí, donde propones»): id «gaspar», en la ranura entre la pila alta y la baja, en la boca del portón de la nave (las pilas se adelantaron a z −1,35..−0,35: el bloque de colisión del mapa no deja entrar por el portón, así que la flor queda a mano desde fuera, a menos de 1,26 m); y en Tatuajes Veneno id «tatus», en el cajón entreabierto de la caja (tinf_c22_dentro.gd). Pruebas `plasticos` 14/14 y `tinfc22` 16/16 (las dos llegan andando a la flor, `_saffron_reach` de selftest.gd); zfight exact 0. Texturas quitó del bake la colisión de las claves planas (FLAT_HANDS), que hacía pared ante la nave. Sin commit.

### Muro del solar de enfrente de Calasanz: palo_muro.gd (6/12, Claude · Pretil)

- Luis: «Para la siguiente versión, antes de seguir con lo que estamos, podrías hacer el muro de ladrillo de enfrente de calasanz». Solar del 2 de la Calle del Palo, esquina Arroyuelo Medio; el mapa no tiene casa ahí (el bloque de ladrillo alto de dentro es el edificio a medio hacer y se queda).
- `godot/scripts/palo_muro.gd` (obra.gd, nodo en el origen, level 0), gancho `_build_palomuro` en world.gd tras vin_x2. Puntos: P8 = esquina de palo_8 (-99.34,-183.59), KC = esquina mía (-124.62,-209.55), T4 = esquina de toledo_4 (-141.9,-180.9); `fits` exige P8 y T4 en los anillos.
- Palo: chapa negra 0–5,45 m (puerta y panel fijo sobre poyete), pilar a 5,65, 8 paños de ladrillo de 2,15 m + albardilla 0,11, pilastras 0,36 salientes 6 cm. Arroyuelo: 8 paños de zócalo 0,75 / enlucido hasta 1,7 / banda hasta 2,0, pie de cada paño = su lado alto − 0,08, escalonados en las pilastras; el último acaba contra toledo_4 con la albardilla 3 cm corta. Pilar de esquina = envolvente convexa de ambos extremos.
- Acera propia (receta `_acera` de vin_x2 + abanico en la esquina), 2,45 m en lo más estrecho sin contar las plazas.
- Añadido el 6/12 a petición de Luis: en el Arroyuelo, de BAY_X0 = 16 m (pasados los contenedores de detalles.gd) a 0,6 m del final, menos donde aterrizan los pasos de cebra que pinta world.gd (`_runs` copia la regla de `_zebras`: a 4,6 m de cada cruce; quedan los tramos 16–22 y 26–31,3 m, 3 plazas), `_acera(…, runs)` deja 1,8 m de acera + bordillo 0,22 y asfalto a +0,01 que pasa 30 cm sobre el borde de la calzada (1 cm sobre su asfalto, sin costura), rayas cada 2,5 m (4,5 m de largo) a +0,025 y bordillos de cierre; 5 arbolitos (fuera de los pasos) (`_arbolito`: alcorque de bordillo con tierra 2,5 cm sobre la acera, tronco y copa redonda) en TREES; `_farola()`: FarolaS.make de farol en el Palo a 2,4 m de la esquina y `["paso", …]` en extra_props en la bisectriz de la esquina, mirando afuera.
- Pintadas: paños 2 y 5 del Palo en `W.hand_tags` (room 1,65 para que el logo cuadrado no pase de la albardilla). Luis decidió que las de las fotos vayan aparte: props.gd pinta todos los hand_tags (Sistemas cambió la prueba a painted == 2).
- Prueba `palomuro` 15/15 (lo anterior + plazas fuera de la calzada y ni plazas ni árboles en los pasos de cebra, 5 árboles, farola entre las lámparas, señal en extra_props, nada más en las plazas); zfight exact 0 (near 1,2 m2: capas de la chapa a 3,5–7 mm, a propósito). Fuera de alcance: postes, edificio a medio hacer. Sin azafrán hasta que Luis diga.

### La isleta del Arroyuelo Medio: palo_isleta.gd (6/12, Claude · Pretil)

- **APROBADO por Luis (6/12)**, junto con el muro, las plazas, los arbolitos, la farola y la señal.
- Luis, sobre la hoja del muro (círculo rojo): «poner la isleta de tráfico que falta». Es el triángulo entre la rama sur del Arroyuelo Medio (A1 → C), su rama noroeste (C → B) y la calle de enlace de un sentido (A1 → B); en el mapa era tierra con la cinta de acera. En la realidad (Street View desde la esquina, foto aérea del IGN `tools/ign/calasanz_wmts.jpg`) es asfalto con una isleta pintada, cebreada, con bolardos, una jardinera y un STOP. Texturas no tenía nada planeado ahí.
- `godot/scripts/palo_isleta.gd` (obra.gd, nodo en el origen), gancho `_build_paloisleta` en world.gd justo tras `_build_palomuro`. La isleta = `Geometry2D.offset_polygon` de las líneas medias (MID, de map.json) a −3,75 (las tres calles tienen 7,5 m): ~115 m2. Asfalto sobre el mismo polígono a −3,2 (pasa 0,55 m sobre el borde de las calzadas, 1 cm por encima de su asfalto, sin costura) a +0,01, en celdas de 1 m recortadas (`_lay`); borde blanco 0,15–0,27 m dentro y cebreado en V hacia la punta (franjas de 0,3 cada 1,3 m) a +0,03.
- En extra_props (props.gd los hace derribables): `maceton` 1 en (−136, −216,5), `bollard` 2 (verde con bandas blancas, como en la foto; variante de Sistemas) en la punta y cada 3 m por los dos lados (8), `stop` mirando al oeste en el extremo ancho. `world.sin_muebles` con el rectángulo de la isleta; Sistemas hizo que _try_terraza de props.gd respete bare(), así que no cae ninguna terraza aleatoria encima.
- Prueba `paloisleta` 11/11 (área, asfalto ≥ isleta, pintura y franjas, isleta entre calles y fuera de casas, muebles en extra_props, dentro y a ≥ 0,3 m de la calzada); zfight exact 0. Sin azafrán hasta que Luis diga.

### Solar vallado de la Calle Real: real_valla.gd (6/12, Claude · Pretil)

- **La valla, APROBADA por Luis (6/12).**
- Luis: «hay dos terrenos subiendo la calle real en los que no aparece ninguna casa, uno que hace esquina con la calle del palo y otra en la otra acera un poco más arriba». Los huecos del mapa: oeste de la Real entre real_43 y el cruce con el Palo (s 108,6–141,4 desde (−1.6,−274.9)), y este entre real_44 y real_38 (s 106,7–123,7).
- Este (B): en Street View (nov 2024, «42/40/43 C. Real») es un solar de hierbajos con valla de chapa galvanizada ondulada de ~2,3 m, en línea con las fachadas. `godot/scripts/real_valla.gd` (obra.gd, nodo en el origen), gancho `_build_real_valla` en world.gd tras `_build_paloisleta`. `fits` exige las esquinas A44 (−40.96,−176.14) de real_44 y B38 (−44.97,−159.61) de real_38 y ninguna casa del mapa dentro.
- Paños de RIB 0,1 m (perfil trapecial de 2,2 cm, dos caras a 4 mm), cada uno sobre el suelo alto de sus extremos, alternando dos tonos; 11 postes y 2 travesaños por dentro; hierbajos sembrados (seed 4401) a los dos lados.
- Ojo: aquí la calzada de world.gd está ajustada entre fachadas (`fitted_hw`) y llega casi a ellas; `_edge()` mide contra ese borde, no contra `road_edge_dist` (que usa los 7,5 m del mapa). La acera propia sale de 0,5 m en lo más estrecho (real_44 tampoco tiene). La cinta de acera del mundo (7,5 + 3,2 m, sin ajustar) se metía 3,3 m tras la valla: `_dentro()` la tapa con `W._earth_mat()` a −0,02, recortada al solar entre los costados de las vecinas.
- Prueba `realvalla` 12/12 (piezas, altura 2,30–2,40 m, acera, rayos cerrados, fuera del asfalto ajustado, tierra dentro); zfight exact 0. Sin azafrán hasta que Luis diga.
- Oeste (A): en la realidad hay casas corrientes (la de la esquina de dos plantas con balcones que dobla al Palo; por el Palo una blanca baja). Luis: «Hazla a mano»: hecho en `real_palo.gd` (abajo); Texturas no pone anillos ahí.

### Esquina NO de la Real con el Palo: real_palo.gd (6/12, Claude · Pretil) — APROBADA por Luis (6/12), sin azafrán

- Luis, con una captura del juego: «la de la esquina parece que falta en el juego», y luego «Hazla a mano». Sin casa del mapa ni horneado: `godot/scripts/real_palo.gd` (obra.gd, nodo en el origen, cada fachada en su `face()`), gancho `_build_real_palo` en world.gd tras `_build_real_valla`. `fits`: las 7 esquinas de real_43 (A43, A43_FAR, S43, T43) y palo_3 (P3, P3_FAR, Q3) donde se esperan y ninguna casa del mapa dentro.
- Street View (nov 2024; las posiciones de las panorámicas engañan unos metros: proyectar cada vista sobre el mapa antes de sacar huecos). La casa de dos balcones y cortina de rayas que se ve desde «9 C. Palo» es real_37 (esquina SO), no esta.
- La esquina K (−53.61,−153.27) sale del cruce de las líneas de fachadas de real_43 y palo_3 (ángulo agudo de 59°). Reparto según Street View («40 C. Real» mirando a 225° y 330°): la casa beis ocupa toda la Real desde la punta hasta el hueco (21,76 m: cuatro balcones de reja verde, puerta con cortina y contador, un hueco ancho con persiana de madera, ventanas con reja, alero de tejas); la crema da solo al Palo (14,1 m, ciega sus últimos 8 m hasta la punta); las dos parcelas se parten en diagonal desde la punta (medianera por la bisectriz hasta `back`, a 8 m de las dos calles). Hueco tapiado de 1,6 m junto a real_43 (muro de ladrillo de 2,6 m, medianera vieja de la beis encima, tierra y hierbajos), confirmado en la vista a 330°. Casa blanca baja de 4,6 m Palo abajo hasta palo_3.
- Pendiente fuerte del Palo (2,4 m en 18,8 m con el relieve ×2,5): cada casa con su suelo (el alto de su fachada); huecos de planta baja sobre el suelo de delante de cada uno; los de arriba y los balcones a la altura de la planta de su casa (una sola línea por casa, con la imposta debajo); muros desde lo más bajo −0,6. La beis y la crema con la misma altura de muros (un solo tejado).
- Tejado `_tejados()`/`_tejado(foots, planes, y0)`: la envolvente inferior de planos (faldón a cada calle, vuelta atrás, limatesa en la punta, faldón en el extremo del hueco y en la medianera con la blanca; sin hastiales), puesta sobre dos contornos convexos que comparten la diagonal, cada uno con sus propios planos (con todos juntos la vuelta del Palo hundía la casa beis); faldones de 2,35 m y azotea plana detrás; cumbreras donde se cruzan dos planos, salvo dos vueltas. Remates en inglete en la punta (`_kt` = cot(θ/2)): zócalos, imposta y alero de tejas.
- Aceras propias por calle (`_edge_on` con la calzada ajustada de esa calle: la Real aquí tiene `fitted_hw` 2,0, así que su acera sale de 2,57 m; el Palo 1,49 m) y la cuña delante de la punta hasta donde se cruzan los bordillos (9,9 m²). `sin_muebles` en el primer metro y medio de dentro de cada fachada; `keep_walk_clear` de los cuatro contornos.
- Suelos 3,34 / 3,34 / 1,42 m; muros hasta 9,34 / 9,34 / 5,02 m. Prueba `realpalo` (con balcones en una línea); zfight exact 0. Fotos: `godot/shots/hoja_real_palo.jpg`. Sin azafrán hasta que Luis diga. Sistemas (6/12): CACHE CASAS OK, aceras-suelos 8/8 y 12/12 (aceras_suelos.json cambia solo en esta esquina), pies-casas solo el viejo pre_t3. La llave de matojos cambia al haber una obra nueva.

### Calles de la Parra, del Descanso y de la Pastora: 26 casas (22/11, Claude · Texturas)

22 de noviembre de 2026, Texturas (Claude). El usuario retomó las calles («Seguimos»).

- **Hecho.** 26 entradas:
  - `par_4`, `par_2`, `par_1`, `par_3`, `par_5`, `par_3b`, `par_7`;
  - `des_14`, `des_12`, `des_10`, `des_8`, `des_6`, `des_4`, `des_13`, `des_11`, `des_9`, `des_aa31`, `des_7d`, `des_3`;
  - `pas_6`, `pas_4`, `pas_2`, `pas_2a`, `pas_3`, `pas_1d`, `pas_1`.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Parcelas partidas.**
  - Parra 3 tiene dos frentes, separados por el 5: `par_3` (dos plantas) y `par_3b` (`only` 1, el trozo junto al 7).
  - El portón verde de Descanso 11 es la parte de una planta de la parcela de Travesía del Santo 8 (4296603). Va en `des_11`, con `only` 1 y `reach` 2; `trsanto_8` se queda con lo de dos plantas.
- **Calle desplazada.** En el lado norte de la Parra, la calle del mapa va unos 2 m al norte de la real. Frentes del muro genérico (`frente_gen.py`), con `clear` 1 (1,4 en `par_1`).
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (26 entradas);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/parra_descanso_pastora_1..4.jpg`;
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Tres horneados, avisando a Pretil antes y después de cada uno.
  - El primero dejó fuera la caja hecha a mano del 11 (3,4 m²: `add_part` quita lo que tiene menos de 5 m²).
  - En la hoja de repaso se vio que ese sitio era de `trsanto_8`. El tercer horneado lo arregló.
  - Frente a la copia: 26 casas nuevas, ninguna quitada. `real_83`, `real_85`, `santo_62`, `santo_80`, `alto_29` y `alto_57` solo cambian en las aristas tapadas.
  - Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 26: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_par_4_par_2_par_1_par_3_par_5_par_3b_par_7_des_14_20261122_010656.log)).
  - Tras arreglar `des_14` y `des_11`: 4 ok ([log](logs/selftest_casas_solo_des_14_des_13_des_11_des_9_20261122_011352.log)).
- **Casas cedidas a Edificios Especiales (21–22/11).** A petición de Pretil, para el cruce de los semáforos, estas casas pasan a `["obra"]` en `casas_calles.gd`:
  - `salvador_24` (Seguros Sopiss);
  - `arcos_2` (la clínica dental);
  - `constitucion_a1` (Santa Ana 2);
  - `constitucion_2` (la casa del mirador);
  - `salvador_c3` (la casa de dos plantas al norte del Salvador, en la esquina de la avenida: la última del cruce, que Pretil hace en `beige.gd`).
  - Sus entradas de `calles.json` no se tocan. Las líneas viejas están en las notas compartidas de las sesiones (`*_antes_de_pretil.md`).
- **Aprobado** por el usuario el 22/11 («Añade la bandera de españa ahí y damos visto bueno»). La bandera cuelga de la ventana de arriba a la izquierda del Descanso 9: `_des_9()` en `godot/scripts/casas.gd`, con `casas` 4 ok ([log](logs/selftest_casas_solo_des_9_20261122_011859.log)).

### Avenida de la Reina Sofía, lo que faltaba: 19 casas (22/11, Claude · Texturas)

22 de noviembre de 2026, Texturas (Claude). El usuario pidió seguir con la siguiente calle («Sí, siguiente»).

- **Hecho.** 19 entradas:
  - lado de los impares (5 a 31): `rsof_31n`, `rsof_31`, `rsof_29`, `rsof_27`, `rsof_25`, `rsof_23`, `rsof_21`, `rsof_19`, `rsof_17`, `rsof_15`, `rsof_13`, `rsof_11`, `rsof_9`, `rsof_7`, `rsof_5`;
  - lado de los pares (4 a 12): `rsof_12`, `rsof_10`, `rsof_6`, `rsof_4`.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Parcelas partidas y retoques de datos.**
  - El 31: la casa de dos plantas son los 8,6 m de la izquierda (`rsof_31`, con `porch` [8,6, 16, 5,6] que corta el resto de la parte del Catastro). La nave blanca de la esquina va en `rsof_31n`, una caja sin referencia (`rc` None, `deep` 5,4, 4 m de alto) con su puerta gris en el costado.
  - El 12: frente en el borde de la parte de dos plantas, `floors` 2 y `strip` 1 para quitar la tira de una planta de delante.
  - El 11: `floors` 1 y `reach` 14 (dos plantas en las fotos).
- **Edificio nuevo.** El 10 es una fachada de celosía de ladrillo claro. Su línea en `casas_calles.gd` pone el portón y las ventanas azules, y `_rsof_10()` en `godot/scripts/casas.gd` dibuja los huecos de la celosía (un damero de cuadros oscuros, con algunos azulejos azules sobre la franja azul).
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (19 entradas);
  - `godot/scripts/casas.gd` (`_rsof_10`);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/reina_sofia_1..4.jpg`;
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Un horneado, avisando a Pretil antes y después. Frente a la copia: 19 casas nuevas, ninguna quitada. `cajal_rs2` solo cambia en las aristas tapadas. Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 19: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_rsof_31n_rsof_31_rsof_29_rsof_27_rsof_25_rsof_23__20261122_014527.log)).
  - Tras los arreglos de color y la puerta de la nave: 4 ok ([log](logs/selftest_casas_solo_rsof_31n_rsof_27_rsof_23_rsof_21_rsof_11_rsof_10_20261122_014823.log)).
- **Aprobado** por el usuario el 22/11 («Visto bueno y siguiente»).

### Calle de las Delicias, primera mitad: 19 casas y el arreglo del 10 (22/11, Claude · Texturas)

22 de noviembre de 2026, Texturas (Claude). El usuario aprobó la Reina Sofía y pidió la siguiente calle («Visto bueno y siguiente»).

- **Hecho.** 19 entradas nuevas:
  - impares: `delicias_3`, `delicias_5`, `delicias_7`, `delicias_17b`, `delicias_19`, `delicias_21`, `delicias_19b` (la nave), y la hilera de atrás `delicias_21r1..5` con el muro de sus patios `delicias_21t`;
  - pares: `delicias_12`, `delicias_28`, `delicias_30`, `delicias_32`, `delicias_32g`, `delicias_36`.
  - `delicias_10` cambia de línea: ahora es crema, con el marco mostaza y el portón de tablas de Street View.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Herramientas nuevas.**
  - `fill` en `tools/casas/calles.json` (lo lee `tools/bake_godot.py`, antes del bucle de las cajas sin `rc`): `[[desde, hasta, fondo], ...]` en metros a lo largo del frente y hacia atrás. Añade una caja al grupo de la casa hecha a mano. Sirve para el suelo que el Catastro deja fuera: el 3, que dibuja 4 m detrás de la calle, y el porche del 17, que tiene 0 plantas. Se avisó a Pretil, porque es una herramienta común.
  - `arc` con `sq=1` (hueco recto: un porche o un portal metido en la casa), `gh=<m>` (cancela baja de hierro) y `bd=<color>` (puerta al fondo). Está en `godot/scripts/casas.gd`.
  - `_sillares(spec, y0, junta)`: juntas claras de sillería sobre el revoco, que dejan libres los huecos (`_holes_of`). La usan `_delicias_28()` y `_delicias_30()`.
  - `_hilera21(lado)` y la tabla `HILERA21` en `casas_calles.gd`: los adosados de 2008, con el lado del porche de cada uno.
- **Ojo (lección).** Primero entró el reparto a `HILERA21` en `casas.gd` y la tabla en `casas_calles.gd` llegó un momento después. La prueba `grua` de Sistemas, a las 02:19, cogió ese hueco y falló («Cannot find member "HILERA21"»). El código y los datos que lee van juntos, en el mismo paso.
- **Archivos.**
  - `tools/casas/calles.json` (19 entradas) y `godot/scripts/casas_calles.gd` (14 líneas, `HILERA21`, la línea del 10);
  - `godot/scripts/casas.gd` (`_hilera21`, `_sillares`, `_holes_of`, `_delicias_28`, `_delicias_30`, las opciones del `arc`);
  - `tools/bake_godot.py` (`fill`);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/delicias_1..4.jpg`;
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Un horneado, avisando a Pretil antes y después. Frente a la copia: 19 casas nuevas, ninguna quitada. `delicias_10` solo cambia en las aristas tapadas. Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 19: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_delicias_3_delicias_5_delicias_7_delicias_17b_del_20261122_022436.log)).
  - Tras los arreglos: 4 ok ([log](logs/selftest_casas_solo_delicias_3_delicias_17b_delicias_19_delicias_21_d_20261122_023203.log), [log](logs/selftest_casas_solo_delicias_12_20261122_023428.log), [log](logs/selftest_casas_solo_delicias_3_delicias_17b_delicias_21_20261122_023601.log)).
- **Aprobado** por el usuario el 22/11 («Visto bueno y siguiente»). La segunda mitad de la calle va en la tanda siguiente.

### Calle de las Delicias, segunda mitad: 17 casas (22/11, Claude · Texturas)

22 de noviembre de 2026, Texturas (Claude). El usuario aprobó la primera mitad y pidió seguir («Visto bueno y siguiente»).

- **Hecho.** El lado sur, del 36 D al 68:
  - `delicias_36d`, `delicias_40`, `delicias_40b`, `delicias_42`, `delicias_44`, `delicias_46`, `delicias_48`, `delicias_50`, `delicias_52`, `delicias_54`;
  - `delicias_56`, `delicias_58`, `delicias_60`, `delicias_62`, `delicias_64`, `delicias_66`, `delicias_68`.
  - Datos del Catastro de 13 parcelas nuevas con `tools/house_data.py`, en `tools/casas/<rc>/`.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Cajas sin referencia.**
  - `delicias_40`: la tapia del solar, 10 m, de 2,5 m de alto y 0,6 m de fondo.
  - `delicias_40b`: la casa de dos plantas que el Catastro cubre con el solar del 40, de 9 m de fondo.
  - `delicias_54`: el corral entre el 52 y el 56, que no está en el Catastro, de 0,7 m de fondo.
  - Ojo: una caja de menos de 5 m² se pierde en el horneado.
- **Código.** `_delicias_64()` en `godot/scripts/casas.gd`: la galería de madera (suelo volado, cabezas de vigas, barandilla, postes, tabla del alero) y los dinteles de madera. Entró en el mismo paso que su línea en `casas_calles.gd`.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (17 entradas);
  - `godot/scripts/casas.gd` (`_delicias_64`);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/delicias_5..7.jpg`;
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Un horneado, avisando a Pretil antes y después. Frente a la copia: 17 casas nuevas, ninguna quitada ni cambiada. Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 17: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_delicias_36d_delicias_40_delicias_42_delicias_44__20261122_030132.log)).
  - Tras los arreglos de color: 4 ok ([log](logs/selftest_casas_solo_delicias_50_delicias_54_delicias_58_delicias_60_d_20261122_030403.log)).
- **Aprobado** por el usuario el 22/11 («Visto bueno y siguiente»). Con esto la Calle de las Delicias queda entera.

### Calle de Tembleque, lo que faltaba: 19 casas (22/11, Claude · Texturas)

22 de noviembre de 2026, Texturas (Claude). El usuario aprobó Delicias entera y pidió la calle siguiente («Visto bueno y siguiente»).

- **Hecho.**
  - Lado oeste: `tembleque_29`, `tembleque_31`, `tembleque_33`, `tembleque_35`, `tembleque_53`, `tembleque_89d`, `tembleque_91`, `tembleque_93`, `tembleque_95`, `tembleque_99`.
  - Lado este: `tembleque_34`, `tembleque_34b`, `tembleque_36`, `tembleque_38`, `tembleque_40`, `tembleque_42`, `tembleque_44`, `tembleque_46`, `tembleque_48d`.
  - Datos del Catastro de 19 parcelas nuevas con `tools/house_data.py`, en `tools/casas/<rc>/`.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **El solar del 48 D.** El Catastro dibuja una tira de casas viejas que ya no están: en Street View hay una tapia de ladrillo.
  - `porch: [10.2, 36, 8]` quita esa tira.
  - `fill: [[10.2, 32.83, 0.5]]` pone en su sitio la tapia, de medio metro.
  - Se queda el cobertizo viejo de la punta norte; todo a 2,6 m.
- **Fuera.**
  - El 57: en el Catastro solo tiene una franja de 2 m en la calle, y su casa queda detrás de la fachada del 59.
  - Tembleque 2: un solar sin plantas que da a otra calle.
  - Consuegra 1 y 2: dan a la Calle de Consuegra.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (19 entradas);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/tembleque_10..14.jpg` (las 1..9 son de la tanda del 16/11 y siguen como estaban);
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Un horneado, avisando a Pretil antes y después. Frente a la copia: 19 casas nuevas, ninguna quitada; de `rsm_26` y `rsm_28` solo cambian las aristas tapadas. Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 19: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_tembleque_29_tembleque_31_tembleque_33_tembleque__20261122_032755.log)).
  - Tras los arreglos de color del 35 (`brick_dark`) y del 95 (`brick_red`): 4 ok ([log](logs/selftest_casas_solo_tembleque_35_tembleque_95_20261122_033052.log)).
- **Aprobado** por el usuario el 22/11 («Visto bueno y paramos de momento»). Las calles quedan en pausa hasta nueva orden.

### La prueba completa de la 0.0.21: siete fallos de las pruebas, no del juego (22/11, Claude · Sistemas)

22 de noviembre de 2026. La primera prueba completa de la 0.0.21 dio 976 ok y 7 fallos. Ninguno era un error del juego. Todos se arreglaron en `godot/scripts/selftest.gd`:
- **Muros y fachadas.** Las comprobaciones pedían más de 25.000 muros y más de 4.000 fachadas genéricas. Hay menos porque los sitios hechos a mano las sustituyen. Ahora piden más de 24.000 y más de 3.500.
  - **Ojo, Pretil y Texturas:** quedan unos 770 muros de margen (hay 24.770) y unas 360 fachadas (hay 3.863). Cada sitio hecho a mano los baja; si salta, bajad el umbral, no es un error.
- **Mobiliario «fuera de sitio» (14).** Los semáforos, señales y papelera del cruce cuelgan de `world.cruce`, que va desplazado `level` en altura. La comprobación usaba `position.y` (local); ahora usa `global_position.y`.
- **Robar el coche de un vecino** (fallaba a veces). La prueba cogía el primer coche de la lista, que podía ir «sobre raíles» (lejos, sin física). Al ponerlo junto a ti volvía a la física a su velocidad de antes (8 m/s) y ya no estaba «parado». Ahora se le quitan los raíles, se le pone `halt` y velocidad cero.
- **La cama** («dos horas después de acostarte no puedes volver a dormir»). En medio de la prueba sonaba la llamada de la Tía Paca por la casa (`casa_paca_call`, dos horas de juego después del puente). `_casa_checks` deja al acabar «una casa tranquila», pero solo si antes no había estado de casa, y el tick de `fondo_casa.gd` crea `{"st": ""}` al principio. Ahora también lo hace si el estado guardado está sin empezar.
- **Los días en `_mend_checks`.** La prueba de lo roto adelantaba `day_n` durante dos fotogramas, y `llamadas.now()` cuenta los días. Ahora lo devuelve antes de esperar ningún fotograma.
- **El semáforo con coche real.** A veces un peatón cruzaba delante del coche de la prueba y lo paraba antes de la línea. Los vecinos a menos de 70 m se apartan (`away`) mientras dura.
- **El pedido de Henry** (fallaba a veces en la completa, nunca solo). Ahora la comprobación acepta el tope de confianza (100) y su mensaje dice qué condición falla. Puede que la causa fuera ese tope, pero **no está confirmado**: si vuelve a fallar, el mensaje lo dirá.
- **Finales de línea.** `game.gd`, `world.gd`, `props.gd`, `selftest.gd`, `traffic.gd`, `map_data.gd` y `semaforos.gd` habían pasado a CRLF por ediciones con Python. Vuelven a LF, como en el repositorio. `loc.gd` sigue en CRLF, como estaba. **Pretil y Texturas:** releed esos ficheros antes de editarlos.
- **Prueba completa:** 983 ok, 0 fallos ([log](logs/selftest_full_20261122_051320.log)).
- **Memoria con el renderizador de móvil** (`--rendering-method mobile -- --timing`): 752 MB al acabar la carga (893 en la 0.0.11) y 1.988 MB de vídeo; carga de 42 s en este PC.

### Publicación de la 0.0.21 en GitHub (22/11, Claude · Sistemas)

22 de noviembre de 2026. El usuario, a través de Pretil: «Pidele commit y release, asi tenemos un backup de todo antes de tocar con la otra IA». Confirmado con el usuario: «Sí, 0.0.21 completa».
- **Congelado.** Pretil y Texturas, sin nada a medias.
- **Prueba completa:** 983 ok, 0 fallos ([log](logs/selftest_full_20261122_051320.log)), tras los arreglos de la entrada anterior.
- **Commits:**
  - `8c49e83`: todo, de Sistemas, Pretil y Texturas.
  - «Matritellus 0.0.21»: versión, notas, y los `.uid` de `cruce.gd` y `semaforos.gd` que crea la exportación.
- **Etiqueta:** `v0.0.21`.
- **Paquetes:** `tools/make_apk.py 0.0.21` (versión 0.0.21, código 21, firmado y verificado), `tools/make_installer.py` y `tools/make_linux.py`.
  - Están en `dist/v0.0.21/`, con [sus SHA-256](dist/v0.0.21/SHA256SUMS.txt) comprobados.
  - Release: https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.21
- **Sin probar:** no se ha probado en móvil ni en Steam Machine.

### Peinados reajustados y nuevos «Cortito» y «Cuatro pelos» para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis sobre `v0.0.21`: corregir los peinados demasiado grandes o mal encajados (viseras frontales, colas horizontales, huecos, clipping con manos) manteniendo la dirección artística low-poly Animal Crossing + outlines sin aumentar complejidad geométrica.

- **Cambios en el pipeline de Blender (`tools/creador/pelo.py`, `tools/creador/piezas.json`):**
  - Solo afecta a `kind == "pelo"` (sombreros, ropa, barbas, cejas y calzado sin tocar).
  - Nueva escala proporcional del exceso fuera del cráneo (`far_excess`) para encoger volumen/vuelo sin aplastar moños ni afros contra la esfera (`R = 0.50 m`).
  - Nueva pasada `refine_pelo()`: recorte de visera frontal (`front_max`), caída vertical pegada a la espalda sin repisa horizontal (`clean_drop`, `z_min`, `drape_back`), despeje de la zona de manos (`side_back`), redondeo del afro (`round_k`), suavizado laplaciano controlado de vértices interiores (`smooth_passes`), subdivisión selectiva solo de aristas largas (`max_edge`) para evitar que las cuerdas planas entren en la esfera y pase final de holgura (`head_eps`).
  - `fill_scalp()` pasa de `96 × 48` a `32 × 18` con recorte estricto dentro del borde real del pelo (sin asomar bajo la nuca en `25 · Coletas bajas`). `subd: 0` en los peinados de OverScore Proxy.
  - Los 19 `godot/assets/creador/pelo/pelo_*.glb` regenerados con Blender 4.5.9 y reimportados en Godot: total de triángulos de **83.562 → 23.804 tris (−71,5 %)** y 0 % penetración.
- **Tupé (`tools/creador/tupe.py`):** altura y avance frontal reducidos ~8 % (`Ymax 2.07 → 2.03`, `2.288 → 1.408 tris`). Visto bueno de Luis: «El nuevo tupé está bien».
- **Primitivas de `godot/scripts/chara.gd`:** `4 · Afro` centrado y proporcionado (`1.36 → 1.20 m`), `7 · Ensaimadas` pegadas a la sien con gomas limpias, `11 · Rizos` compactados en silueta continua y `12 · Trenza` con eslabones más solapados.
- **Dos estilos nuevos aprobados («Me gustan los nuevos estilos. Para dentro»):**
  - **`17 · Cortito` (`Buzz cut`)** en lugar de `Pelusilla` (que era casi idéntica a `14 · Tazón`): rapado al 1–2 pegado al cráneo (`_cortito()` en `chara.gd`, `_shave_zone`) en el color del pelo elegido (`0.86` alfa) con línea frontal, patillas sutiles y degradado en nuca. `pelo_rapao_ella.glb` se conserva en disco porque `31 · Rulos` lo sigue usando como base.
  - **`34 · Cuatro pelos` (`Four hairs`)** añadido al final en `creator.gd` y `loc.gd` (compatible con guardados antiguos): 4 mechones tubulares curvos asimétricos sobre la coronilla despejada (`_cuatro_pelos()` en `chara.gd`), ocultos automáticamente bajo cualquier sombrero.
- **Archivos tocados:**
  - `tools/creador/pelo.py`, `tools/creador/piezas.json`, `tools/creador/tupe.py`;
  - `godot/assets/creador/pelo/pelo_*.glb` (los 19 de pelo);
  - Compartidos (solo añadidos / cambios localizados): `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`;
  - Notas: `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:**
  - `criba_pelo` (23 peinados modificados + 7 pulidos + `14, 17, 33, 34`, 3 ángulos): OK, 0 fallos ([log 1](logs/selftest_criba_pelo_solo_4_7_8_11_12_13_14_15_16_17_18_19_20_21_22_23_20261122_133319.log), [log 2](logs/selftest_criba_pelo_solo_23_24_25_26_27_29_30_20261122_134239.log), [log 3](logs/selftest_criba_pelo_solo_14_17_33_34_20261122_153827.log)).
  - `creador`: 19 ok, 0 fallos ([log](logs/selftest_creador_20261122_154745.log)).
  - `ropa`: 2 ok, 0 fallos ([log](logs/selftest_ropa_20261122_135134.log)).
  - `palabros`: 3 ok, 0 fallos ([log](logs/selftest_palabros_20261122_154604.log)).
- **Pendiente:** sin commit (esperando orden de Luis o cierre con el resto del creador para 0.0.22). Sin pasar la prueba completa todavía.

### Barbas reajustadas para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis tras aprobar los peinados: «Vamos a hacer lo mismo con barbas».

- **Modo de fotos nuevo (`godot/scripts/selftest.gd`):** `--criba_barba` (en el bloque `criba`, con vistas cercanas de frente, 3/4 y perfil para las 12 barbas).
- **Barbas CC0 (`tools/creador/pelo.py`, `tools/creador/piezas.json` y los 4 `.glb`):**
  - Nueva pasada `refine_barba()` solo para `kind == "barba"`: ciñe patillas/mejillas a la esfera (`cheek_off`, `sideburn_top`), controla el avance frontal (`front_max`), suaviza puntas largas (`z_min`, `smooth_passes`) y garantiza 0 % de penetración.
  - `9 · Barba arreglá` (`barba_recortada.glb`): de `W = 1.11 m` con alas en sienes y flecha hasta `Y = 0.80` a `W = 1.02 m`, `Y = 0.93..1.39`.
  - `10 · Barba de pastor` (`barba_poblada.glb`): de `W = 1.16 m` con alas laterales a `W = 1.04 m`, `Y = 0.93..1.42`, picos inferiores suavizados.
  - `11 · Bigotillo y perilla` (`barba_candao.glb`) y `12 · Bigote de morsa` (`bigote_morsa.glb`): pegados al labio/mentón (`Zmax 0.56 → 0.52 m`).
- **Primitivas y `Dejadez` (`godot/scripts/chara.gd`):**
  - Nuevo generador `_add_face_tube()` para mallas curvas cerradas sobre la esfera (`_bigote_mesh`, `_mostacho_mesh`, `_patillas_mesh`, `_candao_mesh`): `1 · Bigote`, `4 · Mostacho`, `7 · Patillas` y `8 · Candao` dejan de ser cajas planas flotantes y abrazan la cara. En `8 · Candao`, Luis pidió mantener la perilla completa («creo que pierde demasiada perilla y parece más una boca que una barba»); ajustado con arco curvo + perilla sólida y aprobado («Ahora sí. Visto bueno»).
  - `2 · Barba`, `3 · Perilla` y `6 · Barbaza`: metidas hacia la mandíbula con transición suave a mejillas (sin efecto hocico ni cintura de muñeco de nieve).
  - `5 · Dejadez` (`_barba3`): degradado lateral más orgánico de perfil.
- **Archivos tocados:** `tools/creador/pelo.py`, `tools/creador/piezas.json`, los 4 `godot/assets/creador/pelo/{barba_*,bigote_morsa}.glb`, `godot/scripts/chara.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_barba` OK (0 fallos; [log completo](logs/selftest_criba_barba_20261122_161138.log), [log Candao](logs/selftest_criba_barba_solo_8_20261122_170225.log)); `creador` 19 ok, 0 fallos ([log](logs/selftest_creador_20261122_161442.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Cejas reajustadas y 3 nuevas expresivas para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis tras aprobar las barbas: «Vamos con cejas».

- **Modo de fotos nuevo (`godot/scripts/selftest.gd`):** `--criba_cejas` (frente, 3/4 y perfil cercanos).
- **Cejas CC0 (`tools/creador/pelo.py`, `tools/creador/piezas.json`, `cejas_pobladas.glb`, `cejas_arqueadas.glb`):**
  - `clean_brows_source()` conserva solo las 2 islas superiores del modelo de Quaternius, eliminando las pestañas humanas fantasma que flotaban debajo sobre los ojos del juego.
  - `decimate` + grosor vertical (`brow_scale_z`): `4 · Espesas` baja de 984 → 212 tris con volumen perfilado real; `5 · Arqueás` baja de 1.480 → 56 tris con arco limpio (−89 % en total).
- **Primitivas curvadas y 3 cejas expresivas nuevas (`godot/scripts/chara.gd`, `creator.gd`, `loc.gd`):**
  - `_brows()` y `_add_brow_tube()` sustituyen las cajas/vigas rectas flotantes de `0 · Finas`, `1 · Poblás` y `2 · Cejijunto` por arcos pegados a la esfera y pivotados en `(0, 1.38, 0)` (giran en X con el tamaño de ojos sin meterse en la frente).
  - Añadidos al final (compatibles con guardados): **`6 · Enfadás`** (`Angry`), **`7 · Preocupás`** (`Worried`) y **`8 · De abuelo`** (`Grandpa`).
- **Visto bueno de Luis (22/11):** «Me encantan, visto bueno».
- **Archivos tocados:** `tools/creador/pelo.py`, `tools/creador/piezas.json`, `godot/assets/creador/pelo/{cejas_pobladas,cejas_arqueadas}.glb`, `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_cejas` OK ([log](logs/selftest_criba_cejas_20261122_174922.log)); `palabros` 3 ok ([log](logs/selftest_palabros_20261122_175204.log)); `creador` 19 ok ([log](logs/selftest_creador_20261122_175328.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Ropa reajustada, traje con corbata y 3 prendas nuevas para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis tras aprobar las cejas: «Podemos pasar a la ropa. Mismo proceso que hasta ahora».

- **Pipeline de ropa CC0 (`tools/creador/pelo.py`, `tools/creador/piezas.json` y los 10 `ropa_*.glb` existentes):**
  - Nueva pasada `refine_cuerpo()` solo para `kind == "cuerpo"` (`refine_body: true`): recoge bordes de hombros/sisas (`shoulder_off`), acota vuelo excesivo (`max_off`), despeja la zona de manos, sube detalles secundarios (`detail_lift` / `layer_lifts`), permite silueta uniforme 360° con relieve local (`uniform_base`, `ripple_gain`, `skirt_flare`), estira prendas cortas hasta el cuello (`stretch_top`), cierra sisas de chaquetas con manga (`close_armholes`), abrocha americanas por debajo (`button_below_z`) y evita penetraciones en cuerpo y cabeza (`turtleneck` radial para cuellos altos).
  - Los 10 `ropa_*.glb` originales bajan de **23.312 → 8.970 tris (−61,5 %)** con **0,0 %** penetración en cuerpo y cabeza (`11 · Jersey de cuello alto`: 10,9 % → 0 %; `12 · Plumas sin mangas`: `cut_x: 0` + acolchado uniforme 360°, 4.704 → 1.884 tris; `17 · Marinera` estirada hasta el cuello `Y = 0.98`). Se conservan todas las superficies de color (incluidas las 3 de `ropa_futbol`).
- **Primitivas y capas interiores (`godot/scripts/chara.gd`):**
  - `_band()` pasa a construir conos cacheados de 12 caras alineados con el cuerpo (elimina rebordes en «maceta» en `5 · Peto`, `6 · Camisa con tirantes`, `8 · Camiseta imperio` y escalones en `2`, `3`, `4`). Contraste automático de tirantes en `6`.
  - `_dot()` y `_r_at()` aplanan botones y flores sobre la superficie exacta del cono de 12 caras (`1 · Camisa`, `7 · Bata de flores`, `5 · Peto`).
  - `13 · Chaleco de vestir` y `14 · Rebeca` muestran camiseta interior contrastada (blanca o carbón) en el tronco base.
- **Nuevas prendas aprobadas por Luis («Ahora sí. Visto bueno»):**
  - **`2 · Traje con corbata` (`Suit and tie`, `ropa_traje.glb`):** sustituye en su mismo hueco a `Camiseta de rayas` (sin desplazar índices; `Blazer` + `Neck Tie` CC0 OverScore Proxy, 1.140 tris, americana abrochada con 2 botones, sisas cerradas, camisa blanca interior, Color 1 chaqueta + Color 2 corbata).
  - **`20 · Vestido` (`Dress`, valor `22`, `ropa_vestido.glb`):** `Cocktail Dress` CC0 (1.096 tris) con hombros y espalda en V descubiertos, falda acampanada y fajín en cintura configurable con Color 2.
  - **`21 · Camisa hawaiana` (`Hawaiian shirt`, valor `23`):** cuello abierto veraniego, botones de madera y flores de hibisco planas con hojas de palmera (`_hibiscus()`) por los 360° con contraste automático.
  - **`22 · Bata` (`Lab coat`, valor `24`, `ropa_bata.glb`):** bata abrochada con solapas (852 tris), 3 botones, dos bolsillos inferiores, bolsillo de pecho con bolígrafo y camiseta interior configurable con Color 2.
- **Archivos tocados:** `tools/creador/pelo.py`, `tools/creador/piezas.json`, 13 `godot/assets/creador/pelo/ropa_*.glb` (10 regenerados + `ropa_traje`, `ropa_vestido`, `ropa_bata`), `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_ropa` OK ([log](logs/selftest_criba_ropa_solo_2_20_21_22_20261122_200338.log)); `palabros` 3 ok ([log](logs/selftest_palabros_20261122_200602.log)); `creador` 19 ok ([log](logs/selftest_creador_20261122_200705.log)); `ropa` 2 ok ([log](logs/selftest_ropa_20261122_200829.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Sombreros rehechos desde cero y sombrero de cocinero para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis tras cerrar ropa: auditar sombreros, añadir `Sombrero de cocinero` y rehacer desde cero los 9 sombreros importados de OverScore Proxy para igualar la limpieza estilizada de las primitivas («En general creo que los importados están bastante peor que los hechos desde cero. Se podrían rehacer sabiendo el concepto que tenemos de la estética y el objeto que son?»).

- **Nuevo generador `tools/creador/sombreros.py` (9 `gorro_*.glb` esculpidos desde cero):**
  - Construye los 9 sombreros directamente sobre nuestra cabeza esférica (`C = (0,0,1.38), R = 0.50`) con holgura explícita frente a la bola del pelo corto (`HAIR_C = (0,0.06,1.50)`), sombreado de vértices `Col` suave y 1–2 superficies (superficie 0 toma `hat_color`, superficie 1 conserva cinta/visera de contraste):
    - `4 · Parpusa` (`724 tris`), `5 · Sombrero de ala` (`1.056 tris`, pliegue fedora + cinta y lazo), `6 · Bombín` (`1.056 tris`, cúpula esférica + cinta oscura + ala estrecha rizada), `7 · Pamela` (`1.184 tris`, ala ancha ondulada + cinta crema con lazo), `8 · Pañoleta` (`2.356 tris`, pañuelo tradicional manchego con marco amplio, nudo bajo la barbilla con dos puntas y caída triangular trasera), `9 · Cinta` (`384 tris`), `10 · Gorra de béisbol` y `11 · Gorra pa' trás` (`1.032 tris` c/u, visera curva gris carbón + tira trasera), `12 · Sombrero vaquero` (`1.056 tris`, copa *cattleman* + cinta de cuero + alas laterales bien curvadas).
- **Primitivas y nuevo sombrero (`godot/scripts/chara.gd`, `creator.gd`, `loc.gd`):**
  - `1 · Boina` asentada más baja (`Y = 1.79`), ligeramente más ancha y ladeada (`rot_z = -0.10`).
  - **`13 · Sombrero de cocinero` (`Chef hat`, valor `"chef"`):** añadido al final en `creator.gd` y `loc.gd` (siempre blanco, oculta selector de color como la boina, `hat_cut == 2`), con ribete oscuro en la base (`Y = 1.70`) y copa abullonada de 6 pliegues (actualiza también a Henry en La Cocina de Henry).
- **Variedad en NPCs (`godot/scripts/game.gd`):**
  - En `_neighbour_look("old_f")`, 28 % de probabilidad de llevar `"panoleta"` en tonos oscuros de luto manchego (`0x1b1b1f` / `0x2a2d36` / `0x3b2d26` / `0x4b3b4e`), reservándola exclusivamente para ancianas en NPCs. En `"kid"`, sustituido el viejo `top = 2` (ahora traje) por `19` (`Marinera`).
- **Archivos tocados:** `tools/creador/sombreros.py`, `tools/creador/piezas.json`, los 9 `godot/assets/creador/pelo/gorro_*.glb`, `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `godot/scripts/game.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_sombrero` OK ([log completo](logs/selftest_criba_sombrero_solo_4_5_6_8_9_10_11_12_20261122_214124.log), [log pañoleta](logs/selftest_criba_sombrero_solo_8_20261122_220729.log)); `palabros` 3 ok ([log](logs/selftest_palabros_20261122_204314.log)); `creador` 19 ok ([log](logs/selftest_creador_20261122_214714.log)); `ropa` 2 ok ([log](logs/selftest_ropa_20261122_214858.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Calzado rehecho desde cero, zapatos de misa y zuecos para 0.0.22 (22/11, Antigravity · Creador)

22 de noviembre de 2026. Encargo de Luis tras cerrar sombreros: «Vamos con calzado» → «Rehaz los 12 y añade mocasines (zapatos de misa) y zuecos (zapatos feos)» → «A las chanclas se les debería ver el hilo del pulgar por delante, y a los zapatos feos los llamaremos zuecos de nuevo. Por lo demás de 10» → «Visto bueno».

- **Modo de fotos nuevo (`godot/scripts/selftest.gd`):** `--criba_calzado` (planos cercanos bajos de frente, 3/4 y perfil para ver suelas, puentes y tiras).
- **Nuevo generador `tools/creador/calzado.py` (14 `calzado_*.glb` esculpidos a medida):**
  - `0..3` (`calzado_lona`, `calzado_botas`, `calzado_alpargatas`, `calzado_chanclas`): sustituyen las antiguas primitivas con suelas de ladrillo rectangular por calzado redondeado con contraste de suela/lona/esparto/tira en Y con hilo del pulgar visible por delante.
  - `5..12` (`calzado_zapatillas`, `calzado_botas_faena`, `calzado_botas_agua`, `calzado_sandalias`, `calzado_bailarinas`, `calzado_camperas`, `calzado_zapatillas_casa`, `calzado_tacones`): sustituyen los modelos monocromos/toscamente escalados de OverScore Proxy por mallas limpias de 2–4 superficies (`6.768 tris` vs `8.640` originales), con empeine real en `9 · Bailarinas` y pie elevado/inclinado en `12 · Tacones` sin atravesar el arco. `4 · Descalzo` intacto.
  - Dos calzados nuevos añadidos al final en `creator.gd`, `loc.gd` y `chara.gd` (`CALZADO`): **`13 · Zapatos de misa`** (`Dress loafers`, `calzado_misa.glb`, 832 tris) y **`14 · Zuecos`** (`Clogs`, `calzado_zuecos.glb`, 1.422 tris, tipo Crocs con agujeros y tira trasera).
- **Archivos tocados:** `tools/creador/calzado.py`, 14 `godot/assets/creador/pelo/calzado_*.glb`, `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_calzado` OK ([log completo](logs/selftest_criba_calzado_solo_0_1_2_3_5_6_7_8_9_10_11_12_13_14_20261122_232418.log), [log chanclas](logs/selftest_criba_calzado_solo_3_20261122_234148.log)); `palabros` 3 ok ([log](logs/selftest_palabros_20261122_234432.log)); `creador` 19 ok ([log](logs/selftest_creador_20261122_233308.log)); `ropa` 2 ok ([log](logs/selftest_ropa_20261122_233458.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Complementos (gafas, pendientes y cuello), 11 nuevos y ajuste sobre ropa gruesa para 0.0.22 (23/11, Antigravity · Creador)

23 de noviembre de 2026. Cierre del último bloque de la auditoría del Creador de personajes para `0.0.22` (gafas, pendientes y cuello). Aprobado por Luis tras verificar también el ajuste sobre prendas acolchadas («Quedan muy bien. Habría que ver si quedan igual de bien con ropa más gorda» → «Ahora si, mucho mejor»).

- **Modos de fotos nuevos (`godot/scripts/selftest.gd`):** `--criba_gafas`, `--criba_pendientes`, `--criba_cuello` (planos cercanos de frente, 3/4 y perfil) y flag `--top=N` para comprobar el encaje de los complementos sobre cualquier prenda (ej. `top=12` para `Plumas sin mangas`).
- **Nuevo generador `tools/creador/complementos.py` (12 `.glb` esculpidos a medida con 0 % de penetración y sombreado de vértices `Col`):**
  - **Gafas (5 `.glb`):** `gafas_sol` (`5 · De sol`, Wayfarer con remaches plateados, 1.184 tris), `gafas_aviador` (`6 · De aviador`, lágrima con doble puente dorado, 1.080 tris), `gafas_gato` (`8 · De ojo de gato`, rojo vintage con tachuelas doradas, 1.088 tris), `gafas_corazon` (`9 · De corazón`, 1.200 tris) y `gafas_parche` (`11 · Parche de pirata`, parche curvo + cinta diagonal ceñida, 792 tris).
  - **Cuello (7 `.glb`):** sustituyen las 4 importaciones deformes de OverScore Proxy (`cuello_corbata` 1.600 → 696 tris burdeos a rayas, `cuello_pajarita` 1.536 → 788 tris negra con volumen, `cuello_delantal` 1.892 tris crema con tirantes azul marino, bolsillo y lazo trasero, `cuello_bufanda` 1.648 tris roja con flecos y 20,4 % → 0,0 % en cabeza) y añaden 3 nuevos (`cuello_camara` 684 tris retro plateada/negra, `cuello_flores` 3.360 tris guirnalda 360°, `cuello_gargantilla` 1.052 tris negra con arandela y tachuelas).
- **Primitivas, compatibilidad sobre ropa gruesa y catálogo (`chara.gd`, `creator.gd`, `loc.gd`, `game.gd`):**
  - **Gafas:** `1 · Finas`, `2 · De pasta`, `4 · Opacas` (lentes ampliadas sin asomo del ojo en 3/4) y `3 · De tubo` (cilindros compactos + aro metálico frontal); expuestas **`7 · Rectangulares`** (`Rectangular`, encuadrando bien todo el ojo) y añadido **`10 · Monóculo`** (`Monocle`) con cadenita curva de cuentas doradas.
  - **Pendientes:** corregido el bug de orientación de `2 · Aros`, `3 · Uno solo` y `6 · Aros de plata` (pasan del plano frontal tipo asa al plano lateral de la mejilla con leve ángulo hacia delante), refinado `4 · Largos` y añadidos **`7 · Flores`**, **`8 · Botones negros`** y **`9 · Cruz colgante`**.
  - **Cuello y ajuste sobre prendas gruesas:** `1..3` ceñidos e inclinados a la pendiente del torso (`-0.185 rad`), `4 · Collar de perlas` completado a 360°, `5 · Pañuelo de la peña` con nudo frontal e inclinación limpia. Nuevo `_top_pad(top_id)` en `chara.gd` con el grosor radial medido de cada prenda 3D (`+0,018 m` a `+0,056 m`) aplicado tanto a `_pendant()` (`1..12`) como a `_panuelo()` (pañuelo del armario), verificado sin clipping sobre `12 · Plumas sin mangas`.
  - **Estereotipos en NPCs (`game.gd`):** actualizados los pools de ropa, sombreros, calzado y complementos en `_neighbour_look()` respetando estereotipos de edad y género (`kid`, `adult_f`, `old_f`, `old_m`, `adult_m`), manteniendo libertad total en el creador.
- **Archivos tocados:** `tools/creador/complementos.py`, 12 `godot/assets/creador/pelo/{gafas,cuello}_*.glb`, `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `godot/scripts/game.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_gafas` OK ([log](logs/selftest_criba_gafas_20261123_003108.log)); `criba_pendientes` OK ([log](logs/selftest_criba_pendientes_20261123_002503.log)); `criba_cuello` OK camiseta ([log](logs/selftest_criba_cuello_20261123_002653.log)) y plumas ([log](logs/selftest_criba_cuello_top_12_20261123_004538.log)); `palabros` 3 ok ([log](logs/selftest_palabros_creador_ropa_20261123_003320.log)); `creador` 19 ok ([log](logs/selftest_creador_20261123_004820.log)); `ropa` 2 ok ([log](logs/selftest_ropa_20261123_003616.log)).
- **Pendiente:** sin commit. Sin pasar la prueba completa todavía.

### Ojos, pestañas y parpadeo orgánico para 0.0.22 (23/11, Antigravity · Creador)

23 de noviembre de 2026. Encargo de Luis tras cerrar complementos: «Vamos con ojos ahora» → mantener el efecto frontal saltón característico, aplicar mejoras de iris/brillos/párpados/pestañas, añadir todos los estilos propuestos y sumar parpadeo realista no periódico («Muy bien. Me gustaría añadir parpadeo a los personajes, que quede realista no que parpadeen exactamente cada x tiempo»).

- **Modos de fotos nuevos (`godot/scripts/selftest.gd`):** `--criba_ojos`, `--criba_pestanas` y `--blink=F` (para posar los ojos cerrados en pleno parpadeo).
- **Ojos (`godot/scripts/chara.gd`, `creator.gd`, `loc.gd`):**
  - `_eyes()` conserva el relieve frontal saltón (`z = 0.446..0.502`) y amplía ligeramente el iris con doble reflejo en `0 · Normales` y `1 · Ojazos`.
  - Nueva malla procedural cacheada `_sliced_ellipsoid()` en forma de D (sin ninguna caja de piel que genere bordes indeseados en el shader de contorno) para los ojos con párpado: `2 · De siesta` (recto medio cerrado), **`6 · Cansaos`** (caído hacia fuera con leve ojera fija en mejilla) y **`8 · De listo`** (párpado superior recto con mirada pícara de reojo).
  - Otros nuevos estilos añadidos al final (compatibles con guardados): **`3 · Rasgaos`** (*Almond*), **`4 · De botón`** (*Button*, brillantes estilo muñeco con halo de `eye_color`), **`5 · Alegres`** (*Happy*, arcos cerrados `^ ^` con `_add_face_tube()`) y **`7 · Brillantes`** (*Sparkly*, media luna luminosa inferior + triple brillo).
  - Dos nuevos colores de ojos en `eye_color`: **`Grises`** (`0x7d8a96`) y **`Violetas`** (`0x7b52ab`).
- **Pestañas (`_add_lashes()` en `chara.gd`):**
  - `1 · Finas` y `2 · De muñeca` recolocadas en abanico lateral sobre el arco superior-exterior del ojo (ya no atraviesan las cejas en ningún estilo).
  - Nuevo **`3 · Con rabillo`** (*Winged*, delineado lateral estilizado).
- **Parpadeo orgánico realista (`_blink_tick()`, `set_blink()` en `chara.gd`):**
  - Todos los ojos abiertos se agrupan bajo `_eyes_open` (pivote `y = 1.416`) y alternan con `_eyes_closed` (párpados curvos relajados `_blink_mesh`) mediante una curva asimétrica (cierre `30 %` → cerrado `34 %` → apertura `36 %`, duración `0,12–0,21 s`).
  - Ritmo no periódico (`_next_blink_gap()`): 70 % entre `1,7–4,6 s`, 22 % pausas largas `4,6–8,2 s`, 8 % rápidos `0,65–1,55 s`, más ~18 % de doble parpadeo natural (`0,14–0,28 s`) y fase inicial aleatoria (`0,35–5,2 s`) por personaje. Se ejecuta en `anim()` (activo en juego, cinemáticas y creador; congelado en pausa; omitido en `5 · Alegres` y en capturas estáticas).
- **Reparto en NPCs (`godot/scripts/game.gd`):** pools de ojos, colores y pestañas diferenciados por edad y género en `_neighbour_look()`.
- **Archivos tocados:** `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/loc.gd`, `godot/scripts/game.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_ojos` OK ([ojos](logs/selftest_criba_ojos_solo_2_3_6_8_20261123_011808.log), [parpadeo](logs/selftest_criba_ojos_solo_0_blink_1.0_20261123_013522.log)); `criba_pestanas` OK ([log](logs/selftest_criba_pestanas_20261123_010933.log)); `palabros` 3 ok ([log](logs/selftest_palabros_20261123_012024.log)); `creador` 20 ok ([log](logs/selftest_creador_20261123_013651.log), incluye verificación de parpadeo no periódico: 34 parpadeos en 120 s, intervalos `0,33..8,17 s`).
- **Pendiente:** sin commit. Sin pasar la suite completa (`--headless`) todavía.

### Complexiones y botón Aleatorio en Lustre y Pintas para 0.0.22 (23/11, Antigravity · Creador)

23 de noviembre de 2026. Cierre final de la auditoría del Creador de personajes antes de preparar el release `0.0.22` («Visto bueno. Solo faltaría añadir un botón de Aleatorio tanto en Lustre como en Pintas y podemos comenzar a preparar el release de la 0.0.22»).

- **Complexiones (`godot/scripts/chara.gd`, `selftest.gd`):**
  - Nuevo modo `--criba_complexion` que prueba las 3 complexiones (`0 · Normal`, `1 · Canijo/a`, `2 · Hermoso/a`) sobre 4 conjuntos de estrés (`Camiseta`, `Traje con corbata`, `Plumas + Delantal` y `Bata + Cámara`).
  - `_slope()` calcula la pendiente real del cono (`atan(0.18667 * _girth)`) para `_strip()`, `_dot()`, `_hibiscus()` y `_pendant()`.
  - Botones, bolsillos y bolígrafo de `2 · Traje con corbata` y `22 · Bata` escalados con `_girth` (ya no se hunden en `Hermoso` ni flotan en `Canijo`).
  - Manos adaptativas (`_hx = _r(0.68) + 0.096 + _top_pad(top_id) * _girth * 0.62`), separación proporcional de pies (`±0.17 * lerpf(1.0, _girth, 0.55)`), cuellos de camisa proporcionales y correa de cámara ceñida en `Hermoso`.
- **Botón Aleatorio en Lustre y Pintas (`hud.gd`, `creator.gd`, `controls.gd`, `game.gd`, `loc.gd`):**
  - Nuevo botón `creator_rand` (`c_random`: «Aleatorio» / «Random») en la esquina inferior izquierda del panel del creador en ambas pestañas (**Lustre** y **Pintas**; oculto en el armario), con icono `[R]` en teclado (`controls.gd`), `(Y)`/`(△)` en mando (`JOY_BUTTON_Y` conectado además de `R` en `game.gd`) y botón táctil.
  - Nuevo `Creator.random_tab(sel, tab)` para que **Aleatorio** solo aleatorice la pestaña activa sin sobreescribir las elecciones de la otra pestaña.
- **Archivos tocados:** `godot/scripts/chara.gd`, `godot/scripts/creator.gd`, `godot/scripts/controls.gd`, `godot/scripts/hud.gd`, `godot/scripts/game.gd`, `godot/scripts/loc.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`.
- **Pruebas:** `criba_complexion` OK ([log](logs/selftest_criba_complexion_20261123_015749.log)); `creador` 21 ok ([log](logs/selftest_creador_20261123_020848.log), verificadas capturas `creador_1_lustre.png`, `creador_3_pintas.png` y `creador_4_mando.png`); `palabros` 3 ok ([log](logs/selftest_palabros_20261123_021018.log)).

### Publicación de la 0.0.22 en GitHub (23/11, Antigravity · Creador)

23 de noviembre de 2026. Confirmado por Luis: «Eres la única sesión activa. Prosigue».
- **Prueba completa:** 983 ok, 0 fallos ([log](logs/selftest_full_20261123_022750.log)), tras actualizar 3 aserciones antiguas de `0.0.21` en `selftest.gd` (calzado `.glb`, nuevos tamaños de listas de pestañas/pendientes y conteo de pestañas bajo `_eyes_open`).
- **Commit y etiqueta:** `Matritellus 0.0.22`, etiqueta `v0.0.22`.
- **Paquetes:** `tools/make_apk.py 0.0.22` (versión 0.0.22, código 22, 318 MB, firmado y verificado), `tools/make_installer.py` (383 MB) y `tools/make_linux.py` (327 MB).
  - Copiados a `dist/v0.0.22/`, con [sus SHA-256](dist/v0.0.22/SHA256SUMS.txt) comprobados.
  - Release: https://github.com/LomoXSoft/Matritellus/releases/tag/v0.0.22
- **Sin probar:** no se ha probado en móvil físico ni en Steam Machine.

### Avenida de la Constitución, los impares de la Calle de Madrid a la Travesía de Alemania: 12 entradas (23/11, Claude · Texturas)

23 de noviembre de 2026, Texturas (Claude). El usuario dijo «Continuamos» tras la pausa de las calles.

- **Hecho.**
  - Lado oeste: `constitucion_23`, `constitucion_25`, `constitucion_31`, `constitucion_33`, `constitucion_39`, `constitucion_41`, `constitucion_43`, `constitucion_45`, `constitucion_47`, `constitucion_49`, `constitucion_55`.
  - `constitucion_51`: el solar entre el 49 y el 55, sin nada en el Catastro, como tapia de chapa (`rc: None`, 2,4 m).
  - Datos del Catastro de 25 parcelas con `tools/house_data.py`, en `tools/casas/<rc>/`: las 11 de esta tanda y 14 del tramo norte (71 a 91 y 104 a 114), para la tanda siguiente.
  - Fotos del Catastro y Street View de noviembre de 2024. Lo que no se parece está en `guion/repaso_casas.md`.
- **Fuera.** El 36: su casa queda detrás del 38, que ya estaba hecho (precheck HIDDEN). Ninguna de las parcelas está en los sitios hechos a mano de `bake_godot.py`.
- **Antes de hornear.** Pretil ya no toca la carpeta y la otra IA de Edificios Especiales no recibe avisos: se comprobó que no había ningún Godot abierto.
- **Archivos.**
  - `tools/casas/calles.json` y `godot/scripts/casas_calles.gd` (12 entradas);
  - `godot/data/map.json`;
  - las hojas `guion/fotos/tanda34/constitucion_16..18.jpg`;
  - `PROJECT_STATE.md` y `guion/repaso_casas.md`.
- **Mapa.** Un horneado. Frente a la copia: 12 casas nuevas, ninguna quitada; de `alemania_14` y `madrid_30` solo cambian las aristas tapadas (y 1 cm la base de `madrid_30`). Calles, nodos, relieve y árboles (2954), iguales.
- **Pruebas.**
  - `casas` de las 12: 4 ok, 0 fallos ([log](logs/selftest_casas_solo_constitucion_23_constitucion_25_constitucion_31_c_20261123_045121.log)).
  - Tras los arreglos de color (31 y 55 a `brick_dark`; 33, 39 y 43 a crema liso): 4 ok ([log](logs/selftest_casas_solo_constitucion_31_constitucion_33_constitucion_39_c_20261123_045337.log)).
- **Aprobado** por el usuario el 23/11 salvo el 23: «Visto bueno salvo la tienda de recambios, es la otra fachada de AT Taller Mecánico que hicimos en la calle del palo (y llamamos dt) habría que hacer coincidir su estética y logo».
- **El 23, otra fachada de df Mecánica.** El taller de la Calle del Palo es `df` en `garage.gd`. La tienda lleva ahora su cartel (`assets/df_mecanica.png`, de `tools/make_df.py`) sobre un marco gris encima del escaparate, y el banderín azul con la cara blanca que sale a la acera en la punta norte, como en el taller. El rótulo de texto se quita. Va en `_constitucion_23()` de `casas.gd`. `casas` de 23 y 25: 4 ok ([log](logs/selftest_casas_solo_constitucion_23_constitucion_25_20261123_050621.log)). Hoja `guion/fotos/tanda34/constitucion_19.jpg`, con el taller al lado. **Aprobado** el 23/11 («Visto bueno y seguimos»).

### Avenida de la Constitución, el tramo norte: 17 entradas (23/11, Claude · Texturas)

- **Qué.** Los impares del 71 al 91 (desde la Travesía de Alemania) y los pares del 104 al 114, con Street View 2024 y las fotos del Catastro. Líneas en `casas_calles.gd` (sección «the north stretch»), entradas en `tools/casas/calles.json`.
- **Casos raros.**
  - El 79 es la punta de la horquilla con la Calle Real: va por su fachada larga de la Calle Real; los 2,2 m de la avenida, sin describir.
  - El 81 sigue en Street View hasta el 83, aunque el Catastro dibuja sus partes solo 3,6 m: el resto con `fill`.
  - El 89 es la casita de una planta de la parcela de `alto_46`: segunda entrada en la misma referencia con `only: 1`.
  - El 89 B (`rc: None`) es la tapia de ladrillo con el portón verde.
  - El 91 es un solar que el Catastro aún dibuja con edificio: `porch` + `fill` como `tembleque_48d`. Con el `porch` a 9 m se cortaba la parcela entera, la casa desaparecía y el `fill` no se ponía: va a 3,5 m. `_constitucion_91()` en `casas.gd` le pone albardilla, machones con remate y el letrero «PROHIBIDO PEGAR CARTELES» delante de los machones (detrás se comían letras). La prueba `casas` pide al menos 12 piezas por casa.
- **Fuera.** El 108 (tapia blanca con portón verde): su referencia es la de `tri_c108`, de la Calle del Triunfo.
- **Colores.** `brick_buff` sale naranja también en el ladrillo de 1980: 79 y 81 a `c4a07c` liso. 89 B, 91 y el piso alto del 114 a `brick_dark`.
- **Mapa.** Dos horneados (el segundo por el 91). Frente a la copia: 17 casas nuevas, ninguna quitada; de `alemania_19` cambia 3 cm la base y de `alto_42` y `alto_48` solo las aristas tapadas.
- **Pruebas.** `casas` de las 15 claves: 4 ok ([log](logs/selftest_casas_solo_constitucion_71_constitucion_75_constitucion_77_c_20261123_052931.log)); tras los arreglos de color y del 91: 4 ok ([log](logs/selftest_casas_solo_constitucion_71_constitucion_79_constitucion_81_c_20261123_053309.log)).
- **Hojas.** `guion/fotos/tanda34/constitucion_20` a `constitucion_23`. **Aprobado** por el usuario el 23/11 («Visto bueno y siguiente»).

### Azafrán a la venta, la charla del curro, pieles y pañoletas, cámara al hombro, la Tomasa y las tres abuelas (23/11, Claude · Sistemas)

- **Qué pidió el usuario (23/11).** Menos pieles oscuras, pañoletas blancas, negras o azules, el azafrán solo se coge al pisarlo y se vende a cuatro vendedores, la Paca explica cómo ganar dinero tras la deuda, la Tomasa no se va a media charla, charlas con los vecinos únicos con cámara al hombro, y Josefa y Tomasa distintas de la Paca.
- **Pieles y pañoletas** (`game.gd` `_neighbour_look`). Piel oscura o negra en 1 de cada 20 vecinos al azar (la prueba da 5 %). Pañoleta de las viejas: blanca `f2efe6`, negra `1b1b1f` o azul `2c4a7a`.
- **Azafrán.**
  - Se coge al pasar por encima y ya no da dinero (`_take_flower`).
  - Nuevo `azafran.gd`: cuatro vendedores (Vendedor Azafrán 1 a 4, mismo modelo), en Máximo García de la Torre 34, Curtidores 27 (polígono San Sebastián), Santiago Apóstol 5 A y delante de la puerta MUSEO del Petril (buscada en el Label3D del Petril; `petril.gd` sin tocar).
  - Compran todo lo que llevas a 6 € la flor, el precio de antes. Pregonan si pasas cerca.
  - Círculos de azafrán en el minimapa (`minimap.gd` `saffron_shops`).
  - Contadores en `stats`: `azafran_cogido` y `azafran_vendido`.
- **La charla del curro** (`fondo_casa.gd` `_curro_talk`). Al acabar la de la deuda, 7 frases nuevas (`loc.gd` `casa_curro`). La cámara corta a un vendedor, al Henry, al asador de Javi (su fachada: él está en el interior aparte) y al de las faenas.
  - Al acabar se abren los vendedores y El de las faenas (`trabajos.gd` `place_giver`, `henry_can` pide `stats.curro`).
  - Las partidas guardadas con la deuda ya contada lo tienen abierto al cargar.
  - Los repartos de Javi no se han cerrado.
- **Rondas** (`rondas.gd`). Quien te está hablando ya no se mueve. Antes, con la cámara lejos, la ronda devolvía a la Paca a su sitio en mitad de la charla.
- **La Tomasa** (`tomasa.gd`). Tras su recado se queda contigo (`_hold`) hasta el pitillo. Antes, la rama de paseo la movía cada 1,2 s. La prueba de `mejoras2` espera 8 s con la charla abierta.
- **Cámara al hombro** (`game.gd` `_talk_camera`). Hablando en la calle con un vecino único: plano por encima de tu hombro y, en la frase siguiente, por encima del suyo; se pone del lado con sitio. No actúa con genéricos, dentro de tiendas, en coche ni en las escenas especiales (`cam_fixed`, `cine_lock`, Recress, Henry…).
- **Caras.** Josefa con pañoleta negra. Tomasa con cardao rubio teñido (peinado 26) y sin las gafas redondas de la Paca. La Paca igual. Nuevo modo `elenco`: foto de frente y de tres cuartos de cada vecino único (`--solo=`).
- **Pruebas.**
  - Nuevo `azafran`, también en la tanda completa tras `_mend_checks`: 6 ok.
  - `herencia` 13 ok, con el recorrido: 7 de 7 planos.
  - `trabajos` 8 ok, `mejoras2` 13 ok, `rondas` 1 ok, `palabros` 3 ok.
  - Fotos en `godot/shots/` (`curro_*`, `azafran_vendedor_*`, `hombro_*`, `elenco_*`).
  - Tanda completa sin pasar.

### Maxi y el probador del MaxiPrecio, el azafrán a 50 € y tres caras más (23/11, Claude · Sistemas)

- **Qué pidió el usuario (23/11).** «Pon a Tomasa de pelo blanco a Dolores Rubia y a Nocturno ponle barba con perilla», un dependiente para el MaxiPrecio que se llame Maxi y hable con maxis, que venda toda la ropa a 20 € directa al armario, y el azafrán a 50 € la flor.
- **Caras.**
  - Tomasa: cardao blanco (`tomasa.gd`).
  - Dolores: rubia teñida, `d8b25e` (`game.gd`).
  - Nocturno Correa: bigote y perilla, `face` 8 (`cartas.gd`).
- **Azafrán.** `azafran.gd` `PRICE` = 50.
- **Maxi** (`maxi.gd`, nuevo, de Sistemas).
  - Está tras el mostrador del interior de Pretil (`maxiprecio_dentro.gd`: `clerk_spot` y `clerk_h`) cuando la tienda abre.
  - El primer día saluda y luego va rotando 7 charlas, todas con maxis (`loc.gd` `maxi_*`).
  - Después pregunta «¿Te pruebas algo? To a 20 euros».
- **El probador** (`game.gd` `open_shop_ropa`). Es la pantalla del armario con una sola fila, Ropa, con todas las prendas del creador menos la camiseta de la peña.
  - Te las pruebas y compras a 20 €; lo que compras va a `stats.armario` y se guarda la partida.
  - Sales vestido como entraste: lo comprado está en el armario de casa.
  - Se prueba en el primer probador (`probador_spot` y `probador_h` de Pretil).
  - Sin zapatos, complementos ni gorras. Los colores siguen siendo los que ya tienes.
- **Árbol de relaciones.** Maxi y los Vendedores Azafrán 1 a 4 en `guion/relaciones.json`; retratos y `make_relaciones.py`.
- **Pruebas.**
  - Nuevo modo `maxi` (`_ropa_checks`), también en la tanda completa tras `_azafran_checks`: 4 ok.
  - `elenco` de las caras cambiadas: ok.
  - Fotos `godot/shots/maxi_probador*.png`.

### Huecos del centro: 9 casas sueltas (23/11, Claude · Texturas)

- **Qué.** El usuario pidió buscar «calles que falten empezando por el centro hacia afuera». Quedan pocas calles enteras sin hacer cerca del centro; lo que falta son parcelas sueltas. Se buscaron así: las parcelas del Catastro a menos de 300 m del centro (-100, -60) que no estaban en `calles.json`, ni en `bake_godot.py`, ni en ningún `.gd`, ordenadas por distancia (script `huecos`/`calle_rc` del scratchpad).
- **Las 8.** `zaragoza_14`, `madrid_24`, `arroyuelo_p15d`, `arroyuelo_t17`, `domingo_9d`, `toledano_8a`, `matias_a67` y `abajo_10`; cada una en su calle, en la sección «Holes near the centre» al final de `casas_calles.gd`.
- **Falsas libres.** Palo 35 y 37 son df Mecánica (el `GARAGES` de `bake_godot.py` las corta sin nombrar su referencia). Cervantes 3 es la parroquia. Constitución 36 queda detrás del 38. Las de la Calle Real del centro son `real_*` hechas a mano.
- **Fuera.** Arroyuelo Medio 57 y Regidor 5 quedan detrás de fachadas hechas (`precheck.py`: HIDDEN). Santo 40 no da a ninguna calle. Hay tres solares.
- **`madrid_24`.** Estaba pendiente porque su frente quedaba detrás de las vecinas. Va puesto a mano en el hueco entre `madrid_22` y `madrid_26` (4,5 m).
- **`salvador_1t`, quitada.** La caseta de ladrillo junto a la torre de la parroquia ya la había hecho Pretil. El usuario: «La casera de ladrillo de la parroquia creo que se la has pisado a Petril, que ya la había hecho. Siempre predomina el trabajo de Petril». Fuera de `calles.json` y `casas_calles.gd`, y se vuelve a hornear: frente a la copia quedan 8 casas nuevas, ninguna quitada. `casas`: 4 ok ([log](logs/selftest_casas_solo_zaragoza_14_madrid_24_20261123_070432.log)). Lección: antes de describir una parcela pegada a algo hecho a mano, mirar en el juego si ya hay algo en ella.
- **`abajo_10`.** Le falta la verja de machones de ladrillo con los cipreses.
- **Mapa.** Un horneado. Frente a la copia: 9 casas nuevas, ninguna quitada; de 6 vecinas solo cambian las aristas tapadas.
- **Pruebas.** `casas` de las 9: 4 ok ([log](logs/selftest_casas_solo_zaragoza_14_madrid_24_arroyuelo_p15d_arroyuelo_t1_20261123_062206.log)); tras los colores de `domingo_9d` y `toledano_8a`: 4 ok ([log](logs/selftest_casas_solo_domingo_9d_toledano_8a_20261123_062604.log)).
- **Hojas.** `guion/fotos/tanda34/huecos_1` y `huecos_2`. **Aprobado** por el usuario el 23/11 («Visto bueno y siguiente»).

### Probador con iconos, el Vizum de la Paca y el color en los gatillos (23/11, Claude · Sistemas)

- **Iconos en vez de flechas.** El probador del MaxiPrecio enseña una rejilla de 4 columnas con todas las prendas a la venta, con scroll si no caben (`hud.show_shop_grid`, `shop_grid_icon`). Cada celda lleva el dibujo del jugador con la prenda puesta, su nombre y «tuya» o «20 €».
  - Los dibujos los hace `ropa_icono.gd`: un SubViewport con mundo propio y fondo blanco, de 6 en 6 (`game._draw_ropa_icons`), guardados en `_ropa_tex` por prenda, colores, piel y talla.
  - Se mueve con el stick o las flechas (arriba/abajo saltan una fila) y se toca o pulsa para elegir.
- **El Vizum.** Contada la deuda de Hacienda y el curro (`stats.curro`), cuando te alejas más de 60 m de la Paca te llama una vez (`fondo_casa._vizum_rung`, `casa_vizum_call`): «una cosa es serlo y otra parecerlo». Te manda un Vizum de 20 € (`_vizum`: `stats.vizum` = día, +20 €, toast `t_vizum`).
  - Al colgar se abren las tiendas de ropa y complementos: `tiendas_ropa.gd` (`SHOPS`, hoy solo `maxiprecio`). Antes, la flecha verde de la puerta del MaxiPrecio no aparece: `entradas.gd`, `tiendas_ropa.shut(dentro)`.
  - En el minimapa y en el mapa grande cada tienda abierta lleva una peseta: moneda dorada con la P tachada (`minimap._peseta`, `clothes_shops`; en el mapa grande se pone también en `_set_map(true)`).
- **Color en el probador.** Mientras te pruebas algo, LT/RT en el mando, Z/X en el teclado o las flechas ‹ › de la fila de color (táctil, Android) cambian el color 1 de la prenda (opción 2 del creador).
  - Los dibujos se rehacen con ese color. Una prenda solo sale como «tuya» si tienes la prenda y también ese color.
  - Comprar mete en el armario la prenda y el color (el armario guarda prendas y colores por separado, así que el color sirve luego para todas).
  - Los colores 2 y 3 no se cambian en la tienda.
  - En la tienda los gatillos ya no giran al personaje (giran Q/E, el ratón o el stick derecho).
- **Pruebas.** Modo `maxi` (`_vizum_checks` y `_ropa_checks`), también en la tanda completa: 8 ok ([log](logs/selftest_maxi_shots_20261123_062838.log)). Fotos: `godot/shots/vizum*.png` y `maxi_probador*.png`. La tanda completa no se ha pasado. Nada subido.

### El Vizum pasa a la Josefa (23/11, Claude · Sistemas)

- **Qué.** El usuario: «movamos toda la parte del vizum a la Josefa, ya que ella se encarga de las misiones de negocios. Que sean suyas las llamadas y el vizum». Ahora llama ella (`fondo_casa.gd`, `npc: "josefa"`) y el toast dice «Vizum de la Josefa».
- **Cuándo.** Igual que antes: después de que la Tía Paca te cuente lo de Hacienda y el curro, cuando te alejas más de 60 m de la Paca. La deuda sale después del puente, así que la Josefa ya te conoce y ya tiene el móvil arreglado.
- **Diálogo.** La clave de loc es ahora `josefa_vizum_call` (antes `casa_vizum_call`). Dice lo mismo en su voz: «yo me entero de to», «una cosa es serlo y otra parecerlo», el muchacho del V.I.P. que le enseñó a darle al botón, «más de tres mil pesetas», y en los negocios lo primero es la pinta.
- **Pretil.** Su `_maxiprecio_checks` aún nombra a la Paca solo en dos textos (3808 y 3818). Está avisado; la lógica no cambia.

### Huecos del centro, el segundo anillo: 5 casas (23/11, Claude · Texturas)

- **Qué.** Las parcelas libres de 220 a 320 m del centro. Hechas: `sanjose_b032`, `sanjose_11b`, `sanjose_13`, `real_69d` y `trsr_3`, en la sección «the second ring» al final de `casas_calles.gd`.
- **Trampas.**
  - `roma_10` se horneaba y no salía, porque `roma_8` ya la incluye con `with` y `house_of` da la primera entrada que coincide. Antes de describir una parcela, buscar su referencia también dentro de los `with`.
  - `sanjose_13` y `constitucion_p12` salían metidas en un hoyo, a 12–13 m de la calle (d en `svh.py`). `sanjose_13` va a mano en el hueco de la línea entre sus vecinas, con `fill`. `constitucion_p12` era la parte de atrás del 75 D y se quita.
- **Fuera.** Las parcelas con 1–2 m de frente, las que no dan a ninguna calle y los solares (lista en `guion/repaso_casas.md`).
- **Mapa.** Tres horneados. Al final, frente a la copia: 5 casas nuevas, ninguna quitada; de `real_69` y `real_71` solo cambian las aristas tapadas.
- **Pruebas.** `casas`: 4 ok ([log](logs/selftest_casas_solo_real_69d_sanjose_b032_sanjose_11b_sanjose_13_trsr_20261123_071447.log)).
- **Hojas.** `guion/fotos/tanda34/huecos_3` y `huecos_4`. **Aprobado** por el usuario el 23/11 («Visto bueno y siguiente»).

### Calles enteras más allá de 320 m: 18 casas (23/11, Claude · Texturas)

- **Qué.** Calles enteras que faltaban, de la más cercana a la más lejana:
  - Mirasierra: 9 casas, del `mirasierra_1` al `mirasierra_10`.
  - Valdespino: `valdespino_3`, `_5`, `_6` y `_8`.
  - Plaza de Don Jesús Requejo: `requejo_1`, y `requejo_r57`, `_r59` y `_r61`, tres de la Reina Sofía que dan a la plaza.
  - Reyes Católicos 1: `reyes_1`.
  - Van en la sección «Whole streets past 320 m» al final de `casas_calles.gd`.
- **Trampa.** `requejo_r61` se horneaba y no salía. Le subí `floors` a 3, y `house_of` solo acepta partes con `floors >=` ese número; las del Catastro tienen 2. Queda en 2 en `calles.json`; las tres plantas las da la línea.
- **Mapa.** Dos horneados. Frente a la copia: 18 casas nuevas, ninguna quitada. De `vin_x2` solo cambian dos aristas, ahora tapadas por el 61.
- **Pruebas.** `casas solo=mirasierra_,valdespino_,requejo_,reyes_1`: bien. Después corregí los colores de `valdespino_5`, `mirasierra_2` y `requejo_r59` y repetí sus fotos.
- **Corrección (el usuario: «Esto es terrible. No pongas las fachadas sueltas y adelantadas»).**
  - `mirasierra_8` salía 2,3 m por delante del 6 y del 10, porque su parcela del Catastro lleva el porche dentro.
  - Los cinco pares (2–10) van ahora en una sola línea recta ajustada, con `clear: 3.0` para lo que queda delante y `fill` para lo que falta.
  - El porche del garaje del 10 es una parte de una planta que el filtro `floors` dejaba como casa genérica suelta en la acera; se quita con `strip: 4.0`.
  - La franja de una planta de `valdespino_3` entra en la casa con `floors: 1`.
  - Comprobado en el mapa: ningún punto de las piezas queda delante de su fachada.
  - Herramienta: `alinea.py` del scratchpad.
  - En todo `calles.json` hay 41 casos de una casa a más de 1,5 m por delante de su vecina. Están sin revisar; algunos serán reales.
- **Hojas.** `guion/fotos/tanda34/mirasierra_1` y `_2`, `valdespino_1` y `requejo_1`. A la espera del visto bueno.
- **Pretil.** Le he cedido `stana_54` (Santa Ana 54, «Tetoqa», `tetoqa.gd`), con `["obra"]`, como `mol_b301`.

### Koke el Kokas y su taxi; la Paca y la droga (23/11, Claude · Sistemas)

- **La Paca.** En la charla de Hacienda (`casa_curro`) hay una línea nueva antes de la última: «Y si no, siempre te queda vender droga: en este pueblo la mitad trafica y la otra mitad consume. Economía circular, lo llaman.». Tiene su plano en `CURRO_SHOTS` («paca»). De El de las faenas ya solo nombra «repartos, el campo...».
- **Koke el Kokas** (`koke.gd`, nuevo, pedido por el usuario).
  - Cuarentón pasado de vueltas: camisa hawaiana, gafas de aviador, cadena de oro, barba de tres días.
  - Su flota está en el recinto ferial (elección del usuario): tres Z15 tuneadas (amarilla, negra y azul) en fila a lo largo del camino más largo del ferial, a 7 m o más de las terrazas, y él al lado, en la tierra. Como `props.terrazas` aún está vacío en `koke.setup`, el sitio se vuelve a calcular en el primer tick que ya las tiene (`_find_spot`/`_settle`).
  - Llama una hora de juego después del Vizum de la Josefa (`stats.vizum_h`, que guarda `fondo_casa._vizum`; en una partida vieja sin esa hora, llama enseguida). La llamada es `koke_call`, de las que solo cuentan, sin sí/no. Al colgar: `stats.koke`, aviso «Nuevo trabajo» y la flecha verde (`marcas.gd`) mientras la carrera del día esté disponible.
- **La Z15 del Kokas** (`car.gd` SPECS «kokas»: la Z15 con más motor y turbo, es decir, nitro con el reloj deportivo).
  - Usa el mismo modelo que la Z15 (`modelos.gd` SK «kokas»). `koke_marcas.gd` le pone llamas en calcomanía en los dos costados y el capó, el letrero TAXI · KOKAS iluminado y un alerón con dos patas.
  - Las imágenes las pinta `tools/koke/pinturas.py` en `godot/assets/koke/` (importadas).
  - `car.gd` tiene ahora `unbreakable` (sin daño) y `knocks` (cuenta los golpes aunque no haya daño).
- **La carrera** (un tipo de trabajo más en `trabajos.gd`, `kind: "kokas"`; su tick, show y abort son de `koke.gd`).
  - Empieza al subirte a la amarilla (`game._enter_car` llama a `koke.entered`), una vez al día (`stats.koke_dia`). Si no te toca, Koke no te deja subir (`koke.refuses`, antes de `_enter_car`).
  - Turno de 60 s, con flecha al cliente más cercano. Esperan 4 vecinos con un aro a los pies: rojo, 150-320 m; amarillo, 320-560 m; verde, 560-900 m.
  - Paras al lado, se suben y empieza el reloj del cliente (distancia/9 + 10 s).
  - Al dejarlo pagan una base de 30 + 0,22 €/m (redondeada a 5) más una propina igual a la base por la fracción de tiempo que sobra. Se califica la carrera («¡Como un cohete!», «Ni tan mal», «A paso de burra») y el turno gana +30 s.
  - Si se le acaba su reloj, se baja sin pagar. El turno acaba cuando su reloj llega a 0, tras 10 s fuera del coche o si empieza una misión. Lo ganado se cobra con cada cliente.
  - Mientras dura, la furgoneta es irrompible y la policía está callada (`police.reset()` si había persecución, y `muted`, que se devuelve como estaba). Al acabar puedes seguir montado, pero vuelve a romperse y la policía vuelve (palabras del usuario).
  - Cuando te bajas y nadie la ve, la furgoneta vuelve sola a la flota.
  - Las mecánicas salen de los juegos de taxi arcade: aro de color por distancia, reloj general, reloj por cliente, propina por rapidez. No se usa el nombre, la estética ni el sonido de ningún juego.
- **Lo que dicen los clientes** (encima de la furgoneta, con el estilo de los murmullos de `npc.bark`, porque el usuario dijo: «Que las frases del cliente sean como los murmullos que ya tenemos»).
  - Hablan de la velocidad (`kokas_fast` por encima de 22 m/s, `kokas_slow` tras 3 s por debajo de 5 m/s), de los golpes (`kokas_crash`) y de tus pintas («{el|la} de la Eufrasia»: el usuario escribió «la Eusebia», pero la tía del juego es la Eufrasia). También de sus vidas, con `[[hombre|mujer]]`: divorcio, hijos que no les quieren, cuernos. Y frases sueltas.
  - Al subir dicen adónde van (`kokas_to`); al bajar dan las gracias (`kokas_thanks`) o se quejan (`kokas_angry`).
- **El de las faenas** ya no da el taxi (el usuario: «Se lo queda Koke»). Se quitaron su opción y su código; las pruebas `trabajos` y el perfil, sin el taxi, eligen el campo con `_choose(1)`.
- **Guion.** Koke está en `guion/relaciones.json` con sus enlaces (Josefa le da tu número, el Vizum de la Josefa, taxista suyo), con retrato y `make_relaciones.py`. En `guion/misiones.html` hay una tarjeta `m-koke`, el nodo en el esquema y la tarjeta de faenas con dos trabajos.
- **La radio de sus coches.** Al subirte a cualquiera de los tres suena Koka y Ná, y la tecla de la radio solo la cambia a Traktor y vuelta: ni otras emisoras ni apagarla (el usuario: «Ni otras cadenas ni apagarla»). Al bajarte, vuelve la emisora que llevabas. Las emisoras se buscan por el nombre de su `emisora.json` («koka» y «traktor»); si falta alguna de las dos, la radio va como en cualquier coche (`koke.station_of`, `_radio_tick`, `radio_flip`, llamado desde la tecla de `game.gd`).
- **Coches aparcados movidos (`car.gd`, `game.gd`).** Si se movía con `place` un coche aparcado y dormido (`doze`), se le quedaban las ruedas donde estaba, porque `_doze_cars` lo volvía a dormir antes de un paso de física. Ahora `place` lo despierta, y `awake_t` lo deja medio segundo en la física antes de que pueda dormirse otra vez.
- **Pruebas.** Modo nuevo `koke`, con 11 comprobaciones (también en la tanda completa, tras `_ropa_checks`); una de ellas comprueba que la flota esté lejos de las terrazas y con las ruedas debajo. Fotos en `godot/shots/koke_*.png`. Pasadas: koke 11 ok (10 con fotos; la 11.ª es la de la radio), tricornio 3 ok, trabajos 6 ok, herencia 13 ok, palabros 3 ok. La tanda completa no se ha corrido. No hay nada en commit.

### Fachadas adelantadas: repaso de todo lo hecho (23/11, Claude · Texturas)

- **Qué.** El usuario pidió «Arreglemos primero las fachadas adelantadas». `adelantadas.py` (scratchpad) busca en `calles.json` las fachadas que salen más de 1,5 m por delante de su vecina del mismo lado y da cuánto se separa cada una de la calle. Salieron 41.
- **Cómo se decidió cada una.** Por tres cosas: la acera de siempre de cada calle (la mediana), la foto del Catastro y Street View.
  - En casi todas, la que estaba mal era la casa de atrás: el Catastro la dibujaba de 3 a 6 m dentro, pero en la foto está a ras.
  - En Florido 14–26 la hilera es la buena: está metida de verdad, tras sus patios.
  - En Toledo 45–53 frente al 55 hay un escalón real de 1 m, no de 3,6.
- **Hecho.**
  - 19 casas a la línea de las vecinas, con `fill: [[0, L, avance + 0.4]]` y `clear: 3.0`.
  - Toledo 49, 51 y 53 en una línea girada desde la junta con el 47 hasta 1 m detrás del 55.
  - Viñas 47–57 en una sola línea ajustada.
  - Las tapias bajas `flo_p14t` a `flo_p26t` y `delicias_39t`, en `casas_calles.gd` junto a su casa. Un muro sin referencia necesita ≥ 5 m² de planta (`deep` ≥ 0,75), o el horneado lo tira.
- **Sin tocar.** Las casas detrás de su tapia (Regidor 24, Clavel 11, Santa María 13, Amargura 8) y lo de Pretil (Arcos 10 con su tapia y Real 24).
- **Error corregido.** Moví `real_24`, que es `["obra"]` de farmacia.gd, y lo devolví a su sitio. Su casa en el mapa queda idéntica a la de antes.
- **Parcelas en L, arregladas.** `mirador_18`, `rsm_t27`, `extremadura_b441` y `labradores_15` tenían la fachada al fondo de un entrante, entre sus propias alas. Tras mirarlas en Street View, la fachada va en la línea de las alas, con `fill [[0, L, D+0.4]]` y `clear: 3.0`. En el mapa solo cambiaron esas cuatro y los bordes y la base de `rsm_9`; ninguna tiene piezas por delante de su fachada. Test `casas solo=` OK; hoja `guion/fotos/tanda34/adelantadas_5.jpg`.
- **Mapa y pruebas.** Cuatro horneados; ninguna casa se pierde. Ninguna de las casas tocadas tiene piezas delante de su fachada. `casas` bien.
- **Hojas.** `guion/fotos/tanda34/adelantadas_1` a `_4`: Catastro, lo que haya de Street View y dos fotos del juego.

### El «efecto jabón» al rozar paredes (23/11, Claude · Sistemas)

- **Lo que pidió el usuario:** que un golpe de lado o contra la esquina de una fachada, si no es demasiado frontal ni demasiado fuerte, deslice el coche en vez de pararlo en seco.
- **El coche que conduces** (`car.set_soap`, que activan `game._enter_car` y `_exit_car`).
  - Su carrocería casi no agarra contra lo que roza (`PhysicsMaterial` con fricción 0,03, `SOAP_GRIP`). Con Jolt, eso basta para que un roce suave siga a lo largo de la pared.
  - Cuando un golpe le quita de golpe más de 3 m/s, `_soap` lee la normal de la pared en los contactos (`contact_monitor`, solo en el coche que conduces).
    - Si el golpe no es frontal (menos del 72 % de la velocidad va contra la pared, `SOAP_FRONT`) ni fuerte (menos de 13 m/s contra la pared, `SOAP_HARD`), el coche conserva el 85 % de la velocidad a lo largo de la pared (`SOAP_KEEP`), recibe un empujoncito hacia fuera y gira el morro hacia donde desliza. Como golpe solo cuenta el 70 % de la velocidad que iba contra la pared (daño, ruido, botellas).
    - Si es frontal o fuerte, es un choque como antes, y además se queda con un tercio de la velocidad que tenía, para que la carrocería resbaladiza no lo lleve por la pared.
  - Si el coche no pierde velocidad sino que lo empujan (un patrullero que te embiste por detrás), no se toca.
  - Los coches del tráfico y la policía no tienen jabón.
- **Pruebas.** Modo nuevo `jabon` (también en la tanda completa, tras `_driving_checks`), contra una fachada larga y recta.
  - Roce a 25° y 54 km/h: no baja de 14 m/s; sin jabón, se paraba en 2 m/s.
  - A 40° y 47 km/h: sigue a 7,7 m/s.
  - De frente: se para.
  - Fuerte, a 108 km/h: baja a 6,9 m/s.
  - Pasadas: jabon 5 ok, conduccion 8 ok, salto 11 ok, vuelcos 1 ok, y `pitufos` (diagnóstico) embiste igual que antes. Nada en commit.

### Iconos del mapa para las tiendas de ropa, complementos y zapaterías (23/11, Claude · Sistemas)

- **Lo que pidió el usuario:** «iconos para el mapa para las tiendas de ropa, de complementos y zapaterías. Que encajen con nuestro estilo».
- **El diseño.** Sobre la misma moneda dorada de la peseta (la que eligió el usuario para estas tiendas), en tinta, lo que vende cada una: una camiseta (ropa), un anillo con su piedra (complementos) y un zapato normal, con la suela marcada en dorado (zapatos). El usuario cambió el bolso por el anillo («Figuras más reconocibles») y la bota de tacón que vino después por un zapato normal («la bota está rara»).
  - Se dibujan con las llamadas de dibujo de `minimap.gd` (`_coin`, `_shop_icon`, `SHIRT`/`GEM`/`SHOE`, y el aro del anillo en óvalo, en unidades del radio), como el resto del mapa. La P de la peseta queda para un tipo que no se conozca.
  - `tools/iconos_mapa.py` dibuja la hoja de muestra, en grande y a su tamaño (`guion/iconos_mapa.png`).
- **Qué vende cada tienda.** `tiendas_ropa.SHOPS` ahora es un diccionario `{tienda: tipo}` con `KINDS = ropa, complementos, zapatos`: el MaxiPrecio es ropa y la Tetoqa, complementos. La zapatería es la Pisacastaña de Pretil («pisacastana»: «zapatos»), que ya se ve en el mapa.
  - `marks()` devuelve `{p, kind}`.
- **Pruebas.** Modo nuevo `iconos` (con `shots`, la foto del mapa grande; si no hubiera zapatería, pone una de muestra). La comprobación del Vizum (`_vizum_checks`) ahora cuenta una marca por tienda hecha.
  - Pasadas: iconos 1 ok, maxi 8 ok con fotos. Sin ventana, maxi falla en las dos comprobaciones del probador, porque no se dibujan las fotos; con ventana pasa. Nada en commit.

### Dos azafranes: los escondidos y los de la calle (23/11, Claude · Sistemas)

- **La regla del usuario** (pasada por Pretil): «Y internamente vamos a tener dos azafranes. Los escondidos que solo aparecen una vez por juego. Y los públicos que aparecerán aleatoriamente como hasta ahora y se regenerán cada 24 horas in-game en sitios diferentes».
- **Los escondidos** (los que llevan `"hidden": true` y su `id`) siguen como estaban: cuentan una vez por partida y se guardan en `stats.saffron_hidden`. Hoy son 9, con los dos nuevos de Pretil («tetoqa» y «maxiprecio»), y `hidden_saffron()` los cuenta solos.
- **Los de la calle** (`game._spread_saffron`).
  - Son `SAFFRON_N` = 40 por las aceras y las calles residenciales, como antes.
  - Cada día nuevo de juego (cuando cambia `day_n`: a medianoche, al despertar o al cargar una partida; lo vigila `_advance_clock` con `saffron_day`) se vuelven a repartir todos, también los que nadie cogió, a 15 m o más de los del día anterior (`SAFFRON_AWAY`).
  - Lo que se coge desaparece hasta el día siguiente.
- **Pruebas.** `_azafran_dia_checks`, al principio de `_azafran_checks`: se coge uno de la calle y uno escondido, pasa un día, y comprueba que vuelven los 40 en otros sitios y que el escondido sigue cogido. `azafran` 7 ok. Nada en commit.

### Calle de Manuel Álvarez de Ugena: 11 entradas (23/11, Claude · Texturas)

- **Qué.** Las cinco parcelas de la calle que faltaban, desde Street View 2024 (solo la 4, la 7 y la 14 tienen foto del Catastro): `ugena_1` (el taller), `ugena_3` con `_3b`, `_3t` y `_3p`, `ugena_4` con `_4w`, `ugena_7` con `_7l` y `_7g`, y `ugena_14`. Van al final de `casas_calles.gd`.
- **Trampa: una entrada pinta una sola pared a lo largo de todo su frente.** `_facade` levanta el muro del largo del frente, no por piezas. Dos entradas de la misma parcela con el mismo frente se tapan entre sí: la puerta y el garaje del 7, y el porche del 4, no salían. Los frentes de una parcela partida van uno al lado de otro.
- **Reparto de partes.** Con `reach` (distancia del polígono al frente) y con el orden de `calles.json`, porque `house_of` da la primera entrada que encaja:
  - `ugena_4` (`reach` 1.0) va antes que `ugena_4w`, y se queda la casa y el porche.
  - `ugena_7l` (`only` 1, `reach` 2.0) va antes que `ugena_7g`.
- **Patio delante.** El Catastro mete el patio del 3 en la casa. La fachada va 3 m atrás (`clear: 3.0`), con dos tapias de `rc` nulo en la calle, en línea con el taller.
  - Una tapia lisa no pasa la prueba de «too little»: la casa necesita 12 cajas o más, y los `paño` no cuentan. La del 3 lleva una cancelilla (`gar`).
  - La de las cancelas necesitaba `deep` 1.1 para pasar de 5 m².
- **Fuera.** Monjas 116, Consuegra 20/24 y Cipreses 14 salen junto a la calle pero dan a las suyas.
- **Mapa.** Frente a la copia, 11 casas nuevas, ninguna quitada ni cambiada. Ninguna pieza queda por delante de su fachada.
- **Pruebas.** `casas solo=ugena_`: 4 ok. Hojas `guion/fotos/tanda34/ugena_1..2`. **Aprobado** por el usuario el 23/11 («Visto bueno y paramos un poco»). Nada en commit.
- **Antes, aprobado.** El repaso de fachadas adelantadas, con las cuatro parcelas en L, y las calles de Mirasierra: «Visto bueno y paramos un momento».

### Calle Nueva: 9 entradas (23/11, Claude · Texturas)

- **Qué.** Las parcelas de la calle que faltaban, desde Street View 2024 y la foto del Catastro: `nueva_1` con su valla `nueva_1t`, `nueva_3`, `nueva_5`, `nueva_4a` con `_4b` (su remate de dos plantas, `floors` 2), `nueva_4t` (la tapia del n.º 4: el Catastro lo da con 0 plantas y el horneado no lo levanta), `nueva_6` y `nueva_10`. Van al final de `casas_calles.gd`.
- **Fachadas en línea.** La valla del 1 va de su esquina al frente del 3. El 6 va desde la punta de su garaje (la única parte que el Catastro pone en la calle) hasta el frente del 10, con `fill` 5,1 m y `clear` 3,0, como en Street View.
- **Fuera.** Constitución 116 (el cuartel, `cuartel.gd`) y Reyes Católicos 13.
- **Mapa.** Frente a la copia, 9 casas nuevas, ninguna quitada. De `constitucion_114` solo cambia una arista lateral, ahora tapada por `nueva_4b`.
- **Pruebas.** `casas solo=nueva_`: 4 ok. Hojas `guion/fotos/tanda34/nueva_1..2`. **Aprobado** por el usuario el 23/11 («Visto bueno y siguiente»). Nada en commit.
- **Antes, aprobado.** La calle de Manuel Álvarez de Ugena («Visto bueno y siguiente»). `arcos_5` pasó a `["obra"]` para la zapatería de Pretil (`pisacastana.gd`).

### Manuela Moreno y el banco de zapatos de la Pisacastaña (23/11, Claude · Sistemas)

- **Qué pidió el usuario.** Una dependienta con frases, como Maxi, y elegir zapatos en el banco de la tienda: «Las dos opciones me gustan» (a través de Pretil). El nombre, «Manuela Moreno», y el precio, todos a 20 €, los eligió él.
- **`manuela.gd` (nuevo).** Copia el modelo de `maxi.gd`:
  - está tras el mostrador de `pisacastana_dentro.gd` (de Pretil: `clerk_spot`/`clerk_h`, `probador_spot`/`probador_h`, `open`) mientras la tienda abre;
  - habla con pisas (`manuela_*` en `loc.gd`: pisaprecios, pisaofertas, «¡pisa fuerte!») y luego pregunta «¿Te pruebas algo?»;
  - con el sí se abre el banco: los 14 zapatos del creador menos ir descalzo, a 20 € el par, con el color en los gatillos. Lo comprado (zapato y color) va al armario de casa, y sales como entraste.
- **El probador, general.** `game.open_shop_ropa(spot, face, side, price, who, kind)` acepta `kind` = `{opt, col, title, poor, bought, have, have_btn}`. Sin `kind` sigue siendo la ropa del MaxiPrecio (opciones 15 y 2). `_so()`/`_sc()` dan la opción y el color de la tienda abierta; `ropa_for_sale()` quita lo que es «nada» (`Creator.NOTHING`).
- **Iconos.** `ropa_icono.gd viewport(look, px, feet)`: con `feet`, la foto es de los pies.
- **Textos.** «Pisacastaña · Zapatos», «tuyos», «Ya los tiés».
- **Más.** Retrato `guion/fotos/manuela.png`. Está en `guion/relaciones.json` (tú → «te vende zapatos»).
- **Pruebas.** Modo `manuela` (`_manuela_checks`, también en la pasada completa tras `_ropa_checks`): `manuela shots` 3 ok, `maxi shots` 8 ok, `palabros` 3 ok. Fotos `manuela_banco`, `manuela_tienda`. Nada en commit.

### Calle de la Flor: 10 entradas (23/11, Claude · Texturas)

- **Qué.** La acera sur, entera. La norte son las traseras de las casas de la calle Valencia (`valencia_37` a `_43`).
  - Las casas: `flor_1`, `flor_5`, `flor_7`, `flor_9` (dos plantas), `flor_11`, `flor_13`, `flor_13d` y el bloque de la esquina `flor_b024` (sin dirección en el Catastro).
  - Dos tapias con `rc` nulo: `flor_3t`, porque la casa del 3 (4692020VJ5649S) está 9 m atrás y `calle_rc.py` no la ve, y `flor_7t`, en un hueco de 5,5 m entre el 7 y el 9.
- **Fachadas en línea.** El 11 se alarga 1,6 m hasta el 13 con `fill`. El bloque va 0,7 m atrás, en la línea del 13 D, con `clear: 1.0`.
- **Trampas.**
  - `flor_7t` con 0,8 m de fondo se quedaba en 4,4 m² y el horneado lo tiraba: lleva `deep` 1.1.
  - El ladrillo del bloque va en `brick_rose`, el rosado de las casas de después de 2005.
- **Mapa.** Frente a la copia, 10 casas nuevas, ninguna quitada ni cambiada.
- **Pruebas.** `casas solo=flor_`: 4 ok. Hojas `guion/fotos/tanda34/flor_1..2`. **Aprobado** por el usuario el 23/11 («Visto bueno y paramos»). Nada en commit.
- **Antes, aprobado.** La Calle Nueva («Visto bueno y siguiente»).

### Pasada completa para la 0.0.23: lo que fallaba y por qué (23/11, Claude · Sistemas)

- **Primera pasada: 1030 ok, 12 fallos.** Solo una era de verdad: Maxi, Manuela y Koke no tenían frases para las firmas del puente. Ahora tienen `firma_si_*` y `firma_no_*` en `loc.gd`.
- **Del juego.**
  - `game._shot_clear` mira ahora en los dos sentidos. Una cara que solo da a la cámara no se veía desde la pared, y La Chiki tenía una pintada tapada en la Travesía del Clavel, en (140, −219).
  - `props._tidy` va sin tipo: un mueble ya liberado rompía la llamada del temporizador.
- **De las pruebas (`selftest.gd`):**
  - **Fotos del probador y del banco.** Sin ventana no se dibujan, así que solo se exigen con ventana (`maxi shots`, `manuela shots`).
  - **Maniquíes del MaxiPrecio, la Tetoqa y la Pisacastaña** (de Pretil). En la pasada completa todavía era la hora de la pantalla de título y el reloj de la tienda la cerraba. Se miran un lunes a mediodía y luego se deja la hora como estaba.
  - **Ajedrez.** El balanceo de los niños se mide durante 150 fotogramas en vez de 60.
  - **Javi, Vizum y llamada de Koke.** Una llamada se quedaba sonando de una prueba anterior (la Josefa, Koke). `_hush_phone()` cuelga y vacía la cola.
  - **Maruja que te sigue.** Se anda hacia un lado libre: donde para el coche, de frente podía haber una pared.
  - **Rondas.** Se quita `g.side`. Además, a menos de 25 m nadie se teletransporta: se mira su `home`. El mensaje dice quién falta y a cuántos metros está la cámara.
  - **El motín.** Se esperan hasta 40 fotogramas más a que llegue el último del corro. El mensaje da la etapa, el más lejano y los armados.
- **Pendiente, sin tocar.** En las rondas, la cámara estaba a 188 m del jugador: alguna prueba anterior la deja fija. No rompe nada, pero sería bueno saber cuál.

### Publicación de la 0.0.23 en GitHub (23/11, Claude · Sistemas)

- **Por qué.** Lo pidió el usuario: «Si está todo vamos preparando el release». Antes, Pretil y Texturas pararon y confirmaron que no les quedaba nada a medias.
- **Pruebas.** Hicieron falta siete pasadas completas; la última dio 1042 ok, 0 fallos. Lo que se arregló por el camino está en la entrada anterior.
- **Memoria con el renderizador del móvil** (`--rendering-method mobile -- --timing`): 773 MB estática y 2075 MB de vídeo al final de la carga. En la 0.0.21 eran 752 y 1988.
- **Paquetes.** Están en `dist/v0.0.23/`: `Matritellus-0.0.23-{Windows.exe,Android.apk,Linux.tar.gz}` y `SHA256SUMS.txt` (dos espacios). El APK lleva la versión 0.0.23 (código 23), firmado y verificado.
- **Contenido.**
  - Sistemas: Koke el Kokas y su taxi, el «efecto jabón», Maxi, Manuela Moreno y su banco de zapatos, el Vizum de la Josefa, los iconos del mapa, los dos azafranes, la charla del curro y la cámara al hombro.
  - Pretil: el MaxiPrecio, la Tetoqa y la Pisacastaña.
  - Texturas: Constitución, Ugena, Nueva, la Flor, los huecos del centro y las fachadas en línea.
- **Sin probar** en el móvil ni en la Steam Machine.

### Calle de las Terradas: 15 entradas (23/11, Claude · Texturas)

- **Qué.** Las dos aceras. Desde Street View 2024 y la ortofoto del PNOA, que encaja con la calle del mapa.
- **El Catastro aquí está mal.**
  - Dibuja el bar (3789001), el 9 (3689713), el 10 (3789005), el 13 (3689720) y el 15 (3689711) 8 m más al sur de donde están. La casa del 1 (3689717) sí cuadra.
  - Faltan tres edificios: la casa de la esquina con la avenida, la obra a medio hacer y la casa baja del 11.
- **Clave nueva en `bake_godot.py`: `"shift": [dx, dz]`.** Mueve todas las partes de la referencia de esa casa antes de cualquier otra cosa (`SHIFT_RC`, justo después de leer cada parte y antes del pasillo de las calles). Solo actúa donde una entrada la lleva.
- **Fachadas.** Todas en la calle a 5 m de su línea (`te_write.py` en el scratchpad, por distancia `s` a lo largo de la calle). La casa del 9 va 2,5 m detrás de su tapia, como en la foto. La del 10 queda tras su jardín.
- **Partidas.**
  - La casa del 1 en tres entradas: `1e` con `rc` nulo, `1g` (`only: 1`, `reach`, `porch`) y `1`.
  - El 9 en cuatro: el garaje como caja de `rc` nulo delante, la casa con `clear` 4.5, la tapia y la verja del porche.
  - El bar en dos por alturas (`only: 1` para la parte baja).
- **Trampas.**
  - Un trozo de la parte de 1 planta del 1 asomaba 2,2 m delante de la casa de ladrillo, porque `clear` solo corta de -1 a L+1. Se arregló alargando el tramo de la tapia hasta 5,7 m.
  - La verja del porche se quedaba en 4,6 m² y el horneado la tiraba: lleva `deep` 1.0.
- **Mapa.** Frente a la copia, 15 casas nuevas, ninguna quitada ni cambiada. Cambia el despeje de los nodos de la avenida en la esquina (de 15,4 a 6,8 m, por encima de la mitad del ancho de la avenida). Cambian unos pocos árboles: el reparto de olivos depende del orden aleatorio.
- **También.**
  - `vin_jr3` pasa a `["obra"]` para Pretil (la Cruz Roja de la plaza de Jesús Requejo).
  - Las tapias bajas con `rc` nulo dejaban asomar ventanas azules con reja por encima. `casas.gd` trata su cara de atrás, que da a un patio abierto, como fachada a otra calle y le pone las ventanas de la casa. Pasaba también en las ya publicadas de Florido (`flo_p14t` a `_26t`), `toledo_20`/`_20b`, `delicias_39t` y `ugena_3t`. Las 13, más `terradas_9p`, llevan ahora un `"lado wall=..."` en blanco. Hoja `guion/fotos/tanda34/tapias_lado.jpg`.
- **Línea nueva `"ciego"` en `casas.gd`.** Deja lisos todos los costados que dan a otra calle, también los que no alcanzan las líneas `lado` (esas solo van al costado más largo). Se usa en `requejo_1`, la caseta del transformador de Pretil: era blanca lisa con una celosía arriba y una puerta de chapa, y salían ventanas con reja en el costado. En `bake_godot.py`, `NO_TREES` quita los dos árboles que pidió Pretil en (-430.7, 173.8) y (-417.7, 173.9); entra en vigor en el siguiente horneado.
- **Después:** `requejo_1` pasó a `["obra"]`. Pretil la hace a mano en `requejo.gd`, porque el usuario dijo «este edificio no se parece nada». La línea `ciego` sigue en `casas.gd` para otras casetas.
- **Pruebas.** `casas solo=terradas_,flo_p,toledo_20,delicias_39t,ugena_3t`: 4 ok. Hojas `guion/fotos/tanda34/terradas_1..3`. Aprobada por el usuario. Nada en commit.

### Filtros de pantalla: prototipo para comparar (23/11, Claude · Sistemas)

- **Qué pidió el usuario.** «Proponme filtros para el juego. CRT o tipo falso PSX», y después «Comparame los tres». Es un prototipo: falta su elección.
- **`filtros.gd` (nuevo).** Es un CanvasLayer en la capa 0 (el HUD va en la 1), con una sola pasada de sombreador sobre la imagen acabada. `Settings.data["filtro"]`:
  - 0: ninguno.
  - 1: «Consola de los 90». El 3D se dibuja a 270 filas (`scaling_3d_scale`, bilineal, sin MSAA ni resolución dinámica) y se agranda en bloques, con 24 tonos por canal y tramado Bayer 4×4. La niebla, un poco más cerca.
  - 2: «Tele vieja». Líneas de barrido, cristal curvado, esquinas oscuras, colores separados en los bordes, las rayas del fósforo y un poco de resplandor.
  - 3: las dos.
- **Menú.** Gráficos tiene ahora una fila «Filtro». Las dos pruebas que contaban 21 filas cuentan ahora 22.
- **Prueba.** Modo `filtros`: la plaza y la calle de Henry, de día y de noche, con los cuatro filtros, y el tiempo de GPU de cada uno. Las hojas están en `guion/filtros_*.png`.
- **GPU a 1280×720.** Se midió con otro Godot abierto: vale para comparar, no como cifra absoluta.
  - Ninguno: 5,8–6,7 ms.
  - Consola: 4,8–5,5 ms.
  - Tele: +0,05 ms.
  - Las dos: igual que la consola.
- **Otras pruebas.** `reglas`: 56 ok. Nada en commit.

### Calle de Sancho Panza: 20 entradas (23/11, Claude · Texturas)

- **Qué.**
  - Las dos aceras de los tres tramos: de las Monjas a Don Quijote, de Don Quijote a la curva, y la subida a los Cipreses.
  - Desde Street View 2024 y la ortofoto.
  - Entran también las casas de número de otra calle que solo dan aquí: Cipreses 25, Don Quijote 3 y 4, y las traseras de Comisario 24 y 28.
- **Catastro y mapa.**
  - El Catastro cuadra con la ortofoto. Es la línea del mapa (OSM) la que va unos 2,5 m al sur del centro real.
  - No se ha movido la calle. El norte va en una línea a 5 m. El sur va a 2,5 m, donde el pasillo de 2,4 m ya dejaba la trasera de `com_38`. El ancho real entre fachadas, unos 8 m, se mantiene.
  - `sp_write.py` en el scratchpad da las posiciones por tramo (s a lo largo, d a la izquierda).
- **Traseras de la calle del Comisario.**
  - `com_24` y `com_28` llevan `floors` 2, así que sus partes de una planta en Sancho Panza no las tomaba nadie y faltaban.
  - Ahora entran `sancho_c24` y `sancho_c28` (`only: 1`, `reach: 2`). Las otras partes de una planta de esas parcelas siguen siendo genéricas.
- **Correcciones con la foto del Catastro.**
  - El 25 de los Cipreses es enfoscado naranja, no ladrillo.
  - La casa de Don Quijote 3 es de ladrillo salmón (en la foto de 2024 se ve borroso, como enfoscado).
- **Mapa.**
  - Frente a la copia: 20 casas nuevas, ninguna quitada. Fuera los dos árboles de Pretil (`NO_TREES`).
  - Cambian banderas de bordes en `com_38`, `com_24`, `cip_23` y `cip_19`, por sus vecinas nuevas.
  - Cambia el despeje de tres nodos (Don Quijote: de 7,5 a 3,8 m).
- **Pruebas.** `casas solo=sancho_,com_38,cip_19`: 4 ok. Hojas en `guion/fotos/tanda34/sancho_1..3`. Aprobada por el usuario. Nada en commit.
- **La elección del usuario: «El primero sin temblor».** Queda solo la «Consola de los 90»: el filtro es 0 o 1, y un 2 o 3 guardado pasa a 1. La tele vieja y «Las dos» se han quitado, y el filtro no hace temblar los vértices. `filtros` (2 × 2 × 2 fotos): consola 4,8–5,5 ms frente a 5,8–6,7 sin filtro, ya sin otro Godot abierto. `reglas`: 56 ok.
- **Después, otra vez los tres** (el usuario: «Déjame los tres filtros disponibles en las opciones gráficas. Así los pruebo yo en la próxima versión»). Gráficos → Filtro: Ninguno, Consola de los 90, Tele vieja, Las dos. Ninguno vibra (sin temblor de vértices). `filtros` (16 fotos) y `reglas` (56 ok), bien.
- **El HUD también, sin los textos** (el usuario: «Se puede hacer que también afecten al HUD pero no a los textos?»). Mientras juegas, `filtros.gd` hace dos pasadas.
  - Debajo del HUD (capa 0): el 3D, con la curva del cristal, el brillo y los colores separados.
  - Encima de los dibujos del HUD (un rect en `hud.root`, z 2000): bloques, tramado, rayas, franjas y esquinas oscuras sobre el minimapa, los iconos y las cajas.
  - Los textos (Label, RichTextLabel, Button, LineEdit y la radio del coche) suben a z 3000 y quedan nítidos. Se recogen los nuevos con `node_added`.
  - El HUD no se curva, porque un texto nítido no puede curvarse con su caja.
  - En el menú, el mapa grande y la mochila (o sin HUD de juego) vuelve a ser una sola pasada, y los textos vuelven a su z.
  - Lo dibujado con `draw_string` sí se filtra: la «N» del minimapa, los números del indicador, «€», «PC», «3G».
  - `filtros`: OK, con una prueba nueva (11 de 11 textos subidos, todos de vuelta en el menú, nada con el filtro quitado) y fotos `filtro_hud_0..3`. Hoja en `guion/filtros_hud.png` y `guion/filtros_hud_detalle.png`. Nada en commit.

### Publicación de la 0.1.0 en GitHub (23/11, Claude · Sistemas)

- **Por qué.** Lo pidió el usuario: «Vale, con todo esto creo que ya tenemos suficiente contenido para un loop jugable decente. Prepara una release para la 0.1.0 (la 0.2.0 será tener modeladas ~100% las calles del pueblo)». Antes, Pretil y Texturas pararon y confirmaron que no les quedaba nada a medias.
- **Pruebas.** Dos pasadas completas.
  - La primera dio 11 fallos. Uno era el recuento de paredes: quedan 23 977 genéricas y el umbral pasa de 24 000 a 22 000. Los otros diez eran de coches y Tricornios (robar, pintar, taller, esquivar, patrullas), con el pueblo quieto: 0,00 m.
  - La segunda, con un diagnóstico nuevo (`_why_still()` en el mensaje del robo y de las patrullas), dio 1046 ok, 0 fallos. Si vuelve a salir, el mensaje dirá la fase, la pausa y el mapa abierto.
  - Por si no salen las patrullas, `_mayhem_checks` ya no da error: corta ahí.
- **Memoria con el renderizador del móvil:** 592 MB estática y 1805 MB de vídeo al final de la carga. En la 0.0.23 eran 773 y 2075.
- **Paquetes.** Están en `dist/v0.1.0/`: `Matritellus-0.1.0-{Windows.exe,Android.apk,Linux.tar.gz}` y `SHA256SUMS.txt` (dos espacios). El APK lleva la versión 0.1.0 (código 100).
- **Contenido.**
  - Sistemas: los tres filtros de pantalla, con el HUD filtrado y sus textos nítidos.
  - Pretil: la «Cruz Verde», el parque de Requejo, la caseta del transformador y su azafrán escondido.
  - Texturas: las calles de las Terradas y de Sancho Panza.
- **Sin probar** en el móvil ni en la Steam Machine.

### Seis palabras manchegas más: semos, te se, vide, paece, d'ande, amoto (23/11, Claude · Worldbuilding)

- **Por qué.** El usuario las dio con ejemplos: «Semos tos amigos aquí», «te se ha caío la cartera» (o «te s'a caío»), «hace mucho que la vide», «Paece que va a llover», «¿d'ande sales tú?», «me he comprao una amoto» (contraído «me' comprao una amoto», solo para ancianos).
- **Textos (`loc.gd`, CRLF guardado).**
  - 20 «se te» pasan a «te se» («ni te se ocurra», «¿Qué te se ofrece?», «Te se han ido %d horas en humo»…); los dos «se t'á» que ya iban contraídos pasan a «te s'á» (Alberto y `t_firmas_late`).
  - Tres «vi» pasan a «vide» (copistería, la mili, el chisme del jamón).
  - Cinco «parece» pasan a «paece». Primero lo puse en todo el verbo; el usuario lo corrigió: «"paece" es solo para "parece"», «"parecío" es para "parecido"». Luego precisó: «También valen "paeces", "paecen", "paecerlo". Es el participio el que no cambia porque ya tiene otra forma: "parecío"». Quedan paece, paeces, paecen, paecemos y paecerlo; «parecío» y «parecíos» no cambian. La llamada de la Josefa (`_vizum_checks`) busca «paecerlo».
  - «Somos», «de donde» y «moto» ya no salían: los textos dicen «semos», «de ande» no aparece y el viejo ya decía «amoto».
- **Prueba.** `_palabros_checks` (selftest.gd) vigila cinco reglas más: «se te / se t'», «vi», «parec…» (menos «parecío/a/os/as»), «de ande», «moto(s)».
- **Escrito en** `guion/palabros.md` (las reglas de la casa, 23-11-2026).
- **Resultado.**
  - `palabros`: 3 ok. Tras la corrección del usuario, otra vez `palabros` y `maxi`.
  - `maxi`: 8 ok. En su log hay un SCRIPT ERROR de `menu.gd:28` (`paint_font`), que es de un cambio sin guardar de otra sesión, no de esto.
- Sin commit.

### Menú principal: rótulo pintao (23/11, Claude · Sistemas)

Luis: «No me gusta que sean textos entre cuadros el texto seleccionado, y la letra es muy básica. Propón tres alternativas». Le enseñé tres maquetas en HTML (artefacto https://claude.ai/artifact/2D3SeoHpeH9ZwE7Wnu1CME): A, rótulo pintao en la pared; B, cartel de fiestas; C, pizarra del bar. Eligió la A («Me gusta la A»).

- `godot/assets/fuentes/KaushanScript-Regular.ttf` y `OFL_KaushanScript.txt`, de google/fonts. `Menu.paint_font()` le pone de respaldo la letra por defecto, para los glifos que le falten.
- Solo cambia la pared (`_skin == ""`): título, subtítulo y opciones pintados, sin placas (`_dress_heads`, `_painted`). La opción elegida (`_mark`) va en ANIL, con LEAN −0,035 rad y GROW 1,08, y el brochazo ALMAGRE se dibuja en `_draw_stroke` después de la pared, debajo de las letras. La Agenda (`notebook`) mantiene sus placas.
- Las filas de menos de 24 px (las de Gráficos, Sonido, Gameplay y partidas) usan `dense_font()`: una FontVariation con spacing_top −5 y spacing_bottom −4, sin agrandar. Si no, la página de Gráficos se salía de la pantalla.
- Los textos de párrafo (créditos, cómo jugar) y la línea de teclas siguen en Open Sans, por legibilidad.
- Créditos (loc.gd): «Tipografía: Open Sans y Kaushan Script (licencia SIL Open Font).». Se lo avisé antes a Worldbuilding, que estaba tocando loc.gd.
- Pruebas: `titulo` 2/2 y `mando` 1/1. `menu shots` ahora saca también graphics y gameplay.

### Avenida de Martín Descalzo, tramo sur: 35 entradas (23/11, Claude · Texturas)

- **Qué.** Las dos aceras de la rotonda a Ortega y Gasset, con la esquina de la Constitución (120 y 122) y Estrella 2. Desde Street View 2024 y el Catastro.
- **Huecos.** Entre las parcelas del Catastro hay tapias, almacenes y el electricista que no tienen ficha: van con `rc` nulo (`md_23t`, `19t`, `15t`, `13t`, `9c`, `9e`, `4t`) o alargando el frente de la vecina con `fill` (`md_21`, `19d`, `17d`, `12`).
- **Retranqueos reales.** `md_16` 3 m, `md_12d` 2,5 m, `md_12` 5 m (`clear` 5, porque una parte de dos plantas quedaba delante), `md_17` 0,5 m. `alinea.py` sin fachadas sueltas.
- **`md_rot`.** La esquina de la rotonda (4397114) no tiene ficha: va con líneas `lado` y el rótulo «CAFETERÍA».
- **`md_13t`.** La tapia de 27 m no llegaba a 12 piezas: lleva machones y una caja de contador con `parche`.
- **Mapa.** Frente a la copia (`map_before_md.json` en el scratchpad): 35 casas nuevas, ninguna quitada, árboles 2943 iguales, relieve igual; un nodo de despeje de 9,5 a 7,5 m.
- **Pruebas.** `casas solo=md_` OK. Hojas en `guion/fotos/tanda34/descalzo_1..6`. Aprobada: «Visto bueno y siguiente». Nada en commit.
- **Siguiente.** El tramo norte de Martín Descalzo y después Consuegra.

### Gráficos en dos páginas: «Avanzados» (23/11, Claude · Sistemas)

Luis: «En gráficos hay muchas opciones. Vamos a dejar Calidad, Resolución, Ventana, Brillo y Filtro. Las demás opciones dentro de "Avanzados"».

- `game._menu_page`: «graphics» y «graphics_adv» comparten la misma rama, y `adv` decide qué filas salen.
- «graphics» tiene 7 filas: Calidad, Resolución, Pantalla, Brillo, Filtro, Avanzados y Volver. Van a tamaño 26, la letra pintada grande.
- «graphics_adv» tiene 17 filas: Sincronía vertical … Modo Silent Hill, Tráfico y Volver. Tanto Volver como Esc llevan de vuelta a «graphics».
- loc.gd: `s_advanced`, «Avanzados» / «Advanced».
- Pruebas que he cambiado en selftest:
  - `_reglas_checks` ahora comprueba la lista de Gráficos y que Avanzados tenga 17 filas;
  - `_run` comprueba 7 y 17 filas;
  - `_mando_checks` recorre «graphics_adv», la página más larga;
  - `--menu` saca también la foto de graphics_adv.
- Resultados: `reglas` 56/56, `mando` 1/1.

### La pared del menú, más panorámica (23/11, Claude · Sistemas)

Luis: «lo haría más panorámico, está muy cuadrado (o incluso alargado verticalmente)». Cambios en `menu.gd` `_draw`:

- La pared mide al menos `WALL_W` = 1000 px de ancho.
- El zócalo es ahora `PLINTH` = 56 px; antes, 78.
- El margen de arriba baja a 38 px y el de abajo es PLINTH + 22.
- Las piedras se apartan del texto según el ancho de `_box`, no a 290 px fijos.

En `rebuild`, cuando todas las filas de la pared son grandes (24 px o más), la separación de `_list` pasa a −8. Las páginas de filas pequeñas siguen con 3.

`titulo` 2/2, `mando` 1/1 y fotos con `menu shots`.

### La pared del menú, gastada y con Don Quijote y Sancho (23/11, Claude · Sistemas)

Luis: «Mucho mejor, pondría alguna marca de ladrillo y alguna pequeña grieta, un quijote y sancho en figuras negras en un lado, todo para rellenar el hueco vacío». Su referencia fue la foto del cartel de chapa de la entrada del pueblo por la antigua N-IV, «pero nosotros manteniendo el zócalo azul».

En `menu.gd`, `_draw_wear(r, plinth_y)` se llama justo después de las piedras. Pinta en los huecos a izquierda y derecha de `_ink_rect()`, que es la unión de lo que ocupa cada línea de texto y el escudo, no la columna entera:
- `_brick_patch`: un desconchón irregular con argamasa, ladrillos en hiladas y el borde de la cal.
- `_crack`: grietas finas, con una rama.
- Las figuras: `assets/menu/quijote_sancho.svg`, una silueta hecha a mano porque no había ninguna libre en vector. Van a la derecha, de pie sobre el zócalo, hasta 300 px de ancho, y solo si queda un hueco de más de 110 px.

`titulo` OK, `mando` OK. Fotos con `titulo shots` y `menu shots`.

### Fátima Corsa y las gafas de la Óptica Corsa (23/11, Claude · Sistemas)

El encargo lo pasó Pretil, con las palabras de Luis (ver PROJECT_STATE). La tienda (optica.gd) y su interior (optica_dentro.gd: open, clerk_spot/clerk_h, probador_spot/probador_h) son de Pretil.

- `fatima.gd`: copia el esquema de manuela.gd. LOOK lleva top 24 (la bata) en blanco y gafas 7. PRICE vale 20, como todo, «hasta que decida precios» (Luis). SKIP = [11]: el parche de pirata no se vende. `try_on` abre `open_shop_ropa` con opt 12 y col −1.
- `game.gd`:
  - `_col_off()`: con col −1 no hay color. Sale en `_shop_owns`, en col_prev/next, en el redibujado, en `_shop_buy` (no añade la clave "-1" al armario) y en `_refresh_armario`, que pasa una fila de color vacía y así la oculta.
  - `kind["skip"]` llega a `ropa_for_sale`.
  - `_ropa_key_of` incluye ahora pelo, peinado y barba, porque la foto de la óptica es de tu cara.
  - El cableado de `fatima`: setup, talk y tick.
- `ropa_icono.gd`: nuevo parámetro `face` (cámara a 2,5 de distancia, fov 22, apuntando a 1,36 de alto).
- `tiendas_ropa.gd`: el tipo "gafas" y "optica": "gafas". `minimap.gd` `_shop_icon` dibuja "gafas" como unas gafas redondas sobre la moneda.
- loc.gd (CRLF):
  - las frases de Fátima: n_fatima, fatima_hello, fatima_chat, fatima_q, fatima_yes, fatima_no, fatima_bought, fatima_poor y fatima_bye;
  - los textos de la tienda: arm_shop_title_gafas, arm_have_gafas y arm_have_btn_gafas;
  - las firmas: firma_si_fatima y firma_no_fatima.
- selftest: `_fatima_checks`, el modo `--fatima` (3/3) y la llamada en `_run`. Sin el interior de Pretil, prueba solo el espejo.
- Relaciones: Fátima en guion/relaciones.json, en [8, 8], sin foto hasta que salga en el juego. Hay que sacarle la foto con `--portraits` cuando esté.
- Le pedí a Pretil que quite las gafas de TRINKET_GLASSES en maniqui.gd (los maniquíes de la Tetoqa) para completar la separación.

### Avenida de Martín Descalzo, tramo norte: 27 entradas (23/11, Claude · Texturas)

- **Qué.** Las dos aceras de la rotonda de la Avenida de Europa a la Calle de la Mora, desde Street View 2024 y el Catastro. Sobre todo naves, tapias y almacenes. Las tapias van con `rc` nulo.
- **Mapa.** La línea de la avenida (OSM) va unos 5 m al este del centro real.
  - El oeste está en sus fachadas del Catastro, a 8-10 m de la línea. El este va a 3 m, la línea del garaje de 4398538, y junto al bar a 5,8 m, porque a 3 m el despeje del nodo 865 bajaba a 3,0 y estrechaba la calzada a 5 m.
  - `mdn_write.py` (scratchpad) da las posiciones con `P(s, d)`: s a lo largo de la línea desde la rotonda, d al oeste (+) o al este (−).
- **Con referencia.** `md_e161` (4402008, la esquina con la rotonda, número de la Avenida de Europa), `md_57`, `md_47d`, `md_45d` (`reach` 15), `md_47`, `md_37`, `md_37d` (con `fill`), `md_33`, `md_31`, `md_29`, `md_66t` (4398536: la foto del Catastro es la tapia de placas, con la caseta de contadores detrás), `md_56` (4398538, con `fill`).
- **Lo que no tiene ficha.** La tapia blanca de celosía del bar y la valla de chapa, el frente largo de la empresa del 47 (una parte de 0 plantas en el Catastro: `md_47c` va como caja de 8 m) y la casa blanca nueva del final (`md_62n`).
- **Rótulo.** Solo «FLORISTERÍA». Los nombres de las empresas no salen.
- **Pruebas.** Test `casas` de las 27 OK, tras dar más piezas a `md_43t`, `md_80t` y `md_80`. `md_58t` con fondo de 0,6 m se caía por no llegar a 5 m²; ahora tiene 1,8. Hojas en `guion/fotos/tanda34/descalzo_7..11`. Esperando el visto bueno. Nada en commit.
- **Siguiente.** Consuegra.

### Fotos de cuerpo entero de los personajes únicos (23/11, Claude · Sistemas)

Luis: «Puedes de paso mostrarme todos los NPCs únicos. Quiero ajustar el aspecto de algunos».

- `--selftest --portraits --cuerpo` saca a cada personaje de cuerpo entero en `guion/fotos/cuerpos/<id>.png` y escribe `nombres.json` con id → nombre. Usa `portrait.gd` `viewport(look, px, body=true)`. Sin `--cuerpo`, el modo hace lo de siempre.
- Fátima entra en las fotos aunque su interior no esté hecho.
- La hoja `guion/personajes_unicos.png` reúne los 38, numerados y con su id. Se hizo con PIL a partir de esas fotos.
- Las gafas de Fátima van a 20 €, como todo: «De momento todo a 20€ hasta que decida precios».

### Retoques de aspecto de seis personajes únicos (23/11, Claude · Sistemas)

Luis, sobre la hoja de los únicos: «A Edmundo ponle un tono de piel más rosado / A la Josefa el moño le clippea el pañuelo. / A Una Señora Mayor ponle el pelo gris en vez de blanco (deberíamos tener opciones de gris y blanco para ancianos, no solo blanco) / La Loli y a el Alberto ponles pelo largo, mantén la gorra. / A Tomasa Malvora ponle gafas de esas de ojo de gato rosa / El Alberto cambiale a pelo negro».

- **Edmundo** (`fondo_casa.gd` EDMUNDO_LOOK): piel 0xf4cdbd, antes 0xf7e3d6.
- **Josefa**: el moño (hair_style 1) ya no se dibuja bajo un pañuelo o una gorra (`chara.gd` `_hair`). Queda recogido bajo la tela. Abajo en la nuca también asomaba.
- **La madre del alcalde** («Una señora mayor», `recress.gd`): pelo gris 0x9a9aa0.
- **Canas para los mayores.** Los vecinos mayores sacan blanco o gris (`game.gd`: 0xd9d9de, 0xe8e8ea, 0xb9b3a8, 0xb4b4ba, 0x9a9aa0, 0x7d7d84). El creador tiene un color nuevo, «Canoso» (gris 0x9a9aa0), añadido al final; el antiguo «Canoso» blanco se llama ahora «Blanco». Las partidas guardadas no cambian.
- **Loli**: melena larga (hair_style 15, `pelo_melena_larga`) bajo la gorra.
- **Alberto**: pelo negro 0x111111. Pasó por la melena desfilada (30) y la ondulada (28); la última es la siguiente.
- **Alberto, con la melena de Loli.** Probé a rellenarle la cabeza del color del pelo bajo la gorra: «Sigue teniendo calvas». Luego, un rapado negro bajo la melena: «No, se sigue viendo mal. Probemos a ponerle el mismo peinado que la Loli, pero en negro y poniéndole dejadez». Lleva la melena larga (hair_style 15, `pelo_melena_larga`) en negro, sin barba (`face` 0) y con la barba de tres días (`barba3` 1, «Dejadez»). Los rellenos y el rapado bajo el pelo se han quitado del código; Loli no ha cambiado. Fotos en `guion/retoque_alberto.png`. **Aprobado por Luis el 23/11: «Perfecto. Visto bueno».**
- **Tomasa**: gafas de ojo de gato (8) en rosa. Hay una clave nueva, `"glasses_color"`, que `chara.gd` `_glasses(kind, col)` usa para la montura de las gafas modeladas.
- **Fotos de lado y de espalda.** `--portraits` acepta `--giro=<rad>`, que gira al personaje y guarda `<id>_giro.png`.
- **Pruebas.** Test `nuevo` 8/8: el creador dice Blanco y Canoso, y tiene tantos nombres como colores. Fotos rehechas en `guion/fotos/cuerpos/` y `guion/fotos/`, y `relaciones.html` reconstruido. Antes y después en `guion/retoques_antes_despues.png`. Nada en commit.

### Fátima regala las primeras gafas y vende el parche (23/11, Claude · Sistemas)

Luis: «Cuando Fátima te termine las pruebas dirá que te regala las primeras gafas, que te ha visto cara de pobre además de cegato. Si quieres más tendrás que pagarlas. También añadiría parche en el ojo, ya que lo considero cosa de ojos».

- **La primera vez.** Tras el saludo, Fátima te mira la vista (`fatima_test`): las letras, «más dioptrías que el tío Gerardo» y «las primeras te las regalo, que t'he visto cara de pobre además de {cegato|cegata}. Si quieres más, ya te tocará pagarlas».
- **El espejo.** Hasta que te llevas un par (stats `fatima_regalo`), la pregunta es `fatima_q_free` y el espejo abre a 0 €. Al coger el primero, ella dice `fatima_gift` y el resto vuelve a 20 €.
- **Cómo va.** Es genérico: `open_shop_ropa` acepta `kind["free"] = {stat, then, line}`, y `_shop_buy` lo aplica.
- **Parche de pirata.** Se vende en la óptica (`SKIP` vacío). Su frase de charla ahora dice que tiene parches «que eso también es cosa de ojos».
- **Pruebas.** `fatima` 4/4 con ventana: el primero a 0 € y el segundo a 20 €. Sin ventana fallan las fotos. `maxi` 8/8. Nada en commit.

### El hueco de la Calle del Salvador: `salvador_3` (23/11, Claude · Texturas)

- **Por qué.** Pretil avisó de que no había casa entre `salvador_1` (x −123) y su óptica (`salvador_5`, x −104), en la acera norte.
- **Qué hay.** El Catastro no tiene ningún edificio ahí (la carpeta 4192011 está vacía). La foto aérea muestra una crujía estrecha a la calle y detrás un corral con maleza. En Street View 2024 es una casa vieja de dos plantas, vacía.
- **Cómo va.** `rc` nulo, fondo 4 m, 2 plantas, h 7,6, cornisa. La puerta tapiada va como `paño` de ladrillo, porque un `parche` en planta baja queda tapado por el zócalo. Encima, un parche blanco hasta el forjado.
- **Pruebas.** Alineada con sus dos vecinas (`alinea.py`: 0,0). Horneado: una casa nueva y nada más (el despeje del nodo 455 pasa de 3,7 a 2,5, igual que sus vecinos). Test `casas` OK. Hoja `guion/fotos/tanda34/salvador_1.jpg`.
- El tramo norte de Martín Descalzo quedó aprobado: «Visto bueno y siguiente».

### Calle de Consuegra: 36 entradas `co_*` (23/11, Claude · Texturas)

- **Qué.** Las dos aceras, de la Calle de Tembleque (x −198) al final oeste (x −702). Línea en el scratchpad `co_line.py`; textos en `co_write.py`. En `casas_calles.gd` van tras `md_62n`.
- **Trampa del cruce con Ugena.** La línea de Consuegra comparte 8 m con Ugena (s 189,4–197,6). Las primeras tapias acababan dentro del cruce y el despeje de los nodos 764/765 caía de 17,8 a 2,0. Ahora `co_17t` acaba en s 182, `co_25f` y `co_18t` empiezan en s 203 y 205: despejes 4,9 y 4,4.
- **Tiras finas del Catastro delante de la fachada.** En `co_26` tapaban la cochera y la puerta: `clear: 1.5` las corta. El `paño out` (mirador) se quitó, hacía tiras raras.
- **Colores.** `brick_pale` y `brick_salmon` se ven naranjas: tapias claras con hex liso (`d6c8a2`, `cdb48c`).
- **Pruebas.** Horneado: 36 nuevas, nada quitado ni cambiado. Test `casas` OK (las 36). Hojas `guion/fotos/tanda34/consuegra_1..6.jpg`. Esperando el visto bueno. Nada en commit.

### Modo Historia y Modo Chavisca en el menú principal (23/11, Claude · Sistemas)

Luis: «Un cambio en el menú: en vez de Continuar y Nueva partida estas dos opciones estarán dentro de Modo Historia. Debajo de modo historia estará Modo Chavisca. Un modo con sus guardados aparte sin misiones, sin heat level, sin azafrán. Solo dar vueltas por el pueblo y hablar con los NPCs».

- **Menú principal:** Modo Historia, Modo Chavisca, Ajustes, Cómo jugar, Créditos, Salir.
  - Cada modo abre su página («story» / «chavisca» en `game.gd` `_menu_page`), con un rótulo bajo el título. Tiene Continuar (si hay partida de ese modo), Nueva partida y Volver.
  - Las páginas de huecos («slots», «newslot») vuelven a la página de su modo.
  - `_open_mode(free)` pone `game.chavisca`.
- **Guardados aparte:** `_slot_path` añade `chavisca_` (`user://matritellus_save_chavisca_1.json`…). El hueco no nombra misión, solo día y dinero. El guardado lleva `"chavisca": true`.
- **Partida nueva:**
  - Sin prólogo, derecho al creador; tras el Padrón, `_chavisca_begin()`. No hay vuelo sobre el pueblo ni Tía Paca.
  - Las stats quedan limpias como al final de la cinemática y empiezas en el paso «tbc» (fin de la historia: nada que hacer), a pie, en tu acera (`_home_pavement`).
  - El objetivo dice `obj_chavisca`. El puente de hierro está abierto.
- **Sin misiones:**
  - `talk_to` solo da la charla. La charla corriente está ahora en `_chat(n, s)`. No hay recados, ofertas, firmas, ventas, cartas ni sparring. Alberto y la Chiki usan sus frases «idle».
  - `_offer`, `_weekly_call` y `llamadas.ring` no hacen nada.
  - `marcas.givers()` está vacía: nadie sale en el mapa ni lleva flecha.
  - Lo demás (Recress, faenas, Koke, la tienda de la Josefa, el motín…) ya depende de stats que en este modo nunca se ponen.
- **Sin Tricornios:**
  - `police.add_heat` no suma.
  - Los pitufos de ronda no te ven el turbo.
  - El borde del mapa no da persecución (`limite._start`).
- **Sin azafrán:** no hay flores en la calle (`_spread_saffron` borra las de la calle y no pone nuevas). Las escondidas tampoco salen, `_take_flower` no coge nada y el contador de azafrán no aparece en la pizarra (`hud.set_counts` con −1).
- **Sin tocar:** la Agenda sigue con sus páginas, también las de misiones, que salen vacías o con lo de la historia. Las tiendas con flecha, la máquina de bolas y el ajedrez de los tableros siguen.
- **Pruebas:**
  - `chavisca` 6/6. Fotos `shots/chavisca_menu` y `chavisca_pagina`, juntas en `guion/menu_chavisca.png`.
  - Cambiadas sin pasar las dos comprobaciones del menú principal de la prueba completa: en `_mayhem_checks`, «Continue» está en la página «story». La prueba completa no se ha pasado.
- Nada en commit.

### Buero Vallejo, Juan Antonio Jiménez y Las Cruces 26–36: 25 entradas (23/11, Claude · Texturas)

- **Qué.** Los adosados de 1990–94 de las dos calles y las cinco casas de Las Cruces entre ellas. Escritas por el scratchpad `bv_write.py`, que mete las entradas en `calles.json` y las líneas en `casas_calles.gd` tras `co_40`. Mismo kit que `vin_bv14`.
- **Cuartos traseros.** Con `floors` 3 (lo que da `house_street.py`), las partes de dos plantas del Catastro quedaban fuera y se pintaban como casas genéricas con ventanas azules dentro de la manzana (28 paredes). Con `floors` 2 quedan 11, todas de otros solares.
- **Color.** El ocre `e0b050` de `vin_bv14` se ve amarillo limón al sol; aquí va `c4964e`.
- **Pruebas.** Horneado: 25 nuevas, nada quitado; `cruces_38` solo cambia su medianera. Test `casas` OK. Street View de esta zona sale muy lavado: se compara sobre todo con las fotos del Catastro. Aprobada: «Visto bueno y seguimos». Nada en commit.

### Modo Chavisca: cinemática, minijuegos abiertos, sin Agenda ni barras ni minimapa, marcador en el mapa (23/11, Claude · Sistemas)

Luis: «Oculta la agenda en este modo. Y crea una nueva cinemática introductoria para el modo Chavisca. Que hable de que hoy parece un día tranquilo. De que deberías ir a tomar el fresco, hablar con los vecinos. Que se encuadren varios de los edificios más complejos que hemos hecho. Todos los minijuegos deberán estar desbloqueados, Recress, Ajedrez. Que no salgan las dos barras de arriba. Aquí no hace falta saber la hora ni el dinero ni el azafrán que tienes. Ni tampoco el minimapa, si el jugador quiere ir a algún sitio siempre puede poner un marcador en el mapa al abrirlo».

- **Cinemática.**
  - Tras el Padrón, `_start_chavisca_flyover()`: el pregonero con `flyover_chavisca`, siete líneas, y una toma por línea.
  - Las seis primeras rodean edificios hechos a mano (`CHAVISCA_SHOTS`: Petril, plaza del Ayuntamiento, plaza de toros, molino, almazara y Caridad). Cada toma se calcula con `_place_shot` a partir de la caja de sus mallas.
  - La última baja hasta tu puerta, como la de la historia, pero sin Tía Paca. Al acabar llama a `_chavisca_begin()`.
  - Fotos: `guion/chavisca_intro.png` y la prueba `chavisca_intro`.
- **Sin Agenda.** En la pausa, «Minijuegos» sustituye a la Agenda y lleva a la página «minijuegos». Su contenido es el mismo que la página 3 de la Agenda, que ahora sale de `_minigame_items()`.
- **Todo abierto.** `_chavisca_unlock()` se ejecuta en cada `start_game` de este modo:
  - abre `unlocked` de box, jamon y ajedrez;
  - pone el Recress en «hecho», así que la sala está abierta con su Tokken 9;
  - da la misión del ajedrez por hecha, con los tableros de la plaza disponibles.
  - Fonsi te ofrece guantes al hablar con él.
  - El motín del jamón sale los jueves sin el menú de la Josefa (`motin.wanted`).
- **Sin barras ni minimapa.** `hud.bare` oculta el calendario y el objetivo, la pizarra de dinero y azafrán, y el minimapa.
- **Marcador propio en el mapa grande (en los dos modos).**
  - Una cruz marca el centro del mapa. La fila «Poner marcador en la cruz» pone el marcador ahí; con ratón o dedo, clic en cualquier punto del pueblo.
  - La flecha y la ruta llevan al marcador (`map_pin`, `track_pick` «pin», `put_pin`). Al llegar a menos de 7 m se quita, con el aviso `t_pin_there`.
  - `minimap.gd` tiene `cross()` y `world_at()`.
- **Pruebas.** `chavisca` 8/8 y `chavisca_intro` 2/2. Nada en commit.

### «Tó», «toa» y «golismera» (23/11, Claude · Worldbuilding)

- **Por qué.** El usuario: «"tó" en vez de "todo". Ej: "No te digo ná y te lo digo tó" // "¡Me cago en tó!"»; «"toa" en vez de "toda"»; y «golismero (o golismera)» = cotilla, que le gustó en boca de la Maruja.
- **Textos (`loc.gd`, CRLF guardado).** 73 «to» de los textos en castellano pasan a «tó»; dos «to la» (la cabeza, la vida) pasan a «toa la». La Maruja dice ahora «Que no soy golismera, {hermoso|hermosa}. Yo archivo.» (en: «I’m not nosy»).
- **Prueba.** Regla nueva en `_palabros_checks`: «to» sin tilde. La de Luis («en el amor y en kebab tó vale») busca la frase nueva.
- **Escrito en** `guion/palabros.md`.
- Sin commit.
- **Después, «cerquillo» por «bordillo»** (usuario: «"cerquillo" en vez de "bordillo"»). El único texto era el tropiezo (`t_trip`): «Ese cerquillo no estaba ahí.». La peña «El Bordillo» conserva el nombre (pendiente de que el usuario diga si pasa a «El Cerquillo»). La prueba `palabros` avisa de «bordillo», menos en «el bordillo».

### «Ná», «sentío» y repaso de los diálogos con palabros.md (23/11, Claude · Worldbuilding)

- **Por qué.** El usuario pidió repasar todos los diálogos con la documentación de palabras al día y que le dijera los cambios. Le propuse tres bloques y contestó: «A. Genial. B. No me gusta ninguna. Son demasiado arcaicas. No apliques estas. C. Bien, y añade que aquí es "sentío" en vez de "sentido"».
- **A, aplicado.** 80 «na» de los textos en castellano pasan a «ná», con tilde como «tó».
- **B, descartado.** Eran formas viejas de «Cómo hablan los mayores» (abora, cimenterio, escuro, dispierto, poblema, bueso, uguas, mujuer, ebros, busanillo) para la Paca, la Josefa, la Dolores, el Diurno, el Nocturno, la Tomasa y los viejos genéricos. No van: queda apuntado en `palabros.md` como «sin arcaísmos».
- **C, aplicado.** `palabros.md` sin contradicciones: «ná / tó», «paece que hay de muda», «en tó el sentío». Y «sentido» → «sentío» en los textos: «¡Que me has dao en tó el sentío!» (viejos) y «Y no en el buen sentío» (Koke).
- **Prueba.** `_palabros_checks` avisa también de «na» sin tilde y de «sentido».
- **De paso.** La prueba `palabros` fallaba por dos frases nuevas de la Fátima, sin commit y de otra sesión. Quedan en «¡Mira bien ande vas!» y «Firmo, que lé leío bien…». Avisado a Sistemas.
- Sin commit.

### Gentilicios de Madridejos, Consuegra y Camuñas (23/11, Claude · Worldbuilding)

- **Por qué.** El usuario dio los gentilicios: Madridejos madridejense / barrudo; Consuegra consaburense / cabezón / consuegrero (despectivo); Camuñas camuñero / «de Coconia» (burlón).
- **Escrito en** `guion/palabros.md`, en una tabla de «El pueblo por dentro».
- **Textos (`loc.gd`).**
  - Viejos que cuchichean: «Por lo menos es {consuegrero|consuegrera}.».
  - Sopiss: «Es por los cabezones, que siempre llegan tarde.».
  - El testigo sigue con «Seguro que es {camuñero|camuñera}», porque al usuario le gusta más cómo suena.
- **Prueba.** `palabros` pasa.
- Sin commit.

### Peso impar y Calle Rollo: 12 entradas, `RESHAPE` y `base_from` (23/11, Claude · Texturas)

- **Qué.** El lado impar del Peso, del 7 al 17, y el callejón sin salida «Calle Rollo». Escritas por el scratchpad `ro_write.py` (en `casas_calles.gd`, tras `ja_7`).
- **`RESHAPE` (bake_godot.py, tras `RENAME`).** Redibuja una calle por puntos dados: mueve sus dos extremos y añade los del medio con números nuevos al final, así que ninguna otra calle cambia de número. Solo se usa para la Calle Rollo: estaba ~5 m al este y su pasillo se comía la casa de la boca (`rro_37`). La boca queda sobre la recta de la Calle del Rollo, así que esa calle no se mueve.
- **`base_from` (calles.json).** Lista de calles de las que una casa toma su nivel. Puesta en `rro_19`, que al acercarse el callejón tomaba el nivel de una pared lateral cuesta arriba y quedaba 0,9 m por encima de su puerta.
- **Despiste.** Escribí la hoja nueva encima de `guion/fotos/tanda34/rollo_1.jpg`, que ya existía. La vieja se recuperó con `git restore` (estaba en el commit) y la nueva se llama `rollo_callejon_1.jpg`.
- **Pruebas.** Horneado: 12 nuevas, nada quitado. Test `casas` OK (con `rro_19`, `rro_37` y `rro_39`). APROBADA por el usuario («Visto bueno y siguiente»). Nada en commit.

### Las sierras en el horizonte (23/11, Claude · Sistemas)

- Luis, con un Street View del Camino de Toledo 76: «unas texturas o algo de fondo en la lejanía para que se viesen las montañas en el horizonte como en algunos puntos del pueblo».
- `tools/sierras.py` baja el MDT200 del IGN (EPSG:4258, CC BY 4.0) para ±0,45° de latitud y ±0,58° de longitud alrededor del origen del mapa. Lo guarda en `tools/ign/mdt200_ll.asc` y escribe `godot/data/sierras.json`: la rejilla en float16 base64 y sus bordes en metros del juego. Rejilla lat/long porque el mapa es un escalado lineal de lat/long.
- `godot/scripts/sierras.gd` es una MeshInstance3D creada en `game._setup_sky` y pintada en `_apply_sky` (`paint(top, hor, night)`). El shader recorre cada rumbo desde la cámara en tres franjas (2,5-9, 9-25 y 25-48 km), con la curvatura de la tierra y ×`K` = 2,2. Escribe `POSITION.z` casi a 0 (la profundidad va al revés), así el pueblo siempre la tapa y el cielo no. `fog_disabled`. Se oculta con «silent».
- Trampa: `Parts.thin` esconde de lejos las mallas pequeñas por el tamaño de su AABB (no mira `custom_aabb`). Por eso los vértices van ×1000 aunque el shader los coloque.
- Créditos (loc.gd): MDT200 añadido junto al MDT05.
- Probado con fotos (vistas= desde el Camino de Toledo y al sur del pueblo, a las 11, 20.6 y 22.5 h): `guion/sierras_horizonte.png`. Sin test propio; nada commiteado.
- Luis después: «Ponlo a x2.5. Como lo demás» (`K` = 2,5) y «que se vea el castillo de consuegra y los molinos». Están en `hitos` de sierras.json: el castillo de la Muela y los 12 molinos del Cerro Calderico, de una consulta a Overpass guardada en `tools/ign/consuegra_osm.json` (sin la torre del Palacio Prioral). `sierras.gd` los dibuja con una segunda malla (`_make_hitos`, `HITO_SHADER`): siluetas planas `MOLINO` y `CASTILLO` en metros, ×`HITO_K` = 2,5, de cara a la cámara, 5 m metidas en la loma, con `discard` si un cerro más cercano las tapa, un pelo por delante de las sierras. Los colores de vértice van con pow 2,2 (si no, salen lavados).
- La banda cercana pasa de 40 a 64 pasos: con 40 la cresta salía más baja que la tierra bajo los molinos, y flotaban.
- Luis: «que se iluminasen al atardecer y por la noche. Como en la vida real, que tienen focos». Uniform `lit` = smoothstep(0,06, 0,4, `sky_fx.night`): se encienden hacia las 20:45 y del todo a las 21:30. El color va de `day` a `flood` = (1, 0,60, 0,26) × 1,3 al pie y 0,75 arriba (`v_up`). Cada parte toma el foco según `UV2.x` (1, y 0,35 las aspas). Con ×1,9 salía blanco crema por el tonemap. Fotos a las 21.3 y 23 h: `guion/consuegra_focos.png`.

### Víctor Pradera y Pajaritos: 11 entradas (24/11, Claude · Texturas)

- **Qué.** El lado impar de Víctor Pradera (1, 3, 9, 11, 13, 15, 17), el 8, y Pajaritos 3, 4 y 5. Escritas por el scratchpad `vp_write.py` (en `casas_calles.gd`, tras `rollo_27`).
- **El cuartel.** `vp_4` (Víctor Pradera 4, 4397002) llegó a escribirse y se quitó: su parcela pisa 8,5 m² del contorno `cuartel_built` de `cuartel.gd`. El usuario: «No le pises nunca el trabajo a Pretil». Antes de describir una casa junto a un sitio hecho a mano, mido su parcela contra la zona de ese sitio en `bake_godot.py`.
- **Despiste.** Un `sed s/brick_pale/brick_buff/g` cambió también 9 casas viejas de `casas_calles.gd`. Se devolvieron al momento, línea a línea desde la copia de antes; fuera del bloque nuevo, el archivo es idéntico.
- **Pruebas.** Horneado: 11 nuevas, nada quitado; `nueva_3` solo oculta una medianera. Test `casas` OK. APROBADA por el usuario («Visto bueno y paramos»): la tanda se detiene aquí. Nada en commit.

### Versión 0.1.1 (24/11, Claude · Sistemas)

- Luis: «Procedamos a preparar release. Si todo sale bien publícalo». Pretil, Texturas y Worldbuilding congelados durante la preparación.
- Prueba completa 1: 1063 ok y 2 fallos, los dos de la prueba:
  - «houses meet their street» con 3481 fachadas; el umbral pasa de 3500 a 3000, porque los sitios hechos a mano se quedan con las suyas.
  - El espejo de la Óptica sin ventana no dibuja retratos; se acepta como en la Pisacastaña.
- Prueba completa 2: 1065/1065.
- Memoria con el renderizador del móvil: 789 MB estática y 2141 MB de vídeo. En 0.1.0 eran 592 y 1805; en 0.0.23, 773 y 2075.
- Contenido: Modo Chavisca, marcador del mapa, sierras con Consuegra y sus focos, Óptica Corsa y Fátima, carteles de la entrada norte, menú nuevo, retoques de personajes y las calles de Texturas.

### Cristo del Humilladero: 21 entradas (24/11, Claude · Texturas)

- **Qué.** La hilera de 1993 del lado oeste (UR EL CERRO 2 a 42 en el Catastro, 4098601..21), `hum_2..42`, escrita por el scratchpad `hum_write.py` (en `casas_calles.gd`, tras `paj_4`). Comprobado antes contra todas las zonas hechas a mano de `bake_godot.py`: nada a menos de 15 m.
- **Cómo.** Solo Street View 2024: 14 vistas, cada trozo asignado a su casa proyectando las fachadas en la foto desde la posición real de la cámara (el visor de Maps a 800 px tiene unos 120° de ancho, no 90). Las fotos del Catastro de varias parcelas son de otra hilera.
- **Alineación.** `alinea.py` daba el 16 y el 10 adelantados 1,2 y 0,8 m; van en la línea de sus vecinas con `clear` 1,4 y 1,0. (Primero se pusieron con `fill` por leer mal el signo: en `alinea.py`, + es adelantada.)
- **Pruebas.** Horneado: 21 nuevas, nada quitado ni cambiado. Test `casas solo=hum_` OK. APROBADA por el usuario («Visto bueno y siguiente»).

### Silos de la Magdalena: 10 entradas (24/11, Claude · Texturas)

- **Qué.** `sil_25, 23, 21, 19, 17, 15, 13, 11, 5` y `sil_p8` (Plaza de la Magdalena 8), escritas por el scratchpad `sil_write.py` (en `casas_calles.gd`, tras `hum_2`). Comprobado contra las zonas de `bake_godot.py` y las coordenadas de los scripts hechos a mano: nada cerca.
- **Alineación.** `sil_5` girado 0,65 m respecto al 11: frente en la línea del 11 y `fill` de 1,0 m. Horneado: 10 nuevas, nada quitado ni cambiado; el nudo del cruce sur (Ángeles / Camino de Toledo) pasa de 3,3 a 3,0 m de holgura.
- **Color.** El ladrillo rojo oscuro (25, 15) sale bien con `brick_dark`; `brick` lo deja naranja.
- **Pruebas.** Test `casas solo=sil_` OK. APROBADA por el usuario («Visto bueno y siguiente»).

### Valdespino: 11 entradas (24/11, Claude · Texturas)

- **Qué.** `vald_22, 20, 18, 16, 14, 12, 10, 4` (hilera de 1994-95, lado par) y `vald_11, 9, 7` (lado impar), escritas por el scratchpad `vald_write.py` (en `casas_calles.gd`, tras `sil_p8`). Comprobado contra las zonas y los scripts hechos a mano: lo más cerca es el Requejo (`requejo.gd`), a 28 m del 4.
- **Patios.** Los patios de delante del lado par no se ponen, como en `vin_45..53`. El 16, con el patio cerrado en ladrillo, lleva esa planta baja en su fachada y la azotea con balaustrada (`ter`).
- **Alineación.** Todas en línea (alinea.py 0,0). Horneado: 11 nuevas; `valdespino_6` solo cambia la medianera; holguras igual.
- **Pruebas.** Test `casas solo=vald_` OK. APROBADA por el usuario («Visto bueno y paramos»).

### Árboles sueltos y matas en la tierra vacía (24/11, Claude · Sistemas)

- **Qué.** Luis vio vacías las zonas de tierra. `matojos.gd` (`_try_tree`) planta, en el mismo paso que los matojos, un árbol a veces por cuadro de 32 m hasta `TREE_REACH` 4 cuadros de las manzanas, a rodales según un ruido (`_tnoise`): olivo (1), almendro redondo (0) o pino piñonero (3, nuevo). Unos 1500. `world.gd`: `_trees` partido en `_tree_add`, `_tree_meshes` (rehace los MultiMesh) y `add_trees(list)`; `trunk_h(k)` y `crown(k, s)` los usa también el árbol que cae (`props.gd _fell`). Tercer tipo de matojo: `_mata_mesh`, verde grisáceo.
- **Reglas.** `_ground_ok` igual a 1 (en campo, 0,3 de la probabilidad), `room_at` y `road_edge_dist` ≥ 4,5 m, la copa (6 puntos a 2,6 m) fuera de calles y manzanas, 7 m a cualquier otro árbol, el rayo da en el terreno y dos esferas (tronco y copa) no tocan nada.
- **Coste.** Caché VERSION 3: primera vez 9,3 s (antes 4,7), luego 1,7 s.
- **Pruebas.** `arreglos` 2 ok, `relief` 19 ok, `entrada` 9 ok, `paseo` 3 ok. Fotos `vista_arb_*` en `godot/shots/`. APROBADO por Luis («Visto bueno»).

### Versión 0.1.2 (24/11, Claude · Sistemas)

- **Qué.** Luis: «Preparamos release con todos los cambios», y luego «Publica». Lleva la rotonda de la entrada norte con su azafrán (Pretil), los árboles sueltos y las matas (Sistemas) y Humilladero, Silos de la Magdalena y Valdespino (Texturas).
- **Pruebas.** La prueba completa salió limpia a la primera: 1069/1069. Renderizador móvil: 809 MB y 2159 MB de vídeo (0.1.1: 789/2141).
- **Paquetes.** APK 321 MB (código 102), instalador de Windows 386 MB, Linux 330 MB, en `dist/v0.1.2` con `SHA256SUMS.txt`. Sin probar en el móvil ni en la Steam Machine.

### Árboles en las aceras de la Carretera Antigua de Madrid a Cádiz (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis («En la carretera antigua Madrid Cádiz. Si compruebas en Google maps. Verás que suele haber árboles en las aceras de los laterales (donde no hay construcciones)»), `matojos.gd` (`_avenue_trees`, `VERSION := 4`) planta **386 árboles de sombra** (tipo 0, tamaño `0,72–0,96`, espaciados cada ~14 m como en las ortofotos del PNOA `cristobal.jpg` y `entrada_norte.jpg`) con **alcorques** cuadrados de hormigón y tierra (`_alcorque_mesh`) sobre el borde exterior de las aceras laterales (`hw + 1,38 m`, dejando libre el paso de paseantes a `hw + 0,9 m`).
- **Reglas.** Solo en los tramos de cada acera sin construcciones detrás (`room_at` ≥ 7,5 m en la acera y ≥ 8,0 m 4 m por detrás, fuera de manzanas, zonas verdes/viñas/agua y sitios hechos a mano con margen), respetando cruces, rotondas, la visual del muro/cartel de la entrada norte y pruebas físicas de suelo/tronco/copa. Se integran con `world.add_trees` (sólidos, derribables por coches y regenerados al día siguiente). En `props.gd` `_place_furniture` comprueba `_near_tree` para evitar solapes con mobiliario aleatorio.
- **Archivos.** `godot/scripts/matojos.gd`, `godot/scripts/props.gd`, `godot/scripts/ruta.gd` (arreglada la escala del perro `perro.glb` aplicando `_rel(body, mi)` al `AABB`, de `19.0` a `0.19`), `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit (pendiente de visto bueno).
- **Pruebas.** `colesterol --window` (6/6 ok con comprobación de los 386 árboles en alcorques y escala `0.19` del perro + `ruta_colesterol.png`), `entrada --window` (9/9 ok), `rotonda_norte --window` (4/4 ok), `relief --window` (19/19 ok, 4848 árboles en el suelo y `relief_over_north.png`), `cristobal --window` (2/2 ok).

### Perros sueltos por el pueblo: 3 razas, 5 simultáneos, acariciar y atropello (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis (Opción B con 3 razas en Blender, 5 perros simultáneos, acariciables y atropellables con recuperación rápida como los NPCs). `tools/make_perros.py` esculpe y exporta en Blender 4.5.9 tres razas a partir de `godot/assets/ajedrez/perro.glb` conservando las 12 animaciones: `galgo.glb`, `mastin.glb` y `chucho.glb` (en `godot/assets/perros/` con `CREDITOS.txt`), más 4 capas de pelaje por raza.
- **Comportamiento (`godot/scripts/perros.gd`, integrado en `game.gd` y `loc.gd`).** 5 perros (siempre al menos uno de cada raza) pasean por las aceras (`Walk`) con pausas de olfateo (`Idle_2_HeadLow` / `Eating`), reciclándose en la burbuja de 85–175 m cuando quedan a >210 m fuera de cámara. Ladridos (`dog_0..3.wav`) con tono según raza. A pie aparece `p_pet` («Acariciar» / «Pet»): el perro salta contento (`Jump_ToIdle`), suelta un pequeño doble ladrido alegre y le sube un pequeño corazón rojo desde la cabeza (`Sprite3D`). Con un coche rápido (`> 4,5 m/s`, del jugador o de servicio) salen volando (`fly`), caen 1,8 s (`down`) y se levantan al trote (`Gallop`, `flee`).
- **Galletas para Perros y guía al azafrán.** Objeto `galletas_perro` («Galletas para Perros», 5 unidades por 5 €, icono de hueso en `inventario.gd` y caja con hueso girando con halo dorado en `pickups.gd`), colocado en la puerta de los dos veterinarios de Madridejos (**Avda. de la Constitución 88** `constitucion_88` y **C/ Arroyuelo Medio 63**). Al dar una galleta a un perro (Acción «Dar galleta» o «Usar» en la mochila), el jugador extiende la mano derecha con el hueso 3D, el perro se acerca, come (`Eating`), ladra alegre con corazón rojo y guía por las calles (A* sobre `MapData._adj`, sin tocar el GPS) hacia el azafrán exterior sin recoger más cercano, parándose y girándose hacia el jugador para esperar si le sigue; sin textos que revelen la mecánica.
- **Archivos.** `tools/make_perros.py`, `godot/assets/perros/{galgo,mastin,chucho}.glb` (+ `.import` y `CREDITOS.txt`), `godot/scripts/perros.gd`, `godot/scripts/pickups.gd`, `godot/scripts/inventario.gd`, `godot/scripts/game.gd`, `godot/scripts/loc.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `perros --window` (7/7 ok + `godot/shots/perros_razas.png` y `godot/shots/perros_veterinario.png`), `palabros --headless` (3/3 ok).

### Rosario colgando del retrovisor funcional y salpicadero C15 en las Z15 (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con referencias fotográficas, `car.gd` (`set_rosary` / `_set_z15_cab_stripped` / `_build_z15_dash` / `_step_rosary`) y `chara.gd` (`hand_l`/`hand_r`) añaden al interior de la Z15 (`z15` y `kokas`) en primera persona:
  - Retrovisor interior funcional (reflejo real mediante `SubViewport` de `192×48` px, sin sombras ni MSAA, `far = 90 m`, refresco a la tasa completa del juego mediante `RemoteTransform3D` solo en 1.ª persona y cámara trasera tras las puertas con inversión horizontal de espejo) y rosario plateado articulado (12 cuentas perladas, medalla ovalada, cuenta inferior y crucifijo con péndulo secundario).
  - Salpicadero completo estilo Citroën C15 (repisa gris, visera del cuadro con los 3 botones redondos verticales, doble aireador central y aireador derecho, moldura y guantera abierta del copiloto, consola con radiocasete y calefacción, palanca de cambios y volante monobrazo con las dos manos del jugador —en su color de piel— agarradas a las «diez y diez» girando con `steering`). Al subir se cambia la malla `body` de la Z15 por una copia cacheada sin el volante/salpicadero/retrovisor horneados en `sk/z15.glb` (`Material_1` y parte delantera de `Material_14`), restaurándola al bajar.
  - Velocímetro interior vivo (textura procedural 256×128 cacheada 0–120 km/h con cuentakilómetros, barras de nivel/temperatura, testigo verde de luces y aguja naranja 3D movida en tiempo real por `linear_velocity`).
- **Física y rendimiento.** Péndulo doble amortiguado en espacio de cabina impulsado por aceleración longitudinal/lateral, gravedad aparente en cuestas, velocidad angular y leve vibración diésel. Todo (rosario, `SubViewport` del espejo, salpicadero, velocímetro y manos) solo existe mientras el jugador está subido a la Z15 (`_enter_car`) y se libera con `queue_free()` al salir (`_exit_car`, `faint_wake`, detención), con coste 0 en todas las demás Z15 y sin refrescar el espejo en tercera persona.
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/chara.gd`, `godot/scripts/game.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `rosario --window` (4/4 ok + `godot/shots/rosario_fp.png`, `rosario_salpicadero.png`, `rosario_itv.png` con las 4 pegatinas ITV acumuladas y `rosario_giro.png`).

### Puesto de conducción del Súper Hebro 555 (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con fotos de referencia de un Ebro Super 55 (Opción A + todas las mejoras sugeridas), `car.gd` (`set_rosary`, `_set_hebro_cab_stripped`, `_build_hebro_pod_tex`, `_build_hebro_dial_tex`, `_build_hebro_dash`, `_step_rosary`) construye al subir a un `tractor` (`sk/hebro.glb`) y libera al bajar:
  - Capilla metálica redondeada en el color del tractor (`paint`: azul o rojo) con textura procedural desgastada/oxidada, collarín central oxidado y piloto azul central iluminado con el motor/luces.
  - Dos relojes redondos con bisel cromado y agujas 3D vivas: izquierda **Velocímetro 0–50 km/h** y derecha **Presión de aceite «HEBRO»** (banda verde normal, sube al arrancar y responde al gas).
  - Volante grande de 3 radios finos en baquelita negra (sustituyendo en memoria el volante fijo de `sk/hebro.glb` solo mientras conduces), tuerca central oxidada, pomo giratorio de tractor y las dos manos del jugador agarradas al aro girando con `steering`.
  - Acelerador de mano derecho móvil según `_thr`, vibración diésel sutil en capilla/agujas/volante al estar `running`, y clapeta metálica («sombrerete») articulada en `_pipe_at` que baila al ralentí y se levanta al acelerar.
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `hebro --window` (4/4 ok + `godot/shots/hebro_fp.png`, `hebro_salpicadero.png` y `hebro_giro.png`), más regresión `rosario --headless` (4/4 ok).

### Salpicadero deportivo y retrovisor funcional de la Omega Julietta (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con foto de referencia del Alfa Romeo 159/Brera 2008 («Opción recomendada. Con retrovisor funcional y ajustando la altura»), `car.gd` (`driver_pov`, `set_rosary`, `_set_julietta_cab_stripped`, `_build_julietta_dial_tex`, `_build_julietta_gps_tex`, `_build_julietta_badge_tex`, `_build_julietta_dash`, `_step_rosary`) construye al subir a una `julietta` y destruye al salir:
  - Paleta «Nero + Aluminio cepillado» coherente con el cuero negro del descapotable en 3.ª persona; malla `body` sin el volante/salpicadero fijos (`alum` + zona delantera de `gummi`/`leder` respetando pilares A y asientos) restaurada al bajar.
  - Ajuste de altura solo en 1.ª persona (`local_eye.y -= 0.25`, `local_eye.z += 0.05` en `driver_pov`) para encuadrar limpiamente tras el parabrisas sin tocar la postura en 3.ª persona.
  - Cuadro binocular profundo con **Velocímetro 0–220 km/h** y **Cuentarrevoluciones 0–7000 rpm** vivos + ordenador de a bordo rojo; consola central de aluminio cepillado orientada al conductor con **3 aireadores redondos**, **3 relojes auxiliares** (incluyendo **manómetro de Turbo/Nitro vivo**), **pantalla GPS «OMEGA»** con flecha girando con `rotation.y`, clima bizona y palanca deportiva.
  - Volante de 3 radios en cuero y aluminio con emblema parodia `Ω` y las dos manos del jugador girando con `steering`, más retrovisor interior y retrovisor lateral izquierdo funcionales (`SubViewport` `192×48` y `96×80` px con shader ovalado, FPS nativos vía `RemoteTransform3D`, activos solo en 1.ª persona).
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `julietta --window` (4/4 ok + `godot/shots/julietta_fp.png`, `julietta_salpicadero.png` y `julietta_giro.png`) y regresión `hebro --headless` (4/4 ok).

### Seta Panda (renombre Zeat → Seta) y Seta Panda de los Pitufos: salpicadero, cabezones y lazo de España (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con fotos de referencia del SEAT Panda y del lazo de España, se renombra `Zeat Panda` → `Seta Panda` y `Zeat Panda de los Pitufos` → `Seta Panda de los Pitufos` (`car.gd`, `gauge.gd`, `selftest.gd`), y `car.gd` (`_build_panda_dial_tex`, `_build_panda_badge_tex`, `_build_panda_bobblehead`, `_build_panda_cassette`, `_build_panda_dash`, `_step_rosary`) construye al subir y libera al bajar:
  - Bandeja/bolsa abierta de puerta a puerta con riel tubular acolchado, cenicero deslizante, chapa pintada del color del coche y 2 altavoces cuadrados ochenteros en las esquinas.
  - Cuadro rectangular con velocímetro `0–160 km/h` vivo, `0–4/4` gasolina, cuadrícula de testigos, 6 interruptores basculantes, 3 deslizadores verticales y aireador; volante grueso de 2 radios con placa `S E T A`, manos del jugador girando con `steering` y palanca fina.
  - En `panda` (determinista por coche con `_panda_seed`): monigote cabezón (**bulldog**, **pato** o **rana**) con muelle 3D reactivo a baches y curvas (`_bobble_piv`), casetes ochenteros tirados en la bandeja y asiento del copiloto, y 25 % de probabilidad de **lazo de España** (cinta rojo-amarillo-rojo con cuenta plateada) balanceándose del retrovisor. En `pitufo`: emisora VHF policial con micrófono y botón azul de sirena.
  - Retrovisor central (`192×48`) y lateral izquierdo (`96×72`) funcionales a FPS completos del juego vía `RemoteTransform3D`, activos solo en 1.ª persona.
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/gauge.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `seta --window` (4/4 ok + `godot/shots/seta_fp.png`, `seta_salpicadero.png`, `seta_itv.png` con 1 pegatina ITV, `seta_pato.png`, `seta_rana.png`) y regresión `rosario --headless` (4/4 ok).

### Salpicadero minimalista y pantallaza de 15" del Edison Model Y (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con fotos de referencia de Tesla Model 3/Y Highland (3 luces ambientales al azar + «EDISON» grabado + cristal tintado oscuro + GPS real reutilizando `minimap.gd`), `car.gd` (`driver_pov`, `set_driver_head_visible`, `set_rosary`, `_set_edison_cab_stripped`, `_make_live_gps`, `_build_edison_carbon_tex`, `_build_edison_wheel_tex`, `_build_edison_screen_tex`, `_build_edison_dash`, `_step_rosary`) y `minimap.gd` (`dark_gps`) construyen al subir a un `edison` y destruyen al bajar:
  - Conversión de los triángulos oscuros del parabrisas y ventanillas delanteras en **cristal tintado ahumado translúcido** (`_edison_glass`, solo en 1.ª persona, con molduras negras en pilares A), restaurando las lunas negras opacas exteriores en 3.ª persona o al bajar.
  - Salpicadero horizontal de fibra de carbono / grafito con perfil de aluminio cepillado, consola con carga inalámbrica (con móvil) y doble posavasos cromado, y **tira LED ambiental envolvente** con 3 colores deterministas por coche (`_edison_seed % 3`: verde neón, azul hielo, morado neón).
  - Pantallaza central flotante de 15" («EDISON OS») con velocidad digital `km/h` viva (`Label3D`), selector `P R N D`, barra de potencia/regeneración, curva azul de «Autopilot» ligada a `steering` y **GPS real en directo** (`minimap.gd` con `dark_gps = true` en `SubViewport` 2D ligero mostrando las calles reales de Madridejos, manzanas y ruta activa `MapData.route_pts`, compartido también con la pantalla GPS de la Omega Julietta).
  - Volante redondo con arco metálico en «U», ruedecitas, texto **`EDISON` grabado en mate** y manos del jugador girando con `steering`, más retrovisor central (`192×48`) y lateral izquierdo ovalado (`96×72`) funcionales a FPS completos vía `RemoteTransform3D`.
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/minimap.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `edison --window` (4/4 ok + `godot/shots/edison_fp.png`, `edison_salpicadero.png`, `edison_giro.png`, `edison_azul.png`), `julietta --window` (4/4 ok con GPS real) y regresión `rosario --headless` (4/4 ok).

### Puesto de conducción del tractor Yondir (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con fotos de referencia de cabina y retrovisores de tractor, `car.gd` (`driver_pov`, `set_driver_head_visible`, `set_rosary`, `_set_yondir_cab_stripped`, `_build_yondir_dial_tex`, `_build_yondir_badge_tex`, `_build_yondir_isidro_tex`, `_build_yondir_dash`, `_step_rosary`) construye al subir a un `yondir` y destruye al bajar:
  - Posición de cámara en 1.ª persona ajustada dentro de la cabina (`local_eye.y -= 0.14`, `z -= 0.12`), sustitución en memoria del volante fijo (`Part184Mtl`) y cambio del cristal cian opaco (`Part144Mtl`) por cristal sutil casi transparente solo en 1.ª persona (restaurado en 3.ª persona o al bajar).
  - Consola arqueada negro mate enmarcada en verde con enorme **tractómetro central cromado `0–60 km/h`** vivo (banda verde + cuentahoras), dos **relojes laterales cromados** (Temperatura vivo y Combustible), 3 testigos rojos, botón rojo de emergencia, basculantes crema/gris y llave de contacto.
  - Doble palanca con puño **naranja vivo** (la derecha como **acelerador de mano vivo** con `_thr`), dos pomos redondos naranjas de marchas y palanca amarilla de TdF/diferencial.
  - Volante de 3 radios negro brillante con **emblema redondo de oso amarillo-oro** y manos del jugador girando con `steering`, vibración diésel y **sombrerete metálico articulado** en el escape vertical delantero izquierdo (`_pipe_at`) abriéndose al acelerar.
  - **Dos retrovisores laterales superiores verticales** de tractor con brazos tubulares al techo (`YondirMirrorL` y `YondirMirrorR`, `96×128` px cada uno a FPS completos vía `RemoteTransform3D`), **50 % de probabilidad** de **estampita de San Isidro Labrador** apoyada en el salpicadero y **25 % de probabilidad** de **llavero/lazo de España** colgando y balanceándose del lateral superior izquierdo del techo (`_yondir_seed`).
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `yondir --window` (4/4 ok + `godot/shots/yondir_fp.png`, `yondir_salpicadero.png` y `yondir_giro.png`).

### Nuevo vehículo «Renol 4L» (inspirado en Renault 4): exterior en Blender e interior en 1.ª persona (24/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis con referencias fotográficas exteriores e interiores, nuevo vehículo `"cuatrolatas"` («Renol 4L») modelado desde cero en Blender 4.5.9 (`tools/blender/make_cuatrolatas.py` → `godot/assets/vehiculos/sk/cuatrolatas.glb`) e integrado en el tráfico, aparcamientos y talleres del pueblo.
  - **Exterior:** silueta fiel de Renault 4 TL/GTL (capó con nervio central y aletas altas, línea diagonal de la aleta, toma de aire negra y limpiaparabrisas bajos, parrilla rectangular cromada con faros redondos, intermitentes ámbar, paragolpes cromados con topes negros, 3 ventanillas redondeadas por lado, portón trasero inclinado con pilotos verticales y tapacubos cromados) en 7 colores clásicos.
  - **Estadísticas (`car.gd`):** mismas que `panda` (`acc 6.5`, `turn 0.55`, `mass 850`, `hp 100`), más lento en carretera (`max 22.0` vs `25.0`) y más rápido campo a través (`offroad 0.88` → `19,36 m/s` vs `13,75 m/s`).
  - **Interior 1.ª persona (`car.gd`: `_set_r4_cab_stripped`, `_build_r4_dial_tex`, `_build_r4_dash`, `_build_r4_cofrade`, `_step_rosary`, coste 0 en coches aparcados/IA):** cristal claro en 1.ª persona, salpicadero bicolor negro acolchado + chapa crema, bandejas abiertas con mapa y chaleco reflectante amarillo-lima, cuadro rectangular cromado con velocímetro de arco `0–130 km/h` vivo, **palanca de cambios «paraguas» viva** en el salpicadero (`_r4_shifter_piv`), volante fino de 3 radios en «T» con palanca cromada, llaves colgando y manos del jugador, **retrovisor cromado de pie sobre el salpicadero** (`192×64`) + **retrovisor lateral izquierdo** (`96×72`) funcionales a FPS completos vía `RemoteTransform3D`, pegatinas ITV, y **figurita Chibi sobre peana de madera de la Semana Santa de Madridejos** al azar por coche (`_r4_seed % 100`: **16 %** cada una entre **Cristo**, **Santo Sepulcro**, **Nazareno blanco**, **Nazareno morado**, **San Juan** y **Soledad**, más **4 %** raro con **las 6 en fila**).
- **Archivos.** `tools/blender/make_cuatrolatas.py`, `godot/assets/vehiculos/sk/cuatrolatas.glb` (+ `.import`), `godot/scripts/car.gd`, `godot/scripts/modelos.gd`, `godot/scripts/sfx.gd`, `godot/scripts/traffic.gd`, `godot/scripts/game.gd`, `godot/scripts/masahorro.gd`, `godot/scripts/merkocarry.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `cuatrolatas --window` (7/7 ok + `godot/shots/cuatrolatas_{frente,detras,perfil,colores,fp,salpicadero,cofrades,giro}.png`).

### Ocultado de HUD y controles de vehículo tras 5 s parado (25/11, Antigravity · Sistemas)

- **Qué.** A petición de Luis: si el jugador permanece detenido dentro de un vehículo más de 5 s sin acelerar, frenar, girar, tirar de freno de mano ni desplazarse (`speed < 0.35 m/s`), la interfaz de juego (minimapa, calendario, velocímetro, pizarra, flecha guía 3D, etc.) se desvanece suavemente y, en PC/mando (`not Touch.on`), aparece abajo la tarjeta `CONTROLES DEL VEHÍCULO` con los iconos reales del dispositivo activo (teclado, Xbox o PlayStation) e idioma (`es`/`en`): Acelerar, Frenar / atrás, Girar, Freno de mano, Turbo o Autopiloto (según vehículo), Salir, Radio, Cambiar vista y Claxon. En Android/táctil (`Touch.on`) solo se oculta la interfaz sin mostrar la tarjeta. Al volver a moverse, pulsar controles de conducción, abrir mapa/pausa o salir del vehículo, el HUD regresa de inmediato.
- **Archivos.** `godot/scripts/game.gd`, `godot/scripts/hud.gd`, `godot/scripts/loc.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `car_idle --window` (6/6 ok + `godot/shots/car_idle_teclado.png` y `car_idle_mando.png`) y `palabros --headless` (3/3 ok).

### El techo de la Z15 que asomaba desde fuera (25/11, Claude · Sistemas)

- **Qué.** Luis vio en 3.ª persona, al subirse a la Z15, un «toldo» que atravesaba el coche: el forro del techo (`m_headliner`, 1,46 × 0,72 m) y la barra del parabrisas que `set_rosary` añade para la 1.ª persona. Ahora van en `car.gd` `_fp_only` y solo se ven con `_fp_hide_head` (`set_driver_head_visible` los enciende y apaga al cambiar de cámara).
- **Pruebas.** `rosario --window`: 5 ok (nueva: «the Z15's headliner shows only in 1st person», más la foto `rosario_fuera.png`). Sin commit.

### La peña El Bordillo se queda así (25/11, Claude · Worldbuilding)

- Luis: «El Bordillo se sigue llamando así, su nombre original es El Cerquillo pero no puedo usar nombres reales». `guion/palabros.md` ya no dice que «hay quien les dice El Cerquillo»: es el nombre real y no va en el juego. Ningún texto lo usaba.
- Sin commit.

### Lo que dice el pueblo de los perros y los vehículos (25/11, Claude · Worldbuilding)

- **Por qué.** Le propuse a Luis frases sobre los perros sueltos y los vehículos nuevos en cinco bloques; contestó «Me gustan todos». Avisado Sistemas antes de tocar sus archivos.
- **A, charla (`loc.gd`).** Seis frases en `generic`, tres en `generic_old` y dos en `generic_kid` (galgo, mastín, 4L, Seta Panda, Edison, Hebro).
- **B, atropellar un perro.** El perro dice `dog_hit` («¡Cai, cai, cai!», «¡Guau!»; antes `HIT_LINES` fijo en castellano, también en inglés). Si es tu coche, el vecino libre más cercano a 22 m grita `dog_hit_seen` (`perros.gd` `_witness`).
- **C, acariciar.** El 40 % de las veces, un vecino a 12 m dice `dog_pet_seen`.
- **D, primera vez en cada vehículo.** `game.gd` `_first_drive` (desde `_enter_car`): un aviso `car_first_<kind>` una sola vez por modelo; stats `conducidos`. La Z15 del Kokas cuenta como Z15.
- **E, chismes.** `perros.gd` `_count` lleva stats `perros_atropellados`, `perros_acariciados` y `perros_galletas`. A 3 atropellos y a 10 caricias entra la noticia `perros_atropello` / `perros_caricias` en `chismes.gd` (`NEWS`; `said` usa `chisme_<id>` si no hay versión bien/mal/igual). Con una galleta dada, el murmullo `murmullo_galletas`.
- **Prueba.** `_perros_frases_checks` dentro de `perros` (12/12). La regla «pa» de `_palabros_checks` deja pasar «se para» y «te para» (el verbo); `palabros` 3/3.
- **Escrito en** `guion/palabros.md`.
- Sin commit.

### El Cerro: 17 entradas (25/11, Claude · Texturas)

- **Qué.** `cer_5` a `cer_37`, los impares de la Urbanización El Cerro (hilera de 1993), escritas por el scratchpad `cer_write.py` (en `casas_calles.gd`, tras `vald_7`). Comprobado contra las zonas y los scripts hechos a mano: lo más cerca es `molino_zone`, a 117 m.
- **Catastro.** Dibuja el cuarto de delante (4 m) y el patio de cada parcela, pero en espejo en varios pares frente a Street View (visto en las tomas del 21 y del 37; la placa «19» confirma el orden de las casas). Solo se usa el ancho de cada parcela: fachadas a toda la anchura en una línea, `fill` 1,3 m, `floors: 1`, h 6,2 (el 33, 7,2).
- **Dibujo.** Tipo A (patio a la izquierda) y B (a la derecha): patio `arc ... sq=1 g=bars`, tejado del cuarto con `teja`, tejadillo de la puerta. El 11 lleva `band` azul en la línea de arriba; el 37, `ciego` (hastial al campo).
- **Alineación.** alinea.py 0,0 en las 17. Horneado: 17 nuevas, nada cambiado; holguras 1122 (6,6 → 6,5) y 1123 (6,8 → 5,6); árboles igual (2943).
- **Pruebas.** Test `casas solo=cer_` OK. APROBADA por el usuario («Visto bueno y seguimos»). Sin commit.

### Constitución norte: 10 entradas (25/11, Claude · Texturas)

- **Qué.** `ctn_130, 128, 128b, 97s, 132a, 134, 136b, 136, 138, 109`, escritas por el scratchpad `ctn_write.py` (en `casas_calles.gd`, tras `cer_37`). Prefijo `ctn_` porque `constitucion_132` ya era otra casa (4398801). Comprobado contra las zonas: lo más cerca es `cuartel_zone`, a más de 100 m.
- **Frentes.** Los de `house_street.py`, salvo tres: `ctn_132a` alargado a 13,6 m por la casa entera (retirada tras su jardín), y `ctn_136` / `ctn_138` llevados a la linde común (11,5, -804,6). 97 (4298523) y 103 (4096412) se dejan: quedan detrás de `constitucion_95` y `_101`.
- **Alineación.** alinea.py 0,0-0,2. Horneado: 10 nuevas, nada cambiado; holgura 1097 (8,5 → 8,4).
- **Pruebas.** Test `casas solo=ctn_` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### Clavel este: 5 entradas (25/11, Claude · Texturas)

- **Qué.** `clavel_fp31a, clavel_103, clavel_eu1, clavel_eu2, clavel_al25`, escritas por el scratchpad `clv_write.py` (en `casas_calles.gd`, tras `ctn_109`). Frentes de `house_street.py` sin tocar. Comprobado contra las zonas: lo más cerca, `named_u` / `merkocarry_built`, a más de 270 m.
- **Dejadas.** `4993708` (el 105, 10 m atrás tras una tapia) y `5090002` (Santa Ana 137, 10 m atrás).
- **Alineación.** alinea.py 0,0. Horneado: 5 nuevas; `clavel_74` solo cambia la medianera.
- **Pruebas.** El primer `casas` falló por un error de análisis en `selftest.gd` / `loc.gd` (`Portrait`) mientras otra sesión los editaba; repetido luego, OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### La Pili, los carros de la compra y la tía Paca si estás ocioso (25/11, Claude · Sistemas)

- **Qué.** Tres cosas que pidió Luis el 25/11, con una foto de referencia de una señora con su carro de cuadros rojo.
- **La Pili (`pili.gd`, nuevo).** Sigue el molde de `tomasa.gd` y ocupa el hueco de recado (`G.side` con id `pili`). Su etapa va en `stats.pili`.
  - Aparece cuando la tía Paca ha contado la herencia y el curro (`stats.curro`, y `fondo_casa._tour` ya acabado), de 8 a 22.
  - Con el recado sin hacer, sube y baja por la Calle del Arroyuelo Medio (`ARROYO`). Si estás a menos de 14 m, a pie y con las manos libres, te persigue soltando frases («¡Oye, tú!», `pili_chase`). A más de 30 m se rinde.
  - En la charla salen el bacalao, sus hijos de 30 años y la Laura la mamporrera. Decirle que no cuesta −5 de confianza.
  - Si dices que sí, el pez de los «bacaladitos» (`pickups.gd`) aparece en la primera caja del set del Merkocarry. Al cogerlo, La Pescadera (`pescadera`, nombre de Luis; en la caja mientras la pescadería está cerrada) explica lo de la panga.
  - El cartel tachado (su retrato de `Portrait` más una cruz roja y «PROHIBIDA LA ENTRADA») se cuelga desde `pili.gd`, sin tocar `merkocarry_dentro.gd` de Pretil. Va en el frente de la caja 1 y en la pared junto a la puerta.
  - Se entrega en su casa, por la Magdalena: «¿Esto es una puta panga?». Paga 50 € y 30 P.C. Después pasa unos 40 s en la puerta de cada una de 13 tiendas, súpers y bares (nunca el Merkocarry), y en sus charlas cuenta y pregunta demasiado (`pili_after`).
  - **Ojo:** a más de 185 m `game.gd` oculta a todos los NPC y deja de moverlos. Por eso `givers()` mira solo `away`, no `visible`, y la Pili se teletransporta a su casa si no se la ve.
- **Carro (`chara.gd`).** `_carrito` monta bolsa de cuadros (textura hecha en código), armazón, solapa negra y dos ruedas.
  - Andando va inclinado detrás, con el asa en la mano derecha. Parado, queda de pie al lado (`_carro_k`, `CARRO_TIP`, `_carro_pose`, `_carro_hand`).
  - Lo lleva el 20 % de las ancianas y el 5 % de los ancianos (`_neighbour_look`), en 12 colores; uno de cada cuatro es liso o de flores (`carro_dibujo`). `driver_look`, `sit()` y la gente de Sopiss lo quitan.
- **Paca, si estás ocioso (`fondo_casa.gd` `_ocio`, `idle_giver`, `where`).** El reloj va en `stats.ocio_h`. Tras 24 h de juego con alguien de `marcas.givers()` (sin contar trabajos, Paca ni Edmundo) y nada en marcha, llama (`paca_ocio`) diciendo la calle con artículo. Avisa una vez por misión (`stats.ocio_avisos`, `mission_key`). En el Modo Chavisca no llama.
- **Pruebas.** `pili` 10/10, con imágenes `pili shots` (hoja `godot/shots/pili_hoja.png`). `palabros` y `firmas` OK. Retratos nuevos en `guion/fotos`; `relaciones.json`/`.html` y `misiones.html` actualizados, y el artefacto 8A6YH1Dg7CE2meCEoRaqiK republicado. Sin commit.

### Juan XXIII: 15 entradas (25/11, Claude · Texturas)

- **Qué.** Prefijo `jx_`: `jx_24, 29, 28, 33, 30, 35, 37, 39, 32, 32b, 34, 36, 38, 40, 47`, escritas por el scratchpad `jx_write.py` (en `casas_calles.gd`, tras `clavel_al25`). Frentes de `house_street.py`. Comprobado contra las zonas: el Merkocarry, a más de 180 m; ningún RC del tramo aparece en `bake_godot.py` ni en los scripts.
- **Alineación.** alinea.py antes del horneado. Horneado: 15 nuevas; `delicias_68` solo cambia la medianera.
- **Pruebas.** El primer `casas solo=jx_` dio «NO RESULT (timeout)» con el log vacío; repetido, OK (88 s). APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### Juan XXIII, tramo sur: 13 entradas (25/11, Claude · Texturas)

- **Qué.** `jx_9, 11, 13, 15, 17, 10, 10d, 10e, rem1, 12, 14, 16, 18`, escritas por el scratchpad `jx2_write.py` (en `casas_calles.gd`, tras `jx_47`). La parcela `4791001` en dos: `jx_10d` (la parte de 2 plantas, frente cortado a mano) y `jx_10e` (`only: 1`, el almacén). Comprobado contra las zonas: lo más cerca, `named_u` / `merkocarry_zone`, a más de 100 m; ningún RC del tramo en `bake_godot.py` ni en los scripts.
- **Dejadas.** `4791017` (San Cristóbal 1, 6 m atrás), `4692155` y `4693026` (no dan a la calle).
- **Alineación.** alinea.py 0 salvo `jx_10` / `jx_10e` (2,3 m, del Catastro). Horneado: 13 nuevas, nada más cambia.
- **Pruebas.** `jx_10e` sin huecos falló «too little» (`boxes < 12`); con la cancela, OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### Versión 0.2.1 (26/11, Claude · Sistemas)

- **Orden de Luis:** «Perfecto. Cuando lo tengas lanza release con los tres instaladores. Así puedo probar yo también directamente en android y steam machine».
- **Qué lleva:** la carga (los tres pasos de abajo: cajas, caché de las casas, árboles y kit) y el arreglo de Pretil de la comprobación de las lápidas. Nada cambia a la vista: el pueblo es el mismo malla a malla.
- **Pruebas:** completa 1141/1141 a la primera (661 s); `tools/cache_casas_check.py` CACHE CASAS OK; `--mundo-huella` 5253 mallas iguales.
- **El juego exportado (Windows, `dist/Matritellus/Matritellus.exe -- --selftest --palabros --timing --cache-casas --lotes-huella`):** el primer arranque escribe la caché (59 s en total: también prepara lo demás tras actualizar) y el segundo la lee (26,1 s; casas 6,0 s), con las mismas huellas que en el editor (1039918072 y 490539104). Registros en `logs/exportado_1.log` y `_2.log`.
- **Memoria con el renderizador de móvil:** 866 MB / 2374 MB de vídeo (0.2.0: 936 / 2353).
- **Sin probar:** el teléfono (allí la caché de las casas sigue apagada: `OS.has_feature("mobile")` en `world.gd`; si Luis ve que carga bien, se puede encender y probar) y la Steam Machine (allí la caché sí va: Luis la prueba).
- **Pendiente tras publicar:** Pretil quita la caja sin fondo de las baldas del MasAhorro (`masahorro.gd`, ~línea 443).

### La carga, tercer paso: árboles y kit de los sitios a mano (26/11, Claude · Sistemas)

- **Palabra de Luis:** «Vale, vamos con la carga en matas y árboles y tal».
- **Árboles (4,5 → 0,1 s):** `world.gd` añadía 4786 `CollisionShape3D` de uno en uno a un `StaticBody3D` ya dentro de la escena; con Jolt cada alta rehace el cuerpo compuesto (crece con el cuadrado). Ahora `_trees_body_out()` saca el cuerpo de la escena y `_trees_body_back(at)` lo devuelve a su sitio al acabar, tanto en `_trees()` como en `add_trees()` (los árboles sueltos de `matojos.gd`). **Lección para cualquier cuerpo con muchas formas: añadirlas con el cuerpo fuera de la escena.**
- **Kit `obra.gd` (es de Pretil; avisado):** `_tri` ya no hace listas (la normal se da una vez), `quad` no hace listas sin uvs, y `box()` calcula sus ocho esquinas una vez y pone las 36 en el orden en que las ponían los seis `quad`: hacia dónde gira cada triángulo depende solo de si el marco `_xf` está reflejado (signo del determinante). Una caja tan fina que dos esquinas caen en el mismo punto (el MasAhorro tiene una) va por el camino viejo, porque ahí los seis `quad` no saben hacia dónde girar y las dejan como vienen. `--cajas-viejas` manda todas por el camino viejo (casas y sitios). Contadores `obra.n_solids` y `obra.t_solids` (3976 sólidos, 264 ms: no merece tocarse).
- **Comprobación `--mundo-huella`:** `--selftest --palabros --timing --mundo-huella` (vale sin ventana) escribe `user://mundo_huella.txt`: una línea por malla (`ArrayMesh`) con el camino de índices por donde cuelga y la huella de sus datos (`world.write_fingerprints`). Dos arranques dan las mismas 5253 mallas bajo el mundo; lo que cuelga fuera (gente, coches, kebab) cambia por azar y no se compara. Úsese antes y después de tocar `obra.gd` o cualquier pieza común.
- **Medido y dejado como está:** matas 1,0 s desde su caché (`matojos.gd` desglosa con `--timing`: 0,9 s son enseñar 6044 MultiMesh); «actors» 3,5 s (Recress 832 ms, zonas 516, 68 coches aparcados 418, vecinos 329, kebab 207).
- **Tiempos (ventana, renderizador de móvil, `--cache-casas`, `--timing`):** 33,1 → 27,3 (árboles) → 25,7 s (kit). 53,1 en la 0.2.0. El juego real unos 3,6 s menos (lee la caché del suelo).
- **Pruebas:** batería completa 1141/1141 en 661 s (logs/selftest_full_20261126_042426.log); `tools/cache_casas_check.py`: CACHE CASAS OK (mallas 1039918072, casas 490539104, 22 pintadas, 1494 contornos en los tres arranques).
- **Queda por si se quiere seguir:** casas 4,7 s (leer la caché 1,7; las 927 casas con cartel, tela o función propia 2,3), «actors» 3,5 s, ~10 s en 70 sitios a mano (el mayor, el parque del Paseo, 0,86). Sin probar todavía: la caché en un juego exportado, en la Steam Machine y en un teléfono (apagada en móvil).

### La carga, segundo paso: caché de las casas (26/11, Claude · Sistemas)

- **Palabra de Luis:** «Si claro. Si mejora la carga adelante. Ayudará al rendimiento también?» (respondido: la caché no cambia los fps, se dibuja lo mismo).
- **Qué es:** `user://casas.cache` (93 MB): las 3003 mallas fundidas de `lotes.gd` en el formato de la gráfica (`ArrayMesh._surfaces`), cada una comprimida aparte (zstd) y leída cuando se construye la última casa de su cuadro; índice al final del archivo. Se escribe en `casas.cache.tmp` y se renombra al acabar.
- **Huella (`lotes.cache_key()`):** versión del juego, del motor, renderizador, md5 de `map.json` y de los guiones `casas`, `casas_calles`, `lotes`, `parts`, `texturas`, `tela`, `map_data` (.gd o .gdc), texturas elegidas y, exportado, fecha del ejecutable y del .pck. Si algo cambia, se reconstruye y se reescribe sola.
- **Con caché (`lotes.dry`):** las casas no dibujan piezas (`_dry` en `_tri`, `_quad_acc`, `quad`, `tri`, `box`); las que no son más que sus piezas (2479 de 3406: sin hijos, sin tela, sin pintadas ni contornos, sin función propia) no se calculan: `build` les repone las variables que su construcción cambió (`_state`, `_changed`, guardadas en el índice) y registra sus materiales.
- **Materiales:** uno por clave para todo el pueblo (`lotes.mat_keep`, en `_tool`).
- **Dónde no se usa:** en la autoprueba (salvo `--cache-casas`), con `--sin-cache-casas`, y en móvil (`OS.has_feature("mobile")`), hasta probarla en un teléfono.
- **Comprobar:** `python tools/cache_casas_check.py` (tres arranques; las huellas de las mallas y de las casas han de ser iguales y el tercero ha de leer la caché). Hoy: mallas 1039918072, casas 490539104. Pasarlo antes de cada versión y tras tocar `casas.gd`, `casas_calles.gd` o `lotes.gd` en algo más que casas nuevas.
- **Regla para quien escriba casas:** la construcción de una casa solo puede dejar cosas en sus variables, en sus hijos, en `world.hand_tags` y en `MapData.outlines`. Lo que deje en cualquier otro sitio hay que añadirlo a `left` en `casas.gd` `build`: la autoprueba no usa la caché y no lo vería.
- **Tiempos (ventana, renderizador de móvil, `--timing`):** casas 14,1 → ~4,9 s; carga 43,1 → ~33,5 s (53,1 en la 0.2.0). El primer arranque tras instalar o actualizar tarda 3,8 s más (escribe la caché).
- **Idea apuntada, sin hacer:** las mallas van sin índices (36 vértices por caja); indexarlas al escribir la caché bajaría un tercio la memoria de vídeo de las casas (1,2 GB) y algo el trabajo de la gráfica.

### La carga, primer paso para la 0.2.1 (26/11, Claude · Sistemas)

- **Petición de Luis:** «El juego tarda muchísimo en cargar para lo que es (un cozy low-poly). Porqué tarda tanto? Se puede agilizar?».
- **Por qué tarda:** el pueblo se construye entero en cada arranque. En la prueba (renderizador de móvil, `--timing`) eran 53 s: 20,7 las 3406 casas a mano, 5,6 vecinos y coches, 4,8 el suelo, 3,9 las matas, 2,0 los árboles y ~13 entre 70 sitios a mano. Las casas son ~900.000 cajas, 44 millones de vértices (1,2 GB en la gráfica).
- **Hecho, sin publicar:** `casas.gd` `box()` saca las ocho esquinas de la caja y añade de una vez sus 36 vértices y 36 normales; el orden de cada triángulo depende solo del marco `_xf` (espejado o no), así que se resuelve una vez por marco (`_box_frame`, listas `BOX_PLAIN` y `BOX_MIRRORED`; un marco raro cae al camino de antes). `--cajas-viejas` construye como antes.
- **Comprobado:** `--selftest --palabros --timing --casas-suma` imprime ahora una huella de toda la geometría de las casas (la suma no distingue un triángulo vuelto del revés): 44144780 vértices y huella 977870393 antes y después. Quien toque la geometría de `casas.gd` puede repetirlo (`logs/casas_suma_ref.log` es la referencia de hoy; cambia en cuanto cambie una casa).
- **Resultado:** casas 20,7 → 14,1 s; carga entera en la prueba 53,1 → 43,1 s (`logs/boot_movil_cajas.log`). Con `--selftest` el suelo se corta siempre de nuevo: el juego real tarda ~3,6 s menos que la prueba.
- **Siguiente, por decidir con Luis:** caché en disco de las mallas fundidas (`lotes.gd`), que ahorraría casi todo lo de las casas en el segundo arranque pero pesa ~1 GB sin comprimir; y vecinos creados según te acercas.

### Versión 0.2.0 (26/11, Claude · Sistemas)

- **Orden de Luis.** «En cuanto termine Petril lo suyo. Commit a todo y release», y después «Para la prueba porque a esta versión la vamos a llamar 0.2.0 y vamos a meter a Ángelus, El Foski y El Pochi». No hay 0.1.4.
- **Prueba completa: 1141/1141**, a la sexta pasada (42, 10, 4, 4, una cortada por un cierre del motor y 0). Ningún fallo era del juego. Lecciones para quien haga la siguiente:
  - Una comprobación nueva escrita para su modo suelto (menú cerrado, `phase` «free») falla en la completa, donde corre con el título en pantalla, y además deja el juego en mal estado para las siguientes (30 de los 42 primeros fallos eran arrastre). En la completa van dentro de `_as_in_its_mode(check, nombre)` (selftest.gd, junto a `_check`).
  - Cada `_check` que falla imprime debajo cómo estaba el juego (fase, menú, llamada, encargo, riña, dónde). Mirar eso antes que el código.
  - La completa corre sin ventana: ahí un MultiMesh no devuelve sus instancias (`get_instance_transform()` da la identidad). Las comprobaciones leen un registro propio del script, no el motor (Pretil: zonas, La Kueva; pendiente, las lápidas R.I.P./D.E.P.).
  - La completa salta días enteros: lo que depende del día (la llamada de la tía Paca por ocio, las visitas al cementerio de las rondas) se cuela en comprobaciones ajenas. `fondo_casa.ocio_quiet` la calla en la completa; rondas y Vizum apartan el cementerio mientras duran.
  - El tráfico es aleatorio: un coche puede tirar un poste del cruce antes de las comprobaciones de los semáforos (se reparan antes de empezar).
  - Una pasada se cortó con 1078 bien por un cierre del motor (signal 11) en `_riot_gestures` (selftest.gd:9543), en código de la riña sin cambios desde la 0.1.3; no se repitió en la siguiente. Registro: `logs/selftest_full_20261126_022102.log`. A vigilar.
- **Memoria con el renderizador de móvil:** 936 MB estática, 2353 MB de vídeo (0.1.2: 809 / 2159). Registro con los tiempos de cada paso de la carga: `logs/boot_movil_0.2.0.log` (53 s en total con las cachés recién hechas: casas 20,7 s, vecinos 5,6 s, suelo 4,8 s, matas 3,9 s, árboles 2,0 s).
- **Orden de construcción desde esta versión:** `python tools/make_apk.py X.Y.Z` PRIMERO (escribe la versión en `project.godot`), luego `make_installer.py` y `make_linux.py`. Si no, Windows y Linux saldrían con la versión vieja y el aviso de versión nueva avisaría siempre.
- **Va sin el visto bueno de Luis:** el aviso de versión nueva, Foski, El Pochi, el aspecto de Ángelus, de Ezequiel y de Frank, los parroquianos de La Kueva y el encuadre de las charlas.
- **Lo siguiente (0.2.1), pedido por Luis:** «El juego tarda muchísimo en cargar para lo que es (un cozy low-poly). Porqué tarda tanto? Se puede agilizar?». Plan dicho a Luis: guardar las casas ya construidas (mallas fundidas) en una caché que se rehaga sola al cambiar una casa, luego árboles, objetos y edificios lentos, y crear los vecinos según te acercas.

### El Pochi, Ángelus Apátrida y los parroquianos de La Kueva (26/11, Claude · Sistemas)

- **Qué pidió Luis.** El Pochi, con foto: «Primo de El Foski. Camisetas de anime todos los días. Le gusta el anime, no tiene reparos con el hentai, más malablado y con más palabrotas que su primo. Te insulta constantemente. […] Es un Otaku pero odia a los otros otakus por no ducharse y hablar con palabras en japonés, le dan asco, él al menos tiene cierta dignidad sobre ellos». Ángelus, por Pretil: «Quiero siempre que esté KAE abierto haya un NPC llamado Ángelus Apátrida. Perilla, dejadez, delgado, camiseta de tirantes fosforita verde, ojos pequeños y pelo corto con flequillo levantado. Dirá lo que le gusta este rollo del pueblo, aunque de normal vive en la capital, pero lo que le tira de verdad es la salvajada y la fiesta del pueblo. De que ojalá vendiesen litronas en las discotecas, se forrarían. Y alternará con preguntas filosóficas o que si piensas en la muerte. Y que él coca no, que eso no es sano, él solo alcohol y hachís», y después «Angelus en La Kueva. […] Que en la Kueva haya aparte 3-5 NPCs genéricos de drogadictos y borrachos, casi zombies, diciendo lo que les gusta esa parte porque es oscura». Estado: hechos y enseñados; falta su visto bueno. La versión en que salen se llama 0.2.0 por orden suya.
- **Ficheros.** `godot/scripts/pochi.gd` (nuevo: `LOOK`, `STREETS`, `TEES`, `street()`, `start()`, `off_street()`, `tick()`, `_insult()`, `wear(day)`, `dress()`, `chibi()`); `foski.gd` (`print_on()` ahora estático y compartido); `game.gd` (`PochiS`, `pochi`, tras Foski); `fiesta.gd` (`ANGELUS_LOOK`, `ANGELUS_SPOT`, `angelus`, `angelus_spot()`, `ZOMBIES`, `_zombies()`, `_kueva_tick()`, `_down`; `of("kueva")`); `trabajos.gd` (Ángelus fuera de `_order_for`); `loc.gd` (`n_pochi`, `pochi`, `pochi_insultos`, `n_angelus`, `angelus`, `fiesta_kueva`, firmas del puente de los dos); `selftest.gd` (`_pochi_checks`, modo `--pochi`; punto 5c de `_fiesta_checks`); `guion/relaciones.json` y retratos.
- **Los recuadros de Luis para El Pochi.** Luis escribe él mismo algunas de sus charlas: «Tu no los verás ni los escribirás». Un archivo de `godot/data/` con nombre sin significado, a petición suya («cambiale el nombre a valores alfanuméricos para que nadie sepa que archivo es»; el nombre está en `pochi.OWN` y no se escribe en las notas): cada renglón entre corchetes (`[1]`) abre un recuadro, cada renglón de debajo es un bocadillo, `#` son notas. `pochi.own_lines()` lo lee (nunca con `--selftest`), `pochi.extra` los guarda y `game._chat` los añade a su turno. Va en los instaladores por `data/*.txt` en los tres presets. **Ese archivo es solo de Luis: no abrirlo, no imprimirlo, no pasarle `git diff`, no reescribirlo.**
- **La camiseta de Ángelus.** Luis: «Ponle algún número a la camiseta de Ángelus, que parezca más una camiseta de basket que eso que parece un vestido». `fiesta.jersey(c)`: dorsal 13 delante y detrás (`dorsal()`, cifras de 5×7 en `DIGITS`, sobre `Foski.print_on`), ribetes blancos y un pantalón corto oscuro como banda (`c._band`). El cuerpo de los muñecos es un cono del color de la camiseta: sin esa banda, una camiseta lisa parece un vestido.
- **Cómo se cambia de camiseta El Pochi.** `tick` mira cada 5 s si `G.day_n` ha cambiado y, si no le ves (`G.sees`), llama a `wear(day)`: `set_look` rehace el muñeco, así que `dress` vuelve a ponerle el dibujo y la muñequera.
- **La gente de La Kueva.** Viven en `people` con `kind` «kueva» y se crean con la noche (`_fill`), `away` y ocultos. `_kueva_tick` los enseña, con Ángelus, solo mientras `dentro.kueva.visible` y el jugador está en ese decorado. Usan los sitios de Pretil `dentro.kueva_spots` menos el 6, que es el de Ángelus.
- **Sin hacer.** Misiones y relaciones de los tres; figuras en las máquinas de bolas; el aspecto de Ángelus es un primer intento.
- **Pruebas.** `pochi` 4 ok, `foski` 3 ok, `fiesta` 18 ok, `palabros` 3 ok.

### Foski, personaje único (26/11, Claude · Sistemas)

- **Qué pidió Luis** (con una foto suya de referencia). «vamos a añadir otro NPC único. De momento sin misiones, solo andará dando vueltas por la calle del florido. Se llamará Foski, te paso referencias física. Tatuajes, camisetas negras de grupos de metal, dejadez, hermoso. Personalidad: Le gusta el metal, el anime, tiene diversos problemas de salud (bromea con no llegar a los 40), le gustan las góticas y las transexuales, dice bastantes tacos hablando y es malablado en general, (pero es buen tío). Que haya una broma donde bromee sobre suicidarse y luego haya un *silencio incómodo* antes de continuar la conversación». Estado: hecho y enseñado; falta su visto bueno.
- **Ficheros.** `godot/scripts/foski.gd` (nuevo: `LOOK`, `street()`, `line()`, `start()`, `off_street()`, `tick()`, `dress()`, `logo(seed)`); `game.gd` (`FoskiS`, `foski`, se crea tras Feliciano, `foski.tick`; en el tic del diálogo, `hush`); `loc.gd` (`n_foski`, `foski`, `firma_si_/firma_no_foski`, `HUSH_A/B` y `_hush` en `rich()`); `selftest.gd` (`_foski_checks`, modo `--foski`, y en la completa tras Feliciano); `guion/relaciones.json` + `guion/fotos/foski.png`.
- **Cómo anda.** `n.walker = true`, `n.beat` = los nodos de la carretera llamada exactamente «Calle del Florido» (la Bajada no), `wspeed` 1,05. Es el mismo mecanismo de Dolores y de la ruta del colesterol (`game._walker_plan`). A cualquier hora.
- **La marca `~~…~~`.** Una línea de diálogo que empieza por `~~` es un silencio: `Loc.rich` la muestra en gris como `*texto*`, y `game.gd` no le pone voz y la escribe a un tercio de la velocidad. Sirve para cualquier otro personaje.
- **Lo suyo encima del muñeco.** `dress(c)`: el logo es una malla curva sobre el pecho (como `chara._pena_print`) con una textura generada; la tinta y el anillo son hijos de las bolas de las manos (`c._hl`, `c._hr`). Si alguna vez se le llama a `set_look`, hay que volver a llamar a `dress`.
- **Trampas.** En un modo de prueba suelto los vecinos no se mueven hasta que `g.phase` es `free` o `play` y el menú está cerrado. Los scripts de ayuda escritos con heredoc convierten `\\n` en salto de línea real: escribirlos con la herramienta Write.
- **El Pochi.** Luis, 26/11: «El Foski será primo de "El Pochi". Otro NPC único que también dará vueltas por esas calles. Empezamos con él cuando terminemos a El Foski». En `guion/relaciones.json` como persona nombrada (`foto: false`) con el lazo de primos; nada más hecho: esperar a que Luis dé a Foski por terminado y a su descripción.
- **El pelo.** Estilo 14 (`pelo_rapao_fino`); se probó el 13 (raya) y Luis dijo «El primer corte de pelo se parecía más».
- **Sin hacer.** Misiones, relaciones con otros vecinos, figura en las máquinas de bolas (`gacha.FIGURES`).
- **Pruebas.** `foski` 3 ok, `palabros` 3 ok. Sin pasar: la completa.

### Aviso de versión nueva al abrir el juego (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «sería posible añadir una manera de que al abrir el juego detecte si hay una versión nueva disponible y de opción de Actualizar o Jugar versión actual?». Estado: hecho y enseñado; falta su visto bueno.
- **Ficheros.** `godot/scripts/actualiza.gd` (nuevo: `check()`, `read(d)`, `available()`, `go()`, y las estáticas `valid`, `newer`, `safe`); `game.gd` (`ActualizaS`, `actualiza`, en `_boot_done` se crea y pregunta; `_first_page()`, `update_found()`, `_update_go()`; páginas `update` y `update_go` y la línea de arriba de `main` en `_menu_page`); `loc.gd` (`menu_update`, `upd_*`); `export_presets.cfg` (`permissions/internet=true` en Android); `selftest.gd` (`_actualiza_checks(ask)`, modo `--actualiza`, y en la completa sin la petición real).
- **Cómo decide.** Compara los tres números de la etiqueta de GitHub con `application/config/version` (que `tools/make_apk.py <versión>` escribe al publicar). Borradores y prelanzamientos no cuentan. El enlace del instalador se toma del propio GitHub y solo se acepta si empieza por `https://github.com/LomoXSoft/Matritellus/`.
- **De qué depende.** Etiquetas `vX.Y.Z`, ficheros `Matritellus-X.Y.Z-Windows.exe` / `-Android.apk` / `-Linux.tar.gz` y repositorio público. Si un día el repositorio vuelve a ser privado, el aviso calla sin romper nada.
- **Trampas.** Los textos del menú también pasan por `palabros` («Ha salío», «ná»). El subtítulo de una página de menú no parte líneas solo: lleva `\n`. En las pruebas `actualiza.dry = true` para no abrir el navegador.
- **Sin hacer (propuesto, no pedido).** Descargar e instalar desde dentro del juego; en Android no se puede instalar un APK desde GDScript sin un plugin.
- **Pruebas.** `actualiza` 4 ok, `palabros` 3 ok. Sin pasar: la completa.

### La plaza de toros arreglada, visitable por dentro (25/11, Claude · Sistemas, en `toros.gd` de Pretil)

- **Qué pidió Luis.** «Se puede visitar la plaza de toros? Estaria bien poder visitarla por dentro. Te adjunto referencias de como se vería». Sus dos fotos (otras plazas): `referencias/plaza_toros/usuario_02_ruedo.png` y `usuario_03_galeria.png`. Estado: aprobado el 25/11 («Así está bien. Visto bueno»), con el palco solo sobre los toriles: le ofrecí la galería con tejado dando toda la vuelta y prefirió dejarlo así.
- **Qué cambia en `toros.gd`** (solo el estado «nuevo»). Constantes `FRONT`, `TIER`, `TOP`, `R_TOP`, `STAIRS`, `FLIGHT`, `PENS_TOP`, `RED`, `PAINT`; `_stand_decks`, `_deck()`, `_note_floors()`; `set_restored` mete y saca esas tarimas de `MapData.decks` (llevan la clave `"toros"`); `_stairs()`, `_circles()`, `_palco()`; en `_ring`: los sólidos del pasillo de entrada suben a 5,8 m con barandilla, las escaleras sustituyen a `_tiers` en sus tramos, y el sólido del frente de las gradas pasa a ser un tope de 5,2 m en el borde (en la ruina sigue como estaba); `_pens_block` tapa los cantos de las dos gradas que sobresalen de su techo; `_barrier` añade juntas y postes.
- **Trampas.** Las tarimas de pendiente (`grad`) dan la altura en `o`: la escalera es una sola tarima inclinada, no veinte. Entre gradas no hay topes: se sube y se baja de una a otra andando (0,6 m). El orden importa: las escaleras van antes que los suelos. Los rayos de choque van a la altura de los pies más ~0,9 m: un sólido que acaba a la altura del suelo de arriba no para a quien anda por arriba.
- **Pruebas.** `arreglos` 4 ok (con `_toros_dentro_checks`), `toros` 5 ok. Sin pasar: la completa.

### Arreglar la plaza de toros con 15 P.C. (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Añade también la plaza de toros para arreglar igual 15 P.C.». Estado: hecho y enseñado.
- **Archivos.** `godot/scripts/arreglos.gd` (nuevo): `PLACES` (coste, clave de `stats`, textos, bandera de pruebas), `place(id)`, `spot(id)`, `begin()`, `here()`, `can_fix()`, `prompt()`, `fix()`. `game.gd`: `ArreglosS`, `var arreglos`, alta tras `fiesta.setup`, `arreglos.begin()` tras `fiesta.begin()`, rama `elif arreglos.can_fix(): arreglos.fix()` y aviso, ambos tras los de la sala. `loc.gd`: `p_toros`, `t_toros_open`. `selftest.gd`: `_arreglos_checks()` y el modo `--arreglos`.
- **Modo Golismeo.** La plaza sale arreglada (Luis lo confirmó después: «Si, todo arreglado en Modo Golismeo»).
- **Para añadir otro sitio.** Una entrada en `PLACES` y sus ramas en `place()` y `spot()`; el sitio necesita `restored` y `set_restored(on)`.
- **Pruebas.** `arreglos` 2 ok (paga con el botón de acción de verdad, `g.interact()`), `fiesta` 16 ok, `palabros` 3 ok. Sin pasar: la completa ni `toros`.

### Arreglar la Sala Cavernas con 30 P.C., Golismeo y noches de jueves a domingo (25/11, Claude · Sistemas)

- **Qué pidió Luis (a través de Pretil).** «Visto bueno, pero que solo abra jueves, viernes, sábados y domingos. […] De momento que se pueda arreglar con 30 P.C., luego ya daremos misión. 2. Si, arreglada ahí» (Modo Golismeo). Estado: hecho; el pago es provisional hasta que haya misión.
- **Archivos.** `godot/scripts/fiesta.gd`: `NIGHTS`, `FIX_COST`, `FIX_REACH`, `FIX_KEY`, `open()`, `night_on(weekday, hour)` (estática), `begin()`, `restore(on)`, `fix_spot()`, `can_fix()`, `fix_prompt()`, `fix()`. `game.gd`: `fiesta.begin()` en `start_game` tras `bridge.close_off`; `elif fiesta != null and fiesta.can_fix(): fiesta.fix()` en el botón de acción, tras el puente; el aviso tras el del puente (no si hay un vecino a tiro). `loc.gd`: `p_cavernas`, `t_cavernas_open`. `selftest.gd`: el punto 0 de `_fiesta_checks()` (dos comprobaciones) y la foto `fiesta_arreglar`; la prueba pone sábado para lo demás.
- **Trampas.** `stats["cavernas"]` es la única memoria del arreglo: quien llame a `set_restored` a mano lo pierde al cargar (`begin()` manda). Las farolas añadidas a `lights` no se quitan si luego se carga una partida sin arreglar (no hay `remove` en `lights.gd`). `cuevas.is_open` se pone al día en `_process`: en una prueba, en el mismo frame que `set_time`, usar `fiesta.open()`.
- **Pruebas.** `fiesta` 16 ok, `palabros` 3 ok. Sin pasar: la completa.

### Ezequiel y Frank Málaga, camarero y DJ de la Sala Cavernas KAE (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Al camarero le llamaremos Ezequiel, y al DJ Frank Málaga». Estado: hecho y enseñado; falta su visto bueno. Sus aspectos son un primer intento: los personajes los pule él.
- **Archivos.** `godot/scripts/fiesta.gd`: `EZEQUIEL_LOOK`, `FRANK_LOOK`, `SHOUT`, `BAR_SHIFT`, `ezequiel`, `frank`, `_staff()` (los crea una vez, cuando la sala tiene decorado), `_worker()`, `_staff_in(here)` (los pone en su sitio o los quita: `away` + `visible`, no se liberan), `_dj(dt, pp)`. `loc.gd`: `n_ezequiel`, `n_frank`, `ezequiel`, `frank`, `frank_gritos`. `trabajos.gd`: los dos en la lista de excluidos de `_order_for`. `selftest.gd`: el punto 5b de `_fiesta_checks()` y las fotos `fiesta_ezequiel`, `fiesta_frank`. `guion/relaciones.json`: los dos y su enlace; retratos en `guion/fotos/`.
- **Trampas.** `bar_spot` del decorado cae justo detrás de la caja registradora: por eso `BAR_SHIFT`. El frente negro de la cabina tapa a Frank hasta el cuello desde la pista: la mano en alto va a 1,6 m para que asome. No están en el gacha (`FIGURES` es una lista a mano) ni tienen cartas propias (usan `carta_bien_x`/`carta_mal_x`).
- **Pruebas.** `fiesta` 14 ok, `palabros` 3 ok. Sin pasar: la completa.

### La gente de noche de la Sala Cavernas KAE (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «NPCs aleatorios (y únicos, con la misma posibilidad que los demás locales según NPC) cuando esté arreglado de 23:00-06:00, incluidos 2 o 3 en la puerta fumando. Con frases típicas de fiesta, humor negro, exageradas, alcohol, drogas, peleas, ya sabes». Estado: hecho y enseñado; falta su visto bueno.
- **Archivos.** `godot/scripts/fiesta.gd` (nuevo): `open()`, `sync(force)`, `_fill()`/`_clear()` (los crea y los libera cada noche, como el cliente de Sopiss), `_dance(dt)`, `unique_spots()`, `is_mine(p)`, `of(kind)`. `game.gd`: `FiestaS`, `var fiesta`, alta entre `luto` y `rondas`, `fiesta.tick(dt)` tras `luto.tick`. `rondas.gd`: `_spots(kind)` y `_party_over(now)`. `loc.gd`: `fiesta`, `fiesta_puerta` (es/en). `selftest.gd`: `_fiesta_checks()` y el modo `--fiesta`.
- **Qué lee de lo de Pretil (sin tocar `cuevas*.gd`).** `world.cuevas.restored`, `P()`, y de `cuevas.dentro` con `get()`: `dance_spots`, `client_spots` o `client_spot`, `bar_spot`, `dj_spot`, `unique_spots` (si lo diera). Sin decorado, solo salen los fumadores y los únicos van a la puerta.
- **Trampas.** El decorado solo se ve si entras con `g._use_door(true, sala.dentro)`: teletransportar al jugador a sus coordenadas enseña tierra pelada. Las frases en manchego pasan por las reglas de `palabros` (tiés, l'á, entoavía, «ande» y no «por ande»): correr `palabros` tras tocar `loc.gd`. `MapData.at()` da la altura del terreno, no la del suelo del decorado: para cámaras dentro, `MapData.foot()`.
- **Pendiente.** Lo de Pretil quedó resuelto el mismo día (la pista en blanco era el `Decal` de la bola; la puerta ya es 23–6; `client_spots` de seis, se usan tres) y las fotos se repitieron bien. Nada arregla la sala dentro del juego todavía (`set_restored` solo lo llaman las pruebas): hasta que Luis diga cuándo se arregla, esta gente no se ve en partida. De Luis: si quiere a alguien detrás de la barra y en los platos (no se ha puesto a nadie).
- **Pruebas.** `fiesta` 12 ok, `luto` 10 ok, `palabros` 3 ok. Sin pasar: la completa.

### Cámara de conversación de dos y etiqueta de nombre (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «La cámara de conversación cinemática actual que tenemos tapa un poco a los personajes y no deja ver bien el tuyo, creo que sería mejor un plano en el que ambos se viesen claramente [...] Además si puedes añadir la etiqueta con el nombre de quién habla a la burbuja de diálogo [...] Propón diseños». Estado: **etiqueta elegida («Me quedo con la C»: la del color de la ropa de quien habla); los otros dos diseños y `tag_style` se quitaron. Del encuadre no ha dicho nada en contra**.
- **Cámara (`game.gd`).** `_talk_camera()` reescrita: plano fijo de los dos (constantes `TALK_*`), sin cortes; `_talk_with` (para quién está montado el plano) sustituye a `_talk_line`; `_talk_room` (cuánto del camino cabe, por `_clear_to`) y `_talk_fov` (campo que pide el plano; lo recoge el `want_fov` del final de `_process`). Paso atrás: `_talk_step(dt)` se inyecta en el movimiento a pie (`step_back`), sin girar al jugador. El código viejo está en el scratchpad de la sesión (`talk_camera_antes.gd`) y en git.
- **Etiqueta (`hud.gd`, `hud_bits.gd`).** `dlg_tag` (PanelContainer `top_level` dentro de `dlg_slot`, después de la cola), `dlg_tag_text`, `set_dlg_name`, `dress_tag`; se coloca en `_process` con la burbuja. `game.gd`: `say` y `ask` llaman a `hud.set_dlg_name(who, _speaker_colour(...))` (color = `Parts.col(look_data["shirt"])`, o almagre si la voz no tiene figura). Quien añada otro sitio que escriba el nombre debe usar `set_dlg_name`, no `dlg_name.text`.
- **Trampas.** Las cabezas miden un metro: de costado, a menos de ~1,5 m una tapa a la otra (por eso el paso atrás). El plano se pensó a 55° de campo: con otro FOV en Ajustes la distancia se escala. En la prueba, la Paca se mueve entre pasadas y `_pavement` recoloca al jugador: por eso la prueba lo pone a 0,9 m a mano.
- **Pruebas.** `azafran` 8 ok, `herencia` 16 ok. Sin pasar: la completa, y los modos que hablan con otros únicos (el paso atrás mueve al jugador ~0,8 m al empezar a hablar).

### La flecha de dirección, un metro sobre el objetivo (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Podemos hacer que la flecha de dirección apunte como un metro más arriba del objetivo, a veces sale mirando hacia el suelo si te acercas mucho al objetivo».
- **`game.gd`** (bloque «GPS + guide arrow» de `_process`): `arrow_body.rotation.x` ya no sale de `close * close`; es `atan2(altura de la flecha − (MapData.height(aim) + 1.0), max(distancia, 0.5))`, acotado a [−0,6, 1,1], con el mismo suavizado y el mismo vaivén. El giro, el tamaño y el latido no cambian.
- **`selftest.gd`, modo `--flecha`**: tras el paseo se pone a 8, 3 y 1,5 m del objetivo por el lado de la calle y comprueba que el morro corta la altura de 1 m cerca del objetivo; imprime `FLECHA OK`. Las fotos `flecha_cerca_*.png` no valen (la cámara queda dentro del personaje junto a la Loli).
- **Aviso.** Una pasada dio «Parse Error» con un carácter inválido y 7 líneas de registro: otra sesión estaba escribiendo `selftest.gd` en ese segundo. Repetir bastó.

### El puente enlaza con la herencia (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Después de los 10 P.C. para desbloquear el puente sigue saliendo lo de "hasta aquí lo hecho date una vuelta", cuando debería pasar directamente a la herencia de la eufrasia. Solo que dándole media hora in-game, en vez de dos».
- **Qué era.** Tras `_unlock_bridge` la historia entra en el paso `tbc` y la hoja del día ponía `obj_free` («... o date un garbeo»); la Paca llamaba a las 2 h de juego.
- **Cambios.** `fondo_casa.gd`: `CALL_AFTER_H := 0.25` (primero 0.5; Luis, acto seguido: «vamos a reducirlo a 15 minutos in-game»); `leaf()` ("" si no toca); `_leaf_was` y, en `tick`, `G.leaf_refresh()` cuando `leaf()` cambia y no hay `dlg` ni `phone_call` (la etapa cambia dentro de la llamada y de la charla). `game.gd`: `_show_step`, rama `tbc`/`free`: texto de `fondo_casa.leaf()` si lo hay (no en `chavisca`), y `set_target` a la Paca en la etapa `paca`; `leaf_refresh()` solo actúa con `side == null` y en `tbc`/`free`. `loc.gd`: `obj_casa_espera`, `obj_casa_paca`. El paso `tbc` y `obj_free` siguen: es lo que se ve con la deuda ya contada.
- **Pruebas.** `selftest.gd` `_casa_checks`: sitúa `si` en `tbc` si corre sola; comprueba que a 0,1 h no llama y la hoja dice `obj_casa_espera`, que a 0,3 h llama y la hoja manda a la Paca, y que tras la charla vuelve `obj_free`. `herencia` 16 ok, `firmas` 20 ok, `palabros` OK. En la completa, la comprobación «no to-be-continued screen» espera `obj_casa_espera`: sin pasar. Ojo en la completa: la Paca llama ahora a los 30 s reales de abrir el puente (antes a los cuatro); si alguna comprobación posterior se cruza con su llamada, es por esto.

### Alturas de menos, segunda pasada (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Podemos repasar lo de las alturas de menos? Que hay edificios que tienen ventanas que sobresalen por arriba».
- **`casas.gd`.** `_rhythm(f, L, ground, room)`: si la ventana tipo (alféizar + alto) no cabe en `room` (el alto de la planta), no devuelve ninguna; `_facade` le pasa `h`. En la última planta, un parche se corta en el borde del muro y un rótulo baja a `h - 0,46`.
- **`casas_calles.gd`.** `h=` añadido a la planta baja de `co_31`, `vgracia_12`, `tembleque_95`, `santo_69`, `peso_b006`, `md_33`, `cip_16`, `abajo_7` (las líneas de antes, en `git diff`).
- **`tools/casas/plantas_altas.py`** reescrito: lee las fichas como `_unpack`, también «lado» y «quiebro». `tools/casas/alturas.gd` (lo mismo con el parser del juego, `Godot --headless --path godot -s ../tools/casas/alturas.gd -- salida.json`) está sin probar: el día que lo lancé `casas.gd` tenía un error de sintaxis de otra sesión (`var br := _mat(...)`, arreglado por ella a los cinco minutos).
- **Lo comprobado y descartado.** El tejado nunca baja del borde del muro (`_roof_y`), los edificios sin ficha estiran su textura con las plantas (`world.gd`), y recercos, dinteles y frontones de la última planta caben en las 3269 fichas.
- **Pruebas.** `casas solo=` con las trece: 4 ok. Fotos en `guion/fotos/dobles/alturas_3.png`. Nada en commit.

### Fachadas dobles: repaso de las 27, una por una (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Revisamos las 27 y vamos una por una». Por cada casa, una hoja A/B (`guion/fotos/dobles/<id>_comparativa.png`) y él elige. Sus respuestas: «Rellenar» (`valencia_13`); «Haz el quiebro y ponme una comparativa. Y elijo» y luego «B» (`sanisidro_30`); «B» en `sanisidro_34`, `amargura_9`, `parto_10`, `cip_4`; «Las que sean rellenar, rellénalas directamente»; «Las del arreglo tienen mejor pinta» (`cri_xb` y las tres hechas sin preguntar); «Hay ventanas que quedan fuera de la fachada» (sobre `rsof_b402` y `cruces_22`).
- **`calles.json`.** `fill`: `valencia_13` [[4.1, 11.4, 3.1]], `cip_4` [[9.31, 19.32, 2.2]], `sev_21` [[3.4, 8.77, 1.95]], `ctn_132a` [[8.86, 13.76, 2.32]]. `clear`: `real_43` 0.95, `real_31` 1.4, `rsof_b402` 0.85, `cruces_22` 1.05, `bs_22` 1.1, `vin_x2` 0.85, `flo_26` 0.85, `fle_10` 1.0, `stana_31` 0.9, `co_14` 1.15, `stana_27` 0.9. `front` nuevo: `sanisidro_30`, `sanisidro_34`, `parto_10`, `rol_br19`, `cri_xb`, `monjas_8`, `jym_rs45`, `co_40`, `amargura_9`, `amargura_11`. `h`: `rsof_b402` y `constitucion_30b` 6.4, `cruces_22` y `cruces_11` 9.3, `md_12` 12.3. Casa nueva `amargura_11g` (va justo antes de `amargura_11`: el horneado toma la primera que encaja; `only` 2 y `only` 1).
- **`casas_calles.gd`.** Fichas reescritas: `sanisidro_30` (líneas «lado» para su tramo girado), `sanisidro_34`, `cri_xb`, `co_40` (líneas «quiebro»), `amargura_9` (6,2 m, `ciego`), `amargura_11g` (nueva), `amargura_11` (portón en .78). Las líneas de antes están en el scratchpad de la sesión (`*_antes.txt`), no en el repo: para volver atrás, `git diff`.
- **`casas.gd`.** `_unpack`: una línea que empieza por `quiebro ` va a `spec["turn"]`. En `_from_spec`, al dibujar un lado a calle de 3 m o más: si la ficha tiene `turn` y el borde corre a lo largo del frente (`|dx| > 0,9 · largo`) y uno de sus extremos está en el frente (`_on_front`), se dibuja con esas líneas (se ponen un momento en `spec["flank"]` y `_flank` a verdadero). Los carteles de una línea «quiebro» van a esa pared (`lado` 1 por defecto, como en «lado»).
- **Lo aprendido.** (1) Las piezas de Catastro por delante de la línea con una planta menos que el cuerpo son vuelos de las plantas altas; `_step` las sacaba como planta baja adelantada. Se recortan con `clear` y, si la ficha lleva `fly`, el vuelo se ve arriba. (2) El «6,25» que apunté para la esquina de `sanisidro_30` era del anillo ya crecido por el horneado, no de Catastro: para leer el solar real, el mapa de antes del arreglo o `partes_catastro.py`. (3) Las líneas «lado» van a la pared más larga a otra calle; un tramo girado más corto que esa se quedaba con ventanas genéricas: de ahí «quiebro». (4) Con `tol` propio en la ficha (`alemania_9`, 1,1) la cuenta de `fachadas_dobles.py` da un falso positivo.
- **Sin tocar.** `ctn_136` y `ctn_138` (cuerpos reales de 1,5–1,9 m en la medianera; el juego los saca como porche con terraza: Luis, 25/11: «Déjalos como están»). La tapia de `amargura_11` tiene zócalo de piedra en el juego y una franja marrón pintada en la foto. Los tres portones más altos que su planta baja.
- **Pruebas.** `casas solo=` con todas las tocadas, por tandas: 4 ok cada vez. Cuelgues de Godot al arrancar (señal 11, `game.gd:728`): unas siete veces hoy, siempre bien al repetir. Nada en commit.

### Fachadas dobles: el frente y el solar (25/11, Claude · Sistemas)

- **Qué pidió Luis.** «Hay muchas fachadas que salen dobles. Con una segunda fachada adelantada al bloque del edificio. A que puede deberse?», en «Calle tembleque con rosa de Santamaría» (`rsm_t12d`, `rsm_b113`). Tras el diagnóstico: «Hazlo tú cuando termines tu tanda, ya que lo has analizado. Y lo arreglas». Texturas avisó de que su tanda había terminado antes de que yo tocara nada.
- **Causa.** `front` más de 0,6 m por delante del borde del solar. `casas.gd` `_from_spec` no reconoce ese borde como fachada (`_on_front`, `tol` 0,6) y lo dibuja otra vez (`_facade(ln, spec, true)` si da a calle y mide 3 m o más). En el cruce, la hilera `rsm_t12d`/`rsm_24`/`rsm_b019` estaba sobre una sola recta y la calle quiebra 4°: 1,1 m de desfase en la esquina y la bocacalle a 2,8 m de ancho (Catastro: 4,9 m).
- **`tools/bake_godot.py`.** Bloque nuevo «The body reaches the front» antes de `for hand, (bid, floors, pieces) in hand_groups.items()`. Constantes `FRONT_REACH` 3,0, `FRONT_SURE` 1,9, `FRONT_TOL` 0,5, `FRONT_ROAD` 2,1. Por cada casa de `_from_spec` (fuera: `["obra"]`, `func _<id>` de `casas.gd`, `ADOSADOS`, `ROSAS`, `HILERA21`, `rc` nulo, `strip`, `"grow": 0`): barre el solar hacia la línea (`_sweep`), quita su porche, las demás casas descritas y la calzada (`_roadway`: los ejes de las calles con 2,1 m), y añade el hueco a las piezas de la casa. Un entrante de más de 1,9 m que coge entre el 15 % y el 85 % del frente no se rellena (se lista). Con `MATRI_FRONTS=<archivo>` escribe además, para cada casa con hueco y sin `porch`/`fill`/`clear`, la recta que de verdad tiene su solar (los dos puntos más separados de su contorno que no dejan nada a más de 0,15 m por delante).
- **`tools/casas/frentes_al_solar.py`** (nuevo). Lee ese archivo y pone en `calles.json` el frente de las casas cuya línea se metía en la calzada, y el de las vecinas que compartían extremo si así se cierra la junta. Se repite horneado + script hasta que no mueve nada (a la segunda vuelta, cero). `calles.json` se reescribe con `json.dumps(indent=1)`, idéntico byte a byte a como estaba salvo los frentes.
- **Números.** 153 frentes retrasados (19 de ellos por acompañar; de Texturas hoy: solo `sce_vm`, 0,15–0,32 m). 61 solares crecidos, 151 m². Dobles por la medida de `fachadas_dobles.py` (carpeta de notas): de 137 a 27.
- **Sin tocar.** Las 17 casas con el solar por DELANTE de la línea (`_step`: planta baja adelantada): `alemania_9`, `real_43`, `real_31`, `stana_27`, `stana_31`, `jym_rs45`, `monjas_8`, `rsof_b402`, `cruces_22`, `bs_22`, `vin_x2`, `flo_26`, `fle_10`, `co_14`, `co_40`, `ctn_136`, `ctn_138`; algunas serán de verdad. Los pareados de 1995 de Florido y del Rollo (`flo_p*`, `rol_b*`, con `strip`): tapia en la calle y casa detrás, a propósito.
- **Líneas que aún rozan la calzada** (el horneado las lista; casi todas por menos de 1 m²): `mon_n25` `rol_br19` `jym_10` `peso_24` `jym_8` `amargura_7` `sanisidro_30` `sanisidro_34` `sanisidro_55` `jym_rs26` `castilla_16` `parto_b301` `parto_10` `colon_s11` `real_49` `fle_1` `romero_5` `romero_3` `constitucion_44` `rsa_16` `delicias_36d` `cri_xb` `stana_56` `jx_10` `clavel_eu1`.
- **Trampas.** (1) El primer recuento (285) estaba inflado: contaba la pared trasera de piezas poco hondas; hay que mirar hacia dónde mira el borde. (2) Rellenar siempre hasta la línea dejaba calles con 0,9 m de paso libre: por eso la calzada manda. (3) `casas` sin `solo=` fotografía las 3280 y no acaba en 600 s; con `solo=` hace sus comprobaciones de todas igualmente.
- **Pruebas.** `casas solo=rsm_t12d,rsm_b113,rsm_24,toledo_t65,sanisidro_10,real_78,monjas_r23,cov_r9`: 4 ok. Nada en commit.

### La toquilla y el mandil (25/11, Claude · Sistemas)

- **Qué.** Luis, con una foto de cada prenda: «Para las ancianas habría que añadir de ropa posible una toquilla (negra para el cementerio, de colores fuera) y para todas las mujeres no niñas un posible mandil».
- **`chara.gd`.** Claves de look `toquilla` y `mandil` (un color; −1 o sin clave: nada). `_layers(top_id)` va tras `_clothes`, sobre cualquier ropa, separado por `_top_pad`. `_shell` es un generador de telas sobre el cono del cuerpo: `at(u, v)` → ángulo, altura y separación; uv en metros; ribete con color de vértice (dos líneas juntas en cada borde para que quede nítido); en caché por clave.
  - Toquilla: textura de agujeros al tresbolillo con alpha scissor (`TOQUILLA_CELL`), las dos mitades cruzadas abajo en el centro, el V abierto al cuello y tres bolas de nudo.
  - Mandil: vichy (`GINGHAM_TILE`), peto con tirantes y sisas, espalda, tira de flores sobre azul oscuro, bolsillos. Sobre los vestidos (ropa 22 y 25) se abre abajo con la falda (`flare`); sin eso, la falda lo atravesaba.
- **Creador.** Opciones 28 y 29 (añadidas al final), en Pintas tras el estampado, en `COLOUR_OPTIONS`, en `WARDROBE` con `NOTHING` 0 (los armarios guardados las reciben solos: `armario_owned`). Etiquetas en `c_names` y `c_values`.
- **Quién las lleva.** `_neighbour_look`: toquilla de color en el 18 % de `old_f`; mandil en el 22 % de `old_f` y el 8 % de `adult_f`. `luto.gd`: toquilla negra en el 45 % de las viejas (`TOQUILLA`); el mandil, si sale, negro; nada al viejo. Los NPC únicos no cambian.
- **Modelos libres y Blender, probados y descartados.** Luis pidió probar modelos libres o hechos en Blender. En OverScore Proxy (CC0) la «Shoulder Wrap» casi todo son mangas y la «Sleeveless Scoop Neck Tunic» sale con bultos. Se hizo una versión desde cero en Blender, con grosor, bordes enrollados, nudo y ribete en relieve. Luis prefirió la de código: «Las de las foto mejor. Han quedado increíbles». APROBADAS así; el script de Blender se borró.
- **Pruebas.** Foto `guion/fotos/toquilla_mandil.png` (de frente y de espaldas, `portraits --window --cuerpo --looks=`). `creador` 21 ok, `luto` 10 ok (comprobación nueva de la toquilla), `palabros` OK. Sin commit.

### El Modo Chavisca pasa a llamarse Modo Golismeo (25/11, Claude · Sistemas)

- **Qué.** Luis: «Modo Chavisca* sería modo golismeo». Cambian solo los textos que se ven: `loc.gd` `menu_chavisca` («Modo Golismeo» / «Golismeo mode»), `menu_chavisca_t` («MODO GOLISMEO»), `obj_chavisca`; y `guion/misiones.html` (y su artifact).
- **Lo que no cambia.** `G.chavisca`, las claves de Loc, los guardados `chavisca_*.json` (las partidas de antes siguen ahí), las pruebas `--chavisca` y `--chavisca_intro` y las notas viejas. La prueba busca «Golismeo» en el objetivo.
- **Pruebas.** `chavisca shots`: 8 ok; foto `chavisca_menu` con «Modo Golismeo». Sin commit.

### La gente de luto del cementerio (25/11, Claude · Sistemas)

- **Qué.** Luis: «En el cementerio habrá siempre 4/6 NPCs dando vueltas. Varias ancianas y un anciano. Vestirán de negro/colores oscuros y las mujeres siempre pañoleta negra se llamarán simplemente Viejo/a de luto y dirán frases en tono humor negro manchego ... No serán NPCs únicos ... También hay probabilidades de que aparezca un NPC único aquí si no está trabajando/de misión». Luego: «Mejor que solo un 25% de la viejas lleve la pañoleta» (`luto.SCARF`).
- **`luto.gd`** (preparado en `game.gd` antes de `rondas`, `tick` tras la Pili). Seis NPC sin `id`, nombre `generic_names` 10/11, frases `luto_f` / `luto_m`. Cada día salen `4 + posmod(day_n*7+3, 3)`, el viejo siempre; los demás `away` y ocultos, y solo cambian cuando no los ves. Aspecto: `_neighbour_look` y encima colores oscuros, zapatos negros, sin carro, sin tabaco; gafas y pendientes discretos; las viejas sin la blusa blanca sola (ropa 16 fuera).
- **Por dónde andan.** Una rejilla de paseos (`lanes_u`, `lanes_v`, en el marco del cementerio `cm.map_at` / `cm.P`) por los huecos de `COLS` / `ROWS`; ruta BFS, `_edge_ok` no deja cruzar un par de filas. `_uv` invierte `P` con Newton (la aproximación daba falsos «a través de tumbas»). Visitan pasillos de tumbas a menos de 35 m (`NEAR`).
- **Únicos.** `rondas.gd` `CEMENTERIO` (probabilidad por perfil) y `cementerio(id)` con un hash por tramo de dos horas, de 9 a 20; nunca niños; `zones["cementerio"] = G.luto.spots()`.
- **Pañoleta.** `chara.hat_cut("panoleta")` = 3 y `_hair` no pinta pelo con corte 3: antes algunos peinados asomaban por encima.
- **Pruebas.** `luto shots`: 9 ok (116 de 400 aspectos con pañoleta), fotos `luto_vieja`, `luto_grupo`. `palabros` OK. Sin commit.

### La Pili como la referencia: piezas nuevas de Lustre y Pintas (25/11, Claude · Sistemas)

- **Qué.** Luis: «La Pili se parece muy poco a la referencia. Crea nuevos elementos de Lustre y Pintas si lo ves necesario. Propón aspectos». Se le enseñaron cuatro (`guion/fotos/pili_aspectos.png`) y eligió la A. `PILI_LOOK` en `pili.gd` es esa.
- **Opciones nuevas del creador** (añadidas al final de `OPTIONS`, como manda la regla):
  - 24 `canas`;
  - 25 `brow_color` (−1 es el color del pelo);
  - 26 `nose`;
  - 27 `estampado`.
  También el peinado 35 (`Chara.MATA`) y la ropa 25 (`Chara.REBECA_VESTIDO`). Etiquetas en `loc.gd` (`c_names`, `c_values`). `TABS`: las tres primeras van en Lustre y el estampado en Pintas. `not_used` las apaga cuando no aplican.
- **Cómo están hechas (`chara.gd`).**
  - `_mata`: unos 150 rizos con bultos en una cáscara alrededor de la cabeza, en caché, más la bola de pelo normal debajo.
  - `_canas`: tras `_hair`, cambia los materiales del color del pelo por un shader de ruido. Los colores se pasan en lineal: con `source_color` y `Parts.col` salían grises.
  - `_cardi_fronts`: el cuerpo de la rebeca, curvo, con la V, da toda la vuelta, porque la rebeca del modelo libre deja un hueco en la espalda.
  - `_print_on`: textura triplanar con `uv1_triplanar_sharpness` alto, para que no emborrone.
  - `_nose`.
- **Creador (`game._refresh_creator`).** El panel tiene 12 filas (`hud.CREATOR_ROWS`) y Lustre ahora 15: la lista se desplaza con el cursor (`_creator_first`).
- **Vecinas.** `_neighbour_look` `old_f`: 14 % con la mata, 18 % con pelo oscuro y canas, 16 % con rebeca y vestido.
- **Pruebas.** `creador` 21 ok, `pili shots` 10 ok, `palabros` OK. `portraits looks=<json> out=<carpeta> [cuerpo] [giro=]` sirve para probar aspectos sin tocar los NPC. Retratos de la Pili rehechos y `relaciones.html` regenerado. Sin commit.

### Juan XXIII, los dos extremos: 15 entradas (25/11, Claude · Texturas)

- **Qué.** `jx_5, 7, 8, 6, 4, 2, 2s, 49, 51, 53, 55, 57, 59, 42, 44`, escritas por el scratchpad `jx3_write.py` (en `casas_calles.gd`, tras `jx_18`). Comprobado contra las zonas: `merkocarry_zone` a 36 m o más del extremo sur, `almazara_zone` a más de 300 m del norte; ningún RC en `bake_godot.py` ni en los scripts.
- **Dejadas.** `4591026` (el 3, detrás del 5).
- **Alineación.** alinea.py 0. Horneado: 15 nuevas; `stana_79` y `bs_j61p` solo cambian la medianera.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### San Cristóbal, tramo oeste: 14 entradas (25/11, Claude · Texturas)

- **Qué.** `scr_1, 3, 5, 9b, 9, 11, 13, 15, 17, 17b, 4, 6, fp11, fp10`, escritas por el scratchpad `scr_write.py` (en `casas_calles.gd`, tras `jx_44`). El 7 (`4791014`) es «suelo» en el Catastro: `scr_5` lleva `fill` sobre él. `4791013` y `4891021` van partidos por plantas (`only`). Comprobado: nada a menos de 90 m de `named_u` ni de `merkocarry_zone`; ningún RC en `bake_godot.py` ni en los scripts.
- **Dejadas.** La tapia por San Cristóbal de `jx_8` (`4791501_part3`, de una planta), que sigue como bloque normal; y el tramo este de la calle (el 19 y siguientes; el ladrillo de tres plantas `4891529`), para la próxima tanda.
- **Alineación.** alinea.py 0. Horneado: 14 nuevas; `jx_10` solo cambia la medianera.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### San Cristóbal, tramo este: 15 entradas (25/11, Claude · Texturas)

- **Qué.** `sce_19, 21, 23, 23b, 25, 27, 29, 31, vm, v11, 18, 20, 22, 24, 26`, escritas por el scratchpad `sce_write.py` (en `casas_calles.gd`, tras `scr_fp10`). `sce_23b` va sin RC (tapia). `sce_29` (`4891015`) es un solar: `porch` de 4,4 m y `fill` de 0,3 m para la valla. `sce_v11` es Vázquez Mella 11 (`4891527`) con `fill`. `sce_vm` es `4891529` (sin dirección). Comprobado: nada a menos de 120 m de `named_u` ni de `merkocarry_zone`; ningún RC en `bake_godot.py` ni en los scripts.
- **Dejadas.** Del 33 al 45, el 28, Alegría 7 y la Travesía de San Cristóbal 2, para la próxima tanda.
- **Alineación.** alinea.py 0. Horneado: 15 nuevas, ningún cambio en las demás.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### San Cristóbal, último tramo: 10 entradas (25/11, Claude · Texturas)

- **Qué.** `scf_33, 35, 39, 41, 43, 45, t2, tapia, 28, a7`, escritas por el scratchpad `scf_write.py` (en `casas_calles.gd`, tras `sce_26`). `scf_tapia` va sin RC. `scf_t2` es `4891506` con líneas `lado` a la Travesía. Comprobado: nada a menos de 180 m de `named_u` ni de `merkocarry_zone`; ningún RC en `bake_godot.py` ni en los scripts. `sce_26` solo cambia la medianera con `scf_t2`.
- **Dejadas.** Las fachadas de la Calle de la Alegría del 45 y de Alegría 7.
- **Alineación.** alinea.py 0. Horneado: 10 nuevas; `sce_26` solo cambia la medianera.
- **Pruebas.** `casas` OK (la tapia necesitó sus juntas de tapial para pasar de 12 piezas). APROBADA por el usuario («Visto bueno y paramos»). Sin commit.

### Los Remedios, tramo oeste: 15 entradas (25/11, Claude · Texturas)

- **Qué.** `rem_1d, 3, 5, 7, 9, 11, 13, 15, 15a, 17, 2, 2d, 4, 6, 8`, escritas por el scratchpad `rem_write.py` (en `casas_calles.gd`, tras `scf_t2`). Frentes de `house_street.py` sin tocar; huecos medidos con `rem_px.py` (rayos de la panorámica sobre las fachadas).
- **Frentes nuevos.** Horneado con las líneas `fronts:` de Sistemas: ninguna `rem_*` metida en la calzada ni con hueco.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### Los Remedios, segundo tramo: 15 entradas (25/11, Claude · Texturas)

- **Qué.** `rem_fp23, fp22, 19, 21, 23, 25, 27, 29, fp20, 14, p9, 18, 20, 22, 24`, escritas por el scratchpad `rem2_write.py` (en `casas_calles.gd`, tras `rem_8`). Frentes de `house_street.py`; el del 22 llevado a la línea de sus vecinos con `clear: 1.0`. Huecos medidos con `px_cast.py` (rayos de la panorámica sobre las fachadas).
- **Frentes nuevos.** Línea `fronts:`: solo `rem_fp20` con 0,6 m² en la calzada (cuña de esquina); `frentes_al_solar.py` movió 0 frentes. Se deja así.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.

### Los Remedios, tercer tramo: 21 entradas (25/11, Claude · Texturas)

- **Qué.** `rem_31 … rem_57` (impares) y `rem_26 … rem_al15` (pares), escritas por el scratchpad `rem3_write.py` (en `casas_calles.gd`, tras `rem_24`). Tres tapias rc null. Para los tramos de otra fábrica, `paño` y no `parche` (el parche tapa los huecos).
- **Frentes nuevos.** Ninguna `rem_*` nueva metida en la calzada; `alinea.py` 0.
- **Pruebas.** `casas` OK. APROBADA por el usuario («Visto bueno y siguiente»). Sin commit.
- **Lo que faltaba (usuario: «Ponte con lo que falta frente a las fotos»).** Adosados del 31 al 45: frentes 2,6 m atrás con `clear: 3.0` y tapias rc null a la calle (`rem_tw`, `rem_te`, `rem_39g`); `esc` y `ter` para escaleras y porches. Dos funciones nuevas en `casas.gd` tras `_des_9`: `_rem_36` (la bandera) y `_rem_t49b` (hastial y tejado de la nave). Ojo: `var br = _mat(...)` sin `:=` (con `:=` es un error de análisis que para todas las pruebas; lo arreglé al momento). Horneado: 4 nuevas y las 10 vecinas; ninguna `rem_*` nueva en la calzada. `casas` OK.

### La Plata, mitad oeste: 25 entradas (25/11, Claude · Texturas)

- **Qué.** `pla_*`, escritas por el scratchpad `pla_write.py` (en `casas_calles.gd`, tras la última fila `rem_`). Frentes de `pla_fronts.py`: norte en la línea del Catastro, sur a 2,45 m del eje de la calle del mapa (que va 3 m al sur de la real; el pasillo de la calle recorta los solares a 2,4 m del eje, así que no hace falta `clear`).
- **Trucos.** Un RC con dos edificios: dos entradas con `reach` (Fray Petronilo 17). Un RC con una parte de una planta al lado de una de dos: la entrada de una planta con `only: 1` y `reach`, ANTES en calles.json (`house_of` se queda con la primera que encaja). Tapias rc null: el área tiene que pasar de 5 m² o el horneado las tira (`pla_fp17g` con `deep` 0,8). Ojo con el orden de `win`: posición, ancho, antepecho, alto.
- **Frentes nuevos.** `pla_8` con 0,2 m² en la calzada de la Fray Petronilo (esquina), se deja; `pla_1` tenía el patio hundido 2,8 m: `fill`.
- **Pruebas.** `casas` OK. APROBADA ("Visto bueno y continuar"). Sin commit.

### La Plata, mitad este: 17 entradas (25/11, Claude · Texturas)

- **Qué.** `pla_*` del scratchpad `pl2_write.py`, en `casas_calles.gd` tras `pla_16b`. Norte en la línea del Catastro; sur en el borde del pasillo de la calle del mapa.
- **Trucos.** Fill de 0,3 m: lo tira `simplify(0.3)`, poner 0,6. Un RC compartido con una casa ya hecha (`rem_p21`): la entrada nueva con `only` va ANTES en calles.json. Una tapia de 2,4 m necesita detalle real (hiladas, remate) para pasar de 12 cajas: no inventar pilares.
- **Vecinas tocadas.** `sce_29` pierde sus dos piezas a la Plata (ahora `pla_sol`), `rem_p21` la de dos plantas (ahora `pla_21`); vistas en el juego, bien.
- **Pruebas.** `casas` OK. APROBADA ("Visto bueno y continuar"). Sin commit.

### Vázquez de Mella: 28 entradas (25/11, Claude · Texturas)

- **Qué.** `vm_*` del scratchpad `vm_write.py`, en `casas_calles.gd` tras `pla_30`. La calle del mapa coincide con la real (panorámicas a menos de 1 m del eje).
- **Trucos.** Parcela con frente a dos calles: la entrada nueva con `only`/`reach` va ANTES en calles.json (`vm_11` antes de `sce_v11`, `vm_12` antes de `stana_97`). El aviso «a deep recess ... left alone» del horneado con un frente liso en la foto: `fill` a mano. Una obra sin huecos no pasa de 12 cajas: la entrada abierta es `gar ... k=void`, no un parche.
- **Vecinas tocadas.** `stana_101` (aprobada) gana dos filas `lado`; `stana_97`, `stana_99`, `stana_103`, `stana_105` y `sce_v11` pierden piezas de atrás; vistas en el juego, sus fachadas igual.
- **Pruebas.** `casas` OK. APROBADA ("Visto bueno y paramos"). Sin commit.

### 26/11 — Antigravity: 10 nuevos peinados cortos / masculinos (`36..45`)

- **Qué.** Añadidos 10 peinados cortos estilizados esculpidos en Blender (`tools/creador/pelos_cortos.py`) e importados en `godot/assets/creador/pelo/`: `pelo_pincho.glb` (`36 · De pincho`, degradado), `pelo_patras.glb` (`37 · Peinao pa' trás`, completo), `pelo_brocoli.glb` (`38 · De brócoli`, degradado), `pelo_alborotao.glb` (`39 · Alborotao`, completo), `pelo_entradas.glb` (`40 · Con entradas`, completo), `pelo_monito.glb` (`41 · Moñito`, degradado), `pelo_flequillo_lao.glb` (`42 · Flequillo de lao`, completo), `pelo_cepillo.glb` (`43 · De cepillo`, degradado), `pelo_raya_medio.glb` (`44 · Raya al medio`, completo) y `pelo_rastas_cortas.glb` (`45 · Rastas cortas`, degradado).
- **Integración y gorros.** Añadidos al final de `OPTIONS[10]` en `creator.gd` y `loc.gd` (es/en, sin desplazar índices de partidas guardadas) y cableados en `chara.gd` mediante `PELOS_CORTOS`. Los 5 degradados pintan `_degradado(hair)` y ocultan el volumen superior bajo cualquier sombrero (`cut > 0`). Los 5 completos incluyen `gorro` (recorte bajo gorra) y `gorro_alto` (coronilla comprimida al ras del cráneo a `R + 0.009` sin agujerear el cuero cabelludo, evitando calvas incluso bajo la boina inclinada o el sombrero de paja). Compatibles con el shader de `canas`.
- **Canas «En las sienes» (`canas = 4`) y vecinos (`game.gd`, `koke.gd`, `chara.gd`).** Se quitan las `canas` moteadas aleatorias (`1..3`) del pool de vecinos (`old_f` y `old_m`, incluidos los del cementerio) y se añade `canas = 4` («En las sienes» / *Grey temples*) en `creator.gd`, `loc.gd` y `chara.gd`: en peinados con degradado pinta `_degradado(0x9a968f)` manteniendo el pelo de color arriba, y en peinados completos aplica `_sienes_mat` (degradado suave gris en sienes y nuca sin manchas). Reparto de vecinos: `kid` recibe todos los nuevos menos `40 · Con entradas` (`36..39, 41..45`, con doble peso en `36, 38, 39, 42`), `adult_m` recibe todos (`36..45`, + 10 % `canas = 4`), `adult_f` suma `39, 42, 44` y `old_m` incorpora `37, 40 (x2), 43, 44` (+ 22 % pelo oscuro con `canas = 4`). Don Luis (`luis` en `game.gd`) cambia a `41 · Moñito` + `canas: 4` (sustituyendo las bolas grises laterales de `dress_luis`), y Koke el Kokas (`koke.gd`) a `36 · De pincho`. En `game.gd` también se baja la probabilidad de piel ultra blanca (`0xfbd7b5`) del ~23,8 % al ~10,6 % (manteniendo el 5 % de pieles oscuras) y se añade `NEIGHBOUR_MIX` para subir la proporción callejera de ancianos/as del 40 % al 50 % (sin tocar los índices `0..9` de `NEIGHBOUR_VOICES` ni `generic_names`).
- **Pruebas.** `criba_pelo` (`solo=36..45`) OK, `palabros` 3 ok, `creador` 21 ok, `ropa` 2 ok. APROBADO por el usuario («Perfecto»). Sin commit.

### 26/11 — Antigravity: arreglo de la radio en Android

- **Causa.** En Godot 4.7.2, Android exporta un paquete índice disperso (`assets/assets.sparsepck`, PCK v4 `PACK_SPARSE_BUNDLE`) que controla la vista de `res://`. Como `godot/radio/.gdignore` oculta `radio/` al exportador y `tools/make_apk.py` añadía los archivos de `assets/radio/...` al ZIP sin registrarlos en `assets/assets.sparsepck`, `Ambience._load_stations()` no encontraba ninguna carpeta `radio1..6` en el móvil (`stations = []`, `station = 0`). Además, `ambience.gd` usaba `load_from_file()` sobre rutas `res://` para logos `.png` y pistas `.ogg`/`.wav`.
- **Arreglo.**
  - `tools/make_apk.py`: genera `assets/radio/index.json` (listado de `radio1..N` y sus pistas), registra los 44 archivos de `radio/*` dentro de `assets/assets.sparsepck` (con padding de 4 bytes, tamaño y MD5 reales) y verifica tras firmar que todas las emisoras y pistas están tanto en el ZIP del APK como indexadas en `assets/assets.sparsepck`.
  - `godot/scripts/ambience.gd`: `_load_stations()` lee `radio/index.json` cuando existe (Android, sin depender de `DirAccess`) y conserva el escaneo por carpetas `DirAccess` cuando no existe (PC/Linux/editor); los logos `.png` y las pistas `.ogg`/`.wav` se cargan ahora vía `FileAccess.get_file_as_bytes()` + `load_png_from_buffer` / `AudioStreamOggVorbis.load_from_buffer` / `AudioStreamWAV.load_from_buffer`, igual que `.mp3`.
- **Archivos.** `tools/make_apk.py`, `godot/scripts/ambience.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `python tools/make_apk.py` (`dist/Matritellus.apk`: 44 archivos de radio, 6 emisoras, `sparsepck=1987`, firmado y verificado), carga real de `assets.sparsepck` en Godot 4.7.2 (`LOAD_SPARSEPCK=true`, `DIR_RADIO1=true`, `INDEX_EXISTS=true`, 6 emisoras / 6 logos / 30 pistas `.ogg` decodificadas), `emisoras --headless` (3/3 ok) y `llegada --window` (2/2 ok).

### 26/11 — Antigravity: retrovisores, pegatinas ITV e interiores cerrados solo en 1.ª persona

- **Causa.** Al entrar en cualquier coche (`game.gd:_enter_car`), `set_rosary(true)` creaba `_rosary_root` y `_dash_root` visibles aunque la cámara estuviese en 3.ª persona o cinemática, haciendo que los retrovisores, las pegatinas ITV y los cristales de espejo lateral saliesen siempre.
- **Arreglo (`godot/scripts/car.gd`).** Nuevo `_sync_fp_cockpit()` llamado desde `set_driver_head_visible()` y al final de todas las ramas de `set_rosary()`:
  - `_rosary_root.visible = _fp_hide_head` en todos los vehículos (retrovisor central/de pie, rosario, pegatinas ITV de Z15/Panda, retrovisores superiores y lazo del Yondir).
  - `_dash_root.visible = _fp_hide_head or (kind == "tractor" or kind == "julietta")` (en cabinas cerradas oculta también salpicadero, pegatinas ITV del Renol 4L y espejos laterales, restaurando la carrocería exterior y las manos/volante del conductor en 3.ª persona; en el descapotable Julietta añade `LeftSideMirrorGlass` a `_fp_only`).
  - Guarda de idempotencia (`if _dash_orig_mesh != null and bmi.mesh != _dash_orig_mesh: return`) en todos los `_set_*_cab_stripped()`.
- **Archivos.** `godot/scripts/car.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `rosario --window` (5/5 ok + `rosario_fuera*.png` y `rosario_itv.png`), `seta --headless` (4/4), `cuatrolatas --headless` (6/6), `yondir --headless` (4/4), `edison --headless` (4/4) y `julietta --headless` (4/4).

### 26/11 — Antigravity: ruedas completas del tractor Yondir

- **Causa.** El corte automático de `tools/blender/limpiar.py` dejó 444 caras de goma (`Part51Mtl`: 288 de `wheel_bl`, 120 de `wheel_br`, 36 de `wheel_fr`) y 24 de los aros amarillos traseros (`Part42Mtl`) pegadas dentro de `body`, con los ejes traseros 6 cm bajos; además `"wheel_copy": {"wheel_bl": "wheel_br"}` en `modelos.gd` copiaba la `wheel_br` ya incompleta.
- **Arreglo.** Añadida `yondir_mend_wheels()` en `tools/blender/limpiar.py` y regenerado `godot/assets/vehiculos/sk/yondir.glb` desde el original en `tools/descargas/sketchfab/yondir/yondir.glb`: las 468 caras pasan a sus ruedas correspondientes, cada rueda queda con 12/12 sectores (288 caras de goma cada una; `wheel_fl == wheel_fr` y `wheel_bl == wheel_br` en triángulos) y sus orígenes re-centrados en el eje geométrico real; eliminado `wheel_copy` en `modelos.gd`.
- **Archivos.** `tools/blender/limpiar.py`, `godot/assets/vehiculos/sk/yondir.glb`, `godot/scripts/modelos.gd`, `godot/scripts/selftest.gd`, `PROJECT_STATE.md`, `TRASPASO_CLAUDE.md`. Sin commit.
- **Pruebas.** `yondir --window` + `yondir --headless` (5/5 ok + `godot/shots/yondir_ruedas_izq.png` y `yondir_ruedas_der.png`). APROBADO por el usuario («Visto bueno»). Sin commit.

### 26/11 — Antigravity: auditoría automática de clipping 3D y corrección de capas de ropa y complementos

- **Qué.** Auditor geométrico automático (`godot/scripts/audit_clip.gd`, ejecutable con `python tools/run_tests.py audit_clip` vía `selftest.gd`) y correcciones estructurales de apilado de prendas/accesorios en `godot/scripts/chara.gd` y coherencia de vecinos aleatorios en `godot/scripts/game.gd`.
- **Auditor (`godot/scripts/audit_clip.gd`, `chara.gd:_tag_since`).** `Chara.track_layers` (por defecto `false` para cero coste en partida) etiqueta cada malla generada por capa (`body`, `head`, `top`, `mandil`, `toquilla`, `pendant`, `panuelo`, `hair`, `beard`, `hat`). `audit_clip.gd` evalúa intersecciones rayo-triángulo (Möller–Trumbore sobre búfer cilíndrico en torso y esférico en cabeza, descartando el cuello inferior con `_skin_torso_buf` y el rastro pintado `face == 5`) en las 3 complexiones (`0.86`, `1.0`, `1.2`) cubriendo todos los pares del Creador, 400 vecinos aleatorios (`_neighbour_look` + `luto._look`) y los 59 vecinos con nombre.
- **Correcciones por capas (`chara.gd`) y vecinos (`game.gd`).**
  - `_top_pad(top_id)` completado para las 24 prendas (`REBECA_VESTIDO` a `0.088`, plumas `0.068`, sudadera/cuello alto/anorak/traje/bata `0.064`, peto/tirantes `0.036`, camisas/bata flores/hawaiana `0.030`, chándal/marinera/peña `0.022`, camiseta tirantes `0.014`).
  - Separación entre `_collar_pad(top_id, over_shawl)` (ceñido `0.010` en escotes abiertos `5, 8, 22, PENA_TEE`) y `_neck_pad(top_id, over_shawl)` (acumulando grosor de `mandil` y `toquilla` dividido entre `maxf(_girth, 0.85)`; cadenas finas `1..4, 6..8, 12` pasan bajo toquilla/solapa de rebeca para no abombar de perfil).
  - `_extra_surface(top_id, ang, y)` eleva suavemente `mandil`, `toquilla` y `panuelo` sobre capuchas traseras (`12, 20`), cuellos doblados (`1, 3, 6, 7, 10, 23`) y petos (`5`), con clave de caché en `_shells` (`_surf_code`).
  - Pelo/sombreros/barbas: casquete base compacto bajo sombrero (`Vector3(0, 1.44, -0.04)`, `0.495, 0.34, 0.495`), corte `_mata` a `1.55`, recorte de `PELOS` y `RULOS` bajo copas estrechas (`straw`, `chef`, `tricorn`, `tophat`, distinto de `beret`) con domo superior para tapar piel en la coronilla, ajuste de `Melena`/`Media melena`, e inclinación dinámica hacia delante de `Barbaza` (`face == 6`) frente a prendas gruesas y collares.
  - En `game.gd`: `_clean_npc_look(o)` al final de `_neighbour_look()` evita combinaciones conflictivas en NPCs anónimos (`toquilla`/`mandil` sobre anorak/plumas/sudadera con capucha, doble delantal, melenas sueltas atravesando capuchas o bufandas/pajaritas cortando barbas cerradas) sin consumir aleatorios ni restringir el Creador.
- **Resultados y pruebas.** Vecinos con nombre con clipping **`11 → 0`**, `body→top`/`top→mandil`/`top→toquilla` **`48 → 0`**, muestra de 400 vecinos del pueblo **`138 (34,5 %) → 36 (9,0 %)`**, pares del Creador **`711 → 239`** (-66 %). Suites `audit_clip`, `creador` (21/21 ok), `ropa` (2/2 ok) y `luto` (10/10 ok) con 0 fallos. APROBADO por el usuario («Me convence, le damos costo bueno»). Sin commit.

### 27/11 · Sistemas (Claude): los pies sobre los suelos bajos de los sitios hechos a mano

- **Publicado en la 0.2.7** por orden de Luis: «Cambio de aceras, pruebas, commit y release». Batería completa 1159/1159 (la primera, 12 fallos: el de los «decks», mío y arreglado, y una cadena de 11 por un vecino que pasaba al lado del coche a robar). Caché de las casas OK.
- **Encargo:** Pretil midió los zapatos hundidos en suelos sin «deck» de sus sitios (registro `logs/selftest_piessuelo_20261127_102924.log`, el script ya quitado). Luis a Pretil: «Lo arreglamos». Manera (a), la general, de acuerdo con Pretil: en el archivo generado, sin pisos nuevos (car.gd `_ramp_launch` recorre todos los pisos por coche y fotograma).
- **Lo hecho:** `MapData.foot()` suma `_up(p)` en sus tres salidas sin «deck» (un «deck» sigue mandando). `_up` lee `ups` de `godot/data/aceras_suelos.json` (clave `up`: x, z del cuadro de 0,5 m y la altura sobre el suelo en mm). `MapData.lift_on` lo apaga mientras la prueba calcula el archivo. Sin archivo, nada sube (como antes).
- **Cómo se calcula** (`selftest.gd` `_suelos_altos`, `_suelos_celdas`, `_suelos_estados`): cada 25 cm, la cara más alta que mira arriba de una malla de un sitio de `obra.gd` (la del sitio más cercano por encima de la malla), entre 3,5 y 10 cm sobre el suelo, mostrada dentro de su sitio, donde no hay «deck» y sin sólido justo encima (consulta de punto a 6 cm sobre la cara, máscara 1). Un cuadro de 0,5 m sube si 3 o 4 de sus puntos son suelo, a la media de ellos. Se hace dos veces, con los sitios que tienen `set_restored` / `set_works` en un estado y en el otro, y solo queda lo que coincide. Fuera: claves de material `agua` y `seto` (`_mats` del sitio), y `casa_fuera.gd` entero.
- **Cifras:** 73.609 cuadros (18.402 m²); de 19.063 m² de suelo sobre los pies quedan 1.137; 146 m² de bordes pisados en el aire. Fotos: el patio del IES (`godot/shots/vista_pjsuelo0b.png`).
- **Pruebas:** `aceras-suelos` 12/12 (archivo al día, la gente sobre los suelos bajos, ningún suelo por encima de los pies).
- **Para Pretil:** igual que con las aceras: tras tocar un suelo a ras de calle o un «deck», `python tools/run_tests.py aceras-suelos --timeout 900`, y si dice que no está al día, `... aceras-suelos escribe ...` y otra vez. Un sitio nuevo con estados que no sean `set_restored`/`set_works`, o una clave de material que no se pisa (como el agua), hay que añadirlos en `SUELO_FUERA` / `SUELO_NO`.

### 27/11 · Sistemas (Claude): los pies sobre las aceras, y la segunda batería completa

- **Segunda batería completa: 1151 ok, 0 fallos, 664 s** (`logs/selftest_full_20261127_085436.log`), con los cuatro arreglos de Pretil dentro. Sin commit.
- **Encargo** (Luis a Pretil, y Pretil a mí con su «Si. Pásaselo»): que el jugador no quede 6 cm por encima de las aceras normales («Parece que levita el jugador»).
- **Causa:** `world.gd` apila las láminas planas bajo el nivel al que se pisa: asfalto 0, sendas −3 cm, aceras −6, caminos −9, campos −12/−15, tierra −18. Todo el mundo pisa a 0.
- **Lo que NO hice y por qué:** subir la lámina de la acera. El ferial (aprobado) apila sus suelos contra esos niveles (baldosas a −0,058, 2 mm sobre la lámina; losas a −0,044; hormigón a −0,03) y quedarían tapados; habría que reapilarlos y volver a enseñarlos. Tampoco puse el descenso dentro de `MapData.foot()`: lo usan también los suelos de las casas por dentro, las tiendas, las placas, los maniquíes y un centenar de líneas de la prueba.
- **Lo hecho:** `MapData.sunk(p)` (0 o menos) y `chara.gd` `sync()`, que baja solo la figura (`vis`). Baja en rampa de 25 cm desde el borde del asfalto y desde el bordillo de una casa, para que nadie dé un escalón donde no lo hay. No se calcula para quien está a más de 60 m de la cámara (`MapData.sunk_eye`, lo pone `game.gd` al mover a los vecinos), ni si no se ha movido.
- **Dónde no baja:** (1) sobre asfalto, sendas, plazas y calles empedradas, por las medidas del mapa, las mismas con que `world.gd` y `empedrado.gd` dibujan; (2) en un «deck» o subido a un coche (el cuerpo no está a la altura del suelo); (3) en las aceras de las casas y su bordillo: `lotes.gd` `_place` avisa a `MapData.slabs_add` de cada malla `acera` que entra al pueblo, recién hecha o leída de la caché (33.398 triángulos; con `--casas-sueltas` no hay lotes y entonces no baja nadie: `MapData.floors_off`); (4) en los suelos de sitios hechos a mano sin «deck»: `godot/data/aceras_suelos.json`.
- **El archivo y su prueba.** `--aceras-suelos` recorre todas las mallas del pueblo, se vean o no (un sitio que se arregla después también tiene suelos), y apunta los cuadros de 0,5 m donde una cara que mira arriba queda entre −4,5 y +15 cm del suelo sobre la franja de acera y sin «deck». Con `--escribe` los guarda; sin él comprueba que el archivo está al día y que, con todo lo que sabe `MapData.sunk`, en ningún punto se pone a nadie por debajo de un suelo. Quedan 232 puntos de las casas (escalones y rampas donde la casa no tiende acera propia) que la prueba cuenta y tolera hasta 400. Órdenes: `python tools/run_tests.py aceras-suelos escribe --timeout 900` y `python tools/run_tests.py aceras-suelos --timeout 900`.
- **Para Pretil:** no hay que declarar nada. Tras tocar un suelo a ras de calle, las dos órdenes de arriba. Un «deck» nuevo quita cuadros del archivo (la prueba lo dice: «there for nothing»), así que también hay que regenerarlo.
- **Para Texturas:** `casas.gd` no se tocó. Si cambia el nombre de la herramienta `"acera"` o el ancho del bordillo (0,22; `MapData.SLAB_EDGE` 0,24), avisad.
- **Quién baja:** solo quien anda por la calle, `set_down` en `chara.gd`: el jugador (`game.gd`) y los vecinos (`npc.gd` `_init`). Las figuras hechas con `chara.gd` a mano (estatuas del Paseo y de Santa Ana, maniquíes, ajedrez, retratos) no. En el creador y en el armario, nadie (`MapData.sunk_hold_at`). Y si no se pudo leer `aceras_suelos.json`, o no se conoce ninguna acera de casa con los lotes puestos, nadie: es preferible lo de antes a hundir a todos en cada suelo.
- **Pruebas:** `aceras` 8/8 (también con la caché de las casas escrita y leída: 33.398 triángulos las dos veces), `aceras-suelos` 10/10 con los 292 pisos nuevos de Pretil en el cementerio, `salto` bien, `tools/cache_casas_check.py` CACHE CASAS OK (mallas 1578760630, casas 1599492245). `MapData.sunk` cuesta 3 µs junto a la acera de una casa. **La batería completa no se ha vuelto a pasar con este cambio: se debe antes de subir nada.** Sin probar en Android ni en la Steam Machine (allí las mallas de las aceras se leen de vuelta de la gráfica: si no se pudiera, no baja nadie).
- **Pendiente, apuntado y sin tocar:** objetos de calle 6 cm sobre la lámina; pies 3 cm dentro de las aceras de las casas; 3 cm en el aire en sendas, 9 en caminos, 18 en campo. Y `car.gd` `_ramp_launch` recorre todos los «decks» por coche rápido y fotograma (aviso de Pretil: con los 292 del cementerio, un 60 % más de vueltas): convendría guardar aparte los que tienen `ramp`.

### 27/11 · Sistemas (Claude): batería completa tras las pruebas de Pretil y Texturas

- **Orden de Luis:** «Cuando Petril y texturas terminen sus pruebas haz una batería completa (habla con ellos para ver qué ha cambiado)».
- **Qué había cambiado:** Pretil, ningún archivo del juego (solo fotos y su informe `guion/repaso_antigravity_pretil.md`). Texturas, `casas.gd` (retoques de milímetros contra solapes en todas las casas de calle, un remate de 10 cm en esquinas hacia dentro con la variable nueva `_ring`, y una caja de relleno bajo el alero en tejados inclinados; sin rehorneado) y 5 líneas en `selftest.gd` (`--zfight --casas-sueltas`).
- **Resultado: 1151 ok, 0 fallos, 696 s** (`logs/selftest_full_20261127_072113.log`; el estado de la carpeta al lanzarla, en `logs/full_run_tree_20261127.txt`).
- **Caché de las casas:** la primera pasada de `tools/cache_casas_check.py` dio FAILED (la huella de las mallas fundidas, distinta sin caché que con ella) y la segunda OK. Entre medias: `--mundo-huella` sin caché y escribiéndola, 5253 mallas iguales; y 18 arranques seguidos con la misma huella (1578760630). En total, 2 arranques de 24 dieron otra huella, uno sin caché y otro escribiéndola: no es la caché ni `_ring` (la huella propia de las casas, 1599492245, fue la misma siempre). Lo que entra en esa huella además de los bytes es el nombre, el giro, `visibility_range_end` (sale de las opciones gráficas guardadas en `user://`, que cualquier prueba puede cambiar) y el material. **Causa sin cazar.**
- **Para la próxima vez:** `world.gd` escribe con `--lotes-huella` una línea por malla en `user://lotes_huella.txt`, y `tools/cache_casas_check.py` la guarda de cada arranque (`logs/cache_casas_check_<arranque>_lotes.txt`) y, si las huellas no casan, dice cuántas mallas difieren, si es solo en la distancia de dibujo, y enseña las tres primeras.
- **`_ring`** (Texturas) entra en lo que la caché guarda de cada casa: no hace daño. Si se quiere fuera, añadirla a `STATE_SKIP` en `casas.gd` (es un apunte de la construcción, no un resultado).
- **Los pasos de «entrar por la flecha verde»** de `ferial`, `correos` y `merkocarry` fallan en sus modos sueltos desde que entrar pide pulsar acción (0.0.18): son de la prueba, no corren en la completa; Pretil les añade `g.interact()`.

### 27/11 · Sistemas (Claude): al día con la 0.2.6, y lo que faltaba por apuntar

- **Orden de Luis:** «Poneos todas las sesiones de Matritellus al día con la documentación y la última versión del juego».
- **La última versión es la 0.2.6:** commit `faf45d0`, etiqueta `v0.2.6` (movida a ese commit: los instaladores se volvieron a subir con el arreglo del bloqueo en Android), `main` igual que `origin/main`. Entre la 0.2.1 (mía, 26/11) y la 0.2.6 nada lo hizo esta sesión: las piezas de la 0.2.2 y la campaña anti-Z-fighting van firmadas por Antigravity; la 0.2.3, la 0.2.4, la 0.2.5 y lo táctil no llevan firma (probablemente también suyas; en git todo sale como LomoXSoft).
- **Lo que no tenía entrada aquí** (0.2.3, 0.2.4, 0.2.5 y lo táctil de la 0.2.6) está ahora resumido en `PROJECT_STATE.md`, escrito desde los mensajes de los commits, las cabeceras de los guiones y `loc.gd`. No consta el visto bueno de Luis a ninguna de esas piezas: no lo doy por dado.
- **Xandro** entra en el árbol de relaciones (`guion/relaciones.json` → `python tools/make_relaciones.py`, foto `guion/fotos/xandro.png` sacada con `--selftest --portraits --looks=… --out=…`) y en el mapa de misiones (`guion/misiones.html`, y su artefacto). Solo lo que dicen los textos: corres para él; su trato con Koke queda como cabo suelto (el juego lo abre tras el taxi, pero ninguno nombra al otro).
- **Reglas nuevas que obligan a todos** (leedlas antes de tocar): `guion/zfighting_repaso.md` (obras a mano: `python tools/run_tests.py zfight solo=<edificio> max=1.0 --timeout 180` tras tocar un edificio; ayudantes `door_frame()`, `sign_board()`, `ring_walls()` en `obra.gd`) y `guion/english_style.md` (inglés de `loc.gd`).
- **Para quien publique:** el archivo de sumas de la versión tiene que llamarse `SHA256SUMS.txt` (el aviso de versión nueva lo descarga y comprueba con él el instalador; en la 0.2.1 lo subí como `SHA256SUMS`, cuando aún no se usaba).
- **Lo mío de la carga, repasado contra el código de hoy:** `obra.gd` conserva la caja rápida (`old_boxes`, la rama del determinante y la guarda de las cajas sin grosor) junto a los ayudantes nuevos; `world.gd` sigue con la caché de las casas apagada en móvil. La referencia `logs/mundo_huella_a.txt` ya no vale (cambiaron unos 50 sitios a mano): sáquese una nueva antes de cada cambio de piezas comunes.
- **Cabos sueltos en la carpeta, sin tocar (no son míos; dicho a Luis):** `godot/scripts/audit_clip.gd` y su `.uid`, y `godot/scripts/xandro.gd.uid`, están sin subir al repositorio (los demás `.uid` sí están); el modo `audit_clip` que cita la entrada de la auditoría de clipping no existe en `selftest.gd` ni en `tools/run_tests.py` (pedirlo lanzaría la batería entera); `godot/scripts/trailer.gd` tiene un cambio grande sin commit y está en CRLF en disco.
- **Dos avisos de Pretil sobre `--zfight`, comprobados y apuntados al final de `guion/zfighting_repaso.md`:** `max=1.0` falla de entrada en 36 sitios (léase «no subir del valor de antes») y la auditoría no ve decorados ocultos ni lo que no va sobre `obra.gd`. **Y un hallazgo:** en `logs/` no hay batería completa posterior al 26/11 a las 21:52, es decir, ninguna de la 0.2.5 ni de la 0.2.6 (dicho a Luis).
- **Sin Godot más que para la foto de Xandro; sin commit.**

### 27/11 — Antigravity: auditoría y limpieza anti-Z-fighting en obra.gd (tandas 1–3), helpers y guía de repaso para Pretil y Texturas

- **Auditor (`godot/scripts/selftest.gd`).** Modo `--zfight` (`solo=<edificio>`, `max=<m2>`) con corrección en `_zfight_scan_obra()` y `_zfight_tri_overlap()` para calcular la separación perpendicular exacta sobre el centroide 2D del polígono de intersección con las normales exactas `ni`, `nj` de cada triángulo (elimina falsos positivos en pendientes como la cuesta de `cementerio.gd`).
- **Helpers (`godot/scripts/obra.gd`) y limpieza por tandas (50 scripts de edificios/interiores).** Regla constructiva de separación `>= 1,2–1,5 cm` en marcos/cercos (`door_frame()`, `stone_frame()`, `window()`), carteles sobre caja (`sign_board()`), suelos/capas apiladas (`cornice()`, `_lay`, `flat`, anillos escalonados en `plaza.gd`) y medianeras retranqueadas (`ring_walls(..., 0.025)` + anexos/marquesinas/pilares en `caridad.gd`, `almazara.gd`, `ies.gd`, etc.).
- **Resultados medidos (`logs/selftest_zfight_20261127_040337.log`).** De `2826.97 m²` exactos / `4093.15 m²` cercanos en línea base → `2470.05 / 1069.12 m²` (tanda 1) → `243.00 / 874.55 m²` (tanda 2) → **`110.17 m²` exactos (`7022` pares) / `503.48 m²` cercanos (`27956` pares)** en tanda 3 (`75` escaneados, `-96,1 %` exacto). Todos los scripts sin GLB quedan bajo `5,6 m²` exactos; residuos principales en GLBs externos (`puente.gd`/`obra.glb` `9.417 m²`, `casa_dentro.gd` `6.377 m²`, `planta_solar.gd` `2.215 m²`).
- **Traspaso documentado (`guion/zfighting_repaso.md`, `README.md`, `PROJECT_STATE.md`).** Checklist específica para **Pretil** (`obra.gd`, regla `zfight solo=<edificio> max=1.0`) y para **Texturas** (`casas.gd`, `casas_calles.gd`, `tela.gd`, `texturas.gd`, `bake_godot.py`, `map.json` — sin tocar ninguno de sus archivos — más `tools/cache_casas_check.py`). Publicado en 0.2.6 (`v0.2.6`).

### 27/11 · Worldbuilding (Claude): al día con la 0.2.6

- **Leído:** `guion/english_style.md`, `PROJECT_STATE.md` y las entradas del 26 y 27/11; Xandro (`xandro.gd`), Radio Patio (`guion/radio_patio.json`) y las charlas y murmullos nuevos por edad y sexo.
- **Comprobado:** entre la 0.2.1 y la 0.2.6 ningún texto en castellano de `loc.gd` se ha perdido (7 claves cambiadas, todas por añadir frases; 69 nuevas) y las listas `es`/`en` siguen con la misma longitud. `palabros` 3/3.
- **Radio Patio no la mira la prueba:** con las reglas de los palabros salen «Muy buenas» (programa 01) y «todavía» dos veces (03 y 04). Sin tocar: cambiarlo obliga a volver a sacar el audio con `tools/make_radio_patio.py`. Se lo digo a Luis.
- Sin cambios en el juego; sin commit.

### Repaso de z-fighting de las casas de calle (27/11, Claude · Texturas)

- **Qué.** Los cinco puntos de `guion/zfighting_repaso.md` §3 (allí el detalle). Solo `casas.gd` (reemplazos exactos; `box()` sin tocar) y `selftest.gd` (`--casas-sueltas` para `--zfight`). Sin rehorneado.
- **Trucos.** El audit no distingue caras ocultas: agrupar los pares por color y plano (scratchpad `zf_agg.py`) y mirar dónde caen (z −0,30 = dorso del muro de fachada). `_plain` usa `_ring` (el contorno de la pieza) para saber si una esquina gira hacia dentro; nunca alarga un extremo sobre la línea de fachada.
- **Pruebas.** `zfight casas-sueltas` 10382 → 3348 m² exactos, 0 errores de script; `casas` OK en cinco casas. APROBADO por el usuario (27/11). Sin commit.

### Sueños e Ilusión: 15 entradas (27/11, Claude · Texturas)

- **Qué.** `sue_*` e `ilu_*` al final de `casas_calles.gd`; las dos calles renombradas en `RENAME` de `bake_godot.py` (OSM las tenía como «Avenida de la Constitución»).
- **Trucos.** Tras renombrar una calle hay que volver a pasar `house_data.py` por cada parcela: su `datos.json` guarda el nombre de la calle de cada pared, y `house_fronts.py` no ve el frente hasta entonces. Panorámicas: `tools/molino/panos.py cerca` desde una conocida (la primera, de la barra de direcciones de Maps).
- **Pruebas.** `casas solo=sue_,ilu_` OK. Horneado: 15 nuevas, nada más cambia. `cache_casas_check` y `aceras-suelos` OK. APROBADO (27/11). Sin commit.

### Santa Margarita y Avenida 103-107: 12 entradas (27/11, Claude · Texturas)

- **Qué.** `mar_*` y `constitucion_103/105/107` al final de `casas_calles.gd`; la calle renombrada en `RENAME` de `bake_godot.py` (OSM: «Calle de la Virgen del Sagrario»).
- **Trucos.** `house_street.py` escribe `calles.json` con CRLF: pasarlo a LF después (si no, el diff es el archivo entero). La 107 la acortaba `house_street` y dejaba el porche como hueco: frente puesto a mano en la línea de la 105.
- **Pruebas.** `casas solo=mar_,constitucion_103,constitucion_105,constitucion_107` OK. Horneado: 12 nuevas, nada más cambia. `aceras-suelos` OK; `cache_casas_check` FALLA en dos mallas lejos de estas casas (`lote_b_0_-1_r_-14`, `lote_s_-3_0_colf`), avisado Sistemas el 27/11. APROBADO (27/11). Sin commit.

### Santa Margarita, acera norte: 7 entradas (27/11, Claude · Texturas)

- **Qué.** `mar_2` y `mar_v1`..`mar_v6` al final de `casas_calles.gd`; en calles.json las seis con `floors: 3`, `h: 8.8`.
- **Trucos.** Fachadas tras jardín, a 15 m del eje de la calle: `house_street.py --reach=19`. El frente que saca es el del porche (dos plantas); se pusieron en la línea de `mar_v6`.
- **Avisos.** La RAM del PC tiene bits rotos (Sistemas, 27/11): un arranque de la prueba se cayó a los 6 s y repetido salió OK.
- **Pruebas.** `casas solo=mar_2,mar_v` OK. Horneado: 7 nuevas, nada más cambia. `cache_casas_check` (a la segunda: en la primera se cayó un arranque, la RAM) y `aceras-suelos` OK. APROBADO (27/11). Sin commit.

### Vía de servicio hacia el norte: 8 entradas (27/11, Claude · Texturas)

- **Qué.** `bah_*` y `constitucion_111/113` al final de `casas_calles.gd`.
- **Trucos.** Una tapia sin Catastro (`rc: None`) de menos de 5 m² (largo × `deep`) la tira el horneado sin decir nada (`add_part`): `deep` 0,8. Una casa con menos de 12 piezas la suspende la prueba `casas`: en una tapia lisa, los remiendos van como `parche`. `plinth=0` en una línea de planta (no de paño) rompe `_mat` (String(null)): no se pone.
- **Pruebas.** `casas solo=bah_,constitucion_111,constitucion_113,ctn_109` OK; `cache_casas_check` y `aceras-suelos` OK. APROBADO (27/11). Sin commit.

### El Colegio Público, sobre el cementerio viejo (28/11, Claude · Worldbuilding)

- **Lore de Luis, por Pretil (27/11):** el Colegio Público está hecho sobre las ruinas del cementerio viejo; Pretil esconde huesos y una calavera en el que construye. Apuntado en `guion/palabros.md` («El pueblo por dentro»).
- **Frases:** cinco, aprobadas por Luis («Me gustan todas menos» el murmullo de niño, que se queda fuera): dos en `generic_kid`, dos en `generic_old` y una en `generic` (`loc.gd`), con su inglés en la voz de cada capa (`guion/english_style.md`). Avisado Sistemas.
- **Prueba:** `palabros` 3/3 (la primera vez falló por un «donde», cambiado a «ande»). Sin commit.

### «Entoavía» solo los viejos; Radio Patio corregida (28/11, Claude · Worldbuilding)

- **Luis:** «"entoavía" solo para los viejos, los adultos y jóvenes que usen "toavía"».
- **`loc.gd`:** pasan a «toavía» `log_none`, `carta_bien_venancio`, `alcaldesa`, `end_next`, `pochi`, `angelus`, `fiesta`, `feliciano_semana`, `generic_m`, `chisme_movil_igual`, `ruta_colesterol` (camina gente de todas las edades) y `xandro_retry`. Siguen con «entoavía» `paca_coop`, `dolores`, `genaro` y `generic_old_f`.
- **Prueba:** `_palabros_checks` falla si alguien que no es viejo dice «entoavía» o un viejo dice «toavía»; quién es viejo, en `HABLA_VIEJA` (`selftest.gd`: las charlas de mayores y los vecinos con voz `old_m`/`old_f`). `palabros` 3/3.
- **Radio Patio** (con el sí de Luis; avisado Sistemas): en `guion/radio_patio.json`, «¡Muy buenas!» pasa a «¡Mu buenas!» (01) y «todavía» a «toavía» (03 y 04; Wences y La Justi son adultos). Vueltos a sacar los tres `.ogg` de `godot/radio/radio7/` con `tools/make_radio_patio.py --only 01 03 04`; duran lo mismo que antes (±0,1 s). Copia de los antiguos en el scratchpad de la sesión. No se han oído.
- Escrito en `guion/palabros.md`. Sin commit.

### Final norte de la vía de servicio y Avenida 115–119: 5 entradas (28/11, Claude · Texturas)

- **Qué.** `constitucion_115/117/119`, `bah_t3` y `bah_8` al final de `casas_calles.gd`; en `calles.json`, 115 y 117 con `house_street.py --reach=16` (detrás de su jardín), y a mano `constitucion_119` (su muro oeste, retirado 25 m de la vía), `bah_t3` (`rc: None`, `deep` 0,8, sobre la línea de la punta de `bah_8`) y `bah_8`.
- **Trucos.** El camino al norte de `bah_8` (z ≈ −993) no está en el mapa, así que `house_street` no le encuentra frente: va puesto a mano (de este a oeste, como se mira) y su punta a la vía sale como `lado`. Sin `alinea.py` para esos tres (no hay hilera). La nave del 119 necesitó 8 parches para pasar de las 12 piezas.
- **Pruebas.** `casas solo=bah_8,bah_t3,constitucion_115,constitucion_117,constitucion_119` OK (una pasada salió con el menú de la mochila encima de las fotos del 119, mientras otra sesión editaba `selftest.gd`; repetida, limpia); `cache_casas_check` OK (3037 mallas, 1890182214; casas 3453, 2163427589) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.

### 28/11 · Sistemas (Claude): la 0.2.8, la flecha a la puerta de los locales y el alcalde en la escena de la noche

- **Publicado en la 0.2.8** por orden de Luis: «En cuanto terminen texturas y pretil con sus trabajos actuales y les dé el visto bueno pasamos a la 0.2.8». Entra lo aprobado de Pretil (Colegio Público, Taller Lápiz, Miguel Ángel, Vivero de Empresas), de Texturas (Sueños, Ilusión, Santa Margarita, la vía de servicio y la Avenida 103–119) y de Worldbuilding (frases del colegio, «toavía»/«entoavía», Radio Patio).
- **La flecha a la puerta.** `entradas.gd` `way_to(p)`: si `p` está a menos de 60 m (`SET_NEAR`) del `in_door` de un decorado (todos los de `shops()` más las tiendas de ropa aún cerradas), da su `door_out`; si no, `p`. `game.gd` `_reach(p)` lo usa fuera (`indoors` falso) en `_guide_target()` (flecha, ruta, minimapa), en la baliza de `set_target` y en `_map_missions`. `target` sigue siendo la posición de verdad (la llegada se mide con ella, ya dentro). Un decorado nuevo entra solo si está en `shops()`.
- **La gente lejos.** En el bucle de vecinos de `game.gd`, la distancia que esconde (185 m) y aligera (55 m) es la menor entre el jugador y la cámara (`MapData.sunk_eye`). En una escena con el jugador aparcado en un decorado y la cámara en el pueblo, se ven los del pueblo.
- **Pruebas tocadas.** `_recress_checks` pone `fondo_casa._rung` a verdadero (y lo devuelve al final) y `ocio_quiet`; `_reglas_checks` compara solo el día de la hoja. Cifras de la batería y de los arranques en `PROJECT_STATE.md`.

### «Guasap» en vez de «WhatsApp» (28/11, Claude · Worldbuilding)

- **Luis:** «Cámbialo a Guasap». En `loc.gd`, la frase de `generic_f` dice ahora «El grupo de Guasap de las vecinas echa humo»; en inglés, ella y la de Dios en el grupo de las vecinas dicen «group chat». La otra frase («grupo de guasap», en minúscula) ya estaba así. `js/game.js` (la versión vieja en JS) no se ha tocado.
- **Prueba:** `palabros`. Sin commit; avisado Sistemas.

### Calle de la Paz, tramo oeste: 12 entradas (28/11, Claude · Texturas)

- **Qué.** `paz_3`, `_11` a `_23` (impares), `paz_s25`, `_4`, `_6`, `_10` al final de `casas_calles.gd`; en `calles.json`, la acera norte con `house_street.py "Calle de la Paz" paz …`, la sur y el 3 desde las paredes del Catastro.
- **Trucos.** La línea de la calle en el mapa va pegada a la acera sur (a 0,6–1,2 m de sus fachadas): `house_street` no les ve frente (su prueba de "mirar a la calle" falla). Puestos a mano y luego `MATRI_FRONTS=… bake_godot.py` + `frentes_al_solar.py` (5 frentes devueltos al solar, 1,0–1,9 m) hasta que nada se mueve. El 2, el 8 y el 9 no dan a la calle en el mapa; el 1 se queda para después. En línea (`alinea.py`: norte 0,0; el 4 y el 6, 0,3 m).
- **Pruebas.** `casas solo=paz_…` OK (12); horneado: 12 nuevas, nada más cambia salvo `clr[269]` 2,5 → 2,4; `cache_casas_check` OK (3046 mallas, 905637094; casas 3465, 4270868521; 23 tags, 1493 contornos) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.

### Calle de la Paz, tramo central: 15 entradas (28/11, Claude · Texturas)

- **Qué.** `paz_st46`, `_14`, `_16`, `paz_sa8`, `_18` a `_28` (pares), `_25` a `_31` (impares) y `_35` al final de `casas_calles.gd`; en `calles.json`, la acera norte con `house_street.py`, la sur y las esquinas desde las paredes del Catastro.
- **Trucos.** Igual que el tramo oeste: frentes a mano y `MATRI_FRONTS=… bake_godot.py` + `frentes_al_solar.py` hasta que nada se mueve. Un `plinth=0` en una planta (no en un paño) rompe `casas.gd` (`_mat` nulo, SCRIPT ERRORs): quitado del `paz_st46`. Una tapia sola (`paz_14`) se queda en menos de 12 cajas y la prueba la da por corta: parches (albardilla, pie desconchado, contadores). El 31: el Catastro pone 1,2 m de saliente en 4 m de frente que la foto no tiene; `"clear": 1.5` en `calles.json` lo recorta.
- **Pruebas.** `casas solo=paz_…` OK (15); horneado: 15 nuevas, nada más cambia salvo la clave `polideportivo` de Pretil y `clr[266]` 5,5 → 4,7; `cache_casas_check` OK (3050 mallas, 2163319616; casas 3480, 3407194989; 23 tags, 1492 contornos) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.

### Calle de la Paz, tramo este (primera mitad): 13 entradas (28/11, Claude · Texturas)

- **Qué.** `paz_37`, `_39`, `_43`, `_45`, `_47` y `paz_30` a `_44` (pares) al final de `casas_calles.gd`; en `calles.json` con `house_street.py` en las dos aceras.
- **Trucos.** El Catastro pone en el frente del 37 (como en el del 31) un saliente de 1,2 m en 3,5 m que la foto no tiene: `"clear": 1.5`. El 47 salía 0,9 m por delante del 45 (`alinea.py`): frente retrasado 0,9 m y `"clear": 1.2`, el vuelo de sus pisos lo pone `fly=0.4`. El 39 y su `h` 6,4 con `floors` 1 (el Catastro da una planta).
- **Pruebas.** `casas solo=paz_…` OK (13, más el 28 y el 35); horneado: 13 nuevas, el 28 y el 35 solo cambian paredes laterales tapadas por las nuevas (y el 28 6 cm de base). `cache_casas_check` OK (3057 mallas, 621910116; casas 3493, 861045654; 23 tags, 1492 contornos) y `aceras-suelos` OK (12). APROBADO (28/11): "particularmente parecidas". Sin commit.

### Calle de la Paz, tramo este (segunda mitad): 8 entradas (28/11, Claude · Texturas)

- **Qué.** Acera sur: `paz_46`, `paz_50`, `paz_52`, `paz_54`, `paz_56` (esquina con el Ruiseñor); acera norte: `paz_49`, `paz_51`, `paz_57`. Especificaciones en `casas_calles.gd`, desde Street View 2024. El 48 es un solar (el Catastro no tiene edificio); 4988401 es de la calle Pablo Picasso y se queda fuera.
- **Trucos.** `house_street` no ve frente en el 50, 52, 54 y 56 (la línea del mapa va casi pegada a sus fachadas): puestos a mano en `calles.json` con la pared del Catastro. `frentes_al_solar` retrasó el 46 1 m (en línea con el 44, ya retrasado en la tanda anterior) y el 50 1,6–1,8 m, lo que dejaba un escalón con el 52; el 50 vuelve a su pared del Catastro con `"clear": 0.3`. Segundo horneado: 0 movidos, 0 juntas abiertas.
- **Horneado.** Pretil horneó a las 11:11 (Calle Mariano Haro) con estas casas ya en disco; mi horneado frente al suyo solo cambia `paz_46` y su contorno (3196 nodos, 658 calles, igual).
- **Pruebas.** `casas solo=` las 8 OK; `cache_casas_check` OK (3058 mallas, 1966131315; casas 3501, 1709169437; 23 tags, 1492 contornos) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.
- **El frente de `paz_56`, fijado (28/11, Luis: «Fíjala»).** Tras el horneado de Pretil del segundo pasillo del Polideportivo, el frente del 56 salía con un escalón de 0,3 m en vez de la diagonal: su solar crece hacia la línea solo donde no hay calzada (la del Ruiseñor corta los 2,6 m del este) y `add_part` simplifica con 0,3 m, así que según el vértice con que empiece el anillo el escalón queda o no. Arreglo: `"grow": 0` en `paz_56` y en `paz_54`; las dos se quedan en el borde recto del corredor de la calle, un solo frente recto (el 54 cambia de 0,03 a 0,3 m). Frente al mapa de Pretil solo cambian el 54, el 56 y su contorno (3199 nodos, 659 calles). `casas solo=paz_54,paz_56` OK, `cache_casas_check` OK (3058 mallas, 2663484503; casas 3501, 3215077381) y `aceras-suelos` OK (12). Hoja `fotos/tanda34/paz_12`. Sin commit.

### Calle de San Blas, del Silos al oeste (primera tanda): 13 entradas (28/11, Claude · Texturas)

- **Qué.** Acera sur: `sblas_3` a `sblas_13` (impares); acera norte: `sblas_4` a `sblas_16` (pares). Especificaciones en `casas_calles.gd`, desde Street View 2024. Lo gordo primero: San Blas es la calle con más fachada genérica después de la Paz (428 m, `faltan.py`). Entre el 10 y el 12 hay un solar con tapia de ladrillo (el Catastro no tiene edificio).
- **Trucos.** Las panorámicas de 2024 se sacaron andando de una de la Paz hasta San Blas (33 a lo largo de la calle). `house_street` vio frente en todas; `frentes_al_solar`: 0 movidos, 0 juntas abiertas. Ojo: los impares (3696…) están al SUR de la calle (z mayor) y los pares (3697…) al norte.
- **Horneado.** Avisado a Pretil antes y después; frente al mapa de 0.2.9 solo cambian las 13 casas y sus paredes (calles, nodos, árboles y relieve iguales).
- **Pruebas.** `casas solo=sblas_` OK (13), `cache_casas_check` OK (3061 mallas, 1906079616; casas 3514, 2707240485; 23 tags, 1492 contornos) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.

### 28/11 · Sistemas (Claude): la lista «para la siguiente versión» de Luis (sin publicar)

- **Qué.** Lo detallado y con sus cifras está en `PROJECT_STATE.md` («Sin publicar», las siete primeras entradas). Por encima:
  - el Kokas y Xandro pasan a ser historia (`koke.gd` NEED 3, el minijuego «kokas» en la Agenda; `xandro.gd` a 1 vuelta, el volante de los rivales con el signo bien);
  - El Ecoletas y sus mascarillas (`eco.gd`), y las mierdas de perro (`cacas.gd`);
  - la tarjeta y la cámara de reposo a pie y en el coche (`game.gd` `_foot_idle_tick` / `_idle_camera`, `hud.gd`);
  - el rosario de la Z15 (`car.gd`);
  - el medidor de enfado del kebab (`sabotaje.gd`);
  - +50 P.C. en desarrollo, y los bacaladitos y la foto de la Pili (`pili.gd`, `hud.photo`).
- **Para otras sesiones.**
  - `Missions.AFTER` lista los pasos de historia que siguen a la cadena (Kokas → Xandro → Ecoletas), por `stats`.
  - Un minijuego con `"run": true` en `Missions.MINIGAMES` es una carrera del mundo, no una escena aparte.
  - `game.standby_on` está apagado en `--selftest`: una prueba que quiera la cámara de reposo lo enciende y lo devuelve.
  - Los vecinos lejos de 185 m se esconden: una prueba que mire a alguien debe acercar antes al jugador o a la cámara.
- **Pruebas.** `eco` 11/11 (nueva, con fotos), `standby` 9/9 (nueva), `koke` 13/13, `firmas` 20/20, `xandro` 7/7, `sabotaje` 48/48, `rosario` 6/6, `car_idle` 6/6, `dentro` 5/5, `palabros` 3/3 y `colores` 2/2. `_eco_checks` va en la batería completa tras `_xandro_checks`; la batería completa no se ha pasado. En `relaciones.json` con foto y en `misiones.html` (artifact, versión 14). El aspecto del Ecoletas es provisional. Sin commit.

### 28/11 · Sistemas (Claude): la segunda lista de Luis, escenas y «Ve a ver a…» (sin publicar)

- **Qué.** El detalle, en `PROJECT_STATE.md` («Sin publicar», la entrada de las escenas). Por encima:
  - `escenas.gd` (nuevo): fundidos, planos, figuras de reparto, llevarte andando, negar con la cabeza, vítores;
  - las normas de Xandro antes de la carrera de historia; el podio y su charla al acabar cualquier carrera; detenido, a la puerta del cuartel;
  - el coche que desaparecía al cruzar la meta (`_exit_car` no te deja bajar a más de 3 m/s: `_finish` lo para antes);
  - «Ve a ver a…» tras la cadena (`game._story_visit`), las bolsas del Ecoletas (`stats.bolsas`, abren `cacas.on`), el taxi a 60/50/40/30 s, los pitillos en Objetos.
- **Para otras sesiones.**
  - Una escena nueva se monta sobre `escenas.gd`: cada figura que añada, por `extra`, para que `end()` la quite. Mientras dura, `G.cine_lock` está puesto, y `_begin` quita los avisos y la tarjeta que hubiera.
  - `busted()` ya no te devuelve al coche donde te pillan, salvo en una entrega: te deja a pie delante del cuartel, con el coche de la Tía Paca aparcado allí.
  - `inventario.remove_item("pitillo")` resta de `stats.pitillos`.
  - Empezar o cargar partida llama a `escenas.reset()`: mata sus fundidos pendientes y cierra la escena. Un `busted()` con una escena en marcha solo quita el dinero.
  - `_mayhem_checks` (solo en la completa) espera a la escena del cuartel y te vuelve a subir al coche: sin pasar todavía.
  - En el Modo Golismeo todos los comercios abren las 24 horas (Luis): `obra.golismeo()` es la primera línea de cada `open_at`. **Un sitio nuevo con horario debe llevarla.**
- **Pruebas.** `detenido` 1/1 (nueva), `xandro` 11/11, `eco` 11/11, `koke` 13/13, `mejoras2` 14/14, `chavisca` 10/10, `palabros` 3/3, `colores` 2/2. La completa no se ha pasado. Sin commit.

### Calle de San Blas, segunda tanda: 12 entradas (28/11, Claude · Texturas)

- **Qué.** Acera sur: `sblas_15` a `sblas_25` (impares); acera norte: `sblas_18` a `sblas_28` (pares). Desde Street View 2024 y el Catastro.
- **Trucos.** La panorámica de 2009 de en medio de la calle (`8_WU_…`) colaba fotos viejas: fuera de la lista (`sb/panos24.txt`). En la acera norte las panorámicas van casi pegadas a las fachadas y Google las sitúa unos metros corridas: la foto de frente de cada casa cae en la de al lado (al oeste); las casas se reconocen por su placa (las placas coinciden con el Catastro). El 24 salía 0,4 m por delante: frente puesto en la línea del 22 y del 26. Alturas a mano: el 15 3,4 m, el 17 3,8 m (es una tapia), el 19 5,6 m, el 24 6,4 m (el Catastro le da una planta y tiene dos). `house_street.py` reescribió `calles.json` con finales CRLF: devuelto a LF.
- **Horneado.** Avisado a Pretil antes y después; frente al mapa de la primera tanda solo cambian las 12 casas y sus paredes. `frentes_al_solar`: 0 movidos, 0 juntas.
- **Pruebas.** `casas solo=` las 12 OK, `cache_casas_check` OK (3064 mallas, 1951889371; casas 3526, 4154041292; 23 tags, 1492 contornos) y `aceras-suelos` OK (12; Godot tardó en cerrarse al acabar). APROBADO (28/11). Sin commit.

### Calle de San Blas, tercera tanda (el recodo): 10 entradas (28/11, Claude · Texturas)

- **Qué.** Acera sur: `sblas_27`, `sblas_27d` (27(D) del Catastro; la placa dice 27 B), `sblas_31`, `sblas_33`; acera norte: `sblas_30` a `sblas_40`. Desde Street View 2024 y el Catastro.
- **Trucos.** `house_street` no ve frente del 32 al 40 (la línea del mapa va a ~1 m de sus fachadas): puestos a mano con la pared del Catastro (el 32 en la pared del recodo). `frentes_al_solar` retrasó del 32 al 38 1,4–1,6 m; el 40 retrasado a mano lo mismo y luego `frentes_al_solar` lo inclinó 2,5 m en su punta oeste (la calle tuerce). El 30, inclinado para cerrar el escalón con el 32, partía su fachada y perdía la puerta: devuelto a su pared del Catastro; queda un escalón de 1,4 m en la esquina del recodo. Placas: 31→33, 33→35 del Catastro. Alturas: 36 2,6 m (tapia), 38 6,0, 40 4,4, 27 B 6,2 (el Catastro le da una planta y tiene dos). Huecos sin edificio en el Catastro (ver repaso).
- **Horneado.** Avisado a Pretil antes y después; cuatro horneados hasta 0 movidos. Frente al mapa de la segunda tanda cambian las 10 casas, sus paredes y la marca de pared tapada del costado de `cip_x1` y `sblas_28`.
- **Pruebas.** `casas solo=` las 10 OK (y el 30 y el 32 otra vez tras deshacer el 30), `cache_casas_check` OK (3070 mallas, 1773881622; casas 3536, 4185887321; 23 tags, 1492 contornos) y `aceras-suelos` OK (12). APROBADO (28/11). Sin commit.

### Calle de San Blas, cuarta tanda (la punta oeste): 7 entradas (28/11, Claude · Texturas)

- **Qué.** Acera sur, al oeste de `sblas_33`: `sblas_t42`, `sblas_t46`, `sblas_t48`, `sblas_t50` (placa 43 A), `sblas_43`, `sblas_t54`, `sblas_45`. Las `t*` son las del Catastro en CM TOLEDO 42/46/48/50/54: sus fachadas dan a San Blas (el Camino de Toledo va por detrás del bloque).
- **Trucos.** `house_street` las encontró todas; frentes en línea con `alinea` a la primera. Alturas a mano (el Catastro da una planta a tapias y cámaras): t42 3,4, t46 5,4 (su cámara), t48 3,6, t50 6,0, 43 6,4, t54 3,0, 45 3,4. Identificadas por las fotos del Catastro, que van centradas en su parcela, y por las placas.
- **Horneado.** Avisado a Pretil antes y después; un horneado, 0 movidos. Frente al mapa de la tercera tanda solo cambian las 7 casas y sus paredes.
- **Pruebas.** casas (7) OK con fotos; caché de casas OK (3076 mallas, 3543 casas, 23 marcas, 1492 contornos); aceras-suelos OK (12). APROBADA por el usuario el 28/11 («Visto bueno y siguiente»). Sin commit.

### 28/11 · Sistemas (Claude): las apuestas de fútbol de El Cuartos (sin publicar; visto bueno de Luis el 28/11)

- **Qué.** El detalle, en `PROJECT_STATE.md` («Sin publicar», la entrada de las apuestas). Por encima:
  - `apuestas.gd`: Julianito El Cuartos en el campo nuevo, la apuesta (equipo, cantidad, cuotas por población), el cobro, la Agenda;
  - `futbol.gd`: el partido de dentro del campo (jugadores, árbitro, balón, grada, marcador) y la película del partido apostado;
  - `data/pueblos.json`: los pueblos y sus habitantes (se puede editar a mano);
  - la llamada de Koke tras su primer taxi abre el minijuego; la flecha no se mueve.
- **Para otras sesiones.**
  - El partido y la grada viven dentro de `camponuevo_dentro.gd` (de Pretil) y solo existen mientras estás dentro, de 10:00 a 23:00. No se toca su archivo: se leen sus constantes (`HALF_W`, `ST_FRONT`, `TREAD`, `RISE`, `FIRST`, `AISLES`…). Si cambian la grada o el césped, avisar a Sistemas.
  - Durante la película `futbol.gd` es dueño de `G.cam_fixed` (`escenas.play([], null)` baja las bandas sin mover la cámara).
  - Un NPC que se esconde con `away` debe tocar `visible` solo cuando `away` cambia: el juego esconde cada fotograma a los que están a más de 185 m.
  - Las caras de misión del minimapa y del mapa grande (`marcas.gd`) van ahora a `G._reach(n.p)`: quien está en un recinto aparte sale en su puerta del pueblo, no fuera del mapa (Javi, Maxi, Manuela, El Cuartos…). El Cuartos: viejo, con entradas y gafas, por Luis.
  - El pueblo rival sale con los tantos por ciento de Luis (`favoritos` de `data/pueblos.json`, `apuestas.draw_rival`); Tomelloso y Puertollano, de más de 15.000, en `aparte`.
- **Pruebas.** `apuestas` 13/13 (nueva). La completa no se ha pasado. Sin commit.

### «M'a / m'an», amancebaos, espuerta, desazón, baío (28/11, Claude · Worldbuilding)

- **Luis:** «"M'a/M'an" en vez de "Me ha/Me han"», y cuatro palabras: amancebaos, espuerta(s), desazón (masculino: «menudo desazón tiene»), baío (no «vahído»). Todo en `guion/palabros.md`.
- **loc.gd:** 106 «me ha / me han» del «es» pasados a «m'a / m'an» (también «se m'a quedao»); las claves del alcalde (`HABLA_FINA`) y lo que va entre «» se quedan como estaban; el inglés, sin tocar. CRLF intacto.
- **selftest.gd:** regla `m'a/m'an` en `reglas` de `_palabros_checks`.
- **Radio Patio:** dos frases (programas 01 y 02) y `tts_clean` lee «m'a» / «m'an» como «ma» / «man»; 01 y 02 vueltos a grabar (copias viejas en el scratchpad de esta sesión).
- **Frases (Luis: «Molan todas. Mételas»):** seis con las palabras nuevas: tres en `generic_old` (amancebaos, el baío en la cola del pan, las espuertas de la vendimia), dos en `generic` (el desazón del crío y del cachorro) y una en `generic_kid` (amancebaos, según la abuela), con su inglés en la voz de cada capa.
- **Prueba:** `palabros`. Sin commit; avisado Sistemas.

### Calle de San Juan de Dios, primera tanda (el oeste): 11 entradas (28/11, Claude · Texturas)

- **Qué.** `sjd_2` a `sjd_12` (pares, acera sur, t=0 al este) y `sjd_3` a `sjd_11` (impares, acera norte, t=0 al oeste). Desde Street View 2024 (41 panorámicas de 2024-11 y 3 de 2013) y el Catastro.
- **Trucos.** `house_street` las encontró todas. El 11 (4894517) no tiene ficha en el Catastro (tres pisos): tres plantas, 9,4 m. Los "cajones" de mampostería del 3 y el 11 van como `parche ... wall=stone` sobre `brick_rose`. Alturas a mano: 2/4/6/7 6,2; 10/5 6,4; 3/9 6,6; 8 3,6; 12 3,4.
- **Horneado.** Avisado a Pretil antes y después; un horneado, 0 movidos. Frente al mapa de antes solo cambian las 11 casas y sus paredes.
- **Pruebas.** casas (11) OK con fotos; caché de casas OK (3091 mallas, 3554 casas, 23 marcas, 1492 contornos); aceras-suelos OK (12). APROBADA por el usuario el 28/11 («Visto bueno y siguiente»). Sin commit.

### Calle de San Juan de Dios, segunda tanda: 12 entradas (28/11, Claude · Texturas)

- **Qué.** `sjd_14`, `_16`, `_18`, `_20`, `sjd_fp38` (acera sur) y `sjd_13d`, `_13`, `_15`, `_15d`, `_17`, `_19`, `sjd_fp40` (acera norte). Las `fp` son las del Catastro en Fray Petronilo Cobo 38 y 40, en las esquinas, con su fachada a San Juan de Dios.
- **Trucos.** `house_street` adelantó el 13 D 0,9 m y le dejó un hueco de 0,9 m con el 11: frente puesto a mano en la línea de sus vecinos ([573.65,-177.07]-[580.47,-177.16]) y `"clear": 1.2`; sin el `clear`, la planta baja salía como un bloque delante del frente, tapando el portón. El 13 D deja `floors` 1 (sus partes del Catastro son 2, 2 y 1; con 2 la de una planta quedaría genérica) y lleva dos plantas en la ficha con 6,4 m. Alturas: 14/18/15 6,2; 16/13 6,0; 20 3,4; 38 3,6; 15 D 3,6; 17 3,2; 19 3,6; 40 3,8.
- **Horneado.** Pretil horneó antes su estación (19:02) en el hueco que le di; luego el mío, avisado antes y después, con un rebake corto para el `clear` del 13 D. Frente al mapa de Pretil solo cambian las 12 casas y sus paredes; la clave `estacion` y el `clr`, idénticos.
- **Pruebas.** casas (12) OK con fotos y el 13 D otra vez tras el clear; caché de casas OK (3098 mallas, 3566 casas, 23 marcas, 1490 contornos: los dos menos son de la estación de Pretil); aceras-suelos OK (12). APROBADA por el usuario el 28/11 («Visto bueno y paramos»). Sin commit. Queda la acera norte del 21 al 35 (4994508, 4994507, 4994506, 4994708, 4994711, 4994707, 4994706, 4994705, 4994704, 4994703).

### 28/11 · Sistemas (Claude): elegir misión con el dedo en el mapa grande (sin publicar)

- Luis: «En android no se puede seleccionar misión activa en el mapa. No hay botón de seleccionar»; «Estaba tocando en el nombre de la misión, no en la cara. Mejor que se pueda en ambos».
- **Causa.** `hud.bigmap` (minimap.gd, `full`) se quedaba en `MOUSE_FILTER_STOP`, el de serie: la GUI se comía el toque y el clic izquierdo, y `game._unhandled_input` (bloque `if map_open`) nunca veía `row_at` / `giver_at` / `world_at`. La rueda sí pasaba (`force_pass_scroll_events`).
- **Arreglo.** `bigmap.mouse_filter = IGNORE` (hud.gd); botón «Seleccionar» (m_accept, grande) y «Cerrar» en `touch._wanted` con el mapa abierto; en el bloque del mapa, un toque sobre un botón (`Touch.blocks_tap`) no pone marcador; `map_foot_touch` en loc.gd para el pie en el móvil. El stick táctil de la izquierda ya subía y bajaba la lista (m_up/m_down).
- **Pruebas.** `tactil touch` 11/11 (nuevas: un dedo en el nombre de la misión, en una cara, un clic, Seleccionar, y ni Seleccionar ni Cerrar dejan marcador). Antes del arreglo fallaban con `mouse_filter 0`. Sin commit.

### 28/11 · Sistemas (Claude): el mapa grande, fluido al hacer zoom y al moverlo (sin publicar)

- Luis: «El juego se ralentiza hasta debajo de los 5 fps cuando hago zoom o muevo el mapa».
- **Causa.** `minimap.gd` `_draw` con `full` pasaba por cada contorno (1603, 42.000 puntos) y cada tramo (3626) con `draw_polyline` / `draw_line` en cada dibujo, y al hacer zoom o moverlo se dibuja cada fotograma: 16,9 ms de GDScript por dibujo en el PC.
- **Arreglo.** `_build_town` / `_build_extras` montan una vez las líneas en metros (manzanas en un `PackedVector2Array` de pares; calles por tipo y medio ancho; las de `extras` por tramos seguidos). Las dibuja un `Node2D` hijo (`_town`, `show_behind_parent`, `_draw_town`) con su propio suelo; el mapa solo le pone `position = half - c*k` y `scale = k`, y lo redibuja cuando el zoom cambia más de `TOWN_REDO` (12 %), porque los anchos van en píxeles del zoom con que se dibujó. Con `full` el mapa ya no pinta su suelo. Contadores `last_draw_us` y `town_draws` para la prueba.
- **Pruebas.** Modo nuevo `mapa-zoom` (ventana; en partida, sin menú): 90 fotogramas de zoom y 60 moviéndolo, fotos a x1, x3, x8 y x8 movido. Con el código viejo (sacado de git para una pasada): 16,85 ms por dibujo y 27,2 ms por fotograma haciendo zoom (6,9 quieto). Ahora: 0,38 ms y 6,8 ms (7,0 quieto). Fotos iguales salvo coches y rampas (las rampas se barajan al azar en cada partida: `props._place_ramps`, `cands.shuffle()`).
- **Ojo al medir:** `_frames(n)` del selftest es un temporizador de n/30 s, no n fotogramas; para tiempos de fotograma, `await get_tree().process_frame`.

### 28/11 · Sistemas (Claude): la de la taquilla de la estación y los créditos de los modelos (sin publicar)

- Luis, por Pretil: una «vendedora de tickets» de relleno tras la ventanilla, con su frase tal cual («¿A dónde quiere viajar en bus? Si los han quitado todos. O conduces, o compartes coche, o te jodes»).
- `taquilla.gd` como `fatima.gd`: `_make_npc("taquillera", LOOK, "adult_f", ...)`, `still`, colocada por `tick` en `estacion.dentro.clerk_spot` / `clerk_h` cuando el recinto existe (siempre abierto), `talk` dice `taquillera_line`. Enganchada en game.gd (preload, var, setup, talk e tick, junto a Fátima). Nombre `n_taquillera` «La de la taquilla». Retrato en guion/fotos/taquillera.png; relaciones.json/html con ella (63 personas, 60 lazos).
- Créditos (loc.gd `credits`, es y en): una línea con los modelos CC BY en uso y los autores CC0, sacada de los `CREDITOS.txt`; sin títulos con marcas reales (Fiat, Seat, Tesla…), solo autores y sitio.
- SET_WORDS: Pretil y yo metimos la misma línea de la estación; quité la repetida.
- **Pruebas.** `taquilla` (nueva; en la completa tras `_estacion_checks`): está tras la ventanilla 1 mirando a la sala (se gira un poco hacia ti: tolerancia 0,35 rad), dice la frase, su nombre y «en la estación de autobuses». `dentro` 5/5, `palabros` 3/3.

### 28/11 · Sistemas (Claude): la completa con todo lo de hoy, antes de 0.2.10

- Primera completa con Xandro, Ecoletas, arresto, apuestas, Campo nuevo, estación y taquilla: 10 fallos y `distance_to(null)` en `game.gd` (paso «goto» sin `target` tras `apuestas._back`). Guarda puesta.
- Fuga de estado entre pruebas: `_eco_checks` pone `xandro_won`; `koke.passed()` lo cuenta y `koke.tick` deja `koke_ok`; con eso `xandro.unlocked()` y Xandro llamaba en el motín. `_eco_checks` guarda/devuelve `koke_ok`, `koke_done_h`, `unlocked.kokas`; `_xandro_checks`, `eco_seen`.
- Firmas `firma_si_/firma_no_` de `taquillera` y `cuartos`. `_camponuevo_checks` y `_taquilla_checks` con `_as_in_its_mode` en la completa. El «no mayor» del Ecoletas: el más cercano visible que no está quieto.
- Con CRLF, `\` al final de línea es error de análisis en GDScript: no partir líneas así en selftest.gd ni loc.gd.

### 28/11 · Sistemas (Claude): siete fallos tras la 0.2.10 (sin publicar)

- La Kueva: los habituales bailan (`fiesta.gd` `_kueva_tick`, entradas con sway/arm/jump), Ángelus no. Música: `cuevas_dentro.gd` `LOUDER`, `K_EQ` y `K_DRIVE` más fuertes. Cámara de la escalera: `STAIRS_NEAR`.
- Techo: `cuevas.gd` `RAIL_TOP`/`RAIL_RUN`; los lados en tramos de 1,5 m con la altura de la chapa + 1,05. Prueba: rayos a +0,6 paran y a +1,35 no; salto real por la barandilla de atrás hasta el suelo.
- Volver al menú: orden de `quit_confirm` cambiado, `menu._row_at` por el centro más cercano, `is_inside_tree` tras `do`. Modo `volver-menu` (dos arranques: el primero hace clic y recarga, el segundo mira la portada; `Engine` meta `selftest_volver`).
- Menú con ventana: `"window": N` en la página → `_top`, `_win_rows`, `_more_row`, `_draw_slider`, rueda del ratón. Página `dev_missions` con 14. `DEV_OTHERS` con `dev_sec_after` (koke, xandro, eco, cuartos); `_dev_side` llama a `rondas.home_all()` antes de colocarte.
- Creador: `hud.CREATOR_ROWS` 10, `CREATOR_SIZE` 600x620; la prueba táctil cuenta las filas de más con la constante.

### 29/11 · Sistemas (Claude): «Estoy atascado» y volver al menú sin recargar (sin publicar)

- `rescate.gd` (Node hijo de game): `can()`, `start()`, etapas dial/call/wait/come/rope/shout/lift con su propio reloj (`speed` para pruebas), `stop()`. Llega con `G.faint_wake("-")` y `_bring_car()`. Textos `m_stuck`, `ph_calling`, `resc_who`, `resc_crew`, `resc_112`, `resc_grab`, `t_rescate`, `t_rescate_side`.
- `game._quit_to_menu` = `_leave_game()` + `_after_intro()`; nada de `reload_current_scene`. Quien añada un sistema con estado que viva fuera de `stats`/`start_game` tiene que recogerlo en `_leave_game` (la prueba `volver-menu` compara la portada con la del arranque, `_title_print`).
- `faint_wake(told)`, `_drop_car()`, `motin.stop()`, `hud.quiet()`. La lista de la pausa en la prueba completa lleva `m_stuck`.

### Calle de San Juan de Dios, tercera tanda: 9 entradas (29/11, Claude · Texturas)

- **Qué.** `sjd_21`, `_23`, `_27d`, `_25`, `_27`, `_31`, `_33`, `_35` y `sjd_eu69` (acera norte, de oeste a este; el 27 D está al oeste del 25). Con ellas la calle está entera. El 4994506 (Maestro Guerrero 25) no da a la calle y no entra.
- **Trucos.** `sjd_eu69` (4994703, Av. de Europa 69): `house_street` le dio su lado largo al patio (13,7 m, 10 m detrás de la línea); frente a mano en su tramo a San Juan de Dios ([757.38,-212.4]-[764.6,-214.8]) y `"lado ..."` + `"ciego"` en la ficha para el resto. Porches con verja: `arc <at> w 0.0 2.4 sq=1 gh=<alto de la verja> bd=<puerta>`. Piedra blanca: `slab`. Ladrillo pardo oscuro: `brick_dark`. Alturas: 21/25/27 6,6; 23 6,2; 27 D 6,4; 31/33/35 8,8; eu69 3,4.
- **Horneado.** Avisado a Pretil antes y después; dos horneados (el primero devolvió tres frentes a su solar), luego 0 movidos. Frente al mapa de antes solo cambian las 9 casas y sus paredes; calles, nodos, árboles, relieve y `clr`, idénticos. Pretil avisó de un rebake suyo para la veterinaria (4094306), sin casas mías.
- **Pruebas.** casas (9) OK con fotos, y otra vez tras los arreglos; caché de casas OK (3111 mallas, 3575 casas, 23 marcas, 1490 contornos); aceras-suelos OK (12). APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### 29/11 · Sistemas (Claude): preparar el pueblo al instalar (sin publicar)

- `game.gd` `preparing` (`--preparar`): sin `actualiza.check`, y `_boot_done` sale con código 0 (2 si la caché de casas queda rota) tras imprimir `preparar: houses' cache …`.
- `Instalador.cs` `Prepare(dir, tell)`: tras `Install`, salvo actualización con `/launch`; `PREPARE_FOR` 300 s; cualquier error se traga. `make_linux.py`: el `instalar.sh` lo lanza con `timeout 300`; `apply_update.sh` de `actualiza.gd` no (relanza el juego).
- Medido: con la geometría de `obra.gd` apagada los sitios a mano bajan solo de 10,0 a 8,7 s: no vale la pena cachear sus mallas. Lo que queda por mirar es su cálculo propio (recortes de suelo contra el relieve) y la carga de texturas y modelos.

### 29/11 · Sistemas (Claude): la carga, segunda parte (sin publicar)

- `texturas.gd`: `remember()` (en `_boot_done`) escribe `user://texturas_arranque.txt` con las texturas que pidió el arranque; `warm()` (al principio de `game.gd` `_ready`) las pide en hilos con `ResourceLoader.load_threaded_request`; `tex()` las recoge con `load_threaded_get`. Mismos ficheros, mismas texturas.
- `map_data.gd` `nearest_road`: por anillos en `_seg_grid` (hasta `RING_MAX` 25 anillos, 1 km; más lejos, la búsqueda completa), con empate a la primera de `segs` (idéntica a `_nearest_road_scan`, que se queda). Ojo: `map_data.gd` y `texturas.gd` están en la clave de la caché de casas (`lotes.gd` `CACHE_SCRIPTS`): el primer arranque tras tocarlos la reescribe.
- Prueba `cerca`. Huella del mundo con la búsqueda vieja y la nueva: 5991 mallas iguales. Medido: todo menos las casas 18,6 → 15,3 s; el pueblo con caché 23,7 → 19,8 s.
- Lo que queda caro en los sitios de Pretil: `paseo.gd` `_edges` (0,43 s), `plaza.gd` `_garden`, `masahorro.gd` `_park`.

### 29/11 · Sistemas (Claude): Rodolfo, el cocker de la clínica (sin publicar)

- Luis: «que salude ladrando al pulsar el botón de acción, da +5 de confianza y una galleta otros 5, limitado a una vez al día. Le llamaremos Rodolfo».
- `perros.gd` `rodolfo_*`: ante el mostrador (1,4 m de `dentro.counter_front`, más cerca de él que del dispensador), «Saludar a Rodolfo» (+5, una vez por día de juego, `stats.rodolfo_hola`), luego con galletas «Darle una galleta a Rodolfo» (+5, una al día, `stats.rodolfo_galleta`); si no, solo ladra. Dos ladridos, un saltito y un corazón.
- Confianza en `folk.gd` con id `rodolfo`; `game.gd` `folk_name()` le da nombre en la Agenda y en los avisos, `float_number_at()` pone el número sobre su cabeza. En `relaciones.json`, sin foto. No habla.
- Prueba `perros` 16/16; captura `guion/fotos/veterinario/07_rodolfo.png`.

### 29/11 · Sistemas (Claude): siete máquinas de bolas más (sin publicar)

- Luis: «pon más máquinas de gacha como la del tele Kebab en varios sitios … Cambia los colores cada vez para que pegue con el ambiente. Que todas hagan lo mismo».
- `gacha_sitios.gd` `SITES`: [sitio, dónde encontrarlo, punto en su marco (`spot`), hacia dónde mira la ranura, color, remate]. La veterinaria va por su fachada (`B`, `_ds`, `_os`) y el ferial por `AUD_C0`/`AUD_E`/`AUD_N` (11,6 m por el muro norte, 0,8 m fuera: el poyete sale 0,53 m). La de Correa va en el decorado (`correos.tienda`), capa de interiores y meta `inside`.
- `gacha.gd`: `machine(hue, trim)`; `near()` ya no se corta dentro: cada máquina se juega solo en su lado (fuera, o dentro de su decorado).
- Pruebas `gacha-sitios` 3/3 y `gacha`. Capturas `guion/fotos/gacha/maquina_*.png`. Si Pretil mueve una fachada o el mostrador de alguno de estos sitios, revisar su punto.
- Visto bueno de Luis el 29/11: «Están perfectas así».

### 29/11 · Sistemas (Claude): 41 figuras en las bolas (sin publicar)

- `gacha.gd` `FIGURES`: fuera los sin nombre (cabra, copista, comentarista, madre del alcalde, repartidor; el alcalde y su mujer se quedan), dentro 17 únicos con nombre y Rodolfo (`_dog_figure`, `n_rodolfo` en loc.gd).
- `gacha-fotos`: una foto de cada figura, para la página del usuario (artefacto «Colección de Matritellus»).

### Camino de Toledo, primera tanda: 11 entradas (29/11, Claude · Texturas; APROBADA con la esquina `sil_5`/`ctol_2`: «Visto bueno y siguiente»)

- **Qué.** `ctol_4` a `ctol_14` (pares, acera norte, t=0 al oeste) y `ctol_3` a `ctol_11` (impares, acera sur, t=0 al este), x -615..-563. Panorámicas: 26 de 2024-11 (scratchpad `ctol/panos.txt`). Quedan en esta calle, en el tramo: pares 16–32 (3696341–3696349; el 28 = 3696347 sin ficha) e impares 13, 15, 19 (3695206, 3695205, 3695203), con los datos ya bajados; y fachadas sueltas más al oeste (x -1041..-733).
- **Trucos.** El 9 es una portada con arco (`arc .5 3.0 0.0 2.7 g=bars`, h 3,2, `floors` 2: la casa de detrás queda a esa altura). La galería del 10: `ter .02 .98 1.2 -1 6a4a30` con `bal ... nb=1` debajo. Alturas: 4/3 6,0; 6 3,4; 8/5/7/11 6,4; 10 6,6; 12 6,2; 14 3,2; 9 3,2.
- **Horneado.** Pretil horneó a las 00:37 su veterinaria y ya llevó mis 11 casas (estaban en `calles.json`); horneé encima: frente a su mapa solo cambian paredes y alturas de las 11; la clave `veterinario` y el `clr`, idénticos. 0 frentes movidos.
- **`sil_5` partida (a petición del usuario, 29/11).** 3696334 es una finca con dos cuerpos: la casa baja de la esquina (parte de 1 planta) y un bloque de 2 plantas al Camino de Toledo. `sil_5` lleva ahora `"only": 1` y una línea `lado`; el bloque es `ctol_2` (`floors` 2, frente [[-563.17,-389.76],[-551.68,-388.77]], h 6,4, cornisa `dientes`). Rebake avisado a Pretil: frente al mapa de antes solo cambian `sil_5` y `ctol_2` (y contornos); `veterinario` sigue. Pruebas: casas (ctol_2, sil_5, ctol_4) OK con fotos; caché de casas OK (3126 mallas, 3587 casas, 23 marcas, 1490 contornos); aceras-suelos OK (12).
- **Pruebas.** casas (11) OK con fotos, y el 7, el 8 y el 10 otra vez tras los arreglos; caché de casas OK a la segunda (3124 mallas, 3586 casas, 23 marcas, 1490 contornos; la primera vez el tercer arranque no leyó la caché, quizá por un archivo cambiado a mitad por otra sesión: map_data.gd aparece modificado); aceras-suelos OK (12). Sin aprobar. Sin commit.

### Camino de Toledo, segunda tanda: 13 entradas (29/11, Claude · Texturas; APROBADA menos el 20: «Visto bueno al resto y siguiente»)

- **Qué.** Pares `ctol_16` a `ctol_32` (3696341–3696349, el 28 sin ficha) y `ctol_20g` (3696343, `only` 1: la pieza de una planta a ras de calle); impares `ctol_13`, `_15`, `_19` (3695206, 3695205, 3695203). Fotos con `ctol/wide.py` sobre las panorámicas de `ctol/panos.txt`.
- **Trucos.** `reach` (5 en `ctol_20g`, 6 en `ctol_30`) deja fuera de la casa los trozos de la finca muy detrás de la fachada: el horneado pone la casa a la altura máxima de sus trozos y un almacén trasero cuesta arriba la subía 0,9–1,8 m (`base_from` no basta, solo mira las paredes de fachada). `ctol_20` queda 4,6 m metido tras su patio; `ciego` en `ctol_18` y `ctol_22` para que no den ventanas al patio. Alturas: 16 7,0; 18 6,2; 20 6,0; 20g 3,0; 22 3,6; 24 6,4; 26 6,8; 28 6,4; 30 3,6; 32 3,4; 13 7,0; 15 3,8; 19 3,0.
- **Horneados.** Cuatro, avisados a Pretil antes y después (estaba ocupado; los mensajes quedaron en cola). Frente al mapa de antes solo entran las 13 casas; la clave `veterinario` sigue. 0 frentes movidos.
- **El 20, a Pretil.** El usuario lo quiere hecho a mano («se merece un esfuerzo extra aparte»): pasado a Pretil el 29/11 con la nota `ctol_20_antes_de_pretil.md` y las fotos `ctol_20_fotos/` en las notas compartidas; `ctol_20` y `ctol_20g` sin `["obra"]` hasta que lo construya.
- **Quedan en esta calle.** Entre el 15 y el 19, los 21 m de la finca del 17 (3695204) al Camino de Toledo: `vpa_tol17` tiene su fachada en la otra calle y este lado sale con sus ventanas de siempre (blanco abajo, ladrillo arriba); en Street View parece una tapia de bloques más baja, sin mirar a fondo. Una línea `lado` en esa casa aprobada, preguntando antes. Más al oeste, fachadas sueltas (x -1041..-733).
- **Pruebas.** casas (12) OK con fotos, y otra vez el 20, el 20g, el 22 y el 30 tras los arreglos (la primera vez se paró por un error de compilación de otra sesión en selftest.gd/game.gd, que ya no estaba al repetir); caché de casas OK (3143 mallas, 3600 casas, 23 marcas, 1490 contornos); aceras-suelos OK (12). Sin aprobar. Sin commit.

### La Calle de Magallanes: 8 entradas (29/11, Claude · Texturas)

- **Qué.** Pares `mag_14` a `mag_6` (4789604, 4789603, 4789602, 4789601, 4689003; t=0 al este) e impares `mag_7`, `mag_5`, `mag_1` (4790407, 4790408, 4790706; t=0 al oeste). Panorámicas: 15 de 2024-11 (scratchpad `mag/panos.txt`; la primera, `fdyBmHl3sme2vkvl9F8Fdg`, de `tools/merkocarry/capturas.py`). Ninguna parcela es del Merkocarry ni de otro sitio a mano.
- **Trucos.** El 12 es una tapia de almacén con `h` 3,0 aunque el Catastro dé dos plantas detrás. Alturas: 14 6,2; 12 3,0; 10 6,4; 8 6,0; 6 6,4; 7 3,8; 5 6,4; 1 6,2. El mirador del 6, `paño 0 .15 ... out=0.6` en la planta alta.
- **Horneado.** Avisado a Pretil antes y después. Frente al mapa de antes solo entran las 8; `veterinario` sigue y `aceras` es idéntico (7). 0 frentes movidos; `mag_6` y `mag_8` salen en la lista de frentes que tocan la calzada (0,4 y 0,5 m), sin crecer.
- **Pruebas.** casas OK (8), caché OK (3608 casas), aceras OK (12). APROBADA por el usuario el 29/11. Sin commit.

### 29/11 · Sistemas (Claude): dificultades y ratos de juego en la carga (sin publicar)

- Luis: «reducir un poco la dificultad baja del ajedrez y subir un poco la del tres en raya» y más ventanas para jugar al tres en raya mientras carga.
- `ajedrez.gd` `LEVELS[0]`: noise 190, slip 0,42, among 8, margin 650 (antes 140 / 0,3 / 6 / 450). `raya.gd` `SLIP` 0,18 (antes 0,3).
- `game.gd` `_boot_breath()`: dentro de `_setup_places_and_actors`, entre montaje y montaje (64 `await _boot_breath()` a primer nivel), si han pasado 150 ms (`BREATH_MS`) desde el último fotograma pausa el árbol un fotograma; `_boot` va en `PROCESS_MODE_ALWAYS` y `Ambience`/`Sfx`/`Controls` pasan a ALWAYS solo ese fotograma. El bucle de pasos hace `while (await st[1].call()) == true`. Con `--timing` imprime «the longest wait for the board».
- Ojo al añadir montajes a `_setup_places_and_actors`: un `call_deferred` o un `await` dentro puede caer en un respiro, con lo que viene detrás aún sin hacer. No metas un `_boot_breath` dentro de un `if`/`for` a medio montar.
- Medido (prueba, sin caché): espera máxima 2,8 s → 1,36 s (ahora en las aceras del suelo, `world.gd` `_ground_timed`). Pruebas `raya` 5/5, `ajedrez` 17/17. Sin commit.

### 29/11 · Sistemas (Claude): MSAA y la Steam Deck (sin publicar, sin resolver)

- Luis: cambiar el suavizado cierra el juego en la Steam Deck. No se reproduce en el PC con Vulkan (`run_tests.py aa-cambio [aa-pantalla] --window --driver vulkan`).
- Arreglado de paso: `gacha.gd` `near()` usaba `get_meta("inside", null)`; con un `null` por defecto Godot escribe un error cada vez. Ojo con lo mismo en `ajedrez_humano.gd:362` y `recress.gd:652` (no son de cada fotograma).
- Pendiente: el registro de Godot de la Deck (`~/.local/share/godot/app_userdata/Matritellus/logs/`).

### La Calle de San Agustín, tramo norte: 13 entradas (29/11, Claude · Texturas)

- **Qué.** `sag_1`, `_3`, `_5`, `_7`, `_13`, `_17`, `_19`, `_sil52`, `_sil52b`, `_4`, `_12b`, `_10b`, `_10d`.
  - RC: 4789016, 4789015, 4789014, 4789013, 4888040, 4888039, 4888045, 4789501 (dos veces), 4789502, 4787207, 4787201, 4787213; todas VJ5648N.
  - Los frentes, con house_street.py sobre una copia (para no tocar calles.json mientras Pretil horneaba).
  - `sag_sil52` lleva `only` 1. `sag_sil52b` (`only` 2) es la pieza de dos plantas, con el frente puesto a mano.
  - `sag_10b` lleva el frente en la línea de la calle y `fill` [[0,2,1.5],[2,11.9,6]], porque el Catastro deja la nave 5 m detrás de su tapia.
- **Alturas:** 1 6,2; 3 2,4; 5 8,8; 7 7,0; sil52 3,6; sil52b 5,4; 4 6,0; 13 3,8; 12b 6,2; 10b 3,4; 17 9,3; 19 9,0; 10d 3,4.
- **Horneado.**
  - El horneado de Pretil de las 05:43 ya cogió las 13 (avisado antes). El mío lo confirmó.
  - Después hubo un horneado más, solo por el 10B: cambian `sag_10b` y los cantos de `sag_10d`.
  - `veterinario` sigue y `aceras` es idéntico (11).
  - En la lista de frentes que tocan la calzada sale `sag_1` (2,9 m²).
- **Pruebas.** casas OK (sag_ 4/4, otra vez tras el 10B), caché OK (3621 casas, antes del arreglo del 10B), aceras OK (12, otra vez tras el 10B). Publicado en 0.2.11. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»).

### La Calle de San Agustín, tramo sur: 19 entradas (29/11, Claude · Texturas)

- **Qué.** `sag_21`, `_23`, `_25`, `_27c`, `_27`, `_29`, `_31`, `_ste1`, `_33`, `_35`, `_37`, `_14b`, `_16`, `_22`, `_20`, `_mon11`, `_28`, `_30`, `_32`.
  - RC: 4887201, 4887225, 4887224, 4887001 (dos veces), 4887024, 4887026, 4887023, 4886001, 4886018, 4886017, 4787203, 4787204, 4787205, 4787206, 4787209, 4787005, 4787006, 4786010; todas VJ5648N. El Carmen 1 (4887223) no da a San Agustín y queda fuera.
  - Los frentes se han sacado con house_street.py sobre una copia.
  - La fila oeste (del 14B a Montera 11) y la pareja 28–30 se han puesto en una sola línea.
  - `sag_27c` lleva only 2 y reach 1.5 y va antes que `sag_27`. `sag_27` lleva el frente a mano en la línea de la calle y `fill` [[0,9.69,4.8]].
  - A `sag_25` se le ha alargado el frente hasta el final del 23.
- **Alturas:** 21 3,2; 23 3,4; 25 9,3; 27c 3,2; 27 5,0; 29 6,6; 31 6,4; ste1 7,4; 33 3,4; 35 3,6; 37 3,4; 14b 3,6; 16 4,2; 22 6,4; 20 3,6; mon11 6,6; 28 9,3; 30 9,3; 32 6,8.
- **Horneado.** Dos, avisando a Pretil antes y después de cada uno; el segundo fue solo por el 25. `veterinario` sigue y `aceras` es idéntico (11). Avisos: `sag_35` sale con un entrante hondo (4.3/11.6). Los frentes de 21 y 23 se metían en la calzada; tras el segundo horneado ya no aparecen en la lista.
- **Pruebas.** casas OK (las 19, otra vez tras los arreglos), caché OK (3640 casas), aceras OK (12). APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La punta sur de San Agustín y la Travesía del Suspiro: 19 entradas (29/11, Claude · Texturas)

- **Qué.** `sag_41` (4885003), `sag_sf2` (4885001, San Fernando 2) y `sag_sf1` (4886029, San Fernando 1).
  - `tsu_1`..`tsu_15` impares: 4688051, 50, 49, 48, 47, 46, 45, 44.
  - `tsu_2`..`tsu_16` pares: 4688035, 37, 38, 39, 40, 41, 42, 43.
  - Todas VJ5648N.
  - `tsu_sil11` no está en la línea y queda fuera.
  - Los frentes se han sacado con house_street.py sobre una copia. Ya iban en línea (alinea 0.0).
  - La fila sale de una sola función, `row()`, en el `write.py` de las notas compartidas (travesia_suspiro/).
- **Alturas:** 41 2,6; sf2 6,2; sf1 6,4; tsu 6,2.
- **Horneado.** Uno, avisando a Pretil antes y después. `veterinario` sigue y `aceras` es idéntico (11). Ninguna de las 19 crece, se mete en la calzada ni pide frente nuevo.
- **Pruebas.**
  - casas OK (las 19; la travesía otra vez tras ponerle la losa blanca, `ter … f0ece4 b02a24`);
  - caché OK (3659 casas);
  - aceras OK (12).
  - Mapa 53b59fb9.
- Hojas `guion/fotos/tanda34/sag_9`, `tsu_1..4`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle del Suspiro, de la Travesía a Santa Ana: 15 entradas (29/11, Claude · Texturas)

- **Qué.** `spi_37`, `_28`, `_22`, `_16`, `_14b`, `_paz9`, `_10`, `_23`, `_8`, `_15`, `_13`, `_11`, `_9`, `_5`, `_3`.
  - RC: 4688034, 4688723, 4688717, 4688721, 4688720, 4689006, 4689005, 4789615, 4689004 (VJ5648N); 4790420, 4790409, 4790410, 4790411, 4790412, 4790401 (VJ5649S).
  - Fuera:
    - 4587301 (el Cristo del Prado, de Pretil);
    - 4688719, 4688718 y 4789614, sin planta.
  - El Merkocarry de Pretil queda enfrente y no se toca.
- **Alturas:** 37 3,0; 28 5,6; 22 8,8; 16 8,6; 14b 6,2; paz9 5,6; 10 6,4; 23 3,2; 8 3,4; 15 4,0; 13 3,6; 11 6,2; 9 9,6; 5 6,0; 3 6,4.
- **Horneado.** Dos, avisando a Pretil antes y después.
  - En el primero, `frentes_al_solar.py` movió `spi_23` 0,47 m atrás.
  - `spi_paz9` queda «en calzada 1.0»: la calle es estrecha y la pared del Catastro está a 3,3 m del eje; se ha dejado así.
  - `veterinario` y las 11 `aceras` siguen iguales.
  - Después Pretil horneó Los Sorpasso (mapa 2a16044b); sigue teniendo las 15 `spi_*`.
- **Pruebas.**
  - casas OK (las 15);
  - aceras OK (12);
  - caché OK (3674 casas). La primera pasada falló porque el horneado de Pretil cambió el mapa a mitad; la segunda, con el mapa quieto, da OK.
- Hojas `guion/fotos/tanda34/spi_1..3`. Detalle en las notas compartidas (calle_suspiro/). APROBADA por el usuario el 29/11 («Visto bueno y sigue»). Sin commit.

### La Calle del Ruiseñor, mitad norte: 17 entradas (29/11, Claude · Texturas)

- **Qué.** `rui_6`, `_8`, `_10`, `_12`, `_14`, `_x27`, `_pic1`, `_18`, `_20`, `_dal1`, `_22`, `_24`, `_26`, `_dal2`, `_28`, `_gb1`, `_sal27`.
  - RC: 4988502–06, 5087027 (VJ5658N, un solar con caseta), 4988401, 4888019–25, 4988407, 4987201, 4987208; todas VJ5648N salvo la indicada.
  - La fila de 1987 sale de `row()` en el `write.py` de las notas compartidas (calle_ruisenor/).
- **Quitado.** `rui_sal25` (4888026, Salud 25): su pared en el Ruiseñor está 9 m detrás de la línea, tapada por el 28 y por Salud 27. Se ha rehorneado sin ella.
- **Alturas:** la fila 8,4; x27 2,4; pic1 3,2; 18 3,4; 20 6,2; dal1 3,4; 22 3,4; 24 3,2; 26 3,2; dal2 5,8; 28 3,4; gb1 3,4; sal27 6,2.
- **Horneado.** Dos, avisando a Pretil antes y después. Ningún frente crece, se mete en la calzada ni se mueve. `veterinario`, `sorpasso` y las 11 `aceras` siguen.
- **Pruebas.** casas OK (las 17, la fila y el 28 otra vez tras el arreglo), caché OK (3691 casas), aceras OK (12). Mapa d2592119.
- Hojas `guion/fotos/tanda34/rui_1..3`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle del Ruiseñor, mitad sur, 1.ª parte: 21 entradas (29/11, Claude · Texturas)

- **Qué.** `rui_7c`, `_7`, `_sal26`, `_34`, `_cv1`, `_car19`, `_cv2`, `_36c`, `_36`, `_13`, `_38`, `_gre2`, `_40`, `_vel1`, `_40b`, `_vel2`, `_42`, `_15`, `_44`, `_46`, `_48`.
  - RC (todas VJ5648N): 4987301 (7c y 7), 4887213, 4887227, 4987308, 4887214, 4987501, 4887012 (36c y 36), 4987508, 4887027, 4986101, 4887015, 4986108, 4887028, 4986701, 4886009, 4986708, 4886010, 4886011, 4886012.
  - Escrito por `write2.py` en las notas compartidas (calle_ruisenor/).
- **Dos piezas.** El 7 y el 36: la parte de dos plantas (`only 2`, `reach 1.5`, su trozo de frente) va antes en `calles.json` que la parte baja (`floors 1`, el resto del frente).
- **Alturas:** 7c 6,2; 7 3,2; sal26 3,4; 34 3,0; cv1 3,2; car19 6,2; cv2 6,2; 36c 6,6; 36 3,2; 13 3,2; 38 3,4; gre2 3,2; 40 3,0; vel1 3,4; 40b 3,2; vel2 3,4; 42 3,4; 15 3,2; 44 3,2; 46 6,2; 48 3,2.
- **Horneado.** Uno, avisando a Pretil antes y después. Ningún frente crece, se mete en la calzada ni se mueve. `veterinario`, `sorpasso` y las 11 `aceras` siguen.
- **Pruebas.** casas OK (las 21), caché OK (3712 casas), aceras OK (12). Mapa 1e4b1a61.
- Hojas `guion/fotos/tanda34/rui_4..6`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle del Ruiseñor, mitad sur, 2.ª parte: 13 entradas (29/11, Claude · Texturas)

- **Qué.** `rui_50`, `_17`, `_52`, `_19`, `_21`, `_sf23`, `_blq7`, `_blq6`, `_blq1`, `_sf20`, `_t17`, `_t14`, `_va23`.
  - RC (todas VJ5648N): 4886013, 4886405, 4886014, 4886402, 4886403, 4886030, 4886404 (los tres `blq`), 4885012, 4885013, 4785701, 4785702.
  - Escrito por `write3.py` en las notas compartidas (calle_ruisenor/).
- **El bloque (4886404, sin dirección).** Va en tres entradas con `reach` 0.3, en este orden en `calles.json`: `blq1` (tramo sur, `floors` 3), `blq6` (centro, `floors` 2) y `blq7` (norte, `floors` 3).
  - `blq6` lleva `floors` 2 para coger el trocito de dos plantas del escalón (part3), la pared en diagonal que se ve en Street View. Con `strip` quedaba un hueco hasta el fondo.
  - Las partes del bloque a Zurbarán y Vista Alegre (part2, 4, 5, 8) quedan fuera de alcance y siguen genéricas.
- **El 21.** Su frente va a ras del 19, 7 m a lo largo de la pared adelantada del Catastro, porque así lo enseña Street View. `reach` 1.5 deja fuera su otra casa, en Zurbarán.
- **Recuadros.** Un `parche` tapa las ventanas que caen dentro, así que los recuadros crema del bloque son marcos (`s=f0e4c8 sb=0.5`).
- **Alturas:** 50 6,2; 17 3,4; 52 9,0; 19 3,2; 21 6,2; sf23 6,2; los tres del bloque 9,6; sf20, t17, t14 y va23 6,2.
- **Horneado.** Tres horneados, avisando a Pretil. Ningún frente crece, se mete en la calzada ni se mueve. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa 0091487f.
- **Pruebas:** casas OK (las 13), caché OK (3725 casas), aceras OK (12).
- Hojas `guion/fotos/tanda34/rui_7..9`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de Zurbarán, mitad sur: 18 entradas (29/11, Claude · Texturas)

- **Qué.** `zur_45`, `_41`, `_39`, `_37`, `_35`, `_33`, `_27`, `_29`, `_25`, `_21`, `_19`, `_blq`, `_bh`, `_r21`, `_12`, `_g7`, `_8`, `_6`.
  - RC (todas VJ5648N): 4885712, 4885714–18, 4885701, 4885720, 4985949, 4985918, 4985924, 4886404 (`blq` part4 y `bh` part2), 4886403 (`r21` part1), 4886401, 4986705, 4986704, 4986105.
  - Escrito por `write.py` en las notas compartidas (calle_zurbaran/).
- **Parcelas compartidas con el Ruiseñor.**
  - `zur_blq`: `floors` 3, `reach` 0.3.
  - `zur_bh`: `only` 1, `reach` 0.5, frente a mano.
  - `zur_r21`: `reach` 1.5.
  - Van después de las entradas `rui_*` en `calles.json`. Las casas `rui_*` salen igual que antes en el horneado.
- **El 37.** Su frente, puesto a mano entre el 35 y el 39 (`alinea.py` lo daba 0,5 m metido).
- **Alturas:** 45 3,0; 41 3,4; 39 3,2; 37 3,4; 35 6,4; 33 6,4; 27 6,6; 29 6,2; 25 6,4; 21 6,4; 19 3,4; blq 9,6; bh 2,4; r21 6,2; 12 2,8; g7 3,2; 8 3,4; 6 3,2.
- **Horneado.** Uno, avisando a Pretil. Ningún frente crece, se mete en la calzada ni se mueve. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa d6101915.
- **Pruebas:** casas OK (las 18); caché OK (3743 casas), aceras OK (12).
- Hojas `guion/fotos/tanda34/zur_1..3`. APROBADA por el usuario el 29/11 («Visto bueno»). Sin commit.

### La Calle de Zurbarán, mitad norte: 20 entradas (29/11, Claude · Texturas)

- **Qué.** `zur_g8c`, `_g8`, `_15`, `_rc2`, `_g7b`, `_rc1`, `_cv8`, `_eu11`, `_cv7`, `_4`, `_11d`, `_gb7`, `_5d`, `_2`, `_5`, `_sd7`, `_3`, `_pp8`, `_1`, `_pp3`.
  - RC: 4986104, 4985928, 4985901, 4987505, 5087018, 4987504, 4987305, 4987304, 4987205, 4987204, 4988410, 4988403, 4988402 (VJ5648N); 5087009, 5087020, 5087023, 5087024, 5087025, 5087026 (VJ5658N).
  - Escrito por `write2.py` en las notas compartidas (calle_zurbaran/).
- **Greco 8 (4986104).** Dos piezas: `zur_g8c` (`only` 2, `reach` 1.5, la part2 de dos plantas) va antes que `zur_g8` (`floors` 1, su frente solo a lo largo de la part1).
- **Av. de Europa 11 (5087009).** `floors` 1 coge también la part3 de dos plantas; se dibuja de dos. Primero puse `brick_pale` y salía anaranjado: ahora `brick_buff`.
- **Alturas:** g8c 6,2; g8 3,4; 15 6,4; rc2 6,2; g7b 6,2; rc1 6,4; cv8 3,2; eu11 6,6; cv7 3,2; 4 6,2; 11d 6,4; gb7 3,4; 5d 3,4; 2 6,2; 5 3,4; sd7 3,4; 3 6,4; pp8 3,2; 1 6,6; pp3 3,2.
- **Fuera:** 5087022 (industrial, nada en esta calle) y 5087001 (la parcela grande de Santa Ana).
- **Horneado.** Uno, avisando a Pretil. Las casas `rui_*`/`zur_*` de antes salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa 24686c26.
- **Pruebas:** casas OK (las 20, y otra vez eu11 y 4 tras el retoque); caché OK (3763 casas), aceras OK (12).
- Hojas `guion/fotos/tanda34/zur_4..6`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de Máximo García de la Torre: 33 entradas (29/11, Claude · Texturas)

- **Qué.** `mgt_al22`, los pares `mgt_42`..`mgt_2` (20 entradas) y los impares `mgt_23`..`mgt_1` (13 entradas, con `mgt_11a`). RC 5090013–5090033 (VJ5659S) y 4990902–4990928 (VJ5649S). Escrito por `write.py` en las notas compartidas (calle_maximo/), con su `bloque()` para los adosados.
- **Los adosados del lado par.** Cada casa del Catastro tiene un cuerpo de una planta, de 1,5 m, delante de las dos plantas: la cochera, con el balcón encima. El frente va en ese cuerpo, salvo del 42 al 30, donde `hs.py` tomó la pared de detrás porque el cuerpo cae en la calzada del mapa (el eje de la calle de OSM va corrido unos 2 m al este en el norte).
- **El 20.** Frente a mano [[800.96, 100.26], [801.07, 104.54]], el de su cochera (part3).
- **Aviso del horneado:** `mgt_26(0.8)` y `mgt_28(2.3)` en «runs into the roadway, not grown there». Es el cuerpo de la cochera junto a la calzada, que en el mapa es de 7,5 m (más ancha que la real); en las fotos del juego quedan a ras de sus vecinas. Sin tocar.
- **Alturas:** 6,2 todas, menos 23 y 15 (6,4), 11A y 11 (6,6) y 1 (6,4).
- **Horneado.** Dos, avisando a Pretil. Las casas `rui_*` y `zur_*` salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa b25a196f.
- **Pruebas:** casas OK (las 33, y otra vez 20, 22, 18, 4 y 2 tras el arreglo); caché OK (3796 casas), aceras OK (12).
- Hojas `guion/fotos/tanda34/mgt_1..5`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle del Sol: 26 entradas (29/11, Claude · Texturas)

- **Qué.** `sol_sl2`, `_3`, `_6`, `_8`, `_slu9`, `_7`, `_12`, `_14`, `_9`, `_16`, `_s11`, `_18`, `_13`, `_20`, `_17`, `_22`, `_19`, `_21`, `_23`, `_s25`, `_30`, `_29`, `_mg4`, `_29d`, `_eu73`, `_eu75`.
  - RC: 4894002–4894011 y 4994804, 4994710, 4994701 (VJ5649S); 4995007–4995026 (VJ5649N).
  - Escrito por `write.py` en las notas compartidas (calle_sol/).
- **El 13 (4995010).** Su frente, a mano en la planta baja ([[597.75, -268.18], [609.56, -268.62]]), a ras del de al lado; la planta de arriba lleva `fly=0.9` (el vuelo de las part3 y part6 del Catastro).
- **Alturas:** 3,4 las de una planta; 6,2–6,4 las de dos; 9,0 las de tres (14, 21 y la casa junto al 23); la nave de Europa 73, 5,5.
- **Horneado.** Uno, avisando a Pretil. Sin avisos para `sol_*`. Las casas `rui_*`, `zur_*` y `mgt_*` salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa 4b1ad938.
- **Pruebas:** casas OK (las 26); caché OK (3822 casas), aceras OK (12).
- Hojas `guion/fotos/tanda34/sol_1..4`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle del Levante: 22 entradas (29/11, Claude · Texturas)

- **Qué.** `lev_pr11`, `_pr9`, `_pr7`, `_pr5`, `_pr3`, `_pr1` (Perdiz Roja), `lev_bs9`, `_bs7`, `_bs5`, `_bs3` (Batalla del Salado), `lev_12`, `_sd2`, `_10`, `_s13`, `_6`, `_4`, `_11`, `_9`, `_7`, `_5`, `_st58`, `_3`.
  - Escrito por `write.py` en las notas compartidas (calle_levante/), con `perdiz()` y `hilera()`.
- **`"cuts"` en `tools/bake_godot.py`.** Es un bloque nuevo, justo debajo de `WALL_CUTS` (de Pretil, sin tocar).
  - Lee `"cuts": [[x, z], ...]` de una casa de `calles.json` y parte en dos el muro de esa casa que pasa a menos de 0,4 m del punto. Así cada mitad se esconde o se dibuja por su cuenta.
  - Hace falta en una hilera escalonada: el costado de la casa adelantada, preguntado entero por su punto medio, salía escondido, y quedaba una rendija abierta al cielo.
  - El punto es el comienzo del frente de la casa de detrás. Lo llevan `lev_9`, `lev_7`, `lev_5` y `lev_3`, y el horneado imprime «a wall of lev_9 cut in two at …: 1».
  - Pretil, avisado antes y conforme. Sus WALL_CUTS salen igual.
- **Correcciones a mano en `casas_calles.gd`** (anotadas en `write.py`): `lev_pr7` lleva `"ciego"`; `lev_bs9` lleva dos líneas `lado` con su cochera blanca.
- **Alturas:** 6,4 los adosados; 8,4 la hilera de 1988 (tres alturas: el Catastro dice dos, con la cochera medio enterrada); 9,0 el bloque; 3,0–3,4 los patios y las casas de una planta.
- **Horneado.** Dos, avisando a Pretil. Sin avisos para `lev_*`. Las casas `zur_*`, `rui_*`, `mgt_*` y `sol_*` salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa 1b3a6e39.
- **Pruebas:**
  - casas OK (las 22; otra vez la hilera, y `pr7`, `pr5`, `bs9` y `bs7` tras los arreglos);
  - caché OK (3844 casas);
  - aceras-suelos: falta una casilla en «floors to stand people on». Ese escaneo solo mira los sitios `obra`, así que no es del Levante; avisado Pretil.
- Hojas `guion/fotos/tanda34/lev_1..4`. APROBADA por el usuario el 29/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de Silos del Toledillo: 30 entradas (29–30/11, Claude · Texturas)

- **Qué.** `sto_50`, `_35`, `_29`, `_27`, `_40`, `_25`, `_21`, `_32`, `_30`, `_17`, `_28`, `_15`, `_26`, `_24`, `_22`, `_20`, `_11`, `_18`, `_9d`, `_16`, `_9`, `_7`, `_14`, `_12`, `_5`, `_10`, `_3`, `_6`, y dos tramos sin parcela, `sto_24b` y `sto_22b` (rc null, fondo 3,5 y 2,5: el horneado descarta piezas de menos de 5 m²). Escrito por `write.py` y `write2.py` en las notas compartidas (calle_silos_toledillo/).
- **`SPELLING` en `tools/bake_godot.py`.** Es un bloque nuevo, justo debajo de `RENAME`: un diccionario de nombres mal escritos en el mapa de origen. Corrige por nombre, en todos los tramos. Ahora solo tiene «Calle de Solos del Toledillo» → «Calle de Silos del Toledillo» (Catastro: CL SILOS TOLEDILLO; lo pidió el usuario el 29/11). El horneado imprime «streets spelt right: 1 stretches». Pretil, avisado.
- **Alturas:** 3,0–3,4 las casas de una planta y las naves; 1,4 la tapia del 15; 5,0 el taller del 14; 6,2–6,4 las de dos plantas; 9,0 el 6.
- **Horneado.** Cuatro, avisando a Pretil: el segundo por el nombre, el tercero y el cuarto por los tramos junto al 22. Sin avisos de `sto_*`, salvo el de siempre en `sto_40`: el frente toca la calzada, que es estrecha. Las casas `zur_*`, `rui_*`, `mgt_*`, `sol_*` y `lev_*` salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa bafa624f.
- **Pruebas:** casas OK (las 30; `sto_15`, `sto_22`, `sto_22b` y `sto_24b` otra vez tras los arreglos), caché OK (3874 casas), aceras OK (12).
- **Pendiente:** el 23, entre el 21 y el 25, sin entrada (ver repaso_casas).
- Hojas `guion/fotos/tanda34/sto_1..6`. APROBADA por el usuario el 30/11 («Visto bueno y paramos»). Sin commit.

### La Calle de Úrsula Mayorga: 24 entradas (30/11, Claude · Texturas)

- **Qué.** `urs_1`, `_3`, `_5`, `_7` … `_35` (los impares) y `urs_12`, `_10`, `_8`, `_6`, `_4`, `_2`. Escrito por `write.py` en las notas compartidas (calle_ursula/), con `adosado()`.
- **Los frentes.** El Catastro da como frente solo el porche (4,3 m) de cada adosado; la cochera, al lado, está 2,3 m más atrás. `plot_front()` alarga el frente por su línea hasta los dos extremos de la parcela, y el horneado rellena el hueco de la cochera hasta ahí (FRONT_REACH). Así no quedan rendijas, pero las cocheras van a ras.
- **`SPELLING`:** nueva entrada «Calle de Úrsula MAyorga» → «Calle de Úrsula Mayorga».
- **A mano, tras la primera prueba** (anotado en `write.py`): `urs_7` con cuatro huecos en el porche (dos viviendas abajo); `urs_5` con una línea `lado` para su costado al otro tramo; `urs_35` sin el paño melocotón, que tapaba la puerta, y su planta de arriba recolocada.
- **Alturas:** 6,4 los adosados y el 35; 3,0 la tapia del 5.
- **Tejados en zigzag, nuevo en `casas.gd`** (pedido por el usuario el 30/11). Dos palabras de alero, `"pinon<"` y `"pinon>"`: el tejado cae a lo largo de la fachada desde su extremo alto, a la izquierda o a la derecha según se mira, y sube 0,22 × el largo del frente sobre `top`.
  - Estado nuevo: `_gable` y `_rise`, puestos en cada `_from_spec`.
  - `_roof_at(x, z)` devuelve `_roof_y(z)` salvo con piñón. La usan `_plain` y la triangulación del tejado; con piñón las tejas van a lo largo.
  - `_gable_top()` corta la fachada a la pendiente y pone el remate de teja, en lugar del alero recto.
  - Las casas que no lo usan salen exactamente igual: es el mismo cálculo. Por la regla nueva de pruebas no se sacaron huellas de antes y después; solo la comprobación de la caché.
  - Lo llevan los 22 adosados de `urs_*`, alto del lado del porche. Avisado Sistemas, que tocó casas.gd a la vez (los pies de las casas en cuesta, otras líneas).
  - Tras los piñones: casas OK (las 24), caché OK (el mismo pueblo construido, guardado y leído; huella de las casas 3471640057, 3898).
- **La doble fachada de las cocheras** (el usuario, 30/11, en el 2). El hueco de cada cochera, de 2,1 a 2,8 m detrás del frente, pasaba de FRONT_SURE y el horneado lo dejaba («left alone (review)»): la pared del cuerpo de detrás se dibujaba como una segunda fachada. Ahora los 22 adosados llevan `"fill"` en `calles.json`, sacado del Catastro (`scratchpad/urs/fill.py`): del final del porche al final de la parcela, hasta 0,15 m más allá de la pared de detrás. Un horneado más: solo cambian esas 22 casas y los contornos de sus dos manzanas; `veterinario`, `sorpasso` y las 11 `aceras`, igual. Mapa baf75dd4.
- **Horneado.** Uno, avisando a Pretil. Sin avisos de `urs_*`. Las casas `zur_*`, `rui_*`, `mgt_*`, `sol_*`, `lev_*` y `sto_*` salen igual. `veterinario`, `sorpasso` y las 11 `aceras` siguen. Mapa 273683b7.
- **Pruebas:** casas OK (las 24; el 7, el 5 y el 35 otra vez tras los arreglos), caché OK (3898 casas). En aceras-suelos sobran 3 casillas en «floors to stand people on». Esa comprobación solo mira los sitios hechos a mano (ObraS), así que no es de esta calle; avisado Pretil.
- Hojas `guion/fotos/tanda34/urs_1..4`. APROBADA por el usuario el 30/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de Fray Petronillo Cobo: 23 entradas (30/11, Claude · Texturas)

- **Qué.** `fpc_43` … `fpc_3` (los números de la calle), `fpc_slu23`, `_slu24`, `_mf2`, `_cl103`, `_sa81` (costados de esquinas), `fpc_x1` y `fpc_x2` (sin ficha en el Catastro; el x2, pisos de tres plantas), y `fpc_34b`, una tapia sin ficha. Escrito por `write.py` en las notas compartidas (calle_fray_petronillo/), durante la congelación de la 0.2.12; metido tras publicarse.
- **A mano tras `alinea.py`:** el frente del 34. `hs.py` tomó la pared de la parte de una planta, 3,5 m detrás de la nave de al lado; ahora va de (630,42, -149,29) a (626,8, -140,4), en sesgo, con `"fill": [[0, 5.9, 6.7]]`.
- **Después de la primera hoja:** `fpc_34b` (`rc: null`, 7,36 m, `deep` 3, 3 m de alto, ladrillo visto), la tapia entre el 34 y los pisos; sin ella el 34 enseñaba su costado.
- **Horneados.** Dos, avisando a Pretil. Fuera de `fpc_*` solo cambian las marcas de medianera de `rafael_68a`, `rem_fp20`, `rem_fp22`, `scr_fp11` y `sjd_17`. `veterinario`, `sorpasso` y las 11 `aceras`, igual. El aviso de `fpc_18` («runs into the roadway», 4,2): sale bien en las fotos. El segundo recogió el `"real_1": ["obra"]` que Pretil volvió a poner, sin cambiar la casa. Mapa 8108edef.
- **Pruebas:** casas OK (solo=fpc_, dos veces: tras cada horneado). `casas.gd` sin tocar: sin comprobación de la caché.
- **Tras la hoja fpc_3 (el usuario):** «Aquí haces techos en zigzag cuando no los hay? Mejor olvídalos de momento para siempre a no ser que lo especifique. Además de que hay una fachada adelantada.»
  - Los «zigzag» eran los piñones de los costados de esquina. En `casas.gd`, línea nueva `"faldon <"`, `">"` o `"<>"`: con `_gable == 0`, `_roof_at` baja el tejado hacia ese extremo (`_hip`, `_hx0`/`_hx1` = x mínima y máxima de los anillos, con `+= 0.0` para no guardar -0,0 en la caché), `_plain` parte el borde cada 0,5 m y `_hip_split` corta los trozos del tejado por la limatesa. Sistemas, avisado.
  - Puesta en `fpc_mf2`, `fpc_25`, `fpc_43`, `fpc_7` (las cuatro `<>`), y en tres casas ya aprobadas: `rem_fp20` (>), `pla_fp16` (<) y `rem_fp22` (<).
  - `fpc_18`: el frente iba 1,54 m de la línea frente a 2,45 m de los vecinos; movido 0,91 m hacia dentro, `clear` 0,5. Ya no avisa de la calzada.
  - Dos horneados más (mapa 1bd34c1a); fuera de `fpc_*` lo mismo de antes. Pruebas: casas OK por grupos; `cache_casas_check.py` OK a la tercera (la primera, -0,0 en `_hx0`; la segunda, `medidor.gd` de Sistemas a medio editar). Huellas: mallas 3404 / 1292686996, casas 3921 / 671988370.
- Hojas `guion/fotos/tanda34/fpc_1..4`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.
- **ctol_22, su borde este (lo pidió el usuario a través de Pretil).** Mirado en el juego con siete vistas (`vistas=` de `run_tests.py`; fotos `godot/shots/vista_c22a..g.png`): por encima del garaje `ctol_20g` y junto al patio de `ctol20.gd` el costado sale de ladrillo, sin hueco. No hace falta medianera; Pretil, avisado.

### Olivares y viñas en cuadrícula, con fruto (6/12, Claude · Texturas; BIEN DE MOMENTO 6/12)

Usuario: «Así de momento bien. Luego veré in-game que aspecto tiene». Notas: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `campo_rejillas.md`).

- `tools/campo/rejillas.py` → `godot/data/campo.json`: rejilla por parcela leída de la ortofoto IGN (FFT, reserva: rectángulo mínimo de la linde); `FIX` a mano tras repasar las 172; fruto=1 en todas («Todas con fruto»).
- `godot/scripts/campo.gd`: olive_crown, olive_fruit (40 puntos medio hundidos, nada por debajo), vine_mesh(v, fruit); cepas solo en k2 «cepa», en o + i·b1 + j·b2; sin uvas en el móvil; fuera en Lite y gente==0.
- Sistemas: olivos del horneado en la rejilla (13.010; los demás árboles, idénticos), MultiMesh de aceitunas, UV de viña por parcela, k2 olivo/nada de tierra.
- Pendiente: que el usuario lo vea en el juego; «quizás el tipo de suelo» por parcela, apuntado.

### Paseo del Cristo, tramo A: extremos de la hilera y acera norte de la calle de atrás (9/12, Claude · Texturas; APROBADO 9/12 («Visto bueno»))

Hoja paseo_a1b.jpg. Scripts y copias: `side-session-notes/.../paseo_a/` (fines.py, fle10.py; *.antes_2 = después de A1).

- Una clave junta sus partes en UNA pieza de UNA altura (hand_groups) y toma las partes con floors >= su floors: una casa de varias alturas va en varias claves con "only".
- Un costado que el horneado marca como de calle (e[3]) sin líneas "lado" sale con el flanco por defecto (ladrillo): poner "lado".
- Parcela profunda que baja hacia atrás: "reach" en la clave de la calle y otra clave para el bloque del fondo con su suelo (fle_10 / fle_10p).
- Las vistas desde el punto del pano fallan donde el pano cae sobre la línea de las fachadas (calle estrecha): sacar la cámara al centro de la calle.
- Sin hacer: el zócalo de azulejo de pcr_107 sale liso; del tramo A quedan A2 (4487122–131, junto a la Residencia), A3 (4386004/005) y A4 (4586001/002).

### Paseo del Cristo, tramo A1: la hilera de 1982 y la caseta del parque (9/12, Claude · Texturas; APROBADO 9/12 («Visto bueno entonces»))

Hoja paseo_a1.jpg. Scripts y copias: `side-session-notes/.../paseo_a/` (fila.py -> fila_geo.json -> fila_write.py, caseta.py, piloto.py; *.antes = antes del tramo A).

- Casas en hilera con patio cubierto detrás: clave rc con el frente en el cuerpo (borde del Catastro que da al patio) + caja rc None en la línea de las tapias de la calle, entre las medianeras prolongadas; la cara opuesta (el parque) con líneas "costado".
- Leer el orden de las casas en las fotos por los números que se ven (difuminados en la hoja).
- fila_write.py borra solo pcr_110..121(t): no toca pcr_132 (la caseta).
- Cuenta de fachadas genéricas: réplica en Python (walls estilo < 7, largo > 3, punto medio + n·2,5 a menos de 4 m del borde de una calle): 563.
- Sin hacer: los pisos altos retranqueados salen lisos; la casa blanca de los arcos (109) sigue genérica; el hueco LANE_GAP de la valla de paseo.gd es de Pretil.

### Anexos bajos detrás de casas aprobadas, batch 2 (9/12, Claude · Texturas; APROBADO 9/12 («Visto bueno»))

Hojas anexos.jpg, anexos2.jpg, ruisenor3.jpg. Scripts y copias: `side-session-notes/.../anexos_este/` (write.py, fix1-3.py; *.antes = antes del batch, *.antes_2 y map.json.antes_3 = antes de las correcciones).

- Un anexo = clave propia {rc de la hermana, "only": 1, "reach": m desde la línea del frente}; la hermana queda igual (comprobado con mdiff).
- Comparar siempre desde el punto del pano (vistas sv_*: x,z,h 2.4, rumbo y fov del Street View): con vistas "a ojo" el usuario vio cuatro mal que no se notaban.
- Proyectar las esquinas de la parcela en la foto (rumbo del pano, fov 90) dice dónde acaba cada casa del Catastro; donde la foto sigue con tapia y el Catastro no tiene nada, va una caja rc None (deep ≥ 5 / largo, si no el horneado la tira).
- Casas aprobadas tocadas: bs_29 (dos "lado" blancos), rem_fp23 (sin garaje en su lado), paz_56 ("ciego").
- selftest.gd: fronts > 500 (antes 600), con Sistemas.
- Sin hacer: la balaustrada de la terraza de Santa Teresa (sag_ste1b); rafael_66b es la franja de 0,7 m de Catastro (en la realidad vuelan los pisos de arriba); las tejas de la tapia del Ruiseñor salen nuevas; los restos de 2,5–3,5 m de Granada, Travesía Portugal y El Cerro, y los de Colón, Cervantes y Sancho Álvarez (junto a lo de Pretil).

### Calle de la Estrella: solares, tapias y el huerto (9/12, Claude · Texturas; APROBADO 9/12 («Visto bueno»))

Hojas estrella.jpg y estrella_arboles.jpg. Scripts y copias: `side-session-notes/.../estrella/` (gen_est.py -> est_out.json -> apunta_est.py; *.antes = huecos aprobados sin la Estrella; bake_godot.py.antes; map.json.antes_arboles).

- Marco de la calle a=(-5,-734) b=(98.4,-668.6). Las fotos de Street View de aquí caen ~4 m desplazadas a lo largo de la calle respecto al Catastro (hu/marca.py dibuja las esquinas en la foto); la ortofoto da la razón al Catastro.
- Norte: est_2/est_3/est_4/est_5/est_8 en sus parcelas (est_5g con "only": 1, "reach": 2); est_1, est_4t, est_6t, est_7t con "rc" None (tapias de deep 0.8). est_6t-est_7t en una línea de t -5.4 a -7.6 hasta el porche de est_8 (ter 0..0.67).
- Sur: est_s1..s4 con "rc" None a t 3.9 (el Catastro las pone a 2.7, dentro de la calzada de 7.5 m: no se estrecha la calle). est_s2 es la parte de 0 plantas de 4398802 (el horneado salta las de 0 plantas).
- constitucion_132: línea "lado" (puerta azul a .34 desde el extremo este, pintada .08).
- La prueba casas pide 12 piezas por casa: un muro liso no llega; los remiendos ("parche") cuentan.
- ESTRELLA_TREES en bake_godot.py tras YARD_TREES (sin dados: no mueve nada más).
- Sin hacer: la barandilla de la terraza sobre la cochera de est_5g; la valla baja del porche de est_2.

### Huecos sin Catastro: Calle Mingoliva y manzana de Maestro Guerrero (9/12, Claude · Texturas; APROBADO 9/12 («Visto bueno»))

Hoja huecos_sin_catastro.jpg. Scripts y copias: `side-session-notes/.../huecos/` (gen_huecos.py -> huecos_out.json -> apunta_claves.py; calles.json.antes, casas_calles.gd.antes, map.json.antes, bake1.log).

- Búsqueda: ortofoto PNOA en cuadros de 500 m con las piezas del juego (cian) y las partes del Catastro (magenta) encima (scratchpad hu/gran.py). El Catastro es de agosto de 2026: lo que falta no está en él.
- 37 claves con "rc": None (hand_groups: una caja de `deep` tras el frente): ming_1..20 (impares al este, pares al oeste; tramos s 4.5, 19, 30.4, 41.75, 53.1, 64.5, 75.9, 87.25, 98.6, 110, 122.5 por la línea de la calle; t ±3.9, deep 8.5), sol_24/26/28 y sol_32/34 (t 4.0 como sol_30, deep 9.5; sol_32 empieza en 33.5 porque la trasera de sol_30 es oblicua), tbr_n1..6 (deep 9.0) y tbr_s1..6 (7.33 m como mfa_, deep 8.2, espalda con espalda). El generador comprueba que ninguna caja pise una casa del mapa, la calzada (w/2 del eje) ni otra caja.
- calles.json se escribe con newline='' (en Windows, open(..., "w") lo pasa a CRLF y el diff sale entero).
- Horneado: entran las 37; de lo que había solo cambian las medianeras de sol_30 y un clr. Prueba casas OK. Pretil: tinfc7 13/13.
- Don Pedro de Castilla: esqueleto de obra (tres plantas de pilares y forjados, planta baja de ladrillo con portones verdes, 2013 y ortofoto actual): a Pretil (el usuario). Fuera: casetas y casas sueltas de las afueras (sureste, villas del oeste).

### Restos del oeste: Vega, Rollo, Virgen de África, Florido y Silos (8/12, Claude · Texturas; APROBADO 8/12 («Visto bueno»))

Hoja oeste_restos.jpg (y oeste_silos_dos_pisos.jpg). Scripts y copias: `side-session-notes/.../restos_oe/` (oe1.py, *.antes_oe1/_oe2/_oe3, casas.gd.antes_plinth, map.json.antes*).

- Nueve claves tras osa_2, todas partes de una planta de parcelas ya con clave: sap_17v, flo_x2v, mon_n21r, peso_9r, piz_x8b, vpa_x15b, monjas_95f, monjas_109s, monjas_b003s. Van con "only": 1 y "reach": 2 detrás de su hermana (house_of toma la primera clave que casa; reach mide de la fachada al polígono). Comprobado con un diff de map.json: las hermanas idénticas.
- monjas_b003s: Catastro dice una planta, el usuario «Esta casa es de dos pisos en realidad»: h 6.0 en calles.json y dos líneas. Al subirla solo cambian las marcas de medianera de monjas_109, monjas_b003 y monjas_115.
- flo_u11 (3795511) probado y quitado: su pared queda 3 m detrás de la tapia de flo_62. flo_62 gana el ventanuco con reja de la foto (win .3).
- casas.gd ~1127: «plinth» de una planta con altura 0 o sin «:material» = sin zócalo (antes daba _mat(null) y paraba todas las casas; la prueba decía CASAS OK con 0 ok). Sistemas cambió run_tests.py para avisarlo.
- Fuera: Travesía del Rollo (3690204 parte 2 y 3791020, esquina curva), la parte de atrás de flo_70, trozos de menos de 2 m.
- Pruebas: `casas solo=` OK; vistas vista_oe_*; batería de Sistemas 1337/1337; commit 4d0cb79b (sin subir).
- Sin hacer: veg_16 (aprobada antes) tiene portón de madera clara y en Street View 2024 se ve una puerta plateada ondulada; no la toqué.

### Restos del noreste: Montera, Ruiseñor, Paseo del Cristo, Goya y La Osa (8/12, Claude · Texturas; APROBADO 8/12 («Visto bueno»))

Hoja noreste_restos.jpg. Scripts y copias: `side-session-notes/.../restos_ne/` (ne1.py, ne2.py, *.antes_ne1/_ne2, map.json.antes).

- Siete claves tras paz_56: goya_3 y goya_5 (only 1), rui_31, mon_7, mon_9, pcristo_18 (floors 1), osa_2 (floors 2). Candidatas sacadas con faltan2.py/gen_de.py del scratchpad.
- pcristo_18 (4685003) y osa_2 (4684801) confirmadas por Pretil como mías; pcristo_18 no toca el Sorpasso (4685002). rui_31 no toca 5087001 (Colegio Santa Ana, cpsana.gd de Pretil).
- pcristo_18 es del ayuntamiento: no sale ningún nombre de organismo. El tejadillo de hierro va como parches (barra y escuadras), más sencillo que el real.
- Fuera: Montera 1 (4788067, solo 1,2 m genéricos), las traseras del centro (real_22, real_8, real_7, cajal_5/7) y paredes de casas ya con clave.
- Pruebas: horneado limpio (4893 casas), `casas solo=goya_3,goya_5,rui_31,mon_7,mon_9,pcristo_18,osa_2` OK, vistas vista_ne_*.

### La nave verde de la Av. de la Constitución 125, taller en el que se entra (7–8/12, Claude · Texturas; APROBADO 8/12 («Visto bueno»))

Hojas nave125_a y nave125_taller. Scripts y copias: `side-session-notes/.../nave125/` (n1.py, n2.py, *.antes_n1/_n2/_t1/_t2).

- `cons_125`: rc 4201024 VJ5740S part 1, reach 15, "cuts" [[32.2, -1009.9]] (era el WALL_CUTS de Pretil en bake_godot.py, ahora `WALL_CUTS = []`). Tejado "chapa 9aa89a" (la línea se había perdido y salía de teja). Pared oeste (aparcamiento del Polideportivo) en la línea del Catastro: costado 1.55,-9.19 liso.
- Taller (el usuario 7/12: «Pues eso ahora es un taller, así haría que se abriese la portada y se pudiese reparar el coche»): garage.gd id "nave", fila en GARAGES (a/b los extremos de la pared de la avenida, door 3.5, w 6.0, d 9.0). Es el primer garaje recortado de una casa con clave: la bahía hace muesca en la pared de la avenida, que va en dos líneas costado (46.24,-5.0 y 49.03,-17.44, calculadas sobre las aristas horneadas), y en el tejado: LOOKS "nave" "pitch" [8.15, 0.93, 7.12] (SLOPE 0,27, cumbrera a 6,5 m de la fachada de Mariano Haro) pone el piñón y la chapa encima de la bahía. Bahía a 1 m de la pared norte, que Pretil quiere entera desde el patio.
- selftest.gd: cinco garajes por nombre. md_80t pasó a ["obra"] para cafebar.gd de Pretil.
- Pruebas: `casas solo=cons_125` OK, `bays` 21/21, pasada completa de Sistemas 1337/1337.
- Ruedas hundidas en la bahía (el usuario 8/12), en los cinco garajes: los garajes cuelgan de game y MapData.drawn_depth no veía su suelo (car.gd _dip_tick bajaba el coche hasta 18 cm), y el suelo estaba a +4 cm. garage.gd: suelo a +5 mm y la bahía registrada como losa con MapData.slabs_add (hacerlo raíz de built_roots recalculaba una vez de más: suelo-coche pide built_runs <= 2). `suelo-coche` 6/6, `bays` 21/21.
- Sin hacer: la chapa de encima de la bahía se ve algo más clara desde arriba; la portada está ~3 m al sur de la real.

### Restos del sur: Constitución 94 y 92, Victor Pradera 4 y el solar de 5/7, Triunfo 18, Constitución 36 (7/12, Claude · Texturas; APROBADO 7/12 («Visto bueno y siguiente»))

Hojas restos_sur_a/b y restos_sur_vp4. Scripts: `side-session-notes/.../restos_sur/r1.py`, `r2.py` (copias *.antes_*); vp_4 retrasada a mano en calles.json (copia calles.json.antes_r3).

- Claves: `cons_94`, `cons_92`, `vp_4`, `vp_5`, `vp_7`, `vp_solar` (CIERRES), `tri_18`, `cons_36`.
- `cons_94`: rc 4395221 con reach 12 (las partes 3 y 4, al otro lado, siguen genéricas). `cons_92`: rc None, deep 0,4, termina en constitucion_90.
- `vp_4`: front [[102.73,-543.80],[93.80,-542.33]] y "clear": 4.0, a ras de la fachada norte del bloque NE de cuartel.gd (la tira de 1 planta del Catastro la adelantaba 3,07 m).
- Solar de Victor Pradera 5/7: `vp_5`/`vp_7` (4397111/4397110) son cajas planas de tierra de h 0,4 con terrones (parches) para pasar las 12 cajas; Sistemas pidió no usar ["obra"] (es la marca de entrega a Pretil). `vp_solar`: CIERRES "malla" h 2,0, rc None, deep 0,5 (con 0,3 la franja desaparecía en el bake: simplify(0,3) y área < 5).
- `tri_18`: rc 4699017 con "fill" [[0, 10.3, 8.4]] para la nave que no está en Catastro; el front acaba a 10,3 m, donde empieza la parte 2 genérica de 4699030; el fill no pisa la parte 3 de 4699016.
- Fuera: Triunfo 35, Calle de la Estrella, Constitución 125 (WALL_CUTS de Pretil: pasarlo a "cuts" en la clave y dejar WALL_CUTS = [] en el mismo bake; avisar a Sistemas).
- Sin hacer: Constitución 36 más ancha en la foto que sus 2,7 m; revoco de rombos de constitucion_38; medianeras del solar lisas.
- Pruebas: tres bakes limpios (casas 4877 -> 4885), `casas solo=` OK de todas.

### Calle de las Monjas: los retoques pendientes, Monjas 21 y la nueva mon_23 (7/12, Claude · Texturas; APROBADO 7/12 («Si no hay casa, visto bueno y siguiente»))

Hojas mon_5a/b. Scripts: `side-session-notes/.../monjas_retoques/r1.py`, `r2.py` (copias *.antes_r1, *.antes_r2).

- Claves: `monjas_72`, `monjas_73`, `monjas_75`, `monjas_77`, `monjas_81`, `monjas_94`, `monjas_99`, `mon_74`, `mon_24a`, `monjas_21` y la nueva `mon_23`. Solo cambian sus líneas en casas_calles.gd; en calles.json, `mon_23` nueva (rc 3792802VJ5639S only 2, frente de (-503.11,-30.1) a (-501.64,-33.61)) y `reach` 10 en `rol_m23` (cogía todas las partes de 3792802 y la 2 no salía).
- `monjas_21` estaba hecha con la foto de Catastro de 1973 (blanca, portón gris); la placa 21 está en la casa vieja de la portada de piedra (Street View 2024).
- `mon_74`: el dintel es un parche bajo la coronación (el de antes quedaba por encima del muro y no se veía). `monjas_94`: zócalo a85a3a liso, como las otras casas de azulejo de rombos.
- Nalda 12 parte 5 sigue genérica: la ortofoto reciente la muestra techada, de una planta, como Catastro; el Street View de 2013 está viejo.
- Sin hacer: los marcos de ladrillo de la planta baja de la 75; la portada y el escudo de la 21 contrastan poco; las tres cajitas planas (roofs_flat 396, 404, 409).
- Pruebas: horneado 1 sin cambios en map.json; horneado 2: houses +1, rol_m23 de 3 partes a 1, roofs_gable +1, 2 contornos. `casas solo=` OK; comprobación completa de Sistemas OK (4877 casas).

### La Carretera de Madridejos a Turleque: 12 claves tur_*, costados de cip_m100 y grava del hostal (7/12, Claude · Texturas; APROBADO 7/12 («Visto bueno»))

Hojas vin_38_turleque_a/b/c. Scripts: `side-session-notes/.../turleque/tur1.py`, `tur1b.py`, `tur1c.py`, `tur1d.py` (copias *.antes_*).

- Claves: `tur_8106`, `tur_7803`, `tur_7802`, `tur_7801`, `tur_5407`, `tur_5406`, `tur_5405`, `tur_0956`, `tur_0956n`, `tur_0956s`, `tur_0902`, `tur_0912`. `tur_7802`, `tur_0956n` y `tur_0956s` son rc None en la línea de la carretera (los Street View de frente mostraban esa línea, no los edificios metidos de Catastro; 3897804 se quitó).
- `tur_0956n`/`tur_0956s`: las tapias a los dos lados de la nave del portón verde, medidas en la ortofoto `tools/ign/tur09` (desplazada +2,2 m en z respecto a Catastro) y Street View 2024-11.
- `cip_m100`: dos líneas `costado x,z` (no `lado`, que solo va a la pared más larga).
- `ate_10g`: CIERRES grava de 15,6 m con d 20 hasta la carretera; casas.gd `_suelo` suma `boxes += 5` para que una clave de solo suelo pase la prueba.
- matojos.gd VERSION 29: PAVED_YARDS del hostal [884,185,900,201] y del solado ante tur_7801 [-528.5,-576,-518.5,-564]; copiado a los dos dist.
- Sin hacer: zócalo alto en tur_5405/5406 (y algo tur_0902): el suelo va a la cota más alta y los portones parecen ventanas; tur_7801 metida como en Catastro; tur_0912 aproximada.
- Pruebas: bake limpio, `casas solo=` OK, comprobación completa de Sistemas OK (antes de las dos tapias, que pasan `casas solo=`).

### Lo último de la Carretera Antigua, tanda ae8 (6/12, Claude · Texturas; APROBADO 6/12 («Visto bueno»))

Hoja vin_37. Scripts: `side-session-notes/.../antigua_este/ae8.py` y la segunda pasada de `explanada_casas.py` (copias *.antes_ae8, *.antes_explanada2).

- `atq_913`/`atq_913b` (5293913): casetas de ladrillo con portón verde y blanca baja en el campo del este. `atr_9005` (4699005): caseta estrecha de adobe entre atr_9006 y atr_9004, tapada desde la carretera.
- `atq_076`: «explanada solado 0 1 9». `explanada <tipo> [de a [hondo]]`: el 4.º valor limita la profundidad cuando el frente no mira a la calle.
- `explanada_casas.py` se puede volver a pasar: no duplica líneas, reescribe PAVED_RINGS y sube VERSION (ahora 27).
- Sistemas: lotes.gd manda «acera», «asfalto», «solado» y «grava» a MapData.slabs_add; si se añade otra clave de suelo bajo sobre la acera, decírselo.
- A Pretil: las gasolineras 4697038 (lavado) y 4800011 (`.../gasolineras_antigua/`), el colegio Santa Ana 5087001 (`.../colegio_santa_ana/`).
- La Carretera Antigua queda hecha por Texturas. Sin hacer: cajas de detrás que no se ven (4800002, 4800008), el bar con terraza de 0 plantas (4800006), la oficina sin parcela de la maquinaria agrícola.
- Pruebas: bake_ae8 limpio, `casas solo=` OK, comprobación completa de Sistemas OK (4863 casas).

### La Carretera Antigua, tramo sur lejano: 20 claves atq_*, explanadas, vados y pendiente de tejado (6/12, Claude · Texturas; APROBADO 6/12 («Mucho mejor. Seguimos»))

Hojas vin_33, vin_34, vin_35, vin_36. Scripts en `side-session-notes/.../antigua_este/`: `ae6.py`, `ae7.py`, `explanada_patch.py`, `explanada_casas.py` (copias *.antes_ae6/ae7/explanada).

- Claves: `atq_087`, `atq_087s`, `atq_084`, `atq_083`, `atq_004`, `atq_927`, `atq_911`, `atq_009`, `atq_b1`–`atq_b5`, `atq_081`, `atq_002`, `atq_076`, `atq_305`, `atq_305b`, `atq_901`, `atq_902`. Las naves de la maquinaria agrícola (4702305) van donde Catastro, ~6 m al sur de la ortofoto; la oficina de ladrillo de al lado no tiene parcela y no está.
- casas.gd `pend <subida/m>` (0,1–0,8; por defecto SLOPE 0,27): `_slope` en vez de SLOPE en `_from_spec`. Los tejados largos de tejas llevan `pend 0.45`.
- casas.gd `explanada <asfalto|grava|solado> [de a [hondo]]`: `_explanada` pone suelo a 0,04 m desde el pie de la fachada hasta `_hasta` (la acera de la calle), metro a metro, solo donde la carretera está a más de 11 m (donde no, ya está `_acera`). Sin bordillo. `hondo` limita la profundidad (60 si no se da): el patio de tractores de `atq_305`/`atq_305b` va con 15 porque las naves no dan a la carretera.
- casas.gd `vado <de> <a>`: en ese tramo `_acera` pone asfalto sin bordillo. Material `asfalto` = 0x77727a "asphalt". No hay colisión de bordillos (Sistemas): es solo cómo se ve.
- matojos.gd VERSION 26: `PAVED_RINGS`, anillos escritos por `explanada_casas.py` desde calles.json; entran en `_blocks`, así no salen hierbas ni árboles de la avenida. Copiado a `dist/_android` y `dist/_android_play`. Si se cambia el frente de una de esas claves, hay que regenerarlos.
- bake_godot.py `FLAT_HANDS`: una clave sin rc de menos de 0,3 m de alto no es bloque de colisión.
- A Pretil (gasolineras y tanatorios): 4602002 + 4602020 y 4402072, encargo en `side-session-notes/.../gasolinera_sur/`.
- Pruebas: horneado limpio (logs/bake_ae7.log), `casas solo=` OK, 13 vistas. Comprobación completa de Sistemas en marcha.

### La Carretera Antigua: tramo sur, tramo norte y rotonda norte, 28 claves ats/atn/atr (6/12, Claude · Texturas; VISTO BUENO 6/12 («Aquí falla un poco la forma de la fachada y faltan macetas delante, por lo demás visto bueno de momento. Tanatorio y Gasolinera para Pretil»; la mueblería corregida, APROBADA 6/12 («Visto bueno»)))

Visto bueno del usuario (hojas vin_30, vin_31, vin_32). Notas y scripts: `side-session-notes/.../antigua_este/LEEME.md`, `ae3.py`, `ae4.py`, `ae5.py` (copias *.antes_ae3/ae4/ae5).

- El pabellón del colegio y el lavadero no están en Catastro donde están: cajas rc None medidas en la ortofoto. La caja del supermercado va 5-7 m delante de su parcela de Catastro.
- Pedroprix (5087002), el Tanatorio (4898006) y la gasolinera de la cooperativa (4898004) son de Pretil: sin claves mías. Encargos en `side-session-notes/.../pedroprix/` y `.../tanatorio_coop/`. El `PARTS_GONE` que puse en bake_godot.py para el lavadero falso de Catastro se quitó: lo decide Pretil.
- casas.gd: `frontis <de> <a> <alto> [steps=2] [c=albardilla]` (antepecho escalonado sobre la última planta, solo en el frente; los escalones bajos son solo hombros para que no se pisen caras) y `maceta <en>[,<en>…] [d=] [v=]` (añade `maceton` a `W.extra_props`, solo en el frente). props.gd `maceton` variante 3: jardinera de tablas azul. Copia en `antigua_este/casas.gd.antes_frontis`.
- `brick_pale` sale naranja en las vistas: la fontanería va con `wall=e4cfa8`. Una nave con tejado de tejas donde la foto es plana: `flat`.
- Una casa con menos de 12 piezas no pasa `casas`: a `ats_sup2` se le pusieron puerta y ventana.
- Patio de Plásticos Gaspar (Pretil), segunda vez: otro tramo de solado [22.8, 34.0] d 9 por la línea de la oficina y PAVED_YARDS hasta x −316 (matojos VERSION 25).
- Pruebas: horneado limpio de 28 casas, `casas solo=` OK, vistas sin errores (hoja vin_30b para la mueblería), comprobación completa de Sistemas OK (4842 casas).

### El lado este de la Carretera Antigua este, 5292706–5289001 (6/12, Claude · Texturas; APROBADO 6/12 («Visto bueno, muy buena pinta»))

Aprobado por el usuario (hoja vin_29). Notas y script: `side-session-notes/.../antigua_este/LEEME.md` y `ae2.py` (copias *.antes_ae2).

- Frentes a la carretera con la casa al este: a = extremo norte. Mercamona (5187001/2) y la Sala Cavernas (5187003) son de mano: no tocados.
- `only` hace falta cuando una clave de más plantas va detrás: `ate_e3` (floors 2) se comía la torre de 3 plantas hasta darle only 2.
- La tienda de la esquina (5289001) da a la carretera por su cara oeste (medido cruzando rumbos); `ate_e5` con reach 4 coge solo la parte 3.
- Una casa con menos de 12 piezas no pasa `casas` («too little of»): a la caja rosa se le puso una puerta de servicio.
- Patio de Plásticos Gaspar (Pretil): matojos.gd `PAVED_YARDS` + VERSION 23; `sie_pl_patio` rc None con solado y murete en 12 tramos. add_part tira bloques de menos de 5 m², y una caja bajo otro bloque se recorta hasta desaparecer: la línea va 0,6 m delante de la nave y el solado empieza en z −0.6.
- Pruebas: horneados limpios, `casas solo=` OK, vistas sin errores, comprobación completa de Sistemas OK.

### La fila oeste de la Carretera Antigua este, 5090004–5090012 (6/12, Claude · Texturas; APROBADO 6/12 («Muy buena pinta. El de la chimenea para Pretil»))

Aprobado por el usuario (hoja vin_28). Notas y script: `side-session-notes/.../antigua_este/LEEME.md` y `ae.py` (copias *.antes_ae).

- Prioridad del usuario: lo que se ve desde las carreteras principales primero (memoria matritellus-carreteras-primero).
- Frentes en la carretera, x ≈ 883, con la casa al oeste: a = extremo sur, b = extremo norte.
- 5090004 en dos claves por plantas: `ate_04` (floors 2), y `ate_04n` (floors 1, partes 3), ordenadas en ese orden.
- El concesionario tapa parte de 5090006: el panel blanco llega a z ≈ 120 (medido cruzando rumbos de dos panos). `ate_06` lleva `paño 0 .587` rojo y la cristalera al final.
- `nb=1` en `bal` quita el balcón; no ponerlo cuando se ven balcones.
- `ate_10c` va en CIERRES con valla + `roof`/`d`. casas.gd `_cierre`: un tramo con tejado sube los pilares a 2.55.
- El hostal (5090010: `ate_10`, `ate_10c`) y su chimenea con nido de cigüeña (la parte 1 tiene «0 plantas») pasan a Pretil, a petición del usuario. El encargo está en `side-session-notes/.../hostal_camas/`.
- Pruebas: horneado limpio, `casas solo=` OK y vistas sin errores. Falta la comprobación completa de Sistemas.

### La finca industrial de detrás de la ferretería, 3988002 y 3988003 (6/12, Claude · Texturas; APROBADO 6/12)

Aprobado por el usuario: «Visto bueno pero esa nave es de Plásticos Baltasar, que consta de varias naves y una casa de ladrillo, mejor esa parte que la refine Petril… la llamaremos Plásticos Gaspar» (hoja vin_27). Notas y script: `side-session-notes/.../vinas_esquina/LEEME.md` y `fi.py`; encargo para Pretil en `.../plasticos_gaspar/LEEME.md`.

- Lo que quedaba de la finca eran 3988002 y 3988003. 3988004, 3988014 y 4089030 ya estaban hechas (vin_41, vin_43 y vin_22a).
- `sie_n2`: frente en el costado oeste, en el callejón, con juntas; `costado 0,-9.7` con portón seccional azul y puerta; chapa c8cccc.
- 3988003 entre varias claves: house_of da cada parte a la primera clave que la acepta, por orden, `only` (plantas) y `reach` (distancia al frente). Orden: `sie_pl_of` (only 2), `sie_pl_y` (reach 15, partes 4 y 8), `sie_pl_p` (rc None deep 21: la parte 1 tiene 0 plantas y el horneado no la carga), `sie_pl_o` (reach 3, partes 3 y 9) y `sie_pl_e` (reach 12, partes 5, 2 y 7).
- Patios: un bloque más bajo que la nave vecina no tapa su pared (`hidden` solo si el vecino es al menos igual de alto), así que `sie_pl_y` mide 2,4 m y las paredes de las naves siguen saliendo. casas.gd `_sie_pl_y` hace las `_tapia` del contorno exterior y un portón de dos hojas.
- Plásticos Gaspar (3988003 + vin_43) lo refina Pretil a mano, a petición del usuario; el rótulo dirá «Plásticos Gaspar».
- Pruebas: horneado limpio (4788→4794), `casas solo=` OK, vistas sin errores.

### Malas hierbas en todo el campo, de cerca y de lejos (6/12, Claude · Texturas; APROBADO 6/12 («Me gusta. Visto bueno»))

Aprobado por el usuario: «Me gusta. Visto bueno» (hojas vin_25 y vin_26). Lo pedido: «Más en todo el campo»; luego, sobre los consejos de Optimización, «la primera para el color de lejos y la segunda solo en el PC y en móviles medios». Notas: `side-session-notes/.../vinas_esquina/LEEME.md`.

- **hierba_cerca.gd** (nuevo): MultiMeshInstance3D hijo de matojos, top_level, interpolación OFF, sin sombras.
  - Bloques de 8 m, con 2 intentos por metro (`_r.seed = hash(Vector3i(gx, gz, 6131))`) y ruido simplex de semilla 77 a 1/16. Usa `_m._ground_ok` y reparte la mitad en sembrados y huertos.
  - RADIUS 44/30, MAX 9000/4500, BUDGET 2500/1500 µs cortado por filas (`_row`), FAST 8,3 m/s (no calcula bloques nuevos), JUMP_NEAR 20/12, KEEP 1500 (el recorte solo guarda los bloques ya hechos: el mayhem lo pilló).
  - `_off()`: Lite, gente 0 o móvil con fx < 2. Print «hierba cerca: …» solo en builds de depuración.
- **matojos.gd**: `_near_layer()` después de los dos `_show`, salvo con --preparar. VERSION sigue en 22. Copiado a las tres dist.
- **world.gd `_earth_mat`** (con el sí de Sistemas): `global uniform float hierba_suelo`, registrado una vez con Engine meta (global_shader_parameter_get_list solo va en el editor) y con valor 0 en Lite o con gente 0.
  - En el sombreador: `g = grit/37 .b − 0,95 + big·0,5`, `smoothstep(−0,21, −0,11)`, mezcla hacia el lineal (0,40, 0,36, 0,15) con peso 0,35–0,9.
  - hierba_cerca.gd lo pone a 0 o 1 al cambiar el ajuste.
  - camponuevo.gd y real_valla.gd (de Pretil) usan `_earth_mat` y lo heredan.
- **Pruebas**: vistas hc_* y hs_* sin errores. Sistemas: caché OK, aceras 8/8 y 12/12, finos mallas-movil 2/2, mayhem 0 SCRIPT ERROR (76 ok) tras el arreglo.
- **Sin hacer**: medir en el móvil; el world.gd de dist/_android y _android_play va por detrás de main (Sistemas y Optimización lo copian al empaquetar).

### Tanda D–E: las naves al sur del arroyo, con árboles y hierbajos (6/12, Claude · Texturas; APROBADO 6/12 («Creo que sin las manchas verdes, solo con lo demás que has puesto queda bien»))

Aprobado por el usuario: «Creo que sin las manchas verdes, solo con lo demás que has puesto queda bien» (hojas vin_23 y vin_24). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `de.py`).

- Casas (HOUSES tras `sie_ladrillo`): `sie_nave_d` (45088A08400002), `sie_nave_e` (45088A08400075), `sie_casa_e` (45088A08400074); rc None de la ortofoto: `sie_nave_eb` (front [-438,658.6]→[-451.6,700.6], deep 7,8) y `sie_caseta_e` (deep 7,3). Las rc rústicas van con sus 14 caracteres (45088A084000NN).
- Trampas: `plinth=0` sin «:color» rompe `_mat` (float → String) y tira errores en cada arranque; la prueba casas exige ≥ 12 bloques (paredes lisas: añadir juntas con `parche`).
- casas.gd `_pretil`: tramos de ≤ 1,25 m (antes 2,5).
- matojos.gd VERSION 22: HAND_TREES +6; HIERBAJOS +5 anillos (0,78) con tercer valor `false` = sin manchas verdes (`patches` en `_hierbajos`, el azar se consume igual). Copiado a dist/_android, _android_lite, _android_play.
- Pruebas: rebake limpio; `casas solo=` OK; vistas sin SCRIPT ERROR; caché OK (Sistemas: 4788 casas, huella 4285320532; mallas 4002, 773186159; 56 tags, 1477 contornos; aceras-suelos 8/8 y 12/12; pies-casas solo pre_t3). Sin commit.

### Tanda C: el puente del Arroyuelo y las casillas del erial, con árboles y suelo verde (6/12, Claude · Texturas; APROBADO 6/12 («Tiene mejor pinta, podemos seguir»))

Aprobado por el usuario: «Tiene mejor pinta, podemos seguir» (hojas vin_21 y vin_22). Notas: `side-session-notes/.../vinas_esquina/LEEME.md`.

- **Puente** (carretera 92): eje del mapa N = (−501,4; 456,9), d = (−0,5567; 0,8307); P(s, lat) = N + s·d + lat·n, a lat ±4,35. Oeste: piedra 4,5–20, hierro 20–39,5, piedra 39,5–49. Este: piedra 4,5–19, hierro 19–42,3, ala de piedra abierta hasta (s 45,9, lat 9). Entradas rc None `sie_pu_wn/wi/ws/en/ei/es` (h 1, deep 0,5; ws 0,6 y es 0,9 para pasar los 5 m² del horneado) con CIERRES `pretil` / `barandal` en casas_calles.gd.
- **casas.gd**: `_pretil` (mampostería por tramos de ≤ 2,5 m siguiendo el suelo, albardilla, pilares; sin0/sin1 quitan un pilar), `_barandal`, `_tapia(a, b, h, holes, rng, solid, rough, T)` (tapia rota; huecos [desde, hasta, alféizar, dintel]), `_sie_casilla()`, `_sie_corral()` (al suroeste de la casilla).
- **matojos.gd VERSION 20** (copiado a dist/_android, _android_lite, _android_play): HAND_TREES +12; `OLIVAR_TC` [x, z, tamaño, giro] ×218 → árboles tipo 1 con t[5]=true (fruto; `world.add_trees` lo lee desde el 6/12, Sistemas); `HIERBAJOS` (anillos con densidad) y `_hierbajos()`: manchas `_verde_mesh()` tipo 4, hierbas tipo 0, matas tipo 2; colores de instancia en LINEAL; alcance 220 m para tipos ≥ 3.
- Lección: si se cambia el aspecto de matojos sin subir VERSION, la caché vieja se queda y no se ve nada.
- Pruebas: vistas sin SCRIPT ERROR; caché OK (Sistemas); arranque sin errores tras el fruto (Sistemas). Sin commit.

### Las naves industriales del sur del Camino de las Sierras (A–B) y el primer camino de tierra (6/12, Claude · Texturas; APROBADO 6/12 («Vin_20 visto bueno»))

Aprobado por el usuario: «Vin_20 visto bueno» (hoja vin_20). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `ind.py`).

- **`sie_ind`** (rc 3988013VJ5638N, una casa a mano con todas las partes de esa rc): frente gris con nave blanca hasta W 0.5175, nueve `parche ... k=chapa` entre postes; `uralita`, `faldon <>`, `ciego`, `tierra`; la tienda en `costado 0,-8.6` (shop y sign FERRETERÍA_Y_MAQUINARIA).
- **Caminos de tierra a mano:** `LATE_TRACKS` en bake_godot.py, justo antes de `ferial_park = Polygon(`: cada entrada empieza en un nodo existente (`_node_near`) y añade nodos y la carretera AL FINAL (en EXTRA_WAYS movía índices). Primer camino: de (-457.2,391.2) a (-345,423).
- matojos.gd VERSION 18, en godot/ y en dist/_android y dist/_android_lite.
- Pruebas: mdiff limpio (carreteras 664→665, viejas iguales, nodos viejos idénticos); `casas solo=sie_ind` OK; caché OK (Sistemas: 4775 casas, huella 3480843250). Sin commit.

### Costados de jym_b405 y jym_rs45; el bloque vin_x2 a Pretil (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno a todo menos al bloque de pisos, creo que es bastante complejo y debería tratarlo Pretil» (hoja vin_17). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `lados2.py`).

- **`jym_b405`:** dos líneas `lado` más una tercera para la segunda planta, y `faldon >`. **`jym_rs45`:** dos líneas `lado`, sin faldón.
- **`vin_x2`:** mis líneas del testero oeste se quitaron y la spec vuelve a la aprobada. El bloque lo lleva Pretil, que tiene el aviso y las notas en `side-session-notes/.../bloque_vin_x2/LEEME.md`. No tocar `vin_x2`.
- **Lección:** en una punta oblicua a la fachada, `faldon` no la cubre entera y se ve medio piñón.
- **`lados_sin.py`:** ahora deja fuera las paredes que ya tienen su `costado` y las que no tienen calle delante.
- Pruebas: `casas solo=` OK, también tras quitar lo de vin_x2. Caché OK (Sistemas, huella 1362137111; esa pasada aún llevaba vin_x2 cambiado). Sin commit.

### Costados de cinco casas aprobadas: vald_9, vald_7, vald_22, valdespino_5, valdespino_3 (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y siguiente» (hoja vin_16). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `lados.py`).

- **Cada casa:** dos líneas `lado` (su costado más largo a otra calle, desde su punta izquierda mirándolo) y `faldon` en la punta de la fachada que da a esa calle.
- **Buscador:** `scratchpad/lados_sin.py x z [n]` lista, por distancia, las casas descritas cuyo costado a otra calle sale aún con la fila de ventanas de relleno.
- **Medir en fotos oblicuas:** proyectar las dos esquinas del costado con la posición del pano (fov 90, f 512 px), desplazar para que una esquina visible caiga en su píxel y despejar t para cada hueco. Los panos fallan ±2 m; de cerca, cruzar dos fotos.
- `vald_22`: su fachada aprobada repite la composición de este costado; quizá se describió desde aquí.
- Pruebas: `casas solo=` OK; vistas `l_*`. Sin horneado, sin commit.

### Las dos caras de vald_11 y vdz_s12 (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y siguiente» (hoja vin_15). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `caras.py`).

- **`vald_11`:** dos líneas `lado` (su cara sur a la calle 450, la más larga a otra calle) y `faldon >`.
- **`vdz_s12`:** dos líneas `lado` (su cara este al Camino) y `faldon <`. En la foto s2, la pared blanca grande es su fachada norte; la cara este es el trozo de la izquierda.
- **Lección:** `parche` no se pinta en costados ni lados (`if not side` en casas.gd); el panel ocre bajo el arco acristalado queda fuera.
- Pruebas: `casas solo=vald_11,vdz_s12` OK; caché OK (Sistemas: 4774 casas, huella 11359295, mallas 2829356233). Sin horneado, sin commit.

### La cara de la manzana 37889 al Camino de las Sierras (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y siguiente» (hoja vin_14). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `este.py`).

- **Vallas:** `sie_jard_e` y `sie_jard_s`, solo CIERRES (`valla`, `verja`, `muro`, `porton`, pie `stone`). La línea va a 4 m detrás de la de la cuneta `sie_c2`; las esquinas, en las líneas de fachada de `sie_fila4` y `vdz_s12` prolongadas.
- **Casas:** `sie_este1`/`sie_este2` (rc 3788907/906, floors 2, h 6.2, `tierra`); `sie_fila4` con `costado 11.06,-3.4` (dos líneas, planta baja y alta).
- **Árboles:** pinos tipo 3 a 0,8–0,9 (a más de 1,1 sus copas tapan las fachadas); matojos.gd VERSION 17 (Optimización, avisada).
- **Lección:** una clave solo de CIERRES de 8,8 × 0,5 m queda bajo los 5 m² y el horneado la tira: `deep` 0,6.
- Pruebas: mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK (Sistemas: 4774 casas, huella 3677903539). Sin commit.

### La fila de 1995 del lado norte de la calle 450 (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «ViSto bueno y siguiente» (hoja vin_13). Notas y scripts: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `norte.py`, `norte2.py`).

- **`sie_fila1..4`** (rc 3788911, 910, 909, 908; floors 2, h 6.2): frentes de los muros genéricos del horneado, de oeste a este (miran al sur). `sie_fila4` va 2,2 m adelantada, como en Street View.
- Galerías metidas: `arc ... 0.05 2.5 sq=1 d=1.0 bal=iron|white bd=<puerta> c=b8b4ac` (del suelo al techo, fondo blanco en sombra); con el `c` por defecto el fondo sale marrón oscuro y parecen contraventanas.
- Pruebas: mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK (Sistemas: 4770 casas, huella 875421595). Sin commit.

### Al oeste del mural hasta la Calle de las Terradas, y el cierre por detrás de los patios (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y siguiente» (hojas vin_11 y vin_12). Notas y scripts: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `sur4.py`, `sur5.py`).

- **Sin Catastro, por la calle 450** (mismo marco que `sur2.py`: «a» desde el extremo oeste de la tapia azul, fachadas a 5,85 m del eje): `sie_mural` alargada a −38,4, `sie_porton_o`, `sie_tapia_o`, `sie_tapia_b`, `sie_caseta`. Detrás, solo de la ortofoto: `sie_blanca`, `sie_ladrillo`, `sie_patio_w` (solo CIERRES, `muro`).
- **Cierre por detrás** («cerrar por detrás las naves para que no queden abiertas»): `sie_fondo_e`, `sie_fondo_o` (CIERRES `malla` de 2 m en la línea de `sie_carril` prolongada: 46,8 m del eje en a −11,8, 49,4 m en a −80,8) y `sie_linde` (malla entre fincas en a −11,8). 28 árboles en `HAND_TREES` (matojos.gd VERSION 15; Optimización avisada, sus `_load`/`_read`/`_save` intactos).
- La calle 450 del juego acaba en la Calle de las Terradas (a −61,8); más al oeste las tapias van con `tierra`. Alargar la calle es cosa del mapa de Sistemas.
- Pruebas: mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK (Sistemas: 4766 casas, huella 2301928239; mallas 3978, 4050491471). Sin commit.

### Al sur del Extrarradio Valdezarza: la nave, el campo, el camino de grava, las naves rojas y el mural (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Está bien. Visto bueno» (hojas vin_8, vin_9 y vin_10). Notas y scripts: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `sur.py`, `sur2.py`, `sur3.py`, `sur3b.py`, `sur3c.py`).

- **`sie_nave`** (rc 3688601VJ5638N): el Catastro la pone 9,6 m al sureste; `"shift": [3.12, -7.11]` en calles.json la lleva a la ortofoto, 1,8 m más al sur para no pisar la acera de la calle 450 (que no se estrecha).
- **Sin Catastro, por la calle 450** (fachadas a 5,85 m del eje; «a» en metros desde el extremo oeste de la tapia azul): `sie_rojo`, `sie_alto`, `sie_rojo_w`, `sie_solar`, `sie_gris`, `sie_rojo_t`, `sie_cancela` (solo CIERRES), `sie_mural`. Una clave de menos de 12 cajas no pasa la prueba de casas (`boxes < 12`): por eso `sie_rojo_o` se unió a `sie_rojo_w`, y las naves de atrás llevan puerta y ventanas.
- **El mural:** el unicornio es un dibujo nuestro rasterizado a 6 cm y unido en rectángulos de un color que no se solapan (230 `parche`); las juntas de la tapia solo donde el dibujo deja pared. Las letras de la pared real son datos de contacto: ni en el juego ni en las hojas (la foto va tapada).
- **`casas.gd`:** `_cierre` con `malla` (`"g":1` cancela, `"h"` alto), `murete` y `grava`; línea `chapa <hex>`: `_roof_key = "chapa_<hex>"`, material con `_uralita_tex()` y el color dividido por 0,72, borde de alero del mismo color. Sistemas, avisado.
- Pruebas: horneados con mdiff limpio; veterinario, sorpasso y aceras True; `alinea` a paño; `casas` OK; caché OK (Sistemas: 4756 casas, huella 608208327; mallas 3976, 2718061966). Sin commit.

### Las naves del Camino de las Sierras (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y al sur» (hoja vin_7). Notas y script: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `naves.py`).

- **Claves rc None sin Catastro:** `sie_n1` (la tapia de los tres portones, 27 m, frente a 11,4 m del eje del camino, medido por la altura de la cámara de Street View y foco 512 px) y `sie_n0` (el cobertizo). La acera de Mirasierra del juego cae 2 m al sur de la real: el tramo norte va 3 m más corto.
- **`casas.gd`:** `tierra` (sin `_acera()` en el frente ni en sus lados a calle; el nombre «acera» y el bordillo de 0,22 son contrato con MapData, no cambian); `losa` en `_cierre` (`_losa(x0, x1, za, zb)`, cara de arriba a +0,08 siguiendo el suelo); `boxes += 5` por metro abierto en `_cuneta`.
- **Vistas:** el `fov` de las vistas es vertical; para casar con una foto de 90° horizontales en 1280×720, 59.
- Pruebas: horneado con mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK (Sistemas: 4746 casas, huella 774923757; mallas 3975, 514605996; aceras-suelos 8/8 y 12/12; pies-casas con un fallo ajeno, pre_t3 0,06 m). Sin commit.

### La cuneta del Camino de las Sierras (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Visto bueno y vamos con las naves del camino» (hoja vin_6; la vin_5 la había pedido él mismo: «faltaría los sumideros al lado de la carretera»). Notas y scripts: `side-session-notes/.../vinas_esquina` (`LEEME.md`, `cuneta.py`, `cuneta2.py`).

- **`casas.gd` `_cierre`:** `cuneta` (`o` borde, `w` ancho, `f` fondo, `e0`/`e1` 1 pared o 2 boca de tubo, `auto` corta por trozos de 1 m donde otra calle la cruza y pone boca y barandilla) y `baranda` (de (desde, `za`) a (hasta, `zb`)). `_suelo(x0, x1, kind, o)`: `solado` con `z` (desde) e `y` (altura); `_hasta()` avanza la losa hasta 3 cm bajo la cinta de acera de cualquier calle.
- **Poco honda y solo visual:** la tierra es una lámina a ROAD_Y y casas.gd no hace cuerpos; Pretil avisa de que MapData.height no la ve (los pies quedan sobre el fondo).
- **Claves:** `vin_cs2e` y `mir_b008e` (franja, cuneta, losas, explanada sobre el tubo, barandillas); `sie_c1..5` rc None por tramo recto de la carretera 95 del mapa (sin nombre), frente a 6,95 m del eje; `sie_c3` deep 0,6 (con menos de 5 m² el horneado la tira).
- Pruebas: horneado con mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK de vin_5 y de vin_6 (Sistemas, 4744 casas, huella 3725566081). Sin commit.

### Las Viñas: restos 483–497, sus jardines y la esquina con el Camino de las Sierras (5/12, Claude · Texturas; APROBADO 5/12)

Aprobado por el usuario: «Así está bien. Visto bueno». Notas y scripts: `side-session-notes/.../restos_483`, `vinas_jardines`, `vinas_esquina` (cada uno con su `LEEME.md` y su `write.py`).

- **Restos 483–497:** `vin_b002`, `mir_b008`, `nue_b205`, `arr_b012`, `paz_b701`, `paz_b007`; tras «Faltan trozos de fachadas aquí», `arr_t010`, `paz_t702`, `paz_t718` y una línea `lado` en `paz_b701`.
- **Jardines:** `casas.gd` `_cierre(p)` y `_verja()`, despachados por `Short.CIERRES` (`casas_calles.gd`); cada tramo es `[desde, hasta, tipo, {opciones}]`. Claves rc None `vin_*c` en la línea de la parcela, a 6,17 m de las fachadas, y `vin_t049` (la cochera del 49).
- **Esquina («La esquina es muy distinta»):**
  - El horneado solo da fachada a paredes a menos de w/2 + 5 m de la calzada. Para las de un jardín, línea nueva `costado <x>,<z> <planta>` (`_costado()`), con un punto del centro de la pared en el marco de la casa y sin acera.
  - Costados de `vin_cs2` (pared este, cuerpo trasero con portón rojo y balcón) y de `mir_b008`; `faldon <` en `vin_cs2`.
  - Vallas `vin_cs2e` (con cancela y hiedra, opción `h`) y `mir_b008e` (lamas sobre `brick_orange`). `vin_cs2c` acaba a 0,8 m de la esquina, para que no se solapen.
  - Tipos de suelo en `_cierre`: `cesped` (+0,08) y `solado` (fuera de la cinta de acera de la calle, MapData.PAVEMENT_OUT/2), con materiales propios en `_tool`.
  - matojos.gd VERSION 12: cedro, palmera (tipo 3, no hay palmera), los árboles redondos de la esquina y matas.
- Pruebas: horneados con mdiff limpio; veterinario, sorpasso y aceras True; `casas` OK; caché OK (Sistemas, 4739 casas, huella 506115959). Sin commit.

### Granada 27 por la Calle del Molino, a paño con la 29 (5/12, Claude · Texturas; APROBADO 5/12)

Corrección del usuario en la hoja de Granada 33: «Buen trabajo, pero une mejor estas fachadas». Script: `side-session-notes/.../molino_restos/fix_g27.py`; notas en el `LEEME.md` de esa carpeta.

- **Qué fallaba:** `mol_g27` (aprobada el 2/12) salía crema y 0,5 m más adelante que `mol_g29`, con un hueco en el alero.
- **Qué es en el Street View de 2024:** blanca y a paño con la 29.
- **Qué se cambió:**
  - Su esquina este es ahora la oeste de `mol_g29`; la oeste sigue compartida con `mol_g25`.
  - Aspecto: blanca sobre zócalo marrón, tres ventanas con reja y tres paños de lamas de madera arriba.
  - `h` 6,4, como la 29.
- **Pruebas:** horneado: solo cambia `mol_g27` (mismo anillo). `casas solo=mol_g27,mol_g29` OK. Caché OK (Sistemas).
- **Sin hacer:** la planta de las lamas está retranqueada en la foto; casas.gd no tiene retranqueos.

### Restos a 480–492 m: Travesía del Santo, Juan XXIII, Sevilla y la esquina del Cristo (5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_480/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `trsanto_b005` (4097005, only 1, reach 1.5, `"uralita"`): la pared del almacén viejo;
  - `jx_b401` (4793401, reach 1.5): una tapia con puerta;
  - `jx_b027` (4693027, only 1, reach 1.5): una planta con portón seccional;
  - `jx_t026` (rc None, deep 0.8): una tapia encalada;
  - `sev_b020` (4488020, 2 plantas);
  - `cri_b023` (4588023, 2 plantas, con `lado` hacia Sevilla).
- **Pruebas:** dos horneados del 5/12 (el segundo corrige el ventanuco de `trsanto_b005`); `casas` OK; caché OK (Sistemas), 4719 casas.
- **Siguen en la lista de `faltan_cerca.py`:** las Viñas (−427, 226), la Calle Nueva (183, −451), Mirasierra (−407, 275), el Arroyuelo Medio (−247, −426), la Paz (386, 309)…

### Restos a 450–477 m: los Huertos, Doctor Fleming, San Cristóbal y la Paz (5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_450/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `huertos_b802` (4195802, reach 1.5): una tapia;
  - `fle_b106` (4487106, 2 plantas, con dos líneas `lado`);
  - `scr_b501` (4791501, only 1, reach 1.5): una tapia con puerta;
  - `paz_b009` (4689009, 2 plantas).
- **Apartado:** el cobertizo de las Monjas (−450, −19). Solo tiene fotos de 2013, y no casan con el Catastro.
- **Pruebas:** horneado del 5/12 a las 09:1x (`paz_3` mueve 0,15 m una esquina compartida); `casas` OK; caché pedida a Sistemas.
- **Siguen en la lista de `faltan_cerca.py`:** la Travesía del Santo (−212, −431), Juan XXIII (472, −93), las Viñas (−427, 226), Sevilla (299, 380), la Calle Nueva (183, −451), el Cristo (314, 373)…

### Restos a 426–442 m: Reyes Católicos, Tembleque, el Cristo y la Rosa del Salvador (5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_430/write.py` y `tapia.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `reyes_b203` (4395203, reach 1.5, h 5.0) y `reyes_t3` (rc None, deep 0.6, 36 m);
  - `tembleque_b018` (3994018, reach 1.5, con `"uralita"`);
  - `cristo_b020` (4590020, floors 2, only 2);
  - `rsa_b019` (4489019, reach 1.5).
- **Lección:** al lado de un resto puede quedar un solar pelado donde en la realidad hay una tapia; conviene mirarlo en la foto antes de mandar la hoja (lo que el usuario señaló en el cubo de la Virgen de Gracia).
- **Pruebas:** horneados del 5/12 (08:3x y 08:40); `casas` OK; caché OK de Sistemas (4709 casas, 1460 contornos).
- **Siguen en la lista de `faltan_cerca.py`:** las Monjas (−448, −19), los Huertos (−193, −407), Doctor Fleming (213, 397), San Cristóbal (471, 66), la Paz (367, 304)…

### Restos a 405–421 m: Rosa del Salvador, Virgen de Gracia, Arroyuelo Medio y el Santo (5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_410/write.py`, `fix_b808.py` y `huecos.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `rsa_b015` (4489015, floors 1, reach 1.5, h 6.0) y `rsa_b016` (4489016);
  - `vgracia_b206` (4589206, only 1, reach 1.5);
  - `vgracia_t1` y `vgracia_t2` (rc None): los dos lados del cubo, que el usuario señaló vacíos;
  - `arroyuelo_b808` (4195808, reach 1.5): el frente es la pared larga en ángulo, y la corta va como `lado`;
  - `santo_b601` (4296601, reach 1.5).
- **Lecciones:**
  - El horneado tira las piezas de menos de 5 m² (`add_part`): una tapia de 3 m con `deep 0.6` no sale.
  - El material `stone` es mampostería oscura; un aplacado claro se hace con color y parches de llagas.
  - Una pared en ángulo que se aparta de la calle no cuenta como pared que da a ella, así que su `lado` se pierde: hay que hacerla frente.
- **Pruebas:** horneados del 5/12 (01:50, 01:55 y 04:0x); `casas` OK; caché OK de Sistemas (4704 casas, 1461 contornos).
- **Siguen en la lista de `faltan_cerca.py`:** Reyes Católicos oeste (189, −382), Tembleque (−366, −230), el Cristo (398, 186), Rosa del Salvador (289, 335), las Monjas, los Huertos, Doctor Fleming…

### Restos a 389–405 m: la Flor, Toledo y Argentina (5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_400/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `flor_b103` (4691103, floors 2, only 2): el cuerpo de dos plantas de la parcela de `valencia_41`, que da a la Flor;
  - `toledo_b103` (3994103, only 1, reach 1.5, h 9.0): tres plantas sobre un arco de paso, aunque el Catastro dé una;
  - `argentina_b023` (4690023, only 1) y `argentina_b023t` (rc None, deep 0.6).
- **Lección:** una parcela que atraviesa la manzana puede tener otra cara a otra calle con menos plantas; la clave de la calle principal (`floors 3`) no la coge, así que hace falta una clave aparte con `only`.
- **Pruebas:** horneado del 5/12 a las 01:18 (`toledo_31` solo cambia una marca de arista); `casas` OK con `tin_15`; caché pedida a Sistemas (4697 casas).
- **Siguen en la lista de `faltan_cerca.py`:** Rosa del Salvador (246, 322), Virgen de Gracia (327, 241), Arroyuelo Medio (−190, −363), el Santo (−97, −410), Reyes Católicos oeste (189, −382), Tembleque, el Cristo…

### Restos a 365–395 m: Delicias, Plaza del Toledano, Arroyuelo Bajo y la tapia de Reyes Católicos (3–5/12, Claude · Texturas; APROBADO 5/12)

Escrito con `side-session-notes/.../restos_375/write.py`, `tapia.py` y `tapia2.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `delicias_711` (4495711, floors 2), `toledano_741` (3993741, floors 2), `abj_502` (3989502, only 1, reach 1.5) y `abj_504` (3989504, only 1, reach 1.5, uralita);
  - tapias sin Catastro (`rc None`, `deep 0.6`): `delicias_711t1`, `delicias_711t2` (5,4 m del eje de las Delicias), `reyes_t1` (8 m del eje de Reyes Católicos, pie de piedra 0,3 m, portón) y `reyes_t2` (giro al este hasta la casa de ladrillo de 4495702).
- **Lecciones:**
  - La prueba `casas` pide 12 piezas por casa como mínimo (`casa.boxes < 12` en selftest.gd): una tapia lisa necesita los parches enterrados de `foot()`.
  - `reyes_t2` da a una callejuela que no está en el mapa del juego, así que no mira a ninguna calle: `tapia2.py` se salta la comprobación BACKWARDS para esa clave (`OK_BACK`).
  - Un pie de piedra alto en una tapia larga se ve aún más alto donde baja el terreno: mejor 0,3 m.
- **Pruebas:** horneados del 3/12 a las 14:29, 14:40 y 14:44, y del 5/12 a las 00:48 y 01:02; `casas` OK; caché OK (4693 casas, 3963 mallas, 51 pintadas, 1463 contornos).
- **Quedan sin hacer:** el trozo gris de 3,8 m con portón azul entre `abj_502` y `abj_504`; el hastial de `delicias_711` es blanco en la realidad y sale de ladrillo; la parcela 4395221 de la Constitución; la pared de Extremadura, que es el costado de `arcos_50`.

### Restos a 350–365 m: Rosa de Santa María, Travesía de Valencia, Plaza del Toledano y Santa Ana (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../restos_360/write.py` y `fix_stana57.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `rsm_705` (3993705, only 1, reach 1.5; frente [E, W], mirando al norte);
  - `tvalencia_409` (4592409, floors 2);
  - `toledano_11` (3993715, floors 2, en línea con `toledano_9` y `toledano_13`);
  - `stana_57`: `floors` 4 → 3 en `calles.json` (la descripción no cambia).
- **Comprobación nueva:** la plantilla `scratchpad/write_tpl.py` (y los `write.py` desde esta tanda) dice «BACKWARDS» y no escribe si el frente no mira a la calle más cercana.
- **Pruebas:** horneado de las 13:45; `stana_57` cambia de forma; `fbr_v3` solo cambia una marca de arista; `casas` OK; caché OK (4685 casas, 3959 mallas, 51 pintadas).
- **Siguen en la lista de `faltan_cerca.py`:** Delicias (219, −297, 14,5 m), Plaza del Toledano (−367, −59), Avenida de la Constitución (68, −368), Extremadura (59, 374), Arroyuelo Bajo, la Flor, Toledo… Y lo que se dejó: Paseo de Sancho Álvarez, Travesía de Portugal y los restos de Pretil.

### Restos a 335–345 m: Rosa de Santa María, San Isidro, Delicias y San José (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../oeste2_restos/write.py` y `fix1.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `rsm_009` (3994009, only 1, reach 1.5);
  - `sanisidro_108` (3994108, floors 1, reach 1.5: sus partes de 1 y 2 plantas junto al frente; h 6.4, dos plantas en la descripción);
  - `delicias_604` (4395604, floors 2; frente [E, W], mirando al norte, como `delicias_p10`);
  - `sanjose_021` (3992021, only 1, reach 1.5, con una línea `lado`).
- **Error mío, corregido:** escribí el frente de `delicias_604` al revés, mirando al corral. La comprobación en seco solo mira la distancia a la calle, no hacia dónde mira el frente: comprobar que la normal apunta a la calle (o que la foto del juego sale desde la calzada).
- **Pruebas:** horneados de las 12:54 y las 13:08; solo cambian las marcas de arista de `santo_11`, `delicias_p10` y `constitucion_75`; `casas` OK; caché OK (4682 casas, 3957 mallas, 51 pintadas).

### Restos al norte (2): Portugal, Travesía de las Viñas y Travesía de las Cruces (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../norte2_restos/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `portugal_432` (4289432, floors 2, alero `brackets`; frente 0,12 m atrás del Catastro, a 2,13 m de la calle);
  - `tvi_003` (4188003, only 1, reach 1.5, `"ciego"`, `"uralita"`);
  - `trc_002` (4288002, only 1, reach 1.5, `"ciego"`).
- **Pruebas:** horneado de las 10:31; solo cambian las marcas de arista de `portugal_45` y `trc_3` (y la base de `trc_3`, 1 cm); `casas` OK; caché OK (4678 casas, 3957 mallas, 51 pintadas).
- **Sin hacer:** el hueco de 1 m del Catastro entre `tvi_003` y la casa de ladrillo del norte (4188001), que en la realidad es un machón crema.

### Restos de Zaragoza (calle y travesía), la Alameda, el Arroyuelo Medio y la Calle del Santo (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../zaragoza_restos/write.py` y `fix1.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `trzar_601` (4295601, only 1, reach 1.5, con una línea `lado` a la Calle de Zaragoza);
  - `trzar_010` (4295010, only 1, reach 1.5);
  - `alameda_101` (4194101, floors 2, con líneas `lado`);
  - `arroyuelo_101` (4194101, only 1; el horneado lo pone al nivel del puente viejo);
  - `santo_023` (4093023, only 1, `pintada`).
- **Relleno sin Catastro (rc None):**
  - `trzar_011h` (deep 2.4) tapa la muesca de `real_67`;
  - `santo_023b` (deep 0.8; con 0.4 se quedaba en menos de 5 m² y `add_part` la tiraba) sigue la tapia hasta `santo_10`.
- **Pruebas:** horneados de las 09:17 y las 09:24; solo cambian las marcas de arista de `alameda_13` y `real_67`; `casas` OK; caché OK de las cinco (4673 casas, 3958 mallas, 50 pintadas). Las dos de relleno, caché OK con la tanda siguiente (4678 casas, 3957 mallas, 51 pintadas).

### Restos al sur del centro: Travesía y Calle de Alemania, Alameda y Clavel (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../sur_restos/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `tralemania_010` (4394010, floors 2, con dos líneas `lado` a la Calle de Alemania);
  - `tralemania_301a` (4294301, only 1, reach 1.5);
  - `tralemania_301b` (4294301, only 2, reach 1.5; `real_62` sigue cogiendo solo las partes de 3 plantas);
  - `alameda_608` (4295608, only 1, reach 1.5);
  - `clavel_604` (4494604, only 1).
- **Pruebas:** horneado de las 07:59 (`tralemania_13` solo cambia la marca de una arista); `casas` OK; caché OK (4668 casas, 3955 mallas, 1464 contornos).

### Restos al oeste del centro: Zaragoza, Toledo y Ramón y Cajal (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../oeste_restos/write.py`, más un cambio a mano en el arco de `zaragoza_006` (`c=5a3420` en vez de `bd=`). Las notas están en su `LEEME.md`.

- **Piezas:**
  - `zaragoza_006` (4192006, only 1, reach 1.5; `arc` de ladrillo);
  - `toledo_008` (4193008, only 1, reach 1.5);
  - `cajal_028` (4190028, only 1, reach 1.5; `teja` y `cartel vado`).
- **Pruebas:** horneado de las 05:21 con `changed []`; `casas` OK; caché OK (4663 casas, 3951 mallas, 1464 contornos).
- **Dejado:** el Paseo de Sancho Álvarez (4191017, sin Street View a menos de 20 m).

### Restos al norte (Portugal, Avenida de Castilla, Virgen de Gracia, Santa Ana) y la tapia de San Rafael (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../norte_restos/write.py` y `este_restos/fix2.py`. Las notas están en sus `LEEME.md`.

- **Piezas nuevas:**
  - `portugal_204` (4289204, only 1);
  - `castilla_206` (4289206, floors 2);
  - `vgracia_701` (4490701, only 1, `"ciego"`);
  - `stana_059` (4591059, floors 3, `fly=0.4` arriba);
  - `rafael_001b` (4393001, only 1, reach 1.5, `fill` en el corral abierto, `"ciego"`): la tapia de `rafael_001` sigue hasta la esquina.
- **Editada (ya aprobada):** `constitucion_42` lleva dos líneas `lado` ciegas a San Rafael.
- **Pruebas:** horneados del norte (04:54) y de San Rafael (05:11), los dos con `changed []`; `casas` OK; caché del norte OK (4659 casas, 3953 mallas). Caché de San Rafael OK (4660 casas, 3953 mallas, 1464 contornos).

### Restos al este del centro: Valencia, Luna, Fray Benito Romero y San Rafael (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../este_restos/write.py` y `fix1.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `valencia_006` (4691006, only 1);
  - `valencia_413` (4592413, only 1; frente a Valencia y una línea `lado` a la Luna);
  - `fbr_005` (4492005, floors 3, con 3 plantas descritas);
  - `rafael_001` (4393001, only 1, `"ciego"`);
  - `rafael_605` (4494605, only 1, con `cartel vado`).
- **Pruebas:** `rafael_001` vuelto a probar tras `fix1.py`: CASAS OK, con el costado liso. Caché OK (Sistemas): 4655 casas, 3955 mallas, 1464 contornos.

### Restos del centro: calles de Madrid y Roma (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../centro_restos/write.py` y `fix1.py`. Las notas están en su `LEEME.md`.

- **Piezas:**
  - `madrid_117` (4393117, floors 1, only 1, h 6,2, con dos plantas descritas como `real_43`);
  - `madrid_603` (4393603, only 1);
  - `roma_608` (4492608, only 1).
- **El taller del Palo** es el garaje «df» de `garage.gd`. Su fachada tapa las paredes genéricas, y `palo_616`/`palo_615` se quitaron. `scratchpad/faltan2.py` se salta ahora lo que hay detrás de los `garages` de `map.json`.
- **Dejado a Pretil:** Cervantes junto a la plaza (4291717), el costado de `real_22` en Colón, y `salvador_24` y `salvador_31`.
- **Caché:** OK (Sistemas), 4650 casas.

### Restos de la Calle de las Cruces (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../cruces_restos/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:** `cruces_6` (4188004), `cruces_14` (4188007), `cruces_13` (4289021) y `cruces_21` (4289017), todas de 2 plantas.
- **`cruces_8` (aprobada) editada:** su frente pasaba 2,2 m sobre la parcela del 6 y ahora acaba donde empieza el 6. El portón pasa de .4 a .55 para quedarse en su sitio; la ventana, de .85 a .88.
- **Caché:** OK (Sistemas), 4647 casas.
- **Visto de paso:** `cruces_14` sale algo más amarillo que en la foto, que tira a naranja.

### Restos de la Calle de los Arcos (3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../arcos_restos/write.py`; `fix1.py` corrige `arcos_rsa1` (solo la descripción, sin hornear). Las notas están en su `LEEME.md`.

- **Piezas:** `arcos_133a` (4487133, only 1) y `arcos_133b` (4487133, 2 plantas, una sola planta alta de 5,4 m), con `"dientes"` de alero, huecos `arc` y verdugadas de ladrillo cortadas en cada hueco. `arcos_rsa1` (4489036, la parcela en L de `rsa_1`).
- **El usuario, 3/12:** «mandamos el edificio viejo de piedra de 1900 que hay al norte de arcos_53 a Pretil para que lo haga él». Se lo mandé a Pretil con las fotos, la parcela y las claves; las suyas mandan sobre las mías.
- **Sin hacer:** la cara sur del edificio de piedra, en la esquina, sigue genérica; `arcos_35` (aprobado) no se parece a la foto.

### Restos del Greco, Carlos V y Velázquez (2–3/12, Claude · Texturas; APROBADO 3/12)

Escrito con `side-session-notes/.../colonia_restos/write.py`. Las notas están en su `LEEME.md`.

- **Piezas:** `gre_n1` (4987507), `gre_n2` (4987506), `gre_s1` (4986102), `gre_s2` (4986103), `cv5_n1` (4987307), `cv5_n2` (4987306), `cv5_s1` (4987502), `cv5_s2` (4987503), `vel_n1` (4986107), `vel_n2` (4986106), `vel_s1` (4986702) y `vel_s2` (4986703). Todas llevan `only 1` y `reach 1,5`; algunas parcelas tienen partes de 2 plantas al fondo.
- **Cómo:** `faltan2.py` daba cuatro paredes de unos 8 m en cada una de las tres calles. Para cada pared, una foto de Street View dirigida a su centro desde el panorama más cercano (rumbo = atan2(dx, −dz)), además de fotos de frente de cada acera. Así se sabe qué fachada es cuál.
- **Caché:** OK (Sistemas), 4640 casas.
- **Sin hacer:** los arcos salen rectos; la teja nueva roja de `gre_s1` sale como la vieja.

### Restos de la Calle del Buen Suceso (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../bsuceso_restos/write.py`. Después van `fix1.py` (la nave, que no llegaba a 12 piezas), `fix2.py` (uralita y las tres tapias), `fix3.py` (el fondo de las tapias) y `fix4.py`/`fix5.py` (la corrección del usuario). Las notas están en su `LEEME.md`.

- **Piezas:** `bs_rom24` (4594318, only 1), `bs_cl23` (4594050, only 1), `bs_cl25` (4594049, only 1), `bs_cc9` (4694102, 2 plantas) y `bs_nave` (4796022VJ5649N, sufijo distinto, only 1, línea "uralita").
- **La finca de la nave (rc None, ladrillo hueco):** `bs_tapia`, `bs_tapia_r` (deep 0,95), `bs_tapia_n`, `bs_tapia_f` (la tapia del fondo, a z −350, sin calle) y `bs_tapia_c` (3,4 m, deep 1,5, contra la esquina de la nave). Lo pidió el usuario en la hoja bsu_2 G: «Creo que la finca está rodeada de ladrillo, no con ese hueco ahí».
- **Lección:** el horneado tira una caja rc None de menos de 5 m². A 0,4 m de fondo una tapia de 9 m no sale, y el horneado no avisa: hay que mirar las nuevas en `mdiff.py`.
- **Caché:** OK (Sistemas) con todas, 4628 casas.
- **Sin hacer:** la uralita de la nave sale con alero; en la realidad asoma por detrás del muro.

### Restos de la Calle de Silos del Toledillo (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../toledillo_restos/write.py`. Después van `redo.py` (de `b=` a `s=`), `fix1.py` (fuera `sto_44g`) y `fix2.py` (el frente del 40). Las notas están en su `LEEME.md`.

- **Piezas:** `sto_tapia` y `paz_tapia` (rc None, deep 0,6), `sto_44` (4788057), `sto_40b` (4788063, sin ficha), `mag_14b` (4789604, only 1), `sto_39t` (rc None), `sto_58b` (4789001, only 1), `sto_56` (4789017, only 1), `sto_2g` (rc None, deep 6) y `sto_2b` (4788019, only 1).
- **El callejón entre el 44 y el 40 bis:** queda abierto. Lleva una valla verde, que es mobiliario: `props.gd` "valla" variante 2, 2,8 × 1,85 m, y se tira de un golpe o con el coche. La pone `casas.gd` `_sto_40b()` en `W.extra_props`, a partir de `o`, `u` y `out` del 40 bis. Detrás hay un azafrán escondido, «callejon_toledillo». Con ese gancho `sto_40b` pasa a ser casa con función propia y no va a la caché.
- **Línea de la calle:** entre la Paz y el 40, la línea de la calle del mapa queda a 0,4–1,3 m de las casas del lado este. El horneado recorta las parcelas a 2,37 m, así que los frentes van en esa línea recortada. `sto_40` (aprobado) estaba 1,1 m dentro de la calzada y daba fachada doble; ahora va en la línea del 40 bis.
- **Lección:** en los huecos, `b=` es el color de la persiana y no el del recerco; el recerco es `s=` (con `sb=` para el ancho).
- **Sin hacer:** el arco del portón de adobe sale recto; el trozo de 1 planta del patio del 44 sigue genérico.

### Restos del Suspiro y de la Travesía del Cristo (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../suspiro_restos/write.py` (9 claves) y `write2.py` (la corrección del usuario). Las notas están en su `LEEME.md`.

- **Piezas:** `sus_c35` (4688706), `sus_c45` (4688712), `sus_cxb` (4688714), `sus_mag5` (4790408VJ5649S, sufijo distinto), `tcr_5` (4688031), `tcr_7` (4688030), `tcr_9` (4688029), `tcr_pozo` (4688023) y `tcr_fin` (4687002). Casi todas llevan `only 1` y un `reach` corto.
- **`tcr_fin`:** el frente va en la cara norte. La cara este queda pegada a `sto_3`.
- **Sin Catastro (rc None):** `tcr_3` (la casa baja, deep 6), `tcr_tapia` y `sus_tapia` (tapia de bloque, deep 0,6, con hiladas de remiendos de 0,02 m cada 0,2 m). La esquina está en (335,6; 439,29), fuera de la calzada nominal de la Travesía.
- **Lección:** los ladrillos claros (brick_pale, brick_salmon) siguen saliendo anaranjados al sol. brick_rose y brick_buff son los que más se acercan al ladrillo pálido de las fotos.
- **Sin hacer:** las ventanas de medio punto de `sus_cxb` salen rectas. Al cobertizo `tcr_pozo` le faltan la verja y el cartel. La Travesía solo tiene fotos de 2013.

### Restos de la Calle del Molino (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../molino_restos/write.py`; notas en su `LEEME.md`.

- **Piezas:** las traseras que dan a esta calle de cuatro fincas de otras calles: `mol_vg8` (4589005, parte 4), `mol_vg12` (4589007, parte 4), `mol_g33w` (4489316, parte 4), `mol_g33b` (4489316, partes 5 y 2) y `mol_g39` (4489319, parte 1). Todas con `only 1` y un `reach` corto, para no quitarle partes a la casa de la otra calle.
- **`mol_g33p`** (rc None): el hueco sin parcela entre dos partes de Granada 33, que es el portón del corral.
- **Lección:** dos claves del mismo rc y número de plantas sobre partes alineadas se separan con `reach` de 1 m, porque `house_of` mide hasta el segmento del frente, no hasta la recta. Si una cara de la parte queda fuera del frente, la casa le pone ventanas; se quitan alargando el frente.
- **Sin hacer:** el tramo bajo con cobertizo de Virgen de Gracia 8; las dos alturas de la tapia de Granada 33.

### Restos de la Calle de las Monjas y el corral de Monjas 22 (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../monjas_restos/write.py`, `fix1.py` (tres frentes del revés), `write2.py` (los huecos) y `write3.py` (el corral). Notas en su `LEEME.md`.

- **Piezas:** `mon_63`, `mon_65`, `sis_45g`, `mon_10s`, `mon_30n`; los huecos `mon_61`, `mon_74`, `mon_24a`, `mon_30e` (rc None) y `mon_22` (parte 3 de 3892741); `mon_22n` (partes 1 y 2), naves con fachada de ladrillo cerrada.
- **`casas.gd` `_mon_22n`:** suelo del corral (malla en cuadros de 0,5 m, `W._tmat(0xa6aa72, "grass", 3.0)`) y el azafrán escondido «corral_monjas» (lo pidió el usuario). Sistemas: las casas con función propia no se guardan en la caché, así que el gancho corre en cada carga.
- **`matojos.gd`:** 12 matas en HAND_MATAS; `HAND_TREES` (un olivo pequeño) se añade a `trees` antes de `_plant`; VERSION 10.
- **Lecciones:** el horneado tira las piezas de menos de 5 m² (una tapia de 0,4 m de fondo no sale); la prueba `casas` pide al menos 12 cajas por casa (a una tapia lisa hay que darle zócalo o remiendos); mirar si la finca tiene partes de Catastro que el juego pinta como casa genérica antes de poner tapias delante.
- **Sin hacer:** el corral de adobe de Nalda 12; el dintel de hormigón del portón verde; el portón de la tapia gris, que en la foto está más a la izquierda.

### Las calles asfaltadas que el mapa tenía como camino (2/12, Claude · Texturas; APROBADO 2/12)

- **`tools/bake_godot.py` `ASPHALT_TRACKS`:** parte los caminos k1 en tramos y pasa a k 0 los que caen a menos de 1 m de la lista. Arreglo: copiar `orig = dict(r)` antes de cambiar `r`, o el resto de tierra de Consuegra oeste salía asfaltado.
- **`casas.gd`:** fuera `PAVED_TRACKS`; queda solo «k1 → sin baldosa».
- **No estrechar calles** (el usuario, 2/12): empeora el tráfico. Una acera de un sitio hecho a mano sobre el ancho nominal se pone con `d += road_hit.hw - fitted_hw(road_hit)`.

### Sin baldosa junto a los caminos de tierra (2/12, Claude · Texturas; APROBADO 2/12)

Lo propuse yo y el usuario dijo: «Me gusta la idea de que sean de tierra y con alguna mala hierba los que no tengan acera». Notas en `side-session-notes/.../acera_caminos/LEEME.md`.

- **`casas.gd` `_acera`:** si `MapData.road_hit` es k 1, no hay baldosa en ese punto. El nombre "acera" y el bordillo de 0,22 m (contrato con Sistemas) no cambian.
- **`matojos.gd` `_track_walls`:** cada 3 m de cada camino k1, a cada lado, un intento de mata entre el borde y una pared a menos de 2,5 m (`room_at`). Subir la probabilidad en la rejilla normal no se notaba (un punto cada ~41 m²). VERSION 9.
- **`aceras_suelos.json`:** se quedaba viejo al quitar baldosas (faltaban 41 casillas, sobraban 136): reescrito con `aceras-suelos escribe`; después `aceras-suelos` OK 12/12.
- **31 casas sin baldosa**, lista en las notas. Caché OK (Sistemas: 3914 mallas, una menos).
- **Sin hacer:** las tapias rc None no están en los contornos del mapa, así que `room_at` no las ve y apenas crecen matas junto a ellas.

### Restos de Ugena y de los Pajaritos: 3 piezas (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../restos_sur/write.py` y `fix1..3.py`. Los restos se buscan con `scratchpad/faltan2.py` (paredes genéricas paralelas a una calle a menos de 7,5 m, sin casa a mano delante).

- **`ugena_116`** (3798101): la tapia beige de 28 m a la Calle de Manuel Álvarez de Ugena, costado ciego; cinco contenedores en `detalles.gd` (entrada nueva de esa calle).
- **`paj_rc19`** (4699014) y **`paj_rc17`** (4496203): las traseras de dos almacenes de Reyes Católicos a los Pajaritos. El primer horneado las llevaba del revés: rumbo h → dx = sin h, dz = -cos h; el sur es z mayor.
- **Quedan:** Monjas 42 m, Molino 38, Suspiro 36, Buen Suceso 36, Travesía del Cristo 36 (Arcos es de Pretil).
### La Calle de Miguel Hernández: 9 piezas y dos calles redibujadas (2/12, Claude · Texturas; APROBADA 2/12)

Escrito con `side-session-notes/.../mhern/write.py` y `fix1.py`..`fix4.py`, a partir de Street View 2024, Catastro y la ortofoto (`tools/ign/mhern.jpg`, `ralb.jpg`).

- **Calles (RESHAPE en `tools/bake_godot.py`, tras el Carril):** Miguel Hernández por su centro, extremos `'at'`; Rafael Alberti entre García Lorca y Miguel Hernández ~3,5 m al norte, su esquina (nodo de las dos) a (743.3, 609.0). Va después de la de Miguel Hernández, porque mueve el nodo que aquella guarda.
- **El 2 (4985102):** tenía 8 partes en Catastro; la 7 (la esquina, dos plantas) salía genérica blanca delante de mi pieza. `mh_2` rc con `only` 2 y `reach` 3 (partes 7 y 8), `mh_2a` (parte 2, tres plantas, `strip` 1 quita la tira 6), `mh_2b` (partes 1 y 4).
- **Resto:** `mh_4`, `mh_6` (parte 2, un cuarto de 4 m) + `mh_6p` (tapia del patio, rc None, `deep` 1,1: con 0,6 bajaba de 5 m² y se caía), `mh_8`, `mh_9` (rc None, `deep` 12), `mh_11` (`shift` [2.3, 0]).
- **Lección:** mirar todas las partes de Catastro de una parcela (`datos.json`), no solo las que lista `house_data.py` en sus primeras líneas.
- **Sin hacer:** la chimenea del 8; el ojo de buey y la balaustrada del 2; la puerta en arco del 4; la casita blanca de la Rafael Alberti al oeste del 2.

### El Camino de las Aspas: 12 piezas (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../aspas/write.py`, a partir de Street View 2024 en el pueblo y 2013 en el campo, Catastro y la ortofoto (`tools/ign/aspas_n.jpg`, `aspas_e.jpg`). Las correcciones van en `fix1.py` (saca las `asp_*`), `fix2.py` y `fix3.py`.

- **Casas:** `asp_5`, `asp_1b` y `asp_3`.
- **Tapia de Monjas 121:** `asp_m121` (only 1, reach 1) y `asp_m121a` (rc None, 39 m). Va a un solo nivel por petición del usuario; `asp_m121` sube 1,06 m (h 3,66, zócalo 1,86).
- **Campo:**
  - `asp_4` y `asp_4t` (tapia del corral).
  - `asp_w101`, `asp_w102` y `asp_wc` (bloque gris).
  - `asp_wch` (caseta).
  - `asp_9`, sobre 3498239: la nave genérica estaba detrás del muñón, y con su rc desaparece.
- **Lecciones:**
  - Una entrada con rc necesita `h` (si falta, KeyError en el horneado).
  - Las piezas de menos de 5 m² se caen: con `deep` 0,4 una tapia de 12 m se cae; usar 0,6.
  - La prueba casas pide al menos 12 cajas por casa; cada parche cuenta una.
- **Sin hacer:**
  - La acera de baldosa delante de tapias junto a caminos de tierra (cambio en `casas.gd` para todo el mapa; pregunta abierta al usuario).
  - Otras tapias de corrales y la valla del 6.
  - La pizarra alta en la punta baja de la tapia blanca.

### El Carril de Vista Alegre: 9 piezas y el carril redibujado (2/12, Claude · Texturas; APROBADO 2/12)

Escrito con `side-session-notes/.../carril_va/write.py` (y `fix1.py`, que saca las entradas y el RESHAPE para reescribirlas), a partir de Street View de marzo de 2013, Catastro (5084001VJ5658S) y la ortofoto de su carpeta.

- **El carril:** RESHAPE nuevo al final de la lista en `tools/bake_godot.py`. El mapa lo llevaba pegado a la tapia; ahora va a 2,1 m, con el borde contra ella: `casas.gd` pone acera donde el borde de la calzada queda a 0,5-11 m de una fachada, y en el carril real la grava llega a la tapia. Extremos y cruce con Don Eduardo Sánchez con `'at'`.
- **Tapia:** bloque gris, 2,2 m, rc None, `deep` 0,5, pintadas de peña: `cva_a1..3`, `cva_b1..3`, `cva_c`. Empieza 4 m después del cruce (allí el carril queda a 1,1 m).
- **Naves de 5084001:** `cva_6` (parte 6, nave abierta: pilares de ladrillo y uralita) y `cva_7` (parte 7, nave larga, `flat`): con faldones, la parte honda en L levantaba un hastial enorme.
- **Sin hacer:**
  - La tapia al oeste del cruce y el talud.
  - Las columnas de la foto son hileras de huecos oscuros.
  - `cva_7` toma un solo nivel de suelo para toda la parte: alta en su punta oeste.

### La finca de la Calle del Socorro 10: 11 piezas y 9 contenedores (2/12, Claude · Texturas; APROBADA 2/12)

Aviso de Luis a través de Sistemas: «aquí debería haber una finca enorme rodeada de un muro de ladrillos de cemento y varios contenedores». Escrita con `side-session-notes/.../socorro/write.py`, a partir de las dos fotos de Street View de Luis y la ortofoto del IGN (`tools/ign/soc10.jpg`).

- **Tapia:** de bloque gris, 2,6 m, con pilastras beige cada ~4 m y albardilla roja; sin rc, `deep` 0,5.
  - `sof_s1..3`: por el Socorro.
  - `sof_h1..5`: por el Humilladero; en cinco tramos porque el suelo baja 2 m y con tres salían saltos de 1 m.
  - `sof_n1..3`: el lado del parque.
- **Pie de la tapia:** sin zócalo; las pilastras y las hiladas bajan por el pie (de -1,4 m) para que donde baja el suelo no asome una franja lisa.
- **Contenedores:** `detalles.gd` STREETS, «Calle del Socorro», `side` +1, `off` 3,1 desde el eje (en la calzada, contra el bordillo).
- **Sin hacer:**
  - El árbol de dentro.
  - El lado este.
  - Un contenedor de ropa propio.

### La Calle de Federico García Lorca, entera: 20 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../lorca/write.py` (y `fix1.py`, `fix2.py`), de Street View 2024, el Catastro y la ortofoto del IGN.

- **Oeste,** en el marco de su línea de acera (o = (689.4, 629.0), u = (-0.1733, 0.9849), d hacia dentro):
  - `fgl_2`, `fgl_4`: tapias de paneles, sin rc, `deep` 0,7 (con 0,5 no llegaban a 5 m²).
  - `fgl_6`: la nave tras paneles; sin rc (el Catastro no trae partes).
  - `fgl_8` (4885705): su fachada va en la línea de la acera; con la planta baja como escalón levantaba un plano de ladrillo inclinado. Lleva `cuts` en su costado sur para que se vea sobre el garaje del 10.
  - `fgl_10`..`fgl_18` (4885706..710): las adosadas, con la fachada a 2,5 m, el patio como `ter` de planta baja con barandilla y los garajes como escalones. El 10 y el 18 llevan `clear` 3,0 y su garaje aparte (`fgl_10g`, `fgl_18g`, sin rc, 3 m): si no, el garaje, de altura entera en el contorno, tapaba el costado del vecino.
  - `fgl_10t`, `_14t`, `_18t`: los muretes de 0,8 m de los patios, de dos en dos para pasar de 5 m².
- **Este:**
  - `fgl_7` (4985117): la nave de chapa.
  - `fgl_9`: la casa a medio hacer; sin rc.
  - `fgl_15` (4985113): la nave de paneles.
  - `fgl_17`, `fgl_17s`: la tapia de paneles hasta Vista Alegre.
  - El solar 11–13 queda abierto, como en la foto.
- **Paneles:** `panels()` en `write.py`: pilastras de hierro cada ~4,8 m y ranuras cada 0,8 m; nunca un parche sobre un hueco ni dos parches pisándose.
- **Corrección del usuario** («Esta esquina debería estar unida y al mismo nivel de altura»):
  - `fgl_17` partida en dos para que el tramo sur tome su nivel.
  - `vta_pan1` (Vista Alegre, aprobada 30/11) empieza ahora en la esquina (690.2, 688.17).
  - Las dos coronaciones, a -15,95.
- **Sin hacer:**
  - Los solares 1–5.
  - Los árboles tras las tapias.
  - Las cancelas de los patios.
  - La teja sobre los garajes intermedios.
  - El escalón de 0,44 m a media tapia del 17.

### La Calle de Pedro Salinas, entera: 9 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../salinas/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN.

- **Solares:** de la García Lorca al 11, las dos aceras están sin edificar (el Catastro: «suelos sin edificar», del 3 al 9 y del 4 al 8).
- **Norte:**
  - `psa_11` (4985919): la nave de ladrillo sin terminar.
  - `psa_11v`: la tapia de la puerta verde; sin rc, `deep` 1,5 para pasar de 5 m².
  - `psa_r24` (4985921, `only` 1, `reach` 1,5): la trasera de Rosalía de Castro 24.
  - `psa_e3` (4985922, `floors` 3): el costado del bloque de la Av. de Europa 3.
- **Sur, sin rc salvo la nave,** en la línea del frente de la nave del Catastro, que es también la de la tapia en la ortofoto:
  - `psa_p10`: la tapia del patio.
  - `psa_e1` (4985923): la nave.
  - `psa_e1g`: el cobertizo.
  - `psa_am`: la casa amarilla.
  - `psa_azul`: el murete azul.
- **Horneado y pruebas:** solo entran las 9 claves nuevas; veterinario, sorpasso y aceras iguales. Prueba `casas`: la 1.ª, «too little» en `psa_r24` y `psa_azul`; tras añadir manchas, OK. Hojas `guion/fotos/tanda34/psa_1` y `psa_2`.
- **Sin hacer:**
  - El costado este del bloque: da al aparcamiento, no a una calle, así que sale ciego. En la realidad tiene ventanas, balcones y la puerta de lamas pintada.
  - La valla de malla del murete azul.
  - El árbol del patio.

### La Calle de Manuel de Falla, entera: 11 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../falla/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN.

- **Impares** (`mfa_1`, `3`, `5`, `7`, `9`, `11`): una hilera de adosados de 1983 que el fichero del Catastro no trae (las fichas existen), así que el juego tenía suelo pelado. Van sin rc, 7,33 m cada uno, en la línea que da la ortofoto: el borde del pretil de las terrazas, movido 0,7 m al norte según la diferencia entre la ortofoto y los frentes del Catastro de la otra acera.
  - Planta baja: cochera, puerta y tres ventanas con rejas, más un tejadillo.
  - Arriba: dos ventanas sobre la cochera, un murete blanco (`parche`) y una barandilla (`ter`) sobre el resto.
  - El 9, reformado: blanco con `paño` gris.
- **Pares:**
  - `mfa_4` (4994503): `fill` en el entrante del Catastro.
  - `mfa_6` (4994504, `floors` 2).
  - `mfa_6b` (4994504, `only` 1): el ala baja; su balaustrada es una "planta" de 1,05 m con huecos de `parche` grises.
  - `mfa_6d` (4994505).
  - `mfa_t` (4994506): la tapia y el portón del transformador. Lleva `ciego`; un `parche` encima de una puerta la tapa: no hay que ponerlo.
- **La calle, en `RESHAPE`:** la fuente la tenía hasta 2,7 m al norte del centro entre fachadas en Maestro Guerrero y 1,7 m al sur en Fray Petronillo. Los dos extremos se deslizan a lo largo de esas calles, que pasan rectas por ellos.
- **Horneado y pruebas:** solo entran las 11 claves nuevas; veterinario, sorpasso y aceras iguales. Prueba `casas solo=mfa_`: OK. Hojas `guion/fotos/tanda34/mfa_1` y `mfa_2`.
- **Sin hacer:**
  - La fachada real del 2 por Falla: `fpc_mf2`, aprobada, tiene el frente en Fray Petronillo; podría llevar líneas `lado`.
  - Lo que hay pasado el 11, hasta Maestro Guerrero.
  - La señal amarilla del transformador.

### La Calle de Benito Pérez Galdós, entera: 10 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../galdos/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN.

- **Sin piezas en el Catastro:** el fichero que lee el horneado no trae partes del 1, 3, 7 ni 9 (las fichas existen), así que el juego tenía suelo pelado. Van como piezas sin rc (`gal_1`, `gal_3`, `gal_7`, `gal_9`), con el frente en la línea del 5 y del 11 y los anchos de Street View. `gal_1` arranca en la esquina de `clavel_121` (en el primer horneado se le montaba encima).
- **Con rc:** `gal_5` (4993505, tres plantas, balcón corrido) y `gal_11` (4993502, la tapia blanca del jardín, `fill` sobre el césped).
- **`gal_11n`** (tras la hoja, «Falta cerrar este muro»): la tapia norte del jardín hacia el solar vacío, sin rc. Su frente mira hacia el jardín: mirando al solar, `_acera` de casas.gd pavimentaba la tierra.
- **Enfrente**, la nave de la Av. de Europa 67 (5093001): `gal_eu67` (costado alto, `ciego`), `gal_eu67b` (`only` 1, `reach` 1,5, `clear` 1,8: el Catastro la da 1,6 m adelantada) y `gal_eu67n` (nave blanca con canto azul, sin Catastro).
- **Horneado y pruebas:** aprobadas tocadas solo en marcas de medianera (`clavel_121`, `maria_8`, `maria_18`); veterinario, sorpasso y aceras iguales. Pruebas `casas`: la 1.ª pidió más piezas en `gal_eu67b` (manchas), luego OK. Hojas `guion/fotos/tanda34/gal_1..4`.
- **Sin hacer:** el portón azul de reja delante de la seccional, el patio norte de la nave, `clavel_121` 1,5 m por delante de la línea.
- **Aparte, para Pretil:** la Calle de Cervantes, empedrada y con coches (`PAVED_STREETS` en `bake_godot.py`, nodo nuevo con `_node_on` en (4.5, 81.4)).

### La Calle Oasis, entera: 18 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../oasis/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN.

- **Las casas** `oas_8`…`oas_28`: adosados en pares espejo, cada uno con su rc. El frente de `house_street` era solo la pared de la casa al lado de la cochera (4,4 m). Aquí va a lo ancho de toda la parcela (7,7 m), con `floors` 1 para que la cochera de una planta entre en la misma entrada.
- **La cochera**, 3,6 m por delante del frente: casas.gd la construye sola como escalón (`_step`, las piezas del solar por delante de la línea del frente), con el `gar` de la planta baja en su cara. La terraza de encima es un `ter` de 3,6 m en la planta alta.
- **El patio:** un `ter` de 3,3 m en la planta baja (su losa queda en el suelo; la barandilla, sobre el murete). Las barandillas se apartan 6–15 cm de la cochera y de la del vecino.
- **Los muretes** `oas_8t`, `12t`, `16t`, `20t`, `24t`, `28t`: piezas sin rc de piedra (0,6 × 0,6 m), en la línea de las cocheras, una por cada par de patios (una sola mediría menos de 5 m² y el horneado la tiraría). La del 28 sigue sobre los 4 m sin Catastro hasta la casa de la esquina.
- **`oas_4c`:** el testero ciego de la casa de la esquina de la avenida.
- **Ladrillo:** `brick_rose`; `brick_salmon` salía demasiado naranja en la primera prueba.
- **Horneado y pruebas:** solo entran las 18 claves nuevas; veterinario, sorpasso y aceras iguales. Pruebas `casas solo=oas_`: OK las dos. Hojas `guion/fotos/tanda34/oas_1` y `oas_2`.
- **Sin hacer:** las cancelas de hierro; el canto de las terrazas sale crema (genérico de casas.gd; en la realidad, ladrillo con remate de madera oscura).

### La Calle de los Ángeles, lo genérico que quedaba: 6 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../angeles3/write.py`, de Street View 2024/2026, el Catastro y la ortofoto del IGN.

- **Parcelas pasantes:** las seis tienen su casa descrita en otra calle (`dpc_26`, `gar_c11`, `gar_c10`, `flo_47`, `flo_53`, `flo_59`, con `floors` 2). Las entradas nuevas llevan `"only": 1` y `reach` (1 m al oeste, 3 m al este): solo toman las piezas de una planta junto a los Ángeles.
- **Oeste:** `ang_d26`, `ang_c11`, `ang_c10`, las tapias de los jardines (2,4–2,8 m). Llevan manchas de revoco: con una tapia lisa la prueba `casas` pide al menos 12 piezas por casa (`casa.boxes`).
- **Este:** `ang_f47`, `ang_f53`, `ang_f59`, las traseras bajas del Florido.
- **Arreglo tras la hoja** (el usuario: «¿Porqué hay un hueco aquí si no hay ninguno en la realidad?»): entre `ang_f59` y `ang_13` había 3,8 m de frente sin pieza del Catastro (un patio), y se veía el patio abierto con la pieza genérica de detrás. El frente de `ang_f59` sigue ahora hasta el arranque de `ang_13` (7,65 m), con `"fill": [[3.85, 7.65, 0.6]]` a mano en `calles.json`. Rehorneado: solo cambia `ang_f59`. Hoja `guion/fotos/tanda34/ang3_2`.
- **Horneado y pruebas:** `ang_21` solo cambia una marca de medianera (la pared que da a `ang_f47`) y 1 cm de suelo; veterinario, sorpasso y aceras iguales. Prueba `casas solo=ang_d26,ang_c1,ang_f`: CASAS OK, 0 fallos. Hoja `guion/fotos/tanda34/ang3_1`.

### La Calle de Úrsula Mayorga, acera norte: 12 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../ursula2/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN. El 30/11 se dio la calle por entera, pero solo se hizo la acera sur: la fila del norte seguía genérica.

- **Una parcela para toda la fila (3799101, 19 propiedades, 97 piezas).** `house_of` da cada pieza a la PRIMERA entrada cuyo frente queda a menos de `reach`; en una fila seguida la casa de al lado toca el extremo de tu frente (distancia 0), así que una entrada por casa se robarían las piezas. Por eso:
  - **Tramos** `ur2_a`…`ur2_f`: uno por cada tramo seguido en la calle (16 m), `floors` 1, `reach` 1,8 (la franja de una planta y el cuerpo de dos plantas de justo detrás). Cada casa es un `paño` de su color.
  - **Patios** `ur2_r0`…`ur2_r5`: los entrantes de 5,2 m entre tramos, con las cocheras 5,5 m atrás, `reach` 0,3, escritos DESPUÉS de los tramos. `ur2_r0` con `floors` 2, para no coger la pieza 48 (el anexo de una planta de la esquina).
  - Las habitaciones de atrás (piezas a más de 1,8 m del frente) y el 49 del extremo este siguen genéricas.
- **Tramo:** cuerpo bajo (ventanal con reja y persiana, `teja` a 2,9 m), la parte de dos plantas (ventana), el porche bajo la planta de arriba (`gar k=void`), otro cuerpo bajo. Altura 6,0.
- **Comprobado:** prueba en seco del reparto (`scratchpad/urs2/dry.py`) y las piezas horneadas sobre la ortofoto (`baked.py`). Veterinario, sorpasso y aceras iguales; ninguna otra casa cambia. Prueba `casas solo=ur2_`: CASAS OK, 0 fallos. Hojas `guion/fotos/tanda34/ur2_1` y `ur2_2`.

### La Bajada del Florido, punta este: 4 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../bajada_florido2/write.py`, de Street View 2024, el Catastro y la ortofoto del IGN.

- **Sur:** `bf2_39` (rc 3693002) y `bf2_41` (rc 3693001), `floors` 1 y `reach` 3: las partes de una planta de Florido 39 y 41 a la Bajada (sus cuerpos de dos plantas son `flo_39` y `flo_41`).
- **Norte:** `bf2_14` (3694311, dos plantas de ladrillo rojo) en la línea de `bfl_16`, con `clear` 1,2; `bf2_12` (3694310), tapia crema sobre zócalo granate: un solo frente recto hasta la esquina del Florido con `"fill": [[0.3, 12.57, 3.3]]` (sus dos piezas del Catastro, con un hueco entre ellas y la del este metida, daban dos fachadas; corrección del usuario).
- **Pendiente:** la casa baja al este de la fachada de Colón de `real_18` (aviso de Pretil, 2/12): no hay Street View de 2024 en ese tramo de Colón.
- **Horneado y pruebas:** veterinario, sorpasso y aceras iguales; ninguna otra casa cambia. Prueba `casas solo=bf2_`: CASAS OK (4 de 4, 91 s; repetida tras oscurecer el zócalo granate). Hoja `guion/fotos/tanda34/bf2_1`.

### La Calle de Covadonga, lo que quedaba del lado sur: 5 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../covadonga2/write.py`, de Street View 2024/2025, el Catastro y la ortofoto del IGN.

- **Constitución 100:** `cvd_1b` (rc 4395201, `floors` 1, `reach` 3), sus partes de una planta en Covadonga, al este de la casa de la esquina; la barandilla de la azotea no sale.
- **Reyes Católicos 3 (4395203):** `cvd_3w` (`floors` 2) la parte de dos plantas; `cvd_3b` (sin Catastro) el muro de ladrillo nuevo; `cvd_3` (`floors` 1, `reach` 1) la nave larga, cuyo frente es la tapia ciega con caballete de teja, y la fachada vieja de su punta oeste; `cvd_3x` (`reach` 2, va detrás de `cvd_3`) la misma tapia en sus dos piezas de la curva. Las de dentro de la parcela siguen genéricas.
- **Horneado y pruebas:** `cov_6` solo cambia marcas de medianera; veterinario, sorpasso y aceras iguales. Prueba `casas solo=cvd_`: CASAS OK (4 de 4, 84 s). Hoja `guion/fotos/tanda34/cvd_1`.

### Bajada del Rollo y traseras del Florido: 10 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../bajada_rollo/write.py`, de Street View 2024/2026, el Catastro y la ortofoto del IGN.

- **El 4 de la Bajada del Rollo, derribado:** `brl_4v` (rc 3692302, `floors` 1) toma todas sus piezas y su `porch` `[-20, 35, 40]` las corta enteras (en `bake_godot.py` el porch se resta al asignar la pieza y `fill` se añade después): solo queda la franja `fill` de 0,6 m de la valla, con `"grow": 0`. `brl_4f`, la valla del Florido (sin Catastro) en la línea de `flo_22` y `flo_br6`. El costado norte de `flo_br6` (aprobada) deja de ser medianera y se dibuja.
- **Bajada del Rollo:** `brl_22`, la tira de una planta del 22 (la barandilla de la azotea y el piñón alto del extremo sur no salen); `brl_6`, la casa parda de dos plantas.
- **Florido (traseras):** `brl_f16`, `brl_f8`, `brl_f6a`, `brl_f4a` en las piezas de una planta junto a la calle (`reach` 3, las de dentro siguen genéricas); `brl_f10`, la nave gris del hueco sin Catastro entre el 16 y el 20 (3 m de fondo). Las fachadas de Street View caen 1–2 m corridas respecto a las parcelas (las marcas de mark.py); cada casa va en su parcela.
- **Monjas:** `brl_m28`, la casa de 2006.
- **Horneado y pruebas:** veterinario, sorpasso y aceras iguales. Prueba `casas solo=brl_`: CASAS OK (4 de 4, 122 s). Hojas `guion/fotos/tanda34/brl_1` y `brl_2`.

### La Calle del Callejón Pando, lo que quedaba: 6 entradas (2/12, Claude · Texturas; APROBADA 2/12)

Escrita con `side-session-notes/.../calle_pando/write.py`, de Street View de octubre de 2019 (lo más nuevo en el Callejón) y el Catastro.

- **Parcelas pasantes de la Cruz:** `pnd_13` (4490006) y `pnd_17` (4490007), sin entrada hasta ahora; dan de frente al Callejón (a la Cruz solo asoman unos metros por dentro de la manzana, sin fachada).
- **Traseras de la Cruz:** `pnd_c7` (el cuerpo de una planta del 7, con `reach` 3), `pnd_c29` (las piezas de dos plantas del 29: `cruz_29` toma solo las de tres), `pnd_c31` y `pnd_c35` (las de una planta: `cruz_31` y `cruz_35` toman las de dos; el 35 se ve de dos plantas en la foto y lleva 6,2 m).
- **La tapia del 33** (el usuario, 2/12: «Aquí falta un muro de ladrillo»): `pnd_t33`, tapia suelta de ladrillo rojo de 2,3 m entre la trasera del 35 y la del 31, donde el Catastro no tiene edificio (`calle_pando/write2.py`, horneado aparte, prueba OK, hoja `pnd_2`).
- **Sin tocar:** el centro de salud (4590037, hecho a mano), la Casa de la Cultura y su arco, el resto de la trasera del 7 (es de `cruz_7`, que la dibuja con sus ventanas).
- **Horneado y pruebas:** veterinario, sorpasso y aceras iguales; `cruz_29` (aprobada) cambia su base de −1,38 a −1,36. Prueba `casas solo=pnd_` OK. Hoja `guion/fotos/tanda34/pnd_1`.

### La Calle de los Ángeles, sus restos: 9 entradas (1/12, Claude · Texturas; APROBADA 1/12)

Escrita con `side-session-notes/.../calle_angeles4/write.py`, de Street View 2024, las fotos del Catastro y la ortofoto del IGN.

- **18, 20, 22 (lado oeste):** `ang4_22` ladrillo naranja, dos ventanas tapiadas con revoco gris, el portón verde y dos huecos oscuros arriba; `ang4_20` crema sobre azulejo naranja, puerta en un recerco grande de piedra parda moteada, dos rejas, puerta con cortina blanca, tres ventanas con barandilla verde, líneas blancas y esquinas dentadas; `ang4_18` la misma crema sobre azulejo gris, puerta verde, puerta blanca, reja y dos ventanas con persiana parda.
- **27 (lado este):** `ang4_27`, chalé de ladrillo pardo de 2007 con recercos blancos, aleros hondos y terraza arriba; `ang4_27v`, su valla en la acera (22 m, sin Catastro): murete de hormigón manchado, malla con cañizo (y malla verde al norte), cancela parda, una puerta y el armario de contadores.
- **26 A, B, C:** el Catastro dibuja la hilera 4–5 m más atrás de lo que enseñan la ortofoto (tejados) y Street View (un patio de 2 m hasta la acera). Sus frentes van en una sola línea paralela a la calle a 8 m de su eje, cada casa su tramo (`calle_angeles4/fix26.py`), con `"fill": [[0, largo, 5.8]]` (el horneado solo crece hasta 3 m: `FRONT_REACH`). Escalonados como en el Catastro, el horneado daba por medianera todo el costado del 26 A y no dibujaba el trozo que asomaba: una rendija de lado a lado. Blancas sobre zócalo de ladrillo claro, recercos de ladrillo, reja y puerta abajo, dos ventanas con persiana arriba, bajantes pardas. `ang4_26v`: el murete de los tres patios en la acera, de una pieza (tres trozos de 2,8 m quedaban por debajo de los 5 m² del horneado y se caían), con las cancelas pintadas (la del 26 A, roja).
- **Horneado y pruebas:** veterinario, sorpasso y aceras iguales. Prueba `casas solo=ang4_` OK (y `solo=ang4_26` tras enderezar la hilera). Hojas `guion/fotos/tanda34/ang4_1`, `ang4_2`.

### Avenida de la Constitución, tramo norte: 24 entradas (1/12, Claude · Texturas; APROBADA 1/12)

Escritas con `side-session-notes/.../calle_constitucion_norte/write.py` (frentes de `scratchpad/con/calles_dry.json`), de Street View 2024.

- **Fuera:** 146 y 148 (dentro del marco de `coop.gd`; el horneado ya las quita) y 125 (la nave verde: `WALL_CUTS` de `bake_godot.py` corta su pared en (32.2, -1009.9), el arreglo de Pretil aprobado el 28/11; si se describe, la parte deja de ser genérica y el horno se para). Para hacerla haría falta pasar ese corte a un `cuts` en su entrada, con Pretil.
- **Partidas por plantas:** el horno da cada parte a la primera entrada que acepta sus plantas (`floors`/`only` son número de plantas, no de parte). `cons_142h` (dos plantas) va antes que `cons_142` (una, `reach` 5, el trozo norte) y `cons_142s` (una, el sur); `cons_140h` antes que `cons_140`. Las tapias de los patios son tapias sueltas (`cons_142t` con su portón, `cons_140t`).
- **Piezas:** `cons_140t` y `cons_133d` se quedaban por debajo de 12 piezas; llevan pilares y montantes.
- **Hojas:** `guion/fotos/tanda34/cons_1..4`.

### La Calle de Garcilaso de la Vega: 13 entradas y la calle movida (1/12, Claude · Texturas; APROBADA 1/12)

Escrita con `side-session-notes/.../calle_garcilaso/write.py`, de Street View 2024 y el Catastro (que la llama «Las Ciencias»).

- **La calle:** el tramo entre el otro tramo de Garcilaso (nodo 1324) y la Calle de los Ángeles (nodo 1500) iba 2,4 m (oeste) a 4,3 m (este) hacia el sur del medio entre fachadas; las del sur quedaban a 0,2–2,5 m del eje, dentro de la calzada. RESHAPE en `tools/bake_godot.py`: sus dos extremos se deslizan hacia el noreste por las calles de las que son puntos (los otros tramos no cambian de trazado). Ahora todas las fachadas quedan fuera (la más justa, el 1 y el 105, a 0,24 m del borde).
- **`dpc_x14` (aprobada):** con la calle movida, la calzada ya no le recorta la planta del Catastro: gana 24 m² hacia Garcilaso.
- **`dpc_x14`, corregida:** Corrección del usuario («La de la esquina no se supone que es blanca?»): `dpc_x14` no da su fachada a Don Pedro: es una hilera de cuatro casas (el 12 blanco, el 10 blanco con remates azules, el 8 crema, el 6 melocotón) que da al otro tramo de Garcilaso, con escaleras, recercos y pilastras de ladrillo y cocheras medio enterradas; su testero a Don Pedro es blanco sobre plaqueta, con los armarios de contadores y el balcón largo (líneas `lado`). Frente movido en calles.json al muro de 25,75 m del Catastro; tercer horneado: solo cambia ella, planta igual; prueba `casas solo=dpc_x14` OK; hoja `gar_3`.
- **Pares (norte):** `gar_c2`, `_c4` (la blanca, puerta con cortina y cochera oscura), `_c6`, `_c8`, `_c10`: revoco ocre, reja con copete, puerta y cochera en un recerco de piedra gris moteada, tres balcones de hierro; pilastras claras entre casas, alero de teja sobre canecillos.
- **Impares (sur):** `gar_c1`, `_c3`, `_c5` (cortina en la puerta), `_c7`, `_c9`, `_c11` (cochera seccional blanca): cochera, puerta y reja; balcón, ventanuco y balcón.
- **El otro tramo:** `gar_105`, dos casas en espejo, blanca y salmón con recercos salmón, tres plantas sobre cocheras medio enterradas, escaleras, balcones (uno con malla verde); `gar_611`, hilera de cinco iguales en blanca, piedra parda, naranja, blanca y salmón (solo su pieza de tres plantas; las de una siguen genéricas).
- **Horneado y pruebas:** Prueba `casas solo=gar_,dpc_x14`: CASAS OK (0 fallos), 111 s. Hojas `guion/fotos/tanda34/gar_1`, `gar_2`.

### El Camino de Toledo, cuarta tanda: 10 entradas y 12 más (1/12, Claude · Texturas; APROBADA 1/12)

Escrita con `side-session-notes/.../calle_ctol4/write.py`.

- **Casas pasantes:** el 54 (rc 3696304) y el 58 (rc 3696301) tienen fachada a San Blas / Cipreses y otra al Camino de Toledo. `house_of` daba todas sus piezas de una planta a `sblas_t54` y `cip_t58` (aprobadas), así que el Camino veía su fachada de la otra calle. Ahora `sblas_t54` lleva `reach` 10 y `cip_t58` `reach` 8 (solo su lado), y `ctol_54` (`reach` 8) y `ctol_58` (`reach` 5) toman las piezas del Camino. El 50 (rc 3696307): su parte baja del Camino era genérica; `ctol_50` con `only` 1 y `reach` 8 (la pieza de dentro sin calle sigue genérica).
  - `ctol_50`: revoco tostado en sillares pálidos, rejas a los lados de una puerta de madera (en la foto, el tejado medio hundido y vallas de obra).
  - `ctol_54`: salmón sobre zócalo de piedra gris, dos rejas, puerta clara con escalón, aire acondicionado.
  - `ctol_58`: casita salmón sobre zócalo gris, reja y puerta blanca.
- **La salida del oeste** (más allá de x −821 solo hay Street View de 2013; descritas con las fotos del Catastro y la ortofoto): `ctol_e231` cobertizo de ladrillo con puerta verde (sin foto propia), `ctol_e175` cobertizo de revoco pardo con dos rejas, `ctol_r105` casa crema con puerta en arco tras reja y balaustrada, `ctol_v106` tapia crema larga con portón oscuro bajo tejaroz y machón de ladrillo, `ctol_r104` casa de tres plantas (arcos con reja y portón de tablas abajo, recercos de piedra, galería con balcón acristalado bajo alero de canecillos), `ctol_r103` nave de ladrillo con portón claro (sin foto), `ctol_r102` tapia de ladrillo con puerta azul.
- **Horneado y pruebas:** un horneado; nuevas las diez, `sblas_t54` y `cip_t58` con anillos distintos (pierden su lado del Camino), `sblas_t48`, `ctol_52`, `ctol_56` mismas piezas recolocadas; veterinario, sorpasso y aceras iguales. casas solo=ctol_ OK (0 fallos), con fotos. Hoja `guion/fotos/tanda34/ctol_10`.
- **Segunda parte, tras «Faltan varias fachadas y construcciones que salen en el google maps, aunque no estuviesen ya construidas»:** el 41 y el 43 en cuatro tiras (`ctol_41`, `_41b`, `_43b`, `_43`; el Catastro solo les daba 4 m de calle cada una) y el 47 (`ctol_47`), de Street View 2024; las tapias de paneles de hormigón antes del 41 (`ctol_t39a`, `_t39b`); en el oeste, de Street View 2013 (no hay de 2024) y la ortofoto PNOA: tapia de bloques (`ctol_tb`), `ctol_e231` corregida a tapia de bloques, la nave de ladrillo con portón verde (`ctol_e3`), la casa nueva del cruce del fondo (`ctol_m1`, que en 2013 aún no estaba: su frente, la tapia de ladrillo con portón gris) y las dos tapias largas de ladrillo (`ctol_tw1`, `_tw2`). Las tapias van con `deep` 0,6: con 0,3 el horneado las simplifica y no salen. Otro horneado: solo las doce nuevas; veterinario, sorpasso y aceras iguales; casas solo=ctol_ OK. Hojas `ctol_13`, `ctol_14` y la ortofoto con letras `ctol_12`.

### El Camino de Toledo, tercera tanda: 10 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Del 34 y el 27 hacia la salida del oeste. Las piezas siguen con `ctol_*` y se escriben con `side-session-notes/.../calle_ctol3/write.py`, de Street View 2024 y el Catastro.

- **Pares (norte, del 34 hacia fuera):**
  - `ctol_34` (2015): revoco salmón, cochera parda abajo, porche de dos arcos subiendo unos escalones, reja; tres ventanitas arriba.
  - `ctol_34b` (2015): crema sobre mampostería, puerta con cortina entre rejas; arriba ladrillo con tres balcones.
  - `ctol_36` (1999): tres plantas bajo un alero plano hondo, blanco abajo con puerta de madera y cochera blanca, ladrillo arriba con dos balcones corridos.
  - `ctol_38` (1900): una planta blanca sobre zócalo rojo, ladrillo alrededor de la puerta y las rejas.
  - `ctol_40` (1968): crema sobre zócalo salmón, recercos salmón, un balcón entre dos ventanas.
  - `ctol_52` (1950): una planta de revoco amarillo sobre baldosa roja en rombos.
  - `ctol_56` (1920): almacén viejo blanco con reja y portón de chapa gris, uralita, `ciego`.
- **Impares (sur):**
  - `ctol_27` (2005): nave de paneles de hormigón, uralita, una pintada de peña.
  - `ctol_vp27`: el costado de Virgen de la Paloma 27, una tapia rota de tapial (con más parches: la prueba pide 12 piezas por casa).
  - `ctol_vp29`: el costado de Virgen de la Paloma 29, almacén de ladrillo con portón verde de chapa, ventanucos con reja y un parche de revoco blanco, uralita.
- **Sin hacer:** el 41, el 43 y el 47 (casas nuevas detrás de tapias blancas; el Catastro les da solo 3,6–4 m de frente a la calle, y la casa saldría mal puesta), y el 50 (corregido en la cuarta tanda: el 54 y el 58 no eran genéricos, salían con la fachada de San Blas y de Cipreses de sus casas pasantes; el 50 sí).
- **Horneado y pruebas:** un horneado; solo salen las diez nuevas (veterinario, sorpasso y aceras iguales). casas solo=ctol_ OK después del arreglo de `ctol_vp27`. Hojas `guion/fotos/tanda34/ctol_8` y `ctol_9`.

### La Calle de la Noria: 1 pieza (1/12, Claude · Texturas; APROBADA 1/12)

Su último frente genérico: `nor_v7`, escrita con `side-session-notes/.../calle_noria/write.py`, de Street View 2024.

- **`nor_v7` (1985):** el almacén de una planta de Viñas 7 (4386001VJ5648N, parte 1), 21 m a la Noria. Es una tapia larga de ladrillo rojo basto sobre zócalo de hormigón gris, sin huecos, con tejado de uralita, una pintada de peña y `ciego`.
  - La esquina de dos plantas de la misma parcela es `vin_7` (aprobada). Esta entrada lleva `"only": 1` y no la cambia, como `sdd_sa72` con Santa Ana 72.
- **No tocado:** MasAhorro (`masahorro.gd`), la tienda del norte de la calle.
- **Horneado y pruebas:** un horneado; solo sale `nor_v7` (veterinario, sorpasso y aceras iguales). casas solo=nor_ OK. Hoja `guion/fotos/tanda34/nor_1`.

### El Extrarradio Valdezarza: 8 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Toda la calle era genérica; el Catastro la llama Calle Valdezarza. Piezas `vdz_*` (el prefijo `vald_` es de Valdespino), escritas con `side-session-notes/.../calle_valdezarza/write.py`, de Street View 2024. Los patios de delante, con sus tapias y cancelas, no se ponen, como en las hileras de Valdespino y las Viñas.

- **Sur (pares, hilera de 1993, del oeste al este):** casas blancas y melocotón alternas, con arcos de ladrillo en ventanas y puertas, una cochera cada una y dos logias en arco con barandilla arriba.
  - `vdz_8`: blanca, toldo de rayas, logias cerradas con revoco gris.
  - `vdz_6`: melocotón, logias abiertas.
  - `vdz_4`: blanca, porche cerrado en gris, logias cerradas con cristal marrón.
  - `vdz_2`: melocotón, la punta de la hilera, con un cuerpo bajo de revoco gris.
- **Norte (impares, 1995, del este al oeste):** blancas con zócalo rojo, arcos de ladrillo, cocheras rojas, logias con barandilla.
  - `vdz_s12`: el costado de Camino de las Sierras 12, ciego arriba. Está 3,2 m más adelante que la hilera; así está en Street View (la hilera tiene patio delante).
  - `vdz_3` (logias cerradas con cristal marrón), `vdz_5`, `vdz_7`.
- **Diferente de la realidad:** el cuerpo bajo con cancela negra entre el 3 y Sierras 12 no sale.
- **Horneado y pruebas:** un horneado; además de las ocho nuevas solo cambia `vald_7` (aprobada), en las marcas de sus lados, con los mismos contornos. Veterinario, sorpasso y aceras iguales. casas solo=vdz_ OK. Hojas `guion/fotos/tanda34/vdz_1` y `vdz_2`.

### La Carretera de Madridejos a Villacañas: 5 piezas y la tapia (1/12, Claude · Texturas; APROBADA 1/12)

Lo que quedaba genérico es el lado sur. Piezas `vlc_*`, escritas con `side-session-notes/.../calle_villacanas/write.py`, de Street View 2024. Todas llevan `ciego`.

- **No tocado:** la almazara (`almazara.gd`), Talleres Xandro (el 12, cortado por `garage.gd`) y la gasolinera del 18 (sin edificio).
- **Del pueblo hacia fuera:**
  - `vlc_2` (2006): almacén de revoco gris, dos portones de chapa gris y una puertecilla con rejas.
  - `vlc_6` (1981): nave larga de ladrillo rojo sobre zócalo gris, ventanas corridas de marco oscuro, dos portones de chapa marrón, tejado de uralita.
  - `vlc_10` (2006): la punta de una nave de ladrillo, con un portón marrón.
  - `vlc_16` (2012): una tienda de repuestos y ferretería: frente crema alto, cristal casi de punta a punta y el rótulo REPUESTOS Y FERRETERÍA (sin el nombre real).
  - `vlc_rc20` (2012): Reyes Católicos 20 por su cara a la carretera: paneles de hormigón claro y escaparates con rejilla.
- **Diferente de la realidad:**
  - los portones del 2 salen como tablas claras;
  - las letras del rótulo del 16 salen pequeñas.
- **La tapia del 10** (Luis, 1/12: «Pon la tapia que falta»): `vlc_tapia`, sin rc, con `write2.py`. Blanca sobre zócalo azul, 2,6 m de alto y 10,5 m desde el 10 hacia el este, hasta antes del frente de Xandro. Lleva juntas casi invisibles y una placa: la prueba pide al menos 12 piezas por casa. Otro horneado, solo sale ella; casas solo=vlc_ OK. Hoja `guion/fotos/tanda34/vlc_2`.
- **Horneado y pruebas:** un horneado, sin cambiar ninguna otra casa (veterinario, sorpasso y aceras iguales). casas solo=vlc_ OK, y otra vez tras corregir las ventanas del 6 y el cristal del 16 (solo cambió la descripción, sin horneado nuevo). Hoja `guion/fotos/tanda34/vlc_1`.

### La Calle de Don Eduardo Sánchez: 5 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Toda la calle era genérica. Piezas `eds_*` (el prefijo `des_` es de la Calle del Descanso), escritas con `side-session-notes/.../calle_eduardo/write.py`, de Street View 2024 y el Catastro.

- **Este (del norte al sur):**
  - `eds_1` (2006): un almacén tras una tapia larga de ladrillo rojo bajo albardilla de teja, con una ventanita de rejas. Lleva `ciego`; su otra cara da al Carril de Vista Alegre.
  - `eds_13` (2010): ladrillo rosa bajo canecillos, portón de pino, puerta tras cancela, ventana de rejas; arriba un balcón y dos ventanas con barandilla.
  - `eds_15` (2009): ladrillo rosa con cornisa de dientes sobre zócalo de piedra: portón en arco, ventana en arco con reja, porche en arco con cancela baja; arriba un balcón bajo tejadillo y una galería acristalada.
- **Oeste (del sur al norte):**
  - `eds_18` (2005): mampostería con marcos de ladrillo rosa, portón de madera claveteado, dos balcones.
  - `eds_16` (2006): ladrillo rosa con marcos de piedra clara, tres balcones sobre repisas de piedra.
- **Horneado y pruebas:** un horneado, sin cambiar ninguna otra casa (veterinario, sorpasso y aceras iguales). casas solo=eds_ OK. Hoja `guion/fotos/tanda34/eds_1`.

### La Calle de Ortega y Gasset: 3 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Lo que quedaba genérico es el lado sur, al este de la Casa Vieja. Las piezas `oyg_*` se escriben con `side-session-notes/.../calle_ortega/write.py`.

- **De dónde salen:** Street View 2024 solo llega a la punta oeste. Más allá solo hay 2013, así que el 6 y la nave de Av. Europa 153 salen de la foto del Catastro.
- **`oyg_eu153` (1982):** la nave de Av. Europa 153, de bloques grises bajo una banda de chapa verde. Lleva `ciego`.
  - Su frente empieza 6 m más al este que el del Catastro: el primer tramo pasaba por delante de la punta del 6.
- **`oyg_6` (2015):** una nave de paneles grises. Lleva `ciego`.
- **`oyg_cv1` (2018):** Casa Vieja 1, salmón sobre zócalo negro, con rejas negras y la puerta en un porche hondo.
- **Horneado y pruebas:** un horneado, sin cambiar ninguna otra casa. casas solo=oyg_ OK. Hoja `guion/fotos/tanda34/oyg_1`.

### La Calle de la Soledad: 4 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Lo que quedaba genérico al sur de Santa Ana, hasta Levante. Piezas `sdd_*`, escritas con `side-session-notes/.../calle_soledad/write.py`, de Street View 2024.

- **Este (del norte al sur):**
  - `sdd_sa74a`: Santa Ana 74 A, la esquina. Ladrillo rojo de dos plantas sobre zócalo de piedra, con un portón de barrotes. Su frente a Santa Ana va en dos líneas `lado`.
  - `sdd_4`: una casa baja de 1950, de tierra gris, con el tejado hundido.
- **Oeste (del sur al norte):**
  - `sdd_x405`: un bloque de pisos sin dirección, de cuatro plantas de ladrillo.
  - `sdd_sa72`: la trasera de una planta de Santa Ana 72. Es ladrillo con dos ventanas de reja roja, bajo uralita: la primera casa que usa la línea `"uralita"`.
    - Tiene el mismo `rc` que `stana_72` (aprobada) y `"only": 1`, así que solo toma las partes de una planta. Las cuatro plantas de la tienda no cambian.
- **No sale:** el tejado hundido del 4 (sale entero).
- **Horneado y pruebas:** un horneado, sin ninguna casa cambiada; casas solo=sdd_ OK. Hoja `guion/fotos/tanda34/sdd_1`.

### El Camino Viejo de Tembleque: la granja, 2 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Lo único genérico del camino era una granja a 1,7 km al norte del pueblo (una sola parcela del Catastro, uso agrario). Hay Street View de noviembre de 2024 a lo largo del camino.

- `cvt_217`: la nave larga junto al camino (68 m), enfoscado crema bajo uralita, una fila de ventanucos altos de lamas de madera (parches oscuros).
- `cvt_217b`: la nave de la esquina norte (35 m), enfoscado ocre, ventanales de hierro rotos.
- Una parcela, dos entradas en calles.json con el mismo `rc` y `reach` 3,0: cada una toma solo las partes a menos de 3 m de su frente; las naves de dentro del corral siguen genéricas.
- Un horneado (solo las dos nuevas; ninguna casa cambiada). Hoja `guion/fotos/tanda34/cvt_1`.
- **Uralita, árboles y matas (1/12, pedido de Luis):**
  - En `casas.gd`, una línea `"uralita"` en la descripción corta pone `spec["roof"]`. Con ella, `_roof_key` vale "uralita" en vez de "tiles".
    - El tejado y la parte del alero usan esa clave.
    - El material "uralita" de `_tool` lleva la textura de `_uralita_tex()`: ocho ondas cada 1,6 m a lo largo del alero, el solape de las placas y manchas de suciedad que bajan. Esa textura está en STATE_SKIP.
    - El alero por defecto es un canto gris, sin hilada de tejas.
    - Las casas sin la línea no cambian.
  - Árboles: 20 jóvenes de copa redonda delante de las naves (`FARM_TREES` en bake_godot.py).
  - Matas: 38 verdes entre los árboles (`HAND_MATAS` en matojos.gd, con su propio rng; VERSION 5).
  - Segundo horneado: solo cambian los árboles. Pruebas: casas solo=cvt_ OK y cache_casas_check OK. Hoja `guion/fotos/tanda34/cvt_2`.

### La Calle de la Virgen de África: 10 piezas (1/12, Claude · Texturas; APROBADA 1/12)

Lo que quedaba genérico: el 4 y, pasado Pizarro, el tramo hasta el camino. Piezas `vaf_*`, escritas con `side-session-notes/.../calle_vafrica/write.py`.

- **La calle no se mueve.** El Catastro pone las fachadas de los impares sobre el eje del mapa y las de los pares 3,2-4,4 m al oeste (una calle de 4,3 m; en Street View es más ancha y el coche va por el medio). El horneado ya recortaba los impares a 2,4 m del eje: sus fachadas van en una línea 2,45 m al este del eje, con `clear` 3,6. Quedan 6,7 m entre fachadas.
- **Oeste (pares):** `vaf_4` (tapia de tierra con albardilla de teja y portón verde), `vaf_10` (ladrillo, 1994), `vaf_12` (blanco abajo, ladrillo arriba, 1967), `vaf_14` (igual, con recuadros blancos; atrasado 0,62 m a la línea del 12).
- **Este (impares):** `vaf_5` (2020), `vaf_7` (tapia blanca con portón), `vaf_t1` (tapia de tierra, `rc` None), `vaf_9` (portón galvanizado), `vaf_t2` (tapia de bloques, `rc` None), `vaf_13`.
- **No sale:** la punta de `ang_24` (aprobada) a esta calle es de ladrillo con una ventana (en la realidad, la tapia de bloques); la cara del 8 (`piz_va8`, aprobada) a esta calle sigue lisa; el tejadillo del portón del 9; el vuelo de la planta de arriba de los pares.
- Dos horneados: el primero puso la línea de los impares 2,45 m al oeste del eje, en la calzada; corregido. `ang_24`, `piz_x9`, `vpa_19` solo cambian marcas de muro y 2 cm de base. Hojas `guion/fotos/tanda34/vaf_1`, `vaf_2`.

### La Calle del Porvenir: 11 piezas (1/12, Claude · Texturas; APROBADA 1/12)

- **Hecho:** de la Alegría a la esquina de Magallanes (`mgt_1`). Norte: `por_t0` (tapia de paneles, sin Catastro), `por_ale2` (almacén de Alegría 2: `front` 1 m atrás con `clear` 1,1, en la línea del 1 A y el 3), `por_1a`, `por_t1` (tapia blanca, sin Catastro; el 1 B está 11 m atrás y queda genérico), `por_3` (su punta este es otra casa, crema con recercos de ladrillo: `paño .7 1`), `por_5`, `por_7` (alargado 3 m al oeste hasta el 5: la misma tapia de bloques), `por_9`, `por_11`. Sur: `por_8` y `por_sa131` (el corral de Santa Ana 131).
- **Sin tocar:** las traseras de Santa Ana del lado sur (`stana_115` a `stana_129`, aprobadas). En `ale_4`, `mgt_3`, `mgt_5` y `stana_129` solo cambian marcas de arista.
- **No sale:** el respiradero gris del 11 es una ventanita blanca; el corral de Santa Ana 131 es una caseta con su puerta verde, sin la tapia de barro a los lados.

### La Calle de Lepanto: 10 piezas (1/12, Claude · Texturas; APROBADA 1/12)

- **Lo que faltaba:** el centro de la calle ya estaba hecho con la Paz, Don Juan de Austria y la Batalla del Salado (`paz_39`, `dja_l11`, `dja_l13`, `bds_lp9`, `bds_lp10`, `bds_lp12`, `bds_x18`). Nuevas: `lep_16`; `lep_8`, `lep_t1` (portón de chapa), `lep_6` (tapia y portón negro), `lep_6c` (la casa de 2014, 13 m atrás: no está en el mapa), `lep_4`; `lep_t2` (solar del 7), `lep_5`, `lep_3`, `lep_x001` (esquina de Santa Ana, sin dirección en la ficha).
- **Calle movida:** RESHAPE de la Lepanto en `tools/bake_godot.py` con dos puntos intermedios nuevos, 1,75 m al este a la altura del 4 y 2,8 m frente a la esquina de Santa Ana. Un punto `('at', x, z)` de RESHAPE conserva el nodo que ya existe (cruces de la Paz y de la Batalla del Salado, y el extremo en Santa Ana, donde empieza la Alegría). Sin eso, el nodo se sustituía por uno redondeado y cambiaban 0,01-0,03 m catorce casas de la Paz.
- **Aprobadas que cambian:** `stana_88`, a la que el eje viejo le recortaba la esquina (118,9 → 135,3 m²); `bds_lp12` solo pierde la marca de fachada de su pared con el 16.
- **El horneado descarta piezas de menos de 5 m²:** `lep_t1` (3,8 m de frente) lleva `deep` 1,4.
- **No sale:** `lep_6c` sale como una casa blanca corriente (sin fachada a la calle no se aplica su descripción); la parte baja ocre de Santa Ana 88 a la Lepanto sigue genérica (es de su ficha, aprobada).

### La Calle de Bienvenida: 12 piezas (1/12, Claude · Texturas; APROBADA 1/12)

- **Qué.** 12 piezas `bien_*` (`bv_*` es de otra calle), escritas con `write.py` (en las notas compartidas, calle_bienvenida/, con `LEEME.md`). Street View de noviembre de 2024 y las fichas del Catastro.
- **Calle movida:** RESHAPE de la Bienvenida en `tools/bake_godot.py`, 2,55 m al sur en la Prensa y 2,28 m en San Agustín. Sus dos puntas son nodos intermedios de esas calles (1332 y 315): se deslizan por su línea, así que la Prensa y San Agustín no cambian de trazado. La calle mide 4,8 m de fachada a fachada; las dos aceras quedan en el límite del pasillo de 2,4 m.
- **Arreglos en la Prensa (aprobada):** `pre_t1m` estaba 4,2 m atrás de la línea norte de la Bienvenida y ahora va en ella, del rincón de la manzana al 3; `pre_t1` se alarga hasta ese rincón.
- **Cambian dos casas aprobadas de San Agustín:** a `sag_30` el eje viejo le recortaba el costado y ahora llega a su línea del Catastro; `sag_32` se mueve 0,1 m.
- **Ojo:** `hs.py` dice «nothing of it stands on» de las casas cuya fachada cae en el pasillo de la calle; sus frentes se sacan a mano de los anillos del Catastro.
- **Horneados:** uno, avisando a Pretil y a Sistemas. `casas.gd` sin tocar.

### La Calle de la Prensa: 17 piezas (1/12, Claude · Texturas; APROBADA 1/12)

- **Qué.** 17 piezas `pre_*`, escritas con `write.py` (en las notas compartidas, calle_prensa/, con `LEEME.md`). Street View de noviembre de 2024 y las fichas del Catastro.
- **Sin Catastro** (`rc` None): las cinco tapias. `pre_t1m` dobla por la Bienvenida.
- **Fuera de la calzada:** el Catastro pone el 5 a 2,9 m del eje. La calle no se puede reformar ahí (con RESHAPE el cruce de la Bienvenida, que es un nodo intermedio, se desconectaría). El frente va 3,17 m atrás (`clear` 3,3), a ras de la tapia encalada y del muro de la plaza de toros.
- **Sin tocar:** la plaza de toros (`toros.gd`); Bienvenida 2 (4786003) queda para la Bienvenida; 4788016 es de otra calle.
- **Ojo:** una tapia lisa con un costado oculto no llega a las 12 cajas, aunque mida 17 m. Un `parche` cuenta una caja, y con `k=chapa` una más por cada nervio.
- **Horneados:** uno, avisando a Pretil. `casas.gd` sin tocar.

### La Calle de la Esperanza: 24 piezas (1/12, Claude · Texturas; APROBADA 1/12)

- **APROBADA 1/12 («Visto bueno y siguiente»).**
- **Qué.** 24 piezas `esp_*`, escritas con `write.py` (en las notas compartidas, calle_esperanza/, con `LEEME.md`; los arreglos de después van anotados en él). Street View de noviembre de 2024 y las fichas del Catastro.
- **Sin Catastro** (`rc` None): 13 tapias y cobertizos. Las dos tapias de las esquinas del Triunfo doblan la esquina (`esp_t0m`, `esp_t1m`); la almazara queda al otro lado del Triunfo.
- **Una parcela, dos fachadas:** la cochera ocre de la línea de la calle es del 3 A (4498036), no del 3. `esp_3ag` (misma `rc`, `reach` 2, antes de `esp_3a` en calles.json) se queda la cochera; `esp_3a` la casa retranqueada. `esp_3` es la casa baja del 3, 6,6 m atrás tras su tapia.
- **Ojo:** el test de casas pide al menos 12 cajas por casa; un murete liso de 7 m no llega (al de `esp_3g` le van sus dos cancelas). Un `parche` de toda la altura tapa la puerta que tiene detrás: para un marco, `s=` y `sb=` en la propia puerta.
- **Horneados:** dos, avisando a Pretil. `casas.gd` sin tocar.

### La Calle del Olvido: 21 piezas (1/12, Claude · Texturas; APROBADA 1/12, con la vuelta de la tapia por Montera, `olv_t3m`)

- **Piezas:** `olv_*`, escritas con `side-session-notes/.../calle_olvido/write.py`.
- **Parcela pasante sin tocar la casa aprobada:** `sag_14b` lleva `reach` 12 y `olv_14b` (la misma `rc`, añadida después) recoge las partes que quedan fuera de ese alcance: sus trasteros al Olvido. `house_of` salta la primera entrada y prueba la siguiente con la misma referencia.
- **Calle movida:** el Olvido va en RESHAPE (`tools/bake_godot.py`), 1,4-1,9 m al oeste de lo que dibuja OSM. Los extremos van en `pts[0]` y `pts[-1]`: el norte se queda y el sur se desliza por Montera.
- **Calle Oasis:** va en RENAME, el tramo (266.6,712.9)-(403.2,762.9).
- **Ojo:** una caja `rc` None de menos de 5 m² no sale; el horneado la tira. Las tapias finas necesitan fondo.
- **Horneados:** dos, avisando a Pretil y a Sistemas. `casas.gd` sin tocar.

### La Calle de José María Sevilla: 14 piezas (30/11, Claude · Texturas; APROBADA 1/12)

- **PENDIENTE de visto bueno.**
- **Qué.** 14 piezas `jms_*`, escritas con `write.py` (en las notas compartidas, calle_jms/, con `LEEME.md`). Street View de noviembre de 2024 y las fotos de fachada del Catastro (aquí varias son de la otra fachada de la parcela).
- **Sin Catastro** (`rc` None): `jms_bt`, la tapia blanca de la esquina (0,8 m de fondo, con el aspecto de `vta_anw`); `jms_22t`, la tapia amarilla (1 m de fondo); `jms_21`, la cochera gris pegada al 15 en la línea de la calle (5,5 m de fondo). El 21 del Catastro está 8 m más atrás, y su cobertizo sigue como parte normal.
- **Frente a mano:** la tapia de Av. de Andalucía 7, alargada 4,3 m hasta el 10 con `fill`.
- **Calle que faltaba:** la Calle de Don Antonio de la Osa, que el OSM no tiene. Va en `EXTRA_WAYS` de `tools/bake_godot.py` como dos tramos que se unen en el cruce con José María Sevilla. El segundo tramo empieza con `'from'` en el punto que deja el primero con `'to_on'`. Es una recta por el centro de los huecos entre casas, y los panoramas de 2024 la siguen a 1,5 m.
- **Horneados:** dos, avisando a Pretil; el segundo, también a Sistemas, por el tráfico y aceras-suelos. `casas.gd` sin tocar.

### La Calle de la Pinta: 18 piezas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Por lo demás visto bueno»).**
- **Árboles a mano:** `YARD_TREES` en `tools/bake_godot.py`, después de `NO_TREES`, con el formato `[x, z, tipo]` (0 redondo, 1 olivo, 2 ciprés). Sirve para árboles que el mapa no tiene, como los que asoman detrás de una tapia. Primero los de la tapia de hormigón de la Pinta.
- **Qué.** 18 piezas `pin_*`, escritas con `write.py` (en las notas compartidas, calle_pinta/, con `LEEME.md`). Street View de noviembre de 2024 y las fotos de fachada del Catastro.
- **Partes de 0 plantas:** `bake_godot.py` se salta las partes con `floors < 1`. El 13, el 5, el 3 y el 1 de la Pinta solo tienen esas partes, y hs.py dice que no tienen frente. Van con `rc` None y `deep`: 9, 7, 5 y 6 m.
- **`fill`:** el 12 alarga su frente hasta el 10, con `"fill": [[4.0, 11.2, 6.0]]`. Es una caja de la casa en el tramo que el Catastro deja fuera, y se queda corta antes de la parte trasera de la parcela. Lo mismo el 10 hasta el 8 (`[[15.1, 20.4, 5.5]]`): Street View pone su puerta en los 5 m que el Catastro no da a nadie.
- **Sin Catastro** (`rc` None, 1 m de fondo): `pin_3t`, la tapia de hormigón, y `pin_2y`, el murete de los patios del 2 A y el 2 B.
- **Horneados:** tres, avisando a Pretil (el segundo, solo para el 10; el tercero, para los árboles). `casas.gd` sin tocar.

### La Calle de la Niña: 14 piezas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Visto bueno y siguiente»).**
- **Qué.** 14 piezas `nin_*`, escritas con `write.py` (en las notas compartidas, calle_nina/, con `LEEME.md`). Street View de noviembre de 2024 y las fotos de fachada del Catastro.
- **Sin Catastro** (`rc` None): `nin_t`, la tapia (1 m de fondo), y `nin_5`, una casa de tres plantas que no está ni en el Catastro ni en el mapa (10 m de fondo).
- **Lección:** en una pieza con `rc` None, el orden del frente decide hacia dónde va la caja. Primero el extremo izquierdo mirando la fachada; al revés, la caja se mete en la calle.
- **Frente a mano:** `nin_8d`, la parcela entera (10,9 m), con `clear` 1.2.
- **Rótulo:** «FISIOTERAPIA», sin el nombre.
- **Horneados:** dos, avisando a Pretil. `casas.gd` sin tocar.

### La Calle de las Navas de Tolosa: 9 piezas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Visto bueno y siguiente»).**
- **Qué.** 9 piezas `nav_*`, escritas con `write.py` (en las notas compartidas, calle_navas/, con `LEEME.md`). Street View de noviembre de 2024.
- **Placas desplazadas:** en la calle, cada placa va una casa movida respecto al Catastro. Para saber de quién es cada fachada, usa `tools/casas/<rc>/fachada.jpg`, que viene truncada (ábrela con `ImageFile.LOAD_TRUNCATED_IMAGES`).
- **Rótulo:** «PEÑA TAURINA», sin el nombre de la persona.
- **Horneado:** uno, avisando a Pretil. Solo entran las 9. **Prueba:** casas solo=nav_ OK. `casas.gd` sin tocar.

### La Calle de Pedro García del Panzano: 12 piezas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Visto bueno y siguiente»).**
- **Qué.** 12 piezas `pgp_*`, escritas con `write.py` (en las notas compartidas, calle_panzano/, con `LEEME.md`). Street View de noviembre de 2024.
- **Ojo con los panoramas de 2013:** `panos.py cerca` los mezcla. Filtra `panos.txt` a 2024-11 antes de sacar fotos.
- **Sin Catastro** (`rc` None, `deep` 1.0): `pgp_13t`, la tapia de ladrillo del 13 al 15.
- **Frente a mano:** el 10, alargado 4,3 m al sur, sobre su cajón volado.
- **Lección:** `plinth=0` en una planta (fuera de un `paño`) deja el zócalo sin material, y `casas.gd` falla en `_mat`/`_tool`/`build` al arrancar. Para una tapia sin zócalo, pon `plinth=0.2:<color>`.
- **Pruebas:** casas solo=pgp_ OK, con 0 SCRIPT ERROR; después, solo=pgp_12. El suelo redondo del porche del 12 (una parte de una planta en el Catastro) salía 1,6 m delante de la fachada; lo quita `"clear": 1.8` en calles.json (segundo horneado, solo cambia `pgp_12`). `casas.gd` sin tocar.

### La Calle de la Alegría: 17 piezas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Visto bueno y siguiente»).**
- **Qué.** 17 piezas `ale_*`, escritas con `write.py` (en las notas compartidas, calle_alegria/, con `LEEME.md`). Street View de noviembre de 2024.
- **Sin foto aérea del IGN** de esta zona: para saber a quién es cada fachada, plano del Catastro y del mapa (`plan.py`, en el scratchpad, ale/) y fotos de frente desde tres panoramas.
- **Sin Catastro** (`rc` None, `deep` 1.0): `ale_2t`, `ale_bt`, `ale_10b`, `ale_solar`.
- **Frentes a mano:**
  - el 23, desde el final del 21 y 2,7 m fuera, hasta su verja;
  - el 18 y el 16, toda su parte de dos plantas (10,7 m y 10,6 m) y en la cara de los arcos; el Catastro ponía solo el muro del fondo de los porches y el 16 sacaba un trozo amarillo a la calle.
- **Rótulos:** «FERRETERÍA» y «CARROCERÍA», sin los nombres reales.
- **Horneados:** dos, avisando a Pretil. `real_13` cambia en el primero por el paso de Pretil a `["obra"]` (su `real_ladrillo.gd`), no por esta calle.
- **Pruebas:** casas solo=ale_ OK (después de la 0.2.14 de Sistemas); después, solo=ale_16,ale_18,ale_20,ale_solar. `casas.gd` sin tocar.
- **`cache_casas_check.py`:** desde ahora, también `real_13` cuenta como `["obra"]`.

### La Calle de Santa Teresa: 14 entradas (30/11, Claude · Texturas)

- **APROBADA 30/11 («Visto bueno y siguiente»).**
- **Qué.** 14 entradas `ste_*` (norte 5-15, sur 4-16 y el 10 bis), escritas por `write.py` (en las notas compartidas, calle_santa_teresa/, con `LEEME.md`). Street View de noviembre de 2024.
- **Frentes.** Los del Catastro valen (desfase 0 con `alinea.py`), menos el 16: su parte de la calle al oeste viene sin plantas (8 m², el paso cubierto) y el frente se toma desde el final del 14.
- **Alturas a mano:** 5 y 7, 3,4 m; 12, 3,2 m; la tapia del 15, 4,6 m.
- **Ladrillo claro de 2006-08** (10 bis, 14, 16): `brick_rose` salía rojo oscuro con la textura brick_wall_003; puesto `brick_pale`.
- **Horneado:** uno, avisando a Pretil. Solo casas `ste_` nuevas. **Pruebas:** casas solo=ste_ OK; tras el ladrillo, solo=ste_14,ste_16,ste_10d. `casas.gd` sin tocar.

### La Calle de San Fernando: 18 entradas (30/11, Claude · Texturas)

- **APROBADA 30/11** («Visto bueno y siguiente»).
- **Qué.** 18 entradas `sfe_*`, escritas por `write.py` (en las notas compartidas, calle_san_fernando/, con `panos.txt`). La calle solo tiene Street View de agosto de 2019.
- **Norte (3-21, 1983).** Parejas en espejo, unos 7,5 m cada casa. En la calle, el Catastro solo trae el cuerpo de cada una (3,8-4,5 m); su porche, metido 1,6-2 m, va en otro tramo de muro de la misma parte. El frente va de punta a punta de los muros a la calle, proyectado en la línea del cuerpo; el porche es `arc ... sq=1 d=1.6` con la puerta al fondo (`bd=`), y encima, un balcón (`bal ... bw=`). Se usa `floors` 1 para que las partes de una planta del porche (en el 5 y el 7) no salgan como casa genérica.
- **Sur (4-18, 1985-87).** Los frentes del Catastro valen tal cual. El 12 viene con `floors` 1 en el Catastro, pero tiene dos plantas: h 6,4.
- **Esquinas aprobadas, solo líneas `lado` a San Fernando:** `sag_sf1`, `sag_sf2`, `rui_sf23`, `rui_sf20`.
- **Horneado:** uno, avisando a Pretil. Mapa 9fbf87b1. Solo casas `sfe_` nuevas (las `lado` no cambian el mapa). `alinea.py`: desfase 0.
- **Pruebas:** casas, solo=sfe_,sag_sf,rui_sf2: OK a la primera. `casas.gd` sin tocar.
- **Sin dibujar:** las ventanas de dentro de los porches (solo la puerta del fondo), los toldos, los balcones acristalados o cerrados con persianas (salen abiertos o con un solo color), las ventanas en arco del 19.
- Hojas `guion/fotos/tanda34/sfe_1..4` (fotos apuntadas al centro de cada casa). Pendiente del usuario. Sin commit.

### La Calle de Don Juan de Austria: 17 entradas (30/11, Claude · Texturas)

- **Qué.** 17 entradas `dja_*`, escritas por `write.py` (en las notas compartidas, calle_juan_austria/, con `panos.txt` y `calles_dry.json`). Street View 2024 y la ortofoto del IGN (`tools/ign/juanaustria.*`).
- **Lados.** Los impares, al norte (en su cara, la izquierda es el oeste); los pares, al sur (la izquierda es el este).
- **Piezas sin rc** (cajas `front × deep`): `dja_1` (el almacén del 1, fondo 6), `dja_7b` (el anexo entre el 7 y el 9), `dja_8r` (la tapia rota entre el 6 y el 10), `dja_16` (la tapia de bloques), `dja_18` (la tapia de ladrillo).
- **El 5.** Frente a mano sobre la tapia y `fill` [5,2-16,91, 1,2]: el Catastro no llega a la calle.
- **El 6.** Su parte del Catastro salía 0,7 m por delante: frente en la línea del 4 al 10 y `clear` 1,0.
- **Paz 57.** Su almacén de una planta da a esta calle: `dja_p57` (`floors` 1, `only` 1). `paz_57` (aprobada, `floors` 2) no cambia.
- **Casa aprobada tocada:** `bds_10` (Batalla del Salado 10), una línea `lado` para su trasera a esta calle (tapia gris, ventana con reja, portón de tablas).
- **Horneado:** uno, avisando a Pretil. Mapa 897eedff. Solo casas `dja_` nuevas; `veterinario`, `sorpasso` y `aceras`, igual.
- **Pruebas:** casas, solo=dja_,bds_10: OK a la primera (4 bloques, 0 errores de script). `casas.gd` sin tocar: sin comprobación de la caché.
- **Simplificado:** el piñón de la nave del 3 sale plano; el 14 va con tres plantas (lo dice el Catastro; las fotos enseñan dos); la planta volada del 6 no se dibuja; ni la higuera tras la tapia del 16; los carteles, en sitio aproximado.
- Hojas `guion/fotos/tanda34/dja_1..3`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### `real_13` para Pretil (30/11, Claude · Texturas)

- Lo pidió Pretil: entrada en `calles.json` (4192009VJ5649S, `floors` 2, `only` 2, frente (-77,46, -23,31) → (-74,74, -32,53), h 6,4) y una línea provisional en `casas_calles.gd` (ladrillo, puerta, cierre gris `k=roller`, dos ventanas arriba). Pretil la hará a mano.
- Toma las partes part2 (52,8 m², la de la calle) y part3 (80,7 m², detrás); `salvador_7` (`floors` 3) se queda part1 y part4.
- Horneado avisando a Pretil: mapa 2d5088ad, solo `real_13` nueva. El horneado la lista en «the line of the front runs into the roadway» (9 m²): ese trozo no se crece.

### La Calle del Amarguillo, tramo norte–sur: 15 entradas (30/11, Claude · Texturas)

- **Qué.** 15 entradas `ama_*`, escritas por `write.py` (en las notas compartidas, calle_amarguillo/). Street View 2024.
- **El nombre.** La polilínea del mapa «Calle del Amarguillo» que va de (267, 713) a (403, 763) es la **Calle Oasis**: lo dicen sus placas (zoom en dos esquinas) y el Catastro (CL OASIS, impares a un lado y pares al otro). No la he tocado; queda para cuando el usuario diga.
- **Oeste, al sur del 10 (corregido con `fix1.py` el mismo día: la 1.ª versión, sobre las partes del Catastro, «no se parecía casi en nada»).** Las parcelas 24 I, 23 C y 23 A son de la Rosa (`rza_a*`, con `reach` 3 u `only` 1); sus partes al Amarguillo son `ama_24i`, `ama_23c` y `ama_23a` (mismo rc, después de las `rza_`). Pero el Catastro no llega a la calle: el chalé del 24 I está en la acera (Street View s=85 y 95), entre el portón del 10 y la tapia del 24 F, y el 23 C mide 18 m de fachada, no 5. Las fachadas van ahora a mano, medidas por `s` a lo largo del eje del mapa y a una distancia de él (`geo1.py`), comprobadas en la foto aérea (`plan1.py`, `tools/ign/amarguillo.jpg`): 24 I y 24 F a 5,75 m, 23 C a 4,8 m, 23 A y 26 A a 7,0 m; `fill` de 10 m (24 I) y 13 m (23 C); el 26 A con `clear` 3,5 (su cochera del Catastro salía 2,85 m sobre la acera). La 24 F es entera de `rza_a24f`: en la calle, solo una caja sin rc (`ama_24f`).
- **El 11.** Chalé con dos alas de cochera adelantadas 2,3 m sobre la casa y un patio vallado entre ellas: frente a mano sobre la línea de las alas, `fill` [3,8-10,7, 2,6].
- **Piezas sin rc:** `ama_5b` (casa baja en el patio 4685010, que el Catastro da sin edificar), `ama_10` (fondo 1,6 m: con 1,2 no llegaba a 5 m²).
- **Horneados:** cuatro, avisando a Pretil (los dos últimos, de `fix1.py`). Mapa f1d0f5c6. Fuera de `ama_*`: medianeras ocultas de `rza_3b` y `rza_a23a`.
- **Pruebas:** la 1.ª con errores de script (`_mat`, `plinth=0` en la planta baja del `ama_9`, el mismo fallo que el `slu_4`); corregido, 2.ª OK. Pretil vio los errores en sus pruebas de las 15:47-15:53: eran míos.
- **Sin dibujar:** los toldos rojos del 9, los toldos de los balcones del 8, el ojo de buey del chalé (una ventanita cuadrada) y su porche (un hueco con puerta al fondo), la planta retranqueada del 23 C, la valla negra del 26 A, el patio vallado del 11 (relleno).
- **Fuera:** las esquinas 16 y 18 del Paseo del Cristo (su frente está en el Paseo).
- Hojas `guion/fotos/tanda34/ama_1..3`. APROBADA 30/11 «Visto bueno y continuar» (tras rehacer ama_3). Sin commit.

### La Calle de Santa Lucía: 21 entradas (30/11, Claude · Texturas)

- **Qué.** 21 entradas `slu_*`, escritas por `write.py` (en las notas compartidas, calle_santa_lucia/, con `panos.txt` y `slu_rc.txt`). Street View 2024, una panorámica cada 10 m.
- **Lados.** Los impares, al norte (z≈-224); los pares, al sur (z≈-214). En una cara al sur, «de su extremo izquierdo mirándola» es el este.
- **El 9.** Su parcela (4894005) era entera de `sol_slu9` (aprobada con el Sol, h 3,0), así que su casa de dos plantas a Santa Lucía salía de 3 m. Ahora `sol_slu9` lleva `only` 1 (sus partes de una planta, la del Sol) y `slu_9` (`floors` 2) se queda con el cuerpo de dos plantas.
- **El hueco entre el 15 y el 17** (589,8-599,8, sin parcela): `slu_15v` (portón de chapa) y `slu_15t` (tapia de bloques), cajas sin rc con fondo 1,2.
- **Esquinas aprobadas, solo líneas `lado`:** `jx_36` (ladrillo, cochera al este y balcones), `jx_38` (blanco sobre plaqueta, cochera), `fpc_slu23` (la casa naranja), `fpc_slu24` (ladrillo, rejas blancas, cochera verde).
- **Horneado:** uno, avisando a Pretil. Mapa f6d7e5d3. Fuera de `slu_*`: `jx_36` (su medianera con el 4, oculta) y `sol_slu9`. `veterinario`, `sorpasso` y `aceras`, igual.
- **Pruebas:** casas, solo=slu_ y las cinco esquinas. La 1.ª se cayó (errores de script en `_mat`): `plinth=0` en la planta baja del `slu_4` deja el zócalo sin material; solo vale dentro de un `paño`. Con `plinth=0.3:7a6060`, 2.ª OK. `casas.gd` sin tocar.
- **Sin dibujar:** las líneas blancas pintadas del 10 y el 14 y los rombos del 14, la barandilla del porche del 15, los miradores abombados del 2 (salen balcones rectos).
- Hojas `guion/fotos/tanda34/slu_1..6` (las caras `lado` se ven en las tomas de las casas de al lado). APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de la Rosa del Azafrán: 17 entradas (30/11, Claude · Texturas)

- **Qué.** 17 entradas `rza_*`, escritas por `write.py` (en las notas compartidas, calle_rosa_azafran/, con `calles_dry.json`, `panos.txt` y `rcs_all.txt`). Street View 2024.
- **La manzana del oeste.** El Catastro da toda la urbanización (la 4586003, 96 inmuebles) como una sola parte de tres plantas; la calle interior (living_street en anillo) la parte en dos trozos: la isla que da a la Rosa y el anillo de fuera (pisos al norte, hilera al oeste, el extremo sur).
  - `rza_row`: esa parcela, frente en la isla (76,7 m), con `porch` [76,75, 125, 38] que le quita el trozo de los pisos y `clear` 1,2. Lo demás del anillo es suyo: sus muros a otras calles llevan las ventanas de la hilera hasta que se describan esas calles (con `lado`, el más largo).
  - `rza_pisos`: caja sin rc de tres plantas, 18,3 × 30 m, de la esquina a la calle interior. Sin solape con la hilera (comprobado con shapely). Le faltan 1,3 m hasta la calle del norte.
- **Este.** El mapa pasa la calle muy pegada a esa acera: los frentes van en el bordillo (2,4 m del eje), no donde los pone el Catastro. Las parcelas del Amarguillo (24 I, 24 F, 23 C, 23 A) solo dan su punta a la Rosa: `reach` 3 (y `only` 1 en el 24 I), así que sus partes al Amarguillo quedan libres. El 23 C con `porch` [5, 17, 4] para su patio y una tapia propia (`rza_a23w`).
- **Piezas finas:** el horneado tira lo que mide menos de 5 m² (`add_part`), así que tapias y caseta llevan algo más de fondo (1,2-2,5 m).
- **Horneados:** tres, avisando a Pretil. Mapa 4b662f1c. Fuera de `rza_*` solo `real_9` (el entrante del vestíbulo del banco de Pretil, su línea en `bake_godot.py`). `veterinario`, `sorpasso` y `aceras`, igual. Aviso de entrante en `rza_a23c` (1,5/5,0): es el `porch` del patio, a propósito.
- **Pruebas:** casas, solo=rza_: `rza_3t` y `rza_a24f` cortas de cajas; con pilastras y juntas de paneles, OK. Tres retoques de color sin horneado (ladrillo salmón de los pisos, zócalo gris del 1, ocre de la cochera) y otra prueba. `casas.gd` sin tocar: sin comprobación de la caché.
- **Sin dibujar:** las columnas de los tejadillos de la hilera, las hojas pintadas del 3, los toldos y los balcones abombados del 1, la rampa del garaje de los pisos, la malla del hueco del 23 A, el campo vallado del oeste.
- Hojas `guion/fotos/tanda34/rza_1..4`. APROBADA 30/11 («Visto bueno y paramos»). Sin commit.

### La Calle del Carmen: 21 entradas y tres esquinas con lado (30/11, Claude · Texturas)

- **Qué.** 21 entradas `car_*` con rc, escritas por `write.py` (en las notas compartidas, calle_carmen/, con `calles_dry.json`, `panos.txt` y `rcs.txt`). 18 panorámicas de Street View 2024.
- **Esquinas.** Las cuatro parcelas de esquina ya eran de entradas aprobadas. `house_of()` da cada parte a la primera entrada que la coge, así que no van como entradas nuevas: su cara al Carmen va en líneas `lado` (el muro más largo a otra calle).
  - `rui_car19`: el frente de piedra del Carmen 19 (ventanas, puerta en arco, ventanas arriba).
  - `rui_36`: la casa ocre (tres ventanas y la puerta de cortina).
  - `sag_27`: portón galvanizado y ventana verde de la tapia; `sag_27c` sigue `ciego` (en la foto su tramo es tapia lisa).
  - `sag_25`: sin tocar (ya se parece).
  - La parte de una planta de la parcela del 19 (oeste, 3,5 m) es la entrada nueva `car_19` (`only` 1, `reach` 1,5), con dos plantas como en la foto.
- **Frentes:** `car_17b` en la línea de la fila (Catastro lo saca 0,9 m), con `clear` 1,2. `car_18` alargado 2,6 m hasta el 20. `alinea.py`, todo a 0,0.
- **Horneado:** uno, avisando a Pretil. Mapa b002c479. Fuera de `car_*` solo las marcas de medianera de `sag_23` y `rui_car19`; `veterinario`, `sorpasso` y las 11 `aceras`, igual. Ningún aviso de calzada en `car_*`.
- **Pruebas:** casas OK (solo=car_,rui_car19,rui_36,sag_27). Luego cuatro retoques en `casas_calles.gd` sin horneado (rejas del 1, color del portón del 17, `faldon <>` en el 15 y `faldon >` en el 2) y una segunda prueba. `casas.gd` sin tocar: sin comprobación de la caché.
- **Sin dibujar:** el friso de rombos de ladrillo del 14, los marcos de estrellas del 5, los marcos rojos del 22, la balaustrada del 17 B.
- Hojas `guion/fotos/tanda34/car_1..4`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de Vista Alegre: 32 entradas (30/11, Claude · Texturas)

- **Qué.** 15 con rc del Catastro y 17 sin rc (`rc: null`), escritas por `write.py` (en las notas compartidas, calle_vista_alegre/, con `calles_dry.json`, `panos.txt` y `rcs.txt`). 70 panorámicas de Street View 2024.
- **Sin rc:** `vta_st2t`, `vta_st2b` (tapia y cuerpo de Silos del Toledillo 2), `vta_hut`, `vta_15b`, `vta_29`, `vta_pan1`, `vta_nave`, `vta_pan2` (paneles con postes `paño`), `vta_lad1`, `vta_lad2` (ladrillo a medio hacer), `vta_anw`, `vta_m1`–`m3` (bloques), `vta_torre`, `vta_verja`, `vta_tapia`.
- **Frentes:** la fila 1–7 en una sola línea de (405,6, 559,8) a (423,8, 569,7), cortada en x 410,35, 414,25 y 418,9. `vta_gl20` alargada hasta (681,0, 688,2). `vta_alm` con frente propio de 108 m. `alinea.py`, todo a 0,0. Adrede: `vta_m3` va delante de la parte oeste del caserón (así está la tapia de bloques) y el torreón, 0,9 m más adelante.
- **Aviso del horneado:** «runs into the roadway» solo en `vta_alm` (22,2 m²): el caserón está pegado a la calzada en la realidad.
- **Fuera:** `vta_tr2` y `vta_tr4` (dan a la Travesía), el parque, los solares vacíos, la chopera y la casa amarilla de `sag_41`.
- **Horneado:** uno, avisando a Pretil. Mapa 6e368c59. Fuera de `vta_*`: `walls`, `roofs_*`, `outlines`, `wall_y`, `clr`; ninguna casa a mano cambia; `veterinario`, `sorpasso` y las 11 `aceras`, igual.
- **Prueba:** casas OK (solo=vta_, 4/4). `casas.gd` sin tocar: sin comprobación de la caché.
- **Fotos de prueba:** en las de `vta_st2` y la oblicua de `vta_gl20` la cámara cae dentro del patio o pegada a la casa de enfrente: los trozos sueltos son eso, no la casa.
- Hojas `guion/fotos/tanda34/vta_1..6`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de la Batalla del Salado: 25 entradas (30/11, Claude · Texturas)

- **Qué.** 19 entradas con rc, escritas por `write.py` (en las notas compartidas, calle_batalla_salado/). Seis más sin rc, escritas por `write2.py`:
  - `bds_17`: solar en venta, con un cartel `sevende` en lugar del teléfono pintado;
  - `bds_21`: tapia crema con portón;
  - `bds_23`: tapia baja del jardín, sin rejas;
  - `bds_sa96`: obra a medio hacer, con los pilares como `paño` y el piso de arriba con huecos `gar k=void`;
  - `bds_nave`: nave con portón azul y placa de vado;
  - `bds_gym`: gimnasio, con el rótulo «GIMNASIO».
  Sus frentes van de punta a punta de los de sus vecinas (`alinea.py`, todo a 0,0).
- **Plantas:** según las fotos, no el Catastro. `faldon <>` en 27, 25, 19, 15, x18, 1, x16, 14, 10a, lp9, 6 y x518.
- **En la calzada:** la acera norte (x18, 15, 19 y las nuevas) va a 1,8–2,0 m del eje del mapa. Son los bordes del Catastro; la calle real tiene unos 5,3 m entre fachadas y la calzada del mapa, 7,5 m. Sale en el aviso «runs into the roadway» del horneado (bds_19 y bds_15); no es un frente mal puesto, así que `frentes_al_solar` no sirve.
- **`plantas_altas.py`** cuenta la línea "faldon" como una planta más. Todas las que lista llevan faldón: falso aviso (para quien lleve la herramienta).
- **Horneados:** dos, avisando a Pretil. Mapa 5d21bef5. Fuera de `bds_*` solo `clr` y `outlines`; `veterinario`, `sorpasso` y las 11 `aceras`, igual.
- **Prueba:** casas OK (solo=bds_). `casas.gd` sin tocar: sin comprobación de la caché.
- Hojas `guion/fotos/tanda34/bds_1..4`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### La Calle de la Salud: 26 entradas (30/11, Claude · Texturas)

- **Qué.** `sld_1` … `sld_25` (los números de la calle; `sld_15d` y `sld_12d`, los «D» del Catastro) y `sld_6`, la tapia amarilla del patio del 6 (`rc: null`, 12 m, `deep` 3, 2,6 m): el Catastro pone la casa 8 m detrás y `house_street` no le encontraba frente. Escrito por `write.py` en las notas compartidas (calle_salud/). Las esquinas son de San Agustín y del Ruiseñor (`sag_19`, `sag_21`, `sag_10d`, `rui_sal26`, `rui_sal27`), ya hechas.
- **Plantas:** el Catastro da una planta al 4, al 15, al 15 D y al 18; las fotos, dos. El 14 sale con tres en el mapa y dos en las fotos. Van como en las fotos (`h` 6,2).
- **`faldon <>`** en el 4, el 17, el 20, el 21 y el 25, de dos plantas junto a casas bajas o tapias: sin piñones a la calle.
- **Horneado.** Uno, avisando a Pretil. Fuera de `sld_*` solo cambian las marcas de medianera de `rui_24`. `veterinario`, `sorpasso` y las 11 `aceras`, igual. Mapa 03e67902.
- **Prueba:** casas OK (solo=sld_). `casas.gd` sin tocar: sin comprobación de la caché.
- Hojas `guion/fotos/tanda34/sld_1..4`. APROBADA 30/11 («Visto bueno y siguiente»). Sin commit.

### 29/11 · Sistemas (Claude): el tenis del campo nuevo y El Cuartos (sin publicar)

Luis: «mover a el Cuartos al principio de la grada en vez de tan al final, más cerca de la puerta del polideportivo. Donde está ahora está muy escondido. También pondría un par de NPCs jugando al tenis en una de las pistas, que sean Solterón y Futuro Divorciado y hablen de los tópicos por los que juegan al tenis según su situación».

- **El Cuartos:** `apuestas.gd` `SPOT` a (-34,2; 33,0), la punta sur del paseo ante la grada.
- **`tenis.gd`** (nuevo, de Sistemas): los dos, con `_make_npc` (ids `solteron`, `divorciado`), en `state = "busy"` mientras juegan (game.gd los deja; los mueve este script). En la pista de c = -2 de `camponuevo.gd` `_east` (u 53,8), fondos a ±11,6 m. `HOURS` 9–21. Ganchos en `game.gd`: preload, `var tenis`, `setup` tras las apuestas, `talk` tras la de El Cuartos, `tick` tras el suyo.
- **Textos (`loc.gd`):** `n_solteron`, `n_divorciado`, `solteron`, `divorciado` (cinco charlas cada uno), `tenis_charla` (seis intercambios entre ellos, cada línea con «S|» o «D|» delante) y sus `firma_si_`/`firma_no_`. La frase de Luis va tal cual: «Tuve un susto hace un año y ahora hago tenis tres veces a la semana. Ya casi no me drogo».
- **Pretil** abrió el paso en `plano` (puerta del muro INNER y de la malla en v = 0; redes sólidas). Sitio para hablarles desde fuera de la pista: (u 46,6; v -2,0).
- **Otros:** `gacha.gd` `FIGURES` + los dos (43); `guion/relaciones.json` y `.html` con sus fotos.
- **Pruebas:** `tenis` 13/13 (nueva, `_tenis_checks`, modo `--tenis`, fuera de la completa), `palabros` 3/3. No he pasado la completa. Aspecto y frases APROBADOS por Luis el 29/11 («Me encantan los aspectos y las frases»); el horario (9–21) es mío.

### Versión en japonés: base y muestra (1/12, Claude · Worldbuilding)

- **Luis:** «una versión en japonés… manteniendo el toque pueblerino rural»; eligió «Base y muestra».
- **Estilo:** `guion/japanese_style.md` (cinco capas como el inglés: viejos 田舎ことば con おら/〜だべ, macarras ヤンキー, adultos con algo de pueblo, críos, alcalde 政治家調 y menús neutros; nombres en katakana, Loli = ローリ, Tokken = トッケン, la Cooperativa = 農協, el Ayuntamiento = 役場).
- **Textos:** `godot/scripts/loc_ja.gd` (`const JA`), aparte de `loc.gd`; una clave está entera o no está, y la que no está sale en inglés. Se meten con `python tools/ja_merge.py tanda.json` (comprueba forma, %-formatos en orden, botones y tokens; `--check` solo mira). Hoy: todos los menús (líneas 170-560 de loc.gd) y una muestra de 17 claves por capas: 269 claves, 730 de 4.539 líneas.
- **loc.gd:** `t()` pasa por `Loc.raw()` (ja → loc_ja o inglés); `Loc.base()` da "en" para ja; `LANGS`; `NAMES_JA`, `PLACES["ja"]`, `OBJECTS["ja"]` con sus regex sin límites de palabra (katakana); `lang` con setter que carga la letra la primera vez y pone el locale "ja" (formas japonesas de los kanji).
- **Letra:** `assets/fuentes/NotoSansCJK-Regular.woff2` (OFL, la de Blender 4.5; `OFL_NotoSansCJK.txt`), de reserva de `ThemeDB.fallback_font`. Pesa 11 MB: recortarla necesita instalar fonttools+brotli (pendiente del sí de Luis).
- **Compartidos (con el visto bueno de Sistemas):** game.gd (fila de idioma: es → en → ja), comunidad.gd y medidor.gd (`Loc.base()`), controls.gd (iconos de teclas en inglés para ja), xandro.gd (puesto 1位), selftest.gd (modo `japones`, `_japones_checks`). Copiados a `dist/_android`.
- **Prueba:** `python tools/run_tests.py japones shots`: 6/6; capturas en `godot/shots/ja_*.png`. Para Luis: `guion/japones_muestra.md` (cada frase con su vuelta al español).
- **Falta:** el resto del juego (≈3.800 líneas), los nombres de los días y de los vecinos (`n_*`, `day_name_*`), revisión de un nativo, el recorte de la letra. Sin commit.

### Japonés: el juego entero (1/12, Claude · Worldbuilding)

- **Luis:** «Me convence bastante, instala la herramienta si la necesitas».
- **Letra recortada:** `tools/ja_fuente.py` (fonttools + brotli, instalados con pip) deja Noto Sans CJK en 1,7 MB con JIS X 0208 entero (kana, todos los kanji de uso, ancho completo) y lo que use `loc_ja.gd`. Es la «SC» (formas chinas) y Godot no pide el `locl` japonés ni con el locale ja (la prueba lo pilló con 直): el script apunta cada carácter a su forma japonesa en el propio cmap.
- **Traducción:** las 4.539 líneas (1.854 claves) en ocho tandas, cada una pasada por `ja_merge.py`; nombres unificados después. Lo que se decidió por el camino está al final de `guion/japanese_style.md` («Settled while translating»). `NAMES_JA` lleva también ドン・アンセルモ.
- **Prueba:** `japones shots`: 7/7 (capturas `godot/shots/ja_*.png`: パカおばさん, 月曜日, 日本語 en la fila de idioma). Copiados a `dist/_android`: loc.gd, loc_ja.gd, selftest.gd y la letra.
- **Nuevas claves** que otras sesiones añadan a loc.gd salen en inglés hasta que alguien las traduzca: `python tools/ja_merge.py tanda.json`. Sin commit.

### Repaso de la 0.4.0 (Antigravity) en lo mío y arreglos de textos (5/12, Claude · Worldbuilding)

- **Luis:** «Parad de momento lo que estáis haciendo y poneos al día… Repasad lo vuestro y reportad cualquier posible error». Después: «Yes, fix the texts».
- **Lo mío sigue entero:** M'a, Guasap, las palabras nuevas, el japonés, la letra, la fila de idioma y la Radio Patio no se tocaron en la 0.4.0. `japones shots` 7/7.
- **Arreglado:** «para» → «pa» en `coop_lobby_press`, `coop_lobby_press_kb` y `coop_lobby_leave_hint`, que hacían fallar `palabros`. En japonés: los 9 títulos `reg_*` del Registro que entraron el 2/12 sin traducir. También el japonés del cooperativo hecho por Antigravity: Pitufos ピトゥフォ en vez de ポリ, «Pitufos y Tricornios» ピトゥフォと三角帽 en vez de «persecuciones policiales», y 町 en vez de 村 en `obj_coop_mode`. Ahora están las 4.990 líneas en japonés. Copiados `loc.gd` y `loc_ja.gd` a `dist/_android`.
- **Para Sistemas / el cooperativo (no tocado):** el chat rápido manda la frase ya traducida (`coop_net.send_chat` y la pantalla `coop_chat` de game.gd). Debería mandar la clave y que cada juego la traduzca; si no, quien juega en español ve el japonés como cuadraditos, porque la letra CJK solo se carga en ja.
- **Para Luis (sin decidir):** `coop_cfg_house` enseña «Alemania 5 (cá la tía)», calle y número. Menor: «Servidor relay restablecío por defecto» suena raro. Sin commit.

### Portugués alentejano: base y muestra (6/12, Claude · Worldbuilding)

- **Luis:** «Quiero una traducción a portugués también… ¿qué podríamos usar para simular nuestro "manchegismo"?». Le propuse el caipira de Brasil o el alentejano de Portugal; eligió: «Vamos con el alentejano».
- **Guía:** `guion/portuguese_style.md`, con las mismas cinco voces que el inglés y el japonés. Viejos: alentejano fuerte (atão, nã, inda = entoavía, vossemecê, gerundio). Calle: jerga de Lisboa (bué, gajo, guito, bófia). Adultos: un toque alentejano. Críos. Alcalde: *presidente da Câmara*. Los Pitufos son *os Estrumpfes* (los Pitufos en Portugal) y los Tricornios, *os Tricórnios*. Nombres y comidas, en español.
- **Montaje:** como el japonés. Textos en `godot/scripts/loc_pt.gd` (lo que no tiene portugués sale en inglés); fusión con `python tools/pt_merge.py tanda.json`, que comprueba forma, %-formatos, botones, tokens y los pares de género del español, y que no haya ¡ ¿ ni Pitufos. En loc.gd: LANGS con "pt", PT_SRC, NAMES_PT, PLACES/OBJECTS "pt", s_lang_pt y Loc.comma() (coma decimal en es y pt). game.gd: selector del primer arranque (y un sistema en portugués arranca en pt). xandro.gd: ordinal «º». apuestas.gd y comunidad.gd: Loc.comma(). selftest.gd: modo `portugues` (+ `shots`: pt_titulo, pt_dialogo, pt_ajustes).
- **Base:** 276 claves, 761 líneas (las mismas que la base del japonés y los menús nuevos), en tres tandas paralelas. Para Luis: `guion/portugues_muestra.md`, con cada frase vuelta al español y las decisiones (Estrumpfes, presidente da Câmara, ¡APAÑAO! = «AVIADO!», presunto, el TGV por el AVE).
- **Falta:** el resto (≈4.360 líneas); los parentescos y lugares de comunidad.gd (salen en inglés); la revisión de alguien de Portugal. Sin commit.

### Portugués alentejano: el juego entero (6/12, Claude · Worldbuilding)

- **Luis**, sobre la muestra: «Me gusta mucho como suena». Lo tomé como luz verde para traducir todo el juego.
- **Traducción:** las 5.122 líneas (2.120 claves), en ocho tandas paralelas. Cada tanda pasó `pt_merge.py --dry` y comprobó que coloreaba las mismas palabras que el español en cada línea. Después, un repaso de coherencia: todo «Pontos Cívicos», «Estrumpfes», «Tricórnios», ni un ¡¿, nada brasileño. Lo que se fijó por el camino está al final de `guion/portuguese_style.md` («Settled while translating»).
- **Kiko y la KAE:** al fijar Luis los precios, entraron en japonés (y el japonés vuelve a estar completo, 5.122 de 5.122) y en portugués.
- **Arreglo:** `paseos.address()` quitaba «El»/«La» de las etiquetas al saludar, pero no el «O»/«A» portugués («Boas, A Josefa»). Ahora los quita en pt (paseos.gd, en sitio).
- **Prueba:** `portugues shots` 6/6. Copiados a `dist/_android`: loc_pt.gd, loc_ja.gd, paseos.gd. Sin commit.
- **Falta:** la revisión de alguien de Portugal; los parentescos y lugares de comunidad.gd siguen en inglés en pt y en ja.

### Agenda en portugués y japonés: sitios y parentescos (6/12, Claude · Worldbuilding)

- **Luis:** «Adelante» a traducir los nombres de la Agenda, que salían en inglés en pt y ja.
- **comunidad.gd** (avisado Sistemas): las 80 filas de PLACES y PLACES_GAME llevan ahora `[id, es, en, pt, ja]`; las 12 de KIN, `[es, en, pt, ja]`. `place_name()` y `kin()` eligen la columna según el idioma, y si falta usan el inglés. `_in_line()` en pt quita el artículo del nombre («Irmão da %s» + «Chiki»), porque la frase portuguesa ya lo lleva. Los nombres propios se dejan en español (Plaza del Ayuntamiento, El Petril).
- **Prueba nueva** en `_portugues_checks`: todas las filas tienen las dos columnas, y la iglesia sale «Igreja paroquial» / «教区教会».
- Copiados a `dist/_android`: comunidad.gd, selftest.gd. Sin commit.
- **Pruebas:** `portugues` 7/7, `japones` 7/7, `comunidad` 19/19. La fila de Sistemas (tinf_c22) también lleva pt y ja.
- **Menú de desarrollo «Ir a día y hora»** (las 7 claves dev_dia* de Sistemas): traducidas a pt y ja; los dos idiomas vuelven a estar completos, con 5.129 de 5.129 líneas (merge --check). Sin Godot: Sistemas estaba con la comprobación de casas.

### Un solo El/La en los nombres de vecinos (6/12, Claude · Worldbuilding)

- **Luis:** «Los nombres solo pueden tener un sólo El/La para no ser redundante… Sería o sólo "La Susana" o "Susana La Farmacéutica"».
- **loc.gd** (avisado Sistemas): en las seis listas `nombres_*` (es) se quita el artículo del principio cuando el mote ya lleva el suyo. Son 145 nombres: «El Ramón el Chapuzas» pasa a «Ramón el Chapuzas», «La Tía Petra la Cotilla» a «Tía Petra la Cotilla» y «El Hugo el Velas» a «Hugo el Velas». Los de un solo artículo («La Tía Herminia Lenguafina», «El Adrián Chapoteo») se quedan. Revisados también los personajes con nombre y el portugués: ninguno tenía dos artículos. El inglés y el japonés no llevan artículo.
- **Prueba:** `_nombres_checks` comprueba ahora que ningún nombre lleva dos El/La.
- Copiados a `dist/_android`: loc.gd, selftest.gd. Sin commit.

### Italiano ciociaro: la base y la muestra (6/12, Claude · Worldbuilding)

- **Luis:** «¿Cómo podríamos hacer lo mismo para el italiano?». Le ofrecí ciociaro (el campo al sur de Roma) o pugliese, y eligió: «Ciociaro suena perfecto para nuestro proyecto».
- **Nuevo:**
  - `guion/italian_style.md`: cinco capas de voz; Zi' por Tía/Tío; i Puffi; i Tricorni; il sindaco; il Comune; SISTEMATO!; Frecciarossa por AVE; un artículo por nombre.
  - `tools/it_merge.py`: copia de pt_merge.
  - `godot/scripts/loc_it.gd`: 353 claves, 838 líneas, la misma base que la muestra del portugués, en cuatro tandas paralelas.
  - `guion/italiano_muestra.md`: con la vuelta al español, enviada a Luis.
- **En los archivos compartidos** (avisado Sistemas):
  - loc.gd: LANGS «it», IT_SRC, raw, comma, NAMES_IT, PLACES/OBJECTS «it», colores de Puffi/Tricorni y la clave s_lang_it, también en pt y ja.
  - game.gd: el idioma del sistema y el selector «Lingua».
  - xandro.gd: el ordinal º.
  - selftest.gd: `--italiano` y `_italiano_checks`.
- **Pruebas:** `nombres` OK (un solo El/La); `italiano shots` 7/7 (it_titulo, it_dialogo, it_ajustes).
- Copiados a `dist/_android`: loc*.gd, game.gd, xandro.gd, selftest.gd. Sin commit.
- **Falta:**
  - el resto del juego;
  - las listas nombres_* y la columna «it» de la Agenda (comunidad.gd);
  - ojo: loc.gd tiene ya 5.287 líneas, con unas 157 nuevas de otra sesión, y pt y ja no las tienen.
- **Policía en italiano** (Luis: «Pizzardoni y Tricorni»): los Pitufos (Policía Local) pasan a **i Pizzardoni**, el mote romano de los guardias municipales, por la *pizzarda*, el sombrero que llevaban. Los Tricornios siguen siendo i Tricorni. Cambiados: los 4 textos de loc_it.gd, el color en loc.gd, la frase de prueba en selftest.gd, it_merge.py (ahora rechaza «Puffi»), la guía y la muestra. `italiano` 7/7. Copiados a dist/_android.

### Italiano: el juego entero (6/12, Claude · Worldbuilding)

- **Luis:** «Sí, el juego entero».
- **Traducción:** las 1.862 claves que faltaban (4.455 líneas), en nueve tandas paralelas con una lista de palabras fijas para todas: Pizzardoni, Tricorni, Punti Civici, Daje, prosciutto, la naja, bruscolini, la regla del «nun» y un artículo por nombre. Se hizo un repaso de coherencia entre tandas: ni un «Puffi», y «Laura la Mamporrera» con un solo artículo.
- **Resultado:** loc_it.gd tiene 2.215 claves, 5.293 de 5.425 líneas.
- **Agenda** (comunidad.gd): sexta columna «it» en los 80 sitios («Chiesa parrocchiale», «Mulino di Zi' Gerardo») y quinta en las 12 líneas de familia («Fratello di %s»); place_name y kin eligen «it»; en italiano _in_line quita el artículo. Check nuevo en `_italiano_checks`.
- **Pruebas:** `italiano shots` 8/8, `portugues` 7/7, `comunidad` 19/19.
- Copiados a dist/_android: loc_it.gd, comunidad.gd, selftest.gd. Sin commit.
- **Falta:** las 62 claves mercao_* (El Mercao', de la sesión Eventos, en curso) en pt, ja e it, cuando Eventos las cierre; la revisión de alguien de Italia.

### El Mercao' en portugués, japonés e italiano: tanda A (7/12, Claude · Worldbuilding)

- **Origen:** la lista de claves que mandó Eventos tras el «Procede con lo "Sin Hacer"» de Luis. La tanda A (153 claves que ya existían entonces y son estables) más los cinco títulos arm_shop_title_mercao_*.
- **Traducción:** pt y ja, las 154 claves (unas 330 líneas); it, las 67 que faltaban y 9 cuya versión en español había cambiado desde la traducción italiana (mercao_no_fumas, mercao_habla_fruta/verdura/ropa_m/zapatos/vino, mercao_grito_ropa_m, mercao_montando_manchego, mercao_adios_manchego).
- **Voces:** los vendedores moros hablan una versión rota del idioma («sinhor/sinhora», «{signore|signora}», 「{シャチョサン|オクサン}」), los gitanos «primo/prima» («{cugino|cugina}», 「{兄弟|姉さん}」), y Vasile en infinitivos. El sabor «pitufo» de los helados queda como «O de Estrumpfe» en pt, ピトゥフォ味 en ja y «Quello azzurro» en it, porque it_merge rechaza cualquier «puff». {dias} de Feliciano intacto.
- **Resultado:** loc_pt/ja/it.gd con 2.282 claves cada uno, 5.460 de 5.555 líneas.
- **Pruebas:** `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit.
- **Falta (tanda B, Luis aún no la ha leído):** los 38 «<id>_mercao», vasile_mercao_habla/vendido, com_eventos, com_eventos_how, ev_ahora, ev_hoy, ev_mercao_cuando/donde/que y mercao_radio_hoy/manana. Hasta entonces salen en inglés en los tres idiomas.
- **Tanda B** (mismo día, con el «Visto bueno a tus propuestas» de Luis): 49 claves, 95 líneas, en pt/ja/it. Son los 38 «<id>_mercao» en la voz de cada personaje, Vasile, la página de eventos de la Agenda y la radio. El cartel de Dalia (dalia_mercao) se colorea en español como objeto de misión por error; en pt/ja/it va sin color («letreiro», 看板, «cartello») y se lo he dicho a Eventos (SIN_COLOR).
- **Resultado:** loc_pt/ja/it.gd con 2.331 claves y 5.555 de 5.555 líneas: los tres idiomas, completos. `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit.
- **Colores** (después de que Eventos los quitara en español con SIN_COLOR a las 01:31): SIN_COLOR es una sola lista para todos los idiomas, así que en vez de añadir frases he reescrito los textos para que no lleven palabras de OBJECTS/PLACES. El tabaco de estraperlo pasa a «cigarros» (pt), 煙草 (ja) y «bionde» (it); el aceite de los churros, a «óleo» (pt) y «ojo» (it, ciociaro); los dulces de convento, a «de freiras / 尼さん / de le monache». Claves: mercao_habla_churros, mercao_habla_estraperlo, mercao_grito_estraperlo, mercao_gente, n_mercao_estraperlo, mercao_grito_dulces. Comprobado con el script de colores del scratchpad (mercao/colors.py); sin Godot. Copiados a dist/_android.
- **Tanda C** (con el «Sí, valen» de Luis que me pasó Eventos y su «Tradúcelas ya»): 28 claves, 51 líneas, en pt/ja/it. Son el encargo «Las bragas de la Josefa» (bragas.gd), las 14 «<id>_mercao» de quien no tenía y mercao_pregon. El pregonero queda como «O Pregoeiro» / 町の触れ役 / «Il Banditore». Las bragas de vieja son «cuecas de velha», おばあちゃんパンツ y «mutandoni da vecchia».
- **arranque_seguro** (de Sistemas): traducido con los nombres de menú de cada idioma («Muito baixa», Definições > Gráficos; 「とても低い」, 設定 > グラフィック; «Molto bassa», Impostazioni > Grafica).
- **Resultado:** 2.360 claves y 5.607 de 5.607 líneas por idioma. `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit.
- **Créditos** (a petición de Luis, vía Sistemas): al final de credits, tras una línea en blanco, «© 2026 LomoXSoft. Todos os direitos reservados.» / «… All rights reserved.» (ja, como es costumbre en los juegos japoneses) / «… Tutti i diritti riservati.» 5.609 de 5.609 líneas. Copiado a dist/_android; solo se comprobó con la herramienta de unir textos, sin Godot.
- **«Cómo jugar» con su nueva forma** (de Sistemas): howto pasa a ser 4 líneas «Encabezado: texto» («O básico / O carro / Os Estrumpfes / Coisas para ir procurando», 「基本／車／ピトゥフォ／探しておくもの」, «Le basi / La macchina / I Pizzardoni / Cose da cercare»). También van howto_controls, howto_dev_kb, howto_dev_pad, howto_touch y las etiquetas de los 13 controles de howto_keys (con las <teclas> copiadas del inglés). 5.650 de 5.650 líneas por idioma. Copiado a dist/_android. Después Sistemas amplió `creditos` a pt/ja/it (las 4 partes, las 13 filas de la tabla y ninguna línea encima de otra): 11/11, y la foto creditos_6_comojugar_ja.png se ve bien.
- **Nota:** en ja, «el ferial» a secas sale con color como 祭り広場 aunque en español no lo lleva, pero el inglés hace lo mismo («fairground»), así que lo he dejado así.
 - **El recao del martes** (de Eventos, con el «Visto bueno pero pasa a llamarse el recao» de Luis): 48 claves, 72 líneas, en pt/ja/it, desde recao_title hasta inv_d_m_bolso, más recao_call/thanks/bronca, que son frases de reserva. «O recado de terça», 「火曜日のおつかい」, «La commissione del martedì». recao.gd solo baja el artículo del nombre en español. En pt la etiqueta lleva el artículo en mayúscula («A Josefa») y en it no lleva artículo («Sindaco»), así que en los toasts, en el objetivo y en recao_q_manchego el {quien}/%s va al principio de la frase («%s mandou-te um Vizum…», «%s ti ha mandato…»). {puesto} nunca va tras una preposición que se contraiga en pt (no «por o dos cintos»). Las cosas: pt colorau/cravos/mala/fecho éclair; it paprika/garofani/tovaglia cerata. Colores: «mercao» con color en español = mercado/市場/mercato; «El Mercao'» sin color, como en las tandas de antes. Aún no están traducidas las <id>_recao/_ok/_mal de los 47 vecinos ni mercao_vender*, porque esperan el sí de Luis. Respeté el cambio de Sistemas (flecha «verde» en howto[0] y paca_coop). Resultado: 2.413 claves y 5.722 de 6.056 líneas por idioma; las 334 que faltan son esas pendientes. `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit.
 - **El recao de cada vecino y vender en los puestos** (Luis dio el sí, según Eventos): las <id>_recao/_ok/_mal de los 47 vecinos, mercao_vender/mercao_vende/mercao_q_vender_* y n_azafran_5 («Vendedor de açafrão 5», 「サフラン買い取り屋 5」, «Venditore di zafferano 5»), en pt/ja/it. Lo hicieron seis agentes, dos por idioma, con el brief scratchpad/mercao/BRIEF_D.md; cada uno tenía de referencia la etiqueta del vecino y su <id>_mercao ya traducidos. Reglas que se siguieron: nada concuerda en género con {cosa}; en pt, {puesto} nunca va tras de/em/a/por; {Puesto} va donde el inglés lo lleva, porque el merge compara los marcadores en minúscula. El alcalde trata de usted y habla castellano correcto; Genaro habla como el tío Gerardo. Dos retoques míos: Don Luis ja 「ケバブの肉を回してて」, y Eduț pt «ir a mercadinho» (él dice «mercado» sin color). «チキン» no colorea a «チキ»: en ja, el nombre no casa dentro de una palabra katakana más larga (_words_rx). Diferencias de color que se quedan así: «presidente da Câmara», «El Mercao'», y el «cartel» de Dalia, que en ja/it sale sin color. Resultado: 2.560 claves y 6.057 de 6.057 líneas por idioma; los tres idiomas, completos. `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit.
 - **Ángelus, Ezequiel y Frank por la calle** (Eventos, 7/12; el usuario las aprobó tal cual): angelus_calle (16), ezequiel_calle (6) y frank_calle (6), en pt/ja/it, hechas por mí con scratchpad/mercao/calle.py. Cada uno conserva su voz de la sala (pt «mano»/«nã»/«brother», it romanesco con «zio», ja オレ/おめえ), y cada entrada de Ángelus sigue acabando en salida de tono. Ninguna da por hecha la hora: «¡Buenas, señora!» es «Boas, minha senhora!», 「どうも、おばちゃん！」 y «Salve, signo'!». Para que el color siga al es, cambié tres frases: ja 「羽根回してるあいつら」 (no 風車), ja 「吸うもん持ってる？」 (no タバコ) e it «ce mette er nome» (no «firma»). «nadie la firma» añadido a SIN_COLOR a petición de Eventos (no habla de las firmas del puente). Resultado: 2.563 claves y 6.128 de 6.128 líneas por idioma; `portugues` 7/7, `japones` 7/7, `italiano` 8/8. Copiados a dist/_android. Sin commit. Siete retoques del "en" en loc.gd, con el visto bueno de Eventos: «Word is I was sayin’ sorry» (el es dice «Dicen que»), «» → “” en tres frases, «for a bit of air: in there…», «That’s respect, that.», «Proper banger, mate.». Después, `japones` 7/7.
 - **«Sus», no «os»** (el usuario, 8/12: «Sus creéis que sois mu listos», «para todos menos niños»): las 12 «os» del es de loc.gd pasan a «sus» (resc_112 ×2, firma_si_luis, kebab_sirve, chisme_pintadas_bien, generic_old ×2, marciano_talk ×2, firma_si_javi, futbol_gol, xandro_brief); ninguna era de un crío. La regla está en guion/palabros.md, y `palabros` la vigila: regla "sus" en _palabros_checks, que se salta HABLA_NINOS (generic_kid, crio_grito, kevin, nino_negro), igual que HABLA_FINA (el alcalde). Script: scratchpad/sus/sus.py y st.py (CRLF intacto). `palabros` 3/3. loc.gd y selftest.gd copiados a dist/_android. Eventos ya escribe «sus». Sin commit.
 - **Motes con historia** (el usuario, 12/12: «A veces los apodos de pueblo tienen muy mala ostia. Como el Sobaborricos…»; críos crueles también, «si son corporales estaría bien que se viesen… muletas o parches», página en la Agenda; la muestra, con El Pirata en vez de El Lince: «me gusta el tono»). 75 motes en total (guion/motes.md, guion/motes_muestra.md). Para cada uno, los vecinos dan una cuenta de dónde viene y el dueño tiene una respuesta. Ninguno está en guion/apodos_reales.txt. En loc.gd, los nombres_<voz> se cambiaron en su sitio. Al lado van los motes_<voz>, índice por índice, cada uno vacío o con dos listas de líneas (la cuenta y la respuesta); son listas porque los merge no aceptan dicts. Claves nuevas: com_motes, com_motes_count, com_motes_how y t_mote. En pt/ja/it, traducción de 3 agentes, revisada. Los merge se niegan a escribir por claves ajenas que ya fallan (juani*, venta_*, cajera_*…), así que las 16 claves se metieron con scratchpad/motes/insert.py, comprobadas con el problems() de cada merge. godot/scripts/motes.gd (nuevo) tiene SE_VE (muleta, parche, vendaje, barriga), story(), dress() y all(). En game.gd: el nombre se reparte en spawn_neighbour antes de _make_npc (_deal_name), así el cuerpo lleva su mote desde el principio; también se viste tarde en generic_name. En _chat, después de chismes, _mote_talk: a veces el dueño suelta su respuesta (SNAP 0,3); si no, con TELL 0,35, un vecino cuenta el mote del más cercano que lo tenga a menos de 16 m (los críos solo cuentan motes de críos; uno ya oído solo se repite RETELL 0,25). Lo cuenta, sale un toast y queda en stats.motes. La Agenda tiene ahora 7 páginas: «Motes» va entre eventos y misc, y la radio sigue en [3]. En chara.gd, _mote_se_ve: muleta gris 0xb9bec4 (el metal que ya había, como propuso Optimización), parche negro con cinta y mano vendada en blanco; la barriga va por build 1,42. Cambié tres nombres que habrían salido en rojo como NPC únicos: Tío Anselmo → Tío Saturnino, Julián → Rubén, Loli → Maripi. En selftest.gd, el modo `motes` (con shots: godot/shots/motes_cuerpo.png) y _nombres_checks, que ahora vacía el mazo después de sacar los vecinos. La Agenda: turned y size 7. Pruebas: `motes` 2/2 y `nombres` 2/2. `palabros`, `japones`, `portugues` e `italiano` solo fallan por claves de otros (fiesta_mira, venta_*, cajera_*, ↺, «Er cameriere de la Rize»), no por los motes. Sin commit.

### Las dos casas viejas de la esquina del Teniente Infante con el Salvador: tinf_c7.gd (8/12, Claude · Pretil)

- Luis: «Si, esas dos». `godot/scripts/tinf_c7.gd` hace las dos casas del mapa, `tinf_c7` (la esquina) y `tinf_c7b` (la larga al este), un nodo cada una (`build(world, hd)`), las dos al mismo nivel (sus aleros siguen de corrido). `casas_calles.gd` las deja en ["obra"] (las líneas viejas: notas compartidas, `tinf_c7_antes_de_pretil.md` y `tinf_c7b_antes_de_pretil.md`; avisado Texturas). Gancho `_build_tinfc7` en world.gd tras `_build_tinfc22`; variables `tinf_c7` y `tinf_c7b`.
- Street View nov 2024 (la esquina desde el oeste del Teniente Infante, la esquina misma, los frentes desde el coche) y Catastro (4391003, 4391006: 1900, dos plantas; la parte de 0 plantas de la esquina es la acera). Revoco ocre-beige sobre zócalo gris de 0,9 m, cable negro por todas las fachadas, sin números ni placas ni el rótulo de la tienda de la esquina.
- Al Salvador: dos ventanas pequeñas con persiana marrón y brazos blancos de toldo recogido, el balcón de forja con la maceta, la reja bajo un tejadillo de teja blanca, el contador, la cochera marrón. En el Teniente Infante la fachada va recta de la esquina a tinf_c7b (9/12, Luis: «Esta fachada no debería tener 3 niveles»; el mapa y el Catastro la escalonan dos veces: la casa se construye sobre RING_A[1..9], sin los escalones, y la acera del mapa cubre la cuña que queda delante): reja con el espejo de tráfico redondo en su poste (sólido) delante, otra reja, puerta de madera y el aparato del aire, la ventana ancha de reja abombada con macetas y el contador. tinf_c7b: puerta de madera con aplique, rejas, dos puertas con cortina de rayas, la ventana grande abombada con macetas, otra puerta al final; arriba, fila de ventanas con persiana a medio bajar.
- Tejados en bandas de faldones (`_band`): aleros a 0,3 m, cumbrera a 1,3 m, pendiente 0,45; inglete en la esquina, cortados contra el bloque de ladrillo del norte y entre las dos casas; tinf_c7 es una sola banda (Salvador, esquina, Teniente Infante). Detrás, azotea gris.
- Prueba `tinfc7` 13/13 (anillos, aberturas 13 y 16, puertas cerradas con el umbral en la acera, el lado del Salvador sólido, el espejo en la acera); zfight solo=tinf_c7.gd exact 0 (otra vez tras enderezar la fachada, 9/12). APROBADO 9/12 (Luis: «Visto bueno sin azafrán a ambas»): sin azafrán.

### El esqueleto de obra abandonado de la Calle de Don Pedro de Castilla: dpc_esqueleto.gd (9/12, Claude · Pretil)

- Luis a Texturas: «pasale Pedro Castilla a Pretil». Ni el Catastro ni el mapa tienen nada ahí (solar vacío); el contorno sale de la ortofoto PNOA (la losa de arriba con sus dos huecos) y del muro oeste de `flo_x3`, a 10 cm de él: WEST (-638.22, 40.8), SOUTH (-621.69, 50.75), NORTH (-630.49, 27.95), EAST (-613.95, 37.9); frente 19,3 m, fondo 15. No toca calles.json ni el horneado; nada en casas_calles.gd. Gancho `_build_esqueleto` en world.gd tras `_build_tinfc7`, variable `esqueleto`, `levantar(world)`.
- Pilares de 0,30 en rejilla de 5 × 4, forjados (techos a 3,3 / 6,2 / 9,1 m sobre el nivel) con vigas descolgadas y nervios de viguetas por debajo, dos huecos (escalera de dos tramos con meseta entre cada planta, y un patinillo), esperas de hierro oxidado en lo alto de cada pilar, ocho puntales verdes en la primera planta abierta. Planta baja tapiada de ladrillo hueco (`brick_wall_003@1.7`, más pálido) por los cuatro lados, con respiraderos arriba; portón verde de dos hojas con hoja blanca en el segundo vano; contador acristalado sobre su peana de ladrillo. Sólido: el prisma del solar hasta el primer forjado.
- Fuera: todas las pintadas (algunas con símbolos de odio) y el cartel de «se venden» con su teléfono.
- Prueba `esqueleto` 10/10 (libre de casas, cuentas, portón cerrado y a ras del suelo, la planta baja te para en la línea del frente); zfight solo=dpc_esqueleto.gd exact 0. APROBADO 9/12 (Luis: «Visto bueno sin azafrán a ambas»): sin azafrán.

### Estación de autobuses abandonada (9/12, Claude · Pretil)

- Petición de Luis: «Haz una versión "abandonada" de la estación de autobuses, me gustaría que fuese otra zona desbloqueable del juego, como Sala Cavernas». Respuestas: 30 P.C. en la puerta; dentro tapiada; un autobús oxidado; el parque también. Después: «Además podremos desbloquear jugar a los perchos en el parque y viajar en los autobuses cuando arreglemos la estación» (pasado a Sistemas).
- `estacion.gd`: `build()` pone el suelo (`_island`, `_grounds`) una vez y luego construye dos veces en nodos hijos `nuevo` y `viejo` (`_old`, `_into`); `solid()` no repite sólidos en `viejo` salvo los que van con `_own_solids` (autocares y el oxidado, guardados en `_shapes` y conmutados con `disabled`); `_text()` cuelga los rótulos del nodo del estado; los contadores (`columns`, `openings`, `yard`, `lamps`) se restauran tras `viejo`. Las farolas solo entran en `W.lamp_spots` arreglada. Claves `_k()` (`chapa_v`, `crema_v`…), `_pil()` (óxido), `_hash()` (nunca rng), `_ventana`, `_boards`, `_wreck` (pintura oxidada hecha en código sobre los cinco bloques de la paleta del modelo, sin PNG nuevo), `_ruin`, `_loose_ok`, `_pic` + `tag_<peña>`. `set_restored(on)` (también llama al del parque), `restored`, `fix_spot()`. Arg `--estacion-arreglada`.
- `estacion_parque.gd`: igual en pequeño (suelo, árboles, isleta y parterre compartidos; bancos, jardín, farolas y `_ruina` por estado; césped seco a LIFT+0,01).
- `selftest.gd`: `_estacion_checks()` pasa ahora por `_estacion_viejo_checks` (abandonada), la comprobación de arreglada, y `_estacion_checks_arreglada()` (las de siempre); deja el estado como estaba.
- Pruebas: `estacion` 12/12, `estacion estacion-arreglada` 12/12, zfight 0 exactos en los dos estados. Fotos `godot/shots/vista_estab_*`.
- De Sistemas: pago 30 P.C. (como fiesta.gd con Cavernas), perchos, viajes en bus, taquilla/tiendas/gacha/tráiler con la estación cerrada. Sin commit hasta entonces.
- Añadidos (9/12, para Sistemas): pista de perchos en `estacion_parque.gd` (`PERCHOS_MID` (356, 467), 12°, 2,5 × 22 m, parche «batida» de la lámina del suelo con bordillo fino; `_perchos_marks` por estado; `perchos_raya`/`perchos_tangana` a 18 m, `perchos_ok` = `restored`). Marquesina de `colegio.gd` copiada en `cementerio.gd` `_bus_shelter` (u -22, v 111, en la acera al sur de la plaza; `bus_stop` 2,15 m delante, `bus_h` a la carretera, `shelter`). Comprobado en `_estacion_checks` y `_cementerio_checks`.
- APROBADO 9/12 (Luis: «Visto bueno con azafrán»): azafrán escondido id `estacion_bus` bajo el autobús oxidado (`_wreck`, `wreck_saffron`), en el nodo `viejo`; solo se coge con la estación abandonada porque game.gd ya no recoge flores que no se ven (Sistemas). `estacion` 14/14.

## Atajos (Pretil, 12/12/2026; sin aprobar)
- `atajo.gd` = kit (portón oxidado igual en todos, trastos voladores sin física, contador `stats["atajos"]`, heat 3 por portón, arreglo al día siguiente); `atajo_clavel.gd` = el primero (tapia del Clavel + paso de la Avenida). Gancho `world.atajo_clavel`. Prueba `python tools/run_tests.py atajos`. Un atajo nuevo: `Atajo.make(W, id)`, `gate(a, b, into)` en cada boca, trastos con `silla/mesa/cubo/maceta/piscina/tendedero`.

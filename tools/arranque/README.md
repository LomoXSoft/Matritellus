# Recuperación al arrancar en Android

Si el juego se cierra durante la carga, pide una foto de la esquina inferior derecha **en el intento siguiente**, sin desinstalar ni borrar datos. Junto a la versión aparece la última fase iniciada y el motivo de salida registrado por Android. Por ejemplo, `night/3` indica que la última fase registrada era la vista nocturna y Android señaló falta de memoria. El código por sí solo no identifica el recurso responsable.

| Código | Fase anterior |
|---|---|
| `legacy` | Marca antigua que no identifica la fase |
| `build`, `actors`, `props` | Construcción del mundo, personajes y atrezo |
| `graphics`, `enable` | Ajustes y activación del dibujo 3D |
| `models`, `hud` | Muestra temporal de coches y personajes, interfaz |
| `day`, `lamps`, `night`, `cleanup` | Vistas de día, encendido, vistas de noche, retirada de la muestra |
| `settle`, `first` | Espera de la primera imagen y estabilización posterior |
| `title` | Fin de carga y primeros segundos de la portada o la llegada a otro pueblo |

El número es el motivo de ApplicationExitInfo. Los más útiles son 3 (memoria), 4 (fallo de la aplicación), 5 (fallo nativo) y 6 (la aplicación dejó de responder). Un signo de interrogación indica que no hay un motivo verificable. Los cierres voluntarios y las terminaciones en segundo plano reconocidas no activan por sí mismos la recuperación.

Tras una interrupción gráfica, el siguiente intento omite la muestra y los vuelos de preparación. La primera vista jugable sigue dibujándose bajo la pantalla de carga. El juego conserva esta decisión para la combinación de motor, GPU, versión del juego y versión del precalentamiento, sin dar por compilados los shaders omitidos. Una marca antigua sin detalle también permite probar esta vía al actualizar. La primera aparición de algún efecto durante el juego podría dar un tirón.

El fichero local `user://arranque_android.json` conserva la última interrupción y la clave de exclusión. La marca `user://arranque_en_curso.txt` se retira al superar el periodo de seguridad de la portada o al cerrar la ventana voluntariamente. La salida de diagnóstico se identifica por `boot-android:`.

El lector valida los tipos y el tamaño de los datos. Una marca incompleta o dañada usa la recuperación de `legacy`. Un historial dañado por sí solo no activa el rescate. Cada escritura comprueba el tamaño y el estado del temporal antes de sustituir la marca anterior.

## Comprobar un cierre de la versión antigua

Si el tester acepta conectar su teléfono por ADB a un equipo de confianza, se puede comprobar la última salida del proceso principal sin instalar nada en el móvil. Anota en el teléfono la hora justo antes y después de un único intento. Usa la fecha y hora locales del móvil con unos segundos de margen a cada lado. En PowerShell, desde la raíz de ASTRA y con solo ese dispositivo conectado, sustituye las dos horas de ejemplo.

```powershell
adb shell dumpsys activity exit-info com.lomoxgames.matritellus | python -B tools/arranque/ultima_salida.py --desde "2026-12-19 08:15:00" --hasta "2026-12-19 08:18:00"
```

El filtro lee la entrada estándar y solo muestra la hora y los códigos numéricos de la última salida compatible. No hace falta enviar el volcado original. No cierres el juego a la fuerza durante la medición. Si hay varias ejecuciones, un cierre posterior podría ocultar el que interesa. Un resultado vacío también puede indicar que el dispositivo no expone ese registro o usa un formato diferente.

## Prueba sin dispositivo

Desde la raíz del proyecto con Godot 4.7.2 en PowerShell, usa

```powershell
godot --headless --path godot --script "$pwd/tools/arranque/test_android.gd" -- --selftest --android-carga --calentar
```

La prueba inyecta motivos de salida y usa ficheros temporales propios. Comprueba los estados de recuperación, la carga de scripts y la persistencia. El renderizado y el comportamiento del sistema al cerrar un proceso requieren pruebas aparte en el teléfono.

La prueba de suelo carga dos instancias que comparten una malla y comprueba que, cuando esa malla cambia, se descarten los datos de las dos posiciones durante y después de la carga.

```powershell
godot --headless --path godot --script "$pwd/tools/arranque/test_suelo_compartido.gd" -- --selftest
```

En una APK de laboratorio, añade `--prueba-recuperacion` a `--selftest --android-carga` para activar las marcas de prueba separadas con prefijo `prueba_`. Añadir `--simular-fallo-grafico` a esas opciones fuerza el recorrido de recuperación aunque se haya solicitado `--calentar`. La decisión se conserva en ese perfil de prueba. Usa un perfil de laboratorio limpio para volver a medir la ruta completa.

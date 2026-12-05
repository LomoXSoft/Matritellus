# Calle del Teniente Infante, a mano (Pretil)

Luis, 3/12/2026: «Podríamos continuar con la continuación después de la antigua perla. Subiendo la calle teniente infante. Con las casas y negocios de los dos lados de la calle hasta el salvador».

El tramo va de La Antigua Joya (`real_joya.gd`, ya hecha) hasta la calle del Salvador. Calle de 9 m, sentido único, sin acera en la acera norte junto al bar.

## Inventario (de oeste a este)

- **Norte:** tinf_11 (la Joya, hecha) · **tinf_13 (hecha, abajo)** · tin_15 (ménsulas) · tin_x11 y tin_x10 (planas) · de −12,5 a 2,4 sin aclarar · cerv_b709 (esquina) · después el recinto de la iglesia (no es mío).
- **Sur:** tinf_14 (la asociación azul y blanca) · tin_16 (cornisa, 28,6 m) · noche (de otra sesión, x −19 a −11, no tocar) · tin_x6 · castilla_b007 (esquina) · tinf_c18 · tinf_c20 · tinf_c22 (esquina con el Salvador).

## 1. tinf_13: casa 13, bar «El Recado» y la casa de ladrillo (`tinf_trece.gd`)

- Línea `"tinf_13": ["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tinf_13_antes_de_pretil.md`). Gancho en world.gd (`_build_tinftrece`).
- Tres fachadas en una línea de 17,4 m: casa 13 crema con balcón; el bar en blanco bajo el remate marrón de festón, con la persiana de la «Churrería», la puerta de rombos con «El Recado» (nombre de Luis) y la persiana de la «Cafetería»; el bajo de ladrillo con «SE ALQUILA». Cornisa gris, faldón de teja y azotea detrás.
- Horario del bar (mío): 7–13:30 y 17:30–23 todos los días; siempre abierto en Modo Golismeo. Dos persianas bajan al cerrar.
- **Terraza** (Luis: «Ponlas»): en la calzada como la real, 1,30 m de fondo (lo que da la calle), barandilla negra en dos tramos abierta ante la puerta, dos sombrillas blancas plegadas, 4 mesas con sillas que pone props.gd (`world.extra_terrazas`), zona en `world.sin_muebles`. Avisado Sistemas por el tráfico.
- Pruebas: `tinftrece` 11/11; `zfight solo=tinf_trece.gd` exacto 0,002 m².
- Fotos: `guion/fotos/teniente_infante/tinf13_terraza.jpg`.
- Sistemas (3/12): CACHE CASAS OK.
- APROBADA por Luis (3/12: «Visto bueno»). Azafrán propuesto (balcón sobre la puerta del bar), sin respuesta: no puesto.

## 2. tinf_14: el casino de la sociedad y su portalón (`tinf_catorce.gd`)

- Línea `"tinf_14": ["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tinf_14_antes_de_pretil.md`). Gancho en world.gd (`_build_tinfcatorce`).
- Blanco con todos los bordes en azul intenso. Portalón al este (4,1 m, la tira estrecha del anillo): arco con puerta azul de dos hojas y postigo, ventanita con reja, alero de tejas azules. Casino: escaparate con «El Casino» grabado (y «Vinos · Cervezas · Tapas»), pizarra con la frase de Sancho (texto de Cervantes) en letra de brocha, puerta de forja, ventana con reja, el cartel largo «SOCIEDAD RECREATIVA CULTURAL» (Luis, 3/12: «"Sociedad recreativa cultural" está bien»: sin nombre detrás), balcón corrido con la pared azul detrás, tres balcones con marco azul y carpintería de madera, dos murales negros dibujados por mí (caballero a caballo con sol y molinos; caballero de pie con escudero), aire acondicionado, cornisa blanca con filo azul. Fuera: el cartel de cerveza y los carteles pegados.
- Horario (mío): 8–15:30 y 17–24 todos los días; persiana azul sobre el escaparate al cerrar.
- Terraza en la franja de aparcamiento: el mapa pone el bordillo a 0,11 m de la pared, así que va de 0,7 a 1,9 m, estrecha, una fila de mesas con una silla a cada lado a lo largo de la calle (Luis: «Pon una terraza estrecha, como es de una sola dirección con que quepa un coche debería valer»); valla negra de paneles, 6 mesas por props.gd, dos sombrillas plegadas contra la pared. Avisado Sistemas (tráfico y `_terrace_owner`).
- Pruebas: `tinfcatorce` 11/11; zfight exacto 0,17 m² (restos pequeños). Fotos: `guion/fotos/teniente_infante/tinf14_casino.jpg`.

## 3. El solar tapiado junto al casino (`tinf_solar.gd`)

- Luis, 3/12: «Nos hemos dejado aquí algo? Está vacío». Es un solar de verdad (Street View 2024): tapia de ladrillo visto de 2,35 m con una puerta de chapa vieja (papeles sin letras), árboles detrás, y la medianera alta y encalada de la casa de la esquina de San Francisco (`sfran_b001b`, genérica) con las siluetas grises de casas viejas.
- Sin casa del mapa: script propio con gancho `_build_tinfsolar`. Del lado del solar, piel encalada a 3 cm de las paredes de sfran_b001b (no toco su línea), una tapia de fondo, suelo verde, 52 matas y 6 árboles de varios tamaños (Luis: «Podemos poner arboles dentro, para que no quede tan feo»). El costado oeste del casino ahora es blanco con ladrillo asomando (`_costado` en tinf_catorce.gd).
- Pruebas: `tinfsolar` 2/2; zfight exacto 0,03 m². APROBADOS casino y solar por Luis (3/12: «Visto bueno»); azafrán propuesto sin respuesta, no puesto. Fotos: `guion/fotos/teniente_infante/tinf_solar.jpg`.

## 4. La casa 15 y la barbería con su poste (`tinf_barberia.gd`)

- Luis, 3/12, con una foto actual de la barbería: «Bastante genérico, lo podemos dejar así. Pero me gustaría añadir el rotativo tricolor funcional a la pared de la barbería»; y el 5/12: «quería decir que usases la foto de la barbería como referencia Y ADEMAS que el rotativo fuese funcional». La casa sigue siendo la genérica de Texturas. En su línea solo cambia el local oeste, que pasa a ser un hueco: `gar .145 2.5 2.6 k=hueco`; el escaparate de al lado pasa a `shop .31 2.0` para dejar pilar al poste. La línea vieja está en las notas compartidas, `tin_15_antes_de_pretil.md`. Comprobación de caché de Sistemas: OK.
- `tinf_barberia.gd` (gancho `_build_tinfbarberia`; sustituye al primer `tinf_poste.gd`, que he borrado) rellena el hueco:
  - el frente: lados de losa rosada, peldaño gris, cristalera de aluminio negro (fijo, hoja estrecha, puerta con tirador largo y fijo) y un solid en el cristal;
  - los precios en círculos negros con aro rojo: CORTE 9 €, BARBA 5 €, LAVAR 2 €, NIÑOS 7 €, JUBILADOS 7 € y MECHAS 30 €;
  - dentro, iluminado: suelo de cuadros, espejo con repisa y dos sillones;
  - encima, el cartel blanco «B A R B E R I A», bajado sobre la parte alta del hueco porque el balcón genérico de arriba está a 2,88 m, con un sello redondo «BARBERÍA / LOS PRIMOS» (nombre inventado);
  - en el pilar oeste, ocho pósters de cortes (dibujo mío, no las fotos) y la pegatina «CONECTADA A CENTRAL», sin marca;
  - en el pilar este, el poste: gira e ilumina mientras abre.
- Cerrada: baja la persiana azul (la de Street View), el poste se para y el cartel se apaga. Horario mío: L-V 9:30-14 y 16:30-20:30, sábado 9:30-14.
- Lo que he dejado fuera: los teléfonos y la marca de la alarma.
- Pruebas: `tinfbarberia` 4/4 (incluye que el poste gira solo en horario y se para con la persiana bajada fuera de él); zfight exacto 0. Fotos: `guion/fotos/teniente_infante/tin15_barberia.jpg`. Va en los instaladores rehechos de la 0.4.0 (Sistemas, 5/12; `aceras_suelos.json` regenerado por su suelo). APROBADA por Luis el 5/12 («Visto bueno, sin azafrán»): sin azafrán.

## 5. La casa 16, la casa larga crema (`tinf_dieciseis.gd`)

- Luis, 5/12, al ver la genérica: «Hacerla a mano, le faltan muchos detalles». Línea `"tin_16": ["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tin_16_antes_de_pretil.md`; Texturas avisado, horneado de las 08:40 con ella dentro). Gancho en world.gd (`_build_tinfdieciseis`).
- Medidas de Street View (noviembre de 2024, cuatro sitios): los vanos por los ángulos a que se ven (la casa es simétrica respecto a la puerta, vanos cada 4,3 m, puerta a 16,67 m de la punta este), las alturas por los ángulos desde la cámara del coche (banda del primer piso a 3,2 m, cornisa a 6,8 m, pretil hasta 7,85 m y su onda 0,55 m más sobre la puerta).
- Portalón (los 4,7 m del este, junto al Noche, más bajo): arco con portón de madera de dos hojas con postigo y placa de VADO sin número, dos guardacantones de piedra, ventanita con celosía de madera, alero de teja, bajante.
- Casa: zócalo ocre, puerta de dos hojas con cuarterones en recerco de granito gris, cuatro ventanas con rejas de forja (anillos), pilastras ocres en las puntas, banda ocre con línea blanca, cinco balcones en losa gris con barandilla de forja, frontones curvos con rosetón en las cuatro ventanas de los lados y remate recto en la del centro, cornisa ocre escalonada, pretil crema con albardilla ocre y la onda sobre la puerta. Farol de pared que se enciende de noche (sin sombras, sin luz: solo la bombilla brilla). Tejado plano detrás del pretil; el portalón con su faldón de teja.
- Tres árboles recortados en la acera (alcorque, tronco, copa de bolas que sale hacia la calle, no hacia la pared), sólidos, con `keep_walk_clear`. Quitado: el cartel de la inmobiliaria y las placas junto a la puerta.
- Pruebas: `tinfdieciseis` 4/4; zfight exacto 0 (`tinf_catorce` al lado: 0,079 m², como estaba). Fotos: `guion/fotos/teniente_infante/tin16_mano.jpg` (desde los mismos sitios que Street View).
- Sistemas (5/12): caché OK (4709 casas); `aceras_suelos.json` regenerado y `aceras-suelos` 12/12.
- APROBADA por Luis el 5/12 («Visto bueno, sin azafrán»): sin azafrán.

## 6. tin_x11, el bloque de la caja de ahorros: se queda genérico

- Luis, 5/12, al ver la genérica: «Dejarlo así, no es un edificio relevante». Sin cambios. Fotos: `guion/fotos/teniente_infante/tinx11_generica.jpg`.

## 7. tin_x10, el bloque de los balcones de azulejo: se queda genérico

- Luis, 5/12, al ver la genérica: «No está muy mal. Pasamos al siguiente». Sin cambios. Fotos: `guion/fotos/teniente_infante/tinx10_generica.jpg`.

## 8. tin_x6, la casa vieja tostada entre el Noche y la farmacia: se queda genérica

- Luis, 5/12: «Dejarla así». Fotos: `guion/fotos/teniente_infante/tinx6_generica.jpg` (con la esquina de enfrente, cerv_b709, abajo a la derecha).
- Lado norte: entre tin_x10 y la calle Cervantes no hay hueco. Es el costado de `cerv_b709` por el Teniente Infante (12,6 m más el chaflán), con la óptica en la planta baja; la genérica es un bloque liso de ladrillo.

## 9. cerv_b709, la esquina de la óptica (Teniente Infante con Cervantes): a mano en `tinf_optica.gd`

- Luis, 5/12: «Si hazla a mano. En vez de Opticalia Innova la llamaremos Óptica Calia».
- Bloque de bajo y cuatro plantas, todo de azulejo marrón con bandas crema bajo las ventanas. Tiene tres tandas de balcones de madera: la esquina (Teniente, chaflán y Cervantes), el oeste del Teniente y el norte de Cervantes. Toldos de rayas en la primera planta y alero hondo.
- Planta baja de piedra crema:
  - Teniente Infante: cochera, portal y dos escaparates de la óptica.
  - Chaflán: el escaparate grande.
  - Cervantes, bajo una marquesina con techo de listones y focos: la óptica, la tienda de ropa «El Roble» (nombre mío; en la foto es una marca), la relojería «Las Agujas» (nombre mío) con la rejilla encima, un segundo portal y un ventanuco con reja.
- Horarios (míos), con cierre y persiana gris:
  - óptica y relojería: L–V 9:30–13:30 y 17–20:30, S 10–13:30;
  - El Roble: L–S 10–14 y 17–21.
- Detrás del cristal hay un cuarto iluminado; el del chaflán es corto para no cruzarse con los de las dos calles.
- La marquesina sale 1,1 m, como en Street View. La acera del mapa es estrecha y vuela 0,76 m sobre la calzada a 2,85 m de altura; la prueba mide esa altura libre.
- `casas_calles.gd`: "cerv_b709": ["obra"]. La línea vieja está en las notas compartidas, en `cerv_b709_antes_de_pretil.md`.
- Prueba `tinfoptica` 10/10 y zfight exacto 0 (28.911 triángulos). Fotos: `guion/fotos/teniente_infante/optica_mano.jpg`. Pendiente del visto bueno.
- Luis, 5/12 (respuestas): «1. Esos mismos» (El Roble y Las Agujas), «2. Azafrán dentro», «3. Que se pueda entrar y vendan gafas. La dependienta se llamará Dalia, lleva bata blanca y gafas y pelo negro lacio, se queja del cartel del a entrada que debería ser Óptica Dalia pero la cargaron al imprimirlo y es más barato cambiarse legalmente el nombre que el letrero de la puerta. Si vuelves a hablar con ella días después pasará a llamarse Calia (Antes Dalia) y te dirá que resolvió el problema de los nombres del cartel», «4. Cuando esté todo pasamos a la farmacia».
- Interior:
  - `calia_dentro.gd` hereda el decorado de la Corsa (`optica_dentro.gd`, que ahora lleva vars spot0/tint/wall_tint/dir/saffron_id) y lo pone en (-500, -1550), en azul marino.
  - Sus dibujos salen de `tools/optica/calia.py`, en `assets/calia/`.
  - La flecha está ante la puerta blanca del Teniente Infante. La acera es estrecha: puerta a 0,1 m y salida a 0,7 m.
- Azafrán escondido: en el suelo, bajo la mesita redonda del probador, junto a su pie (id "calia"). Leí «Azafrán dentro» como «sí, y dentro de la tienda».
- Dalia:
  - `dalia.gd`, como fatima.gd: 20 € el par y sin regalo.
  - El primer día se queja del cartel. Otro día cuenta lo del registro (stats `dalia_calia`) y pasa a llamarse «Calia (antes Dalia)».
  - Sus frases están en `dalia_loc.txt`, en las notas compartidas. Sistemas engancha game.gd, loc, gacha, paseos, Agenda, relaciones y registros; la tienda queda cerrada hasta el Vizum de Josefa, como la Corsa.

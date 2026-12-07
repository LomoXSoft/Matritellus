# Calle del Teniente Infante, a mano (Pretil)

Luis, 3/12/2026: «Podríamos continuar con la continuación después de la antigua perla. Subiendo la calle teniente infante. Con las casas y negocios de los dos lados de la calle hasta el salvador».

El tramo va de La Antigua Joya (`real_joya.gd`, ya hecha) hasta la calle del Salvador. Calle de 9 m, sentido único, sin acera en la acera norte junto al bar.

## Inventario (de oeste a este)

- **Norte:** tinf_11 (la Joya, hecha) · **tinf_13 (hecha, abajo)** · tin_15 (ménsulas) · tin_x11 y tin_x10 (planas) · de −12,5 a 2,4 sin aclarar · cerv_b709 (esquina) · después el recinto de la iglesia (no es mío).
- **Sur:** tinf_14 (la asociación azul y blanca) · tin_16 (cornisa, 28,6 m) · noche (de otra sesión, x −19 a −11, no tocar) · tin_x6 · castilla_b007 (esquina) · tinf_c18 · tinf_c20 · tinf_c22 (esquina con la Calle Cervantes: a mano en `tinf_c22.gd`, la tienda «Tatuajes Veneno», 6/12).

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
- Prueba `tinfoptica` 10/10 y zfight exacto 0 (28.911 triángulos). Fotos: `guion/fotos/teniente_infante/optica_mano.jpg` y `optica_dentro.jpg`. APROBADA (Luis, 5/12: «Visto bueno, farmacia»), con el azafrán dentro.
- Luis, 5/12 (respuestas): «1. Esos mismos» (El Roble y Las Agujas), «2. Azafrán dentro», «3. Que se pueda entrar y vendan gafas. La dependienta se llamará Dalia, lleva bata blanca y gafas y pelo negro lacio, se queja del cartel del a entrada que debería ser Óptica Dalia pero la cargaron al imprimirlo y es más barato cambiarse legalmente el nombre que el letrero de la puerta. Si vuelves a hablar con ella días después pasará a llamarse Calia (Antes Dalia) y te dirá que resolvió el problema de los nombres del cartel», «4. Cuando esté todo pasamos a la farmacia».
- Interior:
  - `calia_dentro.gd` hereda el decorado de la Corsa (`optica_dentro.gd`, que ahora lleva vars spot0/tint/wall_tint/dir/saffron_id) y lo pone en (-500, -1550), en azul marino.
  - Sus dibujos salen de `tools/optica/calia.py`, en `assets/calia/`.
  - La flecha está ante la puerta blanca del Teniente Infante. La acera es estrecha: el punto de la puerta queda a 0,3 m de la fachada en su lado este, la salida a 0,7 m en su lado oeste y la flecha ante la puerta a 0,7 m.
- Azafrán escondido: en el suelo, entre la mesita redonda del probador y la pared, tapado por la mesita según entras (id "calia"). Leí «Azafrán dentro» como «sí, y dentro de la tienda».
- Dalia:
  - `dalia.gd`, como fatima.gd: 20 € el par y sin regalo.
  - El primer día se queja del cartel. Otro día cuenta lo del registro (stats `dalia_calia`) y pasa a llamarse «Calia (antes Dalia)».
  - Sus frases están en `dalia_loc.txt`, en las notas compartidas. Sistemas engancha game.gd, loc, gacha, paseos, Agenda, relaciones y registros; la tienda queda cerrada hasta el Vizum de Josefa, como la Corsa.

## 10. castilla_b007, la esquina de la farmacia (Teniente Infante con la Av. de Castilla-La Mancha): a mano en `tinf_farmacia.gd`

- Luis, 5/12: «A mano», tras ver la casa genérica (`farmacia_generica.jpg`).
- Bloque de ladrillo de los setenta: bajo y tres plantas. Las plantas vuelan 0,45 m sobre el bajo, con bandas de ladrillo en cada forjado.
- Bajo, todo de paneles blancos:
  - «farmacia» en letras grises en las dos calles. El cartel real lleva el nombre del farmacéutico y el año: no los pongo.
  - Escaparates con carteles dibujados por mí (sin marcas) y puerta de cristal en el Teniente Infante.
  - Una cruz verde en su brazo sobre cada calle: encendida en horario, apagada fuera. Cruz lima pegada en la avenida junto a la esquina, caja de contadores y un aparato de aire.
  - Al oeste del Teniente Infante, el portal de los pisos: puerta de madera de dos hojas con montante, marco de mármol rosa.
- Plantas del Teniente Infante: dos miradores marrones con dos ventanas y persianas blancas, y entre ellos un balcón metido (pared gris azulada, barandilla blanca, techo de madera). En la última planta los miradores son acristalados con carpintería blanca y la barandilla es negra.
- Plantas de la avenida: balcón largo metido en cada planta (barandillas blancas, techo de madera con vigas, macetas, aparatos de aire), un mirador marrón cerca de la esquina y ladrillo liso en la esquina.
- Alero de ladrillo con techo de madera, a inglete en la esquina; azotea plana.
- Horario (mío): L–V 9:30–14 y 17–20:30, S 10–14. Fuera de él bajan persianas grises y se apagan las cruces; en Modo Golismeo siempre abierta.
- Medidas sacadas de los ángulos de Street View (2024–2025) desde cuatro sitios; los huecos son aproximados.
- La acera del mapa es estrecha (0,46 m al bordillo en lo más justo): el vuelo de las plantas llega al bordillo a 3,16 m de altura y la punta de las cruces vuela 7 cm sobre la calzada a 2,5 m.
- `casas_calles.gd`: "castilla_b007": ["obra"]. La línea vieja está en las notas compartidas (`castilla_b007_antes_de_pretil.md`). Caché y aceras-suelos OK (Sistemas, 5/12).
- Prueba `tinffarmacia` OK (pasada por Sistemas) y zfight exacto 0 (11.236 triángulos). Fotos: `guion/fotos/teniente_infante/farmacia_mano.jpg`. Sin interior. APROBADA (Luis, 5/12: «Visto bueno. Sin azafrán. Así está bien. Siguiente»): sin azafrán y el ladrillo como está.

## 11. El muro del mural de la esquina (Teniente Infante con la Av. de Castilla-La Mancha): `tinf_mural.gd`, sin casa del mapa

- Luis, 5/12: «Falta el muro con mural de la esquina»; «En la esquina tiene normalmente dos carteles, podríamos hacer una versión vertical del cartel que estamos colgando para tener uno a pie de calle (ahora mismo "jornadas del azafrán")»; «Copia las escenas pero hazlas a nuestro estilo, con personajes tipo NPC».
- El solar entre `tinf_c18` y `castilla_b038`, cerrado por un muro bajo (2,2 m) que sigue la línea de las dos fachadas y corta la esquina en chaflán (2,8 m).
- Teniente Infante: tira de película con cinco escenas de cine hechas con vecinos del juego posando: cuatro por un camino amarillo (niña con cesta, espantapájaros, hombre de hojalata, león), pareja con sombrero en blanco y negro, bailarín bajo la lluvia colgado de una farola, mono con el hueso, vaquero y astronauta de juguete volando. Al principio, gris con una flecha blanca.
- Avenida: tramo negro con estrellas, una chica de espaldas ante una gran bestia blanca peluda tumbada en la roca y «NUNCA DEJES QUE NADIE ROBE TUS SUEÑOS»; luego el portalón verde de chapa ondulada con marco oxidado (y una pintada de peña) y el revoque crema agrietado.
- Chaflán: panel azul «Foro de cine» con MADRIDEJOS en neón y dos marcos de aluminio sobre «PRÓXIMAS PROYECCIONES»: el cartel vertical de las Jornadas (su tela, sus palabras y sus colores son los de las pancartas: `data/pancarta.json`, cambian con `Pancarta.cambiar()`) y un cartel viejo arrancado.
- Poste de hormigón de celosía con la señal de prohibido aparcar en el extremo del chaflán de la avenida.
- Dentro: suelo de musgo, matojos, tres árboles; la pared de `castilla_b038` que ve el patio de revoque crema con zócalo de ladrillo; un muro de ladrillo al fondo donde no hay casa.
- Los dibujos: `tools/tinf_mural/mural.py` → `godot/assets/tinf_mural/`. Las figuras salen del juego con `run_tests.py mural-figuras` (selftest `--mural-figuras`) y se guardan en `tools/tinf_mural/figuras/`. Las películas reales no se copian tal cual: los juguetes y la bestia son diseños nuestros.
- En el mapa no había acera por el lado del Teniente Infante (el asfalto llegaba al muro y a la fachada de tinf_c18). Luis, 5/12: «Mejor poner acera, pero que no prohíba el tráfico». Ahora hay una franja de baldosas de las casas de 1 m con bordillo, desde la esquina noreste de tinf_c18, a lo largo del muro y por el chaflán hasta la acera de la avenida. Está 5 cm sobre el asfalto y no es sólida; la gente anda por encima de la losa (13 decks en `MapData.decks`, aviso de Sistemas, 5/12). Donde pisa la acera de la avenida, `sunk()` da 0 porque hay deck (`MapData.on_deck`, Sistemas). El Teniente Infante es de sentido único hacia el oeste y los coches van por el lado norte: su carril queda a 1,90 m del bordillo nuevo.
- Luis, 5/12: «Ya que tenemos una portada en el muro podríamos dejarla entre abierta y que dentro en el solar esté el azafrán». La hoja sur del portalón queda abierta hacia dentro (unos 86°, para que quepa uno andando: la prueba pasa por el hueco la cápsula de 0,76 m del jugador). El azafrán está escondido al pie del árbol del fondo (id "mural"); la pintada de La Croquetilla pasa a la hoja cerrada.
- Prueba `tinfmural` 13/13, zfight exacto 0. Fotos: `mural_mano.jpg`, `mural_dibujos.jpg`, `mural_noche.jpg`, `mural_acera.jpg`, `mural_portalon.jpg`. APROBADO (Luis, 5/12: «Por lo demás está de 10»). La acera, el portalón abierto y el sitio del azafrán están hechos como pidió y enseñados en fotos; falta que los vea.

## 12. tinf_c18, la casa 18 junto al solar del mural (`tinf_c18.gd`)

- Luis, 5/12: «A mano». Línea `"tinf_c18": ["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tinf_c18_antes_de_pretil.md`; Texturas avisado). Gancho en world.gd (`_build_tinfc18`, después del mural).
- Fuentes: Street View de noviembre de 2024 («18 C. Cervantes», desde el coche delante de la casa) y una foto esférica de enero de 2020 desde la esquina de la avenida, con toda la fachada. Medidas por proporciones: el sitio de las cámaras no era bastante bueno para medir por ángulos.
- Abajo:
  - la puerta tras una cortina de rayas (granate, blanco y gris), con el buzón al lado;
  - el escaparate ancho de lo que fue una tienda: aluminio en tres paños, una tira de montantes encima y las cortinas gris verdosas echadas detrás;
  - zócalo de plaqueta marrón y alféizar de baldosa marrón;
  - pilastra de revoque gris en la esquina oeste, que dobla hacia el solar.
- Arriba: un balcón con losa gris gastada y barandilla de forja con rizos arriba; su puerta tras una persiana de lamas bajada, en un recerco liso.
- El cable negro por la fachada, las cajas de la luz junto a la esquina y la farola LED de brazo junto al alero: de noche solo brilla su panel, sin luz propia.
- Tejado de teja hacia la calle, con la fila de bocas de teja en el alero, a cuatro aguas en las dos puntas. Es la norma: sin piñones inclinados si Luis no los pide. La casa de verdad enseña al solar un piñón de ladrillo visto inclinado.
- El lado al solar: la pilastra gris y luego ladrillo visto, recto hasta el alero. Los lados del ala de atrás que ve el solar, de revoque gris. La parte de atrás, plana.
- Sin número ni placas. La puerta está cerrada a los que andan; el umbral queda sobre la losa de la acera nueva del mural.
- Pruebas: `tinfc18` 10/10 (umbral a 0,005 m de donde se pisa; el lado del solar para a 0,03 m de su línea; la farola de noche); zfight exacto 0 en `tinf_c18.gd` y en `tinf_mural.gd`. Fotos: `c18_mano.jpg`.
- Sistemas (5/12): caché OK (4766 casas, md5 iguales); `aceras-suelos` reescrito 8/8 y comprobado 12/12.
- APROBADA el 5/12 («Visto bueno y siguiente. Sin azafrán»): se queda a cuatro aguas, sin azafrán.

## 13. tinf_c20, la casa 20 larga del portón negro (`tinf_c20.gd`)

- Luis, 5/12: «A mano». Línea `"tinf_c20": ["obra"]` en casas_calles.gd (la vieja en las notas compartidas, `tinf_c20_antes_de_pretil.md`; Texturas avisado con «voy» y «hecho»). Gancho en world.gd (`_build_tinfc20`, después de la casa 18).
- Fuentes: Street View de noviembre de 2024 («20 C. Cervantes», cinco sitios a lo largo de la calle) para cómo está hoy, y la foto vieja del Catastro (4390003VJ5649S) para las bandas, las líneas y el orden de los huecos. Los sitios salen de las proporciones de las fotos, cerrados en las esquinas del anillo (la franja del portón 0–4,32 m y la medianera con la 18 a 27,40 m): valen a unos 30 cm. Todos están en la tabla de constantes de arriba del script, una línea cada uno, para corregirlos.
- El ala de una planta al este, junto a la 22, de 0 a 8,05 m:
  - el portón negro de dos hojas claveteadas bajo un dintel de madera oscura;
  - un ventanuco bajo el alero y una ventana con reja;
  - alero de teja a 4,5 m, faldón hacia la calle.
  - Detrás de su fachada, entre la franja del portón y el escalón, no se ve nada: lo he hecho de una planta con azotea, estimado.
- La casa de dos plantas, de 8,05 a 27,40 m:
  - una pilastra plana en cada punta, una línea gris verdosa a 2,15 m, la imposta a 3,3 m con el cable negro, y líneas bajo los alféizares de arriba y sobre sus cargaderos;
  - cada hueco con su recerco en relieve, rodeado por una línea gris verdosa.
  - Abajo:
    - ventana con reja sobre un respiradero;
    - puerta con cortina gris parda;
    - la puerta alta entre dos pilastras gris verdosas;
    - la puerta acristalada de dos hojas, con visillos blancos y reja de rizos en la mitad baja;
    - la ventana ancha con reja sobre respiradero, en la punta oeste.
  - Arriba:
    - reja;
    - ventana con barandilla baja de rizos;
    - el balcón de losa gris sobre la puerta alta;
    - ventana ancha con barandilla baja;
    - reja;
    - persianas bajadas en todas.
- Tejado de teja hacia la calle con bocas de teja, a cuatro aguas en las dos puntas (la norma) y plano detrás.
- Junto al portón, un poste con:
  - la señal de prohibido aparcar;
  - la flecha azul de sentido obligatorio, que apunta al oeste como el `ow` del mapa;
  - el espejo redondo arriba.
  - Es fijo (sólido), no un mueble que se tira: no hay mueble con flecha.
- La farola LED de brazo junto al alero; de noche solo brilla su panel.
- Sin número ni placas. Las puertas y el portón están cerrados a los que andan.
- Colores: crema cálido como en Street View 2024; la foto del Catastro, más vieja, la tiene verdosa.
- Pruebas: `tinfc20` 11/11. Los umbrales quedan a 0,005 m de donde se pisa. Las alturas del ala y de la casa salen 5,25 y 6,30. El poste queda a 0,25 m del asfalto. La farola se enciende de noche.
- zfight exacto 0 en `tinf_c20.gd`. Fotos: `guion/fotos/teniente_infante/c20_mano.jpg`; la comparación con Street View está solo en el scratchpad de Pretil.
- Sistemas (5/12): caché OK (4774 casas, md5 iguales); `aceras-suelos` escribe 8/8 y comprobado 12/12.
- APROBADA el 5/12 («Visto bueno»). Azafrán: propuse el respiradero bajo la ventana ancha del oeste; Luis no lo ha pedido, así que no lleva.

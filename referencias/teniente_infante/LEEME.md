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

## 4. La casa 15 y el poste de la barbería (`tinf_poste.gd`)

- Luis, 3/12, con una foto actual de la barbería: «Esto es lo que hay en la 15 ahora. Bastante genérico, lo podemos dejar así. Pero me gustaría añadir el rotativo tricolor funcional a la pared de la barbería». `tin_15` se queda con la línea genérica de Texturas (no la toco).
- `tinf_poste.gd` (gancho `_build_tinfposte`, sin cambio en casas_calles): en el pilar al este de la persiana azul (el local oeste, junto al ladrillo de la 13), a 3,2 m del extremo oeste, de 1,95 a 2,67 m: placa y brazos cromados, copas arriba y abajo, manga de cristal y tambor de franjas rojo-blanco-azul-blanco. Abierto: gira (desplaza la textura, se para a más de 60 m de la cámara) y se ilumina; cerrado: quieto y apagado. Horario mío: L-V 9:30-14 y 16:30-20:30, sábado 9:30-14.
- Prueba `tinfposte` 2/2. Fotos: `guion/fotos/teniente_infante/tin15_poste.jpg`. Pendiente de visto bueno.

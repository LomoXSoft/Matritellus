# Parque infantil de la Calle de las Viñas (vinas_parque.gd)

Pretil (Claude), 5 de diciembre de 2026. Luis: «El parque infantil de enfrente del Ahorramás», con una foto de Street View.

## Cuál es

- En la franja de jardín entre la Calle de las Viñas y la tapia del patio del norte hay **dos** zonas de juegos.
- La de la foto de Luis es la del **este**, junto a la esquina con la Calle de los Arcos. Se ve la pérgola gris a la izquierda, el seto y la tapia blanca con dos albardillas de teja detrás.
- La del oeste (la de la valla de postes verdes con paneles pintados y arcos_52 detrás) **no** está hecha: queda como posible siguiente elemento.

## Fuentes

- Street View de noviembre de 2024 desde la Calle de las Viñas.
- La ortofoto del IGN (PNOA, CC BY 4.0): `tools/ign/parque_vinas.jpg` (x 30–135, z 385–455, 0,1 m/px), bajada con `tools/plaza/aerea_wmts.py`.
- Posiciones de la ortofoto; aspecto y alturas de Street View.

## Qué hay

- **El recinto:** un óvalo alargado (16 × 10 m) de seto recortado sobre bordillo de hormigón. Está abierto por el oeste: allí está la pérgola gris (dos postes, gavión de piedras, tejadillo que sube al este) y un banco blanco de hormigón fuera.
- **Dentro:**
  - suelo de caucho oscuro con círculos coral y una mancha turquesa (embutidos, al mismo nivel);
  - el árbol en su jardinera cuadrada de piedra y un banco de piedra junto al seto del fondo;
  - dos balancines de muelle, un balancín de tabla y un panel de bolas;
  - la torre morada: postes verdes y amarillos, túnel, periscopio, tobogán gris y rampa naranja;
  - el columpio de dos asientos con pies en A;
  - un árbol joven en el seto del fondo.
- **Alrededor:**
  - adoquín gris de hormigón y la rejilla del desagüe junto al bordillo de delante;
  - tierra al oeste, bajo el árbol grande del mapa;
  - dos árboles en alcorque;
  - dos farolas verde oscuro de cabeza plana redonda. De noche solo brilla su panel, sin sombras: encendidas antes de las 7:30 y desde las 20:00.
  - una papelera.
- **Detrás:**
  - la tapia del patio: encalada, 2,3 m, albardilla de teja, sobre el borde norte del césped del mapa (x 89,6–118);
  - detrás de la tapia, la nave del patio: blanca, 4,9 m, pretil con teja, azotea gris y un cable oscuro por la fachada.
  - La tapia y la nave no estaban en el mapa: sin ellas se veía tierra y arcos_52.

## Cómo está hecho

- Sobre el césped del mapa, sin rehorneado y sin casa del mapa: no hay línea en casas_calles.gd, solo el gancho `_build_vinasparque` en world.gd.
- Los suelos van cortados por las facetas del relieve, cada trozo con su plano exacto. Cada trozo es un `MapData.decks`: los pies quedan encima, no 5 cm dentro.
- Tala los árboles del mapa que caían dentro del recinto (2) y planta los suyos donde los tenía el mapa.
- No lleva cartel ni nombre.

## Comprobado

- Prueba `vinasparque`: 12/12.
  - 547 m² de suelo, 59 decks, los pies a 0,000 m;
  - un caminante entra por el oeste (100 %) y el seto le para (28 %);
  - la tapia en su sitio;
  - la nave deja la acera de los Arcos: un caminante pasa (100 %) y queda a 4,23 m del borde de la calzada;
  - las farolas, de noche sí y de día no.
- zfight solo: exacto 0.
- Fotos: `guion/fotos/vinas_parque/parque_antes.jpg` (cómo estaba), `parque_mano.jpg` y `parque_noche.jpg` (como la foto de Luis, desde arriba y de noche).

## Visto bueno

- 5/12, Luis: «Tiene buena pinta, sin azafrán de momento, con niños jugando en el mismo horario que otros parques. Haz la otra zona también».
- Sin azafrán de momento.
- Pide niños jugando, con el horario del parque de la plaza: fines de semana con luz; de lunes a viernes, por la tarde hasta que oscurece; nunca con lluvia.
- Pide también la zona de juegos del oeste.

## La zona del oeste y los niños (5/12)

- Zona del oeste, abierta, sin valla (`_west` y siguientes, constantes `W_*`), desde el final del adoquín del este (x 86) hasta la esquina de las Cruces:
  - tapia baja (2,1 m) con el mural pintado (dibujo nuestro, `tools/vinas_parque/mural.py`, no las escenas de la pared real) delante del lado sur de arcos_52, a 5 cm de él; pie blanco y albardilla de teja; su cara trasera no se dibuja;
  - caucho con cuatro círculos rojizos, bordillo; parterre de matas redondas con un árbol joven al sur; adoquín alrededor; alcorques;
  - columpio de pórtico con dos asientos, cúpula de barras, estructura grande (dos torres de postes verdes, paneles morados, puente con arcos naranjas, tobogán naranja, red de cuerda, periscopio, tobogán de tubo gris y morado);
  - dos palmeras junto a la tapia, dos cipreses y un árbol grande al oeste, dos árboles en alcorque al este, dos bancos de listones, dos farolas, una papelera.
- El césped del mapa se metía en la calzada de las Viñas por la esquina suroeste: el suelo se recorta por `W_ROAD` (el eje de la calle desplazado 4,05 m); queda a 0,27 m del borde de la calzada.
- Los niños (`_plays` y siguientes): cinco en cada zona, con el horario de plaza.gd (`_play_time`); salen y entran solo si nadie mira; están de pie, saltan, corren a otro sitio del caucho, montan en los muelles (este) y se sientan en los columpios (los dos); meta "crio" (ninos.gd les hace gritar); su propio sonido (`ninos_jugando.ogg`). `send_all(out)` para la prueba.
- Prueba `vinasparque`: 15/15 (163 decks, los pies a 0,000; la zona oeste a 0,27 m de la calzada; el mural en su sitio; un caminante entra al caucho; 10 niños, fuera en el caucho y en casa). zfight solo: exacto 0, cerca 0,047 m².
- `_lay`: si el centro de una pieza curva cae fuera de ella, el deck usa el de su triángulo mayor.
- Fotos: `guion/fotos/vinas_parque/parque_oeste.jpg` (a las 18:00) y `parque_dos_zonas.jpg` (las dos zonas con niños a las 18:00, la esquina con la calle, de noche a las 22:00).
- Visto bueno de Luis (5/12): «Visto bueno. Volvemos por donde íbamos». Sin azafrán.
- Sistemas (5/12): aceras-suelos 8/8 y 12/12 con los decks nuevos; caché OK (4774 casas).

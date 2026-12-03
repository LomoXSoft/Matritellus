# Calle Real peatonal, de Teniente Infante a Colón

Encargo de Luis (29/11/2026): «Vamos a ponernos con el tramo peatonal de la calle real, desde el cruce con Teniente
Infante (foto) hasta el cruce con Colón. Iremos elemento por elemento, uno a uno, y con atención al detalle».
Se hace **un elemento cada vez**: se enseña, Luis da el visto bueno y se pasa al siguiente.

## Elemento 1: la esquina del banco con el quiosco (`godot/scripts/real_banco.gd`)

Luis: «1. Esquina de banco con quisco. 2. Ahorros rurales para Unicaja y el kiosko será de la DOCE en vez de la
ONCE. 3. Pasale a sistemas que cree a Rufiano El Cupones. Señor de 50 años, pelo negro, cara cansada, y vendedor de
cupones. Te habla con desgana de la vida y del trabajo».

**Estado**: **APROBADO** por Luis el 29/11 («1. Visto bueno. 2. Si», lo segundo al azafrán). Sin commit (lo hace
Sistemas).

- Casa del mapa `tinf_b012` (Catastro 4191012VJ5649S, 4 plantas), pasada a `["obra"]` en `casas_calles.gd`. La línea
  antigua de Texturas está en `tinf_b012_antes_de_pretil.md`. Sin bake.
- `world.real_banco`. Marco: origen en el extremo oeste del frente de Teniente Infante, +x a lo largo hacia el este,
  +z hacia la calle; y = 0 el suelo del banco (lo más alto de la acera en los tres frentes más 2 cm).
- Tres frentes: Teniente Infante (11,3 m), chaflán (9,2 m) y Calle Real (6,1 m). Los otros lados del contorno son
  medianeras y el patio: lisos hasta el alero.
- Arriba, tres plantas de ladrillo rojo prensado (el `brick_red` de `casas.gd`), cada columna de ventanas con su
  franja de china gris de forjado a forjado, ventanas blancas con persiana (21), banda fina en cada forjado, aires
  acondicionados y una parabólica. Tejado de teja a varias aguas, bajo (ortofoto del PNOA).
- Abajo, por Teniente Infante desde el oeste: el portal de los pisos en granito oscuro pulido, con puerta de hierro
  y cristal; el banco en piedra blanca (`stone_tile_wall`) bajo su banda verde, con la entrada retranqueada, la
  puerta de cristal y el cajero al lado. En el chaflán, dos escaparates con carteles. En la Calle Real, otro
  escaparate y, pasado el banco, el tramo de piedra gris con el hueco de la verja (elemento 4, más abajo; hasta el
  30/11 era un local con el cierre echado).
- **El banco es Ahorros Rurales**, el del juego (`brand.gd`: la hucha con la espiga y el nombre). Banda verde
  `1f6a4a`, como en su otra oficina (`tin_x11`, 55 m al este por la misma calle: ahora hay dos). Carteles propios,
  sin personas: la hucha y una palabra (HIPOTECAS, PENSIONES, SEGUROS, AHORRO). Cartel cuadrado en la esquina.
- **El quiosco es de «la DOCE»**: cabina cuadrada de 1,8 m sobre zócalo oscuro, azul, paneles amarillos abajo,
  cristal arriba, banda con «DOCE» en las cuatro caras y tejadillo a cuatro aguas. Textos propios («CUPÓN DIARIO»,
  «HOY TOCA», «SORTEO DE HOY», «TODOS LOS DÍAS»). Delante del chaflán, a 5,3 m del extremo de Teniente Infante y
  1,95 m de la pared (`K_ALONG`, `K_OUT`). Es un sólido cerrado.
- **El vendedor es de Sistemas** (Rufiano El Cupones): `seller_spot` (dentro), `seller_face` (rumbo hacia el
  mostrador) y `buyer_spot` (fuera, delante). Yo no pongo ninguna figura.
- **Cajero**: `cajero_spot`, `cajero_face`, `cajero_at`, como en `bancosancho.gd`. `fondo_casa.gd` `_atms()` solo
  mira `bancosancho`: lo tiene que añadir Sistemas si quiere que funcione.
- La jardinera: cuenco oscuro ancho sobre su pie, con un arbusto redondo; a la derecha del quiosco (`POT_ALONG`,
  `POT_OUT`). Sólido.
- Solo fachada, sin interior. **Horario de la oficina** (30/11, tabla común aprobada por Luis según Sistemas): lunes a
  viernes 8:30–14:30; fuera de horas, la persiana echada ante la puerta de cristal (`_shut`). El cajero y la luz del
  portal siguen las 24 h. `open_at`, `set_open`, `is_open`; una comprobación más en `realbanco` (7/7).
- **Azafrán escondido** (Luis, 29/11: «Si»): detrás del quiosco, entre su espalda y la pared del chaflán, a 45 cm
  de la pared, con una mata seca al lado. `saffron_spot`; en `game.flowers` con `"id": "real_banco"` y
  `"hidden": true`. Se llega andando (probado).
- El suelo de dentro del quiosco está 16 cm sobre la acera (`seller_up`).
- La ventanilla del mostrador va de 1,02 a 1,94 m sobre la acera, para que no tape la cara del vendedor (lo pidió
  Sistemas: se habla con él a 1,3–1,5 m del suelo). Sistemas confirma: su figura puede ir dentro de un sólido, pies
  en `MapData.foot` más `seller_up`; el cajero lo da de alta él en `fondo_casa._atms`.

### Lo que cerró Sistemas (29/11, según su aviso; no lo he vuelto a pasar yo)

- Rufiano El Cupones está en el quiosco (`rufiano.gd`, modo `rufiano` 4/4): usa `seller_spot`, `seller_face` y
  `seller_up`, y se le habla desde `buyer_spot`. Horario suyo: de lunes a sábado de 9:30 a 14:00 y de 17:30 a
  21:00; fuera de horas el quiosco queda vacío (en Golismeo está siempre). No hizo falta abrir hueco en el sólido.
- El cajero funciona: `real_banco` añadido a `fondo_casa._atms()`.
- `aceras-suelos` rehecho con `--escribe`: 12/12. `cache_casas_check.py` bien con `tinf_b012` como obra.
- Tras subir la ventanilla y poner el azafrán, Sistemas lo rehízo otra vez (salían 3 «missing» y 4 sitios con los
  pies bajo un suelo): 12/12. **Si se vuelven a tocar suelos o escalones de `real_banco.gd`, avisar a Sistemas para
  que pase `--escribe`.**
- La completa sigue sin pasarse.

### De dónde sale cada cosa

- **Street View de noviembre de 2024** (desde el cruce y desde Teniente Infante): el chaflán, el frente de Teniente
  Infante (portal, entrada, cajero), el quiosco, la jardinera, las plantas altas del chaflán.
- **Street View de marzo de 2013** (dentro de la calle no hay nada más nuevo): el bajo del lado de la Calle Real. El
  local de piedra gris con el cierre echado es de esa fecha; el banco de entonces era otro.
- **Supuesto**: el número de columnas de ventanas en Teniente Infante (3) y en la Calle Real (2), que solo se ven de
  refilón; el vuelo de las plantas altas (lo he dejado a plomo); el sitio exacto del quiosco (las panorámicas
  bailan unos metros).

### Pruebas

- `python tools/run_tests.py realbanco`: 5/5 (650 piezas; el azafrán está y se llega a él; el quiosco te para; se llega al mostrador y al cajero; ni
  el quiosco ni la jardinera están donde pasan coches, el más cercano a 1,10 m).
- `zfight solo=real_banco.gd`: exacta 0,00, cercana 0,00.
- `aceras-suelos` sin escribir (antes del `--escribe` de Sistemas, que lo dejó en 12/12): 11 bien y **1 mal** («1 missing» en los suelos donde se pone de pie la gente). Lo más
  probable es que sea el escalón de la entrada del banco. Lo regenera Sistemas con `--escribe`.
- La completa no la he pasado.

### Archivos

- `godot/scripts/real_banco.gd`; líneas en `world.gd` (`RealBancoS`, `real_banco`, `_build_real_banco`) y en
  `selftest.gd` (`_real_banco_checks`, modo `--realbanco`); `casas_calles.gd` (`tinf_b012`).
- `tools/ign/calle_real.jpg` y `.json` (PNOA).
- `guion/fotos/calle_real/tramo_00_antes.jpg`, `esquina_banco_01_dia.jpg`, `esquina_banco_02_noche.jpg`,
  `esquina_banco_03_quiosco_azafran.jpg` (capturas del juego; en la tercera ya sale el Rufiano de Sistemas).

## Elemento 2: la entrada de la calle por Teniente Infante (`godot/scripts/real_entrada.gd`)

Luis (29/11): «1. La Antigua Joya en vez de La Antigua Perla. 2. Si, haz la entrada».

**Estado**: **APROBADA** por Luis el 30/11 («Visto bueno. Vamos con La Antigua Joya»). Sin azafrán. Sin commit (lo
hace Sistemas).

- `world.real_entrada`. Script nuevo, sin tocar `real_banco.gd`. Marco: sin giro, origen en `MID` (-87,4, 100,0);
  todo se escribe en coordenadas del mapa y se tiende sobre el relieve (`_put`, `_face`: cortado por las facetas
  del relieve, como en `toledano.gd`).
- **Nada es sólido.** Es suelo y un bordillo que se pisa. Sin luces, sin horario, sin figuras.
- **Suelo**: el ladrillo y el adoquín de la propia calle (los mismos `ladrillo.png` y `adoquin.png` de
  `empedrado.gd`, con el mismo mapeado por metros del mapa: siguen sin costura) salen hasta el bordillo. El adoquín
  se abre en trompeta entre dos hileras curvas de adoquín claro; a los lados, ladrillo: alrededor del quiosco y en
  la esquina de la cervecería.
- **Acera de damero** (baldosa de 30 cm blanca y marrón rojizo, textura hecha en el código, con sus UV a lo largo
  del bordillo) delante de la cervecería por Teniente Infante: de 1,2 m de la esquina hasta el final de su fachada
  (`tinf_11`), **1,7 m de ancho**. La real tiene unos 2,5 m: en el juego el asfalto va de pared a pared y los
  coches van 1,25 m a la derecha del eje (norte, `traffic.gd`), así que no cabe más. Acaba en la linde de la casa,
  con el bordillo vuelto hacia la pared; en la realidad sigue calle adelante.
- **Bordillo amarillo** de una pieza (`kerb`): nace en la esquina del banco (`PB`), rodea el quiosco, cruza la boca
  y sigue por la acera de damero. Al oeste del quiosco muere contra el banco: ahí el asfalto del juego (4,4 m de
  ancho) pasa pegado a la fachada y no hay sitio para acera.
- Alturas sobre el suelo: ladrillo 4,5 cm; adoquín y damero 5,8; hileras claras, rejilla y tapas 7,1; bordillo 8,4
  (cara de fuera hasta 6 cm bajo el suelo). En los primeros 90 cm de la boca (desde z = 97,4) el suelo sube de 0
  a 4,5 cm para empalmar con el de la calle: queda un labio de menos de 2 cm, que la tinta de pantalla no dibuja
  (con 3 cm sí salía una raya). Cada capa, 13 mm sobre la de debajo. El suelo no arroja
  sombra, como las láminas de las calles.
- Detalles: rejilla de sumidero atravesada en el adoquín, dos tapas redondas, una tapa cuadrada en el ladrillo de
  la esquina de la cervecería, un pozo de registro en el asfalto junto al bordillo, y el guardacantón de piedra al
  pie de la esquina de la cervecería.
- **Mobiliario del pueblo** (`world.extra_props`, lo hace `props.gd`; un coche lo tumba): 9 bolardos de hierro
  («bollard» variante 1: 7 en la acera de damero, a 30 cm del bordillo, dejando libre el paso de cebra, y 2 junto
  al quiosco), la señal redonda de circulación prohibida («sign» variante 1) en la esquina de la cervecería,
  mirando al cruce, y una papelera. Los bolardos del juego llevan una banda roja que los de verdad no tienen.
- `W.sin_muebles`: bandas sobre todo lo pavimentado y, además, la acera de damero metro a metro (va en diagonal
  y las bandas la cogían mal), para que no caiga mobiliario al azar ni aparquen coches. La prueba pregunta 91 sitios.
- **Azafrán**: no propongo ninguno aquí (hay uno escondido a 6 m, detrás del quiosco).
- Las rayas oscuras que cruzan el adoquín cada 2 m (z = 96, 98, 100) son de la textura de la calle
  (`adoquin.png`, de `empedrado.gd`), no de la entrada: están en toda la Calle Real.

### De dónde sale cada cosa

- **Street View de noviembre de 2024**, desde el cruce (39.4680757, -3.5345162), ocho vistas: el bordillo amarillo
  y su recorrido, la trompeta de adoquín con sus hileras claras, el damero y su color, los bolardos, la señal, el
  guardacantón, la rejilla y las tapas.
- **Decisión mía por cómo es el juego**: el ancho de la acera (1,7 m), que el bordillo muera en la esquina del
  banco, que la acera acabe en la linde de la cervecería, y la altura del bordillo en la boca (en la realidad está
  casi enrasado; aquí es igual en todo el recorrido).
- **No hecho**: la plaza azul de minusválidos pintada en la calzada junto a la acera, la acera de damero de
  enfrente (lado sur) y la del banco hacia el oeste, el toldo y la terraza de la cervecería (van con ella).

### Pruebas

- `python tools/run_tests.py realentrada`: 5/5 (23 piezas, 61 m2; el bordillo queda a 0,33 m del costado de un
  coche en su carril y el bolardo más cercano a 0,73 m; 9 bolardos dentro del bordillo, la señal en su sitio y sin
  mobiliario al azar; quien compra en el quiosco pisa ladrillo; se entra andando por encima del bordillo y se sube
  a la acera).
- `zfight solo=real_entrada.gd`: exacta 0,00, cercana 0,00 (solo compara el script consigo mismo: contra el paso de
  cebra, +2 cm, y el suelo de la calle está mirado por alturas y en las capturas).
- `realbanco` vuelto a pasar con la entrada puesta: 5/5.
- **Pendiente de Sistemas**: `aceras-suelos --escribe` (suelos nuevos de 0 a 8,4 cm). Hasta entonces los pies se
  hunden de 4,5 a 6 cm en el ladrillo y el damero nuevos (también en `buyer_spot`, ante el quiosco). La completa no
  la he pasado.
- La prueba de márgenes mide carriles rectos: en el cambio de carril al oeste del cruce (de 1,25 a 0,66 m) el
  costado de un coche puede pasar a unos 0,4 m del bolardo de (-92,5, 100,98). Es mobiliario que se tumba.

### Archivos

- `godot/scripts/real_entrada.gd`; líneas en `world.gd` (`RealEntradaS`, `real_entrada`, `_build_real_entrada` y su
  entrada en la lista, detrás de la del banco) y en `selftest.gd` (`_real_entrada_checks`, modo `--realentrada`).
- `guion/fotos/calle_real/entrada_01_dia.jpg`, `entrada_02_detalle.jpg`, `entrada_03_noche.jpg` (capturas del
  juego).

## Elemento 3: la cervecería «La Antigua Joya» (`godot/scripts/real_joya.gd`)

Encargo de Luis: «La Antigua Joya en vez de La Antigua Perla» (29/11) y «Visto bueno. Vamos con La Antigua Joya»
(30/11). Es la casa `tinf_11` del mapa (Catastro 4291714VJ5649S), que era de Texturas y pasa a `["obra"]`; su línea
de antes está en `tinf_11_antes_de_pretil.md`.

**Estado**: **APROBADA** por Luis el 30/11 («1 visto bueno. 2. Sin azafrán»). Sin azafrán. Sin commit (lo hace
Sistemas).

### Qué es

- Tres plantas de enfoscado melocotón sobre zócalo de granito gris, cornisa de ladrillo, tejado bajo de teja a
  cuatro aguas desde un punto sobre el centro (cada tramo del contorno tiene su paño, así que el patio del fondo
  queda abierto).
- **Teniente Infante**, desde la esquina: ventanal de cristal ahumado, encima el nombre «LA ANTIGUA JOYA» en letras
  oscuras bajo tres focos de latón; placa cuadrada azul grisácea con la marca de la casa (una gema tallada, nuestra;
  la real lleva otra cosa) y «CERVECERÍA»; segundo ventanal; ventanuco con reja; al fondo el portal de los pisos
  con su cortina. Arriba cuatro balcones de hierro y cinco ventanas, un aire acondicionado.
- **Calle Real**: ventanal, la puerta de madera oscura entre dos tablas negras con el nombre en vertical en dorado
  («ANTIGUA» / «JOYA») y una tabla negra con el nombre encima, otro ventanal. Arriba tres balcones, tres ventanas,
  aire acondicionado con su caja y dos faroles de hierro.
- **Toldo**: gris oscuro, en dos tramos (de 2,2 a 12 m desde la esquina), 2 m de vuelo, con el nombre en el faldón.
  La lona es una caja fina: se ve también desde debajo.
- **Terraza**: cuatro mesas en fila pegadas a la pared, a 0,8 m, con una silla a cada extremo mirando a su mesa;
  la puerta queda libre. Son las mesas y sillas del pueblo (`props.gd` por `W.extra_terrazas`, se rompen) y los
  clientes son vecinos de Sistemas en dos sitios (`gente`). Sin suelo nuevo: van sobre el ladrillo de la calle.
- Sin interior. Sin luces reales (bombillas y faroles con brillo propio).
- **Horario** (30/11, tabla común aprobada por Luis según Sistemas): todos los días 12:00–16:00 y 19:00–1:00. Abierta:
  el toldo fuera y los focos del nombre encendidos. Cerrada: la lona recogida en su cajón (el nodo `_out` oculto) y
  los focos apagados; los faroles siguen. **Las mesas y sillas se quedan fuera** (son objetos de `props.gd`, de
  Sistemas, y sus vecinos se siguen sentando). `open_at`, `set_open`, `is_open`; `realjoya` 6/6. Luis aprobó la
  cervecería antes de que tuviera horario: el toldo recogido no lo ha visto aprobado.

### El desnivel

El suelo de la casa (y = 0) es el de la Calle Real en la puerta. Desde ahí la calle baja unos 0,24 m hasta la
esquina y otros 0,35 m a lo largo de Teniente Infante, y sube unos 0,2 m hacia el norte. Por eso el zócalo va a
nivel (0,75 m) en la Calle Real y baja con la acera en Teniente Infante (0,97 m sobre ella), y el portal de los
pisos arranca de su propio suelo. Una piedra en la esquina cierra el encuentro de los dos zócalos.

### De dónde sale cada cosa

- **Street View nov. 2024** (desde el cruce y desde Teniente Infante): color, zócalo, la fachada entera de Teniente
  Infante (ventanales, placa, letras y focos, reja, portal con cortina), los balcones, el toldo gris y las mesas
  blancas.
- **Street View mar. 2013** (dentro de la Calle Real no hay nada más nuevo): la puerta con sus dos tablas
  verticales y la tabla de encima, los ventanales del lado, los faroles. En 2013 el toldo era rojo con letras.
- **Estimado**: cuántos huecos hay arriba y dónde (4 balcones y 5 ventanas a Teniente Infante, 3 y 3 a la Calle
  Real), el tercio este de la planta baja de Teniente Infante, las alturas.
- **Catastro**: el contorno. La pieza de cuatro plantas del fondo (parte 3) **no está hecha**: no se ve desde la
  calle.
- **Distinto del real a propósito**: el nombre (de Luis); la marca (gema en vez de la real); «CERVECERÍA» donde el
  real pone otra cosa; el toldo vuela 2 m y no unos 3, y hay una fila de mesas y no dos, porque la calle del juego
  mide 5,8 m entre fachadas; el nombre en el faldón del toldo es mío; sin placa de calle ni número.

### Pruebas

- `python tools/run_tests.py realjoya` → `REALJOYA OK`, 5/5 (30/11): 883 piezas, 7 balcones, 15 ventanas arriba;
  suelo de la puerta a 0,01 m del de la calle, alféizares bajos de 0,82 a 1,27 m sobre el terreno; 2,34 m libres
  bajo el borde más bajo del toldo y 3,45 m de calle más allá; 4 mesas y 8 sillas puestas, las 8 mirando a su
  mesa, puerta libre, la terraza más cercana a 97 m; se camina la calle junto a la terraza y hasta la puerta, y
  la casa para.
- `zfight solo=real_joya.gd`: exacto 0,00 m², cercano 0,00 m².
- Con la cervecería puesta: `realentrada` 5/5 y `realbanco` 5/5.
- La completa no la he pasado (la pasa Sistemas).
- Tras los horneados de Texturas del 30/11 (mapa 273683b7): `realjoya` 5/5 otra vez.
- Texturas dio su conforme a pasar `tinf_11` a `["obra"]` (30/11: «adelante… tu trabajo manda»).
- Sistemas ya escribió `aceras-suelos --escribe` por la entrada (24 cuadros nuevos; 12/12).
- **Sin comprobar por mí, pedido a Sistemas (30/11)**: la caché de casas en disco (mis pruebas son en self-test, con
  la caché apagada: falta ver que el juego real no dibuja la `tinf_11` genérica dentro de esta) y `_mayhem_checks`
  de la completa, que coge una terraza genérica por índice.
- `aceras-suelos` en solo lectura da 3 cuadros «there for nothing» desde que `tinf_11` es `["obra"]`: Sistemas
  tiene que pasar `--escribe`.

### Efecto lateral avisado a Sistemas

Una terraza más en `W.extra_terrazas`: gasta tiradas del `rng` de `props._place_terrazas` y cuenta para el tope de
16, así que las terrazas genéricas pueden caer en otros sitios y hay una menos.

### Archivos

- `godot/scripts/real_joya.gd` (nuevo). `world.real_joya`; `door`, `tables`, `chairs`, `gente`, `awning`, `bare`.
- Insertado: `world.gd` (const `RealJoyaS`, `var real_joya`, `_build_real_joya`, su entrada en la lista tras la de
  la entrada), `selftest.gd` (`_real_joya_checks`, modo `--realjoya`). Cambiado: `casas_calles.gd` (`tinf_11`).
- Fotos del juego: `guion/fotos/calle_real/joya_00_hoja.jpg` y `joya_01`…`07`.

## Elemento 4: el hueco de la verja pegado al banco (dentro de `godot/scripts/real_banco.gd`)

Luis (30/11): «Vamos con el tramo pegado al banco. Habrá abrir la verja y poner lo que hay detrás, una máquina
emprendedora [expendedora], sillas amontonadas y un hueco, en el hueco podríamos poner una maquina de gacha», con su
foto de Street View de marzo de 2013.

**Estado**: **APROBADO** por Luis el 30/11 («1. Visto bueno 2. Así está bien. 3. Casa de chucherías»: se queda sin entrar andando). Sin azafrán nuevo (la esquina ya
tiene el suyo). Sin commit (lo hace Sistemas).

### Qué es

- Es el final del frente del banco a la Calle Real (`tinf_b012`, de 3,0 a 6,13 m desde la esquina): piedra gris,
  banda de acero sobre la boca y un hueco de 2,63 m de ancho, 2,45 de alto y 1,45 de fondo (`GAP0`, `GAP1`, `GAP_H`,
  `GAP_DEEP`). Sustituye al local con el cierre echado que puse en el elemento 1.
- **La verja**, abierta: tres hojas de malla galvanizada colgadas de un carril, plegadas hacia dentro, dos contra la
  pared sur y una contra la norte (`_hoja`), con su cerradura colgando.
- **Dentro**: una máquina de refrescos sin marca («REFRESCOS», «24 H», latas y paquetes de colores tras el cristal,
  botonera, bandeja; `_expendedora`), diez sillas de terraza apiladas (las del pueblo, tamaños de `props.gd`, pero
  fijas: no son objetos; `_sillas`), una puerta marrón al fondo con un papel, la caja de contadores y un fluorescente
  con una luz real sin sombras.
- **La máquina de gacha** es de Sistemas: línea `"realbanco"` en `gacha_sitios.gd` `SITES`, naranja óxido y gris
  galvanizado, en el tercio norte, en la boca (`GACHA_X`, `GACHA_Z`; `gacha_at`, `gacha_face`, `gacha_spot`,
  `gacha_floor`).
- **No se entra andando**: el muro de la manzana del mapa va por la fachada (como en `miguelangel.gd`); abrirlo a
  los pies pediría un rebake del contorno. La máquina de gacha se juega desde la calle (los dos sitios de
  `gacha.gd stand_at` se alcanzan andando).
- El suelo del hueco es el de la calle en su boca más 2 cm (4 cm sobre la calle delante de la máquina; 1,3 cm sobre
  `MapData.foot` donde se planta).

### De dónde sale cada cosa

- **Street View mar. 2013** (y la foto de Luis): la piedra gris, la banda de acero, las tres hojas de malla, la
  máquina a la izquierda, las sillas apiladas en el centro y el hueco a la derecha, algo marrón al fondo.
- **Mío**: que la verja se pliegue así (la real está cerrada en la foto), el fondo del hueco, la puerta, los
  contadores, el fluorescente, el aspecto de la máquina y sus palabras. La máquina de refrescos es adorno: no se usa.
- La verja está siempre abierta (no tiene horario).

### Pruebas

- `realbanco` 7/7 (30/11, con la de horas de la oficina; la del hueco: 3 hojas, 10 sillas, suelo, sitio del gacha y su máquina, se
  juega desde la calle con 0,23 m de margen). 941 piezas.
- `zfight solo=real_banco.gd`: exacto 0,00 m²; cercano 0,01 m² (4 pares, sin mirar cuáles).
- Avisado Sistemas: suelo nuevo (para su `aceras-suelos`), la comprobación añadida en `_real_banco_checks`.
- La completa no la he pasado.

### Archivos

- `godot/scripts/real_banco.gd`: `_real()` (el tramo), `_hueco`, `_hoja`, `_expendedora`, `_sillas`, material
  `"vitrina"`. Copia de antes: no hay en el proyecto (la versión anterior del tramo era un cierre de lamas).
- `godot/scripts/selftest.gd`: una comprobación más dentro de `_real_banco_checks`.
- Fotos del juego: `guion/fotos/calle_real/verja_00_hoja.jpg` y `verja_01`…`06`.

## Elemento 5: la casa de chucherías, `real_1` (`godot/scripts/real_chuches.gd`)

Luis, 30/11/2026: «3. Casa de chucherías». Enseñada el 30/11 y contestada por Luis ese mismo día: «1. Muy buena
pinta 2. La Barruda // Mercería Juanete 3. Genial 4. Sin azafrán. Que tenga un póster de Roster Energy pegado la
de chuches». **En el juego desde el 30/11, después de publicarse la 0.2.12** (estuvo desenganchada durante la
congelación de esa release, así que no va en ella).

- **Sin azafrán** (Luis).
- **Póster de Roster Energy** (el de los chinos, `res://assets/chinos/poster_roster.png`): pegado un poco torcido
  **en el cristal del escaparate** de «La Barruda», por dentro, tras la reja (`_roster`); se ve también con la
  tienda cerrada. Primero lo puse en la piedra junto al portal y luego en el cristal de la puerta; Luis: «El
  poster de Roster yo decía de pegarlo en el cristal» y «El poster en el cristal de la ventana decía». La puerta
  conserva sus papeles de colores.
- **«Fotos Aguilar», el extremo norte (Luis, 30/11: «1. Si: Fotos Aguilar»)**. Al mirar `real_3` vi en Street View
  que en la casa real la mercería es más estrecha y que al norte, bajo la terraza metida del extremo, hay una
  tienda de fotos de frente blanco; yo había estirado la mercería hasta ocupar ese sitio (y le dije a Luis que la
  tienda blanca era `real_3`: no lo es). Corregido: la mercería queda con un escaparate y su puerta (rótulo y
  toldo más cortos) y al norte va «Fotos Aguilar» (nombre de Luis; el real no se usa): frente pintado de blanco
  sobre la piedra con zócalo rojo a la derecha de la puerta, caja del contador a la izquierda, puerta de cristal
  en marco blanco, toldo blanco fijo con el nombre en el faldón rojo y un cartelito azul «FOTOS» (`_fotos`).
  Horario mío, el de la mercería (`FOTO_HOURS`, `open_fotos`); cerrada: la verja de tijera echada (`_tijera`,
  nodo `_foto_shut`). Sin los dos aparatos de aire (no caben bajo el balcón) ni teléfonos en el toldo.
  `set_open(chuches, merceria, fotos)`, `fotos_open`, `door_fotos`. `realchuches` 5/5 con las cuatro puertas.
  `zfight solo=real_chuches`: 0 m² (tenía 1,76 m² en 21 pares: el rótulo amarillo de la mercería contra su marco, la
  mocheta de las puertas del balcón contra su cristal, el escalón del portal contra el marco de piedra y el escalón de
  la tienda de fotos contra el zócalo rojo; el escalón de fotos tiene ahora el ancho justo de su puerta y el del portal
  va 12 mm metido y más bajo). Foto: `guion/fotos/calle_real/chuches_10_fotos_aguilar.jpg` (abierta y cerrada).
  **APROBADA por Luis el 30/11 (aspecto y horas): «Sí, sigue real_5».** La foto `chuches_09_barruda_roster.jpg`
  está anticuada (el póster en la puerta): la buena es `bar_02_bondiguilla.jpg`.

### Qué es

La casa `real_1` del mapa (Catastro 4191011VJ5649S), lado oeste, pasado el hueco de la verja: 12,05 m de fachada
desde `(-90.34, 88.52)` hacia el norte hasta `(-90.04, 76.47)`, dos plantas (6,6 m). Como sale en el Street View de
marzo de 2013, de sur a norte:

- **Bajo**, forrado de piedra clara irregular (`stone_wall`, de las texturas CC0 que ya había):
  - la tienda de chucherías: puerta de cristal con carteles pegados (papeles de color, sin marcas), escaparate con
    tarros y cajas tras una reja de hierro con una fila de aros arriba, la banderola blanca de letras verdes colgada
    sobre la calle («PATATAS FRITAS», «FRUTOS SECOS» y el nombre) y un cartelito rojo «HELADOS» en vez del de la marca;
  - el portal de los pisos: puerta de madera de cuarterones en su marco de piedra, el aire acondicionado encima;
  - la mercería: dos escaparates (telas colgadas, ovillos y carretes) y la puerta, el rótulo amarillo de letras
    granates y el toldo de rayas naranjas y crema.
- **Alto**: el balcón corrido con baranda de tablas de madera, metido en la casa en los dos extremos (techo de
  madera, una puerta balconera en cada fondo) y el mirador cerrado del centro con sus tres persianas grandes; el
  cartel «SE ALQUILA» en la baranda (sin teléfono); encima la losa blanca y la barandilla de la azotea.
- Solo fachada: no se entra, no hay interior ni suelos nuevos. Sin personajes. Sin luces reales (los escaparates
  brillan con su material).

### Nombres (de Luis, 30/11)

- Chucherías: **«La Barruda»** (de Luis). Mercería: **«Mercería Juanete»** (mío, aceptado por Luis) («COMPLEMENTOS DE MODA»). Los reales no se usan.

### Horario (propuesto por mí, aprobado por Luis: «Genial»)

- Chucherías: lunes a sábado 10–14 y 17–21, domingos 10–14 (`CHU_HOURS`, `open_chuches`).
- Mercería: lunes a viernes 10–14 y 17–20:30, sábados 10–14 (`MER_HOURS`, `open_merceria`).
- Cerrada la de chucherías: persiana echada en la puerta (el escaparate conserva su reja fija). Cerrada la mercería:
  toldo recogido en su cajón y persianas en el escaparate y la puerta. Nodos aparte (`_chu_shut`, `_mer_shut`,
  `_awn`); `set_open(chuches, merceria)`, `chuches_open`, `merceria_open`. En Modo Golismeo, siempre abiertas.

### El desnivel

El suelo (y = 0) es el de la calle ante el portal. La calle sube hacia el norte: cada puerta empieza en su propio
suelo (2 cm por encima), los alféizares de los escaparates quedan entre 0,48 y 0,88 m. El toldo deja 2,23 m en su
punto más bajo.

### De dónde sale cada cosa

- **Street View de marzo de 2013** (lo único que hay dentro de la peatonal): el reparto de huecos, la piedra del
  bajo, la reja, la banderola, el portal de cuarterones, el rótulo amarillo y el toldo de rayas, el balcón de
  madera, el mirador de persianas, el «se alquila», la azotea.
- **A ojo**: las medidas de cada hueco (sobre los 12,05 m del mapa), lo que hay en los escaparates, los colores
  exactos, el fondo de las terrazas (1,4 m), el vuelo del balcón (0,75 m). Los remates de la baranda contra las
  casas vecinas (no mirados en el Street View). La piedra: sale más parda y de mampuesto que la losa crema real
  (alternativa más clara a mano: `plaster_stone_wall_02`).
- **Mío**: los dos nombres, las horas, «HELADOS» en lugar de la marca.

### Pruebas

- `python tools/run_tests.py realchuches --timeout 600`: 5/5 (30/11): construida a mano (582 piezas), el desnivel,
  el toldo (2,23 m debajo, 4,01 m de calle más allá), las horas con sus tres aspectos, y andar la calle, llegar a las
  tres puertas y que la casa pare.
- No he pasado `zfight`, ni la completa, ni la comprobación de la caché de casas (pedida a Sistemas).
- Fotos: `guion/fotos/calle_real/chuches_00_hoja.jpg` y `chuches_01`…`chuches_08`. Vistas:
  `vistas=ch_frente:-85.5,82.5,1.7,-90.2,82.5,3.0,95;ch_sur:-87.6,93.0,1.7,-90.2,82.0,2.8` (`hora=7.5` cerrado).

### Archivos

- `godot/scripts/real_chuches.gd` (nuevo). `casas_calles.gd`: línea nueva `"real_1": ["obra"]` (la descripción vieja
  de Texturas sigue en `casas.gd`, sin usar mientras esté esa línea; para volver atrás basta quitar la línea y
  `_build_real_chuches` de la lista de `world.gd`). `world.gd`: `RealChuchesS`, `real_chuches`,
  `_build_real_chuches` y su entrada en la lista. `selftest.gd`: `_real_chuches_checks` y el modo `--realchuches`.

## Elemento 6: el bar, `real_3` (`godot/scripts/real_bar.gd`)

Luis, 30/11/2026: «1. real_3». Enseñado el 30/11 y **APROBADO ese mismo día**: «1. ViSto bueno 2. Con un día de
descanso (lunes) 3. Ninguno» (sin azafrán). El nombre es de Luis: «en vez de El Jaraíz mejor La Bondiguilla».

### Qué es

La casa `real_3` del mapa, lado oeste, al norte de la casa de chucherías: 9,31 m de fachada desde `(-90.04, 76.47)`
hasta `(-89.8, 67.16)` (la arista del contorno; el `len` 8,77 del mapa no cuadra y no se usa), dos plantas (6,7 m).
Como sale en el Street View de marzo de 2013, de sur a norte:

- **Bajo**, enfoscado crema: el frente de madera barnizada de tres paños (ventana, puerta de dos hojas, ventana)
  sobre un murete de azulejo marrón, con el rótulo granate de letra crema (Kaushan Script, la del menú) entre dos
  faroles; un paño de pared con una placa de cerámica lisa (sin marca) y el aire acondicionado encima; el ventanal de
  marco de madera con el nombre grabado en el cristal; y al norte el portal de los pisos, una cancela blanca de
  hierro en su marco de piedra gris. Dos pegatinas de alarma lisas, los cables a lo largo de la fachada.
- **Alto**: pared crema, dos balcones de hierro forjado (cuatro pasamanos, barrotes, una banda de aros abajo y otra
  más pequeña arriba) con sus persianas blancas echadas; alero de canecillos de madera con su tabla y la teja
  encima (un faldón hacia la calle; detrás, azotea plana).
- Solo fachada: no se entra, sin interior, sin suelos nuevos, sin terraza. Sin personajes. Sin luces reales (el
  cristal y los faroles brillan con su material cuando está abierto).

### Nombre (de Luis, 30/11)

- **«La Bondiguilla»** (antes mi provisional «El Jaraíz»). El nombre real no se usa, tampoco en el cristal grabado.

### Horario (mío, con el descanso que pidió Luis)

- Martes a domingo 9–16 y 19–24; **lunes cerrado** (`BAR_HOURS`, `open_at`). En Modo Golismeo, siempre abierto.
  Las fotos del modo `vistas` son siempre en lunes: sale cerrado.
- Cerrado: persiana echada sobre la puerta, cristales y faroles apagados (nodos `_lit` y `_shut`, `set_open`,
  `bar_open`). No tiene `terrace_mid` (no hay terraza): el código de Sistemas para las terrazas no lo toca.

### De dónde sale cada cosa

- **Street View de marzo de 2013**: el reparto (frente de madera, paño con placa y aire, ventanal grabado, cancela
  blanca), el rótulo granate con faroles, los dos balcones de hierro con persianas blancas, el alero de canecillos.
- **A ojo**: las medidas de cada hueco sobre los 9,31 m, los colores, el vuelo de los balcones (0,55 m), el faldón
  de teja.
- **Mío**: el nombre, las horas, la placa lisa.

### Pruebas

- `python tools/run_tests.py realbar --timeout 600`: 4/4 (30/11): construido a mano (619 piezas, 2 balcones, el
  contorno del mapa conserva los dos extremos de la fachada), el desnivel (puertas 2 cm sobre su suelo, alféizares
  0,54–0,83 m), las horas con sus dos aspectos, y andar la calle, llegar a las dos puertas y que la casa pare.
- `zfight solo=real_bar`: 0 m² (tenía 2,19 m² en la primera pasada: el rótulo contra su marco, el alféizar, el
  escalón del portal, los travesaños; corregido). Sin la completa. Caché de casas: OK el 30/11 (pasada de Texturas, con
  `real_1` y `real_3` como obra: mallas 1292686996, casas 671988370).
- Fotos: `guion/fotos/calle_real/bar_00_hoja.jpg`. Vistas: `vistas=bar_frente:-85.2,71.8,1.7,-90.0,71.8,3.0,95`
  (`hora=17` cerrado, `hora=22` de noche).

### Archivos

- `godot/scripts/real_bar.gd` (nuevo). `casas_calles.gd`: línea nueva `"real_3": ["obra"]` (la descripción de
  Texturas sigue en `casas.gd`). `world.gd`: `RealBarS`, `real_bar`, `_build_real_bar` y su entrada en la lista tras
  la de la casa de chucherías. `selftest.gd`: `_real_bar_checks` y el modo `--realbar`. Para quitarlo todo:
  `real/enganche_bar.py quita` del scratchpad de Pretil.

## Elemento 7: la casa gris, `real_5` (`godot/scripts/real_gris.gd`)

Luis, 30/11/2026: «Sí, sigue real_5». **APROBADA el 30/11: «Visto bueno. Oficina cerrada. Sin azafran.»** Se queda como
oficina cerrada (sin nombre ni horario) y sin azafrán.

### Qué es

La casa `real_5` del mapa, lado oeste, al norte del bar: 10,14 m de fachada desde `(-89.8, 67.16)` hasta
`(-89.54, 57.02)`, dos plantas (6,6 m), y un costado de 17 m al Paseo de Sancho Álvarez hasta `(-106.65, 58.28)`.
Como sale en el Street View de marzo de 2013, es una oficina que ha cerrado. De sur a norte:

- **Bajo**, de losas de piedra gris: una puerta estrecha tras una reja de hierro (la de los pisos); un paño de pared;
  la entrada de la oficina, metida 0,9 m, con su puerta de cristal y aluminio oscuro; un cristal oscuro entre dos
  tiras de mosaico azul, con un cartel entero y restos de otros pegados; un paño lleno de carteles; y una ventana
  entre otras dos tiras azules. Encima, un tubo azul a lo largo, dos rejillas de ventilación y los soportes azules de
  un rótulo que ya no está.
- **Alto**, de losas más claras: al sur un paño de persiana gris con una tira de ventana y una visera de piedra; un
  balcón de cristal verde entre postes de hierro negro con una jaula de barras encima, delante de una terraza metida
  en la fachada; un mástil blanco sin bandera; y al norte un paño de persianas blancas con su ventana en medio.
  Azotea plana con albardilla.
- **Costado al Paseo**: en el pueblo la casa de al lado está pegada y ese costado no se ve (el paso al Paseo va por
  debajo de ella); en el mapa del juego el Paseo está abierto ahí, así que el costado es el que ya tenía la casa
  genérica: enfoscado gris, cuatro ventanas con reja y cuatro con la persiana echada. **Es inventado.**
- Solo fachada: no se entra (tampoco al hueco de la entrada), sin suelos nuevos. Sin personajes. Sin luces.
- **No es un negocio**: sin nombre, sin rótulo, sin horario. Si Luis quiere un negocio vivo ahí, entonces sí
  necesitará nombre, horario y aspecto de cerrado.

### De dónde sale cada cosa

- **Street View de marzo de 2013** (panorámicas en z ≈ 68,8 y 58,6): el reparto del bajo y del alto, los colores,
  el mosaico azul, el tubo, las rejillas, los soportes del rótulo, el balcón de cristal, el mástil, los carteles.
- **A ojo**: las medidas. La casa de verdad parece medir unos 7,5 m y la del mapa mide 10,14 m: he dejado cada
  hueco con su tamaño y he alargado los paños de pared (el de los carteles y el que hay entre la puerta de los pisos
  y la entrada).
- **Mío**: los carteles (hojas lisas; «SE ALQUILA PISO» sin teléfono y un cartel verde «TEATRO», sin personas ni
  nombres reales), el costado al Paseo, la puerta y la persiana del fondo de la terraza. Los dos soportes en forma
  de rombo de la foto los cambié por soportes rectos como los otros tres: juntos se leían como dos letras.

### Pruebas

- `python tools/run_tests.py realgris --timeout 600`: 4/4 (30/11): construida a mano (506 piezas, 1 balcón, 8
  ventanas en el costado, el contorno del mapa conserva los tres puntos), el desnivel (puertas 2 cm sobre su suelo,
  alféizares 0,22–1,05 m), andar la Calle Real y llegar a sus dos puertas, y andar el Paseo junto al costado.
- `zfight solo=real_gris`: 0 m² exactos y 0 cercanos.
- Sin completa ni comprobación de la caché de casas (avisados Sistemas y Texturas).
- Fotos: `guion/fotos/calle_real/gris_00_hoja.jpg`. Vistas: `vistas=gr_frente:-85.2,62.0,1.7,-89.7,62.0,3.2,95`,
  `gr_paseo:-99.0,52.5,1.7,-97.5,58.0,3.0,95`.

### Archivos

- `godot/scripts/real_gris.gd` (nuevo). `casas_calles.gd`: línea nueva `"real_5": ["obra"]` (la descripción de
  Texturas sigue en `casas.gd`). `world.gd`: `RealGrisS`, `real_gris`, `_build_real_gris` y su entrada en la lista
  tras la del bar. `selftest.gd`: `_real_gris_checks` y el modo `--realgris`. Para quitarlo todo:
  `real/enganche_gris.py quita` del scratchpad de Pretil.

## Elemento 8: la casa de ladrillo y el paso al Paseo, `real_7` (`godot/scripts/real_paso.gd`)

Luis, 30/11/2026: «Vamos a terminar este lado de la calle y luego pasamos al siguiente desde la antigua perla».
**APROBADA por Luis el 30/11/2026**: «1. Visto bueno 2. Se queda 3. Así está bien 4. Azafrán en el paso». El puente se queda; «El Hato» y su horario se
quedan; y lleva un azafrán escondido bajo el paso.

### Qué es

La casa `real_7` del mapa, lado oeste, al norte del Paseo de Sancho Álvarez: 15,78 m de fachada desde
`(-89.1, 50.6)` hasta `(-88.0, 34.86)`, bajo y dos pisos (8,9 m). En el pueblo esta casa de ladrillo está pegada a la
gris y la entrada al Paseo pasa POR DEBAJO de ella; en el mapa el Paseo es un hueco abierto de 6,4 m entre las dos.
La he hecho como en el pueblo: **los dos pisos altos cruzan por encima de la boca del Paseo** hasta la casa gris
(constante `BRIDGE`; con `false` queda la casa sola, con su costado terminado en ladrillo: esa variante está escrita pero NO se ha probado en el juego). De sur a norte:

- **El paso**: techo de enlucido blanco a 3,0 m con sus dos esquinas largas redondeadas, una banda de enlucido sobre
  la boca; en su lado norte, pared blanca con una ventana con reja sobre un zócalo gris, y la esquina a la calle
  redondeada. A ras de suelo no hay NADA nuevo: ni suelo ni escalones; el Paseo se anda como antes.
  El único sólido del puente va por encima del techo (de 3,05 a 8,9 m): no estorba al andar y hace que la cámara de a
  pie, que va a casi 6 m de alto, se meta por debajo del techo como con cualquier casa (`game._clear_to`).
- **Bajo**, blanco, con zócalo crema y marcos ocres: el portal de los pisos (aluminio bronce) con su portero
  automático; y la tienda de tejidos, con tres escaparates (ropa en perchas, piezas de tela de pie y telas dobladas;
  sin maniquíes) y su puerta de cristal entre pilastras, las persianas de ballesta grises recogidas en cada jamba, un
  toldo crema largo con faldón de ondas y las palabras «TEJIDOS · EL HATO · CONFECCIONES», una placa junto a la
  puerta y los cables negros por la pared.
- **Alto**, de ladrillo marrón (el `brick_brown` del pueblo): una banda de tres hiladas que van saliendo en cada
  piso, ventanas con marco ocre y persiana, dos terrazas metidas por piso con balaustres torneados de madera, tres
  aires acondicionados, hiladas bajo el alero y tejado de teja a dos aguas.
- **La cara del puente al Paseo** (oeste): ladrillo con dos ventanas por piso. **Es inventada**: no se ve desde la
  Calle Real.
- **Negocio**: «El Hato» (nombre mío, aceptado por Luis), tejidos y confecciones. Horario mío, aceptado: lunes a viernes
  10–14 y 17–20:30, sábados 10–14 (`open_at`, con `golismeo()` primero). Cerrada: las persianas de ballesta echadas
  y el toldo recogido. No se entra. Sin personajes. Sin luces.

- **Azafrán escondido** (Luis: «Azafrán en el paso»): en una macetilla de barro bajo el paso, al pie de su pared norte,
  debajo de la ventana con reja (`_azafran`, id `real_paso`, `hidden`). Se llega andando desde la Calle Real.

### Lo que cambia respecto a antes

- El cartel rojo «TIENDA» y la persiana de garaje de la casa genérica desaparecen: en el pueblo esa tienda está al
  SUR del paso, donde el mapa pone la casa gris (alargada). Sería además un segundo negocio.
- El puente tapa, por encima de 3 m, los primeros 8 m del costado inventado de la casa gris (dos de sus cuatro
  ventanas altas). `real_gris.gd` no se ha tocado.
- El paso mide 6,4 m de ancho (el hueco del mapa); el de verdad, unos 4,5 m.

### De dónde sale cada cosa

- **Street View de marzo de 2013** (panorámicas en z ≈ 49 y z ≈ 39): el paso con su techo de esquinas redondas, la
  pared blanca con reja y zócalo gris, la tienda con el toldo crema y sus pilastras con persianas recogidas, los
  marcos ocres, las bandas de ladrillo, las terrazas metidas con balaustres, las ventanas, los aires, los cables.
- **A ojo**: las medidas y el reparto de huecos (dos ventanas entre las dos terrazas de cada piso).
- **Mío**: el nombre y el horario de la tienda, lo que hay en los escaparates, la cara oeste del puente, el portal.

### Pruebas

- `python tools/run_tests.py realpaso --timeout 600`: 8/8 (30/11, con el azafrán): construida a mano (926 piezas, 4 terrazas, 12
  ventanas arriba, el contorno del mapa conserva sus tres puntos); el desnivel (puertas 3 cm sobre su suelo,
  alféizares 0,62–1,10 m); el paso deja 2,73–3,03 m de alto en sus cuatro esquinas y el toldo 2,46 m; andar la Calle
  Real y llegar a sus dos puertas; **entrar al Paseo por debajo de la casa y volver a salir**, y que la pared del
  paso te pare; la cámara de detrás se mete bajo el techo (2,53 m sobre tus pies; el techo, 2,73 m en lo más bajo); el
  horario y los dos aspectos (abierta y cerrada).
- `zfight solo=real_paso`: 0 m² exactos y 0 cercanos (tras quitar una astilla de 0,03 m² en la azotea).
- **Rendijas del kit**: `ring_walls` mete cada pared 2,5 cm hacia dentro, y donde dos de esas paredes se juntan en una
  esquina entrante (las del fondo, hacia el Paseo) queda una rendija por la que se ve a través de la casa. Aquí lleva
  un poste de 6 cm en cada una (y otro donde el costado y la cara del puente se juntan con la pared de atrás). La
  casa gris (`real_gris.gd`) y otras casas de obra con entrantes pueden tener la misma rendija: **sin mirar**.
- Sistemas (por código): nada suyo de más de 3 m en el hueco; en las fotos desde debajo no asoma nada.
- Sistemas (30/11): `cache_casas_check` con `real_5` y `real_7` como obra, CACHE CASAS OK (3478 mallas fundidas, 4004
  casas). Ninguno de sus sistemas proyecta los sólidos de las obras a 2D: el prisma alto del puente no estorba.
- Sin batería completa.
- Fotos: `guion/fotos/calle_real/paso_00_hoja.jpg`. Vistas: `vistas=p_frente:-84.3,43.5,1.7,-88.5,42.5,3.4,100`,
  `p_paso:-84.6,55.0,1.7,-93.0,53.6,2.6,95`, `p_dentro:-101.0,54.2,1.7,-92.0,53.8,3.2,95`; cerrada con `hora=7.5`.

### Archivos

- `godot/scripts/real_paso.gd` (nuevo). `casas_calles.gd`: línea nueva `"real_7": ["obra"]` (la descripción de
  Texturas sigue en `casas.gd`). `world.gd`: `RealPasoS`, `real_paso`, `_build_real_paso` y su entrada en la lista
  tras la de la casa gris. `selftest.gd`: `_real_paso_checks` y el modo `--realpaso`. Para quitarlo todo:
  `real/enganche_paso.py quita` del scratchpad de Pretil.

## Elemento 9: la casa de los miradores y «Seguros Santamaría», `real_9` (`godot/scripts/real_mirador.gd`)

**APROBADA por Luis el 30/11:** «1. Visto bueno 2. Así de momento 3. Déjalo 4. Sin azafrán.»

### Qué es

La casa de tres plantas al norte de la de ladrillo del paso (Catastro 4191006VJ5649S), hecha a mano sobre su casa del
mapa (`"real_9": ["obra"]`, `world.real_mirador`). Frente de 17,9 m, de `PA (-88.0, 34.86)` (sur) a `PB (-86.77, 17.01)`.

- **Abajo, de sur a norte** (revoco salmón sobre zócalo gris azulado): un **local cerrado** (Street View de marzo de
  2013: cartel amarillo sin letras, marcos azules, cristal empapelado, «SE ALQUILA / LOCAL», banderola en blanco en la
  esquina, aire acondicionado sobre la ventana estrecha), la **cochera** (dos hojas de tablas, reja encima), el
  registro y el portero, y el **portal de los pisos** (madera oscura en marco de piedra clara).
- **La agencia «Seguros Santamaría»** (Luis, 30/11, con una foto del frente tal como está hoy: «La Caixa es ahora
  Seguros Santalucía, así que cambialo para que se parezca a como es ahora y llámalo Seguros Santamaría»): piedra
  gris, banda azul arriba con el nombre en blanco (lamas en su tramo sur), banderola azul, dos escaparates con una
  columna redonda entre ellos y la oficina encendida detrás (panelado de madera, mostrador azul con «Santamaría», aro
  de luz en el techo, tótem azul «HOGAR · COCHE · VIDA», mueble y planta), y el **portal abierto** al norte: blanco,
  techo de lamas de madera con dos luces, el cierre acristalado y la puerta de la oficina en su lado sur, tablón al
  fondo, registro blanco en el machón. Letras lisas: nada de los logotipos de la firma real. Sin cajero. Sin personas.
- **Arriba**: dos pisos de ladrillo marrón que vuelan 45 cm sobre la calle en su losa; banda en cada piso, dos paños en
  relieve bajo cada ventana, aluminio gris con persianas blancas, y en el extremo sur un **mirador acristalado** por
  piso. Tres aires acondicionados. Tejado a cuatro aguas (dos cuerpos), sin hastiales.

### Horario y aspecto cerrado

`HOURS`: lunes a viernes 9–14 y 17–20 (igual que Seguros Sopiss; mío, y Luis el 30/11: «Déjalo»). `open_at(day, hour)`
empieza por `golismeo()`. Cerrada: persianas grises bajadas en los dos escaparates y delante del cierre del portal
(`_cierres`, nodo `AgenciaCerrada`). El portal sigue abierto y se pisa a cualquier hora; la oficina no se entra.

### El portal que se pisa: `porch` en el horneado

`world.gd` levanta un muro de choque alrededor de cada manzana con `MapData.outlines`: un entrante dentro de la línea
de fachada no se puede pisar si el mapa no lo tiene. Por eso `tools/bake_godot.py` lleva, justo después del
diccionario `HOUSES`: `HOUSES['real_9']['porch'] = (15.0, 17.35, 2.2)` (metros a lo largo del frente desde su extremo
izquierdo según se mira, y fondo). **El portal tiene que seguir en x 15,0–17,35 y 2,2 m de fondo (`L0`, `L1`, `RD`)
o hay que volver a hornear.** El script aguanta el anillo con o sin la muesca (`_front`, `cut`). Su suelo sigue al
terreno (`_suelo` = terreno + 1,5 cm): sin escalón.

### De dónde sale cada cosa

- La agencia: la foto de Luis del 30/11 (está en la conversación, no en el proyecto). Proporciones: la agencia ocupa
  de `B0 = 10.7` al final (7,2 m), como en la foto; el local, la cochera y el portal de los pisos se repartieron en lo
  que queda.
- El local cerrado, la cochera, los pisos y los miradores: Street View de marzo de 2013 (panorámicas en
  39.4686484,-3.534491 / 39.4687377,-3.534483 / 39.4688200,-3.534475) y `tools/casas/4191006VJ5649S/`.
- Antes de la foto de Luis hubo una primera versión con una sucursal de banco provisional («la Kaja»): ya no existe
  (copia en el scratchpad de la sesión, no en el proyecto).

### Pruebas

- `python tools/run_tests.py realmirador` → 6 de 6: hecha a mano (600 piezas, 10 ventanas, 2 miradores), puertas y
  alféizares sobre su suelo, se anda la calle y hasta sus tres puertas, **el portal se pisa** desde la calle y sus
  paredes paran, el mapa tiene la muesca, y el horario con sus dos aspectos.
- `zfight solo=real_mirador`: 0 m² exactos, 0 cercanos.
- Sistemas (30/11, mapa 4b662f1c): `cache_casas_check` bien, `aceras-suelos escribe` y su prueba 12/12, y el nombre
  en `comunidad.gd` (`PLACES`, `world.real_mirador`).

### Archivos

- `godot/scripts/real_mirador.gd` (LF). Enganches en `world.gd`, `selftest.gd` (`_real_mirador_checks`, modo
  `--realmirador`) y `casas_calles.gd`. Una línea en `tools/bake_godot.py` (el `porch`).
- Fotos del juego: `guion/fotos/calle_real/santamaria_hoja.jpg`.

### Respuestas de Luis (30/11)

«1. Visto bueno 2. Así de momento 3. Déjalo 4. Sin azafrán.» Es decir: aprobada; el local del extremo sur se queda cerrado **de momento**
(así estaba en 2013; después hubo una tienda de móviles); el horario se queda; **sin azafrán** en este sitio.

## Elemento 10: la esquina del banco, `salvador_10` (`godot/scripts/real_esquina.gd`)

**APROBADA por Luis el 30/11/2026:** «1 visto bueno. BBUVA está bien. Sigue ahi, con ese nombre está bien. Vale ese horario. Que funcionen todos los cajeros que hagamos. Buen sitio para el azafrán».

### Qué es

La casa de tres plantas de la esquina de la Calle Real con la Calle del Salvador (Catastro 4191005VJ5649S), hecha a
mano sobre su casa del mapa (`"salvador_10": ["obra"]`, `world.real_esquina`). Era una casa genérica de Texturas: su
línea vieja está en las notas compartidas (`salvador_10_antes_de_pretil.md`). Toda la parcela es de Pretil: el frente
de la Calle Real (14,8 m, de `PA (-86.77, 17.01)` a `PB (-85.75, 2.28)`), el chaflán, y los 21 m del Salvador hasta
`PF (-108.62, 3.4)`, con su costado oeste a la vista.

- **Calle Real, de sur a norte**: una **tienda pequeña de frutos secos** (ventana y puerta de madera, su cartel
  «FRUTOS SECOS», un disco rojo «HELADOS», aire acondicionado; así estaba en Street View de 2013) y el **banco**:
  sillares crema con zócalo más oscuro, banda azul marino arriba con el nombre en blanco, banderola, el **cajero** en
  su nicho azul, dos escaparates con carteles (formas planas y una palabra: HIPOTECAS, PENSIONES; sin personas ni
  lemas), una placa en el machón.
- **Chaflán**: la puerta del banco, de aluminio oscuro y cristal.
- **Salvador, de este a oeste**: el banco sigue 11,5 m, **62 cm por delante de la línea de los pisos** (Catastro lo da
  como tira de una planta): tres escaparates (NÓMINA, SEGUROS, AHORRO), puerta de personal azul, aire acondicionado,
  banderola, registro. Después, ya en la línea: el **portal de los pisos** (hierro negro y cristal entre machones de
  ladrillo), un **muro gris** con dos rejillas y una **pintada de peña** (las fotos tienen grafiti ahí: el muro se
  entrega a `props.gd` con `world.hand_tags`), la **cochera** blanca con su vado, y un machón blanco.
- **Arriba**: dos pisos de ladrillo naranja con ventanas de aluminio crema y persianas, dos **miradores acristalados**
  en la Calle Real que suben los dos pisos, una **torre de tres caras** sobre el chaflán y un mirador largo y poco
  saliente sobre el portal. Tejado de teja en L, con faldones en los extremos (sin hastiales) y alero corrido.

### Nombres y horarios (míos, confirmados por Luis)

- El banco: constante `BANCO := "BBUVA"` (mío; Luis: «BBUVA está bien»). Letras lisas, ninguna marca real.
- La tienda: `TIENDA := "FRUTOS SECOS"` (Luis: «Sigue ahi, con ese nombre está bien»).
- Banco: lunes a viernes 8:30–14:30, igual que `bancosancho.gd` (`open_at`). Tienda: lunes a sábado 10–14 y 17–21,
  domingo 11–14:30 (`shop_open_at`, `HOURS_T`; mío). Las dos funciones empiezan por `golismeo()`. Cerrados: persianas
  grises bajadas (`BancoCerrado`, `TiendaCerrada`); el cajero se queda a la vista.
- El cajero expone `cajero_spot`, `cajero_face`, `cajero_at` como `bancosancho.gd`. **Luis: «Que funcionen todos los cajeros que hagamos»**:
  funciona desde el 30/11 a cualquier hora (Sistemas: `fondo_casa._atms()` encuentra todo sitio del mundo que tenga
  `cajero_spot` y `cajero_face`). Regla para todo cajero nuevo: exponer esos valores y ya funciona solo.

### Cómo está hecho

- **Sin `porch` y sin horneado**: ninguna puerta se pisa, todas quedan dentro de `DEEP`.
- **El chaflán de abajo va recto de `PB` a `PD`** (el mapa hace un escalón de 62 cm en `PC`): el sólido propio de la
  casa rellena esa cuña (unos 0,7 m² de acera). Los pisos de arriba siguen el chaflán del Catastro (`PB`–`PC`), y
  sobre la tira del banco hay una repisa de zinc.
- **La calle del Salvador cae casi 1 m hacia el oeste** (relieve ×2,5): los pies de las puertas siguen al suelo
  (`_hueco(..., tall)`), los pisos de arriba van a nivel. La cochera tiene un umbral en cuña en su jamba baja (a
  sabiendas).
- Ayudas nuevas que sirven para otras esquinas: `_paralela` (desplaza una línea de puntos con ingletes), `_cuerpo`
  (un cuerpo saliente con sus tapas), `_torre` (mirador acristalado sobre cualquier planta), `_sillar` (sillares con
  juntas que esquivan los huecos).

### De dónde sale cada cosa

Street View de marzo de 2013, la fotoesfera de marzo de 2019 y noviembre de 2024 (seguía siendo un banco), y
`tools/casas/4191005VJ5649S/` (la foto del Catastro es la del lado del Salvador). La tienda de frutos secos solo se ve
clara en 2013: **preguntar a Luis si sigue**.

### Pruebas

- `python tools/run_tests.py realesquina` → 6 de 6 (con el azafrán): hecha a mano (18 ventanas, 4 miradores, la línea en obra, las siete
  esquinas del mapa), puertas y alféizares sobre su suelo, se andan las dos calles y hasta sus cinco puertas, el
  cajero se alcanza y se mira, y los dos horarios con sus dos aspectos.
- `zfight solo=real_esquina`: 0 exactos, 0 cercanos.
- Sistemas (30/11): `cache_casas_check.py` bien con `salvador_10` en obra.

### Archivos

- `godot/scripts/real_esquina.gd` (LF). Enganches en `world.gd`, `selftest.gd` (`_real_esquina_checks`, modo
  `--realesquina`) y la línea de `casas_calles.gd`.
- Fotos del juego: `guion/fotos/calle_real/esquina_banco_hoja.jpg`.

### Azafrán escondido (aprobado)

Una flor en su maceta al pie del costado oeste, 6 m a la vuelta de la esquina de la cochera (`_azafran`,
`saffron_spot`, id `real_esquina`, `hidden`). Ese lado da a un solar de tierra abierto en el mapa: desde delante de
la casa no se ve, viniendo por el Salvador desde el oeste sí.

### Para Sistemas

Hecho por Sistemas el 30/11 (arreglos30b 10/10, comunidad 19/19): el cajero funciona; la Agenda tiene un solo sitio,
`["real_esquina", "BBUVA y Frutos Secos"]`; sus pruebas de azafrán cuentan lo que haya en `game.flowers`.

Aparte, para Texturas o el mapa: al oeste de la casa, entre `salvador_10` y `salvador_6`, el mapa deja un paso abierto;
en las fotos es una parcela cerrada con una tapia y un portón viejo de madera.

## Elemento 11: la esquina blanca de enfrente del banco, `salvador_7` (`godot/scripts/real_parroquia.gd`)

**APROBADA por Luis el 30/11/2026:** «Visto bueno, así está bien. Sin azafrán. Si, primero cruce.» Se quedan los nombres, las letras de la capilla y los
horarios; **sin azafrán**; el cruce va antes que la casa de ladrillo.

### Qué es

La esquina NORTE del cruce con la Calle del Salvador, lado oeste de la Calle Real (Catastro 4192009VJ5649S, partes 4 y
1). Tres plantas de revoco BLANCO sobre un zócalo de mármol crema de 1,05 m con remate, como está hoy (fotoesferas de
febrero y diciembre de 2020, Street View de noviembre de 2024; en 2013 era otra cosa, con el bajo de azulejo negro:
manda lo de hoy). Frente del Salvador de 12,63 m (mira al sur) y lado de la Calle Real de 19,1 m (mira al este); esquina
viva de 107°, sin chaflán.

- **Salvador, de oeste a este:** dos ventanas con reja, la puerta de madera de dos hojas de la casa parroquial en su
  marco de mármol con el rótulo encima, una ventana ancha con reja junto a la esquina, y la placa de azulejo de la calle.
- **Calle Real, de la esquina hacia el norte:** placa de la calle, ventana grande con reja, puerta acristalada de
  aluminio oscuro del despacho de acogida con su emblema en la pared, ventana con reja, puerta de madera acristalada
  del economato con una pancarta al lado, ventana pequeña con reja, las letras de la capilla en la pared, una crucecita
  y la puerta de madera acristalada de dos hojas de la capilla.
- **Arriba:** dos cajones (miradores cerrados de obra) de revoco marrón que vuelan 0,5 m en los dos pisos: uno abraza
  la esquina (4,3 m por el Salvador, 3,2 m por la Calle Real) y el otro está sobre la puerta del economato (x 8,0 a
  11,2); cada cara larga con una ventana por piso. Entre ellos, ventanas sueltas de aluminio crema con persiana.
- Tejado de teja a cuatro aguas en L (sin hastiales), alero corrido que dobla la esquina, azotea plana detrás.

### Nombres y horarios (míos, confirmados por Luis: «así está bien»)

- La organización benéfica real que tiene ahí su despacho es una entidad real: **ni su nombre ni su emblema** están en
  el juego. Constantes: `ACOGIDA` + `DE_QUIEN` = «ACOGIDA PARROQUIAL», con un emblema inventado (una casita roja).
- El economato: `ECONOMATO` + `DE_QUIEN` = «ECONOMATO PARROQUIAL». La pancarta de verdad lleva el nombre y el retrato
  de una persona: aquí solo letras y una hogaza.
- La capilla: `CAPILLA` = «ADORACIÓN PERPETUA», `ADVOCACION` = «VIRGEN DE FÁTIMA» (lo que dice su pared; las iglesias
  del juego llevan sus nombres; a confirmar).
- La puerta del Salvador: `CASA` = «CASA PARROQUIAL» (lo que es; sin nombre de nadie). Es una vivienda: sin horario.
- Horarios (míos): despacho L–V 10–13; economato L–V 17–19:30 y sábado 10–13; capilla todos los días 8–22.
  `place_open_at(which, day, hour)` con `"acogida"`, `"economato"`, `"capilla"` (empieza por `golismeo()`);
  `open_at` = el economato. Abierto: el cristal de la puerta encendido (el despacho deja ver un mostrador y un aviso
  pegado al cristal). Cerrado: el despacho con su persiana gris bajada; economato y capilla con las contraventanas de
  madera cerradas tras el cristal. `looks[which] = [abierto, cerrado]`, `set_place`.

### Cómo está hecho

- Marco: origen en la esquina (`PS`), +x por la Calle Real hacia el norte, +z hacia la calle; y = 0 la calle ante la
  puerta del despacho. El Salvador en su propio marco (`face(kw, ks)`). El suelo aquí es casi llano (−0,16 … +0,11
  sobre el piso a lo largo de los dos frentes), pero todo lo del bajo se mide desde su propio suelo (`_alta`, `_hueco`).
- Un solo `masonry` por frente, de −1,5 a la cornisa, con todos los huecos (bajo y pisos). Zócalo `_zocalo` (bandas
  `_faja` que siguen la calle a tramos de 1,2 m, con su remate y las juntas de las losas); en la esquina se alarga
  `proud * _mitre` para encontrarse con el del otro frente.
- `_reja` (ventana del bajo: alféizar de mármol, aluminio blanco, persiana, barrotes negros en la boca del hueco),
  `_ventana` (pisos), `_puerta_alu`, `_puerta_madera(r, hojas)`, `_porton` (con su marco de mármol hecho a mano:
  `door_frame` de obra.gd mete 2 cm en el hueco y solapa con el dintel del hueco), `_placa`.
- Cajones: `_cajon(o, back, wins, first)`: una tapa por debajo (`_tapa`) y cada cara con `face()` + `masonry` y sus
  ventanas (no `_cuerpo`, que da caras ciegas). El alero (0,62) los cubre.
- Lo que cambia con la hora va en nodos aparte por sitio (`_luna`, `_dentro`, `_cierres`, `_contras`, `_commit_to`).
- Sin horneado: todas las puertas dentro del muro. Sólidos: prismas del contorno. Sin personajes, sin lámparas.
- Traseras: `ring_walls` blancos (el costado norte asoma por encima de la casa siguiente, que es más baja).

### Pruebas

- `python tools/run_tests.py realparroquia` → 4 de 4: hecha a mano (22 ventanas arriba, 6 con reja abajo, 2 cajones),
  de pie sobre la calle (4 puertas, 6 alféizares), se anda por las dos calles y hasta las cuatro puertas y la casa
  para, los tres horarios y sus dos aspectos.
- `zfight solo=real_parroquia`: 0 exactas, 0 cercanas (corregidos el marco de la puerta y un alféizar dentro del
  zócalo).
- Sistemas: `cache_casas_check.py` bien (mallas 3536 / 3492346937, casas 4096 / 716420952).
- Ojo: la revisión de zfight solo mira lo que está visible en ese momento (de cada sitio, el aspecto abierto o el
  cerrado). `realparroquia` 4/4 repetida al final, con todos los retoques y el mapa 2d5088ad (ya con `real_13`, que Texturas ha horneado con una linea provisional al final de casas_calles.gd).

### Archivos

`godot/scripts/real_parroquia.gd`; enganche en `world.gd` (`RealParroquiaS`, `real_parroquia`,
`_build_real_parroquia`) y `selftest.gd` (`_real_parroquia_checks`, `--realparroquia`); `casas_calles.gd`:
`salvador_7` en `["obra"]` (la línea vieja, en las notas compartidas `salvador_7_antes_de_pretil.md`). Hoja de fotos:
`guion/fotos/calle_real/esquina_blanca_hoja.jpg`.

### Respuestas de Luis (30/11)

«Visto bueno, así está bien. Sin azafrán. Si, primero cruce.» → visto bueno; nombres, capilla y horarios como están; ningún azafrán
aquí; el cruce con el Salvador es el elemento siguiente (12), antes de `real_13`.

### Lo que NO es de este elemento

- La casa SIGUIENTE al norte (ladrillo, dos plantas, persiana gris de cochera; partes 2 y 3 de la misma parcela) no
  estaba en `houses` del mapa: sale la casa automática blanca de zócalo azul. Pedida a Texturas una entrada (`real_13`,
  con horneado); será el elemento siguiente.
- El cruce en sí (pavimento, mobiliario) no se ha tocado: el suelo es el del mapa.

## Elemento 12: el cruce con la Calle del Salvador (`godot/scripts/real_cruce.gd`)

Luis, 30/11/2026: «Si, primero cruce» (antes que la casa de ladrillo `real_13`). Enseñado el 30/11.
**APROBADO por Luis el 30/11/2026:** «Visto bueno», a la pregunta «¿Das el visto bueno al cruce tal como está, con las
tiras de acera?». Se quedan las tiras.

### Qué se ve en las fotos (fotosfera de febrero de 2020 en medio del cruce, `viewpoint=39.469000,-3.534440`)

- Los cuatro brazos (Calle Real al norte y al sur, Salvador al oeste y al este) son adoquín gris en el centro y
  ladrillo rojizo pegado a las casas, todo a un nivel, con una hilera de adoquín claro entre los dos. En las cuatro
  esquinas la hilera **hace curva**: el ladrillo de cada esquina es redondo (muy amplio en la noreste, más cerrado en
  las otras).
- Una tapa redonda de registro en medio del adoquín, con adoquines puestos en corona alrededor; una rejilla en el
  adoquín del brazo este; tapas de hierro en el ladrillo de la esquina noroeste (una grande y una pequeña en cada
  calle) y de la noreste (dos grandes y una pequeña); una rejilla y una tapa pequeña en el bordillo de la sureste.
- Una papelera y un poste oscuro alto en la acera norte del Salvador, delante de la casa parroquial; una papelera en
  la acera este de la Calle Real, algo al sur de la esquina. (El banco y la jardinera de más al norte, lado este, son
  del lado este: después.)

### Qué había en el juego y qué hace esto

`empedrado.gd` (no es mío, no se toca) pone ladrillo de pared a pared y adoquín en el centro con medio ancho
`clamp(clr - 1,1; 1,4; 2,3)` por nodo: en un cruce el `clr` es grande (3,8), así que el adoquín llegaba casi a las
esquinas de las casas (27 cm de acera junto a la casa parroquial) y hacía esquinas vivas. `real_cruce.gd` pone
**ladrillo ENCIMA de ese adoquín** (la misma textura, por los metros del mapa: sin costura) donde la calle real tiene
acera:

- las cuatro esquinas, redondeadas (radios: NE 2,4 m; SE, SO y NO 1,5 m), cada una con su hilera clara de 14 cm en
  curva, al lado del ladrillo y a su misma altura (no apilada);
- una tira a cada lado de cada brazo, de las casas a una calzada de adoquín de 2,8 m, hasta donde el adoquín de la
  calle ya no es más ancho que eso: Calle Real norte 32,8 m (nodo 779, pasada `real_13`), sur 5,0 m (nodo 780),
  Salvador oeste 12,4 m (nodo 454). El Salvador **este** es ancho en todo su largo (46 m): ahí la calzada solo se
  abre de 3,2 m en el cruce al ancho propio de la calle a 13 m (no es del tramo peatonal de la Calle Real);
- cada tira acaba hundiéndose en un metro hasta casi el ladrillo de la calle (misma textura: no se ve el final);
- donde no hay casa que la pare (el tramo abierto del lado este de la Calle Real, entre `real_14` y `real_16`), la
  tira llega a 5,3 m del eje: 5 cm antes del borde del ladrillo propio de la calle (5,35), para que no quede un
  borde suyo en mitad de una acera.

**Ojo con el alcance:** Luis pidió «el cruce», y esto rehace también la acera de 33 m de la Calle Real norte
(delante de la esquina blanca ya aprobada, de `real_13` y de las casas del lado este), 12 m del Salvador oeste
(delante del banco ya aprobado) y 5 m de la Calle Real sur. Es porque el adoquín llegaba a las paredes y una
esquina redonda no tenía sitio; preguntado a Luis si se quedan las tiras o se recortan a las esquinas.

Todo se lee del mapa al construir (`_read_arms`: el nodo de (-81,0; -1,7), sus cuatro brazos, `MapData.clr`; las
casas para no meter ladrillo bajo ellas). Si el mapa cambia y no lo encuentra, no se construye (`world.real_cruce`
queda en null y la prueba dice «not in this map»).

### Alturas (sobre el terreno)

Adoquín de la calle -0,5 cm y su ladrillo -1,5 (empedrado.gd). Mi ladrillo y mis hileras claras **+0,8 cm** (1,3 cm
sobre el adoquín; el escalón no llega a los 2 cm que dibuja la tinta de pantalla). Hierro sobre el ladrillo +2,1 y
sus paneles y ranuras +3,4. La tapa del centro y la rejilla del brazo este, sobre el adoquín, +0,8 y +2,1. Los
finales de tira bajan de +0,8 a -1,0. Nada es sólido y nada da sombra.

### Hierro y mobiliario

- `manhole`: tapa redonda (r 0,34) con corona de 16 adoquines en dos grises. `grates`: la del brazo este y la del
  bordillo de la esquina sureste. `covers`: 8 (NO: 2 en el Salvador y 2 en la Calle Real; NE: 3; SE: 1).
- `furniture` (por `world.extra_props`, lo hace props.gd): papelera y bolardo oscuro (el «poste») en la acera norte
  del Salvador, a 4,4 y 6,9 m de la esquina; papelera en la acera este de la Calle Real, 5,6 m al sur.
- `world.sin_muebles`: bandas sobre las cuatro esquinas (11 m alrededor del nodo).
- **Sin azafrán** (no hay rincón: es suelo de calle). No propongo ninguno.
- Son **sustitutos**: las papeleras son las verdes del pueblo (props.gd), no las oscuras de la foto, y el «poste»
  es un bolardo oscuro de banda roja (en la foto no se distingue qué es).
- La flor de azafrán que sale en alguna foto junto a la rejilla es de las públicas, que game.gd reparte al azar
  cada día: casualidad.
- Las rayas claras que cruzan el ladrillo cada 2 m (a lo largo y a lo ancho) parecen la costura de la textura `ladrillo.png` (el
  borde de su baldosa de 2 m); están en toda la calle, no son de este elemento.

### Pruebas (30/11, mapa 9fbf87b1)

- `realcruce` 4/4: se lee del mapa (N 32,8 · E 13,0 abriéndose · S 5,0 · O 12,4 m; 4 esquinas; 169 m² de ladrillo; 8
  finales; 4 hileras); cada esquina deja sitio entre su hilera y las paredes (NE 0,97 · SE 1,76 · SO 1,52 · NO
  1,24 m) y la calzada nunca es más ancha que el adoquín de la calle; hierro y mobiliario en su sitio (a 1,11 m como
  poco de donde te paras ante una puerta de la casa parroquial o del banco); se cruza andando por las dos calles,
  por la acera norte del Salvador junto a la papelera y el poste, y por el ladrillo de la esquina noreste.
- `realparroquia` 4/4 después (anda a 1,7 m de sus fachadas, por donde está la papelera).
- `zfight solo=real_cruce`: 0 exactos, 0 cercanos. Ojo: esa revisión solo mira las mallas del propio sitio, no las
  láminas de la calle de debajo; lo de debajo se comprobó con cuentas (1,3 cm) y con fotos rasantes de las cuatro
  esquinas.
- Sistemas: avisado antes de enganchar. Pasó `aceras-suelos escribe` y su prueba (12/12): «0 new, 0 gone», el
  cruce no añade nada a `aceras_suelos.json`. Motivo: bajo el ladrillo de una calle peatonal `MapData.sunk` ya da
  0 (la calle tapa las cintas de acera del mapa). `realcruce` lo comprueba en doce puntos del ladrillo: nadie baja
  (0,000 m).

### Respuestas de Luis (30/11)

«Visto bueno» al cruce tal como está, con las tiras de acera. No dijo nada de la hilera clara en los tramos
rectos ni del Salvador este: **se quedan como están** (hilera solo en las curvas; el Salvador este estrechado solo en
la boca) mientras no diga otra cosa.

## Elemento 13: la casa de ladrillo, `real_13` (`godot/scripts/real_ladrillo.gd`)

Luis, 30/11/2026: «Vamos a terminar este lado de la calle». Es la casa siguiente a la esquina blanca hacia el norte
(Catastro 4192009VJ5649S, partes 2-3: la misma parcela que la esquina blanca). Era una línea provisional de Texturas.
**Estado: APROBADA por Luis el 30/11/2026: «Visto bueno. Está cerrado. Sin azafrán.»**

### Qué se ve en las fotos (coche de Google, noviembre de 2024)

Panorámicas: `viewpoint=39.469240,-3.534360` («13 C. Real», justo delante), `39.469130,-3.534400` («14 C. Real», desde
el sur) y `39.469310,-3.534330` («16 C. Real», desde el norte). No hay foto de Luis de esta casa.

- Dos plantas de **ladrillo cara vista tostado claro** (no rojo), hasta el suelo, sin zócalo.
- Abajo, **tres cierres metálicos grises** bajados, en marcos oscuros, **anchos y apaisados** (más anchos que altos),
  cada uno más ancho que el anterior hacia el norte, entre **machones estrechos** de ladrillo (un ladrillo, ladrillo y
  medio, dos). Sin puerta de vivienda, sin rótulo, sin nada abierto.
- Arriba, **tres ventanas anchas**, cada una encima de su cierre, de carpintería oscura en tres hojas, con la persiana
  oscura a media altura en la primera y casi bajada en las otras dos; el paño entre ventana y ventana está **pintado
  de marrón**, así que las tres se leen como una banda. Alféizares claros.
- Alero: losa de hormigón clara y teja encima. Es más baja que la esquina blanca (tres plantas).
- Al norte empieza la droguería (`real_15`, de Texturas; su rótulo verde real no se copia).

### Medidas (por ángulos sobre las panorámicas; todo en constantes arriba del guion)

- Fachada: de (-78,37; -23,57) a (-76,22; -32,89), 9,57 m. **En línea con la esquina blanca y con `real_15`**, como
  dibuja el Catastro. (El mapa de la línea provisional la tenía 30 cm adelantada: el horneado le hacía crecer el solar
  hasta la línea del `o`/`u` provisional; al pasar a `["obra"]` el anillo volvió al del Catastro y la casa se movió con
  él. El `o`/`u` del mapa sigue adelantado 0,6-1,2 m: no se usa.)
- Cierres (`SHUTTERS`, desde el extremo sur): 0,24-2,60 · 3,01-5,57 · 6,05-9,13 (2,36 · 2,56 · 3,08 m de ancho;
  machones de 0,24 · 0,41 · 0,48 · 0,44); cabeza a 2,32 m del suelo de enmedio (`SH_TOP`), todas a la misma altura;
  cada pie sale de su propio suelo (la calle baja 44 cm hacia el norte a lo largo de la fachada).
- Ventanas (`WINDOWS`): 0,44-2,53 · 3,08-5,50 · 6,12-9,08; alféizar a 4,28 m, cabeza a 5,45 m; paños marrones de
  0,55 y 0,62 m entre ellas, ladrillo en los dos extremos.
- **Corregido el 30/11 antes de enseñarla** (la primera medida daba tres cierres iguales de 2,15 x 2,62 m y machones
  que crecían hasta 1,3 m: estaba mal). Los errores, para no repetirlos:
  - Desde una panorámica oblicua, la arista que se ve de un hueco NO es la del muro: de lejos se ve la jamba (una tira
    de ladrillo de 0,3 m de fondo) pegada al machón, y la chapa del cierre queda 0,2-0,3 m más adentro. El machón
    parece más ancho y el hueco más estrecho. La arista buena es la del frente del machón.
  - Lo de más de 60° respecto a la normal no se mide desde esa panorámica: cada mitad de la fachada, desde la
    panorámica que la tiene cerca («13 C. Real» para el sur, «16 C. Real» para el norte), y las dos se casan con la
    longitud del anillo (9,57 m; desde la «13» sola sale 9,52).
  - El ladrillo es una regla: soga más llaga 25,5 cm, hilada 6,5 cm. Machón norte: 1,6-1,8 sogas.
  - La altura de la cámara no se supone (había puesto 2,5 m): se mide con el pie del cierre, que se ve con
    `pitch=-12`. Salen 2,24 m, y de ahí cabeza del cierre +0,10, alféizar +2,02, cabeza de ventana +3,1, coronación
    +4,3 a +4,6 (la coronación se queda en 6,55).
- Coronación 6,55 m (`TOP`); alero de 0,5 m; cumbrera 1,17 m por debajo de la coronación de la esquina blanca.
- Cómo se midió: la «y» de la URL de Street View es el campo de visión VERTICAL (f = 225/tan(y/2) en una ventana de
  800x450); con eso el rumbo de cada arista sale del píxel, y las medidas, de la cotangente contra la normal de la
  fachada (rumbo 283). La cámara del coche pasa a solo 2,3 m de la pared.

### Cómo está hecho

- `real_13` pasa a `["obra"]` en casas_calles.gd (línea sustituida en su sitio; la vieja, en
  `real_13_antes_de_pretil.md` de las notas compartidas y en el scratchpad).
- Marco: origen en el extremo sur de la fachada, +x hacia el norte, +z hacia la calle.
- Fachada en tres `masonry`: ladrillo hasta los alféizares (con los tres huecos de los cierres), la banda de las
  ventanas (marrón entre ellas, ladrillo en los dos extremos; así las jambas salen marrones) y ladrillo encima.
- Cierre: umbral de hormigón de 4 cm, marco oscuro, lamas grises, barra de abajo con su cerradura.
- Resto del anillo: paredes lisas de revoco (`ring_walls`), postes en las esquinas entrantes, azotea plana detrás.
- Tejado: una crujía de teja a lo largo de la fachada; al sur muere contra la pared más alta de la esquina blanca, al
  norte va a cuatro aguas (sin hastiales: Luis, 30/11). Una mejilla bajo el alero sur para que no se vea por debajo.
- Sólido: el prisma de su anillo. Sin suelo propio, sin luces, sin personajes, sin mobiliario.

### Lectura mía, confirmada por Luis el 30/11 («Está cerrado»)

- Tres locales cerrados sin rótulo: **no es un negocio**, así que no tiene nombre ni horario ni se entra.
- Azafrán: **ninguno** (Luis, 30/11: «Sin azafrán»).

### Pruebas (30/11, mapa con Santa Teresa, la Alegría y el Panzano ya horneadas)

- `realladrillo` 3/3 (20:21, con los anchos corregidos): hecha a mano y su casa en `["obra"]`, 179 piezas, 3 cierres y
  3 ventanas, el anillo del mapa conserva los dos extremos de la fachada; cada cierre arranca 3 cm sobre su suelo (la
  calle baja 0,44 m a lo largo de la fachada), la fachada en línea con la esquina blanca (0,00 m) y la cumbrera 1,19 m
  por debajo de su coronación; se pasa por la calle por delante y la casa para al que va contra cada cierre.
  (En ese registro salen errores de guion de casas.gd, `_mat`/`_tool`/`build`: son de una casa de `_from_spec`, no de
  esta; Sistemas y Texturas lo están mirando.)
- `zfight solo=real_ladrillo` (20:23, con los anchos corregidos): 0 exactos, 0 cercanos.
- Sistemas: `cache_casas_check.py` OK con `real_13` como obra (3584 mallas, 4145 casas, 0 sin resolver).
- Texturas: avisado; de `real_13` no cuelga nada suyo.
- Fotos: `guion/fotos/calle_real/ladrillo_13_hoja.jpg` (antes y ahora con la misma cámara, de frente, ventanas,
  cierres, desde el norte, umbral y acera), rehecha a las 20:26 con los anchos corregidos.
- El cruce (`real_cruce.gd`) lee el anillo de esta casa: al volver el anillo al del Catastro pone unos 0,3 m más de
  ladrillo delante de ella; los «169 m²» de su prueba pueden haber cambiado (no he repetido `realcruce`; en la foto
  «umbral y acera» el suelo llega a la pared).

### Retoques tras verla en el juego

- El ladrillo salía naranja: tono `Color(1.18, 1.25, 1.33)` sobre `brick_wall_003` (subir el azul quita el naranja).
- El umbral salía de ladrillo (la jamba de abajo del hueco): ahora cada hueco baja hasta el pie del muro y lo rellena
  un bloque de hormigón hasta la calle.
- Anchos y alturas (ver «Medidas»): cierres apaisados y machones estrechos, ventanas con sus propias medidas
  (`WINDOWS`) y en tres hojas, persianas a 0,55 · 0,75 · 0,88.

### Archivos

- `godot/scripts/real_ladrillo.gd`; world.gd (`RealLadrilloS`, `real_ladrillo`, `_build_real_ladrillo`); selftest.gd
  (`_real_ladrillo_checks`, modo `--realladrillo`).
- Scratchpad `real/`: `real_ladrillo_v1.gd`, `_v2.gd`, `prueba_ladrillo.gd.txt`, `enganche_ladrillo.py` (`quita`
  desengancha y devuelve la línea vieja), `r13_antes.jpg` (la casa provisional, seis vistas).

## Elemento 14: la droguería «Garra», `real_15` (`godot/scripts/real_garra.gd` y `real_garra_dentro.gd`)

Luis, 30/11/2026: «Vamos ahora con la droguería que la llamaremos Garra» y, ya en marcha, «Que se pueda entrar.
Tiene foto 360 del interior». **El nombre real de la tienda no se usa nunca** (ni su rotulación).

**Estado: APROBADA por Luis el 30/11/2026**, con su rótulo, su horario, su interior (mostrador y carteles incluidos)
y el azafrán. A mis seis preguntas (visto bueno, rótulo, horario, carteles y mostrador, azafrán, dependienta o venta)
respondió: «1. Si 2. Si 3. Si 4. Si 5 si 6. Una dependienta con gafas y bata blanca. Que se llame Lucía Garra. Que te venda utensilios de droguería como si fuese dependienta militar de una tienda de armas.»
**La dependienta Lucía Garra y su venta son de Sistemas** (avisado el 30/11 con esas palabras; le he ofrecido
construir en el decorado el expositor que necesite cuando sepa qué artículos vende).
**Lucía Garra, hecha por Sistemas el 30/11** (`lucia.gd`, prueba `lucia` 4/4): tras el mostrador (`clerk_spot`) con la
tienda abierta, de paseo por `paseos.gd` con ella cerrada; en Golismeo siempre. Sin venta todavía (Luis: los objetos se
meterán según vayan saliendo); diez charlas en tono de armería, fila de Agenda y ficha en relaciones, de Sistemas.

### Qué es (Street View de noviembre de 2024 y la foto 360 del interior, de julio de 2022)

- Casa de dos plantas entre la de ladrillo (`real_13`, al sur) y la alta de piedra y ladrillo (`real_17`, al norte).
  Fachada de 6,16 m, de (-76,22; -32,89) a (-75,30; -38,98).
- Abajo: dos machones chapados en piedra clara en los extremos; entre ellos, un escaparate a la calle a cada lado,
  sobre zócalo de la misma piedra, y en medio un **hueco** de 3,2 m de ancho y 1,6 de fondo, acristalado por los dos
  lados, con **cuatro puertas de cristal** en marcos blancos al fondo. Suelo marrón pulido.
- Un **toldo** beis sobre todo el frente; encima, un **rótulo verde** largo con letras blancas; entre los dos balcones,
  una **banderola** verde perpendicular a la pared (nombre arriba, y en vertical PERFUMERÍA por una cara y DROGUERÍA
  por la otra, en amarillo pálido).
- Arriba: revoco ocre, dos balconeras blancas con recercado de orejas y clave, balcones bajos de hierro negro,
  cornisa con dentículos y teja. El tejado va a cuatro aguas por el sur y muere contra la casa alta por el norte
  (sin hastiales).
- Dentro (foto 360): autoservicio mucho mayor que la fachada. Suelo de baldosa gris clara, paredes amarillo pálido,
  estantería crema todo alrededor bajo una **banda verde oscuro** con género encima, tiras amarillas de precios,
  góndolas bajas en el centro con pilas de botes en las cabeceras, un **lucernario** (pozo en el techo con una banda
  de ventanas) con dos lámparas colgantes, **dos columnas** redondas chapadas, carteles amarillos colgados con el
  nombre de la sección («PRODUCTOS LIMPIEZA») y, hacia la entrada, la perfumería con mueble negro.

### Cómo está hecho

- `real_garra.gd` (kit `obra.gd`), sobre su casa del mapa; `real_15` pasa a `["obra"]` en `casas_calles.gd` (la línea
  vieja de Texturas, en las notas compartidas: `real_15_antes_de_pretil.md`).
- **El hueco se mira, no se pisa.** `world.gd` pone un muro de colisión por el contorno de cada manzana
  (`MapData.outlines`, horneado) y ese contorno pasa por la línea de fachada: abrirlo exigiría tocar el horneado.
  Como el del banco (`_hueco`). Sólidos: el anillo entero.
- Se entra por la **flecha verde** delante de la boca (`entradas.gd`, bloque insertado en `shops()`): `door` está a
  0,6 m de la fachada y la flecha queda un paso más afuera, fuera del toldo. Sistemas ha puesto `set_garra` en
  `loc.gd` y su entrada en `SET_WORDS`.
- El suelo del hueco cae con la calle (0,31 m de un extremo al otro de la boca: el relieve del juego va x2,5); cada
  zócalo arranca de su suelo. El real es llano con dos peldaños en su lado norte.
- Tras las puertas, un cuarto somero (0,9 m) con la banda verde y baldas de género: lo que se ve de la tienda desde
  la calle. Se atenúa al cerrar (material `interior`).
- **Horario (mío, confirmado por Luis el 30/11):** L-V 9:30-14:00 y 17:00-20:30, S 9:30-14:00, D cerrado (la ficha real solo deja ver
  que abre a las 9:30). Abierto: toldo fuera, tienda encendida, cartel ABIERTO. Cerrado: toldo recogido en su cofre,
  tienda a oscuras, CERRADO. En Modo Golismeo, siempre abierta.
- Rótulos (lectura mía, confirmada por Luis el 30/11): «Droguería GARRA Perfumería» en el largo; banderola con GARRA y
  PERFUMERÍA / DROGUERÍA en vertical.
- Medidas (`const` del guion): machones 0,48 y 0,55; boca 1,35-4,55; cabeza del escaparate 2,55; toldo de 2,98 a
  2,62 con 1,25 de vuelo (su borde más bajo queda 2,12 m sobre el punto más alto de la calle); rótulo 3,08-3,70;
  suelo de balcones 4,25; cabeza de balconeras 6,05; coronación 7,10 (queda 0,20 m por debajo de la coronación de la
  casa de ladrillo en el mundo: la calle baja).
- `real_garra_dentro.gd`: decorado aparte en (2150, 200), a 206 m de cualquier calle y 450 m del decorado más cercano
  (elegido con un barrido del mapa: calles, árboles, campos y los demás `INSIDE`). 12 x 13 m, techo a 3 m, lucernario
  de 4 x 4 m que sube 1,9 m. Mostrador con caja junto a la puerta, a la derecha según entras, y detrás, en la pared
  de la fachada, el mueble de la perfumería (**la posición del mostrador es lectura mía**: la foto no lo enseña).
  12 tramos de estantería, unas 2200 cosas en las baldas (cajas y botes lisos, sin marca). Carteles: «PRODUCTOS
  LIMPIEZA» (el real), «HOGAR Y MENAJE», «HIGIENE PERSONAL» y «PERFUMERÍA» (míos).
  Deja `clerk_spot`/`clerk_h` (tras el mostrador) y `client_spot`/`client_h`. **Sin figura y sin venta** (personajes
  y sistemas son de Luis y de Sistemas).
- Azafrán: **puesto** (sí de Luis, 30/11). Flor escondida `"id": "garra"` en `game.flowers`, encima de la banda verde,
  en el rincón del fondo a la izquierda, entre dos cajas de género (`_saffron`, `saffron_spot`); `_keep` deja libre
  ese extremo del remate sin cambiar el resto del género. Se coge al pasar por debajo (a 0,82 m andando).
  Foto: `guion/fotos/calle_real/garra_14_azafran.jpg`.

### Pruebas (30/11)

- `realgarra` 8/8 (22:33, con el azafrán; 7/7 a las 22:13): hecha a mano y su casa en `["obra"]`, 408 piezas; en la calle y unida a la casa de
  ladrillo; la fachada para al que va contra ella en cinco sitios, el hueco también, y el sitio de la flecha se
  alcanza; horario y toldo, y `dentro.open` con él; el interior es un decorado aparte, cerrado, con suelo a nivel y
  con flecha; dentro se anda de la puerta al mostrador y el mostrador para; y **por la flecha, con `apartes.gd`
  encendido como en el juego**: desde la calle el interior está oculto, en la flecha Acción te mete, el decorado
  aparece con su suelo (0,000 m) y sus paredes, y la flecha de dentro te saca delante de la boca.
  (A las 21:29 falló una vez «suelo a nivel»: coincidió con el `apartes.gd` nuevo de Sistemas, que oculta los
  interiores cuando estás fuera; apagado en el self-test, a las 22:01 da 0,000 m.)
- `zfight solo=real_garra` (escanea los dos guiones): 0 exactos. Antes de los retoques, 1,43 m2 exactos: paneles
  «interior» a ras de postes y techo, forjado del balcón a ras del recercado, suelos de escaparate a ras del zócalo.
- Fotos: `guion/fotos/calle_real/garra_14_hoja.jpg` (antes y ahora con la misma cámara, de cerca, el hueco, desde
  el sur, cerrada de noche) y `garra_14_dentro_hoja.jpg` (seis vistas del interior).
- Texturas: avisada; de `real_15` no cuelga nada suyo; horneó tres veces después y el anillo no se movió.
  Sistemas: avisado (obra, flecha, `set_garra`); su `cache_casas_check.py` con `real_15` como obra: **CACHE CASAS OK** (22:20; 3613 mallas, 4180 casas). El decorado no pide `aceras-suelos escribe`.

### Cabos sueltos de antes (no son de este elemento)

- La rendija de `ring_walls` en `real_gris.gd`, sin mirar.
- `realcruce` no se ha vuelto a pasar desde que el anillo de `real_13` se movió hacia atrás.

### Lecciones

- Un entrante en una fachada no se puede pisar sin rehornear: el muro de manzana va por el contorno. Mirarlo antes
  de prometer un hueco transitable.
- La foto 360 de Google tarda unos 30 s en afinarse en el panel; antes sale borrosa. Leerla con `fov` de 45.
- Las cámaras de `vistas=` van a `MapData.height` + h, no al suelo del decorado: para un interior hay que sumar
  `level - height` (se saca del `relief` de map.json; ver `real/vistas_dentro.txt` del borrador).
- En un heredoc de Git Bash, `\\` se queda en una sola barra: un `\\n` dentro del texto de un parche acabó como salto de
  línea real en un `.gd` (cadena partida, error de análisis durante un minuto). Los parches con barras, con Write.
- La auditoría de z-fighting cuenta también caras coplanares que se dan la espalda: separar siempre 12 mm.

### Archivos

- `godot/scripts/real_garra.gd`, `godot/scripts/real_garra_dentro.gd`.
- Inserciones: `world.gd` (`RealGarraS`, `real_garra`, `_build_real_garra`, paso de la lista), `selftest.gd`
  (`_real_garra_checks`, modo `--realgarra`), `entradas.gd` (`shops()`), `casas_calles.gd` (línea de `real_15`).

## Elemento 15: la casa alta del portón, `real_17` (`godot/scripts/real_porton.gd`)

**Estado: APROBADA por Luis el 30/11/2026.** A mis cinco preguntas (visto bueno, azulejo, balcones, rampa, azafrán)
respondió: «1. Visto bueno. 2. Trata de reproducir la imagen de la virgen que hay, adjunto foto. 3. Vale así. 4. así está bien. 5. Sin azafrán»
Queda: balcones como están, rampa como está (solo dibujada), **sin azafrán**, y el azulejo rehecho según su foto.

### Qué es (Street View de noviembre de 2024, borroso en el panel: vale para la composición, no para el detalle)

- Casa de tres plantas (Catastro: 1969) entre la droguería «Garra» (`real_15`, al sur) y la casa de esquina con la
  Palma (`real_19`, al norte). Fachada de 7,30 m, de (-75,30; -38,98) a (-74,34; -46,22). Más alta que sus dos vecinas.
- Abajo: lajas irregulares de arenisca con llaga ancha y clara. Al sur, una puerta estrecha con cortina lisa verde
  oliva; hacia el norte, un portón ancho de hierro negro y cristal esmerilado, de cuatro hojas dibujadas en
  rectángulos. Encima, una repisa de hormigón claro de lado a lado.
- Arriba, dos plantas de ladrillo fino y pálido, de llaga horizontal rehundida, en dos partes:
  - al norte, una **torre** de ladrillo en la línea de fachada, con una ventana por planta (persiana blanca, una
    barandilla baja de hierro negro sobre una repisa de ladrillo delante del pie) y, entre las dos, un **azulejo** en su marco de ladrillo, con un farol encima;
  - al sur, la pared retranqueada 0,30 m y un **balcón corrido** por planta, con barandilla de hierro y una
    balconera con persiana blanca; una losa de hormigón hace de visera sobre el de arriba.
- Teja encima, a cuatro aguas (sin hastiales); las medianeras lisas asoman sobre los vecinos.

### Cómo está hecho

- `real_porton.gd` (kit `obra.gd`), con el molde de la casa de ladrillo (`real_ladrillo.gd`); `real_17` pasa a
  `["obra"]` en `casas_calles.gd` (la línea vieja de Texturas, en las notas compartidas: `real_17_antes_de_pretil.md`).
- La calle cae 0,54 m a lo largo del frente (relieve del juego x2,5). La puerta y el portón arrancan cada uno de su
  suelo: la puerta, un escalón de 0,10 m; el portón, umbral a ras del punto más alto y una **rampa** de 0,5 m hasta
  la calle (solo dibujada: sin colisión ni deck). Las cabezas van a nivel (2,62 y 2,75).
- Medidas (`const`): puerta 0,95-2,05; portón 3,20-6,35; repisa a 3,15 (queda 2,92 m sobre la calle en su punto más
  alto); la torre empieza en x = 4,20; plantas a 3,40 y 6,25; balcones con 0,75 de vuelo y barandilla de 0,95;
  ventanas de la torre 1,70 x 1,60 con barandilla de 0,45 sobre repisa de 0,14 de vuelo; coronación 9,30 (0,77 m por encima de la cumbrera de
  «Garra», cuyo tejado muere contra esta pared).
- El **azulejo** (Luis, con una foto suya: «Trata de reproducir la imagen de la virgen que hay»): nueve baldosas
  pintadas, 0,70 x 0,70 m, con nuestro propio dibujo de lo que enseña la foto: la Virgen de manto azul en una gloria
  dorada entre nubes, un pastor arrodillado con su cayado, su perro y sus ovejas, una iglesia en un cerro, y cenefa
  azul y amarilla. Lo pinta `tools/calle_real/azulejo.py` (formas planas con PIL, sin foto dentro) en
  `godot/assets/calle_real/azulejo_porton.png` (512 x 512); `real_porton.gd` lo carga con `Parts.texture`.
  Alrededor, un margen de barro liso y un **marco de ladrillo con dientes** por los cuatro lados (el mismo ladrillo de la pared); encima, un
  **farol de hierro** colgado de su brazo (no da luz). La foto de Luis se queda fuera del proyecto.
- Las **barandillas de las ventanas de la torre** (Luis, 30/11, con una captura nítida de la casa y las dos
  rodeadas en rojo: «De la ventana, también son negras sus barandillas»): fuera la celosía blanca y azul que leí del Street View
  borroso. Cada ventana lleva una repisa del ladrillo de la pared sobre una fila de dientes y, de pie en su borde,
  una barandilla de pletina negra de 0,45 m dibujada en rectángulos (uno alto, uno corto enlazado a media altura, y
  así seguido), con sus retornos a la pared. `_ventana` en `real_porton.gd` (`WRAIL`, `LEDGE`).
- **Ajustada a esa captura (Luis, 1/12: «Si, ajustala»):**
  - el bajo, de **lajas** de arenisca (antes mampostería) y las plantas altas de **ladrillo fino y pálido** con la
    llaga horizontal rehundida (antes naranja y gordo). Ninguna textura de la biblioteca se parecía: las pinta
    `tools/calle_real/texturas_porton.py` (numpy + PIL) en `godot/assets/calle_real/lajas_porton.png` (2,0 m),
    `ladrillo_porton.png` (0,72 m: 3 ladrillos x 12 hiladas) y `sardinel_porton.png`. En `real_porton.gd`,
    `_painted(path, metres)` hace el material (triplanar local como `Tex.mat`, con mipmaps generados al cargar);
  - una hilada a **sardinel** al pie de la torre, sobre la repisa (`_sardinel`: caja + quad con sus UV);
  - el **portón** dibujado en rectángulos: en cada hoja, dos rectángulos altos de pletina, uno más arriba que el
    otro, enlazados abajo (fuera los rombos y los barrotes); el panel de hierro del pie baja a 0,30 m;
  - la **cortina** de la puerta, lisa, verde oliva;
  - una **cenefa de rectángulos** bajo el pasamanos de los dos balcones;
  - un **toldo recogido** sobre cada balcón (`_toldo`: rollo y faldón a rayas crema y tostado, con ondas).
  - **Sin hacer:** los sardineles sobre las ventanas (no caben: entre la ventana de abajo y la de arriba están
    el azulejo, su marco y el farol); los machones de ladrillo del borde sur de los balcones; el portón sigue de
    cuatro hojas iguales (en la captura parecen cinco paños desiguales, no lo distingo bien).
- Materiales: texturas propias pintadas por código (arriba); la medianera, `painted_plaster_wall`.
- Es una casa, no un negocio: sin rótulo, sin nombre, sin horario, sin interior, sin flecha. Sólidos: el anillo entero.
- **Lecturas mías, no comprobadas** (Street View borroso): la pared de los balcones retranqueada 0,30 m con las losas
  voladas 0,75 m (desde el norte parecían terrazas metidas, desde el sur balcones volados); la cortina de la puerta
  (lo que leía la línea de Texturas); y el tejado de teja a cuatro aguas.
- La **rampa** del portón es solo dibujo: llega a unos 0,3 m de alto en su extremo norte y quien pase pegado al portón
  mete los pies en ella. **Luis, 30/11: «así está bien»: se queda como está.**
  Sistemas (por los pies) prefiere: 1) umbral con escalón metido en el hueco, sin pisar la acera; 2) si Luis quiere
  rampa, con un deck en pendiente y aviso para `aceras-suelos`; 3) acortarla no arregla nada. Manda lo que diga Luis.
- Azafrán: **no** (Luis, 30/11: «Sin azafrán»).
- El tejado se ha dejado de teja a cuatro aguas como lo tenía Texturas: la vista de satélite sale negra en el panel
  y desde la calle no se ve.

### Pruebas (30/11)

- `realporton` tras ajustarla a la captura: REALPORTON OK, 3 de 3 (1/12, 00:15)
- `zfight solo=real_porton` tras ajustarla: 0 exactos, 0,00 m2 cercanos (1/12, 00:17)
- Fotos del ajuste (antes y ahora con la misma cámara): `guion/fotos/calle_real/porton_15_captura.jpg`.
- `realporton` con las barandillas negras: REALPORTON OK, 3 de 3 (30/11, 23:45)
- `zfight solo=real_porton` con las barandillas negras: 0 exactos, 0,00 m2 cercanos (30/11, 23:47)
- Fotos de las barandillas: `guion/fotos/calle_real/porton_15_barandilla.jpg`.
- `realporton` tras el azulejo nuevo: REALPORTON OK, 3 de 3 (30/11, 23:26; y otra vez a las 23:36 con el marco ya de ladrillo)
- `zfight solo=real_porton` tras el azulejo nuevo: 0 exactos, 0,00 m2 cercanos (30/11, 23:27)
- Antes, `realporton`: 3/3 a las 22:52 (hecha a mano y su casa en `["obra"]`, 423 piezas; en la calle, unida a «Garra» a 0,00 m y 0,77 m por encima de su cumbrera, repisa a 2,92 m; la fachada para en cinco sitios y se pasa andando por delante, junto a la rampa). Después se agrandaron las ventanas de la torre y se rehízo el azulejo por capas; tras ese retoque solo se pasó `zfight` (0 errores de script).
- `zfight solo=real_porton`: 0 exactos y 0,00 m2 cercanos a las 22:59 (antes del retoque, 1,07 m2 exactos: los alféizares a ras del pie de su hueco, y tapas de cajas a ras de la azotea).
- Fotos del azulejo nuevo: `guion/fotos/calle_real/porton_15_azulejo.jpg` (la hoja de abajo enseña el azulejo viejo).
- Fotos: `guion/fotos/calle_real/porton_15_hoja.jpg` (antes y ahora con la misma cámara, desde el sur y el norte,
  de cerca, hacia arriba, el azulejo, desde lo alto).
- Texturas: avisada, adelante («Nada mío depende de él»); horneó la Pinta dos veces después y el anillo no se movió.
  Sistemas: su `cache_casas_check.py` con `real_17` como obra da **OK** (3634 mallas, 4198 casas).

### Archivos

- `godot/scripts/real_porton.gd`, `tools/calle_real/azulejo.py`, `tools/calle_real/texturas_porton.py`,
  `godot/assets/calle_real/` (`azulejo_porton.png`, `lajas_porton.png`, `ladrillo_porton.png`, `sardinel_porton.png`).
- Inserciones: `world.gd` (`RealPortonS`, `real_porton`, `_build_real_porton`, paso de la lista), `selftest.gd`
  (`_real_porton_checks`, modo `--realporton`), `casas_calles.gd` (línea de `real_17`).

## Elemento 16: la casa de la esquina con la Palma, `real_19` (`godot/scripts/real_palma.gd`)

**Estado: APROBADA por Luis el 1/12/2026.** Es la última del lado oeste. A mis cinco preguntas (visto bueno, ventanas
bajas de la Palma, azafrán, macetón, la casa del portón ajustada) respondió: «1. Visto bueno. 2. Así está bien. 3. Sin azafrán. 4. Si, los Macetónes deberían estar en la calle, que se puedan atropeyar como los contenedores. 5. Así perfecto.»
Queda: ventanas de la Palma como están, **sin azafrán**, y los macetones como mobiliario de calle que se pueda
atropellar, igual que los contenedores (hace falta un tipo nuevo en `props.gd`, que es de Sistemas: pedido).
La casa del portón ajustada a su captura (elemento 15) también queda aprobada: «Así perfecto».

### Qué es (seis capturas de Street View de noviembre de 2024 que mandó Luis el 1/12; se quedan fuera del proyecto)

- Dos plantas bajo azotea: revoco color arena despiezado en paneles entre bandas claras y lisas, zócalo de cemento
  gris, cornisa moldurada corrida y peto encima.
- Tres frentes: Calle Real (dos ventanas con reja abajo, dos con persiana y barandilla baja arriba), un chaflán corto
  y Calle de la Palma (lo mismo, dos y dos).
- En el chaflán, el portón de dos hojas de madera oscura labrada, con llamadores y tiradores de latón y un montante
  con reja; encima, un mirador cerrado que vuela sobre su losa, más ancho que el chaflán, con ventana y barandilla
  de hexágonos al frente y una ventanita estrecha con su barandilla en cada costado; sobre cada esquina del
  mirador, un machón con pináculo, y otros dos machones con pináculo en los dos extremos del peto (junto a la
  casa del portón y junto al estanco). Las persianas son beis claro; la del mirador, rosada.
- Es una casa, no un negocio: sin rótulo, sin horario, sin número. No se entra. Sin personajes. Sin luces.

### Cómo está hecho

- Marco: origen en `PA` (el extremo norte de la casa del portón), +x a lo largo del frente de la Calle Real, +z
  hacia fuera. `level` = la calle delante del chaflán + 0,12 (el umbral del portón, un escalón sobre ella).
- **La calle cae 1,33 m alrededor de la casa** (relieve del juego): el zócalo tiene la coronación a nivel (0,70) y
  por eso queda bajo en el extremo sur de la Calle Real (0,21 m) y alto al final de la Palma (1,5 m).
- Paredes: `masonry` con `main` = banda clara y `other` = revoco arena; los paneles los da `_despiece` (corta en los
  bordes de lo que se deja liso -huecos crecidos 0,16, banda de forjado, cornisa- y parte los tramos de más de
  1,0 m de ancho o 1,15 m de alto; cada celda se encoge 0,035, así que las bandas miden 0,07).
  Los dos materiales son `painted_plaster_wall` teñido (probé `white_rough_plaster` para el arena: manchaba).
- **Lección: `masonry` con muchos paneles deja poros.** Une cada fila en tramos propios, así que dos filas
  vecinas no comparten vértices y en cada esquina de panel se ve un punto de cielo (la pared es hueca). `zfight`
  no lo ve. Arreglo en `_muro`: una segunda pared lisa 14 mm detrás (`masonry` sin paneles en un marco
  desplazado, con los huecos crecidos 2 cm para que sus jambas no coincidan con las de delante).
  La línea de puntos que queda sobre la banda de forjado es del trazo de contorno del juego, no un poro.
- Molduras que doblan las esquinas a inglete: `_fuera` (línea desplazada) y `_franja` (tira con cara, tapa, fondo
  y testas): zócalo (roto en el portón), banda de forjado (en el mirador es el canto de su losa, con un labio más
  grueso), cornisa en dos escalones, albardilla del peto y su trasdós.
- Mirador: frente paralelo al chaflán, 0,70 m fuera y 0,25 m más ancho por cada lado; costados perpendiculares
  hasta las dos paredes (`_p1`, `_p2`). No lleva sólido (está por encima de las cabezas: 3,27 m libres).
- Ventanas: `_hueco` (cristal, carpintería, persiana con lamas anchas), `_reja` (alféizar rojo fino y `grille`),
  `_balconcillo` (alféizar moldurado sobre ménsula, más ancho que la ventana, y `_baranda` de hexágonos altos
  entre barrotes, que es como se leen los óvalos de las capturas; las ventanitas del mirador, barrotes bajo una
  cenefa de cuadritos).
- Portón: `_porton` (escalón de piedra, marco, dos hojas con cuatro cuarterones cada una, latón, montante con
  reja ante cristal oscuro).
- Arriba: tapa plana a la altura de la cornisa sobre todo el anillo y, tras el peto, un faldón bajo de teja a lo
  largo de los tres frentes (su cumbrera queda bajo la albardilla: desde la calle no se ve). **Lectura mía**: en
  ninguna captura se ve qué hay detrás del peto.
- Medianeras: `ring_walls` sobre el anillo entero, con postes en las esquinas entrantes. Sólidos: prismas convexos
  del anillo, de -2 al peto.
- Materiales propios: ninguno nuevo (todo de la biblioteca o colores planos).

### Sin hacer o dudoso

- El lado de la Palma queda resuelto con las capturas: dos lo tienen tapado por una furgoneta y las otras dos lo
  enseñan. Son dos ventanas con reja abajo y dos con barandilla arriba, un machón en medio del peto y otro con
  pináculo al final. El frente real mide unos 7,3 m y el del juego 9,7: las ventanas van repartidas en
  proporción (a 3,4 y 7,2 m del chaflán).
- **Las ventanas bajas de la Palma quedan altas** (alféizar a 1,49 y 1,73 m de su acera) porque el suelo de la
  casa es uno y la calle cae: dicho a Luis, por si las quiere escalonadas.
- Entre esta casa y el estanco (`palma_1`, de Texturas) hay una rendija por la que se ve el cielo: ya estaba
  antes (se ve igual en las fotos de antes). No es mía; avisado a Texturas.
- La placa del número (no hay números en el juego), la placa del nombre de la calle, las señales y el espejo
  (los que ya había en esa esquina siguen ahí: no son míos).
- **El macetón** (Luis, 1/12: «los Macetónes deberían estar en la calle, que se puedan atropeyar como los
  contenedores»): Sistemas hizo el tipo `"maceton"` en `props.gd` (variantes 0 y 1) y `real_palma.gd` lo pone con
  `W.extra_props.append(["maceton", spot(4.15, 1.0), 0.0, 0])`: a 1 m de la fachada de la Calle Real, entre sus
  dos ventanas, donde está en la captura. Solo tengo prueba de ese; más, donde Luis diga.
  `realpalma` tras ponerlo: REALPALMA OK, 3 de 3, 0 SCRIPT ERROR (1/12, 01:46)
- Azafrán: Luis dijo que no («Sin azafrán»).

### Pruebas (1/12)

- `realpalma`: REALPALMA OK, 3 de 3, 0 SCRIPT ERROR (1/12, 01:02)
- `zfight solo=real_palma`: 0 exactos, 0 cercanos (1/12, 01:05)
- Fotos (antes / ahora / detalles): `guion/fotos/calle_real/esquina_palma_16.jpg`.
- Texturas y Sistemas dieron el adelante antes de enganchar; avisados al enganchar. `cache_casas_check.py`
  (Sistemas, 1/12, repetido con todo quieto, 01:09-01:12): OK con `real_19` en obra.

### Archivos

- `godot/scripts/real_palma.gd`; enganche en `world.gd` (`RealPalmaS`, `real_palma`, `_build_real_palma`),
  `casas_calles.gd` (`real_19` -> `["obra"]`; la línea vieja, en las notas compartidas,
  `real_19_antes_de_pretil.md`) y `selftest.gd` (`_real_palma_checks`, modo `--realpalma`).

## El estanco de la Palma, `palma_1` (`godot/scripts/palma_estanco.gd`)

**Estado: la fachada, APROBADA por Luis el 1/12/2026:** «Visto bueno así está bien, tan solo necesita la flecha y el interior, que vendan tabaco. NPC: La Estanquera, mediana edad, rubia rizada. Comentarios genéricos de dependienta de estanco de momento. Foto de Tomasa Malvora tachada (prohibido su paso) en la pared, que se vea bien.»
Mi lectura de «así está bien» (no contestó una por una a mis ocho preguntas): quedan como están el horario, el
tejado a cuatro aguas, sin farola y la franja bajo el vuelo sin tocar; el azafrán no tuvo un sí, así que no se
pone. Lo que pide de más: flecha e interior (míos), la venta de tabaco y «La Estanquera» (de Sistemas) y la foto
tachada de Tomasa Malvora en la pared (mía, dentro del decorado). No es de la Calle Real: es la casa siguiente a
la de la esquina, ya en la Calle de la Palma. Luis lo pidió antes de pasar al lado este: «Antes de seguir con el otro lado de la calle real me gustaría tratar el Estanco (calle Palma 1), ya que la que tenemos actualmente no está muy bien.»
Y al verlo en marcha: «En vez de "TABACOS" que ponga "ESTANCO"» (hecho: tablero y banderín dicen ESTANCO).

### Qué es (tres capturas de Street View que mandó Luis el 1/12; se quedan fuera del proyecto)

- Tres plantas de revoco blanco. **La planta baja está en línea con la pared de la casa de la esquina** y las dos
  de arriba vuelan 0,59 m sobre la acera, salvo una tira de 0,6 m en cada extremo. El borde «de fachada» que da el
  mapa (7,01 m) es ese vuelo, no la planta baja: la línea vieja de Texturas levantaba solo ese borde desde el suelo,
  y por eso quedaba adelantada y con una rendija junto a `real_19`.
- Arriba: dos ventanas anchas por planta, carpintería de madera ocre y persianas enrollables (las del primero
  bajadas, las del segundo a medias); el alero de teja corre por lo alto del vuelo.
- Abajo, a la izquierda (3,85 m): aplacado de piedra crema, la puerta de la tienda con su cortina de canutillos y
  su montante, el escaparate, contraventanas de lamas de madera (plegadas a los lados cuando abre, cruzadas sobre
  los dos huecos cuando cierra), un tablero marrón con ESTANCO encima y un banderín en el extremo de la casa de la
  esquina. A la derecha, pared blanca: dos aparatos de aire bajo el vuelo, una rejilla, la puerta de la casa (madera
  con clavos y montante), una caja de contador. Otro aparato en la tira izquierda, arriba.
- **Negocio con horario** (`HOURS`, mío; Luis lo vio y dijo «así está bien»): lunes a viernes 9:00–14:00 y 17:00–20:30, sábados
  9:00–14:00, domingos cerrado. Lo enseña con las contraventanas (`set_open`, `_process` como la droguería).
  Siempre abierto en Modo Golismeo. Sin luces en la fachada. **Se entra** por la flecha verde ante la puerta de la
  tienda (ver «El interior» más abajo).

### Cómo está hecho

- Marco: origen en `PA` (= el `PD` de `real_palma.gd`), +x por la línea de la planta baja hasta `PE`, +z hacia la
  calle. `level` = la calle + 0,12. La calle ahí es llana.
- El contorno de la planta baja es el anillo del mapa menos las dos esquinas del vuelo (`JA`, `JB`); el vuelo se
  mide del propio anillo (`_j0`, `_j1`, `jet_out`). `fits` comprueba que el anillo sigue teniendo los seis puntos
  (`PA`, `PE`, `JA`, `JB`, `NA`, `NB`): si un horneado los mueve, la prueba lo dice. Texturas lo sabe y no le pasa
  `alinea.py` a `palma_1`.
- Piedra: `masonry` con las losas como paneles (hiladas de 0,61 a matajunta, juntas de 12 mm) y la pared lisa de
  detrás contra los poros (`_pared`, la lección del elemento 16).
- Los dos aspectos de la tienda son dos nodos hijos (`_abierto`, `_cerrado`) hechos tras `_commit()` con
  `_aparte`; el escaparate lleva un material propio que se enciende al abrir.
- Rótulos: la palabra con `_text` y una marca mía (un rombo marrón sobre un cuadrado dorado: una hoja). **No es el
  logotipo real de los estancos.**
- Tejado: un faldón de teja a cuatro aguas con el alero sobre el vuelo y, detrás, tapa plana. **Lectura mía**: en
  las capturas la medianera del lado de la casa de la esquina sube en pendiente con su teja; la regla de Luis del
  30/11 (sin hastiales en pendiente si no los pide) lo deja para que lo pida. Preguntado.
- Medianeras con `ring_walls` y postes en las esquinas entrantes; sólidos: prismas convexos del contorno de la planta
  baja (sin las esquinas que caen en línea recta, que estorban al partir en convexos).

### Lo que NO cambia: la franja bajo el vuelo sigue sin pisarse

`world.gd` levanta al principio (`_buildings`) un muro de colisión alrededor de cada manzana con los contornos
horneados (`MapData.outlines`), y el de esta manzana sigue la línea del vuelo. Un lugar hecho a mano no puede liberar
suelo dentro de su anillo: se construye después. La colisión no cambia, **pero lo que se ve sí**: antes uno se
paraba contra una pared que se veía (la casa vieja estaba levantada en esa línea); ahora se para en el aire, bajo
el vuelo, a 0,64 m de la pared de la planta baja y de sus dos puertas. Liberar esa franja pide hornear de nuevo el
contorno de la manzana (`tools/bake_godot.py`, «collision: outline of every block»). Preguntado a Luis; dicho a
Sistemas y a Texturas; sin hacer.

### El interior (`godot/scripts/palma_estanco_dentro.gd`), hecho el 1/12/2026; **APROBADO el 1/12/2026, sin azafrán**

Luis, al verlo: «1. Visto bueno 2. Cartel perfecto 3. Sin azafrán 4. Vale, pero adelanta un poco la posición del tabaco, está justo encima de la estanquera y clippea el mostrador y su cara» (el 4 era seguir con el lado este de la Calle Real).
**El tabaco, adelantado** (hecho, 04:06): `sale_spot` ya no está sobre el mostrador sino 0,3 m por delante de él y
0,7 m a la derecha de quien compra (x = `COUNTER.position.x + 0.85`), a la altura del tablero. El paquete de
`pickups.gd` flota a 1,02 m del suelo y mide 0,6 m de alto: sobre el mostrador (0,95 m) se metía en él y tapaba la
cara de La Estanquera. `estanco --window`: ESTANCO OK 7 de 7 (04:06). Avisado a Sistemas. Foto:
`guion/fotos/calle_real/estanco_tabaco.jpg`.

Luis: «tan solo necesita la flecha y el interior, que vendan tabaco. NPC: La Estanquera, mediana edad, rubia rizada.
Comentarios genéricos de dependienta de estanco de momento. Foto de Tomasa Malvora tachada (prohibido su paso) en la
pared, que se vea bien.»

- **Reparto** (como con Lucía Garra): el decorado, la flecha y el cartel con la foto son de Pretil; **«La Estanquera»
  (`estanquera.gd`) y la venta de tabaco son de Sistemas** (hechas y enganchadas el 1/12; su aspecto lo enseña Sistemas).
- **No hay foto del interior real: la sala es invención mía.** Decorado aparte, lejos del pueblo (`INSIDE` =
  (-1900, 700), a 215 m de cualquier calle), 4,2 m de ancho × 6,6 m de fondo × 2,8 m de alto. Suelo de baldosa crema
  y roja, paredes crema. La fachada por dentro, como por fuera: la puerta con su cortina de cuentas en medio y el
  escaparate a la derecha según se entra. Al fondo, el mostrador de madera (caja, vitrina de mecheros, bandeja,
  trampilla a la izquierda) y detrás la estantería de paquetes lisos bajo la banda «TABACO». A la izquierda, vitrina
  de cajas de puros («PUROS»); a la derecha, cajonera con un tablero de postales lisas («SELLOS Y SOBRES»). Esas tres
  palabras son mías. Sin marcas, sin logotipos, sin avisos sanitarios.
- **El cartel**: en la pared del fondo, a la izquierda de la estantería y de cara a la puerta, una cartulina blanca de
  0,94 × 1,36 m: «PROHIBIDO EL PASO» en rojo, la foto de Tomasa Malvora en un marco rojo con un aspa roja encima, y
  «TOMASA MALVORA» debajo. La foto es una foto de carné de su propio aspecto (`tomasa.gd` `TOMASA_LOOK`, con
  `portrait.gd`), tomada una vez al arrancar, como las de los marcadores del mapa (`_take_photo`, que no hace esperar
  a `build()`); el visor cuelga del mundo y no del decorado (el decorado se guarda mientras estás fuera). Sin pantalla
  (pruebas sin ventana) la cartulina se queda lisa. Si Sistemas cambia el aspecto de Tomasa, la foto cambia sola.
- **Lo que da a los demás**: `door_out`, `out_spawn`, `out_h`, `in_door`, `in_spawn`, `open` (lo lleva `set_open` de
  la fachada); para Sistemas `clerk_spot`/`clerk_h`, `client_spot`/`client_h` y `sale_spot` (Vector3, sobre el
  mostrador). `HALF`, `D` y `TALL` son las medidas que lee la cámara de interiores (`entradas.gd room()`):
  **no llamar `SHOP_W` a otra cosa** (lo hice con el escaparate y la cámara fallaba: ahora es `SHOP_WIN`).
- **Por qué es tan honda**: `estanquera.gd` deja comprar a 2,25 m del paquete (`REACH`) y comprar va antes que salir.
  Con la sala de 5,2 m, Acción sobre la flecha de salida compraba tabaco en vez de sacarte. Con 6,6 m y el mostrador
  a 4,5 m, la flecha de salida y el paquete no se alcanzan (y al entrar no salta el «Comprar»).
  **Ya no hace falta esa distancia** (Sistemas, 1/12): sobre la flecha de salida, salir gana a comprar
  (`estanquera.can_buy` mira `entradas.exit_here()`).
- **La Estanquera** (Sistemas, 1/12): Luis aprobó su aspecto («Me mola su aspecto») y decidió que el tabaco solo se
  vende después del recado de Tomasa (antes no hay paquete en el mostrador y ella dice que espera el reparto porque
  «una señora se ha llevao las cajetillas de medio pueblo»); en Modo Golismeo no se vende. `estanquera --window`
  7 de 7 con el `sale_spot` adelantado (04:14). El decorado no cambia.
- **La flecha de fuera**: el muro de manzana del mapa va por la línea del vuelo (0,64 m ante la pared), así que la
  flecha no puede estar pegada a la puerta: está a 1,10 m de la pared, sobre la acera (`MapData.sunk` = -0,06), y
  se sale a 1,25 m. `W.sin_muebles` despeja ese sitio de muebles y coches aparcados.
- Enganche de segundo paso: `enganche_estanco2.py` (scratchpad `real/`): bloque en `entradas.gd shops()`, línea
  `["palma_estanco", "dentro", "set_estanco"]` en `SET_WORDS`, función nueva `_palma_estanco_dentro_checks` en
  `selftest.gd` (se llama tras `_palma_estanco_checks` en `--estanco`). `casas_calles.gd` no se toca.
  Ojo: tras engancharlo se retocaron a mano el decorado (sala honda, `HALF`, solapes), la puerta de la flecha y el
  texto de la prueba (`prueba_estanco_v2.py`, `_v3.py`): `quita` sigue valiendo, pero volver a enganchar con ese
  script no reproduce el estado actual. Los originales al día: `real/palma_estanco_actual.gd`,
  `real/palma_estanco_dentro_actual.gd`, `real/prueba_estanco_dentro.gd.txt`.
- Margen justo: el borde de la zona de la flecha de salida queda a unos 2,34 m del paquete (`REACH` 2,25).
  Desde el 1/12 (Sistemas) ya no depende de esa distancia: sobre la flecha de salida, Acción saca y no compra
  (`estanquera.can_buy` mira `entradas.exit_here()`). `estanquera --window`: 6 de 6 con este interior (Sistemas).
- En la cámara del juego, nada más entrar, el rótulo «PROHIBIDO EL PASO» queda cortado por arriba (se ve la foto
  tachada y el nombre); a un par de pasos se ve entero. Luis: «Cartel perfecto».
- Suelo nuevo del decorado (`MapData.decks`) en `INSIDE`: dicho a Sistemas por si toca `aceras-suelos`.
- **Pruebas (1/12)**: `estanco --window`: ESTANCO OK, 7 de 7, 0 SCRIPT ERROR (03:00; en ventana, con la foto tomada), y otra vez sin ventana tras el retoque de solapes (03:08, 7 de 7).
  `zfight solo=palma_estanco_dentro`: 0,00 m2 exactos (2 pares mínimos de 0,003 m2, de espaldas a la pared del fondo: no se ven), 0 cercanos (03:07).
  Con `--window` la prueba hace además las fotos `godot/shots/estanco_*.png` (la flecha, la sala con la cámara del
  juego y desde las esquinas, el cartel).
- Fotos: `guion/fotos/calle_real/estanco_dentro.jpg`.
- Azafrán: «Sin azafrán» (Luis, 1/12).

### Sin hacer

- La farola de brazo de la fachada (ofrecida a Luis), la placa del número, los cables.
- Azafrán: propuesto a Luis (al pie de la puerta de la casa); no dijo que sí: sin poner.
- Liberar la franja bajo el vuelo (pide hornear el contorno de la manzana); con ello la flecha podría arrimarse a la puerta.

### Pruebas (1/12)

- `estanco`: ESTANCO OK, 3 de 3, 0 SCRIPT ERROR (1/12, 02:16)
- `zfight solo=palma_estanco`: 0 exactos, 0 cercanos (1/12, 02:18)
- Fotos (antes / abierto / cerrado / tienda / puerta / desde la Calle Real / desde arriba / el macetón):
  `guion/fotos/calle_real/estanco_palma.jpg`.
- Sistemas dio el adelante antes de enganchar. A Texturas se le avisó antes, pero su mensaje estaba en cola y su
  adelante («no veo ningún inconveniente», nada suyo depende de `palma_1`) llegó unos minutos después de
  enganchar. `cache_casas_check.py` (Sistemas, 1/12, 02:23): OK con `palma_1` en obra; además reescribió `data/aceras_suelos.json`.

### Archivos

- `godot/scripts/palma_estanco.gd`; enganche en `world.gd` (`PalmaEstancoS`, `palma_estanco`,
  `_build_palma_estanco`), `casas_calles.gd` (`palma_1` -> `["obra"]`; la línea vieja, en las notas compartidas,
  `palma_1_antes_de_pretil.md`) y `selftest.gd` (`_palma_estanco_checks`, modo `--estanco`).

## Elemento 17: la casa vieja ocre, `real_4` (`godot/scripts/real_ocre.gd`); la primera del lado ESTE

Hecha el 1/12/2026; **APROBADA por Luis el 1/12 («Visto bueno, sin azafrán. Siguiente»)**. Luis: «Sí, empieza» (al lado este) y, al ver que yo la llamaba «la antigua
perla» en la lista: «Creo que te estás confundiendo, la joya (la perla) ya está hecha, toca la casa vieja con un negocio
debajo que tiene al lado» (era esa la que estaba haciendo: **«la antigua perla» es La Antigua Joya; esta es «la casa
vieja»**). Mandó una captura nítida de su fachada (se queda fuera del proyecto).

### Qué es

Casa vieja de dos plantas al norte de La Antigua Joya, cara al oeste, 11,05 m de frente. Fuentes: la captura de Luis
(Street View, marzo de 2013, desde el sur) y las panorámicas de marzo de 2013 «3 C. Real» (39.4683775, -3.5345051) y
«4 C. Real» (39.4682861, -3.5345046). **En noviembre de 2024, vista desde el cruce con Teniente Infante, toda la
fachada está envuelta en una malla negra** (obra o ruina): la he hecho como en 2013 y se lo pregunto a Luis.

De norte a sur, abajo: pilar de granito oscuro (0–0,72) bajo un paño pintado de granate (0–1,05); el local, cerrado:
un **zaguán retranqueado** 0,8 m (0,72–5,08: granito en su costado norte, suelo de pizarra; al fondo un panel gris
con buzón, dos lunas con la persiana bajada y una puerta roja), un poste forrado de aluminio (5,08–5,58) y la luna
grande a pie de calle (5,58–8,27) con el cartel naranja y cuatro hojas sueltas; encima, los tres tableros lisos de un
rótulo que ya no está (1,05–8,1); pilastra de granito negro pulido (8,27–8,9) con un tablero rojo liso encima (en las
fotos está emborronado: lo dejo sin letras); machón (8,9–9,32) y la puerta de la casa (9,32–10,56), de dos hojas de
lamas, con una placa azul sin número encima y las dos cajas de contadores en el último machón. Moldura roja fina (a
3,25) hasta el tablero rojo, y los cables de la calle por encima. Arriba, **tres balcones** (centros a 2,17 / 5,12 /
8,07): huecos de 1,2 × 2,3 m con marco de piedra clara de 0,22, persianas marrones bajadas (la del sur, enrollada
arriba, deja ver los cristales y los visillos), barandilla de hierro con greca bajo el pasamanos y aspas al pie.
Revoco ocre manchado con desconchados claros (más al sur). Cornisa en dos escalones (7,6–7,9) y peto en paños con
albardilla (hasta 8,53). Los dos vecinos son más altos (9,3 y 9,5): el tejado muere en ellos, sin hastiales.

### Cómo se midió

- A lo largo: homografía de una dimensión sobre la captura de Luis (tres balcones a igual distancia, la esquina de
  ladrillo y el arranque de la Joya como extremos, 11,06 m de frente); las cosas de la planta baja, corrigiendo la
  fuga de las verticales. Da los centros 2,17 / 5,12 / 8,07 (±0,3) y la planta baja de arriba (±0,15). Cuadra con
  la panorámica «4» (la pilastra negra justo delante de la cámara, d ≈ 3,2 m).
- El zaguán: su costado norte de granito se ve en la foto desde 0,4 hasta 2,17 m «aparentes», lo que da 0,77 m de
  fondo; las lunas del fondo, corregidas de paralaje. La puerta roja se ve desde la panorámica del norte y en la de
  Luis asoma un filo rojo junto al poste: está al fondo, junto al poste (su ancho, 0,78, es lo que queda).
- Alturas: la cámara de 2013 a 2,55 m (comprobado con el forjado de La Antigua Joya, 3,35, que sale 3,26–3,3):
  cabeza del local y de la puerta 2,4; moldura 3,25–3,37; suelo de balcones 3,65; cabeza de huecos 5,95; pie de
  cornisa 7,6. ±0,2 m. (Mis primeras medidas, con la cámara a 2,24, salían 25 cm más bajas.)
- **Cuatro balcones no: tres.** Una vista nítida desde «3 C. Real» (rumbo 112, 60 de campo) y la foto de Luis lo zanjan.

### Qué es mío (no está en las fotos o no se copia)

- Las palabras del cartel: **«LIQUIDACIÓN / POR CIERRE»** (el real dice otra cosa: no se copia). Negro sobre papel naranja,
  dos tiras escalonadas, como el real.
- El tablero rojo sin letras, la placa azul sin número, las hojas en blanco, el cartel verde oscuro liso de la luna.
- El tejado tras el peto (una hilera baja de teja que no se ve desde la calle).
- Sin negocio, sin nombre y sin horario (local cerrado en todas las fotos). No se entra. Sin personajes ni luces.

### Cómo está hecho

- Molde: `real_ladrillo.gd` (marco, contorno, `ring_walls`, postes de rincón, sólidos por prismas) con la coronación
  de `real_palma.gd`. **Ojo al marco en el lado este: PA es el extremo NORTE y PB el sur** (+x hacia el sur, +z hacia
  la calle, al oeste), para que `out = (-u.y, u.x)` mire a la calle.
- Entrega: línea NUEVA `"real_4": ["obra"],` en `casas_calles.gd` tras la de `real_9` (como `real_1/3/5/7/9`: su ficha
  es un diccionario en `casas.gd`, líneas 2998–3001, que se queda sin uso; copia en las notas compartidas,
  `real_4_antes_de_pretil.md`).
- Materiales: revoco `plastered_wall_04` teñido de ocre (sus nubes hacen de manchas); desconchados = manchas
  irregulares (15 puntos, semilla fija) de la misma textura en crema, a 13 mm de la pared; los colores lisos por
  hexadecimal salen chillones al sol de la tarde (rótulo, moldura, piedra): van como revocos texturizados
  (`tablero`, `granate`, `rojo`, `piedra`).
- Papeles sobre persianas: cada hoja arranca y acaba entre dos lamas (`s0` + múltiplos de 0,075) y su caja entra 1 cm
  en la persiana: así no hay caras coplanares con las lamas.
- Enganche: `enganche_ocre.py` (scratchpad `real/`; `quita` lo deshace; `script` solo vuelve a copiar el script
  desde `real_ocre_actual.gd`). `world.gd`: `RealOcreS`, `var real_ocre`, `_build_real_ocre`, entrada «the old ochre
  house of the Calle Real» tras el estanco. `selftest.gd`: `_real_ocre_checks`, modo `--realocre`.

### Sin hacer o dudoso

- **El zaguán se ve pero no se pisa**: el muro de manzana del mapa va por la línea de fachada (como la franja del
  estanco). Liberarlo pide hornear el contorno de la manzana. Ofrecido a Luis.
- El banco y la farola que hay delante en las fotos: ofrecidos a Luis como paso aparte; no contestó (dijo «Siguiente»): sin hacer.
- La malla negra de 2024: se queda como en 2013 (la captura de Luis); aprobada así.
- Observación sobre La Antigua Joya (aprobada, no se toca): en las fotos su balcón más al norte queda a unos 0,6 m
  de esta casa; en el juego, a 2,3 m.
- Azafrán: **sin azafrán** (Luis, 1/12).
- El zaguán pisable (hornear): ofrecido; no contestó: se queda como está.

### Pruebas (1/12)

- `realocre`: REALOCRE OK, 3 de 3, 0 SCRIPT ERROR (05:09): hecha a mano (más de 700 piezas: 3 lunas, 2 puertas, 10
  papeles, 3 balcones, 12 desconchados; `casas.gd` la deja; el contorno conserva los dos extremos); a pie de calle y
  cara al oeste (umbral del local 0,20 m como mucho sobre la calle, que cae 0,22 m a lo largo de la fachada; escalón
  de la puerta 0,05; unida a la Joya, 0,00 m; su albardilla 0,46 m bajo el alero de la Joya; 3 m libres bajo los
  balcones); el frente para todo a lo largo, zaguán y puerta incluidos, y la calle se anda.
- `zfight solo=real_ocre`: 0 pares exactos (0,00 m2); 5 cercanos (0,08 m2: el rollo de la persiana y los cables sobre la moldura), aceptados.
- Fotos: `guion/fotos/calle_real/casa_ocre.jpg` y `casa_ocre_2.jpg`.

### Archivos

- `godot/scripts/real_ocre.gd`. Tocados con inserciones: `casas_calles.gd`, `world.gd`, `selftest.gd`. Avisados
  Texturas (dio paso) y Sistemas, que pasó `cache_casas_check.py` con `real_4` de obra: CACHE CASAS OK (1/12).

## Elemento 18: la casa de ladrillo con porche, `real_6` (`godot/scripts/real_grados.gd`): «50 Grados» y «Clara»

Hecha el 1/12/2026; **APROBADA por Luis el 1/12 («Visto bueno»)**, sin azafrán. Luis: «Siguiente» y, con una foto de hoy de su mitad norte (se queda
fuera del proyecto): «Las fotos están un poco desactualizadas, las dos tiendas que hay abajo son Clarel donde estaba el
Schlecker (que llamaremos Clara) de productos de limpieza y supermercado varios. Y 40 Grados en la otra (que llamaremos
50 Grados)». **Los nombres del juego son exactamente «Clara» y «50 Grados».**

### Qué es

Casa de tres plantas al norte de la casa vieja ocre, cara al oeste, 13,14 m de frente. Planta baja blanca con zócalo de
granito gris: **dos machones** (2,85 m cada uno) y entre ellos un **porche** de 7,44 m, 2,4 m de fondo, cerrado a la
calle con un murete de granito y una **verja de lanzas**, con cancela de dos hojas en el centro (5,75–7,39) y **dos
columnas redondas blancas**. Dentro del porche, de norte a sur en su pared del fondo: el frente acristalado de 50
Grados y una luna de escaparate, la **puerta de arco** de la casa (oscura, tras una reja) y la puerta de cristal de
Clara. En el machón norte, el escaparate de 50 Grados con dos carteles de ofertas, su **rótulo blanco de letras
oscuras** encima (sigue sobre el porche, como en la foto de Luis) y el aire acondicionado al lado; dos bajantes en la
esquina norte. En el machón sur, el rótulo negro de Clara y una rejilla. Arriba, ladrillo visto anaranjado con
moldura de piedra al arrancar, **cuatro balcones largos de esquinas redondeadas** (dos por planta, 4,5 m, cada uno con
dos puertas de marco de piedra y persiana marrón), barandilla de hierro y canes bajo el vuelo. **Alero de madera** con
canecillos y tejado de teja, a cuatro aguas en los dos extremos (sin hastiales).

### Fuentes y medidas

- La foto de hoy de Luis (mitad norte, casi de frente) manda sobre el Street View de 2013: el machón, el escaparate,
  el rótulo, el aire acondicionado, la verja, la columna, la puerta de arco, la cancela abierta y el balcón salen de ella.
- El lado de Clara no tiene vista de hoy (la única foto pública que encontré es su puerta corredera de cristal): está
  hecho con la geometría de 2013 y **rótulo mío**. Dicho a Luis.
- A lo largo: proporciones de la foto de Luis (machón ≈ 1,28 × la separación de puertas) sobre los 13,14 m del mapa:
  machones de 2,85, puertas de balcón a 2,23 / 4,45 y sus simétricas 8,69 / 10,91. ±0,3 m. Las posiciones sacadas de
  las panorámicas discrepaban entre sí 0,5–1,5 m: valen más las proporciones de una foto casi frontal.
- Alturas (cámara de 2013 a 2,55 m): cabeza del porche 3,25; arranque del ladrillo 3,45; suelo de balcones 3,95 y
  6,85; alero 9,6. ±0,2 m.
- **La línea de fachada es `hd["o"]` + `hd["u"]`·`hd["len"]`** (PA = (-84,84, 60,32)), no el vértice del anillo, que en
  el extremo norte queda 0,21 m detrás.

### Qué es mío

- **El rótulo de 50 Grados, como el real** (Luis, 1/12: «Si, hazlo así»): «50 grados» en minúsculas oscuras gruesas
  y un punto amarillo de grado junto al número (el número es el del nombre de Luis); sin raya debajo. La placa
  pequeña del porche, también en minúscula. (Antes: «50 GRADOS» en mayúsculas con una raya ámbar, mío.)
- **El rótulo de Clara, por encargo de Luis** (1/12, con una foto de referencia de otra tienda de la cadena: «El cartel
  de Clara (Clarel) se debería parecer más a esto»): tablero negro con «clara» en minúsculas blancas gruesas
  (`Label3D` con contorno del mismo color) y, como marca, una **burbuja de jabón** mía (un aro blanco con un brillo:
  tres discos, `_disco`), no la gota del logotipo real. Sin lema. Antes era un tablero turquesa con lema, mío.
- Las palabras de los carteles: «MANTAS 3x2 / SÁBANAS -30%», «COJINES 3x2 / TOALLAS -15%», «LEJÍA 3x2».
- **Horarios (míos, aceptados por Luis el 1/12: «Vale»)**: 50 Grados, lunes a sábado 10–14 y 17–20:30; Clara, lunes a sábado 9–14 y
  16:30–20:30; domingos cerrado. En Modo Golismeo, abiertas siempre (`golismeo()`).
- Cerradas: persianas bajadas (escaparate, frente y puerta) y el interior apagado. La cancela está plegada mientras
  alguna de las dos esté abierta y echada cuando cierran las dos (y entonces para), **salvo si estás dentro del
  porche: espera a que salgas** (`gate_kept`, `inside`).
- Nada en los balcones (los carteles que había en 2013 son de marcas reales). Sin personajes. Las lámparas del porche
  no dan sombra.

### Cómo está hecho

- Molde: `real_ocre.gd` (marco con PA en el extremo NORTE, +x al sur, +z a la calle; contorno con los dos vértices de
  calle llevados a la línea de fachada; `ring_walls`; sólidos por prismas) y el patrón de horarios de
  `real_chuches.gd` (`_node`, `_commit_to`, `_persiana`, `_within`, `set_open`, `_process`).
- Entrega: línea NUEVA `"real_6": ["obra"],` en `casas_calles.gd` tras la de `real_4` (su ficha es un diccionario en
  `casas.gd`, que se queda sin uso; copia en las notas compartidas, `real_6_antes_de_pretil.md`).
- Enganche: `enganche_grados.py` (scratchpad `real/`; `quita` lo deshace; `script` solo vuelve a copiar
  `real_grados_actual.gd`). `world.gd`: `RealGradosS`, `var real_grados`, `_build_real_grados`, entrada «the brick
  house with the porch of the Calle Real» tras la casa ocre. `selftest.gd`: `_real_grados_checks`, modo `--realgrados`.
- Solapes corregidos: remates que arrancan en el mismo plano que su zócalo (darles otro fondo), la caja de luz del
  escaparate asomando al costado del porche, suelo del porche y muretes con el mismo plano de testa, albardillas tan
  largas como su murete (sacarlas 13 mm).

### Sin hacer o dudoso

- Las tiendas no se entran (sin flecha; Luis no las pidió).
- La farola de noche: `lights.gd` solo enciende los cristales del color de Parts `0xfff1c4` (Sistemas): el farol lleva ese
  color, y su punto (desde el 1/12 en `world.lamp_bodies`) recibe una de las luces de verdad cuando el jugador está cerca.
- Sistemas, tras el horneado del porche: CACHE CASAS OK; `aceras-suelos escribe` 8/8, comprobación 12/12.

### Respuestas de Luis (1/12) y lo que se hizo

«1. Si 2. Si, hazlo así 3. Vale 4. Si 5. Sin azafrán. Pon el macetón y la farola»

1. «clara» en minúscula en el rótulo: sí.
2. El rótulo de 50 Grados como el real (minúsculas gruesas, punto amarillo de grado): hecho.
3. Los horarios: aceptados.
4. **El porche se pisa**: línea en `tools/bake_godot.py` tras la de `real_9`:
   `HOUSES['real_6']['porch'] = (2.85, 10.29, 2.4)` (desde el extremo norte del frente; = `PIER`, `_ln - PIER`,
   `PD` del script: **si cambian, hay que volver a hornear**). Horneado por Pretil a las 11:43 avisando a Texturas
   y a Sistemas, con copia del mapa: solo cambia el anillo de `real_6` (8 puntos, con la muesca) y el contorno de su
   manzana (55 → 57 puntos); `real_4` y `real_8` idénticas. El script quita del contorno las cuatro esquinas de la
   muesca (`cut`) y funciona con o sin ella. Suelo del porche: el terreno + 1,5 cm, sin escalón (como el portal
   del banco); al fondo, un **peldaño de piedra** (sólido) bajo las tres puertas; umbral de la cancela a ras.
   Sólidos: la casa con la muesca, el porche por encima de su techo, las dos verjas, las dos columnas, el peldaño
   y la cancela echada (`_gate_solid`, se apaga con `set_deferred`).
5. Sin azafrán.
6. **El macetón** (`extra_props` «maceton», delante de la verja, a x 5,05, fuera de la cancela) y **la farola**
   (`_farola`, hecha a mano: pie redondo, fuste de hierro oscuro, farol de cuatro cristales con sombrerete, a
   x −0,35 y 0,55 m de la fachada, ya delante de `real_8`, como en la foto; sólido; desde el 1/12 rompible: `world.lamp_bodies`, ver «Las farolas de pie»).
7. **El banco** de la foto: es el de `detalles.gd` («Calle Real», `bench` en s=500, a 0,6 m de la pared medido con
   `MapData.room_at`). Con el porche abierto, la medida lo metía **dentro del porche**, tras la primera columna. Ahora
   el porche es `world.sin_muebles`, `detalles.gd` se salta lo que cae en `sin_muebles` (`_kept_clear`, imprime
   «DETALLE SKIPPED»; en todo el pueblo, solo ese banco) y `real_grados.gd` lo pone fuera por `extra_props`
   («bench», x 3,0, 0,95 m fuera, mirando a la calle). La prueba lo comprueba (ningún banco dentro del porche).

### Pruebas (1/12)

- `realgrados`: REALGRADOS OK, **6 de 6**, 0 SCRIPT ERROR (12:23, tras el horneado): hecha a mano (unas 1390 piezas: 8 puertas en 4
  balcones, 2 columnas, 46 lanzas, 2 rótulos, 3 carteles; `casas.gd` la deja; el contorno conserva los dos extremos);
  a pie de calle y cara al oeste (unida a la casa ocre, 0,00 m; su alero 1,39 m sobre el peto de la ocre; zócalo al
  menos 0,78 m sobre la calle; aire acondicionado a 2,43 m); horarios y aspecto abierto/cerrado; el frente para en
  machones y verja (6 de 6) y la calle se anda; **el porche se pisa** (el mapa tiene la muesca; por la cancela
  abierta, libre 2,35 m pasada la fachada; se entra andando; la cancela espera si estás dentro; echada, para a
  0,02 m de la fachada).
- `zfight solo=real_grados`: exacto 0,00 m² (0 pares); cerca 0,05 m² (8 pares a 7 mm: hierro contra una cara blanca a la altura de la cabeza de los huecos de la primera planta, sin identificar; no se ve en las fotos).
- Fotos: `guion/fotos/calle_real/casa_grados.jpg`, `casa_grados_2.jpg` y `casa_grados_cerrada.jpg` (antes de las
  respuestas); `casa_grados_3.jpg` (después: rótulo, farola, macetón, banco, el porche por dentro, de noche).

### Archivos

- `godot/scripts/real_grados.gd`. Tocados con inserciones: `casas_calles.gd`, `world.gd`, `selftest.gd`. Avisados
  Texturas (dio paso; su horneado del Camino Viejo de Tembleque ya la coge como obra) y Sistemas: CACHE CASAS OK
  con `real_6` en obra (1/12).

## Las farolas de pie (`godot/scripts/farola_calle.gd`)

Encargo de Luis (1/12/2026, por Sistemas): «Si, que añada farolas. Pero destructibles y que se apaguen al romperlas».
**Estado: hechas el 1/12; Luis: «De farol mejor, encaja mejor con la estética, aunque no sean las reales» → las cuatro de farol (entra en la 0.3.0, con permiso de Sistemas). Los faroles
de pared se quedan fijos («No, es prácticamente imposible llegar»). La Calle Real se para aquí: «Paramos de momento».**

- **Rompibles**: cada farola es un `RigidBody3D` congelado con todas sus piezas, que pasa al pueblo por
  `world.lamp_bodies` (no por `world.lamp_spots`): `game.gd` se la da a `props.gd` (un coche o un puñetazo la tira; al
  día siguiente vuelve a estar de pie) y a `lights.gd` (de noche luce; tirada, se apagan la luz y el cristal).
- **Dos clases** en el script (ahora solo se usa la de farol; la gris queda sin uso), como en las fotos:
  - de **farol** (hierro oscuro, pie redondo, farol de cuatro cristales con sombrerete): la de 50 Grados, la de la foto
    de Luis; la hace `real_grados.gd` (`_farola`).
  - **gris de disco** (poste fino galvanizado, brazo corto arriba hacia la calle, lámpara redonda colgada con el cristal
    debajo): Street View de noviembre de 2024 al norte del Salvador y de marzo de 2013 al sur.
- **Dónde** (tabla `SPOTS` de `farola_calle.gd`, por la fachada de cada casa; todas en la acera ESTE, a 0,55 m de la
  fachada; en el lado oeste no he visto ninguna, y entre z ≈ 22 y 60 y al norte de z ≈ −13 solo tengo capturas
  borrosas: **no he visto** más, pero alguna podría faltar):
  - `real_6`/`real_8`: la de farol, junto al machón norte de 50 Grados (z ≈ 60).
  - `real_8`, a 3,85 m de su extremo norte (entre TELÉFONOS y ORTOPEDIA; z crece hacia el sur), y otra a 21,5 m, delante de la pilastra del bajante (desde el 1/12, con el elemento 19; antes una sola a 1,5 m, gris). Marzo 2013 y la foto de la joyería de noviembre de 2026.
  - `real_10`, a 0,6 m de su extremo norte (z ≈ 7,8), justo al sur del cruce del Salvador: gris. Marzo 2013, «12 C. Real».
  - `real_14`, a 6,5 m de su extremo norte (z ≈ −12,4), junto al banco: gris. Noviembre 2024, «14 C. Real».
  - Las panorámicas fallan hasta 3 m: las posiciones a lo largo son aproximadas.
- En el cruce con Colón/Palma se ve otro poste alto en la esquina este: es del cruce, fuera del tramo; no lo he puesto.
- Los faroles de brazo de las fachadas siguen siendo los de `lights.gd` (fijos, fuera del alcance): no se rompen.
- Cada farola deja un cuadrado de 1,4 m sin muebles al azar (`world.sin_muebles`).
- Se llama una vez: `real_grados.gd` → `FarolaS.calle_real(W)`, tras su propia farola. Al construir escribe una línea
  `FAROLA <casa> ...` con la distancia al mueble de calle más cercano (la del cruce: 2,4 m de la papelera).
- Pruebas (1/12): `farolas` OK, «4 given, 4 joined», 0 SCRIPT ERROR (14:25, tras unir el poste gris a su brazo); **con las cuatro de farol: `farolas` 4 dadas / 4 enganchadas (14:44) y `realgrados` 6 de 6 (14:45), 0 SCRIPT ERROR**; con la quinta (elemento 19, 17:49): 5 dadas / 5 enganchadas; `realcruce` 4 de 4 (13:59); antes,
  `realgrados` 6 de 6 con la de 50 Grados ya rompible (13:43, antes de poner las otras tres; las pruebas de después
  construyen `real_grados.gd` entero sin errores). `DETALLE SKIPPED`: solo el banco s=500, como antes.
- Fotos: `guion/fotos/calle_real/farolas.jpg`.

## Elemento 19: el bloque largo nuevo, `real_8` (`godot/scripts/real_largo.gd`)

Luis, 1/12/2026, con tres fotos: «Heladería. Abogado. Joyería (Que en vez de José Damián pondremos en ese estilo "Joyería"). Pared Blanca. Notario».
**Estado: APROBADO el 1/12** (Luis: «1. Si. 2. Sin azafrán. 3 y 4. Así está bien de momento, Visto bueno»): horarios aceptados, sin azafrán, TELÉFONOS y ORTOPEDIA se quedan, la pared blanca tal cual (sin pintada) de momento.

- **Horneado**: `'reach': 10` en la entrada `real_8` de `tools/bake_godot.py` (lo propuso Texturas). `real_8` se queda
  solo con su pieza de la Calle Real; las otras tres (una da a la calle de Cervantes, las otras dos están dentro de la
  manzana) pasan a partes genéricas. Texturas las describirá cuando pase por esa calle. Diff del mapa: solo `real_8`
  (de 4 piezas a 1) y las marcas de los lados de `cervantes_2`; lo demás es el bamboleo de 0,1 m de cada horneado.
  Luego `"real_8": ["obra"]` en `casas_calles.gd`. Sistemas: `cache_casas_check` OK, `aceras-suelos` 12/12.
- **Alturas** medidas en las vistas de Street View inclinadas hacia arriba: bajo con entreplanta hasta 4,5 m, faja de
  piedra hasta 4,9, balcones a 4,9 y 7,7, alero a 10,45 (0,85 m por encima de los 9,6 del mapa, a propósito).
- **Planta baja** (metros desde el extremo norte), sillar claro entre negocios:
  - 0,45–3,97 TELÉFONOS: chapado oscuro, letras naranjas;
  - 3,97–9,63 ORTOPEDIA: chapado marrón, rótulo azul;

  Estos dos son los nombres de Texturas; Luis no los nombró.
  - 9,63–12,23: portal 2;
  - 12,23–13,10: puerta de cristal de la Notaría, con su placa;
  - 13,10–15,81: paño de ladrillo con ventanal;
  - 15,81–18,35: machón, el menos seguro (±0,8 m);
  - 18,35–21,00: la **pared blanca**, con banda de ladrillo, cuatro rendijas arriba y puerta metálica, blanca como
    dijo Luis;
  - 21,00–22,02: pilastra con bajante y rejilla;
  - 22,02–26,75: **Joyería** como está hoy (foto de noviembre de 2026):
    - negra, con dos escaparates y la puerta;
    - lamas encima;
    - «Joyería» en letra de rótulo dorada, con un diamante mío sin iniciales;
    - flores rosas colgando;
  - 26,75–27,92: machón;
  - 27,92–30,30: portal 1;
  - 30,30–33,77: el **Abogado**, de madera marrón;
  - 34,18–39,94: la **Heladería**, oscura, con mesas y sillas rojas dentro y un cartel mío de una copa de helado
    (sin personas).
- **Arriba**: catorce balcones por planta, con losa marrón, barandilla de hierro negro y persianas. El paño alterna
  ladrillo y revoco blanco. Cuatro balcones son supuestos, porque no se ven en ninguna vista (`BALCONIES`).
- **Horarios** (`SHOPS`). Los de la Joyería son los reales; los demás, propuestos:
  - TELÉFONOS: L–V 10–14 y 17–20:30, S 10–14;
  - ORTOPEDIA: L–V 9:30–13:30 y 17–20, S 10–13:30;
  - Notaría: L–V 9–14, y el jueves también 16:30–19;
  - Joyería: L–S 10:30–14, y el jueves también 17:30–20:30;
  - Abogado: L–J 9:30–14 y 17–19:30, V 9:30–14;
  - Heladería: todos los días 12–14:30 y 16:30–23, y el viernes y el sábado hasta las 23:30.

  Cerrados, bajan la persiana (la Notaría y el Abogado solo se apagan). En Modo Golismeo están siempre abiertos.
- **Farolas**: la de `real_8` pasa a 3,85 m (entre TELÉFONOS y ORTOPEDIA) y hay otra nueva a 21,5 m, delante de la
  pilastra del bajante; las dos son de farol (`farola_calle.gd`, `SPOTS`). Prueba `farolas`: 5 dadas, 5 enganchadas.
- **Muebles de calle** (`world.extra_props`, como en la foto de Luis del portal 2): un banco delante del ventanal del paño de ladrillo (14,3 m) y una papelera junto al machón del portal 2 (9,3 m).
- **Pruebas** (1/12): `reallargo` 4 de 4, 0 SCRIPT ERROR; `zfight solo=real_largo.gd`: exacto 7,18 → 0,26 m² (losas de los balcones metidas en el muro, cajas de persiana, cortinas del Abogado).
- **Fotos**: `guion/fotos/calle_real/largo.jpg`.
- **Pendiente de Luis**:
  - el visto bueno;
  - los horarios;
  - el azafrán (propuesto: detrás de la rejilla de la pilastra del bajante);
  - si TELÉFONOS y ORTOPEDIA se quedan con esos nombres;
  - la pintada de la pared blanca (en 2013 tenía una; no la he puesto).

## Elemento 20: la casa blanca, `real_10` (`godot/scripts/real_blanca.gd`)

Luis, 1/12/2026, eligiéndola antes que la tienda de chuches de la esquina: «La casa blanca».
**Estado: APROBADA el 1/12** (Luis: «Visto bueno, sin azafrán»).

- **Fuentes**: Street View de marzo de 2013 (una vista oblicua de toda la fachada desde la esquina del Salvador y una
  frontal de su extremo sur), la panorámica de diciembre de 2020 desde el cruce y la foto del catastro
  (`tools/casas/4291703VJ5649S/fachada.jpg`; 1992, dos plantas). Medidas en la vista oblicua, con la cámara a unos
  3,7 m de la pared: los huecos, a ±0,2 m.
- **Sin horneado**: `real_10` es una sola pieza. `"real_10": ["obra"]` en `casas_calles.gd`; la descripción de Texturas
  se queda en `casas.gd`, copiada en las notas compartidas (`real_10_antes_de_pretil.md`).
- **Fachada** (metros desde el extremo norte; 12,88 m): revoco blanco sobre un zócalo de ladrillo rojo de 0,85 m,
  alero de tablas sobre canecillos de madera vistos y una hilera de teja a lo largo del frente; las dos medianeras
  son más altas (la casa de la esquina, 9,3 m; el bloque largo, 10,45 m), así que no se ven sus testeros. Pared a
  6,3 m, cumbrera a 7,2.
  - **Abajo**: 4,1–5,1 ventana con reja; 6,72–7,78 la puerta de dos hojas de madera rojiza con cuarterones, su
    escalón y su llamador; 9,85–11,05 la ventana grande con reja. Las rejas salen de la pared con su jaula y llevan
    encima una crestería de volutas con un pincho en medio (el dibujo de las volutas es mío). Marcos y dinteles de
    madera marrón, persianas marrones a media altura.
  - **Arriba**: tres balcones sobre los tres huecos (el del sur, el más ancho), con puerta en marco de madera, losa
    fina y barandilla de hierro con una banda de anillas cerca del pie.
  - Bajante marrón en el extremo sur.
- Es una **vivienda**: sin negocio ni horario.
- **Mobiliario** (`world.extra_props`, como en 2013): un banco delante de la ventana norte y una papelera pasada la
  puerta (solo si no hay ya otra a menos de 1,5 m: la de `real_cruce.gd` queda a 10 m). La farola de su extremo norte
  ya estaba (`farola_calle.gd`, a 0,6 m).
- **Pruebas** (1/12): `realblanca` 4 de 4, 0 SCRIPT ERROR; `zfight solo=real_blanca.gd`: 0,03 m² exactos (caras de
  atrás que no se ven).
- **Fotos**: `guion/fotos/calle_real/blanca.jpg`.
- **Azafrán**: ninguno (Luis).

## Elemento 21: la esquina de ladrillo del Salvador, `salvador_12` (`godot/scripts/real_salvador.gd`)

Luis, 1/12/2026: «creo que es la tienda de chuches de la esquina» («Sí, sigue» después de la casa blanca).
**Estado: APROBADA el 1/12 (Luis: «Sí, sigue»), sin azafrán.**

- **Qué es**: la casa de tres plantas de la esquina este del cruce con la calle del Salvador (Catastro 4291701VJ5649S).
  Es una sola pieza del mapa, así que es entera de Pretil: 19,9 m por el Salvador (mira al norte), el chaflán (2,4 m)
  y 3,7 m por la Calle Real hasta la casa blanca. Sin horneado; la línea de Texturas en `casas_calles.gd` se cambia por
  `"salvador_12": ["obra"]` (la vieja, en las notas compartidas: `salvador_12_antes_de_pretil.md`).
- **Planta baja, por el Salvador de este a oeste**: la **barbería** (escaparate y puerta tras su reja de tijera, el
  poste de rayas blanco, rojo y azul); la **zapatería** de granito negro, cerrada y empapelada como está hoy, con su
  cartel descolorido (solo la palabra CALZADOS) y un papel rojo «SE ALQUILA»; el **portal de los pisos** hundido en
  piedra gris; luego revoco gris sobre zócalo oscuro: una puerta de madera tras reja de tijera en marco de mármol
  blanco, el aire acondicionado con su tubo, una ventana con reja.
- **Chaflán**: liso, revoco gris sobre su zócalo (rehecho el 1/12 con la captura de 2013 de Luis: «El cartel de helados clippea con el aire acondicionado, además de que no están en la fachada correcta»).
- **Calle Real** (medido en esa captura, desde el chaflán): la **puerta de la tienda de chuches** (0,36–1,31, en
  mármol blanco: dos hojas de madera y cristal; abierta, la izquierda girada hacia dentro y la reja plegada; cerrada,
  reja de tijera), la **ventana** (1,9–3,3, alféizar a 0,55) con **reja de escamas** y cristal que deja ver dentro
  (cerrada: persiana gris), la **placa verde «CALLE REAL»** sobre el mármol, una **banderola blanca y azul
  «HELADOS»** (genérica, sin marca) colgada de su brazo de hierro y el **aire acondicionado** sobre la ventana, todo
  bajo el vuelo y sin tocarse (la prueba lo mira).
- **Dentro** (se ve por la puerta y la ventana): estantes de chuches al fondo, bolsas en la pared izquierda, un
  mostrador con tarros, la **nevera roja de refrescos** detrás de la ventana (sin marca) y un tubo de luz. Abierta
  brilla; cerrada queda a oscuras.
- **Máquina de gacha** delante de la ventana (lo pidió Luis): la pone Sistemas en `gacha_sitios.gd`; el sitio lo da
  la prueba (`gacha_at`, `gacha_dir` en `real_salvador.gd`). La papelera de `real_cruce.gd` que estaba ahí pasa a
  8,9 m de la esquina, pasada la farola.
- La planta baja sube a 3,6 m (antes 3,3; el vuelo, más alto como en la foto); la segunda planta a 6,42.
- **Arriba**: dos plantas de ladrillo naranja que **vuelan medio metro** sobre la calle por los tres frentes, con su
  faldón de ladrillo y la cara de abajo blanca. Ventanas con persiana blanca y marco de ladrillo más oscuro, un balcón
  hundido en la primera planta del Salvador, balconeras con barandilla de hierro en la Calle Real, y en el chaflán un
  **mirador curvo**: la primera planta cerrada (antepecho de ladrillo y banda de cristal con persianas), la segunda
  abierta con barandilla curva. Tejado de teja en un faldón que dobla la esquina, con limatesas en los dos extremos
  (sin hastiales).
- **El Salvador sube hacia el este** unos 0,5 m: las puertas siguen al suelo; los pisos van a nivel.
- **Horarios** (míos): chuches L–S 10:30–14 y 17–21, D 11–14:30; barbería L–V 9:30–13:30 y 16:30–20, S 9:30–14.
  Empiezan por `golismeo()`. La zapatería está cerrada siempre (así está hoy).
- **Fuentes**: Street View de noviembre de 2024 (tres sitios del Salvador), marzo de 2013 (la esquina), las
  fotoesferas de diciembre de 2020 desde el cruce y la foto del Catastro. Medido a ±0,3 m.
- **Pruebas** (1/12, rehecha): `realsalvador` 4 de 4; `zfight solo=real_salvador.gd`: 0,34 m² exactos (caras de atrás
  del lado del Salvador).
- **Fotos**: `guion/fotos/calle_real/salvador.jpg` (de día, a última hora con la tienda abierta y de noche cerrada).
- **Respuestas de Luis** (1/12): «"Chuches de la esquina" para la agenda. Me valen esos horarios. Sin azafrán». Nombre en la Agenda: «Chuches de la esquina» (pedido a
  Sistemas en `comunidad.gd`); los horarios se quedan; sin azafrán.
- **Sistemas (1/12)**: `cache_casas_check.py` bien con `real_10` y `salvador_12` (3748 mallas unidas).
- **El cartel de PELUQUERÍA** (Luis, 3/12, con una captura de noviembre de 2024: «añade el cartel de Peluquería donde
  toca»): en lugar del poste de rayas, una **banderola** en el machón entre la barbería y la zapatería
  (`_peluqueria`, x 2,8): sale 0,07–0,39 m de la pared, de 2,05 a 3,17 m sobre el suelo, rayas rojas, blancas y azules
  en diagonal por los dos cantos (textura propia, `_pelu_tex`) y «PELUQUERÍA» de arriba abajo en negro por la banda
  blanca, por las dos caras; dos brazos de hierro y remates blancos. `realsalvador` 4 de 4 (lo cuenta: `pelu_signs`);
  zfight sin cambios (0,34 m²). Fotos: `guion/fotos/calle_real/salvador_peluqueria_aldonza.jpg`.

## Elemento 22: la casona de la esquina, `real_14` (`godot/scripts/real_casona.gd`)

Luis, 1/12/2026: «Sí, sigue» (después de la esquina de ladrillo del Salvador).
**Estado: APROBADA el 1/12 (Luis: «Visto bueno»), sin azafrán.**

- **Qué es**: la casa grande de tres plantas de la esquina noreste de la Calle Real con el Salvador (Catastro
  4292708VJ5649S). Una sola pieza del mapa, entera de Pretil: 13,4 m por la Calle Real (mira al oeste), un chaflán
  de 2,6 m y 10,5 m por el Salvador (mira al sur). Sin horneado; la línea de Texturas en `casas_calles.gd` se cambia
  por `"real_14": ["obra"]` (la vieja, en las notas compartidas: `real_14_antes_de_pretil.md`).
- **Cómo es**: revoco blanco sobre un zócalo de piedra gris (0,9 m), todo de hierro forjado. Alturas leídas de la
  ventana del chaflán (2,0 m): primera planta a 4,0, segunda a 6,95, alero a 9,5.
- **Calle Real**, desde el norte: el **portalón** de dos hojas de madera; dos ventanas grandes tras **rejas con
  crestería de volutas** (la farola de 6,5 m las sitúa); arriba tres balcones en la primera planta, uno pequeño y uno
  largo con dos balconeras en la segunda.
- **Chaflán**: ventana grande tras su reja con crestería; en la primera planta un **balcón cerrado de cristal** tras
  su baranda de volutas; en la segunda un **mirador cerrado de paneles crema** con persianas beis bajo un **toldo de
  rayas verdes y blancas**; los dos doblan un poco la esquina hacia cada frente.
- **Salvador**: dos ventanas estrechas con reja (y ventanucos a 1,6 m en las dos plantas), un balcón sobre cada una
  y un balcón largo sobre las dos en la segunda.
- Imposta sobre la planta baja con los **cables** del pueblo, cornisa escalonada, tejado de teja en L con limatesas
  en los dos extremos (sin hastiales), y la **medianera del este** con el ladrillo a la vista donde se cayó el revoco
  (sucio se queda sucio). Al este el mapa tiene hoy un solar.
- Vivienda: sin negocio, sin horarios.
- **Fuentes**: la foto del Catastro (frente de la Calle Real), las fotoesferas de febrero de 2020 desde el cruce
  (chaflán y Salvador), la de marzo de 2019 desde el norte (las volutas), Street View de noviembre de 2024 desde el
  este del Salvador (ese frente y la medianera). Míos: lo bajada que está cada persiana y el dibujo de las volutas.
- **Pruebas** (1/12): `realcasona` 2 de 2 (3519 piezas: 18 huecos, 8 balcones, 5 rejas con crestería, 2 cuerpos de
  esquina; la calle bajo sus frentes entre +0,15 y −0,19; cumbrera a 10,38); `zfight solo=real_casona.gd`: 0,29 m² exactos (cantos del mirador y del zócalo).
- **Fotos**: `guion/fotos/calle_real/casona.jpg`.
- **Respuestas de Luis** (1/12): «Visto bueno»; «Sin azafrán».
- **Sistemas (1/12)**: `cache_casas_check.py` bien con `real_14` a mano (3807 mallas unidas, 4415 casas).

## Elemento 23: la tapia de los corrales, Calle Real 14 A y 14 B (`godot/scripts/real_corral.gd`)

Luis, 1/12/2026, con tres capturas de Street View (noviembre de 2024): «Te ibas a saltar la fachada que hay entre la real 14 y real 16. De esas singularidades que tienen los pueblos, no sé a cual de las casas pertenece».
**Estado: APROBADA el 1/12 (Luis: «Visto bueno»), sin azafrán.**

- **De quién es** (Catastro, preguntando por puntos): no es de ninguna de las dos casas. Son **dos parcelas de suelo
  sin edificar**: «Calle Real 14 A» (4292709VJ5649S, los unos 7,3 m del sur, junto a la casona: la puerta pequeña y
  la portada más alta) y «14 B» (4292710VJ5649S, los unos 4,3 m del norte, junto a la casa ocre: la otra portada). El
  corte entre las dos es aproximado (±0,7 m). El mapa no tenía nada ahí: el hueco daba al solar abierto de la manzana.
- **Cómo es**: una tapia de una planta, de revoco blanco (como la casona) sobre un zócalo gris de 0,75 m, un poco
  **retranqueada** (0,35 m) respecto a las dos casas, con una **albardilla de tejas viejas** a dos aguas (3,45 m la
  pared, 3,82 la cumbrera). Por ella siguen los **cables** que vienen de la fachada de la casona.
- **De norte a sur** (medido en la captura de frente, 154,6 px por metro): la **portada de 14 B** (0,61–3,44 m,
  2,55 m de alta), la **portada de 14 A** (5,45–8,14 m, 2,9 m) y la **puerta pequeña** (10,06–10,74 m, 2,24 m). Las
  portadas: dos hojas de tablas viejas en espiga entre filas de clavos, la parte de abajo de tablas derechas, y un
  **postigo** en la hoja del sur. La puerta pequeña, de **cuarterones de punta de diamante**. Todo cerrado; no se entra.
- El zócalo gris de la casona dobla su esquina en el trozo que deja ver el retranqueo.
- Colisión en toda la tapia (la prueba tira un rayo); por detrás, revoco y las tablas traseras de las hojas.
- **Fuentes**: las tres capturas de Luis (de frente, desde el sur por la puerta de la casona y desde el norte por la
  casa ocre) y el Catastro. Míos: el retranqueo, el grueso de la tapia y la sección de la albardilla.
- **Pruebas** (1/12): `realcorral` 2 de 2 (664 piezas: 3 huecos, 5 hojas, 2 postigos; sus dos extremos en las esquinas
  de las casas del mapa); `zfight solo=real_corral.gd`: 0,08 m² exactos (caras de atrás de las juntas, dentro de las
  hojas).
- **Fotos**: `guion/fotos/calle_real/corral.jpg`.
- **Muebles**: el banco que ya había delante de la puerta de la casona se queda (en las capturas está ahí mismo, entre
  la casona y la puerta pequeña). El macetón de la captura del norte no lo pongo: `props.gd` no tiene macetones.
- **Respuestas de Luis** (1/12): «Visto bueno. Sin azafrán».
- **Para Texturas**: el hueco entre `real_14` y `real_16` es ahora de Pretil (que `alinea.py` ni el horneado metan una
  casa ahí). **Sistemas (1/12)**: nada suyo (paseos, rondas, gacha, muebles) pasaba por el hueco; de acuerdo.

## Elemento 24: la casa ocre de los recercados marrones, `real_16` (`godot/scripts/real_marcos.gd`)

Luis, 1/12/2026: «Sí, sigue» (después de la tapia de los corrales).
**Estado: APROBADA el 1/12 (Luis: «Visto bueno, sin azafrán»).**

- **Qué es**: la casa de dos plantas al norte de la tapia de los corrales (Catastro 4292703VJ5649S, «Calle Real 16»,
  de 1900). Una sola pieza del mapa, entera de Pretil: 11,3 m por la Calle Real. Sin horneado; la línea de Texturas en
  `casas_calles.gd` se cambia por `"real_16": ["obra"]` (la vieja, en las notas compartidas: `real_16_antes_de_pretil.md`).
- **Cómo es**: revoco ocre sobre un zócalo marrón chocolate que se ha caído a trozos hasta el mortero gris (sucio se
  queda sucio), y cada hueco con un **recercado de pintura marrón** cuya cabeza sube en una punta suave.
- **Planta baja**, de norte a sur: ventana con **reja de barrotes y una banda de anillas** (0,53–1,92), la rejilla
  de ventilación, el **buzón verde**, la **puerta de la casa** de dos hojas oscuras con cuarterones sobre su escalón de
  mármol (3,56–4,90), otra ventana con reja (6,36–7,57), un **parche de revoco más nuevo**, la placa del contador y, al
  sur, una **puerta clara de metal y cristal tras barrotes**, metida en el muro sobre su propio escalón (9,14–10,24).
  Las ventanas bajan hasta el zócalo, como en la foto.
- **Arriba**: una ventana ancha con **antepecho de anillas**, el **balcón** (losa fina y barandilla con banda de
  anillas) y otra ventana ancha con antepecho; persianas grises a medio bajar.
- **Tejado**: banda marrón bajo el alero, una crujía de tejas que en su extremo sur baja en **limatesa** sobre la tapia
  (sin hastial) con alero también por ese lado; plano por detrás. Los **cables** suben desde la tapia por el extremo
  sur y siguen hacia el norte bajo la banda.
- El zócalo marrón dobla la esquina sur en el trozo que deja ver el retranqueo de la tapia.
- **Calle**: el **macetón** delante de la segunda ventana (`props.gd`, se puede atropellar) y una **farola de farol**
  en `farola_calle.gd` junto al extremo sur, delante de la tapia de 14 B (en Street View es una farola alta; de farol
  por lo que pidió Luis para toda la calle).
- Medido en Street View de noviembre de 2024 de frente (un plano en ángulo recto con la vista: una sola escala, 63,7 px
  por metro, ±0,1 m), la misma vista inclinada (el alero), la foto del Catastro y las capturas de Luis de la tapia.
  Vivienda: sin negocio, sin horarios. Míos: lo bajada que está cada persiana, las anillas, la forma de los desconchones.
- **Pruebas** (1/12): `realmarcos` 2 de 2 (921 piezas: 7 huecos, 1 balcón, 2 rejas, 2 antepechos; la calle bajo su
  frente entre −0,28 y +0,24; cumbrera a 6,81); `farolas` bien; `zfight solo=real_marcos.gd`: 1,17 m² exactos, todo
  caras de atrás contra la pared (medido antes del último retoque, que sacó la rejilla de dentro del zócalo).
- **Fotos**: `guion/fotos/calle_real/marcos.jpg`.
- **Respuestas de Luis** (1/12): «Visto bueno, sin azafrán».
- **Sistemas (1/12)**: `cache_casas_check.py` bien con `real_16` a mano (3817 mallas unidas, 4424 casas).

## Elemento 25: la Pastelería Dany, `real_18` (`godot/scripts/real_dany.gd`)

Luis, 1/12/2026, con su foto de la tienda: «Si, vamos con 18, la pastelería Andy (que llamaremos pastelería Dany)».
**Estado: APROBADA el 2/12 (Luis: «visto bueno», horario «Vale», «sin azafrán», Agenda «Si»).**

- **Qué es**: la casa de la pastelería (Catastro 4292702VJ5649S, tres inmuebles). En el mapa es una **L**: 7,19 m de
  frente a la Calle Real, entre la torre de ladrillo de la esquina (`real_20`) y la casa ocre (`real_16`), y por detrás
  de la torre sale a la **Calle de Colón** con 14,88 m de fachada propia. Una sola pieza del mapa, entera de Pretil, con
  sus dos fachadas: la línea de Texturas en `casas_calles.gd` (que tenía dos plantas «lado» para Colón) se cambia por
  `"real_18": ["obra"]` (la vieja, en las notas compartidas: `real_18_antes_de_pretil.md`). Sin horneado.
- **Calle Real** (la foto de Luis y Street View de frente, 50,9 px por metro): revoco blanco; abajo la tienda bajo un
  **rótulo frambuesa de cabeza en arco** con «Pastelería Dany» en letra de pincel blanca, «Elaboramos Dulces» debajo y
  dos gorros de cocinero en redondeles blancos; dos escaparates sobre murete de ladrillo naranja y la puerta de cristal
  subida en dos escalones, con cantos azules; al sur la **puerta estrecha de la casa** en su marco azul con remate
  escalonado, la cortina de rayas, el buzón negro y el escalón de baldosa roja. Arriba, dos ventanas de jambas azules
  con las persianas marrones bajadas del todo. Bajantes, cajas y el cable bajo el alero.
- **Calle de Colón** (dos panorámicas de Street View de frente, con la escala sacada de los 14,88 m de la fachada del
  mapa y del Catastro, ±0,3 m): encalada sobre un **zócalo de ladrillo en espiga** con una hilera de azulejitos, y
  cada hueco pintado de **azul añil** por dentro. Desde el este: el **portón viejo de madera** (fila de cristalitos,
  dos hojas de tablas en rombos con clavos, postigo), la **puerta de madera** con **balcón de macetas** encima, la caja
  blanca, el **ojo de buey**, una ventana con **contraventana azul**, dos ventanas tras **rejas llenas de macetas**,
  otra más ancha con persiana marrón, el extractor junto a la torre. El **tramo del este** (sobre el portón) es medio
  metro más alto, con su propio balcón de macetas, una **chimenea azul** y limatesa en su extremo (sin hastial); una
  farola de farol en su brazo de hierro.
- **Alturas**: el alero de la Calle Real es el de `real_16` (su crujía de tejas sigue en esta), y el de Colón el mismo;
  las ventanas de arriba se miden desde el alero hacia abajo y las de abajo desde la calle (el relieve del juego, x2,5,
  hace que Colón suba más de un metro de oeste a este).
- **Tienda**: dentro, tras el cristal, tartas en gradas en el escaparate de la izquierda, la nevera de tartas en el de
  la derecha y el mostrador al fondo (solo dulces, sin figuras). Encendida cuando abre y oscura cuando cierra; no se entra.
  **Horario (mío, a confirmar)**: de lunes a sábado de 9 a 14 y de 17 a 20:30, domingos de 9 a 14:30; en el Modo
  Golismeo, siempre abierta.
- **Calle**: los dos **arbolitos en maceta** delante de la tienda van como «maceton» de `props.gd` (se pueden
  atropellar) con la variante 2, que he pedido a Sistemas: maceta redonda blanca con arbolito; mientras, sale el
  macetón de siempre. La farola alta de la foto está delante de `real_20`: va con ese elemento.
- **Pruebas** (2/12): `realdany` 3 de 3 (1085 piezas: 15 huecos, 2 balcones, 2 rejas, 1 rótulo; sus cuatro esquinas de
  calle en el mapa; un rayo no atraviesa ninguna de las dos fachadas; horario y abierta/cerrada); `zfight
  solo=real_dany.gd`: 0,24 m² exactos (bordes pequeños: la losa del balcón con el hueco, el visillo con el marco).
- **Fotos**: `guion/fotos/calle_real/dany.jpg`.
- **Luis, 2/12**: visto bueno; el horario, «Vale»; «sin azafrán»; en la Agenda, «Si» (la línea, pedida a Sistemas).
- **Sistemas** (2/12): `cache_casas_check.py` bien; la variante 2 del macetón hecha (maceta blanca con arbolito) y la
  línea de la Agenda puesta. **Para
  Texturas**: al este de la fachada de Colón hay una casa baja que el mapa no tiene (no es de este elemento).

## Elemento 26: la torre de ladrillo de la esquina con la Calle de Colón, `real_20` (`godot/scripts/real_torre.gd`)

Luis, 2/12/2026: «Sí, sigue» (después de la Pastelería Dany).
**Estado: APROBADA el 2/12, sin azafrán.**

- **Qué es**: la torre estrecha de la esquina (Catastro 4292701VJ5649S, de 1988; en Street View, la planta baja y dos pisos encima).
  Una sola pieza del mapa, entera de Pretil, con sus dos fachadas: 4,88 m a la Calle Real y 6,05 m a la Calle de Colón.
  La línea de Texturas en `casas_calles.gd` se cambia por `"real_20": ["obra"]` (la vieja, en las notas compartidas:
  `real_20_antes_de_pretil.md`). Sin horneado.
- **Cómo es**: ladrillo visto marrón claro sobre un zócalo de piedra gris; arriba plana, con un remate fino de hormigón
  blanco (sin tejas ni hastial). Las dos paredes que asoman por encima de los tejados de la pastelería, de revoco crema.
- **Calle Real**: una **repisa de hormigón** blanco corrida sobre la planta baja; abajo una ventana ancha tras una **reja
  de barrotes** con la persiana gris bajada, y la **puerta de madera** de la casa con un papel pegado, sobre un escalón
  blanco. Arriba, una ventana por planta (marcos blancos, persianas blancas a medio bajar).
- **Calle de Colón**: la **puerta barnizada de cuarterones** (hoja ancha y hoja estrecha) con su montante de cristal, en
  un marco estrecho de piedra gris con una hilada de ladrillo a sardinel encima; las **cajas de contadores** (dos grises
  arriba, las blancas abajo), un **tubo blanco** y un **cable negro** por la pared, el zócalo de piedra gris desde la
  puerta hasta la esquina con su rejilla; arriba, **dos ventanas por planta** (la del este del primer piso, abierta, con
  su visillo).
- **Calle**: la **farola de farol** de su extremo sur (`farola_calle.gd`, fila `real_20`; en Street View es la farola
  alta que está donde empieza la pastelería, situada cruzando dos panorámicas), la **señal de prohibido** en su poste de
  la esquina y una **jardinera** con su mata delante de la fachada de la Calle Real (`props.gd`, «sign» y «maceton»: se
  pueden atropellar). La señal es la de dirección prohibida, con su barra blanca (variante 3, de Sistemas).
- Medido en Street View de noviembre de 2024: «20 C. Real» de frente (53 px por metro), «2 C. Colón» de frente (81 px
  por metro, la misma panorámica girada e inclinada para las plantas de arriba) y «1 C. Palma» desde el noroeste (toda la
  torre, la repisa, la farola y la señal). El círculo naranja que se ve junto a la esquina es la marca de un sitio de
  Google, no un letrero. Míos: lo bajada que está cada persiana, el papel de la puerta.
- **Vivienda y almacén**: sin negocio, sin horarios.
- **Pruebas** (2/12): `realtorre` 3 de 3 (249 piezas: 9 huecos, 1 reja; sus tres esquinas de calle en el mapa; un rayo
  no atraviesa ninguna de las dos fachadas; jardinera, señal y farola; el remate 2,52 m por encima del alero de la
  pastelería); `farolas` bien; `zfight solo=real_torre.gd`: 0 m² exactos.
- **Fotos**: `guion/fotos/calle_real/torre.jpg`.
- **Luis** (2/12): «Visto bueno, sin azafrán».
- **Sistemas** (2/12): `cache_casas_check.py` bien, con `real_18` y `real_20`. Hizo la variante 3 de «sign» (dirección
  prohibida, con la barra blanca), que es la que lleva la torre.

## Elemento 27: la casa vieja de la Calle del Salvador, `salvador_3` (`godot/scripts/salv_vieja.gd`)

Luis, 2/12/2026: «Podríamos ahora a volver al cruce que tiene con calle Salvador y hacer su parte peatonal también, para
que quede todo el tramo hecho a mano». **Primera casa del tramo peatonal de la Calle del Salvador** (de la Calle de
Ramón y Cajal al cruce con la Calle Real y hasta su final al este).
**Estado: APROBADA el 2/12, sin azafrán.**

- **Qué es**: la casa vacía de dos plantas de la acera norte, entre la de la esquina con Cajal (`salvador_1`) y la óptica
  (`salvador_5`, `optica.gd`). Solo la crujía de la calle (4 m de fondo; detrás, un corral con matojos). La línea de
  Texturas en `casas_calles.gd` se cambia por `"salvador_3": ["obra"]` (la vieja, en las notas compartidas:
  `salvador_3_antes_de_pretil.md`). Sin horneado.
- **Abajo** (encalado, zócalo gris sucio), de oeste a este: un hueco ancho con **persiana roja** de lamas, la **puerta
  vieja** de dos hojas con clavos en su marco de piedra clara, una **puerta tapiada** de ladrillo rojo, la **puerta de
  cristal** de madera marrón sobre su escalón y la **cochera** de tablas marrones.
- **Arriba**: revoco beis gastado, caído a trozos hasta el **ladrillo encalado** (el relieve del ladrillo, sin su color);
  **cinco balcones** encima de los cinco huecos de abajo, con su losa fina y su barandilla de hierro con rizos; cuatro
  con **persiana de madera** (cada una bajada a su altura) y el cuarto acristalado. Dos **cables negros** por la fachada.
  Cornisa de ladrillo con su hilada de dientes de sierra y un faldón de tejas que cae a la calle (los dos vecinos son
  más altos: sin limatesas).
- **Calle**: una **farola de farol** delante, entre los dos primeros balcones (`farola_calle.gd`, fila `salvador_3`; en
  las fotos es un báculo con lámpara redonda) y una **maceta** oscura junto a la puerta tapiada (`props.gd` «maceton»).
- **La cuesta**: la calle sube 1,7 m a lo largo de la fachada (hacia el este). Cada puerta de abajo arranca de la calle
  que tiene debajo; los balcones y el alero van a nivel, como en la casa de verdad.
- Medido en Street View de **marzo de 2013** (es la única que hay de esta fachada): «6 C. Salvador» y «3 C. Salvador»,
  de frente y giradas a lo largo; qué es cada hueco y su orden. Dónde va cada uno: uno debajo de cada balcón, los cinco
  repartidos por los 19,43 m del mapa (la misma lectura de Texturas). Alturas de «6 C. Salvador» inclinada: cabeza de la
  persiana 2,45 m, losas de los balcones 3,6 m, alero 7,7 m. Míos: los trozos caídos del revoco, lo bajada que está cada
  persiana, los clavos, el cristal. Lo naranja del toldo de la foto es de la terraza del bar de enfrente: no va.
- **Vacía**: sin negocio, sin horarios.
- **Ojo**: la versión de Texturas de esta casa (23/11) estaba aprobada por Luis. Texturas (2/12): sus notas decían «Street View
  2024» pero no hay panorámica de 2024 de esta fachada; todas las cercanas son de marzo de 2013.
- **Pruebas** (2/12): `salvvieja` 3 de 3 (956 piezas: 9 huecos, 5 balcones; sus dos esquinas de calle en el mapa; un
  rayo no atraviesa la fachada; maceta y farola); `zfight solo=salv_vieja.gd`: 0 m² exactos.
- **Fotos**: `guion/fotos/calle_real/salvador_vieja.jpg`.
- **Luis** (2/12): «Visto bueno. Sin azafrán». Siguiente: el solar tapiado de la acera sur, con la pintada «VIVA LOS KINTOS».
- **Preguntas a Luis** para el resto del Salvador: el solar tapiado de la acera sur (entre `salvador_10` y `salvador_6`),
  si entran las dos casas de esquina de la Calle de Cervantes (`cervantes_1`, `cervantes_2`) y si se alargan las tiras
  de acera de `real_cruce`.
- **Sistemas** (2/12): `cache_casas_check.py` OK con `salvador_3`.

## Elemento 28: el solar tapiado de la Calle del Salvador, «VIVA LOS KINTOS» (`godot/scripts/salv_solar.gd`)

Luis, 2/12/2026: «Ponte con el solar tapiado. Incluye el graffiti que pone "Viva los Kintos"» (con dos capturas suyas de
marzo de 2013). **Estado: APROBADO el 2/12, con el postigo entornado.** Luis: «Visto bueno. Buena idea lo de dejarlo abierto para ir a por el azafrán. Pero yo pondría cuatro paredes alrededor como la fachada para que el jugador no se salga del mapa "jugable"».

- **Qué es**: el corral de la acera sur entre la esquina del banco (`salvador_10`, `real_esquina.gd`) y la casa del bar
  (`salvador_6`). En el mapa no hay casa: era un hueco abierto de tierra. Sin línea en `casas_calles.gd`, sin horneado;
  `world.salv_solar` (lo construye entre la esquina `(-108.62, 3.4)` del anillo de `salvador_10` y el `o` de `salvador_6`).
- **Cómo es** (de este a oeste, 9,31 m): un **pilar** ancho de ladrillo encalado; el **portón** de dos hojas de tablas
  grises con clavos, bajo una viga oscura, con la **chapa de prohibido aparcar** en la hoja izquierda y un **postigo** en
  la derecha; un pilar estrecho; la **tapia** de ladrillo encalado de 4 m, con el ladrillo rojo al aire abajo donde se
  ha caído la cal. Las **pintadas**: «VIVA LOS / KINTOS» en negro, «1990» en rojo, «Pipe» y «Rafa» en gris viejo
  (Label3D con la Kaushan Script, sombreadas, solo por delante). La chapa azul con el número no va (sin números).
- **El postigo, entornado hacia dentro**: dentro del solar, al pie del costado oeste de la esquina del banco, está el
  **azafrán escondido de `real_esquina`** (aprobado el 30/11). Con todo cerrado no se podría coger, así que el postigo
  queda abierto 72° y se entra por él. La prueba `realesquina` entra ahora por el postigo si está el solar
  (`salv_solar.way_in`; cuatro líneas en `_real_esquina_checks`, en `real/selftest_realesquina_parche.txt`).
- Medido en Street View de marzo de 2013, «3 C. Salvador» girada al sur (las capturas de Luis): 9,35 m de esquina a
  esquina; pilar 0,8 m, portón 3,5 × 3,77 m, pilar 0,64 m, tapia 4,4 m y 4 m de alta; dónde va cada pintada. Míos: las
  tablas, los clavos, el marco del postigo.
- **Pruebas** (2/12): `salvsolar` 2 de 2 (188 piezas; entre sus dos casas del mapa; sus cinco pintadas; no se atraviesa ni
  el portón ni la tapia); `realesquina` 6 de 6 (el azafrán, por el postigo); `zfight solo=salv_solar.gd`: 0 m² exactos.
- **Fotos**: `guion/fotos/calle_real/salvador_solar.jpg`.
- **Luis** (2/12): aprobado, el postigo entornado; el corral, cerrado por sus cuatro lados con tapia como la de la fachada.
- **El corral cerrado** (hecho el 2/12, `_corral()`): tres tapias encaladas más, por dentro de las casas de al lado (de 3 a
  15 cm de su línea), por el costado oeste del banco hasta su esquina de atrás `(-110.73, 17.95)`, de ahí a la esquina de
  atrás de la casa del bar `(-119.18, 21.32)` y por su costado este hasta la calle; un pilar en cada esquina de atrás. Tan
  altas como la fachada (un centímetro menos; el suelo de dentro sube hasta 0,99 m). La parte de atrás de la fachada,
  encalada también. `salvsolar` 3 de 3 (16 de 16 salidas tapiadas desde el centro), `realesquina` 6 de 6, `zfight` 0 m².
  Fotos: `guion/fotos/calle_real/salvador_solar_corral.jpg`.
- **Dentro del corral** (Luis, 2/12: «El corral así cerrado está perfecto. Falta algo de mala hierva, suelo tirando a
  verde musgo y algún árbol viejo. Y el azafrán oculto más centrado»; `_huerto()`): suelo de **musgo** (una lámina 5 cm
  sobre la tierra, de tapia a tapia), **46 matas** de mala hierba (más junto a las tapias, alguna con un cardo seco) y un
  **árbol viejo** de tronco torcido y tres ramas (5,5 m, al fondo, a mano en el propio solar: no entra en los árboles del
  pueblo). El **azafrán escondido de `real_esquina`** pasa al centro del corral (`SAFFRON_ALONG` 8,5 y `SAFFRON_OFF` 4,2 en
  `real_esquina.gd`; antes al pie del costado del banco). `salvsolar` 4 de 4, `realesquina` 6 de 6, `zfight` 0 m².
  Fotos: `guion/fotos/calle_real/salvador_solar_huerto.jpg`. **Luis, 2/12: «Vale»** (aprobado así).
- **Para Sistemas**: nada de caché (no cambia ninguna casa del mapa).

## Elemento 29: las tiras de acera hasta el final de la zona peatonal (`godot/scripts/real_cruce.gd`, `real_entrada.gd`)

Luis, 2/12: «Alarga las tiras de acera hasta donde salga en las fotos de maps. La idea es hacer a mano toda la zona peatonal, si queda alguna casa hay que ponerse con ella».

- Fotos (Street View): «20 C. Real» nov 2024 (norte, hasta el cruce de Colón y La Palma), «8 C. Real» nov 2024 y «2 C. Real» mar 2013 (sur, hasta la trompeta del Teniente Infante), «6 C. Salvador» y «4 C. Salvador» mar 2013 (oeste, hasta el paso de cebra donde sigue el asfalto), «13 C. Salvador» y «19 C. Salvador» nov 2024 (este, pasada la boca de Cervantes, hasta la plaza del final). En todas el mismo carril estrecho de adoquín gris con su borde claro y ladrillo hasta las casas.
- En el juego `empedrado.gd` abre el adoquín hasta 4,6 m donde la calle es ancha (el final norte, los últimos 20 m del sur, los últimos 30 m del Salvador oeste y todo el Salvador este). `real_cruce.gd` ya no se para en el primer nodo estrecho: sigue cada calle hasta su fin (`_next_road` cruza el corte del mapa en la boca de Cervantes), carril `MINE` 1,4 a cada lado; el Salvador este, de `MOUTH` 1,6 a `MINE` en 13 m. Al sur para `SHY` 0,5 m antes de `real_entrada.NORTH` y su final se hunde bajo la rampa de aquella.
- El ladrillo se corta donde empieza el asfalto de las calles con coches (`_read_asphalt`: octógonos en los nodos y bandas entre ellos, como `world.gd _ribbon`, a la altura del suelo, debajo de esto). Por eso en la boca de Cervantes queda el círculo de asfalto que ya había en medio del carril.
- `real_entrada.gd`: `_setts_at` da el carril estrecho (`LANE` 1,4); la trompeta suma lo que falta para acabar en los mismos puntos del bordillo. La tapa redonda del oeste (98,2) queda ahora en el ladrillo.
- Esquinas: SW y WN idénticas; NE 0,97 → 1,24 m de paso y ES 1,76 → 1,91 (el carril este ya no se abre). Tapas y rejillas siguen en su sitio.
- `realcruce` 4 de 4 (N 59,0, E 95,0, S 99,3, W 59,3 m; 1081 m²), `realentrada` 5 de 5, `zfight solo=real_cruce.gd` 0 m². Foto: `guion/fotos/calle_real/tiras_hasta_el_final.jpg`.
- Luis (2/12), con la foto de la boca de Cervantes: «Falta esta zona con acera empedrada no?». `world.gd` empieza el asfalto de Cervantes en un nodo del centro del Salvador (un octógono de 2,5 m sobre el carril). Ahora `_mid_street` reconoce esos nodos (en el centro de una de nuestras calles y lejos de su final): sobre ese asfalto van el adoquín del carril (`_mouth_setts`, material «adoquin» con los mismos metros que `empedrado.gd`) y el ladrillo, hasta la línea de casas (clr del nodo + `EDGE` 0,3). Más allá queda el asfalto de Cervantes. Foto: `guion/fotos/calle_real/cervantes_boca.jpg`. `realcruce` 4 de 4, `zfight` 0 m².
- Luis (2/12), con cuatro fotos de noviembre de 2024: «En calle Cervantes se extiende hasta poco antes de llegar a Teniente Infantes». Texturas la horneó como la Calle de las Monjas: `PAVED_STREETS` ('Calle de Cervantes', (4.4, 81.5), (-36.1, 9.5)), con un nodo nuevo en (4.5, 81.4) al paso de cebra; paved 3, sigue con coches. `real_cruce.gd` no recorta su ladrillo por una calle empedrada; en su boca pone el adoquín del carril del Salvador sobre el asfalto y el ladrillo de Cervantes, y el carril de Cervantes (1 cm más alto) entra en el del Salvador. Foto: `guion/fotos/calle_real/cervantes_empedrada.jpg`. `realcruce` 4 de 4, `zfight` 0 m².
- Luis (2/12): «Tienen como líneas de otro color cruzando no? Eso no está en las originales». Eran las texturas: `tools/empedrado_tex.py` dejaba una franja de junta en un borde de cada baldosa de 2 m. Corregido y rehechas las tres (ver PROJECT_STATE). Foto: `guion/fotos/calle_real/empedrado_sin_rayas.jpg`.
- Sistemas (2/12) rehizo `godot/data/aceras_suelos.json` por las tiras (18 suelos a otra altura, 4 cuadros que faltaban): `aceras-suelos` 12 de 12.
- **APROBADO por Luis el 2/12**: «Así tiene mucha mejor pinta. Visto bueno» (tiras, boca y Calle de Cervantes, texturas sin rayas). Las filas claras siguen solo en las esquinas.
- Casas sin hacer a mano en la zona peatonal: salvador_1, 4, 6, 11, 13, 15, 17, 19, 21 (¿23?) y las fachadas al Salvador de cervantes_1 y cervantes_2.

## Elemento 30: las casas 4 y 6 de la Calle del Salvador, `salvador_4` y `salvador_6` (`godot/scripts/salv_cuatro.gd`, `salv_bar.gd`)

Luis, 2/12/2026: «Vamos con 4 y 6», con diez fotos suyas de Street View de **marzo de 2013** («4 C. Salvador» y «6 C.
Salvador»). Acera sur, entre la casa alta de la esquina con Cajal y el solar tapiado (elemento 28).
**Estado: APROBADAS por Luis el 2/12 («Visto bueno»).**

- **Las dos**: sus líneas de Texturas en `casas_calles.gd` cambian por `["obra"]` (las viejas, en las notas compartidas:
  `salvador_4_antes_de_pretil.md`, `salvador_6_antes_de_pretil.md`). Sin horneado. Cada una con su marco: origen en el
  extremo este de su fachada (el `o` del mapa), +x hacia el oeste. La calle baja 1,2 m de la esquina del solar a la de
  Cajal: cada puerta arranca de la calle que tiene debajo; pisos, balcones y aleros a nivel.
- **Casa 4** (`salv_cuatro.gd`, dos plantas): abajo, **plaqueta de gres** marrón rojizo moteado de 20 cm (textura
  pintada por código: `tools/calle_real/texturas_salv46.py` → `gres_salv4.png`) con un **zócalo de tres bandas**,
  verde, raya blanca y rojo; de este a oeste, el **hueco de la tienda** con dos **persianas crema** bajadas en su marco y
  poste de mármol, bajo una **banda roja** con el nombre del súper, «**SIMPAR**» (de Luis: «En vez de SPAR diremos
  SIMPAR»), y su chapa blanca con un aro verde y un arbolito; una **ventana con
  reja blanca** y la persiana bajada; la **puerta de casa** de dos hojas de cuarterones barnizados, marco y escalón de
  mármol. Arriba, la **losa** chapada de gres por toda la fachada: al este un **balcón de barandilla blanca** de barrotes
  con platillos, delante de una pared de plaqueta roja anaranjada, una puerta de balcón con su persiana y un farolillo; al
  oeste la **galería de aluminio blanco** (panel ondulado abajo, cuatro ventanas con sus lamas). Alero de tejas que sale
  hasta cubrir el balcón, sobre un **sofito de hormigón** oscuro; faldón a la calle, plano detrás.
- **Casa 6** (`salv_bar.gd`, tres plantas, **el café-bar**): abajo ladrillo **crema**; de este a oeste, una **verja de
  tijera** de hierro gris verdoso delante de un portal oscuro; el **portal del bar**, hondo (1,25 m), forrado de
  travertino, **tres escalones** a la puerta de marcos verdes, carteles en su costado; un **toldo naranja** con su
  festón sobre la puerta y la verja; el **rótulo** largo, crema a salmón, «**Onis Café**» en verde de letra de rotulista
  (de Luis: «En vez de Rollings diremos Onis»); el **ventanal** de marcos verdes, esmerilado abajo, en su marco de
  travertino; el **escudo** en su palomilla de hierro, de canto a la calle, «CAFÉ ONIS BAR» por las dos caras; junto a
  la verja, el cartelito negro de otro bar, «BAR DE COPAS · el eslabón» (de Luis: «En vez El Escalón diremos El
  Eslabón»); los
  **contadores**; la **puerta de los pisos** con su **cortina de rayas** de colores, marco y escalón de mármol. En la
  calle, **dos barricas** de mesa y **dos mesas altas** redondas de metal (cada una con su sólido). Arriba, ladrillo
  **naranja**: al oeste un **cuerpo volado** de 0,5 m con un ventanal por planta (poste oscuro en medio, persiana casi
  bajada, vierteaguas blanco, sardinel debajo); al este un **balcón por planta** de antepecho macizo de ladrillo con
  albardilla blanca (el de abajo con su barandilla negra fina encima), puerta con persiana y el **aparato del aire**.
  Alero sobre sofito blanco, faldón de tejas a la calle, **chimenea** detrás.
- **Horario del bar** (mío): todos los días de 8:00 a 15:30 y de 18:00 a 24:00 (luz cálida tras el cristal de arriba
  del ventanal y el de la puerta; cerrado, cristal oscuro). En el Modo Golismeo, siempre abierto.
- **Fuera de la foto / míos**: el dibujo de la chapa del súper, el horario, cuánto baja cada persiana, el gres pintado, las
  barricas iguales.
- **Pruebas** (2/12): `salv46` 3 de 3; `zfight solo=salv_cuatro.gd` y `solo=salv_bar.gd`: 0 m² (arreglados el alero,
  los escalones, los vierteaguas y los costados de la galería).
- **Fotos**: `guion/fotos/calle_real/salvador_4_6.jpg`.
- **Azafrán**: ninguno (Luis, 2/12: «Sin azafrán»).
- **Sistemas** (2/12): `cache_casas_check.py` CACHE CASAS OK (el pueblo sale igual con la caché apagada, escrita y leída).

## Elemento 31: la casa de la esquina del Salvador con la Zaragoza, `salvador_1` (`godot/scripts/salv_esquina.gd`), y la cochera del hueco

Luis, 2/12/2026: «Seguimos» (tras las casas 4 y 6): la última casa del brazo oeste, acera norte, entre la Calle de
Zaragoza y la casa vieja vacía (elemento 27, `salvador_3`). Luego, con una captura suya de Street View de 2024 («2 C.
Zaragoza»): «Creo que falta esto en ese hueco que hay» (la cochera de al lado de la puerta del corral).
**Estado: APROBADA el 2/12** (Luis: «Por lo demás visto bueno»).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_1_antes_de_pretil.md`). Sin horneado. Marco: origen en la esquina (el `o` del mapa), +x hacia el este por
  el Salvador; la fachada de la Zaragoza con su propio marco (del extremo norte a la esquina, +z al oeste). La esquina
  no es recta (unos 77°).
- **El volumen** (la parcela del mapa es mucho más que la casa): la casa alta, tres plantas, 4,3 m de fondo junto a la
  Zaragoza y 7,2 m desde el metro 5 hacia el este (hasta el patio de luces; azotea detrás del caballete, con su
  pretil); en la Zaragoza, detrás de ella, un **edificio de dos plantas de ladrillo naranja** (una ventanita, el
  contador) y la **tapia del corral** del mismo ladrillo con su **portón de tablas marrones** y su machón; el resto de
  la parcela (detrás de la casa vieja y del edificio de ladrillo), bajo, a 3 m.
- **La casa alta**: revoco blanco; cada ventana en un **marco de ladrillo amarillo en adaraja**, con dintel y alféizar
  de ladrillo; una **banda de ladrillo** sobre el bajo y otra bajo las ventanas de la segunda planta; persianas claras
  bajadas a medias, aluminio blanco, un **aparato del aire** en cada fachada. **Alero de madera** con canecillos,
  tablazón y tabica; **faldón de tejas al Salvador, con limatesa en la esquina** que vuelve a la Zaragoza (nada de
  piñón a la calle); al este, el hastial contra la casa vieja. Placas de las calles en la esquina («CALLE DEL
  SALVADOR», «CALLE DE ZARAGOZA»).
- **El bajo**, de granito pulido rosado: en el Salvador, desde la esquina, la **puerta de cristal de la inmobiliaria** y
  su **escaparate de anuncios** (hojas blancas con su foto de colores, sin letras ni caras) bajo un rótulo oscuro
  «INMOBILIARIA»; el **escaparate de la joyería** con sus baldas de oro y plata y su **puerta de cristal**, bajo el
  rótulo blanco «**JOYERÍA - RELOJERÍA**»; todo ello bajo un **toldo granate largo** de festón sobre **tres postes
  blancos** en la calle (cada uno con su sólido). Luego el **portal de los pisos**: dos hojas barnizadas de cuarterones,
  montante de cristal con barrotes, marco y escalón de mármol, y su **cancela de hierro abierta**, una hoja a cada lado
  contra la pared. En la Zaragoza, el otro escaparate de la inmobiliaria con su rótulo.
- **Los nombres** (de Luis, 2/12): «**Sergi Gestión** en vez de Serfi Gestión», en la franja azul al pie de los dos
  escaparates de la inmobiliaria («Sergi» en blanco, «Gestión» en naranja, como en la foto), con su rótulo «INMOBILIARIA»;
  «El de la joyería está bien así»: solo «JOYERÍA - RELOJERÍA», sin nombre propio.
- **La cochera del hueco** (de Luis): en el mapa no hay casa entre la puerta del corral y la casa de la Zaragoza de al
  lado (`zaragoza_8`): un hueco de 3,7 m de frente. Va en el mismo `salv_esquina.gd`, con la parcela puesta a mano
  (`GZ_PLOT`, los puntos de las dos vecinas): dos plantas de ladrillo naranja, la **cochera abierta** (2,15 m de ancho,
  2,6 de hondo, encalada por dentro, suelo de hormigón; se entra andando o en coche), una banda de hormigón encima, un
  **tejadillo de uralita** a la calle con sus ondas y una bajante en el machón; detrás, un cobertizo bajo hasta el fondo.
- **La señal de dirección prohibida** junto al portón ya la pone `detalles.gd` (las cosas de la Calle de Zaragoza, a
  8 m): no se duplica. (En el `detalles.gd` es la variante 0, el disco rojo; la foto de 2024 tiene la barra blanca:
  eso es de Sistemas.)
- **Fuera de la foto / míos**: los fondos de las partes de atrás, las alturas (desde las puertas), cuánto baja cada
  persiana, las hojas del escaparate, las joyas, la cochera por dentro.
- **Pruebas** (2/12): `salv1` salv1 3 de 3; `zfight solo=salv_esquina.gd`: 0 m² (arreglados la bajante del aire contra
  la banda y el suelo de la cochera).
- **Fotos**: `guion/fotos/calle_real/salvador_1.jpg`.
- **Azafrán**: ninguno (Luis, 2/12: «Visto bueno sin azafrán»).
- **Sistemas** (2/12): `cache_casas_check.py` con `salvador_1` en `["obra"]`: CACHE CASAS OK. Tiene apuntada la cochera
  hecha a mano; la señal de la Zaragoza a 8 m ya es la de dirección prohibida
  (variante 3; Luis: «Solo esa barra»).

## Elemento 32: la casa 11 de la Calle del Salvador, la del «SUPER BAZAR», `salvador_11` (`godot/scripts/salv_bazar.gd`), con su edificio de la Calle de Colón

Luis, 2/12/2026: «Siguiente» (tras la casa de la esquina con la Zaragoza). Brazo este, acera norte, entre la casa
baja del oeste y la casa blanca 13 (`salvador_13`). La parcela del mapa llega por detrás hasta la **Calle de Colón**:
allí el mismo bazar tiene su puerta de atrás, en un edificio del mismo estilo que hace esquina redonda con el
**Callejón del Parto**. Van los dos.
**Estado: APROBADA el 2/12** (Luis: «Ponle modo abierto/cerrado al super bazar en horario comercial, sin azafrán. Por lo
demás visto bueno»). **Sin azafrán.**

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_11_antes_de_pretil.md`). Sin horneado. Marco: origen en el extremo oeste de la fachada del Salvador (el `o`
  del mapa), +x hacia el este. **Ojo**: el `len` del mapa (17,73) se queda 24 cm corto de la esquina de la parcela
  (17,97, el `o` de la casa 13): el script toma el final de la parcela. Las piezas de la parcela se eligen por sus
  puntos (no por su orden): la de la fachada, la de Colón y un bloque pequeño en medio (bajo, 3,5 m: no se ve desde
  ninguna calle).
- **Salvador**: tres plantas de revoco terracota sobre un bajo de **arenisca**: **pilastras acanaladas** con capitel bajo
  un **entablamento** corrido; de oeste a este, el **portal de los pisos** bajo un **arco rebajado con clave** (zaguán
  de mármol, las dos **cancelas de hierro abiertas** contra los lados, los buzones, la puerta de madera al fondo); el
  primer escaparate del bazar con su rótulo naranja; el **arco del bazar**: la puerta abierta a los géneros, un machón
  acanalado, un escaparate estrecho y el **montante de cristal**; el **escaparate largo** con la placa negra
  «PAPELERÍA / CALZADOS» y «**SUPER BAZAR**» en grande. Arriba, cinco ejes por planta (balcón, ventana, balcón, ventana,
  balcón): **marcos de arenisca con orejetas**, ventanas con alféizar sobre dos ménsulas, **balcones de losa moldurada**
  con barandilla negra; aluminio blanco y persianas blancas a medias; imposta bajo la segunda planta; **cornisa de
  piedra**; faldón de tejas a la calle. El **poste de madera** del teléfono al oeste con sus cables (con su sólido), la
  caja blanca y el mazo de cables por la fachada; un **banco** y una **papelera** en la calle al este (`extra_props`).
- **Colón** (con su propio marco en cada fachada): el mismo revoco, una **banda de arenisca** sobre el bajo y otra bajo la
  segunda planta; desde la esquina, la **puerta de la esquina**, el **escaparate de atrás del bazar** tras una
  persiana gris con «SUPER BAZAR» desvaído, una puerta gris, la **puerta de cristal bajo un arco** con dos pilastras,
  el otro escaparate tras su persiana («HIPER BAZAR»), una ventana pequeña y, al final, la **cochera marrón** (con su
  placa de vado) bajo el balcón; arriba, **balcones redondos** que abrazan la esquina en las dos plantas (dos puertas
  en cada una), tres ventanas y un balcón por planta en Colón; en el Parto, la **cochera blanca** y una ventana por
  planta; el costado oeste, sobre la tapia gris del vecino, en revoco;
  **alero ancho sobre tablazón oscura** por todas sus fachadas. El chaflán del mapa es asimétrico: la esquina redonda
  es tangente a las dos fachadas (empieza en el chaflán por Colón).
- **Fuera de la foto / míos**: los fondos, el zaguán por dentro, los géneros de los escaparates, cuánto baja cada
  persiana, las alturas de las plantas de Colón, el bloque del medio, dónde cae cada hueco de Colón (de fotos de lado).
- **Horario** (`HOURS`, `open_at`, `set_open`): lunes a sábado 9:30–14:00 y 17:00–21:00, domingo 10:00–14:00 (míos); siempre abierto en Modo Golismeo. Cerrado, bajan
  cuatro persianas grises en el Salvador (la puerta y el ventanuco del arco, los dos escaparates bajo sus rótulos; nodo
  «Cerrado»). Las de Colón siguen siempre bajadas, como en Street View. No se entra (es decorado).
- **Al oeste**: la parcela siguiente del Salvador es un bloque gris sin casa en el mapa (sin id); no lo he tocado.
- **El nombre**: «SUPER BAZAR» es genérico y va tal cual; si Luis quiere otro, se cambia.
- **Pruebas** (2/12): `salv11` 3 de 3 (2146 piezas, 37 huecos, 10 balcones); `zfight solo=salv_bazar.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/salvador_11.jpg`.
- **Ya no pendiente** (Luis, 2/12: visto bueno, sin azafrán; el nombre se queda): antes se propuso el azafrán en el suelo, al pie del poste de madera del extremo oeste, en la calle.
- **Sistemas** (2/12): `cache_casas_check.py` bien con `salvador_11` en `["obra"]`.
- **La acera de Colón**, a mano en `salv_bazar.gd` (`_acera_colon`): `casas.gd` sólo pone acera en la fachada principal,
  y la Colón del mapa mide 7,5 m con su eje a 3,2 m de la fachada, pero el asfalto se dibuja más estrecho
  (`MapData.fitted_hw`, unos 1,9 m), así que queda en torno a un metro hasta la pared. La acera (baldosa clara +
  bordillo, como la de `casas.gd`) va de la pared al borde del asfalto dibujado, por Colón y la esquina, donde hay sitio
  (14,4 m). No está en la hoja de aceras de `lotes.gd` (los pies no bajan a ella: va 3 cm sobre el suelo) y los coches
  la siguen tomando por calle. Texturas no estrecha la Colón en el horneado: se lo propone a Luis aparte.

## Elemento 33: la casa 13 de la Calle del Salvador, `salvador_13` (`godot/scripts/salv_trece.gd`)

Luis, 2/12/2026: «Sigue con la 13». Brazo este, acera norte, entre la casa del Super Bazar (`salvador_11`) y la 15.
**Estado: APROBADA por Luis el 2/12 («Visto bueno. Sin azafrán»). Sin azafrán.**

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_13_antes_de_pretil.md`). Sin horneado. Marco: origen en el extremo oeste de la fachada (el `o` del mapa), +x
  hacia el este. Una sola pieza; el `len` del mapa (7,37) coincide con la parcela.
- Tres plantas. **Bajo de ladrillo caravista claro** hasta el primer piso; de oeste a este: dos tubos blancos por la
  esquina, el **local metido en el ladrillo** (unos 45 cm) con su carpintería de madera marrón: puerta estrecha con
  montante y un paño ancho **empapelado por dentro** (el local está vacío), un machón con la **trampilla del contador**
  forrada de ladrillo y otra pequeña al pie, y la **puerta de la casa en su porche** (unos 65 cm): dos hojas negras de
  cuarterones bajo un montante oscuro, escalón de mármol blanco, aldaba dorada. Una placa de alarma blanca con banda
  roja (sin nombre), el mazo de cables a lo largo del ladrillo y la caja blanca.
- Arriba, **revoco blanco**: en el primer piso **dos balcones** sobre losa blanca con remate de baldosa, barandilla de
  hierro negro de barrotes con panza; las puertas en **recercado de ladrillo marrón** (la del oeste tras la persiana de
  madera bajada del todo; la del este acristalada, persiana subida). En el segundo, **dos ventanas** con el mismo
  recercado y alféizar de ladrillo (la del oeste bajada, la del este a medias). **Cornisa de ladrillo** en tres hiladas
  voladas, **canalón gris**, faldón de tejas a la calle y la **bajante** en el extremo este.
- **Fuera de la foto / míos**: los fondos del local y del porche (medidos a ojo de dos fotos de lado), cuánto baja cada
  persiana, las hiladas de la cornisa, el tejado (desde la calle no se ve).
- **Cartel «CASA COMPLETO»** (Luis, 2/12, con su foto: «Falta el banderín y el cartel de casa completo»): tabla roja
  colgada en banderola de una escuadra de hierro en el último machón del bazar (lado oeste), con las letras por las dos
  caras. El banderín de fiestas de la boca de la Calle de Cervantes es la pancarta común (ver «Las pancartas de
  fiestas», abajo). Los dos tubos blancos de la esquina van sobre el machón de la casa 11, como en la foto.
- **No puesto**: el número de la casa.
- **Sin horario**: el local está vacío y empapelado; no abre ni cierra.
- **Pruebas** (2/12): `salv13` 3 de 3 (6 huecos, 2 balcones; el cartel; las pancartas); `zfight solo=salv_trece.gd`
  y `solo=pancarta.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/salvador_13.jpg` (rehecha con el cartel y la pancarta) y `pancartas.jpg`.
- **Azafrán**: ninguno (Luis, 2/12).
- **Sistemas** (2/12): `cache_casas_check.py` bien con `salvador_13` en `["obra"]`.

## Elemento 34: la casa 15 de la Calle del Salvador, `salvador_15` (`godot/scripts/salv_quince.gd`)

Luis, 2/12/2026: «Sigue con la 15». Brazo este, acera norte, en la **esquina del Callejón del Parto** (sus dos fachadas).
**Estado: APROBADA por Luis el 2/12 («Muy buen trabajo. Visto bueno»).**

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_15_antes_de_pretil.md`). Sin horneado. Marco: origen en el extremo oeste de la fachada del Salvador, +x
  hacia el este; la del callejón va de la esquina hacia el norte (16 m según el mapa).
- Tres plantas. **Bajo enfoscado en crema** sobre un **zócalo de mampostería**; las dos plantas de arriba de **ladrillo
  caravista naranja**, que **vuelan unos 22 cm** sobre las dos calles encima de una hilada de ladrillo a sardinel.
- **Al Salvador**: la puerta de la casa en un paño de ladrillo al oeste (negra, la parte de arriba acristalada tras
  hierro, escalón de mármol), dos ventanas con **reja negra** y la persiana marrón bajada, la **placa «Calle Salvador»**
  junto a la esquina. Arriba, en cada planta un **balcón largo** en los dos tercios del oeste con **barandilla de
  aluminio blanco**, cerrado al este por una **celosía de ladrillo**; detrás, puertas blancas con persiana; en el primero
  un **toldo de rayas** echado, en el segundo el toldo recogido. Al este, una ventana (primero) y un balcón estrecho
  (segundo).
- **Al Callejón del Parto**: tres ventanas con reja abajo; cuatro ventanas por planta arriba, las del segundo con
  **recercado blanco** y clave; la bajante al final, al norte.
- **Azotea** detrás de un peto de ladrillo con albardilla blanca; encima, por la vista de satélite, **ocho placas
  solares** y un **casetón** blanco de la escalera.
- **Acera del Callejón del Parto**, a mano junto a la pared (14 m): el asfalto dibujado llega a 0,4–0,8 m de ella, como
  en la Calle de Colón de la casa 11; la calle no se estrecha.
- **Farola** en la esquina (en las fotos, un brazo desde la esquina): un farol de `farola_calle.gd`, como quiere Luis.
- **Fuera de la foto / míos**: las medidas a ojo, las puertas de los balcones (oscuras en las fotos), cuánto baja cada
  persiana, dónde va el casetón, la bajante.
- **No puesto**: el número de la casa.
- **Pruebas** (2/12): `salv15` 3 de 3 (20 huecos, 3 balcones, 2 celosías; no se entra por ninguna de las dos calles; la
  acera del callejón, las placas, la farola);
  `zfight solo=salv_quince.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/salvador_15.jpg`.
- **Azafrán**: ninguno (Luis, 2/12: «Sin azafrán»).
- **Sistemas** (2/12): `cache_casas_check.py` bien con `salvador_15` en `["obra"]`; `aceras-suelos escribe` hecho (12/12).

## Elemento 35: la casa 17 de la Calle del Salvador, `salvador_17` (`godot/scripts/salv_diecisiete.gd`)

Luis, 2/12/2026: «Sin azafrán. Empieza la 17». Brazo este, acera norte, en la **otra esquina del Callejón del Parto**
(enfrente de la 15, al este del callejón; sus dos fachadas).
**Estado: APROBADA** (Luis, 2/12: «Visto bueno. Sin azafrán»).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_17_antes_de_pretil.md`). Sin horneado. Marco: origen en la esquina (extremo oeste de la fachada del
  Salvador), +x hacia el este; la del callejón va de la esquina hacia el norte (10,76 m según el mapa).
- Dos plantas de **enfoscado salmón claro despiezado en sillares** (líneas finas), zócalo de **plaqueta de piedra** con
  remate blanco, **pilastras blancas** en las esquinas.
- **Dos cuerpos al Salvador**: el de la esquina, más bajo (3,96 m de frente), con un **faldón de teja que cae al
  callejón**, rematado en limatesa sobre el Salvador, alero de **bolas de cerámica blanca**; el del este más alto, con cornisa
  blanca y **peto** con albardilla (azotea detrás).
- **Al Salvador**: caja del contador; puerta de madera con escalón; ventana con reja; arriba **tres balcones** de hierro
  (el de la esquina liso, los dos del este de barrotes panzudos) con **macetas** (16) y persianas ocres.
- **Al Callejón del Parto**: imposta blanca entre plantas; tres ventanas con reja abajo, tres arriba.
- **Acera del callejón** a mano junto a la pared (en la foto hay acera de ~0,8 m; el asfalto dibujado queda a 0,4–0,8 m:
  una tira pareja de ~0,55 m con bordillo, como la de la 15 enfrente; el mapa no se toca, pero al norte el bordillo
  pisa el asfalto dibujado hasta ~0,18 m).
- **Fuera de la foto / míos**: las medidas a ojo, la azotea del cuerpo este, cuánto baja cada persiana.
- **No puesto**: el número de la casa.
- **Pruebas** (2/12): `salv17` 3 de 3 (11 huecos, 3 balcones, 16 macetas; no se entra por ninguna calle; la acera);
  `zfight solo=salv_diecisiete.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/salvador_17.jpg`.
- **Azafrán**: ninguno (Luis).
- **Comprobado por Sistemas** (2/12): CACHE CASAS OK; `aceras-suelos escribe` hecho (12/12).

## Elemento 36: la casa 19 de la Calle del Salvador, `salvador_19` (`godot/scripts/salv_diecinueve.gd`)

Luis, 2/12/2026: «Siguiente» (tras la 17). Brazo este, acera norte, **entre la 17 y la 21** (sigue siendo tramo
peatonal; la calle deja de serlo un poco más al este).
**Estado: APROBADA** (Luis, 2/12: «Visto bueno. Sin azafrán. Siguiente»).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_19_antes_de_pretil.md`). Sin horneado.
- **La parcela llega a la Calle de Colón**: el mapa le da un segundo trozo allí (7,38 m de fachada), y en el Street View
  («12 C. Colón») es una casa vieja con los mismos carteles de SE VENDE de la misma inmobiliaria: la misma finca. Como
  `["obra"]` le quita a casas.gd los dos trozos, la hago también, sobre su propio suelo (0,98 m más alto que el del
  Salvador).
- **Al Salvador**: dos plantas de enfoscado blanco roto cálido, viejo; zócalo más gris con manchas de humedad; alero de
  dos hiladas de teja vieja en voladizo y un faldón de teja que cae a la calle (4,5 m de fondo, cumbrera a 6,95 m);
  detrás, azotea más baja. Abajo, la puerta con una **cortina de tiras grises y blancas** y escalón, la ventana con
  **reja tupida** junto a la bajante del extremo este; **señal de dirección prohibida** en una ménsula encima, mirando a
  los coches que suben por el este. Arriba, dos ventanas altas y hondas con recercado liso, **persianas verdes de
  lamas** bajadas del todo, una **barandilla baja** de hierro en cada una con un cartel **SE VENDE** colgado. Cables
  por la fachada.
- **A Colón**: casa más vieja y baja, enfoscado desconchado sobre un **zócalo de cemento oscuro**, **puerta vieja de
  tablas** de dos hojas, ventana con reja (con cartel), dos ventanas arriba con persiana blanca y barandilla baja (cartel
  en la del oeste), alero de teja; tejado a un agua hacia Colón.
- **Acera de Colón** a mano junto a la pared (casas.gd no dibuja nada de una casa hecha a mano): el asfalto dibujado
  queda a ~0,5 m; una tira pareja de ~0,55 m con bordillo, como la de la 17 (el bordillo pisa el asfalto unos 8 cm;
  la calle no se estrecha). En el Street View hay acera ahí.
- **Carteles**: banda roja «SE VENDE», «TEL.» y un garabato donde va el número (sin teléfono ni inmobiliaria, como los de
  casas.gd).
- **Fuera de la foto / míos**: las medidas a ojo, el fondo del faldón y las azoteas de detrás (satélite poco claro), las
  traseras.
- **No puesto**: los números de las casas.
- **Pruebas** (2/12): `salv19` 3 de 3 (8 huecos, 4 carteles, el trozo de Colón hecho, no se entra por ninguna de las dos
  calles, cumbrera 6,95, acera de Colón 7,4 m);
  `zfight solo=salv_diecinueve.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/salvador_19.jpg`.
- **Azafrán**: ninguno (Luis).
- **Comprobado por Sistemas** (2/12): CACHE CASAS OK; `aceras-suelos escribe` hecho (12/12).

## Elemento 37: la casa 21 de la Calle del Salvador, `salvador_21` (`godot/scripts/salv_veintiuno.gd`)

Luis, 2/12/2026: «Visto bueno. Sin azafrán. Siguiente» (tras la 19). Brazo este, acera norte, **entre la 19 y la 23**:
la última casa del tramo peatonal por este lado (la calle pasa a ser de coches justo al este de ella).
**Estado: APROBADA** (Luis, 3/12: «Visto bueno, sin azafrán»).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `salvador_21_antes_de_pretil.md`). Sin horneado. Un solo trozo en el mapa.
- Street View «21 C. Salvador» (noviembre de 2024).
- **Planta baja**: enfoscado crema sobre un **zócalo de losas de granito gris**, con caja de contador y rejillas. De
  oeste a este: ventana con reja, **puerta de hierro** con su cancela, un **porche hondo** (1,2 m) con **cancela de
  hierro en arco** y rizos, suelo de baldosa, la puerta de madera de la casa al fondo con escalón y **dos macetas**, y
  dos ventanas anchas con reja. Persianas blancas bajadas a medias, alféizares claros.
- **Planta alta de ladrillo naranja en vuelo** (0,5 m sobre la calle): una banda de ladrillo a sardinel al pie, su
  techo por debajo y los **cables** colgados de gancho en gancho. Dos ventanas con persiana blanca y alféizar de ladrillo
  a sardinel, y la **puerta del balcón** con un balcón corrido y su barandilla; encima del balcón el **antepecho sale
  más** (un cuerpo de ladrillo con su banda). Cornisa a sardinel, albardilla y **barandilla de hierro** sobre el
  antepecho.
- **Azotea** con **toldo de chapa gris** sobre postes de acero (arriba a 9,25 m).
- **Farola**: una de farol en el extremo oeste, en `farola_calle.gd`, a 1 m de la fachada para que el farol no se meta
  en el ladrillo volado (en las fotos va en un brazo del ladrillo; de farol, como quiere Luis).
- **Sin acera a mano**: la calle es peatonal hasta aquí.
- **Fuera de la foto / míos**: las medidas a ojo, el fondo de la azotea y del toldo, las traseras.
- **No puesto**: los números de las casas.
- **Pruebas** (2/12): `salv21` 2 de 2 (1034 piezas, 8 huecos, 1 balcón, la farola, pies del porche y la puerta a 0,00,
  no se entra, toldo a 9,25 m); `zfight solo=salv_veintiuno.gd`: 0 m² (arreglados el alféizar sobre el granito, el del
  balcón, el escalón del porche y las traseras de la cornisa y del cuerpo saliente).
- **Fotos**: `guion/fotos/calle_real/salvador_21.jpg`.
- **Azafrán**: ninguno (Luis).
- **Comprobado por Sistemas** (3/12): CACHE CASAS OK.

## Elemento 38: la manzana de la casa de labor del Salvador y la Calle de Cervantes, `cervantes_1` (`godot/scripts/salv_labor.gd`)

Luis, 3/12/2026: «Si» (seguir con la zona peatonal tras la 21). Acera sur del brazo este del Salvador, entre la boca de
la Calle de Cervantes y el pasaje de la iglesia. `cervantes_1` del mapa es **la manzana entera** (28 × 27 m, tres
fachadas a la calle), no solo su lado al Salvador.
**Estado: APROBADA** (Luis, 3/12: «Visto bueno, sin azafrán»).
- **Azafrán**: ninguno (Luis).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `cervantes_1_antes_de_pretil.md`). Sin horneado.
- Street View de noviembre de 2024: «21», «19», «17», «15» y «13 C. Salvador», «6» y «8 C. Cervantes»; satélite.
- **Casa de labor de aparejo toledano** (ladrillo claro, entre ante y tostado (en el juego sale algo más rosado que en la foto), con cajones de mampostería blanca con llaga blanca,
  zócalo de mampostería, banda clara en el piso de arriba, cornisa de ladrillo dentado, teja árabe), de dos plantas,
  **en U alrededor de un patio**:
  - **al Salvador**, en la esquina del pasaje (9,6 m): dos ventanas con reja, la puerta tras una **cancela de hierro
    con rizos**, otra ventana con reja; cuatro ventanas arriba con persiana marrón;
  - **al pasaje de la iglesia** (23,5 m): seis ventanas con reja y una puerta; siete ventanas arriba;
  - **a la Calle de Cervantes** (21,2 m, desde 7 m de la esquina): el **portón de chapa marrón** con su puerta
    pequeña, la caja del contador, ventanas con **rejas panzudas**, dos puertas; arriba una ventana y **seis
    balcones** con barandilla de hierro.
- **El resto del Salvador** (17 m): una **tapia alta encalada** (4,1 m) con zócalo rojo; es la espalda de un
  **cobertizo** cuyo tejado cae al patio.
- **La esquina con Cervantes**: tapias bajas encaladas con caballete de teja y un **cobertizo** cuyo hastial asoma
  sobre la tapia de Cervantes. El contorno del mapa tiene ahí una muesca; en las fotos el muro va recto, así que va
  recto y la muesca queda dentro del patio (la prueba comprueba que no se entra por ahí). Como el mapa la daba por
  calle, el script le pasa a `MapData.outlines` el contorno entero del solar (`_tell_map`, como `bancosancho.gd`),
  para que no caigan ahí cacas, la ruta de los paseantes ni el azafrán público (Sistemas, 3/12).
- **Sin acera a mano**: el Salvador es peatonal y Cervantes está empedrada de fachada a fachada. La franja clara que
  se veía antes al pie era el zócalo `plinth=0.5:e6dcc8` de la línea de Texturas, no una acera; `aceras_suelos.json`
  no tiene cuadros en el solar y `aceras-suelos` da 12 de 12.
- **Fuera de la foto / míos**: las medidas a ojo (contra puertas y plantas), el fondo de las alas (6 m), los tejados
  (el satélite solo enseña una L de teja alrededor de un patio), cuántos huecos hay al pasaje, el patio.
- **No puesto**: los números, el espejo convexo y las señales de la esquina de Cervantes.
- **Pruebas** (3/12): `salvlabor` 3 de 3 (2458 piezas, 38 huecos, 6 balcones; suelo en las esquinas entre −0,07 y
  0,07; cerrada por el Salvador, el pasaje, Cervantes, la esquina y la muesca; el mapa sabe que el solar entero está
  cerrado); `zfight solo=salv_labor.gd`: 0 m²; `aceras-suelos` 12 de 12.
- **Fotos**: `guion/fotos/calle_real/salvador_labor.jpg`.
- **Comprobado por Sistemas** (3/12): CACHE CASAS OK con `cervantes_1` en obra.

## Elemento 39: el empedrado entre el Salvador y la iglesia, los tres monolitos, las plazas de discapacitados

- **Pedido**: Luis, 3/12/2026, con nueve capturas de Street View (nov. 2024, «21 C. Salvador»): «En el circulo rojo me faltan los tres monolitos de piedra (uno parecido a un faro y dos parecidos a bancos) y el suelo empedrado»; luego: «Para después del release. Tenemos ya jardineras, se pueden reutilizar ahí. Y digo si a la señal y las plazas pintadas».
- **Script**: `godot/scripts/salv_atrio.gd` (sin casa del mapa, sin rehorneado). Enganches: `world.gd` (`SalvAtrioS`, `salv_atrio`, `_build_salvatrio` tras la manzana de cervantes_1) y `selftest.gd` (`--salvatrio`, `_salvatrio_checks`).
- **Medidas** (de los datos, no a ojo): el marco de la iglesia (`MapData.church`: o, u, torre; sacristía de iglesia.gd, x 5,5..12,6, z -D-6..-D), el eje de la Calle del Salvador (sus nodos), el contorno de la manzana (salv_labor.gd). Suelo: unos 258 m² de ladrillo rojizo (el de empedrado.gd, en la rejilla del mundo, sin costura) desde 5,2 m del eje de la calle (15 cm sobre su suelo, bajando a él en 0,9 m) hasta el muro norte, la sacristía, la torre y el empedrado de la plazuela oeste (15 cm sobre su borde, z -23,85 del marco de la iglesia); al este, hasta la línea del muro este de la sacristía.
- **Monolitos**: en la boca del pasaje, de la esquina de la manzana (P5) a la de la torre, al 24, 50 y 76 %: el alto tipo faro (pie, fuste, collarín, cuello, remate en punta, ~1,1 m) en medio, dos bajos tipo taburete (~0,3 m) a los lados; 0,68 m de paso entre ellos; sólidos.
- **Plazas**: dos de 2,5 × 5 m frente a la fachada (a 2,2 m de la pared), adoquín gris (adoquin_gris.png), líneas blancas, cuadrado azul con la silla (minusvalido.png del MasAhorro). En la isleta entre ellas, un macetón (props.gd "maceton" 1, en lugar de la palmera en su caja) y la señal P con la silla, mirando a la calle. Dos macetones redondos (variante 0) a lo largo de la pared. Los macetones se pueden atropellar (world.extra_props).
- **Fuera**: los contenedores; el suelo al este de la sacristía (los aparcamientos de iglesia.gd).
- **Pruebas**: `salvatrio` 4/4 (257,7 m², monolitos sólidos y fuera de la calle, plazas, señal y tres macetones, sin segunda caseta); `zfight solo=salv_atrio.gd` exact 0. Foto: `guion/fotos/calle_real/salvador_atrio.jpg`.
- **Estado: APROBADA** (Luis, 3/12: «Visto bueno, azafrán encima de uno de los monolitos pequeños»).
- **Azafrán** (escondido, una vez por partida, `"id": "salv_atrio"`): encima del monolito pequeño del lado de la manzana (`saffron_spot`, a 0,335 m sobre el ladrillo); lo comprueba `salvatrio` (5/5).
- Sistemas (3/12): `aceras-suelos escribe` 8/8 (godot/data/aceras_suelos.json, una línea) y `aceras-suelos` 12/12.

## Elemento 40: el bloque de la esquina del Salvador y la Calle de Cervantes, `cervantes_2` (`godot/scripts/salv_cervantes.gd`)

Luis: «La idea es hacer a mano toda la zona peatonal, si queda alguna casa hay que ponerse con ella». Era la última
casa del tramo: la esquina sur del Salvador con Cervantes, enfrente de la casa de labor (elemento 38).
**Estado: APROBADA** (Luis, 3/12: «Visto bueno, sin azafrán»).
- **Azafrán**: ninguno (Luis).

- Su línea de Texturas en `casas_calles.gd` cambia por `["obra"]` (la vieja, en las notas compartidas:
  `cervantes_2_antes_de_pretil.md`). Sin horneado.
- Street View de noviembre de 2024 (panorámicas en x −52,5 z 5,4; boca de Cervantes x −32,8 z 10; oeste x −62,9 z 2,9;
  Cervantes sur x −30,5 z 21,1). Vecina al oeste: `salvador_12` (la de ladrillo con la peluquería, `real_salvador.gd`).
- **Bloque de pisos de 1981**, tres plantas: el bajo chapado de **losas grandes de granito gris** (textura propia,
  `_losas_tex`), las dos plantas de arriba de **revoco blanco volando** sobre las dos calles (0,3 m a Cervantes, 0,6 m
  al Salvador), azotea, remate marrón.
  - **A Cervantes**: puerta de cochera blanca con **pavés** encima, la cancela de hierro del portal, la placa de la calle.
  - **En la esquina y por el Salvador**: la aseguradora **«Seguros Santamaría»** (la de Santa Lucía de la foto; el nombre
    de Luis, como en `real_9`) con su rótulo azul, tres escaparates de oficina (dos con cartel) y su **puerta azul** con
    la escalera detrás; la **tienda de ropa** con su puerta de cristal y dos escaparates de **cristal que se ve**
    (el material `cristal` de `real_salvador.gd`) con **tres maniquíes** (`maniqui.gd`); sobre el primero, la **placa
    con su nombre, «Modas Aldonza»** (Luis, 3/12: «Invéntate el nombre»; mío: Aldonza Lorenzo, la moza a la que Don
    Quijote llamó Dulcinea; en la foto pone «MG»), apoyada en la cabeza del escaparate y hasta el pie del voladizo; la
    cancela del segundo portal al oeste con un aire acondicionado encima.
  - **Arriba**: balconeras de aluminio blanco con persiana beige, **balcones corridos** de hierro negro (el de la esquina
    dobla con una cuña de losa), ventanas, y al oeste **dos miradores** de aluminio blanco; dos aires acondicionados en
    el balcón del primero.
- **Horarios** (`open_at(day, hour, "tienda"|"seguros")`, con `golismeo()` primero, y su cierre que baja):
  - tienda: lunes a viernes 10–13:30 y 17–20:30, sábado 10–14;
  - seguros: lunes a jueves 9–14 y 16:30–19, viernes 9–14.
- **La pancarta de la boca de Cervantes** (sitio 1 de `pancarta.json`): su extremo de esta casa pasa de la esquina del
  bajo (−40,68; 12,84) a la esquina de las plantas voladas (−40,81; 12,05), y sus anclas de 5,6/5,2 a **5,9/5,2 m**:
  el cáncamo queda en la pared entre el balcón del primero (barandilla a ~4,45) y la losa del segundo (~6,19), y las
  cuerdas pasan por encima de la barandilla.
- **Fuera de la foto / míos**: las medidas a ojo, los horarios, los carteles de los escaparates de la oficina.
- **Pruebas** (3/12): `salvcervantes` 3 de 3 (1161 piezas, 28 huecos, 6 balcones, 2 miradores, 3 maniquíes; cerrada
  por las tres calles; los pies de las puertas entre 0,00 y 0,03; horarios y cierres); `zfight solo=salv_cervantes.gd`:
  exacto 0,25 m² (lo que queda es oscuro y escondido: dentro de los escaparates y el fondo del portal).
- **Fotos**: `guion/fotos/calle_real/salvador_cervantes.jpg`.
- **Comprobado por Sistemas** (3/12): CACHE CASAS OK con `cervantes_2` en obra (4678 casas).

## Las pancartas de fiestas (`godot/scripts/pancarta.gd`, `godot/data/pancarta.json`)

Luis, 2/12/2026, sobre el banderín de la boca de la Calle de Cervantes: «Yo pondría el de jornadas del azafrán que ya
tenemos y lo dejamos como editable. Y así cuando hagamos eventos modificamos todos los carteles a la vez con solo un
cambio». Y luego: «tenemos otro en la calle santa ana».

- **Una sola pancarta para todas**: la tela naranja de «JORNADAS DEL AZAFRÁN / MADRIDEJOS · LA MANCHA» que ya estaba en
  la estación de autobuses. Lo que dice cada línea, su color y el color de la tela están en `godot/data/pancarta.json`
  (`lineas`, `tela`): **se cambia ahí una vez y cambian todas**, la de la estación incluida (`estacion.gd` lee de ahí).
- **Para un evento, en el juego**: `Pancarta.cambiar(["LÍNEA 1", "LÍNEA 2"])` (en `pancarta.gd`) reescribe a la vez
  todas las que hay colgadas; volver con las de `pancarta.json`: `Pancarta.cambiar([Pancarta.linea(0), Pancarta.linea(1)])`.
- **Dónde cuelgan**: los `sitios` de `pancarta.json`; cada uno, de `a` a `b` (puntos del mapa), `ancho` de la tela,
  `alto` de su borde de abajo sobre la calle, `anclas` (altura de la cuerda de arriba en cada lado) y `postes` (si un
  lado cuelga de un poste de hierro en la acera en vez de una pared). Una pancarta más = una entrada más.
  1. **Calle del Salvador, boca de la Calle de Cervantes**: de la esquina de `cervantes_2` a la fachada de la casa 13.
  2. **Calle de Santa Ana**, pasado el bar del cartel de cerveza (acera sur): de un **poste de hierro** en la acera sur a
     la fachada de `stana_43`, enfrente; medida de dos fotos de Street View (nov. 2024) desde los dos lados.
- En la foto real las dos dicen otra cosa (un nombre de jornadas de tapas): van con la nuestra, como pidió Luis.
- **Prueba**: dentro de `salv13` (dos colgadas, un poste, todas dicen lo de `pancarta.json`, y `cambiar` llega a todas,
  las de la estación también). `zfight solo=pancarta.gd`: 0 m².
- **Fotos**: `guion/fotos/calle_real/pancartas.jpg`.
- **Estado**: APROBADAS por Luis el 2/12, con la casa 13.

## Comprobado por Sistemas (30/11)

- La Antigua Joya: `aceras-suelos escribe` (fuera los 3 cuadros de `tinf_11`, luego 12/12), `cache_casas_check.py` OK con
  `tinf_11` en obra, y `_mayhem_checks` en un modo suelto `mayhem` (la terraza de más no rompe su índice).
- El hueco de la verja: su suelo ya está en `aceras_suelos.json`; la máquina de gacha se apoya en `gacha_floor`;
  `gacha-sitios` 3/3 (9 máquinas). Su caja toca el muro de la manzana (inofensivo; excepción en su prueba solo para
  `realbanco`; si se adelanta el sitio 25 cm hacia la calle, la quita).
- Las mesas de la cervecería: desde el 30/11, por orden de Luis a Sistemas («Que con el bar cerrado ya no se siente
  nadie»), la terraza se vacía de clientes con el bar cerrado. Lo hacen `props.gd` y `paseos.gd` (de Sistemas), que
  buscan al dueño de cada terraza por su `terrace_mid` y su `open_at` (`world.real_joya`, `world.toti`): **no cambiar
  `terrace_mid` ni el nombre de `open_at` sin avisar a Sistemas**.

## Nombres de Luis en este tramo

- El banco de la esquina: **Ahorros Rurales**. El quiosco: de **la DOCE**. Su vendedor: **Rufiano El Cupones**.
- El banco de la esquina con el Salvador (`salvador_10`): **«BBUVA»**, y su tienda **«FRUTOS SECOS»** (nombres míos que Luis dejó, 30/11).
- La esquina blanca (`salvador_7`): **«ACOGIDA PARROQUIAL»**, **«ECONOMATO PARROQUIAL»**, **«CASA PARROQUIAL»** y la capilla **«ADORACIÓN PERPETUA / VIRGEN DE FÁTIMA»** (míos o de su pared; Luis los dejó, 30/11).
- La droguería de `real_15`: **«Garra»** (Luis, 30/11: «la llamaremos Garra»). Nunca el nombre real.
- La tienda de ropa de `cervantes_2`: **«Modas Aldonza»** (Luis, 3/12: «Invéntate el nombre»; el nombre es mío).
- La agencia de seguros de `real_9`: **«Seguros Santamaría»** (Luis, 30/11: «llámalo Seguros Santamaría»).
- La cervecería de la esquina de enfrente (`tinf_11`): **«La Antigua Joya»** (Luis, 29/11: «La Antigua Joya en vez
  de La Antigua Perla»).

## Lo que viene después

Orden de Luis (30/11): terminar el lado OESTE hasta Colón y después el ESTE desde La Antigua Joya (`real_4`).
Lado oeste, de sur a norte, lo que queda: `salvador_10` está aprobada (elemento 10); después, el
cruce de la Calle del Salvador (z ≈ −1,7), `salvador_7` (elemento 11, aprobado), el propio cruce (elemento 12, `real_cruce.gd`, aprobado el 30/11; sus tiras de ladrillo ya dejan la acera hecha delante de `real_13` y hasta el nodo de (-73,6; -33,7)), la casa de ladrillo siguiente (`real_13`, elemento 13, `real_ladrillo.gd`: aprobada el 30/11), la droguería «Garra» (`real_15`, elemento 14, `real_garra.gd`: aprobada el 30/11, con azafrán), la casa alta del portón (`real_17`, elemento 15, `real_porton.gd`: aprobada el 30/11, sin azafrán), la casa de la esquina con la Palma (`real_19`, elemento 16, `real_palma.gd`: aprobada el 1/12, sin azafrán): con ella se acaba el lado oeste. Antes del lado este, Luis quiere el estanco de la Palma 1 (`palma_1`): «Antes de seguir con el otro lado de la calle real me gustaría tratar el Estanco (calle Palma 1), ya que la que tenemos actualmente no está muy bien.» (hecho y enseñado el 1/12, `palma_estanco.gd`, sin aprobar: sección «El estanco de la Palma»). Después, el este desde `real_4`, hasta Colón/Palma `(-70.1, -59.6)`.
Lado ESTE (desde el 1/12), de sur a norte: `real_4` (elemento 17, la casa vieja ocre, `real_ocre.gd`, aprobada el 1/12, sin azafrán); `real_6` (elemento 18, la casa de ladrillo con porche, `real_grados.gd`: «50 Grados» y «Clara», porche que se pisa, aprobada el 1/12, sin azafrán); `real_8` (elemento 19, el bloque largo nuevo, `real_largo.gd`: TELÉFONOS, ORTOPEDIA, Notaría, pared blanca, Joyería, Abogado y Heladería; aprobado el 1/12, sin azafrán); `real_10` (elemento 20, la casa blanca, `real_blanca.gd`: dos rejas con crestería, tres balcones, alero de canecillos; aprobada el 1/12, sin azafrán); después el cruce del Salvador: `salvador_12` (elemento 21, la esquina de ladrillo, `real_salvador.gd`: barbería, zapatería cerrada, «Chuches de la esquina», mirador curvo; APROBADA el 1/12, sin azafrán); `real_14` (elemento 22, la casona de la esquina, `real_casona.gd`: rejas con crestería, balcones de forja, balcón cerrado y mirador crema con toldo en el chaflán; APROBADA el 1/12, sin azafrán); la tapia de los corrales de Real 14 A y 14 B (elemento 23, `real_corral.gd`: dos portadas de clavos y una puerta de puntas de diamante; APROBADA el 1/12, sin azafrán); `real_16` (elemento 24, la casa ocre de los recercados marrones, `real_marcos.gd`: rejas con anillas, balcón, macetón y farola; APROBADA el 1/12, sin azafrán); `real_18` (elemento 25, la Pastelería Dany, `real_dany.gd`: rótulo frambuesa, escaparates y, por detrás, su fachada encalada de la Calle de Colón con los huecos azules; APROBADA el 2/12, sin azafrán); `real_20` (elemento 26, la torre de ladrillo de la esquina con Colón, `real_torre.gd`: repisa de hormigón, reja, puerta barnizada en Colón, farola, señal y jardinera; APROBADA el 2/12, sin azafrán).
Las posiciones de las panorámicas a lo largo de la calle fallan hasta 3 m: colocar las cosas por lo que tienen
encima y debajo, no por trigonometría.
Sin mirar: si la casa gris (`real_gris.gd`) tiene la rendija de `ring_walls` en sus esquinas entrantes.

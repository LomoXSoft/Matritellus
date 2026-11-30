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
- La agencia de seguros de `real_9`: **«Seguros Santamaría»** (Luis, 30/11: «llámalo Seguros Santamaría»).
- La cervecería de la esquina de enfrente (`tinf_11`): **«La Antigua Joya»** (Luis, 29/11: «La Antigua Joya en vez
  de La Antigua Perla»).

## Lo que viene después

Orden de Luis (30/11): terminar el lado OESTE hasta Colón y después el ESTE desde La Antigua Joya (`real_4`).
Lado oeste, de sur a norte, lo que queda: `salvador_10` (el siguiente; es una casa genérica de Texturas con una banda azul «BANCO»; `real_9` está aprobada), el
cruce de la Calle del Salvador (z ≈ −1,7), `salvador_7`, `real_15`, `real_17`, `real_19`, hasta Colón/Palma `(-70.1, -59.6)`.
Las posiciones de las panorámicas a lo largo de la calle fallan hasta 3 m: colocar las cosas por lo que tienen
encima y debajo, no por trigonometría.
Sin mirar: si la casa gris (`real_gris.gd`) tiene la rendija de `ring_walls` en sus esquinas entrantes.

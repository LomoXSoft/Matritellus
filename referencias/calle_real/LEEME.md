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

Luis, 30/11/2026: «3. Casa de chucherías». Enseñada el 30/11; **pendiente de visto bueno**, de los dos nombres, de las
horas y de si lleva azafrán.

**Desenganchada el 30/11 para la release** (congelación pedida por Sistemas: no está aprobada, se queda fuera). El
script sigue en disco, pero `world.gd`, `selftest.gd` y `casas_calles.gd` están como antes de engancharla (iguales
byte a byte): en el juego se ve la `real_1` de Texturas. Lo de «Archivos» y «Pruebas» de abajo vale para cuando se
vuelva a enganchar (después de la release, con el visto bueno de Luis).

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

### Nombres (provisionales, míos: Luis decide)

- Chucherías: **«La Manchada»**. Mercería: **«Mercería Juanete»** («COMPLEMENTOS DE MODA»). Los reales no se usan.

### Horario (propuesto por mí, sin aprobar)

- Chucherías: lunes a sábado 10–14 y 17–21, domingos 10–14 (`CHU_HOURS`, `open_chuches`).
- Mercería: lunes a viernes 10–14 y 17–20:30, sábados 10–14 (`MER_HOURS`, `open_merceria`).
- Cerrada la de chucherías: persiana echada en la puerta (el escaparate conserva su reja fija). Cerrada la mercería:
  toldo recogido en su cajón y persianas en los dos escaparates y la puerta. Nodos aparte (`_chu_shut`, `_mer_shut`,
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
- La cervecería de la esquina de enfrente (`tinf_11`): **«La Antigua Joya»** (Luis, 29/11: «La Antigua Joya en vez
  de La Antigua Perla»).

## Lo que viene después

Casa por casa hacia Colón: al oeste `real_3` (la tienda blanca de toldo rojo, pegada al norte de la casa de
chucherías), al este `real_4` (pegada a La Antigua Joya). Luis dice cuál va primero.

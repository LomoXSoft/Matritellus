# Eventos

La [Navidad y los recuerdos de Chema el Cronista](navidad.md) tienen su propio calendario anual y una semana opcional de juego fuera de temporada.

Sesión Eventos (bifurcación de Sistemas, 6 dic 2026). Este documento es una **propuesta**: no hay nada construido todavía.

Un Evento es una situación especial que cambia durante un rato el aspecto y el comportamiento del juego. Regla de Luis para todos: mientras dura, los vecinos únicos que no tengan que estar en otro sitio (trabajando, en una misión) participan en él.

## 1. El primer evento: El Mercao'

El mercadillo de los martes, en el recinto ferial, de 8:00 a 14:00. Los puestos venden lo que ya se vende en el pueblo, un 15 % más barato.

### Lo que enseña el reportaje (CMM, «El Mercadillo. Madridejos», 7 feb 2014, desde 6:40)

Visto en los fotogramas y en la transcripción:

- Armazones metálicos con toldos (azules, blancos, verdes) y barras altas con la ropa colgada.
- Mesas de caballete con montones de ropa revuelta y carteles de cartón escritos a mano: «TODO 2», «1 Euro».
- Furgonetas blancas aparcadas detrás de cada puesto, con el portón abierto.
- Fruta y verdura en cajas de plástico, bajo malla verde de sombreo; básculas.
- Bacalao en salazón en cajas de corcho blanco.
- Mercería (hilos, cintas, tijeras), ropa interior y pijamas («4 por 5 €»), pantalones de señora, lámparas.
- Clientela: sobre todo gente mayor con carrito de la compra y bolsas de plástico, abuelos con nietos, colas en los puestos buenos, corrillos.
- Vendedores que vienen de pueblos de al lado (Consuegra, Borox) y llevan décadas con el puesto.
- Suelo de tierra y asfalto, árboles pelados, cielo de invierno.

No aparecen en lo que he visto del reportaje: vendedores marroquíes ni gitanos, alfombras, cinturones ni melocotones. Eso viene del encargo de Luis y lo pongo igual. No copio nombres ni caras de los vendedores reales.

### Dónde se monta

En la plaza ajedrezada del recinto, la que ya tiene los armazones azules de acero (`ferial.gd`, de Pretil): son justo la estructura de los puestos. Encima de cada armazón van un toldo, una mesa o unas barras y el género; detrás, la furgoneta.

- `ferial.gd` no guarda la posición de los postes. Le pediré a Pretil que exponga una lista de huecos de puesto (`world.ferial.puestos`: posición y orientación), sin rehornear nada.
- Choques que hay que mirar al construir: la flota de taxis de Koke (está en el camino largo, no en la plaza), la ruta «ferial» de las carreras de Xandro, el coche tunero aparcado y si el tráfico usa el anillo de la plaza. Por defecto: martes de 8 a 14 Xandro no ofrece la ruta «ferial» y el anillo queda ocupado por las furgonetas.

### Los puestos

Lo que hoy se puede comprar en el pueblo (repaso del código):

| Género | Dónde se vende hoy | Precio | Qué es |
|---|---|---|---|
| Ropa | MaxiPrecio (Maxi) | 20 € | armario |
| Zapatos | Pisacastaña (Manuela) | 20 € | armario |
| Gafas | Ópticas (Fátima, Dalia) | 20 € | armario |
| Pendientes y piercing de ceja | Tatuajes Veneno (Kiko) | 20 € | armario |
| Tatuajes | Tatuajes Veneno (Kiko) | 50 / 40 € | en la piel |
| Comida | Kebab de Don Luis, Henry | 5 € | se come al momento |
| Pitillos | Estanco, chinos | 6 € | inventario |
| Don Sifón | Vasile | 8 € | inventario |
| Galletas para perros | Veterinario | 5 € | inventario |
| Bolas | Máquinas gacha | 1 € | colección |

Propuesta de puestos (15, con unos 12 vendedores):

| Puesto | Vendedor | Vende | Grito |
|---|---|---|---|
| Ropa de hombre | gitano | la mitad «de hombre» del catálogo de Maxi | «¡Camisas de hombre-hombre, primo!» |
| Ropa de mujer | gitana | la mitad «de mujer» (vestido, blusas) | «¡Dos bragas por tres euros, señora!» |
| Bragas, calcetines y pijamas | gitana | ambiente (ver dudas) | «¡Cuatro por cinco euros, y te regalo la bolsa!» |
| Zapatos | gitano | los zapatos de Manuela | «¡A leuro el par... es broma, reina, pero casi!» |
| Cinturones y bolsos | gitano | ambiente (ver dudas) | «¡Cinturones a mitad de precio!» |
| Gafas | moro | las gafas de las ópticas | «¡Gafas buenas, siñior, misma marca, mitad precio!» |
| Alfombras y babuchas | moro | ambiente | «¡Alfombras recién traídas de Marruecos, siñiora!» |
| Bisutería | mora | pendientes | «¡Oro del bueno, amiga, casi oro!» |
| Fruta | manchego | comida | «¡Malacatones ricos y baratos!» |
| Verdura | manchega | ambiente o comida | «¡Tomates de la huerta, que saben a tomate!» |
| Bacalao, aceitunas y encurtidos | manchego | ambiente o comida | «¡Bacalao del gordo, hermosa!» |
| Vino a granel | manchego | Don Sifón | «¡Vino de la tierra, que no da resaca! Bueno, poca.» |
| Mercería | manchego | ambiente | «¡Cinta pa los bajos, que no hay que coser!» |
| Animales y piensos | manchega | galletas para perros | «¡Pa'l perro, pa'l gato y pa'l canario!» |
| Churros | manchega | comida | «¡Calentitos, calentitos!» |

- **El punto sexista** de los dos puestos de ropa: el creador no tiene sexo, así que la broma va por la prenda. Los dos te venden, pero si le compras al gitano una prenda «de mujer» o a la gitana una «de hombre» te sueltan su comentario («Eso es de mujeres, chacho. Lo tiene mi prima, ahí enfrente. Yo no lo toco.»).
- **Tatuajes**: fuera del Mercao'. No son un objeto y necesitan a Kiko.
- **Pitillos**: propongo que no haya puesto de tabaco, o que los venda un gitano «de estraperlo» bajo cuerda. A decidir.
- **Gacha**: no entra (a 1 € no hay rebaja posible).

### Precios

«−15 %, redondeo al entero superior», aplicado al pie de la letra:

| Precio en tienda | −15 % | Redondeado arriba | ¿Baja? |
|---|---|---|---|
| 5 € (comida, galletas) | 4,25 | 5 € | no |
| 6 € (pitillos) | 5,10 | 6 € | no |
| 8 € (Don Sifón) | 6,80 | 7 € | sí |
| 20 € (ropa, zapatos, gafas, pendientes) | 17,00 | 17 € | sí |

Con esa regla lo barato no baja. Propuesta: la misma regla y, además, **mínimo 1 € menos** que en la tienda. Quedaría 5 → 4, 6 → 5, 8 → 7, 20 → 17.

### El candado de la Vizum

Las tiendas de ropa, zapatos, gafas y Tatuajes Veneno están cerradas hasta la Vizum de Josefa. Si el Mercao' vendiera lo mismo desde el primer martes, se saltaría ese paso de la historia.

Propuesta: el mercadillo está montado desde el primer martes y vende desde el principio comida, vino y galletas; los puestos de armario (ropa, zapatos, gafas, pendientes) no te venden hasta que tengas la Vizum, con una frase del vendedor para despacharte.

### Vendedores y habla

- Por defecto, **anónimos** (como los vecinos genéricos): «El de la fruta», «La de las bragas», «El de las alfombras». Así no hay que meterlos en el árbol de relaciones, la Agenda ni las bolas.
- El juego solo tiene voces por edad y sexo; el acento va en el texto: manchego como el resto del pueblo, marroquí («siñiora», «amigo, barato-barato»), caló y dejes gitanos («primo», «chacho», «mi arma», «gachó»). Sin suavizar, como el resto del juego.
- Cada vendedor: tres o cuatro gritos al aire (bocadillo, como los niños de la guardería), un saludo, y tres o cuatro charlas.
- Los gritos nuevos y el estilo pasan por Worldbuilding, que lleva palabros y las traducciones (inglés, japonés, portugués).

### La gente

- **Clientela genérica**: vecinos y vecinas con carrito y bolsas, parados en los puestos, en cola o en corrillo. Cantidad según el nivel gráfico (unos 30 en PC, 10 en móvil bajo).
- **Vecinos únicos**: va al Mercao' todo el que no esté retenido por lo que ya existe en el código:
  - los que están de servicio en su negocio a esa hora (`paseos.on_duty`: Henry, Don Luis, Loli, la pescadera, los tenderos con horario);
  - los que pide una misión o un encargo en marcha (`rondas.wanted`, `paseos._wanted`);
  - Ejemplos de quién iría: Tía Paca, Josefa, Maruja, Eusebio, Anselmo, Genaro, Venancio, Kevin.
- Leyendo la regla al pie de la letra, también van los que hoy tienen su calle fija y no «trabajan»: Foski, El Pochi, Feliciano, Eduț y Vasile (que vendería su Don Sifón por allí). Si alguno debe quedarse en su sitio, se le apunta como excepción.
- El Pochi sigue sin entrar en corrillos, también en el Mercao'.
- Propuesta mía, no es algo que ya exista: los niños de la guardería no van (de 10 a 13 están en el patio).
- Segunda tanda: una frase de mercado para cada vecino único (Paca regateando, Feliciano preguntando por jamón, El Pochi metiéndose con los vendedores...).

### Cómo se entera quien juega

Con días de 48 minutos, el Mercao' dura 12 minutos reales y toca una vez cada 5 h 36 min de juego. Para que no pase sin verse:

- Icono propio en el mapa mientras dura.
- El lunes por la tarde y el martes por la mañana, los vecinos genéricos lo comentan («Mañana hay mercao»).
- El aviso en las pancartas de fiestas del pueblo (al principio pensé en una pancarta propia a la entrada del recinto: Luis la quitó el 7 dic) y una mención en la radio.
- Una página «Eventos» en la Agenda con la semana (hoy solo tendría el martes).

### Montar y recoger

- 7:00: llegan furgonetas y puestos, sin vender (se montan cuando nadie mira, como la Sala Cavernas).
- Si alguien está en la plaza de 7:00 a 8:00, los puestos aparecen en cuanto se aleja o mira a otro lado; si no se mueve de allí, a las 8:00 se montan con un fundido corto.
- 8:00–14:00: se vende.
- 14:00–15:00: recogida; no se vende. A las 15:00 se quita cuando nadie mira, y quedan cartones y cajas vacías hasta la noche.
- Si alguien se queda plantado en la plaza a las 15:00, se retira en cuanto se aleja o mira a otro lado.
- Al cargar partida o cambiar la hora a mitad de mercado, aparece montado directamente.

### Misiones y modo Golismeo

- **Misión principal en marcha**: el Mercao' se monta igual (es decorado y tienda, no interrumpe nada). Solo cambia que los personajes de la misión no van.
- **Golismeo**: también martes de 8 a 14, y se puede comprar.

## Decisiones de Luis (6 dic 2026)

Mandan sobre lo escrito arriba.

1. **Precios**: −15 % redondeado al entero superior y, además, mínimo 1 € menos que en la tienda (5 → 4, 6 → 5, 8 → 7, 20 → 17).
2. **Vizum**: los puestos de armario (ropa, zapatos, gafas, pendientes) no venden hasta tener la Vizum; comida, vino y galletas, desde el primer martes.
3. **Puestos sin género comprable** (bragas y pijamas, cinturones, alfombras, mercería...): se puede hablar con el vendedor y te cuenta lo que tiene, «aunque no puedas comprar nada de momento».
4. **Vendedores**: anónimos.
5. **Pitillos**: de estraperlo.
6. **Horario**: el Mercao' está todo el martes. Empieza a prepararse a las 00:00 y empieza a recoger a las 23:00, «así damos al jugador más tiempo para verlo». Sustituye al horario de 7:00 a 15:00 de arriba.
7. **Fases y turnos** («Sí, adelante»): de 00:00 a 8:00 se monta por fases y no se vende; de 8:00 a 23:00 se vende, con ristras de bombillas al caer la tarde; de 23:00 a 1:00 del miércoles se recoge y quedan cartones y cajas hasta las 9:00. Vecinos únicos: de 8:00 a 14:00 va todo el que esté libre; de 14:00 a 23:00, por turnos de más o menos un tercio. Las carreras de Xandro no ofrecen la ruta del ferial en todo el martes. Los tatuajes no se venden en el Mercao'.


## 2. El sistema de Eventos

Lo mínimo, copiando el modelo de las noches de la Sala Cavernas (`fiesta.gd`):

- `eventos.gd`: la lista de eventos y su reloj. Cada evento dice cuándo toca (día de la semana y horas), dónde, y tiene `abierto()`, `montar()`, `recoger()`, `sitios_unicos()` (dónde se colocan los vecinos únicos) y `es_mio(p)`.
- `rondas.gd` ya junta los sitios de la fiesta con los de «pub»; se añade igual un tipo «evento» que gana a los paseos cuando hay uno abierto.
- `mercao.gd` (el evento) y `mercao_puestos.gd` (toldos, mesas, género, furgonetas; mallas fusionadas para que no cueste en móviles).
- Pruebas: `eventos` (reloj, quién va y quién no) y `mercao` (puestos, precios, candado, montaje y recogida), con fotos.
- No muevo ahora al sistema el motín del jamón de los jueves ni las noches de la KAE; funcionan y no hace falta.
- El juego no tiene fechas, solo días de la semana: los eventos son semanales o los dispara la historia.

## 3. Orden de trabajo propuesto

1. Sistema de Eventos y Mercao' vacío: puestos montados y recogidos a su hora, con fotos para aprobar el aspecto.
2. Vendedores, gritos y venta con rebaja.
3. Clientela genérica y vecinos únicos.
4. Avisos (mapa, pancarta, Agenda) y frases de cada vecino único.

## 4. Dudas para Luis

1. Redondeo: ¿al pie de la letra (lo de 5 y 6 € no baja) o con mínimo 1 € menos?
2. Vizum: ¿los puestos de armario esperan a la Vizum o el Mercao' vende de todo desde el primer martes?
3. Puestos de bragas y pijamas, cinturones, alfombras, mercería: ¿solo ambiente, o género nuevo que comprar?
4. Vendedores: ¿anónimos o alguno con nombre propio?
5. Pitillos: ¿sin puesto, o de estraperlo?

## 5. Lo construido (6 dic 2026)

### Comprar y vender en los puestos · 19/12/2026

[Catálogo con fotos, precios de compra y reventa](mercao.html). Las 33 personas que atienden el mercao tienen género. Se mantienen los probadores de los puestos de moda. La mercería ofrece tanto el velo de misa como los artículos de costura. Si hay un recado pendiente, se atiende primero.

- Tras el saludo, «Comprar» y «Vender algo» abren la caja. Las flechas o un gesto lateral cambian de artículo. El ticket acumula lo pagado o cobrado. En la venta se ven todos los lotes que el puesto acepta. Si se agota uno queda bloqueado para evitar cobrarlo dos veces.
- La mochila guarda los productos de alimentación hasta que se consumen. Cada ración cuenta como una comida. Un pollo entero cuesta 4 € y medio, 2 €. Los objetos de reparto tienen identificadores distintos.
- Desde Objetos, «Al trastero» manda una unidad a casa. Geranio, albahaca, cactus, claveles, alfombra, pelota, oso y muñeca usan la misma cuadrícula que el mobiliario. Una vez en el trastero ya no figuran en la mochila para revenderlos.
- Los artículos para recados se pueden comprar también fuera de la misión. Los calcetines cuestan 2 € por tres pares como anuncia el cartel. Los dos lotes de ropa interior cuestan 3 y 5 €. Los paquetes de mercancía textil son objetos de mochila.
- Prueba específica con `python tools/run_tests.py mercao puestos shots cache-casas`.

### El del tabaco · 19/12/2026

Los martes de 8 a 23 h se coloca justo después del último puesto de la fila oeste del pasillo este. Lleva gorra roja y anorak azul con dos cajetillas asomando del bolsillo. Cuando pasas a pie a menos de 4,5 m te chista una vez. Hay que alejarse más de 10 m para que vuelva a hacerlo. Tras el recado de Tomasa vende la cajetilla de 20 por 5 €. [Ver el aviso y la compra](reencuentro.html#estraperlo).

Prueba con `python tools/run_tests.py mercao estraperlo shots cache-casas`.

Archivos: `godot/scripts/eventos.gd` (la lista de eventos y su reloj), `mercao.gd` (el evento: fases, sitios, vendedores, venta) y `mercao_puestos.gd` (lo que se ve, por capas). Prueba: `python tools/run_tests.py mercao` (con `shots --window` saca fotos en `godot/shots/mercao_*.png`).

**Hecho**

- Reloj: `llegan` (0:00), `montan` (3:00), `colocan` (6:00), `abierto` (8:00), `recogen` (23:00), `se_van` (0:00 del miércoles), `restos` (1:00 a 9:00). Cada fase enseña sus capas (furgonetas, bultos, armazones, género, bombillas, basura); si estás mirando, el cambio espera o se hace con un fundido.
- Sitios (corregido por Luis el 6 dic: «Se deberían llenar de puestos las calles laterales del recinto (faltan puestos de comida, helados, pollos asados, juguetes...), podemos dejar la del medio libre para que koke siga allí. He visto que has puesto bajo las vigas azules, pero ahí no se suelen poner, mejor dejarlo todo en la calle circular del recinto ferial»): los puestos van a los dos lados de las dos calles laterales del anillo del ferial (la del este, ropa y casa; la del oeste, comida), ocho por acera, con la furgoneta detrás o en remolque. Nada bajo los marcos azules; la calle del medio queda libre para los taxis de Koke. Los puestos esquivan árboles, farolas y postes.
- Treinta y dos puestos. Calle este: churros (remolque), ropa de mujer, bragas y pijamas, gafas, pendientes, mercería, telas, ropa de crío; enfrente, helados (remolque), ropa de hombre, zapatos, cinturones, alfombras y babuchas, calcetines, mantas, menaje. Calle oeste: bocadillos (remolque), fruta, verdura, bacalao, queso y embutido, pipas y chucherías, especias y té, flores; enfrente, pollos asados (remolque), melones, tortas y rosquillas, vino, aceitunas, piensos y pájaros, juguetes, bolsos. Y uno más sin puesto, pasado el último de la calle este: el del tabaco.
- Vendedores anónimos («El de la fruta», «La de las bragas»...), con la misma cara cada martes: manchegos, moros y gitanos, cada cual con su habla. Están desde que llegan las furgonetas hasta que se van; antes de las 8:00 dicen que están montando y después de las 23:00 que están recogiendo.
- Gritos: el que tengas cerca vocea su género cada pocos segundos (incluidos los cuatro que pidió Luis).
- Venta, con el precio de la tienda rebajado: comida 4 € en diez puestos (fruta, churros, helados, bocadillos, pollos, queso, pipas, melones, tortas, aceitunas; se come en el sitio), Don Sifón 7 €, galletas de perro 4 €, pitillos 5 € (solo si ya fumas); ropa, zapatos, gafas y pendientes 17 €, con el probador delante del puesto y solo con la Vizum. El gitano tiene la ropa «de hombre» y la gitana la «de mujer» (bata de flores, rebeca, vestido, bata, rebeca y vestido); camiseta, jersey de cuello alto y marinera, en los dos.
- Los demás puestos solo hablan de lo que tienen. Los carteles de los puestos que venden llevan el precio que se cobra.
- Clientela: veinte vecinos anónimos repartidos por las dos calles mientras se vende (ocho con «gente» al mínimo), varias con el carro; llegan y se van sin que se vea.
- Vecinos únicos de `rondas.gd`: van al Mercao' si están libres (ni misión ni puesto de trabajo en su horario; el niño, solo en horas de calle): todos hasta las 14:00 y un tercio por turnos de hora y media después.
- Vecinos únicos con calle propia (`eventos.gd` GUESTS): Foski, Eduț y El Pochi también van cuando el Mercao' los llama y están libres. El Pochi va todo el martes como los demás, también de 10 a 13, cuando entre semana pasea por delante del Calasanz (Luis, 7 dic: «que Pochi esté los martes en el Mercao' también, al ser un evento y no dar él misión ni trabajar sus horarios cambian, como todos los NPCs»): una costumbre que no es trabajo ni misión cede ante el evento (`pochi.gd` `by_school()`; `GUEST_BUSY` ya solo guarda la puerta de Henry de Feliciano los jueves y el sueño de Vasile). Se los lleva y se los devuelve a su calle solo si nadie los ve ir ni llegar y están a más de 120 m de ti; allí se quedan delante de los puestos, cambiando de sitio cada pocos minutos. El Pochi sigue fuera de los corrillos y no tiene frases del Mercao'.
- Dolores, Feliciano y Vasile (Luis, 6 dic: «Dolores que vaya también, pero que no hable de su conversación de la calle, solo frases del Mercado, también Feliciano. Vasile que venda don sifón me parece buena idea, pero que él lo venda más caro (por supuesto que este don sifón es el que le has regalado y está revendiendo más caro para sacar dinero)»): los tres van como los demás. Dolores y Feliciano allí solo dicen sus frases del Mercao' (`dolores_mercao`, `feliciano_mercao`, cinco cada uno, por turno). Vasile tiene su sitio pasado el último puesto de la calle oeste, con una caja de cartón a los pies, y revende a 10 € (los 8 € de la tienda más 2) el Don Sifón que le regalan; siempre tiene (Luis, 7 dic: «que Vasile siempre tenga don sifón que vender, ya que le pide a todo el pueblo»), con tres cartones sobre la caja. Si llevas un pack encima, primero te lo pide como siempre y a la siguiente te vende. No va en sus horas de banco (de 1:00 a 9:00).
- Tenderos fuera de horario (Luis, 7 dic: «Procede con lo "Sin Hacer"»): quien anda de paseo con su tienda cerrada (`paseos.gd` `take`: tiendas, bares, Correa, el banco, la taquilla, la pareja del tenis...) va al Mercao' como los demás (`eventos.gd` `keepers_sync`, con `paseos.gd` `out_ids`/`stand_at`/`walk_again`): se le pone delante de un puesto y se le devuelve a su paseo solo si nadie lo ve y estás a más de 120 m. Si su tienda abre o una misión tuya lo reclama, `paseos.gd` lo recoge desde allí como desde cualquier sitio (`back`, `fetch`).
- Una frase del Mercao' para cada vecino único (38: los doce de las rondas y los tenderos; Loc `<id>_mercao`, un diálogo de dos líneas): la dicen estando dentro del Mercao' abierto, la primera vez y una de cada dos después, para que siga saliendo su charla de siempre (`eventos.line_of` desde `_chat` de game.gd). Sin frase: solo El Pochi (sus charlas son de Luis).
- Los que no tenían (Luis, 7 dic: «pon frases sobre el Mercao a los NPCs únicos que les falten»): Koke, Xandro, El Ecoletas, El Cuartos, El de las faenas, Marciano, Foski, Eduț (dos: la de falso rumano y la manchega cuando ya te ha contado la verdad), el Niño Negro Gordo de Pueblo, Katakumba, la alcaldesa, la madre del alcalde y el comentarista. Foski la dice en los puestos una de cada dos charlas, como los demás. El resto tiene guion propio antes de la charla común o no se mueve de su sitio, así que dice su frase una vez ese martes y enseguida lo de siempre (`eventos.word_of`, `game.gd` `_event_word`; cuáles, en `mercao.gd` `WORD_THERE` —solo estando en el Mercao': Koke junto a sus taxis y Eduț— y `WORD_AFAR` —donde estén, mientras el Mercao' vende—). No en mitad de una misión.
- Avisos: icono en el mapa y el minimapa mientras está (la moneda con un toldo); los vecinos lo comentan el lunes desde las 18:00 y el martes; las carreras de Xandro se saltan la ruta del ferial mientras está.
- Carteles (Luis, 7 dic, sobre la pancarta propia que le había puesto al recinto: «Quita la pancarta y pon el cartel en los carteles de evento que tenemos (los que tienen por defecto jornadas del azafrán) y ahí los martes que ponga el aviso del mercao»): el Mercao' no tiene pancarta suya. Las pancartas de fiestas del pueblo (`pancarta.gd`: las dos colgadas sobre las calles, la de la estación, la del edificio de piedra de los Arcos y el cartel del mural) dicen «MARTES, EL MERCAO'» / «EN EL RECINTO FERIAL» todo el martes, de 0:00 a 24:00, y vuelven a «JORNADAS DEL AZAFRÁN» el resto de la semana (`mercao.gd` `SIGN` y `_signs`, con `Pancarta.cambiar`). Ese día llevan además el aspecto del mercado, que es de Pretil (Luis a Pretil, 7 dic: «no hace falta "hoy", con que ponga martes mejor»; «que tenga colores completamente distintos para llamar la atención»): tela gris claro, letras azul marino con borde blanco y frutas en las esquinas, y el cartel del mural sin la flor de azafrán (`Pancarta.cambiar(SIGN, true)`, `Pancarta.es_mercado()`). El martes se compara lo que dicen y llevan con lo que toca; fuera del martes solo se repone lo de siempre si el aviso lo puso el Mercao' (`_sign_up`), nunca encima del de otro. «EN EL RECINTO FERIAL» es mío.
- Encargo «Las bragas de la Josefa» (Luis, 7 dic: «el primer martes por la mañana podría llamarte la Josefa para pedirte una bragas, te hace un bizum de 1€ y tienes que ir al mercao al puesto de bragas, que salga el objeto 3D girando que se llame "bragas de vieja" por 1€ en frente del puesto y que se pueda comprar. Al volver recibes P.C por el favor y te dice la Josefa que todos los martes hay mercao en el recinto ferial y nunca sabes que puedes encontrarte»): `bragas.gd`, que crea `mercao.gd` y al que game.gd llega por `eventos.gd` (`givers`, `can_buy`/`buy`, `side_show`/`side_drop`/`side_talk`, `carried`).
  - Llama un martes de 8:00 a 12:00 con el Mercao' vendiendo, después de su Vizum de la ropa (al menos 2 h después, para que antes llame Koke) y con las manos libres. En Modo Golismeo no (allí no suena nada). Al colgar: Vizum de 1 € y el encargo en marcha.
  - «Bragas de vieja»: objeto que gira delante del puesto de las bragas (`pickups.gd`, tipo `bragas`), 1 €, botón «Comprar (1 €)». La vendedora suelta un grito al venderlas. Salen en el inventario mientras las llevas.
  - De vuelta con la Josefa: +3 P.C., +10 de confianza y sus tres frases (todos los martes hay mercao en el recinto ferial, más barato que en las tiendas, y nunca sabes lo que te puedes encontrar).
  - Si el Mercao' recoge (23:00) sin haberlas comprado, el encargo se quita con un aviso y la Josefa vuelve a llamar el martes siguiente, ya sin mandar otro euro. Con las bragas compradas no hay prisa.
  - Hasta que se las llevas, la Josefa no va ella al Mercao' (dice que no puede salir de casa); después va como los demás y allí dice su frase de las bragas.
  - Registro: `bragas` en `godot/data/misiones.json` (encargo, necesita `vizum`, marca 15, script `eventos`), salto de desarrollo «Las bragas de la Josefa». No se pierde con el rescate del 112 (`rescate.gd` `KEEP`); si la historia ocupa el hueco de encargos, vuelve solo cuando queda libre.
  - Decidido por mí, no por Luis: las horas de la llamada, los 3 P.C. y la confianza, la segunda llamada sin euro y que ella no vaya al Mercao' mientras tanto.
- Pregonero en la radio (Luis, 7 dic: «Hay 4 audios nuevos en una nueva carpeta en radio llamada eventos. Dentro está mercao, que tiene un audio que sonará la primera vez que pongas la radio un martes sea la cadena que sea, hay cuatro para que suene una al azar cada vez y que no se repitan. Otra manera de notificar al jugador que el mercao está disponible»): los audios están en `godot/radio/eventos/mercao/mercao_1.ogg`…`mercao_4.ogg` (El Pregonero: `tools/make_pregonero.py`, `guion/pregonero.json`). El martes, desde que llegan las furgonetas hasta que recogen, la primera vez que suena la radio en un coche (a los 2 s, con cualquier emisora) se oye uno por encima de la canción, que baja de volumen mientras dura y vuelve después (`ambience.gd` `spots`, `play_spot`, `stop_spot`; `mercao.gd` `_radio_tick`). Sale uno al azar y no se repite ninguno hasta haber oído los cuatro, ni el mismo dos martes seguidos (stats `mercao_pregon_dia` y `mercao_pregones`). Con él, una línea escrita arriba (`mercao_pregon`) para quien juegue sin sonido. Si apagas la radio, bajas del coche o empieza una persecución, se corta; cambiar de emisora no lo corta. Para añadir más audios basta con seguir la numeración.
- Nota escrita de la radio: queda solo para la víspera, el lunes desde las 18:00 («Mañana, martes...»), una vez, al empezar una canción en el coche (`eventos.radio_note` desde `_song_changed`). El martes lo dice el Pregonero; la nota del martes solo sale si faltan los audios.
- Agenda: página nueva «Eventos» (la quinta, antes de Miscelánea; `com_eventos`), con una ficha por evento: nombre (y «AHORA» mientras vende, «HOY» desde que llegan las furgonetas), cuándo, dónde y qué.
- De paso: al cerrar el probador de cualquier tienda sonaba la despedida de Maxi; ahora cada tienda dice la suya (`"bye"` en `open_shop_ropa`).
- Colores de los diálogos: las palabras de los puestos que `loc.gd` pintaría como objeto o lugar de misión (el «cartel» de la Dalia, el «tabaco» de estraperlo, el «aceite» de los churros, los «dulces de convento»; en inglés ham, oil, tobacco, convent) van en `SIN_COLOR` como frases exactas (aviso de Worldbuilding, 7 dic; prueba `colores`). El jamón de Henry y de Feliciano y el molino de Genaro conservan su color: son los de las misiones. En pt/ja/it Worldbuilding reescribió esos textos en vez de añadir frases.
- El encargo tiene su tarjeta y su nodo en `guion/misiones.html` (el artefacto publicado no se ha vuelto a publicar).

**Más vivo (7 dic 2026)**

Luis, al verlo: «El mercao' está un poco vacío, debería haber cajas, cubos de basura, algo de basura por el suelo. Furgonetas y camiones aparcados por detrás con mejores modelados (usa de licencia gratuita si necesario), que también haya puestos en la parte curva de la calle exterior. Que parezca más vivo y repleto, como un verdadero mercado lleno de gente y actividad.» Y sobre las primeras fotos, con el terreno de detrás de las furgonetas y el de entre la calle oeste y la del medio rodeados en rojo y un tramo de la calle del medio en azul: «Añadiría alguna autocaravana y cajas y palets en la zona roja, y puede que un camión en la zona azul»; «Incluso algún cable uniendo dos puestos con ropa tendida quedaría increíble, ya que esta gente suele ser nómada y hace vida diaria en donde trabajan»; de los carritos: «Como al 40%» y luego «mejor al 60%, así vemos más carritos».

- Puestos: 51. A los 32 de las dos calles se suman 19 en la curva de la calle exterior (12 por fuera y 7 por dentro al principio, 11 y 8 desde las parejas, abajo; `"calle": "S"`, colocados por `_on_bend` a lo largo de `ring()`). Son segundos puestos de géneros que ya había y dicen las frases del primero (`"como"`): ninguna frase nueva. La boca de la calle del medio queda libre (`MOUTH`).
- Furgonetas y camiones: modelos del Kenney Car Kit (CC0, los que ya estaban en `assets/vehiculos`): furgoneta, camión de caja en dos tamaños, camión de plataforma y ranchera, pintados como los coches del pueblo (`mercao_puestos.gd` `VANS`, `van_mesh`; un MultiMesh por tipo y color).
- Capas nuevas: `trastos` (cajas y cajas de plástico bajo la mesa y apiladas a un lado, carretillas, el cubo o la caja de la basura de cada puesto, contenedores verdes cada tres puestos; mientras colocan y venden) y `papeles` (papeles, cartón pisado, bolsas, latas, restos de fruta; nada de ello es sólido).
- Detrás de los puestos (`mercao.gd` `_back_lot` → `back`; lo dibuja `mercao_puestos.gd`): 5 autocaravanas por fuera del anillo (el camión de caja del kit en blanco con la capuchina, las ventanas, la puerta con su escalón, las franjas, la escalera y la caja del toldo hechas encima; con el mercado puesto, unas sacan el toldo con una mesa, dos sillas y la bombona de butano y otras tienden la ropa de la trasera a un poste), unos 27 montones (pilas de palets, palets con su carga y a veces la transpaleta, montones de cajas) por fuera del anillo y entre la calle oeste y la del medio, y un camión grande en la calle del medio, contra el bordillo este cerca de la boca, con dos palets detrás. Nada pisa calles, árboles, farolas, puestos ni furgonetas, y el camión queda lejos de los taxis de Koke. La calle del medio ya no está vacía del todo: es decisión de Luis.
- Ropa tendida: una cuerda entre los postes traseros de dos puestos vecinos (`_washing_lines`, `_washing`), más las de las autocaravanas. Eran 15 cuerdas con un puesto de cada cuatro; desde las parejas (abajo) hay menos huecos entre puestos y se tiende en uno de cada tres (`WASH_EVERY`): 10 cuerdas, unas 75 prendas.
- Gente: 44 compradores en PC, 20 en móviles y 12 con «Menos» (`CROWD`, `CROWD_PHONE`, `CROWD_FEW`), repartidos por las dos calles y la curva. Van de puesto en puesto y se paran de cara a él un rato (`_browse`, `_turn`), dejando libre el centro del frente, que es donde te ponen el probador y las bragas de la Josefa. Seis de cada diez llevan carrito (las viejas las que más; también otras mujeres y algunos hombres), con los colores y dibujos de los del pueblo (`TROLLEY`).
- Hablar: con un comprador a tu lado delante de un puesto, a quien hablas es al vendedor (`mercao.gd` `prefer`, por `eventos.gd` `prefer`, gancho de dos líneas en `game.gd` `_find_interaction`). Los vecinos con nombre no ceden el sitio.
- Murmullo: la grabación de las terrazas (`assets/audio/murmur.wav`) en cinco puntos del recorrido mientras vende (`_murmur_make`, `_hear`). La prueba comprueba que suena y sigue en bucle; nadie lo ha escuchado todavía de oído.
- Decidido por Eventos, no por Luis: qué géneros se repiten en la curva y cuántos puestos caben, cuántas autocaravanas y montones y dónde, que el camión sea uno y blanco, cuántos compradores, el reparto de los carritos por edad y sexo, y el volumen del murmullo.
- Rendimiento: `python tools/run_tests.py mercao rinde --window` compara por turnos en la misma ejecución. Medido el 7 dic a mediodía, en ventana y con LDPlayer abierto (medida ruidosa, dos pasadas que coinciden): bajando la calle oeste, 50 → 22 fps con todo el mercado (−27,5 ± 4,8); en la curva, 66 → 17 (−48,9 ± 7,6); las llamadas de dibujo pasan de 869 a unas 1 900 y de 578 a unas 1 400. El desglose (`perfil:`) dice que son las figuras a la vista (44 compradores, 52 vendedores y los invitados): el tick sube de 6 a 8–12 ms (los vecinos, de 1,1 a 3,8–7,6 ms) y lo que no es tick de 10 a 18–27 ms, y al caer de 60 se encadenan de 2 a 6 ticks por fotograma. Por partes la medida no se repite de una pasada a otra (quitar los 24 compradores de más: −1,4 y −8,4 fps en la calle oeste, −12,6 y −4,1 en la curva; cajas y basura: entre +3,2 y −5,5; furgonetas: dentro del ruido), así que lo único firme es la fila de «todo».
- Más ligero (7 dic, Luis por Optimización: sí a compradores según el nivel de calidad, a vendedores que no se dibujen lejos, «déjalo en 50 metros, no me gustaría que los vendedores hiciesen pop en pantalla de repente», y a quitar trastos, papeles y el fondo en Muy baja y en el móvil): `mercao.gd` `level()` (0 Muy baja … 4 Ultra, del preajuste elegido o, si es a medida, de la distancia de dibujo) y `CROWD_LEVEL` = 12, 22, 32, 44, 44 compradores (cifras de Eventos; el móvil, 20 como mucho); `lean()` (Muy baja y móviles): sin las capas `trastos` y `papeles` y sin nada detrás de los puestos (ni autocaravanas, ni montones, ni el camión, ni ropa tendida), `_forget` rehace las capas si cambian las opciones; los vendedores llevan `fade_own = 70` (enteros hasta 50 m, fundiéndose hasta 70 y ocultos y quietos más allá: lo aplica el bucle de vecinos de game.gd, parte de Optimización, con `npc.gd` `fade_own`). Medido otra vez por Optimización (7 dic, 09:51, LDPlayer cerrado, con su parte: `_keep_apart` por casillas y los vecinos con `fade_own` ocultos y sin tick pasado su tope): calle oeste 70 → 40 fps con el mercado, curva 94 → 40; en la curva los vecinos cuestan 3,6 ms y hay 1,75 ticks por fotograma (antes 7,6 ms y 5,6). Lo que queda es sobre todo dibujo (en la curva, 568 → 1 335 llamadas).
- Parejas de puestos (7 dic, Luis por Optimización, que eligió «La 1 y la 4» de sus propuestas; la 1 es esta): de los 19 géneros que tienen dos puestos, los dos van uno al lado del otro y los atiende un solo vendedor, como un puesto largo. Siguen los 51 puestos y sus mesas; los vendedores pasan de 52 a 33 (32 de los puestos y el del tabaco).
  - Colocación (`mercao.gd`): `units()` da las unidades (un puesto solo o los dos de una pareja: el `_2` va justo detrás de su primero en `STALLS`, misma calle y lado). La pareja va en línea con una rendija de 0,34 m (`PAIR_SLIT`; los toldos no se tocan) y entre unidades hay 6 m (`GAP`). Cada puesto de pareja lleva `pareja` (el otro), `junto` (a qué lado lo tiene) y `raja`.
  - Una pareja necesita unos 10 m libres de farolas y árboles, que en los lados este de las dos calles están cada 24 m. Por eso `_on_street` busca sitio en pasos de 0,6 m hasta 40 veces (`STREET_STEP`, `STREET_TRIES`) y el orden de cada fila está elegido para que las parejas caigan en los tramos libres. Cambiaron de sitio: gafas y mercería, de la curva a la calle este (lado este, con bragas justo después de los churros); telas (la pareja), de la calle este a la curva por fuera; animales, de fuera a dentro de la curva. Quedan 16 puestos en cada calle y 19 en la curva (11 fuera, 8 dentro). En la curva las filas reparten el sitio que sobra (`_round_bend`, `bend_room`).
  - Si se cambia el orden de `STALLS`, mirar en la prueba «left out» y «none on a tree, a lamp or a post»: un orden malo deja puestos fuera.
  - El vendedor (`_make_people`: una sola entrada con `ids` de los dos puestos; `seller(id)` da el mismo para cualquiera de los dos) espera entre sus dos mesas (`pair_rest`) y se pone detrás de la del puesto ante el que estás (`_tend`, cambia su `home` y `game.gd` lo lleva andando; `at_post`); al irte de las dos, vuelve al medio. `prefer`, lo que pregona y el recao (`recao.gd` `sellers()`: un vendedor por pareja) van por vendedor.
  - Furgonetas (`mercao_puestos.gd` `_van`, `VAN_PAIR`): cada puesto conserva la suya, las dos de una pareja corridas hacia fuera y morro con morro. Los trastos de cada puesto quedan en su extremo libre (`_clutter`).
  - Decidido por Eventos, no por Luis: la rendija y los 6 m entre unidades, qué puestos cambian de fila, que el vendedor ande de una mesa a otra, las dos furgonetas por pareja y tender en uno de cada tres.
  - Prueba: `mercao` (colocación, «the two stalls of a pair are one seller's», el recao con las sartenes) y las fotos `mercao_pareja` y `mercao_pareja_atras`.
  - Contenedores (7 dic, Luis sobre las fotos de las parejas: «Tiene buena pinta. Pondría dos o tres contenedores de los que ya tenemos y lo daría por cerrado»): tres de los contenedores grandes del pueblo (`props.gd` `"container"`: beige con tapa verde, azul y amarillo), en los huecos más anchos que quedan entre dos puestos de una fila (donde una farola o un árbol hizo correrse a una pareja), uno por calle como mucho y uno en la curva, en la línea de las mesas y un metro por detrás de su frente (`mercao.gd` `_bin_spots`, `_bin_free`, `_bins_sync`). Salen con la primera capa del mercado y se van con la última; se pueden tumbar como los del pueblo. Hoy caen en el lado este de la calle oeste, el lado este de la calle este y la curva por fuera. Prueba: `mercao` («containers brought for the day») y las fotos `mercao_contenedor_1..3`.
  - Medido por Optimización (7 dic, 14:42, `mercao rinde npcprof --window`): a mediodía 88 figuras junto a los puestos (antes 105) y 33 vendedores; desde la curva se ven 59 (antes 72–74), 22 de ellos vendedores (antes 36); llamadas de dibujo en la curva 1 117 → 1 015 (sin mercado, 564); el tick de los vecinos, unos 2,2 ms. En fps la curva da entre 64 y 76 de una fila a otra con el mercado igual: no se puede afirmar una ganancia concreta en fps; lo seguro son 14 figuras y unas 100 llamadas menos.

**El recao del martes (7 dic 2026)**

Luis (por Sistemas): «me gustaría añadir que todos los martes una vez completado lo de la Josefa, se llame un NPC único para que vayas al mercao a comprarle algo, te hace vizum por valor del precio y vas al mercao a hablar con un NPC vendedor relacionado para que te lo venda (sin objeto 3D girando, solo en inventario, se puede vender por la mitad de lo que se compró). Si se lo entregas antes del jueves ganas PC y confianza, si no, pierdes confianza (la mitad de lo que ganarías) y te llama enfadado.»

Hecho en `recao.gd` (lo crea `mercao.gd`, como `bragas.gd`; prueba dentro de `mercao`; entrada `recao` del registro, salto de desarrollo `recao`):

- Quién y qué: cada martes a medianoche, desde el martes siguiente al de las bragas, se elige un vecino de la Agenda de los que conoces por nombre y tienen sus frases (nunca el mismo dos semanas seguidas) y una cosa de `GOODS`. Ese vecino no va a los puestos ese día hasta tenerla (`mercao.gd` `calls`).
- La llamada: ese martes de 9 a 13 con el mercado vendiendo y las manos libres. Al colgar, su Vizum del precio. Si no lo coges, insiste cada hora (centralita) hasta las 13; después, esa semana no hay recao.
- En el mercado: hablas con el vendedor del puesto de ese género (valen los segundos puestos de la curva) y pregunta con «Comprar (N €)» / «Ná, solo miraba». La cosa va a la pestaña «Objetos» de la mochila (se puede tirar). Si la pierdes antes de entregarla, el puesto te vende otra mientras esté, de tu dinero. El vendedor lleva la marca mientras haya algo que comprarle; el vecino, cuando la llevas encima.
- Entregada antes del jueves (hablando con el vecino con ella encima): +3 P.C., +10 de confianza y las gracias. La entrega va antes que cualquier charla suya (`eventos.hand_over`, gancho en `talk_to` de game.gd junto a `trabajos.hand_over`): así vale también con quien al hablarle hace otra cosa (el Fonsi, los de Correa, un tendero de paseo).
- Llega el jueves sin entregar: se acaba, −5 de confianza y te llama enfadado (desde las 8, una vez). Lo comprado se queda en la mochila.
- Vender por la mitad (Luis, 7 dic, preguntado dónde: «En cualquier vendedor del puesto se puede vender objetos no clave»): cualquier vendedor del mercado compra lo que llevas en «Objetos» por la mitad de lo que vale nuevo (`mercao.gd` `sale_of`, `sellable`, `_sale_ask`, `sell`; `inventario.gd` sin tocar). Tras la charla del puesto si solo habla, o como una respuesta más («Vender algo») donde te ofrece comprar; luego de una en una, «Vender <cosa> (N €)», hasta que dices que no. Precios: las doce cosas del recao por la mitad del suyo; `WORTH` para lo de las tiendas: Don Sifón 4 € (vale 8), pitillo 1 € (2 € de un paquete de tres a 6), galletas de perro 1 € las dos (paquete de cinco a 5), el kebab del bolsillo 3 € (Luis: «El kebab si se puede vender»; vale 5 € en la kebabería, `comida.gd` `PRICE`). Una mitad que no sale entera se redondea hacia arriba, la del kebab y cualquier otra (Luis: «Hmm, mejor por 3€. Mejor redondeamos a la mitad alta»; `sale_of`). El azafrán no lo compran los puestos: tiene su comprador (abajo). El jamón de Henry y lo demás de una misión son objetos clave y no se venden (Luis: «No se venden, son objetos de misión (objetos clave) desaparecen al completarla o al fracasarla»): no están en la lista de «Objetos» ni tienen precio en `WORTH`. Textos nuevos: `mercao_vender`, `mercao_vende`, `mercao_q_vender_<manchego|moro|gitano>` (sin visto bueno ni traducción).
- El hueco de los encargos (`G.side`, id `recao`) solo se ocupa mientras hay algo que comprar y el mercado vende, para no callar dos días las llamadas de los demás.
- Cosas (todas de puestos que solo hablaban): cinturón 6 €, alfombra 20, cremallera 2, hule 6, calcetines 4, manta 14, sartén 10, bacalao 8, pimentón 2, claveles 6, acelgas 2, bolso 12.
- Textos: cada vecino con su manera de hablar (Luis, 7 dic: «Que las frases entren en el modo de hablar de cada NPC único, así podemos meterlos a todos»): `<id>_recao` (la llamada), `<id>_recao_ok` (las gracias) y `<id>_recao_mal` (la bronca) para 47 vecinos de la Agenda, en español e inglés, con `{cosa}` `{Cosa}` `{puesto}` `{Puesto}` `{euros}`; la clave va con el id delante para heredar las reglas de `palabros` (los viejos dicen «entoavía», `alcalde_` y Eduț no hablan manchego). Para leerlas de un tirón: `guion/recao_frases.md`. La tanda genérica (`recao_call`, `recao_thanks`, `recao_bronca`) queda solo de reserva para quien no tuviera las suyas. Lo demás: `recao_q_<manchego|moro|gitano>`, avisos `t_recao_*`, `obj_recao_buy`, `recao_cosa_*`, `inv_n_m_*`, `inv_d_m_*`. Pasan `palabros`. Las frases de cada vecino, sin visto bueno de Luis ni traducción pt/ja/it todavía.
- Quién llama (`recao.gd` `callers`): los de la Agenda (`comunidad.gd` `roster`) que conoces y tienen `<id>_recao`. No llaman: Vasile (ese martes vende él en el mercado, `NOT_THEM`), la cabra y Rodolfo (no hablan) y El Pochi mientras Luis no escriba sus frases (sus charlas son suyas; con `pochi_recao`, `_ok` y `_mal` entra solo). Los de la Sala Cavernas (Ezequiel, Frank, Ángelus) también: andan por el pueblo siempre que su sala está cerrada, arreglada o sin arreglar (Luis, 7 dic, preguntado si debían pasear también antes de arreglarla: sí; y antes: «Podríamos hacer que los únicos de la Sala Cavernas diesen vueltas por el pueblo cuando Cavernas no está abierta. Y así participan en la vida del pueblo también»; `fiesta.gd` `_town_spot`: cada paseo empieza en una calle a menos de 320 m de la Plaza del Ayuntamiento y no en la puerta de la sala; lo comprueba `run_tests.py unicos sala`, con los paseos encendidos: de día por el pueblo, la noche de la sala cada uno en su sitio, al día siguiente otra vez por el pueblo): a nadie le llama quien no se puede encontrar antes del jueves. Los niños (Kevin-José y el Niño Negro) llaman con el móvil del abuelo y de la madre.
- Lo que dicen por la calle (Luis, 7 dic: «Fuera de la sala deberían hablar de otras cosas. Sobretodo Ángelus, que debería filosofar y tener preguntas raras y profundas y salidas de tono constantes»; aprobadas «tal cual», pasan palabros): `loc.gd` `angelus_calle` (16), `ezequiel_calle` (6) y `frank_calle` (6). `game.gd` `talk_to`, de paseo: `<lines_key>_calle` si existe; en la sala, sus frases de siempre. Ninguna da por hecha la hora ni la sala abierta (pasean a cualquier hora con la sala cerrada, arreglada o no). Prueba: `unicos` (lo primero que dice cada uno de paseo es de la calle y no de la sala). Inglés: primera versión de Eventos; Worldbuilding revisa el inglés y traduce pt/ja/it.
- Los nombres dentro de una frase: sin lo que añade su cartel entre paréntesis («El Venancio (funeraria)» → «el Venancio») y con sus contracciones («del Fonsi», «al de las sartenes», «pa'l Fonsi»): `name_of` y `es`.
- Dicho por Luis (7 dic): se llama «recao» y no «mandao»; las cifras y la lista de cosas, «Me parece bien» (+3 P.C., +10 de confianza, −5 si no llega); empieza el «martes siguiente de las bragas». De Eventos, a falta de lo que diga: las horas de la llamada y que la enfadada sea una sola.

**Falta**

- El del azafrán (Luis, 7 dic, preguntado qué da un puesto por el azafrán: «Podemos poner un quinto comprador de azafrán en el mercao, que lo compre al doble que los habituales»): «Vendedor Azafrán 5», la misma figura y el mismo trato que los cuatro del pueblo (`azafran.gd`: su `LOOK`, su `talk` y sus frases, la misma cuenta `azafran_vendido`, su círculo en los mapas), a 100 € la rosa (`mercao.gd` `SAFFRON_X := 2`, meta `azafran_x` que lee `azafran.gd`). En la boca de la calle oeste del recinto, en la línea de la fila de dentro, antes del primer puesto (`saffron_spot`). Viene y se va con la gente de los puestos, sin que lo veas, desde el día en que están los cuatro (la Tía Paca, «curro»); compra solo mientras el mercado vende (8–23 h): antes y después dice lo de montar o recoger como uno más y no tiene círculo. No es de `people`: ni puesto ni pregones del mercado (pregona lo del azafrán, como los cuatro). `azafran.gd` (de Sistemas) solo gana `guests`, el `azafran_x` en la cuenta y los invitados en `marks()` y en el pregón.
- El recao del martes: las frases de cada vecino (`guion/recao_frases.md`), las tres preguntas de «Vender algo», el nombre «Vendedor Azafrán 5» y su sitio, y que llamen también los niños tienen el visto bueno de Luis (7 dic, a las cuatro preguntas juntas: «Si a las 4»); pasadas a Worldbuilding para pt/ja/it. Quedan las frases de El Pochi, si Luis las quiere.
- Traducciones pt/ja/it: las tandas A y B están hechas (Worldbuilding, 7 dic); la tanda C (el encargo de las bragas, las 14 frases de quien no tenía y `mercao_pregon`) tiene el visto bueno de Luis (7 dic: «Sí, valen.») y también está traducida (Worldbuilding, 7 dic). No queda ninguna pendiente.

## 6. El segundo evento: la misa del domingo (propuesta, 13–14 dic 2026)

Luis, 13 dic, entre la misa, el partido, la verbena y la merienda de la Residencia: «La misa del domingo». Esto es lo que propongo. No hay nada construido hasta que Luis lo vea.

Luis, 14 dic, sobre la primera propuesta: «Bien a casi todo pero cambiaría las horas para que dé tiempo a los personajes a prepararse. Desde las 7:00 que vayan yendo a la Iglesia, que a las 11:50 ya no quede nadie fuera, a las 12:00 empieza, a las 13:00 la gente sale y a las 14:00 todo el mundo a su casa. También no tendría reparo en diseñar ropa de domingos para los personajes, lo metemos en la tienda como desbloqueo y ya está, sin que venga por defecto para el jugador. Añadiría una recompensa de +2 P.C y -5€ (lo que echas al cestillo, si tienes menos, lo que tengas).»

**Dónde y cuándo.**
- En la iglesia de El Salvador, la parroquia del juego (`iglesia.gd`, «Paroecia Divini Salvatoris» sobre la puerta).
- Luis, 14 dic: «tendría más sentido hacerlo en la iglesia de El Salvador, que además tiene una entrada abierta empedrada donde pueden esperar los personajes». Así que la gente espera en el empedrado de la Calle del Salvador (`salv_atrio.gd`: del suelo de la calle a la pared norte, la torre y la sacristía, con los tres monolitos de piedra). Desde ahí entran por el pasillo junto a la torre hasta la portada de piedra del oeste, donde está Don Anselmo. Salen por el mismo sitio y los corrillos vuelven al empedrado. La placita del oeste y el atrio del sur solo se usan si hay mucha gente.
- La misa de doce, como ya dice Venancio («Tráemelo de vuelta antes de la misa de doce»), cada domingo (día 6). Una sola misa. Solo en Madridejos, no en Camuñas (`MapData.town == ""`).
- La iglesia tendrá interior: Luis, 14 dic, «Habría que hacer la iglesia por dentro también para las animaciones y escenas durante el sermón». Lo hace Pretil con las fotos de dentro que le pasa Luis, como un set aparte (INSIDE, como los otros «dentro»). Hasta que esté, se construye lo de fuera y el sermón espera.
- El día dura 48 minutos, así que una hora del juego son dos minutos reales. El evento entero, de 7:00 a 14:00, son 14 minutos reales. Lleva sus propios tiempos y no los del Mercao'.

**Fases** (horas de Luis; entre paréntesis, lo que dura en real):
- 7:00 – 11:00 (8 min). Van yendo. Cada uno sale de su casa o deja su ronda a su hora, así que el empedrado no se llena de golpe: primero las viejas, luego los demás. Esperan fuera, en el empedrado del Salvador. Si fuera ya hay mucha gente, los que llevan más rato van entrando, para que nunca haya demasiados a la vez (por el plan de Optimización). Los coches de más se van aparcando alrededor desde las 10:30.
- 11:00 – 11:50 (1 min 40 s). Lo más lleno de fuera. Don Anselmo saluda en la portada, hay corrillo en la puerta y los hombres apuran el pitillo. Las campanas dan los tres toques, como en los pueblos: el primero a las 11:00, el segundo a las 11:30 y el último a las 11:45. Se oyen en todo el pueblo, más bajas cuanto más lejos.
- 11:50. Ya no queda nadie fuera: los últimos entran deprisa, Don Anselmo entra detrás de ellos y se cierran las puertas. Vasile también entra y se queda al fondo, junto a la puerta.
- Si una misión tuya necesita a alguien que está en misa, sale a buscarte, como en el Mercao' (la misión manda).
- 12:00 – 13:00 (2 min). Misa. El empedrado está vacío. Junto a la puerta se oye el órgano (`organo.wav`, el de la funeraria) y un murmullo.
- 13:00 – 14:00 (2 min). Salida. La gente sale por la portada y se forman corrillos en el empedrado. Unos van al bar a por el vermú y otros a Pollos Asados Javi, que abre los domingos (7 – 16), a hacer cola por el pollo. Don Anselmo despide en la puerta y Vasile vuelve a pedir en ella. Poco a poco cada uno se va a su casa.
- 14:00. Todo el mundo en su casa y cada uno con su ropa de siempre otra vez. Se van los coches de más.
- Novedad: hasta ahora todo se coloca sin que lo veas. Ver a la gente entrar y salir por la puerta es algo nuevo, y lo tengo que construir.

**Quién va.**
- Las viejas: Paca, Josefa, Dolores, Tomasa y Pili. Sus rondas ya las llevan a la iglesia por la mañana, y el domingo la misa gana. Tomasa y Pili van si su tienda está cerrada el domingo. Maruja también.
- Don Anselmo, en la puerta antes y después, y dentro durante la misa.
- Vecinos anónimos de todas las edades, como en el Mercao' pero menos: mayores, matrimonios y críos de la mano. Todos con ropa de domingo.
- Los vecinos únicos libres, con el sistema del Mercao' (GUESTS, keepers y `line_of`). Cada uno diría una frase suya sobre la misa, que hay que escribir y aprobar. No van quienes trabajan a esa hora (el bar del vermú, el asador). El Pochi y Foski no van.
- Vasile pidiendo en la puerta (sus frases ya hablan de Don Anselmo y del vino de misa).

**Ropa de domingo** (nueva, por la frase de Luis).
- Se diseña nueva. La llevan los que van a misa, de 7:00 a 14:00.
- Al jugador no le viene: no está en el creador. Se desbloquea comprándola y va al armario (`stats.armario`), como toda la ropa nueva. Se vende donde ya se vende ropa: en el MaxiPrecio, con Maxi (de lunes a sábado; el domingo cierra), y en los puestos de ropa del Mercao' los martes.
- Las piezas que propongo, sin repetir las que ya hay en el creador (traje con corbata, camisa de cuello, chaleco de vestir, rebeca, zapatos de misa):
  - Hombres: americana de domingo gris marengo, camisa blanca abrochada hasta el cuello sin corbata, pantalón de tergal con raya y, para los mayores, boina negra de domingo.
  - Mujeres: abrigo de paño con broche, falda por debajo de la rodilla, medias, bolso de mano negro y, para las más viejas, velo de misa negro.
  - Críos (solo para los vecinos, no se venden): jersey de pico, raya al lado y, las niñas, vestido con lazo y zapatos de charol.
- Modelos y materiales: con `Texturas.mat()` o el TINT_SHADER de los lotes, por el plan de Optimización. Texturas y Modelado no puede (14 dic: está con los edificios del Catastro); las haré yo con el kit de `tools/creador` y Texturas repasa los materiales al final. Antes de tocar materiales aviso a Optimización. Maxi es de Sistemas.

**Tú.**
- Por fuera, todo se ve y se oye.
- De 11:00 a 12:10, junto a la portada: «Entrar a misa». Hasta las 12:00 entras con la gente; de 12:00 a 12:10 entras tarde y alguien del último banco te lo dice. Después de las 12:10 la puerta ya no se abre.
- Al entrar, fundido y estás dentro, sentado en un banco a media nave. Se ven los vecinos que han entrado (los anónimos y los únicos que van) sentados en los bancos, Don Anselmo en el ambón y Vasile al fondo, junto a la pila. Es una escena con escenas.gd: el sermón, el cestillo que pasa por el pasillo y la salida. Sales con la gente a las 13:00. El reloj salta a las 13:00 con `set_time` de game.gd, como ya hace «Ir a día y hora» del modo desarrollo. Es el primer salto de hora fuera del modo desarrollo, así que lo aviso a Sistemas y la prueba mira que las rondas, los paseos y las fases del evento lo aguantan.
- El cestillo: echas 5 €, o lo que tengas si tienes menos. Ganas +2 P.C. Una vez cada domingo.
- El sermón va en su tono y habla a todos («sus lo digo»). Tiene que pasar palabros, tener el visto bueno de Luis y la traducción de Worldbuilding.
- Sin misiones nuevas. La historia sigue igual.

**Lo que no es mío.**
- El interior es de Pretil. `iglesia.gd` y `salv_atrio.gd` no son míos. Cerrar las puertas, el aviso de «Entrar a misa» y los coches de más necesitan el sí de quien los hizo.
- Los coches, además, el de Optimización.
- Las campanas: un repique hecho por mí, como el coral del órgano (`tools/fiambre/organo.py`).
- La ropa nueva: con Texturas y Modelado, y con Sistemas para venderla en el MaxiPrecio (la tienda es de Pretil y Maxi de Sistemas).
- El salto de hora: `set_time` está en game.gd, que es compartido; aviso a Sistemas.

**Prueba.** Un modo `misa`, como `mercao`: fases y horas, quién va y quién no, las puertas, la ropa, el cestillo, el sermón y la salida, con fotos. Optimización mide cuánta gente cabe antes de cerrarlo.

**Lo que ya dijo Luis** (14 dic): una sola misa; puedes entrar; van las viejas, Maruja, Don Anselmo, los anónimos y los únicos libres, y Vasile pide en la puerta, pero no El Pochi ni Foski; vermú y cola en el asador a la salida; azafrán debajo de un banco del atrio solo los domingos durante la misa (antes miro cómo se cuentan los azafranes del pueblo, y se lo vuelvo a preguntar a Luis al construirlo). Como solo está durante la misa, el domingo que entras te lo pierdes.

**Aceptadas por Luis el 14 dic** («ME parece bien»):
1. Los únicos que van a misa, ¿con ropa de domingo o con la suya de siempre? Yo les dejaría la suya, porque se les reconoce por ella, y la ropa de domingo para las viejas y los anónimos.
2. Si no tienes ni un euro, ¿+2 P.C. igual? Yo sí, y una vieja comenta en voz baja lo poco que has echado.
3. «Entrar a misa» de 11:00 a 12:10, y el reloj salta a las 13:00. ¿Vale?
4. Precio de la ropa de domingo: en el MaxiPrecio hoy todo vale 20 € y en el Mercao' igual. Yo la pondría algo más cara, de 30 a 60 € la pieza (la americana y el abrigo los más caros), porque es ropa de vestir.

### 6.1 Las frases de la misa (borrador para Luis, 14 dic 2026)

Luis, 14 dic: «Si, empieza. Habría que hacer la iglesia por dentro también para las animaciones y escenas durante el sermón. Avisa a Pretil para que la haga, yo le paso las fotos por dentro». Pretil, Optimización, Sistemas y Texturas tienen ya el mensaje (el de Pretil, en cola cuando lo mandé). Estas frases son solo un borrador: no están en loc.gd. Cuando Luis las apruebe, las meto, pasan palabros y Worldbuilding las traduce.

**El sermón de Don Anselmo** (uno distinto cada domingo, por turno):
1. «Queridos hermanos: el Señor multiplicó los panes y los peces.» / «En este pueblo también se multiplica algo: los chismes. Uno sale por la puerta de la iglesia y a la plaza llega con tres hijos y una herencia.» / «Así que esta semana, antes de contar ná, sus preguntáis: ¿esto lo ha dicho el Señor, o lo ha dicho la Maruja?»
2. «El octavo mandamiento dice: no darás falso testimonio ni mentirás.» / «Y el que me dijo en marzo «don Anselmo, el lunes le devuelvo los veinte euros» está aquí sentao. En la tercera fila.» / «No miro a nadie. Pero el lunes ha pasao ya treinta y cinco veces.»
3. «Hoy toca la gula, que es pecado capital.» / «Y sus lo digo con cariño: el que a la salida se come un pollo entero del asador no está celebrando el día del Señor. Está celebrando el pollo.» / «Medio pollo, hermanos. Medio. Y el otro medio, pa'l que no tiene.»
4. «Hermanos, la paz del Señor no se manda por guasap.» / «Se da aquí, con la mano y mirando a la cara. Que el domingo pasao vide a dos dándose la paz y cada uno mirando el móvil.» / «Y no eran críos, que tenían entre los dos ciento sesenta años.»
- Cierre, siempre igual: «Podéis ir en paz. Y el cestillo, que pasa ahora, también es palabra de Dios.» / «Dios sus lo pague a tos, que el tejao de la iglesia no se arregla con avemarías.»

**El cestillo** (lo dice la vecina de al lado):
- Echas 5 €: «Cinco euros. Pues sí que estás tú hoy {espléndido|espléndida}.»
- Echas menos de 5 €: «¿Eso es lo que echas? Con eso no se paga ni la vela.» / «Yo no digo ná. Pero lé visto.»
- No tienes ni un euro: «¿Ná? ¿No echas ná?» / «Pues reza el doble, que de algo tendrás que pagar.»

**Entrar tarde y la puerta cerrada**:
- De 12:00 a 12:10, una vieja del último banco, cuando entras: «A estas horas, {hijo|hija}. Siéntate atrás, que alante están las que madrugan.»
- Después de las 12:10, el aviso: «La puerta está cerrá. Haber madrugao.»

**Don Anselmo en la portada**:
- Antes (11:00 – 11:50): «Pasa, {hijo|hija}, que hoy hay sitio. Bueno, hay sitio tos los domingos.» / «Y si no entras, por lo menos no fumes en la puerta, que el humo sube y ahí arriba se lo toman a mal.»
- Después (13:00 – 14:00): «Ve en paz, {hijo|hija}. Y vuelve el domingo que viene.» / «Que la semana es mu larga y tú el jueves tiés mucho que contarme.»

**Los vecinos en el empedrado** (una frase cada uno, la misma antes y después de misa):
- Paca: «Yo vengo a las siete pa coger sitio, que alante se oye mejor.» / «No al cura. A las de detrás.»
- Josefa: «Me he puesto el abrigo bueno. El de los entierros.» / «Es el mismo, pero el domingo lo llevo con broche.»
- Dolores: «Cuarenta años viniendo a misa de doce, {hijo|hija}.» / «Me sé el sermón de memoria. Y lloro igual, ¿eh? Que una cosa no quita la otra.»
- Tomasa: «Me fumo uno antes de entrar, que dentro se hace mu largo.» / «Si preguntan mis hijos, esto es incienso.»
- Pili: «Me he puesto la faja de los domingos, que apreta más que la de diario.» / «Pa estar de rodillas no es lo mejor. Pa estar guapa, no hay otra.»
- Maruja: «Yo me pongo en el último banco, {hermoso|hermosa}.» / «Desde ahí veo quién comulga y quién no. Y quién debería.»
- Feliciano: «Hoy es domingo. Quedan cuatro días pa'l jueves.» / «Vía pedirle a Dios que el jueves haya jamón asao.» / «Si Dios es bueno, que lo es, habrá.»
- Eduț: «En Rumanía iglesia ser más grande. Con más oro. Y cura con barba hasta aquí.» / «Aquí cura sin barba. Así no poder rezar en serio. Futu-i, qué tristeza.»
- Vasile, pidiendo en la puerta: «Una monedita pa Vasile, que Vasile también ser hijo de Dios.» / «De Dios y de una señora de Constanța. Pero ella no coger el teléfono.»

**Propuesta: que el sermón se acuerde de los recaos de Don Anselmo.** Sus frases ya prometen «Te pongo en las peticiones del domingo» y «El domingo hablo de ti en la homilía. Sin decir el nombre. Casi.». Al final del sermón, si esa semana le has hecho el recao:
- «En las peticiones de hoy: por los que hacen recaos sin preguntar. Que sí, que es por ti, {hijo|hija}.»

Y si no se lo hiciste:
- «Y hay uno aquí que me debe un recao. No digo quién.» / «Pero está sentao a tu lao, {hijo|hija}. Bueno, eres tú.»

**Lo que han contestado los demás (14 dic).**
- Pretil: el interior lo apunta, pero no lo empieza hasta que Luis se lo pida en su sesión o le pase las fotos de dentro. Ve bien en principio cerrar la portada por horas y poner el aviso «Entrar a misa», pero antes quiere mirar `iglesia.gd` y `salv_atrio.gd`. Que la gente espere de pie en el empedrado, sí. Si alguien puede sentarse en los monolitos, lo mira con `asientos.gd`. Los coches no son suyos.
- Optimización:
  - Gente por nivel, como en el Mercao': [10, 16, 22, 25, 25] de Muy baja a Ultra, y 14 como mucho en móvil. Nadie aparece a menos de unos 22 m.
  - Coches: de los aparcados de traffic.gd, sin física ni tick. Entre 8 y 12; 6 en Muy baja y en móvil. Se ponen a las 10:30 y se quitan a las 14:00.
  - Nada de la misa se construye al arrancar. Se crea el domingo dentro de su horario y se libera al acabar.
  - Los materiales, por `Texturas.mat()` o el TINT_SHADER, y las texturas con mipmaps. El interior de Pretil, de unas 300 llamadas como mucho.
  - Lo medirá en PC y en el Realme cuando exista el modo `misa`.
- Sistemas:
  - El salto de hora va al principio de las escenas de dentro, cuando no se ve el pueblo, para que rondas, paseos y tráfico se coloquen antes de salir. Se hace con `set_time(13)`, `hud.obj_tag.text = _tag()` y `police.reset()`; `props.mend` no.
  - Hay que comprobar que nada se salta lo que pasa entre las 11 y las 13 (cartas, llamadas, chismes, tiendas, eventos) y bloquear la misa durante las misiones con tiempo.
  - Precio por pieza: Sistemas añade un campo «precio» en `open_shop_ropa` y `maxi.gd`. Las piezas sin precio siguen a 20 €.
  - Hay que cambiar la frase de Maxi «Tó a %d euros, ¡maxiprecio único!». Propone: «¿Te pruebas algo? Casi tó a %d euros, y lo de domingo un poquito más.» Necesita el sí de Luis.
  - El cestillo: `mini(5, money)`, `_refresh_counts()`, `add_pc(2)` y `stats["cestillo"] = día`.
- Texturas y Modelado no puede hacer la ropa. La hago yo y Texturas repasa los materiales.
- Pretil (14 dic): empieza el interior. Será `iglesia_dentro.gd`, un set sobre obra.gd colgado de `g.world.iglesia_dentro` (null en Camuñas y hasta que exista). Los nombres son provisionales:
  - Entrada: `door_out`, `out_spawn`, `out_h`, `in_door`, `in_spawn` y `open`.
  - Cura: `altar_spot`/`altar_h` y `ambo_spot`/`ambo_h`.
  - Bancos: `pews` (c, y, h, half, n, row, block), `pew_place(i, k)`, `player_pew` y `player_place`.
  - Pasillo y fondo: `aisle`, `font_spot`/`font_h` (Vasile), `back_spots` y `organ_spot` (en las fotos no hay órgano; es solo un punto para el sonido).
  - Cámaras: `shots` con «fondo», «ambon» y «altar».
  - Hace primero la caja y luego el mobiliario. No pone figuras de santos sin preguntar a Luis, ni a nadie dentro.
  - Portada oeste: hoy solo está dibujada cerrada. Para verla abierta hace falta geometría nueva, y Pretil se la enseñará a Luis antes. Hasta entonces la gente «entra» desapareciendo delante de ella.
  - Aviso «Entrar a misa»: `g.world.church.spot(-1.4, -11.2)`.
  - Coches: solo en la fila pintada del muro norte (`church.bays`). No pueden ir en el empedrado, en las plazas de discapacitados, en el pasaje de la torre ni en la plazuela. El sí es de Sistemas y Optimización.
  - Esperar de pie en el empedrado, sí; para colocar a la gente, `salv_atrio.stones`. Sentarse, solo en `stones[2]`, y con un seat() que Pretil le preguntará antes a Luis. En `stones[0]` ya está el azafrán aprobado del empedrado.
- Pretil, más tarde (14 dic): el interior está instalado y probado, pero falta el visto bueno de Luis. Cambios sobre lo provisional:
  - Entrada: `in_door` está a los pies, ante el cancel (llegar con un alcance de 0,8 m o más), e `in_spawn` 1 m más adentro.
  - Cura: `altar_h` y `ambo_h` = PI. Hay un sitio nuevo, `sede_spot`/`sede_h`: la silla del cura, que también es un asiento.
  - El presbiterio está 0,48 m más alto que la nave, con tres gradas: la altura de quien esté ahí sale de `MapData.foot(punto)`.
  - Bancos: los asientos están a `level + 0.45`. Hay 76 bancos en cuatro bloques y cada uno es un asiento de asientos.gd; `sit_down`/`stand_up` están probados.
  - Cámaras: «fondo», «ambon» y «altar».
  - Nadie va en `organ_spot`, y no se añaden luces dentro (ya hay 8 omni).
  - Los nichos están vacíos, sin figuras: lo decide Luis. La portada de fuera sigue dibujada cerrada.
- Luis aprobó el interior (vía Pretil, 14 dic): «Visto bueno, que cuando no haya misa se pueda visitar como un edifico más, que haya algún NPC de vieja dando vueltas». También dijo sí a la portada oeste abierta (con foto antes) y al asiento en `salv_atrio.stones[2]`.
  - La iglesia entra en `entradas.shops()` con la flecha de Pretil. Pretil lleva `iglesia_dentro.open`, y yo, `iglesia_dentro.misa` (true = cerrada a las visitas) y `hold_in`.
  - Lo elegido: uso la flecha de Pretil. Si entras de 11:00 a 12:10 empieza la misa, con `hold_in` hasta las 13:00. Si estás dentro a las 11:50, la misa empieza contigo dentro. De 12:10 a 13:00 pongo `misa = true`.
  - Le pedí a Pretil que la flecha y el aviso de cerrado lean `enter_key` y `closed_key` («misa_entrar» y «misa_cerrada»).

### 6.2 Cómo construirla (propuesta, 14 dic 2026)

Luis, 14 dic: «Vale, pon el azafrán ahí. Y si, empieza a construirla. Propón como hacerla?»

**Ficheros.** Un `misa.gd` nuevo, el segundo evento de `eventos.gd` (`for script in [MercaoS, MisaS]`), con la misma forma que mercao.gd: `ID = "misa"`, `DAY = 6`, `setup`, `begin`, `tick`, `on`, `open`, `phase` y `bounds`. Solo en Madridejos. Las frases las lee de loc.gd, que ya están, y `line_of` encuentra solas las «<id>_misa».
- Si hace falta, un `misa_gente.gd` aparte para la gente, como `mercao_puestos.gd` lo es para los puestos.
- Nada se construye al arrancar (lo pide Optimización). Se crea el domingo dentro de su horario y se libera a las 14:00.

**Fases** (`phase()`): «llegan» de 7:00 a 11:00, «lleno» de 11:00 a 11:50, «dentro» de 11:50 a 13:00 (la misa empieza a las 12:00) y «salen» de 13:00 a 14:00.

**Entregas**, de menos a más. Cada una con su prueba y fotos para Luis:
1. **El esqueleto.**
   - El reloj y las fases.
   - La puerta: `iglesia_dentro.misa`, `enter_key` y `closed_key`, de Pretil.
   - El azafrán, debajo de uno de los dos bancos de piedra del atrio (x 12 o 31 en el marco de la iglesia, según cuál exista: `iglesia.gd` se salta el de x 31 si el atrio se acaba antes). Al atrio se entra por el hueco de la verja frente a la puerta sur. Es una flor pequeña (0,33 m), para que quepa bajo el asiento (0,35 m). Su id es «misa».
     - Está en la lista de flores desde el arranque, así que el total de azafranes escondidos sube en uno para siempre (se lo digo a Sistemas).
     - Solo se ve y se coge los domingos de 12:00 a 13:00, porque el juego no deja coger una flor que no se ve (`_flower_there`). No hace falta tocar game.gd.
     - Es un nodo pequeño que existe desde el arranque: la única excepción a la regla de Optimización, y se lo digo.
   - Las campanas: un repique sintetizado por mí (`tools/misa/campanas.py`, como el órgano), con los tres toques de las 11:00, 11:30 y 11:45, que se oye en todo el pueblo y más bajo cuanto más lejos.
   - De 12:00 a 13:00, junto a la puerta, el órgano (`organo.wav`) y un murmullo.
   - El modo de prueba `misa`.
2. **La gente de fuera.**
   - Anónimos según el nivel: [10, 16, 22, 25, 25], y 14 en móvil. Nadie aparece a menos de 22 m.
   - Llegan poco a poco al empedrado, esperan de pie alrededor de los monolitos y en el sitio para sentarse que añade Pretil, y entran andando hasta la portada, donde desaparecen. A las 11:50 no queda nadie fuera. A las 13:00 salen por la portada y se van andando.
   - Los únicos: las viejas (Paca, Josefa, Dolores, y Tomasa y Pili con la tienda cerrada), Maruja, Feliciano, Eduț, Vasile en la puerta y Don Anselmo en la portada. Se usa lo del Mercao' (GUESTS, keepers y `line_of`) y salen El Pochi y Foski.
   - Una misión tuya que necesite a alguien manda sobre la misa.
   - Las frases de Dolores, Feliciano, Vasile y Eduț no van por `line_of`, porque están en `NO_LINE`. Van por `guest_talk` de misa.gd, que eventos.gd ya delega en cada evento.
   - Las de Don Anselmo (`anselmo_misa_antes` y `anselmo_misa_despues`) también van por un gancho propio.
   - La lista GUESTS es la misma para todos los eventos, así que misa.gd lleva su propio filtro para dejar fuera a El Pochi y a Foski.
3. **Dentro.**
   - Entras con la flecha de Pretil de 11:00 a 12:10, o estabas dentro de visita a las 11:50.
   - Se bloquea durante las misiones con tiempo, y se pone `hold_in`.
   - El salto a las 13:00 se hace al principio, a oscuras: `set_time(13)`, el texto del objetivo y `police.reset()`, como dijo Sistemas.
   - El reloj del juego sigue corriendo durante las escenas. Si la escena dura minuto y medio, saldrías a las 13:45. Por eso le pido a Sistemas un `clock_hold` en `_advance_clock` (cuatro líneas en game.gd, suyas): reloj parado durante la escena y en marcha al salir. Fuera, la misa pasa de «lleno» a «salen» sin pasar por «dentro».
   - La puerta: `iglesia_dentro.misa = true` durante toda la escena, para que la vieja de Pretil no se pasee por el sermón. Los ganchos `misa`, `hold_in`, `enter_key` y `closed_key` todavía no están en iglesia_dentro.gd. Mientras no estén, el aviso es el de Pretil («Entrar» y «Cerrao. Vuelve más tarde»).
   - En cooperativo no hay misa por dentro, porque el reloj es compartido. En el Modo Golismeo, sí.
   - Te sienta en `player_place`. Llena los bancos con quien ha entrado y pone a Don Anselmo en el ambón.
   - Planos de escenas.gd:
     - «fondo»: la gente sentada.
     - «ambon»: el sermón de la semana (uno de los cuatro, por turno) y, si toca, la coletilla del recao.
     - El cestillo pasa por el pasillo: `mini(5, dinero)`, +2 P.C. y la frase de la vecina según lo que eches, una vez cada domingo (`stats["cestillo"]`).
     - El cierre y la salida andando con todos.
   - Si llegas de 12:00 a 12:10, la vieja del último banco te dice lo de «A estas horas».
4. **Los coches de más.** 8–12, y 6 en Muy baja y en móvil, de 10:30 a 14:00, solo en `church.bays`. Salen de los aparcados de traffic.gd, sin física ni tick. Necesita el sí de Sistemas y Optimización.
5. **La ropa de domingo.** Las piezas nuevas, hechas por mí con `tools/creador`. Las llevan los anónimos y las viejas de 7:00 a 14:00. Se venden con precio por pieza (lo pone Sistemas en el MaxiPrecio) y en los puestos de ropa del Mercao', y Texturas repasa los materiales. Hasta entonces llevan la ropa de vestir que ya hay.

**Ficheros compartidos que toco** (avisando antes): selftest.gd, por el modo `misa`, y eventos.gd, que es mío. game.gd, en principio, no.

**Prueba `misa`.** Comprueba:
- Las horas de cada fase, y que en Camuñas no hay misa.
- El tope de gente por nivel, y que a las 11:50 no queda nadie fuera.
- La puerta, el azafrán (solo visible de 12:00 a 13:00, y la cuenta no cambia) y las campanas.
- La escena entera, con el cestillo (con 20 €, con 3 € y con 0 €) y solo una vez cada domingo.
- Que después del salto todo está donde toca.
- Las fotos de fuera a las 9:00, 11:30, 12:30 y 13:15, y las de dentro.

Luego Optimización la mide en el PC y en el Realme.
- Pretil, 14 dic, sobre lo que va a tener `iglesia_dentro`. Todavía no está en disco, porque Godot estaba ocupado.
  - Mías: `misa` (true = cerrada a las visitas y la vieja fuera de la vista; ponerla bajo un fundido, porque la vieja desaparece en el acto), `hold_in`, `enter_key` y `closed_key` ("" por defecto).
  - Pretil lleva `open = not misa`: también se entra de noche.
  - `closed_key` lo lee `entradas.shut_text()`. `enter_key` lo lee `entradas.enter_text()`, pero solo cuando Sistemas cambie el `Loc.t("p_entrar")` de game.gd.
  - Habrá un `church.set_door(open)` para la portada, que no se llama hasta que Luis vea la foto.
  - La Virgen está en la esquina izquierda del presbiterio, con un sólido de 1 × 1 m, lejos del altar, el ambón y la sede.
  - Pendiente en misa.gd: poner `enter_key = "misa_entrar"` en la ventana ENTER del domingo y `closed_key = "misa_cerrada"` en SHUT.

### 6.3 La ropa de domingo (quinta entrega, 14 dic 2026)

Lista aprobada por Luis («Me parece bien, hazlas»): americana de domingo (60 €), abrigo de paño (60 €), vestido de
misa (45 €) y velo de misa (30 €). Sin pantalón, medias ni bolso (el juego no tiene esas piezas). Los zagales llevan
jersey de pico (no se vende) y las zagalas el vestido de misa.

- **Piezas:** `chara.gd` AMERICANA 27, ABRIGO 28, VESTIDO_MISA 29, JERSEY_PICO 30 y el sombrero «mantilla». Mallas
  `ropa_americana.glb` y `ropa_abrigo.glb` (del pack libre, con `tools/creador/domingo.json` y `pelo.py`) y
  `gorro_mantilla.glb` (`tools/creador/mantilla.py`, hecha de cero). El vestido usa `ropa_vestido.glb`.
- **Solo en tiendas:** `creator.gd` `SHOP_ONLY_VALUES` y `shop_only()`. No salen en el creador, ni en Aleatorio, ni en
  el armario de inicio, ni en los vecinos de a diario; `game.gd` `ropa_for_sale` sí las vende.
- **Dónde:** las tres prendas en el MaxiPrecio (60, 60 y 45 €; es de Sistemas, `maxi.gd`). En el Mercao', con la
  rebaja del mercadillo: la americana en el puesto de hombre (51 €), el abrigo y el vestido en el de mujer (51 y
  39 €) y el velo en la mercería (26 €), que es el único sitio donde se vende (`mercao.gd` `SUNDAY`, `fitting()`).
- **Quién la lleva:** `misa_ropa.gd`. Toda la gente de la misa (`sunday()`, también la vecina de tu banco) y las
  cinco viejas con nombre de siete a dos si van a misa: abrigo sobre su color y, las tres mayores, el velo. Se cambian
  donde no las ves. Sin toquilla, mandil, carro, pañuelo de peña ni cadena sobre el cuello del abrigo.
- **Arreglo de la salida:** el paso lateral de quien se atasca solo va a suelo libre; ya en la plaza, si no hay por
  dónde seguir, se queda donde está (`misa_gente.gd` `_advance`, `_open`). Antes daba saltos de 1 m contra una pared.
- **Los postes de la boca:** están a 1 m uno de otro. El camino los cruza de frente, con un punto de paso 1,3 m antes y
  después (`apron()`), y a quien un poste o el de delante frena ahí durante 0,4 s se le lleva a paso de andar (`POSTS`,
  `HELD`, `WALK`: solo lo que le falta al paso de `game.gd`, y nunca a través de ti), para que `game.gd` no lo recoloque
  de golpe. La prueba mide el paso más rápido junto a los postes (1,7 m/s).
- **La sacristía:** quien espera se mueve hasta 9 m alrededor de su sitio (`game.gd` `_potter_goal`) y puede acabar al
  este de la sacristía, junto a las primeras plazas. Desde ahí el camino de entrada baja primero bordeándola
  (`SACRISTY` en `path_in`); antes iba en línea recta a través del edificio (8 saltos en la pasada completa del 14 dic).
  La prueba recorre el camino desde siete puntos y comprueba que no cruza nada construido.
- **Coches y gente:** no se crea un coche de la misa en una plaza donde hay alguien (`misa_coches.gd` `taken()`). Es una
  precaución: el fallo que se le achacó al principio era el de la sacristía.
- **Frase de la mercería** (visto bueno de Luis, 14 dic): `mercao_q_merceria`, «Lo que sí te vendo es el velo de misa,
  {galán|moza}. A %d euros, y de blonda buena.»; `mercao.gd` `_offer` usa `mercao_q_<puesto>` si existe. La rebaja del
  mercadillo se queda (51, 51, 39 y 26 €).
- **Tenderas en domingo:** con la tienda abierta van con su ropa de diario; el abrigo vuelve al cerrar (probado con
  Josefa).
- **En el móvil (Realme, 15 dic, APK de prueba `MATRI_ARGS="--selftest --misa"` de cd455afa):** `misa` 43/0. Entran 14 de
  14 por la puerta sin saltos, 84 sitios sin saltos, 5 coches (4–28 ms cada uno, uno por fotograma), todos sentados en
  135–234 ms. La prueba es consciente del móvil: gentío recortado a 14 y paso junto a los postes medido por tramo, no
  por fotograma (Android mueve a los lejanos por turnos). Registros en `logs/movil/`.
- **Pruebas:** `misa` 43/0 tres veces seguidas (fotos `misa_ropa`, `misa_ropa_espalda`, `misa_viejas`; manda uno a
  cada uno de los 84 sitios de espera: 0 saltos), `mercao` 31/0 con una compra de verdad del velo. Fotos para Luis en `guion/fotos/misa/`.

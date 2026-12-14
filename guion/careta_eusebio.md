# «Una careta pa'l Eusebio»: Maruja a ver los Pecados de Camuñas

La idea es del usuario (14 dic 2026): «Quizás una siguiente misión sencilla y que sirva para ver camuñas es que te
llame Eusebio para que lleves a Maruja a ver el evento. Y que además haya un pecado con máscara vendiendo máscaras de
pecados que puedes usar como accesorio». Propuesta de Texturas (carreras), aprobada con estas respuestas del usuario:

1. **Misión de la historia, justo después de Juani** («Si»). Camuñas queda abierto en la historia desde ella.
2. **El puesto de caretas abre todo el día** («Todo el dia»), no solo en las horas de la fiesta. **Precios
   aprobados** («Me valen esos precios»).
3. **Azafrán oculto escondido detrás de la iglesia de Camuñas** («Escondido detrás de la iglesia»).

Camuñas lo lleva ImportarCoconia (el usuario, 11 dic: «A partir de ahora llevas camuñas»).

## Cómo va

1. **La llamada.** Una mañana (antes de las 10, para llegar a la fiesta de 9:30 a 13:30), tras Juani, llama Eusebio
   (el del kiosco, siempre «de turno»): «Aquí el Eusebio. La Maruja quiere ver los Pecados de Camuñas y yo no puedo
   abandonar el kiosco: estoy de turno. Me la traes entera. Corto.»
2. **Recoger a Maruja** donde esté (su sitio de la plaza). Dos maneras de ir:
   - en tu coche, ella de pasajera (como en «velatorio», cuando Eusebio te la manda al tanatorio), por la puerta de la
     A-4;
   - en el autobús desde la estación: pagas tú los dos billetes (2 × 3 €) y en la escena del autobús sube contigo.
   En el mapa pintado del viaje (viaje_mapa.gd) va soltando cotilleos de Camuñas.
3. **En Camuñas.** Maruja va contigo a ver a los Pecados y Danzantes (game.pecados). Una escena corta del baile
   (escenas.gd) con sus comentarios de golismera («lo apunto en el archivo»). Luego te manda: «Cómprale una careta al
   Eusebio, que así va de turno y no lo conoce nadie».
4. **El Pecado de las caretas.** Un Pecado de la comparsa con su careta, sin nombre propio (como todos los papeles de
   la fiesta: camunas_fiesta_trajes.gd, «roles, not people»), en un puesto junto a la plaza, **abierto todo el día**.
   Se compra hablándole (mostrador.gd), con las etiquetas de siempre: el nombre solo y «Comprar (N €)».
5. **La vuelta.** De vuelta en Madridejos dejas a Maruja en el kiosco y Eusebio se pone la careta: «Pa'l turno. Si
   viene la Guardia Civil, no he sío yo.»
6. **Si llegas tarde** (después de las 13:30, sin Pecados ya en la calle), no se pierde: «Pos ya no hay ná que ver.
   Mañana tempranico», y se vuelve a intentar otro día.

## Las caretas (accesorio)

Las mismas caretas de la fiesta (camunas_fiesta_trajes.gd), hechas a la medida de la cabeza del jugador:

| Careta | Cuál de la fiesta | Precio |
|---|---|---|
| Careta de Pecado | «cuernos», roja con cuernos | 15 € |
| Careta de Pecadilla | «chata» | 15 € |
| Careta del Pecado Mayor | «cerdo», negra | 30 € |

- Solo se consiguen en el puesto, nunca en el creador (regla del usuario, 8 dic: lo nuevo, solo en tiendas). Te las
  pones y te las quitas donde está la ropa comprada.
- Con careta se ocultan las gafas, la barba y el gorro (hecho así el 14 dic: con sombrero o gorra la careta, que lleva
  su banda y sus cuernos, los atravesaba; al quitártela vuelven).

## Lo que hay que cambiar por dentro

- Camuñas era «de momento solo paseo» (11 dic): esta es su primera misión y su primera tienda.
- viaje.gd hoy no deja viajar a mitad de una misión (blocked()) y de una visita solo guarda el dinero, la hora y el día
  (ALLOW). Para esta misión el viaje tiene que llevarse a Maruja (su cara y sus frases, en MapData.viaje) y el paso de
  la misión, y guardar de Camuñas las caretas compradas y el azafrán encontrado.
- La misión en el registro (godot/data/misiones.json, registro.gd), tras «juani».
- Una prueba propia que haga el viaje de ida y vuelta con Maruja, compre una careta y la encuentre en la partida.

## Hecho (14 dic 2026, ImportarCoconia)

En el árbol, sin commit (va en el conjunto de la 0.5.0): `godot/scripts/careta.gd`, prueba `prueba_careta.gd`
(`python tools/run_tests.py camunas careta` y `camunas careta alreves`), registro `careta` (marca 18). Lo decidido
al construirla, con el visto bueno de Luis del 14 dic («Visto bueno»):

- La primera careta que compras con la Maruja delante, ya vistos los Pecados, es la del Eusebio, y también es tuya
  (sales del puesto con ella puesta). Si compras antes de ver a los Pecados, esa es solo tuya y hay que comprar otra.
  Con las tres compradas vale una de las tuyas.
- El Eusebio la lleva puesta solo el día que se la das.
- Si llegas tarde, la Maruja lo dice una vez al día y se queda contigo; la escena sale cuando los Pecados estén
  fuera. Si vuelves a Madridejos sin haberlos visto, se va a su plaza y hay que recogerla otra mañana (de 6 a 12:30).
- La Maruja espera en la puerta cuando entras en la estación; sube y baja del autocar detrás de ti; en el mapa del
  viaje cotillea (`careta_cotilleo`).
- La coña de Luis («en Camuñas están asalvajaos, que hay un nuevo mutilado cada pocos meses») va en la espera del
  Eusebio, en la escena de la Maruja y en sus cotilleos del viaje.
- El puesto busca solo un hueco libre de la plaza, lo más cerca que puede del Reloj; el Pecado que lo lleva no tiene
  nombre propio. En Golismeo solo te habla (no vende).
- El azafrán está al pie del muro oeste de la torre de la iglesia, en su terraza; solo se coge en visita de historia.
- En el armario de todos sale la fila «Careta: Ninguna» en gris hasta comprar una.

# Motes con historia: muestra (12-12-2026)

Lo que pidió Luis (12-12-2026): motes de pueblo con mala ostia, con su porqué; los críos también crueles; si el mote
es del cuerpo, que se vea (muleta, parche…); una página «Motes» en la Agenda. Esta es la muestra para ver el tono.
Ninguno está en `guion/apodos_reales.txt`. Luis (12-12): «me gusta el tono», y «El Pirata» mejor que «El Lince» («más hijoputesco»). Los tres primeros son los ejemplos de Luis.

Cada mote lleva: **lo cuenta** (otro vecino, cuando el del mote anda cerca) y **lo dice él o ella** (cuando le hablas).

| Mote | Quién | Receta | Se ve |
|---|---|---|---|
| El Sobaborricos | adulto | por lo que hizo | no |
| La Gacela | adulta | ironía (coja) | muleta |
| Bocamiel | adulto | ironía (tacos) | no |
| El Pirata | adulto | el cuerpo (tuerto) | parche |
| Tía Hermenegilda la Pluma | mayor | ironía (gorda) | barriga |
| Loli la Meacoches | adulta | por lo que hizo | no |
| Tío Gaspar el Garita | mayor | por lo que hizo | no |
| Tía Dorotea la Alegría | mayor | ironía (amargada) | no |
| Pepe el Venao | adulto | los cuernos | no |
| Rafa el Pianista | adulto | ironía (le faltan dedos) | mano vendada |
| El Nachete Meacamas | crío | por lo que hizo | no |
| Iker el Ensaimada | crío | el cuerpo | barriga |
| Lucía la Piojo | cría | por lo que hizo | no |

## Las frases

**El Sobaborricos**
- Lo cuenta: «¿Ves a ese? El Sobaborricos. De crío lo pillaron en la cuadra del tío Bernabé con la mano donde no
  debía, y el burro tan tranquilo.» / «Cuarenta años tié, y los burros del pueblo se le arriman.»
- Él: «Tenía seis años y era curiosidad científica. ¡Seis años, coño!»

**La Gacela**
- Lo cuenta: «Esa es la Gacela. Se rompió la cadera saltando la tapia de la ermita pa ver a un novio, y le quedó la
  pata corta.» / «Y el novio se casó con su hermana.»
- Ella: «Tú llámame Gacela otra vez y verás lo que corre la muleta.»

**Bocamiel**
- Lo cuenta: «Ahí va Bocamiel. No ha dicho una frase sin un «me cago en» desde que hizo la comunión.» / «En la
  comunión dijo dos.»
- Él: «Bocamiel, Bocamiel… Me cago en la madre que parió al que me lo puso.»

**El Pirata**
- Lo cuenta: «El Pirata. Se dejó un ojo con un cohete en las fiestas, mirando a ver por qué no explotaba.» /
  «Explotó.»
- Él: «Con un ojo veo más que tú con dos. Por ejemplo, veo que te estás riendo.»

**Tía Hermenegilda la Pluma**
- Lo cuenta: «La Tía Hermenegilda, la Pluma. Se subió a la báscula de la cooperativa y le pagaron a precio de
  aceituna.» / «De la buena, además.»
- Ella: «Pluma, pluma… Hermosa estoy, que es como hay que estar. Tú sí que estás esmirriao, zagal.»

**Loli la Meacoches**
- Lo cuenta: «Esa es la Meacoches. Una noche de fiestas se meó en el coche de los Tricornios. Con ellos dentro.» /
  «Dice que no lo vio. Lo vio tó el pueblo.»
- Ella: «Estaba aparcao en mi portal. Mi portal es mío. Y lo que caiga en él, también.»

**Tío Gaspar el Garita**
- Lo cuenta: «El Tío Gaspar, el Garita. En la mili, haciendo guardia, se cagó encima porque le maulló un gato.» /
  «Sesenta años lleva el pueblo maullándole cuando pasa.»
- Él: «Aquello no era un gato, era una alimaña. Y cállate ya, zagal, que te arreo.»

**Tía Dorotea la Alegría**
- Lo cuenta: «La Tía Dorotea, la Alegría. Enterró a tres maridos y no lloró en ninguno.» / «En el tercero se le
  escapó una sonrisa, y desde entonces.»
- Ella: «¿Alegría? La que me dieron ellos al irse.»

**Pepe el Venao**
- Lo cuenta: «El Venao. La mujer se le fue con el del butano, volvió, y se volvió a ir con el del butano nuevo.» /
  «Y él sigue pidiendo bombona. No aprende.»
- Él: «Bueno, por lo menos en mi casa butano no falta.»

**Rafa el Pianista**
- Lo cuenta: «Ese es el Pianista. Se cortó tres dedos con la radial porque quería pararla con la mano.» / «Ahora
  pa contar hasta diez se quita un zapato.»
- Él: «Con siete dedos te doy una hostia igual que con diez.»

**El Nachete Meacamas** (lo cuenta otro crío)
- Lo cuenta: «Ese es el Nachete Meacamas. En la excursión a Toledo se meó en el saco de dormir… y en el de al
  lao.» / «El de al lao era yo.»
- Él: «¡Fue el agua de la fuente! ¡Que era bendita y me la dieron a beber!»

**Iker el Ensaimada** (lo cuenta otro crío)
- Lo cuenta: «El Ensaimada. En el cumple de su primo se comió la tarta antes de soplar las velas. Con las velas.»
- Él: «Mi madre dice que soy de hueso ancho. ¡Y tu madre es una bruja!»

**Lucía la Piojo** (lo cuenta otra cría)
- Lo cuenta: «La Piojo. Trajo piojos a clase y hubo que rapar a tres niños y a la seño.» / «La seño no le ha
  vuelto a hablar.»
- Ella: «¡Que no eran míos, que eran de mi perro! ¡Y a la que me diga Piojo, se los pego!»

## Cómo iría en el juego (propuesta)

- `loc.gd`: los motes nuevos en `nombres_<voz>`, y al lado `motes_<voz>` con la misma longitud: para cada nombre,
  su historia (lo cuenta / lo dice) o vacío si es un nombre sin historia.
- Al hablar con un vecino que tiene cerca a uno con historia, a veces te la cuenta; al hablar con el del mote, a
  veces salta él.
- Agenda: página «Motes», en negro («???») hasta que te cuentan la historia, como la Colección de las bolas.
- Lo que se ve (muleta, parche, barriga, mano vendada): piezas que pone Sistemas o Texturas, con los materiales por
  `Texturas.mat()` mientras dure el plan de Optimización.
- Traducciones a pt/ja/it después, con la prueba `nombres` vigilando que las listas vayan a la par.

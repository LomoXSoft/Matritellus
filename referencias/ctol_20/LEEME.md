# Camino de Toledo 20 (`ctol20.gd`)

La casa blanca de remates azules con su patio delantero. Luis, 29/11/2026, al ver la hoja de la calle de Texturas:
«Esta casa tiene muchos detalles, se merece un esfuerzo extra aparte»; y a Sistemas: «Deja que pretil haga ctol_20 y lo
metemos en esta release también». **Estado: VISTO BUENO de Luis el 29/11 («Visto bueno y paramos»).** Sin commit.

## Qué es en el mapa

Una finca del Catastro (3696343VJ5639N, 1994) que en el mapa son dos casas de Texturas, las dos ahora `["obra"]` en
`godot/scripts/casas_calles.gd` (sus líneas de antes, en las notas compartidas: `ctol_20_antes_de_pretil.md`):

- `ctol_20`: el cuerpo de dos plantas, 4 m detrás de la línea de la calle;
- `ctol_20g`: la cochera de una planta, a ras de calle, al oeste del patio.

Sin horneado ni terraza: `ctol20.gd` se monta sobre esas dos casas del mapa (como `matias.gd`). `world.gd`:
`Ctol20S`, `var ctol20`, paso «the house of the Camino de Toledo», `_build_ctol20()` (busca las dos casas; si falta una,
no construye).

## Marco

El de `ctol_20`: origen donde el costado de la cochera toca el fondo del patio, mapa (-629.88, -416.02), +x a lo largo
de la fachada de dos plantas (u = (0.9575, 0.2885), hacia el este), +z hacia la calle; y = 0 el terreno ante la puerta.
La calle queda al sur. El terreno del juego cae 0,35 m del fondo del patio a la acera y 0,2 m a lo largo: el suelo del
patio lo sigue (5 × 3 losas a +3 cm del terreno) y cada tramo de murete toma la altura de su acera.

## Lo que se ve (Street View, noviembre de 2024) y cómo está hecho

Capturas de Texturas (`ctol_20_fotos/` en las notas compartidas) más dos mías de frente. **La lección de este sitio:**
desde el oeste la cochera tapa parte del fondo del patio y desde el este lo tapa el nº 18; hay que mirar de frente y
desde los dos lados antes de fiarse del orden de los huecos.

- **Cochera** (frente de 3,15 m en la calle): blanca, puerta de lamas blancas con su peatonal en un marco pintado de
  azul, zócalo de baldosa roja, buzón negro y cajita blanca; faldón de teja sobre una faja azul gruesa por delante y
  por el costado del patio (cubierta plana detrás). En el costado, una ventanita con reja y una placa negra **sin
  texto** (la real lleva el nombre de la casa: no se copia).
- **Patio:** a la calle, murete de baldosa de barro (15 cm) con albardilla blanca, balaustrada blanca de 24 balaustres
  torneados, cuatro pilares de la misma baldosa con azulejos azules y pardos en los cantos y remate azul (bola blanca
  en los dos de la cancela), cancela negra de hierro con volutas y copete curvo, cerrada; dos registros de contador.
  Suelo de baldosa roja, macetas. **No se entra:** el murete y la cancela tienen un sólido hasta unos 2,4 m sobre la acera (probado andando contra la cancela; el salto contra él no lo he probado).
- **Cuerpo de dos plantas** (0 a 4,4 m): ventana con reja y marco azul, cajita blanca, puerta de jambas azules con
  cortina de rayas azules y blancas en un recerco de ladrillo pardo acabado en pico, ventana tras reja labrada
  (rosetas y volutas) con macetas en el alféizar. Arriba, tres ventanas recercadas de ladrillo con persianas blancas
  (una asoma sobre la cochera). Alero de teja sobre faja azul.
- **Cuerpo bajo del este** (4,4 a 7,4 m, 12 cm por delante del otro): pared blanca bajo un remate de teja de canto
  azul y tres siluetas negras de hierro: un molino, Don Quijote a caballo con la lanza y Sancho en el burro. Son
  recortes planos de chapa como los de la casa real, no personajes del juego; van un tercio más grandes que los reales
  para que se lean desde la acera.
- El Catastro da dos plantas en todo el frente del fondo; las fotos enseñan el cuerpo bajo al este, y mandan las fotos.

Materiales propios: `"baldosa"` y `"suelo"` (baldosa de barro dibujada, triplanar), `"ladrillo"`
(`brick_wall_003@0.9` teñido a pardo), `"rayas"` (la cortina).

## La medianera del vecino (29/11, tras la 0.2.11)

El mapa marca oculta la arista oeste de `ctol_18` (−624,21 −409,53 → −619,3 −424,85) porque el anillo de Catastro de
`ctol_20` es igual de alto; `casas.gd` solo dibuja ahí el piñón por encima del alero. Con el patio y el cuerpo bajo
quedaba un hueco y se veía el ladrillo de `ctol_16` (lo vio Texturas, que transmite que Luis la quiere crema, como en
la foto i1). La dibuja `ctol20.gd`: `_plain(_here(NEXT_BACK), _ye, -2.0, NEXT_EAVES - level, "medianera")`, material
`painted_plaster_wall` teñido a e2caa2 (el color de `ctol_18`), hasta 17,36 + 6,2. Si se rehornea `ctol_18` con otra
base o altura, hay que tocar `NEXT_BACK` y `NEXT_EAVES`. Hoja `guion/fotos/ctol_20/03_medianera.jpg`. Visto bueno de Luis el 29/11 («Así está bien»); sin zócalo (Texturas).

## Azafrán

Ninguno puesto. Propuesto a Luis el 29/11: en el buzón de la cochera (se alcanza desde la acera). Luis dio el visto bueno a la casa sin contestar al azafrán: no se pone; queda propuesto.

## Pruebas

- `python tools/run_tests.py ctol20 --timeout 600` (modo nuevo, `_ctol20_checks` en `selftest.gd`, fuera de la pasada
  completa): 3/3. Hecha a mano (815+ piezas, 9 huecos, 24 balaustres, 3 figuras; `casas.gd` no la dibuja); el murete y
  la cancela te paran a tres alturas y nada pisa el asfalto; andando contra la cancela te quedas en la acera.
- `zfight solo=ctol20.gd`: exacto 0,00 m² y cerca 0,00 m².
- `aceras-suelos` 12/12 sin `escribe`.
- Todo en modo de prueba, donde la caché de casas en disco está apagada: que el juego real no saque de la caché las
  dos casas antiguas lo comprueba Sistemas (`tools/cache_casas_check.py`).

## Ficheros

- `godot/scripts/ctol20.gd` (nuevo); `godot/scripts/world.gd`, `godot/scripts/selftest.gd` (líneas insertadas);
  `godot/scripts/casas_calles.gd` (las dos entradas a `["obra"]`).
- `guion/fotos/ctol_20/01_antes_ahora.jpg`, `02_detalles.jpg` (capturas del juego). Las de Street View no salen del
  scratchpad ni de las notas compartidas.

## `ctol_22`, el borde este detrás de la casa (cerrado el 30/11/2026)

Texturas lo miró en el juego con siete vistas (desde la calle a los dos lados, desde el patio, desde arriba y desde
atrás): por encima del garaje `ctol_20g` y junto al patio, el costado de `ctol_22` sale de ladrillo, **no hay hueco**.
No hace falta medianera ni tocar su casa. Queda como está.

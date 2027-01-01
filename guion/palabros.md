# Palabros de Madridejos — chuleta para escribir diálogos

Vocabulario y frases del habla de Madridejos y su zona, para tirar de ellos al escribir el guion en manchego.
Las definiciones están resumidas con mis palabras; el trabajo original, con sus explicaciones completas, es:

- **«Ristra de palabras y frases populares»**, proyecto «Vientos del pueblo» del Plan de Lectura del instituto
  de Madridejos (cursos 2010-2012), publicado en *Madridejos. Historia y Cultura Popular*:
  https://historiaycultura.madridejos.es/2018/10/proyecto-de-investigacion-vientos-del.html
- **«Origen y significado de los apodos de Madridejos»** (José-María Moreno García, 2026), para la parte de motes:
  https://www.calameo.com/read/0014507153a798fe9f755
- **La web de José-María Moreno García** (https://www.josemariamorenogarcia.es/madridejos/), de Madridejos: el
  artículo «Mancheguismo» y su glosario de palabras manchegas (la sección «Cómo hablan los mayores», abajo) y dos
  páginas de recetas (la sección «La cocina»). Casi todo en ella es oro para el pueblo (Luis): **va en los créditos
  del juego**. Licencia Creative Commons BY-NC-ND: se cita, y no se copia ni se rehace su texto.

Copias descargadas (solo para consulta, no van en el juego): `tools/palabros_src/`.

Reglas de la casa que ya teníamos: «Enga» (no «Ea»), «La'é» (la he), «Lé» (lo he), «l'á» (le ha), participios en
-ao / -ío, «pa», «tó», «ná», «tiés», «semos», «entoavía», «m'a / m'an».

**«Entoavía» solo lo dicen los viejos; los adultos y los jóvenes dicen «toavía»** (Luis, 28-11-2026: «"entoavía" solo
para los viejos, los adultos y jóvenes que usen "toavía"»). Viejos son las charlas y murmullos de mayores (`generic_old*`,
`whisper_old*`, `ouch_old`, `luto_*`) y los vecinos con voz de viejo (Dolores, Genaro, Josefa, la madre del alcalde,
la Tía Paca, la Pili, Tomasa); la ruta del colesterol, los chismes, los avisos y Wences y La Justi, «toavía». La prueba
`palabros` lo vigila (`HABLA_VIEJA` en `selftest.gd`).

**«M'a» y «m'an», no «me ha» y «me han»** (Luis, 28-11-2026): «M'an dicho que eres rápido», «Se m'a quedao el
coche tirao». Para todos los que hablan manchego (el alcalde no); la prueba `palabros` lo vigila, y Radio Patio lo
lee «ma» / «man» (`tts_clean` en `tools/make_radio_patio.py`).

**«Sus», no «os»** (Luis, 8-12-2026: «Sus creéis que sois mu listos», «para todos menos niños»): «sus vais», «sus lo
firmo», «si sus paran». Para todos los que hablan manchego menos los críos (`generic_kid`, `crio_grito`, Kevin-José
y el Niño Negro Gordo de Pueblo), que dicen «os»; el alcalde tampoco. La prueba `palabros` lo vigila (`HABLA_NINOS`
en `selftest.gd`).

**Guasap**, no «WhatsApp»: la marca no sale en el juego; en «es» se escribe «Guasap» (Luis, 28-11-2026: «Cámbialo a Guasap»), y en «en» se dice «group chat».

Y dos más (Luis, 12-11-2026):

- **«vía»** en vez de «voy a».
- **«viacé'»** en vez de «voy a hacer» (Luis, 24-12-2026): «Viacé' lo justo». Con el pronombre detrás, junto y sin apóstrofo: «viacerme la permanente».
- **«cá»** en vez de «casa de».
- Ejemplo: «Voy a casa de Julián» → **«vía cá Julián»**.

Y más (Luis, 14-11-2026):

- **«Apretar» sin diptongo:** se conjuga sin la «i» entre la r y la e. «¡Cómo aprieta el sol!» → **«¡Cómo apreta
  el sol!»**; «Aprieta ese tornillo» → **«Apreta ese tornillo»**; «¡No aprietes más!» → **«¡No apretes más!»**.
  (Y apreto, apretas, apretan, que apreten…)
- **El mancheguismo es sobre todo de los mayores:** las palabras y las pronunciaciones de «Cómo hablan los mayores»
  (abajo) van en boca de abuelos y abuelas; los demás, alguna suelta.

Y más (Luis, 15-11-2026). Estas dos van en boca de todos, como «apreta», no solo de los mayores:

- **«Tienes» → «tiés»:** «¿Tienes prisa?» → **«¿Tiés prisa?»**; «Aquí tienes» → **«Aquí tiés»**.
- **«Dónde» y «donde» → «ande»:** «¿Dónde estás?» → **«¿Ande estás?»**; «¿De dónde eres?» → **«¿De ande eres?»**;
  «por donde» se queda en «ande», sin el «por»: «¡Engánchalo por donde puedas!» → **«¡Engánchalo ande puedas!»**;
  «¿Por dónde se habrá ido?» → **«¿Ande se habrá ido?»**. Con un nombre detrás basta con «ande», sin el verbo:
  «allí donde vive Julián» → **«allí ande Julián»**.
- La prueba `palabros` avisa si algún texto en castellano dice «aprieta», «tienes», «dónde» o «por ande».

Y más (Luis, 23-11-2026), también en boca de todos:

- **«Somos» → «semos»:** **«Semos tos amigos aquí»**.
- **«Se te» → «te se»:** «se te ha caído la cartera» → **«te se ha caío la cartera»**; los mayores lo acortan:
  **«te s'á caío la cartera»**.
- **«Vi» → «vide»:** «hace mucho que la vi» → **«hace mucho que la vide»**.
- **«Parece» → «paece»:** **«Paece que va a llover»**; y todo el verbo: «paeces», «paecen», «paecerlo». Menos el
  participio, que ya tiene su forma: «parecido» es **«parecío»** («semos mu parecíos») (Luis, 23-11-2026).
- **«De donde» → «d'ande»:** **«¿D'ande sales tú?»**.
- **«Todo» → «tó», «toda» → «toa»:** **«No te digo ná y te lo digo tó»**, **«¡Me cago en tó!»**, **«Ha venío toa la
  gente del pueblo»**. Con tilde, «tó» (antes se escribía «to»); y «to la» era un error: es «toa la».
- **«Nada» → «ná»**, también con tilde (antes «na»): **«No te digo ná»**, «Na, que solo miraba» → **«Ná, que solo miraba»**.
- **«Sentido» → «sentío»:** **«¡Que me has dao en tó el sentío!»**, «Y no en el buen sentío».
- **Sin arcaísmos:** las formas viejas de «Cómo hablan los mayores» (abora, cimenterio, escuro, dispierto, poblema,
  bueso, uguas, mujuer, ebros, busanillo…) no van en los diálogos: «Son demasiado arcaicas» (Luis, 23-11-2026).
- **«Mírala» → «míala»**, y lo mismo con todas: **míame, míate, míalo, míala, míalos** (Luis, 13-12-2026: «Sí,
  todas»): «Y mírala ahora, que no cabe por la puerta» → **«Y míala ahora, que no cabe por la puerta»**; «¡Mírame,
  mírame!» → **«¡Míame, míame!»**. Lo dice todo el que habla manchego, críos incluidos; la prueba `palabros` lo vigila
  (regla «míala»). El aviso de la Agenda («Mírala en la Agenda», `t_fondo_new`) es menú y no cambia.
- **«Bordillo» → «cerquillo»:** **«Ese cerquillo no estaba ahí»**. La peña sigue llamándose «El Bordillo» (Luis, 25-11-2026: no cambia).
- **Perros y vehículos (Luis, 25-11-2026: «Me gustan todos»):** el Renol 4L es **«un cuatro latas»**; el perro
  atropellado dice **«¡Cai, cai, cai!»**; al que le da al perro le gritan **«¡Animal! ¡Que es un perro, no un bolo!»**. Los
  textos van en `loc.gd` (`dog_*`, `car_first_*`, `chisme_perros_*`, `murmullo_galletas` y las charlas de siempre).
- **Golismero / golismera:** el cotilla (abajo, en «Cómo es la gente»). La Maruja: «Que no soy golismera, {hermoso|hermosa}.
  Yo archivo.»
- **«Moto» → «amoto»:** **«me he comprao una amoto»**; los mayores lo contraen: **«me' comprao una amoto»**.
- La prueba `palabros` avisa también si algún texto dice «se te», «vi», «parec…» (menos «parecío»), «de ande», «moto», «to» o «na» sin tilde, «sentido» o «bordillo» (menos la peña El Bordillo), y desde el 23-12-2026 también «haya / hubieran» + participio, «m'ha», «l'han», los diminutivos en -ico, «cá uno», «cerrado», «colorado», «cuñado» y los textos del periódico (`diario_textos.gd`). «Para» sin «pa» solo vale como verbo: «se para», «te para».

Y la prueba `palabros` vigila también las reglas de la casa (Luis, 17-11-2026: el Niño Negro Gordo de Pueblo se las
saltaba): «lé», «la'é», «l'á», el participio en -ao / -ío detrás de «haber» («he leío», «ha ganao»), «pa», «to / toa /
tos / toas», «na», «vía», «cá», «semos», «entoavía», «enga» y «mu» (por «muy»,
Luis, 17-11-2026: «mu bien», «el mu jeta»). No las vigila en:

- **Lo que va entre «» cuando lo dice una máquina, un menú o un letrero** (el traductor del repartidor, el GPS): los textos de `COMILLAS_FINAS`, en `selftest.gd`. Lo que un vecino cita de otro sí se vigila desde el 23-12-2026.
- **Quien habla fino a propósito:** el alcalde, que habla como un político, y Beltrán, Puri y Fran González de la Ruz. Los tres usan castellano cuidado, con «para», «dónde», «somos» y participios completos. Los padres tratan de usted al jugador y Fran tutea con educación. Carlota mantiene su jerga de macarra de los ochenta.
- **Los Heredia** mezclan el manchego de casa con voces calós como «gachó» y «parné». Mariajo acumula reproches en tres tiempos, Sinaí padre protesta entre ronquidos, los pequeños se pican, Abraham le suelta tacos a la consola y Victoria liquida la conversación en dos frases. Véase [el guion de la piscina](verano_en_la_piscina.md).
- **Lo que no es habla:** los menús, los objetivos, las pantallas de la recreativa, la placa, el «Para:» de la carta.
- **Dos frases que solo lo parecen:** «Igual para el coche» (de parar) y «la casa de al lao».
- **Lo que Luis escribió tal cual:** «Noooo, que vaaa, muy normal todo» (la respuesta al alcalde, `guion/ajedrez.md`).

Esa lista es `HABLA_FINA`, en `selftest.gd`: un personaje nuevo que hable fino a propósito se apunta ahí.

---

## El pueblo por dentro (para ambientar)

Cosas que pasan en el pueblo y cuándo, para que los vecinos las nombren y el calendario del juego tenga con qué
llenarse. (Lo va contando Luis; los negocios llevan nombre cambiado, como todos.)

- **El Petril** es la plazuela con escaleras delante del antiguo convento de San Francisco.
  Tanto los mayores como los jóvenes quedan «en el Petril».
- **Las Sierras** es como se conoce al monte público de Madridejos («Me subo a las Sierras a desconectar»).
- **El Cristo** es la ermita del Cristo del Prado. Para hablar del paseo se dice «dar una vuelta al Cristo».

- **El hospitalillo** es el centro de salud. Así le llaman muchos mayores y también algunos jóvenes
  («He estao hora y media en el hospitalillo pa que me miren una uña»). En el plano, los letreros y las
  indicaciones al jugador se mantiene «Centro de Salud».

- **Los martes hay mercado («mercao») en el recinto ferial.** Es el día de salir a comprar y a que te vean: medio
  pueblo pasa por allí por la mañana. En el juego sirve de punto de referencia: la casa que heredas está «tan lejos
  del mercao».
- **Martes y domingos hay pollos asaos en Pollos Javi** (el de verdad se llama de otra manera). El martes coincide
  con el mercado; el domingo es el pollo de no cocinar. Quien llega tarde se queda sin pollo.
- **La ruta del colesterol** es la Carretera Antigua de Madrid a Cádiz («Ctra. Antigua Madrid Cádiz» en los letreros).
  Tiene acera a lo largo, entre la carretera y el campo, y es donde la gente sale a andar un poco cuando hace bueno.
  En el juego es la carretera que cruza el mapa de norte a sur por el este; los vecinos la nombran así (en los dichos
  de mayores, de los demás y de los críos), y los que andan por ella tienen sus frases (`ruta_colesterol` en loc.gd).
  Foto: `referencias/ruta_colesterol/`.
- **El Colegio Público está hecho sobre el cementerio viejo** (Luis, 27-11-2026, por Pretil: «Está construido sobre las
  ruinas del antiguo cementerio»). Es el colegio de entre la calle de los Huertos, la del Socorro y la del Santo; en el
  juego se llama solo «Colegio Público» (su nombre real no sale). Pretil esconde unos huesos y una calavera en el que
  construye a mano, como guiño. Da para que los críos se asusten unos a otros y los mayores se acuerden de cuando
  aquello era camposanto.
  Cinco frases con su visto bueno (Luis, 28-11-2026: «Me gustan todas menos» el murmullo de niño, que no entra): dos de
  críos (los muertos bajo el arenero, el esqueleto de la reja), dos de mayores (allí se enterraba; el abuelo bajo la clase
  de los de seis años) y una de vecinos (los huesos a capazos en las obras), en `generic_kid`, `generic_old` y `generic`.

- **Los Kintos** (Luis, 2-12-2026): los **kintos** (o quintos) son la generación que cumple 18 años ese año; quien
  nació en 2000 fue kinto en 2018. Viene de la **quinta**, la gente de una misma edad: «Ese es de mi quinta», «Felipe
  es de tu quinta, ¿no?» (se oye mucho). Las pintadas de «VIVA LOS KINTOS» con el año salen por las tapias: en el juego,
  la del solar tapiado de la Calle del Salvador, con «1990» al lado (`salv_solar.gd`). Da para que los vecinos se
  pregunten de qué quinta son, y para los mayores acordándose de su año de kintos.

- **Gentilicios** (Luis, 23-11-2026):

  | Pueblo | Formal | De andar por casa | Burlón |
  |---|---|---|---|
  | Madridejos | madridejense | **barrudo / barruda** | — |
  | Consuegra | consaburense | **cabezón / cabezona** | **consuegrero / consuegrera** (despectivo) |
  | Camuñas | camuñero / camuñera | — | **de Coconia** |

  Fino solo lo dice el alcalde (o un cartel); los demás dicen «barrudos», «los cabezones» o «los de Coconia».

- **Las peñas** (en el juego, los grafitis de cada una salen por las paredes del pueblo; Luis hizo sus logos):
  - **Nietos de Marzo**: azul y naranja, un sol sobre un tejado en triángulo. (Hasta el 13/11/2026 se llamaban «Nietos de
    Marzo» en el juego; Luis lo dejó como en su logo.)
  - **La Croquetilla** («Peña Manchega»): una croqueta con zapatillas y un botellín en la mano.
  - **El Bordillo**: la silla de plástico blanca y las latas a la puerta de casa. Es el nombre del juego: la peña real
    se llama de otra forma y no se puede usar. Se queda «El Bordillo» aunque «bordillo» sea «cerquillo» (Luis, 25-11-2026);
    nadie la llama de otra manera en los textos.
  - **Peña Centradito** (antes «Los Centraditos» en el juego): un caballo con gafas de sol y el lema «Iustitia ·
    Exactitudo · Perfectio». Son los **cabalitos** del pueblo: quisquillosos, todo exacto, todo en su sitio.
  - **Costrola Peña** (nueva): un bandido con sombrero y pañuelo rojo, una torre y un árbol; rojo y amarillo.
  - **Peña Al Prao'** (nueva), de 1978: verde y blanco, «Madridejos» encima.

## Hacer cosas

| Palabro | Qué quiere decir |
|---|---|
| abocicarse | arrimar mucho la cara a algo |
| amorugarse | apagarse, quedarse mustio (el fuego o una persona) |
| apescarse | apoyarse con fuerza en algo o en alguien |
| asobinarse | echarse encima de alguien hasta agobiarlo |
| atalajarse | vestirse de gala (de aparejar a las mulas) |
| ponerse de majo | ponerse la ropa buena |
| dar colodrones | ir dando bandazos (como quien ha bebido) |
| dar la cabezá / despedirse del muerto | dar el pésame |
| dar un tabardillo / un turrutaco | darle a uno un mal, un vahído, un colapso |
| desuncir | soltar de una vez una faena que te tenía uncido |
| echar una firma | remover el brasero con la badila |
| echar un enramao | protestar contra algo (antes: ensuciar la fachada del viudo que se casaba) |
| entorilar | llevar a alguien adonde tú quieres |
| escastrar | limpiar a fondo lo que está pegado |
| japotear | lavar a conciencia con jabón |
| espacharse | darse prisa («¡espáchate!») |
| estar al recancho | estar al sol o al abrigo |
| estar al ventestate | estar a la intemperie |
| estar disimulao | estar enfadado con alguien cercano (pareja, familia), de morros |
| estar lodao / jinchón | estar lleno de comer; estar gordo |
| hacer una lobá | pasarse, sobre todo comiendo |
| henchir la andorga | comer hasta hartarse |
| jinglar | lloriquear (los críos) |
| poner como hoja perejil | poner verde a alguien |
| poner púpulas | poner pegas |
| quedarse a casco | quedarse sin nada, fuera del reparto |
| ramalear | no ir por donde hay que ir |
| santonear | dar vueltas sin rumbo (de dar vueltas a la ermita de San Antón) |
| hacer de sábado | la limpieza gorda de la semana |
| poner / plantar el hato | montar el campamento en el campo o en la romería |
| coger una liebre | caerse y ponerse perdido de barro |
| haber mudación | cambiar el tiempo de golpe |
| hablar moniquito / boniquito | hablar bajo y despacio |

## Frases hechas

- **A cascaporro** — en cantidad.
- **Antaño fui y ahora vengo** — para el que tarda una eternidad.
- **Bastante pinta un perro con un cantazo** — con reñir una vez no se arregla nada.
- **¡Cómo podrá una con tanto!** — queja de quien carga con toda la casa.
- **Dar las últimas bocanás** — estar en las últimas (como la peonza antes de pararse).
- **En la familia que hay un tonto, todos rilean** — de casta le viene.
- **Estar a revientabotana** — lleno hasta reventar.
- **Estar repellendo** — ir muy prieto.
- **Ir regular** — sirve para bien y para mal: «¡Regular iba cuando salía del bar!».
- **Ni más más ni más menos** — y punto; para zanjar.
- **No me cogía de susto** — se veía venir.
- **No te digo ná y te lo digo tó** — sin comentarios.
- **No sabes con quién te juegas los cuartos / las fincas** — cuidado con ese.
- **No salirse de las carrilás** — ir por lo marcado.
- **Oler a cuquillo** — oler mal. **Oler a chinforro** — oler a humo.
- **¡Qué cansera!** — qué cansancio.
- **Ser como lavar la cara al gorrino** — no servir de nada.
- **Te ha salido marra** — te ha salido rana, no produce.
- **Tener la cabeza mandá a componer** — estar un poco ido.
- **Tener una boca como una espuerta (terrera)** — bocazas.
- **Tener más entresijos que un mondongo** — ser complicadísimo.
- **Trote gorrinero** — manera de correr de algunos.
- **Tener ahogaciones / ardorás** — ahogos / sofocos.
- **En tó lo alto** — arriba del todo («pa eso lo pusieron en tó lo alto»; Luis, 23/11/2026).

## Exclamaciones

- **¡Cabalito!** — exacto. · **¡Pachasco!** — ¡solo faltaba! (de «para chasco»). · **¡Qué risión!** — qué risa.
- **¡Jesús amante!**, **¡Jesús qué pena!** — muletilla para todo: pena, susto, alegría.
- **¡Seja atrás!** — ¡atrás! (se le decía a las mulas).
- **¡Vaya cuajo!** — qué pachorra tiene.
- **¡Velay!** — puede ser, ya ves: «velay que venga».

## Cosas

apichusques (trastos sin valor) · atalines (cuerdas) · cacharra (recipiente, garrafa) · cerquillo (el bordillo:
el escalón de la puerta de la calle y el de la acera; «cerquillo» y «bordillo» se dicen igual, son lo mismo; pa tomar el fresco uno se sienta **en un cerquillo**, no «en un poyo»: Luis, 23/11/2026) · guaril (el pequeño de un montón) · guisopo (fregona, brocha gorda) · hato (la ropa) ·
nidos (rincones donde se amontona todo) · paereja (tapia de linde) · ruillo (apero para amontonar la parva) ·
salicón (la bola de pinchos seca que rueda por el campo; en Consuegra, calamino) · senapismo (trasto inútil, cosa
o persona).

**Los riñones** (el usuario, 15/11/2026): así se llama a la espalda cuando duele, la parte baja sobre todo.
«Me duelen los riñones de estar agachao todo el día.» · «Menudo golpe me di en los riñones la semana pasada.»

**«Tiene más mierda que un jamón»** (Luis, 23-12-2026): de algo muy sucio.

**El desazón** (Luis, 28-11-2026): cuando a un niño o a un animal le molestan los dientes y lo muerde todo; se dice
en masculino. «Uy, cómo muerde el juguete. Menudo desazón tiene.»
**Baío**, no «vahído» (Luis, 28-11-2026): el mareo de cuando casi te desmayas. «El otro día me dio un baío del
calor y casi me desmayo.»
Seis frases con ellas, aprobadas (Luis, 28-11-2026: «Molan todas»): amancebaos y espuertas en `generic_old` y
`generic_kid`, el baío en `generic_old`, el desazón en `generic`.

## El campo: aceituna, vendimia, pistachos y comer fuera (contado por el autor)

**Cuadrillas y faenas** (Luis, 16-12-2026). Para los anuncios del [tablón del pueblo](maquetas/pausa.html) y las conversaciones entre vecinos.

- **Aceituneros** — quienes van a coger aceituna. «A la Loli le faltan dos aceituneros pa completar la cuadrilla».
- **Vendimiaores** — quienes van a vendimiar, a coger la uva. Así se dice «vendimiadores» en el pueblo, sin la d de «-dores». «¿Han salío ya los vendimiaores?».
- **Chuponar** — quitar los **chupones**, las ramas bajeras de las olivas. Aquí se llama **oliva** al árbol. «Mañana vía chuponar las olivas del cerro».
- **Plantar pistachos** — poner los árboles en la tierra. «Mi primo anda buscando gente pa plantar pistachos».

**Enseres, faenas y comidas** de las frases de la pantalla de carga (`loc.gd`, «loading_chores»).

- **Lenzones** — mantas o lonas grandes y pesadas que se tienden debajo del olivo para recoger la aceituna que se
  tira. «Echando los lenzones al remolque».
- **Maquinillo** — máquina portátil con motor eléctrico que hace vibrar las ramas del olivo para que caiga mejor la
  aceituna.
- **Peine** — en la aceituna, una especie de tenedor eléctrico con motor, parecido al maquinillo pero mucho más
  ligero, que «peina» la oliva y tira las aceitunas al suelo.
- **Mojete** — cocido con carne y patatas que se suele hacer en el campo para comer.
- **Lumbre** — el fuego que se hace en el campo para cocinar o para entrar en calor. «Palos pa la lumbre».
- **Canto** — piedra. «Buscando unas hojas o un canto liso»: cuando vas a cagar al campo y no llevas papel, te
  limpias con hojas (de vid, por ejemplo) o con una piedra suave y lisa.
- **Espuerta(s)** — barreño de caucho o de mimbre, con dos asas para llevarlo entre dos, donde se va echando la uva en
  la vendimia (Luis lo repite el 28-11-2026: «barreño donde se pone la uva mientras se vendimia»).
- **Piedras calientes en los bolsillos** — en invierno se cogen piedras o brasas de la lumbre y se echan en los
  bolsillos para entrar en calor y no perderlo.

## Cómo es la gente

| Palabro | Qué quiere decir |
|---|---|
| ajoprisas | el que todo lo quiere ya |
| amancebaos | pareja que vive junta y hace vida de casados, pero sin estar casados (Luis, 28-11-2026) |
| andurriero / andorrero | el que está todo el día en la calle haciendo que hace |
| bocarán / bocalán | el que habla de más |
| cabalito | quisquilloso: el que lo quiere todo exacto. Despectivo, lo que en fino sería «perfeccionista» |
| cacero | cazador |
| celemín | torpe (era una medida de grano) |
| chichiribaile | el que no para quieto |
| chumeco | gracioso, amigo de hacer gracias |
| disponianta | la que lo dispone y lo manda todo |
| escuelante | estudiante («buen / mal escuelante») |
| golismero / golismera | cotilla: el que todo lo curiosea y se mete en lo de los demás (Luis, 23-11-2026) |
| lanterillo | viejo, dicho con retintín |
| medios | mellizos |
| apechusque | mareo, bajón o indisposición repentina (Luis, 23-12-2026): «ayer me dio un apechusque al ver el recibo de la luz» |
| cenutrio / cenutria | tosco, bruto o poco avispado; según el tono, cariño o pulla (Luis, 23-12-2026) |
| desaborío / desaboría | seco, antipático o que desprecia lo que se le ofrece (Luis, 23-12-2026): «¡No seas desaborío, que te pongo un plato monillo!» |
| monillo / monilla | pequeño, de tamaño o de estatura (Luis, 13-12-2026): «¡Qué chico más pequeño!» → **«¡Qué chico más monillo!»**; «el hombre ese que es muy bajito» → **«el hombre ese que es mu monillo»**. No quiere decir «bonito» |
| ir monono | ir borracho |
| salicón | arisco, poco sociable |
| tempranillo | el nacido antes de tiempo (o antes de la boda) |

## Insultos (de menos a más)

sinso (soso) · sin fuste (sin fundamento) · zaragallón (grandón y sin fuste) · frasco, pascasio (tonto) · estar
atocinao (estar tonto) · cansino (repetitivo) · modorro (pesado) · mojón (el que está siempre en medio sin hacer
nada) · zanguango (vago) · cuesco, avichucho (cabezón) · zanahorio (intratable) · bacín (pelota, adulador — ojo:
en el juego ya lo usa la tía Paca) · chirrinchano / currucanero (miserable, aprovechado; es de Consuegra) · mozo
rancio (solterón) · silero (el que vivía en un silo; despectivo) · manfrodita (despectivo para el hombre de modales
afeminados; deformación de «hermafrodita»).

Criterio del juego: sin censura. Los insultos son los que son y se usan como se usan en el pueblo.

## Comparaciones

- Más cansino que las moscas en vendimia.
- Más seco que el ojo de… (y el nombre de alguien del pueblo: en el juego, uno inventado).
- Más blanco que el jalbiego (pálido como la cal).
- Ser cagaíto a… / ser purito a… (ser clavado a su padre, a su madre).
- Ser más guarra que la tía Ciénaga.

## Del «curso acelerado de madridejense» (Castilla-La Mancha Media, 2015)

Vídeo de un minuto: https://www.youtube.com/watch?v=jt58-s3TPbU — sacado de su descripción y de los subtítulos
automáticos, que fallan bastante; lo marcado con (?) es lo que he entendido, no seguro.

| Palabro | Qué quiere decir |
|---|---|
| pitarras, pitarrillas | las legañas: lo primero que se quita uno al levantarse |
| cerquillo | el escalón de la puerta de entrada (ya estaba arriba) |
| santonear más que el borrico de San Antón | dar más vueltas que nadie sin ir a ningún sitio |
| llegar desalambreao | llegar muerto de hambre y de sed, «con de todo» |
| pegar un rabión | lo que te da por hincharte a comer: un atracón que sienta mal (?) |
| (comida) revenía | pasada: que huele o sabe mal |
| monillo, monilla | el pequeño de la casa, por muy mayor que sea: «soy siempre la monilla» (de «monillo», pequeño; ver «Cómo es la gente») |
| chumeco | dicho como halago: «¡mira qué chumeco es!» |
| chiquiñuelas | lo que te llaman para mandarte callar: «anda, cállate, chiquiñuelas» — poca cosa, simple (?) |

## Lo que se sacó de José Mota (13-12-2026)

De los subtítulos de 62 vídeos suyos de pueblo: maneras de hablar, nunca sus chistes. Las 42 propuestas y las
respuestas de Luis están en `guion/mota_propuestas.md`; las frases, en `generic_old`, `generic` y `generic_kid`.

**Lo de Mota no se usa** (Luis, 13-12-2026: «De José Mota puro no usar nada»). Ni sus muletillas («pero hoy no, mañana»,
«la condumia»), ni sus inventos («el corral de los quietos»), ni sus personajes. Tampoco «¡ansia viva!», «demasiado
vinculado a José Mota». **La excepción es «a ver si me comprendes»**: se dice en el pueblo como una frase más, y
alguno la tiene de coletilla.

**No se dice en Madridejos** (Luis): «la mi mujer» (el artículo delante del posesivo); «la viajera» por el autobús de
línea; el diminutivo en **-ico** («lastimica»). Allí se dice **-ito**, y también **-illo**. El 23-12-2026 Luis aprobó quitarlo de todo el juego, también a los Heredia; solo queda el «ahorica» que aprende Vasile.

**Aprobado por Luis el 23-12-2026, tras el repaso de todo el juego:** «ca» es «cada» («ca uno», «ca vez») y «cá» es «casa de»; los carteles dicen «Cerrao» y «Cerrá»; fuera «agüela», «agora», «tamién», «en cuanti» y «naide» (este último solo lo conserva el Tío Gerardo); «aluego» se queda; «voy al» no pasa a «vía al».

| Palabro | Qué quiere decir |
|---|---|
| se conoce que… | por lo que se ve: el chisme que se deduce sin haber visto nada |
| la que se lió / la que formó | el escándalo que hubo |
| andar por las esquinas | lo sabe ya todo el pueblo |
| varear | tirar la aceituna dando con la vara |
| tontaina | tonto, dicho flojito (también entre críos) |
| cabestro | bruto, animal |
| roñoso | tacaño |
| gentuza | gente de fuera que no gusta |
| mostillo | dulce de mosto cocido de la vendimia |
| el hito de la linde | la piedra que marca dónde acaba tu tierra, y por la que se pelean los vecinos |
| darle a uno un aire | ponerse malo por una corriente |
| secarral | tierra seca, cuando no llueve |
| quemarse la sangre | rabiar |

**Juramentos y Dios:** «que me caiga un rayo si…», «que Dios nos pille confesaos», «Dios se lo pague», «Sodoma y
Gomorra», «¡la madre que te parió!», «sí, hombre, sí» (el sí que es un no).

**Refranes:** «salir de Málaga pa meterse en Malagón» y «de Guatemala a Guatepeor» (de mal en peor); «a borrico muerto,
la cebada al rabo»; «quien nace lechón, muere cochino»; «no es trigo limpio»; **«lo suyo y lo del vecino»** (Luis: así,
no «lo del inglés»); «pa dar y regalar»; «unos tienen la fama y otros cardan la lana»; «cuando el río suena, agua lleva».
Y uno fuerte de Luis: **«Guarra la madre, guarra la hija, guarra la manta que las cobija.»**

**Cómo se cuenta un chisme:** «se conoce que…»; el razonamiento en cadena («si… es que…, y si… es que…»); señalar por la
familia o el oficio («la hija del de las bombonas»); «yo no digo ná, pero…»; cerrar con «esto no lo sabe nadie, ¿eh?».
**Cómo se echa una bronca:** pregunta tras pregunta («¿y te paece bonito? ¿quién te has creío que eres?»); el «no tiene»
tres veces, subiendo; meter a toda la familia; «ya ni vienes por… ni pasas por…»; la amenaza con remate («te pongo
mirando pa Consuegra»); «mira que te tenía dicho…».

---

## Motes

En el pueblo casi nadie se libra del mote, y se hereda. El diccionario de apodos reúne más de mil trescientos y
los ordena por cómo se forman; sirve de receta para inventar los de los personajes:

1. **Por el objeto o el oficio** — lo que usa, vende o come siempre.
2. **Por una acción** (verbo + cosa) — algo que hizo una vez y se le quedó para siempre.
3. **Por el cuerpo, exagerado** — un rasgo físico llevado al límite.
4. **Por un animal** al que se parece o suena.
5. **Por su manera de hablar** — una muletilla, un tartamudeo, una frase que repite.
6. **Por el carácter, o por ironía** — llamar justo lo contrario de lo que es.
7. **Por un antepasado** — un viaje, un oficio antiguo, ya sin relación con quien lo lleva.
8. **Por el pueblo de donde vino** la familia.
9. **Por el nombre acortado** de crío, que se queda de por vida.

Además: los vecinos de Madridejos son **barrudos** (por el barro de los alfareros), y a una familia entera se la
nombra en plural por el nombre del abuelo o la abuela.

**Importante:** los motes reales son de familias reales, y aquí se reconocen. `guion/apodos_reales.txt` es la
lista de los que recoge el diccionario: sirve para **no** ponérselos a ningún personaje y para comprobar que un
mote inventado no coincide con uno de verdad. (Ya había uno: la cisterna de la cooperativa se llamaba «Portes El
Chato», y Chato es mote real; ahora es «Portes Ya Voy».)

---

## Cómo hablan los mayores (el «mancheguismo» de José-María Moreno García)

Sacado de su artículo «Mancheguismo» y de su glosario de palabras manchegas
(https://www.josemariamorenogarcia.es/madridejos/mancheguismo.htm y las páginas de cada letra). Él es de Madridejos,
y su web es oro para el pueblo: va citado en los créditos del juego. Su licencia (Creative Commons BY-NC-ND) no deja
copiar ni rehacer sus textos: aquí está resumido con mis palabras, y en el juego solo usamos las palabras.

**Quién habla así: sobre todo los mayores** (Luis, 14-11-2026). Los abuelos y las abuelas del pueblo sacan este
vocabulario y estas pronunciaciones; la gente de mediana edad, alguna palabra suelta; los jóvenes, casi nada (y si
la dicen, es de guasa o porque se la han oído a la abuela). En el juego: los vecinos con voz de viejo tienen sus
propias frases (`generic_old`, `whisper_old`, `ouch_old` en `loc.gd`).

### Cómo se pronuncia (para escribir las frases de los mayores)

- **Se comen la -d- y la -r-:** pasao, comío; almoha (almohada), temporá, ná; lañaor (lañador), herraúra.
  Con pronombre detrás, el verbo pierde la -r: «convidalo», «remojalo». Y a veces se lleva una -n: «al vesen, se
  abrazaron». «Le tién envidia» (tiene).
- **La l y la r se cambian:** arbañil, barcón / alfileles, talleles; trastol.
- **Cambian sílabas de sitio:** niervos, pedricar, trempano, cudiao, bulra.
- **cu- y gu- se vuelven bu-:** buchillo (cuchillo), bujero, busano, buardián; y al revés: goína (boina), gufanda.
- **h entre vocales suena b:** abora, bueso, buérfano. Delante de u, una b: burraca (urraca), busagre.
- **Palabras torcidas que dicen los mayores:** dispierto, ivierno, premiso, pisebre, sepoltura, antiayer,
  almenaque, rilera, trompezar, uguas (uvas), alcagüete o arcagüete (cacahuete), cocote (cogote), mujuer, alvellana,
  salampión (sarampión), entavía, ande (adónde), haiga, juebar (jugar), vantarse, vacear, reite (ríete), golver
  (oler), gomitar, piejo, tenaja, toballa, estijeras, escuro, cimenterio, cera (acera), jersé, cocreta,
  almóndiga, bayonesa, cenahoria, mondarina, poblema, polígano, pendaño, prazuelas.
- **Lo moderno, a su manera:** afoto, amoto, arradio, transitor, lástico, niki (polo), peludo o celpudo (felpudo),
  pesiglás, ebro (euro), la pendi (el apéndice), la nalis (el análisis), endición (inyección), «cláusulas y
  depositorios» (cápsulas y supositorios), viringitis, visícula, tericia, anastesia, paralís.

### Frases y giros

| Lo dicen así | Qué quiere decir |
|---|---|
| ¿Ande fiste? | ¿Dónde fuiste? |
| aína, aínas | por poco, enseguida («aína si llego») |
| si fuas ido | si hubieras ido |
| ¿vies solo? / veste de aquí / veros | ¿vienes solo? / vete de aquí / marchaos |
| vis con Dios | despedida: anda con Dios |
| ven a caquí | ven aquí |
| en ca, an cá | en casa de (como nuestro «cá») |
| ¡Adius! / ¡Papo! / ¡Arrea! / ¡Atiza! / ¡Amos que…! | sorpresa, asombro |
| ¡No te amuela! | ¡no te fastidia! |
| ¡Ñalo! / ñaque | ¡míralo! / mira que… («¡ñaque eres tonto!») |
| ¡Ojooo! | ¡ya está bien, qué pesado! |
| ¡Qué fatiga me da! | qué raro se me hace (lo nuevo no les entra) |
| ¡Qué cabalito! | qué justo, qué exacto (ver «cabalito» arriba) |
| ¡Vaya fenómeno! | dicho del que está muy gordo |
| a cagaíto | despacito, flojito |
| al remate | al final, por fin |
| avel | claro, por supuesto |
| contra más… | cuanto más… |
| dar ansia | dar rabia, molestar |
| de mal acate | cuando menos te lo esperes |
| echusté | una barbaridad («echusté lo que llueve») |
| poque | puede que |
| velaí que… | a lo mejor… |
| hacer rancho | hacer sitio («hazme rancho, que me siento») |
| hacer corchetes | tiritar de frío |
| ponerse en cachas | ponerse en cuclillas |
| meter cazo, meter zanco | colocarse con ventaja (jugando) |
| meter el cuezo | meterse donde no le llaman |
| fobar con alguien | tomarla con él |
| ni a la ventana te asomes | ni se te ocurra |
| no te pongas en tol chorro | no te quedes en la corriente |
| la medía del tío Sergio | medido a ojo (el carpintero que medía con las manos) |
| eres peor que Arrancao | eres malo, o muy trasto |
| hacer la gandinga | hacer como que se hace algo |
| tener a uno al retrotero | no dejarle parar |
| paece que hay de muda | va a cambiar el tiempo |
| empozarse el sol | ponerse el sol entre nubes |
| hincar el rejo | caerse de boca |
| carne huída | el dolor del golpe o del esguince |
| ir de mano armá | ir arreglado de visita (pésame, trato) |
| hacer de sábado | la limpieza gorda de la casa |
| la cata, la poza | meriendas de pan (ver la cocina, abajo) |

### Palabras, por temas

- **La gente:** adán (desaliñado), alabancioso, alelao, alisiao, andorrero (callejero), badanas y baldragas (flojo),
  bacinillas (cobarde), boceras (bocazas), bodoque, cañamón y comino (renacuajo), cebollón (niño gordo y simple),
  cenacho (destartalado), ceomo (hecho un Ecce Homo), cernícalo, chinchorrero (chismoso), cocinillas, enterón
  (quiere enterarse de todo), metijón, escarramal (niño revoltoso), rebaileta, espindalgo (largo y flaco),
  espirituao (en los huesos), escuchimizao, fanegas (gordo), gumia (tragón), galgo (goloso), mazámpulas, mameluco,
  pavisoso, pánfilo, resabiao, tarambanas, zaragatas (pendenciero), zamuzo (vergonzoso, callado),
  zanguango, zopenco, zocato (zurdo), manero (ambidiestro), chache/chacha (el hermano mayor), cosuegro.
- **El cuerpo y los males:** chiribizo y monago (el estómago), belorta (la cabeza), sentío (la sien: «en tó el
  sentío»), cocote, canilla, espeletre (escalofrío), chabasque (crujido de la pierna), arrichucho (achuchón de
  salud), cabrillas (manchas de estar al brasero), costalá (caída de espaldas), escalabraura, mataura (rozadura de los muslos), regüeldo,
  morrina (sueño pesado), murria (tristeza).
- **El tiempo que hace:** canina (calor: «¡vaya canina!»), bochorno, calima, gris y biruji (frío que corta),
  recochura (frío de mañana), babaza (suelo resbaloso tras la helada), garrillo (los carámbanos en las olivas),
  galayo (chubasco corto), torbellina (remolino), torbonera (ventolera con polvo), revolá (el cielo rojo), orilla
  («hace buena orilla»), escampar, solano, ábrego.
- **Hacer cosas:** arpear (espabilar), afilotos (prisas: «¿ande vas con tantos afilotos?»), ajuntarse (andar con),
  arrempujar, atrechalarse (tumbarse a gusto), canear y endiñar y zumbar (arrear un golpe), eslomar, cascar
  (charlar), chirlar, chuflar (silbar), chisparse (emborracharse), embullir (mullir), enfolliscarse (enfadarse),
  enguilochar (camelar), espachurrar, gipiar (mirar fijo), panear (comer mucho pan pa que cunda), rebañir,
  sonsacar, trajinar, arramplar.
- **Las cosas de casa y del campo:** alcuza, aguaera, alforjas, ataero (cuerda), botijo con su pizpajo, cántara,
  cantarera, capazo, cuezo, escriño, espuerta, sera, serón, serijo, orza, tenaja, tinajón, lebrillo, barreño,
  palancana, jofaina, perico (orinal), tumbillo (el armazón del brasero pa la cama), trébedes, candil, vasar,
  vedreao (los cacharros), poyo y poyete, portá y portailla (las puertas grandes del corral), boquerón (por donde
  se mete la paja), pairilla (paredilla), reate (jardincillo al pie de la tapia), majano, mojón, era, parva, trilla,
  horca, bierga, aventar.
- **El dinero de antes:** perra chica, perra gorda, real, leandra (la peseta), cuartos.

### Costumbres que salen en el glosario

- **Los enramos:** la noche de San Pedro los mozos pintaban ramos de flores en la fachada de la moza que les
  gustaba. (Las pintadas de las peñas son sus nietas: «antes pintábamos flores».)
- **La cencerrá:** cuando se casaba un viudo, los mozos le daban la noche con cencerros hasta que pagaba.
- **Hacer la visita, pedir el paso, leerse los novios:** los pasos de un noviazgo de antes: la familia del novio
  lleva regalos para el dote, el novio pide entrar en casa de la novia, el cura lee las amonestaciones en misa.
- **La güera de Santa Lucía:** la hoguera de su noche.
- **Los martinitos:** ruidos de noche que nadie sabe de dónde vienen (y fantasmas de sábana que rondaban las
  casas de las mozas).
- **La tía guisona:** la que guisaba en las bodas. **La murga:** músicos malos que tocaban a la puerta por algo.
- **El banco de la justicia:** «la justicia» eran todas las autoridades juntas (alcalde, alguacil, cura).
- **Los juegos:** el guá, los chochos (huesos de albaricoque), las lonchas, la píndola, el duli, la taba;
  «hincarla» es quedarse; tener «arte pifa», ser un fenómeno; «primera quite», el primero que lo dice, juega.
- **El sereno**, el **matarife** que iba por las casas a la matanza, el **lañaor** que componía la loza.

---

## La cocina de Madridejos (para hablar de comer)

Platos y costumbres de las páginas de recetas de José-María Moreno García
(https://www.josemariamorenogarcia.es/madridejos/recetas.htm, con recetas de un curso de 1997 con la Asociación de
Mujeres «El Pretil», y https://www.josemariamorenogarcia.es/madridejos/tradiciones/recetas.htm, del Aula de Mayores
de 2001-2002). Resumido; las recetas enteras están en su web.

**Los platos**

- **Migas:** de pastores, para aprovechar el pan duro; harina, agua, mucho ajo con su piel, y lo que haya
  (salchichas, panceta, chorizo, jamón). Se comen con uvas, granada, brevas, jínjoles, huevos fritos… o con una
  taza de chocolate. También con ñoras y sardinas saladas.
- **Gachas:** harina de almortas (titos), ajos, pimentón y torreznos o papada; y unos chicharrones encima. Cuando
  hierven y echan pompas se dice que **«follan»** (sí, así). **Gachas de matanza:** con hígado de cerdo majado.
- **Tiznao de Madridejos:** bacalao, patata, cebolla, ajos y pimientos, todo asado y luego cocido con pimentón y
  tomate. (Con titos también se hace un tiznao.)
- **Caza y corral:** perdiz estofada, perdices y conejo escabechados (se dejan una semana), arroz con liebre (con
  setas y pimiento seco), gallina en pepitoria, cabecillas de cordero al horno, caldereta de cordero, callos con
  chorizo y morcilla, chiflos (tripa de cordero frita con ajos y guindilla), somarro (carne con sal a la brasa).
- **Sopas y cuchara:** sopa de ajo en cazuela de barro (con huevo si lo pides), sopas cominas (pan, ajo, pimiento y
  cominos), sopas cabreras, el cocido (antes: garbanzos, tocino y morcilla, y gallina solo si se había muerto
  alguna), y con lo que sobra la **ropa vieja** (frito con ajo y huevo) y unas **sopas recociditas**. Potaje de
  Semana Santa con garbanzos, judías, espinacas, bacalao, **pellas** (bolas de huevo y pan) y **rebanás**.
- **Lo de diario:** patatas fritas con leche, ensalada de judías, setas fritas (gamón o «espárrago loco»,
  cañaleja, cardo setero), cachuelos (patatas fritas en rodajas gordas), el **mojete** de tomate.
- **En Madridejos, «chicharrones» son tacos de pan frito** (lo que en otros sitios son picatostes), que se echan al
  final a las gachas, las sopas o el mojete para que crujan. (Los otros, los de la manteca, también.)
- **Meriendas:** la **cata** (una orilla de pan sin miga, salada con tomate, cebolla y aceite pal desayuno, o dulce
  con vino y azúcar pa merendar), la **poza** (el cantero hueco con tomate estrujado, aceite, pimentón y sal, y a
  mojar la miga), pan y quesito, arrope.
- **Dulces:** flores (con el molde de hierro), rosquillas, torrijas, pestiños y bartolos (Semana Santa), mantecados
  (en invierno, con la manteca recién hecha de la matanza), leche frita, carne de membrillo, requesón con miel (ya
  no se hace: lo hacían los ganaderos), vinillos, empringadillas, **grañones** (trigo cocido con canela, anís,
  castañas pilongas y miel).

**El calendario de comer**

- **1 de enero:** grañones.
- **San Antón (enero):** «santonear», la fiesta y la bendición de los animales.
- **Semana Santa:** potaje con pellas, torrijas, pestiños, bartolos.
- **Desde San Martín (noviembre):** la matanza; después, mantecados, gachas de matanza, chicharrones.
- **Verano:** la ensalada con tomate de temporada, el botijo, la zurra (sangría).

**De tapeo** (platos de un concurso de tapas del pueblo; los bares van sin nombre, como todos en el juego):
caldereta de cordero, revuelto de matanza, asadillo con torreznos, bacalao al ajo arriero, pisto manchego, tosta de
pulpo, setas con azafrán.

**Un chiste del Aula de Mayores** (contado a mi manera): llegan un padre y un hijo a un chozo donde los pastores
comen sopas, y dice el chico: «Si tuviéramos aceite, ajos, pimientos y sal, haríamos unas sopas… lo que nos falta
es el pan».

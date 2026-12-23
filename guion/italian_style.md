# Italian Style Guide — Ciociaria Village Voices (`it`)

Companion to `guion/palabros.md`, `guion/english_style.md`, `guion/japanese_style.md` and `guion/portuguese_style.md`.
The user (6 Dec 2026): «¿Cómo podríamos hacer lo mismo para el italiano?», and then «Ciociaro suena perfecto para
nuestro proyecto».

Standard Italian, with the **Ciociaria** as Madridejos's mirror: the rural hinterland south of Rome, the *ciociaro* or
*burino* that every Italian knows from the cinema, the sly, stubborn country folk of the hill towns and the fields.
The voice is a **countryside Romanesco**, readable all over Italy: *nun, gnente, mo', quanno, 'sto, fijo, zi'*. The same
five layers as the English, the Japanese and the Portuguese, so that a Madridejos grandmother sounds like a grandmother
from a village near Frosinone, not like a Milan office worker.

The texts live in `godot/scripts/loc_it.gd` (`const IT := {key: value}`), not in `loc.gd`: a key either has its whole
Italian value there or is absent, and an absent key shows the English. Merge with `python tools/it_merge.py
batch.json`.

**Translate from the Spanish**, not from the English: Italian is close to it, and the puns, the gender pairs and the
word order usually carry over.

---

## The 5 voice layers

### 1. Village elders — the full ciociaro
`generic_old`, `generic_old_m`, `generic_old_f`, `whisper_old*`, `luto_*`, `ouch_old`, Tía Paca, Josefa, Dolores,
Genaro, Tomasa, la Pili, the mayor's mother, Eusebio, Tío Gerardo (the same people as HABLA_VIEJA and the English
layer 1).

- **You:** *voi* to strangers, the young and anyone they respect (the old southern *voi*: «Voi chi site?»), *tu* to
  family. **Calling someone:** *regazzì / regazzetta* (lad, lass), *fijo mio / fija mia*, *compà / commà*, *bello de
  nonna*, *a coso* (you there).
- **Speech:** *nun* (non), *gnente* (niente), *mo'* (now), *'sto / 'sta* (questo), *'na / 'n* (una / un), *pe'* (per),
  *co'* (con), *quanno, monno, annà* (-nd- → -nn-), *fijo, moje, paja* (gli → j), the infinitive cut short (*magnà,
  parlà, dormì, fa'*), *Aò!* to call someone. «Entoavía» (the old ones' «todavía») is **ancora mo'** or *ancó*.
- **Words:** *la campagna*, *er casale* (farmhouse), *la vigna*, *er grano*, *la cantina*, *la fraschetta* (country
  tavern), *le fettuccine*, *la polenta*, *la porchetta*, *er vino de casa*, *ai tempi mia*, *come dice quello*.
- **Exclamations:** *Madonna mia!*, *Madonna santa!*, *Gesù Gesù!*, *Mannaggia!*, *Mannaggia la miseria!*, *Ammazza!*,
  *Santo cielo!*
- **Avoid:** spelling every word phonetically. Two or three marks a line (the same rule as the English's "no heavy
  phonetic spelling"), so a player from Turin never misses the joke. No Neapolitan or Sicilian: it would say "the South
  of the films", not "the village near Rome".

### 2. Street and night — Roman and big-city slang
`xandro_*`, `koke_*`, `pochi`, `pochi_insultos`, `foski`, `angelus`, `vip_*`, `fiesta`.

- **You:** *tu*, *zio*, *fra'*, *bro*, *raga* (folks). **Words:** *una cifra* (a lot), *tipo*, *cioè*, *figata*,
  *sfigato*, *svoltare*, *sgamare*, *rosicare*, *sbattersi*, *grana / sordi* (money), *al verde* (skint), *sbirri*
  (cops), *Daje!*, *Bella!*, *Stai sereno*, *matusa* (an old person).
- *Aò* and *nun* are fine here too (they are Roman), but not the elders' *voi* or *zi'*.

### 3. Village adults — plain Italian with a ciociaro tint
`generic`, `generic_m`, `generic_f`, `whisper`, `whisper_m`, `whisper_f`, gossip (`chisme_*`), shopkeepers, most named
grown-ups (Feliciano, Henry, Kebab Luis, la Chiki…).

- **You:** *tu*, *a bello / a bella*. **Speech:** *mo'*, *'sto*, *'na*, *Aò* now and then; *nun* and *gnente* only now
  and then (one line in three at most: the grown-ups are half-way between the old ones and the town).
- **Words:** *la gente*, *er Comune* / *il Comune* (the town hall), *er bar*, *la festa der paese*, *i regazzini*, *mi'
  marito / mi' moje*, *le chiacchiere* (gossip), *pettegola*, *impicciona*.

### 4. Village kids
`generic_kid`, `whisper_kid`, `nino_negro`, the children at play.

- **You:** *tu*. **Words:** *figo*, *forte*, *che palle*, *una cifra*, *mamma / papà / nonna / nonno*, *la
  ricreazione*, *la maestra*, *la console*, *la sala giochi*.
- The first line (`t[0]`) of a `generic_kid` dialogue has no `{a|b}` / `[[a|b]]` pairs (as in `es` and `en`).

### 5. The mayor and the game's own voice
- **Mayor (`alcalde*`, his letters):** the hollow speech of an Italian *sindaco*: *cari concittadini*, *in merito a*,
  *nell'ottica di*, *con la massima trasparenza*, *la Giunta*, *nelle sedi opportune*, *un percorso condiviso*. Crisp and
  empty, as in English.
- **Menus, settings, HUD:** short standard Italian: «Continua», «Impostazioni», «Indietro», «Salvato», «Nuova
  partita». *Cellulare / telefonino*, *schermo*, *controller* (pad), *mouse*, *tastiera*.
- **Objectives (`obj_*`):** the *tu* imperative, as Italian games do: «Porta l'olio al chiosco…»

---

## Names, places and Spanish words

- **People keep their Spanish names**, as in the English: Dolores, Josefa, Eusebio, Chiki, Pochi, Koke, Xandro. *Tía /
  Tío* becomes **Zi'** (Zi' Paca, Zi' Gerardo), exactly the central Italian title for an old man or woman of the
  village; *Don Luis* stays *Don Luis*. Name tags have **no article** («Josefa», not «La Josefa»); in sentences the
  elders and the adults may say *la Josefa*, *er Venancio*, the central Italian way.
- **One article per name** (the user, 6 Dec 2026): «Zi' Ceferino Lenticchia», never «Er Zi' Ceferino er Lenticchia».
- **The town:** Madridejos; La Mancha; Consuegra. **The mayor:** *il sindaco* (then *er sindaco* in the village's
  mouth). **The Ayuntamiento:** *il Comune* (the building *il Municipio*); the square keeps its name, *Plaza del
  Ayuntamiento*.
- **The police:** the Pitufos (the Policía Local) are **i Pizzardoni** (singular *er pizzardone*): Rome's own nickname
  for the town police, after the old *pizzarda* hat (the user, 6 Dec 2026: «Pizzardoni y Tricorni»; never *i Puffi*,
  which no Italian says of a policeman). The Tricornios are **i Tricorni**, like the plate of their barracks. In the
  street's mouth, *gli sbirri* or *la pula* for any police (not coloured).
- **Food and Manchego things stay Spanish:** gachas, migas, pisto, peña, pestiños, *el Cristo*; their meaning goes in the
  sentence, never in a footnote. *Jamón* is **prosciutto** (and just as sacred).
- **Exclamations:** ¡Enga! → «Daje!» / (old) «Su, forza!»; ¡Madre mía! → «Madonna mia!» / (young) «Ammazza!».
- **Insults:** no censorship, as in Spanish (the user's rule): *scemo*, *cretino*, *coglione*, *stronzo*, *bastardo*,
  *testa de cazzo*, *figlio de 'na mignotta*, *vaffanculo*, *li mortacci tua*, *porca puttana*, *cazzo*; the old ones
  *burino*, *zozzone*, *brutto somaro*, *disgraziato*, *faccia de bronzo*.
- **Real names:** the same rules as the Spanish: no real nicknames, no real business or peña names.

## Punctuation and numbers

- Quotes «» (Italian books use them too), … for the ellipsis, no ¡ ¿ (Italian has none).
- Decimal comma (`3,5 km`), money as in Spanish (`5 €`).
- Apostrophes are plain `'` (mo', zi', 'sto, de'): never drop them, they are what makes the speech read.

---

## Technical rules (`loc_it.gd`)

- **Never touch `es`, `en`, `ja` or `pt`** when writing `it`.
- A key is **whole or absent**: the same outer and inner lengths as `en` (a pool of 33 dialogues has 33, each with as
  many lines as the English one). An absent key shows the English.
- **Keep every token:** `%s`, `%d`, `%.1f`, `{calle}`, `{ruta}`, `{nota}`, `{pena}`, button tokens (`<interact>`…), the
  marks `*mission object*` and `#objective#`, `((aside))`, `~~silence~~`. **`%s` / `%d` stay in the same order as in
  `en`**: GDScript's `%` cannot reorder, so build the sentence around them.
- **Keep the gender pairs** of the Spanish: `{a|b}` (the player's gender) and `[[a|b]]` (the speaker's) — Italian
  needs them where Spanish does (*stanco|stanca*). `it_merge.py` checks there are as many as in the Spanish. Where the
  Spanish has no pair, write a form that fits both (*Grazie, sei 'n tesoro*).
- Coloured words: `Loc.PLACES["it"]`, `Loc.OBJECTS["it"]` and `Loc.NAMES_IT` hold the forms; write them exactly so they
  turn blue / green / red. Where the Spanish is NOT coloured (a word of the list used for something else: the SIN_COLOR
  list), avoid the coloured form.
- The `italiano` test checks all of this (`python tools/run_tests.py italiano`).

---

## Settled while translating the whole game (6 Dec 2026)

Use these forms in new lines, so the game keeps one voice:


- **The police:** the Pitufos (town police) are **i Pizzardoni** (singular *er pizzardone* / *il pizzardone*;
  capitals as the Spanish: PIZZARDONI). NEVER «Puffi» (the user's choice). The Tricornios are **i Tricorni** (singular
  *er Tricorno*). Their barracks: *la caserma*. Street slang for any police: *gli sbirri*, *la pula* (not coloured).
- **Game words:** Puntos Cívicos → **Punti Civici** (P.C.); pintadas/grafitis → *graffiti*; bate → *mazza*; faena →
  *lavoretto*; repartidor → *fattorino*; recado → *commissione*; cajero → *bancomat*; Hacienda → *il Fisco*; DNI →
  *carta d'identità*; concejal → *assessore*; almazara → *frantoio*; Padrón → *Anagrafe*; ITV → *la revisione*;
  pitillo → *sigaretta* (*cicca* for the young); móvil → *cellulare*; tele → *la tele*; mili → *la naja*; ir de
  copiloto → *fa' er passeggero*.
- **The town:** el pueblo → *er paese* (village voices) / *il paese* (narrator, menus); la capital → *la città*; la
  feria / las fiestas → *la festa der paese*; the coloured market → *mercato*; recinto ferial → *recinto della fiera*;
  Ayuntamiento as building/place → *Comune* or *Municipio* (coloured); the council as people, NOT coloured in the
  Spanish → *l'amministrazione*; Consuegra, Camuñas, Urda, Villacañas, Toledo stay as they are.
- **Food and daily life:** jamón → *prosciutto* (coloured where the Spanish is); almuerzo → *la merenda*; bocadillo →
  *panino*; pipas → *bruscolini*; cerveza → *birra*; caña → *birretta*; gachas, migas, pisto, mojete, torrijas,
  pestiños, mantecados stay Spanish, explained in the sentence when needed; Hogar del Jubilado → *Centro Anziani*;
  la Primitiva / Bonoloto → *Superenalotto*; quiniela → *la schedina*; bingo → *la tombola* (old ones) / *bingo*.
- **Swearing:** Me cago en… → *Li mortacci de…* / *Mannaggia a…*; ¡Hostia! → *Porca miseria!* / *Cazzo!*; ¡Coño! →
  *Cazzo!*; gilipollas → *coglione*; cabrón → *stronzo* / *bastardo*; hijo de puta → *figlio de 'na mignotta*; garrafón →
  *alcol tagliato*. No censorship.
- **Exclamations:** ¡Enga! → *Daje!* (old ones: *Su, forza!*); ¡Madre mía! → *Madonna mia!* / *Ammazza!*; ¡Anda! →
  *Ammazza!*; vale → *va bene* / *d'accordo*.
- **«nun» policy:** elders and kids freely; village adults one line in three at most; street may use it (Roman);
  foreigners, the mayor, officials, forms, letters' headers and the HUD say «non».
- **Gratitude with no gender pair in the Spanish:** «Grazie, sei 'n tesoro» / «Che Dio te benedica» (the checker allows
  no pairs the Spanish lacks).
- **Name pools (`nombres_*`):** each entry made up, funny, rural; the first few plain ones («Un vicino», «Er cugino de
  quarcuno») stay plain. One article per name at most: «Zi' Ceferino Lenticchia», «Ramón er Pasticcione» or «Ramón
  Pasticcione» — never «Er Ramón er Pasticcione». Old men *Zi' + name + nickname*, old women *Zi' + name + nickname*,
  adults *name + er/la + nickname*, kids the same. Never a real person's nickname.
- **Name tags (`n_*`):** no article («Josefa», «Sindaco»), as in the sample.
- **Colour traps:** a capitalised «Comune» or «Municipio» is a place (blue); «olio», «prosciutto», «firma», «scatole»,
  «manifesto», «mercato», «ponte», «chiesa» only where the Spanish word is coloured (else *extravergine*, *crudo*,
  *autografo*, *cartoni*, *volantino*, *bancarella*, *passerella*, *parrocchia*).
- **Also settled by the translators:** Galaxy Recress is masculine («er Galaxy Recress»); the Seta Panda and other cars are feminine («'na Seta Panda»); Josefa counts in *pesetas* (the map's icon); the elders (Josefa, Dolores, Genaro, Zi' Gerardo, Tomasa, Pili) say *voi* to the player, Zi' Paca *tu* (family); the mayor, Ramírez and Edmundo say *Lei*; the plural of peña stays *le peña*; MOSQUEÓMETRO = SGAMOMETRO; Guasap = Uozzap; EMPADRONAO = ISCRITTO.
- **Settled for 0.6.2 (23 Dec 2026):** trastero = *ripostiglio*; aparador = *credenza*; chiringuito = *baretto*. Cards: brisca = *Briscola*, baza = *presa*, triunfo = *briscola*, suits *Denari, Coppe, Spade, Bastoni*; bingo line = *Cinquina*. Pétanque: *pallino, boccia*; throws *Rasoterra, Mezza altezza, A piombo, Bocciata*. Al quite = *Schiva il toro*; the bulls' names are translated (*Carretto, Biglia, L'Esattore, Malaombra, Il Notaio, Sfratto, Erede*). Nicknames of neighbours stay in Spanish.

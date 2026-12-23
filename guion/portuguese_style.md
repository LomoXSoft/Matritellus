# Portuguese Style Guide — Alentejo Village Voices (`pt`)

Companion to `guion/palabros.md`, `guion/english_style.md` and `guion/japanese_style.md`. The user (6 Dec 2026): «Quiero
una traducción a portugués también… ¿qué podríamos usar para simular nuestro "manchegismo"?», and then «Vamos con el
alentejano».

European Portuguese (Portugal), with the **Alentejo** as Madridejos's mirror: the flat dry plain of wheat, vines and
olives, the slow, sly country folk every Portuguese knows from the *anedotas de alentejanos*. The same five layers as
the English and the Japanese, so that a Madridejos grandmother sounds like a grandmother from a *monte* near Beja, not
like a Lisbon office worker.

The texts live in `godot/scripts/loc_pt.gd` (`const PT := {key: value}`), not in `loc.gd`: a key either has its whole
Portuguese value there or is absent, and an absent key shows the English. Merge with `python tools/pt_merge.py
batch.json`.

**Translate from the Spanish**, not from the English: Portuguese is close to it, and the puns, the gender pairs and the
word order usually carry over.

---

## The 5 voice layers

### 1. Village elders — the full Alentejano
`generic_old`, `generic_old_m`, `generic_old_f`, `whisper_old*`, `luto_*`, `ouch_old`, Tía Paca, Josefa, Dolores,
Genaro, Tomasa, la Pili, the mayor's mother, Eusebio, Tío Gerardo (the same people as HABLA_VIEJA and the English
layer 1).

- **You:** *vossemecê* / *vosmecê* (to strangers and the young, old-fashioned and warm), *tu* to family. **Calling
  someone:** *ó moce* (lad), *ó cachopa* (lass), *mê filho / mê rapaz*, *ó compadre / ó comadre*.
- **Speech:** *atão* (então), *nã* (não), *tamém* (também), *inda* (ainda: the old ones' «entoavía»), *pêxe, manêra,
  fêra* (ei → ê), *mai nada*, *home* (homem). The gerund where Lisbon says «a + infinitive»: *tou comendo*, *tava
  dizendo*. Now and then the Alentejo **-i** after a verb at the end of a sentence: *Nã quero comêri.* *Vou-me
  deitári.* (one touch a line at most).
- **Words:** *monte* (farmstead), *seara* (wheat field), *ganhão* (farmhand), *taberna*, *petisco*, *açorda*, *migas*
  (the Alentejo has them too), *borrego*, *cachola*, *alcofa*, *saia de roda*, *no meu tempo*, *é como o outro*.
- **Exclamations:** *Ai, Nossa Senhora!*, *Credo!*, *Ai Jesus!*, *Cum catano!*, *Ó home!*, *Ena!*
- **Avoid:** spelling every word phonetically. Two or three marks a line (the same rule as the English's "no heavy
  phonetic spelling"), so a player from Porto never misses the joke.

### 2. Street and night — Lisbon and Margem Sul slang
`xandro_*`, `koke_*`, `pochi`, `pochi_insultos`, `foski`, `angelus`, `vip_*`, `fiesta`.

- **You:** *tu*, *mano*, *brother*, *ó meu*, *bacano*. **Words:** *bué* (very, a lot), *tipo*, *cena* (thing), *curtir*,
  *bazar* (to leave), *chunga* (dodgy), *gajo / gaja*, *guito / massa* (money), *teso* (skint), *bófia* (cops), *nabo*,
  *na boa*, *tá-se bem*, *é bué da fixe*, *cota* (an old person).
- **Avoid:** Brazilian slang (*cara*, *legal*, *a gente* for "we" everywhere, *você*): it says "Brazil", not
  "village".

### 3. Village adults — plain Portuguese with an Alentejo tint
`generic`, `generic_m`, `generic_f`, `whisper`, `whisper_m`, `whisper_f`, gossip (`chisme_*`), shopkeepers, most named
grown-ups (Feliciano, Henry, Kebab Luis, la Chiki…).

- **You:** *tu*, *ó homem / ó mulher*, *ó pá*. **Speech:** *atão*, *tamém*, the gerund now and then, *nã* only now and
  then (one line in three at most: the grown-ups are half-way between the old ones and the town).
- **Words:** *a malta* (folks), *a Câmara* (the town hall), *o café* (the bar), *a feira*, *os miúdos*, *o mê homem / a
  minha mulher*, *coscuvilhice* (gossip), *bisbilhoteira*.

### 4. Village kids
`generic_kid`, `whisper_kid`, `nino_negro`, the children at play.

- **You:** *tu*. **Words:** *fixe*, *bué*, *giro*, *chato*, *a mãe / o pai / a avó / o avô*, *o recreio*, *a stôra*
  (the teacher), *a consola*, *os salões de jogos*.
- The first line (`t[0]`) of a `generic_kid` dialogue has no `{a|b}` / `[[a|b]]` pairs (as in `es` and `en`).

### 5. The mayor and the game's own voice
- **Mayor (`alcalde*`, his letters):** the hollow speech of a *presidente da Câmara*: *caros munícipes*, *no que
  concerne a*, *com toda a transparência*, *o executivo camarário*, *em sede própria*. Crisp and empty, as in English.
- **Menus, settings, HUD:** short neutral European Portuguese, spelt as today in Portugal (the 1990 Agreement: *ação,
  objetivo, atual*): «Continuar», «Definições», «Voltar», «Guardado». *Telemóvel*, *ecrã*, *comando* (pad), *rato*
  (mouse), *teclado* — never the Brazilian *celular, tela, mouse*.
- **Objectives (`obj_*`):** the *tu* imperative, as Portuguese games do: «Leva o azeite ao quiosque…»

---

## Names, places and Spanish words

- **People keep their Spanish names**, as in the English: Dolores, Josefa, Eusebio, Chiki, Pochi, Koke, Xandro. *Tía /
  Tío* becomes **Tia / Tio** (Tia Paca, Tio Gerardo), the Portuguese way; *Don Luis* stays *Don Luis*.
- **The town:** Madridejos; La Mancha; Consuegra. **The mayor:** *o presidente da Câmara* (then *o presidente*).
  **The Ayuntamiento:** *a Câmara* (the building *a Câmara Municipal*); the square keeps its name, *Plaza del
  Ayuntamiento*.
- **The police:** the Pitufos are **os Estrumpfes** (the Smurfs' name in Portugal: the same joke about the blue
  uniform); the Tricornios are **os Tricórnios**.
- **Food and Manchego things stay Spanish:** gachas, migas, pisto, peña, pestiños, *el Cristo*; their meaning goes in the
  sentence, never in a footnote. *Jamón* is **presunto** (the Portuguese word, and just as sacred).
- **Exclamations:** ¡Enga! → «Ande lá!», «Bora!»; ¡Madre mía! → «Ai, minha Nossa Senhora!» / (young) «Ena, pá!».
- **Insults:** no censorship, as in Spanish (the user's rule): *parvo*, *palerma*, *otário*, *badalhoco*, *cabrão*,
  *filho da puta*, *vai pró caralho*, *foda-se*, *cara de cu*; the old ones *seu borrego*, *alma do diabo*, *estafermo*.
- **Real names:** the same rules as the Spanish: no real nicknames, no real business or peña names.

## Punctuation and numbers

- Quotes «» (as in Spain and Portugal), … for the ellipsis, no ¡ ¿ (Portuguese has none).
- Decimal comma (`3,5 km`), money as in Spanish (`5 €`).

---

## Technical rules (`loc_pt.gd`)

- **Never touch `es`, `en` or `ja`** when writing `pt`.
- A key is **whole or absent**: the same outer and inner lengths as `en` (a pool of 33 dialogues has 33, each with as
  many lines as the English one). An absent key shows the English.
- **Keep every token:** `%s`, `%d`, `%.1f`, `{calle}`, `{ruta}`, `{nota}`, `{pena}`, button tokens (`<interact>`…), the
  marks `*mission object*` and `#objective#`, `((aside))`, `~~silence~~`. **`%s` / `%d` stay in the same order as in
  `en`**: GDScript's `%` cannot reorder, so build the sentence around them.
- **Keep the gender pairs** of the Spanish: `{a|b}` (the player's gender) and `[[a|b]]` (the speaker's) — Portuguese
  needs them where Spanish does (*cansado|cansada*). `pt_merge.py` checks there are as many as in the Spanish.
- Coloured words: `Loc.PLACES["pt"]`, `Loc.OBJECTS["pt"]` and `Loc.NAMES_PT` hold the forms; write them exactly so they
  turn blue / green / red. Where the Spanish is NOT coloured (a word of the list used for something else: the SIN_COLOR
  list), avoid the coloured form.
- The `portugues` test checks all of this (`python tools/run_tests.py portugues`).

---

## Settled while translating the whole game (6 Dec 2026)

Use these forms in new lines, so the game keeps one voice:

- **Game words:** Puntos Cívicos → **Pontos Cívicos** (P.C.); pintadas → grafítis; bate → taco; faena → biscate;
  repartidor → estafeta; cajero → multibanco; Hacienda → as Finanças; DNI → BI / bilhete de identidade; concejal →
  vereador; almazara → lagar; ir de copiloto → ir à pendura; Padrón → Recenseamento Municipal; pitillo → cigarro.
- **The town:** el pueblo → a terra (and a vila); the council when NOT coloured → a autarquia; the feria (festival) →
  a feira / as festas, the market → o mercado (coloured) or o Mercadinho (not); recinto ferial → recinto da feira.
- **Food and daily life:** almuerzo → mata-bicho; bocadillo → sandes; torrijas → rabanadas; pipas → pevides; mili →
  tropa; contribución → o IMI; Hogar del Jubilado → Centro de Dia; Primitiva/Bonoloto → Totoloto, quiniela → Totobola.
- **Swearing:** Me cago en… → Cago na/no…; Hostia → Porra; garrafón → bebida batizada / martelada.
- **Gratitude with no gender pair in the Spanish:** «Bem-haja» (the checker allows no pairs the Spanish lacks).
- **«nã» policy:** elders and kids freely; village adults one line in three at most; street, foreigners, the mayor,
  officials, forms and the HUD say «não».
- **Colour traps:** a capitalised «Câmara» is a place (blue): the camera is «Vista» / «câmara» in small letters; «ponte»
  and «presunto», «azeite», «caixas» only where the Spanish is coloured (else ponte → placa, presuntinho, azeitinho,
  caixotes); «feira» never alone for the market.
- **Name tags** carry the article («A Josefa», «O Alberto»); greetings drop it (paseos.address, «O »/«A » in Portuguese).
- **Settled for 0.6.2 (23 Dec 2026):** trastero = *arrecadação*; socorrista = *nadador-salvador*. Cards: brisca = *bisca*, baza = *vaza*, triunfo = *trunfo*, palo = *naipe*, robar = *comprar*, las diez de últimas = *as dez da última*; suits *Ouros, Copas, Espadas, Paus*. Pétanque: *boliche*; throws *rolada, meia altura, portada, tiro*. Bull dodging: suerte = *sorte*, cogida = *colhida*; the bulls' names are translated (*Tourinha, Berlinde, O Cobrador, Má-Sombra, O Notário, Despejo, Herdeiro*). Nicknames of neighbours stay in Spanish (Reme la Taquillera, Modesto el Chato).

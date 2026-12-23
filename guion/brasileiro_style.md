# Brazilian Portuguese Style Guide — Caipira Village Voices (`br`)

Companion to `guion/palabros.md`, `guion/portuguese_style.md`, `guion/english_style.md` and `guion/japanese_style.md`.
The user (13 Dec 2026), after the sample `guion/caipira_muestra.md`: «Si, adelante».

Brazilian Portuguese with the **caipira** of inland Minas Gerais and São Paulo as Madridejos's mirror: farm towns of
coffee, cane and cattle, slow, sly country folk with their *causos*, the voice every Brazilian knows from the *moda de
viola*, Mazzaropi and Chico Bento. The same five layers as the other languages, so that a Madridejos grandmother
sounds like a *vó* from a small town in the Sul de Minas, not like a São Paulo office worker.

The texts live in `godot/scripts/loc_br.gd` (`const BR := {key: value}`). A key that is not there shows the European
Portuguese of `loc_pt.gd`, then the English. Merge with `python tools/br_merge.py batch.json`.

**Translate from the Spanish, with the European Portuguese beside you.** Most of the work is turning the Alentejo
version into Brazil: the meaning, the puns and the gender pairs are already solved there. Where the Portuguese went
far from the Spanish, follow the Spanish.

---

## The 5 voice layers

### 1. Village elders — the full caipira
`generic_old`, `generic_old_m`, `generic_old_f`, `whisper_old*`, `luto_*`, `ouch_old`, Tía Paca, Josefa, Dolores,
Genaro, Tomasa, la Pili, the mayor's mother, Eusebio, Tío Gerardo (the same people as HABLA_VIEJA and the other
languages' layer 1).

- **You:** *ocê / cê* (to everyone), *sô* now and then to a man. **Calling someone:** *meu fio / minha fia*, *menino /
  menina*, *moço / moça*, *compadre / comadre*.
- **Speech:** *num* (não before a verb: *num sei*), *nóis* (nós), *procê / docê / cocê* (pra você…), *tá / tô / tava*,
  *uai*, *ué*, *trem* (any thing: *esse trem*), *dimais*, *bão* (bom), *véio / véia*. Country agreement: *os rim*, *as
  mão*, *nóis vai*, *nóis é tudo primo*.
- **Words:** *causo* (a told story), *roça* (the fields), *sítio*, *curral*, *paiol*, *cafezinho*, *pão de queijo*,
  *pinga* (cachaça), *bolinho*, *quitanda* (cakes and biscuits), *coisa à toa*, *no meu tempo*.
- **Exclamations:** *Nossa Senhora!*, *Nossa!*, *Credo!*, *Cruz-credo!*, *Ave Maria!*, *Ô trem bão!*, *Vixe!*
- **Avoid:** spelling every word phonetically (no *pur causo di quê*): two or three marks a line, as in the Manchego.
  The *r* caipira is never written.

### 2. Street and night — São Paulo periphery slang
`xandro_*`, `koke_*`, `pochi`, `pochi_insultos`, `foski`, `angelus`, `vip_*`, `fiesta`.

- **You:** *cê*, *mano*, *parça*, *truta*, *irmão*, *véi*. **Words:** *suave*, *de boa*, *firmeza*, *da hora*,
  *bagulho* (thing), *rolê*, *vacilão*, *grana / dinheiro*, *liso* (skint), *os home / os gambé* (cops), *zoado*,
  *treta*, *meter o pé* (to leave), *tá ligado?*, *é nóis*.
- **Avoid:** Portugal slang (*bué, fixe, gajo, bófia*): it says "Lisbon".

### 3. Village adults — Brazilian of the interior, with a touch
`generic`, `generic_m`, `generic_f`, `whisper`, `whisper_m`, `whisper_f`, gossip (`chisme_*`), shopkeepers, most named
grown-ups (Feliciano, Henry, Kebab Luis, la Chiki…).

- **You:** *cê / você*, *a gente* for "we". **Speech:** *tá / tô*, *num* now and then, *uai* one line in three at most
  (the grown-ups are half-way between the old ones and the city).
- **Words:** *o pessoal* (folks), *a Prefeitura*, *o bar / o boteco*, *a feira*, *a molecada / as crianças*, *meu marido
  / minha mulher*, *fofoca* (gossip), *fofoqueira*, *o cafezinho*.

### 4. Village kids
`generic_kid`, `whisper_kid`, `nino_negro`, the children at play, the kids' nicknames.

- **You:** *cê*. **Words:** *maneiro*, *da hora*, *legal*, *chato*, *a mãe / o pai / a vó / o vô*, *o recreio*, *a
  tia / a professora* (the teacher), *o videogame*, *o fliperama*, *moleque*, *zoar*.
- The first line (`t[0]`) of a `generic_kid` dialogue has no `{a|b}` / `[[a|b]]` pairs (as in `es` and `en`).
- Kids keep their cruelty and their swearing as in the Spanish (*bunda*, *cocô*, *bosta*, *otário*).

### 5. The mayor and the game's own voice
- **Mayor (`alcalde*`, his letters): o prefeito.** The hollow speech of a Brazilian politician: *prezados munícipes*,
  *a população*, *no que tange a*, *com total transparência*, *a gestão*, *oportunamente*. Crisp and empty, with no
  village mark at all.
- **Menus, settings, HUD:** short neutral Brazilian Portuguese: «Continuar», «Configurações», «Voltar», «Salvo».
  *Celular*, *tela*, *controle* (pad), *mouse*, *teclado*, *salvar* — never Portugal's *telemóvel, ecrã, comando, rato,
  gravar/guardar*.
- **Objectives (`obj_*`):** the plain imperative, as Brazilian games do: «Leva o azeite pro quiosque…», «Vai ver a
  Josefa…».

---

## Names, places and Spanish words

- **People keep their Spanish names**, as in the other languages: Dolores, Josefa, Eusebio, Chiki, Pochi, Koke, Xandro.
  *Tía / Tío* becomes **Tia / Tio** (Tia Paca, Tio Gerardo); *Don Luis* stays *Don Luis*. Names in a sentence carry the
  article, as in Minas and São Paulo: *a Josefa*, *o Alberto*.
- **The town:** Madridejos; La Mancha; Consuegra. *El pueblo* → **a cidade** (small towns are *cidade* in Brazil), *o
  interior*; never *a terra* or *a vila* (Portugal).
- **The mayor:** **o prefeito** (then *o prefeito* again: it is coloured). **The Ayuntamiento:** **a Prefeitura**; the
  square keeps its name, *Plaza del Ayuntamiento*.
- **The police:** the Pitufos are **os Smurfs** (the Smurfs' name in Brazil: the same joke about the blue uniform); the
  Tricornios are **os Tricórnios**.
- **Food and Manchego things stay Spanish:** gachas, migas, pisto, peña, pestiños, *el Cristo*; their meaning goes in the
  sentence. *Jamón* is **presunto** (the Brazilian word too).
- **Money:** euros as in Spanish (`5 €`); the old ones' pesetas stay pesetas.
- **Exclamations:** ¡Enga! → «Bora!», «Vamo!», «Anda logo!»; ¡Madre mía! → «Nossa Senhora!» / (young) «Caramba!».
- **Insults:** no censorship, as in Spanish (the user's rule): *otário*, *babaca*, *trouxa*, *corno*, *safado*,
  *sem-vergonha*, *filho da puta*, *vai tomar no cu*, *porra*, *caralho*, *puta que pariu*, *cu*, *bosta*; the old ones
  *seu cabra safado*, *peste*, *capeta*, *desgraçado*.
- **Real names:** the same rules as the Spanish: no real nicknames, no real business or peña names.

## Punctuation and numbers

- Quotes «» as in the Spanish file (the game draws them the same in every Latin language), … for the ellipsis, no ¡ ¿.
- Decimal comma (`3,5 km`), money as in Spanish (`5 €`).
- Brazilian spelling (the 1990 Agreement as Brazil writes it): *ação, ótimo, econômico, Antônio, registro, fato*
  (never Portugal's *facto, registo, económico*). Pronouns before the verb, Brazil's way: *me dá*, *te conheço*, *se
  vive* (not *dá-me*, *conheço-te*).

---

## Technical rules (`loc_br.gd`)

- **Never touch `es`, `en`, `pt`, `ja` or `it`** when writing `br`.
- A key is **whole or absent**: the same outer and inner lengths as `en`. An absent key shows the European Portuguese.
- **Keep every token:** `%s`, `%d`, `%.1f`, `{calle}`, `{ruta}`, `{nota}`, `{pena}`, `{cosa}`, `{puesto}`, `{euros}`,
  button tokens (`<interact>`…), the marks `*mission object*` and `#objective#`, `((aside))`, `~~silence~~`. **`%s` /
  `%d` stay in the same order as in `en`**: build the sentence around them.
- **Keep the gender pairs** of the Spanish: `{a|b}` (the player's gender) and `[[a|b]]` (the speaker's), as many as the
  Spanish line has (*cansado|cansada*, *meu fio|minha fia*). With none in the Spanish, write a sentence that needs none.
- **Coloured words** (`Loc.PLACES["br"]`, `Loc.OBJECTS["br"]`, `Loc.NAMES_BR`): write these forms exactly where the
  Spanish word is coloured, so they turn blue / green / red; where the Spanish is NOT coloured (SIN_COLOR, or a word of
  the list used for something else) avoid them.
  - Places: Galaxy Recress, fliperama(s), Cocina de Henry, cozinha do Henry, V.I.P., Correa, Mercamona, Todopizza,
    Tele Dürum, Kebab Deluxe, Kebab Luis, ShawarMadridejos, Merkocarry, MasAhorro, Petril, Plaza del Ayuntamiento,
    Prefeitura, Cooperativa / cooperativa, quiosque, velório, funerária, Casa Grande, Pizzería Toti, Toti, Universidad
    Comunal, Papelería Rocas, Banco Cantabria, Copistería Sancho Panza, copiadora, IES Valdeacero, recinto da festa,
    feira (the weekly market), mercado (el Mercao'), praça de touros, moinho, convento, ermida, igreja, quartel da Guarda
    Civil, quartel dos Tricórnios, ponte, piscina, Ahorros Rurales, chinês do Arroyuelo, posto de saúde, rota do
    colesterol, Recress, Cocina, Magdalena.
  - Mission objects: presunto assado, presunto, assinaturas, assinatura, cartazes, cartaz, cardápio, pallet do azeite,
    azeite, caixas, celular da Josefa, telefone da Josefa, celular consertado, açafrão, spray, tabaco, bolinhos de
    bacalhau, máscaras, máscara.
  - Names (red): the Spanish names, and **prefeito / Prefeito** for the mayor. So a *prefeito* who is not ours (another
    town's) is written *o prefeito de lá*… only if the Spanish colours it; otherwise *a autoridade*, *o chefe da
    cidade*.
  - Traps: *feira* is the market (blue): the fair/festival is **a festa** / *as festas*, never *feira*. *Ponte*,
    *presunto*, *azeite*, *caixas*, *piscina* only where the Spanish is coloured (else *pontezinha*, *presuntinho*,
    *óleo*, *caixotes*, *piscininha*). *Prefeitura* only for the town hall where the Spanish colours *ayuntamiento*;
    the council as people → *o pessoal da prefeitura* in small letters is still coloured, so say *a turma do gabinete*.
- The `brasileiro` test checks all of this (`python tools/run_tests.py brasileiro`).

## Settled forms (use them so the game keeps one voice)

- **Game words:** Puntos Cívicos → **Pontos Cívicos** (P.C.); pintadas → pichações; bate → taco; faena → bico;
  repartidor → entregador; cajero → caixa eletrônico; Hacienda → a Receita; DNI → RG; concejal → vereador; almazara →
  lagar; ir de copiloto → ir de carona; Padrón → Cadastro Municipal; pitillo → cigarrinho; móvil → celular; tienda →
  loja; bocadillo → sanduíche / lanche; almuerzo → lanche da manhã; mili → o quartel / o serviço militar; contribución →
  o IPTU; Hogar del Jubilado → Centro de Convivência do Idoso; Primitiva → Mega-Sena; quiniela → Loteca.
- **Swearing:** Me cago en… → «Puta que pariu…», «Diacho de…» (the old); Hostia → Porra; garrafón → pinga batizada.
- **Gratitude with no gender pair in the Spanish:** «Deus lhe pague» (the old), «Valeu» (the young).
- **«num» policy:** elders and kids freely; village adults one line in three at most; street «num» when it sounds right;
  foreigners, the mayor, officials, forms and the HUD say «não».

## Settled while translating the whole game (13 Dec 2026)

- **Places and things:** estación de autobuses → **a rodoviária**; velatorio (not coloured) → *velar o defunto*, *o
  enterro*, while the coloured tanatorio → **velório**; ferial alone (not coloured) → *terreno da festa*; obra vecinal →
  *mutirão dos moradores*; vecinos in plaques and speeches → *moradores*; the town council as an assembly → *a Câmara*
  (the Brazilian council chamber: not coloured in `br`).
- **Game words:** ¡APAÑAO! → **AJEITADO!**; carreras (Xandro's) → *rachas*; jornal → *diária na roça*; faena → *bico*;
  «¿CUÁL MACHACAS?» → «QUAL VOCÊ VAI ATROPELAR?»; el cartel (coloured) → *cartaz*, a shop's sign (not) → *letreiro*.
- **Food and cards:** chorizo → *linguiça*; pipas → *amendoim*; churros «porras» → *churro grosso*; vino de honor →
  *coquetel* with *coxinhas*; brisca → *bisca*; tute → *tute*; mus stays mus, the kids' card game is *truco*.
- **Nicknames** (`nombres_*`, `motes_*`): rebuilt with their joke and no article in the lists (Paco Apalpa-Jegue, Hugo
  Meleca, Dedo-Duro, Caça-Níquel, Mão-de-Vaca, Zé-Mané).
- **Weekdays** may be written whole (*terça-feira*): `-feira` is in SIN_COLOR, so it never turns blue as the market.
- **{Puesto}** with a capital where the English starts a sentence with it (recao.gd fills both).
- **Settled for 0.6.2 (23 Dec 2026):** no European Portuguese anywhere (tu/teu, *guardou-te*, *a* + infinitive): 841 entries added between 0.5.0 and 0.6.1 were rewritten. ropero = *chapelaria*; ferial = *terreno da festa* (never *feira*); centro de día = *centro-dia*; botijo = *moringa*; albarán = *nota de entrega*; trastero = *depósito*. Now that the card tables have words: brisca = ***bisca***, tute = ***tute***. Baza = *vaza*, triunfo = *trunfo*, suits *Ouros, Copas, Espadas, Paus*. Pétanque's jack = *bolim*. Nicknames are translated here (Reme da Bilheteria, Asunción Mal-Comida, Nico Ginga, Facundo o Boca de Caçapa, Raimundo o Alma da Festa); the bulls too (*Carretão, Bolinha de Gude, O Cobrador, Mau-Olhado, O Tabelião, Despejo, Herdeiro*).

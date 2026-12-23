# Japanese Style Guide — Layered Village Voices (`ja`)

Companion to `guion/palabros.md` and `guion/english_style.md`. The user (1 Dec 2026): «De la misma manera que hemos
hecho con el inglés… una versión en japonés… manteniendo el toque pueblerino rural».

Japanese has a ready-made tool for this: **役割語 (role language)**. Every Japanese reader instantly hears the
"country bumpkin" register of manga and TV (おら, 〜だべ, 〜ねえ), the delinquent's register, the politician's
register. Matritellus uses five layers, the same five as the English, so that a Madridejos grandmother sounds like a
grandmother from a Japanese village, not like a Tokyo office worker.

The texts live in `godot/scripts/loc_ja.gd` (`const JA := {key: value}`), not in `loc.gd`: a key either has its whole
Japanese value there or is absent, and an absent key falls back to the English.

---

## The 5 voice layers

Each layer pins its **first person**, its **"you"** and its **sentence endings**, so lines written at different times
(and by different hands) sound like the same village.

### 1. Village elders — 田舎ことば (Tohoku / north Kantō flavour, kept readable)
`generic_old`, `generic_old_m`, `generic_old_f`, `whisper_old*`, `luto_*`, `ouch_old`, Tía Paca, Josefa, Dolores,
Genaro, Tomasa, la Pili, the mayor's mother, Eusebio, Tío Gerardo (the same people as HABLA_VIEJA and the English
layer 1).

- **I:** おら (men and women alike: that is how the register works). **You:** おめえ, あんた (softer).
- **Endings:** 〜だべ / 〜べ (guess, invitation: 「行くべ」「そうだべ」), 〜だ (never です/ます), 〜でねえ / 〜ねえ (negation),
  〜んだ, 〜だなや (sigh). Vowel fusion: すげえ, ねえ, うめえ, 〜ちまった, 〜てら (〜ている).
- **Words:** じっちゃ・ばっちゃ, かかあ (wife), 亭主, 若えもん, 昔は, おったまげた, たまげた, ほれ, なんまんだぶ.
- **Avoid:** heavy ズーズー spelling (し→す, ち→つ everywhere): one or two touches per line at most, so a player
  outside Tōhoku never misses a joke (the same rule as the English "no heavy phonetic spelling").
- 「entoavía」 → 「まんだ」 (still, rural); 「toavía」 of the other layers → 「まだ」.

### 2. Street and night — ヤンキー / チンピラ
`xandro_*`, `koke_*`, `pochi`, `pochi_insultos`, `foski`, `angelus`, `vip_*`, `fiesta`.

- **I:** オレ (girls: アタシ). **You:** てめえ (angry), おめえ, アンタ.
- **Endings:** 〜じゃねえか, 〜だろが, 〜っすよ (to older people), 〜ぜ, 〜んだよ. **Words:** マジ, ヤベえ, ダセえ, パクる,
  シメる, 金欠, イカれてる, ブッ飛ばす, 走り屋.
- **Avoid:** Kansai-ben: it says "Osaka", not "village".

### 3. Village adults — 田舎の大人 (plain casual with a rural tint)
`generic`, `generic_m`, `generic_f`, `whisper`, `whisper_m`, `whisper_f`, gossip (`chisme_*`), shopkeepers, most named
grown-ups (Feliciano, Henry, Kebab Luis, la Chiki…).

- **I:** オレ (men), アタシ / うち (women). **You:** あんた, おめえ (rough men).
- **Endings:** 〜だわ, 〜だよな, 〜だっての, 〜じゃねえの, 〜だべ only now and then (one in three lines at most: the
  grown-ups are half-way between the old ones and the town).
- **Words:** ガキ (kids, fond), 女房 / 旦那, 噂, 役場 (town hall), 寄り合い.

### 4. Village kids — 小学生
`generic_kid`, `whisper_kid`, `nino_negro`, the children at play.

- **I:** オレ / ボク (boys), アタシ / うち (girls). **You:** おまえ.
- **Endings:** 〜だもん, 〜なんだって, 〜じゃん is NOT used (Yokohama), 〜だぞ, 〜んだよ.
- **Words:** すげー, ばあちゃん / じいちゃん / かあちゃん / とうちゃん, 給食, 休み時間, 先生, ゲーセン.
- The first line (`t[0]`) of a `generic_kid` dialogue has no `{a|b}` / `[[a|b]]` pairs (as in `es` and `en`).

### 5. The mayor and the game's own voice
- **Mayor (`alcalde*`, his letters):** 政治家調: わたくし, 〜であります, 〜でございます, 遺憾, 前向きに検討. Crisp and
  hollow, as in English.
- **Menus, settings, HUD:** short neutral Japanese game UI: 「つづきから」「設定」「もどる」「保存しました」. No
  です/ます on buttons; full sentences in help texts use です/ます.
- **Objectives (`obj_*`):** 「〜へ行こう」「〜を探そう」 (the friendly volitional of Japanese games).

---

## Names, places and Spanish words

- **People:** katakana, as the Spanish is read: ドローレス, ホセファ, トマサ, パカおばさん (Tía Paca), エウセビオ,
  ヘラルドおじさん (Tío Gerardo), フェリシアーノ, アルベルト, チキ, ベナンシオ, マルハ, アンセルモ, トレソン, ドン・ルイス,
  ケバブ・ルイス, ヘンリー, ポチ, コケ, シャンドロ (Xandro: Galician x = シャ). **Loli → ローリ** (never ロリ: in Japanese it
  is the word for lolicon).
- **The town:** マドリデホス; the region ラ・マンチャ; Consuegra コンスエグラ; the Tricornios 三角帽 (トリコルニオ) the first time
  a text mentions them, トリコルニオ after.
- **Food and Manchego things stay Spanish, in katakana:** ガチャス, ミガス, ピスト, ケバブ, ペーニャ (peña),
  ハモン (jamón: 生ハム when it must be understood). Their meaning goes in the sentence, never in a footnote.
- **Exclamations:** ¡Enga! → 「ほれ！」「さあ！」; ¡Madre mía! → 「なんてこった」 / (old) 「おったまげた」.
- **Insults:** no censorship, as in Spanish (the user's rule): バカタレ, このボケ, クソったれ, ふざけんな,
  (old) このすっとこどっこい, おたんこなす.

## Punctuation

- Full-width 「！」「？」「、」「。」; ellipsis 「…」; quotes 「」 (never «» in Japanese).
- Numbers in half-width digits; money as in English (`%d €` stays: 「5 €」).

---

## Technical rules (`loc_ja.gd`)

- **Never touch `es` or `en`** when writing `ja`.
- A key is **whole or absent**: the same outer and inner lengths as `en` (a pool of 33 dialogues has 33, each with as
  many lines as the English one). An absent key shows the English.
- **Keep every token:** `%s`, `%d`, `%.1f`, `{calle}`, `{ruta}`, `{nota}`, `{pena}`, `{quien}`, button tokens, the marks
  `*mission object*` and `#objective#`. **`%s` / `%d` stay in the same order as in `en`**: GDScript's `%` cannot
  reorder, so build the sentence around them.
- `{a|b}` (player's gender) and `[[a|b]]` (speaker's gender) may be dropped when Japanese says it the same for both;
  keep them where it differs (坊主|嬢ちゃん, 女房|亭主, あんちゃん|ねえちゃん).
- Coloured words: `Loc.PLACES["ja"]`, `Loc.OBJECTS["ja"]` and `Loc.NAMES_JA` hold the Japanese forms; write the
  names exactly as above so they turn red / blue / green.
- The `japones` test checks all of this (`python tools/run_tests.py japones`).

---

## Settled while translating the whole game (1 Dec 2026)

Use these forms in new lines, so the game keeps one voice:

- **Game words:** the Agenda 手帳; Puntos Cívicos 市民ポイント (abbreviation P.C.); pintadas 落書き; the Guardia Civil
  治安警察, its men 三角帽 / トリコルニオ; the Pitufos ピトゥフォ (ピトゥフォども when scorned); ITV 車検; the pueblo 町.
- **People:** Don Anselmo, the priest: ドン・アンセルモ or アンセルモ神父 (both turn red); Koke el Kokas コケ・エル・コカス, then
  コカス; Julianito El Cuartos フリアニート・エル・クアルトス; Vasile ヴァシレ (a pidgin, Romanian swearing in Latin letters);
  Edmundo Monedero エドムンド・モネデロ; Frank Málaga フランク・マラガ; Javi ハビ; Nachín ナチン; Katakumba69 as is; Diurno
  polite (わたし), Nocturno crude (オレ); Chiki, Loli and the young women アタシ.
- **Shops:** MaxiPrecio マキシプレシオ (its maxi- puns マキシ〜); Pisacastaña ピサカスターニャ (her pisa- puns 踏み〜); Óptica
  Corsa コルサ眼鏡店; Talleres Xandro シャンドロ自動車.
- **Streets:** Calle de la Amargura 苦しみ通り (Dolores's joke), Calle de la Paz 平和通り, Calle Real レアル通り, Calle de Santa
  Ana サンタ・アナ通り.
- **Peña names** stay in Latin letters (Nietos de Marzo…), as in the character creator.
- **Words that must not turn colour by accident:** Japanese has no spaces, so a coloured word inside a longer one lights
  up. Where the Spanish is not coloured (the SIN_COLOR list), the Japanese avoids the coloured form: 生ハム (not ハモン),
  サイン / 書く (the verb, not 署名), お役所 / 町の議会 (the council, not 役場), 煙草 or 一服 (not タバコ), 段ボール / パック
  (not 箱), 青空市 (Consuegra's market, not 朝市), 菓子パン (not マグダレーナ). Check new lines against NAMES_JA / PLACES /
  OBJECTS before merging.
- **The Chinese grocer** speaks broken Japanese in the old stereotype (〜あるよ, よろし), as the Spanish has him speak broken
  Spanish. (One crowd line, `chino_corrillo`, has plain broken Japanese without it.)
- **Real brands** are avoided where we write them (Bonoloto 宝くじ, Zumba エアロビ, Guasap 町内会のグループチャット); the few the
  Spanish itself names (Vileda, Hello Kitty, Real Madrid) are kept as the Spanish has them.
- **Signs the English leaves in Spanish** («EL PUENTE NO SE TOCA», the day names, «Casa de %s») are in Japanese, so a
  Japanese player can read them: 橋に手を出すな, 「%sの家」.
- **Settled for 0.6.2 (23 Dec 2026):** furniture: 模様替え, 置く, しまう, 元に戻す. Al quite = 牛かわし. el Chato = 鼻ぺちゃ, Abraham = アブラアム, Nico el Quiebros = ひらりのニコ. Cards: baza = トリック, triunfo = 切り札, mano = 回, bidding = 宣言, suits 金貨・聖杯・剣・棍棒. Pétanque: the jack is ビュット (never 目玉); throws 転がし・中投げ・高投げ・ぶつけ. The bulls: 牛の台車, ビー玉, 取り立て屋, 凶運, 公証人, 立ち退き, 跡取り. Facundo is 「大口たたき」 and Raimundo 「宴会の花形」.

extends RefCounted
## Each page is a whole exchange. The player can leave between rounds.
const NAMES := ["Facundo Del Álamo, el Bocachancla","Raimundo Del Álamo, el Alma de la fiesta"]
const PAGES := [
	[
		["¡Arrima la silla, que me hace falta un testigo! Mi hermano lleva años apuntándose tantos de más. Mira la libreta. Última baza de ayer, cuatro cartas sin valor. ¿Y qué ha puesto el tío debajo del cero?", "Un diez."],
		["¡Con dos cojones! Y encima le dicen el Alma de la fiesta. En la boda de mi chica abrió la boca una vez en seis horas.", "Pa pedir agua."],
		["El setenta y nueve. La feria. Yo con dos entradas pa los coches de choque y este sinvergüenza, del bracete de la Paqui. ¡Me robó la novia y aún tuve que volverme andando!", "Te había dejao en julio."],
		["¡Me dijo que necesitaba tiempo! Y en septiembre ya iba de tu brazo. Eso no me lo podrás negar.", "La escayola se la quitaron en octubre."],
		["Hazme un favor. Juega una mano con nosotros y fíjate en cómo suma al final. Luego me dices si hay derecho.", "Reparte."]
	],
	[
		["¡Mira, mira el dominó! ¿Ves al de la camisa marrón? Ese estaba en la cooperativa el día que mi hermano me quitó el puesto de oficial. ¡Veinte años cargando sacos pa que ascendieran al callao!", "Hicieron un examen."],
		["¡Un jueves a las ocho de la mañana! ¿A qué hora querían que me enterase yo si entraba a las dos?", "Te apunté yo."],
		["Ya, pero a mí nadie me despertó. ¿O también vas a decir que viniste a mi casa?", "Me tiraste una alpargata."],
		["Era de padre. La otra la tengo guardá. Anda, échate un dominó. A ver si entre ficha y ficha me acuerdo de dónde puse la libreta.", "Debajo del codo."]
	],
	[
		["¡El bingo se juega en la mesa del café! A este le daban a elegir cartón y se llevaba el bueno. Igualito que cuando dividimos las tierras de padre y madre. ¡Él la viña del pozo y yo el secarral de la cuesta!", "Tú elegiste primero."],
		["¡Porque el de la cuesta tenía dos fanegas más! ¿Quién iba a pensar que en la otra parcela había agua?", "Se llamaba la del Pozo."],
		["¡Y el día que fuimos al notario se quedó hasta con el bolígrafo de madre! Era azul. De cuatro colores.", "Lo llevas en la oreja."],
		["Bueno. Tacha los números, que como salga el setenta y nueve va a tener que oírme.", "Ya te he oído."]
	],
	[
		["Aquí está la libreta de ayer. Un dos, un cuatro, un cinco y un siete. Cero tantos. Mi hermano se llevó la última baza y ahí tienes el diez, con mi boli. ¡Que lo juzgue alguien imparcial!", "El boli es de madre."],
		["Llevamos discutiendo esto desde que me salió pelo en el pecho. Tú has visto las cuentas. ¿De dónde demonios han salido los diez?", "Te escuchamos."]
	],
	[
		["¡Las diez de últimas! ¿Y por qué no me has dicho en todos estos años que la última baza vale diez aunque no lleve tantos?", "Está apuntao detrás."],
		["¡Pero si eso es mi letra! Anda, déjalo. ¿Cuánto te debo de cafés desde que empezamos con esta tontería?", "Ninguno. Los pago yo."],
		["Pues mañana te invito yo. A las cuatro aquí. Y si vuelves a sentarte en mi silla, por mis muertos que te la quito de debajo del culo.", "Te la guardo."]
	]
]
const EN := [
	[
		["Pull up a chair! I need a witness. My brother’s been padding his score for years. Look at yesterday’s last trick. Four worthless cards. What did he write under that zero?","Ten."],
		["Some life of the party he is. At my daughter’s wedding he opened his mouth once in six hours.","I wanted water."],
		["The fair, 1979. I had two bumper car tickets. There he was, arm in arm with Paqui. Stole my girl and left me to walk home!","She’d dumped you in July."],
		["She said she needed time! By September she was hanging off your arm.","Her cast came off in October."],
		["Play a hand with us. Watch how he adds up at the end. Tell me if that’s fair.","Deal."]
	],
	[
		["See the man in brown by the dominoes? He saw my brother steal my promotion at the co-op. Twenty years hauling sacks and they gave the skilled job to the quiet one!","There was an exam."],
		["At eight on a Thursday morning! How was I meant to find out? My shift started at two.","I signed you up."],
		["Nobody woke me up. Or are you going to say you came to my house too?","You threw a slipper at me."],
		["Dad’s. Still got the other one. Play some dominoes while I try to remember where I put the scorebook.","Under your elbow."]
	],
	[
		["Bingo’s at the café table. He always gets the best ticket. Just like when we split Mum and Dad’s land. He got the vineyard with the well. I got the dry hillside!","You picked first."],
		["It was two acres bigger! How was I to know the other plot had water?","It was called The Well."],
		["He even took Mum’s pen at the notary’s. The blue one with four colours.","Behind your ear."],
		["Mark the numbers. If they call seventy-nine he’ll hear from me.","Heard you already."]
	],
	[
		["Yesterday’s scorebook. Two, four, five and seven. No points. My brother took the last trick and wrote ten with my pen. Let someone impartial decide!","Mum’s pen."],
		["We’ve been arguing since I grew chest hair. You saw the scores. Where did those ten come from?","Go on."]
	],
	[
		["The last ten! Why didn’t you tell me the last trick’s worth ten even when the cards are worthless?","It’s on the back."],
		["That’s my handwriting! Fine. How many coffees do I owe you since this whole thing started?","None. I pay."],
		["My treat tomorrow. Four o’clock. And if you sit in my chair again I swear I’ll pull it out from under you.","I’ll save it for you."]
	]
]

const AGAIN := [
	["¡Dile a este que los domingos no se puede venir aquí con la misma camisa del sábado! ¿Qué va a pensar la gente de nuestra familia?", "Tengo dos."],
	["¡Nos hemos tirao cuarenta años sin dirigirnos la palabra por culpa tuya! ¡Cuarenta años, que se dice pronto!", "Ayer me llamaste seis veces."],
	["¡Otra vez me ha quitao la silla! ¡Y eso que llevo desde las tres y media con la chaqueta en el respaldo!", "Te la he acercao."],
	["El día que yo falte te vas a acordar de mí. A ver quién va a venir a abrirte las bolsitas del azúcar.", "Yo lo tomo solo."]
]
const AGAIN_EN := [
	["Tell him he can’t come here on Sunday in the same shirt he wore on Saturday. What will people think of our family?", "I’ve got two."],
	["Forty years we went without speaking because of you. Forty whole years!", "You rang six times yesterday."],
	["He took my chair again! My jacket’s been on the back of it since half past three!", "I pulled it out for you."],
	["You’ll miss me when I’m gone. Who’ll open your sugar packets then?", "I take mine black."]
]

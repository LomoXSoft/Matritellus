"""Manchego -> neutral Spanish, word by word: the first draft of a Castilian text («Español (castellano)», loc_cas.gd).

    conv("¿Ande vas pa'l mercao?")  ->  "¿Dónde vas para el mercado?"

Used by tools/cas_merge.py for its drafts and for its check that no Manchego is left. It is only a draft: every line is
read by hand afterwards (genders of «-ía», «le ha / la ha», local words with no fixed translation). Nicknames stay.
"""
import re
B=r"(?<![A-Za-zÁÉÍÓÚÜÑáéíóúüñ'’])"; F=r"(?![A-Za-zÁÉÍÓÚÜÑáéíóúüñ])"
def like(src,dst):
    s=src.lstrip("'’")
    if len(s)>1 and s.replace("'","").replace("’","").isupper(): return dst.upper()
    if s[:1].isupper(): return dst[:1].upper()+dst[1:]
    return dst
M={}
def add(s):
    for line in s.strip().split('\n'):
        for p in line.split(';'):
            if '=' in p:
                a,b=p.split('='); M[a.strip()]=b.strip()
add("""l'acabo=la acabo;l'an=le han;l'as=le has;l'has=le has;l'he=le he;l'á=le ha;l'é=le he;la'é=la he;lé=lo he
m'a=me ha;m'an=me han;m'as=me has;m'has=me has;m'he=me he;m'acuerdo=me acuerdo;m'entiendes=me entiendes;m'esperaba=me esperaba;m'extrañaba=me extrañaba;m'habría=me habría
s'a=se ha;s'ha=se ha;s'á=se ha;s'acuerda=se acuerda;s'habría=se habría;s'arrodilla=se arrodilla
t'a=te ha;t'acabo=te acabo;t'an=te han;t'has=te has;t'he=te he
p'abajo=para abajo;p'acá=para acá;p'allá=para allá;p'arriba=para arriba;p'atrás=para atrás;pa'cá=para acá;pa'llá=para allá;pa'l=para el;p'al=para el;pacá=para acá;pallá=para allá;pal=para el;pa=para
viacé'=voy a hacer;viacerme=voy a hacerme
machacás=machacadas;menúa=menuda;menúas=menudas;caera=cadera;joé=joder;acho=tío;nalis=análisis;martinitos=duendes;poquejo=poquito;jaro=pelirrojo;jara=pelirroja
tó=todo;toa=toda;tos=todos;toas=todas;tol=todo el;ná=nada;tié=tiene;tién=tienen;tiés=tienes;mu=muy;ca=cada;semos=somos;enga=venga
pué=puede;pués=puedes;quié=quiere;quiés=quieres;quiá=qué va;quia=qué va;pueo=puedo;deo=dedo;deos=dedos;endición=inyección;aluego=luego;endenantes=antes;arradio=radio
entoavía=todavía;toavía=todavía;entavía=todavía;amoto=moto;amotos=motos;hospitalillo=centro de salud;afoto=foto;afotos=fotos;naide=nadie;vide=vi;pos=pues;poque=porque;usté=usted;ivierno=invierno;premiso=permiso;cuálas=cuáles
apreta=aprieta;apretan=aprietan;apretas=aprietas;aprete=apriete;apretes=aprietes;apreto=aprieto
paece=parece;paecemos=parecemos;paecen=parecen;paecerlo=parecerlo;paecerme=parecerme;paeces=pareces;paeciera=pareciera;paecía=parecía;paecías=parecías;paecío=parecido;paezco=parezco;parecío=parecido;parecíos=parecidos
míala=mírala;míale=mírale;míalo=míralo;míalos=míralos;míame=mírame;míate=mírate
verdá=verdad;mitá=mitad;seguridá=seguridad;p'alante=adelante;universidá=universidad;barbaridá=barbaridad;velocidá=velocidad;casualidá=casualidad;calidá=calidad;maxicalidá=maxicalidad;pisacalidá=pisacalidad;ociosidá=ociosidad;sostenibilidá=sostenibilidad;juventú=juventud;actitú=actitud;malfollá=malafollá
ancá=a casa de;cerquillo=bordillo;cerquillos=bordillos;golismera=cotilla;golismear=cotillear;monillo=pequeñito;monilla=pequeñita;monillos=pequeñitos
renguío=derrengado;renguía=derrengada;asaor=asador;recortaor=recortador;vendimiaores=vendimiadores;coloraitos=coloraditos;sabelotó=sabelotodo;mercaíllo=mercadillo
apretaíta=apretadita;apretaíto=apretadito;cagaíto=cagadito;calaíto=caladito;contaítos=contaditos;grabaítas=grabaditas;templaíllo=templadillo;recaíco=recadito;sentaíco=sentadito;churruscaíta=churruscadita;ensalaílla=ensaladilla
josú=jesús;ñalo=míralo;ñaque=mira que;aína=casi;zanguango=gandul;zanguanga=gandula;zanguangos=gandules;zaragallón=grandullón;modorro=pesado;jartá=panzada;bacín=zoquete
apechusque=patatús;chuponar=podar;lenzones=lonas;lenzón=lona;esmayao=desmayado;esmayá=desmayada;espirituao=espiritado;espirituá=espiritada
hielo=hielo;sabotiaos=saboteados;baío=vahído;prigao=pringado;desaborío=desaborido;desaboría=desaborida
espirituao=esmirriado;espirituá=esmirriada
quea=queda;ánde=dónde;cosías=cosidas;repartías=repartidas;peo=pedo;güevos=huevos;ostia=hostia;ostias=hostias;habís=habéis;tenís=tenéis;querís=queréis;oportunidá=oportunidad;almenaque=almanaque;almenaques=almanaques;malacatones=melocotones;charrar=charlar;golismeo=cotilleo;exagerá=exagerada;toítas=toditas;enramos=ramos;afilotos=prisas;serenero=pañuelo;bolo=bobo;lenzón=lona;lenzones=lonas""")
KEEP_AO=set('bacalao cacao wenceslao mao ssao'.split())
IMP=set('acordaos alcanzaos arrimaos quitaos'.split())
KEEP_IO=set('darío avío brío crío envío reenvío frío fríos fío lío líos mío míos pío río sonrío tío trío vacío rocío notarío críos tíos desafío confío enfrío vacíos ríos envíos desafíos navío navíos sombrío sombríos tardío tardíos bravío bravíos judío judíos rocíos'.split())
KEEP_A=set("acá ajá allá cuá está mamá ojalá panamá papá pá quizá sofá á llá cá atrás demás además estás más jamás nicolás tomás tás machacás compás detrás trás".split())
FUT=set("acostumbrá burrá cerrá colorá dorá enterrá forrá inspirá morá operá retirá temporá tirá sagrás enterrás cobrá sobrá exagerá".split())
IA=set("bienvenía desagradecía desagradecías agradecía agradecías desteñías dormía elegía encendía escondía escondías favorecía jodía perdía recogías repartías salía tendía torcía torcías cumplía cogía partía mordía repetía medía metías vestía comía conocía entendía".split())  # solo por contexto (ver FEM)
W=re.compile(r"(?<![A-Za-zÁÉÍÓÚÜÑáéíóúüñ])([A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+(?:['’][A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+)*['’]?)")
def word(w):
    l=w.lower().replace('’',"'")
    if l in ("mercao'","prao'","dracu'"): return "mercado" if w[0]=="m" else w
    tail=''
    if l not in M and l.endswith("'"): tail="'"; l=l[:-1]
    if l=='pa' and tail: tail=''
    if l=='viacé': return like(w,'voy a hacer')
    if l=='tós' : return like(w,'todos')
    if l in M: return like(w,M[l])+tail
    r=None
    if l.endswith(('ao','aos')) and l not in KEEP_AO and l not in IMP and len(l)>2: r=re.sub(r'ao(s?)$',r'ado\1',l)
    elif re.search(r'[aeo]íos?$',l) and l not in KEEP_IO: r=re.sub(r'ío(s?)$',r'ído\1',l)
    elif re.search(r'íos?$',l) and l not in KEEP_IO: r=re.sub(r'ío(s?)$',r'ido\1',l)
    elif re.search(r'ás?$',l) and l not in KEEP_A and len(l)>2 and (not re.search(r'rás?$',l) or l in FUT): r=re.sub(r'á(s?)$',r'ada\1',l)
    return (like(w,r)+tail) if r else w
POS="hijos narices peñas Pitufos dos vecinos vicios manos padres iniciales misiones patatas maridos movimientos planes amigas costumbres molinos cosas taxis maxipintas pollos órdenes muertos nietos sudores gustos cenizas artículos ahorros".split()
APODOS=["Mototrucá","Anaranjao","ANARANJAO","Resucitao","Malfollá","La Apreta"]      # (nicknames and names stay as they are)
def conv(t):
    parts=re.split('('+'|'.join(APODOS)+')',t)
    return ''.join(p if p in APODOS else _conv(p) for p in parts)
def _conv(t):
    t=re.sub(B+r"(sus)(?= (?!(?:"+'|'.join(POS)+r")\b))",lambda m:like(m[1],'os'),t,flags=re.I)
    t=re.sub(r"(?<!Gran )"+B+r"(vía)(?= )",lambda m:like(m[1],'voy a'),t,flags=re.I)
    t=re.sub(B+r"(cá el)"+F,lambda m:like(m[1],'casa del'),t,flags=re.I)
    t=re.sub(B+r"(cá)"+F,lambda m:like(m[1],'casa de'),t,flags=re.I)
    t=re.sub(r"\b(ataque de|la) tos\b", r"\1 t0s", t, flags=re.I).replace("ni mu.","ni m0.")
    # ande
    t=re.sub(B+r"(d['’]ande)"+F,lambda m:like(m[1],'de @nde'),t,flags=re.I)
    def an(m):
        s=m.start(); pre=t2[:s]; post=t2[m.end():]
        if re.search(r"(?:médico (?:que|m['’]a dicho que|me ha dicho que)|nadie que) $",pre) or re.match(r"(?:, (?:déj|pues))",post): return m[0]
        return '@NDE' if m[0][0]=='A' else '@nde'
    t2=t; t=re.sub(B+r"ande"+F,an,t,flags=re.I)
    t=W.sub(lambda m:word(m[1]),t)
    t2=t
    def an2(m):
        pre=t2[:m.start()]; seg=re.split(r'[.!;:]\s',pre)[-1]
        q='¿' in pre and pre.rfind('¿')>pre.rfind('?') and len(pre)-pre.rfind('¿')<14 
        ind=re.search(r"(?:\bsé|sabes?|saber|ver|mira|Mira|Mira bien|preguntándome|Fíjate|visto|dicen|viene|acuerdo|Pregúntale|que no sé|sabe|digo|cuidado|grupo)(?: ya)?(?: que)?(?: para| de)? $",pre)
        cap=m[0][0]=='@' and m[0]
        r='dónde' if (q or ind) else 'donde'
        return r.capitalize() if m[0]=='@NDE' else r
    # mayúscula inicial tras @
    t=re.sub(r"@NDE|@nde",an2,t)
    t=re.sub(r"(^|[¿¡«.] ?|\n)(d[oó]nde)",lambda m:m[0],t)
    t=t.replace('t0s','tos').replace('m0','mu') if ('t0s' in t or 'm0' in t) else t
    for a,b in [("para trás","para atrás"),("Mía que","Mira que"),("mía que","mira que"),("Tás ","Estás "),("los lonas","las lonas"),("los lona","la lona"),("cazero","cazador"),("Cazero","Cazador")]: t=t.replace(a,b)
    # Keep the volume of a shouted line («¡TE SE…!»).
    t=re.sub(r"\b([tm]e) se\b",lambda m:like(m[0],'se '+m[1].lower()),t,flags=re.I)
    t=re.sub(r"\b([Uu])na miaja\b",lambda m:m[1]+'n poco',t)
    for a,b in [("del morral","de la mochila"),("al morral","a la mochila"),("el morral","la mochila"),("Morral","Mochila"),("los lonas","las lonas"),("Los Lonas","Las Lonas"),("los Lonas","las Lonas"),("dos lonas","dos lonas"),("los dos lonas","las dos lonas"),("del lona","de la lona"),("el lona","la lona"),("al lona","a la lona"),("en alante","en adelante"),("más alante","más adelante"),("alante","delante"),("todos horas","todas horas")]: t=t.replace(a,b)
    # femeninos
    FEM=[("bienvenía","bienvenida"),("desagradecía","desagradecida"),("agradecías","agradecidas"),("desteñías","desteñidas"),("escondías","escondidas"),("favorecía","favorecida"),("jodía","jodida"),("recogías","recogidas"),("torcías","torcidas"),("torcía","torcida"),("mordía","mordida"),("tendía","tendida"),("elegía","elegida"),("Repetía","Repetida"),("encendía","encendida")]
    for a,b in FEM: t=re.sub(r'\b%s\b'%a,b,t,flags=0); t=re.sub(r'\b%s\b'%a.capitalize(),b.capitalize(),t)
    for a,b in [("[[agradecido|agradecía]]","[[agradecido|agradecida]]"),("está dormía","está dormida"),("tengo escondía","tengo escondida"),("Misión cumplía","Misión cumplida"),("MISIÓN CUMPLÍA","MISIÓN CUMPLIDA"),("recién cogía","recién cogida"),("la partía de tute","la partida de tute"),("llamada perdía","llamada perdida"),("tarde perdía","tarde perdida"),("las quince repartías","las quince repartidas"),("a la medía del","a la medida del"),("Ya voy comía","Ya voy comida"),("ni a la salía","ni a la salida"),("tengo metías","tengo metidas"),("Casas metías","Casas metidas")]: t=t.replace(a,b)
    return t

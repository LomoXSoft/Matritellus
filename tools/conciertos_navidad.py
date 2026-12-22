"""Partituras originales para la Navidad de Matritellus. Python, NumPy y ffmpeg.
Cada cifra es una corchea en la escala de re mayor, el punto prolonga y el guion es silencio.
El reloj de la animación lee la misma velocidad y los mismos compases.
"""
from pathlib import Path
import numpy as np
import subprocess
import json

OUT = Path(__file__).resolve().parents[1]/'godot/assets/navidad'
OUT.mkdir(parents=True,exist_ok=True)
SR = 32000
T = 2*np.pi
rng = np.random.default_rng(59)
# Tónica, dominante, subdominante, relativos y acorde de paso.
CHORDS = {'D':[50,57,62,66,69], 'A':[45,57,61,64,69], 'G':[43,55,59,62,67],
          'b':[47,54,59,62,66], 'e':[40,55,59,64,67], 'a':[49,55,57,64,69]}
SCALE = {str(i+1):n for i,n in enumerate([62,64,66,67,69,71,73,74,76])}
SCALE.update({'B':59,'A':57,'C':61})
# Las últimas notas de cada vuelta son distintas. Tres movimientos y una copla.
SCORES = {
 'patio': (88,'D A b G D e a D D A b G D G A D',
 '3..21A 2.5... 6.532. 4..3B. 1.3.5. 6..54. 3.2.C. 1....- 3.5.8. 7..52. 3.2.1. B.14.. 5.3.1. 4.3.B. 2..5C. 1.....'),
 'ronda': (108,'D G A D D G a D b G D A D G A D',
 '1355.3 4465.4 2354.2 3..1.- 1355.3 4468.6 5754.2 1....- 6.63.6 8.6.4. 5.53.1 2.34.5 8.85.3 4.6.4. 325C.2 1.....'),
 'banda': (118,'D D G D A A a D b G D A D G a D D D G D A A a D',
 '1.35 8..5 6543 5..3 2.45 7..5 432C 1... 3.36 4.48 5.31 2..5 8.85 6.43 25C2 1..- 1.35 8..5 6543 5..3 2.47 9.75 432C 1...'),
 'aguinaldo': (114,'D A A D G D A D','3355.3 2.52.. 2243.2 1135.. 6644.6 5.31.. 2225.C 1.....')
}

# Las seis piezas siguientes se escriben también por grados de la escala.
# L y # son el fa sostenido grave y la sensible de si menor, respectivamente.
SCALE.update({'L':54,'#':58})
CHORDS.update({'F7':[42,54,58,61,64], 'f':[42,54,57,61,66]})
SCORES.update({
 'patio_escarcha': (78,'b f G F7 b e F7 b D A G D e b F7 b',
 'B.3.2. C..AB. 1.4.3. 2.C.#. B.31B. 4..321 C.#.C. B....- '
 '5.85.3 7..52. 6.43B. 5.3.1. 2.4.32 1.B.3. 2.C.## B.....'),
 'patio_recreo': (104,'D G D A b G a D G D e A b G A A D G D A b e a D',
 '3-53 4B1. 35-1 2..- 6-36 5431 2C25 1..- '
 '4.68 5.31 2.46 5..2 3.68 6543 2CBA C.2- '
 '3-53 4B1. 35-8 7..- 8653 4246 5C2C 1...'),
 'ronda_lumbre': (92,'D D G D b e A A D G D A b e a D',
 '1.23.5 3..21- 4.46.4 3..1.- B.13.6 4..32. 2.3.2C A....- '
 '5.35.8 6..54. 3.53.1 2..5.- 6.58.6 4.32.4 2..C2C 1.....'),
 'ronda_botella': (138,'D A A D G D a D b b e e G D A A D A A D G D a D',
 '5.3135 7.5452 2.4.57 8..5.- 6468.6 5315.3 242C.A 1....- '
 '3.6.63 B.31B. 2.4.42 B.42B. 1468.6 5313.5 7254.2 C..2.- '
 '5.3135 7.5452 2.4.57 8..5.- 8.6468 5.3135 4.2.C2 1.....'),
 'banda_faroles': (92,'D f G A b e a D G D e A b G a D',
 '3...51.2 3..2C.A. B.1.4.6. 5....-32 1..B3.6. 4...321B 2.4.C.2. 1......- '
 '6...84.6 5..31.3. 4.6.9.8. 7....-52 3..56.8. 6...5431 2.45C.2. 1.......'),
 'banda_cabalgata': (128,'D A D D G D A A D A b f G D a D G G D D e e A A D A D D G D a D',
 '1-15 7.55 8535 8..- 6-46 5.31 2.57 9..- '
 '1-15 7.55 6.86 3..- 4654 3.51 2C2C 1... '
 '4.4B 1468 5.53 1..- 2.2B 4246 7.54 2.5- '
 '1-15 7.55 8535 8..5 6.48 5358 7257 8...'),
})
TRANSPOSE = {'patio_recreo':3,'ronda_lumbre':5,'banda_faroles':-4,'banda_cabalgata':1}

def put(sec, y, vol, pan=0):
    i=max(0,round(sec*SR))
    n=min(len(y),len(buf)-i)
    if n>0: buf[i:i+n] += y[:n,None]*vol*np.sqrt([1-pan,1+pan])

def note(start,n,d,kind,v,pan=0):
    f=440*2**((n-69+rng.normal(0,.026))/12)
    hit=kind in ['piano','guitar','glass']
    atk,tail=(.004,.34) if hit else (.052,.083)
    t=np.arange(int((d+tail*4)*SR))/SR
    env=(1-np.exp(-t/atk))*np.exp(-np.maximum(t-d,0)/tail)
    phase=T*f*t
    if not hit:
        phase += .00048*f*np.sin(T*rng.uniform(4.5,5.7)*t)*np.minimum(4*t,1) - .0015*f*(1-np.exp(-t/.031))
    if kind=='choir':
        # Tres formantes, alternando la apertura de la boca en cada sílaba.
        a=rng.choice([590,710,825])
        harmonics=[(.12+1.6*np.exp(-((f*i-a)/190)**2)+.55*np.exp(-((f*i-1190)/170)**2)+.25*np.exp(-((f*i-2650)/280)**2))/i**.83 for i in range(1,14)]
    else:
        harmonics={'piano':[1,.57,.27,.15,.06,.12,.038,.02], 'guitar':[1,.49,.21,.36,.15,.026,.13],
                   'glass':[1,.02,.4,.06,.18], 'flute':[1,.15,.082,.026], 'bass':[1,.62,.34,.19,.078,.03],
                   'horn':[1,.84,.57,.35,.29,.12,.11,.08,.048], 'reed':[1,.19,.59,.09,.21,.03,.067] }[kind]
    y=np.zeros_like(t)
    for i,x in enumerate(harmonics,1):
        if i*f>13400: break
        partial=i*(1+.00017*i*i) if kind=='piano' else i
        p=phase*partial
        wave=np.sin(p)
        if hit:
            wave*=np.exp(-t*(.68+.001*f+.41*i)*(1.55 if kind=='guitar' else 1))
            if kind=='piano': wave += .41*np.sin(p*1.0019)*np.exp(-t*(1+.36*i))
        y+=x*wave
    if not hit: env*=.65+.35*np.sin(np.pi*np.minimum(1,t/d))
    put(start+rng.uniform(-.011,.011),y*env,v*rng.uniform(.91,1.07),pan)

def hit(sec,vol,kind,pan=0):
    t=np.arange(int(SR*.19))/SR
    noise=rng.normal(size=len(t))
    if kind=='drum': y=np.sin(T*(75*t+2*(1-np.exp(-60*t))))*np.exp(-24*t)
    elif kind=='jingle': y=np.diff(noise,prepend=0)*np.exp(-36*t)
    else: y=np.convolve(noise,[.24,.5,.5,.22],mode='same')*np.exp(-48*t)
    put(sec,y,vol,pan)

def export(name):
    for delay,amp in [(.029,.17),(.051,.12),(.093,.14),(.166,.09),(.218,.062),(.313,.04)]:
        k=int(SR*delay)
        buf[k:]+=buf[:-k,::-1]*amp
    buf[-SR:] *= np.linspace(1,0,SR)[:,None]
    y=np.tanh(buf*(1.68/np.max(np.abs(buf))))*.89
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-',
        '-c:a','libvorbis','-q:a','5',str(OUT/(name+'.ogg'))],input=y.astype('<f4').tobytes(),check=True)

# Orquestación de los segundos y terceros números. La respiración y el relevo
# de las voces siguen las frases de cuatro u ocho compases.
def lead(piece,b,j,t,n,length,chord,v):
    if piece=='patio_escarcha':
        note(t,n,length,'piano',.38*v,-.25)
        if 4<=b<15:
            note(t,n+12,length*.96,'flute',.245*v,.35)
        if j==0 and b in (0,4,8,12,15): note(t,n+24,.53,'glass',.09,.4)
    elif piece=='patio_recreo':
        answer=b%4 in (1,3)
        note(t,n,length*(.63 if not answer else .93),'piano',v*(.25 if answer else .46),-.36)
        if answer or b>=16 or 8<=b<12:
            note(t,n+12,length*.84,'flute',.33*v,.32)
        if j==0 and b in (7,15,23): note(t,n+24,.32,'glass',.12,.31)
    elif piece in ('ronda_lumbre','ronda_botella'):
        soft=piece=='ronda_lumbre'
        # Solista y respuesta del coro. En las coplas la segunda voz busca
        # la nota del acorde más cercana por debajo de la melodía.
        tutti=b%4>=2 or (b>=8 if soft else b>=16)
        note(t,n-12,length*.95,'choir',.40*v,-.24)
        note(t+.016,n,length*.91,'choir',.30*v,.22)
        if tutti:
            harmony=max(x for x in chord if x<n-2)
            note(t+.024,harmony,length*.88,'choir',.26*v,.52)
            note(t+.01,n-12,length*.90,'choir',.28*v,-.54)
        if not soft and tutti: note(t,n+12,length*.74,'flute',.085*v,-.42)
    elif piece=='banda_faroles':
        brass=b in (2,3,6,7) or b>=12
        note(t,n,length*.98,'horn' if brass else 'reed',.38*v,-.34 if brass else .35)
        if b>=8 or j==0: note(t,n+12,length*.97,'flute',.20*v,.18)
        if b>=12: note(t,n,length*.93,'reed',.19*v,.44)
    elif piece=='banda_cabalgata':
        trio=16<=b<24
        note(t,n,length*(.96 if trio else .77),'reed' if trio else 'horn',.35*v,-.44)
        if trio or b%4>=2 or b>=24: note(t,n+12,length*.87,'flute',.24*v,.26)
        if not trio: note(t,n-12,length*.80,'horn',.20*v,.50)
        if b>=24: note(t,n,length*.80,'reed',.21*v,.1)

def backing(piece,b,at,chord,beat,end,v):
    def play(step,idx,duration,kind,gain,pan=0):
        note(at+step*beat/2,chord[idx],duration*beat,kind,gain*v,pan)
    if piece=='patio_escarcha':
        play(0,0,2.4,'piano',.26,-.46)
        for step in (2,4):
            for idx in (1,2 if step==2 else 3):
                play(step,idx,1.3,'piano',.145,-.12)
    elif piece=='patio_recreo':
        play(0,0 if b%2==0 or end else 1,1,'piano',.29,-.45)
        for idx in (2,3):
            play(0 if end else 2,idx,1.8 if end else .52,'piano',.205,-.1)
    elif piece=='ronda_lumbre':
        for step,idx in enumerate([0,2,3,4,3,2]):
            play(step,idx,1.32,'guitar',.29 if step==0 else .19,-.48)
        for idx in range(1,5):
            play(0 if end else 2,idx,1.24,'guitar',.124,.47)
        if b>=8 and not end:
            hit(at,.21,'drum',-.42)
            hit(at+beat*2,.054,'jingle',.6)
        if b%4==0 or end: note(at,chord[3]+12,.52,'glass',.126,.5)
    elif piece=='ronda_botella':
        for step in ([0] if end else [0,2,3,4,5]):
            for k in range(5):
                idx=k if step in (0,3) else 4-k
                note(at+beat*step/2+.009*k,chord[idx],beat*.55,'guitar',(.144 if step%3==0 else .077)*v,-.42)
            hit(at+step*beat/2,.095 if step%3==0 else .039,'jingle',.57)
        hit(at,.34,'drum',-.35)
        if not end:
            hit(at+beat*1.5,.25,'drum',-.35)
            note(at+beat*(2.5 if b%2 else 1),chord[4]+12,.13,'glass',.133,.66)
    elif piece=='banda_faroles':
        play(0,0,3.8,'bass',.33)
        for idx in (1,2,3):
            play(0,idx,3.85,'horn',.114,-.34)
        if not end:
            for step,idx in [(4,2),(6,3)]: play(step,idx,.97,'reed',.126,.42)
        if b>=8:
            hit(at,.27,'drum')
            if not end: hit(at+beat*2,.115,'snare',.42)
    elif piece=='banda_cabalgata':
        trio=16<=b<24
        play(0,0,1.9 if end else .83,'bass',.46)
        if not end: play(2,1,.72,'bass',.22)
        for step in ([0] if end else [1,3]):
            for idx in (2,3): play(step,idx,1.9 if end else .38,'horn',.139,.28)
        hit(at,.19 if trio else .36,'drum')
        if not end:
            hit(at+beat,.11 if trio else .225,'snare',.48)
            if b%4==3:
                for step in (1.5,1.75): hit(at+beat*step,.145,'snare',.48)
            if b>=24: hit(at+beat/2,.074,'jingle',-.27)

if __name__ == '__main__':
    timing={}
    for name,(tempo,harmony,melody) in SCORES.items():
        bars=melody.split()
        extra='_' in name
        if extra: rng=np.random.default_rng(list(name.encode('ascii')))
        transpose=TRANSPOSE.get(name,0)
        beat=60/tempo
        size=len(bars[0])
        duration=len(bars)*size*beat/2
        buf=np.zeros((round(SR*(duration+2)),2))
        cues=[]
        assert len(bars)==len(harmony.split())
        for b,(bar,ch) in enumerate(zip(bars,harmony.split())):
            assert len(bar)==size
            chord=[pitch+transpose for pitch in CHORDS[ch]]
            v=(.90+.105*np.sin(np.pi*(b%4)/4)+.09*(b>=len(bars)//2))
            at=b*size*beat/2+.065
            end=b==len(bars)-1
            for j,c in enumerate(bar):
                if c in '.-': continue
                d=1
                while j+d<size and bar[j+d]=='.': d+=1
                t=at+j*beat/2
                length=d*beat/2
                n=SCALE[c]+transpose
                cues.append([round(t,4),round(length,4),n])
                if extra:
                    lead(name,b,j,t,n,length,chord,v)
                elif name=='patio':
                    note(t,n,length,'piano',.47,-.28)
                    if b>=4: note(t,n+12,length*.87,'flute',.29,.34)
                    if j==0 and b%2==0: note(t,n+24,beat,'glass',.085,.45)
                elif name=='banda':
                    for shift,pan,ins in [(0,-.55,'horn'),(0,.48,'reed'),(12,.18,'flute')]:
                        note(t,n+shift,length*(.93 if d>1 else .76),ins,.26,pan)
                    if b>=8: note(t,n-12,length*.9,'horn',.16,-.15)
                else:
                    for k in range(4 if name=='ronda' else 3):
                        note(t+.012*k,n-(12 if k==1 and name=='ronda' else 0),length*.94,'choir',.29,(k-1.5)*.39)
                    note(t,n+12,length*.85,'flute',.104,-.46)
            if extra:
                backing(name,b,at,chord,beat,end,v)
            elif name=='patio':
                for j,k in enumerate([0,1,2,3,4,3] if not end else [0,1,2,3,4]):
                    note(at+beat*j/2,chord[k],beat*1.8,'piano',.28 if j==0 else .19,-.19)
            elif name=='banda':
                note(at,chord[0],beat*(1.75 if end else .87),'bass',.47)
                for n in chord[1:4]:
                    note(at+(0 if end else beat),n,beat*(1.77 if end else .52),'horn',.117,.18)
                hit(at,.35,'drum')
                if not end:
                    hit(at+beat,.21,'snare',.42)
                    if b%4==2: hit(at+beat*1.5,.18,'snare',.42)
            else:
                for j in ([0] if end else [0,2,3,5]):
                    for k,n in enumerate(chord):
                        note(at+beat*j/2+.012*k,n,beat*.69,'guitar',.15,-.43)
                    hit(at+beat*j/2,.095 if j%3==0 else .045,'jingle',.6)
                    if j%3==0: hit(at+beat*j/2,.26,'drum')
                if b%2==0: note(at,chord[4]+12,.35,'glass',.147,.55)
        export(name)
        timing[name]=dict(bpm=tempo,length=round(duration,4),notes=cues)
    (OUT.parents[1]/'scripts/compases_navidad.gd').write_text('# Generado por tools/conciertos_navidad.py\nextends RefCounted\nconst SCORE := '+json.dumps(timing)+'\n',encoding='utf8')
    buf=np.zeros((SR*4,2))
    # La sala y las palmas originales se grabaron con la semilla inicial, sin las partituras.
    rng=np.random.default_rng(59)
    # Parejas de manos a velocidades distintas, con resonancias de la palma y de la sala.
    for audience in range(34):
        s=rng.uniform(.04,.8)
        rate=rng.uniform(.225,.52)
        pan=rng.uniform(-.91,.91)
        freq=rng.uniform(720,1260)
        while s<3.64:
            t=np.arange(int(SR*.115))/SR
            impulse=rng.normal(size=len(t))
            kernel=np.sin(T*freq*t[:72])*np.exp(-t[:72]*1470)
            clap=np.convolve(impulse,kernel,mode='same')+.7*impulse
            clap*=np.exp(-t*rng.uniform(64,101))
            put(s,clap,rng.uniform(.016,.052)*min(1,(3.66-s)*.62),pan)
            s+=rate*rng.uniform(.87,1.14)
    export('palmas')
    buf=np.zeros((SR*4,2))
    for person in range(31):
        f=rng.uniform(88,234)
        pan=rng.uniform(-.97,.97)
        at=rng.uniform(0,.35)
        while at<3.73:
            t=np.arange(int(SR*rng.uniform(.11,.29)))/SR
            ph=T*f*rng.uniform(.88,1.18)*t*(1+rng.uniform(-.3,.3)*t)
            y=sum(np.sin(i*ph)*np.exp(-((i*f-rng.uniform(350,820))/480)**2)/i**.6 for i in range(1,11))
            put(at,y*np.maximum(0,np.sin(np.pi*t/t[-1]))**1.3,rng.uniform(.07,.17)*min(1,at*2),pan)
            at+=rng.uniform(.13,.25)+(.32 if rng.random()<.2 else 0)
    export('sala')

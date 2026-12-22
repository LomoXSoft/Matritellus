"""Música de calle para la cabalgata. Ejecutar después de conciertos_navidad.py.
Se imprimen cuatro copias mono para los altavoces 3D, sin tocar las tomas de sala.
"""
import subprocess
import numpy as np
import conciertos_navidad as band
from conciertos_navidad import SR, T, OUT, CHORDS, SCALE, hit, note, put

# Cada carácter ocupa una corchea. El punto sostiene, el guion deja respirar.
# «A golpe de estrella», 2/4. Los bastones caen en el primer tiempo a 128 bpm.
STAR = (
    "D D A D G D e A D D A D G D a D b b e e G D A A D D G D e A a D",
    "5-35 8.53 72.7 8..- 6-46 5.31 4.62 5..2 "
    "5-35 8.53 72.7 8..5 68.6 53.1 2.C2 1..- "
    "B.13 6..3 42.4 6..4 86.4 53.1 2.45 7-5- "
    "5-35 8.53 6.48 5..3 4.62 57.9 7542 1-8-"
)
# «Que se enfrían los mantecaos», 6/8. Copla, respuesta, copla con tercera voz.
BAKERY = (
    "D A A D G D a D b b e e G D A A D A A D G D a D",
    "1.33.5 2.CA.. 2.45.4 3.1..- 4.64.6 5.31.3 2.C2.C 1...-A "
    "B.13.3 6.53.. 4.24.6 4.2..- 1.46.4 3.15.3 2.45.7 5...-A "
    "1.33.5 2.CA.. 2.45.7 8.5..3 4.64.8 5.31.3 2.CA.C 1..-35"
)


def march(b, at, step, chord, notes):
    trio = 16 <= b < 24
    for j, n, d in notes:
        t = at + j*step
        answer = b%4 >= 2
        note(t, n, d*(.93 if trio else .74), 'reed' if trio or answer else 'horn', .36)
        if not trio:
            note(t, n-12, d*.72, 'horn', .18)
        if answer or b >= 24:
            note(t, n+12, d*.79, 'flute', .21)
        if j == 0 and b%2 == 0:
            note(t, n+12, step, 'glass', .135)
    # Bajo a tierra, contratiempos cortos y una caja que recoge la frase.
    note(at, chord[0], step*1.52, 'bass', .43)
    note(at+2*step, chord[1], step*1.16, 'bass', .26)
    for j in (1, 3):
        for pitch in chord[2:4]:
            note(at+j*step, pitch, step*.59, 'horn' if not trio else 'guitar', .14)
    hit(at, .32, 'drum')
    hit(at+2*step, .13 if trio else .21, 'snare')
    if b%4 == 3:
        for j in (2.5, 3, 3.5):
            hit(at+step*j, .088+.028*(j-2.5), 'snare')
    if b >= 24:
        hit(at+step, .052, 'jingle')


def zambomba(at, strength):
    # Dos pasadas de la caña, con la fricción modulada por la presión de la mano.
    t = np.arange(round(.36*SR))/SR
    phase = T*(102*t + 1.67*(1-np.exp(-19*t)) + .019*np.sin(T*21*t))
    rough = np.interp(t, t[::54], band.rng.normal(0, .17, len(t[::54])))
    y = np.tanh(1.7*np.sin(phase)+rough) + .36*np.sin(phase*2)
    put(at, y*(1-np.exp(-96*t))*np.exp(-9*t)*np.minimum(1, (.36-t)*25), strength)


def pandereta(t0, strength):
    # Dos pares de sonajas ligeramente desafinadas sobre el golpe del parche.
    t = np.arange(round(.21*SR))/SR
    ring = sum(np.sin(T*f*t) for f in (3253, 3298, 4612, 4794, 5846, 6303))
    noise = band.rng.normal(size=len(t))
    metal = .25*ring + .74*np.diff(noise, prepend=0)
    skin = np.sin(T*(227*t+.71*(1-np.exp(-84*t))))*np.exp(-46*t)
    put(t0, (metal*np.exp(-25*t)+skin)*np.minimum(1, t*760), strength)


def carol(b, at, step, chord, notes):
    tutti = b%8 >= 4 or b >= 16
    for j, n, d in notes:
        t = at+j*step
        # Abre la guitarra sola. La cuadrilla entra en la respuesta.
        note(t, n+12, d*.96, 'guitar', .31 if not tutti else .17)
        if b >= 4:
            note(t, n, d*.88, 'choir', .33)
            note(t+.013, n-12, d*.85, 'choir', .26)
        if tutti:
            note(t+.024, max(p for p in chord if p < n-2), d*.88, 'choir', .22)
            note(t+.017, n+12, d*.72, 'guitar', .12)
        elif b%4 == 3:
            note(t, n+12, d*.76, 'flute', .11)
    for j in (0, 3):
        zambomba(at+step*j, .42 if j == 0 else .34)
        note(at+step*j, chord[0 if j == 0 else 1], step*2.35, 'guitar', .38)
    # Rasgueo abajo y arriba. El pellizco de la segunda guitarra contesta al coro.
    for j in (0, 2, 3, 5):
        down = j%3 == 0
        for k, n in enumerate(chord[1:] if down else chord[4:1:-1]):
            note(at+step*j+.011*k, n, step*(1.9 if down else .7), 'guitar', .15 if down else .095)
    for j in range(6):
        t = at+j*step
        pandereta(t, [.145,.031,.072,.173,.044,.094][j])
        if j == 3:
            hit(t, .145, 'snare')
        if j in (1,4) and b%4 in (1,3):
            note(t, chord[3 if j == 1 else 4]+12, .114, 'guitar', .18)


def compose(score, tempo, width, transpose, arrange):
    chords, bars = [s.split() for s in score]
    assert len(chords) == len(bars) and all(len(bar) == width for bar in bars)
    step = 30/tempo
    size = round(SR*len(bars)*step*width)
    band.rng = np.random.default_rng(20260105+tempo)
    band.buf = np.zeros((size+3*SR, 2))
    for b, (key, bar) in enumerate(zip(chords, bars)):
        notes = []
        for j, ch in enumerate(bar):
            if ch in '.-':
                continue
            d = 1
            while j+d < width and bar[j+d] == '.':
                d += 1
            notes.append((j, SCALE[ch]+transpose, d*step))
        arrange(b, .016+b*step*width, step, [n+transpose for n in CHORDS[key]], notes)
    # La cola de la última nota cae sobre el arranque de la siguiente vuelta.
    x = band.buf.mean(axis=1)
    x[:len(x)-size] += x[size:]
    return x[:size]


def concert(name):
    raw = subprocess.check_output(['ffmpeg','-v','error','-i',str(OUT/(name+'.ogg')),
                                   '-ar',str(SR),'-ac','1','-f','f32le','-'])
    return np.frombuffer(raw, '<f4').astype(float)


def speaker(name, x):
    # Respuesta de un altavoz pequeño: poco grave, presencia en medios y
    # saturación suave en los ataques. Filtrado circular para conservar el bucle.
    f = np.fft.rfftfreq(len(x), 1/SR)
    eq = (f**2/np.sqrt(f**4+143**4)) / np.sqrt(1+(f/6850)**6)
    eq *= 1+.26*np.exp(-((f-1720)/790)**2)
    y = np.fft.irfft(np.fft.rfft(x)*eq, n=len(x))
    y = np.tanh(y*(.31/np.std(y)))
    y = y*(.175/np.std(y))
    print(name, round(len(y)/SR, 3), 's, peak', round(np.max(abs(y)), 3))
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','1','-i','-',
                    '-c:a','libvorbis','-q:a','5',str(OUT/('desfile_'+name+'.ogg'))],
                   input=y.astype('<f4').tobytes(), check=True)


if __name__ == '__main__':
    speaker('estrella', compose(STAR, 128, 4, 1, march))
    speaker('parchis', concert('banda_cabalgata'))
    speaker('mantecaos', compose(BAKERY, 120, 6, 3, carol))
    speaker('reyes', concert('banda_faroles'))

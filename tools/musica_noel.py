"""Cuatro piezas de Nochebuena, con la mezcla de los altavoces del desfile."""
from musica_cabalgata import compose, speaker, march, carol, note, hit, pandereta

SNOW = (
    "D G A D b G A D D G A D e A a D G D G D e e A A D G A D b A a D",
    "3.51 46.5 272. 3..- 6532 4.68 7.52 3..5 "
    "3.51 46.5 279. 8..6 4.24 572. 7572 1..- "
    "6846 5..3 4.86 5..1 26.4 26.4 579. 7..5 "
    "3.51 46.5 272. 3..- 6532 75.4 2C2C 1-8-"
)
GIFTS = (
    "D D G A D b A D D D G A e G a D b b G D e e A A G D A D G A a D",
    "1-35 3-51 64.8 7..5 8.53 6.31 27.5 3..- "
    "1-35 3-51 64.8 9..7 64.2 46.8 725C 1..- "
    "3.65 3.65 4864 5..3 2.64 2.64 5797 5..- "
    "6.48 5.38 7.29 8..6 4-68 7-52 C.2C 1..-"
)
ICICLES = (
    "G D A D G D a D b e A D G e A A G D A D e G a D",
    "4.64.8 5.3..5 72.57. 8...-3 46.86. 53.13. 2.CA.C 1..-35 "
    "6.56.3 4.26.. 79.57. 8.5..3 4.64.8 64.2.. 5.72.7 5..-35 "
    "4.64.8 5.3..5 72.57. 8...-3 46.24. 68.46. 2.CA.C 1...-1"
)
SLEIGH = (
    "D A D A G D e A D A D A G D a D G D b e G D A A D G D A G e a D",
    "5.58 72.5 31.3 5..2 4.46 53.1 24.6 5..- "
    "5.58 72.5 31.3 5..3 4.68 53.1 2C2C 1..- "
    "8.64 5..3 6.53 4..2 8.64 5..3 25.7 9..7 "
    "8.53 4.86 5.31 2..5 68.6 42.6 5.7C 1-8-"
)


def bells(b, at, step, chord, notes):
    march(b, at, step, chord, notes)
    for j in (0, 1.5, 2, 3):
        hit(at+step*j, .10, 'jingle')
    for j, n, d in notes:
        note(at+step*j, n+12, d, 'glass', .21)
    if b % 2:
        pandereta(at+2*step, .09)


if __name__ == '__main__':
    speaker('copos', compose(SNOW, 128, 4, 3, bells))
    speaker('regalos', compose(GIFTS, 116, 4, -2, march))
    speaker('nevada', compose(ICICLES, 124, 6, 1, carol))
    speaker('trineo', compose(SLEIGH, 132, 4, 0, bells))

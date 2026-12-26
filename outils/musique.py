"""Musique d'Une-Deux. Le match a trois couches de même longueur : elles s'ajoutent quand l'élan monte."""
import sys
from synthe import *
A = ["F3+A3+C4+E4", "D3+F3+A3+C4", "G3+Bb3+D4+F4", "C3+E3+Bb3+D4"]; B = ["Bb2+F3+A3+D4", "A2+E3+G3+C4", "G2+D3+F3+Bb3", "C3+E3+Bb3+D4"]
GR = A+A+B+A
def basse_l(p, vel=.62):
    for i, a in enumerate(GR):
        r = midi(a.split('+')[0])-12; r = r if r > 34 else r+12
        for o, d, v, s in ((0, .75, 1, 0), (1.5, .4, .8, 7), (2, .7, .9, 0), (3, .4, .7, 7), (3.5, .4, .75, 10 if i % 4 != 0 else 12)): p.note(basse, i*4+o, r+s, d, vel*v)
def match(k):
    global_rng(11+k); p = Morceau(108, 64, 1.6)
    if k == 1:
        basse_l(p); p.accords(piano, GR, 4, 0, .3, arp=[(.5, 1, .4, .9), (.5, 2, .4, .8), (.5, 3, .4, .8), (1.75, 1, .3, .6), (1.75, 3, .3, .6), (2.5, 1, .5, .9), (2.5, 2, .5, .8), (2.5, 3, .5, .8)])
        p.rythme(shaker, "x-o-x-o-", .5, 0, 16, .24, .4); p.rythme(tic, "..x...x.", .5, 0, 16, .3, -.4)
    if k == 2:
        p.rythme(grosse, "x..x..x.", .5, 0, 16, .52); p.rythme(caisse, "....x...", .5, 0, 16, .34, .1); p.rythme(caisse, "...-..--", .5, 0, 16, .16, .2); p.rythme(charley, "x-x-x-xo", .5, 0, 16, .3, .35)
        p.accords(stac, GR, 4, 0, .22, oct=1, arp=[(0, 0, .3, .9), (.75, 1, .3, .7), (1.5, 2, .3, .9), (2.25, 3, .3, .7), (3, 2, .3, .8), (3.5, 1, .3, .7)])
    if k == 3:
        m = "A5:1.5 C6:.5 A5 G5 | F5:2 - D5 | G5:1.5 Bb5:.5 A5 G5 | E5:2 - C5 | A5:1.5 C6:.5 D6 C6 | A5:2 F5 D5 | Bb5:1.5 A5:.5 G5 F5 | G5:3 -"
        n = "D6:1.5 C6:.5 Bb5 A5 | C6:2 A5 G5 | Bb5:1.5 A5:.5 G5 F5 | E5 G5 Bb5 D6 | A5:1.5 C6:.5 A5 G5 | F5:2 - D5 | G5 A5 Bb5 D6 | C6:3 -"
        p.mel(flute, m, 0, 0, .34, -.15); p.mel(celesta, m, 0, 0, .3, .2); p.mel(cuivre, n, 32, -12, .26, -.2); p.mel(celesta, n, 32, 0, .3, .2); p.accords(cordes, GR, 4, 0, .17, oct=1)
    p.rendu(f'match_{k}', [-21, -22.5, -23][k-1], 9000)
def global_rng(s):
    import synthe; synthe.rng = np.random.default_rng(s)
def menu():
    global_rng(5); p = Morceau(92, 64, 2.6); G = B+A+B+A
    for i, a in enumerate(G):
        r = midi(a.split('+')[0])-12; r = r if r > 34 else r+12
        for o, d, s in ((0, 1.4, 0), (1.5, .5, 7), (2, 1.3, 7), (3.5, .4, 0)): p.note(basse, i*4+o, r+s, d, .5)
    p.accords(harpe, G, 4, 0, .34, arp=[(0, 0, 1, .8), (.5, 1, 1, .6), (1, 2, 1, .7), (1.5, 3, 1, .8), (2, 1, 1, .5), (2.5, 2, 1, .6), (3, 3, 1, .8), (3.5, 2, 1, .5)])
    p.accords(nappe, G, 4, 0, .2); p.rythme(shaker, "x-o-x-o-", .5, 0, 16, .16, .4); p.rythme(tic, "x..x..x.", .5, 0, 16, .2, -.5)
    p.mel(flute, "D5:3 C5 | A4:2 C5 E5 | D5:3 Bb4 | C5:4 | A4:2 C5 F5 | E5:3 D5 | Bb4:2 D5 F5 | E5:4", 0, 0, .3, -.2); p.mel(celesta, "F5:3 E5 | C5:2 E5 G5 | F5:3 D5 | E5:4 | C5:2 F5 A5 | G5:3 F5 | D5:2 F5 A5 | G5:4", 32, 0, .3, .2); p.rendu('menu', -21, 8000)
def mercato():
    global_rng(8); p = Morceau(100, 48, 1.8); G = ["Eb3+G3+Bb3+D4", "C3+Eb3+G3+Bb3", "F3+Ab3+C4+Eb4", "Bb2+D3+Ab3+C4"]*3
    for i, a in enumerate(G):
        n = [midi(x) for x in a.split('+')]; r = n[0]-12
        for o, m in enumerate((r, r+7, r+12, r+(10 if i % 2 else 9))): p.note(basse, i*4+o, m if m > 33 else m+12, .85, .5)
    p.accords(piano, G, 4, 0, .3, arp=[(0, 1, .5, .8), (0, 2, .5, .8), (0, 3, .5, .8), (1.67, 1, .3, .6), (1.67, 2, .3, .6), (1.67, 3, .3, .7), (3.67, 2, .3, .5), (3.67, 3, .3, .6)])
    for b in range(48): p.note(charley, b, 60, .3, .22 if b % 2 else .1, .3); (p.note(charley, b+.67, 60, .3, .12, .3) if b % 2 else p.note(tic, b, 60, .3, .15, -.4))
    p.mel(celesta, "G5:1.67 Bb5:.33 G5:2 | - Eb5:.67 G5:.33 F5:2 | Ab5:1.67 G5:.33 F5:2 | D5:3 - | G5:1.67 Bb5:.33 C6:2 | Bb5:3 - | Ab5:.67 G5:.33 F5 Eb5 D5 | Eb5:4", 16, 0, .32, .2); p.rendu('mercato', -21.5, 8000)
{'menu': menu, 'mercato': mercato, '1': lambda: match(1), '2': lambda: match(2), '3': lambda: match(3)}[sys.argv[1]]()

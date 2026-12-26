"""Tous les personnages d'Une-Deux : apparences, accessoires, gardiens spéciaux.
   blender -b -P outils/persos.py -- portraits id,id…   |   -- modeles id,id…   |   -- planche"""
import sys, os, math, random, json
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, ICI)
import lib3d as L
from lib3d import *
import bpy
pi = math.pi
L.POLICE = '/usr/share/fonts/julietaula-montserrat-fonts/Montserrat-ExtraBold.otf'
FIN = True   # maillage fin pour les portraits, léger pour le jeu
_cap, _sph = L.capsule, L.sphere
def capsule(a, b, r1, r2, m, parent=None, sub=3): return _cap(a, b, r1, r2, m, parent, sub if FIN else 2)
def sphere(r, loc, m, sc=(1, 1, 1), rot=(0, 0, 0), parent=None, sub=4): return _sph(r, loc, m, sc, rot, parent, sub if FIN else min(sub, 3 if r > .2 else 2))
L.capsule, L.sphere = capsule, sphere
P = ['#F6CDAE', '#E9B48C', '#D29A6C', '#B07548', '#8A5638', '#5E3A28']       # peaux
KIT = {'D': ('#2F6FE0', '#F4F1EA'), 'M': ('#F2AE2E', '#2A3560'), 'A': ('#E8503A', '#F4F1EA')}
C = dict(noir='#1B1716', brun='#4A2C1C', roux='#C2602A', blond='#E8B454', blanc='#EDE8DE', gris='#A9A7A3', rose='#F07CA8', bleu='#3C6FE0', vert='#3E9A5C')

def tore(R, r, loc, m, rot=(0, 0, 0), sc=(1, 1, 1), parent=None):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=28 if FIN else 16, minor_segments=8 if FIN else 5)
    o = bpy.context.object; o.data.materials.append(m); o.parent = parent; o.location = loc; o.rotation_euler = rot; o.scale = sc
    for p in o.data.polygons: p.use_smooth = True
    return o
def coiffure(k, col, H, T):
    m = mat(C.get(col, col), .85); V_ = lambda x, y, z: H+V((x, y, z)); cal = lambda: sphere(.3, V_(0, -.045, .055), m, (1.01, .97, .93), parent=T)
    if k in ('court', 'queue', 'chignon', 'tresses', 'long', 'carre', 'houppe', 'raie'): cal()
    if k == 'boule':
        for i in range(26):
            a = i*2.4; z = 1-1.25*i/26; q = math.sqrt(max(0, 1-z*z)); p = V((q*math.cos(a), q*math.sin(a), z))
            if not (p.y > .45 and p.z < .45): sphere(.115, H+p*.27+V((0, -.02, .03)), m, parent=T, sub=2)
    if k == 'grosse':
        sphere(.4, V_(0, -.1, .12), m, (1.05, .85, .95), parent=T)
    if k == 'queue': capsule(V_(0, -.3, .14), V_(-.12, -.62, .02), .1, .05, m, T)
    if k == 'chignon': sphere(.13, V_(0, -.1, .4), m, parent=T, sub=3)
    if k == 'tresses':
        for s in (-1, 1):
            for i in range(4): sphere(.075-.008*i, V_(s*(.3+.02*i), -.02, -.08-.11*i), m, parent=T, sub=2)
    if k == 'long':
        capsule(V_(0, -.16, .05), V_(0, -.2, -.38), .26, .2, m, T)
    if k == 'carre':
        for s in (-1, 1): capsule(V_(s*.23, -.04, .08), V_(s*.25, -.02, -.2), .12, .1, m, T)
        capsule(V_(0, -.2, .05), V_(0, -.18, -.2), .18, .16, m, T)
    if k == 'houppe':
        for i in range(4): sphere(.12-.012*i, V_(-.1+.07*i, .16+.02*i, .26+.05*i), m, parent=T, sub=2)
    if k == 'raie': capsule(V_(-.16, .16, .22), V_(.16, .2, .17), .1, .07, m, T)
    if k == 'crete':
        for i in range(6): a = -.5+i*.42; sphere(.095, V_(0, .26*math.cos(a+.4)-.02, .3*math.sin(a*.9+.9)+.1), m, parent=T, sub=2)
    if k == 'voile':
        sphere(.335, V_(0, -.055, .03), m, (1.02, .95, 1.04), parent=T); capsule(V_(0, -.05, -.14), V_(0, -.02, -.29), .24, .235, m, T)
        tore(.262, .045, V_(0, .115, .005), m, (pi/2, 0, 0), (1, 1.08, 1), T)
    if k == 'couronne':
        for s in (-1, 1): capsule(V_(s*.26, -.06, .02), V_(s*.2, -.2, -.02), .09, .09, m, T)
        capsule(V_(-.12, -.26, 0), V_(.12, -.26, 0), .1, .1, m, T)
def accessoire(k, H, T, J):
    V_ = lambda x, y, z: H+V((x, y, z)); k, _, c = k.partition(':'); n = mat('#1B1B22', .35, coat=.4); rh = V(J['rh']); lh = V(J['lh'])
    col = lambda d: mat(c or d, .6)
    if k == 'lunettes':
        for s in (-1, 1): tore(.088, .016, V_(s*.108, .272, 0), col('#1B1B22'), (pi/2, 0, 0), parent=T)
        capsule(V_(-.03, .29, .01), V_(.03, .29, .01), .012, .012, col('#1B1B22'), T, 2)
    if k == 'solaires':
        for s in (-1, 1): sphere(.095, V_(s*.108, .255, 0), n, (1.05, .35, .8), parent=T, sub=3)
        capsule(V_(-.05, .285, .03), V_(.05, .285, .03), .016, .016, n, T, 2)
    if k == 'moustache':
        for s in (-1, 1): capsule(V_(s*.02, .29, -.1), V_(s*.15, .25, -.07), .042, .012, col(C['brun']), T, 2)
    if k == 'barbe':
        for i in range(9): a = -1.25+i*.3125; sphere(.085, V_(.22*math.sin(a), .19*math.cos(a)+.02, -.17-.05*math.cos(a)), col(C['brun']), parent=T, sub=2)
    if k == 'bandeau': tore(.286, .032, V_(0, -.02, .1), col('#F4F1EA'), (-.12, 0, 0), (1.03, 1.0, 1.4), T)
    if k == 'casquette':
        m = col('#2F6FE0'); sphere(.312, V_(0, -.05, .11), m, (1.01, .96, .8), parent=T)
        poly([(.2*math.cos(a)*1.1, .22*math.sin(a)) for a in [i*pi/12 for i in range(13)]], m, .035, V_(0, .2, .155), (.12, 0, 0), parent=T)
    if k == 'beret': sphere(.31, V_(.05, -.06, .24), col('#B3312E'), (1.12, 1.05, .42), parent=T); sphere(.035, V_(.05, -.06, .38), col('#B3312E'), parent=T, sub=2)
    if k == 'bonnet':
        m = col('#E8503A'); sphere(.315, V_(0, -.03, .1), m, (1.01, .99, .95), parent=T); tore(.29, .055, V_(0, -.02, .09), mat('#F4F1EA', .9), (-.1, 0, 0), parent=T); sphere(.1, V_(0, -.05, .45), mat('#F4F1EA', .9), parent=T, sub=2)
    if k == 'toque':
        m = mat('#FFFDF6', .7); capsule(V_(0, -.02, .2), V_(0, -.05, .42), .255, .265, m, T)
        for i in range(7): sphere(.17, V_(.17*math.cos(i*.9), -.06+.17*math.sin(i*.9), .55), m, parent=T, sub=3)
        sphere(.24, V_(0, -.06, .62), m, parent=T)
    if k in ('hautdeforme', 'chapeau', 'paille', 'sorciere', 'shako'):
        m = col({'hautdeforme': '#22202B', 'chapeau': '#5A3A28', 'paille': '#E9C66B', 'sorciere': '#5B3A8C', 'shako': '#C93A34'}[k])
        if k != 'shako': cyl(.46 if k != 'hautdeforme' else .4, .46 if k != 'hautdeforme' else .4, .045, V_(0, -.02, .19), m, (-.1, 0, 0), T, bev=.015)
        if k == 'hautdeforme': cyl(.25, .29, .42, V_(0, -.05, .41), m, (-.1, 0, 0), T, bev=.02); cyl(.262, .268, .08, V_(0, -.03, .26), mat('#E8503A', .6), (-.1, 0, 0), T)
        if k in ('chapeau', 'paille'): cyl(.29, .22, .22, V_(0, -.04, .3), m, (-.1, 0, 0), T, bev=.05); cyl(.297, .285, .06, V_(0, -.03, .235), mat('#E8503A' if k == 'paille' else '#1B1B22', .6), (-.1, 0, 0), T)
        if k == 'sorciere': cyl(.29, .1, .34, V_(0, -.04, .36), m, (-.1, 0, 0), T); cyl(.1, .01, .26, V_(.03, -.1, .62), m, (-.35, .25, 0), T); cyl(.3, .275, .07, V_(0, -.03, .235), mat('#F2B63C', .5), (-.1, 0, 0), T)
        if k == 'shako': cyl(.28, .31, .36, V_(0, -.03, .35), m, (-.06, 0, 0), T, bev=.02); cyl(.29, .29, .05, V_(0, -.02, .19), mat('#F2C94C', .3, metal=.6), (-.06, 0, 0), T); capsule(V_(0, .16, .52), V_(0, .12, .82), .05, .09, mat('#FFFDF6', .9), T); poly([(.2*math.cos(a), .16*math.sin(a)) for a in [i*pi/12 for i in range(13)]], mat('#1B1B22', .3), .03, V_(0, .22, .13), (-.2, 0, 0), parent=T)
    if k == 'couronne':
        m = mat('#F7C843', .25, metal=.7); cyl(.25, .27, .13, V_(0, -.04, .28), m, (-.08, 0, 0), T)
        for i in range(7): a = i*2*pi/7; cyl(.07, .005, .16, V_(.24*math.cos(a), -.05+.24*math.sin(a), .4), m, (0, 0, 0), T, seg=12); sphere(.03, V_(.25*math.cos(a), -.05+.25*math.sin(a), .49), mat('#E8503A', .2, coat=1), parent=T, sub=2)
    if k == 'turban':
        m = col('#7B4BB8')
        for i, (z, r) in enumerate(((.12, .27), (.21, .25), (.29, .2))): tore(r, .075, V_(0, -.04, z), m, (-.12+.08*(i % 2), .1*(-1)**i, 0), parent=T)
        sphere(.2, V_(0, -.05, .3), m, parent=T); sphere(.055, V_(0, .26, .2), mat('#3FD0C0', .1, coat=1), parent=T, sub=3)
    if k == 'casque':
        m = col('#E8503A'); sphere(.36, V_(0, -.03, .05), m, (1, 1, 1.02), parent=T); 
        for s in (-1, 1): cyl(.1, .1, .1, V_(s*.36, -.02, .02), mat('#F4F1EA', .5), (0, pi/2, 0), T)
        cyl(.05, .005, .24, V_(0, -.06, .47), mat('#F2C94C', .5), parent=T); sphere(.25, V_(0, .14, -.02), mat('#9FE0F5', .08, coat=1, alpha=1), (1.08, .9, .62), parent=T)
    if k == 'cape':
        m = col('#C93A34'); bm = bmesh.new(); N = 10; G = {}
        for i in range(N+1):
            for j in range(9):
                u = i/N*2-1; v = j/8; G[i, j] = bm.verts.new((u*(.2+.34*v), -.2-.22*v-.05*math.cos(u*7)*v, 1.24-.98*v))
        for i in range(N):
            for j in range(8): bm.faces.new((G[i, j], G[i+1, j], G[i+1, j+1], G[i, j+1]))
        o = obj(bm2me(bm), m, parent=T, smooth=True); s = o.modifiers.new('s', 'SOLIDIFY'); s.thickness = .03
    if k == 'masque': sphere(.29, V_(0, .015, .02), col('#1B1B22'), (1.0, .99, .3), parent=T)
    if k == 'echarpe':
        a, b = (c.split('/')+['#F4F1EA'])[:2] if c else ('#2F6FE0', '#F4F1EA')
        tore(.2, .08, (0, .02, 1.27), mat(a, .9), (.15, 0, 0), parent=T)
        for i in range(4): boite((.15, .06, .12), (.1, .26, 1.14-.12*i), mat(a if i % 2 else b, .9), (.05, 0, 0), .02, T, 1)
    if k == 'foulard': capsule((-.14, .03, 1.27), (.14, .03, 1.27), .12, .12, col('#E8503A'), T); cyl(.09, .005, .2, (0, .2, 1.14), col('#E8503A'), (pi, 0, 0), T)
    if k == 'noeud':
        for s in (-1, 1): cyl(.075, .015, .13, (s*.07, .235, 1.18), col('#E8503A'), (0, -s*pi/2, 0), T)
        sphere(.035, (0, .25, 1.18), col('#E8503A'), parent=T, sub=2)
    if k == 'cravate': cyl(.025, .06, .3, (0, .25, 1.02), col('#C93A34'), (.06, 0, 0), T, seg=4)
    if k == 'brassard': tore(.105, .04, V((-.31, 0, 1.0)), col('#F7C843'), (0, .6, 0), (1, 1, 1.7), T)
    if k == 'sifflet':
        m = mat('#F7C843', .25, metal=.5); cyl(.065, .065, .07, (0, .29, .98), m, (0, pi/2, 0), T, bev=.01); boite((.06, .1, .045), (0, .36, 1.02), m, bev=.01, parent=T); tube([(-.14, .1, 1.24), (-.06, .24, 1.08), (0, .28, 1.03), (.06, .24, 1.08), (.14, .1, 1.24)], .012, mat('#E8503A', .7), T)
    if k == 'tablier': capsule((0, .06, .62), (0, .06, 1.0), .21, .2, mat('#FFFDF6', .8), T)
    if k == 'ballon': ballon(.2, rh+V((0, .12, .12)), parent=T, n=9 if FIN else 4)
    # objets en main droite
    if k == 'baguette': capsule(rh+V((-.05, .02, -.25)), rh+V((.1, .06, .55)), .065, .055, mat('#D99A4E', .8, bump=.3 if FIN else 0, bscale=20), T)
    if k == 'enveloppe': boite((.36, .03, .25), rh+V((.02, .1, .1)), mat('#FFFDF6', .7), (0, .15, .2), .01, T); cyl(.13, .01, .02, rh+V((.02, .125, .15)), mat('#E8503A', .7), (pi/2, 0, 0), T, seg=3)
    if k == 'craie': boite((.46, .03, .34), lh+V((-.05, .1, .1)), mat('#2C5E4A', .8), (0, -.1, -.2), .01, T); texte('1+1', .15, lh+V((-.05, .125, .1)), mat('#FFFDF6', .8), (pi/2, 0, pi-.2), .004, T, bev=.001)
    if k == 'livre': boite((.3, .07, .38), rh+V((.02, .09, .08)), col('#3E9A5C'), (0, .1, .2), .015, T); boite((.27, .055, .35), rh+V((.03, .1, .08)), mat('#FFFDF6', .9), (0, .1, .2), .005, T)
    if k == 'arrosoir':
        m = mat('#4FB6A8', .4, metal=.2); cyl(.15, .13, .24, rh+V((.05, .08, -.02)), m, parent=T, bev=.02); capsule(rh+V((.16, .1, 0)), rh+V((.4, .14, .2)), .03, .025, m, T); cyl(.07, .04, .04, rh+V((.42, .145, .22)), m, (0, 1.0, 0), T); tore(.11, .02, rh+V((.03, .08, .14)), m, (pi/2, 0, 0), parent=T)
    if k == 'ciseaux':
        m = mat('#DCE3EA', .2, metal=.9)
        for s in (-1, 1): capsule(rh+V((0, .06, .02)), rh+V((s*.08, .08, .42)), .03, .008, m, T); tore(.055, .017, rh+V((s*.06, .06, -.06)), mat('#E8503A', .5), (pi/2, 0, 0), parent=T)
    if k == 'piece': cyl(.17, .17, .045, rh+V((.02, .1, .14)), mat('#F7C843', .25, metal=.7), (pi/2-.1, 0, .2), T, bev=.012); cyl(.115, .115, .055, rh+V((.02, .1, .14)), mat('#E5A92B', .3, metal=.7), (pi/2-.1, 0, .2), T, bev=.01)
    if k == 'baton': capsule(rh, rh+V((.12, .12, .5)), .016, .01, mat('#FFFDF6', .5), T)
    if k == 'baguettemagique': capsule(rh+V((0, 0, -.05)), rh+V((.1, .1, .42)), .022, .022, mat('#1B1B22', .4), T); sphere(.035, rh+V((.1, .1, .45)), mat('#FFFDF6', .4), parent=T, sub=2); [sphere(.03, rh+V((.1+.16*math.cos(i*1.6), .12, .5+.14*math.sin(i*1.6))), mat('#FFE27A', .3, emit=2), parent=T, sub=2) for i in range(4)]
    if k == 'trompette':
        m = mat('#F7C843', .2, metal=.8); a = V((.1, .32, H.z-.13)); capsule(a, a+V((.1, .45, .02)), .025, .03, m, T); cyl(.16, .03, .16, a+V((.12, .55, .03)), m, (pi/2, 0, -.2), T)
    if k == 'cartonjaune': boite((.2, .025, .28), rh+V((.02, .06, .2)), mat('#FFD53D', .5), (0, .12, .1), .01, T)
    if k == 'boulecristal': sphere(.2, rh+V((-.1, .14, .16)), mat('#B7A6F5', .05, coat=1, emit=.35), parent=T); cyl(.13, .1, .07, rh+V((-.1, .14, -.03)), mat('#F2C94C', .3, metal=.6), parent=T)
    if k == 'croix': boite((.05, .02, .16), (-.1, .235, 1.06), mat('#E8503A', .5), bev=.005, parent=T); boite((.16, .02, .05), (-.1, .235, 1.06), mat('#E8503A', .5), bev=.005, parent=T)
    if k == 'cible':
        for i, (r, q) in enumerate(((.2, '#E8503A'), (.135, '#FFFDF6'), (.07, '#E8503A'))): cyl(r, r, .03+.012*i, rh+V((.02, .1, .15)), mat(q, .6), (pi/2, 0, .2), T)
    if k == 'album': boite((.38, .07, .3), rh+V((-.04, .12, .08)), mat('#7B4BB8', .5, coat=.3), (0, .1, .2), .015, T); [boite((.09, .02, .12), rh+V((-.13+.09*i, .162-.018*i, .08)), mat(q, .4), (0, .1, .2), .004, T, 1) for i, q in enumerate(('#2F6FE0', '#F2AE2E', '#E8503A'))]
    if k == 'taches':
        for s in (-1, 1):
            for x, z in ((.13, -.05), (.17, -.075), (.19, -.035)): sphere(.013, V_(s*x, .262-.35*(x-.1), z), mat('#C98A62', .8), (1, .5, 1), parent=T, sub=2)
    if k == 'joues':
        for s in (-1, 1):
            for i, q in enumerate(('#2F6FE0', '#FFFDF6', '#E8503A')): sphere(.035, V_(s*(.17+.018*i), .235-.012*i, -.07), mat(q, .7), (.6, .5, 1.3), parent=T, sub=2)
    if k == 'medaille': tube([(-.13, .12, 1.22), (0, .27, .98), (.13, .12, 1.22)], .018, mat('#2F6FE0', .7), T); cyl(.085, .085, .03, (0, .285, .92), mat('#F7C843', .25, metal=.7), (pi/2, 0, 0), T, bev=.008)

# ---------- tableau des apparences ----------
# id : peau, cheveux, coupe, maillot, short, accessoires, pose
J24 = [(4, 'noir', 'court', ['barbe:#1B1716']), (5, 'noir', 'tresses', []), (0, 'blond', 'houppe', []), (1, 'noir', 'carre', []), (4, 'noir', 'crete', []), (1, 'gris', 'chignon', ['lunettes']), (0, 'roux', 'court', ['barbe:#C2602A']), (3, 'noir', 'queue', ['bandeau:#F2B63C']),
       (2, 'noir', 'long', []), (0, 'roux', 'tresses', []), (5, 'noir', 'boule', []), (3, 'brun', 'boule', ['bandeau:#E8503A']), (1, 'brun', 'raie', ['lunettes']), (1, 'noir', 'chignon', []), (5, 'noir', 'crete', []), (1, 'rose', 'carre', []),
       (2, 'brun', 'houppe', []), (2, 'brun', 'queue', []), (5, 'blond', 'court', []), (0, 'blond', 'long', []), (0, 'brun', 'court', ['bandeau']), (4, 'noir', 'grosse', []), (3, 'noir', 'raie', ['barbe:#1B1716']), (1, 'bleu', 'queue', [])]
J24 += [(0, 'blanc', 'couronne', ['moustache:#EDE8DE']), (5, 'noir', 'queue', ['casquette:#F2B63C']), (2, '#35B5A2', 'voile', []), (0, 'roux', 'boule', ['taches']), (1, 'blond', 'carre', ['lunettes:#E8503A']), (0, 'gris', 'court', ['barbe:#A9A7A3']), (4, 'noir', 'tresses', ['lunettes:#FFF3C9']), (2, 'vert', 'crete', []),
        (0, 'blond', 'chignon', ['bandeau:#2F6FE0']), (4, 'noir', 'chauve', ['barbe:#1B1716']), (1, 'noir', 'raie', ['moustache:#1B1716']), (3, 'brun', 'long', ['bandeau:#3FD0C0']), (5, 'noir', 'chignon', ['solaires']), (0, 'roux', 'carre', ['bonnet:#3E9A5C']), (2, 'blanc', 'houppe', ['lunettes']), (4, '#8A5BD0', 'carre', [])]
PJ = {}
import re
_d = open(os.path.join(os.path.dirname(ICI), 'scripts/donnees.gd')).read(); _d = _d[_d.index('const PERSOS'):_d.index('const VISAGES')]
for v, l in re.findall(r'(\d+): \[(.+)\],\n', _d):       # la couleur du maillot suit le chiffre
    for nom, i in re.findall(r'\["([^"]+)", (\d+)\]', l):
        a = J24[int(i)]; k = KIT['D' if int(v) <= 3 else ('M' if int(v) <= 6 else 'A')]; PJ[f'j{int(i):02d}'] = dict(peau=a[0], chev=a[1], coupe=a[2], acc=a[3], maillot=k[0], short=k[1], num=int(v))
def R(id, peau, chev, coupe, maillot, short, acc, **k): PJ['r_'+id] = dict(peau=peau, chev=chev, coupe=coupe, maillot=maillot, short=short, acc=acc, **k)
W, N_ = '#F4F1EA', '#22253A'
R('supporter', 1, 'brun', 'court', '#2F6FE0', W, ['bonnet:#E8503A', 'echarpe', 'joues'], pose='joie'); R('prof', 3, 'noir', 'chignon', '#4FB6A8', N_, ['lunettes:#E8503A', 'craie'])
R('poete', 0, 'brun', 'long', '#8A6FC9', N_, ['beret', 'moustache', 'livre:#B3312E']); R('capitaine', 5, 'noir', 'court', '#2F6FE0', W, ['brassard', 'barbe:#1B1716', 'medaille'], pose='fier')
R('factrice', 4, 'noir', 'boule', '#F2C94C', '#2F4FA8', ['casquette:#2F4FA8', 'enveloppe']); R('jardinier', 1, 'gris', 'couronne', '#5FA85A', '#7A5A3A', ['paille', 'moustache:#A9A7A3', 'arrosoir'])
R('presidente', 2, 'brun', 'carre', '#2B2F55', '#2B2F55', ['cravate', 'lunettes:#F2C94C', 'medaille'], pose='fier'); R('coiffeur', 3, 'rose', 'houppe', '#F7F3EA', N_, ['ciseaux', 'moustache:#1B1716'])
R('radin', 0, 'gris', 'couronne', '#6B7A4C', N_, ['chapeau', 'piece', 'moustache:#A9A7A3']); R('mamie', 0, 'blanc', 'chignon', '#D77FB0', '#7A4A86', ['lunettes:#7A4A86', 'echarpe:#F2C94C/#F4F1EA'], pose='fier')
R('fusee', 1, 'brun', 'chauve', '#F4F1EA', '#E8503A', ['casque', 'echarpe:#F2C94C/#E8503A'], pose='joie'); R('boulanger', 1, 'brun', 'court', '#F7F3EA', '#5A7FB8', ['toque', 'moustache', 'baguette', 'foulard'])
R('metronome', 4, 'noir', 'raie', '#2B2F55', N_, ['noeud', 'lunettes', 'baton']); R('coach', 2, 'blond', 'queue', '#E8503A', N_, ['casquette:#2F6FE0', 'sifflet'], pose='fier')
R('jumelles', 3, 'noir', 'tresses', '#F2AE2E', '#2A3560', [], duo=True); R('dix', 4, 'noir', 'boule', '#F7C843', '#2F6FE0', ['couronne', 'ballon'], num=10)
R('sprinteuse', 5, 'noir', 'queue', '#35B5A2', '#17233F', ['bandeau:#F2C94C'], pose='course'); R('geant', 1, 'roux', 'long', '#5FA85A', '#5A3A28', ['barbe:#C2602A'], gros=1.22, pose='fier')
R('alpiniste', 2, 'brun', 'court', '#E8803A', '#3A4A7A', ['bonnet:#2F6FE0', 'solaires', 'echarpe:#4FB6A8/#F4F1EA']); R('fanfare', 0, 'roux', 'court', '#C93A34', '#F4F1EA', ['shako', 'trompette'], pose='joue')
R('arbitre', 3, 'noir', 'court', '#20222E', '#20222E', ['sifflet', 'cartonjaune'], pose='carton'); R('tireur', 5, 'noir', 'crete', '#E8503A', W, ['bandeau:#F4F1EA', 'cible'], pose='fier')
R('volant', 1, 'blond', 'court', '#5FC46A', N_, ['cape:#2F6FE0'], pose='vol', gants='#F4F1EA'); R('cheffe', 5, 'noir', 'grosse', '#20222E', '#20222E', ['noeud:#F4F1EA', 'baton'], pose='carton')
R('banquier', 0, 'gris', 'court', '#3A3F5C', '#3A3F5C', ['hautdeforme', 'moustache:#A9A7A3', 'cravate', 'piece']); R('collection', 2, 'roux', 'carre', '#8A6FC9', N_, ['lunettes:#4FB6A8', 'album'])
R('kine', 3, 'brun', 'queue', '#F7F3EA', '#4FB6A8', ['croix'], pose='fier'); R('voyante', 2, 'noir', 'long', '#7B4BB8', '#4A2C7A', ['turban', 'boulecristal', 'echarpe:#F2C94C/#E8503A'])
R('sauveur', 4, 'noir', 'houppe', '#2F6FE0', '#C93A34', ['cape', 'masque:#C93A34'], pose='joie'); R('buteuse', 1, 'roux', 'queue', '#E8503A', '#17233F', ['bandeau:#F2C94C', 'ballon', 'medaille'])
R('videur', 5, 'noir', 'chauve', '#20222E', '#20222E', ['solaires', 'cravate:#F4F1EA'], gros=1.12, pose='bras'); R('magicien', 2, 'noir', 'court', '#4A2C7A', '#20222E', ['hautdeforme', 'moustache:#1B1716', 'baguettemagique', 'cape:#7B4BB8', 'noeud'], pose='carton')
for k in ('chat', 'fantome', 'legende', 'boule'): PJ['r_'+k] = dict(special=k)
PJ['tacleur'] = dict(peau=2, chev='noir', coupe='court', maillot='#2A2148', short='#2A2148', acc=['bandeau:#E8503A'], pose='tacle')
for i, a in enumerate([(1, 'brun', 'court', '#8BC34A', ['casquette:#2F6FE0']), (4, 'noir', 'tresses', '#F08AB0', []), (0, 'roux', 'houppe', '#5AC8D8', ['moustache:#C2602A']), (3, 'noir', 'chignon', '#C9A0F0', ['bandeau:#F4F1EA'])]):
    PJ[f'g_{i}'] = dict(peau=a[0], chev=a[1], coupe=a[2], maillot=a[3], short='#2A2E45', acc=a[4], pose='gardien', gants='#F4F1EA')
for i, a in enumerate([(1, 'blond', 'court', ['bandeau:#F4F1EA'], 1.0), (4, 'noir', 'afro', [], 1.0), (2, 'noir', 'chauve', ['moustache:#1B1716'], 1.14)]):      # les adversaires : petit, moyen, costaud
    PJ[f'adv_{i}'] = dict(peau=a[0], chev=a[1], coupe=a[2], maillot='#3A2A5E', short='#20182F', acc=a[3], gros=a[4], pose='fier')
for k in ('mur', 'pieuvre', 'brume', 'robot', 'glacon', 'chat', 'sumo', 'miroir', 'astro'): PJ['b_'+k] = dict(special='b_'+k)
POSES = dict(
    normal=dict(le=(-.4, .06, .94), lh=(-.46, .24, 1.02), re=(.42, .08, .94), rh=(.46, .3, 1.06)),
    fier=dict(le=(-.44, .02, .92), lh=(-.24, .16, .72), re=(.44, .02, .92), rh=(.24, .16, .72)),
    joie=dict(le=(-.46, .06, 1.28), lh=(-.5, .1, 1.66), re=(.46, .06, 1.28), rh=(.5, .1, 1.66)),
    carton=dict(le=(-.42, 0, .92), lh=(-.26, .16, .74), re=(.48, .06, 1.22), rh=(.46, .14, 1.56)),
    bras=dict(le=(-.42, .1, .96), lh=(.12, .32, 1.0), re=(.42, .1, .96), rh=(-.12, .36, .94)),
    joue=dict(le=(-.36, .24, 1.12), lh=(.06, .42, 1.34), re=(.4, .28, 1.14), rh=(.18, .56, 1.36)),
    course=dict(hip=(0, 0, .7), chest=(0, .14, 1.08), head=(0, .2, 1.54), rk=(.13, .3, .5), rf=(.13, .16, .18), lk=(-.13, -.14, .42), lf=(-.13, -.5, .4), le=(-.4, .22, 1.02), lh=(-.34, .46, 1.18), re=(.4, -.12, .98), rh=(.46, -.3, .84)),
    vol=dict(le=(-.46, .1, 1.24), lh=(-.6, .18, 1.6), re=(.46, .1, 1.24), rh=(.6, .18, 1.6)),
    gardien=dict(hip=(0, 0, .58), lk=(-.28, .14, .36), rk=(.28, .14, .36), lf=(-.34, 0, .1), rf=(.34, 0, .1), chest=(0, .06, .98), head=(0, .12, 1.44), le=(-.5, .14, .92), re=(.5, .14, .92), lh=(-.76, .24, 1.12), rh=(.76, .24, 1.12)),
    tacle=dict(hip=(0, 0, .28), chest=(0, -.34, .52), head=(0, -.52, .92), rk=(.1, .42, .28), rf=(.1, .82, .14), lk=(-.2, .3, .2), lf=(-.1, -.02, .12), le=(-.36, -.52, .34), lh=(-.44, -.62, .1), re=(.42, -.2, .62), rh=(.6, 0, .74)),
    jeu=dict(le=(-.42, .04, .98), lh=(-.6, .16, .86), re=(.42, .04, .98), rh=(.6, .16, .86)))
BASE = dict(hip=(0, 0, .66), chest=(0, 0, 1.06), head=(0, .01, 1.52), lk=(-.13, .04, .38), rk=(.13, .04, .38), lf=(-.14, 0, .1), rf=(.14, 0, .1), le=(-.36, 0, .92), re=(.36, 0, .92), lh=(-.42, .1, .7), rh=(.42, .1, .7))
def sourire(H, T, m=None):
    m = m or mat('#7A2E22', .6); tube([V(H)+V((.075*math.sin(a), .268+.012*math.cos(a), -.085-.03*math.cos(a))) for a in [-1.2+i*.24 for i in range(11)]], .011, m, T)
def figure(id, loc=(0, 0, 0), jeu=False, dx=None):
    d = PJ[id]
    if 'special' in d: return special(d['special'], loc)
    po = dict(POSES['jeu' if jeu and d.get('pose') not in ('gardien', 'tacle') else d.get('pose', 'normal')]); J = dict(BASE, **po); H = V(J['head'])
    T = perso(loc, 0, d['maillot'], d['short'], P[d['peau']], None, d['maillot'], '#1B1B22' if d['maillot'] != '#20222E' else '#F4F1EA', pose=po, sc=d.get('gros', 1), gants=d.get('gants'), numero=None, num_col=d['short'])
    if d['coupe'] != 'chauve': coiffure(d['coupe'], d['chev'], H, T)
    if not {'masque', 'casque'} & {a.split(':')[0] for a in d['acc']} and 'trompette' not in d['acc']: sourire(H, T)
    for a in d['acc']: accessoire(a, H, T, J)
    if d.get('num') and id == 'r_dix': texte(str(d['num']), .26, (0, .238, .98), mat(d['short'], .6), (pi/2, 0, pi), .008, T, bev=.002)
    if d.get('duo'):
        T.parent.location.x = -.33; e = dict(d); e.pop('duo'); PJ['_t'] = e; U = figure('_t', (.33, -.12, 0)); T.parent.rotation_euler[2] = -.12; U.parent.rotation_euler[2] = .12
    return T
def yeux(T, H, r=.034, e=.1, y=.262, blanc=False):
    for s in (-1, 1):
        if blanc: sphere(r*2.1, V(H)+V((s*e, y-.01, 0)), mat('#FFFDF6', .2, coat=.8), (1, .5, 1), parent=T, sub=3)
        sphere(r, V(H)+V((s*e, y+(.03 if blanc else 0), 0)), mat('#17181C', .2), (1, .5, 1.35), parent=T, sub=2)
def chat(T, g='#4B4E5C', gant='#E8503A', z0=0):
    g, b = mat(g, .85), mat('#F6EFE3', .85)
    capsule((0, 0, .34), (0, .03, .82), .3, .22, g, T); sphere(.21, (0, .17, .5), b, (1, .72, 1.4), parent=T); sphere(.33, (0, .06, 1.26), g, (1.1, .95, .92), parent=T); sphere(.125, (0, .33, 1.16), b, (1.35, .7, .85), parent=T)
    sphere(.035, (0, .425, 1.2), mat('#E98A8A', .4), (1.2, .7, .8), parent=T, sub=2)
    for s in (-1, 1):
        capsule((s*.2, .04, 1.48), (s*.28, .02, 1.76), .11, .02, g, T); capsule((s*.2, .09, 1.49), (s*.26, .08, 1.69), .06, .012, mat('#E98A8A', .7), T)
        sphere(.08, (s*.14, .33, 1.31), mat('#F5D24A', .2, coat=.8), (1, .5, 1), parent=T, sub=3); sphere(.05, (s*.14, .364, 1.31), mat('#17181C', .2), (.55, .45, 1), parent=T, sub=2)
        capsule((s*.22, .06, .76), (s*.6, .16, 1.06), .09, .08, g, T); sphere(.16, (s*.67, .19, 1.14), mat(gant, .6), (1, .8, 1.1), parent=T, sub=3); capsule((s*.17, .02, .22), (s*.24, .12, .1), .13, .1, g, T)
        for q in (-.05, .02): tube([(s*.12, .4, 1.15+q), (s*.46, .36, 1.17+q*2.2)], .006, b, T)
    tube([(0, -.25, .2), (.2, -.45, .22), (.45, -.42, .5), (.42, -.4, .85), (.55, -.4, 1.0)], .06, g, T)
def special(k, loc):
    T = vide((0, 0, 0), parent=vide(loc)); G = '#F4F1EA'
    if k == 'chat': chat(T, '#23222C')
    if k == 'b_chat': chat(T)
    if k in ('fantome', 'b_brume'):
        m = mat('#DDF1FF', .35, emit=.25, alpha=1 if k == 'fantome' else .78); capsule((0, 0, .75), (0, 0, 1.4), .4, .36, m, T)
        for i in range(8): a = i*pi/4; capsule((.27*math.cos(a), .27*math.sin(a), .62), (.33*math.cos(a), .33*math.sin(a), .32+.09*(i % 2)), .16, .07, m, T)
        for s in (-1, 1): capsule((s*.32, .1, 1.1), (s*.62, .24, 1.28), .11, .09, m, T); sphere(.055, (s*.13, .335, 1.44), mat('#1B2450', .3), (1, .5, 1.5), parent=T, sub=3); (sphere(.15, (s*.7, .28, 1.34), mat('#8FB8FF', .5), parent=T, sub=3) if k != 'fantome' else 0)
        sphere(.05, (0, .355, 1.27), mat('#1B2450', .3), (1, .4, 1.3), parent=T, sub=3)
    if k == 'legende':
        PJ['_l'] = dict(peau=1, chev='noir', coupe='houppe', maillot='#F7C843', short='#F7C843', acc=['ballon', 'medaille'], pose='joie'); figure('_l'); o_ = mat('#F2B838', .22, metal=.85)
        for o in bpy.data.objects:
            if o.type in ('MESH', 'CURVE', 'FONT') and o.parent and not any(x and 'F4F1EA' in x.name for x in o.data.materials):
                for i in range(len(o.data.materials)): o.data.materials[i] = o_
        return T
    if k == 'boule':
        n = mat('#FFFFFF', .8, bump=.4 if FIN else 0, bscale=14); sphere(.44, (0, 0, .4), n, parent=T); sphere(.34, (0, 0, .95), n, parent=T); sphere(.27, (0, .02, 1.42), n, parent=T); yeux(T, (0, .0, 1.47), .032, .09, .27); cyl(.045, .003, .28, (0, .4, 1.4), mat('#F08A2E', .6), (-pi/2, 0, 0), T); sourire((0, .0, 1.42), T, mat('#17181C', .5))
        for z in (.84, .98, 1.1): sphere(.03, (0, .335-.02*abs(z-.95)*8, z), mat('#17181C', .4), parent=T, sub=2)
        for s in (-1, 1): tube([(s*.3, .02, 1.05), (s*.55, .08, 1.2), (s*.72, .1, 1.42)], .022, mat('#5A3A28', .9), T); tube([(s*.55, .08, 1.2), (s*.7, .1, 1.18)], .015, mat('#5A3A28', .9), T)
        accessoire('echarpe:#E8503A/#F4F1EA', V((0, .02, 1.42)), T, BASE); accessoire('hautdeforme', V((0, .02, 1.38)), T, BASE)
    if k == 'b_mur':
        for r in range(7):
            for x, w in (((-.6, .38), (-.2, .38), (.2, .38), (.6, .38)) if r % 2 == 0 else ((-.7, .18), (-.4, .38), (0, .38), (.4, .38), (.7, .18))):
                boite((w, .42, .22), (x, 0, .32+r*.235), mat(random.choice(('#C65A3E', '#B84E34', '#D06A4C')), .9), bev=.03, parent=T, seg=2)
        boite((1.5, .36, 1.6), (0, 0, 1.02), mat('#E8D9C4', .95), bev=.02, parent=T); yeux(T, (-.05, 0, 1.36), .05, .17, .23, True); boite((.36, .05, .06), (-.05, .235, 1.02), mat('#3A1A14', .7), bev=.02, parent=T)
        for s in (-1, 1): boite((.2, .06, .05), (-.05+s*.17, .26, 1.55), mat('#3A1A14', .7), (0, s*.3, 0), .015, T); capsule((s*.76, 0, 1.1), (s*1.02, .16, 1.16), .1, .09, mat('#B84E34', .9), T); sphere(.19, (s*1.1, .22, 1.24), mat(G, .6), parent=T, sub=3); boite((.34, .5, .2), (s*.32, .05, .1), mat('#3A3F5C', .7), bev=.06, parent=T)
    if k == 'b_pieuvre':
        m = mat('#E0559A', .45, coat=.4); v = mat('#F6A9CC', .5); sphere(.46, (0, 0, 1.3), m, (1, .95, 1.12), parent=T); capsule((0, 0, .7), (0, 0, 1.0), .3, .36, m, T); yeux(T, (0, .12, 1.28), .055, .17, .3, True); sourire((0, .17, 1.18), T); accessoire('bandeau:#F2C94C', V((0, .02, 1.52)), T, BASE)
        for i in range(8):
            a = i*pi/4+.39; up = math.sin(a) > -.2; s = 1 if math.cos(a) > 0 else -1; z = .55+.28*(i % 3)+(0.35 if i in (0, 3) else 0); e = V((s*(.62+.17*(i % 3)), .1+.12*math.sin(a), z+.25)); b0 = V((.24*math.cos(a), .22*math.sin(a), .62)); pts = [b0.lerp(e, t)+V((0, 0, -.32*math.sin(pi*t)*(1-t*.4))) for t in [j/7 for j in range(8)]]
            for j in range(7): capsule(pts[j], pts[j+1], .115-.01*j, .105-.01*j, m, T, 2)
            sphere(.125, e+V((0, .02, .06)), mat(G, .6), parent=T, sub=3)
    if k == 'b_robot':
        m, n = mat('#7FA6C9', .35, metal=.4), mat('#3A4A66', .4, metal=.3); boite((.72, .5, .66), (0, 0, .88), m, bev=.09, parent=T); boite((.62, .5, .46), (0, .02, 1.5), m, bev=.1, parent=T); cyl(.12, .12, .14, (0, 0, 1.25), n, parent=T); boite((.5, .06, .24), (0, .27, 1.52), mat('#17202E', .15, coat=1), bev=.05, parent=T)
        for s in (-1, 1): sphere(.055, (s*.12, .3, 1.53), mat('#6CF5D8', .3, emit=3), (1, .5, 1), parent=T, sub=3); capsule((s*.4, 0, 1.08), (s*.66, .12, .95), .08, .075, n, T); capsule((s*.66, .12, .95), (s*.78, .22, 1.18), .07, .07, n, T); boite((.26, .22, .28), (s*.82, .26, 1.34), mat('#F2AE2E', .5), bev=.06, parent=T); boite((.2, .26, .42), (s*.2, 0, .38), n, bev=.05, parent=T); boite((.28, .44, .16), (s*.2, .06, .1), mat('#F2AE2E', .5), bev=.05, parent=T)
        cyl(.015, .015, .26, (0, 0, 1.84), n, parent=T); sphere(.06, (0, 0, 1.99), mat('#E8503A', .3, emit=1.5), parent=T, sub=3); boite((.4, .04, .2), (0, .26, .92), n, bev=.02, parent=T); [boite((.07, .05, .07+.03*i), (-.12+.08*i, .285, .87+.015*i), mat(q, .4, emit=1), bev=.01, parent=T) for i, q in enumerate(('#6CF5D8', '#F2C94C', '#E8803A', '#E8503A'))]
    if k == 'b_glacon':
        m, b = mat('#EAF4FB', .95, bump=.7 if FIN else 0, bscale=10), mat('#8FB7D6', .7); capsule((0, 0, .62), (0, .04, 1.12), .42, .4, m, T); sphere(.36, (0, .1, 1.5), m, parent=T); sphere(.25, (0, .27, 1.46), b, (1, .6, .95), parent=T); yeux(T, (0, .16, 1.52), .035, .09, .27)
        for i in range(24): a = i*2.4; z = .4+.036*i; r = .44-.05*abs(z-.9); capsule((r*math.cos(a)*.9, r*math.sin(a)*.8, z), (r*1.2*math.cos(a), r*1.1*math.sin(a), z-.14), .1, .02, m, T, 2)
        for s in (-1, 1): capsule((s*.36, .04, 1.2), (s*.74, .16, 1.0), .15, .13, m, T); capsule((s*.74, .16, 1.0), (s*.92, .26, 1.24), .13, .11, m, T); sphere(.17, (s*.95, .28, 1.34), b, parent=T, sub=3); capsule((s*.2, 0, .3), (s*.24, .12, .12), .17, .15, m, T); cyl(.05, .005, .2, (s*.26, .02, 1.84), mat('#5A6B7A', .6), (0, s*.4, 0), T); cyl(.022, .002, .08, (s*.07, .43, 1.36), mat('#FFFDF6', .3), (pi, 0, 0), T)
        capsule((-.1, .4, 1.385), (.1, .4, 1.385), .018, .018, mat('#2A3B4E', .6), T)
    if k == 'b_sumo':
        p = mat(P[1], .5); sphere(.56, (0, .02, .86), p, (1.08, .95, .86), parent=T); sphere(.4, (0, .04, 1.24), p, (1.12, .85, .62), parent=T); sphere(.31, (0, .1, 1.64), p, (1.06, 1, .95), parent=T); yeux(T, (0, .1, 1.67), .03, .1, .29); sourire((0, .13, 1.62), T); coiffure('court', 'noir', V((0, .1, 1.66)), T); capsule((0, -.02, 1.98), (0, .14, 2.04), .07, .06, mat('#1B1716', .8), T)
        tore(.5, .1, (0, .02, .62), mat('#7B4BB8', .7), parent=T, sc=(1.06, .96, 1.1)); boite((.3, .08, .36), (0, .5, .46), mat('#7B4BB8', .7), (-.1, 0, 0), .03, T)
        for s in (-1, 1): capsule((s*.44, .04, 1.24), (s*.78, .2, 1.06), .16, .14, p, T); capsule((s*.78, .2, 1.06), (s*.86, .34, 1.32), .13, .11, p, T); sphere(.17, (s*.88, .36, 1.42), mat(G, .6), parent=T, sub=3); capsule((s*.28, .02, .44), (s*.38, .08, .14), .2, .17, p, T); sphere(.028, (s*.16, .5, 1.2), mat('#C98A62', .6), parent=T, sub=2)
    if k == 'b_miroir':
        PJ['_s'] = dict(peau=2, chev='vert', coupe='long', maillot='#5B3A8C', short='#3A2560', acc=['sorciere', 'lunettes:#F2C94C', 'cape:#3A2560'], pose='gardien', gants='#8BE05A'); figure('_s')
        cyl(.05, .003, .2, (0, .46, 1.38), mat(P[2], .5), (-pi/2-.2, 0, 0), T); return T
    if k == 'b_astro':
        PJ['_a'] = dict(peau=3, chev='noir', coupe='court', maillot='#F1F3F8', short='#F1F3F8', acc=[], pose='gardien', gants='#F2AE2E'); figure('_a'); H = V((0, .12, 1.44))
        tore(.33, .06, H+V((0, -.02, -.26)), mat('#F2AE2E', .4), parent=T); sphere(.44, H+V((0, .0, .04)), mat('#CFEFFF', .02, coat=1, alpha=.22), parent=T); boite((.5, .3, .56), (0, -.32, .98), mat('#C9CEDC', .5), bev=.08, parent=T); boite((.26, .05, .16), (0, .3, .98), mat('#3A4A66', .4), bev=.02, parent=T)
        for i, q in enumerate(('#E8503A', '#F2C94C', '#4FD08A')): sphere(.026, (-.07+.07*i, .335, 1.0), mat(q, .3, emit=2), parent=T, sub=2)
        tube([H+V((.3, -.2, .3)), H+V((.36, -.24, .56))], .014, mat('#8A90A4', .4), T); sphere(.045, H+V((.36, -.24, .6)), mat('#E8503A', .3, emit=2), parent=T, sub=2); return T
    return T

def neuf(): L._m.clear(); reset(); random.seed(3)
def tout():
    from mathutils import Vector as Q
    bpy.context.view_layer.update(); lo = Q((9, 9, 9)); hi = Q((-9, -9, -9)); dg = bpy.context.evaluated_depsgraph_get()
    for o in bpy.data.objects:
        if o.type in ('MESH', 'CURVE', 'FONT'):
            for c in o.evaluated_get(dg).bound_box:
                w = o.matrix_world @ Q(c); lo = Q(map(min, lo, w)); hi = Q(map(max, hi, w))
    return lo, hi
def portrait(id, dst):
    neuf(); figure(id); monde('#FFFFFF', .55); lo, hi = tout(); joueur = id[0] == 'j'
    haut = hi.z+.06; larg = (hi.x-lo.x)+.12; d = 7; an = {'r_fanfare': .8, 'r_buteuse': .3}.get(id, .3 if joueur else .22)
    if joueur: h = haut-.74
    elif id[:2] == 'b_' or 'special' in PJ[id]: h = max(haut-lo.z-.0, larg*440/360) if id != 'r_legende' else haut-.5
    else: h = max(haut-.66, larg*.8*440/360)
    cz = haut-h/2 if joueur or not (id[:2] == 'b_' or 'special' in PJ[id]) or id == 'r_legende' else (haut+lo.z)/2
    aire((2.6, 4.2, 4.4), (0, 0, 1.2), 300, 2.2, '#FFF3E0'); aire((-3.4, 3, 2.2), (0, 0, 1), 130, 2.5, '#DCEBFF'); aire((-1.5, -3.4, 3.6), (0, 0, 1.4), 260, 1.6, '#FFFFFF')
    camera((d*math.sin(an), d*math.cos(an), cz+.35), (0, 0, cz), 50, ortho=h*1.0)
    s = bpy.context.scene; s.render.film_transparent = True; s.render.image_settings.color_mode = 'RGBA'
    rendu(os.path.join(dst, id+'.png'), 360, 440, 20)
def rendu(f, w, h, ech):
    s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.samples = ech; s.cycles.use_denoising = True; s.cycles.max_bounces = 4; s.render.threads_mode = 'AUTO'
    s.render.resolution_x, s.render.resolution_y = w, h; s.view_settings.view_transform = 'Standard'; s.view_settings.exposure = -.12
    s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'; s.render.filepath = f; bpy.ops.render.render(write_still=True)
def fusion(objs, nom, pivot=(0, 0, 0)):
    """un seul objet, une surface par matière"""
    bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); bm = bmesh.new(); mats = []
    for o in objs:
        me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); me.transform(Matrix.Translation(-V(pivot)) @ o.matrix_world)
        if o.matrix_world.determinant() < 0: me.flip_normals()
        idx = []
        for m in (me.materials or [None]):
            if m not in mats: mats.append(m)
            idx.append(mats.index(m))
        n0 = len(bm.faces); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        for f in bm.faces[n0:]: f.material_index = idx[min(f.material_index, len(idx)-1)]
    me = bm2me(bm)
    for m in mats: me.materials.append(m)
    o = bpy.data.objects.new(nom, me); bpy.context.scene.collection.objects.link(o); o.location = pivot; return o
def exporte(objs, f):
    for o in bpy.data.objects: o.select_set(o in objs)
    bpy.ops.export_scene.gltf(filepath=f, export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_animations=False)
def modele(id, dst):
    global FIN; FIN = False; neuf(); figure(id, jeu=True); bpy.context.view_layer.update()
    ob = [o for o in bpy.data.objects if o.type in ('MESH', 'CURVE', 'FONT')]; jambe = []
    if id[0] == 'j':                                   # jambe droite séparée, pour frapper
        for o in ob:
            c = sum((o.matrix_world @ V(b) for b in o.bound_box), V())/8
            if c.x > .03 and c.z < .56 and abs(c.x) < .3: jambe.append(o)
    corps = fusion([o for o in ob if o not in jambe], 'corps'); l = [corps]
    if jambe: l.append(fusion(jambe, 'jambe', (.1, 0, .58)))
    exporte(l, os.path.join(dst, id+'.glb')); print('MODELE', id, sum(len(o.data.polygons) for o in l), flush=True)
if __name__ == '__main__':
    a = sys.argv[sys.argv.index('--')+1:]; RA = os.path.dirname(ICI); ids = [i for i in PJ if i[0] != '_' and not (a[0] == 'modeles' and i[:2] == 'r_') and not (a[0] == 'portraits' and i == 'tacleur')] if len(a) < 2 or a[1] == 'tous' else a[1].split(',')
    if len(a) > 2: k, n = map(int, a[2].split('/')); ids = ids[k::n]
    for i in ids:
        if a[0] == 'portraits': portrait(i, os.path.join(RA, 'assets/persos')); print('PORTRAIT', i, flush=True)
        else: modele(i, os.path.join(RA, 'assets/modeles'))

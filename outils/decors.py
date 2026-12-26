"""Ballon, but, titre et les huit décors autour de la table.  blender -b -P outils/decors.py -- nom"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import persos as Q
from persos import *
Q.FIN = False
PH = os.environ.get('POLYHAVEN', os.path.expanduser('~/Documents/jeu histoire/outils/polyhaven'))     # modèles Poly Haven (CC0) déjà téléchargés; DST = os.path.join(os.path.dirname(ICI), 'assets/modeles')
def haven(nom, loc, h, rz=0, garde=None, tris=5000):
    """modèle Poly Haven (CC0), allégé et mis à l'échelle"""
    d = f'{PH}/{nom}/{nom}.gltf'; av = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=d); ob = [o for o in bpy.data.objects if o not in av]; me = [o for o in ob if o.type == 'MESH']
    if garde is not None: 
        for o in me[:]:
            if me.index(o) not in garde and len(me) > max(garde): o.hide_render = True
        me = [m for i, m in enumerate(me) if i in garde]
    bpy.context.view_layer.update(); pts = [o.matrix_world @ V(c) for o in me for c in o.bound_box]; lo = [min(p[i] for p in pts) for i in range(3)]; hi = [max(p[i] for p in pts) for i in range(3)]; k = h/(hi[2]-lo[2])
    R = vide(loc, (0, 0, rz), k); C_ = vide((-(lo[0]+hi[0])/2, -(lo[1]+hi[1])/2, -lo[2]), parent=R)
    for o in ob:
        if o.parent is None and o is not R: o.parent = C_
    for o in me:
        n = len(o.data.polygons)
        if n > tris/len(me): q = o.modifiers.new('d', 'DECIMATE'); q.ratio = tris/len(me)/n
        for m in o.data.materials:
            for nd in m.node_tree.nodes:
                if nd.type == 'TEX_IMAGE' and nd.image and nd.image.size[0] > 512: nd.image.scale(512, 512)
    for o in ob:
        if o.type == 'MESH' and o not in me: bpy.data.objects.remove(o)
def arbre(x, y, h, c='#4FA25A', t='#8A5A3A'):
    capsule((x, y, 0), (x, y, h*.5), .1*h/2, .07*h/2, mat(t, .9)); [sphere(.36*h*s, (x+dx*h, y+dy*h, h*z), mat(c, .9), sub=3) for dx, dy, z, s in ((0, 0, .72, 1), (.2, -.05, .6, .7), (-.2, .02, .62, .72))]
def sapin(x, y, h, c='#2F7F62', neige=False):
    cyl(.07*h, .06*h, .25*h, (x, y, .12*h), mat('#7A4E34', .9), seg=10)
    for i in range(4): r = .3*h*(1-i*.2); z = h*(.32+i*.18); cyl(r, r*.25, .28*h, (x, y, z), mat(c, .9), seg=14); (cyl(r*.62, r*.1, .13*h, (x, y, z+.085*h), mat('#FFFFFF', .8), seg=14) if neige else 0)
def maison(x, y, w, h, mur, toit, d=1.6):
    boite((w, d, h), (x, y, h/2), mat(mur, .9), bev=.03, seg=1); poly([(-w/2-.12, 0), (w/2+.12, 0), (0, w*.45)], mat(toit, .8), d+.24, (x, y+d/2+.12, h), (pi/2, 0, 0))
    boite((.34, .05, .62), (x, y-d/2-.01, .31), mat('#6B4030', .8), bev=.01, seg=1)
    for s in (-1, 1): boite((.3, .05, .32), (x+s*w*.3, y-d/2-.01, h*.62), mat('#FFE9A8', .4, emit=.4), bev=.01, seg=1)
def immeuble(x, y, w, h, c, d=1.6, lum=.45):
    boite((w, d, h), (x, y, h/2), mat(c, .9), bev=.03, seg=1); boite((w+.1, d+.1, .1), (x, y, h), mat('#F4E6D8', .8), bev=.01, seg=1); n = max(2, int(w/.45))
    for r in range(int(h/.55)-1):
        for i in range(n): boite((.22, .04, .3), (x-w/2+w*(i+.5)/n, y-d/2-.01, .5+r*.55), mat('#FFE08A', .4, emit=.9) if random.random() < lum else mat('#35406B', .3), bev=0)
def rocher(x, y, r, c='#6B5B6E', s=(1, .8, .7)):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r)
    for v in bm.verts: v.co *= random.uniform(.82, 1.12)
    obj(bm2me(bm), mat(c, .95), (x, y, r*.35), (0, 0, random.random()*6), s)
def d0():
    boite((13, 1.4, 3.1), (-2, 8.4, 1.55), mat('#F6D77A', .9), bev=.05); boite((13.4, 1.8, .22), (-2, 8.4, 3.15), mat('#D9643F', .8), bev=.04)
    for i in range(8): boite((.95, .06, 1.0), (-7.2+i*1.5, 7.68, 1.9), mat('#8FD3E8', .2, coat=.8), bev=.03); boite((1.1, .05, .1), (-7.2+i*1.5, 7.64, 1.34), mat('#FFFDF6', .7), bev=.01)
    boite((1.2, .08, 1.9), (5.6, 7.7, .95), mat('#3C8FD0', .7), bev=.03); cyl(.42, .42, .08, (5.6, 7.66, 2.5), mat('#FFFDF6', .5), (pi/2, 0, 0)); boite((.03, .03, .26), (5.6, 7.6, 2.6), mat('#22253A')); boite((.2, .03, .03), (5.68, 7.6, 2.5), mat('#22253A'))
    arbre(8.6, 6.6, 3.4); arbre(-9.6, 6.4, 3.8, '#6BB04E'); arbre(11.3, 5.2, 2.7, '#6BB04E')
    haven('SchoolDesk_01', (-6.6, 5.4, 0), 1.05, .4); haven('SchoolDesk_01', (-4.6, 5.8, 0), 1.05, -.2)
    for i, c in enumerate(('#E8503A', '#F2AE2E', '#4FB06A', '#2F6FE0', '#8A6FC9')): capsule((1.2+i*.42, 5.4, 0), (1.2+i*.42, 5.4, .75), .14, .14, mat(c, .6)); cyl(.14, .01, .22, (1.2+i*.42, 5.4, .95), mat('#F6D9B0', .8))
def d1():
    maison(-7.4, 7, 2.6, 2.0, '#FBF1DC', '#C9553B'); maison(-3.9, 8, 2.2, 2.4, '#F4D9B0', '#B5452F'); maison(3.6, 7.6, 2.4, 2.1, '#FFFDF6', '#C9553B'); maison(7.6, 7, 2.8, 1.9, '#F6E3C0', '#8A4A6B')
    boite((1.3, 1.3, 3.6), (.2, 8.6, 1.8), mat('#EADFC8', .9), bev=.04); cyl(1.05, .02, 1.7, (.2, 8.6, 4.4), mat('#5A6FA8', .7), (0, 0, pi/4), seg=4); cyl(.3, .3, .08, (.2, 7.92, 2.9), mat('#FFFDF6', .5), (pi/2, 0, 0))
    for x, y, h in ((-10, 5.6, 3.2), (-5.7, 5.6, 2.0), (1.9, 6.4, 2.4), (5.6, 5.7, 1.9), (10.6, 5.6, 3.4)): arbre(x, y, h, random.choice(('#4FA25A', '#6BB04E', '#86BF4F')))
    for x in (-2.2, -1.0): cyl(.42, .42, .7, (x, 5.6, .42), mat('#E9C25A', .95), (0, pi/2, .3), bev=.05)
    for i in range(24): boite((.12, .06, .55), (-11.5+i*1.0, 4.85, .28), mat('#FFFDF6', .8), bev=.02, seg=1)
    for z in (.2, .4): boite((23.4, .05, .07), (0, 4.88, z), mat('#FFFDF6', .8), bev=.01, seg=1)
def d2():
    plan(70, 16, (0, 15.2, .02), mat('#35A8CF', .12, coat=1)); plan(70, .7, (0, 7.0, .03), mat('#E9FBFF', .5)); plan(70, .3, (0, 8.4, .035), mat('#9FE3F2', .4)); plan(70, .2, (0, 10.4, .035), mat('#7FD3E8', .4))
    def parasol(x, y, c1, c2, h=2.1):
        tube([(x, y, 0), (x+.12, y, h)], .035, mat('#FFFDF6', .5))
        for i in range(10): a0 = i*pi/5; pts = [(0, 0, 0)]+[(1.15*math.cos(a0+j*pi/15), 1.15*math.sin(a0+j*pi/15), -.5) for j in range(4)]; bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts]; [bm.faces.new((vs[0], vs[j], vs[j+1])) for j in (1, 2, 3)]; o = obj(bm2me(bm), mat(c1 if i % 2 else c2, .7), (x+.12, y, h+.1)); o.modifiers.new('s', 'SOLIDIFY').thickness = .04
    def palmier(x, y, h):
        pts = [V((x+.5*(i/8)**2, y, h*i/8)) for i in range(9)]; [capsule(pts[i], pts[i+1], .15-.008*i, .14-.008*i, mat('#A8744A', .9), sub=2) for i in range(8)]
        for i in range(8): a = i*pi/4; q = [pts[-1]+V((math.cos(a)*1.5*t, math.sin(a)*1.5*t, .5*math.sin(t*2.6)-.55*t*t)) for t in (0, .33, .66, 1)]; [capsule(q[j], q[j+1], (.09, .15, .13)[j], (.15, .13, .03)[j], mat('#3F9E57', .8), sub=2) for j in range(3)]
    parasol(-6.5, 5.8, '#E8503A', '#FFFDF6'); parasol(3.4, 6.2, '#2F6FE0', '#FFFDF6', 1.9); palmier(-9.8, 5.8, 3.6); palmier(9.6, 6.0, 4.0); palmier(7.8, 6.8, 3.0)
    for x, c in ((-4.4, '#4FB6A8'), (1.5, '#F08AB0')): boite((.9, 1.7, .05), (x, 5.7, .04), mat(c, .9), (0, 0, .2), .02, seg=1); boite((.9, .22, .055), (x, 5.7, .045), mat('#FFFDF6', .9), (0, 0, .2), .01, seg=1)
    for x, y, r, h in ((-1.6, 5.8, .5, .6), (-.8, 6.0, .3, .9), (-2.3, 6.1, .3, .8)): cyl(r, r*.85, h, (x, y, h/2), mat('#E6B968', .95), seg=16); cyl(r*.7, 0, .4, (x, y, h+.2), mat('#DCA94F', .95), seg=16)
    haven('rubber_duck_toy', (5.5, 8.7, 0), 1.3, 2.6); boite((2.4, .9, .5), (-3.5, 12, .3), mat('#FFFDF6', .5), bev=.2); tube([(-3.5, 12, .4), (-3.5, 12, 3)], .05, mat('#8A5A3A')); poly([(0, 0), (1.4, 0), (0, 2.2)], mat('#E8503A', .7), .04, (-3.4, 12, .8), (pi/2, 0, 0))
def d3():
    for x, w, h, c in ((-9.4, 2.4, 4.4, '#C65A6E'), (-6.7, 2.2, 5.6, '#F2B277'), (-4.2, 2.0, 3.8, '#4F6FB8'), (-1.9, 2.0, 5.2, '#8A5BA8'), (.6, 2.2, 4.2, '#E8806A'), (3.1, 2.0, 6.0, '#3F8F9A'), (5.5, 2.2, 4.6, '#D9A04F'), (8.1, 2.4, 5.4, '#B2506A'), (10.8, 2.2, 4.0, '#5A62A8')): immeuble(x, 8.2+random.random()*.6, w, h, c)
    for x in (-7.6, -.2, 7.0): haven('street_lamp_01', (x, 5.8, 0), 3.0, pi)
    for x in (-4.6, 3.3): haven('concrete_road_barrier', (x, 5.6, 0), .7, 0)
    boite((1.8, .8, .5), (-10.3, 5.9, .42), mat('#F2C94C', .3, coat=.8), bev=.12); boite((1.0, .72, .42), (-10.3, 5.9, .84), mat('#2B3350', .2, coat=1), bev=.12); [cyl(.2, .2, .84, (-10.3+s*.55, 5.9, .2), mat('#1B1B22', .8), (pi/2, 0, 0), seg=16) for s in (-1, 1)]; arbre(9.6, 5.6, 2.2)
def d4():
    for x, y, r, h in ((-9, 13, 4.6, 7), (-3, 15, 5.4, 9), (4, 14, 5, 7.6), (10.5, 13, 4.4, 6.4)): cyl(r, .1, h, (x, y, h/2), mat('#7F95B8', .95), (0, 0, random.random()), seg=7); cyl(r*.44, .08, h*.42, (x, y, h*.795), mat('#FFFFFF', .8), (0, 0, .3), seg=7)
    for x, y, h in ((-10.4, 5.8, 3.2), (-8.6, 6.6, 2.5), (-6.5, 5.6, 2.0), (-3.8, 7.4, 2.8), (3.2, 7.2, 2.6), (6.3, 5.6, 2.1), (8.8, 6.4, 3.0), (10.8, 5.6, 2.4)): sapin(x, y, h, neige=True)
    maison(-.4, 7.2, 3.0, 1.7, '#A8693F', '#F7FBFF'); rocher(-5.2, 5.4, .55, '#8E9BB0'); rocher(4.7, 5.5, .7, '#8E9BB0'); PJ_ = Q.figure('r_boule'); PJ_.parent.location = (1.9, 5.5, 0); PJ_.parent.rotation_euler[2] = pi-.2
    haven('rock_moss_set_01', (8.0, 5.2, 0), .7, 1, garde=[0])
def d5():
    for r in range(6):
        boite((25, .9, .5), (0, 6.6+r*.9, .4+r*.5), mat('#26306E', .9), bev=.01, seg=1)
        for i in range(34):
            if random.random() < .78: x = -11.8+i*.72; c = random.choice(('#E8503A', '#F2AE2E', '#4FB6A8', '#F4F1EA', '#8A6FC9', '#2F6FE0')); capsule((x, 6.5+r*.9, .7+r*.5), (x, 6.5+r*.9, 1.0+r*.5), .16, .15, mat(c, .8), sub=2); sphere(.15, (x, 6.5+r*.9, 1.26+r*.5), mat(random.choice(P), .7), sub=2)
    for x in (-10.8, 10.8):
        for s in (-.2, .2): tube([(x+s, 6, 0), (x+s*.6, 6, 6)], .06, mat('#8FA0D0', .5))
        boite((2.2, .18, 1.4), (x, 5.95, 6.4), mat('#54639F', .6), (-.25, 0, 0), .05, seg=1); [sphere(.19, (x-.8+i*.53, 5.8-.08*j, 6.0+j*.42), mat('#FFF7D8', .3, emit=6), (1, .4, 1), sub=2) for i in range(4) for j in range(3)]
    boite((25, .12, .7), (0, 5.4, .35), mat('#F2B63C', .6), bev=.02, seg=1); haven('flood_lights', (-9.2, 5.0, 0), 1.3, 2.6)
def d6():
    tour([(4.6, 0), (3.4, 1.7), (2.3, 3.6), (1.5, 5.0), (1.25, 5.2), (1.0, 4.7), (0, 4.6)], mat('#4B2A3A', .95), (-2.5, 13, 0), seg=18); cyl(1.05, 1.05, .1, (-2.5, 13, 4.75), mat('#FF8A2E', .5, emit=4), seg=18)
    for k, dx in enumerate((-.5, .4, 1.2)): pts = [V((-2.5+dx*(1+t*1.6)+.15*math.sin(t*9+k), 13-1.15-3.15*t, 5.1-4.9*t**.85)) for t in [i/12 for i in range(13)]]; tube(pts, .16, mat('#FF7A22', .5, emit=3.2))
    for i in range(6): sphere(.5+.18*i, (-2.5+.35*i, 13.4, 5.8+.75*i), mat('#6B4256', 1), sub=3)
    for x, y, r in ((-10, 6, 1.3), (-7.6, 5.6, .7), (-5.4, 6.4, 1.0), (3.4, 6, 1.0), (5.8, 5.5, .6), (8, 6.4, 1.4), (10.8, 5.6, .9), (1.4, 7.4, .8)): rocher(x, y, r, random.choice(('#5B3346', '#6B3F4C', '#4A2B3C')))
    poly([(-6, 0), (-3, .5), (1, .1), (5, .6), (9, 0), (9.4, .8), (5, 1.4), (1, .9), (-3, 1.3), (-6.4, .8)], mat('#FF8A2E', .4, emit=3), .03, (-1, 5.0, .0)); haven('rock_moss_set_01', (-3.4, 5.6, 0), .8, 2, garde=[1])
def d7():
    for x, y, r in ((-8.6, 6.6, 1.3), (-4.2, 8, 1.7), (1.4, 6.4, .9), (6.0, 8, 1.6), (10, 6.2, 1.1)): tore(r, .24*r**.6, (x, y, 0), mat('#A49CC9', .95), sc=(1, 1, .9)); cyl(r, r, .04, (x, y, .02), mat('#6F689A', .95), seg=24)
    sphere(2.6, (-7.4, 18, 8.4), mat('#2F7FD0', .5), sub=4); [sphere(1.0*s, (-7.4+a*2.1, 18-2.0*b, 8.4+c), mat('#4FAE6A', .8), (1, .45, .8), sub=3) for a, b, c, s in ((-.3, .95, .6, 1), (.5, .9, -.5, .9), (-.7, .75, -1.0, .6), (.35, .8, 1.5, .6))]
    f = (3.6, 7.2); capsule((*f, .9), (*f, 2.7), .55, .5, mat('#F4F1EA', .3, coat=.6)); cyl(.5, .02, 1.0, (*f, 3.6), mat('#E8503A', .4)); cyl(.2, .2, .1, (f[0], f[1]-.52, 2.4), mat('#8FD3E8', .1, coat=1), (pi/2, 0, 0)); tore(.21, .05, (f[0], f[1]-.53, 2.4), mat('#F2AE2E', .4), (pi/2, 0, 0))
    for i in range(4): a = i*pi/2+.5; boite((.7, .1, .9), (f[0]+.6*math.cos(a), f[1]+.6*math.sin(a), .5), mat('#E8503A', .4), (0, 0, a), .04, seg=1)
    tube([(-1.4, 5.8, 0), (-1.4, 5.8, 2.2)], .04, mat('#F4F1EA', .4)); boite((1.2, .04, .7), (-.78, 5.8, 1.85), mat('#F2AE2E', .7), bev=.01, seg=1); ballon(.2, (-.78, 5.75, 1.85), n=3)
    for x, y, r in ((-11, 5.4, .7), (-6.4, 5.4, .45), (8.2, 5.4, .6)): rocher(x, y, r, '#8F87B5')
def but_():
    but((0, 0, 0), 0, 4.2, 2.05, 1.3, mat('#FFFDF6', .3), mat('#F1F1EC', .7), .075, .3)
def titre():
    neuf(); Q.FIN = True; monde('#FFFFFF', .6); cols = ['#2F6FE0', '#F2AE2E', '#E8503A']; x = 0; lettres = []
    for i, c in enumerate('UNE-DEUX'):
        o = texte(c, 1.6, (0, 0, 0), mat('#FFFBF0', .35, coat=.5), (pi/2, 0, 0), .16, align='LEFT', bev=.03); bpy.context.view_layer.update(); w = o.dimensions.x; o.location = (x, 0, .09*math.sin(i*1.7)); o.rotation_euler = (pi/2, .05*math.sin(i*2.3), 0)
        q = texte(c, 1.6, (x, .28, .09*math.sin(i*1.7)), mat(cols[i % 3], .4), (pi/2, .05*math.sin(i*2.3), 0), .16, align='LEFT', bev=.075); x += w+.1
    ballon(.36, (x+.28, -.1, .75), n=9); aire((x/2-3, -7, 5), (x/2, 0, 0), 700, 3, '#FFF3E0'); aire((x/2+5, -4, 1), (x/2, 0, 0), 200, 3, '#CFE4FF')
    camera((x/2+.25, -14, 1.6), (x/2+.25, 0, .12), 50, ortho=x+1.3); s = bpy.context.scene; s.render.film_transparent = True
    Q.rendu(os.path.join(os.path.dirname(ICI), 'assets/titre.png'), 1400, 420, 48)
for n in sys.argv[sys.argv.index('--')+1:]:
    if n == 'titre': titre(); continue
    neuf(); Q.FIN = False
    if n == 'ballon': ballon(1, (0, 0, 0), (0, 0, 0), n=6)
    elif n == 'but': but_()
    else: globals()['d'+n]()
    bpy.context.view_layer.update(); o = fusion([o for o in bpy.data.objects if o.type in ('MESH', 'CURVE', 'FONT') and not o.hide_render], n)
    exporte([o], f"{DST}/{'decor_' if n.isdigit() else ''}{n}.glb"); print('DECOR', n, len(o.data.polygons), len(o.data.materials), flush=True)

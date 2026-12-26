import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler
V = Vector
POLICE = None

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def lin(h):
    h = h.lstrip('#')
    c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c]

_m = {}
def mat(hexa, rough=.55, emit=0, metal=0, alpha=1, coat=0, bump=0, bscale=60, sss=0):
    k = (hexa, rough, emit, metal, alpha, coat, bump, bscale, sss)
    if k in _m:
        try:
            _m[k].name; return _m[k]
        except ReferenceError: pass
    m = bpy.data.materials.new('m')
    m.use_nodes = True
    nt = m.node_tree
    b = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if b is None:
        b = nt.nodes.new('ShaderNodeBsdfPrincipled')
        o = nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(b.outputs[0], o.inputs[0])
    c = lin(hexa)
    b.inputs['Base Color'].default_value = (*c, 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    b.inputs['Alpha'].default_value = alpha
    b.inputs['Coat Weight'].default_value = coat
    if sss:
        b.inputs['Subsurface Weight'].default_value = sss
        b.inputs['Subsurface Scale'].default_value = .05
    if emit:
        b.inputs['Emission Color'].default_value = (*c, 1)
        b.inputs['Emission Strength'].default_value = emit
    if bump:
        t = nt.nodes.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = bscale
        t.inputs['Detail'].default_value = 6
        tc = nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(tc.outputs['Object'], t.inputs['Vector'])
        u = nt.nodes.new('ShaderNodeBump'); u.inputs['Strength'].default_value = bump
        u.inputs['Distance'].default_value = .02
        nt.links.new(t.outputs[0], u.inputs['Height']); nt.links.new(u.outputs[0], b.inputs['Normal'])
    _m[k] = m
    return m

def degrade(stops, force=1.0):
    """fond lumineux : dégradé vertical (coordonnée générée Y du plan)"""
    m = bpy.data.materials.new('deg'); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    o = nt.nodes.new('ShaderNodeOutputMaterial'); e = nt.nodes.new('ShaderNodeEmission')
    r = nt.nodes.new('ShaderNodeValToRGB'); s = nt.nodes.new('ShaderNodeSeparateXYZ')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    nt.links.new(tc.outputs['Generated'], s.inputs[0]); nt.links.new(s.outputs[1], r.inputs[0])
    nt.links.new(r.outputs[0], e.inputs[0]); nt.links.new(e.outputs[0], o.inputs[0])
    e.inputs[1].default_value = force
    el = r.color_ramp.elements
    while len(el) < len(stops): el.new(.5)
    for i, (p, h) in enumerate(stops):
        el[i].position = p; el[i].color = (*lin(h), 1)
    return m

def obj(me, m=None, loc=(0, 0, 0), rot=(0, 0, 0), sc=(1, 1, 1), parent=None, smooth=False):
    o = bpy.data.objects.new('o', me)
    bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = rot
    o.scale = sc if not isinstance(sc, (int, float)) else (sc,)*3
    if m: me.materials.append(m)
    if smooth:
        for p in me.polygons: p.use_smooth = True
    if parent: o.parent = parent
    return o

def vide(loc=(0, 0, 0), rot=(0, 0, 0), sc=1, parent=None):
    o = bpy.data.objects.new('v', None)
    bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = rot; o.scale = (sc,)*3
    if parent: o.parent = parent
    return o

def bm2me(bm):
    me = bpy.data.meshes.new('me'); bm.to_mesh(me); bm.free(); return me

def boite(size, loc, m, rot=(0, 0, 0), bev=.03, parent=None, seg=3):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    if bev:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bev, min(size)*.49), segments=seg, profile=.5, affect='EDGES')
    return obj(bm2me(bm), m, loc, rot, parent=parent)

def sphere(r, loc, m, sc=(1, 1, 1), rot=(0, 0, 0), parent=None, sub=4):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    return obj(bm2me(bm), m, loc, rot, sc, parent, True)

def cyl(r1, r2, h, loc, m, rot=(0, 0, 0), parent=None, seg=48, bev=0):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r1, radius2=r2, depth=h)
    if bev:
        ed = [e for e in bm.edges if len(e.link_faces) == 2 and any(len(f.verts) > 4 for f in e.link_faces)]
        bmesh.ops.bevel(bm, geom=ed, offset=bev, segments=3, profile=.5, affect='EDGES')
    o = obj(bm2me(bm), m, loc, rot, parent=parent)
    for p in o.data.polygons: p.use_smooth = len(p.vertices) == 4
    return o

def capsule(p1, p2, r1, r2, m, parent=None, sub=3):
    p1, p2 = V(p1), V(p2)
    bm = bmesh.new()
    for p, r in ((p1, r1), (p2, r2)):
        res = bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
        bmesh.ops.translate(bm, vec=p, verts=res['verts'])
    bmesh.ops.delete(bm, geom=bm.faces[:], context='FACES_ONLY')
    bmesh.ops.delete(bm, geom=bm.edges[:], context='EDGES') if False else None
    src = [v.co.copy() for v in bm.verts]; bm.free()
    bm = bmesh.new()
    vs = [bm.verts.new(c) for c in src]
    res = bmesh.ops.convex_hull(bm, input=vs)
    junk = [g for g in res['geom_interior']+res['geom_unused'] if isinstance(g, bmesh.types.BMVert) and g.is_valid]
    bmesh.ops.delete(bm, geom=list(set(junk)), context='VERTS')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj(bm2me(bm), m, parent=parent, smooth=True)

def tour(profil, m, loc=(0, 0, 0), rot=(0, 0, 0), sc=1, seg=72, parent=None):
    bm = bmesh.new()
    vs = [bm.verts.new((r, 0, z)) for r, z in profil]
    es = [bm.edges.new((a, b)) for a, b in zip(vs, vs[1:])]
    bmesh.ops.spin(bm, geom=vs+es, cent=(0, 0, 0), axis=(0, 0, 1), dvec=(0, 0, 0), angle=2*math.pi, steps=seg)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj(bm2me(bm), m, loc, rot, sc, parent, True)

def poly(pts, m, ep=.02, loc=(0, 0, 0), rot=(0, 0, 0), sc=1, parent=None, bev=0):
    """polygone plan XY épaissi"""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, 0)) for x, y in pts])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    bmesh.ops.translate(bm, vec=(0, 0, ep), verts=[g for g in r['geom'] if isinstance(g, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bev: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=2, affect='EDGES', profile=.5)
    return obj(bm2me(bm), m, loc, rot, sc, parent)

def plan(w, h, loc, m, rot=(0, 0, 0), parent=None):
    bm = bmesh.new()
    bm.faces.new([bm.verts.new((x*w/2, y*h/2, 0)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return obj(bm2me(bm), m, loc, rot, parent=parent)

def arc(r, w, m, loc=(0, 0, 0), a0=0, a1=2*math.pi, n=96, parent=None, rot=(0, 0, 0)):
    bm = bmesh.new(); prev = None
    for i in range(n+1):
        a = a0+(a1-a0)*i/n; c, s = math.cos(a), math.sin(a)
        cur = (bm.verts.new(((r-w/2)*c, (r-w/2)*s, 0)), bm.verts.new(((r+w/2)*c, (r+w/2)*s, 0)))
        if prev: bm.faces.new((prev[0], prev[1], cur[1], cur[0]))
        prev = cur
    return obj(bm2me(bm), m, loc, rot, parent=parent)

def tube(pts, r, m, parent=None, ferme=False):
    cu = bpy.data.curves.new('c', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = 3
    s = cu.splines.new('POLY'); s.points.add(len(pts)-1); s.use_cyclic_u = ferme
    for p, q in zip(s.points, pts): p.co = (*q, 1)
    o = bpy.data.objects.new('t', cu); bpy.context.scene.collection.objects.link(o)
    cu.materials.append(m)
    if parent: o.parent = parent
    return o

def texte(s, taille, loc, m, rot=(0, 0, 0), ep=.03, parent=None, align='CENTER', bev=.004):
    global POLICE
    cu = bpy.data.curves.new('x', 'FONT'); cu.body = s; cu.size = taille
    cu.extrude = ep; cu.bevel_depth = bev; cu.align_x = align; cu.align_y = 'CENTER'
    if POLICE:
        cu.font = bpy.data.fonts.load(POLICE, check_existing=True)
    o = bpy.data.objects.new('x', cu); bpy.context.scene.collection.objects.link(o)
    cu.materials.append(m); o.location = loc; o.rotation_euler = rot
    if parent: o.parent = parent
    return o

# ---------- ballon : icosaèdre tronqué, coutures creusées ----------
def ballon(r, loc, rot=(.3, .2, .4), blanc=None, noir=None, parent=None, n=9):
    blanc = blanc or mat('#F4F1EA', .35, coat=.4); noir = noir or mat('#17181C', .35, coat=.4)
    phi = (1+5**.5)/2
    ico = [V(p).normalized() for p in ([(0, a, b*phi) for a in (1, -1) for b in (1, -1)] +
           [(a, b*phi, 0) for a in (1, -1) for b in (1, -1)] + [(b*phi, 0, a) for a in (1, -1) for b in (1, -1)])]
    L = min((ico[0]-q).length for q in ico[1:])
    nb = [[j for j in range(12) if j != i and abs((ico[i]-ico[j]).length-L) < .01] for i in range(12)]
    T = lambda i, j: ico[i]*(2/3)+ico[j]*(1/3)
    faces = []
    def tri(c, pts):
        c = c.normalized(); a = c.orthogonal().normalized(); b = c.cross(a)
        return sorted(pts, key=lambda p: math.atan2(p.dot(b), p.dot(a)))
    for i in range(12): faces.append((1, tri(ico[i], [T(i, j) for j in nb[i]])))
    for i in range(12):
        for j in nb[i]:
            for k in nb[i]:
                if i < j < k and k in nb[j]:
                    faces.append((0, tri(ico[i]+ico[j]+ico[k], [T(i, j), T(j, i), T(j, k), T(k, j), T(k, i), T(i, k)])))
    racine = vide(loc, rot, r, parent)
    for t, (sombre) in ((1, True), (0, False)):
        bm = bmesh.new()
        for ty, pts in faces:
            if ty != t: continue
            c = sum(pts, V())/len(pts); k = len(pts); ap = (c-(pts[0]+pts[1])/2).length
            for e in range(k):
                A, B = pts[e], pts[(e+1) % k]
                g = {}
                for u in range(n+1):
                    for w in range(n+1-u):
                        q = c+(A-c)*(u/n)+(B-c)*(w/n); d = (1-(u+w)/n)*ap
                        g[u, w] = bm.verts.new(q.normalized()*(1-.035*math.exp(-(d/.035)**2)))
                for u in range(n):
                    for w in range(n-u):
                        bm.faces.new((g[u, w], g[u+1, w], g[u, w+1]))
                        if u+w < n-1: bm.faces.new((g[u+1, w], g[u+1, w+1], g[u, w+1]))
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        obj(bm2me(bm), noir if sombre else blanc, parent=racine, smooth=True)
    return racine

# ---------- personnage jouet ----------
def perso(loc, cap=0, maillot='#E8443A', short='#F4F1EA', peau='#E0A57E', cheveux='#2B1D18', chauss='#F4F1EA',
          crampon='#17181C', pose=None, sc=1, numero=None, num_col='#F4F1EA', tilt=(0, 0, 0), bras=None, gants=None,
          mat_unique=None, coupe='court', yeux=True):
    """repère local : x droite, y devant, z haut ; cap = rotation autour de z"""
    J = dict(hip=(0, 0, .66), chest=(0, 0, 1.06), head=(0, .01, 1.52),
             lk=(-.13, .04, .38), rk=(.13, .04, .38), lf=(-.14, 0, .1), rf=(.14, 0, .1),
             le=(-.36, 0, .92), re=(.36, 0, .92), lh=(-.42, .1, .7), rh=(.42, .1, .7))
    J.update(pose or {})
    J = {k: V(v) for k, v in J.items()}
    U = mat_unique
    M = lambda h, r=.5, **k: U or mat(h, r, **k)
    R = vide(loc, (0, 0, cap), sc); T = vide((0, 0, 0), tilt, 1, R)
    mm, ms, mp = M(maillot, .6), M(short, .6), M(peau, .5, sss=.15)
    capsule(J['hip'], J['chest'], .2, .235, mm, T)
    capsule(J['hip']+V((-.04, 0, -.02)), J['hip']+V((.04, 0, -.02)), .215, .215, ms, T)
    for s, k, f in ((-1, 'lk', 'lf'), (1, 'rk', 'rf')):
        h = J['hip']+V((s*.1, 0, -.06))
        mid = h.lerp(J[k], .62)
        capsule(h, mid, .15, .145, ms, T)
        capsule(mid, J[k], .095, .09, mp, T)
        capsule(J[k], J[f], .092, .085, M(chauss, .7), T)
        d = (J[f]-J[k]).normalized(); av = V((0, 1, 0))-d*d.y
        av = av.normalized() if av.length > .1 else V((0, 0, 1))
        capsule(J[f]+d*.03-av*.03, J[f]+d*.03+av*.15, .095, .085, M(crampon, .3, coat=.5), T)
    for s, e, hh in ((-1, 'le', 'lh'), (1, 're', 'rh')):
        a = J['chest']+V((s*.2, 0, .06)); mid = a.lerp(J[e], .75)
        capsule(a, mid, .105, .095, M(bras or maillot, .6), T)
        capsule(mid, J[e], .07, .068, mp, T); capsule(J[e], J[hh], .068, .062, mp if not bras else M(bras, .6), T)
        sphere(.13 if gants else .085, J[hh], M(gants, .6) if gants else mp, parent=T, sub=3)
    H = J['head']
    capsule(J['chest'], H, .09, .09, mp, T)
    sphere(.285, H, mp, (1, .97, .98), parent=T)
    if cheveux:
        if coupe == 'court':
            sphere(.3, H+V((0, -.045, .055)), M(cheveux, .8), (1.01, .97, .93), parent=T)
        elif coupe == 'boule':
            for i in range(26):
                a = i*2.4; z = 1-1.25*i/26; q = math.sqrt(max(0, 1-z*z))
                p = V((q*math.cos(a), q*math.sin(a), z))
                if p.y > .45 and p.z < .45: continue
                sphere(.115, H+p*.27+V((0, -.02, .03)), M(cheveux, .85), parent=T, sub=2)
        elif coupe == 'queue':
            sphere(.3, H+V((0, -.045, .055)), M(cheveux, .8), (1.01, .97, .93), parent=T)
            capsule(H+V((0, -.3, .14)), H+V((-.12, -.62, .02)), .1, .05, M(cheveux, .8), T)
    if yeux and not U:
        for s in (-1, 1): sphere(.034, H+V((s*.1, .262, .0)), mat('#17181C', .2), (1, .5, 1.35), parent=T, sub=2)
    if numero:
        d = (J['chest']-J['hip'])
        texte(numero, .36, J['hip'].lerp(J['chest'], .72)+V((0, -.236, 0)), M(num_col, .6), (math.pi/2, 0, 0), .008, T, bev=.002)
    if U: souder(T, U)
    return T

def souder(T, m):
    """fusionne tous les volumes en une seule peau (fantômes)"""
    bpy.context.view_layer.update()
    bm = bmesh.new(); inv = T.matrix_world.inverted()
    for o in list(T.children_recursive):
        if o.type != 'MESH': continue
        me = o.data.copy(); me.transform(inv @ o.matrix_world); bm.from_mesh(me)
        bpy.data.objects.remove(o)
    for f in bm.faces: f.material_index = 0
    o = obj(bm2me(bm), m, parent=T)
    d = o.modifiers.new('r', 'REMESH'); d.mode = 'VOXEL'; d.voxel_size = .022; d.use_smooth_shade = True
    s = o.modifiers.new('s', 'SMOOTH'); s.iterations = 8; s.factor = .6

def filet(p0, u, v, nu, nv, r, m, parent=None, creux=0):
    """filet : grille de fils entre p0, p0+u, p0+v"""
    p0, u, v = V(p0), V(u), V(v); nrm = u.cross(v).normalized()
    f = lambda a, b: p0+u*a+v*b+nrm*creux*math.sin(math.pi*a)*math.sin(math.pi*b)
    for i in range(nu+1): tube([f(i/nu, j/14) for j in range(15)], r, m, parent)
    for j in range(nv+1): tube([f(i/14, j/nv) for i in range(15)], r, m, parent)

def but(loc, cap, w, h, d, m, mf, r=.05, maille=.22, parent=None, creux=.1):
    R = vide(loc, (0, 0, cap), 1, parent)
    tube([(-w/2, 0, 0), (-w/2, 0, h), (w/2, 0, h), (w/2, 0, 0)], r, m, R)
    for x in (-w/2, w/2):
        sphere(r, (x, 0, h), m, parent=R, sub=3)
        tube([(x, 0, h), (x, d*.45, h), (x, d, .02), (x, 0, .02)], r*.45, m, R)
    nu = round(w/maille)
    filet((-w/2, d*.45, h), (w, 0, 0), (0, d*.55, -h), nu, round(h/maille), .006, mf, R, creux)
    filet((-w/2, 0, h), (w, 0, 0), (0, d*.45, 0), nu, max(1, round(d*.45/maille)), .006, mf, R)
    for x in (-w/2, w/2):
        for i in range(1, round(d/maille)+1):
            y = d*i/round(d/maille); zt = h if y < d*.45 else h*(1-(y-d*.45)/(d*.55))
            if zt > .03: tube([(x, y, 0), (x, y, zt)], .006, mf, R)
        for j in range(1, round(h/maille)):
            z = h*j/round(h/maille); tube([(x, 0, z), (x, d*.45+(d*.55)*(1-z/h), z)], .006, mf, R)
    return R

# ---------- lumière, caméra, rendu ----------
def aire(loc, cible, e, taille, col='#FFFFFF', w=None):
    l = bpy.data.lights.new('a', 'AREA'); l.energy = e; l.size = taille; l.color = lin(col)
    o = bpy.data.objects.new('a', l); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = (V(cible)-V(loc)).to_track_quat('-Z', 'Y').to_euler(); return o
def spot(loc, cible, e, angle, col='#FFFFFF', flou=.4, r=.1):
    l = bpy.data.lights.new('s', 'SPOT'); l.energy = e; l.spot_size = angle; l.spot_blend = flou
    l.color = lin(col); l.shadow_soft_size = r
    o = bpy.data.objects.new('s', l); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = (V(cible)-V(loc)).to_track_quat('-Z', 'Y').to_euler(); return o
def point(loc, e, col='#FFFFFF', r=.1):
    l = bpy.data.lights.new('p', 'POINT'); l.energy = e; l.color = lin(col); l.shadow_soft_size = r
    o = bpy.data.objects.new('p', l); bpy.context.scene.collection.objects.link(o); o.location = loc; return o
def soleil(dir, e, col='#FFFFFF', ang=.05):
    l = bpy.data.lights.new('S', 'SUN'); l.energy = e; l.color = lin(col); l.angle = ang
    o = bpy.data.objects.new('S', l); bpy.context.scene.collection.objects.link(o)
    o.rotation_euler = V(dir).to_track_quat('-Z', 'Y').to_euler(); return o
def monde(h, f=1):
    w = bpy.data.worlds.new('w'); bpy.context.scene.world = w; w.use_nodes = True
    b = next((n for n in w.node_tree.nodes if n.type == 'BACKGROUND'), None)
    b.inputs[0].default_value = (*lin(h), 1); b.inputs[1].default_value = f
def camera(loc, cible, mm=50, sx=0, sy=0, fstop=None, net=None, ortho=None):
    c = bpy.data.cameras.new('c'); c.lens = mm; c.shift_x = sx; c.shift_y = sy; c.clip_end = 500
    if ortho: c.type = 'ORTHO'; c.ortho_scale = ortho
    o = bpy.data.objects.new('c', c); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = (V(cible)-V(loc)).to_track_quat('-Z', 'Y').to_euler()
    if fstop:
        c.dof.use_dof = True; c.dof.aperture_fstop = fstop
        c.dof.focus_distance = ((V(net) if net else V(cible))-V(loc)).length
    bpy.context.scene.camera = o; return o
def rendu(fichier, w, h, ech, expo=0, look=None):
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.samples = ech; s.cycles.use_denoising = True
    s.cycles.use_adaptive_sampling = True; s.cycles.adaptive_threshold = .02
    s.cycles.max_bounces = 6; s.cycles.transparent_max_bounces = 16
    s.render.resolution_x = w; s.render.resolution_y = h; s.render.resolution_percentage = 100
    s.view_settings.view_transform = 'AgX'; s.view_settings.exposure = expo
    for k in (look, 'AgX - Punchy', 'Punchy'):
        if not k: continue
        try: s.view_settings.look = k; break
        except TypeError: pass
    s.render.image_settings.file_format = 'PNG'; s.render.filepath = fichier
    bpy.ops.render.render(write_still=True)

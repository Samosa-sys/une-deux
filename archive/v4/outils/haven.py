"""Télécharge depuis Poly Haven (CC0) le bois, le feutre et la lumière de studio."""
import json, os, urllib.request
D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets/textures'); UA = {'User-Agent': 'game-tool/1.0'}
get = lambda u: urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=40).read()
def tex(i, cartes):
    f = json.loads(get(f'https://api.polyhaven.com/files/{i}'))
    for c, n in cartes.items():
        k = next(x for x in f if x.lower() == c.lower()); u = f[k]['1k']['jpg']['url']; open(f'{D}/{n}.jpg', 'wb').write(get(u)); print(n, i, k)
tex('oak_veneer_01', {'Diffuse': 'bois', 'nor_gl': 'bois_n'}); tex('wool_boucle', {'nor_gl': 'feutre_n'})
f = json.loads(get('https://api.polyhaven.com/files/ferndale_studio_01'))['hdri']['1k']['hdr']['url']; open(f'{D}/studio.hdr', 'wb').write(get(f)); print('studio.hdr')

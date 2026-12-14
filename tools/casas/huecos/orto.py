import json, math, os, sys, urllib.request
LAT0, LON0 = 39.4690, -3.5335
KX = math.cos(math.radians(LAT0)) * 111320.0; KZ = 110574.0
out = sys.argv[2]; G = json.load(open(sys.argv[1])); pick = [int(v) for v in sys.argv[3].split(',')]
for g in G:
    if g['g'] not in pick: continue
    x0, x1 = g['c'][0]-g['r'], g['c'][0]+g['r']; z0, z1 = g['c'][1]-g['r'], g['c'][1]+g['r']
    mpp = 0.15; w = h = int(round(2*g['r']/mpp))
    lon0, lon1 = LON0 + x0/KX, LON0 + x1/KX; lat1, lat0 = LAT0 - z0/KZ, LAT0 - z1/KZ
    url = ('https://www.ign.es/wms-inspire/pnoa-ma?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=OI.OrthoimageCoverage&STYLES='
           '&CRS=EPSG:4326&BBOX=%.7f,%.7f,%.7f,%.7f&WIDTH=%d&HEIGHT=%d&FORMAT=image/jpeg' % (lat0, lon0, lat1, lon1, w, h))
    data = urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'map-tool/1.0'}), timeout=90).read()
    if data[:2] != b'\xff\xd8': print(g['g'], 'not an image'); continue
    open(os.path.join(out, 'g%02d.jpg' % g['g']), 'wb').write(data)
    json.dump({'x0': x0, 'z0': z0, 'x1': x1, 'z1': z1, 'mpp': mpp}, open(os.path.join(out, 'g%02d.json' % g['g']), 'w'))
    print(g['g'], w, len(data))

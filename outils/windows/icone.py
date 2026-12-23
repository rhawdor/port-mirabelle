# icone.ico a partir des PNG d'un .iconset : BMP 32 bits pour les petites tailles, PNG pour 256
import sys, zlib, struct
def lire(p):
    d = open(p, 'rb').read(); i = 8; idat = b''
    while i < len(d):
        n, t = struct.unpack('>I4s', d[i:i+8]); c = d[i+8:i+8+n]; i += 12 + n
        if t == b'IHDR': w, h, bits, typ = struct.unpack('>IIBB', c[:10]); entrelace = c[12]
        if t == b'IDAT': idat += c
    assert bits in (8, 16) and typ in (2, 6) and not entrelace, (p, bits, typ)
    k = (4 if typ == 6 else 3) * bits // 8; r = zlib.decompress(idat); l = w * k; prec = bytearray(l); out = []
    for y in range(h):
        f = r[y*(l+1)]; a = bytearray(r[y*(l+1)+1:(y+1)*(l+1)])
        for x in range(l):
            g = a[x-k] if x >= k else 0; b = prec[x]; c = prec[x-k] if x >= k else 0
            if f == 1: a[x] = (a[x] + g) & 255
            elif f == 2: a[x] = (a[x] + b) & 255
            elif f == 3: a[x] = (a[x] + (g + b) // 2) & 255
            elif f == 4:
                q = g + b - c; pa, pb, pc = abs(q-g), abs(q-b), abs(q-c); a[x] = (a[x] + (g if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        prec = a; s = bits // 8; out.append([tuple(a[x*k + j*s] for j in range(k // s)) for x in range(w)])
    return w, h, [[p if len(p) == 4 else p + (255,) for p in lg] for lg in out], d
im = []
for p in sys.argv[2:]:
    w, h, px, brut = lire(p)
    if w >= 256: im.append((w, h, brut)); continue
    corps = b''.join(bytes((b, g, r, a)) for lg in reversed(px) for r, g, b, a in lg); masque = bytes(((w + 31) // 32) * 4 * h)
    im.append((w, h, struct.pack('<IiiHHIIiiII', 40, w, h * 2, 1, 32, 0, len(corps) + len(masque), 0, 0, 0, 0) + corps + masque))
tete = struct.pack('<HHH', 0, 1, len(im)); pos = 6 + 16 * len(im)
for w, h, b in im: tete += struct.pack('<BBBBHHII', w & 255, h & 255, 0, 0, 1, 32, len(b), pos); pos += len(b)
open(sys.argv[1], 'wb').write(tete + b''.join(b for _, _, b in im))

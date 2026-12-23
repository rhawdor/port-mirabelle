# relit l'installateur (NSIS, lzma solide) et verifie que chaque fichier du dossier source y est, intact
# usage : python3 -I verifier_installateur.py installateur.exe dossier_source
import sys, os, lzma, struct, hashlib, zlib
d = open(sys.argv[1], 'rb').read()
i = d.find(b'\xef\xbe\xad\xdeNullsoftInst'); assert i > 0, 'entete NSIS absente'; i -= 4
drap, _, _, _, _, tete, total = struct.unpack_from('<7I', d, i)
print('drapeaux', drap, 'entete', tete, 'octets de donnees', total, 'taille du fichier', len(d))
assert i + total <= len(d), 'fichier tronque'
crc = struct.unpack_from('<I', d, i + total - 4)[0]; print('CRC', 'OK' if zlib.crc32(d[512:i + total - 4]) == crc else 'DIFFERENT')
b = d[i + 28:i + total - 4]
prop = b[0]; dic = struct.unpack_from('<I', b, 1)[0]
x = lzma.LZMADecompressor(lzma.FORMAT_RAW, filters=[{'id': lzma.FILTER_LZMA1, 'dict_size': dic, 'lc': prop % 9, 'lp': prop // 9 % 5, 'pb': prop // 45}])
o = x.decompress(b[5:]); p = 0; blocs = {}
n = struct.unpack_from('<I', o, 0)[0]; assert n == tete; p = 4 + n
while p + 4 <= len(o):
    n = struct.unpack_from('<I', o, p)[0] & 0x7fffffff; blocs[hashlib.sha256(o[p + 4:p + 4 + n]).digest()] = n; p += 4 + n
print('blocs', len(blocs), 'octets depliees', len(o), 'fin exacte', p == len(o))
bons = 0; manque = []
for r, _, fs in os.walk(sys.argv[2]):
    for f in fs:
        q = os.path.join(r, f)
        if hashlib.sha256(open(q, 'rb').read()).digest() in blocs: bons += 1
        else: manque.append(os.path.relpath(q, sys.argv[2]))
print('fichiers intacts', bons, 'manquants', len(manque), manque[:10])
sys.exit(1 if manque else 0)

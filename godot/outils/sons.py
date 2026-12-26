#!/usr/bin/env python3
# Fabrique tous les sons du jeu par calcul : aucun fichier exterieur. Usage : python3 godot/outils/sons.py [nom...]
import math, random, array, wave, os, sys, zlib
from multiprocessing import Pool
R = 22050; D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sons'); TAU = math.tau
sin, exp = math.sin, math.exp
def vide(s, r=R): return [0.] * int(s * r)
def poser(o, x, t, g=1., r=R):
    i = int(t * r)
    if i + len(x) > len(o): x = x[:max(0, len(o) - i)]
    for k, v in enumerate(x): o[i + k] += v * g
def bruit(s): return [random.uniform(-1, 1) for _ in range(int(s * R))]
def bas(x, f, r=R):
    a = 1 - exp(-TAU * f / r); y = 0.; o = []
    for v in x: y += a * (v - y); o.append(y)
    return o
def haut(x, f): return [a - b for a, b in zip(x, bas(x, f))]
def bande(x, f, q, r=R): # f : nombre ou fonction du temps
    y1 = y2 = x1 = x2 = 0.; o = []; fixe = not callable(f)
    for n, v in enumerate(x):
        if n % 32 == 0 and (n == 0 or not fixe):
            w = TAU * (f if fixe else f(n / r)) / r; al = sin(w) / (2 * q); a0 = 1 + al; b0 = al / a0; a1 = -2 * math.cos(w) / a0; a2 = (1 - al) / a0
        y = b0 * (v - x2) - a1 * y1 - a2 * y2; x2 = x1; x1 = v; y2 = y1; y1 = y; o.append(y)
    return o
def env(x, att, dec): n = max(1, int(att * R)); return [v * min(1, i / n) * exp(-i / R / dec) for i, v in enumerate(x)]
def ton(f, s, dec, h=((1, 1.),)): return [sum(g * sin(TAU * f * k * i / R) for k, g in h) * exp(-i / R / dec) for i in range(int(s * R))]
def boucle(x, f=.5): # raccord sans couture
    n = int(f * R); o = x[:-n]; q = x[-n:]
    for i in range(n): a = i / n; o[i] = o[i] * math.sqrt(a) + q[i] * math.sqrt(1 - a)
    return o
def choc(fs, dec, n=.2, s=.3): # objet dur frappe
    o = vide(s)
    for f, g in fs: poser(o, ton(f, s, dec * 300 / (f + 200)), 0, g)
    poser(o, env(bruit(.03), .0005, .006), 0, n); return o
# ---------- effets ----------
def pas(sol, k):
    random.seed(k * 7 + len(sol)); v = random.uniform(.9, 1.12)
    if sol == 'bois': o = choc([(95 * v, 1.), (182 * v, .5), (410 * v, .16)], .09, .22, .22); poser(o, env(bas(bruit(.05), 900), .002, .015), .045, .5)
    elif sol == 'carreau': o = choc([(210 * v, .5), (1250 * v, .22), (2300 * v, .10)], .05, .5, .16); poser(o, env(haut(bruit(.03), 1800), .001, .008), .05, .25)
    else: o = vide(.24); [poser(o, env(bande(bruit(.09), random.uniform(1500, 3800), 1.), .008, .03), random.uniform(0, .1), random.uniform(.4, 1)) for _ in range(5)]
    return o
def porte():
    o = vide(1.0); poser(o, choc([(1500, .5), (2600, .3)], .06, .6, .12), 0, .8); s = []; ph = 0
    for i in range(int(.62 * R)): t = i / R; f = 62 + 40 * sin(t * 5) + 9 * sin(t * 31); ph += f / R; s.append((ph % 1 - .5) * sin(math.pi * t / .62) ** 1.4)
    poser(o, bande(s, lambda t: 700 + 500 * sin(t * 4.2), 5), .10, .55); return o
def porte_ferme():
    o = vide(.6); poser(o, choc([(78, 1.), (150, .6), (320, .2)], .16, .4, .5), .02); poser(o, choc([(1350, .4), (2100, .25)], .05, .5, .1), .09, .6); return o
def eau(aigu, grave, s=4.):
    a = bande(bruit(s), aigu, .6); b = bas(bruit(s), grave); o = [x * .8 + y * 1.2 for x, y in zip(a, b)]
    for _ in range(int(s * 26)): f = random.uniform(500, 2200); g = [sin(TAU * (f * i / R + 900 * (i / R) ** 2 * 6)) * exp(-i / R / .012) for i in range(int(.05 * R))]; poser(o, g, random.uniform(0, s - .06), random.uniform(.03, .16))
    return boucle(o)
def chasse():
    s = 3.6; o = bande(bruit(s), lambda t: 900 - 160 * t, .7); b = bas(bruit(s), 260); return [(x + 2 * y) * min(1, i / R / .15) * exp(-max(0, i / R - 1.2) / .8) for i, (x, y) in enumerate(zip(o, b))]
def cuisson():
    s = 4.; o = [v * .35 for v in haut(bruit(s), 3500)]
    for _ in range(420): poser(o, env(haut(bruit(.012), 2000), .0004, .0025), random.uniform(0, s - .02), random.uniform(.2, 1.))
    for _ in range(5): poser(o, choc([(720, .5), (1840, .4), (2950, .2)], .3, .2, .4), random.uniform(.3, s - .6), .28)
    return boucle(o)
def machine():
    o = vide(6.); t = .1; n = 0
    while t < 5.1:
        poser(o, choc([(random.uniform(900, 1100), .4), (2400, .3), (190, .5)], .03, .9, .1), t, random.uniform(.6, 1)); n += 1; t += random.choice([.11, .13, .16, .16, .24, .36])
    poser(o, ton(2093, .8, .25, ((1, 1), (2.76, .4))), 5.15, .55); poser(o, env(bande(bruit(.3), 1800, 2), .05, .15), 5.4, .8); return o
def page(): return [a * sin(math.pi * i / (.4 * R)) ** 2 * (1 + .6 * sin(i / R * 70)) for i, a in enumerate(bande(bruit(.4), lambda t: 2200 + 3800 * t, .8))]
def papier():
    o = vide(.7); [poser(o, env(haut(bruit(.05), 2200), .003, .012), random.uniform(0, .6), random.uniform(.3, 1)) for _ in range(16)]; return o
def mange():
    o = vide(1.1)
    for t in (.05, .40, .72): [poser(o, env(bande(bruit(.04), random.uniform(800, 2600), 1.4), .001, .010), t + random.uniform(0, .09), random.uniform(.4, 1)) for _ in range(7)]
    return o
def couverts(): o = vide(.9); [poser(o, choc([(2350 * k, .4), (3900 * k, .3), (5600 * k, .15)], .9, .15, .5), t, g) for t, k, g in ((0, 1, 1), (.28, 1.08, .6), (.44, .95, .8))]; return o
def outils():
    o = vide(4.)
    for t in (0.1, .5, .9, 1.3): poser(o, choc([(640, .5), (1570, .5), (2900, .3)], .35, .5, .4), t, .9)
    for j in range(16): poser(o, choc([(3100, .5), (4300, .3)], .03, .6, .05), 2.1 + j * .055 + (j // 8) * .35, .5)
    return o
def feuilles():
    s = 4.; o = vide(s)
    for _ in range(46): poser(o, env(bande(bruit(.16), random.uniform(2200, 5200), .8), .03, .05), random.uniform(0, s - .2), random.uniform(.2, 1))
    for t in (1.1, 2.6, 3.4): poser(o, choc([(230, .6), (420, .3)], .05, .1, .1), t, .7)
    return o
def pelle():
    o = vide(2.4)
    for t in (.1, 1.3): poser(o, env(bande(bruit(.35), 1700, .8), .02, .09), t); poser(o, env(bas(bruit(.4), 420), .01, .12), t + .55, 1.6); poser(o, choc([(1150, .3), (2210, .2)], .2, 0, .3), t + .03, .5)
    return o
def ronfle():
    s = 4.6; o = vide(s); src = [(2 * ((i * 58 / R) % 1) - 1) * (.6 + .4 * sin(TAU * 23 * i / R)) for i in range(int(1.5 * R))]; x = bande(src, 420, 1.6)
    poser(o, [v * sin(math.pi * i / len(x)) ** 1.5 for i, v in enumerate(x)], .1, .8); y = bande(bruit(1.6), 900, .9); poser(o, [v * sin(math.pi * i / len(y)) ** 2 for i, v in enumerate(y)], 2.2, .45); return o
def telephone():
    o = vide(1.9)
    for j, c in enumerate((3, 7, 5)):
        for q in range(c): poser(o, choc([(1700, .4), (900, .3)], .02, .7, .03), .05 + j * .5 + q * .045, .6)
    poser(o, [.4 * sin(TAU * 440 * i / R) * min(1, i / 200) for i in range(int(.35 * R))], 1.5); return o
def sonnette(): return somme([(ton(659, 1.2, .4, ((1, 1), (2, .3), (3, .1))), 0), (ton(523, 1.4, .5, ((1, 1), (2, .3), (3, .1))), .35)], 1.9)
def somme(l, s): o = vide(s); [poser(o, x, t) for x, t in l]; return o
def notes(l, s, h=((1, 1.), (2, .25), (4, .12)), d=.28): return somme([(ton(440 * 2 ** ((n - 69) / 12), min(1.4, s - t), d, h), t) for n, t in l], s)
def alarme():
    x = []; [x.append(.5 * math.copysign(abs(sin(TAU * (2600 if (i // int(.12 * R)) % 2 == 0 else 2050) * i / R)) ** .6, sin(TAU * 2300 * i / R)) * (1 if (i / R) % 1. < .72 else 0)) for i in range(2 * R)]; return x
def feu():
    s = 4.; a = bas(bruit(s), 320); o = [v * 2.4 * (1 + .4 * sin(TAU * .5 * i / R)) for i, v in enumerate(a)]
    for _ in range(150): poser(o, env(haut(bruit(.02), 1200), .0004, .004), random.uniform(0, s - .03), random.uniform(.2, 1.4))
    return boucle(o)
def frigo(): return boucle([.6 * sin(TAU * 50 * i / R) + .35 * sin(TAU * 100 * i / R) + .12 * sin(TAU * 150 * i / R + sin(i / R)) for i in range(int(3.5 * R))])
def gresil():
    s = 3.; o = [v * .5 * (1 + .5 * sin(i / R * 9)) for i, v in enumerate(bande(bruit(s), 2100, .6))]; ph = 0
    for i in range(len(o)): ph += (900 + 700 * sin(i / R * 2.1)) / R; o[i] += .10 * sin(TAU * ph)
    for _ in range(40): poser(o, env(bruit(.01), .0003, .002), random.uniform(0, s - .02), 1.2)
    return boucle(o)
def fantome():
    s = 13.; o = [.30 * v for v in bande(bruit(s), 1700, .7)]; random.seed(8)
    for i in range(len(o)): o[i] *= .7 + .5 * sin(TAU * .23 * i / R)
    for j in range(5): poser(o, [.22 * sin(TAU * 740 * i / R) * min(1, i / 300) for i in range(int(.13 * R))], .3 + j * .32)
    t = 2.4
    for m in range(9):
        for q in range(random.choice([1, 2, 2])): poser(o, bande(syllabe(178 * random.uniform(.94, 1.08), 1.1, random.randrange(16)), 1500, .5), t, .9); t += .19
        t += .55
    return o
# ---------- ambiance ----------
def oiseaux():
    s = 24.; o = [v * .10 for v in bas(bruit(s), 500)]
    for i in range(len(o)): o[i] *= 1 + .6 * sin(TAU * i / R / 8)
    for _ in range(15):
        t = random.uniform(.2, s - 2.2); f = random.uniform(2300, 4600); n = random.randint(2, 7); g = random.uniform(.08, .35); sens = random.choice([-1, 1]); pas_ = random.uniform(.09, .2)
        for k in range(n):
            d = random.uniform(.05, .1); fa = f * random.uniform(.92, 1.1); x = []; ph = 0
            for i in range(int(d * R)): u = i / (d * R); ph += fa * (1 + sens * .22 * u + .05 * sin(u * 40)) / R; x.append(sin(TAU * ph) * sin(math.pi * u) ** 1.5)
            poser(o, x, t + k * pas_, g)
    return boucle(o, 1.)
def grillons():
    s = 12.; o = [v * .06 for v in bas(bruit(s), 350)]
    for f, per, dec, g in ((4300, .62, 0., .22), (4650, .81, .3, .12), (3900, 1.07, .5, .08)):
        t = dec
        while t < s - .3:
            for q in range(4): poser(o, [sin(TAU * f * i / R) * sin(math.pi * i / (.022 * R)) for i in range(int(.022 * R))], t + q * .036, g)
            t += per
    return boucle(o)
def mer():
    s = 17.; b = bas(bruit(s), 700); h = haut(bruit(s), 1800); o = []
    for i in range(len(b)): t = i / R; a = (.5 + .5 * sin(TAU * t / 8)) ** 2; c = (.5 + .5 * sin(TAU * t / 5.33 + 1)) ** 3; o.append(b[i] * (.35 + a) + h[i] * .10 * (a + c))
    return boucle(o, 1.)
def pluie(): # un souffle, et des gouttes sur le toit
    s = 6.; b = bande(bruit(s), 2600, .5); g = bas(bruit(s), 500); o = [x * .5 + y * .5 for x, y in zip(b, g)]
    for _ in range(420): poser(o, env(bande(bruit(.03), random.uniform(1500, 5000), 1.5), .0005, .006), random.uniform(0, s - .05), random.uniform(.2, .9))
    return boucle(o, .8)
def miaou():
    s = .75; ph = 0.; o = []
    for i in range(int(s * R)): t = i / R / s; ph += TAU * (520 + 260 * sin(math.pi * min(1, t * 1.25)) - 120 * t) / R; f = 900 + 1500 * sin(math.pi * t) ** 2; o.append(sum(math.sin(ph * k) / k * exp(-((ph and (520 * k) - f) / 900) ** 2) for k in range(1, 9)) * sin(math.pi * t) ** .6)
    return o
# ---------- voix en charabia : source vocale puis trois resonances ----------
VOY = {'a': (750, 1250, 2500), 'e': (480, 1850, 2550), 'i': (300, 2250, 3000), 'o': (460, 850, 2450), 'u': (320, 780, 2250), 'n': (560, 1450, 2450)}
SYL = ['ma', 'bo', 'li', 'tu', 'pe', 'na', 'go', 'vi', 'da', 'zu', 'fo', 'ke', 'ra', 'plo', 'chi', 'mon']
VOIX = {'gus': (96, .92, .10), 'regis': (122, .97, .02), 'homme': (116, 1., .05), 'odette': (182, 1.1, .16), 'basile': (108, .95, .12), 'lila': (218, 1.17, .04), 'femme': (196, 1.14, .04)}
def syllabe(f0, k, n, rauque=.04):
    c = SYL[n]; v = next(x for x in c[1:] if x in 'aeiou'); d = .185; N = int(d * R); src = []; ph = 0; jj = 0
    for i in range(N):
        u = i / N; ph += f0 * (1.04 - .10 * u + .012 * sin(TAU * 5.5 * i / R) + jj) / R
        if ph >= 1: ph -= 1; jj = random.uniform(-rauque, rauque) * .35
        src.append((ph / .6) ** 2 * (1 - ph / .6) * 6.75 - .33 if ph < .6 else -.33); 
    src = [a + random.uniform(-1, 1) * rauque * 1.5 for a in src]; F = VOY[v]; N0 = {'m': (260, 1000, 2100), 'n': (280, 1500, 2400), 'l': (340, 1200, 2600), 'r': (420, 1200, 1700)}.get(c[0], (F[0] * .6, 1500 if c[0] in 'dtzsc' else (900 if c[0] in 'bpfvm' else 1900), F[2]))
    o = vide(d)
    for j, (g, q) in enumerate(((1., 6), (.62, 9), (.28, 11))):
        a, b = N0[j] * k, F[j] * k; x = bande(src, lambda t, a=a, b=b: a + (b - a) * min(1, t / .055), q)
        for i, z in enumerate(x): o[i] += z * g
    nas = c[0] in 'mnlr'
    for i in range(N): t = i / R; o[i] *= (min(1, t / .02) * (.45 + .55 * min(1, t / .05)) if nas else min(1, max(0, t - (.03 if c[0] in 'tpkcfs' else .008)) / .015)) * min(1, (d - t) / .055)
    if c[0] in 'tpkgdb': poser(o, env(bande(bruit(.025), {'t': 4000, 'd': 3200, 'k': 2000, 'g': 1700}.get(c[0], 900), 1.), .001, .007), .0, .5 if c[0] in 'tpk' else .25)
    if c[0] in 'fvzcs': poser(o, env(bande(bruit(.06), {'c': 3000, 'z': 5200, 's': 5500}.get(c[0], 6000), 1.), .012, .022), 0, .45)
    return o
def paroles(nom): f, k, r = VOIX[nom]; o = []; [o.extend(syllabe(f, k, n, r)) for n in range(16)]; return o # 16 syllabes de meme duree a la suite
# ---------- musique ----------
M = 32000; memo = {}
def note(t, n, d, v=1.):
    c = (t, n, round(d, 2))
    if c not in memo:
        f = 440 * 2 ** ((n - 69) / 12); w = TAU * f / M; N = int((d + (.5 if t in ('piano', 'vibra') else .08)) * M); x = []
        if t == 'piano':
            for i in range(N): s = i / M; e = exp(-s * (1.3 + f / 500)); x.append((sin(w * i) + .45 * e * sin(2.001 * w * i) + .22 * e * e * sin(3.003 * w * i) + .10 * e ** 3 * sin(4.01 * w * i)) * e * min(1, s / .004))
        elif t == 'vibra':
            for i in range(N): s = i / M; e = exp(-s * 1.8); x.append((sin(w * i) + .25 * exp(-s * 9) * sin(4 * w * i)) * e * (1 + .25 * sin(TAU * 5 * s)) * min(1, s / .003))
        elif t == 'basse':
            for i in range(N): s = i / M; e = exp(-s * 2.6); x.append((sin(w * i) + .5 * e * sin(2 * w * i) + .2 * e * e * sin(3 * w * i)) * e * min(1, s / .006))
        elif t == 'guitare': # corde pincee
            random.seed(n); L = int(M / f); b = [random.uniform(-1, 1) for _ in range(L)]; b = [(b[i] + b[i - 1] + b[i - 2]) / 3 for i in range(L)]
            for i in range(N): j = i % L; x.append(b[j] * 1.6); b[j] = .4982 * (b[j] + b[(j + 1) % L])
        else: # accordeon
            for i in range(N): s = i / M; p = (f * s) % 1; q = (f * 1.006 * s) % 1; x.append(((p - .5) + (q - .5)) * .7 * (1 + .06 * sin(TAU * 5.4 * s)) * min(1, s / .04))
            x = bas(x, 2600, M)
        k = min(int(.07 * M), N); 
        for i in range(k): x[N - 1 - i] *= i / k
        memo[c] = x
    return [a * v for a in memo[c]]
def percu(t):
    random.seed(4)
    if t == 'balai': return [random.uniform(-1, 1) * exp(-i / M / .035) * min(1, i / 160) * .5 for i in range(int(.16 * M))]
    if t == 'char': return [random.uniform(-1, 1) * exp(-i / M / .012) * .4 for i in range(int(.05 * M))]
    return [sin(TAU * (52 * i / M + 2.2 * (1 - exp(-i / M / .02)))) * exp(-i / M / .10) for i in range(int(.3 * M))]
def piste(nom):
    random.seed({'fond': 1, 'bossa': 2, 'valse': 3, 'nuit': 4}[nom]); ev = []; Z = random
    if nom == 'fond': # piano calme, 3/4 lent
        T = .62; acc = [(48, [64, 67, 71]), (45, [64, 67, 72]), (41, [60, 64, 69]), (43, [59, 65, 69]), (52, [62, 67, 71]), (45, [61, 64, 67]), (50, [60, 65, 69]), (43, [59, 62, 65])]; gam = [72, 74, 76, 79, 81, 84]; temps = 3; tours = 3; prec = 2
        for m in range(8 * tours):
            b, a = acc[m % 8]; t = m * 3 * T; ev.append(('piano', b, 2.4 * T, .55, t)); [ev.append(('piano', q, 1.6 * T, .26, t + (1 + j % 2) * T + j * .012)) for j, q in enumerate(a)]
            if m >= 2:
                for p in Z.choice([[0, 1, 2], [0, 1.5, 2], [0, 2], [.5, 1, 2], [0]]): prec = max(0, min(5, prec + Z.choice([-2, -1, -1, 1, 1, 2]))); ev.append(('piano', gam[prec], 1.1 * T, .5, t + p * T))
        L = 8 * tours * 3 * T
    elif nom == 'bossa':
        T = 60 / 132; acc = [(38, [65, 69, 72, 76]), (43, [65, 69, 71, 76]), (36, [64, 67, 71, 74]), (45, [64, 67, 73, 76]), (38, [65, 69, 72, 76]), (43, [65, 68, 71, 75]), (36, [64, 67, 71, 74]), (36, [64, 67, 69, 74])]; gam = [74, 76, 77, 79, 81, 83, 84, 86]; prec = 3; tours = 3
        for m in range(8 * tours):
            b, a = acc[m % 8]; t = m * 4 * T; [ev.append(('basse', b + d, .9 * T, .8, t + p * T)) for p, d in ((0, 0), (1.5, 7), (2, 7), (3.5, 0))]; [ev.append(('guitare', q, .7 * T, .34, t + p * T + j * .006)) for p in ((0, 1, 2.5, 3.5) if m % 2 == 0 else (.5, 1.5, 3)) for j, q in enumerate(a)]
            [ev.append(('P', 'char', 0, .20 if q % 2 else .34, t + q * T / 2)) for q in range(8)]; ev.append(('P', 'coup', 0, .5, t)); ev.append(('P', 'coup', 0, .4, t + 2 * T))
            if m >= 4:
                for p in Z.choice([[0, 1.5, 2, 3], [.5, 1, 2.5], [0, .5, 1, 2.5, 3], [1.5, 2, 3.5]]): prec = max(0, min(7, prec + Z.choice([-2, -1, -1, 1, 1, 2]))); ev.append(('vibra', gam[prec], .9 * T, .5, t + p * T))
        L = 8 * tours * 4 * T
    elif nom == 'valse': # accordeon
        T = 60 / 158; acc = [(45, [57, 60, 64]), (45, [57, 60, 64]), (50, [57, 62, 65]), (50, [57, 62, 65]), (52, [56, 59, 64]), (52, [56, 59, 62]), (45, [57, 60, 64]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 65]), (48, [55, 60, 64]), (45, [57, 61, 67]), (50, [57, 62, 65]), (45, [57, 60, 64]), (52, [56, 59, 62]), (45, [57, 60, 64])]; theme = []
        for m in range(16): a = acc[m][1]; h = [a[0] + 12, a[1] + 12, a[2] + 12]; theme.append(Z.choice([[(0, h[2], 2), (2, h[1], 1)], [(0, h[0], 1), (1, h[1], 1), (2, h[2], 1)], [(0, h[2], 1.5), (1.5, h[2] + 1 if m % 4 else h[2] - 1, .5), (2, h[2], 1)], [(0, h[1], 3)]]))
        for m in range(48):
            b, a = acc[m % 16]; t = m * 3 * T; ev.append(('basse', b - 12 if b > 47 else b, 1.4 * T, .8, t)); [ev.append(('accordeon', q, .35 * T, .20, t + p * T)) for p in (1, 2) for q in a]
            if m >= 4: [ev.append(('accordeon' if m < 32 else 'piano', n + (0 if m < 32 else 12), d * T * .92, .42 if m < 32 else .5, t + p * T)) for p, n, d in theme[m % 16]]
        L = 48 * 3 * T
    else: # nuit : tres lent, vibraphone
        T = 1.0; acc = [(41, [60, 64, 67, 72]), (40, [59, 62, 67, 71]), (38, [57, 60, 65, 69]), (43, [57, 60, 65, 71])]; gam = [76, 79, 81, 84, 86]; prec = 2
        for m in range(12):
            b, a = acc[m % 4]; t = m * 4 * T; ev.append(('basse', b, 3.2, .6, t)); [ev.append(('piano', q, 3.4, .24, t + .07 * j)) for j, q in enumerate(a)]
            for p in Z.choice([[1, 2.5], [.5, 1.5, 3], [2], [1, 3]]): prec = max(0, min(4, prec + Z.choice([-2, -1, 1, 1]))); ev.append(('vibra', gam[prec], 1.8, .4, t + p))
        L = 48.
    N = int(L * M); o = [0.] * N
    for t, n, d, v, q in ev:
        x = [a * v for a in percu(n)] if t == 'P' else note(t, n, d, v); i = int(q * M)
        for a in x: o[i % N] += a; i += 1 # la queue revient au debut : boucle parfaite
    e = int(.13 * M); w = o[:]; 
    for i in range(N): w[i] = o[i] + .22 * o[i - e] + .10 * o[i - int(e * 1.73)] # petite piece
    return w
SONS = {'porte': porte, 'porte_ferme': porte_ferme, 'douche': lambda: eau(5200, 500), 'eau': lambda: eau(3000, 900), 'chasse': chasse, 'cuisson': cuisson, 'machine': machine, 'page': page, 'papier': papier, 'mange': mange, 'couverts': couverts, 'outils': outils, 'feuilles': feuilles, 'pelle': pelle, 'ronfle': ronfle, 'telephone': telephone, 'sonnette': sonnette, 'alarme': alarme, 'feu': feu, 'frigo': frigo, 'gresil': gresil, 'fantome': fantome, 'oiseaux': oiseaux, 'grillons': grillons, 'mer': mer, 'pluie': pluie, 'miaou': miaou,
    'clic': lambda: choc([(1900, .5), (3100, .2)], .03, .2, .06), 'survol': lambda: ton(1500, .03, .008), 'bien': lambda: notes([(76, 0), (81, .09)], .6), 'mal': lambda: notes([(62, 0), (57, .14)], .7, ((1, 1), (3, .2)), .2), 'argent': lambda: somme([(couverts()[:int(.3 * R)], 0), (notes([(88, 0), (93, .07), (100, .14)], .8), .05)], .9), 'mission': lambda: notes([(67, 0), (72, .13), (76, .26), (79, .39), (84, .56), (76, .56), (79, .56)], 2.2, d=.5), 'niveau': lambda: notes([(72, 0), (79, .1), (84, .2)], 1.1, d=.35), 'avis': lambda: notes([(74, 0)], .4, d=.12), 'souci': lambda: notes([(66, 0), (66, .16), (60, .32)], 1., ((1, 1), (2, .4), (3, .2)), .16)}
for _s in ('bois', 'carreau', 'herbe'):
    for _k in range(4): SONS['pas_%s%d' % (_s, _k)] = (lambda s=_s, k=_k: pas(s, k))
for _v in VOIX: SONS['voix_' + _v] = (lambda v=_v: paroles(v))
for _p in ('fond', 'bossa', 'valse', 'nuit'): SONS['musique_' + _p] = (lambda p=_p: piste(p))
BOUCLES = ('douche', 'eau', 'cuisson', 'feu', 'frigo', 'gresil', 'oiseaux', 'grillons', 'mer', 'pluie')
def faire(n):
    random.seed(zlib.crc32(n.encode())); x = SONS[n](); m = sum(x) / len(x); x = [v - m for v in x]; c = max(map(abs, x)); r = M if n.startswith('musique') else R; g = .86 / c
    if not n.startswith('musique') and n not in BOUCLES:
        for i in range(180): x[-1 - i] *= i / 180
    y = [math.tanh(v * g * 1.25) / math.tanh(1.075) * .86 for v in x]; w = wave.open(os.path.join(D, n + '.wav'), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(r); w.writeframes(array.array('h', [int(v * 32000) for v in y]).tobytes()); w.close()
    sat = sum(1 for v in y if abs(v) > .985); return '%-18s %6.2f s  niveau %.3f  crete %.2f  saut de boucle %.3f  satures %d' % (n, len(y) / r, math.sqrt(sum(v * v for v in y) / len(y)), max(map(abs, y)), abs(y[0] - y[-1]), sat)
if __name__ == '__main__':
    os.makedirs(D, exist_ok=True); noms = sys.argv[1:] or sorted(SONS, key=lambda n: not n.startswith('musique'))
    with Pool(8) as p: [print(l, flush=True) for l in p.imap_unordered(faire, noms)]

# Convertit les donnees libres MakeHuman (CC0) en fichiers compacts pour Godot. Corps adultes uniquement.
import json,os,glob,shutil,re
from array import array
from concurrent.futures import ProcessPoolExecutor
D='sources/makehuman/makehuman/data/'; A='sources/assets/'; O='godot/humains/'
def obj(p,groupe=None):
    V=[];T=[];F=[];g=None
    for l in open(p,encoding='utf-8',errors='replace'):
        q=l.split()
        if not q: continue
        if q[0]=='v': V.append(tuple(map(float,q[1:4])))
        elif q[0]=='vt': T.append((float(q[1]),float(q[2])))
        elif q[0]=='g': g=q[1] if len(q)>1 else None
        elif q[0]=='f' and (groupe is None or g==groupe): F.append([tuple(int(x) if x else 0 for x in (c.split('/')+[''])[:2]) for c in q[1:]])
    return V,T,F
def coins(T,F):
    m={};iv=array('i');uv=array('f');tri=array('i')
    def c(k):
        if k not in m: m[k]=len(m); iv.append(k[0]-1); u=T[k[1]-1] if k[1] else (0,0); uv.extend((u[0],1-u[1]))
        return m[k]
    for f in F:
        i=[c(k) for k in f]
        for k in range(1,len(i)-1): tri.extend((i[0],i[k+1],i[k]))
    return iv,uv,tri
def cible(a):
    n,p=a; I=array('i');X=array('f')
    for l in open(p,encoding='utf-8',errors='replace'):
        if l[0]=='#': continue
        q=l.split()
        if len(q)==4:
            v=[float(x)*.1 for x in q[1:]]
            if any(v): I.append(int(q[0])); X.extend(v)
    return n,I.tobytes(),X.tobytes(),len(I)
class Bloc:
    def __init__(s,n): s.f=open(O+n,'wb'); s.p=0
    def __call__(s,b):
        b=b if isinstance(b,bytes) else b.tobytes(); o=s.p; s.f.write(b); s.p+=len(b); return [o,len(b)]
def main():
    for f in glob.glob(O+'tex/*'): os.remove(f)
    w=Bloc('formes.bin'); H={}
    V,T,F=obj(D+'3dobjs/base.obj','body'); v=array('f',[c*.1 for p in V for c in p]); iv,uv,tri=coins(T,F); H['base']={'n':len(V),'v':w(v),'iv':w(iv),'uv':w(uv),'tri':w(tri)}
    # cibles
    L=[]
    for p in glob.glob(D+'targets/macrodetails/**/*.target',recursive=True)+glob.glob(D+'targets/breast/*cup*.target'):
        n=os.path.basename(p)[:-7]
        if re.search('baby|child',n): continue
        if 'cup' in n and not n.endswith('averagefirmness'): continue
        L.append((n,p))
    S=['head-fat','head-age','head-round','head-square','head-oval','head-triangular','forehead-scale-vert','forehead-trans','eyebrows-angle','eyebrows-trans','nose-scale-horiz','nose-scale-vert','nose-scale-depth','nose-hump','nose-point','nose-volume','mouth-scale-horiz','mouth-lowerlip-volume','mouth-upperlip-volume','mouth-angles','chin-width','chin-height','chin-prominent','chin-bones','torso-vshape','hip-scale-horiz','stomach-tone','buttocks-volume','neck-double','r-eye-scale','l-eye-scale','r-eye-corner2','l-eye-corner2','r-eye-trans','l-eye-trans','r-eye-bag','l-eye-bag','r-cheek-bones','l-cheek-bones','r-cheek-volume','l-cheek-volume','r-ear-scale','l-ear-scale','r-ear-wing','l-ear-wing','r-upperarm-muscle','l-upperarm-muscle']
    for s in S:
        for p in glob.glob(D+f'targets/*/{s}.target')+[q for x in ('decr','incr','down','up','in','out','backward','forward') for q in glob.glob(D+f'targets/*/{s}-{x}.target')]: L.append((os.path.basename(p)[:-7],p))
    for n in ['eye-left-closure','eye-right-closure','mouth-corner-puller','mouth-open','eyebrows-left-up','eyebrows-right-up','eyebrows-left-down','eyebrows-right-down','mouth-depression']: L.append(('expr-'+n,D+f'targets/expression/units/caucasian/{n}.target'))
    H['cibles']={}
    with ProcessPoolExecutor() as ex:
        for n,i,x,k in ex.map(cible,L,chunksize=8): H['cibles'][n]=[w(i)[0],w(x)[0],k]
    # squelette et poids
    s=json.load(open(D+'rigs/default.mhskel')); P={k:b['parent'] for k,b in s['bones'].items()}
    M={'root':'hanche','spine05':'hanche','spine04':'dos1','spine03':'dos2','spine02':'dos3','spine01':'dos3','neck01':'cou','head':'tete','jaw':'machoire'}
    for c,q in (('L','G'),('R','D')):
        M.update({f'pelvis.{c}':'hanche',f'clavicle.{c}':'clav'+q,f'upperarm01.{c}':'bras'+q,f'lowerarm01.{c}':'avant'+q,f'lowerarm02.{c}':'tors'+q,f'wrist.{c}':'main'+q,f'upperleg01.{c}':'cuisse'+q,f'lowerleg01.{c}':'tibia'+q,f'foot.{c}':'pied'+q,f'eye.{c}':'oeil'+q})
        for t in range(1,6): M[f'toe{t}-1.{c}']='orteil'+q
        for d in range(1,6):
            for k in range(1,4): M[f'finger{d}-{k}.{c}']=f'doigt{d}{k}{q}'
    def os_(b):
        while b not in M: b=P[b]
        return M[b]
    R=[('hanche','',None),('dos1','hanche','spine04'),('dos2','dos1','spine03'),('dos3','dos2','spine02'),('cou','dos3','neck01'),('tete','cou','head'),('machoire','tete','jaw')]
    for c,q in (('L','G'),('R','D')):
        R+=[('oeil'+q,'tete','eye.'+c),('clav'+q,'dos3','clavicle.'+c),('bras'+q,'clav'+q,'upperarm01.'+c),('avant'+q,'bras'+q,'lowerarm01.'+c),('tors'+q,'avant'+q,'lowerarm02.'+c),('main'+q,'avant'+q,'wrist.'+c)]
        for d in range(1,6):
            for k in range(1,4): R.append((f'doigt{d}{k}{q}',f'doigt{d}{k-1}{q}' if k>1 else 'main'+q,f'finger{d}-{k}.{c}'))
        R+=[('cuisse'+q,'hanche','upperleg01.'+c),('tibia'+q,'cuisse'+q,'lowerleg01.'+c),('pied'+q,'tibia'+q,'foot.'+c),('orteil'+q,'pied'+q,'toe2-1.'+c)]
    J=lambda b,e:s['joints'][s['bones'][b][e]]; N=[r[0] for r in R]
    H['os']=[{'nom':a,'parent':p,'tete':J(b,'head') if b else J('upperleg01.L','head')+J('upperleg01.R','head'),'bout':J(b,'tail') if b else J('spine04','head')} for a,p,b in R]
    W=[{} for _ in V]
    for b,l in json.load(open(D+'rigs/default_weights.mhw'))['weights'].items():
        k=N.index(os_(b))
        for i,x in l: W[i][k]=W[i].get(k,0)+x
    def quatre(d):
        t=sorted(d.items(),key=lambda z:-z[1])[:4]; z=sum(x for _,x in t) or 1; t=[(k,x/z) for k,x in t] or [(0,1.)]; return t+[(0,0.)]*(4-len(t))
    bo=array('i');bw=array('f')
    for d in W:
        for k,x in quatre(d): bo.append(k); bw.append(x)
    H['base'].update(bo=w(bo),bw=w(bw))
    # vetements, cheveux, yeux...
    H['pieces']={}
    def piece(nom,p,genre):
        dos=os.path.dirname(p); I=array('i');B=array('f');Of=array('f');sc={};ef=[];etat='';of=mat=None
        for l in open(p,encoding='utf-8',errors='replace'):
            q=l.split()
            if not q or q[0][0]=='#': continue
            if q[0]=='verts': etat='v'; continue
            if q[0]=='delete_verts': etat='d'; continue
            if q[0] in ('x_scale','y_scale','z_scale'): sc[q[0][0]]=[int(q[1]),int(q[2]),float(q[3])*.1]; continue
            if q[0]=='obj_file': of=q[1]; continue
            if q[0]=='material': mat=q[1]; continue
            if etat=='v' and re.match(r'^\d+$',q[0]):
                if len(q)>=9: I.extend(map(int,q[:3])); B.extend(map(float,q[3:6])); Of.extend(float(x)*.1 for x in q[6:9])
                else: I.extend((int(q[0]),)*3); B.extend((1.,0.,0.)); Of.extend((0.,0.,0.))
            elif etat=='d':
                k=0
                while k<len(q):
                    if k+2<len(q) and q[k+1]=='-': ef.append([int(q[k]),int(q[k+2])]); k+=3
                    else: ef.append([int(q[k])]*2); k+=1
        vv,t,f=obj(os.path.join(dos,of)); iv,uv,tri=coins(t,f); n=len(I)//3; assert len(vv)==n,(nom,len(vv),n); bo=array('i');bw=array('f')
        for k in range(n):
            d={}
            for z in range(3):
                for b,x in W[I[k*3+z]].items(): d[b]=d.get(b,0)+x*max(0,B[k*3+z])
            for b,x in quatre(d): bo.append(b); bw.append(x)
        tx={}
        if mat and os.path.exists(os.path.join(dos,mat)):
            for l in open(os.path.join(dos,mat),errors='replace'):
                q=l.split()
                if len(q)>1 and q[0] in ('diffuseTexture','normalmapTexture','aomapTexture'):
                    src=os.path.join(dos,q[1])
                    if os.path.exists(src): e=q[0][0]; d=f'{nom}_{e}.png'; shutil.copy(src,O+'tex/'+d); tx[e]=d
        H['pieces'][nom]={'genre':genre,'n':n,'ref':w(I),'bar':w(B),'dec':w(Of),'ech':sc,'iv':w(iv),'uv':w(uv),'tri':w(tri),'bo':w(bo),'bw':w(bw),'ef':ef,'tex':tx}
    for g in ('hair','clothes','eyebrows'):
        for p in glob.glob(A+g+'/*/*.thumb'): shutil.copy(p,O+'tex/v_'+os.path.basename(p)[:-6]+'.png')
    for g in ('hair','clothes','eyebrows','eyelashes'):
        for p in sorted(glob.glob(A+g+'/*/*.mhclo')): piece(os.path.basename(os.path.dirname(p)),p,g)
    piece('yeux',A+'eyes/high-poly/high-poly.mhclo','eyes'); piece('dents',A+'teeth/teeth_base/teeth_base.mhclo','teeth')
    for p in glob.glob(A+'eyes/materials/*_eye.png'): shutil.copy(p,O+'tex/iris_'+os.path.basename(p)[:-8]+'.png')
    for p in glob.glob(A+'skins/*/*.png'):
        n=os.path.basename(os.path.dirname(p))
        if 'suit' not in n and 'toon' not in n: shutil.copy(p,O+f'tex/peau_{n}.png')
    json.dump(H,open(O+'formes.json','w')); print(len(H['cibles']),'cibles',len(H['pieces']),'pieces',round(w.p/1e6),'Mo',len(R),'os'); print({k:(v['n'],v['tex']) for k,v in H['pieces'].items() if v['genre'] in('hair','clothes','teeth','eyes')}); print(sorted(os.listdir(O+'tex'))[-32:])
if __name__=='__main__': main()

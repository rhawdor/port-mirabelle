shader_type canvas_item;
render_mode unshaded;
uniform int quoi = 0;
uniform int passe = 0; // 0 couleur, 1 normale, 2 rugosite
uniform float relief = 4.0;
float h1(vec2 p, vec2 per){ p = mod(p, per); vec3 q = fract(vec3(p.xyx) * vec3(.1031,.1030,.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float br(vec2 p, vec2 per){ vec2 i = floor(p), f = fract(p); f = f*f*(3.-2.*f); return mix(mix(h1(i,per),h1(i+vec2(1,0),per),f.x),mix(h1(i+vec2(0,1),per),h1(i+vec2(1,1),per),f.x),f.y); }
float fb(vec2 p, vec2 per){ float s=0.,a=.5; for(int i=0;i<5;i++){ s+=a*br(p,per); p*=2.; per*=2.; a*=.5; } return s; }
float feuille(vec2 p, vec2 c, float a, float l){ p-=c; float s=sin(a),k=cos(a); p=vec2(k*p.x+s*p.y,-s*p.x+k*p.y); float t=p.x/l; if(t<0.||t>1.) return 0.; float w=l*.24*sin(3.14159*pow(t,.75)); float d=w-abs(p.y); return smoothstep(0.,.004,d)*(1.-.45*smoothstep(.004,.0,abs(p.y))); }
// texture bois : fil dans le sens x
vec4 fil(vec2 p, vec2 per, float g){ float n = fb(p*vec2(2.,18.),per*vec2(2.,18.)); float a = br(p*vec2(1.,5.)+n*.6,per*vec2(1.,5.)); float cernes = .5+.5*sin((a*9.+n*3.)*6.283); float pores = smoothstep(.62,.8,br(p*vec2(14.,190.),per*vec2(14.,190.))); return vec4(cernes,n,pores,a); }
void mat(vec2 uv, out vec3 c, out float h, out float r){
	c = vec3(.5); h = 0.; r = .8;
	if (quoi == 0) { // parquet : 2,4 m
		vec2 p = uv*vec2(2.,20.); float rg = floor(p.y); p.x += h1(vec2(rg,3.),vec2(20.,99.))*2.; vec2 id = vec2(floor(mod(p.x,2.)),rg); vec2 f = fract(p); float k = h1(id+7.,vec2(99.)), k2 = h1(id+31.,vec2(99.));
		vec4 b = fil(vec2(f.x*1.2+k*40.,f.y*.12*4.+k2*30.),vec2(4096.),0.);
		c = mix(vec3(.62,.41,.235),vec3(.50,.305,.16),b.x*.5+b.y*.4); c *= mix(.74,1.14,k); c = mix(c,c*vec3(1.05,.95,.86),k2); c *= 1.-b.z*.3; c *= .9+.2*fb(uv*6.,vec2(6.));
		vec2 e = min(f,1.-f)*vec2(1.2,.12); float j = smoothstep(.0,.0022,min(e.x,e.y)); c *= mix(.22,1.,j); h = j*.6 - b.z*.12*j + k*.04 - .08*b.x; r = mix(.8,.36+.16*b.y+.16*b.z,j);
	} else if (quoi == 1) { // noyer : 1 m
		vec4 b = fil(uv*4.,vec2(4.),0.); c = mix(vec3(.40,.245,.145),vec3(.235,.13,.075),b.x*.55+b.y*.45); c *= 1.-b.z*.35; c *= .85+.3*fb(uv*3.,vec2(3.)); h = -b.z*.3-b.x*.05; r = .36+b.z*.25+b.y*.14;
	} else if (quoi == 2) { // toile tissee : 25 cm, blanche, teintee ensuite
		vec2 p = uv*84.; vec2 i = floor(p), f = fract(p)-.5; float d = mod(i.x+i.y,2.); float a = d>.5 ? f.y : f.x, l = d>.5 ? f.x : f.y; float v = h1(d>.5?vec2(i.y,1.):vec2(i.x,2.),vec2(84.)); float bo = sqrt(max(0.,1.-a*a*3.6))*(1.-.7*l*l*2.); float n = fb(uv*24.,vec2(24.));
		c = vec3(.80+.2*v)*(.55+.45*bo)*(.86+.24*n); h = bo*.8+n*.15; r = .92;
	} else if (quoi == 3) { // papier peint : 60 cm
		vec3 f0 = vec3(.60,.64,.535), f1 = vec3(.45,.515,.40), f2 = vec3(.74,.73,.61); float n = fb(uv*50.,vec2(50.)); c = f0; float m = 0., m2 = 0.;
		for (int k=0;k<2;k++) for (int gx=-1;gx<=1;gx++) for (int gy=-1;gy<=1;gy++) { vec2 o = vec2(.25+float(k)*.5+float(gx), float(k)*.5+float(gy)); float sg = k==0?1.:-1.; vec2 q = uv-o; for (int i=0;i<9;i++){ float y=float(i)*.1+.05; if (abs(q.y-y)>.25) continue; vec2 t = vec2(sg*.045*sin(y*6.283),y); m = max(m,feuille(q,t,-.75,.15)); m = max(m,feuille(q,t+vec2(0.,.05),3.14159+.75,.15)); } if(q.y>=0.&&q.y<1.) m = max(m, smoothstep(.005,.002,abs(q.x-sg*.045*sin(q.y*6.283)))); float fl = length(q-vec2(.16*sg,.5)); float an = atan(q.y-.5,q.x-.16*sg); m2 = max(m2,smoothstep(.004,-.002,fl-.034-.01*cos(an*5.))); }
		c = mix(c,f1,m*.8); c = mix(c,f2,m2); c *= .93+.12*n; h = m*.12+m2*.16+n*.12; r = .86-m*.1;
	} else if (quoi == 4) { // platre peint
		float n = fb(uv*40.,vec2(40.)), g = fb(uv*5.,vec2(5.)); c = vec3(.90,.875,.82)*(.95+.07*g); h = n*.35; r = .85;
	} else if (quoi == 5) { // tapis entier
		vec2 p = uv-.5; vec2 q = abs(p)*vec2(1.5,1.); float bd = min(.75-q.x,.5-q.y); vec3 R=vec3(.42,.09,.075),B=vec3(.085,.12,.215),O=vec3(.78,.67,.48),G=vec3(.55,.35,.14); c = R; vec2 t = fract(vec2(uv.x*1.5,uv.y)*12.)-.5; 
		float lo = q.x/.52+q.y/.36; c = mix(c,R*.72,step(.4,fract((abs(t.x)+abs(t.y))*2.))*.6); if (lo<1.) c = B; if (lo<.93) c = mix(B,O,step(.72,fract(lo*9.))*.8); if (lo<.55) c = R; if (lo<.5) c = mix(O,R,step(.5,fract(atan(p.y,p.x*1.5)*2.546+lo*2.))); if (lo<.2) c=B; if(lo<.12)c=O;
		vec2 z = abs(t); if (lo>1.05&&z.x+z.y<.2) c = O; if (bd<.13) { c = B; vec2 w = fract(vec2(uv.x*1.5,uv.y)*16.)-.5; float a = abs(w.x)+abs(w.y); if (a<.42) c = G; if (a<.3) c = R; if (a<.14) c = O; } if (bd<.13&&bd>.118||bd<.03&&bd>.018) c = O; if (bd<.018) c = R*.7;
		float n = fb(uv*vec2(300.,200.),vec2(300.,200.)), g = fb(uv*9.,vec2(9.)); c *= .62+.5*n+.28*g; h = n*1.1+step(.13,bd)*.1; r = .97;
	} else if (quoi == 6) { // tableau : le phare
		vec2 p = vec2(uv.x*1.4,1.-uv.y); float t = fb(uv*vec2(40.,70.),vec2(40.,70.)); float w = fb(uv*vec2(5.,9.)+2.,vec2(99.)); c = mix(vec3(.93,.72,.48),vec3(.36,.52,.64),smoothstep(.42,1.,p.y+w*.2)); c = mix(c,vec3(.96,.90,.80),smoothstep(.52,.75,fb(uv*vec2(4.,10.),vec2(99.)))*.75*smoothstep(.45,.6,p.y)); if (p.y<.44) { float v = br(uv*vec2(14.,90.),vec2(99.)); c = mix(vec3(.12,.27,.34),vec3(.42,.58,.58),v*.6+p.y*.6); c = mix(c,vec3(.98,.78,.5),smoothstep(.62,.9,v)*smoothstep(.3,0.,abs(p.x-.45))); } float co = .30+.13*smoothstep(.55,1.4,p.x)+.03*w; if (p.x>.72+w*.12&&p.y<co+.08) c = mix(vec3(.20,.19,.13),vec3(.45,.42,.22),smoothstep(.1,.5,p.y)*w*1.8); float lx = .034*(1.-(p.y-.45)*.5); if (abs(p.x-1.08)<lx&&p.y>.44&&p.y<.78) c = mix(vec3(.92,.88,.80),vec3(.62,.16,.12),step(.5,fract(p.y*8.)))*(p.x<1.08?1.:.72); if (abs(p.x-1.08)<.024&&p.y>=.78&&p.y<.83) c = vec3(1.,.9,.55); if (p.y>=.83&&p.y<.865&&abs(p.x-1.08)<(.865-p.y)) c = vec3(.4,.1,.08); c *= .78+.42*t; h = t*.9; r = .5;
	} else if (quoi == 7) { // herbe
		float n = fb(uv*160.,vec2(160.)), g = fb(uv*7.,vec2(7.)); c = mix(vec3(.13,.21,.06),vec3(.34,.42,.14),n*.7+g*.4); h = n; r = .95;
	}
}
void fragment(){
	vec3 c; float h,r; mat(UV,c,h,r); vec3 o = c;
	if (passe==2) o = vec3(r);
	if (passe==1) { vec3 z; float hx,hy,q; float e = 1./2048.; mat(UV+vec2(e,0.),z,hx,q); mat(UV+vec2(0.,e),z,hy,q); vec3 n = normalize(vec3((h-hx)*relief,(hy-h)*relief,1.)); o = n*.5+.5; }
	COLOR = vec4(o,1.);
}

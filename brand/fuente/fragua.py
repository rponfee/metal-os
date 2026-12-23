# Genera la tipografía de títulos de la web a partir de mapas de píxeles propios.
import struct, sys, math
G={
'A':".XXXXX. XXXXXXX XX...XX XX...XX XXXXXXX XXXXXXX XX...XX XX...XX",
'B':"XXXXXX. XXXXXXX XX...XX XXXXXX. XXXXXX. XX...XX XXXXXXX XXXXXX.",
'C':".XXXXX. XXXXXXX XX...XX XX..... XX..... XX...XX XXXXXXX .XXXXX.",
'D':"XXXXXX. XXXXXXX XX...XX XX...XX XX...XX XX...XX XXXXXXX XXXXXX.",
'E':"XXXXXX XXXXXX XX.... XXXXX. XXXXX. XX.... XXXXXX XXXXXX",
'F':"XXXXXX XXXXXX XX.... XXXXX. XXXXX. XX.... XX.... XX....",
'G':".XXXXXX XXXXXXX XX..... XX.XXXX XX.XXXX XX...XX XXXXXXX .XXXXX.",
'H':"XX...XX XX...XX XX...XX XXXXXXX XXXXXXX XX...XX XX...XX XX...XX",
'I':"XX XX XX XX XX XX XX XX",
'J':"....XX ....XX ....XX ....XX ....XX XX..XX XXXXXX .XXXX.",
'K':"XX...XX XX..XXX XX.XXX. XXXXX.. XXXXX.. XX.XXX. XX..XXX XX...XX",
'L':"XX.... XX.... XX.... XX.... XX.... XX.... XXXXXX XXXXXX",
'M':"XX.....XX XXX...XXX XXXX.XXXX XXXXXXXXX XX.XXX.XX XX..X..XX XX.....XX XX.....XX",
'N':"XX...XX XXX..XX XXXX.XX XXXXXXX XX.XXXX XX..XXX XX...XX XX...XX",
'O':".XXXXX. XXXXXXX XX...XX XX...XX XX...XX XX...XX XXXXXXX .XXXXX.",
'P':"XXXXXX. XXXXXXX XX...XX XX...XX XXXXXXX XXXXXX. XX..... XX.....",
'Q':".XXXXX. XXXXXXX XX...XX XX...XX XX.X.XX XX.XXXX XXXXXX. .XXX.XX",
'R':"XXXXXX. XXXXXXX XX...XX XX...XX XXXXXX. XXXXXX. XX..XXX XX...XX",
'S':".XXXXXX XXXXXXX XX..... XXXXXX. .XXXXXX .....XX XXXXXXX XXXXXX.",
'T':"XXXXXXXX XXXXXXXX ...XX... ...XX... ...XX... ...XX... ...XX... ...XX...",
'U':"XX...XX XX...XX XX...XX XX...XX XX...XX XX...XX XXXXXXX .XXXXX.",
'V':"XX...XX XX...XX XX...XX XX...XX XXX.XXX .XXXXX. ..XXX.. ...X...",
'W':"XX.....XX XX.....XX XX..X..XX XX.XXX.XX XXXXXXXXX XXXX.XXXX XXX...XXX XX.....XX",
'X':"XX...XX XXX.XXX .XXXXX. ..XXX.. ..XXX.. .XXXXX. XXX.XXX XX...XX",
'Y':"XX..XX XX..XX XX..XX XXXXXX .XXXX. ..XX.. ..XX.. ..XX..",
'Z':"XXXXXXX XXXXXXX ....XXX ...XXX. ..XXX.. .XXX... XXXXXXX XXXXXXX",
'0':".XXXX. XXXXXX XX..XX XX..XX XX..XX XX..XX XXXXXX .XXXX.",
'1':"..XX .XXX XXXX ..XX ..XX ..XX ..XX ..XX",
'2':"XXXXX. XXXXXX ....XX .XXXXX XXXXX. XX.... XXXXXX XXXXXX",
'3':"XXXXX. XXXXXX ....XX ..XXX. ..XXX. ....XX XXXXXX XXXXX.",
'4':"XX..XX. XX..XX. XX..XX. XXXXXXX XXXXXXX ....XX. ....XX. ....XX.",
'5':"XXXXXX XXXXXX XX.... XXXXX. XXXXXX ....XX XXXXXX XXXXX.",
'6':".XXXX. XXXXX. XX.... XXXXX. XXXXXX XX..XX XXXXXX .XXXX.",
'7':"XXXXXX XXXXXX ....XX ...XXX ..XXX. ..XX.. ..XX.. ..XX..",
'8':".XXXX. XXXXXX XX..XX .XXXX. .XXXX. XX..XX XXXXXX .XXXX.",
'9':".XXXX. XXXXXX XX..XX XXXXXX .XXXXX ....XX .XXXXX .XXXX.",
'.':".. .. .. .. .. .. XX XX", ',':"... ... ... ... ... .XX .XX XX.",
':':".. XX XX .. .. XX XX ..", '!':"XX XX XX XX XX .. XX XX", '¡':"XX XX .. XX XX XX XX XX",
'?':"XXXXX. XXXXXX ....XX ..XXXX ..XXX. ...... ..XX.. ..XX..",
'¿':"..XX.. ..XX.. ...... .XXX.. XXXX.. XX.... XXXXXX .XXXXX",
'-':".... .... .... XXXX XXXX .... .... ....", '/':"....XX ....XX ...XX. ...XX. ..XX.. ..XX.. XX.... XX....",
}
AC={'Á':'A','É':'E','Í':'I','Ó':'O','Ú':'U'}
P=100
def celdas(s): 
    r=s.split(); assert len(r)==8 and len({len(x) for x in r})==1, s
    return {(x,7-y) for y,l in enumerate(r) for x,c in enumerate(l) if c=='X'}, len(r[0])
gl={}
for k,v in G.items(): gl[k]=celdas(v)
for k,b in AC.items():
    c,w=gl[b]; o=w//2-1; gl[k]=(c|{(o+1,9),(o+2,9),(o,9),(o+1,10),(o+2,10)}-{(o,9)}|{(o,9)},w)
c,w=gl['N']; gl['Ñ']=(c|{(1,10),(2,10),(3,10),(5,10),(6,10),(0,9),(1,9),(3,9),(4,9),(5,9)},w)
gl[' ']=(set(),4)
def contornos(c):
    e={}
    for x,y in c:   # sentido horario con y hacia arriba
        for a,b,v in (((x,y),(x,y+1),(x-1,y)),((x,y+1),(x+1,y+1),(x,y+1)),((x+1,y+1),(x+1,y),(x+1,y)),((x+1,y),(x,y),(x,y-1))):
            if v not in c: e.setdefault(a,[]).append(b)
    out=[]
    while e:
        ini=min(e); p=ini; d=None; cam=[]
        while True:
            ops=e[p]
            if len(ops)>1 and d: # en cruces, doblar a la derecha separa las esquinas
                der=(d[1],-d[0]); n=next((q for q in ops if (q[0]-p[0],q[1]-p[1])==der),ops[0])
            else: n=ops[0]
            ops.remove(n)
            if not ops: del e[p]
            nd=(n[0]-p[0],n[1]-p[1])
            if nd!=d: cam.append(p)
            d=nd; p=n
            if p==ini: break
        out.append(cam)
    return out
orden=['.notdef']+sorted(gl); cm={}
glyf=b'';loca=[0];hm=[];mp=mc=0
for i,n in enumerate(orden):
    if n=='.notdef': c,w=({(x,y) for x in range(5) for y in range(8)},5)
    else:
        c,w=gl[n]; cm[ord(n)]=i
        if n.lower()!=n: cm[ord(n.lower())]=i
    cs=contornos(c); pts=[p for k in cs for p in k]; hm.append(((w+1)*P,(min(p[0] for p in pts)*P if pts else 0)))
    if pts:
        xs=[p[0]*P for p in pts]; ys=[p[1]*P for p in pts]; mp=max(mp,len(pts)); mc=max(mc,len(cs))
        d=struct.pack('>hhhhh',len(cs),min(xs),min(ys),max(xs),max(ys)); t=-1
        for k in cs: t+=len(k); d+=struct.pack('>H',t)
        d+=struct.pack('>H',0)+b'\x01'*len(pts)
        for v in (xs,ys):
            a=0
            for q in v: d+=struct.pack('>h',q-a); a=q
        d+=b'\0'*(-len(d)%4); glyf+=d
    loca.append(len(glyf))
N=len(orden); aw=max(h[0] for h in hm)
segs=[];
for u in sorted(cm): segs.append((u,u,(cm[u]-u)&0xffff))
segs.append((0xffff,0xffff,1)); sc=len(segs); es=int(math.log2(sc)); sr=2*2**es
sub=struct.pack('>HHHHHHH',4,16+8*sc,0,sc*2,sr,es,sc*2-sr)+b''.join(struct.pack('>H',s[1]) for s in segs)+b'\0\0'+b''.join(struct.pack('>H',s[0]) for s in segs)+b''.join(struct.pack('>H',s[2]) for s in segs)+b'\0\0'*sc
noms={1:'Fragua',2:'Regular',3:'Fragua 1',4:'Fragua',5:'Version 1.0',6:'Fragua-Regular'}
rec=b'';st=b''
for k,v in noms.items():
    b=v.encode('utf-16-be'); rec+=struct.pack('>HHHHHH',3,1,0x409,k,len(b),len(st)); st+=b
T={
'head':struct.pack('>IIIIHHQQhhhhHHhhh',0x10000,0x10000,0,0x5F0F3CF5,3,1000,0,0,0,0,aw,1100,0,8,2,1,0),
'hhea':struct.pack('>IhhhHhhhhhhhhhhhH',0x10000,1100,-200,0,aw,0,0,aw,1,0,0,0,0,0,0,0,N),
'maxp':struct.pack('>IHHHHHHHHHHHHHH',0x10000,N,mp,mc,0,0,1,0,0,0,0,0,0,0,0),
'OS/2':struct.pack('>HhHHHhhhhhhhhhhh10sIIII4sHHHhhhHHIIhhHHH',4,600,700,5,0,650,600,0,75,650,600,0,350,50,300,0,b'\0'*10,1,0,0,0,b'MTOS',0x40,min(cm),max(cm),1100,-200,0,1100,200,1,0,800,800,0,32,1),
'hmtx':b''.join(struct.pack('>Hh',*h) for h in hm),
'cmap':struct.pack('>HHHHI',0,1,3,1,12)+sub,
'loca':b''.join(struct.pack('>I',l) for l in loca),'glyf':glyf,
'name':struct.pack('>HHH',0,len(noms),6+len(rec))+rec+st,
'post':struct.pack('>IIhhIIIII',0x30000,0,-100,50,0,0,0,0,0)}
su=lambda b:sum(struct.unpack('>%dI'%(len(b+b'\0'*(-len(b)%4))//4),b+b'\0'*(-len(b)%4)))&0xffffffff
def armar(T):
    n=len(T);e=int(math.log2(n));o=12+16*n;h=struct.pack('>IHHHH',0x10000,n,16*2**e,e,16*n-16*2**e);b=b''
    for t in sorted(T): h+=struct.pack('>4sIII',t.encode(),su(T[t]),o+len(b),len(T[t])); b+=T[t]+b'\0'*(-len(T[t])%4)
    return h+b
f=armar(T); T['head']=T['head'][:8]+struct.pack('>I',(0xB1B0AFBA-su(f))&0xffffffff)+T['head'][12:]
open(sys.argv[1],'wb').write(armar(T)); print(N,'glifos',len(armar(T)),'bytes')

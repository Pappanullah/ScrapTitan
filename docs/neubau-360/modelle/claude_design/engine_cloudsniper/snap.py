import sys, json, struct, numpy as np
from PIL import Image, ImageDraw
b=open(sys.argv[1],'rb').read(); jl=struct.unpack('<I',b[12:16])[0]; J=json.loads(b[20:20+jl]); bo=28+jl
def rd(i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; n={'SCALAR':1,'VEC3':3}[a['type']]
    return np.frombuffer(b, dtype=np.float32 if a['componentType']==5126 else np.uint16, offset=bo+v['byteOffset'], count=a['count']*n).reshape(a['count'],n)
par={}
for i,n in enumerate(J['nodes']):
    for c in n.get('children',[]): par[c]=i
w=lambda i: np.zeros(3) if i is None else np.array(J['nodes'][i].get('translation',[0,0,0]))+w(par.get(i))
tris=[]
for i,n in enumerate(J['nodes']):
    if 'mesh' not in n: continue
    pr=J['meshes'][n['mesh']]['primitives'][0]; pos=rd(pr['attributes']['POSITION'])+w(i); col=rd(pr['attributes']['COLOR_0']); idx=rd(pr['indices']).ravel()
    glow=n['extras']['glow']
    for k in range(0,len(idx),3):
        t=idx[k:k+3]; tris.append((pos[t], col[t].mean(0), glow))
def view(yaw,pitch,S=600):
    cy,sy,cp,sp=np.cos(yaw),np.sin(yaw),np.cos(pitch),np.sin(pitch)
    fwd=-np.array([np.sin(yaw)*cp, sp, -np.cos(yaw)*cp]); right=np.cross(fwd,[0,1,0]); right/=np.linalg.norm(right); up=np.cross(right,fwd)
    L=-fwd+np.array([0,.8,0])+right*-.4; L/=np.linalg.norm(L)
    scale=S/8.4; img=np.full((S,S,3),(170,180,184),np.uint8); z=np.full((S,S),1e9)
    for p,c,g in tris:
        q=p-np.array([0,3.4,0]); X=q@right*scale+S/2; Y=S/2-q@up*scale; D=q@fwd
        n=np.cross(p[1]-p[0],p[2]-p[0]); n/=np.linalg.norm(n)+1e-12
        if n@fwd>0: continue
        sh=1 if g else (1.08 if n@L>.65 else .93 if n@L>.25 else .76 if n@L>-.2 else .62)
        srgb=np.where(c<=.0031308,c*12.92,1.055*np.power(c,1/2.4)-.055); rgb=np.clip(srgb*sh*255,0,255)
        x0,x1=int(max(0,np.floor(X.min()))),int(min(S-1,np.ceil(X.max()))); y0,y1=int(max(0,np.floor(Y.min()))),int(min(S-1,np.ceil(Y.max())))
        if x1<x0 or y1<y0: continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
        den=(Y[1]-Y[2])*(X[0]-X[2])+(X[2]-X[1])*(Y[0]-Y[2])
        if abs(den)<1e-9: continue
        a=((Y[1]-Y[2])*(gx-X[2])+(X[2]-X[1])*(gy-Y[2]))/den; bb=((Y[2]-Y[0])*(gx-X[2])+(X[0]-X[2])*(gy-Y[2]))/den; cc=1-a-bb
        m=(a>=-1e-6)&(bb>=-1e-6)&(cc>=-1e-6); d=a*D[0]+bb*D[1]+cc*D[2]
        sub=z[y0:y1+1,x0:x1+1]; m&=d<sub; sub[m]=d[m]; img[y0:y1+1,x0:x1+1][m]=rgb
    # outline from depth jumps
    dz=(np.abs(np.diff(z,axis=0,prepend=z[:1]))>.25)|(np.abs(np.diff(z,axis=1,prepend=z[:,:1]))>.25); img[dz]=(45,30,35)
    return Image.fromarray(img)
views=[(0,.08),(1.5708,.08),(3.1416,.08),(.62,.22)]
out=Image.new('RGB',(2400,600))
for i,(y,p) in enumerate(views): out.paste(view(y,p),(i*600,0))
out.save(sys.argv[2])

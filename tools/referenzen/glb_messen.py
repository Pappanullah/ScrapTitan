import json,struct,sys,array
def load(p):
    d=open(p,"rb").read()
    jl,jt=struct.unpack("<II",d[12:20]); j=json.loads(d[20:20+jl]); bo=20+jl+8
    return d,j,bo
def acc(d,j,bo,i):
    a=j["accessors"][i]; bv=j["bufferViews"][a["bufferView"]]
    ct={5126:("f",4),5123:("H",2),5125:("I",4),5121:("B",1)}[a["componentType"]]
    n={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]
    arr=array.array(ct[0]); off=bo+bv.get("byteOffset",0)+a.get("byteOffset",0)
    arr.frombytes(d[off:off+a["count"]*n*ct[1]]); return arr,a["count"],n
def world(j):
    # Weltposition je Knoten (nur Translation, Scale/Rotation falls vorhanden ignoriert -> melden)
    par={}
    for i,n in enumerate(j["nodes"]):
        for c in n.get("children",[]): par[c]=i
    def tr(i):
        n=j["nodes"][i]; t=n.get("translation",[0,0,0]); p=par.get(i)
        base=tr(p) if p is not None else [0,0,0]
        return [base[k]+t[k] for k in range(3)]
    return tr,par
def main(p):
    d,j,bo=load(p)
    print(p.split("/")[-1],"bytes",len(d),"| Knoten",len(j["nodes"]),"Meshes",len(j.get("meshes",[])),"Clips",len(j.get("animations",[])),"Skins",len(j.get("skins",[])))
    ex=[(n["name"],n["extras"]) for n in j["nodes"] if "extras" in n]
    print(" extras auf Knoten:",len(ex), ex[:3])
    print(" asset extras:",j["asset"].get("extras"), j["asset"].get("generator"))
    print(" Szene-Wurzeln:",[j["nodes"][i]["name"] for i in j["scenes"][0]["nodes"]])
    tr,par=world(j)
    mn=[1e9]*3; mx=[-1e9]*3; tot=0; idx=False
    rows=[]
    for i,n in enumerate(j["nodes"]):
        if "mesh" not in n: continue
        t=tr(i); pt=0; vc=0
        for pr in j["meshes"][n["mesh"]]["primitives"]:
            pos,cnt,_=acc(d,j,bo,pr["attributes"]["POSITION"])
            if "indices" in pr:
                idx=True; _,ic,_=acc(d,j,bo,pr["indices"]); pt+=ic//3
            else: pt+=cnt//3
            vc+=cnt
            for v in range(cnt):
                for k in range(3):
                    x=pos[v*3+k]+t[k]; mn[k]=min(mn[k],x); mx[k]=max(mx[k],x)
        tot+=pt
        depth=0; q=i
        while q in par: q=par[q]; depth+=1
        rows.append((n["name"],pt,vc,depth,[round(x,2) for x in n.get("translation",[0,0,0])],"scale" in n,"rotation" in n))
    print(" indiziert:",idx," Dreiecke gesamt:",tot," Teile mit Mesh:",len(rows))
    print(" Box",[round(mx[k]-mn[k],2) for k in range(3)],"min",[round(x,3) for x in mn],"max",[round(x,3) for x in mx])
    for r in rows: print("  ",r)
    print(" Materialien:",[(m["name"],[round(x,2) for x in m.get("emissiveFactor",[])]) for m in j["materials"]][:12])
    for a in j.get("animations",[]):
        ch=a["channels"]; sm=a["samplers"]
        t,_,_=acc(d,j,bo,sm[0]["input"])
        print("  Clip",a.get("name"),"Kanaele",len(ch),"Dauer",round(max(t),2))
if __name__=="__main__":
    for p in sys.argv[1:]: main(p); print()

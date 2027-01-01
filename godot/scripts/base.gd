# Gestes captures et recherche de mouvement : une seule base pour tous
class_name Base
const TT:=[6,12,20]
const ND:=27
const BL:=16
const PO:=[1,1,1,1,1,1,1.35,1.35,1.35,1.35,1.35,1.35,.8,.8,.8,.8,.8,.8,.9,.9,.9,.9,.9,.9,1,1,1]
static var pret:=false
static var clips:={}
static var os_:Array
static var ib:={}
static var par:PackedInt32Array
static var han:float
static var haut:PackedFloat32Array
static var N:int
static var F:PackedFloat32Array
static var E:PackedFloat32Array
static var rc:PackedFloat32Array
static var aq:Array[PackedVector4Array]
static var aos:PackedInt32Array
static var ami:PackedInt32Array
static var S:Array
static var seg:PackedInt32Array
static var ok:PackedByteArray
static var bas:PackedFloat32Array
static var hau:PackedFloat32Array
static var plein:PackedByteArray
static var nb:int
static var arr:PackedByteArray
static var sty:PackedByteArray
static var bou:PackedByteArray
static func lire(p:String)->Variant:return JSON.parse_string(FileAccess.get_file_as_string(p))
static func suiv(f:int,n:=1)->int:
	var s:Array=S[seg[f]]
	return int(s[1])+(f-int(s[1])+n)%int(s[2]) if s[3] else mini(int(s[1])+int(s[2])-1,f+n)
static func charge(H:Array)->void:
	if pret:return
	pret=true;var j:Dictionary=lire("res://mesh/gestes.json");os_=j.os;par=PackedInt32Array(j.par);han=j.han;var n:=os_.size();var br:=FileAccess.get_file_as_bytes("res://mesh/gestes_f.bin")
	for i in n:ib[os_[i]]=i
	haut.resize(n)
	for i in n:
		var x:String=os_[i];haut[i]=0.0 if x=="root" or x.begins_with("pelvis")or x.begins_with("upperleg")or x.begins_with("lowerleg")or x.begins_with("foot")else .35 if x=="spine05" else .7 if x=="spine04" else 1.0
	for k in j.clips:
		var c:Dictionary=j.clips[k];var f:=int(c.f)
		if c.has("r"):c.q=br.slice(int(c.r),int(c.r)+f*n*16).to_vector4_array()
		c.f=f;c.nom=k;c.duree=(f-1)/float(c.fps);c.d=PackedFloat32Array(c.d)
		if c.has("m"):c.m=PackedFloat32Array(c.m)
		if c.has("k"):c.k=PackedByteArray(c.k)
		clips[k]=c
	br=FileAccess.get_file_as_bytes("res://mesh/allure.bin");var h:Dictionary=lire("res://mesh/allure.json");N=int(h.n);var no:int=h.os.size();var t:=int(h.r);rc=br.slice(t,t+N*28).to_float32_array();S=h.seg;seg.resize(N)
	for x in h.os:aos.append(ib[x]);var y:String=x;ami.append(h.os.find(y.substr(0,y.length()-1)+("R" if y.ends_with("L") else "L") if y.ends_with(".L")or y.ends_with(".R")else y))
	for i in S.size():
		for f in range(int(S[i][1]),int(S[i][1])+int(S[i][2])):seg[f]=i
		var e:=(int(S[i][1])+int(S[i][2])-1)*7;arr.append(1 if not S[i][3] and Vector2(rc[e+3],rc[e+4]).length()<.3 else 0);sty.append(1 if S[i][4] else 0);bou.append(1 if S[i][3] else 0)
	var af:=FileAccess.get_file_as_bytes("res://mesh/allure_f.bin")
	for k in no:aq.append(af.slice(k*N*16,(k+1)*N*16).to_vector4_array())
	# criteres calcules une fois sur le poste de travail, relus ensuite
	if FileAccess.file_exists("res://mesh/criteres.bin"):
		var b:=FileAccess.open("res://mesh/criteres.bin",FileAccess.READ);F=b.get_var();E=b.get_var();ok=b.get_var();bas=b.get_var();hau=b.get_var();plein=b.get_var();nb=plein.size()
	else:criteres(H,h.os)
static func criteres(H:Array,osn:Array)->void:
	F.resize(N*2*ND);ok.resize(N);var pi:=PackedFloat32Array();pi.resize(N*6);var ch:=[]
	for s in["L","R"]:
		var c:=[]
		for x in["root","pelvis."+s,"upperleg01."+s,"upperleg02."+s,"lowerleg01."+s,"lowerleg02."+s,"foot."+s]:c.append([osn.find(x),ib[x]*3])
		ch.append(c)
	for f in N:for s in 2:
		var p:=Vector3.ZERO;var w:=Quaternion.IDENTITY;var pb:=0
		for k in 7:
			var b:int=ch[s][k][1];var hp:=Vector3(H[b],H[b+1],H[b+2])
			if k==0:p=hp+Vector3(rc[f*7],rc[f*7+1],rc[f*7+2])
			else:p+=w*(hp-Vector3(H[pb],H[pb+1],H[pb+2]))
			pb=b;var v:=aq[ch[s][k][0]][f];w=(w*Quaternion(v.x,v.y,v.z,v.w)).normalized()
		pi[f*6+s*3]=p.x;pi[f*6+s*3+1]=p.y;pi[f*6+s*3+2]=p.z
	for f in N:
		var s:Array=S[seg[f]];var fin:=int(s[1])+int(s[2])-1;var ar:=Vector2(rc[fin*7+3],rc[fin*7+4]).length()<.25;ok[f]=0 if s[0]in["marche","p_marche3","course","sprint"]else 1 if s[3] or fin-f>13 or(ar and fin-f>1)else 0
		var x:=0.0;var z:=0.0;var y:=0.0;var g:=f;var o:=f*ND;var c:=0
		for k in range(1,TT[2]+1):
			var vx:=rc[g*7+3];var vz:=rc[g*7+4];x+=(vx*cos(y)+vz*sin(y))/30;z+=(vz*cos(y)-vx*sin(y))/30;y+=rc[g*7+5]/30;g=suiv(g)
			if k==TT[c]:F[o+c*2]=x;F[o+c*2+1]=z;F[o+6+c*2]=sin(y);F[o+7+c*2]=cos(y);c+=1
		var a:=maxi(int(s[1]),f-1);var b:=mini(fin,f+1);var d:=(b-a)/30.0
		for k in 6:F[o+12+k]=pi[f*6+k];F[o+18+k]=(pi[b*6+k]-pi[a*6+k])/d
		F[o+24]=rc[f*7+3];F[o+25]=(rc[b*7+1]-rc[a*7+1])/d;F[o+26]=rc[f*7+4]
	for f in N:
		var a:=f*ND;var b:=(f+N)*ND
		for k in range(0,12,2):F[b+k]=-F[a+k];F[b+k+1]=F[a+k+1]
		for u in[12,18]:for k in 3:var s:=1.0 if k else -1.0;F[b+u+k]=F[a+u+3+k]*s;F[b+u+3+k]=F[a+u+k]*s
		F[b+24]=-F[a+24];F[b+25]=F[a+25];F[b+26]=F[a+26]
	E.resize(ND)
	for G in[[0,6],[6,12],[12,18],[18,24],[24,27]]:
		var t:=0.0
		for k in range(G[0],G[1]):
			var m:=0.0;var v:=0.0
			for f in 2*N:m+=F[f*ND+k]
			m/=2*N
			for f in 2*N:v+=pow(F[f*ND+k]-m,2)
			t+=sqrt(v/(2*N))
		t/=G[1]-G[0]
		for k in range(G[0],G[1]):E[k]=PO[k]/t
	for f in 2*N:for k in ND:F[f*ND+k]*=E[k]
	nb=ceili(N/float(BL))*2;bas.resize(nb*ND);bas.fill(1e9);hau.resize(nb*ND);hau.fill(-1e9);plein.resize(nb)
	for g in 2*N:
		var m:=1 if g>=N else 0;var f:=g-m*N
		if not ok[f]:continue
		var b:=f/BL+m*nb/2;plein[b]=1
		for k in ND:var v:=F[g*ND+k];bas[b*ND+k]=minf(bas[b*ND+k],v);hau[b*ND+k]=maxf(hau[b*ND+k],v)
	var w:=FileAccess.open("res://mesh/criteres.bin",FileAccess.WRITE)
	if w:
		for v in[F,E,ok,bas,hau,plein]:w.store_var(v)

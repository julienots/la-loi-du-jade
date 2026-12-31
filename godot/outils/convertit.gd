# Donnees du jeu -> ressources Godot. godot --headless --path . -s outils/convertit.gd
extends SceneTree
const W="/home/user/la-loi-du-jade/web/data/"
var F:PackedByteArray; var o:=0; var h
func lit(n:String)->void:
	F=FileAccess.get_file_as_bytes(W+n+".bin")
	if F[0]==0x1f and F[1]==0x8b: F=F.decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
	var l:=F.decode_u32(0); o=4+l; h=JSON.parse_string(F.slice(4,4+l).get_string_from_utf8())
func f32(a:int,n:int)->PackedFloat32Array: return F.slice(o+a,o+a+n*4).to_float32_array()
func idx(a:int,n:int,i4:bool)->PackedInt32Array:
	var I:PackedInt32Array
	if i4: I=F.slice(o+a,o+a+n*4).to_int32_array()
	else:
		I.resize(n)
		for i in n: I[i]=F.decode_u16(o+a+i*2)
	for i in range(0,n,3): var t:=I[i+1]; I[i+1]=I[i+2]; I[i+2]=t
	return I
# sommets compacts des batiments et arbres : position, matiere, normale, ombre, teinte, vent
func geo(e:Dictionary,feuille:=false)->Array:
	var n:=int(e.n); var P:=PackedVector3Array(); var N:=PackedVector3Array(); var C:=PackedColorArray(); var U:=PackedVector2Array(); var U2:=PackedVector2Array()
	P.resize(n);N.resize(n);C.resize(n);U.resize(n);U2.resize(n)
	var p:=o+int(e.p); var q:=o+int(e.no); var c:=o+int(e.c); var u:=o+int(e.u); var s:float=e.s
	for i in n:
		P[i]=Vector3(F.decode_s16(p+i*8),F.decode_s16(p+i*8+2),F.decode_s16(p+i*8+4))/32767.0*s
		var m:=F.decode_s16(p+i*8+6)
		N[i]=Vector3(F.decode_s8(q+i*4),F.decode_s8(q+i*4+1),F.decode_s8(q+i*4+2)).normalized()
		C[i]=Color(F[c+i*4]/255.0,F[c+i*4+1]/255.0,F[c+i*4+2]/255.0,maxf(0,F.decode_s8(q+i*4+3)/127.0))
		U[i]=Vector2(F.decode_s16(u+i*4),F.decode_s16(u+i*4+2))*(1.0/8000.0 if m>31 else 0.005)
		U2[i]=Vector2(m,F[c+i*4+3]/255.0)
	var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[3]=C;A[4]=U;A[5]=U2;A[12]=idx(int(e.i),int(e.ni),bool(e.i4))
	return A
const VIS:=["bouche","clin","triste","colere","sourire"]
func maille(A:Array,lods:bool,nom:String,fl:=0,formes:=[])->ArrayMesh:
	var im:=ImporterMesh.new()
	if formes.size():
		im.set_blend_shape_mode(Mesh.BLEND_SHAPE_MODE_NORMALIZED)
		for x in VIS:im.add_blend_shape(x)
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,formes,{},null,nom,fl)
	if lods: im.generate_lods(25,60,[])
	return im.get_mesh()
var dos:="res://mesh/"
func garde(r:Resource,n:String)->void:
	var e:=ResourceSaver.save(r,dos+n+".res",ResourceSaver.FLAG_COMPRESS)
	if e: printerr(n," ",e)
func _init()->void:
	var quoi:=OS.get_cmdline_user_args()
	for q in quoi: call(q)
	quit()
func sol()->void:
	lit("vallee");var n:=641;var H:=PackedFloat32Array();H.resize(n*n)
	for i in n*n: H[i]=F.decode_u16(o+i*2)/65535.0*float(h.ec)+float(h.mi)
	var im:=Image.create_from_data(n,n,false,Image.FORMAT_RF,H.to_byte_array());garde(ImageTexture.create_from_image(im),"hauteur")
	var D:={"B":h.B,"T":[],"Q":[],"riv":h.riv}
	for t in h.T:
		if not (t[0]==2 and Vector2(t[1]-207.4,t[2]-1.3).length()<8.4): D.T.append(t)
	D.Q=h.Q
	var NO:=PackedVector3Array();NO.resize(n*n)
	for j in n: for i in n:
		var gx:=(H[j*n+mini(n-1,i+1)]-H[j*n+maxi(0,i-1)])/2;var gz:=(H[mini(n-1,j+1)*n+i]-H[maxi(0,j-1)*n+i])/2
		NO[j*n+i]=Vector3(-gx,1,-gz).normalized()
	const K:=80;const M:=81
	for cj in 8: for ci in 8:
		var P:=PackedVector3Array();var N:=PackedVector3Array()
		for j in M: for i in M:
			var x:=ci*K+i;var z:=cj*K+j;P.append(Vector3(i,H[z*n+x],j));N.append(NO[z*n+x])
		var B:=[]
		for i in M:B.append(i)
		for j in range(1,M):B.append(j*M+K)
		for i in range(K-1,-1,-1):B.append(K*M+i)
		for j in range(K-1,-1,-1):B.append(j*M)
		for v in B:P.append(P[v]-Vector3(0,3.0,0));N.append(N[v])
		var L:={};var base:PackedInt32Array
		for st:int in [1,2,4,8]:
			var I:=PackedInt32Array()
			for j in range(0,K,st): for i in range(0,K,st):
				var a:=j*M+i;var b:=a+st;var c:=a+st*M;var d:=c+st;I.append_array([a,b,c,b,d,c])
			for i in range(0,B.size()-st,st):
				var a:int=B[i];var b:int=B[i+st];var r:=M*M+i;I.append_array([a,r,b,b,r,r+st])
			if st==1:base=I
			else:L[{2:.10,4:.42,8:1.5}[st]]=I
		var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[12]=base
		var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],L);garde(m,"sol_%d_%d"%[ci,cj])
	var f:=FileAccess.open("res://mesh/vallee.json",FileAccess.WRITE);f.store_string(JSON.stringify(D))
	print("sol")
func batis()->void:
	lit("batis");var K:={}
	for k in h:
		if h[k] is Dictionary and h[k].has("l"):
			K[k]=h[k].K
			for i in 3:
				var A:=geo(h[k].l[i])
				if i<2:A[2]=tangentes(A[0],A[1],A[4],A[12])
				garde(maille(A,false,k),"bati_%s_%d"%[k,i])
			print(k)
	FileAccess.open("res://mesh/murs.json",FileAccess.WRITE).store_string(JSON.stringify(K))
func arbres()->void:
	lit("arbres");var D:={}
	for k in h:
		if not (h[k] is Dictionary and h[k].has("l")):continue
		D[k]=[h[k].min,h[k].max]
		for i in h[k].l.size():
			var A:=geo(h[k].l[i]);garde(maille(A,false,k),"arbre_%s_%d"%[k,i]);print(k,i," ",A[0].size()," ",A[12].size()/3)
	FileAccess.open("res://mesh/arbres.json",FileAccess.WRITE).store_string(JSON.stringify(D))
func perso(nom:String)->void:
	lit(nom);var info:={"H":h.H,"han":h.han,"bas":h.bas,"mailles":[]};dos=OS.get_environment("BRUT")+"/"
	if h.has("poing"):info.poing=h.poing
	if h.has("pans"):info.pans=h.pans
	for m in h.mailles:
		var n:=int(m.n);var p:=f32(int(m.p[0]),n*3);var P:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var C:=PackedColorArray();var J:=PackedInt32Array();var X:=PackedFloat32Array();var u:=f32(int(m.u[0]),n*2)
		var h8:bool=m.has("j2")
		# drape : la forme ajustee du tissu est posee une fois pour toutes
		if m.has("mo"):
			var mo:=f32(int(m.mo[0]),n*3)
			for i in n*3:p[i]+=mo[i]*.72
		for i in n:
			P.append(Vector3(p[i*3],p[i*3+1],p[i*3+2]));var q:=o+int(m.no[0])+i*4;N.append(Vector3(F.decode_s8(q),F.decode_s8(q+1),F.decode_s8(q+2)).normalized());U.append(Vector2(u[i*2],u[i*2+1]))
			var c:=o+int(m.c[0])+i*4;C.append(Color(F[c]/255.0,F[c+1]/255.0,F[c+2]/255.0,F[c+3]/255.0))
			var s:=0.0
			for k in 4:s+=F[o+int(m.w[0])+i*4+k]
			if h8:
				for k in 4:s+=F[o+int(m.w2[0])+i*4+k]
			for k in 4:J.append(F[o+int(m.j[0])+i*4+k]);X.append(F[o+int(m.w[0])+i*4+k]/s)
			if h8:
				for k in 4:J.append(F[o+int(m.j2[0])+i*4+k]);X.append(F[o+int(m.w2[0])+i*4+k]/s)
		var I:=idx(int(m.i[0]),int(m.i[1]),bool(m.i32))
		if m.nom=="cheveux":I=meches(I,n,{"duan":.42,"ancien":.6}.get(nom,.9))
		var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[3]=C;A[4]=U;A[10]=J;A[11]=X;A[12]=I
		if m.nom=="cheveux":A=tasse(A,8 if h8 else 4)
		else:A[2]=tangentes(P,N,U,I)
		var fo:=[]
		if m.has("vi"):
			for k in 5:
				var Q:=PackedVector3Array();Q.resize(n);var b:=o+int(m.vi[0])+k*n*6
				for i in n:Q[i]=P[i]+Vector3(F.decode_s16(b+i*6),F.decode_s16(b+i*6+2),F.decode_s16(b+i*6+4))/32767.0
				var X2:=[];X2.resize(Mesh.ARRAY_MAX);X2[0]=Q;X2[1]=N;X2[2]=A[2];fo.append(X2)
		garde(maille(A,false,m.nom,Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if h8 else 0,fo),nom+"_"+m.nom)
		info.mailles.append([m.nom,m.mat]);print(nom," ",m.nom," ",n," ",I.size()/3)
	FileAccess.open("res://mesh/"+nom+".json",FileAccess.WRITE).store_string(JSON.stringify(info))
func tangentes(P:PackedVector3Array,N:PackedVector3Array,U:PackedVector2Array,I:PackedInt32Array)->PackedFloat32Array:
	var T:=PackedVector3Array();var B:=PackedVector3Array();T.resize(P.size());B.resize(P.size())
	for i in range(0,I.size(),3):
		var a:=I[i];var b:=I[i+1];var c:=I[i+2];var e:=P[b]-P[a];var g:=P[c]-P[a];var u:=U[b]-U[a];var v:=U[c]-U[a];var d:=u.x*v.y-v.x*u.y
		if absf(d)<1e-12:continue
		var t:=(e*v.y-g*u.y)/d;var w:=(g*u.x-e*v.x)/d
		for k in[a,b,c]:T[k]+=t;B[k]+=w
	var R:=PackedFloat32Array();R.resize(P.size()*4)
	for i in P.size():
		var t:=(T[i]-N[i]*N[i].dot(T[i])).normalized()
		if t.length_squared()<.5:t=N[i].cross(Vector3(0,0,1)).normalized() if absf(N[i].z)<.9 else Vector3.RIGHT
		R[i*4]=t.x;R[i*4+1]=t.y;R[i*4+2]=t.z;R[i*4+3]=1.0 if N[i].cross(t).dot(B[i])>=0 else -1.0
	return R
func tasse(A:Array,k:int)->Array:
	var m:={};var O:=[];O.resize(Mesh.ARRAY_MAX);var P:=PackedVector3Array();var N:=PackedVector3Array();var C:=PackedColorArray();var U:=PackedVector2Array();var J:=PackedInt32Array();var X:=PackedFloat32Array();var I:=PackedInt32Array()
	for v:int in A[12]:
		if not m.has(v):
			m[v]=P.size();P.append(A[0][v]);N.append(A[1][v]);C.append(A[3][v]);U.append(A[4][v])
			for q in k:J.append(A[10][v*k+q]);X.append(A[11][v*k+q])
		I.append(m[v])
	O[0]=P;O[1]=N;O[3]=C;O[4]=U;O[10]=J;O[11]=X;O[12]=I;return O
# chevelure : on garde des meches entieres, tirees au sort
func meches(I:PackedInt32Array,n:int,part:float)->PackedInt32Array:
	var p:=PackedInt32Array(range(n))
	var R:=func(a:int)->int:
		while p[a]!=a:p[a]=p[p[a]];a=p[a]
		return a
	for i in range(0,I.size(),3):var a:int=R.call(I[i]);p[R.call(I[i+1])]=a;p[R.call(I[i+2])]=a
	var r:=RandomNumberGenerator.new();r.seed=7;var ch:={};var O:=PackedInt32Array()
	for i in range(0,I.size(),3):
		var a:int=R.call(I[i])
		if not ch.has(a):ch[a]=r.randf()<part
		if ch[a]:O.append_array([I[i],I[i+1],I[i+2]])
	return O
func duan()->void:perso("duan")
func troupe()->void:
	for k in["sbire","lame","colosse"]:perso(k)
func gens1()->void:
	for k in["lan","mei","kai"]:perso(k)
func gens2()->void:
	for k in["gao","tireur","passant","passante","ancien"]:perso(k)
# gestes : heros en brut (inertie maison), ennemis en animations natives
func gestes()->void:
	lit("gestes");var os:Array=h.os;var nb:=os.size();var info:={"os":os,"par":h.par,"han":h.han,"clips":{}};var lib:=AnimationLibrary.new()
	var brut:=PackedByteArray()
	for k in h.clips:
		var c:Dictionary=h.clips[k];var nf:=int(c.f);var e:={"o":brut.size()/2,"f":nf,"fps":c.get("fps",h.fps),"d":c.d}
		for q in["v","impact","portee","touche","m","k"]:
			if c.has(q):e[q]=c[q]
		info.clips[k]=e;brut.append_array(F.slice(o+int(c.o),o+int(c.o)+nf*nb*8))
		if not(k.begins_with("e_")or k.begins_with("p_")or k in["air","coup4","coup3b","calme","parle","genou","garde","onde","sprint"]):continue
		var a:=Animation.new();var fps:float=e.fps;a.length=(nf-1)/fps;a.step=1.0/fps
		if c.has("v")or k.contains("repos")or k.contains("garde")or k in["e_vise","e_peur","e_rend","air","calme","parle","genou"]:a.loop_mode=Animation.LOOP_LINEAR
		var pas:=1
		var t0:=a.add_track(Animation.TYPE_POSITION_3D);a.track_set_path(t0,NodePath("Sq:root"))
		for f in nf:a.position_track_insert_key(t0,f/fps,Vector3(c.d[f*3],c.d[f*3+1],c.d[f*3+2]))
		for j in nb:
			if String(os[j]).begins_with("eye"):continue
			var t:=a.add_track(Animation.TYPE_ROTATION_3D);a.track_set_path(t,NodePath("Sq:"+String(os[j]).replace(".","_")))
			for f in range(0,nf,pas):
				var b:=o+int(c.o)+(f*nb+j)*8;a.rotation_track_insert_key(t,f/fps,Quaternion(F.decode_s16(b),F.decode_s16(b+2),F.decode_s16(b+4),F.decode_s16(b+6)).normalized())
		a.optimize(.002,.002,3);lib.add_animation(k,a)
	garde(lib,"gestes_ennemis");FileAccess.open("res://mesh/gestes.json",FileAccess.WRITE).store_string(JSON.stringify(info))
	FileAccess.open("res://mesh/gestes.bin",FileAccess.WRITE).store_buffer(brut);print("gestes ",brut.size())
	lit("allure");var f2:=FileAccess.open("res://mesh/allure.json",FileAccess.WRITE);f2.store_string(JSON.stringify(h));FileAccess.open("res://mesh/allure.bin",FileAccess.WRITE).store_buffer(F.slice(o))
func ombre()->void:
	for n in["aube","matin","jour","soir","couchant","gris","nuit","lune"]:
		var f:="res://mesh/ombre_%s.raw"%n
		if FileAccess.file_exists(f):garde(ImageTexture.create_from_image(Image.create_from_data(1281,1281,false,Image.FORMAT_RH,FileAccess.get_file_as_bytes(f))),"ombre_"+n);print("ombre ",n)
func paves(A:Array,pas:float)->Dictionary:
	var R:={};var P:PackedVector3Array=A[0];var I:PackedInt32Array=A[12]
	for i in range(0,I.size(),3):
		var c:=(P[I[i]]+P[I[i+1]]+P[I[i+2]])/3;var k:=Vector2i(floori(c.x/pas),floori(c.z/pas))
		if not R.has(k):R[k]=PackedInt32Array()
		R[k].append_array([I[i],I[i+1],I[i+2]])
	var O:={}
	for k in R:
		var m:={};var B:=[];B.resize(Mesh.ARRAY_MAX);var J:=PackedInt32Array();var gar:=PackedInt32Array()
		for v in R[k]:
			if not m.has(v):m[v]=gar.size();gar.append(v)
			J.append(m[v])
		for q in[0,1,3,4,5]:
			if A[q]==null:continue
			var z=A[q].duplicate();z.resize(gar.size())
			for i in gar.size():z[i]=A[q][gar[i]]
			B[q]=z
		B[12]=J;O[k]=B
	return O
func salles()->void:
	lit("salles");var D:={}
	for k in["atelier","auberge","salle"]:
		D[k]=[]
		for l in 2:
			var pv:=paves(geo(h[k].l[l]),6.5)
			for c in pv:
				var A:Array=pv[c]
				if l==0:A[2]=tangentes(A[0],A[1],A[4],A[12])
				var n:="lieu_%s_%d_%d_%d"%[k,l,c.x,c.y];garde(maille(A,false,k),n)
				if l==0:D[k].append([c.x,c.y])
		print(k," ",D[k].size())
	for k in["vantail","lampion"]:
		var A:=geo(h[k].l[0]);A[2]=tangentes(A[0],A[1],A[4],A[12]);garde(maille(A,false,k),"lieu_"+k)
	FileAccess.open("res://mesh/paves.json",FileAccess.WRITE).store_string(JSON.stringify(D))
func b64(s:String)->PackedFloat32Array:return Marshalls.base64_to_raw(s).to_float32_array()
func mdump(e:Dictionary,M:=Transform3D.IDENTITY)->Array:
	var A:=[];A.resize(Mesh.ARRAY_MAX);var p:=b64(e.position[1]);var q:=b64(e.normal[1]);var n:=p.size()/3;var P:=PackedVector3Array();var N:=PackedVector3Array();var nb:=M.basis.inverse().transposed()
	for i in n:P.append(M*Vector3(p[i*3],p[i*3+1],p[i*3+2]));N.append((nb*Vector3(q[i*3],q[i*3+1],q[i*3+2])).normalized())
	A[0]=P;A[1]=N;var U:=PackedVector2Array();var U2:=PackedVector2Array();var C:=PackedColorArray()
	if e.has("uv"):
		var u:=b64(e.uv[1])
		for i in n:U.append(Vector2(u[i*2],u[i*2+1]))
		A[4]=U
	if e.has("color"):
		var c:=b64(e.color[1])
		for i in n:C.append(Color(c[i*3],c[i*3+1],c[i*3+2]))
	if e.has("aux"):
		var a:=b64(e.aux[1])
		for i in n:U2.append(Vector2(a[i*3],a[i*3+1]));C[i].a=clampf(a[i*3+2],0,1)
		A[5]=U2
	if C.size():A[3]=C
	var I:=Marshalls.base64_to_raw(e.i).to_int32_array();var inv:=M.basis.determinant()>0
	if inv:
		for i in range(0,I.size(),3):var t:=I[i+1];I[i+1]=I[i+2];I[i+2]=t
	A[12]=I;return A
func ajoute(R:Array,A:Array)->Array:
	if R.is_empty():return A
	var n:int=R[0].size()
	for q in[0,1,3,4,5]:
		if R[q]!=null:R[q].append_array(A[q])
	for v in A[12]:R[12].append(v+n)
	return R
func dump()->void:
	var D:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("DUMP")+"/dump.json"));var X:={}
	for k in["lampes","B","C","dojo","roue","haut","col","grav"]:X[k]=D[k]
	X.lieux={};X.meubles={}
	for k in D.lieux:
		var L:Dictionary=D.lieux[k];X.lieux[k]={}
		for q in L:
			if q!="mv":X.lieux[k][q]=L[q]
		var pv:=paves(mdump(L.mv),6.5);X.meubles[k]=[]
		for c in pv:var A:Array=pv[c];A[2]=tangentes(A[0],A[1],A[4],A[12]);garde(maille(A,false,k),"meuble_%s_%d_%d"%[k,c.x,c.y]);X.meubles[k].append([c.x,c.y])
	var G:={};X.coffre={"nids":D.coffre.nids,"c":D.coffre.c,"loq":D.coffre.loq,"sceau":D.coffre.sceau,"part":[]}
	for p in D.coffre.part:
		var m:Array=p[2];var T:=Transform3D(Vector3(m[0],m[1],m[2]),Vector3(m[4],m[5],m[6]),Vector3(m[8],m[9],m[10]),Vector3(m[12],m[13],m[14]));var k:String=p[0]+"_"+p[1];G[k]=ajoute(G.get(k,[]),mdump(p[3],T))
	for k in G:var A:Array=G[k];A[2]=tangentes(A[0],A[1],A[4],A[12]);garde(maille(A,A[12].size()>9000,k),"coffre_"+k);X.coffre.part.append(k.split("_"));print("coffre ",k," ",A[12].size()/3)
	for k in D.vie:
		if D.vie[k] is Dictionary:garde(maille(mdump(D.vie[k]),false,k),"vie_"+k)
	X.objets=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("DUMP")+"/objets.json"))
	FileAccess.open("res://mesh/lieux.json",FileAccess.WRITE).store_string(JSON.stringify(X));print("dump")
func objets()->void:
	lit("objets");var L=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("DUMP")+"/objets.json"));var co=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("DUMP")+"/couches.json"));var us:={};var D:={}
	for a in L:us[a[0]]=1
	for m in h.L:
		if not us.has(m.nom):continue
		D[m.nom]=[m.dim,m.al,m.has("l1")and m.l1!=null]
		for l in(2 if D[m.nom][2] else 1):
			var e:Dictionary=m if l==0 else m.l1;var n:=int(e.n);var p:=f32(int(e.p),n*3);var u:=f32(int(e.u),n*2);var P:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var U2:=PackedVector2Array()
			for i in n:
				var q:=o+int(e.no)+i*4;P.append(Vector3(p[i*3],p[i*3+1],p[i*3+2]));N.append(Vector3(F.decode_s8(q),F.decode_s8(q+1),F.decode_s8(q+2)).normalized());U.append(Vector2(u[i*2],u[i*2+1]));U2.append(Vector2(co[str(F[o+int(e.c)+i])],0))
			var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[4]=U;A[5]=U2;A[12]=idx(int(e.i),int(e.ni),bool(e.get("i32",false)));A[2]=tangentes(P,N,U,A[12]);garde(maille(A,false,m.nom),"objet_%s_%d"%[m.nom,l])
	FileAccess.open("res://mesh/objets.json",FileAccess.WRITE).store_string(JSON.stringify(D));print("objets ",D.size())
func dragon3d()->void:
	lit("dragon3d")
	for k in h:
		var e:Dictionary=h[k];var n:=int(e.n);var p:=f32(int(e.p),n*3);var P:=PackedVector3Array();var N:=PackedVector3Array();var C:=PackedColorArray()
		for i in n:
			var q:=o+int(e.no)+i*4;var c:=o+int(e.c)+i*4;P.append(Vector3(p[i*3],p[i*3+1],p[i*3+2]));N.append(Vector3(F.decode_s8(q),F.decode_s8(q+1),F.decode_s8(q+2)).normalized());C.append(Color(F[c]/255.0,F[c+1]/255.0,F[c+2]/255.0,F[c+3]/255.0))
		var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[3]=C;A[12]=idx(int(e.i),int(e.ni),n>65535);var m:=maille(A,true,k);garde(m,"dragon_"+k);print(k," ",A[12].size()/3)

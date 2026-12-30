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
func maille(A:Array,lods:bool,nom:String,fl:=0)->ArrayMesh:
	var im:=ImporterMesh.new();im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,[],{},null,nom,fl)
	if lods: im.generate_lods(25,60,[])
	return im.get_mesh()
func garde(r:Resource,n:String)->void:
	var e:=ResourceSaver.save(r,"res://mesh/"+n+".res",ResourceSaver.FLAG_COMPRESS)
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
	lit(nom);var info:={"H":h.H,"han":h.han,"bas":h.bas,"mailles":[]}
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
		if m.nom=="cheveux":I=meches(I,n,.42)
		var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=P;A[1]=N;A[3]=C;A[4]=U;A[10]=J;A[11]=X;A[12]=I
		if m.nom=="cheveux":A=tasse(A,8 if h8 else 4)
		else:A[2]=tangentes(P,N,U,I)
		garde(maille(A,m.nom not in["yeux","poils","cheveux"],m.nom,Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if h8 else 0),nom+"_"+m.nom)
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
# gestes : heros en brut (inertie maison), ennemis en animations natives
func gestes()->void:
	lit("gestes");var os:Array=h.os;var nb:=os.size();var info:={"os":os,"par":h.par,"han":h.han,"clips":{}};var lib:=AnimationLibrary.new()
	var brut:=PackedByteArray()
	for k in h.clips:
		var c:Dictionary=h.clips[k];var nf:=int(c.f);var e:={"o":brut.size()/2,"f":nf,"fps":c.get("fps",h.fps),"d":c.d}
		for q in["v","impact","portee","touche","m","k"]:
			if c.has(q):e[q]=c[q]
		info.clips[k]=e;brut.append_array(F.slice(o+int(c.o),o+int(c.o)+nf*nb*8))
		if not(k.begins_with("e_")or k in["air"]):continue
		var a:=Animation.new();var fps:float=e.fps;a.length=(nf-1)/fps;a.step=1.0/fps
		if c.has("v")or k.contains("repos")or k.contains("garde")or k in["e_vise","e_peur","e_rend","air"]:a.loop_mode=Animation.LOOP_LINEAR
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
	garde(ImageTexture.create_from_image(Image.create_from_data(1281,1281,false,Image.FORMAT_RH,FileAccess.get_file_as_bytes("res://mesh/ombre.raw"))),"ombre");print("ombre")

# La vallee : relief, batiments, arbres, plantes, herbe, eau, ciel, lumiere
class_name Vallee extends Node3D
const ESP:=["vert","erable","bambou","saule","pin","chene"]
const PET:=["rocher","buisson","fougere"]
var C:=Collisions.new();var D:Dictionary;var rids:=[];var fam:={};var fam_:="";var mb:ShaderMaterial;var mbl:ShaderMaterial;var ma:ShaderMaterial;var mh:Array=[];var soleil:DirectionalLight3D;var env:Environment;var roue:=[];var K:Dictionary;var meshes:={};var tuiles:=[];var qualite:=1;var masque:=PackedFloat32Array();var va_:Image
func tex(n:String)->Texture:return load("res://tex/"+n+".png")
func mat(s:String,o:={})->ShaderMaterial:
	var m:=ShaderMaterial.new();m.shader=load("res://shaders/"+s+".gdshader")
	for k in o:m.set_shader_parameter(k,o[k])
	return m
# des finesses qui se relaient doivent mesurer la distance depuis le meme point : meme boite pour toutes
func boite(L:Array,M:Array)->Array:
	var b:AABB=M[0].get_aabb()
	for m in M:b=b.merge(m.get_aabb())
	for r in L:RenderingServer.instance_set_custom_aabb(r,b)
	return L
func inst(m:Mesh,t:Transform3D,mt:Material,a:float,b:float,ombre:=0)->RID:
	var r:=RenderingServer.instance_create2(m.get_rid(),get_world_3d().scenario);RenderingServer.instance_set_transform(r,t);RenderingServer.instance_geometry_set_material_override(r,mt.get_rid());RenderingServer.instance_geometry_set_visibility_range(r,a,b,0,0,RenderingServer.VISIBILITY_RANGE_FADE_DISABLED);RenderingServer.instance_geometry_set_cast_shadows_setting(r,RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY if ombre else RenderingServer.SHADOW_CASTING_SETTING_OFF);rids.append(r)
	if not fam.has(fam_):fam[fam_]=[]
	fam[fam_].append(r)
	if fam_=="plantes":RenderingServer.instance_set_layer_mask(r,2)
	return r
func charge(etape:Callable)->void:
	va_=(tex("val_a") as Texture2D).get_image()
	D=Base.lire("res://mesh/vallee.json");K=Base.lire("res://mesh/murs.json");C.HM=(load("res://mesh/hauteur.res") as Texture2D).get_image().get_data().to_float32_array();var T:={"tc":tex("val_c"),"tn":tex("val_n")}
	await etape.call(.1);_lumiere();var ms:=mat("sol",{"tc":T.tc,"tn":T.tn,"zones":tex("zones")})
	for j in 8:for i in 8:var m:=MeshInstance3D.new();m.mesh=load("res://mesh/sol_%d_%d.res"%[i,j]);m.material_override=ms;m.position=Vector3(i*80-320,0,j*80-320);m.lod_bias=.85;add_child(m)
	await etape.call(.25);mb=mat("bati",T);mbl=mat("bati_loin",T);ma=mat("arbre",{"tc":T.tc,"tf":tex("feuillage")})
	fam_="maisons"
	for b in D.B:pose(b[0],b[1],b[2],b[3],b[4])
	fam_="garni"
	await etape.call(.45);_garnit();_lanternes();await etape.call(.55);_foret();await etape.call(.75);_herbe();_eau();_lointain();await etape.call(.85)
func pose(n:String,x:float,z:float,ry:float,y:=INF,solide:=true,petit:=false,s:=1.0)->Array:
	if y==INF:y=C.terre(x,z)
	if not meshes.has(n):meshes[n]=[load("res://mesh/bati_%s_0.res"%n),load("res://mesh/bati_%s_1.res"%n),load("res://mesh/bati_%s_2.res"%n)]
	var M:Array=meshes[n];var t:=Transform3D(Basis(Vector3.UP,ry).scaled(Vector3.ONE*s),Vector3(x,y,z));var r:float=M[0].get_aabb().size.length()/2;var a:=r+(3.0 if petit else 5.0);var b:=r+(20.0 if petit else 36.0);var L:=[inst(M[0],t,mb,0,a),inst(M[1],t,mb,a,b),inst(M[2],t,mbl,b,130 if petit else 0),inst(M[2] if petit else M[1],t,mbl,0,r+(12.0 if petit else 26.0),1)];boite(L,M)
	if not solide:return L
	var c:=cos(ry);var q:=sin(ry);var f:=func(p):return Vector2(x+p[0]*c+p[1]*q,z-p[0]*q+p[1]*c)
	for k in K[n]:
		var P:=PackedVector2Array()
		for p in k.p:P.append(f.call(p))
		var o:=C.ajoute(P,y+k.y0,y+k.y1);o.fin=k.has("bas")and k.bas
		if k.has("toit"):
			o.toit=int(k.toit);o.T=k.T;o.H=k.H;o.cr=k.cr;o.ep=k.ep;o.yt=y+k.y
			if o.toit==1:o.o=f.call([0,k.z]);o.n=Vector2(q,c)
			else:o.o=f.call(k.o);o.n=Vector2(k.n[0]*c+k.n[1]*q,-k.n[0]*q+k.n[1]*c)
	return L
func herbe_la(x:float,z:float)->float:return va_.get_pixel(clampi(roundi(x+320),0,640),clampi(roundi(z+320),0,640)).r
func chemin(x:float,z:float)->float:return va_.get_pixel(clampi(roundi(x+320),0,640),clampi(roundi(z+320),0,640)).g
func _garnit()->void:
	var h:=C.terre;pose("pont",9,8.5,-.06,.55)
	var PT:=[Vector2(-112,-4),Vector2(-121,-20),Vector2(-129,-38),Vector2(-137,-49)];var cv:=Curve2D.new()
	for i in 4:var g:Vector2=(PT[mini(3,i+1)]-PT[maxi(0,i-1)])/6;cv.add_point(PT[i],-g,g)
	var L:=cv.get_baked_length();var yc:float=h.call(PT[0].x,PT[0].y);var d:=0.0;var s:=0.0
	while s<L:
		var b:=cv.sample_baked(s);var y:float=h.call(b.x,b.y);var n:=cv.sample_baked(minf(L,s+.3))-cv.sample_baked(maxf(0,s-.3));d+=.06
		if y-yc>.17 and d>.30:pose("marche",b.x,b.y,atan2(n.x,n.y)+PI,y+.06,false,true);yc=y;d=0
		elif d>1.6:yc=minf(yc,y);d=1
		s+=.06
	for t in[.12,.42,.70,.95]:
		var b:=cv.sample_baked(t*L);var n:=(cv.sample_baked(minf(L,t*L+.5))-cv.sample_baked(maxf(0,t*L-.5))).normalized()
		for q in[-1,1]:pose("lanterne",b.x+n.y*q*2.7,b.y-n.x*q*2.7,atan2(n.x,n.y),INF,true,true)
	for b in D.B:
		if b[0]!="dojo":continue
		var ry:float=b[3];var c:=cos(ry);var q:=sin(ry);var t:=func(u,v):return Vector2(b[1]+u*c+v*q,b[2]-u*q+v*c)
		for m in[[-7,10.5,.5],[-7.6,13.4,1.1],[7,10.2,-.4]]:var p:Vector2=t.call(m[0],m[1]);pose("mannequin",p.x,p.y,ry+m[2],INF,true,true)
		for m in[[-3.6,9],[3.6,9],[-9.5,18],[9.5,18]]:var p:Vector2=t.call(m[0],m[1]);pose("lanterne",p.x,p.y,ry,INF,true,true)
		for i in 9:for k in[-1,1]:var p:Vector2=t.call(k*11.6,6.5+i*2.85);pose("muret",p.x,p.y,ry+PI/2,h.call(p.x,p.y)-.05,true,true)
		for i in[0,1,2,5,6,7]:var p:Vector2=t.call(-10.4+i*3,22.8);pose("muret",p.x,p.y,ry,h.call(p.x,p.y)-.05,true,true)
	var rg:=RandomNumberGenerator.new();rg.seed=99
	for b in D.B:
		if not(b[0] in["maison","ferme","duan"])or rg.randf()>.85:continue
		var ry:float=b[3];var c:=cos(ry);var q:=sin(ry);var Dz:float=b[6]/2+4.6;var Lx:float=b[5]/2+1.6;var nm:="muret" if b[0]=="duan" or rg.randf()<.45 else "cloture"
		for S in[[Vector2(-Lx,-b[6]/2+1),Vector2(-Lx,-Dz)],[Vector2(-Lx,-Dz),Vector2(Lx,-Dz)],[Vector2(Lx,-Dz),Vector2(Lx,-b[6]/2+1)]]:
			var v:Vector2=S[1]-S[0];var k:=int(v.length()/3)
			for i in k:
				var e:Vector2=S[0]+v*((i+.5)/k);var x:float=b[1]+e.x*c+e.y*q;var z:float=b[2]-e.x*q+e.y*c
				if h.call(x,z)<.5 or chemin(x,z)>.15 or C.pres(x,z).any(func(o):return x>o.a-.5 and x<o.c+.5 and z>o.b-.5 and z<o.d+.5):continue
				var g:=atan2(-v.y,v.x)+ry
				if absf(h.call(x+cos(g)*1.4,z-sin(g)*1.4)-h.call(x-cos(g)*1.4,z+sin(g)*1.4))>1.6:continue
				pose(nm,x,z,g,h.call(x,z)-(.05 if nm=="muret" else 0.0),true,true)
	for s_ in[-1,1]:
		for m in[[88.6,-224.5,-.16],[98.0,-226.4,-.24]]:pose("rempart",78+(m[0]-78)*s_,m[1],m[2]*s_,41)
		for m in[[110.0,-236.0,PI/2-.25],[112.0,-246.0,PI/2]]:var x:float=78+(m[0]-78)*s_;pose("rempart",x,m[1],m[2] if s_>0 else PI-m[2],maxf(41,h.call(x,m[1])) if h.call(x,m[1])>38 else h.call(x,m[1]))
	for m in[[71,-236],[85,-236],[70,-246],[86,-246]]:pose("lanterne",m[0],m[1],0,INF,true,true)
	pose("ponton",118.5,101,-1.95,-.02);pose("barque",107,99,1.1,-.08,false);pose("barque",103.5,106.5,-.5,-.08,false);pose("ponton",2,92,1.1,-.02);pose("barque",12,101,.3,-.08,false)
	for m in[["puits",53.5,1.5,.5],["charrette",38.5,9.5,.9],["charrette",63.5,4.5,-1.9],["charrette",95,-29.5,2.2],["charrette",-46.5,3.5,.7],["denrees",46.4,-9.6,.25],["denrees",31.2,11.6,2.6],["denrees",57.6,14.6,3.5],["denrees",113.8,-32.2,.2],["puits",-45.5,46.5,1.2],["stele",-42.6,163.2,2.3]]:pose(m[0],m[1],m[2],m[3])
	for b in D.B:if b[0]=="moulin":var c:=cos(b[3]);var q:=sin(b[3]);var p:=Vector3(b[1]-4.7*c,b[4]+1.45,b[2]+4.7*q);roue=[pose("roue",p.x,p.z,b[3],p.y,false),p,b[3]]
	for k in["pont_o","est","nord","sud","maison","lan"]:pass
var garde_:=[]
func _foret()->void:
	var M:=[];var P:=[]
	for e in ESP:M.append([load("res://mesh/arbre_%s_%d.res"%[e,0 if e!="bambou" else 0]),load("res://mesh/arbre_%s_1.res"%e)])
	for e in PET:P.append([load("res://mesh/arbre_%s_%d.res"%[e,0]),load("res://mesh/arbre_%s_1.res"%e)])
	garde_=[M,P] # le moteur ne retient pas les modeles d'une instance directe : sans cela, tous les arbres proches disparaissent
	var dim:Array=Base.lire("res://mesh/silh.json");var ra:=[];var cy:=[]
	for d in dim:ra.append(d[0]);cy.append(d[1])
	# arbres : vrais modeles pres du regard, silhouettes photographiees au loin
	var casesT:={}
	fam_="arbres"
	for t in D.T:
		var e:=int(t[0]);var x:float=t[1];var z:float=t[2];var s:float=t[3];var y:=C.terre(x,z);var tf:=Transform3D(Basis(Vector3.UP,t[4]).scaled(Vector3.ONE*s),Vector3(x,y-.05,z));var por:=36.0 if e==2 else 46.0
		boite([inst(M[e][0],tf,ma,0,9 if e!=2 else 7),inst(M[e][1],tf,ma,9 if e!=2 else 7,por),inst(M[e][1],tf,ma,0,32,1)],M[e]);var n:=6;var rr:=(.45 if e==2 else .30 if e==4 else .26)*s;var cc:=PackedVector2Array()
		for i in n:cc.append(Vector2(x+cos(i*TAU/n)*rr,z+sin(i*TAU/n)*rr))
		var o:=C.ajoute(cc,y-1,y+(3 if e==2 else 4));o.fin=true;var k:=Vector2i(floori((x+320)/128),floori((z+320)/128))
		if not casesT.has(k):casesT[k]=[]
		casesT[k].append([Vector3(x,y+cy[e]*s-.05,z),Color(t[4],e,ra[e]*s/20.0,por-1.5)])
	var qm:=QuadMesh.new();qm.size=Vector2(2,2);var msi:=mat("silhouette",{"ts":load("res://tex/silhouettes.png") if ResourceLoader.exists("res://tex/silhouettes.png") else null})
	for k in casesT:
		var L:Array=casesT[k];var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=qm;mm.instance_count=L.size();var bb:=AABB(L[0][0],Vector3.ZERO)
		for i in L.size():mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,L[i][0]));mm.set_instance_custom_data(i,L[i][1]);bb=bb.expand(L[i][0])
		var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.material_override=msi;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;mi.custom_aabb=bb.grow(14);add_child(mi)
	fam_="plantes"
	for q in D.Q:
		var e:=int(q[0]);var x:float=q[1];var z:float=q[2];var s:float=q[3];var y:=C.terre(x,z);var tf:=Transform3D(Basis(Vector3.UP,q[4]).scaled(Vector3.ONE*s),Vector3(x,y-(0.0 if e else .12*s),z));var por:=(75.0 if e==0 else 34.0)*minf(1.6,.5+s*.6)
		boite([inst(P[e][0],tf,ma,0,7),inst(P[e][1],tf,ma,7,por)],P[e])
		if e<2 and s>.5:inst(P[e][1],tf,ma,0,16,1)
		if e==0 and s>.8:
			var c:=cos(q[4]);var w:=sin(q[4]);var pp:=PackedVector2Array()
			for u in[[-.52,-.44],[.52,-.44],[.52,.44],[-.52,.44]]:pp.append(Vector2(x+(u[0]*c+u[1]*w)*s,z+(-u[0]*w+u[1]*c)*s))
			C.ajoute(pp,y-1,y+.5*s)
func _tuile(n:int,nt:int,T:float,sd:int,pas:float)->ArrayMesh:
	var rg:=RandomNumberGenerator.new();rg.seed=sd;var V:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var Co:=PackedColorArray();var I:=PackedInt32Array();var tf:=[]
	for i in maxi(1,int(1.0/pas/9)):tf.append(Vector2(rg.randf()*T,rg.randf()*T))
	for i in n:
		var c:Vector2=tf.pick_random() if rg.randf()<.62 else Vector2(-1,-1);var p:=Vector2(rg.randf()*T,rg.randf()*T)
		if c.x>=0:p=c+Vector2.from_angle(rg.randf()*TAU)*.14*sqrt(rg.randf())
		var k:=Color(rg.randf(),rg.randf(),rg.randf(),rg.randf());var o:=V.size()
		for s in nt:
			var t:=s/float(nt)
			for q in[-1,1]:V.append(Vector3(p.x,i*pas,p.y));N.append(Vector3.UP);U.append(Vector2(q,t));Co.append(k)
		V.append(Vector3(p.x,i*pas,p.y));N.append(Vector3.UP);U.append(Vector2(0,1));Co.append(k)
		for s in nt-1:var a:=o+s*2;I.append_array([a,a+2,a+1,a+1,a+2,a+3])
		var a:=o+(nt-1)*2;I.append_array([a,a+2,a+1])
	var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=V;A[1]=N;A[3]=Co;A[4]=U;A[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A);return m
const TH:=4.0
func _herbe()->void:
	# meme loi que la version web : 144 brins par metre carre, tries par rang ; au loin, moins de brins mais plus larges
	mh=[mat("herbe",{"portee":32.0}),mat("herbe",{"portee":64.0,"debut":22.0})];var MM:=[]
	for k in 5:MM.append(_tuile([2300,2150,1450,800,430][k],2 if k==0 else 1,TH,3,1/2300.0))
	for j in 17:for i in 17:
		var m:=MeshInstance3D.new();m.custom_aabb=AABB(Vector3(-.5,-60,-.5),Vector3(5,320,5));m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.layers=2;add_child(m);m.visible=false;tuiles.append(m);m.set_meta("k",Vector2i(i-8,j-8))
	# au dela, de larges touffes jusqu'a 64 m
	var ml:=[_tuile(2600,1,TL_,11,1/36800.0),_tuile(1100,1,TL_,11,1/36800.0)];set_meta("ml",ml)
	for j in 9:for i in 9:
		if Vector2(i-4,j-4).length()>4.6:continue
		var m:=MeshInstance3D.new();m.mesh=ml[0 if Vector2(i-4,j-4).length()<2.3 else 1];m.material_override=mh[1];m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.layers=2;add_child(m);m.visible=false;m.set_meta("k",Vector2i(i-4,j-4));loins.append(m)
	_fleurs()
	set_meta("c2",Vector2i(9999,0))
	set_meta("mm",MM);set_meta("c",Vector2i(9999,0))
	# cases ou il pousse quelque chose, avec leur hauteur
	masque.resize(160*160)
	for j in 160:for i in 160:
		var v:=0.0
		for q in 9:v=maxf(v,va_.get_pixel(mini(640,i*4+(q%3)*2),mini(640,j*4+(q/3)*2)).r)
		masque[j*160+i]=v
func herbe_legere()->void:
	leger=true;set_meta("c",Vector2i(9999,0));set_meta("c2",Vector2i(9999,0));set_meta("c3",Vector2i(9999,0))
var leger:=false
const TL_:=16.0
var fleurs:=[]
const TF_:=8.0
func _fleurs()->void:
	var V:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var U2:=PackedVector2Array();var Co:=PackedColorArray();var I:=PackedInt32Array();var rg:=RandomNumberGenerator.new();rg.seed=21
	for i in 168:
		var n:=Vector3.UP;var c:=Color(rg.randf(),rg.randf(),0,rg.randf()) # la place dans la case tient dans la couleur : le moteur normalise les normales
		var sm:=func(x:float,y:float,z:float,a:float,b:float,g:float)->int:V.append(Vector3(x,y,z));N.append(n);U.append(Vector2(a,b));U2.append(Vector2(g,0));Co.append(c);return V.size()-1
		if i%5<2:
			var o:int=sm.call(-1.,0.,0.,0.,0.,1.);sm.call(1.,0.,0.,1.,0.,1.);sm.call(-1.,.5,0.,0.,.5,1.);sm.call(1.,.5,0.,1.,.5,1.);sm.call(-1.,1.,0.,0.,1.,1.);sm.call(1.,1.,0.,1.,1.,1.);I.append_array([o,o+1,o+2,o+1,o+3,o+2,o+2,o+3,o+4,o+3,o+5,o+4])
		else:
			var a:int=sm.call(-1.,0.,0.,0.,0.,0.);sm.call(1.,0.,0.,0.,0.,0.);sm.call(0.,1.,0.,0.,0.,0.);I.append_array([a,a+1,a+2]);var np:=5+i%3;var o:int=sm.call(0.,1.,0.,0.,0.,2.)
			for k in np:var w:=k/float(np)*TAU;var h_:=.42;var p:int=sm.call(cos(w-h_)*.62,1.,sin(w-h_)*.62,1.,0.,2.);sm.call(cos(w)*1.05,1.,sin(w)*1.05,1.,1.,2.);sm.call(cos(w+h_)*.62,1.,sin(w+h_)*.62,1.,0.,2.);I.append_array([o,p,p+1,o,p+1,p+2])
	var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=V;A[1]=N;A[3]=Co;A[4]=U;A[5]=U2;A[12]=I;var me:=ArrayMesh.new();me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE);var mt:=mat("fleurs",{"tf":tex("feuillage"),"zones":tex("zones")});mh.append(mt)
	for j in 9:for i in 9:
		if Vector2(i-4,j-4).length()>4.3:continue
		var m:=MeshInstance3D.new();m.mesh=me;m.material_override=mt;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.layers=2;add_child(m);m.visible=false;m.set_meta("k",Vector2i(i-4,j-4));fleurs.append(m)
	set_meta("c3",Vector2i(9999,0))
func _suit_f(P:Vector3)->void:
	var c:=Vector2i(floori(P.x/TF_),floori(P.z/TF_))
	if get_meta("c3")==c:return
	set_meta("c3",c)
	for m:MeshInstance3D in fleurs:
		var k:Vector2i=m.get_meta("k")+c;var a:=k*2+Vector2i(80,80);var v:=0.0
		for q in 4:
			var x:=a.x+q%2;var z:=a.y+q/2
			if x>=0 and z>=0 and x<160 and z<160:v=maxf(v,masque[z*160+x])
		m.visible=v>.3 and not leger;if m.visible:var y:=C.terre(k.x*TF_+4,k.y*TF_+4);m.position=Vector3(k.x*TF_,0,k.y*TF_);m.custom_aabb=AABB(Vector3(-.6,y-5,-.6),Vector3(9.2,11,9.2))
var loins:=[]
func _loins(P:Vector3)->void:
	var c:=Vector2i(floori(P.x/TL_),floori(P.z/TL_))
	if get_meta("c2")==c:return
	set_meta("c2",c)
	for m:MeshInstance3D in loins:
		var k:Vector2i=m.get_meta("k")+c;var a:=k*4+Vector2i(80,80);var v:=0.0;var lo:=1e9;var hi:=-1e9
		for q in 16:
			var x:=a.x+q%4;var z:=a.y+q/4
			if x>=0 and z>=0 and x<160 and z<160:v=maxf(v,masque[z*160+x]);var y:=C.terre(k.x*TL_+(q%4)*5,k.y*TL_+(q/4)*5);lo=minf(lo,y);hi=maxf(hi,y)
		m.visible=v>.13 and not leger;if not m.visible:continue
		m.position=Vector3(k.x*TL_,0,k.y*TL_);m.custom_aabb=AABB(Vector3(-.6,lo-2,-.6),Vector3(17.2,hi-lo+4,17.2))
func herbe_suit(P:Vector3)->void:
	_loins(P);_suit_f(P)
	var c:=Vector2i(floori(P.x/TH),floori(P.z/TH))
	if get_meta("c")==c:return
	set_meta("c",c);var MM:Array=get_meta("mm")
	for m:MeshInstance3D in tuiles:
		var k:Vector2i=m.get_meta("k")+c;var a:=k+Vector2i(80,80);var d:Vector2i=m.get_meta("k");var l:=Vector2(d).length()
		if a.x<0 or a.y<0 or a.x>=160 or a.y>=160 or l>(6.0 if leger else 8.4) or masque[a.y*160+a.x]<.05:m.visible=false;continue
		var dn:=maxf(0,l-1.4)*TH*(1.6 if leger else 1.0);var g:=0 if dn<2.4 else 1 if dn<6.8 else 2 if dn<11.0 else 3 if dn<16.5 else 4
		m.mesh=MM[g];m.material_override=mh[0];m.position=Vector3(k.x*TH,0,k.y*TH);var y:=C.terre(k.x*TH+2,k.y*TH+2);m.custom_aabb=AABB(Vector3(-.6,y-3.5,-.6),Vector3(5.2,8,5.2));m.visible=true
func _eau()->void:
	var me:=mat("eau",{"courant":tex("courant"),"rides":tex("rides")});var pm:=PlaneMesh.new();pm.size=Vector2(40,40)
	for j in 16:for i in 16:
		var k:=false
		for q in 121:
			if C.terre(i*40-320+(q%11)*4,j*40-320+(q/11)*4)<0:k=true;break
		if k:var m:=MeshInstance3D.new();m.mesh=pm;m.position=Vector3(i*40-300,0,j*40-300);m.material_override=me;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.layers=2;add_child(m)
	var ce:=PackedVector3Array()
	for j in 40:for i in 40:
		for q in 9:
			if C.terre(i*16-318+(q%3)*6,j*16-318+(q/3)*6)<-.1:ce.append(Vector3(i*16-312,0,j*16-312));break
	miroir=Miroir.new(get_parent(),me,ce);add_child(miroir)
var miroir:Miroir
# la cascade, la brume au ras de l'eau, et les montagnes qui continuent apres la vallee
var nappes:MultiMeshInstance3D
func _lointain()->void:
	var mt:=mat("mont")
	for i in 8:var m:=MeshInstance3D.new();m.mesh=load("res://mesh/mont_%d.res"%i);m.material_override=mt;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.lod_bias=1;add_child(m)
	const NX:=14;const NY:=40;var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var o:=0
	for f in[[0.0,3.4,0.0],[.75,2.2,2.3]]:
		for j in NY+1:
			var t:=float(j)/NY;var y:=55.4*(1-t)-.4*t;var zz:=-290.0;var z:=-292.0
			while z<-268:
				if C.terre(-74.5,z)<y+.2:zz=z;break
				z+=.25
			var a:=maxf(0,t-.02);z=maxf(zz+.7,-289.2+sqrt(a)*11.5+a*2.4)+f[0]
			for i in NX+1:var u:=float(i)/NX*2-1;var w:float=(f[1]+1.4*t)*(1+.10*sin(t*9+f[2]+u*3));st.set_uv(Vector2(u,t));st.set_normal(Vector3.BACK);st.add_vertex(Vector3(-74.6+u*w+.35*sin(t*5+f[2]),y,z+.5*(1-u*u)+.22*sin(u*7+f[2]+t*4)))
		for j in NY:for i in NX:
			var a:=o+j*(NX+1)+i;for q in[a,a+NX+1,a+1,a+1,a+NX+1,a+NX+2]:st.add_index(q)
		o+=(NX+1)*(NY+1)
	var ca:=MeshInstance3D.new();ca.mesh=st.commit();ca.material_override=mat("cascade");ca.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;ca.sorting_offset=2;add_child(ca)
	var al:=RandomNumberGenerator.new();al.seed=9;var L:=[];var R:Array=D.riv
	for i in 20:L.append([Vector3(-74.5+(al.randf()-.5)*15,1+al.randf()*al.randf()*13,-275+al.randf()*17),4+al.randf()*6,1.0])
	for i in 44:var q:Array=R[al.randi()%R.size()];L.append([Vector3(q[0]+(al.randf()-.5)*22,.9+al.randf()*1.6,q[1]+(al.randf()-.5)*22),8+al.randf()*8,0.0])
	for i in 20:L.append([Vector3(56+(al.randf()-.5)*110,1+al.randf()*1.4,118+(al.randf()-.5)*90),11+al.randf()*10,0.0])
	var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;var q:=QuadMesh.new();q.size=Vector2(2,2);mm.mesh=q;mm.instance_count=L.size()
	for i in L.size():mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,L[i][0]));mm.set_instance_custom_data(i,Color(al.randf(),L[i][2],L[i][1],0))
	nappes=MultiMeshInstance3D.new();nappes.multimesh=mm;nappes.material_override=mat("nappe");nappes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;nappes.custom_aabb=AABB(Vector3(-320,-5,-320),Vector3(640,60,640));nappes.sorting_offset=6;add_child(nappes);_nappe()
func _nappe()->void:
	if nappes!=null:(nappes.material_override as ShaderMaterial).set_shader_parameter("force",clampf(h.air[1]*12,0,.34))
const HEURES:={
	"aube":{"az":70,"al":24,"so":[5.0,2.95,1.55],"ze":[.15,.25,.46],"ho":[.86,.60,.44],"ai":[.50,.47,.47],"lu":[1.5,.75,.35],"nu":0.25,"nc":.42,"cl":[1.05,.66,.50],"om":[.26,.23,.32],"air":[.0020,.022],"vent":.45,"ex":2.5,"nuit":.35},
	"matin":{"az":58,"al":30,"so":[3.5,2.75,1.95],"ze":[.11,.24,.52],"ho":[.50,.58,.62],"ai":[.34,.40,.43],"lu":[1.1,.85,.55],"nu":0.45,"nc":.40,"cl":[1.15,1.05,.95],"om":[.40,.45,.54],"air":[.0021,.012],"vent":.6,"ex":2.1,"nuit":0.0},
	"jour":{"az":22,"al":52,"so":[4.0,3.6,2.95],"ze":[.10,.25,.60],"ho":[.46,.60,.74],"ai":[.36,.46,.56],"lu":[.8,.75,.65],"nu":0.55,"nc":.46,"cl":[1.25,1.22,1.18],"om":[.46,.52,.60],"air":[.0015,.002],"vent":.8,"ex":2.02,"nuit":0.0},
	"soir":{"az":-66,"al":29,"so":[4.2,2.25,.98],"ze":[.13,.20,.40],"ho":[.85,.52,.28],"ai":[.52,.37,.27],"lu":[2.0,.95,.34],"nu":0.3,"nc":.44,"cl":[1.35,.72,.40],"om":[.40,.33,.46],"air":[.0018,.008],"vent":.9,"ex":2.3,"nuit":.45},
	"couchant":{"az":-80,"al":4.5,"so":[3.0,1.20,.42],"ze":[.075,.10,.24],"ho":[.72,.30,.16],"ai":[.235,.165,.185],"lu":[2.2,.62,.18],"nu":0.25,"nc":.55,"cl":[1.10,.34,.20],"om":[.13,.11,.21],"air":[.0019,.012],"vent":1.1,"ex":2.5,"nuit":.85,"amp":1.35},
	"gris":{"az":40,"al":38,"so":[.85,.88,.92],"ze":[.24,.28,.33],"ho":[.40,.44,.48],"ai":[.30,.335,.365],"lu":[.15,.15,.15],"nu":0.2,"nc":.90,"cl":[.52,.56,.62],"om":[.24,.27,.32],"air":[.0034,.020],"vent":1.5,"ex":2.5,"nuit":.35},
	"nuit":{"az":-35,"al":38,"so":[.20,.27,.42],"ze":[.0055,.0095,.022],"ho":[.018,.024,.040],"ai":[.012,.017,.028],"lu":[.03,.04,.06],"nu":0.35,"nc":.62,"cl":[.060,.075,.110],"om":[.010,.013,.022],"air":[.0036,.016],"vent":1.3,"ex":5.2,"nuit":1.0,"lune":1,"amp":6.5},
	"lune":{"az":150,"al":33,"so":[.30,.40,.60],"ze":[.007,.013,.032],"ho":[.026,.036,.062],"ai":[.017,.025,.042],"lu":[.05,.07,.10],"nu":0.35,"nc":.40,"cl":[.085,.105,.150],"om":[.012,.016,.028],"air":[.0026,.022],"vent":.9,"ex":5.2,"nuit":1.0,"lune":1,"amp":6.5,"kl":7.5}}
var mc:ShaderMaterial;var we:WorldEnvironment;var env2:Environment;var h:Dictionary;var hn:="";var lampes:Lampes;var halo:MultiMeshInstance3D;var brume_:=[]
const EX:=2.8 # exposition fixe : la lumiere de chaque heure est mise a cette echelle, l'ecran garde toute sa finesse
var att:=CameraAttributesPractical.new()
func _expo(ex:float)->void:RenderingServer.camera_attributes_set_exposure(att.get_rid(),1.0,ex/EX);RenderingServer.global_shader_parameter_set("expo",ex/EX)
static func v3(a:Array)->Vector3:return Vector3(a[0],a[1],a[2])
func _env(sk:Sky)->Environment:
	var e:=Environment.new();e.sky=sk;e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY;e.tonemap_mode=Environment.TONE_MAPPER_REINHARDT;e.tonemap_white=12;e.tonemap_exposure=EX;e.fog_enabled=true;e.fog_mode=Environment.FOG_MODE_EXPONENTIAL;e.fog_sky_affect=0
	e.glow_enabled=true;e.glow_intensity=.55;e.glow_bloom=.0;e.glow_hdr_threshold=1.6;e.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN;e.adjustment_enabled=true;e.adjustment_color_correction=load("res://tex/ton.png");return e
func _lumiere()->void:
	soleil=DirectionalLight3D.new();soleil.shadow_enabled=true;soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL;soleil.directional_shadow_max_distance=30;soleil.directional_shadow_fade_start=.8;soleil.shadow_bias=.04;soleil.shadow_normal_bias=1.2;soleil.shadow_blur=.8;soleil.light_angular_distance=0;add_child(soleil)
	mc=mat("ciel",{"br":tex("nuages")});var sk:=Sky.new();sk.sky_material=mc;sk.radiance_size=Sky.RADIANCE_SIZE_128;sk.process_mode=Sky.PROCESS_MODE_QUALITY
	env=_env(sk);env.background_mode=Environment.BG_SKY;env.fog_light_energy=1;env.fog_sun_scatter=.10;env.fog_height=1;env.fog_aerial_perspective=0;env.background_energy_multiplier=1
	var s2:=Sky.new();var pm:=PanoramaSkyMaterial.new();pm.panorama=load("res://tex/ciel_piece.hdr");s2.sky_material=pm;s2.radiance_size=Sky.RADIANCE_SIZE_128;s2.process_mode=Sky.PROCESS_MODE_QUALITY
	env2=_env(s2);env2.background_mode=Environment.BG_COLOR;env2.background_color=Color.BLACK;env2.background_energy_multiplier=.55;env2.fog_light_color=Color(.026,.027,.040);env2.fog_density=.004;env2.fog_light_energy=1
	we=WorldEnvironment.new();we.environment=env;we.camera_attributes=att;add_child(we);heure("soir")
# passe a une heure du jour : soleil, ciel, air, vent, ombres lointaines, lanternes
func heure(n:String)->void:
	hn=n;h=HEURES[n];var az:=deg_to_rad(h.az);var al:=deg_to_rad(h.al);var d:=Vector3(sin(az)*cos(al),sin(al),cos(az)*cos(al));var so:=v3(h.so);var mx:=maxf(so.x,maxf(so.y,so.z));var c:=Color(so.x/mx,so.y/mx,so.z/mx)*(Color(.50,.74,1) if h.has("kl") else Color.WHITE);var lu:bool=h.has("lune");soleil.light_color=c.linear_to_srgb();soleil.look_at_from_position(d*50,Vector3.ZERO)
	for k in[["dirs",d],["so",so],["ze",v3(h.ze)],["ho",v3(h.ho)],["ai",v3(h.ai)],["lu",v3(h.lu)],["cl",v3(h.cl)],["om",v3(h.om)],["nc",h.nc],["lune",1.0 if lu else 0.0],["amp",h.get("amp",1.0)]]:mc.set_shader_parameter(k[0],k[1])
	env.fog_light_energy=h.ex/EX
	var a:=v3(h.ai);env.fog_light_color=Color(a.x,a.y,a.z).linear_to_srgb();env.fog_height_density=.002+h.air[1]*.7;env.adjustment_color_correction=load("res://tex/ton_nuit.png" if h.nuit>.93 else "res://tex/ton.png")
	var ci:Vector3=(v3(h.ze)*.55+v3(h.ho)*.45)*(1-h.nc*.7)+(v3(h.cl)+v3(h.om))*.5*h.nc*.7;var R:=RenderingServer;R.global_shader_parameter_set("soleil_dir",d);R.global_shader_parameter_set("soleil_col",so);R.global_shader_parameter_set("ciel_haut",v3(h.ze));R.global_shader_parameter_set("ciel_bas",ci);var fu:Vector3=ci*.55+so*.08;R.global_shader_parameter_set("fumee_c",Vector4(fu.x,fu.y,fu.z,1));R.global_shader_parameter_set("vent",Vector4(.8,.6,h.vent,1))
	# ce que le sol renvoie vers le haut
	var g:=Vector3(.085,.105,.045)*(so*sin(al)+ci*PI)/PI*1.2;mc.set_shader_parameter("sol",g)
	var f:="res://mesh/ombre_%s.res"%n
	if ResourceLoader.exists(f):ombre=load(f);R.global_shader_parameter_set("ombre_loin",ombre)
	dehors(ville);_nappe()
var ombre:Texture2D;var ville:=true
# dehors ou dedans : autre air, autre lumiere
func dehors(v:bool)->void:
	ville=v;we.environment=env if v else env2;var R:=RenderingServer;R.global_shader_parameter_set("nuit",h.nuit if v else .5);var so:=v3(h.so);_expo(h.ex if v else 2.75);soleil.light_energy=maxf(so.x,maxf(so.y,so.z))*float(h.get("kl",1.0))/PI if v else .42/PI;esol=soleil.light_energy;soleil.light_specular=1.0 if v else .3
	if v:var az:=deg_to_rad(h.az);var al:=deg_to_rad(h.al);soleil.look_at_from_position(Vector3(sin(az)*cos(al),sin(al),cos(az)*cos(al))*50,Vector3.ZERO)
	else:soleil.light_color=Color(1,.90,.78);soleil.look_at_from_position(Vector3(-16,34,-24),Vector3.ZERO)
	if halo!=null:halo.visible=v and h.nuit>.1;(halo.material_override as ShaderMaterial).set_shader_parameter("force",h.nuit)
func _lanternes()->void:
	var L:Array=Lieu.donnees().lampes;var mh:=MultiMesh.new();mh.transform_format=MultiMesh.TRANSFORM_3D;mh.use_colors=true;var qm:=QuadMesh.new();qm.size=Vector2(1,1);mh.mesh=qm;mh.instance_count=L.size()
	for i in L.size():var l:Array=L[i];mh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*2.6),Vector3(l[0],l[1]+.1,l[2])));mh.set_instance_color(i,Color(l[3][0],l[3][1],l[3][2])*.17)
	halo=MultiMeshInstance3D.new();halo.multimesh=mh;var m:=mat("halo");halo.material_override=m;halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(halo);dehors(true)
	for q in Lieu.donnees().pi:pose("lampe",q[0],q[2],q[3],q[1],true,true,q[4])
var tci:=0.0
var ta:=0.0
var nim:Image=load("res://tex/nuages.png").get_image()
var nuh:=1.0;var esol:=1.0
func maj(dt:float,P:Vector3)->void:
	if ville:
		# le nuage au-dessus du heros baisse le soleil pour tout ce qui l'entoure
		var q:=(Vector2(P.x,P.z)*.0062+tci*Vector2(.006,.0021))*32.0;var nv:=1.0-float(h.nu)*smoothstep(.44,.66,nim.get_pixel(posmod(int(q.x),1024),posmod(int(q.y),1024)).r);nuh=lerpf(nuh,nv,1-exp(-dt*3)) if dt<1 else nv
		RenderingServer.global_shader_parameter_set("nua",Vector2(h.nu,1/nuh));soleil.light_energy=esol*nuh
	if ville:env.fog_density=h.air[0]*exp(-.018*clampf(P.y,0,90))
	ta+=dt;tci+=dt;RenderingServer.global_shader_parameter_set("temps_ciel",tci);herbe_suit(P)
	if roue.size():
		var t:=Transform3D(Basis(Vector3.UP,roue[2])*Basis(Vector3.RIGHT,ta*.55),roue[1])
		for r in roue[0]:RenderingServer.instance_set_transform(r,t)
func _exit_tree()->void:
	for r in rids:RenderingServer.free_rid(r)

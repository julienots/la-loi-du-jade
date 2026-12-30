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
func inst(m:Mesh,t:Transform3D,mt:Material,a:float,b:float,ombre:=0)->RID:
	var r:=RenderingServer.instance_create2(m.get_rid(),get_world_3d().scenario);RenderingServer.instance_set_transform(r,t);RenderingServer.instance_geometry_set_material_override(r,mt.get_rid());RenderingServer.instance_geometry_set_visibility_range(r,a,b,0,0,RenderingServer.VISIBILITY_RANGE_FADE_DISABLED);RenderingServer.instance_geometry_set_cast_shadows_setting(r,RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY if ombre else RenderingServer.SHADOW_CASTING_SETTING_OFF);rids.append(r)
	if not fam.has(fam_):fam[fam_]=[]
	fam[fam_].append(r);return r
func charge(etape:Callable)->void:
	va_=(tex("val_a") as Texture2D).get_image()
	D=Base.lire("res://mesh/vallee.json");K=Base.lire("res://mesh/murs.json");C.HM=(load("res://mesh/hauteur.res") as Texture2D).get_image().get_data().to_float32_array();var T:={"tc":tex("val_c"),"tn":tex("val_n")}
	await etape.call(.1);_lumiere();var ms:=mat("sol",T)
	for j in 8:for i in 8:var m:=MeshInstance3D.new();m.mesh=load("res://mesh/sol_%d_%d.res"%[i,j]);m.material_override=ms;m.position=Vector3(i*80-320,0,j*80-320);m.lod_bias=.55;add_child(m)
	await etape.call(.25);mb=mat("bati",T);mbl=mat("bati_loin",T);ma=mat("arbre",{"tc":T.tc,"tf":tex("feuillage")})
	fam_="maisons"
	for b in D.B:pose(b[0],b[1],b[2],b[3],b[4])
	fam_="garni"
	await etape.call(.45);_garnit();await etape.call(.55);_foret();await etape.call(.75);_herbe();_eau();await etape.call(.85)
func pose(n:String,x:float,z:float,ry:float,y:=INF,solide:=true,petit:=false,s:=1.0)->Array:
	if y==INF:y=C.terre(x,z)
	if not meshes.has(n):meshes[n]=[load("res://mesh/bati_%s_0.res"%n),load("res://mesh/bati_%s_1.res"%n),load("res://mesh/bati_%s_2.res"%n)]
	var M:Array=meshes[n];var t:=Transform3D(Basis(Vector3.UP,ry).scaled(Vector3.ONE*s),Vector3(x,y,z));var r:float=M[0].get_aabb().size.length()/2;var a:=r+(3.0 if petit else 5.0);var b:=r+(20.0 if petit else 36.0);var L:=[inst(M[0],t,mb,0,a),inst(M[1],t,mb,a,b),inst(M[2],t,mbl,b,130 if petit else 0),inst(M[2] if petit else M[1],t,mbl,0,r+(12.0 if petit else 26.0),1)]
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
func _foret()->void:
	var M:=[];var P:=[]
	for e in ESP:M.append([load("res://mesh/arbre_%s_%d.res"%[e,0 if e!="bambou" else 0]),load("res://mesh/arbre_%s_1.res"%e)])
	for e in PET:P.append([load("res://mesh/arbre_%s_%d.res"%[e,0]),load("res://mesh/arbre_%s_1.res"%e)])
	var dim:Array=Base.lire("res://mesh/silh.json");var ra:=[];var cy:=[]
	for d in dim:ra.append(d[0]);cy.append(d[1])
	# arbres : vrais modeles pres du regard, silhouettes photographiees au loin
	var casesT:={}
	fam_="arbres"
	for t in D.T:
		var e:=int(t[0]);var x:float=t[1];var z:float=t[2];var s:float=t[3];var y:=C.terre(x,z);var tf:=Transform3D(Basis(Vector3.UP,t[4]).scaled(Vector3.ONE*s),Vector3(x,y-.05,z));var por:=36.0 if e==2 else 46.0
		inst(M[e][0],tf,ma,0,9 if e!=2 else 7);inst(M[e][1],tf,ma,9 if e!=2 else 7,por);inst(M[e][1],tf,ma,0,32,1);var n:=6;var rr:=(.45 if e==2 else .30 if e==4 else .26)*s;var cc:=PackedVector2Array()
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
		inst(P[e][0],tf,ma,0,7);inst(P[e][1],tf,ma,7,por)
		if e<2 and s>.5:inst(P[e][1],tf,ma,0,16,1)
		if e==0 and s>.8:
			var c:=cos(q[4]);var w:=sin(q[4]);var pp:=PackedVector2Array()
			for u in[[-.52,-.44],[.52,-.44],[.52,.44],[-.52,.44]]:pp.append(Vector2(x+(u[0]*c+u[1]*w)*s,z+(-u[0]*w+u[1]*c)*s))
			C.ajoute(pp,y-1,y+.5*s)
func _tuile(n:int,nt:int,T:float,sd:int)->ArrayMesh:
	var rg:=RandomNumberGenerator.new();rg.seed=sd;var V:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var Co:=PackedColorArray();var I:=PackedInt32Array();var tf:=[]
	for i in maxi(1,n/8):tf.append(Vector2(rg.randf()*T,rg.randf()*T))
	for i in n:
		var c:Vector2=tf.pick_random() if rg.randf()<.62 else Vector2(-1,-1);var p:=Vector2(rg.randf()*T,rg.randf()*T)
		if c.x>=0:p=c+Vector2.from_angle(rg.randf()*TAU)*.14*sqrt(rg.randf())
		var k:=Color(rg.randf(),rg.randf(),rg.randf(),rg.randf());var o:=V.size()
		for s in nt:
			var t:=s/float(nt)
			for q in[-1,1]:V.append(Vector3(p.x,0,p.y));N.append(Vector3.UP);U.append(Vector2(q,t));Co.append(k)
		V.append(Vector3(p.x,0,p.y));N.append(Vector3.UP);U.append(Vector2(0,1));Co.append(k)
		for s in nt-1:var a:=o+s*2;I.append_array([a,a+2,a+1,a+1,a+2,a+3])
		var a:=o+(nt-1)*2;I.append_array([a,a+2,a+1])
	var A:=[];A.resize(Mesh.ARRAY_MAX);A[0]=V;A[1]=N;A[3]=Co;A[4]=U;A[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A);return m
const TH:=4.0
func _herbe()->void:
	mh=[mat("herbe",{"portee":13.0,"gros":1.15}),mat("herbe",{"portee":32.0,"gros":2.6})];var MM:=[_tuile(1100,2,TH,3),_tuile(330,1,TH,7)]
	for j in 17:for i in 17:
		var m:=MeshInstance3D.new();m.custom_aabb=AABB(Vector3(-.5,-60,-.5),Vector3(5,320,5));m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);m.visible=false;tuiles.append(m);m.set_meta("k",Vector2i(i-8,j-8))
	set_meta("mm",MM);set_meta("c",Vector2i(9999,0))
	# cases ou il pousse quelque chose, avec leur hauteur
	masque.resize(160*160)
	for j in 160:for i in 160:
		var v:=0.0
		for q in 9:v=maxf(v,va_.get_pixel(mini(640,i*4+(q%3)*2),mini(640,j*4+(q/3)*2)).r)
		masque[j*160+i]=v
func herbe_legere()->void:
	leger=true;set_meta("c",Vector2i(9999,0))
var leger:=false
func herbe_suit(P:Vector3)->void:
	var c:=Vector2i(floori(P.x/TH),floori(P.z/TH))
	if get_meta("c")==c:return
	set_meta("c",c);var MM:Array=get_meta("mm")
	for m:MeshInstance3D in tuiles:
		var k:Vector2i=m.get_meta("k")+c;var a:=k+Vector2i(80,80);var d:Vector2i=m.get_meta("k");var l:=Vector2(d).length()
		if a.x<0 or a.y<0 or a.x>=160 or a.y>=160 or l>(6.0 if leger else 8.4) or masque[a.y*160+a.x]<.05:m.visible=false;continue
		var pr:=l<(2.3 if leger else 3.7);m.mesh=MM[0 if pr else 1];m.material_override=mh[0 if pr else 1];m.position=Vector3(k.x*TH,0,k.y*TH);var y:=C.terre(k.x*TH+2,k.y*TH+2);m.custom_aabb=AABB(Vector3(-.6,y-3.5,-.6),Vector3(5.2,8,5.2));m.visible=true
		# pres : les brins fins et, par-dessous, la nappe large
		if pr and m.get_child_count()==0:var b:=MeshInstance3D.new();b.mesh=MM[1];b.material_override=mh[1];b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.add_child(b)
		if m.get_child_count():m.get_child(0).visible=pr;m.get_child(0).custom_aabb=m.custom_aabb
func _eau()->void:
	var me:=mat("eau",{"courant":tex("courant")});var pm:=PlaneMesh.new();pm.size=Vector2(40,40)
	for j in 16:for i in 16:
		var k:=false
		for q in 121:
			if C.terre(i*40-320+(q%11)*4,j*40-320+(q/11)*4)<0:k=true;break
		if k:var m:=MeshInstance3D.new();m.mesh=pm;m.position=Vector3(i*40-300,0,j*40-300);m.material_override=me;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m)
func _lumiere()->void:
	var az:=deg_to_rad(-66);var al:=deg_to_rad(33);var d:=Vector3(sin(az)*cos(al),sin(al),cos(az)*cos(al));soleil=DirectionalLight3D.new();soleil.light_color=Color(1,.80,.55);soleil.light_energy=1.75;soleil.shadow_enabled=true;soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL;soleil.directional_shadow_max_distance=30;soleil.directional_shadow_fade_start=.8;soleil.shadow_bias=.04;soleil.shadow_normal_bias=1.2;soleil.shadow_blur=.8;soleil.light_angular_distance=0;add_child(soleil);soleil.look_at_from_position(d*50,Vector3.ZERO)
	var mc:=mat("ciel",{"br":tex("bruit"),"dirs":d,"so":Vector3(4.0,2.9,1.8),"ze":Vector3(.10,.22,.50),"ho":Vector3(.72,.60,.46),"ai":Vector3(.50,.46,.42),"lu":Vector3(1.7,1.05,.55),"cl":Vector3(1.35,1.02,.78),"om":Vector3(.42,.40,.50),"nc":.45});var sk:=Sky.new();sk.sky_material=mc;sk.radiance_size=Sky.RADIANCE_SIZE_128;sk.process_mode=Sky.PROCESS_MODE_QUALITY
	env=Environment.new();env.background_mode=Environment.BG_SKY;env.sky=sk;env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;env.ambient_light_energy=2.3;env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY;env.tonemap_mode=Environment.TONE_MAPPER_AGX;env.tonemap_exposure=1.38;env.fog_enabled=true;env.fog_mode=Environment.FOG_MODE_EXPONENTIAL;env.fog_light_color=Color(.50,.47,.46);env.fog_light_energy=.7;env.fog_density=.0021;env.fog_sun_scatter=.25;env.fog_sky_affect=0;env.fog_height=1;env.fog_height_density=.012;env.fog_aerial_perspective=.35
	env.glow_enabled=true;env.glow_intensity=.55;env.glow_bloom=.02;env.glow_hdr_threshold=1.15;env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN;env.adjustment_enabled=true;env.adjustment_contrast=1.06;env.adjustment_saturation=1.0
	var w:=WorldEnvironment.new();w.environment=env;add_child(w);var R:=RenderingServer;R.global_shader_parameter_set("soleil_dir",d);R.global_shader_parameter_set("soleil_col",Vector3(4.0,2.9,1.8)*.55);R.global_shader_parameter_set("ciel_haut",Vector3(.10,.22,.50)*.6);R.global_shader_parameter_set("ciel_bas",Vector3(.60,.60,.60)*.50);R.global_shader_parameter_set("nuit",.35)
var ta:=0.0
func maj(dt:float,P:Vector3)->void:
	ta+=dt;herbe_suit(P)
	if roue.size():
		var t:=Transform3D(Basis(Vector3.UP,roue[2])*Basis(Vector3.RIGHT,ta*.55),roue[1])
		for r in roue[0]:RenderingServer.instance_set_transform(r,t)
func _exit_tree()->void:
	for r in rids:RenderingServer.free_rid(r)

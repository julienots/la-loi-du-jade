# Un corps : squelette, gestes, inertie, appuis au sol, pans de tunique
class_name Corps extends Node3D
var sq:Skeleton3D;var nom:String;var H:PackedFloat32Array;var k:=1.0;var bas:=0.0;var ech:=1.0;var info:Dictionary;var mailles:={}
var n:=76;var R:Array[Quaternion]=[];var dep:=Vector3.ZERO
var piste:={"c":null,"t":0.0,"vit":1.0,"boucle":true,"mm":null}
var al:Allure
var sur=null
var sous=null
var hln:=0.0;var hl:=.1;var act:=false;var I_n:=0;var I_dt:=0.0
var Ia:Array[Quaternion]=[];var Ib:Array[Quaternion]=[];var It:Array[Quaternion]=[];var Ix:PackedVector3Array;var Iv:PackedVector3Array;var Ida:=Vector3.ZERO;var Idb:=Vector3.ZERO;var Idx:=Vector3.ZERO;var Idv:=Vector3.ZERO
var regard:=Vector2.ZERO;var rl:=Vector2.ZERO;var rlv:=Vector2.ZERO;var rm:=Vector2.ZERO;var res_:=Vector4.ZERO;var penche:=Vector2.ZERO;var pli:=Vector2.ZERO;var tass:=0.0;var tas:=Vector2.ZERO;var bras:=0.0;var dr:=0.0;var creux:=0.0;var ancre:=1;var av:=Vector2.ZERO
var lac:=0.0;var lacv:=0.0;var lach:=.06
var solf:=Callable();var enc:={"L":Vector2.ZERO,"R":Vector2.ZERO};var contact=null
var ap:=[{},{}]
var I:={}
const JB:=[["upperleg01.L","upperleg02.L","lowerleg01.L","lowerleg02.L","foot.L"],["upperleg01.R","upperleg02.R","lowerleg01.R","lowerleg02.R","foot.R"]]
const BR:={"L":["upperarm01.L","upperarm02.L","lowerarm01.L","lowerarm02.L","wrist.L"],"R":["upperarm01.R","upperarm02.R","lowerarm01.R","lowerarm02.R","wrist.R"]}
static var infos:={}
static func info_de(x:String)->Dictionary:
	if not infos.has(x):infos[x]=Base.lire("res://mesh/"+x+".json")
	return infos[x]
func _init(nm:="duan",e:=1.0)->void:
	nom=nm;ech=e;info=info_de(nm);H=PackedFloat32Array(info.H);Base.charge(info_de("duan").H);I=Base.ib;n=Base.os_.size();k=float(info.han)/Base.han;bas=info.bas
	sq=Skeleton3D.new();sq.name="Sq";add_child(sq);sq.scale=Vector3.ONE*e;sq.position.y=-bas*e
	for j in n:sq.add_bone(String(Base.os_[j]).replace(".","_"))
	var pn:=0
	if info.has("pans"):pn=int(info.pans.n)*int(info.pans.r)
	for j in pn:sq.add_bone("pan%d"%j)
	sq.add_bone("base");var bz:=n+pn;var skin:=Skin.new()
	for j in n:
		var p:=Base.par[j];var h:=os0(j);sq.set_bone_parent(j,bz if p<0 else p);sq.set_bone_rest(j,Transform3D(Basis.IDENTITY,Vector3.ZERO if p<0 else h-os0(p)));skin.add_bind(j,Transform3D(Basis.IDENTITY,-h))
	sq.set_bone_rest(bz,Transform3D(Basis.IDENTITY,os0(0)))
	if pn:_pans_init(skin)
	sq.reset_bone_poses()
	poing=info.get("poing",[])
	if poing.size():
		for j in n:
			var x:String=Base.os_[j]
			if x.ends_with(".R")and(x.begins_with("clav")or x.begins_with("shou")or x.begins_with("upperarm")or x.begins_with("lowerarm")or x.begins_with("wrist")or x.begins_with("finger")or x.begins_with("meta")):brd.append(j)
	for m in info.mailles:
		var mi:=MeshInstance3D.new();mi.mesh=load("res://mesh/%s_%s.res"%[nm,m[0]]);mi.skin=skin;mi.name=m[0];sq.add_child(mi);mi.skeleton=NodePath("..");mi.material_override=Matieres.de(m[1]);mailles[m[0]]=mi;if mi.mesh.get_blend_shape_count()>=5:vis.append(mi)
		mi.lod_bias=2;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;mi.custom_aabb=AABB(Vector3(-1.6,-.6,-1.6),Vector3(3.2,3.2,3.2))
	var om:=MeshInstance3D.new();om.mesh=load("res://mesh/%s_ombre.res"%nm);om.skin=skin;sq.add_child(om);om.skeleton=NodePath("..");om.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;om.custom_aabb=AABB(Vector3(-1.6,-.6,-1.6),Vector3(3.2,3.2,3.2))
	R.resize(n);Ia.resize(n);Ib.resize(n);It.resize(n);Ix.resize(n);Iv.resize(n)
	for s in 2:ap[s]={"on":false,"x":Vector2.ZERO,"v":Vector2.ZERO,"h":0.0,"l":Vector2.ZERO,"p":0.0,"o":Vector2.ZERO,"up":0.0,"non":false,"w":0.0,"ly":0.0,"lyon":false,"fy":0.0,"T":.25,"haut":.03,"m":null,"t":Vector2.ZERO}
# les mailles s'affinent dans les plans de cinema, ou l'objectif est a un metre
func finesse(v:float)->void:for k in mailles:mailles[k].lod_bias=v
func os0(j:int)->Vector3:return Vector3(H[j*3],H[j*3+1],H[j*3+2])
func joue(nm:String,fondu:=.18,o:={})->Dictionary:
	var c:Dictionary=Base.clips[nm]
	if piste.c==c and not o.get("force",false):piste.vit=o.get("vit",1.0);return piste
	piste={"c":c,"t":o.get("debut",0.0),"vit":o.get("vit",1.0),"mm":null,"boucle":c.has("v")or boucle_de(nm)};inertie(maxf(.02,fondu*.5));return piste
static func boucle_de(n:String)->bool:
	for m in["repos","plane","genou","pleure","recoit","vise","peur","rend","parle","calme"]:if n.contains(m):return true
	return n=="tient"or n=="rayon"or n.ends_with("garde")or n.ends_with("garde2")or n.ends_with("doigt")or n.begins_with("air")
var mou:=0.0
func en_allure()->Allure:
	if al==null:al=Allure.new(self)
	if piste.mm!=al:al.entre();piste={"c":Base.clips.marche,"mm":al,"t":0.0,"vit":1.0,"boucle":true}
	return al
func inertie(x:float)->void:hln=x
func tourne(y:float,h:=.06)->void:lac=clampf(lac-angle_difference(rotation.y,y),-3.1,3.1);rotation.y=y;lach=h
func fini()->bool:return not piste.boucle and piste.t>=piste.c.duree
func couche(nm:String,fin:=.18)->void:_cede();sur={"c":Base.clips[nm],"t":0.0,"fin":fin,"tenu":false,"boucle":false,"w":0.0,"e":0.0}
func tient(nm:String)->void:
	if nm!="":
		if sur==null or sur.c.nom!=nm:_cede();sur={"c":Base.clips[nm],"t":0.0,"fin":.18,"tenu":true,"boucle":true,"w":0.0,"e":0.0}
	elif sur!=null and sur.tenu:sur.tenu=false
func nom_sur()->String:return sur.c.nom if sur!=null else ""
func _cede()->void:
	if sur!=null and sur.e>.05:sous=sur.duplicate();sous.w=minf(1,sur.e)
func choc(x:float,z:float,f:=1.0)->void:res_.z+=x*f;res_.w+=z*f
func ecrase(v:float)->void:tas.y+=v
func encaisse(s:String,f:=1.0)->void:enc[s].y+=f*7
func pied(s:int)->Vector3:return sq.get_bone_global_pose(I[JB[s][4]]).origin
func os(nm:String,l:=Vector3.ZERO)->Vector3:return sq.global_transform*(sq.get_bone_global_pose(I[nm])*l)
func osq(nm:String)->Quaternion:return(sq.global_transform.basis.orthonormalized()*sq.get_bone_global_pose(I[nm]).basis).get_rotation_quaternion()
func _pose(A:Array[Quaternion],avn:=0.0)->Vector3:
	var a:Allure=piste.mm
	if a!=null:
		var b:PackedVector4Array=Base.clips.marche.q
		if avn==0.0:
			# en marchant les mains sont ouvertes et molles, elles se ferment quand il court ou se bat
			var o_:PackedVector4Array=Base.clips.p_marche.q;var o2:PackedVector4Array=Base.clips.calme.q
			for j in n:
				var v:=b[j]
				if mou>.01:
					var w:=o_[j].lerp(o2[j] if o_[j].dot(o2[j])>=0 else -o2[j],.55);v=v.lerp(w if v.dot(w)>=0 else -w,mou).normalized()
				A[j]=Quaternion(v.x,v.y,v.z,v.w)
		var u:=minf(.999,a.f-a.i0+avn*30);var i:=a.i0;var j2:=Base.suiv(i);var aq:=Base.aq;var ao:=Base.aos;var am:=Base.ami
		for q in ao.size():
			var t:PackedVector4Array=aq[am[q] if a.m else q];var x:=t[i];var y:=t[j2];var v:=x.lerp(-y if x.dot(y)<0 else y,u).normalized()
			A[ao[q]]=Quaternion(v.x,-v.y,-v.z,v.w) if a.m else Quaternion(v.x,v.y,v.z,v.w)
		var r:=Base.rc;var d:=Vector3(r[i*7],r[i*7+1],r[i*7+2]).lerp(Vector3(r[j2*7],r[j2*7+1],r[j2*7+2]),u)
		if a.m:d.x=-d.x
		return d*k
	var c:Dictionary=piste.c;var m:=float(c.f-1);var x:float=(piste.t+avn*piste.vit)*c.fps;x=fposmod(x,m) if piste.boucle else clampf(x,0,m);var i:=mini(int(x),int(m)-1);var f:=x-i;var q:PackedVector4Array=c.q;var o:=i*n
	for j in n:var v:=q[o+j].lerp(q[o+n+j],f).normalized();A[j]=Quaternion(v.x,v.y,v.z,v.w)
	var D:PackedFloat32Array=c.d;return Vector3(D[i*3],D[i*3+1],D[i*3+2]).lerp(Vector3(D[i*3+3],D[i*3+4],D[i*3+5]),f)*k
static func ecart(a:Quaternion,b:Quaternion)->Vector3:
	var d:=a*b.inverse();var v:=Vector3(d.x,d.y,d.z);var w:=d.w
	if w<0:v=-v;w=-w
	var s:=v.length();return v*(2.0 if s<1e-6 else 2*atan2(s,w)/s)
func _inerte(dt:float)->void:
	if hln>0 and I_n>1:
		hl=hln
		for j in n:It[j]=R[j]
		var d2:=_pose(It,.03);var h:=1/I_dt if I_dt>.004 else 0.0
		for j in n:
			var w0:=ecart(Ia[j],R[j]);var vo:=ecart(Ia[j],Ib[j])*h;Ix[j]=w0+vo*dt;Iv[j]=(vo-ecart(It[j],R[j])/.03).limit_length(10)
		var vo:=(Ida-Idb)*h;Idx=Ida-dep+vo*dt;Idv=(vo-(d2-dep)/.03).clampf(-2,2);act=true
	hln=0
	if act:
		var y:=1.386/hl;var e:=exp(-y*dt);var r:=0.0
		for j in n:
			var c:=Iv[j]+Ix[j]*y;var x:=(Ix[j]+c*dt)*e;Ix[j]=x;Iv[j]=(Iv[j]-c*y*dt)*e;var q:=x.length_squared()
			if q<1e-7:continue
			if q>r:r=q
			var l:=sqrt(q);R[j]=Quaternion(x/l,l)*R[j]
		var c:=Idv+Idx*y;Idx=(Idx+c*dt)*e;Idv=(Idv-c*y*dt)*e;dep+=Idx
		if maxf(r,Idx.length_squared())<4e-7:act=false
	var t:=Ib;Ib=Ia;Ia=t
	for j in n:Ia[j]=R[j]
	Idb=Ida;Ida=dep;I_n+=1;I_dt=dt
func _ech(c:Dictionary,t:float,w:float,boucle:bool)->void:
	var m:=float(c.f-1);var x:=t*float(c.fps);x=fposmod(x,m) if boucle else clampf(x,0,m);var i:=mini(int(x),int(m)-1);var f:=x-i;var q:PackedVector4Array=c.q;var o:=i*n;var mk:=Base.haut
	for j in n:
		var a:=mk[j]*w
		if a<=.001:continue
		var v:=q[o+j].lerp(q[o+n+j],f).normalized();R[j]=R[j].slerp(Quaternion(v.x,v.y,v.z,v.w),a)
func plus(o:String,ax:Vector3,a:float)->void:var j:int=I[o];R[j]=Quaternion(ax,a)*R[j]
func maj(dt:float)->void:
	piste.t+=dt*piste.vit;dep=_pose(R);_inerte(dt);const X:=Vector3.RIGHT;const Y:=Vector3.UP;const Z:=Vector3.BACK
	if lac!=0 or lacv!=0:
		var y:=1.386/lach;var e:=exp(-y*dt);var c:=lacv+lac*y;lac=e*(lac+c*dt);lacv=e*(lacv-c*y*dt)
		if absf(lac)<.0008 and absf(lacv)<.01:lac=0;lacv=0
		else:R[0]=Quaternion(Y,lac)*R[0];var h:=os0(0);var g:=(h+dep).rotated(Y,lac);dep=Vector3(g.x-h.x,dep.y,g.z-h.z)
	if sous!=null:
		sous.w-=dt*4.2
		if sous.w<=0:sous=null
		else:_ech(sous.c,sous.t,smoothstep(0,1,sous.w),sous.boucle)
	if sur!=null:
		sur.t+=dt
		if sur.boucle:
			sur.w+=((sur_max if sur.tenu else -.05)-sur.w)*(1-exp(-dt*14));sur.e=clampf(sur.w,0,1)
			if sur.w<=.01 and not sur.tenu:sur=null
			else:_ech(sur.c,sur.t,sur.e,true)
		else:
			var r:float=minf(1,(sur.c.duree-sur.t)/sur.fin);sur.e=minf(1,sur.t/.06)*minf(1,r)
			if r<=0:sur=null
			else:_ech(sur.c,sur.t,sur.e,false)
	var e8:=exp(-dt*9);var x_:=rl-regard;var v_:=(rlv+9*x_)*dt;rlv=(rlv-9*v_)*e8;rl=regard+(x_+v_)*e8
	if rl!=Vector2.ZERO:
		for b in[["neck01",.25],["neck02",.25],["head",.5]]:plus(b[0],Y,rl.x*b[1]);plus(b[0],X,rl.y*b[1])
	if absf(bras)>.001:plus("clavicle.R",X,bras*.25);plus("upperarm01.R",X,bras*.75)
	var nc:String=piste.c.nom;var de:=1.0 if nom=="duan" and(nc.begins_with("repos")or nc.begins_with("attend"))else 0.0;dr+=(de-dr)*(1-exp(-dt*4))
	if dr>.01:plus("spine05",X,.075*dr);plus("spine03",X,.045*dr);plus("neck01",X,-.05*dr)
	for s in["L","R"]:
		var e:Vector2=enc[s]
		if e!=Vector2.ZERO:
			for q in 3:var h:=minf(dt,.06)/3;e.y+=(-420*e.x-24*e.y)*h;e.x+=e.y*h
			if absf(e.x)+absf(e.y)<.002:e=Vector2.ZERO
			enc[s]=e;var a:=clampf(e.x,-.5,.6);plus("clavicle."+s,X,-a*.1);plus("upperarm01."+s,X,a*.62);plus("lowerarm01."+s,X,-a*.85);plus("spine01",Y,(-1 if s=="L" else 1)*a*.1)
	_elan(dt)
	if poing.size()and mailles.has("arme")and mailles.arme.visible:_tient_arme(dt,nc)
	for j in n:sq.set_bone_pose_rotation(j,R[j])
	sq.set_bone_pose_position(0,dep)
	if ancre:_cale(dt)
	if contact!=null:_contact(dt)
	for s in["L","R"]:
		var m:Dictionary=mains[s];m.b+=(m.w-m.b)*(1-exp(-dt*m.v))
		if m.b>.004:_main(s,m.x,m.b*m.b*(3-2*m.b))
	if vis.size():_visage(dt,nc)
	if pan_n:_pans(dt)
# ---- visage, mains guidees, arme tenue
var bouge:=Callable();var nom_:="";var vis:=[];var humeur:=Vector3.ZERO;var parle_:=0.0;var eteint:=0.0;var sur_max:=1.02;var vf:=PackedFloat32Array([0,0,0,0,0]);var vc:=randf()*4;var vb:=0.0;var poing:Array=[];var brd:=[];var bg:=1.0;var fl:=1.0;var gt:=randf()*2
var mains:={"L":{"x":Vector3.ZERO,"w":0.0,"b":0.0,"v":9.0},"R":{"x":Vector3.ZERO,"w":0.0,"b":0.0,"v":9.0}}
func main(s:String,x:Vector3,w:float,v:=9.0)->void:mains[s].x=x;mains[s].w=w;mains[s].v=v
func _main(s:String,x:Vector3,k:float)->void:
	var P:=sq.get_bone_global_pose(I["wrist."+s]).origin;var d:=(sq.global_transform.affine_inverse()*x-P)*k
	if d.length()>.001:_jambe(BR[s],d,false)
func _visage(dt:float,c:String)->void:
	vc-=dt
	if vc<0:vc=.32 if randf()<.16 else randf_range(1.8,5.4);vb=1
	vb=maxf(0,vb-dt*5.2);var cri:=1.0 if c=="cri" and piste.t>.9 and piste.t<2.6 else 0.0;var pl:=1.0 if c=="pleure" else 0.0;var bat:=c.begins_with("e_coup")or c.begins_with("e_lame")or c.begins_with("e_vole");var col:=c.begins_with("e_garde")or c.begins_with("e_coup")or c.begins_with("e_lame")or c.begins_with("coup")or c=="lourd"or c=="onde"or c.begins_with("garde")or c.begins_with("doigt");var peu:=c.contains("peur")or c.contains("rend")
	var T:=[maxf(maxf(parle_*(.8 if nom=="duan" else .55),cri),.35 if bat else 0.0)*(1-eteint*.7),maxf(maxf(sin(minf(1,vb)*PI),eteint),maxf(pl*.62,cri*.45)),maxf(maxf(humeur.x,pl),.9 if peu else 0.0),maxf(maxf(humeur.y,cri*.9),.8 if col else 0.0)*(1-pl),humeur.z*(1-pl)*(1-cri)]
	for i in 5:vf[i]+=(float(T[i])-vf[i])*(1-exp(-dt*(40.0 if i==1 else 5.0 if i>1 else 26.0)))
	for m in vis:for i in 5:m.set_blend_shape_value(i,0.0 if vf[i]<.004 else vf[i])
func _tient_arme(dt:float,c:String)->void:
	var ck:=c.contains("garde")or c.contains("avance")or c.contains("recule")or c.contains("cote_")or c.contains("repos")or c.contains("course")or c=="calme"or c=="parle";bg+=((1.0 if ck else 0.0)-bg)*(1-exp(-dt*(7 if ck else 20)))
	if bg>.01:
		var e:=bg*(.55 if c.contains("course") else 1.0);var l:=.25 if c.contains("repos")or c=="calme"or c=="parle" else 1.0;fl+=(l-fl)*(1-exp(-dt*7));gt+=dt;var q:Dictionary=Base.clips.calme;var i:=int(fposmod(gt*q.fps,q.f-1))*n
		for j in brd:var v:Vector4=q.q[i+j];R[j]=R[j].slerp(Quaternion(v.x,v.y,v.z,v.w),e)
		plus("upperarm01.R",Vector3.RIGHT,-.38*e*fl);plus("lowerarm01.R",Vector3.RIGHT,-1.05*e*fl)
	for z in poing:R[int(z[0])]=Quaternion(z[1],z[2],z[3],z[4])
func arme(v:bool)->void:
	if mailles.has("arme"):mailles.arme.visible=v
func _elan(dt:float)->void:
	rm=Vector2.ZERO;var c:Dictionary=piste.c;const X:=Vector3.RIGHT
	if c.has("m") and not piste.boucle and piste.t<c.duree:var i:=mini(int(piste.t*c.fps),c.f-2);rm=Vector2(c.m[i*2+2]-c.m[i*2],c.m[i*2+3]-c.m[i*2+1])*float(c.fps)*float(piste.vit)*k*ech
	if res_!=Vector4.ZERO:
		var s:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/s
		for q in s:res_.z+=(-170*res_.x-15*res_.z)*h;res_.w+=(-170*res_.y-15*res_.w)*h;res_.x+=res_.z*h;res_.y+=res_.w*h
		var a:=clampf(res_.y,-.7,.7);var b:=clampf(res_.x,-.6,.6)
		for o in[["spine05",.10],["spine03",.22],["spine01",.26],["neck01",.18],["head",.34]]:plus(o[0],X,a*o[1]);plus(o[0],Vector3.BACK,-b*o[1])
		if absf(res_.x)+absf(res_.y)+absf(res_.z)+absf(res_.w)<.004:res_=Vector4.ZERO
	pli=pli.lerp(penche,1-exp(-dt*6))
	if pli.length()>.002:R[0]=Quaternion(X,pli.y)*(Quaternion(Vector3.BACK,pli.x)*R[0]);dep.x-=sin(pli.x)*.93;dep.z+=sin(pli.y)*.93;dep.y+=(cos(pli.x)*cos(pli.y)-1)*.93
	var s:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/s
	for q in s:tas.y+=(230*(tass-tas.x)-23*tas.y)*h;tas.x+=tas.y*h
	if tas.x>.3:tas=Vector2(.3,minf(0,tas.y))
	if tas.x<-.03:tas=Vector2(-.03,maxf(0,tas.y))
	if absf(tas.x)>.002:var a:=tas.x*1.5;plus("spine04",X,a*.6);plus("spine02",X,a*.4);plus("neck01",X,-a*.55)
	if ancre:dep.y+=creux-(tas.x if ancre==1 else 0.0)
# les pieds restent ou ils se posent, epousent la pente, et repartent avec leur elan
func _cale(dt:float)->void:
	var O:=position;var e:=ech;var y:=rotation.y;var S:=sin(y);var K:=cos(y);var bit:=0;var c:Dictionary=piste.c;var nc:String=c.nom
	if piste.mm!=null:bit=0 if ancre==2 else piste.mm.bits
	elif c.has("k") and ancre!=2:var i:=roundi(piste.t*c.fps);i=posmod(i,int(c.f)-1) if piste.boucle else mini(i,int(c.f)-1);bit=c.k[i]
	if Vector2(O.x,O.z).distance_to(av)>1.2:
		for a in ap:a.on=false;a.x=Vector2.ZERO;a.v=Vector2.ZERO;a.h=0.0;a.p=0.0;a.up=0.0;a.w=0.0;a.m=null
	av=Vector2(O.x,O.z);var bas_:=0.0;var debout:=ancre!=2 and(nc.begins_with("repos")or nc.begins_with("attend")or nc.begins_with("garde")or nc=="calme"or nc=="parle"or nc.begins_with("e_repos")or nc.begins_with("e_garde"))
	for s in 2:
		var a:Dictionary=ap[s];var G:=sq.get_bone_global_pose(I[JB[s][4]]);var P:=G.origin;var w:=Vector2(O.x+(P.x*K+P.z*S)*e,O.z+(P.z*K-P.x*S)*e);var fz:=G.basis.z
		if fz.x*fz.x+fz.z*fz.z>.2:a.fy=atan2(fz.x,fz.z)
		var cy:float=y+a.fy
		if debout:
			var b:Dictionary=ap[1-s]
			if a.p>0:
				a.p=maxf(0,a.p-dt/a.T);var u:float=1-a.p;a.x=a.o*(1-u*u*(3-2*u));a.up=sin(PI*u)*a.haut
				if a.p==0:a.on=true;a.l=w;a.ly=cy+a.w;a.lyon=true;a.x=Vector2.ZERO;a.up=0.0
			else:
				if not a.on:a.on=true;a.l=w+a.x;a.ly=cy+a.w;a.lyon=true
				a.v=Vector2.ZERO;a.x=a.l-w;var d:=maxf(a.x.length(),absf(a.w)*.32)
				if d>.05 and not(b.p>.35) and d>=b.x.length()*(0.0 if b.p>0 else .999) or d>.45:a.o=a.x*minf(1,.45/d);a.x=a.o;a.p=1.0;a.on=false;a.T=.20+minf(.12,d*.35);a.haut=.018+minf(.05,d*.18)
		else:
			a.p=0.0;a.up=0.0;var vp:=0.0 if a.m==null else w.distance_to(a.m)/maxf(dt,.004);var t:=(bit>>s)&1
			if not t:a.non=false
			if t and(a.on or(not(a.non and a.x.length()>.10) and vp<4)):
				if not a.on:a.on=true;a.non=false;a.l=w+a.x;a.ly=cy+a.w;a.lyon=true
				var X:Vector2=a.l-w
				if X.length()>.30:a.on=false;a.non=true
				else:a.v=a.v.lerp((X-a.x)*minf(200,1/maxf(dt,1e-4)),.7);a.x=X
			else:a.on=false
		a.m=w
		if not a.on and a.p<=0 and(a.x!=Vector2.ZERO or a.v!=Vector2.ZERO):
			var E:=exp(-15*dt);var j:Vector2=a.v+a.x*15;a.x=(a.x+j*dt)*E;a.v=(a.v-j*15*dt)*E
			if absf(a.x.x)+absf(a.x.y)<5e-4:a.x=Vector2.ZERO;a.v=Vector2.ZERO
		if a.on and a.lyon and a.p<=0:
			var d:=angle_difference(cy,a.ly)
			if absf(d)>.75:a.lyon=false
			else:a.w=d
		else:a.w*=exp(-dt*11)
		var h:=0.0;var tt:=Vector2.ZERO
		if solf.is_valid() and ancre!=2 and nc!="e_mort" and nc!="esquive":
			var q:Vector2=w+a.x;h=solf.call(q.x,q.y,O.y)-O.y
			if absf(h)>.34:h=0
			if a.on:
				var ax:float=solf.call(q.x+.09,q.y,O.y)-solf.call(q.x-.09,q.y,O.y);var az:float=solf.call(q.x,q.y+.09,O.y)-solf.call(q.x,q.y-.09,O.y)
				if absf(ax)<.11 and absf(az)<.11:tt=Vector2(ax,az)/.18
		a.h+=(h-a.h)*(1-exp(-dt*(22 if a.on else 12)));a.t=a.t.lerp(tt,1-exp(-dt*14));bas_=minf(bas_,a.h)
	var cr:=creux-(tas.x if ancre==1 else 0.0)
	for s in 2:
		var a:Dictionary=ap[s]
		if absf(a.x.x)+absf(a.x.y)>.002 or absf(a.h+a.up-cr)>.002 or absf(a.w)>.01 or absf(a.t.x)+absf(a.t.y)>.02:
			var q:=Quaternion(Vector3.UP,a.w);var px:float=a.t.x*K-a.t.y*S;var pz:float=a.t.x*S+a.t.y*K
			if absf(px)+absf(pz)>.01:q=Quaternion(Vector3.UP,Vector3(-px,1,-pz).normalized())*q
			_jambe(JB[s],Vector3((a.x.x*K-a.x.y*S)/e,(a.h+a.up)/e-cr,(a.x.x*S+a.x.y*K)/e),true,q)
	creux+=(bas_/e-creux)*(1-exp(-dt*12))
static func vers(a:Vector3,b:Vector3)->Quaternion:
	if a.dot(b)>.999999:return Quaternion.IDENTITY
	return Quaternion(a,b) if a.dot(b)>-.9999 else Quaternion.IDENTITY
func _jambe(N:Array,d:Vector3,jambe:bool,lacet:=Quaternion.IDENTITY)->void:jambe_(sq,I,N,d,jambe,lacet)
static func jambe_(sq:Skeleton3D,I:Dictionary,N:Array,d:Vector3,jambe:bool,lacet:=Quaternion.IDENTITY)->void:
	var j0:int=I[N[0]];var j2:int=I[N[2]];var j4:int=I[N[4]];var g0:=sq.get_bone_global_pose(j0);var g1:=sq.get_bone_global_pose(I[N[1]]);var g2:=sq.get_bone_global_pose(j2);var g3:=sq.get_bone_global_pose(I[N[3]]);var g4:=sq.get_bone_global_pose(j4)
	var A:=g0.origin;var g:=g2.origin;var F:=g4.origin;var T:=F+d;var l1:=A.distance_to(g);var l2:=g.distance_to(F);var u:=T-A;var l0:=l1+l2;var d0:=u.length();var D:=l0*(.984+.0155*(1-exp(-(d0/l0-.984)/.0155))) if d0>l0*.984 else d0;u/=maxf(d0,1e-5)
	var q:=g-A;q-=u*q.dot(u)
	if jambe:
		var e:=.11-q.length()
		if e>0:var z:=sq.get_bone_global_pose(0).basis.z;q.x+=z.x*e;q.z+=z.z*e;q-=u*q.dot(u)
	if q.length_squared()<1e-6:return
	q=q.normalized();var x:=(l1*l1-l2*l2+D*D)/(2*D);var gg:=A+u*x+q*sqrt(maxf(0,l1*l1-x*x));var f2:=A+u*D
	var R1:=vers((g-A).normalized(),(gg-A).normalized());var t:=(R1*(F-g)).normalized();var R2:=vers(t,(f2-gg).normalized())*R1
	var pq:=sq.get_bone_global_pose(sq.get_bone_parent(j0)).basis.get_rotation_quaternion();sq.set_bone_pose_rotation(j0,pq.inverse()*(R1*g0.basis.get_rotation_quaternion()))
	sq.set_bone_pose_rotation(j2,(R1*g1.basis.get_rotation_quaternion()).inverse()*(R2*g2.basis.get_rotation_quaternion()))
	if jambe:sq.set_bone_pose_rotation(j4,(R2*g3.basis.get_rotation_quaternion()).inverse()*(lacet*g4.basis.get_rotation_quaternion()))
# le poing ou le pied arrive sur le corps vise
func _contact(dt:float)->void:
	contact.t+=dt
	if contact.t>contact.im+.13:contact=null;return
	var u:float=maxf(0,1-(contact.im-contact.t)/.10) if contact.t<contact.im else maxf(0,1-(contact.t-contact.im)/.13);var w:=u*u*(3-2*u)
	if w<.01:return
	var m:bool=contact.os[0]=="f";var s:String=contact.os.right(1);var c=contact.cible.call()
	if c==null:contact=null;return
	var d:Vector3=sq.global_transform.affine_inverse()*c-sq.get_bone_global_pose(I[("foot." if m else "wrist.")+s]).origin;var l:=d.length()
	if l<.75:_jambe(JB[0 if s=="L" else 1] if m else BR[s],d/maxf(l,1e-4)*w*minf(.36,maxf(0,l-(.10 if m else .12))),false)
# ---- pans de la ceinture : chaines simulees, repoussees par les jambes
var pan_n:=0;var pK:=5;var pr:PackedVector3Array;var px_:PackedVector3Array;var pv:PackedVector3Array;var pinit:=false
func _pans_init(skin:Skin)->void:
	pan_n=int(info.pans.n);pK=int(info.pans.r)+1;var z:Array=info.pans.pts
	for i in pan_n*pK:pr.append(Vector3(z[i*3],z[i*3+1],z[i*3+2]))
	px_.resize(pr.size());pv.resize(pr.size())
	for c in pan_n:for q in pK-1:var j:=n+c*(pK-1)+q;sq.set_bone_rest(j,Transform3D(Basis.IDENTITY,pr[c*pK+q]));skin.add_bind(j,Transform3D(Basis.IDENTITY,-pr[c*pK+q]))
func _pans(dt:float)->void:
	var E:=sq.global_transform;var g0:=sq.get_bone_global_pose(0);var m0:=g0*Transform3D(Basis.IDENTITY,-os0(0));var jm:=[]
	var ml:=[]
	for s in["L","R"]:
		var j:int=I["upperleg01."+s];ml.append(sq.get_bone_global_pose(j)*Transform3D(Basis.IDENTITY,-os0(j)));var a:=E*sq.get_bone_global_pose(j).origin;var b:=E*sq.get_bone_global_pose(I["lowerleg01."+s]).origin;var f:=E*sq.get_bone_global_pose(I["foot."+s]).origin;jm.append([a,b,.118*ech]);jm.append([b,f,.085*ech])
	var ro:=PackedVector3Array();ro.resize(pr.size())
	for i in pr.size():
		var r:=pr[i];var t:=m0*r;var q:=i%pK
		if q:t=t.lerp(ml[0 if r.x>0 else 1]*r,minf(1,absf(r.x)/.13)*(.92 if r.z>0 else .62)*(.7 if q==1 else 1.0))
		ro[i]=E*t
	if not pinit or px_[0].distance_to(ro[0])>3:
		for i in pr.size():px_[i]=ro[i];pv[i]=Vector3.ZERO
		pinit=true
	var fwd:=(E.basis*m0.basis.z);fwd.y=0;fwd=fwd.normalized();var ss:=mini(3,ceili(dt/.0085));var h:=minf(dt,.05)/maxi(1,ss);var am:=exp(-h*5.5)
	for q in ss:
		for c in pan_n:
			px_[c*pK]=ro[c*pK]
			for kk in range(1,pK):
				var i:=c*pK+kk;var x:=px_[i];var o:=x;var v:=pv[i]*am;v.y-=9.8*h;x+=v*h+(ro[i]-x)*((70 if kk==1 else 22 if kk==2 else 9)*h*h)
				for J in jm:
					var C:=Geometry3D.get_closest_point_to_segment(x,J[0],J[1]);var w:=x-C;var l:=w.length_squared();var r:float=J[2]
					if l<r*r:var b:=w.dot(fwd);var g:=minf(.05,-b+sqrt(maxf(0,b*b-l+r*r)));x+=fwd*g;o+=fwd*g*.92
				x.y=maxf(x.y,position.y+.03);var pv_:=px_[i-1];x=pv_+(x-pv_).normalized()*pr[i].distance_to(pr[i-1])*ech;v=((x-o)/h).limit_length(7);px_[i]=x;pv[i]=v
	var Ei:=E.affine_inverse();var q0:=m0.basis.get_rotation_quaternion()
	for c in pan_n:for q in pK-1:
		var i:=c*pK+q;var a:=Ei*px_[i];var b:=Ei*px_[i+1];var j:=n+c*(pK-1)+q;sq.set_bone_pose_position(j,a);sq.set_bone_pose_rotation(j,vers((q0*(pr[i+1]-pr[i])).normalized(),(b-a).normalized())*q0)

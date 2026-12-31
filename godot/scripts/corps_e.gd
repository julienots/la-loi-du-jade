# Corps d'ennemi : lecteur d'animation du moteur, plus la reaction aux coups et les pieds au sol
class_name CorpsE extends Node3D
var bas_:=0.0
static var lib:AnimationLibrary
var sq:Skeleton3D;var ap:AnimationPlayer;var nom:="";var k:=1.0;var vit:=1.0;var ech:=1.0;var mail:={};var res_:=Vector4.ZERO;var lac:=0.0;var acc:=0.0;var I:={};var pente:=Vector3.UP;var pq:=Quaternion.IDENTITY
func _init(nm:String,e:float,te:=0)->void:
	var info:=Corps.info_de(nm);var H:PackedFloat32Array=PackedFloat32Array(info.H);k=float(info.han)/Base.han;I=Base.ib;if lib==null:lib=load("res://mesh/gestes_ennemis.res")
	sq=Skeleton3D.new();sq.name="Sq";add_child(sq);ech=e;sq.scale=Vector3.ONE*e;bas_=float(info.bas);sq.position.y=-bas_*e;var n:=Base.os_.size();var skin:=Skin.new()
	for j in n:sq.add_bone(String(Base.os_[j]).replace(".","_"))
	sq.add_bone("base")
	for j in n:var q:=Base.par[j];var h:=Vector3(H[j*3],H[j*3+1],H[j*3+2]);sq.set_bone_parent(j,n if q<0 else q);sq.set_bone_rest(j,Transform3D(Basis.IDENTITY,Vector3.ZERO if q<0 else h-Vector3(H[q*3],H[q*3+1],H[q*3+2])));skin.add_bind(j,Transform3D(Basis.IDENTITY,-h))
	sq.set_bone_rest(n,Transform3D(Basis.IDENTITY,Vector3(H[0],H[1],H[2])));sq.reset_bone_poses()
	for m in info.mailles:
		var mi:=MeshInstance3D.new();mi.mesh=load("res://mesh/%s_%s.res"%[nm,m[0]]);mi.skin=skin;sq.add_child(mi);mi.skeleton=NodePath("..");mi.material_override=Matieres.teint(m[1],te) if te and m[0]=="tenue" else Matieres.de(m[1]);mail[m[0]]=mi;if mi.mesh.get_blend_shape_count()>=5:vis.append(mi)
		mi.custom_aabb=AABB(Vector3(-1.4,-.5,-1.4),Vector3(2.8,3,2.8));mi.lod_bias=.7;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var om:=MeshInstance3D.new();om.mesh=load("res://mesh/%s_ombre.res"%nm);om.skin=skin;sq.add_child(om);om.skeleton=NodePath("..");om.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;om.custom_aabb=AABB(Vector3(-1.4,-.5,-1.4),Vector3(2.8,3,2.8))
	poing=info.get("poing",[])
	if poing.size():
		for j in n:
			var x:String=Base.os_[j]
			if x.ends_with(".R")and(x.begins_with("clav")or x.begins_with("shou")or x.begins_with("upperarm")or x.begins_with("lowerarm")or x.begins_with("wrist")or x.begins_with("finger")or x.begins_with("meta")):brd.append(j)
	ap=AnimationPlayer.new();add_child(ap);ap.root_node=NodePath("..");ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL;ap.add_animation_library("",lib)
var bouge:=Callable();var vis:=[];var poing:Array=[];var brd:=[];var bg:=1.0;var fl:=1.0;var gt:=randf()*2;var regard:=Vector2.ZERO;var rl:=Vector2.ZERO;var eteint:=0.0;var parle_:=0.0;var humeur:=Vector3.ZERO;var vf:=PackedFloat32Array([0,0,0,0,0]);var vc:=randf()*4;var vb:=0.0
func plus(o:String,ax:Vector3,a:float)->void:var j:int=I[o];sq.set_bone_pose_rotation(j,Quaternion(ax,a)*sq.get_bone_pose_rotation(j))
func _pres(dt:float)->void:
	# de pres : arme bien tenue, regard, visage
	var c:=nom
	if poing.size()and mail.has("arme")and mail.arme.visible:
		var ck:=c.contains("garde")or c.contains("avance")or c.contains("recule")or c.contains("cote_")or c.contains("repos")or c.contains("course")or c=="calme"or c=="parle";bg+=((1.0 if ck else 0.0)-bg)*(1-exp(-dt*(7 if ck else 20)))
		if bg>.01:
			var e:=bg*(.55 if c.contains("course") else 1.0);var l:=.25 if c.contains("repos")or c=="calme"or c=="parle" else 1.0;fl+=(l-fl)*(1-exp(-dt*7));gt+=dt;var q:Dictionary=Base.clips.calme;var i:=int(fposmod(gt*q.fps,q.f-1))*Base.os_.size()
			for j in brd:var v:Vector4=q.q[i+j];sq.set_bone_pose_rotation(j,sq.get_bone_pose_rotation(j).slerp(Quaternion(v.x,v.y,v.z,v.w),e))
			plus("upperarm01.R",Vector3.RIGHT,-.38*e*fl);plus("lowerarm01.R",Vector3.RIGHT,-1.05*e*fl)
		for z in poing:sq.set_bone_pose_rotation(int(z[0]),Quaternion(z[1],z[2],z[3],z[4]))
	rl=rl.lerp(regard,1-exp(-dt*7))
	if rl.length()>.01:
		for b in[["neck01",.25],["neck02",.25],["head",.5]]:plus(b[0],Vector3.UP,rl.x*b[1]);plus(b[0],Vector3.RIGHT,rl.y*b[1])
	if vis.is_empty():return
	vc-=dt
	if vc<0:vc=randf_range(1.8,5.4);vb=1
	vb=maxf(0,vb-dt*5.2);var bat:=c.begins_with("e_coup")or c.begins_with("e_lame")or c.begins_with("e_vole")or c.begins_with("coup");var peu:=c.contains("peur")or c.contains("rend")or c.contains("recule")or c.contains("fuite");var col:=bat or c.contains("garde")or c.contains("avance")or c.contains("vise")
	var T:=[maxf(parle_,.35 if bat else 0.0)*(1-eteint*.7),maxf(sin(minf(1,vb)*PI),eteint),maxf(humeur.x,.9 if peu else 0.0),maxf(humeur.y,.8 if col else 0.0),humeur.z]
	for i in 5:vf[i]+=(float(T[i])-vf[i])*(1-exp(-dt*(40.0 if i==1 else 5.0 if i>1 else 26.0)))
	for m in vis:for i in 5:m.set_blend_shape_value(i,0.0 if vf[i]<.004 else vf[i])
func arme(v:bool)->void:
	if mail.has("arme"):mail.arme.visible=v
func joue(n:String,fondu:=.18,force:=false,v:=1.0)->void:
	if n==nom and not force:return
	nom=n;vit=v;ap.speed_scale=v
	if force:ap.stop(true)
	ap.play(n,fondu)
func fini()->bool:return not ap.is_playing()
func choc(x:float,z:float,f:float)->void:res_.z+=x*f;res_.w+=z*f
func tourne(y:float)->void:lac=clampf(lac-angle_difference(rotation.y,y),-3.1,3.1);rotation.y=y
func os(n:String,l:=Vector3.ZERO)->Vector3:return sq.global_transform*(sq.get_bone_global_pose(I[n])*l)
# les pieds restent ou ils se posent, comme ceux du heros : petits pas sur place, retour avec l'elan, hauteur du sol
var appui:=[{},{}];var ancre:=1;var cx_:=Vector2.INF
func _cale(dt:float,C:Collisions)->void:
	var E:=sq.global_transform;var Ei:=E.affine_inverse();var O:=global_position;var c:Dictionary=Base.clips.get(nom,{});var bit:=0;var o2:=Vector2(O.x,O.z)
	if cx_==Vector2.INF or cx_.distance_to(o2)>1.2:
		for s in 2:appui[s]={"on":false,"non":false,"x":Vector2.ZERO,"v":Vector2.ZERO,"l":Vector2.ZERO,"m":null,"h":0.0,"p":0.0,"up":0.0,"o":Vector2.ZERO,"T":.2,"haut":0.0}
	cx_=o2
	if c.has("k")and ancre!=2:var m:=int(c.f)-1;var i:=roundi(ap.current_animation_position*float(c.fps)) if ap.is_playing() else m;bit=c.k[posmod(i,m) if c.has("v") else clampi(i,0,m)]
	var debout:=ancre!=2 and(nom=="calme"or nom=="parle"or nom.begins_with("e_repos")or nom.begins_with("e_garde"))
	for s in 2:
		var a:Dictionary=appui[s];var P:=E*sq.get_bone_global_pose(I[Corps.JB[s][4]]).origin;var w:=Vector2(P.x,P.z)
		if debout:
			var b:Dictionary=appui[1-s]
			if a.p>0:
				a.p=maxf(0,a.p-dt/a.T);var u:float=1-a.p;a.x=a.o*(1-u*u*(3-2*u));a.up=sin(PI*u)*a.haut
				if a.p==0:a.on=true;a.l=w;a.x=Vector2.ZERO;a.up=0.0
			else:
				if not a.on:a.on=true;a.l=w+a.x
				a.v=Vector2.ZERO;a.x=a.l-w;var l:float=a.x.length()
				if l>.05 and not(b.p>.35)and l>=b.x.length()*(0.0 if b.p>0 else .999)or l>.45:a.o=a.x*minf(1,.45/l);a.x=a.o;a.p=1.0;a.on=false;a.T=.20+minf(.12,l*.35);a.haut=.018+minf(.05,l*.18)
		else:
			a.p=0.0;a.up=0.0;var vp:=0.0 if a.m==null else w.distance_to(a.m)/maxf(dt,.004);var t:=(bit>>s)&1
			if not t:a.non=false
			if t and(a.on or(not(a.non and a.x.length()>.10)and vp<4)):
				if not a.on:a.on=true;a.non=false;a.l=w+a.x
				var X:Vector2=a.l-w
				if X.length()>.30:a.on=false;a.non=true
				else:a.v=a.v.lerp((X-a.x)*minf(200,1/maxf(dt,1e-4)),.7);a.x=X
			else:a.on=false
		a.m=w
		if not a.on and a.p<=0 and(a.x!=Vector2.ZERO or a.v!=Vector2.ZERO):
			var e:=exp(-15*dt);var j:Vector2=a.v+a.x*15;a.x=(a.x+j*dt)*e;a.v=(a.v-j*15*dt)*e
			if absf(a.x.x)+absf(a.x.y)<5e-4:a.x=Vector2.ZERO;a.v=Vector2.ZERO
		var h:=0.0
		if C!=null and ancre==1:
			h=C.sol(w.x+a.x.x,w.y+a.x.y,O.y,.3)-O.y
			if absf(h)>.34:h=0
		a.h+=(h-a.h)*(1-exp(-dt*(22 if a.on else 12)))
	var bas:=minf(0,minf(appui[0].h,appui[1].h));creux+=(bas-creux)*(1-exp(-dt*12))
	for s in 2:
		var a:Dictionary=appui[s]
		if absf(a.x.x)+absf(a.x.y)>.002 or absf(a.h+a.up-creux)>.004:Corps.jambe_(sq,I,Corps.JB[s],Ei.basis*Vector3(a.x.x,a.h+a.up-creux,a.x.y),true)
var creux:=0.0
func maj(dt:float,d:float,_C:Collisions)->void:
	# au loin, les corps sont animes moins souvent
	acc+=dt;var pas:=0.0 if d<16 else 1/31.0 if d<35 else 1/16.0
	if acc<pas:return
	dt=acc;acc=0;ap.advance(dt);lac*=exp(-dt*11);var loc:=(global_basis.inverse()*pente).normalized();pq=pq.slerp(Quaternion(Vector3.UP,loc),1-exp(-dt*9));sq.basis=Basis(pq*Quaternion(Vector3.UP,lac)).scaled(Vector3.ONE*ech)
	if res_!=Vector4.ZERO:
		var s:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/s
		for q in s:res_.z+=(-170*res_.x-15*res_.z)*h;res_.w+=(-170*res_.y-15*res_.w)*h;res_.x+=res_.z*h;res_.y+=res_.w*h
		var a:=clampf(res_.y,-.7,.7);var b:=clampf(res_.x,-.6,.6)
		for o in[["spine05",.10],["spine03",.22],["spine01",.26],["neck01",.18],["head",.34]]:var j:int=I[o[0]];sq.set_bone_pose_rotation(j,Quaternion(Vector3.BACK,-b*o[1])*Quaternion(Vector3.RIGHT,a*o[1])*sq.get_bone_pose_rotation(j))
		if absf(res_.x)+absf(res_.y)+absf(res_.z)+absf(res_.w)<.004:res_=Vector4.ZERO
	if d<14:_pres(dt)
	if d<11:sq.position.y=-bas_*ech+creux;_cale(dt,_C)
	elif creux!=0:creux=0;cx_=Vector2.INF;sq.position.y=-bas_*ech

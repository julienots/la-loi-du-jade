# Le Dragon : la colere des dix anneaux prend corps ; les anneaux restent enfiles sur lui
class_name Dragon extends Node3D
const NA:=108;const NS:=18;const ESP:=.128
var J;var on:=false;var ph:="";var t:=0.0;var e:=1.0;var haut:=4.2;var a0:=0.0;var mor:=0.0;var tr:=0.0;var uf:=0.0;var uv:=0.0;var res_:=0.0;var ru:=false;var vus:={};var coups:=0;var p:=Vector3.ZERO;var v:=Vector3(0,0,1);var L:=PackedVector3Array();var T:=PackedVector3Array();var Up:=PackedVector3Array();var C:=PackedVector3Array();var EP:=PackedFloat32Array();var corps:MeshInstance3D;var tete:MeshInstance3D;var mach:MeshInstance3D;var pat:=[];var ep:MultiMesh;var mc:ShaderMaterial;var mt:ShaderMaterial;var tw:=0.0
static func epais(s:float)->float:return .20+.115*sin(minf(1,s/.42)*PI*.5) if s<.42 else .315*pow(maxf(0,1-(s-.42)/.585),.78)+.012
func _init(j)->void:
	J=j;visible=false;L.resize(NA);T.resize(NA);Up.resize(NA);C.resize(NA);mc=ShaderMaterial.new();mc.shader=load("res://shaders/dragon_corps.gdshader");mt=ShaderMaterial.new();mt.shader=load("res://shaders/dragon_tete.gdshader")
	var A:=[];A.resize(Mesh.ARRAY_MAX);var P:=PackedVector3Array();var U:=PackedVector2Array();var N:=PackedVector3Array();var I:=PackedInt32Array()
	for i in NA:
		EP.append(epais(i/float(NA-1)))
		for k in NS+1:
			P.append(Vector3(i,0,0));N.append(Vector3.UP);U.append(Vector2(i/float(NA-1),k/float(NS)));if i<NA-1 and k<NS:var a:=i*(NS+1)+k;var b:=a+NS+1;I.append_array([a,b,a+1,b,b+1,a+1])
	A[0]=P;A[1]=N;A[4]=U;A[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A);corps=_m(m,mc);tete=_m(load("res://mesh/dragon_tete.res"),mt);mach=_m(load("res://mesh/dragon_machoire.res"),mt);var i:=0
	for s in[.20,.20,.60,.60]:var q:=_m(load("res://mesh/dragon_patte.res"),mt);q.set_instance_shader_parameter("us",s);pat.append([q,s,1.0 if i%2 else -1.0]);i+=1
	ep=MultiMesh.new();ep.transform_format=MultiMesh.TRANSFORM_3D;ep.use_custom_data=true;ep.mesh=load("res://mesh/dragon_epine.res");ep.instance_count=56;for k in 56:ep.set_instance_custom_data(k,Color((3+k*1.82)/NA,0,0));var o:=MultiMeshInstance3D.new();o.multimesh=ep;o.material_override=mt;o.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));add_child(o)
func _m(m:Mesh,k:Material)->MeshInstance3D:var o:=MeshInstance3D.new();o.mesh=m;o.material_override=k;o.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000)) if m is ArrayMesh and k==mc else AABB();add_child(o);return o
func lance()->void:
	var H=J.H;var P:Vector3=H.pos();on=true;visible=true;ph="nait";t=0;mor=0;coups=0;ru=false;vus.clear();e=1.0 if J.ville else .66;haut=4.2 if J.ville else 2.0;a0=H.p.rotation.y;_nait(0);L.fill(p);C.fill(p);Up.fill(Vector3.UP);T.fill(Vector3.FORWARD);res_=0;H.a.fg=null;H.a.figure("dragon",{"D":self,"T":1e9});J.pu.charge=1.1;J.pu.blocs(P,20,1.6,8,1.05,.9);J.pu.bulle(P+Vector3.UP,3,.5,.05);J.son("aspire",P,1);J.vibre(120)
func _nait(x:float)->void:var P:Vector3=J.H.pos();var k:=minf(1,x/1.25);var a:=a0+PI*.5+k*k*8.6+k*1.8;var r:=(.55+1.75*sin(k*PI*.62))*e;p=P+Vector3(sin(a)*r,.35+(haut-.6)*k*k,cos(a)*r)
func cache()->void:
	on=false;visible=false;if J.H.a.fg!=null and J.H.a.fg.n=="dragon":J.H.a.tout_bras()
func rugit()->void:
	mor=1;tr=.75;uf=1.5;J.pu.bulle(p,7,.6,.055);J.pu.lueur(p,60);J.secoue(.5);J.vibre(200);J.son("rugit",p,1.4);for q in J.E.duplicate():if q.vivant and q.pos().distance_to(J.H.pos())<26:q.effraie(.34)
	J.souffle(J.H.pos(),5,5)
func _cible():
	var b=null;var bs:=1e9
	for q in J.E:
		if not q.vivant or q.etat=="rend":continue
		if q.pos().distance_to(J.H.pos())>30 or J.t-vus.get(q,-9.0)<1.15:continue
		var l:float=q.pos().distance_to(p)+(12 if q.etat=="fuite" else 0);if l<bs:bs=l;b=q
	return b
func maj(dt:float)->void:
	if not on or dt<=0:return
	var H=J.H;t+=dt;if(J.cine or H.etat=="mort" or not J.en_jeu)and ph!="fin":ph="fin";t=0
	uf*=exp(-dt*3);tr=maxf(0,tr-dt);mor=Heros.lis(mor,1.0 if tr>0 else .18+.12*sin(J.t*5),16 if tr>0 else 6,dt);var y0:float=J.C.sol(p.x,p.z,p.y+.5,.3)
	if ph=="nait":
		uv=minf(1.02,t/.95);var a:=p;_nait(t);v=(p-a)/dt;if t>1.0 and not ru:ru=true;rugit()
		if t>1.25:ph="chasse";t=0;v=v.limit_length(15)
	elif ph=="chasse":
		var q=null if res_>0 else _cible();res_-=dt;var but:Vector3;var P:Vector3=H.pos();var vm:=15.5;var l5:=false
		if q!=null:
			but=q.pos()+Vector3(0,1.05,0);var l:=but.distance_to(p);if l>7:but.y+=minf(1.6,(l-7)*.35)
			l5=l<5;vm=20.0 if l<6 else 16.5;if l<3:tr=maxf(tr,.16)
			if l<1.25*e+.35:
				vus[q]=J.t;res_=.34;coups+=1;var D:=Vector3(v.x,0,v.z).normalized();var x:Vector3=q.pos()+Vector3(0,1.1,0);q.touche(150 if q.t.get("boss",false) else 95,D,1.7,2.2,q.t.get("boss",false));J.fx.impact(x,D,2);J.pu.choc(x,D,1.6);J.pu.fissure(q.pos(),1.7,7);J.pu.blocs(q.pos(),9,.5,5,0,.8);J.souffle(q.pos(),3,6);J.son("coup",x,1.2,.75);J.secoue(.3);J.gel=maxf(J.gel,.05);J.compte(1);J.vibre(40)
				for o in J.E.duplicate():if o!=q and o.vivant:
					var d:float=o.pos().distance_to(q.pos());if d<1.7:o.touche(40,D,1.1,1.2,o.t.get("boss",false))
					elif d<14:o.effraie(.13)
		else:var a:=atan2(p.x-P.x,p.z-P.z)+.75;var r:=2.6 if e<1 else 4.6;but=P+Vector3(sin(a)*r,haut*.62+sin(J.t*2.3)*.6*e,cos(a)*r);vm=11.5
		J.casse(p-Vector3.UP,1.2,200*dt);var d:=(but-p).normalized();var c:=v.normalized();var an:=c.angle_to(d);var mx:=((7.5 if l5 else 5.2) if q!=null else 3.8)*dt
		if an>1e-4:
			if an<=mx:c=d
			else:
				# demi-tour impossible sur place : il tourne autour d'un axe
				var x:=c.cross(d);if x.length_squared()<1e-6:x=Vector3.UP
				c=c.rotated(x.normalized(),mx)
		v=c*Heros.lis(v.length(),vm,4,dt);p+=v*dt;var mi:=y0+.62*e;if p.y<mi:p.y=mi;v.y=maxf(v.y,1.5)
		if not J.ville and p.y>P.y+2.5:p.y=P.y+2.5;v.y=minf(0,v.y)
		if t>7.2:ph="fin";t=0;tr=.5;J.son("rugit",p,.7)
	else:
		uv=1-t/.85;if t>.18 and H.a.fg!=null and H.a.fg.n=="dragon":H.a.fin_figure()
		p+=v*dt*.6;if t>.85:on=false;visible=false;return
	_corps_();tw-=dt;if tw<0:tw=.24;J.son("geste",p,.35,.6)
	if randf()<dt*50:var i:=randi()%80;J.fx.un(C[i]+Vector3(randf()-.5,randf()-.3,randf()-.5)*EP[i]*2*e,Vector3((randf()-.5)*2,randf()*1.6,(randf()-.5)*2),.5+randf()*.9,.008+randf()*.01,0,Vector3(2.8,.95,.16),1.4)
	if randf()<dt*9:var i:=8+randi()%60;J.pu.arc(C[i],C[i+5],.12,.9)
	for m in[mc,mt]:m.set_shader_parameter("uV",uv);m.set_shader_parameter("uM",mor);m.set_shader_parameter("uF",uf)
func _q(i:int)->Basis:var x:=Up[i].cross(T[i]).normalized();return Basis(x,T[i].cross(x),T[i])
func _corps_()->void:
	var E:=ESP*e;L[0]=p;for i in range(1,NA):var a:=L[i]-L[i-1];var l:=a.length();if l>E:L[i]=L[i-1]+a*(E/l)
	var c4:=PackedVector4Array();var n4:=PackedVector4Array();c4.resize(NA);n4.resize(NA);var u:=Vector3.UP;var jt:float=J.t
	for i in NA:
		var a:=L[maxi(0,i-2)]-L[mini(NA-1,i+2)];if a.length_squared()<1e-7:a=v
		T[i]=a.normalized() if i else v.normalized();u+=Vector3.UP*.12;u-=T[i]*u.dot(T[i]);if u.length_squared()<1e-4:u=Vector3.RIGHT
		u=u.normalized();Up[i]=u;var s:=i/float(NA-1);var m:=e*minf(1,s*5);C[i]=L[i]+u.cross(T[i]).normalized()*sin(s*17-jt*6.5)*.20*m+u*cos(s*13-jt*5.2)*.13*m;c4[i]=Vector4(C[i].x,C[i].y,C[i].z,EP[i]*e);n4[i]=Vector4(u.x,u.y,u.z,0)
	mc.set_shader_parameter("C",c4);mc.set_shader_parameter("N",n4);var k:=1.04*e;var B:=_q(0);tete.transform=Transform3D(B.scaled(Vector3.ONE*k),C[0]+T[0]*.5*k);mach.transform=Transform3D((B*Basis(Vector3.RIGHT,.10+mor*.62)).scaled(Vector3.ONE*k),tete.position+B*Vector3(0,-.105,-.02)*k);var j:=0
	for q in pat:var i:=roundi(q[1]*(NA-1));B=_q(i);var r:=EP[i]*e;q[0].transform=Transform3D((B*Basis.from_euler(Vector3(.55+sin(jt*5+j*1.9)*.42,0,q[2]*.42),EULER_ORDER_XYZ)).scaled(Vector3.ONE*(.86 if q[1]<.4 else .78)*e),C[i]+B*Vector3(q[2]*r*.8,-r*.22,0));j+=1
	for z in 56:var i:=mini(NA-1,3+int(z*1.82));ep.set_instance_transform(z,Transform3D(_q(i).scaled(Vector3.ONE*(.55+1.25*EP[i]/.315)*e*(.8 if z%2 else 1.0)),C[i]+Up[i]*EP[i]*e*.93))
func ec(i:int,ri:float)->float:return EP[9+i*7]*e*1.03/ri
func anneau(i:int,_ri:float)->Transform3D:var j:=9+i*7;return Transform3D(Basis(Corps.vers(Vector3.UP,T[j])),C[j])

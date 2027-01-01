# Les dix anneaux : cinq par avant-bras. Ils partent du poing, suivent le doigt, se rangent un a un.
class_name Anneaux extends Node3D
const KA:=.82
const TR:=20;const TL:=58
class A:
	var i:int;var c:String;var k:int;var etat:="bras";var x:=Vector3.ZERO;var v:=Vector3.ZERO;var q:=Quaternion.IDENTITY;var t:=0.0;var spin:=0.0;var h:=PackedVector3Array();var att:=0.0;var ro:=0.0;var rk:=1.0;var b:=0.0;var bv:=0.0;var s:=0.0;var s0:=0.0;var ee:=0.0;var tg:=Vector3.FORWARD;var o:=Vector3.ZERO;var w:=Vector3.ZERO;var arme:=false;var col:=0;var at:=0.0;var D:=1.0;var g:=0.0;var m:=0.0;var rg:=0;var flash:=0.0;var tl:=-1.0;var f:=0.0;var pv:=Vector3.ZERO;var tm:=0.0;var tir=null
var p:Corps;var d:Array[A]=[];var mm:MultiMesh;var mat:ShaderMaterial;var T:=0.0;var guide:=false;var el:={"L":9.0,"R":9.0};var ra:={};var tc=null;var fg=null;var lum:OmniLight3D;var ac:=0.0;var tr:MeshInstance3D;var tm_:ShaderMaterial;var hh:=PackedVector3Array();var ff:=PackedFloat32Array();var mo:MultiMesh;var touches:={};var en:=.62
signal depart(a:A);signal retour(a:A,plein:bool);signal touche(a:A,p:Vector3,q:Vector3);signal sur_mur(p:Vector3,a:A);signal trace_finie()
var mur:=Callable();var lent:=1.0;var retenu:=false;var nid:=Callable();var visible_:=true
func _init(c:Corps)->void:
	p=c;top_level=true
	for i in 10:
		var a:=A.new();a.i=i;a.c=AnnPose.C[i];a.k=i%5;a.spin=i*1.3;a.h.resize(TR);d.append(a)
	for s in["L","R"]:ra[s]={"W":Vector3.ZERO,"K":Vector3.ZERO,"o":Vector3.FORWARD,"b":Vector3.ZERO,"v":Vector3.ZERO,"ax":Vector3.DOWN,"j":0.0,"l":-9.0,"n":false}
	mat=ShaderMaterial.new();mat.shader=load("res://shaders/anneau.gdshader")
	for z in[["tc","c"],["tn","n"],["td","d"]]:mat.set_shader_parameter(z[0],load("res://tex/anneaux_%s.png"%z[1]))
	mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=_tore();mm.instance_count=10
	var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.material_override=mat;mi.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;mi.layers=2;add_child(mi)
	# leur ombre, avec un tore plus leger
	mo=MultiMesh.new();mo.transform_format=MultiMesh.TRANSFORM_3D;mo.use_custom_data=true;mo.mesh=_tore(28,4);mo.instance_count=10;var oo:=MultiMeshInstance3D.new();oo.multimesh=mo;oo.material_override=mat;oo.custom_aabb=mi.custom_aabb;oo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;add_child(oo)
	# trainees : un seul ruban fixe, courbe par la carte graphique a partir des vingt dernieres positions
	var V:=PackedVector3Array();var I:=PackedInt32Array()
	for i in 10:for k in TL:
		var o:=(i*TL+k)*2;V.append(Vector3(1,k,i));V.append(Vector3(-1,k,i))
		if k<TL-1:I.append_array([o,o+1,o+3,o,o+3,o+2])
	var Q:=[];Q.resize(Mesh.ARRAY_MAX);Q[0]=V;Q[12]=I;var am:=ArrayMesh.new();am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,Q);tr=MeshInstance3D.new();tr.mesh=am;tm_=ShaderMaterial.new();tm_.shader=load("res://shaders/trainee.gdshader");tr.material_override=tm_;tr.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;tr.custom_aabb=mi.custom_aabb;add_child(tr);hh.resize(10*TR);ff.resize(10)
	lum=OmniLight3D.new();lum.light_color=Color(1,.665,.35);lum.omni_range=7;lum.light_energy=0;add_child(lum)
func _tore(NU:=96,saut:=2)->ArrayMesh:
	var P:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var I:=PackedInt32Array();var pr:=[]
	for i in range(0,AnnPose.PROF.size(),saut):pr.append(AnnPose.PROF[i])
	var nv:=pr.size()
	for i in NU+1:
		var a:=i/float(NU)*TAU
		for k in nv+1:
			var q:Vector2=pr[k%nv];var e:Vector2=pr[(k+1)%nv]-pr[(k+nv-1)%nv];e=e.normalized();P.append(Vector3(cos(a)*q.x,q.y,-sin(a)*q.x));N.append(Vector3(cos(a)*e.y,-e.x,-sin(a)*e.y));U.append(Vector2(i/float(NU),1-k/float(nv)))
	for i in NU:for k in nv:var a:=i*(nv+1)+k;var o:=nv+1;I.append_array([a,a+o+1,a+o,a,a+1,a+o+1])
	var A_:=[];A_.resize(Mesh.ARRAY_MAX);A_[0]=P;A_[1]=N;A_[4]=U;A_[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A_);return m
# ranges dans la soie, eteints ; puis reveilles un a un
func range_(f:Callable)->void:
	guide=false;fg=null;tc=null;nid=f;en=.03
	for a in d:a.etat="boite";a.ro=0;a.b=0;a.bv=0;a.flash=0;a.f=0;a.v=Vector3.ZERO;a.tl=-1
func eveille(o:Dictionary)->void:
	fg={"n":"eveil","t":0.0,"T":1e9};fg.merge(o,true)
	for a in d:a.etat="orbe";a.t=9
func tout_bras()->void:
	guide=false;fg=null;tc=null;lent=1;retenu=false
	for a in d:a.tir=null;a.etat="bras";a.f=0;a.ro=0;a.b=0;a.bv=0;a.tl=-1
func dehors()->bool:
	for a in d:if a.etat!="bras":return true
	return false
var bone:={}
func _place(a:A)->Transform3D:
	var g:Transform3D=bone[a.c];var q:=g.basis.get_rotation_quaternion();var x:Vector3=g*AnnPose.P[a.i];q=q*AnnPose.Q[a.i];var u:float=el[a.c]
	if u<1.05:
		var s:=u/.09 if u<.09 else pow(1-(u-.09)/.96,2);var y:=q*Vector3.UP
		if y.dot(ra[a.c].W-x)<0:y=-y
		x+=y*s*(.16+.10*(4-a.k));a.ee=s
	else:a.ee=0
	var o:float=ra[a.c].j*(1-.13*a.k)+a.b;x+=ra[a.c].ax*o
	if a.ro:q=q*Quaternion(Vector3.UP,a.ro)
	return Transform3D(Basis(q),x)
func _rails(dt:float)->void:
	var Y:=p.rotation.y;var G:=p.sq.global_transform
	for c in["L","R"]:
		var r:Dictionary=ra[c];var b:=G*p.sq.get_bone_global_pose(p.I["lowerarm02."+c]);bone[c]=b;var w:=G*p.sq.get_bone_global_pose(p.I["wrist."+c]).origin
		if dt>0:
			var v:Vector3=(w-r.W)/dt
			if r.n:r.j+=(clampf(-((v-r.v)/dt).dot(r.ax)*.00016,-.006,.006)-r.j)*(1-exp(-dt*26))
			r.v=v;r.n=true
		r.W=w;r.ax=(w-b.origin).normalized();r.K=G*p.sq.get_bone_global_pose(p.I["finger3-1."+c]).origin;r.o=((r.K-w).normalized()+r.ax).normalized();r.b=(Vector3(sin(Y),.16,cos(Y))-r.o)*clampf((-r.o.y-.15)*2.2,0,1)*1.5
func _rail(c:String,P0:Vector3,s:float)->Vector3:
	var r:Dictionary=ra[c];var l1:=P0.distance_to(r.W);var l2:float=r.W.distance_to(r.K)
	if s<=l1:return P0.lerp(r.W,maxf(0,s)/l1)
	s-=l1
	if s<=l2:return r.W.lerp(r.K,s/l2)
	s-=l2;return r.K+r.o*s+r.b*s*s
var lg:=0.0
func _suit(a:A,s:float)->Transform3D:
	var P0:=_place(a);var h:=minf(.035,maxf(0,s)*.5);var x:=(_rail(a.c,P0.origin,s-h)+_rail(a.c,P0.origin,s)+_rail(a.c,P0.origin,s+h))/3;var t:=(_rail(a.c,P0.origin,s+.03)-_rail(a.c,P0.origin,maxf(0,s-.03))).normalized();a.tg=t;var l:=P0.origin.distance_to(ra[a.c].W);var q:=P0.basis.get_rotation_quaternion();var y:=q*Vector3.UP
	if y.dot(t)<0:t=-t
	lg=l+ra[a.c].W.distance_to(ra[a.c].K);return Transform3D(Basis(Corps.vers(y,y.lerp(t,clampf(s/l,0,1)).normalized())*q),x)
func elan(c:String)->void:el[c]=0.0
func lance()->void:
	if guide:return
	guide=true;fg=null;tc=null;touches.clear()
	for a in d:
		a.tir=null;a.att=.030*(a.k if a.c=="R" else a.k+5)
		if a.etat=="bras":a.etat="part"
		else:a.etat="vol";a.t=0
func rappel()->void:
	if not guide:return
	guide=false;tc=null;var L:=d.filter(func(a):return a.etat!="bras");L.sort_custom(func(a,b):return a.k>b.k if a.k!=b.k else a.c>b.c)
	for i in L.size():var a:A=L[i];a.etat="bras" if a.etat=="part" else "retour";a.t=-i*.022;a.arme=false;a.col=0
func _rentre(a:A,t:=0.0)->void:a.tir=null;a.etat="retour";a.t=t;a.arme=false;a.col=0
# un anneau part seul : z = {f: ou aller, v: vitesse, fin: a l'arrivee, ech: taille}
func tire(i:int,z:Dictionary)->void:
	var a:=d[i];a.tir=z
	if a.etat=="bras":a.etat="part";a.att=0
	elif a.etat=="part":a.att=0
	else:a.etat="tir";a.t=0
func trace_debut()->void:
	guide=false;fg=null;touches.clear();tc={"P":PackedVector3Array(),"A":PackedFloat32Array(),"S":0.0,"L":0.0,"t":0.0,"fin":false,"n":10,"tours":0,"V":23.0,"Lt":0.0,"m":Vector3.ZERO}
	for a in d:
		a.tir=null;a.rg=(4-a.k)*2+(1 if a.c=="L" else 0);a.att=.016*(a.k if a.c=="R" else a.k+5);a.m=0
		if a.etat=="bras":a.etat="part"
		else:a.etat="trace";a.o=a.x
func trace_point(x:Vector3)->void:
	if tc==null:return
	var n:int=tc.P.size();tc.L=tc.A[n-1]+x.distance_to(tc.P[n-1]) if n else 0.0;tc.P.append(x);tc.A.append(tc.L)
func trace_fin(tours:=0)->void:
	if tc==null:return
	if tc.P.size()<2:coupe();return
	tc.fin=true;tc.tours=tours;tc.Lt=tc.L*(1+tours);tc.V=maxf(26,tc.Lt/1.35) if tours else maxf(23,tc.L/.85)
	if tours:
		for x in tc.P:tc.m+=x
		tc.m/=tc.P.size()
func coupe()->void:
	tc=null
	for a in d:
		if a.etat=="part":a.etat="bras"
		elif a.etat!="bras":_rentre(a)
func _sur(s:float)->Array:return sur_(tc,s,ra.R.K)
static func sur_(tc,s:float,x0:Vector3)->Array:
	var P:PackedVector3Array=tc.P;var A_:PackedFloat32Array=tc.A;var n:=P.size()
	if n<2:return[P[0] if n else x0,Vector3.BACK]
	if s>tc.L and tc.fin:s=fmod(s,tc.L) if tc.tours else tc.L
	s=clampf(s,0,tc.L);var b:=clampi(A_.bsearch(s,false),1,n-1);var a:=b-1;var u:=(s-A_[a])/maxf(1e-6,A_[b]-A_[a]);var p0:=P[maxi(0,a-1)];var p3:=P[mini(n-1,b+1)]
	var x:=P[a].cubic_interpolate(P[b],p0,p3,u);var y:=P[a].cubic_interpolate(P[b],p0,p3,minf(1,u+.05))-P[a].cubic_interpolate(P[b],p0,p3,maxf(0,u-.05));return[x,y.normalized() if y.length_squared()>1e-9 else Vector3.BACK]
func figure(n:String,o:={})->void:
	if(guide and n!="onde")or(fg!=null and fg.n=="dragon"):return
	tc=null;fg={"n":n,"t":0.0,"T":1.0};fg.merge(o,true)
	for a in d:a.tir=null;a.etat="orbe";a.t=0
func fin_figure()->void:
	if fg==null:return
	fg=null
	for a in d:if a.etat=="orbe":_rentre(a,-(4-a.k)*.02);a.v=a.v.limit_length(14)
func _figure(a:A)->Transform3D:
	var t:float=fg.t;var i:=a.i;var P:=p.position;var y:=p.rotation.y;var S:=sin(y);var K:=cos(y);var ax:=Vector3.UP;var x:=P
	match fg.n:
		"dragon":return fg.D.anneau(i,AnnPose.R[i])
		"eveil":
			var ti:float=.35+i*fg.pas;var u:=clampf((t-ti)/1.25,0,1);var e:=u*u*(3-2*u);var T0:Transform3D=nid.call(i)
			if u<=0:var tr:=maxf(0,1-(ti-t)/.5)*.004;T0.origin+=Vector3(sin(t*61+i)*tr,absf(sin(t*47+i*2))*tr,0);return T0
			var w:=clampf((t-float(fg.T1))/1.6,0,1);var kk:=w*w*(3-2*w);var g:=i/10.0*TAU+t*.55;var r:=.36+.02*sin(t*2+i);var c:Vector3=fg.c;var but:=c+Vector3(K*cos(g)*r,sin(g)*r,-S*cos(g)*r)
			if kk>0:var b:=i/10.0*TAU+t*(1.2+kk*5.2);var Rr:=.95-.18*kk;but=but.lerp(P+Vector3(cos(b)*Rr,.35+(i%5)*.33+.05*sin(t*5+i),sin(b)*Rr),kk)
			var axe:=Vector3(-S,0,-K).lerp(Vector3.UP,kk).normalized();return Transform3D(Basis(T0.basis.get_rotation_quaternion().slerp(Corps.vers(Vector3.UP,axe),e)),T0.origin.lerp(but,e)+Vector3(0,sin(e*PI)*.10,0))
		"onde":
			var im_:float=fg.im;var c:=minf(1,t/im_);var g:=i/10.0*TAU+t*(7+c*12)
			if t<im_:var r:=.55+.55*sin(c*PI*.5);x+=Vector3(cos(g)*r,(.25+(i%5)*.34+sin(t*9+i)*.05)*(1-c*c*.55)+.15,sin(g)*r)
			else:var u:=minf(1,(t-im_)/.42);var r:float=1.1+(fg.R-1.1)*(1-(1-u)*(1-u));x+=Vector3(cos(g*.5+i*.31)*r,.35+.25*sin(u*PI),sin(g*.5+i*.31)*r)
		"bouclier":
			var e:=i<6;var g:=(i/6.0 if e else(i-6)/4.0)*TAU+t*(8.5 if e else -12.0);var r:=(.60 if e else .27)*minf(1,.35+t*6);var dx:=cos(g)*r;x+=Vector3(S*.82+K*dx,1.22+sin(g)*r,K*.82-S*dx);ax=Vector3(S,0,K)
		"fouet":
			# la chaine balaie : chaque anneau suit le precedent avec un peu de retard, comme une vraie laniere
			var te:=maxf(0,t-i*.017);var an:float=fg.an.call(te);var ex:float=fg.ext.call(te);var l:=(.42+i*.47)*ex;var o:Vector3=p.os("wrist.R");var g:=t*16+i*.9;x=P+Vector3(sin(y+an)*l,1.18+sin(t*11-i*.75)*.10*ex+i*.012,cos(y+an)*l);x+=Vector3(0,cos(g)*.035,0);x=o.lerp(x,minf(1,ex*(.35+i*.16)));ax=Vector3(sin(y+an),0,cos(y+an))
		"etau":
			var C:Vector3=fg.c.call();var s:float=fg.get("serre",0.0);var g:=i*2.513+t*(13+s*14)*(1.0 if i%2 else -1.0);var r:=(.60-.20*s)+maxf(0,.35-t)*1.4;x=C+Vector3(cos(g)*r,.18+i*.165,sin(g)*r);ax=Vector3(sin(t*5+i)*.35,1,cos(t*5+i)*.35).normalized()
		"tornade":
			var C:Vector3=fg.c.call();var h:=i/9.0;var g:=i*2.2+t*(12.5-h*4.5);var r:float=(.55+h*h*1.9)*float(fg.get("amp",1.0));x=C+Vector3(cos(g)*r,.25+h*4.3*float(fg.get("amp",1.0))+sin(t*4+i)*.12,sin(g)*r);ax=Vector3(cos(g)*.35,1,sin(g)*.35).normalized()
		"monte":
			var u:=clampf(t/float(fg.im),0,1);var e:=u*u*(3-2*u);var g:=i/10.0*TAU+t*(6+7*e);var r:=.75+1.5*e;x+=Vector3(cos(g)*r,1.0+(i%5)*.16*(1-e)+float(fg.haut)*e*e,sin(g)*r)
		"comete":var g:=i*2.51+t*19;var r:=.34+.05*(i%3);x+=Vector3(cos(g)*r,.15+i*.17,sin(g)*r)
		"pieds":var g:=i/10.0*TAU+t*20;var r:=.30+t*.9;x=fg.p+Vector3(cos(g)*r,.02,sin(g)*r)
		_:
			var u:=0.0 if t<fg.im else minf(1,(t-fg.im)/.16);var g:float=i*.63+t*22;var av:float=.45+i*.10+u*(1.2+i*.27);var r:float=(.10+.018*i)*(1-u*.4)+.2*(1-t/fg.im if t<fg.im else 0.0);var dx:float=cos(g)*r;x=p.os(fg.os)+Vector3(S*av+K*dx,sin(g)*r,K*av-S*dx);ax=Vector3(S,0,K)
	return Transform3D(Basis(Corps.vers(Vector3.UP,ax)),x)
func _vol(a:A,dt:float)->void:
	var v:=a.v.length()
	if v<.05:return
	var f:=a.v/v;var u:=(Vector3.UP-f*f.y).normalized()
	if a.pv==Vector3.ZERO:a.pv=f
	u=(u+(f-a.pv)*1.6).normalized();a.pv=a.pv.lerp(f,1-exp(-dt*12));var x:=u.cross(f).normalized()
	if x.length_squared()<.5:return
	a.q=Basis(x,f.cross(x),f).get_rotation_quaternion()*Quaternion(Vector3.UP,a.spin)
func pose(dt:float,cible:Vector3)->void:
	T+=dt;el.L+=dt;el.R+=dt;_rails(dt);var act:=0.0
	if tc!=null:
		tc.t+=dt;tc.S+=dt*(tc.V if tc.fin else 62.0)
		if not tc.fin:tc.S=minf(tc.S,tc.L+.4*minf(1,tc.L))
	if fg!=null:
		fg.t+=dt
		if fg.t>fg.T:fin_figure()
	var file:=d.duplicate();file.sort_custom(func(a,b):return a.att<b.att);var prec:A=null
	for a:A in file:
		if a.etat!="bras" and a.etat!="boite":a.spin+=dt*20
		var x0:=a.x
		match a.etat:
			"bras":
				if a.ro:
					a.ro*=exp(-dt*a.rk)
					if a.ro<.004:a.ro=0
				if a.b or a.bv:
					for k in 3:var h:=minf(dt,.06)/3;a.bv+=(-2600*a.b-46*a.bv)*h;a.b+=a.bv*h
					if absf(a.b)+absf(a.bv)*.01<1e-4:a.b=0;a.bv=0
				var t:=_place(a);a.x=t.origin;a.q=t.basis.get_rotation_quaternion()
			"boite":var t:Transform3D=nid.call(a.i);a.x=t.origin;a.q=t.basis.get_rotation_quaternion()
			"part":
				var t:=_place(a);a.x=t.origin;a.q=t.basis.get_rotation_quaternion();a.att-=dt
				if a.att<=0:a.etat="sort";a.t=0;a.s=0;a.ro=0;a.b=0;a.bv=0
			"sort":
				a.t+=dt;var u:=minf(1,a.t/(.10*lent));_suit(a,a.s);a.s=(lg+.10)*u*u;var ro:=a.ro;a.ro=0;var t:=_suit(a,a.s);a.ro=a.t*20;a.x=t.origin;a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.ro)
				if dt>0:a.v=(a.x-x0)/dt
				if u>=1:
					a.v=a.tg*17;a.t=0;a.ro=0
					if a.tir!=null:a.etat="tir"
					elif tc!=null:a.etat="trace";a.m=0;a.o=a.x
					elif guide:a.etat="vol"
					else:_rentre(a)
					depart.emit(a)
			"trace":
				if tc==null:_rentre(a)
				else:
					a.m=minf(1,a.m+dt/(.20 if tc.fin else .055));var s:float=tc.S-a.rg*.40
					if tc.fin and s>=tc.Lt:
						a.v=_sur(tc.L)[1]*15+Vector3(randf_range(-3.5,3.5),randf()*4,randf_range(-3.5,3.5));_rentre(a,-.05);tc.n-=1
						if tc.n<=0:tc=null;trace_finie.emit()
					else:
						var z:=_sur(s);var c:Vector3=z[0];var f:Vector3=z[1]
						if tc.tours:c=tc.m+(c-tc.m)*(1-.72*pow(minf(1,maxf(0,s/tc.L-.8)/(tc.tours+.2)),1.6))
						var u:=Vector3.UP.cross(f);u=u.normalized() if u.length_squared()>.01 else Vector3.RIGHT;var b:=f.cross(u);var g:float=a.rg*2.17+tc.t*(15 if tc.fin else 26);var r:=(.26 if s<=0 or(s>=tc.L and not tc.fin)else .10)+.03*sin(g*.7);c+=u*cos(g)*r+b*sin(g)*r;var e:=smoothstep(0,1,a.m);a.x=a.o.lerp(c,e) if e<1 else c
						if dt>0:a.v=(a.x-x0)/dt
						if e>.35:touche.emit(a,x0,a.x)
						_vol(a,dt)
			"vol":
				a.t+=dt;var suit:=prec!=null and prec.etat=="vol";var but:=prec.h[3] if suit else cible;var w:=T*7+file.find(a)*1.1;but+=Vector3(cos(w),sin(w*1.13),sin(w))*.07;var u:=but-a.x;var l:=u.length()
				if l>1e-4:u*=(30.0 if suit else minf(26,6+l*7))/l
				a.v=a.v.lerp(u,1-exp(-dt*(15 if suit else 9)));a.x+=a.v*dt
				if mur.is_valid():
					var r:Dictionary=mur.call(x0,a.x)
					if r.size():a.x=r.p+r.n*.08;a.v=a.v.bounce(r.n)*.6;sur_mur.emit(a.x,a)
				touche.emit(a,x0,a.x);_vol(a,dt);prec=a
			"tir":
				a.t+=dt
				if a.tir==null:_rentre(a)
				else:
					var z:Dictionary=a.tir;var but:Vector3=z.f.call();var u:=but-a.x;var l:=u.length();a.v=a.v.lerp(u/maxf(l,.01)*float(z.v),1-exp(-dt*(9+a.t*90)));var pas:=a.v.length()*dt
					if l<pas+.22 or a.t>float(z.get("T",1.1)):
						if l<pas+1.2:a.x=but
						a.v=a.v*-.22+Vector3(randf_range(-4,4),randf_range(3,6),randf_range(-4,4));_rentre(a,-.07);z.fin.call(a,a.x)
					else:a.x+=a.v*dt;_vol(a,dt)
			"orbe":
				a.t+=dt
				if fg==null:_rentre(a)
				else:
					var t:=_figure(a);var nf:String=fg.n;a.x=a.x.lerp(t.origin,1-exp(-dt*(6+a.t*140 if nf=="dragon" else 900.0 if nf=="eveil" else 10+a.t*60)))
					if dt>0:a.v=(a.x-x0)/dt
					a.q=a.q.slerp(t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.spin),1-exp(-dt*26))
			"retour":_retour(a,dt,x0)
		a.flash=maxf(0,a.flash-dt*(3.2 if a.flash>.5 else 1.1));act=maxf(act,a.flash*.6 if a.etat=="bras" else 0.0 if a.etat=="boite" else 1.0)
	var ev:bool=fg!=null and fg.n=="eveil";var dg_:bool=fg!=null and fg.n=="dragon"
	if ev:act=-1.7+2.7*minf(1,fg.t/2.6)
	elif d[0].etat=="boite":act=-1.7
	en+=(.62+act*.35-en)*(1-exp(-dt*10) if dt>0 else 1.0);mat.set_shader_parameter("en",en)
	var m:=Vector3.ZERO;var nb:=0
	for a in d:
		var bz:=a.etat=="bras";var bo:=a.etat=="boite";var ta:float=fg.D.ec(a.i,AnnPose.R[a.i]) if dg_ and a.etat=="orbe" else KA*(1.0 if bo or ev or bz or a.etat=="part" else 1+.5*minf(1,a.s/.1) if a.etat=="sort" else 1+.5*minf(1,a.s/.13) if a.etat=="retour" and a.col==2 else 1.42 if a.etat=="retour" and a.col==1 else 1.62 if a.etat=="trace" else 1.36)
		if a.etat=="orbe" and fg!=null and fg.has("ech"):ta=KA*float(fg.ech)
		elif a.etat=="tir" and a.tir!=null:ta=KA*float(a.tir.get("ech",1.6))
		if a.tl<0:a.tl=ta
		a.tl+=(ta-a.tl)*(1-exp(-dt*(60 if bz else 90 if a.etat=="sort" or a.col==2 else 12)));var W_:=Transform3D(Basis(a.q).scaled(Vector3.ONE*a.tl*(1+a.flash*.03+(a.ee*.36 if bz else 0.0))),a.x);var K_:=Color(a.i,AnnPose.R[a.i],maxf(a.flash*.8,a.ee) if bz else 0.0 if bo else clampf((fg.t-.35-a.i*float(fg.pas))*.5,0,.5) if ev else .55,0);mm.set_instance_transform(a.i,W_);mm.set_instance_custom_data(a.i,K_);mo.set_instance_transform(a.i,W_);mo.set_instance_custom_data(a.i,K_)
		if not bz and not bo:m+=a.x;nb+=1
		a.f+=((0.0 if bz or bo or a.etat=="part" else .35 if dg_ and a.etat=="orbe" else clampf((fg.t-float(fg.T1))*.5,0,.6) if ev else .45 if a.etat=="retour" and a.col else 1.0)-a.f)*(1-exp(-dt*9))
	ac+=dt
	while ac>=1/60.0:
		ac-=1/60.0
		for a in d:
			for k in range(TR-1,0,-1):a.h[k]=a.h[k-1]
			a.h[0]=a.x
	if nb:lum.position=m/nb+Vector3(0,.25,0)
	else:lum.position=p.os("wrist.R")
	var lk:=clampf((lum.position.distance_to(p.os("spine01"))-.45)/1.3,.10,1);lum.light_energy=lerpf(lum.light_energy,1.5*lk if nb else .03,1-exp(-dt*8));lum.visible=lum.light_energy>.03
	var vu:=false
	for a in d:
		ff[a.i]=a.f;vu=vu or a.f>.01;var o:=a.i*TR;hh[o]=a.x
		for k in range(1,TR):hh[o+k]=a.h[k]
	tr.visible=vu;if vu:tm_.set_shader_parameter("h",hh);tm_.set_shader_parameter("f",ff)
# il fonce vers le poing, s'aligne, attend son tour en colonne et claque a sa place
func _retour(a:A,dt:float,x0:Vector3)->void:
	a.t+=dt
	if a.t<0:
		a.x+=a.v*dt;a.v*=exp(-dt*7);_vol(a,dt);return
	_suit(a,0);var l:=lg;var rang:=0;var plein:=false;var r:Dictionary=ra[a.c]
	for e in d:if e.c==a.c and e.k>a.k:
		if e.etat=="retour" and e.col<2:rang+=1
		if e.etat!="bras":plein=true
	var but:=l+.17+rang*.115
	if not a.arme:
		a.arme=true;a.o=a.x;a.w=a.v.limit_length(15);var c:=_suit(a,but).origin;var D:=a.o.distance_to(c);a.D=minf(.85,.26+D*.03)*lent;a.w+=Vector3(cos(a.i*2.4),.35+.5*sin(a.i*1.9),sin(a.i*2.4))*minf(7,D*1.1)/lent;a.col=0;a.s=but;a.at=0
	if a.col==0:
		var u:=minf(1,a.t/a.D);var u2:=u*u;var u3:=u2*u;a.s+=(but-a.s)*(1-exp(-dt*12));var T_:=_suit(a,a.s);var m:=a.D*.62;var x:=a.o*(2*u3-3*u2+1)+a.w*((u3-2*u2+u)*m)+T_.origin*(3*u2-2*u3)-a.tg*((u3-u2)*m*9/lent);var O:=p.position;var h:=Vector2(x.x-O.x,x.z-O.z);var hl:=h.length()
		if u<.8 and hl<.55 and x.y<O.y+1.95:h*=(.55/maxf(hl,.01)-1)*minf(1,(.8-u)*5);x.x+=h.x;x.z+=h.y
		x.y=maxf(x.y,O.y+.1);a.x=x
		if dt>0:a.v=(x-x0)/dt
		_vol(a,dt);a.ro=fmod(a.spin,TAU);a.q=a.q.slerp(T_.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.ro),smoothstep(.45,1,u))
		if u>=1:a.col=1;a.at=0
	elif a.col==1:
		a.at+=dt;var ro:=a.ro+dt*20;a.ro=0;a.s+=(but-a.s)*(1-exp(-dt*16/lent));var t:=_suit(a,a.s);a.ro=ro;a.x=a.x.lerp(t.origin+Vector3(0,sin(T*23+a.i*2)*.004,0),1-exp(-dt*60));a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,ro)
		if(not plein or a.at>1.1*lent)and T-r.l>.062*lent and not retenu:r.l=T;a.col=2;a.g=0;a.s0=a.s
	else:
		a.g+=dt;var u:=minf(1,a.g/(.125*sqrt(lent)*maxf(1,lent*.7)));var ro:=a.ro+dt*20;a.ro=0;a.s=a.s0*(1-pow(u,1.7));var t:=_suit(a,a.s);a.ro=ro;a.x=t.origin;a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,ro)
		if u>=1:
			a.etat="bras";a.flash=1;a.ro=1.6+fmod(a.ro,TAU);a.rk=20/a.ro;a.b=0;a.bv=.42;var tout:=true
			for e in d:if e!=a and e.c==a.c:
				if e.etat=="bras":e.bv-=.10;e.flash=maxf(e.flash,.35)
				else:tout=false
			retour.emit(a,tout)

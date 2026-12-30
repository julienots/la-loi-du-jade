# Les dix anneaux : cinq par avant-bras. Ils partent du poing, suivent le doigt, se rangent un a un.
class_name Anneaux extends Node3D
const KA:=.82
const TR:=14
class A:
	var i:int;var c:String;var k:int;var etat:="bras";var x:=Vector3.ZERO;var v:=Vector3.ZERO;var q:=Quaternion.IDENTITY;var t:=0.0;var spin:=0.0;var h:=PackedVector3Array();var att:=0.0;var ro:=0.0;var rk:=1.0;var b:=0.0;var bv:=0.0;var s:=0.0;var s0:=0.0;var ee:=0.0;var tg:=Vector3.FORWARD;var o:=Vector3.ZERO;var w:=Vector3.ZERO;var arme:=false;var col:=0;var at:=0.0;var D:=1.0;var g:=0.0;var m:=0.0;var rg:=0;var flash:=0.0;var tl:=-1.0;var f:=0.0;var pv:=Vector3.ZERO;var tm:=0.0
var p:Corps;var d:Array[A]=[];var mm:MultiMesh;var mat:ShaderMaterial;var T:=0.0;var guide:=false;var el:={"L":9.0,"R":9.0};var ra:={};var tc=null;var fg=null;var lum:OmniLight3D;var ac:=0.0;var im:ImmediateMesh;var touches:={};var en:=.62
signal depart(a:A);signal retour(a:A,plein:bool);signal touche(a:A,p:Vector3,q:Vector3);signal sur_mur(p:Vector3,a:A);signal trace_finie()
var mur:=Callable()
func _init(c:Corps)->void:
	p=c;top_level=true
	for i in 10:
		var a:=A.new();a.i=i;a.c=AnnPose.C[i];a.k=i%5;a.spin=i*1.3;a.h.resize(TR);d.append(a)
	for s in["L","R"]:ra[s]={"W":Vector3.ZERO,"K":Vector3.ZERO,"o":Vector3.FORWARD,"b":Vector3.ZERO,"v":Vector3.ZERO,"ax":Vector3.DOWN,"j":0.0,"l":-9.0,"n":false}
	mat=ShaderMaterial.new();mat.shader=load("res://shaders/anneau.gdshader")
	for z in[["tc","c"],["tn","n"],["td","d"]]:mat.set_shader_parameter(z[0],load("res://tex/anneaux_%s.png"%z[1]))
	mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=_tore();mm.instance_count=10
	var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.material_override=mat;mi.custom_aabb=AABB(Vector3(-400,-50,-400),Vector3(800,400,800));mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(mi)
	im=ImmediateMesh.new();var tr:=MeshInstance3D.new();tr.mesh=im;var tm_:=ShaderMaterial.new();tm_.shader=load("res://shaders/trainee.gdshader");tm_.set_shader_parameter("br",load("res://tex/bruit.png"));tr.material_override=tm_;tr.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;tr.custom_aabb=mi.custom_aabb;add_child(tr)
	lum=OmniLight3D.new();lum.light_color=Color(1,.6,.24);lum.omni_range=7;lum.light_energy=0;add_child(lum)
func _tore()->ArrayMesh:
	var P:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var I:=PackedInt32Array();var pr:=[]
	for i in range(0,AnnPose.PROF.size(),2):pr.append(AnnPose.PROF[i])
	var nv:=pr.size();const NU:=48
	for i in NU+1:
		var a:=i/float(NU)*TAU
		for k in nv+1:
			var q:Vector2=pr[k%nv];var e:Vector2=pr[(k+1)%nv]-pr[(k+nv-1)%nv];e=e.normalized();P.append(Vector3(cos(a)*q.x,q.y,-sin(a)*q.x));N.append(Vector3(cos(a)*e.y,-e.x,-sin(a)*e.y));U.append(Vector2(i/float(NU),1-k/float(nv)))
	for i in NU:for k in nv:var a:=i*(nv+1)+k;var o:=nv+1;I.append_array([a,a+o+1,a+o,a,a+1,a+o+1])
	var A_:=[];A_.resize(Mesh.ARRAY_MAX);A_[0]=P;A_[1]=N;A_[4]=U;A_[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A_);return m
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
		a.att=.030*(a.k if a.c=="R" else a.k+5)
		if a.etat=="bras":a.etat="part"
		else:a.etat="vol";a.t=0
func rappel()->void:
	if not guide:return
	guide=false;tc=null;var L:=d.filter(func(a):return a.etat!="bras");L.sort_custom(func(a,b):return a.k>b.k if a.k!=b.k else a.c>b.c)
	for i in L.size():var a:A=L[i];a.etat="bras" if a.etat=="part" else "retour";a.t=-i*.022;a.arme=false;a.col=0
func _rentre(a:A,t:=0.0)->void:a.etat="retour";a.t=t;a.arme=false;a.col=0
func trace_debut()->void:
	guide=false;fg=null;touches.clear();tc={"P":PackedVector3Array(),"A":PackedFloat32Array(),"S":0.0,"L":0.0,"t":0.0,"fin":false,"n":10,"tours":0,"V":23.0,"Lt":0.0,"m":Vector3.ZERO}
	for a in d:
		a.rg=(4-a.k)*2+(1 if a.c=="L" else 0);a.att=.016*(a.k if a.c=="R" else a.k+5);a.m=0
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
func _sur(s:float)->Array:
	var P:PackedVector3Array=tc.P;var A_:PackedFloat32Array=tc.A;var n:=P.size()
	if n<2:return[P[0] if n else ra.R.K,Vector3.BACK]
	if s>tc.L and tc.fin:s=fmod(s,tc.L) if tc.tours else tc.L
	s=clampf(s,0,tc.L);var b:=clampi(A_.bsearch(s,false),1,n-1);var a:=b-1;var u:=(s-A_[a])/maxf(1e-6,A_[b]-A_[a]);var p0:=P[maxi(0,a-1)];var p3:=P[mini(n-1,b+1)]
	var x:=P[a].cubic_interpolate(P[b],p0,p3,u);var y:=P[a].cubic_interpolate(P[b],p0,p3,minf(1,u+.05))-P[a].cubic_interpolate(P[b],p0,p3,maxf(0,u-.05));return[x,y.normalized() if y.length_squared()>1e-9 else Vector3.BACK]
func figure(n:String,o:={})->void:
	if guide and n!="onde":return
	tc=null;fg={"n":n,"t":0.0,"T":1.0};fg.merge(o,true)
	for a in d:a.etat="orbe";a.t=0
func fin_figure()->void:
	if fg==null:return
	fg=null
	for a in d:if a.etat=="orbe":_rentre(a,-(4-a.k)*.02);a.v=a.v.limit_length(14)
func _figure(a:A)->Transform3D:
	var t:float=fg.t;var i:=a.i;var P:=p.position;var y:=p.rotation.y;var S:=sin(y);var K:=cos(y);var ax:=Vector3.UP;var x:=P
	match fg.n:
		"onde":
			var im_:float=fg.im;var c:=minf(1,t/im_);var g:=i/10.0*TAU+t*(7+c*12)
			if t<im_:var r:=.55+.55*sin(c*PI*.5);x+=Vector3(cos(g)*r,(.25+(i%5)*.34+sin(t*9+i)*.05)*(1-c*c*.55)+.15,sin(g)*r)
			else:var u:=minf(1,(t-im_)/.42);var r:float=1.1+(fg.R-1.1)*(1-(1-u)*(1-u));x+=Vector3(cos(g*.5+i*.31)*r,.35+.25*sin(u*PI),sin(g*.5+i*.31)*r)
		"bouclier":
			var e:=i<6;var g:=(i/6.0 if e else(i-6)/4.0)*TAU+t*(8.5 if e else -12.0);var r:=(.60 if e else .27)*minf(1,.35+t*6);var dx:=cos(g)*r;x+=Vector3(S*.82+K*dx,1.22+sin(g)*r,K*.82-S*dx);ax=Vector3(S,0,K)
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
		if a.etat!="bras":a.spin+=dt*20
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
			"part":
				var t:=_place(a);a.x=t.origin;a.q=t.basis.get_rotation_quaternion();a.att-=dt
				if a.att<=0:a.etat="sort";a.t=0;a.s=0;a.ro=0;a.b=0;a.bv=0
			"sort":
				a.t+=dt;var u:=minf(1,a.t/.10);_suit(a,a.s);a.s=(lg+.10)*u*u;var ro:=a.ro;a.ro=0;var t:=_suit(a,a.s);a.ro=a.t*20;a.x=t.origin;a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.ro)
				if dt>0:a.v=(a.x-x0)/dt
				if u>=1:
					a.v=a.tg*17;a.t=0;a.ro=0
					if tc!=null:a.etat="trace";a.m=0;a.o=a.x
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
				a.t+=dt;var suit:=prec!=null and prec.etat=="vol";var but:=prec.h[2] if suit else cible;var w:=T*7+file.find(a)*1.1;but+=Vector3(cos(w),sin(w*1.13),sin(w))*.07;var u:=but-a.x;var l:=u.length()
				if l>1e-4:u*=(30.0 if suit else minf(26,6+l*7))/l
				a.v=a.v.lerp(u,1-exp(-dt*(15 if suit else 9)));a.x+=a.v*dt
				if mur.is_valid():
					var r:Dictionary=mur.call(x0,a.x)
					if r.size():a.x=r.p+r.n*.08;a.v=a.v.bounce(r.n)*.6;sur_mur.emit(a.x,a)
				touche.emit(a,x0,a.x);_vol(a,dt);prec=a
			"orbe":
				a.t+=dt
				if fg==null:_rentre(a)
				else:
					var t:=_figure(a);a.x=a.x.lerp(t.origin,1-exp(-dt*(10+a.t*60)))
					if dt>0:a.v=(a.x-x0)/dt
					a.q=a.q.slerp(t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.spin),1-exp(-dt*26))
			"retour":_retour(a,dt,x0)
		a.flash=maxf(0,a.flash-dt*(3.2 if a.flash>.5 else 1.1));act=maxf(act,a.flash*.6 if a.etat=="bras" else 1.0)
	en+=(.62+act*.35-en)*(1-exp(-dt*10) if dt>0 else 1.0);mat.set_shader_parameter("en",en)
	var m:=Vector3.ZERO;var nb:=0
	for a in d:
		var bz:=a.etat=="bras";var ta:=KA*(1.0 if bz or a.etat=="part" else 1+.5*minf(1,a.s/.1) if a.etat=="sort" else 1+.5*minf(1,a.s/.13) if a.etat=="retour" and a.col==2 else 1.42 if a.etat=="retour" and a.col==1 else 1.62 if a.etat=="trace" else 1.36)
		if a.tl<0:a.tl=ta
		a.tl+=(ta-a.tl)*(1-exp(-dt*(60 if bz else 90 if a.etat=="sort" or a.col==2 else 12)));mm.set_instance_transform(a.i,Transform3D(Basis(a.q).scaled(Vector3.ONE*a.tl*(1+a.flash*.03+(a.ee*.36 if bz else 0.0))),a.x));mm.set_instance_custom_data(a.i,Color(a.i,AnnPose.R[a.i],maxf(a.flash*.8,a.ee) if bz else .55,0))
		if not bz:m+=a.x;nb+=1
		a.f+=((0.0 if bz or a.etat=="part" else .45 if a.etat=="retour" and a.col else 1.0)-a.f)*(1-exp(-dt*9))
	ac+=dt
	while ac>=1/60.0:
		ac-=1/60.0
		for a in d:
			for k in range(TR-1,0,-1):a.h[k]=a.h[k-1]
			a.h[0]=a.x
	if nb:lum.position=m/nb
	else:lum.position=p.position+Vector3(0,1.1,0)
	lum.light_energy=lerpf(lum.light_energy,nb*.16+(act*.5 if not nb else 0.0),1-exp(-dt*10));lum.visible=lum.light_energy>.02;_trainees()
func _trainees()->void:
	im.clear_surfaces();var cam:=get_viewport().get_camera_3d()
	if cam==null:return
	var C:=cam.global_position;var ouvert:=false
	for a in d:
		if a.f<.02:continue
		if not ouvert:im.surface_begin(Mesh.PRIMITIVE_TRIANGLES);ouvert=true
		var av1:=Vector3.ZERO;var av2:=Vector3.ZERO;var N:=(TR-1)*2
		for k in N+1:
			var u:=k/float(N)*(TR-1);var i:=mini(int(u),TR-2);var x:=a.h[i].cubic_interpolate(a.h[i+1],a.h[maxi(0,i-1)],a.h[mini(TR-1,i+2)],u-i);var t:=a.h[maxi(0,i-1)]-a.h[mini(TR-1,i+2)];var y:=k/float(N);var s:=t.cross(C-x);s=s.normalized() if s.length_squared()>1e-8 else Vector3.UP;s*=(.050+.055*y)*pow(1.001-y,.35);var p1:=x+s;var p2:=x-s
			if k:
				var y0:=(k-1)/float(N);var c:=Color(a.f,a.i*.1,0)
				for q in[[av1,-1,y0],[av2,1,y0],[p2,1,y],[av1,-1,y0],[p2,1,y],[p1,-1,y]]:im.surface_set_color(c);im.surface_set_uv(Vector2(q[1],q[2]));im.surface_add_vertex(q[0])
			av1=p1;av2=p2
	if ouvert:im.surface_end()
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
		a.arme=true;a.o=a.x;a.w=a.v.limit_length(15);var c:=_suit(a,but).origin;var D:=a.o.distance_to(c);a.D=minf(.85,.26+D*.03);a.w+=Vector3(cos(a.i*2.4),.35+.5*sin(a.i*1.9),sin(a.i*2.4))*minf(7,D*1.1);a.col=0;a.s=but;a.at=0
	if a.col==0:
		var u:=minf(1,a.t/a.D);var u2:=u*u;var u3:=u2*u;a.s+=(but-a.s)*(1-exp(-dt*12));var T_:=_suit(a,a.s);var m:=a.D*.62;var x:=a.o*(2*u3-3*u2+1)+a.w*((u3-2*u2+u)*m)+T_.origin*(3*u2-2*u3)-a.tg*((u3-u2)*m*9);var O:=p.position;var h:=Vector2(x.x-O.x,x.z-O.z);var hl:=h.length()
		if u<.8 and hl<.55 and x.y<O.y+1.95:h*=(.55/maxf(hl,.01)-1)*minf(1,(.8-u)*5);x.x+=h.x;x.z+=h.y
		x.y=maxf(x.y,O.y+.1);a.x=x
		if dt>0:a.v=(x-x0)/dt
		_vol(a,dt);a.ro=fmod(a.spin,TAU);a.q=a.q.slerp(T_.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,a.ro),smoothstep(.45,1,u))
		if u>=1:a.col=1;a.at=0
	elif a.col==1:
		a.at+=dt;var ro:=a.ro+dt*20;a.ro=0;a.s+=(but-a.s)*(1-exp(-dt*16));var t:=_suit(a,a.s);a.ro=ro;a.x=a.x.lerp(t.origin+Vector3(0,sin(T*23+a.i*2)*.004,0),1-exp(-dt*60));a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,ro)
		if(not plein or a.at>1.1)and T-r.l>.062:r.l=T;a.col=2;a.g=0;a.s0=a.s
	else:
		a.g+=dt;var u:=minf(1,a.g/.125);var ro:=a.ro+dt*20;a.ro=0;a.s=a.s0*(1-pow(u,1.7));var t:=_suit(a,a.s);a.ro=ro;a.x=t.origin;a.q=t.basis.get_rotation_quaternion()*Quaternion(Vector3.UP,ro)
		if u>=1:
			a.etat="bras";a.flash=1;a.ro=1.6+fmod(a.ro,TAU);a.rk=20/a.ro;a.b=0;a.bv=.42;var tout:=true
			for e in d:if e!=a and e.c==a.c:
				if e.etat=="bras":e.bv-=.10;e.flash=maxf(e.flash,.35)
				else:tout=false
			retour.emit(a,tout)

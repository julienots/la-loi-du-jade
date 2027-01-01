# Etincelles, poussiere, ondes, eclairs de lumiere
class_name Effets extends Node3D
# Une seule reserve de grains, comme dans la version web : etincelles qui s'etirent avec leur vitesse (type 0), fumee et feu (type 1).
# La carte graphique calcule tout le trajet a partir de l'instant du depart : rien a deplacer image par image.
const NE:=760;const NF:=260
var ga:MultiMesh;var gf:MultiMesh;var ka:=0;var kf:=0;var ma_:ShaderMaterial;var mf_:ShaderMaterial;var tf:=0.0
var ba:MultiMesh;var bal:=[];var cer:=[];var J;var on:=[];var li:=[];var L:={}
const GR:="""shader_type spatial;render_mode unshaded,%s,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
global uniform float expo;global uniform vec4 fumee_c;uniform float tf=0.0;varying vec2 q;varying vec4 c;varying float iF;
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
void vertex(){
	vec3 v0=MODEL_MATRIX[0].xyz,z=MODEL_MATRIX[1].xyz,ic=MODEL_MATRIX[2].xyz,p=MODEL_MATRIX[3].xyz;float t=tf-z.x,vie=max(z.y,0.001),u=t/vie,g=INSTANCE_CUSTOM.x,ty=INSTANCE_CUSTOM.y,k=ty>0.5?2.4:0.6,a=exp(-k*t);iF=INSTANCE_CUSTOM.z;q=VERTEX.xy;
	if(z.y<=0.0||u<0.0||u>=1.0){POSITION=vec4(2.0,2.0,2.0,1.0);}else{
	p+=vec3(v0.x*(1.0-a)/k,v0.y*t-0.5*g*t*t,v0.z*(1.0-a)/k);vec4 m=VIEW_MATRIX*vec4(p,1.0);
	if(ty<0.5){vec3 v=(VIEW_MATRIX*vec4(v0.x*a,v0.y-g*t,v0.z*a,0.0)).xyz;float l=length(v.xy);vec2 d=l>0.01?v.xy/l:vec2(0.0,1.0);float L=z.z*(1.0+min(l*0.32,7.0));m.xy+=vec2(-d.y,d.x)*q.x*z.z*0.55+d*q.y*L;c=vec4(ic,1.0-u*u);}
	else{m.xy+=q*z.z*(1.0+u*2.6);c=vec4(ic,(1.0-u)*(1.0-u)*0.42*smoothstep(0.0,0.08,u));}
	POSITION=PROJECTION_MATRIX*m;}
}
void fragment(){%s}
"""
func _grains(n:int,mel:String,fr:String)->Array:
	var g:=MultiMesh.new();g.transform_format=MultiMesh.TRANSFORM_3D;g.use_custom_data=true;var q:=QuadMesh.new();q.size=Vector2(2,2);g.mesh=q;g.instance_count=n
	for i in n:g.set_instance_transform(i,Transform3D(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO))
	var m:=ShaderMaterial.new();m.shader=Shader.new();m.shader.code=GR%[mel,fr];var o:=MultiMeshInstance3D.new();o.multimesh=g;o.material_override=m;o.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(o);return[g,m]
func un(p:Vector3,v:Vector3,vie:float,t:float,ty:int,c:Vector3,g:=9.0)->void:
	var x:=Transform3D(v,Vector3(tf,vie,t),c,p);var d:=Color(g,ty,randf()*61.0,0)
	if ty==0:ga.set_instance_transform(ka,x);ga.set_instance_custom_data(ka,d);ka=(ka+1)%NE
	else:gf.set_instance_transform(kf,x);gf.set_instance_custom_data(kf,d);kf=(kf+1)%NF
func _init()->void:
	var z:=_grains(NE,"blend_add","float a=pow(max(1.0-abs(q.x),0.0),2.0)*max(1.0-abs(q.y),0.0);ALBEDO=c.rgb*a*c.a*expo;");ga=z[0];ma_=z[1]
	z=_grains(NF,"blend_mix","float r=length(q);if(r>1.6)discard;vec2 w=q*1.3+c.rg*9.0+iF;float n=n2(w*1.6)*0.55+n2(w*3.7)*0.3+n2(w*8.0)*0.15;ALPHA=smoothstep(1.0,0.25,r+(n-0.5)*1.1)*c.a*(0.35+1.1*n);ALBEDO=(c.r<0.5?c.rgb*6.25*fumee_c.rgb*vec3(1.1,1.0,0.86):c.rgb)*(0.6+0.8*n)*expo;");gf=z[0];mf_=z[1]
	ba=MultiMesh.new();ba.transform_format=MultiMesh.TRANSFORM_3D;var bq:=BoxMesh.new();bq.size=Vector3(.024,.024,1);var bm:=StandardMaterial3D.new();bm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;bm.albedo_color=Color(6,3.6,1.4);bq.material=bm;ba.mesh=bq;ba.instance_count=48;ba.visible_instance_count=0;var bo:=MultiMeshInstance3D.new();bo.multimesh=ba;bo.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));bo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(bo)
	for i in 3:
		var x:=MeshInstance3D.new();var pq:=PlaneMesh.new();pq.size=Vector2(2,2);x.mesh=pq;var cm:=ShaderMaterial.new();cm.shader=Shader.new();cm.shader.code="shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;uniform float u=0.;void fragment(){float r=length(UV*2.-1.);float a=smoothstep(.05,0.,abs(r-.95))+.35*step(r,u*.95)+smoothstep(.06,0.,abs(r-u*.95))*.6;ALBEDO=(vec3(1.,.16,.07)*a*step(r,1.))*expo;}";x.material_override=cm;x.visible=false;add_child(x);cer.append({"o":x,"t":0.0,"T":1.0})
	var sh:=Shader.new();sh.code="""shader_type spatial;render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;uniform float u=0.0;uniform float b=0.0;uniform float vi=0.0;varying vec3 n_;varying vec2 q;
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
float fb2(vec2 p){return n2(p)*0.5+n2(p*2.1+7.0)*0.27+n2(p*4.6+3.0)*0.23;}
void vertex(){n_=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xyz);q=VERTEX.xz;}
void fragment(){vec3 c=mix(vec3(1.0,0.52,0.15),vec3(0.46,0.13,1.0),vi);float w;if(b>0.5){w=pow(1.0-abs(dot(normalize(n_),VIEW)),3.0)*(1.0-u)*(1.0-u)*0.7;c=mix(mix(vec3(1.0,0.36,0.08),vec3(1.0,0.8,0.45),w),mix(vec3(0.36,0.07,1.0),vec3(0.80,0.60,1.0),w),vi);}
else{float r=length(q),R=0.86*pow(u,0.45);if(r>1.0)discard;w=0.05*smoothstep(0.3,0.8,r)*step(r,R);if(abs(r-R)<0.24){float a=atan(q.y,q.x),n=fb2(q*7.0+u*3.0),m=fb2(vec2(q.x*q.y*9.0+r*4.0,a*2.0)+u*5.0),d=r-R+(n-0.5)*0.13;w+=smoothstep(0.030,0.0,abs(d))*(0.3+1.4*m)*1.5+smoothstep(0.14,0.0,abs(d-0.03))*n*n*0.55;}w*=pow(1.0-u,1.6)*1.1;}
ALBEDO=c*w*expo;}"""
	var pm:=PlaneMesh.new();pm.size=Vector2(2,2);var sp:=SphereMesh.new();sp.radius=1;sp.height=2;sp.radial_segments=24;sp.rings=12
	for i in 10:
		var x:=MeshInstance3D.new();x.mesh=pm if i<6 else sp as Mesh;var mm:=ShaderMaterial.new();mm.shader=sh;mm.set_shader_parameter("b",0.0 if i<6 else 1.0);x.material_override=mm;x.visible=false;x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(x);on.append({"o":x,"m":mm,"t":9.0,"T":1.0,"R":1.0})
	for i in 2:var l:=OmniLight3D.new();l.set_meta("z",[0.0,1.0,0.0]);l.light_color=Color(1,.766,.485);l.omni_attenuation=.65;l.omni_range=10;l.visible=false;add_child(l);li.append(l)
func gerbe(x:Vector3,n:=18,d:=Vector3.ZERO,f:=6.0,c:=Vector3(2.6,1.5,.6))->void:
	for i in n:
		var a:=randf()*TAU;var e:=randf()*2-1;var s:=sqrt(1-e*e);var k:=f*(.3+randf());un(x,Vector3(cos(a)*s+d.x*1.3,e+.35+d.y,sin(a)*s+d.z*1.3)*k,.18+randf()*.4,.012+randf()*.016,0,c,11)
func poussiere(x:Vector3,n:=10,r:=.5,c:=.16)->void:
	for i in n:
		var a:=randf()*TAU;un(x+Vector3(cos(a)*r*.4,.08,sin(a)*r*.4),Vector3(cos(a)*r*3,.5+randf(),sin(a)*r*3),.6+randf()*.5,.16+randf()*.16,1,Vector3(c,c*1.05,c*1.15),-.3)
func eau(x:Vector3,n:=8)->void:
	if J!=null and J.surface(x)!="eau":return
	for i in n:var a:=randf()*TAU;un(x+Vector3(0,.03,0),Vector3(cos(a)*1.3,1.2+randf()*1.4,sin(a)*1.3),.3,.011,0,Vector3(.35,.45,.55)*2,12)
func _on(a:int,b:int,x:Vector3,R:float,T:float,vi:=0.0)->void:
	var z:Dictionary=on[a]
	for i in range(a,b):if on[i].t/on[i].T>z.t/z.T:z=on[i]
	z.t=0.0;z.T=T;z.R=R;z.m.set_shader_parameter("vi",vi);z.o.position=x;z.o.visible=true;z.o.scale=Vector3.ONE*.1
func onde(x:Vector3,R:float,T:=.6,vi:=0.0)->void:_on(0,6,x+Vector3(0,.05,0),R,T,vi)
func bulle(x:Vector3,R:float,T:=.32,vi:=0.0)->void:_on(6,10,x,R,T,vi)
func lueur(x:Vector3,e:float,T:=.4,vi:=0.0)->void:
	var l:OmniLight3D=li[0] if li[0].light_energy<=li[1].light_energy else li[1];l.position=x;l.light_energy=e;l.light_color=Color(1,.766,.485).lerp(Color(.62,.36,1),vi);l.visible=true;l.set_meta("z",[e,T,0.0])
func impact(p:Vector3,d:Vector3,f:=1.0)->void:
	gerbe(p,int(10+f*12),d,5+f*3,Vector3(2.8,1.35,.35));gerbe(p,int(6+f*6),d,4,Vector3(2.8,2.2,1.4))
	for i in 4:un(p,Vector3((randf()-.5)*1.5+.8*d.x,randf()*.8,(randf()-.5)*1.5+.8*d.z),.45,.14,1,Vector3(.16,.165,.175),-.4)
func flamme(x:Vector3,k:=1.0,v:=Vector3.INF)->void:
	if v==Vector3.INF:un(x,Vector3((randf()-.5)*.25,.9+randf()*1.1,(randf()-.5)*.25),.28+randf()*.34,(.13+randf()*.12)*k,1,Vector3(3.4,1.15+randf()*.5,.22),-.4)
	else:un(x,v,randf_range(.35,.8),k*.62,1,Vector3(4.2,randf_range(1.1,1.9),.22),-1.5)
func braise(x:Vector3,v:=Vector3.INF)->void:
	if v==Vector3.INF:un(x,Vector3((randf()-.5)*.8,1.6+randf(),(randf()-.5)*.8),.9,.008,0,Vector3(3,1.2,.3),-.5)
	else:un(x,v,randf_range(.8,2.2),.018,0,Vector3(3.4,1.2,.25),-1)
func luciole(x:Vector3,v:Vector3)->void:un(x,v,randf_range(1.4,3.2),randf_range(.012,.022),0,Vector3(1.5,2.1,.35),0)
func cercle(x:Vector3,r:float,T:float)->void:
	for c in cer:if not c.o.visible:c.o.visible=true;c.o.position=x+Vector3(0,.05,0);c.o.scale=Vector3(r,1,r);c.t=0.0;c.T=T;return
func balle(x:Vector3,d:Vector3,v:float,src=null,dg:=10.0,ami:=false)->void:
	if bal.size()<48:bal.append({"x":x,"d":d.normalized(),"v":v,"t":0.0,"src":src,"dg":dg,"ami":ami})
func _perce(P:Vector3,r:float,h:float,p:Vector3,q:Vector3)->bool:var c:=Geometry3D.get_closest_point_to_segment(Vector3(P.x,clampf(q.y,P.y,P.y+h),P.z),p,q);return Vector2(c.x-P.x,c.z-P.z).length()<r and c.y>P.y and c.y<P.y+h
func _balles(dt:float)->void:
	for i in range(bal.size()-1,-1,-1):
		var b:Dictionary=bal[i];if J.H.vi.pv.R>.5 and J.H.vi.pv.ph==1 and J.H.vi.pv.dans(b.x):continue
		b.t+=dt;var p:Vector3=b.x;var q:Vector3=p+b.d*b.v*dt;b.x=q;var fin:=false;var H=J.H
		if b.ami:
			for e in J.E:if e.vivant and _perce(e.pos(),.45,1.9,p,q):e.touche(26,Vector3(b.d.x,0,b.d.z).normalized(),1);impact(q,b.d,.6);fin=true;break
		elif H.etat!="mort"and _perce(H.pos(),.4,1.8,p,q):
			var D:=Vector3(b.d.x,0,b.d.z).normalized();var z:bool=H.inv>0;var r:int=H.blesse(b.dg,D,b.src)
			if not z or r:
				fin=true;gerbe(q,6,D,3);if r==2 and b.src!=null:var o:Vector3=H.pos()+Vector3(0,1.2,0);balle.call_deferred(o,b.src.pos()+Vector3(0,1.1,0)-o,46.0,null,0.0,true)
		if not fin:var r:Dictionary=J.C.rayon(p,q,.02);if r.size():fin=true;gerbe(r.p,7,r.n,3);J.son("ricochet",r.p,.4)
		if fin or b.t>1.6:bal.remove_at(i)
	ba.visible_instance_count=bal.size()
	for i in bal.size():ba.set_instance_transform(i,Transform3D(Basis.looking_at(bal[i].d,Vector3.UP if absf(bal[i].d.y)<.95 else Vector3.RIGHT)*Basis.from_scale(Vector3(2 if bal[i].ami else 1,2 if bal[i].ami else 1,minf(1.3,bal[i].t*bal[i].v+.1))),bal[i].x))
func maj(dt:float)->void:
	tf+=dt;ma_.set_shader_parameter("tf",tf);mf_.set_shader_parameter("tf",tf)
	if J!=null and(bal.size()or ba.visible_instance_count):_balles(dt)
	for c in cer:if c.o.visible:
		c.t+=dt;c.o.material_override.set_shader_parameter("u",minf(1,c.t/c.T));if c.t>c.T:c.o.visible=false
	for z in on:if z.o.visible:
		z.t+=dt;var u:float=minf(1,z.t/z.T);z.m.set_shader_parameter("u",u);z.o.scale=Vector3.ONE*maxf(.05,z.R*(1-pow(1-u,2.6)))
		if u>=1:z.o.visible=false
	for l in li:if l.visible:
		var z:Array=l.get_meta("z");z[2]+=dt;var u:float=z[2]/z[1];l.light_energy=z[0]*maxf(0,1-u)*(1-u)
		if u>=1:l.visible=false;l.light_energy=0

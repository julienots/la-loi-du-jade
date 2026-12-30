# Etincelles, poussiere, ondes, eclairs de lumiere
class_name Effets extends Node3D
var et:GPUParticles3D;var po:GPUParticles3D;var on:=[];var li:=[];var L:={}
func _part(n:int,duree:float,g:float,am:float,m:Mesh,ech:Vector2)->GPUParticles3D:
	var p:=GPUParticles3D.new();p.amount=n;p.lifetime=duree;p.emitting=false;p.local_coords=false;var q:=ParticleProcessMaterial.new();q.gravity=Vector3(0,-g,0);q.damping_min=am;q.damping_max=am*1.4;q.scale_min=ech.x;q.scale_max=ech.y;q.lifetime_randomness=.55;var c:=Curve.new();c.add_point(Vector2(0,1 if g>1 else .35));c.add_point(Vector2(1,0 if g>1 else 1));var ct:=CurveTexture.new();ct.curve=c;q.scale_curve=ct
	if g>1:p.transform_align=GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	var gr:=Gradient.new();gr.set_color(0,Color(1,1,1,1));gr.set_color(1,Color(1,.45,.2,0) if g>1 else Color(1,1,1,0));var gt:=GradientTexture1D.new();gt.gradient=gr;q.color_ramp=gt;p.process_material=q;p.draw_pass_1=m;p.custom_aabb=AABB(Vector3(-400,-50,-400),Vector3(800,400,800));p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(p);return p
func _init()->void:
	var q:=QuadMesh.new();q.size=Vector2(.012,.10);var m:=StandardMaterial3D.new();m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;m.albedo_color=Color(3.2,1.7,.6);m.vertex_color_use_as_albedo=true;m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD;m.cull_mode=BaseMaterial3D.CULL_DISABLED;m.disable_fog=true;q.material=m;et=_part(420,.55,9,1.5,q,Vector2(.5,1.3))
	var s:=QuadMesh.new();s.size=Vector2(1,1);var gr:=Gradient.new();gr.set_color(0,Color(1,1,1,.55));gr.set_color(1,Color(1,1,1,0));gr.add_point(.45,Color(1,1,1,.22));var gt:=GradientTexture2D.new();gt.gradient=gr;gt.fill=GradientTexture2D.FILL_RADIAL;gt.fill_from=Vector2(.5,.5);gt.fill_to=Vector2(1,.5);gt.width=64;gt.height=64;var d:=StandardMaterial3D.new();d.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;d.albedo_texture=gt;d.albedo_color=Color(.60,.50,.40,.42);d.vertex_color_use_as_albedo=true;d.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;d.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES;s.material=d;po=_part(120,1.3,-.25,2.2,s,Vector2(.35,.9))
	var sh:=Shader.new();sh.code="shader_type spatial;render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;uniform float u=0.;uniform float b=0.;uniform sampler2D br:repeat_enable;varying vec3 n;void vertex(){n=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.)).xyz);}void fragment(){float k;if(b>.5){k=pow(1.-abs(dot(normalize(n),VIEW)),3.)*(1.-u)*(1.-u)*.42;}else{vec2 p=UV*2.-1.;float r=length(p),a=atan(p.y,p.x);float z=texture(br,vec2(a*.6366,r*.25-u*.3)).g;k=(smoothstep(.16,0.,abs(r-.86+.05*z))+.35*smoothstep(.2,.86,r)*step(r,.86)*z)*(1.-u)*(1.-u);}ALBEDO=mix(vec3(1.,.36,.08),vec3(1.,.80,.45),k)*k*1.7;}"
	var pm:=PlaneMesh.new();pm.size=Vector2(2,2);var sp:=SphereMesh.new();sp.radius=1;sp.height=2;sp.radial_segments=24;sp.rings=12
	for i in 10:
		var x:=MeshInstance3D.new();x.mesh=pm if i<6 else sp as Mesh;var mm:=ShaderMaterial.new();mm.shader=sh;mm.set_shader_parameter("br",load("res://tex/bruit.png"));mm.set_shader_parameter("b",0.0 if i<6 else 1.0);x.material_override=mm;x.visible=false;x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(x);on.append({"o":x,"m":mm,"t":9.0,"T":1.0,"R":1.0})
	for i in 2:var l:=OmniLight3D.new();l.light_color=Color(1,.62,.28);l.omni_range=8;l.visible=false;add_child(l);li.append(l)
func gerbe(x:Vector3,n:int,dir:Vector3,v:float)->void:
	for i in n:
		var d:=Vector3(randf_range(-1,1),randf_range(-.6,1),randf_range(-1,1)).normalized();et.emit_particle(Transform3D(Basis.IDENTITY,x),(d+dir*.9)*v*randf_range(.3,1.0),Color.WHITE,Color.WHITE,GPUParticles3D.EMIT_FLAG_POSITION|GPUParticles3D.EMIT_FLAG_VELOCITY)
func poussiere(x:Vector3,n:int,r:=.5)->void:
	for i in n:
		var a:=randf()*TAU;var v:=Vector3(cos(a),randf()*.25,sin(a));po.emit_particle(Transform3D(Basis.IDENTITY,x+v*r*randf()+Vector3(0,.12,0)),v*r*1.5,Color.WHITE,Color.WHITE,GPUParticles3D.EMIT_FLAG_POSITION|GPUParticles3D.EMIT_FLAG_VELOCITY)
func _on(a:int,b:int,x:Vector3,R:float,T:float)->void:
	var z:Dictionary=on[a]
	for i in range(a,b):if on[i].t/on[i].T>z.t/z.T:z=on[i]
	z.t=0.0;z.T=T;z.R=R;z.o.position=x;z.o.visible=true;z.o.scale=Vector3.ONE*.1
func onde(x:Vector3,R:float,T:=.5)->void:_on(0,6,x+Vector3(0,.12,0),R*1.15,T)
func bulle(x:Vector3,R:float,T:=.32)->void:_on(6,10,x,R,T)
func lueur(x:Vector3,e:float)->void:var l:OmniLight3D=li[0] if li[0].light_energy<=li[1].light_energy else li[1];l.position=x;l.light_energy=e;l.visible=true
func impact(x:Vector3,d:Vector3,f:=1.0)->void:gerbe(x,int(8+14*f),d*.8,3.5+f*2);lueur(x,1.5+f*2);poussiere(x,3,.25);bulle(x,.5+f*.7,.2)
func maj(dt:float)->void:
	for z in on:if z.o.visible:
		z.t+=dt;var u:float=minf(1,z.t/z.T);z.m.set_shader_parameter("u",u);z.o.scale=Vector3.ONE*maxf(.05,z.R*(1-pow(1-u,2.6)))
		if u>=1:z.o.visible=false
	for l in li:if l.visible:
		l.light_energy*=exp(-dt*13)
		if l.light_energy<.03:l.visible=false

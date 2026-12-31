shader_type spatial;
render_mode unshaded,blend_premul_alpha,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;global uniform vec4 fumee_c;
// colonne de terre et d'herbe seche : paquets de poussiere qui montent en vis, bords dechires, filets d'or pris dedans
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float f=0.0;uniform float dedans=0.0;uniform float s=0.0;/* son age : la torsion part de zero a chaque fois */varying float h;varying vec3 n_;
void vertex(){h=UV.y;float a=UV.x*6.2831853;vec3 v=VERTEX;
	float g=0.60+0.24*h+0.13*sin(a*2.0+h*5.0-TIME*7.0)+0.09*sin(a*5.0-h*11.0-TIME*11.0);v.xz*=g;
	v.x+=sin(TIME*2.1+h*3.4)*0.46*h;v.z+=cos(TIME*1.7+h*2.9)*0.40*h;n_=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xyz);VERTEX=v;}
void fragment(){
	// repere en helice : tout penche dans le sens de la rotation
	float u=UV.x+h*0.70-s*(1.05-0.22*h),w=h*0.55-s*0.20;
	float a=texture(bruit,vec2(u,w)).r,b=texture(bruit,vec2(u*2.0+a*0.25,w*2.3+0.37)).r,c=texture(bruit,vec2(u*4.0+b*0.2,w*3.1+0.7)).r,e=abs(dot(n_,VIEW));
	float de=a*0.55+b*0.33+c*0.22,bo=smoothstep(0.08,0.62,e),v=smoothstep(0.0,0.05,h)*smoothstep(1.0,0.35,h+0.35*(0.5-b));
	float d=smoothstep(0.38,0.58,de)*bo*v*f;
	float fi=smoothstep(0.030,0.0,abs(b-0.5))*smoothstep(0.46,0.62,a)*bo*v*f*smoothstep(0.9,0.2,h);
	vec3 po=mix(vec3(0.20,0.155,0.105),vec3(0.46,0.40,0.31),smoothstep(0.35,0.75,c))*max(fumee_c.rgb*1.9,dedans*vec3(0.62,0.46,0.30)+vec3(0.10));
	ALPHA=d*0.90;ALBEDO=(po*ALPHA+vec3(1.0,0.48,0.12)*fi*1.5)*expo;}

shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "commun.gdshaderinc"
// brins : VERTEX.xz = pied du brin dans la case, UV = (cote, hauteur), COLOR = tirages au sort
uniform float portee=30.0;uniform float debut=0.0;uniform vec4 pas_[12];
varying vec3 tb;varying float t_;varying float so;varying float pr;varying vec3 nv;
void vertex(){
	vec2 p=VERTEX.xz+MODEL_MATRIX[3].xz;float r=VERTEX.y,d=distance(CAMERA_POSITION_WORLD.xz,p),D=1.0/(1.0+pow(max(d-5.3,0.0)/6.2,1.6)),q=COLOR.r,t=UV.y;vec2 u=(p+320.5)/641.0;vec4 va=textureLod(val_a,u,0.0);float riz=textureLod(val_b,u,0.0).r;
	if(riz>0.5){vec2 g=vec2(0.30,0.26);p=(floor(p/g)+0.5)*g+(COLOR.gb-0.5)*0.085;}
	float v=max(va.r,riz*0.62),vis=smoothstep(r,r+max(0.002,min(0.06,D*0.25)),D+0.001)*step(0.05+0.20*COLOR.g,v)*smoothstep(portee,portee*0.80,d+COLOR.b*portee*0.1)*(debut>0.0?smoothstep(debut,debut*1.25,d-COLOR.b*3.0):1.0);
	if(vis<=0.0){VERTEX=vec3(0.0,-900.0,0.0);}else{
	vec4 he=herbe_ici(p);float gd=he.a,to=textureLod(bruit,p*0.034,0.0).g;
	float H=(0.10+0.62*v*v*(0.55+0.9*gd)+0.12*v)*(0.55+0.75*q)*(0.75+0.5*to)*vis;H*=mix(0.20,1.0,smoothstep(1.2,2.9,distance(p,vec2(-41.7,162.1))));if(riz>0.5)H=0.42*(0.7+0.5*q)*vis;
	H*=1.0+smoothstep(12.0,45.0,d)*0.25;
	float ph=COLOR.a*6.2832;vec2 fa=vec2(cos(ph),sin(ph)),vd=CAMERA_POSITION_WORLD.xz-p,sd=normalize(vec2(-vd.y,vd.x)),si=vec2(-fa.y,fa.x);si=normalize(mix(si,sd*sign(dot(si,sd)+1e-4),0.55+0.35*smoothstep(8.0,30.0,d)));
	vec2 B=fa*(0.16+0.55*COLOR.g)*(0.6+0.6*v);float w1=textureLod(bruit,p*0.004-vent.xy*TIME*0.030,0.0).r,w2=sin(TIME*(3.1+q*2.6)+q*40.0+p.x*1.3+p.y*0.9);
	float ecr=0.0;if(d<22.0)for(int i=0;i<12;i++){vec2 e=p-pas_[i].xy;float l=length(e);if(l>pas_[i].z)continue;float a=pas_[i].w*smoothstep(pas_[i].z,pas_[i].z*0.3,l);ecr=max(ecr,a);B+=e/max(l,0.05)*a*1.25;}
	B+=(vent.xy*vent.z*(0.10+1.5*w1*w1)+vec2(-vent.y,vent.x)*w2*0.075*vent.z*(0.4+w1))*(0.55+0.75*H)*(1.0-ecr*0.7);
	float th=min(length(B),1.5);vec2 bd=B/max(length(B),1e-3);H*=1.0-0.30*ecr;float a=th*t,L=H*t,s=sin(a),c=cos(a*0.9);
	vec3 P=vec3(p.x+bd.x*s*L,haut(p)-0.035+c*L,p.y+bd.y*s*L);float la=(0.0064+0.0040*COLOR.b)*(riz>0.5?1.25:1.0)*min(inversesqrt(max(D,0.02)),7.0)*(1.0-t*0.55-0.45*t*t*t);P.xz+=si*UV.x*la;
	so=1.0-smoothstep(-0.2,1.1,textureLod(ombre_loin,u,0.0).r-P.y)*smoothstep(20.0,30.0,d);so*=nuage(p);
	vec3 n=normalize(cross(vec3(si.x,0.0,si.y),normalize(vec3(bd.x*s,c,bd.y*s))));if(n.y<0.0)n=-n;nv=normalize(n+vec3(si.x,0.0,si.y)*UV.x*0.55+vec3(0.0,0.65,0.0));
	VERTEX=P-MODEL_MATRIX[3].xyz;NORMAL=nv;tb=he.rgb*(riz>0.5?vec3(1.05,1.35,0.75):vec3(1.0));tb=mix(tb,tb*vec3(1.75,1.25,0.75),step(0.86,COLOR.b)*0.75)*(0.80+0.42*COLOR.g)*(1.0+0.42*smoothstep(12.0,46.0,d));pr=smoothstep(0.10,0.55,H)*(1.0-0.80*smoothstep(12.0,46.0,d));}
	t_=t;
}
float creux(float t,float p){return mix(1.0,mix(0.24,1.0,smoothstep(0.0,0.85,t)),p);}
void fragment(){ALBEDO=tb*mix(vec3(0.42,0.50,0.38),vec3(1.26,1.16,0.98),smoothstep(0.0,1.0,t_));NORMAL=normalize((VIEW_MATRIX*vec4(nv,0.0)).xyz);AO=creux(t_,pr);ROUGHNESS=1.0;}
void light(){if(LIGHT_IS_DIRECTIONAL){float d=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=(max(dot(NORMAL,LIGHT),0.0)*0.80+0.20*max((INV_VIEW_MATRIX*vec4(LIGHT,0.0)).y,0.0)+(d*d*d*1.15+0.12)*t_*vec3(1.15,1.05,0.55))*mix(0.55,1.0,creux(t_,pr))*so*ATTENUATION*LIGHT_COLOR/PI;}else DIFFUSE_LIGHT+=0.6*ATTENUATION*LIGHT_COLOR/PI;}

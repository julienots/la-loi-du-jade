shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "commun.gdshaderinc"
// epis et fleurs des champs, plies par la meme main que l'herbe. UV2.x : 0 tige, 1 epi, 2 petale ; UV : place dans la fleur ; COLOR : tirages
uniform sampler2D tf : source_color,repeat_disable,filter_linear_mipmap;uniform sampler2D zones : repeat_disable,filter_linear;uniform vec4 pas_[12];
varying vec3 co;varying float t_;varying float so;varying float ge;varying vec3 nv;
void vertex(){
	vec2 p=COLOR.rg*8.0+MODEL_MATRIX[3].xz;float q=COLOR.a,d=distance(CAMERA_POSITION_WORLD.xz,p),t=VERTEX.y;vec2 u=(p+320.5)/641.0;float v=textureLod(val_a,u,0.0).r,riz=textureLod(val_b,u,0.0).r,zo=textureLod(zones,u,0.0).r,zk=textureLod(zones,u,0.0).g;
	ge=UV2.x;bool ep=ge==1.0;float vis=smoothstep(35.0,25.0,d)*step(0.22,v)*step(riz,0.5)*(ep?step(q,smoothstep(0.42,0.80,v)*0.62):step(q,smoothstep(0.55,0.85,zo)*0.5));
	if(vis<=0.0){VERTEX=vec3(0.0,-900.0,0.0);NORMAL=vec3(0.0,1.0,0.0);}else{
	float H=(ep?0.62+0.45*q:0.26+0.34*fract(q*11.0)*v+0.18*v)*vis*mix(0.25,1.0,smoothstep(0.9,2.1,d))*mix(0.20,1.0,smoothstep(1.2,2.9,distance(p,vec2(-41.7,162.1))));
	float w=q*44.0,w1=textureLod(bruit,p*0.004-vent.xy*TIME*0.030,0.0).r,w2=sin(TIME*(3.1+q*2.6)+q*40.0+p.x*1.3+p.y*0.9),ecr=0.0;vec2 B=vec2(cos(w),sin(w))*0.14;
	for(int i=0;i<12;i++){vec2 e=p-pas_[i].xy;float l=length(e),a=pas_[i].w*smoothstep(pas_[i].z,pas_[i].z*0.3,l);ecr=max(ecr,a);B+=e/max(l,0.05)*a*1.5;}
	B+=(vent.xy*vent.z*(0.10+1.5*w1*w1)+vec2(-vent.y,vent.x)*w2*0.075*vent.z*(0.4+w1))*0.9*(1.0-ecr*0.7);
	float th=min(length(B),1.5),s=sin(th*t),c=cos(th*t*0.9);vec2 bd=B/max(length(B),1e-3);vec3 P=vec3(p.x+bd.x*s*H*t,haut(p)-0.03+c*H*t,p.y+bd.y*s*H*t);vec2 vd=CAMERA_POSITION_WORLD.xz-p,sd=normalize(vec2(-vd.y,vd.x));vec3 n=normalize(vec3(bd.x*s*0.5,1.0,bd.y*s*0.5));
	if(ep){P.xz+=sd*VERTEX.x*H*0.30;UV=vec2((2.03+0.94*UV.x)/4.0,mix(0.985,0.505,UV.y));co=vec3(0.74,0.70,0.52);}
	else if(ge==2.0){float r=0.009+0.009*fract(q*5.0);vec3 x=normalize(vec3(1.0,-n.x/max(n.y,0.2),0.0)),z=cross(x,n);P+=(x*VERTEX.x+z*VERTEX.z)*r+n*r*0.30*length(VERTEX.xz)*(fract(q*3.0)-0.2);float e=floor(fract(zk*3.0+q*0.35)*4.0);co=e<1.0?vec3(0.62,0.61,0.56):e<2.0?vec3(0.80,0.52,0.05):e<3.0?vec3(0.44,0.22,0.80):vec3(0.85,0.06,0.035);if(UV.x<0.5)co=e<3.0&&e>=1.0?co*0.55:vec3(0.75,0.48,0.05);}
	else{P.xz+=sd*VERTEX.x*0.0028;co=teinte_herbe(p)*1.1;}
	so=(1.0-smoothstep(-0.2,1.1,textureLod(ombre_loin,u,0.0).r-P.y)*smoothstep(20.0,30.0,d))*nuage(p);VERTEX=P-MODEL_MATRIX[3].xyz;NORMAL=n;nv=n;t_=ep?0.35+0.65*t:t;}
}
void fragment(){vec3 c=co;ALPHA=1.0;ALPHA_SCISSOR_THRESHOLD=0.38;if(ge>0.5&&ge<1.5){vec4 q=texture(tf,UV);ALPHA=q.a;c*=q.rgb*1.5;}NORMAL=normalize((VIEW_MATRIX*vec4(nv,0.0)).xyz);ALBEDO=c;ROUGHNESS=1.0;AO=mix(0.45,1.0,smoothstep(0.0,0.7,t_));}
void light(){if(LIGHT_IS_DIRECTIONAL){float d=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=(max(dot(NORMAL,LIGHT),0.0)*0.80+0.10+0.8*(d*d*d*1.15+0.12)*t_*vec3(1.15,1.05,0.55))*so*ATTENUATION*LIGHT_COLOR/PI;}else DIFFUSE_LIGHT+=0.6*ATTENUATION*LIGHT_COLOR/PI;}

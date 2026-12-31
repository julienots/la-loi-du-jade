shader_type spatial;
render_mode cull_disabled,specular_disabled,shadows_disabled;
#include "commun.gdshaderinc"
uniform sampler2D ts : source_color,repeat_disable,filter_linear_mipmap;
varying vec2 u0;varying vec2 u1;varying float k;varying vec2 q;varying vec3 cn;varying vec3 cx;varying float so;varying flat float hz;
void vertex(){
	vec3 C=MODEL_MATRIX[3].xyz;float R=INSTANCE_CUSTOM.z*20.0,esp=INSTANCE_CUSTOM.y,por=INSTANCE_CUSTOM.w;vec3 vd=CAMERA_POSITION_WORLD-C;float dd=length(vd);vd/=dd;
	float f=(atan(vd.x,vd.z)-INSTANCE_CUSTOM.x)/6.2831853*8.0,i0=floor(f);k=smoothstep(0.35,0.65,f-i0);q=VERTEX.xy;vec2 c=(q*0.5+0.5)*0.985+0.0075;c.y=1.0-c.y;
	u0=vec2((mod(i0,8.0)+c.x)/8.0,(esp+c.y)/6.0);u1=vec2((mod(i0+1.0,8.0)+c.x)/8.0,(esp+c.y)/6.0);
	vec3 x=normalize(cross(vec3(0.0,1.0,0.0),vd)),y=normalize(mix(vec3(0.0,1.0,0.0),cross(vd,x),0.55));vec3 P=C+(x*q.x+y*q.y)*R;cn=vd;cx=x;
	so=1.0-smoothstep(-2.5,1.5,texture(ombre_loin,(C.xz+320.5)/641.0).r-1.0-(C.y+q.y*R*0.6)-R*0.9);so*=nuage(C.xz);
	if(dd<por)P=C+vec3(0.0,-900.0,0.0);VERTEX=(inverse(MODEL_MATRIX)*vec4(P,1.0)).xyz;hz=fract(C.x*7.13+C.z*3.7);
}
void fragment(){
	vec4 a=mix(texture(ts,u0),texture(ts,u1),k);ALPHA=a.a;ALPHA_SCISSOR_THRESHOLD=0.40;vec3 n=normalize(cx*q.x+vec3(0.0,q.y*0.9+0.25,0.0)+cn*sqrt(max(0.05,1.0-dot(q,q)))*0.8);
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);ALBEDO=a.rgb*(0.85+0.3*hz);ROUGHNESS=1.0;AO=0.62+0.38*clamp(q.y*0.6+0.6,0.0,1.0);
}
void light(){if(LIGHT_IS_DIRECTIONAL){float d=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=(max(dot(NORMAL,LIGHT),0.0)*0.9+d*d*d*0.34*vec3(1.05,1.1,0.45)+0.05)*so*LIGHT_COLOR/PI;}}

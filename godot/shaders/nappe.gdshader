shader_type spatial;
render_mode cull_disabled,specular_disabled,shadows_disabled,depth_draw_never;
#include "commun.gdshaderinc"
// brume du gouffre et nappes basses au ras de l'eau
uniform float force=0.2;varying flat vec4 d;varying vec3 wp;varying float k;varying float pr;varying vec2 q;
void vertex(){
	d=INSTANCE_CUSTOM;q=VERTEX.xy;k=fract(d.x*7.0+TIME*0.02*(1.0+d.x));vec3 c=MODEL_MATRIX[3].xyz;bool g=d.y>0.5;c.x+=(k-0.5)*(g?3.0:16.0);c.y+=d.y*k*5.0;wp=c;
	vec4 m=VIEW_MATRIX*vec4(c,1.0);pr=smoothstep(3.0,14.0,-m.z)*(g?0.20:force)*sin(k*PI);m.xy+=q*d.z*vec2(g?1.0:1.6,g?1.0:0.34);POSITION=pr<0.004?vec4(2.0,2.0,2.0,1.0):PROJECTION_MATRIX*m;VERTEX=m.xyz;
}
void fragment(){
	float r=length(q),n=texture(bruit,q*0.14+d.x*0.37+TIME*0.004).g*0.65+texture(bruit,q*0.33+d.x*0.7-TIME*0.006).r*0.35,a=smoothstep(1.0,0.1,r+(n-0.5)*0.9)*pr;if(a<0.004)discard;
	vec3 e=normalize(wp-CAMERA_POSITION_WORLD);ALBEDO=vec3(0.0);ROUGHNESS=1.0;EMISSION=(ciel_bas*1.35*0.9+soleil_col*(0.18+0.8*pow(max(dot(e,soleil_dir),0.0),4.0))*soleil_loin(wp,99.0)/PI)*0.95;ALPHA=a;
}
void light(){DIFFUSE_LIGHT+=vec3(0.0);}

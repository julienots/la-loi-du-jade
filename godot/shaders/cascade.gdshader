shader_type spatial;
render_mode cull_disabled,specular_disabled,shadows_disabled,depth_draw_never;
#include "commun.gdshaderinc"
// cinquante metres d'eau : filets qui accelerent en tombant
varying vec3 wp;
float fr(vec2 p){return texture(bruit,p*0.09).r*0.6+texture(bruit,p*0.21+0.3).g*0.4;}
void vertex(){wp=VERTEX;}
void fragment(){
	float t=UV.y,v=sqrt(t*55.0+1.0)*7.4,x=UV.x*3.4,T=mod(TIME,400.0);vec2 p=vec2(x*1.9+sin(t*7.0)*0.3,v*0.62-T*2.1);
	float a=fr(p*vec2(1.0,0.55)),b=fr(p*vec2(3.1,0.9)+5.0),c=texture(bruit,vec2(x*9.0,v*1.4-T*4.6)*0.03).b,f=a*0.55+b*0.35+c*0.18,bo=smoothstep(1.02,0.55,abs(UV.x)+(b-0.5)*0.7);
	float A=smoothstep(0.30,0.62,f)*bo*smoothstep(0.0,0.015,t);float s=soleil_loin(wp,99.0);
	vec3 l=ciel_bas*1.35*0.85+soleil_col*(0.30+0.45*max(soleil_dir.y,0.0))*s/PI,k=mix(vec3(0.26,0.34,0.35),vec3(0.92,0.96,0.98),smoothstep(0.38,0.70,f));
	ALBEDO=vec3(0.0);EMISSION=k*l*1.25;ALPHA=A*0.94;ROUGHNESS=1.0;
}
void light(){DIFFUSE_LIGHT+=vec3(0.0);}

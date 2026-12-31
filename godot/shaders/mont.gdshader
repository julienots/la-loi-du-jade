shader_type spatial;
render_mode cull_disabled,specular_disabled,shadows_disabled;
#include "commun.gdshaderinc"
// montagnes hors de la vallee : roche et forets teintees par la pente, comme la version web
varying vec3 wp;varying vec3 wn;
void vertex(){wp=VERTEX;wn=NORMAL;}
void fragment(){
	vec2 p=wp.xz;float l=length(wp-CAMERA_POSITION_WORLD);float a=texture(bruit,p*0.0022+wp.y*0.0013).g*0.7+texture(bruit,p*0.0105).r*0.3,b=texture(bruit,vec2(p.x+p.y,wp.y*2.2)*0.0035).g,c=texture(bruit,p*0.03).r*smoothstep(700.0,200.0,l);
	vec3 n=normalize(wn);n=normalize(n+vec3(a-0.5,0.0,b-0.5)*0.75+vec3(c-0.5,0.0,0.5-c)*0.5);float f=smoothstep(0.34,0.86,n.y+(a-0.5)*0.55);
	vec3 r=mix(vec3(0.20,0.195,0.18),vec3(0.32,0.30,0.27),b),v=mix(vec3(0.030,0.055,0.022),vec3(0.085,0.11,0.035),clamp(a+c*0.4,0.0,1.0)),k=mix(r,v,f);
	float s=max(dot(n,soleil_dir),0.0)*nuage(p);vec3 cc=ciel_bas*PI,cs=vec3(0.085,0.105,0.045)*(soleil_col*soleil_dir.y+cc)*2.0;
	ALBEDO=vec3(0.0);ROUGHNESS=1.0;EMISSION=k*(mix(cs,cc*1.35,0.5+0.5*n.y)+soleil_col*s)/PI;
}
void light(){DIFFUSE_LIGHT+=vec3(0.0);}

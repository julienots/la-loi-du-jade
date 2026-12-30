global uniform vec3 soleil_dir;
global uniform vec3 soleil_col;
global uniform vec3 ciel_haut;
global uniform vec3 ciel_bas;
global uniform vec4 vent;
global uniform float nuit;
global uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
global uniform highp sampler2D hauteur : repeat_disable, filter_nearest;
global uniform highp sampler2D ombre_loin : repeat_disable, filter_linear;
global uniform sampler2D val_a : repeat_disable, filter_linear;
global uniform sampler2D val_b : repeat_disable, filter_linear;
float haut(vec2 p){
	vec2 q=clamp(p+320.0,vec2(0.0),vec2(639.99));ivec2 i=ivec2(q);vec2 f=fract(q);
	float b=texelFetch(hauteur,i+ivec2(1,0),0).r,c=texelFetch(hauteur,i+ivec2(0,1),0).r;
	return f.x+f.y<1.0?texelFetch(hauteur,i,0).r*(1.0-f.x-f.y)+b*f.x+c*f.y:texelFetch(hauteur,i+ivec2(1,1),0).r*(f.x+f.y-1.0)+c*(1.0-f.x)+b*(1.0-f.y);
}
// ombres de toute la vallee, calculees d'avance : une seule lecture
float soleil_loin(vec3 p,float d){
	float s=texture(ombre_loin,(p.xz+320.5)/641.0).r;
	return 1.0-smoothstep(-0.2,1.1,s-p.y)*smoothstep(20.0,30.0,d);
}
vec3 teinte_herbe(vec2 p){
	float a=texture(bruit,p*0.0012).r,b=texture(bruit,p*0.0061).r,c=texture(bruit,p*0.011).g;
	vec3 k=mix(vec3(0.092,0.112,0.042),vec3(0.200,0.172,0.072),smoothstep(0.34,0.66,a));
	k=mix(k,vec3(0.052,0.080,0.034),smoothstep(0.55,0.85,b)*0.6);
	return k*(0.82+0.36*c);
}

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
global uniform sampler2D nuages : repeat_enable, filter_linear_mipmap;
global uniform vec2 nua;global uniform float temps_ciel;
// l'ombre des nuages glisse sur la vallee ; nua.y : le soleil est deja baisse d'autant la ou se tient le heros
float nuage(vec2 p){return (1.0-nua.x*smoothstep(0.44,0.66,textureLod(nuages,(p*0.0062+temps_ciel*vec2(0.006,0.0021))/32.0,0.0).r))*nua.y;}
float haut(vec2 p){
	vec2 q=clamp(p+320.0,vec2(0.0),vec2(639.99));ivec2 i=ivec2(q);vec2 f=fract(q);
	float b=texelFetch(hauteur,i+ivec2(1,0),0).r,c=texelFetch(hauteur,i+ivec2(0,1),0).r;
	return f.x+f.y<1.0?texelFetch(hauteur,i,0).r*(1.0-f.x-f.y)+b*f.x+c*f.y:texelFetch(hauteur,i+ivec2(1,1),0).r*(f.x+f.y-1.0)+c*(1.0-f.x)+b*(1.0-f.y);
}
// ombres de toute la vallee, calculees d'avance : une seule lecture
float soleil_loin(vec3 p,float d){
	p+=soleil_dir*3.5; // un pas vers le soleil : une falaise ne se fait plus d ombre a elle-meme
	p.xz+=(texture(bruit,p.xz*0.055).rg-0.5)*5.0*smoothstep(20.0,40.0,d); // feuillage : bord dechire, pas un ovale
	float s=texture(ombre_loin,(p.xz+320.5)/641.0).r;
	return (1.0-smoothstep(-0.4,2.4,s-p.y)*smoothstep(20.0,30.0,d))*nuage(p.xz);
}
// teinte des prairies (rgb) et hauteur des touffes (a), cuites dans une carte
global uniform sampler2D teinte_h : repeat_disable, filter_linear;
vec4 herbe_ici(vec2 p){vec4 k=textureLod(teinte_h,(p+320.5)/641.0,0.0);k.rgb*=k.rgb*0.5;return k;}
vec3 teinte_herbe(vec2 p){return herbe_ici(p).rgb;}

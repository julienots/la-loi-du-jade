shader_type spatial;
render_mode unshaded,blend_add,cull_back,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// un corps arrete dans le temps : lisere violet, eclats qui courent sous la peau
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float f=1.0;uniform float coups=0.0;varying vec3 p;
void vertex(){p=VERTEX;VERTEX+=NORMAL*0.007;}
void fragment(){float k=pow(1.0-clamp(dot(normalize(NORMAL),VIEW),0.0,1.0),2.0),n=texture(bruit,p.xy*0.9+vec2(0.0,TIME*0.05)).r,m=texture(bruit,p.zy*1.7+n*0.4).r,fil=smoothstep(0.045+coups*0.05,0.0,abs(m-0.5));ALBEDO=(vec3(0.38,0.14,1.0)*(k*1.5+0.10)+vec3(0.85,0.62,1.0)*fil*(0.35+coups*1.6))*f*max(expo,0.5);}

shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// le temps arrete : une peau de verre violette, des meridiens qui tournent comme un cadran
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float f=0.0;varying vec3 n;
void vertex(){n=normalize(VERTEX);}
void fragment(){float k=1.0-abs(dot(normalize(NORMAL),VIEW)),t=TIME,a=atan(n.z,n.x),y=n.y;float b=texture(bruit,vec2(a*0.478+t*0.02,y*0.8-t*0.03)).r,m=texture(bruit,vec2(a*1.27-t*0.03,y*1.7+b*0.3)).r;
	float cad=smoothstep(0.988,1.0,cos(a*12.0+t*0.5))*smoothstep(0.95,0.2,abs(y)),lat=smoothstep(0.06,0.0,abs(fract(y*5.0-t*0.12)-0.5))*0.35,fil=smoothstep(0.035,0.0,abs(m-0.5));
	float sol=exp(-max(y,0.0)*9.0);vec3 c=vec3(0.45,0.18,1.0)*(pow(k,3.0)*0.55+cad*0.20+lat*0.14*k+fil*0.16+sol*0.30)+vec3(0.8,0.6,1.0)*sol*sol*0.22;ALBEDO=c*f*expo*step(-0.12,y);}

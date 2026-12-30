shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D br : repeat_enable,filter_linear_mipmap;
varying vec4 c;
void vertex(){c=COLOR;}
void fragment(){float b=1.0-abs(UV.x),y=UV.y;vec4 n=texture(br,vec2(UV.x*0.10+c.g*3.0,y*0.7-TIME*0.45));float fil=smoothstep(0.10,0.0,abs(n.g-0.5+UV.x*0.10))*b,corps=smoothstep(0.15+y*0.55,0.75+y*0.35,b*0.75+n.r*0.5),coeur=pow(b,14.0)*smoothstep(0.42,0.0,y);
	vec3 k=vec3(1.0,0.86,0.62)*coeur*2.6+mix(vec3(1.0,0.52,0.14),vec3(0.75,0.10,0.02),smoothstep(0.05,0.7,y))*(corps*0.8+fil*1.3*(1.0-y));ALBEDO=k*pow(1.0-y,1.35)*c.r;}

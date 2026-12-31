shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
varying vec3 v;varying float vi;
void vertex(){v=vec3(UV,UV2.x);vi=UV2.y;vec4 p=MODELVIEW_MATRIX*vec4(VERTEX,1.0);vec2 d=(MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xy;float l=length(d);d=l>1e-5?d/l:vec2(1.0,0.0);p.xy+=vec2(-d.y,d.x)*UV.x*0.115*UV2.x;POSITION=PROJECTION_MATRIX*p;}
void fragment(){float x=abs(v.x),b=max(0.0,1.0-x*2.6),g=1.0-x;ALBEDO=((mix(vec3(1.0,0.84,0.58),vec3(0.90,0.78,1.0),vi)*pow(b,9.0)*4.6+mix(vec3(1.0,0.46,0.11),vec3(0.42,0.09,1.0),vi)*b*b*0.5+mix(vec3(1.0,0.62,0.30),vec3(0.52,0.16,1.0),vi)*g*g*g*0.55)*v.y*min(v.z,1.0))*expo;}

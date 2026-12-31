shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,fog_disabled;global uniform float expo;
// lueur de la flamme dans l'air ; elle s'avance vers l'oeil pour ne pas etre coupee par la lanterne
uniform float force=1.0;varying vec3 c;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;vec4 v=VIEW_MATRIX*vec4(o,1.0);float d=length(v.xyz);v.xyz*=1.0-min(0.35/d,0.5);v.xy+=VERTEX.xy*length(MODEL_MATRIX[0].xyz);c=COLOR.rgb*vec3(1.0,0.46,0.30)*force*smoothstep(0.6,2.2,d)*smoothstep(95.0,60.0,d);POSITION=PROJECTION_MATRIX*v;}
void fragment(){float r=length(UV*2.0-1.0);float a=max(0.0,1.0-r);ALBEDO=(c*(a*a*a*0.55+pow(a,9.0)*0.35))*expo;}

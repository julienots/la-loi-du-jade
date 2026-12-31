shader_type spatial;
render_mode cull_disabled;
// objets scannes : couleur, relief, rugosite et metal dans deux piles de textures
uniform sampler2DArray tc : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2DArray tn : repeat_enable,filter_linear_mipmap;
instance uniform float ie=0.0;
varying flat float co;
void vertex(){co=floor(UV2.x+0.5);}
void fragment(){vec4 t=texture(tc,vec3(UV,co));if(t.a<0.4)discard;vec3 n=texture(tn,vec3(UV,co)).rgb;float me=step(0.5,n.b);ALBEDO=t.rgb;METALLIC=me;ROUGHNESS=clamp(me>0.5?(n.b-0.5)*2.0:n.b*2.0,0.05,1.0);NORMAL_MAP=vec3(n.r,1.0-n.g,1.0);
	EMISSION=t.rgb*vec3(0.100,0.070,0.045)+t.rgb*vec3(1.0,0.62,0.30)*ie*smoothstep(0.16,0.42,dot(t.rgb,vec3(0.3,0.6,0.1)));}

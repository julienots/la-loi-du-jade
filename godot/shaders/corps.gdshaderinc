// tissus, peau, metal des personnages. devant : avance la profondeur, le tissu gagne toujours sur ce qu'il recouvre
uniform sampler2D tex : source_color,repeat_enable,filter_linear_mipmap_anisotropic,hint_default_white;
#ifdef RELIEF
uniform sampler2D rel : hint_normal,repeat_enable,filter_linear_mipmap;uniform float relief=0.6;
#endif
#ifdef RUGO
uniform sampler2D rug : repeat_enable,filter_linear_mipmap;
#endif
uniform vec3 teinte=vec3(1.0);uniform float rugo=0.8;uniform float metal=0.0;uniform float spec=0.4;uniform float grossit=0.0;uniform float devant=0.0;uniform float seuil=0.42;uniform float lisere=0.25;uniform vec3 lis_c=vec3(1.0);uniform float voile_=0.022;global uniform vec3 ciel_bas;
void vertex(){UV=vec2(UV.x,1.0-UV.y);VERTEX+=NORMAL*grossit;vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0),p=PROJECTION_MATRIX*v;if(devant>0.0){vec4 q=PROJECTION_MATRIX*vec4(v.xy,min(v.z+devant*COLOR.a,-0.06),1.0);p.z=q.z/q.w*p.w;}POSITION=p;}
void fragment(){
	vec4 q=texture(tex,UV);
#ifdef DECOUPE
	if(q.a<seuil)discard;
#endif
#ifdef FONDU
	ALPHA=clamp(q.a*1.5,0.0,1.0);
#endif
	vec3 c=q.rgb*COLOR.rgb*teinte;ALBEDO=c;ROUGHNESS=rugo;METALLIC=metal;SPECULAR=spec;
#ifdef RUGO
	ROUGHNESS=texture(rug,UV).g;
#endif
	vec3 n=NORMAL;
#ifdef RELIEF
	vec3 m=texture(rel,UV).xyz;NORMAL_MAP=m;NORMAL_MAP_DEPTH=relief;
#endif
	float w=pow(1.0-clamp(dot(n,VIEW),0.0,1.0),3.5);EMISSION=(c+0.012)*lis_c*w*lisere+ciel_bas*(0.5+0.5*dot(n,(VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz))*voile_*(1.0-metal);
}

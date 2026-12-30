shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "commun.gdshaderinc"
uniform sampler2DArray tc : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D tf : source_color,repeat_disable,filter_linear_mipmap;
varying flat float mt;varying vec3 wp;varying vec3 wn;varying vec3 ti;varying float di;varying float so;varying float fe;varying float ta;
void vertex(){
	mt=UV2.x;fe=step(31.0,mt);vec3 o=MODEL_MATRIX[3].xyz;float t=TIME,ph=o.x*0.13+o.z*0.17,g=0.45+0.55*sin(t*0.55+ph*1.7)*sin(t*0.31+ph),v=UV2.y*2.55,hb=max(VERTEX.y,0.0);
	vec4 w=MODEL_MATRIX*vec4(VERTEX,1.0);w.xz+=vent.xy*(hb*hb)*0.0032*g*vent.z;w.xyz+=v*vent.z*0.028*vec3(sin(t*2.7+w.x*1.9+ph*5.0),sin(t*3.3+w.z*1.8+ph*3.0)*0.7,cos(t*2.3+w.y*1.6+ph*4.0))*(0.5+g);
	wp=w.xyz;di=distance(wp,CAMERA_POSITION_WORLD);wn=mat3(MODEL_MATRIX)*NORMAL;VERTEX=(inverse(MODEL_MATRIX)*w).xyz;ti=COLOR.rgb*COLOR.rgb;
}
void fragment(){
	vec3 c=ti;float ao=COLOR.a;
	if(fe>0.5){vec4 q=texture(tf,UV);ALPHA=q.a*1.15;ALPHA_SCISSOR_THRESHOLD=0.42;ALPHA_HASH_SCALE=1.0;c*=q.rgb;c=max(mix(vec3(dot(c,vec3(0.3,0.6,0.1))),c,0.94),0.0)*2.0;}
	else{ALPHA=1.0;ALPHA_SCISSOR_THRESHOLD=0.42;if(mt<15.5){c*=texture(tc,vec3(UV*0.7,floor(mt+0.5))).rgb/0.30;if(mt<4.0)c=mix(c,vec3(0.10,0.13,0.05),smoothstep(0.45,0.8,normalize(wn).y)*0.55);}if(!FRONT_FACING)NORMAL=-NORMAL;}
	if(fe>0.5)NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.0)).xyz);
	ALBEDO=c;ROUGHNESS=0.8;AO=ao*ao*0.6+ao*0.4;so=soleil_loin(wp,di);ta=ao;
}
void light(){float s=LIGHT_IS_DIRECTIONAL?so:1.0;vec3 l=ATTENUATION*s*LIGHT_COLOR/PI;DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*mix(0.35,1.0,ta)*l;
	if(fe>0.5){float d=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=vec3(1.05,1.1,0.45)*(0.10+0.75*d*d*d)*ta*l;}}

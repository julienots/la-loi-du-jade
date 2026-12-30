render_mode cull_disabled,specular_disabled;
#include "commun.gdshaderinc"
uniform sampler2DArray tc : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2DArray tn : repeat_enable,filter_linear_mipmap;
varying flat float mt;varying vec3 wp;varying float pied;varying float di;varying float so;varying vec3 ti;varying float br;
void vertex(){mt=floor(UV2.x+0.5);wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;pied=wp.y-MODEL_MATRIX[3].y;di=distance(wp,CAMERA_POSITION_WORLD);ti=COLOR.rgb*COLOR.rgb;}
void fragment(){
	vec3 c=ti,e=vec3(0.0);float r=0.85,ao=COLOR.a;vec4 z=texture(bruit,vec2(wp.x+wp.z*0.7,wp.y+wp.z*0.3)*0.045);
	if(mt<15.5){float s=mt==5.0?0.42:mt==6.0?0.55:mt==7.0?0.42:mt==8.0||mt==9.0?0.30:mt==10.0||mt==11.0?0.55:mt==14.0?0.8:0.5;vec2 u=UV*vec2(mt==6.0?1.8:(mt==7.0||mt==11.0||mt==13.0||mt==14.0?1.2:1.0),1.0)*s;
		vec3 q=texture(tc,vec3(u,mt)).rgb/0.30;c*=mix(vec3(1.0),q,mt==8.0?0.65:mt==9.0?1.0:0.85)*(0.74+0.52*z.g);
#ifdef PRES
		if(di<26.0){vec3 k=texture(tn,vec3(u,mt)).rgb;r=clamp(k.b,0.3,1.0);NORMAL_MAP=vec3(k.r,1.0-k.g,1.0);NORMAL_MAP_DEPTH=1.15*smoothstep(26.0,12.0,di);}
#endif
	}else if(mt==16.0){float g=z.b*0.12;c*=0.86+g;float fl=0.88+0.10*sin(TIME*1.7+floor(wp.x*0.12)*3.0+wp.y);e=vec3(1.0,0.50,0.17)*nuit*fl*(0.55+0.6*g)*mix(1.25,0.45,smoothstep(0.0,2.6,pied-0.6))*0.8;}
	else if(mt==18.0){c*=0.9+0.2*z.b;if(ti.r>ti.g*3.0)e=ti*vec3(3.2,2.6,1.6)*nuit*1.1;}
	else{c*=0.85+0.3*z.b;r=0.42;}
	// le temps passe : mousse et poussiere au pied, coulures
	if(mt!=16.0&&mt!=18.0){c=mix(c,vec3(0.075,0.095,0.035),smoothstep(0.9,-0.1,pied)*smoothstep(0.42,0.70,z.g)*0.7*step(mt,15.5)*(mt==8.0?0.55:1.0));c*=mix(1.0,0.80,smoothstep(0.45,0.7,z.r)*0.6);}
	if(!FRONT_FACING)NORMAL=-NORMAL;
	ALBEDO=c;EMISSION=e;ROUGHNESS=r;br=1.0-r;AO=ao*ao*0.45+ao*0.55;so=soleil_loin(wp,di)*mix(0.72,1.0,ao);
}
void light(){float s=LIGHT_IS_DIRECTIONAL?so:1.0;DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*s*LIGHT_COLOR/PI;
#ifdef PRES
	vec3 h=normalize(LIGHT+VIEW);float g=max(br,0.0);SPECULAR_LIGHT+=pow(max(dot(NORMAL,h),0.0),8.0+90.0*g*g)*g*0.12*ATTENUATION*s*LIGHT_COLOR;
#endif
}

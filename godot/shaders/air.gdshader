shader_type spatial;
render_mode unshaded,cull_back,depth_draw_never,shadows_disabled,fog_disabled;
// l'air se tord : bulle de choc (mode 0), dome de garde (1), chaleur derriere un anneau (2)
uniform sampler2D ecran : hint_screen_texture,repeat_disable,filter_linear;
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform int mode=0;uniform float u=0.0;uniform float f=0.05;varying vec3 c;varying float w;
void vertex(){c=(MODELVIEW_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz;w=1.0;POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.0);if(mode==2){w=COLOR.a;vec4 o=VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.0);o.xy+=VERTEX.xy*length(MODEL_MATRIX[0].xyz);o.z-=0.05;POSITION=PROJECTION_MATRIX*o;}}
void fragment(){vec2 d;float a=1.0;
	if(mode==0){vec3 n=normalize(VERTEX-c);float q=abs(dot(n,VIEW)),r=sqrt(1.0-q*q),k=smoothstep(0.45,0.80,r)*smoothstep(1.0,0.80,r);d=vec2(1.0,-1.0)*normalize(n.xy+1e-4)*k*f*clamp(length(MODEL_MATRIX[0].xyz)/max(-VERTEX.z,0.5),0.0,1.0)*(1.0-u)*(1.0-u);a=k;}
	else if(mode==1){float k=1.0-abs(dot(NORMAL,VIEW)),r=texture(bruit,NORMAL.xy*0.8+TIME*0.3).r-0.5;d=(vec2(NORMAL.x,-NORMAL.y)*k*0.018+vec2(r,-r)*0.006)*f*smoothstep(1.0,0.45,k);}
	else{vec2 v=UV-0.5;float r=length(v)*2.0;a=smoothstep(1.0,0.15,r)*w;d=(vec2(texture(bruit,v*0.9+vec2(0.0,TIME*0.7)).r,texture(bruit,v*0.9+vec2(0.4,TIME*0.8)).r)-0.5)*a*0.022;}
	vec3 g=vec3(0.0);if(mode==1)g=vec3(1.0,0.5,0.16)*pow(1.0-abs(dot(NORMAL,VIEW)),4.0)*f*0.12;
	ALBEDO=textureLod(ecran,SCREEN_UV+d,0.0).rgb+g;ALPHA=clamp(a*8.0,0.0,1.0);}

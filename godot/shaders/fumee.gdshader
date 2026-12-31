shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float vent=0.6;varying vec2 q;varying float al;varying float hh;varying vec3 co;
void vertex(){vec4 f=INSTANCE_CUSTOM;q=VERTEX.xy;float u=fract(TIME*f.y+f.x),e=f.z;hh=u;vec3 p=MODEL_MATRIX[3].xyz;float y=u*e*(9.0+f.w*16.0);p.y+=y;float w=y*y*0.012/max(0.5,e*0.6);p.xz+=vec2(0.8,0.6)*w*vent+vec2(sin(u*7.0+f.x*30.0+TIME*0.3),cos(u*6.0+f.x*50.0+TIME*0.25))*u*0.9*e;float s=e*(0.16+u*(1.5+f.w*1.6));vec4 m=VIEW_MATRIX*vec4(p,1.0);float r=f.x*40.0+u*1.3,C=cos(r),S=sin(r);m.xy+=mat2(vec2(C,S),vec2(-S,C))*VERTEX.xy*s;POSITION=PROJECTION_MATRIX*m;al=smoothstep(0.0,0.07,u)*pow(1.0-u,1.5)*COLOR.a;co=vec3(1.7,0.42,0.07)*f.w*pow(1.0-u,5.0);hh=f.w;}
global uniform vec4 fumee_c;
void fragment(){float r=length(q);if(r>1.0)discard;float n=texture(bruit,q*0.22+al*0.7).r*0.6+texture(bruit,q*0.5-TIME*0.02).r*0.4;ALBEDO=((fumee_c.rgb*mix(1.0,0.30,hh)+co)*(0.75+0.5*n))*expo;ALPHA=smoothstep(1.0,0.1,r+(n-0.5)*0.9)*al;}

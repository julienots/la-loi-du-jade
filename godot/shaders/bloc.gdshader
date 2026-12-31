shader_type spatial;
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform vec3 teinte:source_color=vec3(0.33,0.32,0.30);varying float ch;varying vec3 lo;
void vertex(){ch=INSTANCE_CUSTOM.x;lo=VERTEX;}
void fragment(){float n=texture(bruit,lo.xz*0.35+lo.y*0.3).r;ALBEDO=teinte*(0.55+0.9*n);ROUGHNESS=0.8;vec3 q=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));NORMAL=dot(q,VIEW)<0.0?-q:q;EMISSION=vec3(1.0,0.26,0.04)*ch*ch*smoothstep(0.024,0.0,abs(n-0.5))*2.6;}

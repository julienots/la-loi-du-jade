shader_type spatial;
render_mode unshaded,blend_premul_alpha,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// la faille : un puits de nuit violette, des etoiles qui filent, un bord en feu
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float f=0.0;
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
void fragment(){vec2 p=UV*2.0-1.0;float r=length(p);if(r>1.0)discard;float a=atan(p.y,p.x),t=TIME;vec3 w=(inverse(mat3(TANGENT,BINORMAL,NORMAL))*VIEW);vec2 pr=w.xy/max(abs(w.z),0.25);
	float l=log(r+0.06),n=texture(bruit,vec2(a*0.318+l*0.5-t*0.25,l*0.5-t*0.6)).r,m=texture(bruit,vec2(a*0.955-l*0.9+t*0.4,l*0.9-t*0.95)+n*0.3).r;
	vec3 c=mix(vec3(0.02,0.0,0.06),vec3(0.24,0.05,0.75),smoothstep(0.30,0.85,n*0.6+m*0.55)*smoothstep(0.0,0.8,r));
	for(int i=1;i<4;i++){vec2 q=(p+pr*0.16*float(i))*(3.5+float(i)*2.6);vec2 g=floor(q);float s=h1(g+float(i)*17.0);vec2 e=fract(q)-0.5-(vec2(h1(g+3.0),h1(g+9.0))-0.5)*0.6;c+=vec3(0.75,0.62,1.0)*smoothstep(0.13,0.0,length(e))*step(0.72,s)*(0.6+0.4*sin(t*6.0+s*40.0))*1.3;}
	float fil=smoothstep(0.05,0.0,abs(m-0.5))*smoothstep(0.25,0.9,r),b=smoothstep(0.78,1.0,r);c+=vec3(0.62,0.28,1.0)*fil*1.2+vec3(0.80,0.55,1.0)*b*b*(1.2+n);ALPHA=f*smoothstep(1.0,0.97,r);ALBEDO=c*ALPHA*max(expo,0.55);}

shader_type spatial;
render_mode unshaded,blend_premul_alpha,depth_draw_never,shadows_disabled,cull_disabled,fog_disabled;global uniform float expo;
// sol fendu : dessin de Voronoi deforme, lave qui refroidit
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float u=0.0;uniform float g=0.0;uniform float R=3.0;uniform float vi=0.0;
float fb(vec2 p){return texture(bruit,p*0.14).r;}
vec2 hh(vec2 p){return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453);}
float bord(vec2 x){vec2 n=floor(x),f=fract(x),mr,mg;float md=8.0;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 b=vec2(float(i),float(j)),r=b+hh(n+b+g)-f;float d=dot(r,r);if(d<md){md=d;mr=r;mg=b;}}md=8.0;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 b=mg+vec2(float(i),float(j)),r=b+hh(n+b+g)-f;if(dot(mr-r,mr-r)>0.00001)md=min(md,dot(0.5*(mr+r),normalize(r-mr)));}return md;}
void fragment(){vec2 v=UV*2.0-1.0;float l=length(v);if(l>1.0)discard;vec2 p=v*R;float a=atan(v.y,v.x);p+=(vec2(fb(p*1.6+g),fb(p*1.6+7.0+g))-0.5)*0.55;float fr=smoothstep(0.0,0.10,u);
	float e1=bord(vec2(a*1.9+fb(p)*0.5,log(l*R+0.35)*1.15+g)),e2=bord(p*1.5),ray=smoothstep(1.0,0.25,l+0.35*(fb(vec2(a*3.0,g))-0.5)),w1=max(0.050*(1.0-l)+0.004,(fwidth(p.x)+fwidth(p.y))*1.9/max(l*R,0.6))*fr,w2=0.030*(1.0-l*1.5)*fr;
	float c1=smoothstep(w1,w1*0.25,e1)*ray,c2=w2>0.0?smoothstep(w2,w2*0.2,e2)*smoothstep(0.62,0.2,l):0.0,c=max(c1,c2*0.9),cr=smoothstep(0.20,0.05,l+0.10*fb(p*4.0));
	float ch=exp(-u*3.6)*(0.55+0.45*fb(p*3.0+TIME*0.6)),hot=c*ch*(1.5-l),lu=exp(-min(e1*9.0,20.0))*ray*exp(-u*5.0)*0.35;vec3 em=mix(mix(vec3(1.0,0.36,0.07),vec3(0.40,0.08,1.0),vi),mix(vec3(1.0,0.78,0.38),vec3(0.80,0.58,1.0),vi),smoothstep(0.45,1.1,hot))*(hot*7.0+lu*(1.0-l));
	float fin=smoothstep(1.0,0.80,u),al=max(c*0.92,max(cr*0.55,0.32*smoothstep(1.0,0.2,l)*fb(p*2.2)))*fin;ALBEDO=(em*fin)*expo;ALPHA=al;}

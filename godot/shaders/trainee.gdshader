shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// ruban de plasma derriere chaque anneau : les points viennent du jeu, la courbe et le bruit se calculent ici
uniform vec3 h[200];uniform float f[10];uniform float la=1.0;uniform vec3 c1=vec3(1.0,0.86,0.62);uniform vec3 c2=vec3(1.0,0.52,0.14);uniform vec3 c3=vec3(0.75,0.10,0.02);
varying vec2 v;varying float vf;varying float vi;
vec3 lis(int o,float k){float t=clamp(k,0.0,57.0)/3.0;int i=int(t);float u=t-float(i),u2=u*u,u3=u2*u;vec3 A=h[o+max(0,i-1)],B=h[o+min(19,i)],C=h[o+min(19,i+1)],D=h[o+min(19,i+2)];return A*(-0.5*u3+u2-0.5*u)+B*(1.5*u3-2.5*u2+1.0)+C*(-1.5*u3+2.0*u2+0.5*u)+D*(0.5*u3-0.5*u2);}
void vertex(){int i=int(VERTEX.z+0.5),o=i*20;float k=VERTEX.y,y=k/57.0;v=vec2(VERTEX.x,y);vf=f[i];vi=float(i);vec3 p=(VIEW_MATRIX*vec4(lis(o,k),1.0)).xyz,s=(VIEW_MATRIX*vec4(lis(o,k+1.0)-lis(o,k-1.0),0.0)).xyz;float l=length(s.xy);vec2 d=l>1e-5?s.xy/l:vec2(1.0,0.0);
	p.xy+=vec2(-d.y,d.x)*VERTEX.x*la*(0.052+0.060*y)*pow(max(1.0-y,0.0),0.35);POSITION=vf>0.01?PROJECTION_MATRIX*vec4(p,1.0):vec4(2.0,2.0,2.0,1.0);}
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),q=fract(p);q=q*q*(3.0-2.0*q);return mix(mix(h21(i),h21(i+vec2(1,0)),q.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),q.x),q.y);}
float fb2(vec2 p){return n2(p)*0.5+n2(p*2.1+7.0)*0.27+n2(p*4.3+3.0)*0.23;}
void fragment(){float b=1.0-abs(v.x),y=v.y;vec2 q=vec2(v.x*1.3+vi*7.0,y*9.0-TIME*5.0);float n=fb2(q),m=fb2(q*vec2(2.6,0.8)+n*2.0+3.0);float fil=smoothstep(0.10,0.0,abs(m-0.48+v.x*0.10))*b,corps=smoothstep(0.15+y*0.55,0.75+y*0.35,b*0.75+n*0.55),coeur=pow(b,18.0)*smoothstep(0.42,0.0,y);
	vec3 c=c1*coeur*3.2+mix(c2,c3,smoothstep(0.05,0.7,y))*(corps*0.85+fil*1.5*(1.0-y));float l=pow(max(1.0-y,0.0),1.35)*vf;ALBEDO=(c*l*l)*expo;}

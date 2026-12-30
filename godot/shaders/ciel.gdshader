shader_type sky;
uniform sampler2D br : repeat_enable,filter_linear_mipmap;
uniform vec3 dirs=vec3(0,1,0);uniform vec3 so=vec3(4.2,2.25,.98);uniform vec3 ze=vec3(.13,.2,.4);uniform vec3 ho=vec3(.85,.52,.28);uniform vec3 ai=vec3(.52,.37,.27);uniform vec3 lu=vec3(2.0,.95,.34);uniform vec3 cl=vec3(1.35,.72,.40);uniform vec3 om=vec3(.40,.33,.46);uniform float nc=.44;
float fb(vec2 p){return texture(br,p*0.11).r*0.55+texture(br,p*0.31+0.3).g*0.30+texture(br,p*0.9).b*0.15;}
float dens(vec2 p){return smoothstep(1.0-nc,1.0-nc+0.26,fb(p)+0.06);}
void sky(){
	vec3 n=EYEDIR;float h=max(n.y,0.0),mu=dot(n,dirs),m=max(mu,0.0);vec3 c=mix(ho,ze,1.0-exp(-h*3.4));c=mix(c,ai+lu*pow(m,6.0)*0.15,exp(-h*11.0)*0.75);c+=lu*(pow(m,5.0)*0.10+pow(m,28.0)*0.22+pow(m,220.0)*0.55);
	if(!AT_CUBEMAP_PASS)c+=so*smoothstep(0.99965,0.99985,mu)*9.0;
	if(n.y>0.004){vec2 p=n.xz/(n.y+0.10);float hz=smoothstep(0.0,0.16,n.y);vec2 q=p*0.55+TIME*vec2(0.0045,0.0016);q+=(vec2(texture(br,q*0.21).r,texture(br,q*0.21+0.4).r)-0.5)*0.22;float a=dens(q);
		if(a>0.003){vec2 L=normalize(dirs.xz+1e-4)*0.16;float b=dens(q+L),e=clamp(1.0-b*0.75-a*0.18,0.0,1.0);vec3 k=mix(om,cl,e)+lu*pow(m,14.0)*(1.0-a)*1.1+so*0.05*pow(m,60.0)*(1.0-a*0.7);c=mix(c,k,a*hz*0.94);}
		float ci=smoothstep(0.48,0.75,fb(p*vec2(0.35,1.3)*0.8+TIME*0.002))*0.30*(1.0-nc);c=mix(c,cl*0.85+lu*0.1,ci*hz);}
	else c=mix(c,AT_CUBEMAP_PASS?vec3(0.16,0.15,0.07):ai,smoothstep(0.0,-0.02,n.y));
	COLOR=c*0.55;
}

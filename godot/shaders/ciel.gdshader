shader_type sky;
uniform sampler2D br : repeat_enable,filter_linear_mipmap;
uniform vec3 dirs=vec3(0,1,0);uniform vec3 so=vec3(4.2,2.25,.98);uniform vec3 ze=vec3(.13,.2,.4);uniform vec3 ho=vec3(.85,.52,.28);uniform vec3 ai=vec3(.52,.37,.27);uniform vec3 lu=vec3(2.0,.95,.34);uniform vec3 cl=vec3(0.85,.72,.40);uniform vec3 om=vec3(.40,.33,.46);uniform vec3 sol=vec3(.1);uniform float nc=.44;uniform float lune=0.0;uniform float amp=1.0; // la nuit, dix bits ne gardent pas le noir : la voute est remontee
// le temps vient d'une variable globale : avec temps_ciel, le moteur recalculerait toute l'ambiance a chaque image
global uniform float temps_ciel;
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
// somme de cinq bruits, calculee d avance : une lecture
float fb(vec2 p){return texture(br,p/32.0).r;}
float dens(vec2 p){return smoothstep(1.0-nc,1.0-nc+0.30,fb(p)+0.10);}
void sky(){
	vec3 n=EYEDIR;float h=max(n.y,0.0),mu=dot(n,dirs),m=max(mu,0.0);vec3 c=mix(ho,ze,1.0-exp(-h*3.4));c=mix(c,ai+lu*pow(m,6.0)*0.15,exp(-h*11.0)*0.75);c+=lu*(pow(m,5.0)*0.10+pow(m,28.0)*0.22+pow(m,220.0)*0.55)*(1.0-lune*0.6);
	if(!AT_CUBEMAP_PASS){
		if(lune<0.5)c+=so*smoothstep(0.99965,0.99985,mu)*9.0;
		else{
			vec2 q=n.xz/(1.0+max(n.y,0.0))*160.0,i=floor(q),f=fract(q)-0.5;float s=h21(i);vec2 o=vec2(h21(i+7.0),h21(i+13.0))-0.5;c+=vec3(0.75,0.85,1.0)*step(0.955,s)*smoothstep(0.11,0.0,length(f-o*0.7))*(0.05+0.35*fract(s*91.0))*smoothstep(0.02,0.25,n.y)*(0.7+0.3*sin(temps_ciel*3.0+s*400.0));
			vec3 x=normalize(cross(vec3(0.0,1.0,0.0),dirs)),y=cross(dirs,x);vec2 l=vec2(dot(n,x),dot(n,y))/0.030;float r=length(l);if(mu>0.0)c=mix(c,vec3(0.85,1.42,1.5)*(0.55+0.55*fb(l*1.6+4.0))*(0.8+0.2*sqrt(max(0.0,1.0-r*r))),smoothstep(1.0,0.96,r));
		}
	}
	if(n.y>0.004){vec2 p=n.xz/(n.y+0.10);float hz=smoothstep(0.0,0.16,n.y);vec2 q=p*0.55+temps_ciel*vec2(0.0045,0.0016);q+=vec2(fb(q*1.7+3.0),fb(q*1.7+11.0))*0.5;float a=dens(q);
		if(a>0.003){vec2 L=normalize(dirs.xz+1e-4)*0.16;float b=dens(q+L),e=clamp(1.0-b*0.75-a*0.18,0.0,1.0);vec3 k=mix(om,cl,e)+lu*pow(m,14.0)*(1.0-a)*1.1+so*0.05*pow(m,60.0)*(1.0-a*0.7);c=mix(c,k,a*hz*0.94);}
		float ci=smoothstep(0.45,0.85,fb(p*vec2(0.35,1.3)*0.8+temps_ciel*0.002+21.0))*0.30*(1.0-nc);c=mix(c,cl*0.85+lu*0.1,ci*hz);}
	else c=mix(c,AT_CUBEMAP_PASS?sol:ai,smoothstep(0.0,-0.02,n.y));
	COLOR=AT_CUBEMAP_PASS?c*vec3(0.95,0.96,0.98)*amp:c;
}

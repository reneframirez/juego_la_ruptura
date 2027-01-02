shader_type spatial;
// 0.9: mismas casas y murales, ahora con sol y rebotes horneados (CUSTOM0), relieve en la calamina y vidrios que reflejan el cielo.
render_mode unshaded,cull_back,shadows_disabled;
uniform sampler2D adoquin : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D calle : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D agua : repeat_enable,filter_linear_mipmap;
uniform sampler2D escalera : repeat_disable,filter_linear_mipmap;
uniform sampler2D hormigon : repeat_enable,filter_linear_mipmap;
uniform sampler2D ventana : repeat_disable,filter_linear_mipmap;
uniform sampler2D luz : repeat_disable,filter_linear;
uniform sampler2D cielo : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2DArray relieve : repeat_enable,filter_linear_mipmap;
uniform vec3 sol=vec3(.601,.669,-.437);
uniform vec3 color_sol=vec3(2.1,1.806,1.386);
uniform float exposicion=1.05;
// R calamina, G tabla pintada, B estuco, A pintura perdida
uniform sampler2D pared : repeat_enable,filter_linear_mipmap;
uniform sampler2D pintura : source_color,repeat_disable,filter_linear_mipmap;
uniform bool detail=true;
uniform bool simple=false;
uniform vec4 apagones299=vec4(0.);
varying vec3 world;
varying vec3 tinte;
varying flat int tipo;
varying flat float azar;
varying flat float azar2;
varying flat vec3 eje;
varying vec2 carta;
varying vec3 lugar;
vec3 mira_cielo(vec3 R,float lod){return textureLod(cielo,vec2(.5+atan(R.x,-R.z)*.15915494,clamp(.9-abs(R.y)*.869565,.02,.88)),lod).rgb;}
void vertex(){
	world=VERTEX;
	tinte=COLOR.rgb*COLOR.rgb;
	carta=CUSTOM0.xy;
	int t=int(UV2.x+.5);
	int grupo=t/20;
	tipo=t-grupo*20;
	eje=NORMAL;
	azar=fract(dot(floor(COLOR.rgb*47.),vec3(.1731,.4137,.7319)));
	azar2=fract(sin(dot(floor(world*.8),vec3(12.98,78.23,37.71)))*4375.5);
	if(grupo==1||grupo==2){
		// Carros del ascensor: suben y bajan cruzandose, con pausa en cada estacion
		float f=abs(fract(TIME/44.)*2.-1.);
		float s=smoothstep(.14,.86,f);
		VERTEX+=(grupo==1?s:-s)*vec3(0.,-10.3,12.68);
	}else if(grupo==3)VERTEX.y+=.13*sin(TIME*1.1+world.x*.21)+.05*sin(TIME*1.9+world.z);
	else if(grupo==4)VERTEX.z+=UV2.y*(.12*sin(TIME*1.7+world.x*.8)+.05*sin(TIME*3.1+world.x*2.));
	lugar=VERTEX;
}
void fragment(){
	vec3 V=normalize(CAMERA_POSITION_WORLD-lugar);
	vec3 brillo_extra=vec3(0.);
	vec4 L=texture(luz,carta);L*=L;
	vec3 m_n=eje;float capa_r=-1.;vec2 uv_r=vec2(0.);
	bool propia=false;
	vec3 c=tinte;
	vec3 n=abs(eje);
	vec2 muro=vec2(n.x>n.z?world.z:world.x,-world.y);
	if(tipo==1||tipo==8){
		vec3 base=tipo==1?texture(adoquin,world.xz*.31).rgb*vec3(1.34,1.42,1.52):texture(calle,world.xz*.19).rgb*vec3(1.75,1.8,1.86);
		float mancha=simple?.6:texture(hormigon,world.xz*.043).r;
		c=mix(c,vec3(dot(c,vec3(.33))),.7)*base*(.62+.72*mancha)*.62;
		if(!simple){float hu=smoothstep(.60,.78,texture(hormigon,world.xz*.021+.3).r);c*=1.-.35*hu;brillo_extra=mira_cielo(reflect(-V,vec3(0.,1.,0.)),2.5)*hu*(.04+.6*pow(clamp(1.-V.y,0.,1.),5.));}
	}else if(tipo==2){
		vec2 a1=world.xz*.045+vec2(TIME*.011,TIME*.006);
		vec2 a2=world.xz*.019-vec2(TIME*.004,TIME*.009);
		float w1=texture(agua,a1).g;float w2=simple?w1:texture(agua,a2).g;
		float lejos=1./(1.+distance(CAMERA_POSITION_WORLD,lugar)*.014);
		vec3 nor=normalize(vec3((w1-.42)*.55*lejos,1.,(w2-.42)*.55*lejos));
		vec3 R=reflect(-V,nor);
		float fres=.03+.97*pow(clamp(1.-dot(nor,V),0.,1.),5.);
		float ola=w1*.55+w2*.75;
		c=mix(vec3(.010,.052,.066),vec3(.024,.115,.125),clamp(ola*2.1-.42,0.,1.));
		vec3 e=mira_cielo(R,1.5);
		c=mix(c,e*e*.95,clamp(fres*1.2,0.,.9));
		c+=color_sol*pow(max(0.,dot(normalize(V+sol),nor)),260.)*1.8;
		c+=vec3(.25)*smoothstep(.60,.72,ola)*lejos;
		propia=true;
	}else if(tipo==11){c=tinte*1.5;propia=true;}
	else if(tipo==4)c*=texture(escalera,UV).rgb*1.12*(.6+.75*texture(hormigon,world.xz*.21).r);
	else if(tipo==5){
		vec4 d=texture(pared,muro*.27);
		float m=simple?.6:texture(hormigon,muro*vec2(.047,.036)).r;
		c*=texture(hormigon,UV).rgb*1.62*(.62+.86*d.b)*(.62+.98*m);
		c=mix(c,vec3(.10,.125,.055),(1.-n.y)*smoothstep(.62,.84,m+.16*d.b)*.5);
	}else if(tipo==6){
		float k=abs(world.x)<51.?floor((world.x+60.)/30.):mod(floor((world.z+20.)/16.)+(world.x>0.?1.:0.),4.);
		vec2 q=vec2(.004)+clamp(UV,0.,1.)*vec2(.492,.304);
		c=texture(pintura,q+vec2(mod(k,2.)*.5,floor(k*.5)*.3125)).rgb*1.12*(.72+.5*texture(hormigon,muro*.09).r);
	}else if(tipo==7){
		vec3 v=texture(ventana,UV).rgb;
		float vidrio=smoothstep(.06,.14,v.b-v.r);
		vec3 R=reflect(-V,normalize(eje+vec3(azar2-.5,.3*azar-.15,azar-.5)*.05));
		vec3 cie=mira_cielo(R,1.);
		vec3 dentro=azar2<.16?vec3(.30,.17,.06):(azar2<.45?vec3(.10,.095,.085):vec3(.030,.035,.044));
		float f=.16+.84*pow(1.-clamp(dot(V,eje),0.,1.),5.);
		c=c*v*(.7+.45*texture(pared,muro*.5).b)*(1.-vidrio)+dentro*vidrio;
		brillo_extra=cie*cie*f*1.5*vidrio*(.62+.38*clamp(dot(L.rgb,vec3(1.2)),0.,1.));
	}
	else if(tipo==10){
		vec4 t=texture(pintura,UV);
		//CALADO
		c*=t.rgb;
	}else{
		// Fachadas y calamina: pintura gastada por la sal y la lluvia
		bool techo=n.y>.42;
		vec4 d=tipo==3&&!techo?texture(pared,UV*1.25):texture(pared,(techo?(n.x>n.z?world.zx:world.xz):muro)*.40);
		float m=tipo==3||techo||azar<.40?d.r:(azar<.72?d.g:d.b);
		float grande=simple?.6:texture(hormigon,(techo?world.xz*.05:muro*vec2(.17,.034))).r;
		float g=dot(c,vec3(.3,.5,.2));
		float color=smoothstep(.05,.22,max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b)));
		c=mix(vec3(g),c,.84)*(.50+1.12*m)*(techo?1.18:1.)*(.52+.86*grande);
		float gasto=clamp(d.a*1.15+(grande-.60)*1.7,0.,1.)*color;
		capa_r=(tipo==3||techo||azar<.40)?9.:11.;uv_r=(techo?(n.x>n.z?world.zx:world.xz):muro)*.40;
		vec3 debajo=tipo==3||techo||azar<.40?vec3(.13,.058,.030)*(.6+.8*m):vec3(.22,.20,.17)*(.5+m);
		c=mix(c,debajo,gasto*(tipo==3?.82:.62));
	}
	if(!propia){
		float s_=L.a;vec3 ind=L.rgb*4.;
		ind+=vec3(.24,.262,.30)*exp(-4.*dot(ind,vec3(.33)));
		if(capa_r>=0.&&!simple){
			vec4 r=texture(relieve,vec3(uv_r,capa_r));vec2 d=r.xy*2.-1.;
			vec3 T=n.y>.7?vec3(1.,0.,0.):(n.x>n.z?vec3(0.,0.,1.):vec3(1.,0.,0.));vec3 U=n.y>.7?vec3(0.,0.,-1.):vec3(0.,1.,0.);
			vec3 m2=normalize(eje+T*d.x*1.1+U*d.y*.8);
			s_*=clamp(dot(m2,sol)/max(dot(eje,sol),.14),0.,1.9);
			ind*=clamp(1.+dot(m2-eje,vec3(.3,.9,-.3))*.9,.4,1.6);
		}
		c=max(c,vec3(.022,.024,.028));
		c=c*(ind+color_sol*s_)+brillo_extra;
	}
	c*=exposicion;
	float l_=max(c.r,max(c.g,c.b));
	if(l_>.5)c*=(.5+.46*(1.-exp((.5-l_)*1.7)))/l_;
	if(apagones299.z+apagones299.w>0.0){
		vec2 delta=world.zz-apagones299.xy;
		vec2 a=(1.-smoothstep(vec2(164.),vec2(430.),delta*delta+vec2(world.x*world.x)))*apagones299.zw;
		c*=mix(vec3(1.),vec3(.24,.34,.52),max(a.x,a.y));
	}
	c=mix(vec3(dot(c,vec3(.35,.5,.15))),c,.84);
	// El contraste final aplasta a negro puro todo lo que baja de .05: una pared a la sombra parecia una pantalla apagada
	ALBEDO=sqrt(c*c+vec3(.0100,.0108,.0128));
}

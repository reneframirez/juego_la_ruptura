shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D adoquin : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D calle : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D agua : repeat_enable,filter_linear_mipmap;
uniform sampler2D escalera : repeat_disable,filter_linear_mipmap;
uniform sampler2D hormigon : repeat_enable,filter_linear_mipmap;
uniform sampler2D ventana : repeat_disable,filter_linear_mipmap;
uniform sampler2D sombra : repeat_disable,filter_linear;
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
void vertex(){
	world=VERTEX;
	tinte=COLOR.rgb;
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
}
void fragment(){
	vec3 c=tinte;
	vec3 n=abs(eje);
	vec2 muro=vec2(n.x>n.z?world.z:world.x,-world.y);
	if(tipo==1||tipo==8){
		vec3 base=tipo==1?texture(adoquin,world.xz*.31).rgb*vec3(1.34,1.42,1.52):texture(calle,world.xz*.19).rgb*vec3(1.75,1.8,1.86);
		float oc=texture(sombra,(world.xz+vec2(64.,48.))/vec2(128.,96.)).r;
		float mancha=texture(hormigon,world.xz*.043).r;
		c=mix(c,vec3(dot(c,vec3(.33))),.7)*base*mix(vec3(.40,.51,.66),vec3(1.16,1.05,.92),oc)*(.62+.72*mancha);
	}else if(tipo==2){
		vec2 a1=world.xz*.045+vec2(TIME*.011,TIME*.006);
		vec2 a2=world.xz*.019-vec2(TIME*.004,TIME*.009);
		float w1=texture(agua,a1).g;float w2=texture(agua,a2).g;
		vec3 nor=normalize(vec3((w1-.42)*1.5,1.,(w2-.42)*1.5));
		vec3 ver=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
		float fres=pow(clamp(1.-dot(nor,ver),0.,1.),3.);
		float ola=w1*.55+w2*.75;
		c=mix(vec3(.018,.125,.165),vec3(.06,.33,.37),clamp(ola*2.1-.42,0.,1.));
		c=mix(c,vec3(.46,.60,.68),fres*.72);
		vec3 sol=normalize(vec3(.601,.669,-.437));
		float brillo=max(0.,dot(reflect(-ver,nor),vec3(-sol.x,sol.y,-sol.z)));
		c+=vec3(1.,.86,.6)*(pow(brillo,60.)*.9+pow(brillo,12.)*.10);
		c+=vec3(.5)*smoothstep(.60,.70,ola);
	}else if(tipo==4)c*=texture(escalera,UV).rgb*1.12*(.6+.75*texture(hormigon,world.xz*.21).r);
	else if(tipo==5){
		vec4 d=texture(pared,muro*.27);
		float m=texture(hormigon,muro*vec2(.047,.036)).r;
		float chorreo=texture(hormigon,vec2(muro.x*.37,muro.y*.03)).r;
		c*=texture(hormigon,UV).rgb*1.62*(.62+.86*d.b)*(.72+.62*m)*(.74+.5*chorreo);
		c=mix(c,vec3(.10,.125,.055),(1.-n.y)*smoothstep(.62,.84,m+.16*d.b)*.5);
	}else if(tipo==6){
		float k=abs(world.x)<51.?floor((world.x+60.)/30.):mod(floor((world.z+20.)/16.)+(world.x>0.?1.:0.),4.);
		vec2 q=vec2(.004)+clamp(UV,0.,1.)*vec2(.492,.304);
		c=texture(pintura,q+vec2(mod(k,2.)*.5,floor(k*.5)*.3125)).rgb*1.12*(.72+.5*texture(hormigon,muro*.09).r);
	}else if(tipo==7){
		vec3 v=texture(ventana,UV).rgb;
		float vidrio=smoothstep(.06,.14,v.b-v.r);
		vec3 ver=(INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz;
		float alto=clamp(.5-.8*ver.y+.25*UV.y,0.,1.);
		vec3 cielo=mix(vec3(.36,.44,.48),vec3(.10,.22,.36),alto);
		vec3 dentro=azar2<.16?vec3(.72,.44,.17):(azar2<.45?vec3(.38,.36,.32):vec3(.025,.032,.04));
		float f=pow(1.-abs(dot(ver,eje)),2.);
		c=mix(c*v*(.7+.45*texture(pared,muro*.5).b),mix(dentro,cielo,.5+.45*f),vidrio);
	}else if(tipo==9)c*=mix(vec3(.54,.61,.7),vec3(1.),texture(sombra,(world.xz+vec2(64.,48.))/vec2(128.,96.)).r);
	else if(tipo==10){
		vec4 t=texture(pintura,UV);
		if(t.a<.45)discard;
		c*=t.rgb;
	}else{
		// Fachadas y calamina: pintura gastada por la sal y la lluvia
		bool techo=n.y>.42;
		vec4 d=tipo==3&&!techo?texture(pared,UV*1.25):texture(pared,(techo?(n.x>n.z?world.zx:world.xz):muro)*.40);
		float m=tipo==3||techo||azar<.40?d.r:(azar<.72?d.g:d.b);
		float grande=texture(hormigon,(techo?world.xz:muro)*vec2(.061,.043)).r;
		float chorreo=texture(hormigon,vec2((techo?world.x:muro.x)*.43,world.y*.025)).r;
		float g=dot(c,vec3(.3,.5,.2));
		float color=smoothstep(.05,.22,max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b)));
		c=mix(vec3(g),c,.84)*(.50+1.12*m)*(techo?1.18:1.)*(.62+.74*grande)*(.74+.44*chorreo);
		float gasto=clamp(d.a*1.15+(grande-.60)*1.7,0.,1.)*color;
		vec3 debajo=tipo==3||techo||azar<.40?vec3(.23,.105,.055)*(.6+.8*m):vec3(.36,.33,.28)*(.5+m);
		c=mix(c,debajo,gasto*(tipo==3?.82:.62));
	}
	if(apagones299.z+apagones299.w>0.0){
		vec2 delta=world.zz-apagones299.xy;
		vec2 a=(1.-smoothstep(vec2(164.),vec2(430.),delta*delta+vec2(world.x*world.x)))*apagones299.zw;
		c*=mix(vec3(1.),vec3(.24,.34,.52),max(a.x,a.y));
	}
	ALBEDO=c;
}

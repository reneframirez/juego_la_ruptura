shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D adoquin : repeat_enable,filter_linear_mipmap;
uniform sampler2D agua : repeat_enable,filter_linear_mipmap;
uniform sampler2D calamina_celeste : repeat_enable,filter_linear_mipmap;
uniform sampler2D escalera : repeat_disable,filter_linear_mipmap;
uniform sampler2D hormigon : repeat_enable,filter_linear_mipmap;
uniform sampler2D mural : repeat_disable,filter_linear_mipmap;
uniform sampler2D ventana : repeat_disable,filter_linear_mipmap;
uniform sampler2D sombra : repeat_disable,filter_linear;
uniform bool detail=true;
uniform bool simple=false;
uniform vec4 apagones299=vec4(0.);
varying vec3 world;
varying vec3 tinte;
varying flat int tipo;
void vertex(){
	world=VERTEX;
	tinte=COLOR.rgb;
	tipo=int(UV2.x+.5);
}
void fragment(){
	vec3 c=tinte;
	if(tipo==1||tipo==8){
		vec3 base=texture(adoquin,UV).rgb;
		if(tipo==8) base=texture(hormigon,UV).rgb*.86;
		float oc=texture(sombra,(world.xz+vec2(64.,48.))/vec2(128.,96.)).r;
		c*=mix(base,vec3(.5),.33)*1.53*mix(vec3(.425,.54,.69),vec3(1.05,1.0,.94),oc);
		if(detail)c*=.87+.24*texture(hormigon,world.xz*.043).r;
	}else if(tipo==2){
		float n=texture(agua,UV).g;
		float fres=pow(clamp(1.-abs(dot((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,VIEW)),0.,1.),3.);
		c=mix(vec3(.024,.33,.44),vec3(.16,.69,.76),clamp(n*2.-.25,0.,1.));
		c=mix(c,vec3(.48,.72,.83),fres*.68);
		if(detail)c+=vec3(.45,.42,.33)*smoothstep(.56,.67,n);
	}else if(tipo==3){
		vec3 chapa=texture(calamina_celeste,UV).rgb;
		c*=.52+chapa.g*.88;
		c=mix(c,vec3(.46,.22,.14),smoothstep(.07,.38,chapa.r-chapa.b)*.58);
	}else if(tipo==4)c*=texture(escalera,UV).rgb*1.22;
	else if(tipo==5)c*=texture(hormigon,UV).rgb*1.52;
	else if(tipo==6)c*=texture(mural,UV).rgb*1.22;
	else if(tipo==7)c*=texture(ventana,UV).rgb;
	else if(tipo==9)c*=mix(vec3(.54,.61,.7),vec3(1.),texture(sombra,(world.xz+vec2(64.,48.))/vec2(128.,96.)).r);
	if(apagones299.z+apagones299.w>0.0){
		vec2 delta=world.zz-apagones299.xy;
		vec2 a=(1.-smoothstep(vec2(164.),vec2(430.),delta*delta+vec2(world.x*world.x)))*apagones299.zw;
		c*=mix(vec3(1.),vec3(.24,.34,.52),max(a.x,a.y));
	}
	ALBEDO=c;
}

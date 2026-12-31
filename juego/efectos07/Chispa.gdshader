shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_premul_alpha,shadows_disabled,fog_disabled;
// La grafica anima cada particula. INSTANCE_CUSTOM: inicio, duracion, celda, giro. COLOR: tinte, a=brillo
uniform sampler2D atlas:source_color,filter_linear_mipmap,repeat_disable;
uniform float ahora=0.;
varying float vida;
varying float brillo;
varying vec2 uv;
void vertex(){
	float t=mod(ahora-INSTANCE_CUSTOM.x+8.,8.)/max(.001,INSTANCE_CUSTOM.y);
	vida=t;
	int c=int(INSTANCE_CUSTOM.z+.5);
	uv=(vec2(float(c%2),float(c/2))+vec2(.01)+UV*.98)*.5;
	brillo=c==0||c==2?0.:1.;
	vec3 centro=MODEL_MATRIX[3].xyz;
	vec3 vel=MODEL_MATRIX[1].xyz;
	float tam=length(MODEL_MATRIX[0].xyz);
	float seg=clamp(t,0.,1.)*INSTANCE_CUSTOM.y;
	centro+=vel*seg*(1.-.35*clamp(t,0.,1.));
	float crece=brillo>.5?mix(.45,1.,sqrt(clamp(t,0.,1.))):1.+.25*t;
	float g=INSTANCE_CUSTOM.w+(brillo>.5?seg*.9:0.);
	vec2 q=mat2(vec2(cos(g),sin(g)),vec2(-sin(g),cos(g)))*(VERTEX.xy)*tam*crece;
	vec3 p=(VIEW_MATRIX*vec4(centro,1.)).xyz;
	// Cerca de la camara se desvanece para no tapar la vista
	brillo+=2.*(1.-smoothstep(.25,1.1,-p.z))*step(.5,brillo);
	if(t<0.||t>=1.)q=vec2(0.);
	p.xy+=q;
	POSITION=PROJECTION_MATRIX*vec4(p,1.);
}
void fragment(){
	vec4 t=texture(atlas,uv);
	bool humo=brillo>.5;
	float f=humo?pow(max(0.,1.-vida),1.4)*(1.-clamp((brillo-1.)*.5,0.,1.)):1.-vida*vida;
	float a=t.a*f*COLOR.a;
	ALBEDO=t.rgb*COLOR.rgb*a*(humo?1.:1.6);
	ALPHA=humo?a:0.;
}

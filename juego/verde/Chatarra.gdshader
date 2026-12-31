shader_type spatial;
render_mode cull_disabled;
// Carrocerias. COLOR.a: 1 pintura, .8 vidrio, .6 goma, .4 metal, .2 luz
uniform sampler2D oxido:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D hiedra:source_color,repeat_enable,filter_linear_mipmap;
uniform float abandono=1.;
varying vec3 p;
varying vec3 n;
varying float fase;
void vertex(){
 p=VERTEX;n=NORMAL;
 fase=fract(dot(MODEL_MATRIX[3].xz,vec2(.137,.311)));
}
void fragment(){
 float c=COLOR.a;
 vec3 w=abs(n);
 vec2 q=w.y>.6?p.xz:(w.x>w.z?p.zy:p.xy);
 vec3 ox=texture(oxido,q*.36+fase).rgb;
 float mancha=texture(oxido,q*.11+fase*3.).r;
 float herrumbre=smoothstep(.12,.5,(ox.r-ox.b)*1.3+(.62-p.y)*.35+(mancha-.6)*.5);
 vec3 col=COLOR.rgb;
 float r=.62;
 if(c>.9){
  vec3 sucio=mix(col,vec3(.33,.31,.27),.42*abandono)*(.62+.5*ox.g);
  col=mix(sucio,vec3(.27,.125,.062)*(.65+ox.r*.75),herrumbre*mix(.3,.95,abandono));
  r=mix(.42,.95,max(herrumbre,abandono*.6));
 }else if(c>.7){
  float f=pow(1.-abs(dot(VIEW,NORMAL)),2.5);
  col=mix(vec3(.035,.05,.05),vec3(.42,.49,.47),.12+.55*f+.2*abandono*ox.g);r=.25+.4*abandono;
 }else if(c>.5){col=vec3(.055,.052,.05)*(.7+ox.g);r=.95;}
 else if(c>.3){col=mix(col,vec3(.23,.12,.07),herrumbre*(.35+.6*abandono))*(.6+.5*ox.g);}
 else col*=mix(1.15,.42,abandono);
 if(abandono>.5){
  vec4 h=texture(hiedra,q*.62+fase*2.);
  float cubre=.44*smoothstep(.25,.9,n.y)+.9*(mancha-.52)+.34*(1.-smoothstep(.0,.45,p.y))-.09+.3*(fase-.5);
  float m=smoothstep(-.02,.05,cubre-(1.-h.a)*.42);
  col=mix(col*(1.-.45*smoothstep(-.12,.02,cubre-(1.-h.a)*.3)),h.rgb*(.58+.24*max(n.y,0.)),m);r=mix(r,1.,m);
 }
 ALBEDO=col*mix(.5,1.,smoothstep(.0,.55,p.y));
 ROUGHNESS=r;SPECULAR=.35;
}

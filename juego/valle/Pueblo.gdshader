shader_type spatial;
render_mode cull_disabled;
uniform sampler2D oak:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D iron:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D plaster:source_color,repeat_enable,filter_linear_mipmap;
uniform bool rapido=false;
uniform float verde=0.;
uniform sampler2D hiedra:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D manto:filter_linear_mipmap,repeat_enable;
// Hiedra que sube desde el suelo, manchas sueltas y musgo en los techos
vec4 trepadora(vec2 plano,float alto,float techo){
 vec4 h=texture(hiedra,plano*.43);
 vec2 n=texture(manto,plano*vec2(.021,.013)+.37).rb;
 float masa=(n.x-.5)*2.1+(n.y-.5)*.9;
 float cubre=masa+.33-.115*alto+.5*techo+.3*exp(-alto*1.6);
 float m=smoothstep(-.03,.06,cubre*verde-(1.-h.a)*.5-.5*(1.-verde));
 float sombra=smoothstep(-.34,.0,cubre*verde-(1.-h.a)*.5-.5*(1.-verde))*verde;
 return vec4(h.rgb*mix(vec3(.74,.86,.62),vec3(1.05,1.0,.66),n.y),m+min(.0,sombra));
}
varying vec2 uv;
varying float techo;
varying vec3 dye;
void vertex(){
 vec3 n=abs(NORMAL);
 techo=max(0.,NORMAL.y);
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 uv=(n.y>.7?p.xz:(n.x>.68?p.zy:p.xy))*vec2(.31,-.31);
 dye=sqrt(max(COLOR.rgb,vec3(.012)));
}
void fragment(){
 float c=COLOR.a;
 vec3 base=dye;
 if(c>.89){EMISSION=base*1.7;}
 else if(c>.67){base*=.34+2.14*texture(iron,uv*.5).rgb;}
 else if(c>.4){base*=.31+texture(plaster,uv*.87).rgb;}
 else if(c>.26){base*=.37+texture(oak,uv*vec2(1.87,.48)).rgb*2.7;}
 float wear=texture(plaster,uv*vec2(.35,.12)).r;
 float grains=rapido?wear:texture(oak,uv*.57).g;
 float damp=1.-smoothstep(.0,1.52,(INV_VIEW_MATRIX*vec4(VERTEX,1.)).y);
 if(c<.89){
  float stain=smoothstep(.42,.67,.74*wear+.27*grains+.29*damp);
  base=mix(base,base*vec3(.52,.47,.41),stain*.73);
  if(c>.67)base=mix(base,vec3(.31,.132,.089),.44*stain);
  base*=1.-.43*damp;
 }
 ROUGHNESS=c>.67?.55:.88;
 if(verde>0. && c<.89){
  vec4 h=trepadora(uv*vec2(3.2258,-3.2258),max(0.,(INV_VIEW_MATRIX*vec4(VERTEX,1.)).y),techo);
  base=mix(base,h.rgb*.95,h.a);ROUGHNESS=mix(ROUGHNESS,1.,h.a);
 }
 ALBEDO=mix(vec3(dot(base,vec3(.3,.55,.15))),base,.80)*.95;
}

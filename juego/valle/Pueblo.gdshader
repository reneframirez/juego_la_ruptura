shader_type spatial;
render_mode cull_disabled;
uniform sampler2D oak:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D iron:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D plaster:source_color,repeat_enable,filter_linear_mipmap;
uniform bool rapido=false;
varying vec2 uv;
varying vec3 dye;
void vertex(){
 vec3 n=abs(NORMAL);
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
 ALBEDO=base;
 ROUGHNESS=c>.67?.55:.88;
}

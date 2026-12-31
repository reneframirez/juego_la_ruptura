shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
uniform sampler2D estuco:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D madera:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D ladrillo:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D manchas:filter_linear_mipmap,repeat_enable;
uniform float night=0.0;
uniform float mojado=0.0;
uniform float nieve=0.0;
uniform sampler2D patina:repeat_enable,filter_linear_mipmap;
uniform bool corto=false;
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
varying vec3 lugar;
varying vec3 eje;
varying vec2 plano;
varying vec3 tono;
varying float clase;
void vertex(){
 lugar=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 eje=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 n=abs(eje);
 plano=n.y>.68?lugar.xz:(n.z>n.x?lugar.xy:lugar.zy);
 plano.y=-plano.y;
 clase=COLOR.a;
 tono=sqrt(max(vec3(.005),COLOR.rgb));
 if(clase>.886 && clase<.963){
  VERTEX.z+=.103*sin(lugar.x*3.82+lugar.y*1.3-TIME*2.22)+.078*cos(lugar.x+lugar.y*2.6-TIME*1.92);
  VERTEX.x+=.056*sin(lugar.z*5.5+lugar.y*3.+TIME*2.);
 }
 if(clase>.61 && clase<.68){
  VERTEX.x+=.083*sin(TIME*9.+lugar.z+lugar.y*14.);
  VERTEX.y+=.17*sin(TIME*7.+lugar.x+lugar.y*13.);
 }
}
void fragment(){
 vec3 v=tono;
 float y=max(0.,lugar.y);
 vec2 uv=plano*.25;
 float c=clase;
 float metal=0.;
 float asp=.91;
 vec4 marcas=texture(patina,plano*vec2(.129,.117));
 float mancha=marcas.r;
 vec3 enlucido=texture(estuco,uv*.8).rgb;
 float luma=dot(enlucido,vec3(.33,.34,.33));
 float grime=mancha*.77+luma*.23;
 float age=smoothstep(.54,.701,grime+.23*(1.-smoothstep(.0,1.62,y)));
 float luz=0.;
 if(c>.963){
  luz=.64+.18*night;
 }else if(c>.885){
  v*=.66+enlucido*.57;
 }else if(c>.79 || (c>.16 && c<.24)){
  float fres=pow(1.-abs(dot(VIEW,NORMAL)),3.);
  float glow=c>.79?night:0.;
  v=mix(vec3(.086,.141,.159),vec3(.28,.405,.428),.27+.39*mancha+.23*fres);
  float sky=smoothstep(-.22,.42,(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).y);
  v+=vec3(.18,.22,.235)*sky*(1.-night);
  float blind=.69+.31*smoothstep(.1,.17,fract(plano.y*7.33));
  v=mix(v,tono*blind,glow);
  luz=glow*1.26;
  asp=.26;metal=.24;
 }else if(c>.68){
  float rust=smoothstep(.597,.71,grime);
  v=mix(tono*(.62+.85*luma),vec3(.42,.222,.129),rust*.69);
  metal=.43-.25*rust;asp=.47+.34*rust;
 }else if(c>.61){
  luz=1.5+.51*sin(TIME*9.2+lugar.x);
 }else if(c>.39){
  vec3 wall=vec3(1.);
  if(!corto || c>.54){
   vec3 masonry=texture(ladrillo,uv*.83).rgb;
   wall=.38+1.26*masonry;
  }
  vec3 base=v*(.46+1.03*enlucido);
  v=c>.54?v*wall:mix(base,vec3(.54,.394,.29)*wall,age*.87);
  if(!corto){
   float ch=marcas.g;
   float hilera=abs(fract(plano.y*3.7)-.5);
   float junta=abs(fract(plano.x*1.69+.5*mod(floor(plano.y*3.7),2.))-.5);
   float mortero=max(smoothstep(.432,.49,hilera),smoothstep(.47,.499,junta));
   v*=1.-age*(.16+.44*mortero)*(.78+ch*.29);
   v*=1.-.18*smoothstep(.45,.76,marcas.b)*(1.-smoothstep(.07,1.49,y));
   float flake=smoothstep(.6,.74,marcas.b+.29*age+.09*ch);
   v=mix(v,wall*vec3(.44,.304,.20),.59*flake);
   NORMAL_MAP=vec3(.5+.23*(marcas.b-.5),.5+.31*(ch-.5),1.);
   asp*=.79+.33*marcas.a;
   v*=1.-.36*smoothstep(.51,.745,ch)*smoothstep(.43,.58,mancha);
  }
 }else if(c>.25){
  float h=abs(fract(plano.y*4.6)-.5);
  v*=.32+1.84*texture(madera,uv*vec2(.64,3.45)).rgb;
  v*=1.-.37*smoothstep(.43,.49,h);
 }else{v*=.62+.66*enlucido;}
 if(verde>0. && !(c>.79 && c<.886) && c<.963){
  vec4 h=trepadora(plano,y,max(0.,eje.y));
  v=mix(v,h.rgb*.95,h.a);asp=mix(asp,1.,h.a);metal*=1.-h.a;luz*=1.-h.a;
 }
 float damp=mojado*(.57+.35*grime);
 float dust=1.-smoothstep(.01,.98,y);
 float frost=nieve*smoothstep(.56,.87,eje.y);
 float ao=mix(.55,1.,smoothstep(-.8,.18,eje.y))*(1.-.41*dust);
 ALBEDO=mix(v*ao*(1.+.09*(1.-dust))*(1.-damp*.24),vec3(.73,.79,.82),frost*.76);
 METALLIC=metal;
 ROUGHNESS=clamp(asp-damp*.48,.19,1.);
 EMISSION=v*(luz+.042);
}

shader_type spatial;
uniform sampler2D contact:filter_linear_mipmap,repeat_disable;

uniform sampler2D earth:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D moss:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D tarmac:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D shade:repeat_disable,filter_linear;
uniform bool rapido=false;
uniform bool sierra=false;
uniform bool urban=false;
uniform float night=0.;
uniform float wet=0.;
uniform float frost=0.;
varying vec3 coord;
void vertex(){coord=VERTEX;}
void fragment(){
 vec2 p=coord.xz;
 vec2 dist=abs(p-100.*round(p/100.));
 float lane=min(dist.x,dist.y);
 float lengthwise=dist.x<dist.y?p.y:p.x;
 vec3 dirt=texture(earth,p*.19).rgb;
 vec3 green=texture(moss,p*.26).rgb;
 vec3 concrete=texture(tarmac,p*vec2(.092,.186)).rgb;
 float a=mix(texture(shade,p/384.+.5).r,.82,smoothstep(150.,162.,max(abs(p.x),abs(p.y))));
 float grass=smoothstep(4.6,7.9,lane+sin(p.y*.42+p.x*.7)*.6+green.r);
 float verge=smoothstep(3.06,3.68,lane+green.g*.31);
 float markings=(1.-smoothstep(.068,.108,lane))*step(.53,fract(lengthwise*.185));
 markings+=1.-smoothstep(.04,.068,abs(lane-2.86));
 concrete=mix(concrete,texture(tarmac,p*vec2(.118,.142)).rgb,.8);
 vec3 asphalt=concrete*vec3(.4,.41,.41);
 float grieta=1.-smoothstep(.19,.42,concrete.g);
 float parche=texture(earth,p*.0113).g;
 asphalt+=step((max(abs(p.x),abs(p.y))>69.)?12.:4.,max(dist.x,dist.y))*markings*vec3(.62,.45,.21)*(.49+green.r);
 vec3 soil=mix(dirt*vec3(.8,.76,.66),green*vec3(.95,1.15,.72),max(grass,.4));
 float yard=1.-smoothstep(12.,21.,max(dist.x,dist.y));
 soil=mix(soil,concrete*vec3(.75,.68,.55),yard*.77);
 vec3 oc=texture(contact,p/360.+.5).rgb;
 float outer=smoothstep(145.,166.,max(abs(p.x),abs(p.y)));
 float stain=rapido?dirt.r:texture(earth,p*.073).r;
 float city=urban?1.-smoothstep(15.,20.,lane):0.;
 city*=1.-smoothstep(65.,87.,max(abs(p.x),abs(p.y)));
 float tire=1.-smoothstep(.13,.32,abs(abs(lane-1.53)-.54));
 asphalt*=.77+.35*stain-.16*tire;
 float edge=smoothstep(2.17,3.21,lane);
 asphalt=mix(asphalt,dirt*.85,edge*stain*.6);
 soil=mix(soil,concrete*vec3(.57,.56,.52),city*.67);
 float contact_light=mix(oc.r*mix(1.,oc.g,.73),1.,outer);
 // El camino desemboca en el patio del refugio. En las otras cabeceras se interrumpe el rayado.
 float patio=1.-smoothstep(9.,13.,max(abs(p.x),abs(p.y-112.)*.98)+.75*stain);
 soil=mix(soil,dirt*vec3(.74,.68,.55)+concrete*.12,patio);
 float invade=smoothstep(.0,.2,parche-.47+.62*grieta+.34*smoothstep(1.7,3.4,lane)-.2*(1.-green.g));
 asphalt=mix(asphalt,mix(dirt*.95,green*vec3(.86,1.06,.7),.62),invade*.9);
 vec3 surface=mix(asphalt,soil,max(verge,patio));
 surface=mix(vec3(dot(surface,vec3(.3,.55,.15))),surface,.70)*.94;
 ALBEDO=surface*mix(.62+.36*a,1.,city)*contact_light;
 float basin=(wet+frost>.001)?sin(p.x*.7+sin(p.y*.73)*1.52)+sin(p.y*1.22+p.x*.22):0.;
 float puddle=wet*smoothstep(.38,1.34,basin+concrete.b*.65)*(1.-.88*grass);
 float rim=pow(max(0.,1.-abs(dot(VIEW,NORMAL))),4.);
 ALBEDO=ALBEDO*(1.-wet*.22-puddle*.23)+vec3(.23,.35,.47)*rim*puddle;
 float powder=frost*smoothstep(.12,.52,green.g+.16*basin+.21*verge);
 ALBEDO=mix(ALBEDO,vec3(.64,.76,.79)*(.43+.47*a),powder*.69);
 EMISSION=oc.b*night*vec3(.59,.315,.089)*(.17+.61*stain)*(1.-outer);
 if(sierra){
  vec2 c=p.x>0.?p-vec2(50.,-50.):p-vec2(-250.,150.);
  float mask=(1.-smoothstep(20.,25.,abs(c.y)))*(1.-smoothstep(7.,9.,abs(c.x)));
  if(mask>.001){
   float z=mod(c.y+3.5,7.)-3.5;
   vec3 luz=p.x>0.?vec3(1.,.46,.18):vec3(.21,.62,1.);
   float pool=1./(1.+.42*z*z+.17*c.x*c.x);
   vec3 stone=concrete*.55+dirt*.57;
   ALBEDO=mix(ALBEDO,stone*.08,mask);
   EMISSION+=mask*stone*(vec3(.12,.14,.19)+1.17*pool*luz);
   puddle*=1.-mask;
  }
 }
 ROUGHNESS=.91-.64*puddle;
 SPECULAR=.32+.33*puddle;
}

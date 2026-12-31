shader_type spatial;
render_mode unshaded;
uniform sampler2D contact:filter_linear_mipmap,repeat_disable;
uniform sampler2D earth:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D moss:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D tarmac:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D shade:repeat_disable,filter_linear;
uniform bool urban=false;
uniform bool rapido=true;
uniform bool sierra=false;
uniform float night=0.;
uniform float wet=0.;
uniform float frost=0.;
uniform float amber=0.;
varying vec2 p;
varying vec3 sun;
void vertex(){
 p=VERTEX.xz;
 float diff=.55+.58*max(0.,dot(NORMAL,vec3(.39,.84,-.37)));
 sun=mix(vec3(1.04,1.,.93),vec3(1.23,.8,.48),amber)*mix(vec3(1.),vec3(.21,.31,.51),night)*diff;
}
void fragment(){
 vec2 dist=abs(p-100.*round(p*.01));
 float lane=min(dist.x,dist.y);
 float center=max(abs(p.x),abs(p.y));
 float yard=1.-smoothstep(9.,13.,max(abs(p.x),abs(p.y-112.)));
 vec3 base;
 vec3 oc=vec3(1.,1.,0.);
 float shade_a=.91;
 if(center<170.){
  oc=mix(texture(contact,p/360.+.5).rgb,oc,smoothstep(146.,170.,center));
  shade_a=.62+.38*texture(shade,p/384.+.5).r;
 }
 vec2 cave=p.x>0.?p-vec2(50.,-50.):p-vec2(-250.,150.);
 float mask=sierra?(1.-smoothstep(20.,25.,abs(cave.y)))*(1.-smoothstep(7.,9.,abs(cave.x))):0.;
 vec3 tex=texture(earth,p*.19).rgb;
 if(lane<3.53 && yard<.99){
  float longitudinal=dist.x<dist.y?p.y:p.x;
  float mark=(1.-smoothstep(.062,.1,lane))*step(.53,fract(longitudinal*.185));
  mark+=1.-smoothstep(.04,.068,abs(lane-2.86));
  vec3 asphalt=texture(tarmac,p*vec2(.118,.142)).rgb*vec3(.44,.45,.45);
  float grieta=1.-smoothstep(.09,.2,asphalt.g);
  float parche=texture(earth,p*.0113).g;
  asphalt*=.87+.16*smoothstep(.1,.34,abs(abs(lane-1.53)-.54));
  asphalt+=step(center>69.?12.:4.,max(dist.x,dist.y))*mark*vec3(.52,.37,.155);
  vec3 hierba=texture(moss,p*.31).rgb*vec3(.86,1.06,.7);
  float invade=smoothstep(.0,.2,parche-.47+.62*grieta+.34*smoothstep(1.7,3.4,lane)-.2*(1.-hierba.g));
  base=mix(asphalt,mix(tex*.95,hierba,.62),max(yard,max(invade*.9,smoothstep(2.6,3.5,lane+.5*tex.r))));
 }else{
  vec3 green=texture(moss,p*.247).rgb;
  float grass=smoothstep(4.6,8.6,lane+1.06*green.g);
  if(urban && center<80.)grass*=smoothstep(14.,21.,lane);
  if(max(dist.x,dist.y)<17.)grass*=smoothstep(11.,17.,max(dist.x,dist.y));
  base=mix(tex*vec3(.98,.92,.8),green*vec3(.9,1.1,.68),max(grass,.35+.65*smoothstep(.36,.6,green.g+tex.g*.3))*(1.-.6*yard));
 }
 base*=1.-wet*.23;
 if(frost>.001)base=mix(base,vec3(.66,.77,.85),frost*smoothstep(.1,.46,tex.r)*.7);
 base=mix(vec3(dot(base,vec3(.3,.55,.15))),base,.70)*.94;
 vec3 color=base*sun*shade_a*(oc.r*(.28+.72*oc.g));
 color+=oc.b*night*vec3(.28,.16,.055);
 if(mask>.001){
  float z=mod(cave.y+3.5,7.)-3.5;
  vec3 lamp=p.x>0.?vec3(1.,.5,.21):vec3(.21,.65,1.);
  color=mix(color,(tex+.19)*(vec3(.13,.15,.17)+lamp/(1.+.41*z*z+.15*cave.x*cave.x)),mask);
 }
 ALBEDO=color;
}

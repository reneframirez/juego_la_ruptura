shader_type spatial;
uniform sampler2D contact:filter_linear_mipmap,repeat_disable;

render_mode unshaded,cull_disabled;
uniform sampler2D paving:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D stone:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D wood:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D metal:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D depth_map:repeat_disable,filter_linear;
uniform sampler2D glow_map:repeat_disable,filter_linear;
uniform int region=1;
uniform sampler2D mask295:repeat_enable,filter_linear_mipmap;
uniform bool detail=true;
varying vec3 pt;
varying vec3 axis;
varying vec2 coords;
varying vec3 tone;
void vertex(){
 pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 m=abs(axis);
 coords=(m.y>.75?pt.xz:(m.x>m.z?pt.zy:pt.xy))*vec2(.22,-.22);
 tone=sqrt(max(COLOR.rgb,vec3(.007)));
}
void fragment(){
 vec3 n=normalize(axis);
 if(region==3 && pt.y>1.01 && dot(pt.xz,pt.xz)<4.0)discard;
 vec3 tint=tone;
 float type=COLOR.a;
 bool night=region==2||region==4;
 if(type>.89){
  tint=tint*(region==2?.99:region==4?1.08:1.38)+.012;
  if(region==2 && pt.y>1. && pt.y<3.31 && abs(abs(pt.x)-7.76)<.13)
   tint*=vec3(.26,.43,.50);
 }else{
  vec2 uv=coords;
  float water=0.;
  vec3 tex=vec3(1.);
  if(type>.67)tex=texture(metal,uv*.77).rgb*3.05;
  else if(type>.54)tex=texture(paving,uv*(region==2?1.9:.58)).rgb*(region==5?2.7:2.15);
  else if(type>.39)tex=texture(stone,uv*(region==2?1.76:.81)).rgb*1.84;
  else if(type>.26)tex=texture(wood,uv*vec2(1.8,.47)).rgb*3.5;
  else if(type>.13){
    float wave=sin(pt.x*2.+TIME*1.8+sin(pt.z*1.65+TIME*.9));
    vec3 ripple=texture(paving,uv+vec2(.024*wave,TIME*.031)).rgb;
    tex=vec3(.44)+ripple*1.23;
    water=pow(max(0.,wave*.52+.48*cos(pt.z*7.+wave)),6.)*.51;
  }else tex=texture(stone,uv*.5).rgb*1.45;
  vec3 ink=mix(vec3(.47),clamp(tex,.11,1.4),type<.14?.36:.79);
  if(region==1&&type>.54&&type<.67){
   vec2 block=pt.xz*vec2(.178,.222);
   vec2 rim=abs(fract(block)-.5);
   float weather=texture(paving,uv*vec2(.31,.72)).r;
   float base=texture(paving,uv*vec2(.68,1.36)).r;
   float wear=.75+.044*fract(sin(dot(floor(block),vec2(11.4,36.1)))*994.);
   ink=vec3(wear)*clamp(1.+1.32*(base-.68)+.91*(weather-.68),.48,1.18);
   ink*=1.-.51*smoothstep(.494,.499,max(rim.x,rim.y));
  }
  if(region==2&&type<.54&&type>.4){
   vec2 cell=abs(fract(uv*vec2(6.,9.))-.5);
   ink*=.91-.27*smoothstep(.45,.49,max(cell.x,cell.y));
  }
  if(region==2&&type>.54&&type<.67){
   ink=mix(vec3(.55),ink,.46)*vec3(.84,.99,1.06);
  }
  vec2 uv2=pt.xz/250.+.5;
  vec3 loc=texture(glow_map,uv2).rgb;
  float depth=texture(depth_map,uv2+pt.y*vec2(.87,1.12)/250.).r*31.875-5.-pt.y;
  float sun=1.-smoothstep(.13,.4,depth);
  vec3 source=normalize(vec3(-.87,1.,-1.12));
  float diffuse=max(dot(n,source),0.);
  vec3 fill=vec3(.399,.465,.547)*(.77+.24*n.y);
  vec3 light=fill+sun*diffuse*vec3(.92,.782,.61);
  if(night)light=vec3(.29,.36,.461)*(.81+.22*n.y)+loc*.79;
  if(region==5)light*=vec3(1.09,1.05,.914);
  if(region==3)light*=vec3(.913,.977,1.08);
  tint*=light*ink;
  if(detail){
   float wet=pow(max(dot(reflect(normalize(pt-CAMERA_POSITION_WORLD),n),source),0.),19.);
   tint+=vec3(.41,.28,.13)*wet*sun*tex.r*(night?.1:.76);
   tint+=loc*(night?.16:.068)*(.3+tex.g)*max(.0,1.-.15*pt.y);
   vec3 eye=CAMERA_POSITION_WORLD-pt;
   float d2=dot(eye,eye);
   if(d2<1444.){
    float edge=1.-abs(dot(n,eye))*inversesqrt(max(d2,.0001));
    float nearfade=1.-smoothstep(600.,1444.,d2);
    float sparkle=edge*edge*nearfade;
    float variation=smoothstep(.55,1.24,tex.g*.65+tex.b*.35);
    if(night && n.y>.86 && type>.38){
      float wetness=1.-smoothstep(.23,.82,variation);
      vec3 reflected=mix(vec3(.12,.23,.36),vec3(.23,.36,.41),variation);
      tint*=1.-.13*wetness*nearfade;
      tint+=(reflected*wetness+loc*(.21+.41*wetness))*sparkle;
    }else if(!night){
      tint+=vec3(.98,.67,.34)*(.02+.14*variation)*sparkle*sun;
      if(region==5 && n.y>.6)tint*=mix(vec3(1.),vec3(.77,.95,.71),nearfade*(1.-variation)*.87);
    }else tint+=loc*vec3(.16,.37,.42)*sparkle;
   }
   if(type>.67){
    vec2 uv3=abs(fract(uv*vec2(1.1,1.86))-.5);
    tint*=1.-.33*smoothstep(.47,.496,max(uv3.x,uv3.y));
   }
  }
  vec3 oc=texture(contact,pt.xz/200.+.5).rgb;
  float foot=(1.-smoothstep(.02,1.38,pt.y));
  float mark=texture(stone,coords*.21+vec2(.23,.04)).r;
  float fleck=texture(metal,coords*vec2(.41,.12)).r;
  float stains=(.64*mark+.36*fleck);
  float base=1.-smoothstep(.065,.56,stains);
  if(abs(n.y)>.69 && pt.y<.44){
   float damp=smoothstep(.31,.59,stains+(.41-.39*oc.b));
   if(region==2 || region==4){
    vec3 eye=normalize(CAMERA_POSITION_WORLD-pt);
    float stripe=pow(.5+.5*cos(pt.z*.64+fleck*.96),12.);
    vec3 sky=mix(vec3(.069,.098,.11),vec3(.123,.19,.24),stripe);
    sky+=loc*.43+vec3(.49,.143,.041)*exp(-abs(abs(pt.z)-4.13+fleck*.66)*1.4);
    tint=mix(tint*.81,sky,.51*damp*pow(1.-abs(eye.y),2.));
    if(region==2)tint+=vec3(.32,.085,.032)*exp(-.37*pow(abs(pt.z)-4.2,2.))*(.64+.31*sin(pt.x*.57));
   }
   if(region==3){
    float puddle=smoothstep(.47,.63,stains+.14*sin(pt.x*.74)*sin(pt.z*.88));
    float radius=length(pt.xz);
    vec3 blue=vec3(.058,.383,.53)*exp(-.29*abs(radius-4.15));
    tint=mix(tint,tint*vec3(.41,.59,.73)+blue,puddle*.79);
    tint+=blue*(.39+.18*sin(TIME*2.6+radius*3.))*(.41+.65*fleck);
   }
   if(region==5 && type>.54){
    float path=min(abs(pt.z),abs(pt.z+32.));
    float woodcut=smoothstep(1.19,4.9,path+2.*(stains-.51));
    tint*=mix(vec3(1.02,.83,.69),vec3(.78,1.1,.74),woodcut);
    tint+=vec3(.042,.04,.015)*woodcut;
   }
   tint*=oc.r*(.25+.75*oc.g)*(.71+.24*oc.b+.19*stains);
  }else{
   float bit=texture(stone,coords*vec2(1.9,.5)).g;
   float band=smoothstep(.29,.68,stains+.29*foot+.12*bit);
   if(region==2)tint=mix(tint,vec3(.094,.11,.09),band*.51);
   if(region==1 || region==4)tint=mix(tint,vec3(.28,.145,.089),band*bit*.66);
   if(region==5 && type>.25 && type<.39){
    float seam=abs(fract(pt.y*3.97)-.5);
    tint*=1.-.57*smoothstep(.395,.49,seam);
    tint*=.72+.62*texture(wood,coords*vec2(.58,4.)).g;
   }
   tint*=1.-foot*(.36+.31*base);
   tint*=.79+.41*bit;
  }
  tint+=vec3(.55,.73,.69)*water;
 }
 if(region==2 && type<.89){
  float red=exp(-.42*pow(abs(pt.z)-4.31,2.)-.26*pow(pt.y-4.9,2.));
  tint+=vec3(.51,.083,.026)*red*(.83+.17*sin(pt.x*.54));
 }
 if(region==3){
  tint=mix(tint,vec3(dot(tint,vec3(.34,.54,.12))),.17)*vec3(1.,.98,.97);
  vec2 fire=abs(pt.xz)-vec2(10.97,11.);
  float flicker=.86+.09*sin(TIME*5.4+pt.x)+.08*sin(TIME*8.1+pt.z);
  tint+=vec3(1.,.36,.058)*flicker*3.1/(3.+dot(fire,fire)+pow(abs(pt.y-3.2),2.));
  if(detail && type<.68){
   vec4 veins=texture(mask295,coords*vec2(.53,.34));
   float fracture=1.-smoothstep(.0,.013,abs(veins.r+.17*veins.b-.61));
   float dark=smoothstep(.39,.67,veins.g+.21*veins.a);
   tint*=1.04-.39*fracture*dark-.14*dark;
   if(n.y>.8 && pt.y<.3){
    vec2 line=normalize(CAMERA_POSITION_WORLD.xz+.001);
    float trail=abs(dot(pt.xz,vec2(line.y,-line.x)));
    float glow=(1.-smoothstep(.28,2.38,trail+veins.b*.86))*(1.-smoothstep(6.,18.,length(pt.xz)));
    tint+=vec3(.04,.32,.45)*glow*dark*(.8+.25*sin(TIME*2.6));
   }
  }
 }
 if(region==5 && type>.54 && type<.67 && n.y>.71 && pt.y<.2){
  vec4 field=texture(mask295,pt.xz*vec2(.061,.148));
  float path=min(abs(pt.z+sin(pt.x*.42)*.49),abs(pt.z+32.));
  float dist=path+1.74*field.r+.77*field.b;
  float trail=1.-smoothstep(1.84,3.92,dist);
  vec3 soil=vec3(.53,.339,.171)*(.41+.71*field.b)*(.37+.66*max(0.,tint.g*3.1));
  tint=mix(tint,soil,trail*.74);
  tint*=1.-.29*smoothstep(.53,.71,field.g+.16*field.a);
  tint+=vec3(.064,.064,.038)*smoothstep(.58,.81,field.b);
 }
 ALBEDO=tint;
}

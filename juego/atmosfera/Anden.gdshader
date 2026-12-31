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
float sq(float x){return x*x;}
float beam(float x){return 1./(1.+x*x);}
void fragment(){
 vec3 n=normalize(axis);
 vec3 t=tone;
 vec3 view=normalize(CAMERA_POSITION_WORLD-pt);
 float c=COLOR.a;
 float z=abs(pt.z);
 float x=pt.x;
 float h=max(pt.y,0.);
 float strip=abs(z-3.51);
 vec3 aqua=vec3(.19,.68,.9);
 vec3 heat=vec3(1.,.166,.051);
 if(c>.89){
  bool orange=tone.r>tone.b*1.46;
  t=orange?vec3(1.,.32,.115):vec3(.62,1.,1.);
  if(h>1. && h<3.31 && abs(abs(x)-7.76)<.13)t=vec3(.13,.31,.39);
 }else{
  vec3 local=texture(glow_map,pt.xz/250.+.5).rgb;
  vec3 paint=texture(stone,coords*.67).rgb;
  vec3 flake=texture(metal,coords*.51+vec2(.17,.023)).rgb;
  float stain=.69*paint.g+.31*flake.g;
  float pool=beam((z-4.15)*.65);
  float red=pool*(.29+.71*sq(.5+.5*cos((x+5.)*.5712)));
  float blue=beam(z*.48)*(.31+.69*sq(.5+.5*cos((x+13.)*.6283)));
  float cool=local.b;
  float dist=1.-smoothstep(.1,26.,abs(x));
  if(h<.22 && abs(n.y)>.9){
   vec3 til=texture(paving,coords*.48).rgb;
   vec3 oc=texture(contact,pt.xz/200.+.5).rgb;
   float wet=smoothstep(.375,.617,.34*paint.g+.71*til.r);
   vec2 seams=abs(fract(pt.xz*vec2(.76,.93))-.5);
   float joint=smoothstep(.478,.499,max(seams.x,seams.y));
   float reflection=1.-abs(view.y);
   float s=abs(z+.08*(flake.b-.32)+.93*(paint.r-.58)+.65*(til.g-.43));
   float spec=(.077+1.64*wet)*reflection*reflection*(1.-.54*joint);
   float entry=clamp((.17+til.r)*(.18+stain*1.64),.19,1.16)*(1.-.37*joint);
   vec3 lamp=local*vec3(.21,.29,.35)+aqua*(.18*blue+.16*dist)+heat*.86*red;
   t=(.43*tone+vec3(.42))*(vec3(.14,.151,.168)+lamp)*entry;
   t*=1.-.29*wet;
   float side=smoothstep(5.,9.,z);
   t+=side*(vec3(.039,.049,.058)+local*.12)*(.52+.7*stain);
   float rails=abs(min(abs(z-15.),abs(z-36.))-1.04);
   t+=side*beam(rails*1.76)*spec*vec3(.045,.159,.22);
   t+=spec*(heat*(beam((s-3.7)*3.4)*1.61+.18*pool)*(.18+red)+vec3(.34,.74,.9)*(.68*beam(5.7*(s-.54))+.27*blue+.24*cool));
   t*=oc.r*(.53+.47*oc.b);
   if(abs(z-2.46)<.056&&z<3.)t+=vec3(.23,.145,.035)*entry;
  }else{
   float base=smoothstep(.0,1.11,h);
   vec3 tex=vec3(.65);
   if(c>.67)tex=texture(metal,coords*.9).rgb*2.13;
   else if(c>.39)tex=paint*1.74;
   else if(c>.26)tex=.19+texture(wood,coords*vec2(.8,.5)).rgb*2.06;
   else tex=paint*1.61;
   float rough=.41+stain*1.17;
   float ceiling=beam((h-5.15)*.9);
   float emergency=beam(strip*.84)*ceiling;
   vec3 light=vec3(.135,.159,.173)+local*.56;
   light+=heat*(emergency*1.86*(.21+.79*sq(.5+.5*cos((x+5.)*.5712)))+red*.65);
   light+=aqua*(dist*.28+blue*.27);
   float bleed=beam((h-3.32)*2.35)*beam((z-8.28)*.91);
   float beacon=beam((h-4.95)*1.71)*beam((abs(x)-20.)*1.92)*beam((z-4.68)*.32);
   vec3 grit=texture(paving,coords*vec2(.96,.51)).rgb;
   float edge=1.-smoothstep(.12,.72,h);
   float dirt=smoothstep(.323,.67,1.-grit.g*.65-.63*paint.b+.22*edge);
   t=mix(tone,vec3(.51),.22)*(.47+.67*tex)*light*(.43+.57*base)*rough;
   t*=vec3(1.)-vec3(.46,.57,.67)*dirt;
   t+=heat*(.089*red+.013)*grit.r;
   if(c>.26&&c<.39)t=(.075+grit*vec3(.46,.32,.24))*light*(.73+.44*base);
   if(c>.65&&h<2.3)t+=vec3(.039,.049,.057)*grit.r*rough;
   t+=heat*(.82*bleed+beacon*.64+red*ceiling*.19)*rough;
   if(abs(abs(x)-20.)<.19 && h>4.33&&h<5.58&&z>=2.9&&z<9.2)t*=.41;
   if(h>5.3)t*=.57;
   if(abs(n.y)<.45 && z<3.5 && h<2.3){
     t*=1.06;
     t+=heat*.077*red*rough;
   }
   if(c>.39&&c<.55 && abs(n.y)<.5){
    vec2 brick=abs(fract(coords*vec2(4.,8.))-.5);
    t*=1.-.41*smoothstep(.44,.5,max(brick.x,brick.y));
   }
   if(c>.67)t+=light*.14*sq(1.-abs(dot(view,n)))*flake.g;
  }
 }
 ALBEDO=t;
}

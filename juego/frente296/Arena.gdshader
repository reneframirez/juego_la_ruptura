shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D suelo:repeat_disable,filter_linear_mipmap;
uniform sampler2D trama:repeat_enable,filter_linear_mipmap;
uniform sampler2D cal:repeat_enable,filter_linear_mipmap;
uniform sampler2D metal:repeat_enable,filter_linear_mipmap;
uniform sampler2D sombra:repeat_disable,filter_linear;
uniform sampler2D reflejo:source_color,repeat_enable,filter_linear;
uniform int zona;
uniform bool detail=true;
uniform bool extra=false;
uniform vec4 apagones299=vec4(0.0);
varying vec3 p;
varying vec3 axis;
varying vec2 uv;
varying vec3 dye;
varying float clase;
varying vec3 ambiente;
varying float sol;
varying float level;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 a=abs(axis);
 uv=(a.y>.72?p.xz:(a.x>a.z?p.zy:p.xy))*vec2(.24,-.24);
 dye=sqrt(max(vec3(.003),COLOR.rgb));
 clase=COLOR.a;
 if(zona==0 && !extra && clase<.8)clase=dye.b>dye.r+.01?.72:.49;
 sol=max(0.,dot(axis,vec3(-.5,.58,-.645)));
 ambiente=vec3(.55,.62,.73)*(.87+.16*axis.y);
 if(zona==1)ambiente=vec3(.56,.64,.71)*(.89+.18*axis.y);
 if(zona==5)ambiente=vec3(.56,.63,.59)*(.79+.21*axis.y);
 level=smoothstep(0.,.88,p.y);
}
float spot(float d){return 1./(1.+d*d);}
void fragment(){
 float z=abs(p.z);
 float x=abs(p.x);
 float h=p.y;
 bool night=zona==2||zona==4;

 if(zona==5 && h<.055 && h>-.5 && axis.y>.78 && abs(z-34.)<7.1){
  vec3 v=CAMERA_POSITION_WORLD-p;
  vec2 ripple=texture(cal,p.xz*vec2(.26,1.23)).gb-.5;
  vec3 refl=texture(reflejo,vec2(atan(-v.x,v.z)*.159155+.5+ripple.x*.023,
   .78-.54*abs(v.y)*inversesqrt(dot(v,v)+.09)+ripple.y*.16)).rgb;
  ALBEDO=mix(vec3(.024,.23,.22),refl*vec3(.77,.92,1.),.32+.44*(1.-abs(dot(VIEW,NORMAL))));
 }else{
 vec3 t=dye;
 if(clase>.954 || (!extra && clase>.79)){
  t=zona==4?dye*.87+.055:dye*1.33;
  if(zona==2){
   t=(dye.r>dye.b*1.38)?vec3(1.,.32,.087):vec3(.54,.94,1.);
   if(h>1. && h<3.31 && abs(x-7.76)<.13)t=vec3(.13,.31,.39);
  }
 }else{
  vec3 pack=texture(cal,uv*.89).rgb;
  vec3 m=texture(metal,uv*.79).rgb;
  float foot=1.-smoothstep(.06,1.15,h);
  float rust=m.b;
  float seam=abs(fract(p.y*4.11)-.5);
  if(clase>.886){
   t*=.59+pack.g*.89;
  }else if(clase>.788|| (clase>.16 && clase<.236)){
   t=mix(vec3(.113,.216,.249),vec3(.32,.52,.58),pack.g*.64+axis.y*.21);
   if(night && clase>.788)t=dye*1.34;
   if(zona==5 && h<.04)t=vec3(.124,.33,.326)*(.89+.34*pack.g);
  }else if(clase>.672){
   float finish=clamp(.36+1.31*m.r,.3,1.55);
   t*=finish;
   if(zona==1 && abs(axis.y)<.65){
    float fold=abs(fract(uv.x*7.72)-.5);
    t*=.68+.4*smoothstep(.11,.17,fold)+.13*smoothstep(.34,.42,fold);
   }
   t=mix(t,vec3(.39,.17,.078),rust*(zona==1?.68:.29));
   if(zona==4&&h>4.)t*=.94;
  }else if(clase>.61){
   t*=1.38;
  }else if(clase>.398){
   float stone=(zona==3 || zona==0)?pack.r:pack.g;
   t*=.293+1.32*stone;
   if(zona==2){
    vec2 cell=abs(fract(uv*vec2(5.,7.))-.5);
    t*=1.-.31*smoothstep(.451,.49,max(cell.x,cell.y));
   }
   if(zona==3)t*=vec3(.94,.929,.86);
  }else if(clase>.259){
   t*=.28+1.42*m.g;
   t*=1.-.36*smoothstep(.41,.49,seam);
  }else t*=.68+.65*pack.g;
  if(!night){
   float open=1.;
   if(h<24.){
    vec2 su=(p.xz+p.y*vec2(.87,1.12))/(zona==0?vec2(224.,112.):vec2(250.))+.5;
    open=1.-smoothstep(.13,.49,texture(sombra,su).r*31.875-5.-h);
   }
   vec3 sunlight=zona==0?vec3(1.29,.78,.389):(zona==1?vec3(1.1,.86,.62):vec3(1.04,.91,.719));
   t*=ambiente+sunlight*sol*open;
   if(zona==3){
    vec2 d=abs(p.xz)-vec2(10.97,11.);
    t+=vec3(1.,.32,.059)*2.6/(3.+dot(d,d)+(h-3.4)*(h-3.4));
   }
   if(zona==5 && clase>.39 && h<3.6)t*=mix(vec3(.59,.72,.52),vec3(1.),smoothstep(.15,.62,pack.b+h*.13));
  }else{
   vec3 fill=zona==4?vec3(.45,.56,.83):vec3(.418,.55,.65);
   t*=fill*(.8+.27*axis.y);
   t+=texture(suelo,p.xz*.005+.5).rgb*(.32+.21*pack.g)*(1.-smoothstep(1.2,8.,h));
   if(zona==2){
    float heat=spot((z-3.83)*.83)*spot((h-4.63)*.84);
    t+=vec3(1.22,.16,.022)*heat*(.44+.54*pack.g);
    t+=vec3(.031,.18,.24)*spot(.64*z)*(.51+pack.g);
    if(abs(x-7.75)<.19 && h<3.55 && z<2.6)t*=.59;
   }else if(clase>.15 && clase<.24){
    t+=mix(vec3(.06,.12,.21),vec3(.28,.14,.27),pack.b);
   }
  }
  float dirt=1.-.41*foot-.18*smoothstep(.55,.73,pack.b+.34*foot);
  t*=dirt;
  if(zona==5){
   float outdoors=smoothstep(.4,3.,h);
   t*=mix(vec3(.91,.95,.94),vec3(1.12,1.01,.88),outdoors);
   if(h>1. && h<4.2 && z<2.6)t+=vec3(.24,.115,.038)*spot((x-6.65)*1.41)*spot((h-3.42)*1.36);
  }
  if(detail){
   float gl=1.-abs(dot(NORMAL,VIEW));
   t+=gl*gl*vec3(.096,.088,.065)*(.68+.49*pack.g);
  }
  if(extra && clase>.612 && clase<.659)t=dye*1.41;
 }
 if(apagones299.z+apagones299.w>0.0){
  vec2 dz=p.zz-apagones299.xy;
  vec2 d2=dz*dz+vec2(p.x*p.x);
  vec2 a=(vec2(1.0)-smoothstep(vec2(164.0),vec2(430.0),d2))*apagones299.zw;
  float k=max(a.x,a.y);
  t=mix(t,t*vec3(.18,.28,.49)+vec3(.006,.016,.026),k);
 }
 if(zona==2)t*=vec3(.79,.91,.91);
 if(zona==4)t*=vec3(.89,.97,1.08);
 ALBEDO=t;
 }
}

shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D suelo:repeat_disable,filter_linear_mipmap;
uniform sampler2D trama:repeat_enable,filter_linear_mipmap;
uniform sampler2D reflejo:source_color,repeat_enable,filter_linear;
uniform int zona;
uniform bool simple=false;
uniform vec4 apagones299=vec4(0.0);
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float spot(float d){return 1./(1.+d*d);}
void fragment(){
 float z=abs(p.z);
 float x=abs(p.x);
 float h=p.y;
 bool night=zona==2||zona==4;
 vec3 tex=texture(suelo,p.xz*.005+.5).rgb;
 vec3 t;
  vec3 grain=texture(trama,p.xz*(zona==2?.116:.149)).rgb;
  float fine=clamp(.37+1.24*grain.r,.39,1.57);
  t=tex*fine;
  if(simple && (zona==2||zona==4)){
   // En Mínimo, aprovechar la iluminación ya horneada en suelo.
   // Reservar la proyección cilíndrica por fragmento para Bajo en adelante.
   float wet=clamp(grain.g*1.24-.18,.17,.91);
   if(zona==4){
    vec3 neon=mix(vec3(.045,.57,1.),vec3(.92,.075,.45),smoothstep(-1.85,1.85,p.z+grain.b*2.-1.));
    float glow=spot((x-23.+grain.b*1.3-.65)*1.5);
    t=t*vec3(.60,.71,.88)+neon*glow*(.125+.31*wet);
    t+=wet*(vec3(.064,.032,.105)+max(tex-vec3(.085,.141,.16),vec3(0.))*.67);
   }else{
    float tile=clamp(1.32-abs(fract((p.x+.84)*.125)-.5)*2.8,0.,1.);
    vec3 strip=vec3(1.,.255,.058)*spot((z-4.42)*1.8)+vec3(.06,.76,1.)*spot((z-.48)*2.82);
    t=t*vec3(.54,.61,.65)+wet*(strip*(.27+.41*tile)+vec3(.045,.21,.29));
   }
  }else if(zona==2||zona==4){
   // El suelo húmedo proyecta el panorama de la zona. No se vuelve a dibujar la escena.
   vec3 mirada=CAMERA_POSITION_WORLD-p;
   float invdist=inversesqrt(dot(mirada,mirada)+.02);
   float rim=1.-clamp(abs(mirada.y)*invdist,0.,1.);
   float noise=grain.b-.49;
   float wet=(.25+.75*smoothstep(.23,.8,grain.g+.17*noise))*rim*rim;
   if(zona==4){
    vec2 dir=mirada.xz*invdist;
    vec2 proj=vec2(atan(-dir.x,dir.y)*.159155+.5+noise*.0052,.88-.54*(1.-rim)+noise*.081);
    vec3 sky=texture(reflejo,proj).rgb;
    float lanes=spot((x-22.9)*.69)+spot((x-11.9)*1.02);
    vec3 col=mix(vec3(.015,.67,1.),vec3(1.,.028,.275),smoothstep(-1.,1.,p.z+noise*6.));
    float glow=spot((x-23.+noise*1.76)*1.49)*(.38+.62*grain.g);
    t=t*vec3(.62,.74,.92)*(.98-.25*lanes)+(.16+.71*wet)*col*glow;
    t+=wet*(.217*sky*sky+.108*sky+max(tex-vec3(.085,.141,.16),vec3(0.))*.78);
    t+=sky*vec3(.022,.026,.044)*rim;
   }else{
    float a=abs(z+noise*.52);
    float arch=spot((a-4.42)*1.8);
    float pool=1.-smoothstep(.12,.51,abs(fract((p.x+.84)*.125)-.5));
    vec3 light=vec3(1.,.255,.058)*arch+vec3(.06,.76,1.)*spot(2.82*(a-.48));
    t*=vec3(.58,.65,.7)*(.8+.25*pool);
    t+=light*(.29+.52*pool)*(.12+.92*wet);
    t+=vec3(.057,.25,.33)*wet;
   }
  }else if(zona==3){
   float r=length(p.xz);
   vec2 v=CAMERA_POSITION_WORLD.xz+.001;
   float strip=dot(p.xz,normalize(vec2(-v.y,v.x)));
   t+=vec3(.053,.37,.47)*spot(strip*.81+grain.b)*spot((r-5.)*.17)*(.42+grain.g);
   float band=abs(r-8.9);
   float stepTile=abs(fract(atan(p.z,p.x)*10.186)-.5);
   float meander=step(.27,stepTile)*step(.18,band);
   vec3 stone=mix(vec3(.06,.27,.29),vec3(.96,.62,.27),max(meander,step(.44,band)));
   t=mix(t*vec3(1.01,.935,.81),stone*fine,1.-smoothstep(.49,.51,band));
  }else if(zona==5){
   t*=vec3(1.16,1.19,1.03)*(.83+.3*grain.b);
  }else if(zona==0){
   t*=vec3(1.095,.93,.895);
   float lane=abs(z-6.65);
   t=mix(t,vec3(.93,.54,.23)*fine,(1.-smoothstep(.022,.054,abs(lane-.12)))*.79);
  }
  else if(zona==1){
   float band=abs(z-11.13);
   float chevron=step(.51,fract((p.x+z)*1.18));
   t*=vec3(.88,.955,.994)*(.81+grain.b*.35);
   t=mix(t,mix(vec3(.12,.162,.18),vec3(.97,.65,.26),chevron)*fine,
    (1.-smoothstep(.21,.23,band))*(.69+.36*grain.g));
   float puddle=smoothstep(.45,.65,grain.g+grain.b*.125);
   t+=puddle*vec3(.087,.1,.114)*smoothstep(.06,.94,1.-abs(dot(NORMAL,VIEW)));
  }
 if(apagones299.z+apagones299.w>0.0){
  vec2 dz=p.zz-apagones299.xy;
  vec2 d2=dz*dz+vec2(p.x*p.x);
  vec2 a=(vec2(1.0)-smoothstep(vec2(164.0),vec2(430.0),d2))*apagones299.zw;
  float k=max(a.x,a.y);
  t=mix(t,t*vec3(.18,.28,.49)+vec3(.006,.016,.026),k);
 }
 ALBEDO=t;
}

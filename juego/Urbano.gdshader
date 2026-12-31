shader_type spatial;
uniform sampler2D albedo:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D bump:hint_normal,filter_linear_mipmap,repeat_enable;
uniform bool relief;
uniform int zone;
uniform vec3 hue;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=p.xz*.22;
 vec3 tex=texture(albedo,uv).rgb;
 vec3 patina=relief?texture(albedo,p.xz*.039-p.zx*.017).rgb:tex.gbr;
 float water=smoothstep(.14,.48,patina.g+.24*tex.g+.07*sin(p.z*1.4));
 float dist=length(VERTEX);
 vec2 noise=(patina.gb-.36)*.63;
 if(relief){
  vec2 v=texture(bump,uv).rg*2.-1.;
  NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(v.x,0.,-v.y,0.)).xyz*.63);
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 if(zone==2){
  float x=abs(p.x);
  float tile=mod(p.z-30.+3.5,7.)-3.5;
  float rail=abs(x-3.3);
  float halo=exp(-.21*pow(x-5.,2.)-.144*tile*tile);
  float stains=1.-.52*smoothstep(.47,.63,patina.r);
  vec3 color=mix(vec3(.16,.83,1.),vec3(1.,.21,.064),step(.5,fract((p.z-26.5)/14.)));
  float ripple=abs(x-5.23+noise.x*2.4+.056*sin(uv.y*124.));
  float shine=exp(-ripple*3.)*(.32+.68*halo)+exp(-abs(x-.55+noise.y)*4.)*.43;
  float reflectivity=clamp(.25+water+.31*tex.r,.0,1.);
  ALBEDO=tex*hue*stains*(.81-.41*water);
  EMISSION=color*reflectivity*(halo*.21+rim*shine*.88)+vec3(.011,.026,.032)*(.24+tex.g);
  ROUGHNESS=.61-.46*reflectivity;
  METALLIC=.47;
 }else{
  float moss=smoothstep(.39,.61,patina.g+tex.r*.19);
  float joint=smoothstep(.0,.135,tex.g);
  vec3 tint=mix(vec3(.75,.69,.62),vec3(.59,.65,.51),moss);
  vec2 corner=vec2(abs(abs(p.x)-21.),mod(p.z+4.,8.)-4.);
  float shade=zone==5?mix(.39,1.,smoothstep(.45,3.2,length(corner))):1.;
  ALBEDO=tex*tint*(.75+.51*joint)*shade*(1.-.29*water);
  ROUGHNESS=.93-.52*water;
  METALLIC=.04;
  vec3 glow=p.x>0.?vec3(.1,.67,.87):vec3(1.,.38,.12);
  EMISSION=glow*water*rim*.11;
 }
}

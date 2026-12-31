shader_type sky;
// Horizonte continuo con los perfiles atmosféricos del reloj del valle.
uniform sampler2D ridge:source_color,filter_linear,repeat_enable;
uniform sampler2D montes:source_color,filter_linear,repeat_enable;
uniform sampler2D vapor:repeat_enable,filter_linear_mipmap;
uniform float night=0.;
uniform float amber=0.;
uniform float drift=0.;
uniform float storm=0.;
uniform float frost=0.;
uniform vec3 star=vec3(-.38,.37,-1.);
uniform float flash=0.;
uniform sampler2D ruinas:filter_linear,repeat_enable;
void sky(){
 vec3 d=EYEDIR;
 vec2 tex=vec2(.5+atan(d.x,-d.z)*.15915494,clamp(.9-d.y*.869565,.003,.997));
 vec3 base=texture(montes,tex).rgb;
 vec3 dusk=texture(ridge,tex).rgb;
 // Los picos conservan su silueta durante los cambios de hora.
 vec3 warm=mix(base*vec3(1.23,.78,.5),dusk,smoothstep(.24,.58,d.y));
 vec3 color=mix(base,warm,amber);
 // Resplandor del sol entre la bruma
 float cerca=max(0.,dot(d,normalize(star)));
 vec3 bruma=mix(vec3(.83,.80,.70),vec3(.98,.66,.36),amber);
 color=mix(color,bruma,(.62*exp(-max(d.y,0.)*6.5)+.14)*(1.-.3*storm));
 color+=mix(vec3(.52,.42,.26),vec3(.85,.45,.16),amber)*(pow(cerca,9.)*.3+pow(cerca,90.)*.8)*(1.-storm*.85);
 // Ciudad en ruinas detras de los cerros
 float alto=d.y*3.7;
 if(alto>.004 && alto<.99){
  vec4 r=texture(ruinas,vec2(tex.x*3.,1.-alto));
  vec3 torre=mix(vec3(.50,.52,.47)*r.r,vec3(.30,.38,.20)*(.4+r.r),r.g*.75);
  color=mix(color,mix(torre*mix(vec3(1.),vec3(1.2,.78,.5),amber),bruma*.95,.2+.42*exp(-alto*4.)+.12*storm),r.a);
 }
 base=mix(base,color,.55);
 float moon=length(d-normalize(vec3(.52,.53,-1.)));
 vec3 midnight=base*vec3(.055,.134,.24)+vec3(.006,.013,.058);
 midnight+=vec3(.49,.66,.91)*(.42*exp(-12.*moon)+1.-smoothstep(.036,.038,moon));
 color=mix(color,midnight,night);
 float a=texture(vapor,d.xz/(.39+max(.0,d.y))*.48+vec2(drift,-drift*.23)).r;
 color=mix(color,mix(vec3(.137,.18,.22),vec3(.45,.47,.51),a)*(1.-night*.84),storm*(.66+.28*a));
 COLOR=mix(color,vec3(.75,.82,.87),frost*.18*(1.-night))+vec3(.37,.54,.67)*flash;
}

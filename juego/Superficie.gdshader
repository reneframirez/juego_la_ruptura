shader_type spatial;
uniform sampler2D albedo : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D bump : hint_normal,filter_linear_mipmap,repeat_enable;
uniform bool bark=false;
uniform bool steel=false;
uniform bool relief=true;
uniform float freq=.33;
uniform vec3 hue=vec3(1.);
varying vec3 p;
varying vec3 axis_n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 axis_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=abs(axis_n);
 vec2 uv=(n.y>.69?p.xz:(n.x>n.z?p.zy:p.xy))*vec2(freq,-freq);
 vec3 b=texture(albedo,uv).rgb;
 ALBEDO=b*hue;
 if(bark){
  ALBEDO=mix(vec3(dot(ALBEDO,vec3(.3,.55,.15))),ALBEDO,.55)*.82;
  float moss=texture(albedo,p.zy*.13+p.xx*.071).g;
  ALBEDO*=mix(vec3(.86,.84,.77),vec3(.43,.72,.32),smoothstep(.18,.46,moss+axis_n.z*.09)*(1.-smoothstep(.0,6.,p.y)));
 }else if(!steel){
  ALBEDO*=mix(vec3(.47,.53,.57),vec3(.98,.92,.87),smoothstep(-.18,2.54,p.y));
 }
 if(relief){
    vec2 xy=texture(bump,uv).rg*2.-1.;
    vec3 shift=n.y>.69?vec3(xy.x,0.,-xy.y):(n.x>n.z?vec3(0.,-xy.y,xy.x):vec3(xy.x,-xy.y,0.));
    NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(shift*.63,0.)).xyz);
 }
 ROUGHNESS=steel?.39:.87;
 METALLIC=steel?.33:0.;
 if(steel && n.y>.92){
    float oil=smoothstep(.28,.63,texture(albedo,p.xz*.047+vec2(.19,.51)).r+.105*sin(p.x*2.+p.z*.76));
    float gloss=pow(1.-clamp(dot(NORMAL,VIEW),.0,1.),3.);
    vec3 tint=mix(vec3(.24,.64,.64),vec3(.89,.26,.09),smoothstep(-.3,.26,sin(p.z*.36)));
    float stripe=pow(max(0.,cos(.92*p.x+.22*sin(uv.y*14.))),9.);
    ROUGHNESS=mix(.51,.16,oil);
    ALBEDO*=1.-oil*.44;
    EMISSION=tint*gloss*stripe*(.034+.16*oil);
 }
}

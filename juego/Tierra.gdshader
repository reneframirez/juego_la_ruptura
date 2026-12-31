shader_type spatial;
uniform sampler2D luz:filter_linear_mipmap,repeat_disable;
uniform sampler2D floor_color:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D floor_normal:hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D bank:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D bank_normal:hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D fallen:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D fallen_normal:hint_normal,filter_linear_mipmap,repeat_enable;
uniform bool relief=true;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
void fragment(){
 vec3 lightmap=texture(luz,p/vec2(128.,192.)+.5).rgb;
 float w=lightmap.g;
 float d=min(abs(p.x-2.5*sin(p.y*.085)),min(abs(p.y-40.+p.x*.24),min(abs(p.y+4.-p.x*.22),abs(p.y+49.+.18*p.x))));
 float creek=abs(p.y-21.5-2.6*sin(.148*p.x)-.8*sin(.31*p.x));
 float mud=1.-smoothstep(2.,5.2,creek+w);
 vec3 leaves=texture(floor_color,p*.255).rgb;
 vec3 soil=texture(bank,p*.31).rgb;
 vec3 fallenleaf=texture(fallen,p*.28).rgb;
 float path=max(mud,1.-smoothstep(1.05,2.9,d+3.*w-1.38+leaves.g*.44));
 float rut=(1.-smoothstep(.035,.14,abs(d-.66-.09*sin(p.y*1.5))))*path;
 float moss=smoothstep(.24,.63,w+leaves.g*.21);
 vec3 dirt=mix(leaves*vec3(1.26,1.02,.73),soil*vec3(.9,.73,.53),.65);
 vec3 grass=mix(fallenleaf*vec3(1.,1.19,.69),leaves*vec3(.60,1.07,.55),moss);
 vec3 tint=mix(vec3(.48,.66,.72),vec3(1.55,1.42,1.12),lightmap.r);
 vec3 base=mix(grass,dirt,path)*(1.-.32*rut)*tint*lightmap.b;
 base=mix(vec3(dot(base,vec3(.3,.55,.15))),base,.68)*vec3(.88,.88,.92);
 ALBEDO=base*(1.-.34*mud);
 ROUGHNESS=.94-.55*mud-.28*rut;
 if(relief){
  vec2 v=mix(texture(fallen_normal,p*.28).rg,texture(floor_normal,p*.255).rg,moss);
  v=mix(v,texture(bank_normal,p*.31).rg,path)*2.-1.;
  NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(v.x,0.,-v.y,0.)).xyz*.66);
 }
}

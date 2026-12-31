shader_type spatial;
uniform bool coated=false;
uniform vec3 coat:source_color;
uniform sampler2D atlas: source_color,filter_linear_mipmap_anisotropic;
varying vec3 local;
varying vec3 side;
void vertex(){
 local=VERTEX;
 side=abs(NORMAL);
}
void fragment(){
 vec2 uv=(side.y>.72?local.xz:(side.x>side.z?local.zy:local.xy))*3.35;
 vec3 base=COLOR.rgb;
 if(coated&&base.r>.18&&base.r<.72)base=mix(base,coat,.63);
 bool wood=base.r>base.b*1.38;
 vec2 cell=wood?vec2(1.,0.):vec2(0.);
 float lod=clamp(log2(max(.01,length(fwidth(uv))*500.)),0.,6.);
 vec3 tex=textureLod(atlas,(cell+.013+fract(uv)*.974)*.5,lod).rgb;
 float grain=clamp(dot(tex,vec3(.37,.5,.13))*5.,0.,1.3);
 float edge=smoothstep(.33,.85,grain);
 float fres=1.-clamp(dot(NORMAL,VIEW),0.,1.);
 fres=fres*fres*fres;
 float groove=abs(sin(local.z*140.+local.x*12.));
 vec3 alloy=base*(.38+grain*.65)+vec3(.058,.061,.065)*edge*groove;
 alloy+=vec3(.081,.088,.094)*fres*(.54+edge);
 float mark=step(.57,base.b)*step(.48,base.g)+step(.65,base.r)*step(.15,base.g);
 float brushed=sin(uv.x*380.+tex.b*4.)*.016;
 vec3 scratch=vec3(.09,.103,.119)*smoothstep(.68,.94,grain)*fres;
 ALBEDO=wood?mix(base,tex,.48):alloy+scratch+vec3(brushed);
 ALBEDO=mix(ALBEDO,base,clamp(mark*.67,0.,.96));
 float sheen=clamp(dot(NORMAL,vec3(-.38,.86,.32)),0.,1.);
 ALBEDO+=vec3(.054,.082,.10)*(sheen*sheen)*(edge+.15);
 ALBEDO*=.88+.15*side.y+.08*side.z;
 METALLIC=wood?.07:.68;
 ROUGHNESS=wood?.58:.64-.32*edge;
 EMISSION=base*(.022+mark*.21)+fres*vec3(.019,.024,.029);
 RIM=.14;
 RIM_TINT=.55;
}

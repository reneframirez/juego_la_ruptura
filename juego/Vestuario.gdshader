shader_type spatial;
render_mode cull_disabled;
uniform vec4 accent: source_color;
uniform bool uniforme=false;
uniform int trama=0;
uniform sampler2D worn:source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 cc=COLOR.rgb;
 vec2 uv=(p.xy+p.zz*vec2(.56,.24))*3.;
 float lod=clamp(log2(max(.01,length(fwidth(uv))*500.)),0.,5.);
 bool hide=cc.r>cc.g*1.25;
 bool metal=cc.r>.46||abs(cc.g-cc.b)<.02;
 vec2 cell=metal?vec2(0.):(hide?vec2(1.,1.):vec2(0.,1.));
 vec3 tex=textureLod(worn,(cell+.02+fract(uv)*.96)*.5,lod).rgb;
 float wear=clamp(dot(tex,vec3(1.5,2.,.7)),.0,.7);
 bool mark=cc.g>.85 && cc.r<.1;
 vec3 dye=mark ? accent.rgb:cc;
 if(uniforme && !mark){
  float band=smoothstep(.93,1.06,p.y);
  float stitch=1.-smoothstep(.015,.026,abs(p.y-1.33));
  dye=mix(cc,accent.rgb*(.15+.84*dot(cc,vec3(.27,.58,.15))),.32+band*.53);
  dye+=accent.rgb*stitch*.23;
 }
 ALBEDO=dye*(.69+wear)+tex*.12;
 if(trama>0 && !mark){
  vec2 uv2=p.xy*vec2(21.,34.)+p.zz*15.;
  float cord=fract(uv2.y+uv2.x*(trama==1?.35:-.4));
  float rough=2.*abs(fract(uv2.x*.48)-.5);
  float path=trama==2?rough:(trama==3?abs(rough-cord):cord);
  float visible=1.-smoothstep(.15,.55,length(fwidth(uv2)));
  ALBEDO*=1.-visible*(1.-smoothstep(.035,.12,path))*.26;
  ALBEDO+=accent.rgb*.037*visible*step(.6,rough);
 }
 METALLIC=metal?.58:.04;
 ROUGHNESS=metal?.5-.22*wear:.81;
 EMISSION=mark?accent.rgb*.68:(uniforme?accent.rgb*(.088+.77*pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.)):vec3(0.));
 if(uniforme){
  float insignia=1.-smoothstep(.027,.042,abs(p.y-1.345));
  float hombrera=smoothstep(.16,.225,abs(p.x))*(1.-smoothstep(.08,.122,abs(p.y-1.436)));
  EMISSION+=accent.rgb*(.12+.34*max(insignia,hombrera));
 }
 if(!FRONT_FACING) NORMAL=-NORMAL;
}

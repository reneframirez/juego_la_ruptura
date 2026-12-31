shader_type spatial;
render_mode cull_disabled;
uniform sampler2D hoja:source_color,filter_linear_mipmap_anisotropic;
uniform vec2 cell;
uniform sampler2D luz:filter_linear_mipmap;
varying float shade;
uniform float gust=1.;
uniform float high=0.;
uniform bool autumn=false;
varying float hue;
varying vec2 place;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 hue=fract(dot(p.xz,vec2(3.3,7.9)));
 place=p.xz;
 shade=mix(textureLod(luz,p.xz/vec2(128.,192.)+.5,1.).r,.82,high);
 VERTEX.x+=sin(TIME*1.4+p.x*.77+p.z)*.026*gust*(1.-UV.y);
}
void fragment(){
 vec4 t=texture(hoja,(cell+.008+UV*.984)*.5);
 float chroma=t.g-t.b;
 if(t.a<.35 || (chroma<.052 && t.g>.22)) discard;
 NORMAL=normalize((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz);
 vec3 base=t.rgb*mix(vec3(.46,.66,.54),vec3(.88,.86,.58),hue);
 base=mix(vec3(dot(base,vec3(.3,.55,.15))),base,.66)*.84;
 if(autumn&&high>0.)base=mix(base,vec3(t.g*1.79,t.g*.85,t.g*.25),smoothstep(.36,.92,hue));
 ALBEDO=base*(1.01-.53*UV.y)*mix(vec3(.49,.66,.68),vec3(.89,.94,.83),shade);
 ROUGHNESS=1.;
 EMISSION=base*(.025+.081*shade);
}

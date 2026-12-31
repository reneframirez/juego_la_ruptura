shader_type spatial;
render_mode cull_disabled;
uniform float wind=1.;
uniform float frost=0.;
uniform float reach=29.;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float tip=UV.y;
 float lean=sin(TIME*(1.25+wind*.44)+p.z*.51+p.x*.47)+.35*sin(TIME*2.57-p.x*.61);
 float w=1.-smoothstep(reach*.68,reach,length(p.xz-CAMERA_POSITION_WORLD.xz));
 VERTEX.x+=tip*tip*(.046+.143*lean)*wind;
 VERTEX.z+=tip*.062*lean;
 VERTEX.y*=w;
 COLOR.rgb*=mix(vec3(.43,.47,.52),vec3(1.04,1.25,1.03),tip);
 COLOR.rgb=mix(COLOR.rgb,vec3(.62,.78,.84),frost*tip*.73);
}
void fragment(){
 ALBEDO=mix(vec3(dot(COLOR.rgb,vec3(.3,.55,.15))),COLOR.rgb,.66)*.86;
 ROUGHNESS=.95;
 BACKLIGHT=ALBEDO*.34;
}

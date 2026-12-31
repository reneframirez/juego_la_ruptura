shader_type spatial;
render_mode cull_disabled;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float gust=sin(TIME*1.36+p.z*.49+p.x*.63)+.34*sin(TIME*2.31+p.z*.91);
 float tip=smoothstep(.015,.36,VERTEX.y);
 VERTEX.x+=gust*VERTEX.y*(.125+.09*tip);
 VERTEX.z+=VERTEX.y*.081*sin(TIME*1.51+p.x*.22);
 float meadow=.5+.5*sin(p.z*.63+p.x*.45);
 COLOR.rgb*=mix(vec3(.56,.66,.58),vec3(1.21,1.14,.96),tip);
 COLOR.rgb*=mix(vec3(.78,1.,.92),vec3(1.16,1.,.81),meadow);
 COLOR.rgb+=vec3(.08,.066,.019)*max(gust,0.)*tip;
}
void fragment(){
 ALBEDO=COLOR.rgb*.58;
 ROUGHNESS=.92;
 BACKLIGHT=ALBEDO*.34;
}

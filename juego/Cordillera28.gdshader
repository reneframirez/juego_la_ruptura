shader_type spatial;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 coords;
void vertex(){coords=VERTEX;}
void fragment(){
 vec2 uv=(coords.xy+coords.z*vec2(.72,.32))*.39;
 float detail=texture(grain,uv).r;
 ALBEDO=COLOR.rgb*(.79+detail*.65);
 ROUGHNESS=.78;
 if(COLOR.r>.965 && COLOR.g>.26 && COLOR.b<.65)EMISSION=COLOR.rgb*.69;
}

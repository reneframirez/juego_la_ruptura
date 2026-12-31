shader_type spatial;
render_mode cull_disabled;
uniform sampler2D needles:source_color,filter_linear_mipmap,repeat_disable;
uniform bool seco=false;
void vertex(){
 float t=TIME*1.53+MODEL_MATRIX[3].x*.52+MODEL_MATRIX[3].z*.71;
 if(UV.x>-.5)VERTEX.x+=sin(t+VERTEX.y*.32)*.094*pow(1.-UV.y,2.);
}
void fragment(){
 if(UV.x<-.5){ALBEDO=vec3(.139,.073,.036);}
 else{
 vec4 crown=texture(needles,UV);
 if(crown.a<.37)discard;
 ALBEDO=seco?crown.rgb*vec3(2.6,.83,.43):crown.rgb;
 vec3 n=FRONT_FACING?NORMAL:-NORMAL;
 NORMAL=normalize(n*.43+VIEW_MATRIX[1].xyz);
 }
 ROUGHNESS=1.;
 SPECULAR=.08;
}

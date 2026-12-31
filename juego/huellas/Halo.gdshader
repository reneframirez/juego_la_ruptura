shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never;
void vertex(){
 mat4 camera=mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
 MODELVIEW_MATRIX=VIEW_MATRIX*camera;
}
void fragment(){
 vec2 radial=2.*UV-1.;
 float d=dot(radial,radial);
 float wave=.89+.11*sin(2.3*TIME-d*16.);
 ALBEDO=vec3(.039,.68,1.);
 ALPHA=.29*wave*pow(max(0.,1.-d),2.8);
}

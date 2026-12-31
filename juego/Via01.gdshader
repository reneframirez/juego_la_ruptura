shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform int route;
uniform float axis_z;
varying vec3 dye;
varying vec3 p;
void vertex(){
 dye=COLOR.rgb;
 p=VERTEX;
}
void fragment(){
 float t=texture(grain,UV).g;
 float value=.87+.24*t;
 float hot=smoothstep(.83,.96,max(dye.r,max(dye.g,dye.b)));
 float edge=abs(p.z-axis_z);
 float lit=1.;
 if (route>0){
   float band=abs(fract(.2*p.x+.5)-.5);
   float well=1.-smoothstep(.03,.52,band);
   float wall=1.-smoothstep(3.,4.13,edge);
   float top=smoothstep(-1.,.4,p.y);
   lit=mix(.60+.32*well+.14*wall,1.13,top);
   if(route==3){
     vec2 tile=vec2(UV.x*2.,UV.y*4.);
     tile.x+=mod(floor(tile.y),2.)*.5;
     vec2 seam=abs(fract(tile)-.5);
     value*=1.-.19*smoothstep(.46,.5,max(seam.y,seam.x));
   }
   if(route==5)value*=.86+.14*smoothstep(.005,.048,fract(UV.y*7.));
 }else{
   value*=.88+.13*smoothstep(.001,.023,fract(p.x*.6));
 }
 ALBEDO=dye*mix(clamp(value*lit,.42,1.15),1.,hot);
}

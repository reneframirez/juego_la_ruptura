shader_type canvas_item;
render_mode unshaded;
void fragment(){
 vec2 p=UV*vec2(954.,323.);
 vec2 cell=abs(fract(p/32.)-.5);
 float grid=1.-smoothstep(.004,.025,min(cell.x,cell.y));
 float dots=1.-smoothstep(.02,.045,length(cell));
 float power=1.-smoothstep(.0,1.0,length((UV-vec2(.52,.48))*vec2(1.4,1.75)));
 vec3 tone=mix(vec3(.037,.094,.132),vec3(.159,.313,.37),power);
 tone+=vec3(.24,.46,.48)*(.072*grid+.34*dots);
 if(abs(p.x-477.)<1. && (p.y<11.||p.y>312.))tone=vec3(1.,.68,.3);
 COLOR=vec4(tone,1.);
}

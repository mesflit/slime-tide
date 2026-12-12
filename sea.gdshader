shader_type spatial;
render_mode unshaded;
uniform vec3 deep : source_color;
uniform vec3 light_water : source_color;
varying vec2 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}
void fragment(){
	vec2 p = world * vec2(1.3,2.4);
	float w = sin(p.x+sin(p.y+TIME)*0.8+TIME*0.8)+cos(p.y*1.23+sin(p.x-TIME));
	float glint = smoothstep(1.76,1.95,w);
	ALBEDO = mix(deep,light_water,0.42+0.19*w)+vec3(glint*0.32);
}

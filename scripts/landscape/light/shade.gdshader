shader_type canvas_item;
render_mode unshaded, blend_mul;
uniform sampler2D footprint : filter_linear, repeat_disable;
uniform float sun = 1.0;
uniform float night = 0.0;

void fragment() {
	vec3 map = texture(footprint, UV).rgb;
	float projected = map.r * sun;
	float earth = map.g * (1.0 - 0.16 * night);
	vec3 tint = vec3(1.0) - vec3(.39,.29,.115) * projected - vec3(.32,.31,.26) * earth;
	COLOR = vec4(max(tint,vec3(.36,.43,.49)), 1.0);
}

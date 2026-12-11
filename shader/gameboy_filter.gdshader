shader_type spatial;
render_mode unshaded, depth_draw_always, cull_disabled, blend_mix;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform sampler2D color_gradient;

//uniform vec4 level1 : source_color = vec4(0,0,0,1);
//uniform vec4 level2 : source_color = vec4(0.5,0.5,0.5,1);
//uniform vec4 level3 : source_color = vec4(1,1,1,1);
//uniform vec4 level4 : source_color = vec4(1,1,1,1);
//
//uniform float threshold1 	: hint_range(0.0,1.0) = .1;
//uniform float threshold2 	: hint_range(0.0,1.0) = .4;
//uniform float threshold3	: hint_range(0.0,1.0) = .6;

uniform float pixelation : hint_range(0.001, 0.1) = 0.01;

void vertex() {
    POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
}

void fragment(){
	// Calculate pixel dimensions with screen aspect correction
    float aspect = float(VIEWPORT_SIZE.x) / float(VIEWPORT_SIZE.y);
    vec2 pixel_size = vec2(pixelation / aspect, pixelation);

    // Calculate grid aligned UV coordinates
    vec2 coord = SCREEN_UV;

    // Round to nearest pixel boundary to prevent edge shimmer
    coord = (floor(coord / pixel_size) + 0.5) * pixel_size;

    // Add small edge tolerance
    float edge_tolerance = 0.001;
    coord = clamp(coord, pixel_size * 0.5 + edge_tolerance, 1.0 - pixel_size * 0.5 - edge_tolerance);

    // Sample with explicit LOD to prevent mipmap shimmer
    vec4 pixelate_color = textureLod(SCREEN_TEXTURE, coord, 0.0);

    // Apply anti-alias at edges
    vec2 uv_delta = fwidth(SCREEN_UV);
    vec2 edge_dist = smoothstep(vec2(0.0), uv_delta * 2.0, SCREEN_UV) *
                     smoothstep(vec2(0.0), uv_delta * 2.0, vec2(1.0) - SCREEN_UV);
    float edge_factor = edge_dist.x * edge_dist.y;

    ALBEDO = pixelate_color.rgb;
	
	float rgb_avg = (ALBEDO.r + ALBEDO.g + ALBEDO.b)/3.0 - 0.01;
	rgb_avg = clamp(rgb_avg, 0.1, 0.9);
	vec3 color = texture(color_gradient, vec2(rgb_avg, 0.0)).rgb;
	//if(rgb_avg < threshold1){
		//color = level1.rgb;
	//}else if(rgb_avg < threshold2){
		//color = level2.rgb;
	//}else if(rgb_avg < threshold3){
		//color = level3.rgb;
	//}else{
		//color = level4.rgb;
	//}
	ALBEDO = color;
}
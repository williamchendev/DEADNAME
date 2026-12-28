//
// Celestial Hydrosphere Jacobian Foam fragment shader meant for Inno's Solar System Overworld
//

// Foam Properties (Min = Jacobian for full foam, Max = Jacobian where foam disappears)
uniform float u_FoamA_Min;
uniform float u_FoamA_Max;
uniform float u_FoamA_SampleOffset;
uniform float u_FoamA_MaxDisplacement;

uniform float u_FoamB_Min;
uniform float u_FoamB_Max;
uniform float u_FoamB_SampleOffset;
uniform float u_FoamB_MaxDisplacement;

// Interpolated Texture UVs
varying vec2 v_vTexcoord;

// Constants
const float Pi = 3.14159265359;

const float polar_fade_angle = 30.0;

// Unit sphere vector to displacement map UV (inverse of the lon/lat mapping)
vec2 sphere_vector_to_uv(vec3 v)
{
	float longitude = atan(-v.x, -v.z);
	float latitude = asin(clamp(-v.y, -1.0, 1.0));
	return vec2(0.5 - longitude / (2.0 * Pi), 0.5 - latitude / Pi);
}

// Reads the Displacement Map's RGB Value representing the displacement of Spherical Gerstner Waves at the sampled UV position on a sphere
vec3 sample_displacement_map(vec3 v)
{
	return texture2D(gm_BaseTexture, sphere_vector_to_uv(v)).rgb * 2.0 - 1.0;
}

// Calculates the Jacobian Foam Value at the Position 
float jacobian_foam(vec3 center, vec3 east, vec3 north, float sample_offset, float max_displacement, float foam_min, float foam_max)
{
	float step_angle = sample_offset * 2.0 * Pi;
	float foam_c = cos(step_angle);
	float foam_s = sin(step_angle);
	
	// Central differences along great circles
	vec3 d_de = sample_displacement_map(center * foam_c + east * foam_s) - sample_displacement_map(center * foam_c - east * foam_s);
	vec3 d_dn = sample_displacement_map(center * foam_c + north * foam_s) - sample_displacement_map(center * foam_c - north * foam_s);
	
	// Arc length between the two samples is 2 * radius * angle
	float foam_scale = max_displacement / (2.0 * step_angle);
	vec3 p_east = east + d_de * foam_scale;
	vec3 p_north = north + d_dn * foam_scale;
	
	// Horizontal Jacobian determinant (flat ocean = 1)
	float jacobian = dot(p_east, east) * dot(p_north, north) - dot(p_north, east) * dot(p_east, north);
	
	return 1.0 - smoothstep(foam_min, foam_max, jacobian);
}

// Calulates the Polar Fade as V Latitude approaches either the South Pole or North Pole to prevent "Texture Pinching" at the Poles
float polar_fade(float latitude_v, float fade_angle)
{
	// Convert Fade Angle to Normalized Distance
	float fade_angle_normalized_distance = fade_angle / 180.0;
	
	// Calculate North Pole and South Pole Fade Values
	float north_fade_value = latitude_v / fade_angle_normalized_distance;
	float south_fade_value = (1.0 - latitude_v) / fade_angle_normalized_distance;
	
	// Find Polar Fade from Minimum North and South Polar Fade Values
	float fade_value = min(clamp(north_fade_value, 0.0, 1.0), clamp(south_fade_value, 0.0, 1.0));
	
	// Return Polar Fade Value to the exponent of Three
	return fade_value * fade_value * fade_value;
}

// Fragment Shader
void main()
{
	// Calulate the Normalized Sphere Vector of the Fragment Pixel using its UV Position
	float longitude = (0.5 - v_vTexcoord.x) * 2.0 * Pi;
	float latitude = (0.5 - v_vTexcoord.y) * Pi;
	
	float horizontal_radius = cos(latitude);
	vec3 center = vec3(horizontal_radius * -sin(longitude), -sin(latitude), horizontal_radius * -cos(longitude));
	
	// Unit-length tangent frame, valid at the poles, with cross(east, north) == center
	vec3 east = vec3(cos(longitude), 0.0, -sin(longitude));
	vec3 north = cross(center, east);
	
	float foam_a = jacobian_foam(center, east, north, u_FoamA_SampleOffset, u_FoamA_MaxDisplacement, u_FoamA_Min, u_FoamA_Max);
	float foam_b = jacobian_foam(center, east, north, u_FoamB_SampleOffset, u_FoamB_MaxDisplacement, u_FoamB_Min, u_FoamB_Max);
	
	// Calculate Foam's Polar Fade Value
	float foam_polar_fade = polar_fade(v_vTexcoord.y, polar_fade_angle);
	
	// Render Cut-out combination of both foam layers to Foam Surface
	gl_FragColor = vec4(vec3(min(foam_a, foam_b) * foam_polar_fade), 1.0);
}


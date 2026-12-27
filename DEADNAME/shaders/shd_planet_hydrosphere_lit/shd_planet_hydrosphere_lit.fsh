//
// (Multi Render Target) Forward Rendered Lit Planet Hydrosphere fragment shader meant for Inno's Solar System Overworld
//

// Spherical Gerstner Wave Displacement Map Shader based on Florian Michelic's "Real-Time Rendering of Procedurally Generated Planets"

// Forward Rendered Lighting Properties
#define MAX_LIGHTS 6
#define MAX_SHADOWS 8

// Camera Properties
uniform vec3 in_fsh_CameraPosition;

// Temporal Properties
uniform float u_NoiseTime;
uniform float u_OceanMovementTime;

// World Matrix Properties
uniform mat4 u_WorldMatrix;

// Planet Properties
uniform float u_fsh_PlanetElevation;

// Ocean Properties
uniform float u_fsh_PlanetOceanElevation;
uniform float u_PlanetOceanRoughness;
uniform vec4 u_PlanetOceanColor;

uniform float u_PlanetOceanFoamSize;
uniform vec4 u_PlanetOceanFoamColor;

uniform float u_PlanetOceanSpeed;

uniform sampler2D gm_OceanFoamMap;
uniform sampler2D gm_DisplacementNormalMap;

// Atmosphere Properties
uniform float u_fsh_AtmosphereRadius;

// Lighting Properties
uniform float u_SpecularIntensity;

// Light Source Properties
uniform float in_Light_Exists[MAX_LIGHTS];

uniform float in_Light_Position_X[MAX_LIGHTS];
uniform float in_Light_Position_Y[MAX_LIGHTS];
uniform float in_Light_Position_Z[MAX_LIGHTS];

uniform float in_Light_Color_R[MAX_LIGHTS];
uniform float in_Light_Color_G[MAX_LIGHTS];
uniform float in_Light_Color_B[MAX_LIGHTS];

uniform float in_Light_Radius[MAX_LIGHTS];
uniform float in_Light_Falloff[MAX_LIGHTS];
uniform float in_Light_Intensity[MAX_LIGHTS];
uniform float in_Light_Emitter_Size[MAX_LIGHTS];

// Shadow Properties
uniform float in_Shadow_Exists[MAX_SHADOWS];
uniform float in_Shadow_Radius[MAX_SHADOWS];

uniform float in_Shadow_Position_X[MAX_SHADOWS];
uniform float in_Shadow_Position_Y[MAX_SHADOWS];
uniform float in_Shadow_Position_Z[MAX_SHADOWS];

// Emissive Properties
uniform float u_Emissive;

// Interpolated Color, Normal, Ocean Normal, Position, Sphere Texture, Planet Elevation, and Depth
varying vec4 v_vColour;
varying vec3 v_vNormal;
varying vec3 v_vOceanNormal;
varying vec3 v_vPosition;
varying vec3 v_vTexVector;
varying float v_vPlanetElevation;
varying float v_vDepth;

// Constants
const float Pi = 3.14159265359;

const float pseudo_zero = 0.00001;
const float pseudo_infinity = 1.0 / 0.0;

const float color_range = 256.0;

const float light_source_intensity_multiplier = 1.25;
const float light_source_normal_map_strength = 0.3;
const float light_source_minimum_threshold = 0.1;

const float water_light_reflection_coefficient = 0.02;
const float foam_light_reflection_coefficient = 0.08;

// Noise Functions
// Hash function for pseudo-random values
float hash(vec3 p) 
{
	p = fract(p * 0.1173);
	p += dot(p, p.zxy + 17.71);
	return fract((p.x + p.z) * p.y);
}

// Spatiotemporal pseudo-random Blue Noise
float blueNoiseTemporal(vec3 pos, float time) 
{
	// Temporal offset – cycles through stable patterns
	float temporal_offset = floor(time * 60.0);
	vec3 time_vec = vec3(temporal_offset * 0.754877, temporal_offset * 0.569840, temporal_offset * 0.885301);
	
	// Base Blue Noise
	vec3 pb = pos * 256.0;
	vec3 ib = floor(pb);
	vec3 fb = fract(pb);
	
	// Smooth interpolation
	vec3 u1 = fb * fb * (3.0 - 2.0 * fb);
	
	// Sample 8 corners (trilinear)
	float a1 = hash(ib + vec3(0.0, 0.0, 0.0) + time_vec);
	float b1 = hash(ib + vec3(1.0, 0.0, 0.0) + time_vec);
	float c1 = hash(ib + vec3(0.0, 1.0, 0.0) + time_vec);
	float d1 = hash(ib + vec3(1.0, 1.0, 0.0) + time_vec);
	float e1 = hash(ib + vec3(0.0, 0.0, 1.0) + time_vec);
	float f1 = hash(ib + vec3(1.0, 0.0, 1.0) + time_vec);
	float g1 = hash(ib + vec3(0.0, 1.0, 1.0) + time_vec);
	float h1 = hash(ib + vec3(1.0, 1.0, 1.0) + time_vec);
	
	float x00b = mix(a1, b1, u1.x);
	float x10b = mix(c1, d1, u1.x);
	float x01b = mix(e1, f1, u1.x);
	float x11b = mix(g1, h1, u1.x);
	
	float y0b = mix(x00b, x10b, u1.y);
	float y1b = mix(x01b, x11b, u1.y);
	
	float base_noise = mix(y0b, y1b, u1.z);
	
	// Detail Blue Noise
	vec3 pd = pos * 512.0;
	vec3 id = floor(pd);
	vec3 fd = fract(pd);
	
	vec3 u2 = fd * fd * (3.0 - 2.0 * fd);
	
	float a2 = hash(id + vec3(0.0, 0.0, 0.0) + time_vec);
	float b2 = hash(id + vec3(1.0, 0.0, 0.0) + time_vec);
	float c2 = hash(id + vec3(0.0, 1.0, 0.0) + time_vec);
	float d2 = hash(id + vec3(1.0, 1.0, 0.0) + time_vec);
	float e2 = hash(id + vec3(0.0, 0.0, 1.0) + time_vec);
	float f2 = hash(id + vec3(1.0, 0.0, 1.0) + time_vec);
	float g2 = hash(id + vec3(0.0, 1.0, 1.0) + time_vec);
	float h2 = hash(id + vec3(1.0, 1.0, 1.0) + time_vec);
	
	float x00d = mix(a2, b2, u2.x);
	float x10d = mix(c2, d2, u2.x);
	float x01d = mix(e2, f2, u2.x);
	float x11d = mix(g2, h2, u2.x);
	
	float y0d = mix(x00d, x10d, u2.y);
	float y1d = mix(x01d, x11d, u2.y);
	
	float detail_noise = mix(y0d, y1d, u2.z);
	
	// Combine base + detail
	float noise = base_noise * 0.7 + detail_noise * 0.3;
	
	// Map from [0,1] → [-1,1]
	return noise * 2.0 - 1.0;
}

// Dithering Functions
// Spatiotemporal pseudo-random Blue Noise dithered color quantization
vec3 dither(vec3 pos, float time, vec3 light)
{
	// Generate stable Spatiotemporal pseudo-random world-space Blue Noise
	float dither_noise = blueNoiseTemporal(pos, time) - 0.5;
	
	// Luminosity correction
	float luma = dot(light, vec3(0.0722, 0.2126, 0.7152));
	light += dither_noise / color_range;
	light *= luma < 0.05 ? 1.0 : luma / max(dot(light, vec3(0.0722, 0.2126, 0.7152)), 0.0001);
	
	// Apply dither before quantization
	vec3 dithered_color = light + (dither_noise / color_range);
	
	// Quantize lighting
	return floor(dithered_color * color_range) / color_range;
}

// Shadow Functions
// Calculates the visible light accumulated at a position behind a sphere's soft shadow
float shadow(vec3 world_position, vec3 light_direction, float light_emitter_size, float light_distance, vec3 sphere_position, float sphere_radius)
{
	vec3 shadow_direction = sphere_position - world_position;
	float shadow_distance = length(shadow_direction);
	shadow_direction = normalize(shadow_direction);
	
	float shadow_d = light_distance * (asin(min(1.0, length(cross(light_direction, shadow_direction)))) - asin(min(1.0, sphere_radius / shadow_distance)));
	float shadow_w = smoothstep(-1.0, 1.0, -shadow_d / light_emitter_size);
	return 1.0 - (shadow_w * smoothstep(0.0, 0.2, dot(light_direction, shadow_direction)));
}

//-----------------------------------
// Convert a unit sphere vector back to your displacement map UV (inverse of your lon/lat mapping)
vec2 sphere_vector_to_uv(vec3 v)
{
	float longitude = atan(-v.x, -v.z);
	float latitude = asin(clamp(-v.y, -1.0, 1.0));
	return vec2(0.5 - longitude / (2.0 * Pi), 0.5 - latitude / Pi);
}

// Sample and decode the displacement at a unit sphere vector
vec3 sample_displacement(vec3 v)
{
	float u_MaxDisplacement = 500.0;
	return (texture2D(gm_DisplacementNormalMap, sphere_vector_to_uv(v)).rgb * 2.0 - 1.0) * u_MaxDisplacement;
	
	/*
	vec2 new_sphere_uv = sphere_vector_to_uv(v);
	new_sphere_uv.x = mod(new_sphere_uv.x + u_OceanMovementTime * u_PlanetOceanSpeed, 1.0);
	
	vec3 tangent = (u_WorldMatrix * vec4(-v.z, 0.0, v.x, 0.0)).xyz;
	tangent = normalize(tangent - v_vOceanNormal * dot(v_vOceanNormal, tangent));
	vec3 bitangent = cross(tangent, v_vOceanNormal);
	
	vec3 ocean_normal_map = normalize((texture2D(gm_OceanNormalMap, new_sphere_uv).xyz * 2.0 - 1.0) + (texture2D(gm_DisplacementNormalMap, new_sphere_uv).xyz * 2.0 - 1.0));
	return normalize(tangent * ocean_normal_map.x - bitangent * ocean_normal_map.y + v_vOceanNormal * ocean_normal_map.z);
	*/
}
//---------------------------------

// Fragment Shader
void main() 
{
	// Skip rendering back-facing Sphere Fragments
	if (v_vDepth > u_fsh_AtmosphereRadius)
	{
		return;
	}
	
	// Calculate Ocean Foam Difference
	//float ocean_height = u_fsh_PlanetElevation * u_fsh_PlanetOceanElevation;
	
	// Check if Elevation is Higher or Equal to Ocean Height
	//if (v_vPlanetElevation >= ocean_height)
	//{
		//return;
	//}
	
	// Sphere UV Calculation
	vec2 sphere_uv = vec2(0.5 - atan(-v_vTexVector.x, -v_vTexVector.z) / (2.0 * Pi), 0.5 - asin(-v_vTexVector.y) / Pi);
	
	// Sphere UV Ocean Rotation Wrapped Movement
	sphere_uv.x = mod(sphere_uv.x + u_OceanMovementTime * u_PlanetOceanSpeed, 1.0);
	
	//-----------------------------------------------------
	//
	float u_FoamMin = 0.0;
	float u_FoamMax = 1.5;
	//float u_FoamSampleOffset = 0.003;
	//float u_FoamSampleOffset = 0.06; // The Good One but Too Big
	float u_FoamSampleOffset = 0.0015;
	
	// Orthonormal tangent frame with cross(east, north) == v, so the flat-ocean determinant is +1
	vec3 vector = normalize(v_vTexVector);
	vec3 east = vec3(-vector.z, 0.0, vector.x);
	vec3 north = cross(vector, east);

	// Step angle for one sample (in texels), and the matching arc length
	float step_angle = u_FoamSampleOffset * 2.0 * Pi;
	//float step_length = step_angle * u_HydrosphereRadius;
	//float step_length = step_angle * 0.05;
	//float step_length = step_angle;
	float step_length = step_angle;
	float c = cos(step_angle);
	float s = sin(step_angle);

	// Rotate the pixel's vector toward each sample direction (exact great-circle rotation)
	vec3 d_east  = sample_displacement(vector * c + east  * s);
	vec3 d_west  = sample_displacement(vector * c - east  * s);
	vec3 d_north = sample_displacement(vector * c + north * s);
	vec3 d_south = sample_displacement(vector * c - north * s);

	// Derivatives of the displaced surface position along each tangent
	vec3 p_east  = east  + (d_east  - d_west)  / (2.0 * step_length);
	vec3 p_north = north + (d_north - d_south) / (2.0 * step_length);

	// Horizontal Jacobian determinant
	float jacobian = dot(p_east, east) * dot(p_north, north) - dot(p_north, east) * dot(p_east, north);

	// Foam where the surface is compressed
	float foam = 1.0 - smoothstep(u_FoamMin, u_FoamMax, jacobian);
	
	/////----------------------============================================================================================================
	float u_FoamSampleOffset2 = 0.12;

	// Step angle for one sample (in texels), and the matching arc length
	float step_angle2 = u_FoamSampleOffset2 * 2.0 * Pi;
	//float step_length = step_angle * u_HydrosphereRadius;
	//float step_length = step_angle * 0.05;
	//float step_length = step_angle;
	float step_length2 = step_angle2;
	float c2 = cos(step_angle2);
	float s2 = sin(step_angle2);

	// Rotate the pixel's vector toward each sample direction (exact great-circle rotation)
	vec3 d_east2  = sample_displacement(vector * c2 + east  * s2);
	vec3 d_west2  = sample_displacement(vector * c2 - east  * s2);
	vec3 d_north2 = sample_displacement(vector * c2 + north * s2);
	vec3 d_south2 = sample_displacement(vector * c2 - north * s2);

	// Derivatives of the displaced surface position along each tangent
	vec3 p_east2  = east  + (d_east2  - d_west2)  / (2.0 * step_length2);
	vec3 p_north2 = north + (d_north2 - d_south2) / (2.0 * step_length2);

	// Horizontal Jacobian determinant
	float jacobian2 = dot(p_east2, east) * dot(p_north2, north) - dot(p_north2, east) * dot(p_east2, north);

	// Foam where the surface is compressed
	foam = min(foam, 1.0 - smoothstep(u_FoamMin, u_FoamMax, jacobian2));
	foam *= texture2D(gm_OceanFoamMap, sphere_uv).r;
	//----------------------------------------
	
	// Establish Diffuse Texture Color
	//float ocean_height_difference = abs(ocean_height - v_vPlanetElevation);
	//vec4 diffuse_color = (ocean_height_difference <= u_PlanetOceanFoamSize) ? u_PlanetOceanFoamColor : u_PlanetOceanColor;
	//vec4 diffuse_color = u_PlanetOceanColor;
	vec4 diffuse_color = mix(u_PlanetOceanColor, vec4(1.0), foam);
	//vec4 diffuse_color = vec4(max(vec3(foam), u_PlanetOceanColor.rgb), u_PlanetOceanColor.a);
	
	// Establish Normal Vector Value from Ocean Bump Map
	//vec3 displacement_normal = normalize(v_vOceanNormal + (texture2D(gm_DisplacementNormalMap, sphere_uv).xyz * 2.0 - 1.0) * 0.25);
	
	vec3 tangent = (u_WorldMatrix * vec4(-v_vTexVector.z, 0.0, v_vTexVector.x, 0.0)).xyz;
	tangent = normalize(tangent - v_vOceanNormal * dot(v_vOceanNormal, tangent));
	vec3 bitangent = cross(tangent, v_vOceanNormal);
	
	vec3 ocean_normal_map = texture2D(gm_BaseTexture, sphere_uv).xyz * 2.0 - 1.0;
	vec3 normal = normalize(tangent * ocean_normal_map.x - bitangent * ocean_normal_map.y + v_vOceanNormal * ocean_normal_map.z);
	
	// Calculate Camera View Direction Vector and View Dot Product to Surface Tangent
	vec3 view_direction = normalize(in_fsh_CameraPosition - v_vPosition);
	float view_strength = max(dot(view_direction, v_vNormal), 0.0);
	
	// Calculate Angles of incidence and reflection
	float theta_i = acos(1.0);
	float theta_r = acos(dot(vec3(0.0), v_vNormal));
	
	// Determine max and min Angles for roughness calculation
	float alpha = max(theta_i, theta_r);
	float beta = min(theta_i, theta_r);
	
	// Calculate Oren-Nayar Sigma Values
	float sigma_sqr = u_PlanetOceanRoughness * u_PlanetOceanRoughness;
	
	// Establish Ambient Occlusion Light Color
	vec3 e = v_vColour.rgb; 
	
	// Project light and view vectors onto the tangent plane to calculate cos_phi, the cosine of the azimuthal angle (difference in orientation) between projected light and view
	vec3 l_proj = vec3(0.0);
	vec3 v_proj = normalize(view_direction - v_vNormal * view_strength + 1.0); // +1 to remove a visual artifact
	float cos_phi = dot(l_proj, v_proj);
	
	// Calculate c_a, c_b, c_c
	float c_a = 1.0 - 0.5 * (sigma_sqr / (sigma_sqr + 0.33));
	float c_b = cos_phi >= 0.0 ? 0.45 * (sigma_sqr / (sigma_sqr + 0.09)) * sin(alpha) : 0.45 * (sigma_sqr / (sigma_sqr + 0.09)) * (sin(alpha) - pow((2.0 * beta) / Pi, 3.0));
	float c_c = 0.125 * (sigma_sqr / (sigma_sqr + 0.09)) * pow((4.0 * alpha * beta) / (Pi * Pi), 2.0);
	
	// Compute direct illumination term l_a and interreflected term l_b
	vec3 l_a = diffuse_color.rgb * e * cos(theta_i) * (c_a + (c_b * cos_phi * tan(beta)) + (c_c * (1.0 - abs(cos_phi)) * tan((alpha + beta) / 2.0)));
	vec3 l_b = 0.17 * (diffuse_color.rgb * diffuse_color.rgb) * e * cos(theta_i) * (sigma_sqr / (sigma_sqr + 0.13)) * (1.0 - cos_phi * pow((2.0 * beta) / Pi, 2.0));
	
	// Calculate Final Light Intensity
	vec3 o_l = clamp(l_a + l_b, 0.0, 1.0); // Clamped between 0 and 1 to prevent lighting values from going negative or exceeding 1
	
	// Establish Cumulative Light Value with Calculated Ambient Occlusion Light Value
	vec3 light = o_l;
	
	// Calculate Light Reflection Coefficient
	vec3 light_reflection_coefficient = mix(vec3(water_light_reflection_coefficient), vec3(foam_light_reflection_coefficient), foam);

	// Iterate through all Light Sources
	for (int i = 0; i < MAX_LIGHTS; i++)
	{
		// Check if Light Source Exists
		if (in_Light_Exists[i] != 1.0)
		{
			continue;
		}
		
		// Establish Light Source's Color
		vec3 light_color = vec3(in_Light_Color_R[i], in_Light_Color_G[i], in_Light_Color_B[i]);
		
		// Calculate Light Source's Position, Distance, and Falloff Effect
		vec3 light_position = vec3(in_Light_Position_X[i], in_Light_Position_Y[i], in_Light_Position_Z[i]);
		float light_distance = length(v_vPosition - light_position);
		float light_fade = pow(max((in_Light_Radius[i] - light_distance) / in_Light_Radius[i], 0.0), in_Light_Falloff[i]);
		
		// Calculate Light Source's Direction Vector and Light Source's Dot Product to Surface Tangent
		vec3 light_direction = normalize(light_position - v_vPosition);
		float light_strength = max(dot(light_direction, normal), 0.0);
		
		// Calculate Cumulative Shadow by iterating through all Shadow Spheres casting Soft Shadows
		float shadows = 1.0;
		
		for (int n = 0; n < MAX_SHADOWS; n++)
		{
			shadows = in_Shadow_Exists[n] != 1.0 ? shadows : min(shadows, shadow(v_vPosition, light_direction, in_Light_Emitter_Size[i], light_distance, vec3(in_Shadow_Position_X[n], in_Shadow_Position_Y[n], in_Shadow_Position_Z[n]), in_Shadow_Radius[n]));
		}
		
		// Calculate Normalized Sum of Light Source's Direction Vector and the View Direction Vector
		vec3 normalized_light_and_view_direction = normalize(light_direction + view_direction);
		
		// Calculate Half Dot Product of Light Source's Direction to the View Direction
		float half_view_to_light_strength =  max(dot(normalized_light_and_view_direction, view_direction), 0.0);
		
		// Calculate Half Dot Product of Light Source's Direction to the Ocean's Normal
		float half_view_to_normal_strength = max(dot(normalized_light_and_view_direction, normal), 0.0);
		
		// Calculate Reflection Coefficent
		vec3 reflection = 2.0 * light_strength * (normal - light_direction);
		
		// Calculate Angles of incidence and reflection
		theta_i = acos(dot(light_direction, normal));
		theta_r = acos(dot(reflection, normal));
		
		// Determine max and min angles for Roughness calculation
		alpha = max(theta_i, theta_r);
		beta = min(theta_i, theta_r);
		
		// Establish Light Source Color with Surface Tangent's Light Strength 
		e = light_color * light_strength; 
		
		// Cook-Torrance Specular Lighting
		float s_a = acos(half_view_to_normal_strength); // Convert NdotH to an angle in radians
		float s_m = clamp(sigma_sqr, pseudo_zero, 1.0);	// Clamp roughness value to avoid extreme cases
		float s_exp = exp(-tan(s_a) * tan(s_a) / (s_m * s_m)); // Exponent term for Beckmann distribution
		float s_d = clamp(s_exp / (Pi * s_m * s_m * pow(half_view_to_normal_strength, 4.0)), pseudo_zero, pseudo_infinity); // Beckmann Distribution. Clamped to get rid of a visual artefact
		
		// Calculate Fresnel using Schlick's approximation
		vec3 frenel_schlick = light_reflection_coefficient + ((1.0 - light_reflection_coefficient) * pow(1.0 - half_view_to_light_strength, 5.0));
		
		// Smith Model Geometry Shadowing Function
		float s_ga = 2.0 * half_view_to_normal_strength * dot(normal, view_direction) / dot(view_direction, normalized_light_and_view_direction);
		float s_gb = 2.0 * half_view_to_normal_strength * dot(normal, light_direction) / dot(view_direction, normalized_light_and_view_direction);
		float s_g = min(1.0, min(s_ga, s_gb));
		
		// Specular Reflection Light Component
		vec3 s_l = ((s_d * s_g * frenel_schlick) / (4.0 * dot(normal, light_direction) * dot(normal, view_direction))) * e;
		
		// Project light and view vectors onto the tangent plane to calculate cos_phi, the cosine of the azimuthal angle (difference in orientation) between projected light and view
		l_proj = normalize(light_direction - normal * light_strength);
		v_proj = normalize(view_direction - normal * view_strength + 1.0); // +1 to remove a visual artifact
		cos_phi = dot(l_proj, v_proj);
		
		// Calculate c_a, c_b, c_c
		c_a = 1.0 - 0.5 * (sigma_sqr / (sigma_sqr + 0.33));
		c_b = cos_phi >= 0.0 ? 0.45 * (sigma_sqr / (sigma_sqr + 0.09)) * sin(alpha) : 0.45 * (sigma_sqr / (sigma_sqr + 0.09)) * (sin(alpha) - pow((2.0 * beta) / Pi, 3.0));
		c_c = 0.125 * (sigma_sqr / (sigma_sqr + 0.09)) * pow((4.0 * alpha * beta) / (Pi * Pi), 2.0);
		
		// Compute direct illumination term l_a and interreflected term l_b
		l_a = diffuse_color.rgb * e * cos(theta_i) * (c_a + (c_b * cos_phi * tan(beta)) + (c_c * (1.0 - abs(cos_phi)) * tan((alpha + beta) / 2.0)));
		l_b = 0.17 * (diffuse_color.rgb * diffuse_color.rgb) * e * cos(theta_i) * (sigma_sqr / (sigma_sqr + 0.13)) * (1.0 - cos_phi * pow((2.0 * beta) / Pi, 2.0));
		
		// Calculate Oren-Nayar Light Component
		o_l = clamp(l_a + l_b, 0.0, 1.0) * (vec3(1.0) - frenel_schlick); // Clamped between 0 and 1 to prevent lighting values from going negative or exceeding 1
		
		// Add Calculated Light to Cumulative Light Value
		light += (o_l + s_l * u_SpecularIntensity) * light_fade * in_Light_Intensity[i] * light_source_intensity_multiplier * shadows;
	}
	
	// Apply Spatiotemporal Blue Noise Dither Corrected Quantization to Light Color to prevent Color Banding
	light = dither(v_vPosition, u_NoiseTime, light);
	
	// (Multiple Render Targets) Render Lit Sphere, Diffuse, Emissive, and Atmospheric Depth Fragment Values
	gl_FragData[0] = vec4(light, diffuse_color.a);
	gl_FragData[1] = diffuse_color;
	gl_FragData[2] = vec4(vec3(u_Emissive), diffuse_color.a);
	gl_FragData[3] = vec4(vec3(v_vDepth), 1.0);
}

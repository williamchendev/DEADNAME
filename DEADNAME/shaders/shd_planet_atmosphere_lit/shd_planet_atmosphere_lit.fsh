//
// Forward Rendered Lit Planet Atmosphere fragment shader meant for Inno's Solar System Overworld
//

// Depth Sampling Properties
#define MAX_SCATTER_SAMPLES 128
#define MAX_OPTICAL_DEPTH_SAMPLES 128

// Forward Rendered Lighting Properties
#define MAX_LIGHTS 6
#define MAX_SHADOWS 8

// Camera Properties
uniform vec3 in_CameraPosition;
uniform vec2 in_CameraDimensions;

// Temporal Properties
uniform float u_NoiseTime;

// Sample Properties
uniform float u_ScatterPointSamplesCount;
uniform float u_OpticalDepthSamplesCount;

// Light Source Properties
uniform float in_Light_Exists[MAX_LIGHTS];

uniform float in_Light_Position_X[MAX_LIGHTS];
uniform float in_Light_Position_Y[MAX_LIGHTS];
uniform float in_Light_Position_Z[MAX_LIGHTS];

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

// Atmosphere Properties
uniform float u_fsh_AtmosphereRadius;
uniform float u_AtmosphereDensityFalloff;
uniform vec3 u_AtmosphereScatteringCoefficients;

// Cloud Properties
uniform float u_CloudsAlphaBlendingPower;

// Planet Properties
uniform vec3 u_fsh_PlanetPosition;
uniform float u_PlanetRadius;

// Texture Properties
uniform sampler2D gm_AtmosphereCloudsSurface;
uniform sampler2D gm_AtmospherePlanetDepthMask;

uniform sampler2D gm_CelestialBodyDiffuseSurface;
uniform sampler2D gm_CelestialBodyEmissiveSurface;

// Interpolated Surface Mask UV and World Position
varying vec2 v_vSurfaceUV;
varying vec3 v_vWorldPosition;

// Constants
const float epsilon = 0.0001;

const float color_range = 256.0;

const float cloud_alpha_minimum = 0.02;
const float cloud_surface_mask_cutout_depth = 0.65;

const float blue_noise_ditering_scale = 2.0;
const float blue_noise_ditering_strength = 0.008;

const float light_source_intensity_multiplier = 80.0;

const float atmosphere_surface_density_maximum = 20.0;

const float brightness_adaption_strength = 0.15;
const float reflected_light_out_scatter_strength = 3.0;

// Sphere Functions
// Returns vector (distance_to_sphere, distance_through_sphere)
vec2 raySphere(vec3 sphere_center, float sphere_radius, vec3 ray_origin, vec3 ray_direction) 
{
	// If ray origin is inside sphere, dstToSphere = 0
	// If ray misses sphere, dstToSphere = maxValue; dstThroughSphere = 0
	vec3 offset = ray_origin - sphere_center;
	float s_b = dot(offset, ray_direction);
	float s_c = dot(offset, offset) - sphere_radius * sphere_radius;
	float s_d = s_b * s_b - s_c;
	
	// Number of intersections: 0 when d < 0; 1 when d = 0; 2 when d > 0
	if (s_d > 0.0)
	{
		float s_s = sqrt(s_d);
		float distance_to_sphere_near = max(0.0, -s_b - s_s);
		float distance_to_sphere_far = -s_b + s_s;
		
		// Ignore intersections that occur behind the ray
		if (distance_to_sphere_far >= 0.0)
		{
			return vec2(distance_to_sphere_near, distance_to_sphere_far - distance_to_sphere_near);
		}
	}

	// Ray did not intersect sphere
	return vec2(0.0, 0.0);
}

// Noise Functions
// Hash function for pseudo-random values
float hash(vec2 p) 
{
	p = fract(p * vec2(21.897, 8.423));
	p += dot(p, p.yx + 19.19);
	return fract(p.x * p.y);
}

// Spatiotemporal pseudo-random Blue Noise
float blueNoiseTemporal(vec2 uv, float time) 
{
	// Temporal offset - rotates through different noise patterns over time
	float temporalOffset = floor(time * 60.0);
	vec2 timeVec = vec2(temporalOffset * 0.754877, temporalOffset * 0.569840);
	
	// Spatial Blue Noise approximation using multiple octaves
	vec2 p1 = uv * 256.0;
	vec2 i1 = floor(p1);
	vec2 f1 = fract(p1);
	
	// Smooth interpolation
	vec2 u1 = f1 * f1 * (3.0 - 2.0 * f1);
	
	// Sample 4 corners with temporal variation
	float a1 = hash(i1 + timeVec);
	float b1 = hash(i1 + vec2(1.0, 0.0) + timeVec);
	float c1 = hash(i1 + vec2(0.0, 1.0) + timeVec);
	float d1 = hash(i1 + vec2(1.0, 1.0) + timeVec);
	
	// Bilinear interpolation
	float noise = mix(mix(a1, b1, u1.x), mix(c1, d1, u1.x), u1.y);
	
	// Add higher frequency detail for better blue noise characteristics
	vec2 p2 = uv * 512.0;
	vec2 i2 = floor(p2);
	vec2 f2 = fract(p2);
	
	// Smooth interpolation
	vec2 u2 = f2 * f2 * (3.0 - 2.0 * f2);
	
	// Sample 4 corners with temporal variation
	float a2 = hash(i2 + timeVec);
	float b2 = hash(i2 + vec2(1.0, 0.0) + timeVec);
	float c2 = hash(i2 + vec2(0.0, 1.0) + timeVec);
	float d2 = hash(i2 + vec2(1.0, 1.0) + timeVec);
	
	// Bilinear interpolation
	float detail = mix(mix(a2, b2, u2.x), mix(c2, d2, u2.x), u2.y);
	
	// Combine base and detail
	noise = noise * 0.7 + detail * 0.3;
	
	// Map from [0,1] to [-1,1]
	return noise * 2.0 - 1.0;
}

// Atmosphere Functions
// Calculates the Atmosphere Density with the given Sample Position based on the Celestial Body's Position, Radius, and Atmosphere Radius
float densityAtPoint(vec3 density_sample_position)
{
	float distance_above_surface = distance(density_sample_position, u_fsh_PlanetPosition) - u_PlanetRadius;
	float sample_height = distance_above_surface / max(u_fsh_AtmosphereRadius - u_PlanetRadius, epsilon);
	float sample_density_falloff = exp(min(-sample_height * u_AtmosphereDensityFalloff, atmosphere_surface_density_maximum)) * max(1.0 - sample_height, 0.0);
	return sample_density_falloff;
}

// Calculates the Optical Depth through the Atmosphere based on the given Ray's Position, Direction, and Length
float opticalDepth(vec3 ray_origin, vec3 ray_direction, float ray_length)
{
	float samples = clamp(u_OpticalDepthSamplesCount, 1.0, float(MAX_OPTICAL_DEPTH_SAMPLES));
	float step_size = ray_length / samples;
	vec3 density_sample_position = ray_origin + ray_direction * (step_size * 0.5);
	float optical_depth = 0.0;
	
	for (int i = 0; i < MAX_OPTICAL_DEPTH_SAMPLES; i++)
	{
		if (float(i) >= samples) 
		{
			break;
		}
		
		float local_density = densityAtPoint(density_sample_position);
		optical_depth += local_density * step_size;
		density_sample_position += ray_direction * step_size;
	}
	
	return optical_depth;
}

// Shadow Functions
// Calculates the visible light accumulated at a position behind a sphere's soft shadow
float shadow(vec3 world_position, vec3 light_direction, float light_emitter_size, float light_distance, vec3 sphere_position, float sphere_radius)
{
	vec3 shadow_direction = world_position - sphere_position;
	float shadow_distance = length(shadow_direction);
	shadow_direction = normalize(shadow_direction);
	
	float shadow_d = light_distance * (asin(min(1.0, length(cross(light_direction, shadow_direction)))) - asin(min(1.0, sphere_radius / shadow_distance)));
	float shadow_w = smoothstep(-1.0, 1.0, -shadow_d / light_emitter_size);
	return pow(shadow_w * smoothstep(0.0, 0.2, dot(light_direction, shadow_direction)), 2.5);
}

// Dithering Functions
// Screen Space pseudo-random Blue Noise dithered color quantization
vec3 dither(vec2 uv, float time, vec3 light)
{
	// Generate stable Spatiotemporal pseudo-random screen-space Blue Noise
	float dither_noise = blueNoiseTemporal(uv, time) - 0.5;
	
	// Luminosity correction
	float luma = dot(light, vec3(0.0722, 0.2126, 0.7152));
	light += dither_noise / color_range;
	light *= luma < 0.05 ? 1.0 : luma / max(dot(light, vec3(0.0722, 0.2126, 0.7152)), 0.0001);
	
	// Apply dither before quantization
	vec3 dithered_color = light + (dither_noise / color_range);
	
	// Quantize lighting
	return floor(dithered_color * color_range) / color_range;
}

// Fragment Shader
void main()
{
	// Calculate Camera View Vector from Camera's Rotation Matrix
	vec3 camera_view_vector = normalize(v_vWorldPosition - in_CameraPosition);
	
	// Calculate Atmosphere Depth based on Sphere Raycast from Camera View Vector through Planet's Atmosphere
	vec2 atmosphere_raycast = raySphere(u_fsh_PlanetPosition, u_fsh_AtmosphereRadius, in_CameraPosition, camera_view_vector);
	
	// Check if Fragment Pixel is not Rendering Atmosphere for Early Return
	if (atmosphere_raycast.y <= 0.0)
	{
		return;
	}
	
	// Calculate Temporal Blue Noise at UV position and Time
	float blue_noise = blueNoiseTemporal(v_vSurfaceUV * blue_noise_ditering_scale * vec2(1.0, in_CameraDimensions.y / in_CameraDimensions.x), u_NoiseTime) * blue_noise_ditering_strength;
	
	// Retreive Celestial Body's Combined Planet & Clouds Diffuse Color
	vec4 planet_diffuse_color = texture2D(gm_BaseTexture, v_vSurfaceUV);
	vec4 clouds_diffuse_color = texture2D(gm_AtmosphereCloudsSurface, v_vSurfaceUV);
	
	float cloud_blend_alpha = pow(clouds_diffuse_color.a, u_CloudsAlphaBlendingPower);
	vec4 diffuse_color = (1.0 - cloud_blend_alpha) * planet_diffuse_color + vec4(clouds_diffuse_color.rgb, cloud_blend_alpha);
	
	// Retreive Celestial Body's Bloom Diffuse & Emissive Surface Values
	vec3 planet_bloom_diffuse = texture2D(gm_CelestialBodyDiffuseSurface, v_vSurfaceUV).rgb;
	float planet_bloom_emissive = cloud_blend_alpha > 0.005 ? 0.0 : texture2D(gm_CelestialBodyEmissiveSurface, v_vSurfaceUV).r;
	
	// Retreive Atmosphere's Planet Mask and Create Combined Planet & Clouds Surface Depth Mask from Cloud Alpha Blending
	float planet_mask = texture2D(gm_AtmospherePlanetDepthMask, v_vSurfaceUV).r;
	float surface_mask = cloud_blend_alpha > cloud_alpha_minimum ? max(u_fsh_AtmosphereRadius * cloud_surface_mask_cutout_depth, planet_mask) : planet_mask;
	
	// Create Adjusted Gestalt Atmosphere Depth Mask by combining Planet's Lithosphere, Hydrosphere, and Atmosphere Depth Masks
	float atmosphere_depth = surface_mask == 0.0 ? atmosphere_raycast.y : min(surface_mask, atmosphere_raycast.y);
	
	// Calculate Point within Atmosphere by incrementing a distance of Epsilon to intersect the Surface of the Sphere
	vec3 point_in_atmosphere = in_CameraPosition + camera_view_vector * (atmosphere_raycast.x + epsilon);
	
	// Calculate Scatter Point Sampling Count and Step Size based on Pixel's Projected Distance through Atmosphere Depth
	float scatter_samples = clamp(u_ScatterPointSamplesCount, 1.0, float(MAX_SCATTER_SAMPLES));
	float step_size = max(atmosphere_depth - epsilon * 2.0, 0.0) / scatter_samples;
	
	// Establish Cumulative Atmosphere Values
	vec3 atmosphere_light = vec3(0.0);
	float total_intensity = 0.0;
	float view_total_optical_depth = 0.0;
	
	// Iterate through all Light Sources
	for (int l = 0; l < MAX_LIGHTS; l++)
	{
		// Check if Light Source Exists
		if (in_Light_Exists[l] != 1.0)
		{
			continue;
		}
		
		// Calculate Light Source's Position & Direction Vector
		vec3 light_position = vec3(in_Light_Position_X[l], in_Light_Position_Y[l], in_Light_Position_Z[l]);
		vec3 light_direction = normalize(point_in_atmosphere - light_position);
		
		// Scatter Point Sampling Variables
		vec3 in_scatter_point = point_in_atmosphere;
		vec3 in_scattered_light = vec3(0.0);
		float view_ray_optical_depth = 0.0;
		
		// Calculate Scattered Light through Atmosphere based on Ray-Marching through Atmosphere to retreive Density and Light from Light Source
		for (int i = 0; i < MAX_SCATTER_SAMPLES; i++)
		{
			// Exit Scatter Sampling Loop if iterations exceed Sample Count
			if (float(i) >= scatter_samples) 
			{
				break;
			}
			
			// Calculate Light Source Distance Fade Falloff Effect
			vec3 light_source_direction = in_scatter_point - light_position;
			float light_source_distance = max(length(light_source_direction), epsilon);
			float light_source_fade = pow(clamp(1.0 - light_source_distance / max(in_Light_Radius[l], epsilon), 0.0, 1.0), in_Light_Falloff[l]);
			
			// Calculate Cumulative Shadow by iterating through all Shadow Spheres casting Soft Shadows
			float shadows = 0.0;
			
			for (int n = 0; n < MAX_SHADOWS; n++)
			{
				// Check if Shadow Exists
				if (in_Shadow_Exists[n] != 1.0)
				{
					continue;
				}
				
				// Find Shadow Sphere's Position & Distance from Light Source
				vec3 shadow_sphere_position = vec3(in_Shadow_Position_X[n], in_Shadow_Position_Y[n], in_Shadow_Position_Z[n]);
				float shadow_sphere_distance = length(shadow_sphere_position - light_position);
				
				// Check if World Position to calculate Shade is behind Shadow Sphere relative to Light Source
				if (shadow_sphere_distance > light_source_distance)
				{
					continue;
				}
				
				// Calculate Cumulative Shadow at World Position
				float sha = shadow(in_scatter_point, normalize(light_source_direction), in_Light_Emitter_Size[l], light_source_distance, shadow_sphere_position, in_Shadow_Radius[n]);
				shadows = max(shadows, sha);
			}
			
			// Calculate Light Source Ray's Optical Depth at Scattering Sample Point
			float light_source_ray_length = raySphere(u_fsh_PlanetPosition, u_fsh_AtmosphereRadius, in_scatter_point, -light_direction).y;
			float light_source_ray_optical_depth = opticalDepth(in_scatter_point, -light_direction, light_source_ray_length);
			
			// Calculate View Ray's Optical Depth at Scattering Sample Point
			view_ray_optical_depth = opticalDepth(point_in_atmosphere, camera_view_vector, step_size * float(i));
			
			// Find Atmosphere's Local Density at Scattering Sample Point
			float local_density = densityAtPoint(in_scatter_point);
			
			// Calculate Transmittance of Light at Scattering Sample Point
			vec3 transmittance = exp(-(light_source_ray_optical_depth + view_ray_optical_depth + shadows) * u_AtmosphereScatteringCoefficients);
			
			// Add Transmittance of Light to Total Atmosphere Light Visible at the given Pixel based on Local Density of Atmosphere at Scattering Sample Point
			in_scattered_light += local_density * transmittance * light_source_fade;
			
			// Increment Scattering Sample Point by Ray Marching Step Size in Direction of View Vector
			in_scatter_point += camera_view_vector * step_size;
		}
		
		// Normalize Total Atmosphere Light Visible at the given Pixel
		in_scattered_light *= u_AtmosphereScatteringCoefficients * light_source_intensity_multiplier * in_Light_Intensity[l] * (step_size / u_fsh_AtmosphereRadius);
		
		// Attenuate brightness of light reflected from Celestial Body's Surface
		float brightness_adaption = dot(in_scattered_light, vec3(1.0)) * brightness_adaption_strength;
		float brightness_sum = view_ray_optical_depth * light_source_intensity_multiplier * in_Light_Intensity[l] * reflected_light_out_scatter_strength + brightness_adaption;
		float reflected_light_strength = exp(-brightness_sum);
		float hdr_strength = max(min((dot(diffuse_color.rgb, vec3(1.0)) / 3.0) - 1.0, 1.0), 0.0);
		reflected_light_strength = mix(reflected_light_strength, 1.0, hdr_strength);
		vec3 reflected_light = diffuse_color.rgb * reflected_light_strength;
		
		// Add Light Visible from Surface of Atmosphere
		atmosphere_light += in_scattered_light + reflected_light;
	}
	
	// Calculate Dithered & Noise Atmosphere Light
	vec3 atmosphere_light_dithered = dither(v_vSurfaceUV * blue_noise_ditering_scale * vec2(1.0, in_CameraDimensions.y / in_CameraDimensions.x), u_NoiseTime, atmosphere_light);
	vec3 atmosphere_light_noise = atmosphere_light + blue_noise;
	
	// Calculate Light Color
	vec3 light_color = diffuse_color.rgb + mix(atmosphere_light_dithered, atmosphere_light_noise, 0.5);
	
	// Calculate Light Alpha
	float light_alpha = min(pow(atmosphere_raycast.y / (2.0 * u_fsh_AtmosphereRadius), 6.0) * 5.0 + (surface_mask == 0.0 ? 0.0 : 1.0), 1.0);
	
	// Render Lit Atmosphere, Diffuse, and Emissive Fragment Color Value
	gl_FragData[0] = vec4(light_color, light_alpha);
	gl_FragData[1] = vec4(planet_bloom_diffuse, diffuse_color.a);
	gl_FragData[2] = vec4(vec3(planet_bloom_emissive), diffuse_color.a);
}

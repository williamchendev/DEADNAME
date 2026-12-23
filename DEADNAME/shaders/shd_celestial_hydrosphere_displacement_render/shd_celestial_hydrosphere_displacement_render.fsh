//
// Planet Hydrosphere Displacement Map fragment shader meant for Inno's Solar System Overworld
//

// Spherical Gerstner Wave Displacement Map Shader based on Florian Michelic's "Real-Time Rendering of Procedurally Generated Planets"

// Hydrosphere Properties
#define MAX_WAVES 32

// Temporal Properties
uniform float u_Time;

// Water Properties
uniform float u_HydrosphereRadius;

// Wave Properties
uniform int u_Waves;						// Number of Waves Active
uniform float u_WaveNoiseLength;			// 
uniform vec3 u_WaveOrigin[MAX_WAVES];		// Normalized Sphere Vector representing the Origin of the Wave's Radial Propagation
uniform float u_WaveAmplitude[MAX_WAVES];	// World (Pixel) Height of the Wave's Amplitude
uniform float u_WaveFrequency[MAX_WAVES];	// World (Pixel) Height of the Wave's Arc Length
uniform float u_WavePhase[MAX_WAVES];		// Controls the Wave's Speed
uniform float u_WaveSteepness[MAX_WAVES];	// Controls the sharpness of the Wave's Crests

// Polar Fade Properties					// AS A RULE FOR POLAR FADE TO WORK CORRECTLY: [ 0.0 < e0 < e1 ]
uniform float u_PoleFade_e0;				// E0 Polar Fading Value meant to prevent Loops within the Wave Crests scaling across the Wave's Poles
uniform float u_PoleFade_e1;				// E1 Polar Fading Value meant to prevent Loops within the Wave Crests scaling across the Wave's Poles

// Interpolated Texture UVs
varying vec2 v_vTexcoord;

// Constants
const float Pi = 3.14159265359;

const float gravity = 9.81;

const float pseudo_zero = 0.000001;

const float wave_noise_intensity = 1.0;
const vec3 wave_noise_position_offset = vec3(17.3, 31.7, 53.1);

// Trigonometry Functions
// returns the angle in the plane (in radians) between the positive x-axis and the ray from (0, 0) to the point (x, y)
float atan2(float y, float x)
{
	float t0, t1, t2, t3, t4;
	
	t3 = abs(x);
	t1 = abs(y);
	t0 = max(t3, t1);
	t1 = min(t3, t1);
	t3 = 1.0 / t0;
	t3 = t1 * t3;
	
	t4 = t3 * t3;
	t0 =         - 0.013480470;
	t0 = t0 * t4 + 0.057477314;
	t0 = t0 * t4 - 0.121239071;
	t0 = t0 * t4 + 0.195635925;
	t0 = t0 * t4 - 0.332994597;
	t0 = t0 * t4 + 0.999995630;
	t3 = t0 * t3;
	
	t3 = (abs(y) > abs(x)) ? 1.570796327 - t3 : t3;
	t3 = (x < 0.0) ?  3.14159265359 - t3 : t3;
	t3 = (y < 0.0) ? -t3 : t3;
	
	return t3;
}

// Rotation Functions
// Rotates a normalized sphere vector in the direction of the given (x, z) direction tangent to the point on the sphere by the given angle in radians
vec3 rotate_sphere_vector_direction(vec3 sphere_vector, vec3 direction, float rad)
{
	// Convert 2D (x, z) direction to 3D 
	//vec3 sphere_direction = vec3(direction.x, 0.0, direction.y);
	vec3 sphere_direction = direction;
	
	// Project onto tangent plane
	vec3 tangent = sphere_direction - sphere_vector * dot(sphere_direction, sphere_vector);
	
	// Return the vector rotated along the sphere
	return sphere_vector * cos(rad) + tangent * sin(rad);
}

// Noise Functions
// Hash function for pseudo-random values
vec3 hash(vec3 p)
{
	vec3 p0 = vec3(dot(p, vec3(127.1, 311.7,  74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p0) * 43758.5453123) * 2.0 - 1.0;
}

// 3D gradient noise, output within -1 to 1
float noise(vec3 p)
{
	vec3 i = floor(p);
	vec3 f = fract(p);

	// Quintic fade curve (smooth first and second derivatives)
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);

	// Dot each corner's gradient with the offset from that corner
	float n000 = dot(hash(i + vec3(0.0, 0.0, 0.0)), f - vec3(0.0, 0.0, 0.0));
	float n100 = dot(hash(i + vec3(1.0, 0.0, 0.0)), f - vec3(1.0, 0.0, 0.0));
	float n010 = dot(hash(i + vec3(0.0, 1.0, 0.0)), f - vec3(0.0, 1.0, 0.0));
	float n110 = dot(hash(i + vec3(1.0, 1.0, 0.0)), f - vec3(1.0, 1.0, 0.0));
	float n001 = dot(hash(i + vec3(0.0, 0.0, 1.0)), f - vec3(0.0, 0.0, 1.0));
	float n101 = dot(hash(i + vec3(1.0, 0.0, 1.0)), f - vec3(1.0, 0.0, 1.0));
	float n011 = dot(hash(i + vec3(0.0, 1.0, 1.0)), f - vec3(0.0, 1.0, 1.0));
	float n111 = dot(hash(i + vec3(1.0, 1.0, 1.0)), f - vec3(1.0, 1.0, 1.0));
	
	// Trilinear blend using the fade curve
	return mix(mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y), mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y), u.z);
}

// Fragment Shader
void main() 
{
	// Find Longitude & Latitude from Sphere UV
	float longitude = (0.5 - v_vTexcoord.x) * 2.0 * Pi;
	float latitude = (0.5 - v_vTexcoord.y) * Pi;
	
	// Calculate UV's Sphere Local Vector
	float horizontal_radius = cos(latitude);
	vec3 temp_sphere_local_vector = vec3(horizontal_radius * -sin(longitude), -sin(latitude), horizontal_radius * -cos(longitude));
	
	// Find Sphere Local Vector's Tangent Vectors
	vec3 local_tangent_east = vec3(-temp_sphere_local_vector.z, 0.0, temp_sphere_local_vector.x);
	vec3 local_tangent_north = cross(local_tangent_east, temp_sphere_local_vector);
	
	// Establish Trochoidal Waveform Variables
	vec3 radial = vec3(0.0);
	vec3 tangent = vec3(0.0);
	float normal_radial = 0.0;
	vec3 normal_tangent = vec3(0.0);
	
	// Calculate Spherical Trochoidal/Gerstner Waveform
	for (int i = 0; i < MAX_WAVES; i++)
	{
		// Exit Loop if wave index is beyond Wave Count
		if (i >= u_Waves)
		{
			break;
		}
		
		// Calculate Sphere Vector to Wave's Origin Dot Product
		float sphere_vector_to_origin_dot = clamp(dot(temp_sphere_local_vector, u_WaveOrigin[i]), -1.0, 1.0);
		
		// Calculate Wave's Direction to Sphere Vector
		vec3 direction_raw = temp_sphere_local_vector * sphere_vector_to_origin_dot - u_WaveOrigin[i];
		float direction_length = length(direction_raw);
		vec3 direction = direction_length > pseudo_zero ? direction_raw / direction_length : vec3(0.0);
		
		// Calculate Arc Length from the Wave's Origin
		float theta = acos(sphere_vector_to_origin_dot);
		float arc_length = theta * u_HydrosphereRadius;
		
		// Calculate Noise Sample Position movement along the Wave's great circle propagation by the distance the Wave has travelled
		vec3 noise_point = temp_sphere_local_vector;
		float sin_theta = sin(theta);
		
		if (sin_theta > pseudo_zero)
		{
			// Unit tangent at the origin pointing toward this vertex
			vec3 to_vertex = (temp_sphere_local_vector - sphere_vector_to_origin_dot * u_WaveOrigin[i]) / sin_theta;
			float theta_shifted = theta + u_WavePhase[i] * u_Time / (u_WaveFrequency[i] * u_HydrosphereRadius);
			noise_point = cos(theta_shifted) * u_WaveOrigin[i] + sin(theta_shifted) * to_vertex;
		}
		
		// Scale so the noise features are u_WaveNoiseLength wavelengths wide (e.g. 4.0), and decorrelate each wave
		float noise_scale = u_HydrosphereRadius * u_WaveFrequency[i] / (2.0 * Pi * u_WaveNoiseLength);
		float wave_noise = clamp(noise(noise_point * noise_scale + float(i) * wave_noise_position_offset) * 0.5 + 0.5, 0.0, 1.0);
		float wave_noise_scaled = wave_noise * wave_noise_intensity + 1.0 - wave_noise_intensity;
		
		// Calculate Steepness with Polar Fade applied to avoid Wave Crest Loops
		float fade_steepness = u_WaveSteepness[i] * smoothstep(u_PoleFade_e0, u_PoleFade_e1, 1.0 - abs(sphere_vector_to_origin_dot));
		
		// Calculate Wave
		float wave = u_WaveFrequency[i] * arc_length + u_WavePhase[i] * u_Time;
		float wave_sin = sin(wave);
		float wave_cos = cos(wave);
		
		//radial += u_WaveAmplitude[i] * wave_sin * temp_sphere_local_vector;
		//radial += (u_WaveAmplitude[i] * wave_sin + fade_steepness * wave_noise * wave_noise_intensity - fade_steepness * wave_noise_intensity * 0.5) * temp_sphere_local_vector;
		radial += u_WaveAmplitude[i] * wave_sin * wave_noise_scaled * temp_sphere_local_vector;
		tangent += fade_steepness * u_WaveAmplitude[i] * wave_cos * direction;
		
		normal_radial += fade_steepness * u_WaveAmplitude[i] * u_WaveFrequency[i] * wave_sin;
		normal_tangent += direction * u_WaveAmplitude[i] * u_WaveFrequency[i] * wave_cos;
	}
	
	// Establish Spherical Trochoidal/Gerstner Waveform's Displacement & Normal Vectors
	vec3 wave_displacement = radial + tangent;
	//vec3 wave_normal = normalize(temp_sphere_local_vector - temp_sphere_local_vector * normal_radial - normal_tangent);
	
	// Calculate Displacement in Tangent Space
	//vec3 tangent_displacement = local_tangent_east * wave_displacement.x + temp_sphere_local_vector * wave_displacement.y + local_tangent_north * wave_displacement.z;
	
	//float wave_noise = noise(rotate_sphere_vector_direction(temp_sphere_local_vector * 0.5, wave_direction, u_Time * u_WaveSpeed[i]));
	
	// Render Wave Displacement Value to Surface Texture
	gl_FragColor = vec4(wave_displacement * 0.5 + 0.5, 1.0);
}


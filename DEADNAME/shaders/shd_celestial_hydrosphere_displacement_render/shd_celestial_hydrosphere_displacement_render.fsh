//
// Celestial Hydrosphere Displacement Map fragment shader meant for Inno's Solar System Overworld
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
uniform float u_WaveNoiseLength;			// Wave's Gradient Noise Wavelength
uniform float u_WaveNoiseIntensity;			// Wave's Noise Intensity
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

const vec3 wave_noise_position_offset = vec3(17.3, 31.7, 53.1);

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
	
	// Establish Trochoidal Waveform Variables
	vec3 radial = vec3(0.0);
	vec3 tangent = vec3(0.0);
	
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
		
		// Calculate Steepness with Polar Fade applied to avoid Wave Crest Loops
		float fade_steepness = u_WaveSteepness[i] * smoothstep(u_PoleFade_e0, u_PoleFade_e1, 1.0 - abs(sphere_vector_to_origin_dot));
		
		// Scale so the noise features are u_WaveNoiseLength wavelengths wide (e.g. 4.0), and decorrelate each wave
		float noise_scale = u_HydrosphereRadius * u_WaveFrequency[i] / (2.0 * Pi * u_WaveNoiseLength);
		float wave_noise = clamp(noise(noise_point * noise_scale + float(i) * wave_noise_position_offset) * 0.5 + 0.5, 0.0, 1.0);
		float amplitude = u_WaveAmplitude[i] * (wave_noise * u_WaveNoiseIntensity + 1.0 - u_WaveNoiseIntensity);
		
		// Calculate Wave
		float wave = u_WaveFrequency[i] * arc_length + u_WavePhase[i] * u_Time;
		float wave_sin = sin(wave);
		float wave_cos = cos(wave);
		
		radial += amplitude * wave_sin * temp_sphere_local_vector;
		tangent += fade_steepness * amplitude * wave_cos * direction;
	}
	
	// Establish Spherical Trochoidal/Gerstner Waveform's Displacement & Normal Vectors
	vec3 wave_displacement = radial + tangent;
	
	// Render Wave Displacement Value to Surface Texture
	gl_FragColor = vec4(wave_displacement * 0.5 + 0.5, 1.0);
}


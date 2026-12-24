//
// (Multi Render Target) Forward Rendered Lit Planet Hydrosphere vertex shader meant for Inno's Solar System Overworld
//

// Hydrosphere Properties
#define MAX_WAVES 32

// Vertex Buffer Properties
attribute vec3 in_Position; // (x, y, z)
attribute vec4 in_Colour; // (r, g, b, a)
attribute vec2 in_Elevation; // (u, v)

// Camera Properties
uniform vec3 in_vsh_CameraPosition;

// Planet Properties
uniform float u_PlanetRadius;
uniform float u_vsh_PlanetElevation;
uniform vec3 u_PlanetPosition;
uniform vec3 u_PlanetEulerAngles;

// Ocean Properties
uniform float u_vsh_PlanetOceanElevation;

uniform float u_HydrosphereRadius;

uniform float u_Time;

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

// Atmosphere Properties
uniform float u_vsh_AtmosphereRadius;

// Interpolated Color, Normal, Ocean Normal, Position, Sphere Texture, Camera View Vector, Planet Elevation, and Depth
varying vec4 v_vColour;
varying vec3 v_vNormal;
varying vec3 v_vOceanNormal;
varying vec3 v_vPosition;
varying vec3 v_vTexVector;
varying float v_vPlanetElevation;
varying float v_vDepth;

// Constants
const float Pi = 3.14159265359;

const float gravity = 9.81;

const vec3 inverse_vertical_vector = vec3(1.0, -1.0, 1.0);

const float pseudo_zero = 0.000001;

const vec3 wave_noise_position_offset = vec3(17.3, 31.7, 53.1);

const float ocean_waves_normal_strength = 0.25;
const float ocean_waves_uv_strength = 0.075;

// Rotation Matrix Functions
mat3 eulerRotationMatrix(vec3 euler_angles) 
{
	// Convert Euler Angles from Degrees to Radians
	float roll = radians(euler_angles.x);
	float pitch = radians(euler_angles.y);
	float yaw = radians(euler_angles.z);
	
	// Pre-calculate Sin and Cos values
	float cr = cos(roll);
	float sr = sin(roll);
	float cp = cos(pitch);
	float sp = sin(pitch);
	float cy = cos(yaw);
	float sy = sin(yaw);
	
	// Build rotation matrix (Tait–Bryan YZX order - pitch, yaw, roll)
	mat3 rotMatrix;
	
	rotMatrix[0][0] =  cp * cy;
	rotMatrix[0][1] =  sy;
	rotMatrix[0][2] = -cy * sp;
	
	rotMatrix[1][0] =  sp * sr - cp * cr * sy;
	rotMatrix[1][1] =  cy * cr;
	rotMatrix[1][2] =  cp * sr + cr * sp * sy;
	
	rotMatrix[2][0] =  cr * sp + cp * sy * sr;
	rotMatrix[2][1] = -cy * sr;
	rotMatrix[2][2] =  cp * cr - sp * sy * sr;
	
	/*
	// Inverse Rotation Matrix ^^^
	
	rotMatrix[0][0] = cp * cy;
	rotMatrix[0][1] = sp * sr - cp * cr * sy;
	rotMatrix[0][2] = cr * sp + cp * sy * sr;
	
	rotMatrix[1][0] = sy;
	rotMatrix[1][1] = cy * cr;
	rotMatrix[1][2] = -cy * sr;
	
	rotMatrix[2][0] = -cy * sp;
	rotMatrix[2][1] = cp * sr + cr * sp * sy;
	rotMatrix[2][2] = cp * cr - sp * sy * sr;
	*/
	
	// Return Rotation Matrix
	return rotMatrix;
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

// Vertex Shader
void main() 
{
	// Create Rotation Matrix of Planet from Planet's Euler Angle Rotation
	mat3 planet_rotation_matrix = eulerRotationMatrix(u_PlanetEulerAngles);
	
	//
	vec3 temp_sphere_local_vector = in_Position * inverse_vertical_vector;
	
	//
	//vec3 local_tangent_east = vec3(-in_Position.z, 0.0, in_Position.x);
	//vec3 local_tangent_north = cross(local_tangent_east, in_Position);
	
	// Sphere UV Calculation
	vec2 sphere_uv = vec2(0.5 - atan(-in_Position.x, -in_Position.z) / (2.0 * Pi), 0.5 - asin(-in_Position.y) / Pi);
	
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
		
		normal_radial += fade_steepness * amplitude * u_WaveFrequency[i] * wave_sin;
		normal_tangent += direction * amplitude * u_WaveFrequency[i] * wave_cos;
	}
	
	// Establish Spherical Trochoidal/Gerstner Waveform's Displacement & Normal Vectors
	vec3 wave_displacement = radial + tangent;
	vec3 wave_normal = normalize(temp_sphere_local_vector - temp_sphere_local_vector * normal_radial - normal_tangent);
	
	//
	vec3 ocean_wave_local_vector = 2.5 * (in_Elevation.x > u_vsh_PlanetOceanElevation ? vec3(0.0) : wave_displacement)  * inverse_vertical_vector;
	vec3 ocean_wave_rotated_local_vector = ocean_wave_local_vector * planet_rotation_matrix;
	
	//
	vec3 planet_local_vector = in_Position * inverse_vertical_vector;
	vec3 planet_rotated_local_vector = planet_local_vector * planet_rotation_matrix;
	vec3 planet_rotated_local_vector_elevation = planet_rotated_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation));
	
	planet_rotated_local_vector_elevation += ocean_wave_rotated_local_vector;
	
	// Calculate Planet's Object Space Vertex Position
	//vec4 planet_object_space_position = vec4(planet_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation)), 1.0);
	vec4 planet_object_space_position = vec4((planet_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation))) + ocean_wave_local_vector, 1.0);
	
	// Interpolated Color, Normal, Position, and Sphere Texture Vector
	v_vColour = in_Colour;
	v_vNormal = planet_rotated_local_vector;
	//v_vOceanNormal = normalize(planet_rotated_local_vector + vec3(ocean_wave_vertical_displacement * ocean_waves_normal_strength));
	//v_vOceanNormal = normalize(planet_rotated_local_vector);
	v_vOceanNormal = normalize(planet_rotated_local_vector + vec3(((wave_normal * inverse_vertical_vector) * planet_rotation_matrix) * ocean_waves_normal_strength));
	v_vPosition = planet_rotated_local_vector_elevation + u_PlanetPosition;
	//v_vTexVector = normalize(in_Position + vec3(ocean_wave_vertical_displacement * ocean_waves_uv_strength) + ocean_wave_horizontal_displacement * ocean_waves_uv_strength);
	v_vTexVector = normalize(in_Position);
	
	// Interpolated Planet Elevation
	v_vPlanetElevation = in_Elevation.x * u_vsh_PlanetElevation;
	
	// Interpolated Depth of Elevated Vertex Position relative to Camera's Viewing Orientation and the Radius of Atmosphere
	vec3 camera_view_direction = normalize(v_vPosition - in_vsh_CameraPosition);
	v_vDepth = dot(camera_view_direction, planet_rotated_local_vector_elevation / u_vsh_AtmosphereRadius) * u_vsh_AtmosphereRadius + u_vsh_AtmosphereRadius;
	
	// Set Vertex Positions
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * planet_object_space_position;
}

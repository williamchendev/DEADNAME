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

uniform float u_PlanetOcean_WaveTime;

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

const vec3 inverse_vertical_vector = vec3(1.0, -1.0, 1.0);

const float ocean_waves_normal_strength = 0.5;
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

// Vertex Shader
void main() 
{
	// Create Rotation Matrix of Planet from Planet's Euler Angle Rotation
	mat3 planet_rotation_matrix = eulerRotationMatrix(u_PlanetEulerAngles);
	
	//
	vec3 local_tangent_east = vec3(-in_Position.z, 0.0, in_Position.x);
	vec3 local_tangent_north = cross(local_tangent_east, in_Position);
	
	// Sphere UV Calculation
	vec2 sphere_uv = vec2(0.5 - atan(-in_Position.x, -in_Position.z) / (2.0 * Pi), 0.5 - asin(-in_Position.y) / Pi);
	
	// Calculate Trochoidal Waveform Height
	//vec3 ocean_wave_displacement = texture2D(gm_DisplacementMap, sphere_uv).xyz * 2.0 - 1.0;
	
	// Calculate Ocean Height with Wave Displacement
	//float ocean_height = (ocean_wave_vertical_displacement / u_vsh_PlanetElevation) + u_vsh_PlanetOceanElevation;
	
	// Calculate Planet's Local Vector, Rotated Local Vector, and Local Elevation Vector relative to Origin
	//vec3 planet_local_vector = (in_Position + ocean_wave_horizontal_displacement) * inverse_vertical_vector;
	//vec3 planet_rotated_local_vector = planet_local_vector * planet_rotation_matrix;
	//vec3 planet_rotated_local_vector_elevation = planet_rotated_local_vector * (u_PlanetRadius + (ocean_height * u_vsh_PlanetElevation));
	
	//
	vec3 planet_local_vector = in_Position * inverse_vertical_vector;
	vec3 planet_rotated_local_vector = planet_local_vector * planet_rotation_matrix;
	vec3 planet_rotated_local_vector_elevation = planet_rotated_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation));
	
	planet_rotated_local_vector_elevation += 5.0 * ocean_wave_displacement * inverse_vertical_vector * planet_rotation_matrix;
	
	// Calculate Planet's Object Space Vertex Position
	//vec4 planet_object_space_position = vec4(planet_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation)), 1.0);
	vec4 planet_object_space_position = vec4((planet_local_vector * (u_PlanetRadius + (u_vsh_PlanetOceanElevation * u_vsh_PlanetElevation))) + 5.0 * ocean_wave_displacement * inverse_vertical_vector, 1.0);
	
	// Interpolated Color, Normal, Position, and Sphere Texture Vector
	v_vColour = in_Colour;
	v_vNormal = planet_rotated_local_vector;
	//v_vOceanNormal = normalize(planet_rotated_local_vector + vec3(ocean_wave_vertical_displacement * ocean_waves_normal_strength));
	v_vOceanNormal = normalize(planet_rotated_local_vector);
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

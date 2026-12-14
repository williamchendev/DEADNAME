//
// (Multi Render Target) Planetary Decal Sprite vertex shader for Inno's Solar System Overworld
//

// Vertex Buffer Properties
attribute vec3 in_Position;			// (x, y, z)
//attribute vec4 in_Colour;			// (r, g, b, a)
//attribute vec2 in_TextureCoord;		// (u, v)

// Uniform Decal Properties
uniform vec3 in_DecalPosition;

// Uniform Sprite Properties
uniform float in_Sprite_UVs[8];
uniform float in_Sprite_HorizontalOffset[2];
uniform float in_Sprite_VerticalOffset[2];

// Uniform Surface Size Properties
uniform vec2 in_SurfaceSize;

// Interpolated Color & Texture UVs
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

// Constants
const float Pi = 3.14159265359;

// Trigonometry Functions
// returns the angle in the plane (in radians) between the positive x-axis and the ray from (0, 0) to the point (x, y)
float arctan2(float y, float x)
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

// returns the angle (in radians) whose sine is x
float arcsin(float x)
{
	float a = min(abs(x), 1.0);
	
	float t = -0.0187293;
	t = t * a + 0.0742610;
	t = t * a - 0.2121144;
	t = t * a + 1.5707288;
	
	return sign(x) * (1.570796327 - sqrt(1.0 - a) * t);
}

// Vertex Shader
void main()
{
	// Find the Decal's Sprite UV and Sprite Center Position on the Planet's Equirectangular Projection Surface
	vec2 sprite_uv = vec2(0.5 - atan(-in_DecalPosition.x, -in_DecalPosition.z) / (2.0 * Pi), 0.5 - asin(in_DecalPosition.y) / Pi);
	vec2 sprite_center = (sprite_uv + vec2(in_Position.z, 0.0)) * in_SurfaceSize;
	
	// Vertex Offset
	vec2 vertex_offset = vec2(in_Sprite_HorizontalOffset[int(in_Position.x)], in_Sprite_VerticalOffset[int(in_Position.y)]);
	
	// Surface UVs
	vec2 surface_uv = (vertex_offset + sprite_center) / in_SurfaceSize;
	
	// Equirectangular Projection Vertex Position
	float half_width = in_SurfaceSize.x * 0.5;
	float latitude_scale = max(sin(surface_uv.y * Pi), 0.0001);
	float equirectangular_projection_horizontal_vertex_position = sprite_center.x + clamp(vertex_offset.x / latitude_scale, -half_width, half_width);
	
    // Interpolated Colors & Texture UVs
	v_vColour = vec4(1.0);
	//v_vColour = in_Colour;
	v_vTexcoord = vec2(in_Sprite_UVs[int(in_Position.x * 2.0)], in_Sprite_UVs[int(1.0 + (in_Position.y * 2.0))]);
	//v_vTexcoord = in_TextureCoord;
	
	// Set Vertex Positions
    vec4 object_space_pos = vec4( equirectangular_projection_horizontal_vertex_position, sprite_center.y + vertex_offset.y, 0.0, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
}


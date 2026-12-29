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


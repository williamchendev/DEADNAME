//
// Celestial Hydrosphere Displacement Map vertex shader meant for Inno's Solar System Overworld
//

// Vertex Buffer Properties
attribute vec2 in_Position; // (x, y)

// Texture Size Settings
uniform vec2 u_TextureSize;

// Interpolated UV
varying vec2 v_vTexcoord;

// Vertex Shader
void main() 
{
	// Set Interpolated UV from Square's Vertex Position (with the Y Position Inverted)
	v_vTexcoord = vec2(in_Position.x, 1.0 - in_Position.y);
	
	// Set Vertex Positions
	vec4 object_space_pos = vec4(in_Position.x * u_TextureSize.x, in_Position.y * u_TextureSize.y, 0.0, 1.0);
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
}


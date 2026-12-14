//
// (Multi Render Target) Planet Microclimate Diffuse & Roughness Sprite Render vertex shader for Inno's Solar System Overworld
//

// Vertex Buffer Properties
attribute vec3 in_Position;				// (x, y, z)

// Vertex Shader
void main()
{
    // Set Vertex Positions
    vec4 object_space_pos = vec4( in_Position.x, in_Position.y, in_Position.z, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
}


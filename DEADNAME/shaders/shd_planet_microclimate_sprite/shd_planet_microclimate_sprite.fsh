//
// (Multi Render Target) Planet Microclimate Diffuse & Roughness Sprite Render fragment shader for Inno's Solar System Overworld
//

// Diffuse & Roughness
uniform vec3 u_Diffuse;
uniform float u_Roughness;

// Fragment Shader
void main()
{
    gl_FragData[0] = vec4(u_Diffuse, 1.0);
	gl_FragData[1] = vec4(u_Roughness, 0.0, 0.0, 1.0);
}


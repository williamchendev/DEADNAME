//
// (Multi Render Target) Planetary Decal Sprite fragment shader for Inno's Solar System Overworld
//

// Interpolated Color & Texture UVs
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

// Fragment Shader
void main()
{
	// Establish Final Unlit Color from Engine Color and Sprite Texture Color Sample
    vec4 diffuse_color = v_vColour * texture2D( gm_BaseTexture, v_vTexcoord );
	
	// (Multiple Render Targets) Render Decal Diffuse, Roughness, and Emissive Fragment Values
	gl_FragData[0] = diffuse_color;
	gl_FragData[1] = vec4(0.0, 0.0, 0.0, 0.0);
	//gl_FragData[2] = diffuse_color;
}


//
// Celestial Hydrosphere Final Foam Render fragment shader meant for Inno's Solar System Overworld
//

// Temporal Properties
uniform float u_Time;
uniform float u_DeltaTime;

//
uniform float u_FoamDecay;
uniform float u_FoamHorizontalMovementSpeed;

//
uniform sampler2D in_Ocean_Foam_History;
uniform sampler2D in_Ocean_Foam_Current;

// Interpolated Texture UVs
varying vec2 v_vTexcoord;

// Fragment Shader
void main()
{
	// Calculate Foam Texture Value with Ocean's Wrapped Horizontal Movement
	float foam_texture = texture2D(gm_BaseTexture, vec2(mod(v_vTexcoord.x + u_Time * u_FoamHorizontalMovementSpeed, 1.0), v_vTexcoord.y)).r;
	
	// 
	float foam_history = texture2D(in_Ocean_Foam_History, v_vTexcoord).r;
	float foam_current = texture2D(in_Ocean_Foam_Current, v_vTexcoord).r;
	
	//
	foam_history *= exp(u_FoamDecay * u_DeltaTime);
	foam_history = max(foam_history, 0.0);
	
	// 
	float foam = max(foam_history, foam_current) * foam_texture;
	
	// Render Final Foam Value to Foam Surface
	gl_FragColor = vec4(vec3(foam), 1.0);
}


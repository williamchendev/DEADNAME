//
// Celestial Hydrosphere Final Foam Render fragment shader meant for Inno's Solar System Overworld
//

// Temporal Properties
uniform float u_DeltaTime;

// Foam Properties
uniform float u_FoamDecay;

// Foam Map Textures
uniform sampler2D in_Ocean_Foam_History;
uniform sampler2D in_Ocean_Foam_Current;

// Interpolated Texture UVs
varying vec2 v_vTexcoord;

// Fragment Shader
void main()
{
	// Find the Foam History and Foam Current Values at the given Pixel
	float foam_history = texture2D(in_Ocean_Foam_History, v_vTexcoord).r;
	float foam_current = texture2D(in_Ocean_Foam_Current, v_vTexcoord).r;
	
	// Apply Foam Temporal Decay to the Historical Foam Value
	foam_history *= exp(u_FoamDecay * u_DeltaTime);
	foam_history = max(foam_history, 0.0);
	
	// Combine the Foam History and Foam Current Values by calculating their Maximum
	float foam = max(foam_history, foam_current);
	
	// Render Final Foam Value to Foam Surface
	gl_FragColor = vec4(vec3(foam), 1.0);
}


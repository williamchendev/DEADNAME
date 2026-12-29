//
// Forward Rendered Sun fragment shader meant for Inno's Solar System Overworld
//

// Interpolated Color, Normal, Position, and Sphere Texture Vector
varying vec4 v_vColour;
varying vec3 v_vNormal;
varying vec3 v_vPosition;
varying vec3 v_vTexVector;

// Constants
const float Pi = 3.14159265359;

// Fragment Shader
void main() 
{
	// Sphere UV Calculation
	vec2 sphere_uv = vec2(0.5 - atan(-v_vTexVector.x, -v_vTexVector.z) / (2.0 * Pi), 0.5 - asin(-v_vTexVector.y) / Pi);
	
	// Establish Diffuse Texture Color at Sphere UV
	vec4 diffuse_color = texture2D(gm_BaseTexture, sphere_uv);
	
	// (Multiple Render Targets) Render Lit Sphere, Diffuse, and Emissive
	gl_FragData[0] = v_vColour;
	gl_FragData[1] = v_vColour;
	gl_FragData[2] = vec4(vec3(1.0), v_vColour.a);
}

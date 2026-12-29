//
// Basic Unlit Sphere fragment shader meant to test rendering 3D models
//

// Interpolated Color, Normal, & Texture UVs
varying vec3 v_vNormal;
varying vec4 v_vColour;

// Constants
const float Pi = 3.14159265359;

// Fragment Shader
void main() 
{
	// Sphere UV Calculation
	vec2 Texcoord = vec2(0.5 - atan(-v_vNormal.x, -v_vNormal.z) / (2.0 * Pi), 0.5 - asin(-v_vNormal.y) / Pi);
	
	// Diffuse Texture Color
	vec4 Diffuse = texture2D(gm_BaseTexture, Texcoord);
	
	// Draw Sphere
	gl_FragColor = v_vColour * Diffuse;
}
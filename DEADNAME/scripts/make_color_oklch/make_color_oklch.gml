/// @function make_color_oklch(lightness, chroma, hue);
/// @description Generates a Color using OKLCH Color Space based on the given Lightness, Chroma, and Hue values
/// @param {real} lightness Perceptual Lightness, ranging from 0 (pure black) to 1 (reference white)
/// @param {real} chroma Chromatic Intensity, with values from 0 (achromatic) to 0.37 (chromatic, but the upper limit of chromatic intensity depends on the hue)
/// @param {real} hue Hue Angle in a color wheel, denoted as degrees (0 to 360)
/// @returns {color} Returns a Color (converting the original OKLCH Color to Linear RGB to be compatible with Gamemaker)
function make_color_oklch(lightness, chroma, hue)
{
	// Convert hue from degrees to radians
	var temp_h = degtorad(hue);
	
	// Convert OKLCH to OKLAB Color Space
	var temp_ha = chroma * cos(temp_h);
	var temp_hb = chroma * sin(temp_h);
	
	// OKLAB Color Space to LMS Color Space
	var temp_l = power(lightness + 0.3963377774 * temp_ha + 0.2158037573 * temp_hb, 3);
	var temp_m = power(lightness - 0.1055613458 * temp_ha - 0.0638541728 * temp_hb, 3);
	var temp_s = power(lightness - 0.0894841775 * temp_ha - 1.2914855480 * temp_hb, 3);
	
	// LMS Color Space to Linear RGB
	var temp_r = 4.0767416621 * temp_l - 3.3077115913 * temp_m + 0.2309699292 * temp_s;
	var temp_g = -1.2684380046 * temp_l + 2.6097574011 * temp_m - 0.3413193965 * temp_s;
	var temp_b = -0.0041960863 * temp_l - 0.7034186147 * temp_m + 1.7076147010 * temp_s;
	
	temp_r = clamp(temp_r, 0, 1);
	temp_g = clamp(temp_g, 0, 1);
	temp_b = clamp(temp_b, 0, 1);
	
	temp_r = temp_r <= 0.0031308 ? 12.92 * temp_r : 1.055 * power(temp_r, 0.416666666667) - 0.055;
	temp_g = temp_g <= 0.0031308 ? 12.92 * temp_g : 1.055 * power(temp_g, 0.416666666667) - 0.055;
	temp_b = temp_b <= 0.0031308 ? 12.92 * temp_b : 1.055 * power(temp_b, 0.416666666667) - 0.055;
	
	// Clamp RGB values between 0 and 255
	temp_r = round(temp_r * 255);
	temp_g = round(temp_g * 255);
	temp_b = round(temp_b * 255);
	
	// Return as a Gamemaker Color Value
	return make_color_rgb(temp_r, temp_g, temp_b);
}


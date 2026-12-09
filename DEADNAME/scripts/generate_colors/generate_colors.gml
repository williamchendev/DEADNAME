/// @function generate_colors(colors);
/// @description Generates an array of unique Color Hex values using OKLCH Color Space, designed to be "aesthetically pleasing"
/// @param {int} colors The size of the returned array of unique Color Hex values
/// @returns {array<string>} Returns an array of unique Color Hex values
function generate_colors(colors) 
{
	// Check if Color Count is Zero or Lower
	if (colors <= 0)
	{
		// Return an Empty Colors Array
		return array_create(0);
	}
	
	// Establish Golden Angle
	var temp_golden_angle = 137.508;
	
	// Establish Empty Colors Array
	var temp_colors_array = array_create(0);
	
	// Populate Colors Array by generating a series of Colors in OKLCH
	var i = 0;
	var temp_colors_generated = 0;
	
	while (temp_colors_generated < colors)
	{
		// Generate Lightness, Chroma, and Hue from Index
		var temp_lightness = 0.65 + 0.15 * sin(i * 0.37);
		var temp_chroma = 0.075 + 0.10 * ((i * 0.61803398875) mod 1.0);
		var temp_hue = (temp_golden_angle * i) mod 360.0;
		
		// Convert Lightness, Chroma, and Hue to an OKLCH Color and then to a Color Hex Value
		var temp_color_hex = color_get_hex(make_color_oklch(temp_lightness, temp_chroma, temp_hue));
		
		// Check if Color Hex Value already exists in Colors Array
		if (array_get_index(temp_colors_array, temp_color_hex) != -1)
		{
			// Print Console Message that Color Hex Value was repeated and skip addition to Colors Array
			show_debug_message($"Generate Colors - Failed to Generate New Color at Index {i}");
		}
		else
		{
			// Index Color Hex Value into Colors Array
			array_push(temp_colors_array, temp_color_hex);
			
			// Increment Colors Generated Count
			temp_colors_generated++;
		}
		
		// Increment Index
		i++;
	}
	
	// Return Colors Array
	return temp_colors_array;
}


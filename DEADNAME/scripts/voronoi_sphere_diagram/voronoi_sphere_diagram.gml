/// @function voronoi_sphere_diagram(texture_size, file_name);
/// @description Generates a Voronoi Sphere Diagram Texture as a PNG image given the desired texture size and name of the file
/// @param {int} texture_size The Voronoi Sphere Diagram Texture's texture size
/// @param {real} cell_count The cell count used in the Voronoi Pattern generation
/// @param {string} file_name The name of the Voronoi Sphere Diagram Texture image file to save
function voronoi_sphere_diagram(texture_size = 1024, cell_count = 50, file_name = "voronoi_sphere_diagram") 
{
	// Reset Draw Alpha
	draw_set_alpha(1);
	
	// Create Square UV Vertex Format
	vertex_format_begin();
	vertex_format_add_position();
	var temp_square_uv_vertex_format = vertex_format_end();
	
	// Create Square UV Vertex Buffer
	var temp_square_uv_vertex_buffer = vertex_create_buffer();
	
	vertex_begin(temp_square_uv_vertex_buffer, temp_square_uv_vertex_format);
	
	vertex_position(temp_square_uv_vertex_buffer, -1, -1);
	vertex_position(temp_square_uv_vertex_buffer, 1, -1);
	vertex_position(temp_square_uv_vertex_buffer, -1, 1);
	
	vertex_position(temp_square_uv_vertex_buffer, 1, 1);
	vertex_position(temp_square_uv_vertex_buffer, -1, 1);
	vertex_position(temp_square_uv_vertex_buffer, 1, -1);
	
	vertex_end(temp_square_uv_vertex_buffer);
	vertex_freeze(temp_square_uv_vertex_buffer);
	
	// Create Voronoi Sphere Diagram Shader Indexes
	var temp_voronoi_sphere_diagram_texture_size_index = shader_get_uniform(shd_voronoi_sphere_diagram, "u_TextureSize");
	var temp_voronoi_sphere_diagram_cell_count_index = shader_get_uniform(shd_voronoi_sphere_diagram, "u_CellCount");
	
	// Create Voronoi Sphere Diagram Surface with given Voronoi Sphere Diagram Texture Pixel Dimensions
	var temp_voronoi_sphere_diagram_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
	
	// Create Unique Color Voronoi Sphere Diagram Surface with given Voronoi Sphere Diagram Texture Pixel Dimensions
	var temp_unique_color_voronoi_sphere_diagram_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
	
	// Set Voronoi Sphere Diagram Surface as Target Surface
	surface_set_target(temp_voronoi_sphere_diagram_surface);
	
	// Reset Voronoi Sphere Diagram Surface Color
	draw_clear(c_black);
	
	// Set Default Blendmode
	gpu_set_blendmode(bm_normal);
	
	// Set Voronoi Sphere Diagram Shader
	shader_set(shd_voronoi_sphere_diagram);
	
	// Set Voronoi Sphere Diagram Shader Properties
	shader_set_uniform_f(temp_voronoi_sphere_diagram_texture_size_index, texture_size);
	shader_set_uniform_f(temp_voronoi_sphere_diagram_cell_count_index, cell_count);
	
	// Draw Square UV Vertex Buffer
	vertex_submit(temp_square_uv_vertex_buffer, pr_trianglelist, -1);
	
	// Reset Shader
	shader_reset();
	
	// Reset Surface Target
	surface_reset_target();
	
	// Load Voronoi Sphere Diagram Surface into Voronoi Sphere Diagram Buffer
	var temp_voronoi_sphere_diagram_buffer = buffer_getpixel_begin(temp_voronoi_sphere_diagram_surface);
	
	// Establish Empty Array to store every Unique Color used in the Voronoi Sphere Diagram
	var temp_voronoi_sphere_diagram_colors_array = array_create(0);
	
	// Iterate through Texture's Height
	for (var temp_sample_h = 0; temp_sample_h < texture_size; temp_sample_h++)
	{
		// Iterate through Texture's Width
		for (var temp_sample_w = 0; temp_sample_w < texture_size * 2; temp_sample_w++)
		{
			// Sample RGB Values at pixel in the Voronoi Sphere Diagram Texture
			var temp_voronoi_sphere_diagram_sample_r = buffer_getpixel_r(temp_voronoi_sphere_diagram_buffer, temp_sample_w, temp_sample_h);
			var temp_voronoi_sphere_diagram_sample_g = buffer_getpixel_g(temp_voronoi_sphere_diagram_buffer, temp_sample_w, temp_sample_h);
			var temp_voronoi_sphere_diagram_sample_b = buffer_getpixel_b(temp_voronoi_sphere_diagram_buffer, temp_sample_w, temp_sample_h);
			
			// Convert RGB Sample Value into Color and Color Hex
			var temp_voronoi_sphere_diagram_sample_color = make_color_rgb(temp_voronoi_sphere_diagram_sample_r, temp_voronoi_sphere_diagram_sample_g, temp_voronoi_sphere_diagram_sample_b);
			var temp_voronoi_sphere_diagram_sample_color_hex = color_get_hex(temp_voronoi_sphere_diagram_sample_color);
			
			// Check if Voronoi Sphere Diagram's Colors Array contains the Color Hex Value
			if (array_get_index(temp_voronoi_sphere_diagram_colors_array, temp_voronoi_sphere_diagram_sample_color_hex) == -1)
			{
				// Index new Color Hex Value into the Voronoi Sphere Diagram's Colors Array
				array_push(temp_voronoi_sphere_diagram_colors_array, temp_voronoi_sphere_diagram_sample_color_hex);
			}
		}
	}
	
	// Establish an Array of Unique Colors to replace all the Colors used in the original Voronoi Sphere Diagram
	var temp_unique_color_voronoi_sphere_diagram_colors_array = generate_colors(array_length(temp_voronoi_sphere_diagram_colors_array));
	
	// Set Unique Color Voronoi Sphere Diagram Surface as Target Surface
	surface_set_target(temp_unique_color_voronoi_sphere_diagram_surface);
	
	// Reset Unique Color Voronoi Sphere Diagram Surface Color
	draw_clear(c_black);
	
	// Iterate through Texture's Height
	for (var temp_h = 0; temp_h < texture_size; temp_h++)
	{
		// Iterate through Texture's Width
		for (var temp_w = 0; temp_w < texture_size * 2; temp_w++)
		{
			// Sample RGB Values at pixel in the Voronoi Sphere Diagram Texture
			var temp_sample_r = buffer_getpixel_r(temp_voronoi_sphere_diagram_buffer, temp_w, temp_h);
			var temp_sample_g = buffer_getpixel_g(temp_voronoi_sphere_diagram_buffer, temp_w, temp_h);
			var temp_sample_b = buffer_getpixel_b(temp_voronoi_sphere_diagram_buffer, temp_w, temp_h);
			
			// Convert RGB Sample Value into Color and Color Hex
			var temp_sample_color = make_color_rgb(temp_sample_r, temp_sample_g, temp_sample_b);
			var temp_sample_color_hex = color_get_hex(temp_sample_color);
			
			// Find the index of the RGB Sample Color Hex within the Voronoi Sphere Diagram's Colors Array and find its sister Hex Color and Color value in the Voronoi Sphere Diagram's Unique Colors Array
			var temp_sample_replace_color_hex = array_get(temp_unique_color_voronoi_sphere_diagram_colors_array, array_get_index(temp_voronoi_sphere_diagram_colors_array, temp_sample_color_hex));
			var temp_sample_replace_color = make_color_hex(temp_sample_replace_color_hex);
			
			// Draw the replacement Unique Color to the Unique Color Voronoi Sphere Diagram Surface
			draw_point_color(temp_w, temp_h, temp_sample_replace_color);
		}
	}
	
	// Reset Surface Target
	surface_reset_target();
	
	// Delete Voronoi Sphere Diagram Buffer
	buffer_delete(temp_voronoi_sphere_diagram_buffer);
	temp_voronoi_sphere_diagram_buffer = -1;
	
	// Save Voronoi Sphere Diagram Texture
	var temp_file_path = $"{program_directory}\\{file_name}.png";
	surface_save(temp_unique_color_voronoi_sphere_diagram_surface, temp_file_path);
	show_debug_message($"Voronoi Sphere Diagram Image saved - {temp_file_path}");
	
	// Delete Vertex Format
	vertex_format_delete(temp_square_uv_vertex_format);
	temp_square_uv_vertex_format = -1;
	
	// Delete Vertex Buffer
	vertex_delete_buffer(temp_square_uv_vertex_buffer);
	temp_square_uv_vertex_buffer = -1;
	
	// Delete Voronoi Sphere Diagram Surface
	surface_free(temp_voronoi_sphere_diagram_surface);
	temp_voronoi_sphere_diagram_surface = -1;
	
	// Delete Unique Color Voronoi Sphere Diagram Surface
	surface_free(temp_unique_color_voronoi_sphere_diagram_surface);
	temp_unique_color_voronoi_sphere_diagram_surface = -1;
}

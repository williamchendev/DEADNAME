/// @description Default Celestial Body Clean Up
// Cleans up the Celestial Body's Data Structures and Buffers used for calculating the Celestial Body's Behaviour

// Delete Icosphere Vertex Buffer
vertex_delete_buffer(icosphere_vertex_buffer);
icosphere_vertex_buffer = -1;

// Delete the Celestial Body's Texture Surfaces
surface_free(diffuse_texture_surface);
diffuse_texture_surface = -1;

surface_free(roughness_texture_surface);
roughness_texture_surface = -1;

// Delete the Celestial Body's Hydrosphere Surfaces
surface_free(hydrosphere_displacement_map_surface);
hydrosphere_displacement_map_surface = -1;

surface_free(hydrosphere_jacobian_foam_map_surface);
hydrosphere_jacobian_foam_map_surface = -1;

surface_free(hydrosphere_blurred_foam_surface);
hydrosphere_blurred_foam_surface = -1;

surface_free(hydrosphere_ping_pong_foam_a_surface);
hydrosphere_ping_pong_foam_a_surface = -1;

surface_free(hydrosphere_ping_pong_foam_b_surface);
hydrosphere_ping_pong_foam_b_surface = -1;

surface_free(hydrosphere_final_foam_surface);
hydrosphere_final_foam_surface = -1;

// Iterate through all of the Celestial Body's Microclimates
var temp_microclimate_index = 0;

repeat (microclimate_count)
{
	// Check if Microclimate UV Vertex Buffer exists at Microclimate Index
	if (!is_undefined(microclimate_uv_vertex_buffer_array[temp_microclimate_index]))
	{
		// Delete Microclimate UV Vertex Buffer
		vertex_delete_buffer(microclimate_uv_vertex_buffer_array[temp_microclimate_index]);
		microclimate_uv_vertex_buffer_array[temp_microclimate_index] = undefined;
	}
	
	// Delete the Microclimate Pathfinding Node Array at the Microclimate Index
	array_resize(microclimate_pathfinding_nodes_array[temp_microclimate_index], 0);
	microclimate_pathfinding_nodes_array[temp_microclimate_index] = -1;
	
	// Increment Microclimate Index
	temp_microclimate_index++;
}

// Clear all Celestial Body Microclimate Arrays
microclimate_count = 0;
array_resize(microclimate_name_array, 0);
array_resize(microclimate_color_hex_array, 0);
array_resize(microclimate_biome_type_array, 0);
array_resize(microclimate_sample_index_array, 0);
array_resize(microclimate_pathfinding_nodes_array, 0);
array_resize(microclimate_uv_vertex_buffer_array, 0);

// Clear all Battle Unit Connection Arrays
array_resize(battle_unit_connection_depth_sorting_index_array, 0);
array_resize(battle_unit_connection_depth_sorting_depth_array, 0);
array_resize(battle_unit_connection_point_a_position_x_array, 0);
array_resize(battle_unit_connection_point_a_position_y_array, 0);
array_resize(battle_unit_connection_point_a_alpha_array, 0);
array_resize(battle_unit_connection_point_b_position_x_array, 0);
array_resize(battle_unit_connection_point_b_position_y_array, 0);
array_resize(battle_unit_connection_point_b_alpha_array, 0);
array_resize(battle_unit_connection_thickness_array, 0);
array_resize(battle_unit_connection_draw_drop_shadow_array, 0);

// Destroy all Unit Instances indexed in Celestial Body's Unit Array
if (array_length(units) > 0)
{
	var temp_unit_index = array_length(units) - 1;
	
	repeat (array_length(units))
	{
		// Check if Unit Instance Exists
		if (instance_exists(units[temp_unit_index]))
		{
			// Destroy Unit Instance
			instance_destroy(units[temp_unit_index]);
		}
		
		// Decrement Unit Index
		temp_unit_index--;
	}
	
	array_resize(units, 0);
}

units = -1;

// Destroy all City Instances indexed in Celestial Body's City Array
if (array_length(cities) > 0)
{
	var temp_city_index = array_length(cities) - 1;
	
	repeat (array_length(cities))
	{
		// Check if City Instance Exists
		if (instance_exists(cities[temp_city_index]))
		{
			// Destroy City Instance
			instance_destroy(cities[temp_city_index]);
		}
		
		// Decrement City Index
		temp_city_index--;
	}
	
	array_resize(cities, 0);
}

cities = -1;

// Destroy all Satellite Instances indexed in Celestial Body's Satellite Array
if (array_length(satellites) > 0)
{
	var temp_satellite_index = array_length(satellites) - 1;
	
	repeat (array_length(satellites))
	{
		// Check if Satellite Instance Exists
		if (instance_exists(satellites[temp_satellite_index]))
		{
			// Destroy Satellite Instance
			instance_destroy(satellites[temp_satellite_index]);
		}
		
		// Decrement Satellite Index
		temp_satellite_index--;
	}
	
	array_resize(satellites, 0);
}

satellites = -1;

// Destroy all Battle Instances indexed in Celestial Body's Battle Array
if (array_length(battles) > 0)
{
	var temp_battle_index = array_length(battles) - 1;
	
	repeat (array_length(battles))
	{
		// Check if Battle Instance Exists
		if (instance_exists(battles[temp_battle_index]))
		{
			// Destroy Battle Instance
			instance_destroy(battles[temp_battle_index]);
		}
		
		// Decrement Battle Index
		temp_battle_index--;
	}
	
	array_resize(battles, 0);
}

battles = -1;


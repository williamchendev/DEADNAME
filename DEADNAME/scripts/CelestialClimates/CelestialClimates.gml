//
enum CelestialClimateTerrainSurfaceType
{
	DeepOcean,
	ShallowOcean,
	CoastalOcean,
	CoastalLand,
	PlainsLand,
	DesertLand,
	MountainsLand,
}

global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.DeepOcean] =
{
	solar_absorption_coefficient: 1.0,
	heat_loss_coefficient: 0,
	heat_storage_capacity: 200
};

global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.ShallowOcean] =
{
	solar_absorption_coefficient: 0.7,
	heat_loss_coefficient: 0,
	heat_storage_capacity: 40
};

global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.CoastalOcean] =
{
	solar_absorption_coefficient: 0.5,
	heat_loss_coefficient: 10,
	heat_storage_capacity: 20
};

global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.CoastalLand] =
{
	solar_absorption_coefficient: 0.3,
	heat_loss_coefficient: 0,
	heat_storage_capacity: 2
};

global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.PlainsLand] =
{
	solar_absorption_coefficient: 0.1,
	heat_loss_coefficient: 0,
	heat_storage_capacity: 2
};

function celestial_climate_generate_context_cartography(celestial_object)
{
	// Check if the Celestial Object has Pathfinding Enabled
	if (!celestial_object.pathfinding_enabled)
	{
		// Cannot generate Context Map based on a Celestial Object with no Pathfinding Grid - Early Return
		return;
	}
	
	// Establish File Name Prefix
	var temp_file_name_prefix = $"{celestial_object.celestial_id}_contextmap";
	
	// Establish Texture Size
	var temp_texture_size = 1024;
	var temp_texture_width = temp_texture_size * 2;
	var temp_texture_height = temp_texture_size;
	
	// Create Context Map Surface with given Texture Pixel Dimensions
	var temp_map_surface = surface_create(temp_texture_width, temp_texture_height, surface_rgba8unorm);
	
	// Set Default Blendmode
	gpu_set_blendmode(bm_normal);
	
	//
	var temp_pathfinding_node_nearby_radius = 12;
	var temp_pathfinding_node_nearby_threshold = cos(temp_pathfinding_node_nearby_radius / celestial_object.radius);
	
	//
	var temp_pathfinding_node_landmass_groups = array_create(0);
	
	// Iterate through all Pathfinding Nodes to create Context based on "Nearby" Pathfinding Nodes
	var temp_node_index = 0;
	
	repeat (celestial_object.pathfinding_nodes_count)
	{
		// Print Bulk Calculation Progress to Console
		show_debug_message($"{temp_node_index} of {celestial_object.pathfinding_nodes_count}");
		
		// Check if Pathfinding Node is Landmass
		if (celestial_object.pathfinding_node_elevation_array[temp_node_index] > celestial_object.ocean_elevation)
		{
			// Find the Pathfinding Node's Edges
			var temp_node_edges_array = celestial_object.pathfinding_node_edges_array[temp_node_index];
			
			// Find Adjacent Pathfinding Node from Pathfinding Node's Edges
			var temp_adjacent_node_a_index = celestial_object.pathfinding_node_elevation_array[temp_node_edges_array[0]] > celestial_object.ocean_elevation ? temp_node_edges_array[0] : -1;
			var temp_adjacent_node_b_index = celestial_object.pathfinding_node_elevation_array[temp_node_edges_array[1]] > celestial_object.ocean_elevation ? temp_node_edges_array[1] : -1;
			var temp_adjacent_node_c_index = celestial_object.pathfinding_node_elevation_array[temp_node_edges_array[2]] > celestial_object.ocean_elevation ? temp_node_edges_array[2] : -1;
			
			//
			var temp_pathfinding_node_landmass_groups_found = -1;
			var temp_pathfinding_node_landmass_groups_count = array_length(temp_pathfinding_node_landmass_groups);
			var temp_pathfinding_node_landmass_groups_index = temp_pathfinding_node_landmass_groups_count - 1;
			
			repeat (temp_pathfinding_node_landmass_groups_count)
			{
				//
				var temp_landmass_group = temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_index];
				
				//
				if (array_get_index(temp_landmass_group, temp_adjacent_node_a_index) != -1 or array_get_index(temp_landmass_group, temp_adjacent_node_b_index) != -1 or array_get_index(temp_landmass_group, temp_adjacent_node_c_index) != -1)
				{
					//
					if (temp_pathfinding_node_landmass_groups_found != -1)
					{
						//
						var temp_combined_landmass_group = array_concat(temp_landmass_group, temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_found]);
						
						//
						array_resize(temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_found], 0);
						temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_found] = -1;
						
						//
						array_resize(temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_index], 0);
						temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_index] = -1;
						
						//
						array_delete(temp_pathfinding_node_landmass_groups, temp_pathfinding_node_landmass_groups_found, 1);
						
						//
						temp_pathfinding_node_landmass_groups[temp_pathfinding_node_landmass_groups_index] = temp_combined_landmass_group;
					}
					else
					{
						//
						array_push(temp_landmass_group, temp_node_index);
					}
					
					//
					temp_pathfinding_node_landmass_groups_found = temp_pathfinding_node_landmass_groups_index;
				}
				
				//
				temp_pathfinding_node_landmass_groups_index--;
			}
			
			if (temp_pathfinding_node_landmass_groups_found == -1)
			{
				//
				array_push(temp_pathfinding_node_landmass_groups, [temp_node_index]);
			}
		}
		
		// Find the Pathfinding Node's Sphere Vector
		var temp_node_x = celestial_object.pathfinding_node_x_array[temp_node_index];
		var temp_node_y = celestial_object.pathfinding_node_y_array[temp_node_index];
		var temp_node_z = celestial_object.pathfinding_node_z_array[temp_node_index];
		
		// Establish Pathfinding Node Adjacency Check Arrays
		var temp_nearby_nodes_array = array_create(0);
		var temp_check_nodes_array = [ temp_node_index ];
		var temp_checked_nodes_array = array_create(0);
		
		// Iterate through the Pathfinding Node's Edges and find all Nearyby Pathfinding Nodes 
		while (array_length(temp_check_nodes_array) > 0)
		{
			// Find the Check Pathfinding Node's Index
			var temp_check_node_index = array_last(temp_check_nodes_array);
			
			// Add Check Pathfinding Node Index to Checked Node Array
			array_push(temp_checked_nodes_array, temp_check_node_index);
			
			// Find the Check Pathfinding Node's Sphere Vector
			var temp_check_node_x = celestial_object.pathfinding_node_x_array[temp_check_node_index];
			var temp_check_node_y = celestial_object.pathfinding_node_y_array[temp_check_node_index];
			var temp_check_node_z = celestial_object.pathfinding_node_z_array[temp_check_node_index];
			
			// Calculate the Dot Product between the Starting Pathfinding Node's Normalized Local Sphere Vector and the Check Pathfinding Node's Normalized Local Sphere Vector
			var temp_check_node_dot_product = dot_product_3d(temp_node_x, temp_node_y, temp_node_z, temp_check_node_x, temp_check_node_y, temp_check_node_z);
			
			// Check if Check Pathfinding Node is within the Pathfinding Node Nearby Threshold
			if (temp_check_node_dot_product >= temp_pathfinding_node_nearby_threshold)
			{
				// Add Check Pathfinding Node to Array of Pathfinding Nodes that are Nearby the Starting Pathfinding Node
				array_push(temp_nearby_nodes_array, temp_check_node_index);
			}
			else
			{
				// Delete Last Array Entry in the Check Nodes Array
				array_delete(temp_check_nodes_array, array_length(temp_check_nodes_array) - 1, 1);
				
				// Continue Loop to next Check Pathfinding Node
				continue;
			}
			
			// Find the Pathfinding Node's Edges
			var temp_check_node_edges_array = celestial_object.pathfinding_node_edges_array[temp_check_node_index];
			
			// Iterate through the Edges of the Check Pathfinding Node to find all of the Adjacent Pathfinding Nodes of the Check Pathfinding Node
			var temp_check_node_edge_index = 0;
			
			repeat (3)
			{
				// Find Adjacent Check Pathfinding Node from Pathfinding Node's Edges
				var temp_adjacent_check_node_index = temp_check_node_edges_array[temp_check_node_edge_index];
				
				// Check if Adjacent Check Pathfinding Node has already been Checked
				if (array_get_index(temp_checked_nodes_array, temp_adjacent_check_node_index) == -1)
				{
					// Add Adjacent Check Pathfinding Node to Array of Pathfinding Nodes to Check
					array_insert(temp_check_nodes_array, 0, temp_adjacent_check_node_index);
				}
				
				// Increment Pathfinding Node's Edge Index
				temp_check_node_edge_index++;
			}
			
			// Delete Last Array Entry in the Check Nodes Array
			array_delete(temp_check_nodes_array, array_length(temp_check_nodes_array) - 1, 1);
		}
		
		// Remove the Starting Pathfinding Node Index from Nearby Nodes Array
		var temp_nearby_nodes_start_node_index = array_get_index(temp_nearby_nodes_array, temp_node_index);
		
		if (temp_nearby_nodes_start_node_index != -1)
		{
			array_delete(temp_nearby_nodes_array, temp_nearby_nodes_start_node_index, 1);
		}
		
		//
		var temp_nearby_nodes_are_land_count = 0;
		var temp_nearby_nodes_are_sea_count = 0;
		
		// Iterate through all of the Pathfinding Node's Nearby Pathfinding Nodes
		var temp_nearby_node_array_count = array_length(temp_nearby_nodes_array);
		var temp_nearby_node_array_index = temp_nearby_node_array_count - 1;
		
		repeat (temp_nearby_node_array_count)
		{
			// Find Nearby Pathfinding Node Index
			var temp_nearby_node_index = temp_nearby_nodes_array[temp_nearby_node_array_index];
			
			//
			if (celestial_object.pathfinding_node_elevation_array[temp_nearby_node_index] > celestial_object.ocean_elevation)
			{
				//
				temp_nearby_nodes_are_land_count++;
			}
			else
			{
				//
				temp_nearby_nodes_are_sea_count++
			}
			
			// Decrement Nearby Pathfinding Node Array Index
			temp_nearby_node_array_index--;
		}
		
		// Delete Unused Arrays
		array_resize(temp_nearby_nodes_array, 0);
		array_resize(temp_check_nodes_array, 0);
		array_resize(temp_checked_nodes_array, 0);
		temp_nearby_nodes_array = -1;
		temp_check_nodes_array = -1;
		temp_checked_nodes_array = -1;
		
		// Increment Pathfinding Node Index
		temp_node_index++;
	}
	
	//
	var temp_landmass_group_colors = generate_colors(array_length(temp_pathfinding_node_landmass_groups));
	
	// Set Context Map Surface as Target Surface
	surface_set_target(temp_map_surface);
	
	// Reset Context Map Surface Color
	draw_clear(c_black);
	
	// Iterate through Celestial Body's Pathfinding Nodes Icosphere
	var temp_pathfinding_node_index = 0;
	
	repeat (celestial_object.pathfinding_nodes_count)
	{
		// Find the Pathfinding Node's Sphere Vector
		var temp_pathfinding_node_x = celestial_object.pathfinding_node_x_array[temp_pathfinding_node_index];
		var temp_pathfinding_node_y = celestial_object.pathfinding_node_y_array[temp_pathfinding_node_index];
		var temp_pathfinding_node_z = celestial_object.pathfinding_node_z_array[temp_pathfinding_node_index];
		
		// Find the Pathfinding Node's Edges
		var temp_pathfinding_node_edges_array = celestial_object.pathfinding_node_edges_array[temp_pathfinding_node_index];
		
		// Find Pathfinding Node's Portal Indexes
		var temp_pathfinding_edge_portal_a_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 0);
		var temp_pathfinding_edge_portal_b_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 1);
		var temp_pathfinding_edge_portal_c_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 2);
		
		// Find Pathfinding Node's Portal Triangle Sphere Vectors & UVs
		var temp_portal_a_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_a_index];
		var temp_portal_a_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_a_index];
		var temp_portal_a_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_a_index];
		
		var temp_tri_a_u = 0.5 - arctan2(-temp_portal_a_vector_x, -temp_portal_a_vector_z) / (2 * pi);
		var temp_tri_a_v = 0.5 - arcsin(temp_portal_a_vector_y) / pi;
		
		var temp_portal_b_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_b_index];
		var temp_portal_b_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_b_index];
		var temp_portal_b_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_b_index];
		
		var temp_tri_b_u = 0.5 - arctan2(-temp_portal_b_vector_x, -temp_portal_b_vector_z) / (2 * pi);
		var temp_tri_b_v = 0.5 - arcsin(temp_portal_b_vector_y) / pi;
		
		var temp_portal_c_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_c_index];
		var temp_portal_c_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_c_index];
		var temp_portal_c_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_c_index];
		
		var temp_tri_c_u = 0.5 - arctan2(-temp_portal_c_vector_x, -temp_portal_c_vector_z) / (2 * pi);
		var temp_tri_c_v = 0.5 - arcsin(temp_portal_c_vector_y) / pi;
		
		// Triangle U Position Wrapping Behaviour
		if (abs(temp_tri_b_u - temp_tri_a_u) > 0.5)
		{
		    temp_tri_b_u += (temp_tri_b_u < temp_tri_a_u) ? 1 : -1;
		}
		
		if (abs(temp_tri_c_u - temp_tri_a_u) > 0.5)
		{
		    temp_tri_c_u += (temp_tri_c_u < temp_tri_a_u) ? 1 : -1;
		}
		
		//
		var temp_landmass_group_color = c_black;
		var temp_landmass_groups_count = array_length(temp_pathfinding_node_landmass_groups);
		var temp_landmass_groups_index = temp_pathfinding_node_landmass_groups_count - 1;
		
		repeat (temp_landmass_groups_count)
		{
			//
			var temp_check_landmass_group = temp_pathfinding_node_landmass_groups[temp_landmass_groups_index];
			
			//
			if (array_get_index(temp_check_landmass_group, temp_pathfinding_node_index) != -1)
			{
				temp_landmass_group_color = make_color_hex(temp_landmass_group_colors[temp_landmass_groups_index]);
				break;
			}
			
			//
			temp_landmass_groups_index--;
		}
		
		// Triangle Color Behaviour - Generate Triangle Color from Sun Exposure Value
		draw_set_color(temp_landmass_group_color);
		
		// Triangle Draw Behaviour - Check if Triangle is located at the Icosphere's North or South Poles
		if (temp_pathfinding_node_index == 0)
		{
			// South Pole Triangle Render Behaviour
			draw_rectangle(0, temp_texture_height * 0.5, temp_texture_width, temp_texture_height, false);
		}
		else if (temp_pathfinding_node_index == 1)
		{
			// North Pole Triangle Render Behaviour
			draw_rectangle(0, 0, temp_texture_width, temp_texture_height * 0.5, false);
		}
		else
		{
			// Default Triangle Render Behaviour
			for (var i = -1; i <= 1; i++)
			{
				// Draw Triangle with Horizontal Wrapping
				draw_triangle((temp_tri_a_u + i) * temp_texture_width, temp_tri_a_v * temp_texture_height, (temp_tri_b_u + i) * temp_texture_width, temp_tri_b_v * temp_texture_height, (temp_tri_c_u + i) * temp_texture_width, temp_tri_c_v * temp_texture_height, false);
			}
		}
		
		// Increment Node Index
		temp_pathfinding_node_index++;
	}
	
	// Reset Surface Target
	surface_reset_target();
	
	// Save Context Map Texture
	var temp_file_path = $"{program_directory}\\{temp_file_name_prefix}.png";
	surface_save(temp_map_surface, temp_file_path);
	show_debug_message($"{celestial_object.celestial_id} Context Map Image saved - {temp_file_path}");
	
	// Delete Context Map Surface
	surface_free(temp_map_surface);
	temp_map_surface = -1;
}

/// @function celestial_generate_sunlight_exposure_maps(celestial_object)
/// @description Generates a series of Sunlight Exposure Maps for a Celestial Body given the properties of the landmasses/oceans belonging to the Celestial Body and its relative movement around a lightsource being emitted from the center of the Solar System
/// @param {real:Id.Instance<oCelestialBody>} celestial_object The Celestial Object Instance to generate Sunlight Exposure Maps based on
function celestial_generate_sunlight_exposure_maps(celestial_object, month, samples_per_day, days_per_year, months_per_year)
{
	// Check if the Celestial Object has Pathfinding Enabled
	if (!celestial_object.pathfinding_enabled)
	{
		// Cannot generate Sunlight Exposure Maps based on a Celestial Object with no Pathfinding Grid - Early Return
		return;
	}
	
	// Set Default Blendmode
	gpu_set_blendmode(bm_normal);
	
	//
	//var temp_axial_tilt = celestial_body.euler_angle_y;
	var temp_global_sunlight_exposure_multiplier = 3;
	
	//
	var temp_pathfinding_node_nearby_radius = 12;
	var temp_pathfinding_node_nearby_threshold = cos(temp_pathfinding_node_nearby_radius / celestial_object.radius);
	
	//
	var temp_pathfinding_node_solar_absorption_coefficient = array_create(celestial_object.pathfinding_nodes_count);
	var temp_pathfinding_node_landmass_groups = array_create(0);
	
	// Iterate through all Pathfinding Nodes to create Context based on "Nearby" Pathfinding Nodes
	var temp_node_index = 0;
	
	repeat (celestial_object.pathfinding_nodes_count)
	{
		// Print Bulk Calculation Progress to Console
		show_debug_message($"{temp_node_index} of {celestial_object.pathfinding_nodes_count}");
		
		// Find the Pathfinding Node's Sphere Vector
		var temp_node_x = celestial_object.pathfinding_node_x_array[temp_node_index];
		var temp_node_y = celestial_object.pathfinding_node_y_array[temp_node_index];
		var temp_node_z = celestial_object.pathfinding_node_z_array[temp_node_index];
		
		// Establish Pathfinding Node Adjacency Check Arrays
		var temp_nearby_nodes_array = array_create(0);
		var temp_check_nodes_array = [ temp_node_index ];
		var temp_checked_nodes_array = array_create(0);
		
		// Iterate through the Pathfinding Node's Edges and find all Nearyby Pathfinding Nodes 
		while (array_length(temp_check_nodes_array) > 0)
		{
			// Find the Check Pathfinding Node's Index
			var temp_check_node_index = array_last(temp_check_nodes_array);
			
			// Add Check Pathfinding Node Index to Checked Node Array
			array_push(temp_checked_nodes_array, temp_check_node_index);
			
			// Find the Check Pathfinding Node's Sphere Vector
			var temp_check_node_x = celestial_object.pathfinding_node_x_array[temp_check_node_index];
			var temp_check_node_y = celestial_object.pathfinding_node_y_array[temp_check_node_index];
			var temp_check_node_z = celestial_object.pathfinding_node_z_array[temp_check_node_index];
			
			// Calculate the Dot Product between the Starting Pathfinding Node's Normalized Local Sphere Vector and the Check Pathfinding Node's Normalized Local Sphere Vector
			var temp_check_node_dot_product = dot_product_3d(temp_node_x, temp_node_y, temp_node_z, temp_check_node_x, temp_check_node_y, temp_check_node_z);
			
			// Check if Check Pathfinding Node is within the Pathfinding Node Nearby Threshold
			if (temp_check_node_dot_product >= temp_pathfinding_node_nearby_threshold)
			{
				// Add Check Pathfinding Node to Array of Pathfinding Nodes that are Nearby the Starting Pathfinding Node
				array_push(temp_nearby_nodes_array, temp_check_node_index);
			}
			else
			{
				// Delete Last Array Entry in the Check Nodes Array
				array_delete(temp_check_nodes_array, array_length(temp_check_nodes_array) - 1, 1);
				
				// Continue Loop to next Check Pathfinding Node
				continue;
			}
			
			// Find the Pathfinding Node's Edges
			var temp_node_edges_array = celestial_object.pathfinding_node_edges_array[temp_check_node_index];
			
			// Iterate through the Edges of the Pathfinding Node to find all of their Adjacent Pathfinding Nodes
			var temp_node_edge_index = 0;
			
			repeat (3)
			{
				// Find Adjacent Pathfinding Node from Pathfinding Node's Edges
				var temp_adjacent_node_index = temp_node_edges_array[temp_node_edge_index];
				
				// Check if Adjacent Pathfinding Node has already been Checked
				if (array_get_index(temp_checked_nodes_array, temp_adjacent_node_index) == -1)
				{
					// Add Adjacent Pathfinding Node to Array of Pathfinding Nodes to Check
					array_insert(temp_check_nodes_array, 0, temp_adjacent_node_index);
				}
				
				// Increment Pathfinding Node's Edge Index
				temp_node_edge_index++;
			}
			
			// Delete Last Array Entry in the Check Nodes Array
			array_delete(temp_check_nodes_array, array_length(temp_check_nodes_array) - 1, 1);
		}
		
		// Remove the Starting Pathfinding Node Index from Nearby Nodes Array
		var temp_nearby_nodes_start_node_index = array_get_index(temp_nearby_nodes_array, temp_node_index);
		
		if (temp_nearby_nodes_start_node_index != -1)
		{
			array_delete(temp_nearby_nodes_array, temp_nearby_nodes_start_node_index, 1);
		}
		
		//
		var temp_nearby_nodes_are_land_count = 0;
		var temp_nearby_nodes_are_sea_count = 0;
		
		// Iterate through all of the Pathfinding Node's Nearby Pathfinding Nodes
		var temp_nearby_node_array_count = array_length(temp_nearby_nodes_array);
		var temp_nearby_node_array_index = temp_nearby_node_array_count - 1;
		
		repeat (temp_nearby_node_array_count)
		{
			// Find Nearby Pathfinding Node Index
			var temp_nearby_node_index = temp_nearby_nodes_array[temp_nearby_node_array_index];
			
			//
			if (celestial_object.pathfinding_node_elevation_array[temp_nearby_node_index] > celestial_object.ocean_elevation)
			{
				//
				temp_nearby_nodes_are_land_count++;
			}
			else
			{
				//
				temp_nearby_nodes_are_sea_count++
			}
			
			// Decrement Nearby Pathfinding Node Array Index
			temp_nearby_node_array_index--;
		}
		
		//
		var temp_node_solar_absorption_coefficient = 1;
		
		if (celestial_object.pathfinding_node_elevation_array[temp_node_index] > celestial_object.ocean_elevation)
		{
			if (temp_nearby_nodes_are_sea_count >= 2)
			{
				temp_node_solar_absorption_coefficient = global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.CoastalLand].solar_absorption_coefficient;
			}
			else
			{
				temp_node_solar_absorption_coefficient =  global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.PlainsLand].solar_absorption_coefficient;
			}
		}
		else
		{
			if (temp_nearby_nodes_are_land_count >= 2)
			{
				temp_node_solar_absorption_coefficient = global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.CoastalOcean].solar_absorption_coefficient;
			}
			else
			{
				if (abs(celestial_object.pathfinding_node_elevation_array[temp_node_index] - celestial_object.ocean_elevation) > 0.1)
				{
					temp_node_solar_absorption_coefficient = global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.DeepOcean].solar_absorption_coefficient;
				}
				else
				{
					temp_node_solar_absorption_coefficient = global.celestial_climate_terrain_surface_type[CelestialClimateTerrainSurfaceType.ShallowOcean].solar_absorption_coefficient;
				}
			}
		}
		
		temp_pathfinding_node_solar_absorption_coefficient[temp_node_index] = temp_node_solar_absorption_coefficient;
		
		// Delete Unused Arrays
		array_resize(temp_nearby_nodes_array, 0);
		array_resize(temp_check_nodes_array, 0);
		array_resize(temp_checked_nodes_array, 0);
		temp_nearby_nodes_array = -1;
		temp_check_nodes_array = -1;
		temp_checked_nodes_array = -1;
		
		// Increment Pathfinding Node Index
		temp_node_index++;
	}
	
	//
	var temp_frames_per_year = 360 / celestial_object.orbit_speed;
	var temp_frames_per_day = temp_frames_per_year / days_per_year;
	var temp_frames_per_sample = temp_frames_per_day / samples_per_day;
	
	var temp_days_per_month = days_per_year / months_per_year;
	var temp_samples_per_month = temp_days_per_month * samples_per_day;
	
	var temp_frames_per_month = temp_days_per_month * temp_frames_per_day;
	
	// Create Celestial Object's Orbit Rotation Matrix its Orbit Rotation Euler Angles
	var temp_orbit_rotation_matrix = rotation_matrix_from_euler_angles(celestial_object.orbit_euler_angle_x, celestial_object.orbit_euler_angle_y, celestial_object.orbit_euler_angle_z);
	
	// Establish File Name Prefix
	var temp_file_name_prefix = $"{celestial_object.celestial_id}_sunlightexposuremap";
	
	// Establish Texture Size
	var temp_texture_size = 1024;
	var temp_texture_width = temp_texture_size * 2;
	var temp_texture_height = temp_texture_size;
	
	// Create Sunlight Exposure Map Surface with given Texture Pixel Dimensions
	var temp_sunlight_exposure_map_surface = surface_create(temp_texture_width, temp_texture_height, surface_rgba8unorm);
	
	// Increment through Celestial Body's Months
	var temp_month_index = month;
	
	repeat (1)
	{
		// Set Sunlight Exposure Map Surface as Target Surface
		surface_set_target(temp_sunlight_exposure_map_surface);
		
		// Reset Sunlight Exposure Map Surface Color
		draw_clear(c_black);
		
		// Iterate through Celestial Body's Pathfinding Nodes Icosphere
		var temp_pathfinding_node_index = 0;
		
		repeat (celestial_object.pathfinding_nodes_count)
		{
			//
			var temp_pathfinding_node_microclimate_index = celestial_object.pathfinding_node_microclimate_array[temp_pathfinding_node_index];
			var temp_pathfinding_node_microclimate_color_hex = celestial_object.microclimate_color_hex_array[temp_pathfinding_node_microclimate_index];
			var temp_pathfinding_node_microclimate_color = make_color_hex(temp_pathfinding_node_microclimate_color_hex);
			
			// Find the Pathfinding Node's Sphere Vector
			var temp_pathfinding_node_x = celestial_object.pathfinding_node_x_array[temp_pathfinding_node_index];
			var temp_pathfinding_node_y = celestial_object.pathfinding_node_y_array[temp_pathfinding_node_index];
			var temp_pathfinding_node_z = celestial_object.pathfinding_node_z_array[temp_pathfinding_node_index];
			
			// Find the Pathfinding Node's Edges
			var temp_pathfinding_node_edges_array = celestial_object.pathfinding_node_edges_array[temp_pathfinding_node_index];
			
			// Find Pathfinding Node's Portal Indexes
			var temp_pathfinding_edge_portal_a_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 0);
			var temp_pathfinding_edge_portal_b_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 1);
			var temp_pathfinding_edge_portal_c_index = array_get(celestial_object.pathfinding_node_edges_portal_left_array[temp_pathfinding_node_index], 2);
			
			// Find Pathfinding Node's Portal Triangle Sphere Vectors & UVs
			var temp_portal_a_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_a_index];
			var temp_portal_a_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_a_index];
			var temp_portal_a_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_a_index];
			
			var temp_tri_a_u = 0.5 - arctan2(-temp_portal_a_vector_x, -temp_portal_a_vector_z) / (2 * pi);
			var temp_tri_a_v = 0.5 - arcsin(temp_portal_a_vector_y) / pi;
			
			var temp_portal_b_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_b_index];
			var temp_portal_b_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_b_index];
			var temp_portal_b_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_b_index];
			
			var temp_tri_b_u = 0.5 - arctan2(-temp_portal_b_vector_x, -temp_portal_b_vector_z) / (2 * pi);
			var temp_tri_b_v = 0.5 - arcsin(temp_portal_b_vector_y) / pi;
			
			var temp_portal_c_vector_x = celestial_object.pathfinding_portal_x_array[temp_pathfinding_edge_portal_c_index];
			var temp_portal_c_vector_y = celestial_object.pathfinding_portal_y_array[temp_pathfinding_edge_portal_c_index];
			var temp_portal_c_vector_z = celestial_object.pathfinding_portal_z_array[temp_pathfinding_edge_portal_c_index];
			
			var temp_tri_c_u = 0.5 - arctan2(-temp_portal_c_vector_x, -temp_portal_c_vector_z) / (2 * pi);
			var temp_tri_c_v = 0.5 - arcsin(temp_portal_c_vector_y) / pi;
			
			// Triangle U Position Wrapping Behaviour
			if (abs(temp_tri_b_u - temp_tri_a_u) > 0.5)
			{
			    temp_tri_b_u += (temp_tri_b_u < temp_tri_a_u) ? 1 : -1;
			}
			
			if (abs(temp_tri_c_u - temp_tri_a_u) > 0.5)
			{
			    temp_tri_c_u += (temp_tri_c_u < temp_tri_a_u) ? 1 : -1;
			}
			
			// Determine if Pathfinding Node is Land or Sea
			var temp_pathfinding_node_is_land = celestial_object.pathfinding_node_elevation_array[temp_pathfinding_node_index] > celestial_object.ocean_elevation;
			
			var temp_pathfinding_node_neighbor_is_land = false;
			var temp_pathfinding_node_neighbor_is_sea = false;
			
			//
			var temp_pathfinding_node_edge_index = 0;
			
			repeat (3)
			{
				//
				var temp_pathfinding_node_edge_is_land = celestial_object.pathfinding_node_elevation_array[temp_pathfinding_node_edges_array[temp_pathfinding_node_edge_index]] > celestial_object.ocean_elevation;
				
				//
				if (temp_pathfinding_node_edge_is_land)
				{
					temp_pathfinding_node_neighbor_is_land = true;
				}
				else
				{
					temp_pathfinding_node_neighbor_is_sea = true;
				}
				
				//
				temp_pathfinding_node_edge_index++;
			}
			
			//
			var temp_solar_absorption_coefficient = temp_pathfinding_node_solar_absorption_coefficient[temp_pathfinding_node_index];
			
			//
			var temp_node_sun_exposure = 0;
			
			// Monthly Sun Exposure Simulation Behaviour
			var temp_frame_index = temp_frames_per_month * temp_month_index;
			
			repeat (temp_samples_per_month)
			{
				// Calculate Celestial Object's Orbit and Rotation
				var temp_orbit_rotation = celestial_object.orbit_rotation + (celestial_object.orbit_speed * (temp_frame_index + temp_frames_per_sample * 0.5));
				var temp_euler_angle_y = celestial_object.euler_angle_y + (celestial_object.rotation_speed * (temp_frame_index + temp_frames_per_sample * 0.5));
				
				// Create Celestial Object's Rotation Matrix its local Euler Angles
				var temp_rotation_matrix = rotation_matrix_from_euler_angles(celestial_object.euler_angle_x, temp_euler_angle_y, celestial_object.euler_angle_z);
				
				// Calculate Local Orbit Position Offset
				var temp_orbit_x = lengthdir_x(celestial_object.orbit_size, temp_orbit_rotation);
				var temp_orbit_y = 0;
				var temp_orbit_z = lengthdir_y(celestial_object.orbit_size, temp_orbit_rotation);
				
				// Update Position within Solar System's Space based on Orbital Rotation
				var temp_celestial_object_x = celestial_object.orbit_offset_x + (temp_orbit_x * temp_orbit_rotation_matrix[0] + temp_orbit_y * temp_orbit_rotation_matrix[4] + temp_orbit_z * temp_orbit_rotation_matrix[8]);
				var temp_celestial_object_y = celestial_object.orbit_offset_y + (temp_orbit_x * temp_orbit_rotation_matrix[1] + temp_orbit_y * temp_orbit_rotation_matrix[5] + temp_orbit_z * temp_orbit_rotation_matrix[9]);
				var temp_celestial_object_z = celestial_object.orbit_offset_z + (temp_orbit_x * temp_orbit_rotation_matrix[2] + temp_orbit_y * temp_orbit_rotation_matrix[6] + temp_orbit_z * temp_orbit_rotation_matrix[10]);
				
				//
				var temp_node_x = (temp_pathfinding_node_x * temp_rotation_matrix[0] + temp_pathfinding_node_y * temp_rotation_matrix[4] + temp_pathfinding_node_z * temp_rotation_matrix[8]);
				var temp_node_y = (temp_pathfinding_node_x * temp_rotation_matrix[1] + temp_pathfinding_node_y * temp_rotation_matrix[5] + temp_pathfinding_node_z * temp_rotation_matrix[9]);
				var temp_node_z = (temp_pathfinding_node_x * temp_rotation_matrix[2] + temp_pathfinding_node_y * temp_rotation_matrix[6] + temp_pathfinding_node_z * temp_rotation_matrix[10]);
				
				// Calculate Celestial Body Sun Vector
				var temp_sun_vector_x = 0 - temp_celestial_object_x;
				var temp_sun_vector_y = 0 - temp_celestial_object_y;
				var temp_sun_vector_z = 0 - temp_celestial_object_z;
				
				// Normalize Celestial Body Sun Vector
				var temp_sun_vector_magnitude = sqrt(dot_product_3d(temp_sun_vector_x, temp_sun_vector_y, temp_sun_vector_z, temp_sun_vector_x, temp_sun_vector_y, temp_sun_vector_z));
				
				temp_sun_vector_x /= temp_sun_vector_magnitude;
				temp_sun_vector_y /= temp_sun_vector_magnitude;
				temp_sun_vector_z /= temp_sun_vector_magnitude;
				
				//
				temp_node_sun_exposure += clamp(dot_product_3d_normalised(temp_node_x, temp_node_y, temp_node_z, temp_sun_vector_x, temp_sun_vector_y, temp_sun_vector_z), 0, 1) * temp_solar_absorption_coefficient;
				
				// Delete Unused Arrays
				array_resize(temp_rotation_matrix, 0);
				temp_rotation_matrix = -1;
				
				// Increment Frame Index by Sample's Frame Increment Amount
				temp_frame_index += temp_frames_per_sample;
			}
			
			// Triangle Color Behaviour - Generate Triangle Color from Sun Exposure Value
			var temp_monthly_node_solar_exposure_value = clamp((temp_node_sun_exposure / temp_samples_per_month) * temp_global_sunlight_exposure_multiplier, 0, 1);
			draw_set_color(merge_color(c_black, temp_pathfinding_node_microclimate_color, temp_monthly_node_solar_exposure_value));
			
			// Triangle Draw Behaviour - Check if Triangle is located at the Icosphere's North or South Poles
			if (temp_pathfinding_node_index == 0)
			{
				// South Pole Triangle Render Behaviour
				draw_rectangle(0, temp_texture_height * 0.5, temp_texture_width, temp_texture_height, false);
			}
			else if (temp_pathfinding_node_index == 1)
			{
				// North Pole Triangle Render Behaviour
				draw_rectangle(0, 0, temp_texture_width, temp_texture_height * 0.5, false);
			}
			else
			{
				// Default Triangle Render Behaviour
				for (var i = -1; i <= 1; i++)
				{
					// Draw Triangle with Horizontal Wrapping
					draw_triangle((temp_tri_a_u + i) * temp_texture_width, temp_tri_a_v * temp_texture_height, (temp_tri_b_u + i) * temp_texture_width, temp_tri_b_v * temp_texture_height, (temp_tri_c_u + i) * temp_texture_width, temp_tri_c_v * temp_texture_height, false);
				}
			}
			
			// Print Bulk Calculation Progress to Console
			show_debug_message($"{temp_pathfinding_node_index} of {celestial_object.pathfinding_nodes_count} ({temp_pathfinding_node_index / celestial_object.pathfinding_nodes_count}) - Month {temp_month_index}");
			
			// Increment Node Index
			temp_pathfinding_node_index++;
		}
		
		// Reset Surface Target
		surface_reset_target();
		
		// Save Sunlight Exposure Map Texture
		var temp_file_path = $"{program_directory}\\{temp_file_name_prefix}_month_{temp_month_index}.png";
		surface_save(temp_sunlight_exposure_map_surface, temp_file_path);
		show_debug_message($"Sunlight Exposure Map Month_{temp_month_index} Image saved - {temp_file_path}");
		
		// Increment Month Index
		temp_month_index++;
	}
	
	// Delete Unused Arrays
	array_resize(temp_orbit_rotation_matrix, 0);
	temp_orbit_rotation_matrix = -1;
	
	// Delete Sunlight Exposure Map Surface
	surface_free(temp_sunlight_exposure_map_surface);
	temp_sunlight_exposure_map_surface = -1;
}